-- Inject the real Lightning module. FX are recording fixtures, not proof of native rendering.
return function(Lightning)
    local character=Instance.new("Model");character.Name="LightningLifecycleSource"
    local sourceRoot=Instance.new("Part",character);sourceRoot.Name="HumanoidRootPart"
    sourceRoot.Anchored=false;sourceRoot.CFrame=CFrame.new(10,5,20)
    local humanoid=Instance.new("Humanoid",character);Instance.new("Animator",humanoid)
    character.Parent=workspace.CurrentCamera
    local mouseGoal=Vector3.new(10,5,-60)
    local player={Character=character,GetMouse=function()return {Hit=CFrame.new(mouseGoal)}end}
    local source=character
    local actor=Lightning.new(player,function()return source end)
    local driver=actor.driver
    local tool=Instance.new("Tool",character);tool.RequiresHandle=false
    local render=Instance.new("Model");render:SetAttribute("BloxCatalogOwned",true)
    local root=Instance.new("Part",render);root.Name="HumanoidRootPart";root.Anchored=true
    local renderHumanoid=Instance.new("Humanoid",render)
    actor.animator=Instance.new("Animator",renderHumanoid)
    render.Parent=workspace.CurrentCamera
    actor.tool=tool;actor.metadata={Cooldown={TAP=.1,Z=0,X=8,C=12,V=28.5,F=0}}
    actor.render=render;actor.renderRoot=root;actor.renderSource=source
    driver.owner=Instance.new("Folder",workspace.CurrentCamera);driver.owner.Name="LightningLifecycleOwner"
    local owner=driver.owner;driver.mouse=Instance.new("Vector3Value",owner)
    local palette=Instance.new("Folder",owner);palette.Name="LightningFruitVFXColor"
    palette:SetAttribute("FixturePalette",true)
    local queue,delays,tracks,errors,calls={},{},{},{},{}
    local elapsed=0
    local world=workspace:FindFirstChild("_WorldOrigin")
    local madeWorld=not world
    if not world then world=Instance.new("Folder",workspace);world.Name="_WorldOrigin"end
    function actor:visual()return render,root end
    function actor:aimAt(goal,range,planar)
        assert(not planar,"Native F aim includes vertical distance")
        local delta=goal-root.Position
        if delta.Magnitude>.001 then goal=root.Position+delta.Unit*math.min(range,delta.Magnitude)end
        self.aimYaw=CFrame.Angles(0,1,0);self.aimGoal=goal;return goal
    end
    function actor:workVisual(callback)
        local thread=coroutine.create(function()
            callback();self.workers[coroutine.running()]=nil
        end)
        self.workers[thread]=true;table.insert(queue,thread);return thread
    end
    function actor:deferVisual(delay,callback)table.insert(delays,{at=elapsed+delay,callback=callback})end
    function actor:playVisual(name,looped)
        -- Reproduce the common actor's replacement rule: layering must be explicit.
        if self.activeTrack then self.activeTrack:Stop(.1)end
        local track={name=name,Looped=looped==true,IsPlaying=true,Stop=function(self)self.IsPlaying=false end}
        self.activeTrack=track;table.insert(tracks,track);return track
    end
    function actor:chargeVisual(key,held,delay,release)
        self.charge={key=key,release=release,tapDelay=delay}
        self.cooldowns[key]=math.huge;self.busyUntil=math.huge;self.activeUntil=math.huge
    end
    local function flush()
        local count=0
        while #queue>0 do
            count+=1;assert(count<100,"Worker loop")
            local thread=table.remove(queue,1)
            if coroutine.status(thread)~="dead"then
                local ok,why=coroutine.resume(thread)
                if not ok then actor.workers[thread]=nil;table.insert(errors,tostring(why))end
            end
        end
    end
    local function advance(duration)
        local target=elapsed+duration
        while true do
            local index,at
            for i,entry in ipairs(delays)do
                if entry.at<=target and (not at or entry.at<at)then index,at=i,entry.at end
            end
            if not index then break end
            elapsed=at
            local ok,why=pcall(table.remove(delays,index).callback)
            if not ok then table.insert(errors,tostring(why))end
            flush()
        end
        elapsed=target;flush()
    end
    local function ready()
        driver:stop(actor)
        actor.busyUntil=0;table.clear(actor.cooldowns);table.clear(calls);table.clear(tracks)
        mouseGoal=Vector3.new(10,5,-60);root.CFrame=sourceRoot.CFrame
    end
    local function idle()
        assert(not driver.skill and not actor.charge and actor.busyUntil~=math.huge)
        assert(not actor.aimYaw and not actor.aimGoal and not actor.activeTrack,"Aim and skill pose must release")
        for _,track in ipairs(tracks)do assert(not track.IsPlaying,"No skill animation may survive completion")end
        assert(root.Anchored,"Only the visual root stays anchored for frame placement")
        assert(not sourceRoot.Anchored and sourceRoot.CFrame==CFrame.new(10,5,20),"FX must never mutate source physics")
        assert(sourceRoot.AssemblyLinearVelocity==Vector3.zero,"FX must never move source physics")
    end
    local function recorded(name,stage)
        for _,call in ipairs(calls)do if call.name==name and call.payload.Stage==stage then return call.payload end end
    end
    local function pose(name)
        for _,track in ipairs(tracks)do if track.name==name then return track end end
    end
    local function complete()
        driver.skill.deadline=0;driver:frame(actor,CFrame.identity);idle()
    end
    local ok,why=xpcall(function()
        for _,name in ipairs({"Passive","M1","ZHeld","Z","X","C","V","F"})do
            driver.effects[name]=function(payload)
                assert(payload.Root==root and payload.Character==render and payload.Root~=sourceRoot)
                assert(payload.Player~=player and payload.player~=player,"Native FX must not receive the real LocalPlayer")
                if name~="Passive"then
                    local fxPlayer=payload.Player
                    assert(type(fxPlayer)=="table"and fxPlayer==payload.player and fxPlayer.Character==render,
                        "Native X/M1 require Player.Character to be the isolated render rig")
                    assert(fxPlayer.SourcePlayer:IsDescendantOf(owner)and fxPlayer.Name==fxPlayer.SourcePlayer.Name,
                        "SyncColorsOnChange must resolve the private palette scope, never the real player")
                    -- Captured SetParentOverrideWithColor substitutes Character if Parent is nil.
                    -- Keep its palette lookup on the private scope through the supported table API.
                    assert(fxPlayer.Parent~=nil and fxPlayer:FindFirstChild("LightningFruitVFXColor")
                        ==fxPlayer.SourcePlayer:FindFirstChild("LightningFruitVFXColor"))
                    assert(fxPlayer:FindFirstChild("LightningFruitVFXColor"):GetAttribute("FixturePalette"))
                end
                table.insert(calls,{name=name,payload=table.clone(payload)})
                if name=="V"and payload.Stage==1 then
                    local sphere=Instance.new("Model",world);sphere.Name=payload.Player.Name.."_ThunderNuke"
                elseif name=="C"and payload.Stage==1 then
                    local dragon=Instance.new("Folder",world);dragon.Name="LightningC_"..payload.Player.Name
                elseif name=="X"and payload.Stage==3 then
                    -- Exact native X access which failed in the real Blue.XStage3 test.
                    -- A bare Folder throws on .Character; a facade must also preserve Purple detection.
                    local source=payload.player
                    assert(source.Character and source.Character:IsDescendantOf(workspace))
                    local nativeRoot=source.Character:FindFirstChild("HumanoidRootPart")
                    assert(nativeRoot==root and (nativeRoot:GetAttribute("LightningSkin")=="Purple")==driver.purple)
                    assert(payload.Result and typeof(payload.Result.Position)=="Vector3" and typeof(payload.Result.Normal)=="Vector3",
                        "Native X reads Result.Position before testing whether Result exists")
                end
                if name=="C"or name=="F"then root.Anchored=false end -- Native writes only its supplied root.
            end
        end
        actor.aimYaw=CFrame.Angles(0,1,0);actor.aimGoal=Vector3.one
        local frame=driver:frame(actor,CFrame.new(1000,1000,1000))
        assert(frame==sourceRoot.CFrame and not actor.aimYaw,"Idle follows physics, not stale frame/aim")
        sourceRoot.CFrame=CFrame.new(30,9,40)*CFrame.Angles(0,.7,0)
        assert(driver:frame(actor,frame)==sourceRoot.CFrame,"Walking, jumping and turning advance the preview")
        sourceRoot.CFrame=CFrame.new(10,5,20)
        for _,purple in ipairs({false,true})do
            driver.purple=purple
            for _,key in ipairs({"M1","Z","X","C","V","F"})do
                ready();assert(actor:cast(key,false));flush()
                assert(actor.charge and driver.skill,"Charge must have an owner and bounded deadline")
                assert(root:GetAttribute("LightningSkin")== (purple and "Purple"or "Blue"))
                local skill=driver.skill;local hold=skill.hold
                if key=="M1"then
                    assert(pose("Lightning_M1Windup").IsPlaying and pose("Lightning_M1Loop").IsPlaying,
                        "Native M1 overlays windup and loop")
                    assert(pose("Lightning_M1Loop").Priority==Enum.AnimationPriority.Idle)
                    local first=recorded("M1",1)
                    assert(first.Range==80 and first.MousePos==driver.mouse and first.Proxy~=driver.proxy)
                    assert(first.Player.Character:FindFirstChild("HumanoidRootPart")==root,
                        "M1's protected Character read must not silently lose Purple accents")
                elseif key=="C"then
                    assert(pose("Lightning_R15_CHold") and not pose("Lightning_CWindup"),"Dragon poses must not play on the avatar")
                elseif key=="F"then
                    assert(#tracks==0 and actor.charge.tapDelay<.2,"Native F has no pose and tap must precede .2s")
                end
                -- Release uses current aim, not the mouse location sampled at key-down.
                mouseGoal=Vector3.new(30,15,-40)
                assert(actor:releaseCharge(key));flush();assert(not hold.Value)
                for _,track in ipairs(tracks)do assert(not track.Looped or not track.IsPlaying,"Release stops hold loops")end
                if key=="Z"then
                    assert(not pose("Lightning_ZFire"),"Native fire pose waits .05s after release")
                    local fired=assert(recorded("Z",2));assert(fired.StartCFrame.Position==root.Position)
                    assert(fired.Hitbox.Anchored and not fired.Hitbox.CanCollide and not fired.Hitbox.CanTouch and not fired.Hitbox.CanQuery)
                    assert((fired.StartCFrame.LookVector-(mouseGoal-root.Position).Unit).Magnitude<.001)
                    advance(.05);assert(pose("Lightning_ZFire"));advance(1)
                    assert(fired.Hitbox:GetAttribute("Exploding") and not fired.Hitbox.Parent,"Projectile proxy must expire")
                elseif key=="X"then
                    local cloud=assert(recorded("X",2))
                    assert(cloud.StartCFrame.Position==mouseGoal and cloud.CloudProxy:GetAttribute("Position")==mouseGoal)
                    advance(5.1)
                    assert(recorded("X",3) and recorded("X",4),"Cloud creation alone omits native strikes/dismissal")
                    assert(not cloud.CloudProxy.Parent,"Cloud proxy removal releases native cloud workers")
                    assert(pose("Lightning_XFire"))
                elseif key=="C"then
                    assert(pose("Lightning_R15_CLaunch"))
                    local launch=assert(recorded("C",2))
                    assert(launch.endPoint==mouseGoal and launch.timeUntilReachedEndPoint==.4)
                    assert(math.abs(launch.distTravelledForward-(mouseGoal-root.Position).Magnitude)<.001)
                    root.CFrame=CFrame.new(15,7,-5)
                    assert(driver:frame(actor,CFrame.identity)==root.CFrame,"Native root movement must not be overwritten")
                    advance(.4);assert(recorded("C",4).Lifetime==1 and not recorded("C",3),"No invented server grab victim")
                elseif key=="V"then
                    local fired=assert(recorded("V",2))
                    assert(fired.Duration==1 and fired.Speed==1 and fired.Absorbed==0 and fired.SIZE_AND_HITBOX_MULTIPLIER==1)
                    assert(fired.EndCFrame.Position==mouseGoal and driver.skill.deadline>os.clock()+5)
                    advance(.05);assert(pose("Lightning_VFire"))
                elseif key=="F"then
                    local dash=assert(recorded("F",2))
                    assert(dash.DashDist<=115 and dash.Position0==sourceRoot.Position and not dash.newCF)
                    assert(not recorded("F",3),"A tap must not dispatch the held chain branch")
                end
                complete();assert(not actor.inputHeld[key])
            end
        end
        assert(#errors==0,table.concat(errors,"\n"))

        ready();assert(actor:cast("F",true));flush();driver.skill.started=os.clock()-.25
        assert(actor:releaseCharge("F"));flush()
        local chain=assert(recorded("F",3));assert(chain.StartCFrame2 and #chain.CaughtRoots==0)
        complete()

        ready();assert(actor:cast("M1",true));flush()
        local expired=driver.skill;local expiredHold=expired.hold
        expired.deadline=0;driver:frame(actor,CFrame.identity);idle()
        assert(expired.cancelled and not next(expired.resources) and not expiredHold.Parent,"Watchdog aborts an unreleased hold")

        -- Queued work, deferred poses and an old release cannot clobber a replacement skill.
        ready();assert(actor:cast("C",true));driver:stop(actor);flush();idle()
        ready();assert(actor:cast("Z",true));flush()
        local release=actor.charge.release;assert(actor:releaseCharge("Z"));flush()
        driver:stop(actor);idle()
        ready();assert(actor:cast("F",false));flush()
        local replacement=driver.skill;release();advance(.06)
        assert(driver.skill==replacement and not pose("Lightning_ZFire"),"Cancelled delayed pose must not restart")
        complete()

        -- C scopes are unique, so late cleanup of an older cast cannot touch a newer dragon.
        ready();assert(actor:cast("C",true));flush();local first=driver.skill
        local firstName="LightningC_"..first.owner.Name
        assert(world:FindFirstChild(firstName))
        local renamed=world:FindFirstChild(firstName);renamed.Name="Destroying"
        driver:finish(actor);actor.busyUntil=0;table.clear(actor.cooldowns)
        assert(not renamed.Parent,"Cancellation must also remove native C's renamed miss folder")
        assert(actor:cast("C",true));flush();assert(first.owner~=driver.skill.owner)
        assert(not world:FindFirstChild(firstName) and world:FindFirstChild("LightningC_"..driver.skill.owner.Name))
        complete()

        -- Missing own V sphere must never allow the native nearby-player fallback to run.
        local foreign=Instance.new("Model",world);foreign.Name="UnrelatedPlayer_ThunderNuke"
        local fallbackCalled=false
        driver.effects.V=function(payload)if payload.Stage==2 then fallbackCalled=true end end
        ready();assert(actor:cast("V",true));flush();assert(actor:releaseCharge("V"));flush()
        assert(not fallbackCalled and next(driver.skill.workers),"V must wait for its own sphere")
        driver:stop(actor);advance(2.1);idle()
        assert(not fallbackCalled and foreign.Parent==world,"V cancellation must preserve unrelated native FX")
        foreign:Destroy()

        -- A yielded native worker is tracked and bounded after finish, including cancellation.
        driver.effects.M1=function()coroutine.yield()end
        ready();assert(actor:cast("M1",true));flush();local hanging=driver.skill
        assert(next(hanging.workers),"Yielded effect worker must remain owned")
        driver:finish(actor);advance(2.1);idle();assert(not next(hanging.workers))
        assert(not next(actor.workers),"Finished worker bookkeeping must not leak")

        driver.effects.C=function()root.Anchored=false;error("fixture FX failure")end
        ready();assert(actor:cast("C",true));flush();idle()
        assert(#errors==1 and errors[1]:find("fixture FX failure",1,true));table.clear(errors)
        driver.effects.F=function(payload)
            if payload.Stage==2 then root.Anchored=false;error("fixture release failure")end
        end
        ready();assert(actor:cast("F",false));flush();assert(actor:releaseCharge("F"));flush();idle()
        assert(#errors==1 and errors[1]:find("fixture release failure",1,true));table.clear(errors)

        -- Apply may replace the displayed source; it must still never become the FX root.
        local applied=Instance.new("Model",workspace.CurrentCamera);applied.Name="LightningAppliedSource"
        local appliedRoot=Instance.new("Part",applied);appliedRoot.Name="HumanoidRootPart"
        appliedRoot.CFrame=CFrame.new(800,20,900);appliedRoot.Anchored=false
        source=applied;actor.renderSource=applied
        ready();assert(actor:cast("Z",true));flush();assert(actor:releaseCharge("Z"));flush();advance(.05)
        assert(recorded("Z",2).Root==root and appliedRoot.CFrame==CFrame.new(800,20,900) and not appliedRoot.Anchored)
        complete();applied:Destroy();source=character;actor.renderSource=source

        source=render;ready();assert(actor:cast("Z",false));flush()
        assert(#errors==1 and errors[1]:find("isolated preview rig",1,true));table.clear(errors)
        source=character;driver:finish(actor);idle()
        actor:detach();assert(not driver.owner and not driver.skill and not driver.proxy and not next(driver.scopes))
        driver:update(actor);assert(not driver.proxy,"Unequipped preview must not restart passive FX")
        advance(50);assert(#errors==0,table.concat(errors,"\n"))
    end,debug.traceback)
    actor:close();render:Destroy();owner:Destroy();character:Destroy()
    if madeWorld then world:Destroy()end
    assert(ok,why)
    return "Lightning/Purple phase, payload, retarget, timeout, cancellation, worker and applied-source isolation assertions passed (fixture FX)"
end
