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

    local function actor()
        local tool=Instance.new("Tool")
        local root=Instance.new("Part");root.Size=Vector3.new(2,2,1);root.CFrame=CFrame.new(0,5,0)
        local a={tool=tool,renderRoot=root,holds={},played={},pending={},now=0,comboIndex=0,lastM1=-math.huge,durations={},cooldowns={},aimGoal=Vector3.new(0,5,-20)}
        function a:playVisual(name)
            local track={name=name,Length=.6,weight=1,speed=1,TimePosition=0,IsPlaying=true}
            function track:AdjustSpeed(speed)self.speed=speed end
            function track:AdjustWeight(weight)self.weight=weight end
            self.activeTrack=track;table.insert(self.played,track);return track
        end
        function a:deferVisual(delay,callback)table.insert(self.pending,{at=self.now+delay,callback=callback})end
        function a:chargeVisual(_,_,tapDelay,release)self.tapDelay=tapDelay;self.release=release end
        function a:advance(duration)
            self.now+=duration
            for index=#self.pending,1,-1 do
                local entry=self.pending[index]
                if entry.at<=self.now then table.remove(self.pending,index);entry.callback()end
            end
        end
        function a:close()for _,hold in ipairs(self.holds)do hold.Value=false;hold:Destroy()end;tool:Destroy();root:Destroy()end
        return a
    end
    local a=actor();local events={}
    local function emit(path,payload)table.insert(events,{path=path,payload=payload})end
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
        local hold=Combat.sanguineSkill(a,key,true,emit,function(goal,duration,effect)
            assert(duration==.2 and (goal-a.renderRoot.Position).Magnitude>=75)
            effect(goal)
        end,function()released+=1 end)
        local effect=events[#events]
        assert(a.tapDelay==(key=="Z"and 1/60 or 0),"Native Sanguine taps do not have the generic .3-second hold")
        assert(effect.path==(key=="Z"and "Ghoul.Grab"or key=="X"and "Ghoul.Projectile"or "Ghoul.Tentacle")and effect.payload.Holding==hold and effect.payload.Root==a.renderRoot)
        a:advance(2.5)
        assert(hold.Parent==a.tool and hold.Value and #a.holds==1,"A held skill must not lose its native Holding value after two seconds")
        if key=="C"then assert(a.activeTrack.speed==0 and a.activeTrack.weight==10 and a.activeTrack.TimePosition==.15,"C stays frozen on the native charge pose")end
        a.release();assert(not hold.Value and released==1)
        if key=="C"then
            assert(#a.played==1 and a.activeTrack.speed==1 and a.activeTrack.TimePosition==.15,"C resumes the same pose instead of restarting TentacleFire")
            a:advance(1);assert(a.activeTrack.speed==3 and a.activeTrack.weight==1)
        else assert(a.activeTrack.name=="Ghoul"..key and a.activeTrack.speed==(key=="Z"and 1.35 or 1))end
        a:advance(2);assert(not hold.Parent and #a.holds==0,"Released hold instances leave both the scene and cleanup list")
        if key=="Z"then
            local miss=events[#events]
            assert(miss.path=="Ghoul.Grab"and miss.payload.Grab and miss.payload.Hit==false,"A local dash without a server victim completes the native miss effect")
        end
        a:close()
    end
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
