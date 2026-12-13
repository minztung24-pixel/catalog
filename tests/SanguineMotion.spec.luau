return function(Combat)
    local definition=Combat.sanguineDefinition(nil)
    local function clip(id)
        local animation=Instance.new("Animation");animation.AnimationId="rbxassetid://"..id;return animation
    end
    local run={Animation=clip(10),Priority=Enum.AnimationPriority.Movement,Looped=true,WeightCurrent=1,Speed=1.6,TimePosition=.4}
    local jump={Animation=clip(11),Priority=Enum.AnimationPriority.Action,Looped=false,WeightCurrent=.8,Speed=.7,TimePosition=.2}
    local idle={Animation=clip(14586872029),Priority=Enum.AnimationPriority.Action,Looped=true,WeightCurrent=0,Speed=1,TimePosition=.3}
    idle.Animation.AnimationId..=" " -- Exact native asset string from client73/native-motion.json.
    local m1={Animation=clip(14586873525),Priority=Enum.AnimationPriority.Action,Looped=false,WeightCurrent=1,Speed=1,TimePosition=.1}
    local active={run};local copies={}
    local source={GetPlayingAnimationTracks=function()return active end}
    local target={LoadAnimation=function(_,animation)
        local copy={Animation=animation,IsPlaying=false,TimePosition=0}
        function copy:Play(_,weight,speed)self.IsPlaying=true;self.weight=weight;self.speed=speed end
        function copy:AdjustWeight(weight)self.weight=weight end
        function copy:AdjustSpeed(speed)self.speed=speed end
        function copy:Stop()self.IsPlaying=false end
        function copy:Destroy()self.destroyed=true end
        table.insert(copies,copy);return copy
    end}
    local motion=Combat.sanguineMotion(source,target,definition)
    motion:sync();assert(#copies==1 and copies[1].speed==1.6 and copies[1].TimePosition==.4)
    active={run,jump,m1}
    assert(math.abs(motion:sync()-.2)<.0001 and #copies==2,"Jump/dash blends replace the stance without duplicating the weapon's M1")
    assert(not copies[2].Looped and copies[2].Priority==jump.Priority and copies[2].speed==.7,"Non-looping movement keeps its native priority and speed")
    run.WeightCurrent=.3;run.TimePosition=.9;active={run,idle}
    assert(motion:sync()==0 and motion.hold==idle and #copies==2 and copies[2].destroyed,"Native zero-weight stance and movement transitions survive Apply")
    assert(copies[1].weight==.3 and copies[1].TimePosition==.9)
    motion:close();assert(copies[1].destroyed and not next(motion.tracks))
    local rebuilt=Combat.sanguineMotion(source,table.clone(target),definition);rebuilt:sync()
    assert(rebuilt.target~=motion.target and #copies==3 and not copies[3].destroyed,"A replacement Animator receives fresh tracks after the old visual closes")
    rebuilt:close()
    run.Animation:Destroy();jump.Animation:Destroy();idle.Animation:Destroy();m1.Animation:Destroy()

    -- Common playVisual forces non-looping/Action4 unless the native settings are captured first.
    -- Verify the actual skill playback helper preserves both settings and caches one loaded track.
    local loaded=0
    local nativeClip=clip(321)
    local poseActor={tracks={},animator={LoadAnimation=function()
        loaded+=1;return {Looped=true,Priority=Enum.AnimationPriority.Action,IsPlaying=false}
    end}}
    function poseActor:playVisual(name,looped)
        local track=self.tracks[name].track
        track.Looped=looped==true;track.Priority=Enum.AnimationPriority.Action4;track.IsPlaying=true
        return track
    end
    local nativeHold=Combat.sanguinePlay(poseActor,"GhoulXCharge",nativeClip)
    assert(nativeHold.Looped and nativeHold.Priority==Enum.AnimationPriority.Action)
    nativeHold.IsPlaying=false
    assert(Combat.sanguinePlay(poseActor,"GhoulXCharge",nativeClip)==nativeHold and loaded==1,
        "Long/repeated holds preserve the native loop without leaking tracks")
    poseActor.tracks.GhoulXCharge.animation:Destroy();nativeClip:Destroy()

    local function actor()
        local tool=Instance.new("Tool")
        local root=Instance.new("Part");root.Size=Vector3.new(2,2,1);root.CFrame=CFrame.new(0,5,0);root.Anchored=true
        local a={tool=tool,renderRoot=root,holds={},played={},pending={},now=0,epoch=0,inputHeld={},workers={},comboIndex=0,lastM1=-math.huge,durations={},cooldowns={},aimGoal=Vector3.new(0,5,-20)}
        function a:playVisual(name)
            local track={name=name,Length=.6,weight=1,speed=1,TimePosition=0,IsPlaying=true}
            function track:AdjustSpeed(speed)self.speed=speed end
            function track:AdjustWeight(weight)self.weight=weight end
            function track:Stop()self.IsPlaying=false end
            self.activeTrack=track;table.insert(self.played,track);return track
        end
        function a:deferVisual(delay,callback)table.insert(self.pending,{at=self.now+delay,callback=callback})end
        function a:chargeVisual(key,held,tapDelay,release)
            self.tapDelay=tapDelay;self.charge={key=key,release=release}
            local entry=self.charge
            self.cooldowns[key]=math.huge;self.busyUntil=math.huge
            self.release=function()
                if self.charge~=entry then return end
                self.charge=nil;self.cooldowns[key]=self.now+(self.durations[key]or 0);release()
            end
            if not held then self:deferVisual(tapDelay,self.release)end
        end
        function a:advance(duration)
            local target=self.now+duration
            while true do
                local index,at
                for i,entry in ipairs(self.pending)do if entry.at<=target and (not at or entry.at<at)then index,at=i,entry.at end end
                if not index then break end
                self.now=at;table.remove(self.pending,index).callback()
            end
            self.now=target
        end
        function a:close()Combat.stopSanguine(self);for _,hold in ipairs(self.holds)do hold.Value=false;hold:Destroy()end;tool:Destroy();root:Destroy()end
        return a
    end
    local a=actor();local events={}
    local function emit(path,payload)
        table.insert(events,{path=path,payload=payload})
        if path=="Ghoul.Tentacle"and not payload.Holding then
            -- Fresh native miss FX anchors on entry and unanchors when release finishes.
            payload.Root.Anchored=true;a.sanguineCast.releaseFXStarted=true
        end
    end
    local character=Instance.new("Model");character:SetAttribute("AttackSpeedMultiplier",2)
    for index=1,5 do
        local track=Combat.sanguineM1(a,definition,character,1,emit,index*.2)
        assert(events[index].path=="Ghoul.M1"and events[index].payload.Combo==(index-1)%4+1 and events[index].payload.Root==a.renderRoot,"Every combo step dispatches the missing native M1 effect on the displayed rig")
        assert(track.Priority==Enum.AnimationPriority.Action and track.speed==2)
        assert(math.abs(a.durations.M1-.24)<.0001,"M1 cancel timing follows the clip and attack-speed modifier")
    end
    Combat.sanguineM1(a,definition,character,1,emit,3)
    assert(a.comboIndex==1,"The native combo restarts after an input gap")
    a:close();character:Destroy();events={}

    for _,key in ipairs({"Z","X","C"})do
        a=actor();local released=0
        local hold=Combat.sanguineSkill(a,key,true,emit,function(goal,duration,effect,complete)
            assert(duration==.2 and (goal-a.renderRoot.Position).Magnitude>=75)
            effect(goal);complete()
        end,function()released+=1 end)
        local effect=events[#events]
        assert(a.tapDelay==(key=="Z"and 1/60 or 0),"Native Sanguine taps do not have the generic .3-second hold")
        assert(effect.path==(key=="Z"and "Ghoul.Grab"or key=="X"and "Ghoul.Projectile"or "Ghoul.Tentacle")and effect.payload.Holding==hold and effect.payload.Root==a.renderRoot)
        a:advance(2.5)
        assert(hold.Parent==a.tool and hold.Value and #a.holds==1,"A held skill must not lose its native Holding value after two seconds")
        if key=="C"then assert(a.activeTrack.speed==0 and a.activeTrack.weight==10 and a.activeTrack.TimePosition==.15,"C stays frozen on the native charge pose")end
        local chargeTrack=a.activeTrack
        local retarget=Vector3.new(25,12,-40);a.aimGoal=retarget
        a.sanguineCast.started=os.clock()-2.5
        a.release();assert(not hold.Value and released==(key=="C"and 0 or 1))
        if key=="C"then
            assert(#a.played==1 and a.activeTrack.speed==1 and a.activeTrack.TimePosition==.15,"C resumes the same pose instead of restarting TentacleFire")
            local attack=events[#events]
            assert(attack.path=="Ghoul.Tentacle"and attack.payload.Holding==nil and #attack.payload.HitTable==0)
            assert(a.busyUntil==math.huge,"C retains the native position/gyro scope until release FX completes")
            a:advance(1);assert(a.activeTrack.speed==1 and released==0,"C completion must not use a guessed one-second timer")
            a.renderRoot.Anchored=false;a.sanguineCast:observe()
            assert(a.activeTrack.speed==3 and a.activeTrack.weight==1 and released==1 and a.busyUntil~=math.huge)
        else
            assert(not chargeTrack.IsPlaying,"Z/X must explicitly stop the charge track on release")
            assert(a.activeTrack.name=="Ghoul"..key and a.activeTrack.speed==(key=="Z"and 1.35 or 1))
            if key=="X"then
                local attack=events[#events]
                assert(attack.path=="Ghoul.Projectile"and attack.payload.Holding==nil and attack.payload.EndPosition,
                    "Releasing the hold only fades charge FX; X needs its separate released attack payload")
            end
        end
        a:advance(2);assert(not hold.Parent and #a.holds==0,"Released hold instances leave both the scene and cleanup list")
        if key=="Z"then
            local miss=events[#events]
            assert(miss.path=="Ghoul.Grab"and miss.payload.Grab and miss.payload.Hit==false,"A local dash without a server victim completes the native miss effect")
        end
        a:close()
    end
    -- Taps follow the same native phase contract; no invented charged X/C animation branch.
    for _,key in ipairs({"Z","X","C"})do
        a=actor();events={};local released=0
        local hold=Combat.sanguineSkill(a,key,false,emit,function(_,_,effect,complete)effect(a.aimGoal);complete()end,function()released+=1 end)
        assert(hold.Value and released==0,"The held FX payload must exist before even a tap releases")
        a:advance(1/60)
        assert(not hold.Value and released==(key=="C"and 0 or 1))
        if key=="C"then
            assert(#a.played==1 and a.activeTrack.speed==1)
            a.renderRoot.Anchored=false;a.sanguineCast:observe();assert(released==1)
        else assert(#a.played==2 and a.activeTrack.name=="Ghoul"..key)end
        a:advance(6);assert(not a.sanguineCast and #a.holds==0 and not a.activeTrack)
        a:close()
    end

    -- Cancelling/replacing a cast fences old release/delayed pose/miss callbacks.
    a=actor();events={};local released=0
    local hold=Combat.sanguineSkill(a,"C",true,emit,function()end,function()released+=1 end)
    local lateRelease=a.release
    Combat.stopSanguine(a);assert(not hold.Parent and not a.charge and a.busyUntil==0 and released==1)
    local replacement=Combat.sanguineSkill(a,"X",true,emit,function()end,function()released+=1 end)
    local current=a.sanguineCast;lateRelease();a:advance(1.1)
    assert(a.sanguineCast==current and replacement.Value and a.activeTrack.name=="GhoulXCharge",
        "An old C release must not alter a newer X pose or movement scope")
    Combat.stopSanguine(a);assert(released==2);a:close()

    a=actor();events={};released=0
    hold=Combat.sanguineSkill(a,"Z",true,emit,function()end,function()released+=1 end)
    a:advance(13.5)
    assert(not hold.Parent and not a.charge and not a.sanguineCast and released==1 and a.cooldowns.Z~=math.huge,
        "The watchdog must unlock and release a hold even if input-end/common release never arrives")
    a:close()

    -- A release animation error cannot retain BoolValues, a charge pose or real character movers.
    a=actor();released=0
    hold=Combat.sanguineSkill(a,"X",true,emit,function()end,function()released+=1 end)
    a.playVisual=function()error("release clip unavailable")end
    assert(not pcall(a.release)and not hold.Parent and not a.sanguineCast and released==1 and #a.holds==0)
    a:close()
    a=actor();released=0
    hold=Combat.sanguineSkill(a,"Z",true,emit,function()error("dash unavailable")end,function()released+=1 end)
    assert(not pcall(a.release)and not hold.Parent and not a.sanguineCast and released==1)
    a:advance(3);a:close()

    a=actor();released=0
    assert(not pcall(Combat.sanguineSkill,a,"X",true,function()error("held FX unavailable")end,function()end,function()released+=1 end))
    assert(#a.holds==0 and not a.sanguineCast and released==1,"Charge setup errors must release movement before a timer exists")
    a:close()
    a=actor();local failedRelease=0
    a.playVisual=function()error("missing native clip")end
    assert(not pcall(Combat.sanguineSkill,a,"C",true,emit,function()end,function()failedRelease+=1 end))
    assert(#a.holds==0 and failedRelease==1,"A missing animation releases the hold and character movement scope")
    a:close()
    local root=Instance.new("Part");root.Size=Vector3.new(2,2,1)
    local tap=Combat.sanguineDashGoal(root,Vector3.new(0,0,-20),0)
    local charged=Combat.sanguineDashGoal(root,Vector3.new(0,0,-20),5)
    assert(math.abs((tap-root.Position).Magnitude-75)<.001 and math.abs((charged-root.Position).Magnitude-112.5)<.001,"Z uses the native charge-scaled range rather than the generic 60-stud aim cap")
    assert(charged.Y>root.Position.Y,"Z retains the native aim-height offset")
    root:Destroy()

    local frame=CFrame.new(5,3,8)
    local distant=Vector3.new(50,90,-600)
    local goal,aimed=Combat.sanguineAim(frame,distant)
    assert(goal==distant and aimed.Position==frame.Position,
        "Native Z/X/C mouse targets must not be clipped by the common 120-stud aim/raycast helper")
    assert((aimed.LookVector-(distant-frame.Position).Unit).Magnitude<.001 and aimed.LookVector.Y>.1,
        "Z/X/C keep native vertical aim, including looped charge tracks")
    goal,aimed=Combat.sanguineAim(frame,frame.Position)
    assert((goal-frame.Position).Magnitude>0 and aimed.LookVector==frame.LookVector,
        "A zero-distance target must leave a finite forward aim")
    root=Instance.new("Part");root.CFrame=frame
    for _,key in ipairs({"X","C"})do
        local attack=Combat.sanguineRelease(root,key,distant)
        assert(attack.Root==root and attack.Holding==nil and attack.EndPosition)
        assert(math.abs((attack.EndPosition-root.Position).Magnitude-(key=="X"and 120 or 102))<.001)
        assert(((attack.EndPosition-root.Position).Unit-(distant-root.Position).Unit).Magnitude<.001)
        if key=="C"then
            assert(type(attack.HitTable)=="table"and not next(attack.HitTable)
                and not attack.Chain and not attack.Burn and not attack.Vortex,
                "Local C must select the native empty-victim miss branch, never server-owned targets")
        end
    end
    root:Destroy()

    character=Instance.new("Model")
    local humanoid=Instance.new("Humanoid",character);humanoid.AutoRotate=false
    root=Instance.new("Part",character);root.Name="HumanoidRootPart"
    local movers={};local factory={new=function()
        return {Create=function(_,kind,settings)
            local mover={kind=kind,settings=settings,destroyed=0}
            function mover:Set(value)self.value=value end
            function mover:Destroy()self.destroyed+=1 end
            table.insert(movers,mover);return mover
        end}
    end}
    for _,key in ipairs({"Z","X","C"})do
        local scope=Combat.sanguineHold(character,key,factory)
        assert(not humanoid.AutoRotate and movers[#movers].kind==(key=="X"and "BodyVelocity"or "BodyPosition"))
        scope:update(Vector3.new(0,3,-20));scope:close();scope:close()
        assert(not humanoid.AutoRotate,"Cleanup restores the original rotation flag, including a previously disabled flag")
    end
    for _,mover in ipairs(movers)do assert(mover.destroyed==1,"Every charge mover is destroyed exactly once on release/detach")end
    humanoid.AutoRotate=true
    local failed={new=function()return {Create=function()error("unavailable mover")end}end}
    assert(not pcall(Combat.sanguineHold,character,"C",failed)and humanoid.AutoRotate,"Charge initialization failure restores the character")
    character:Destroy()
    return true
end
