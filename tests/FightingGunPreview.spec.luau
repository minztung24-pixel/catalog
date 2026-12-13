return function(Combat)
    assert(Combat.supports(1240)and Combat.supports(1238)and Combat.supports(1108)and not Combat.supports(1250))
    local native={Lvl={Z=125,X=250,C=350},Cooldown={Z=4},Cost={},Cap=600}
    assert(Combat.combat(1240,native)==native,"Streamed Godhuman timings must take precedence over preview defaults")
    assert(Combat.combat(1240).Lvl.C==350)
    local guitar=Combat.combat(1238,nil)
    assert(guitar.Lvl.Z==150 and guitar.Lvl.X==300 and guitar.Cooldown.Z==7 and guitar.Cap==300,"A new account uses the exact previously captured Skull Guitar metadata")
    assert(Combat.combat(1238,{}).Lvl.X==300 and Combat.combat(1238,native)==native,"Empty replication data uses the snapshot; valid native data takes precedence")
    local sanguine=Combat.combat(1108,{})
    assert(sanguine.Lvl.Z==125 and sanguine.Lvl.X==250 and sanguine.Lvl.C==350 and sanguine.Cap==275)
    assert(sanguine.Cooldown.Z==5 and sanguine.Cooldown.X==7 and sanguine.Cooldown.C==11,"Unowned Sanguine uses captured combat data")
    local nativeSanguine={Lvl={Z=125,X=250,C=350},Cooldown={Z=5,X=7,C=11},Cost={Z=25,X=35,C=75},Cap=275}
    assert(Combat.combat(1108,nativeSanguine)==nativeSanguine,"Streamed Sanguine combat data takes precedence")
    assert(Combat.combat(1108,{Lvl={Z=125,X=250},Cooldown={},Cost={},Cap=275})==sanguine,"An incomplete streamed table must not hide C on an unowned account")
    assert(Combat.combat(1108,native)==sanguine,"A streamed level table without skill timings/costs must use the complete snapshot")
    local clips=Combat.sanguineDefinition(nil)
    for index,id in ipairs({14586873525,14586874599,14586875624,14586877813})do
        assert(clips.Moveset.Basic[index].AnimationId=="rbxassetid://"..id,"All four owned-reference M1s exist without a native tool")
    end
    assert(clips.Moveset.Actions.Idle.AnimationId=="rbxassetid://14586872029")
    local captured={Moveset={Basic={{AnimationId="rbxassetid://123",SpeedMult=1.2}},Actions={Idle={AnimationId="rbxassetid://14586872029 "}}}}
    local streamed=Combat.sanguineDefinition(captured)
    assert(streamed.Moveset.Basic[1]==captured.Moveset.Basic[1]and streamed.Moveset.Basic[4].AnimationId==clips.Moveset.Basic[4].AnimationId)
    assert(streamed.Moveset.Actions.Idle.AnimationId==clips.Moveset.Actions.Idle.AnimationId and captured.Moveset.Actions.Idle.AnimationId:sub(-1)==" ","Normalize the native idle without mutating WeaponData")
    local tool=Instance.new("Tool");local character=Instance.new("Model")
    tool.Name="Skull Guitar"
    local slots=Instance.new("Folder")
    local other=Instance.new("Frame",slots);other:SetAttribute("ItemName","Dark Blade")
    local slot=Instance.new("Frame",slots);slot:SetAttribute("ItemName",tool.Name)
    local calls=0
    local controller={PlayCooldownAnimation=function(_,actual,name,key,duration)
        calls+=1;assert(actual==slot and name==tool.Name and key=="n/a"and duration==1.5)
    end}
    assert(Combat.guitarReload(slots,tool,controller,1.5)and calls==0,"Cooldown UI must not delay the projectile")
    task.wait();assert(calls==1)
    assert(not Combat.guitarReload(nil,tool,controller,1.5)and calls==1)
    slots:Destroy()
    character:SetAttribute("GunCooldown",.2);character:SetAttribute("AllCooldown",.1)
    assert(math.abs(Combat.cooldown(native,"Z",tool,character,"Gun")-4.2)<.0001)
    assert(Combat.cooldown(native,"M1",tool,character,"Gun")==1.5)
    native.Cooldown.Z=0/0
    assert(not pcall(Combat.cooldown,native,"Z",tool,character,"Gun"),"Invalid cooldowns cannot strand a hotbar ability")
    local hand=Instance.new("Part",character);hand.Name="RightHand";hand.CFrame=CFrame.new(5,3,-2)
    local motor=Combat.guitarMotor(character,hand)
    assert(Combat.guitarMotor(character,hand)==motor,"Reuse one animated guitar joint")
    local rest=Combat.guitarFrame(hand,motor)
    motor.Transform=CFrame.new(0,2,0)*CFrame.Angles(0,.8,0)
    assert((Combat.guitarFrame(hand,motor).Position-rest.Position).Magnitude>1.9,"The native animated weapon joint must affect the rendered grip")
    local template=Instance.new("Model");local right=Instance.new("Folder",template);right.Name="Right"
    local handle=Instance.new("Part",right);handle.Name="Handle"
    local emitter=Instance.new("ParticleEmitter",handle);emitter.Enabled=true
    local beam=Instance.new("Beam",handle);beam.Enabled=true
    local trail=Instance.new("Trail",handle);trail.Enabled=false
    local light=Instance.new("PointLight",handle);light.Enabled=true
    local visual=Combat.guitarModel(template)
    assert(visual.model.Right.Handle.ParticleEmitter.Enabled and visual.model.Right.Handle.Beam.Enabled,"Held guitar keeps the original particle and lightning effects")
    assert(not visual.model.Right.Handle.Trail.Enabled and visual.model.Right.Handle.PointLight.Enabled,"Preserve each effect's source state")
    assert(emitter.Enabled and beam.Enabled,"Preparing a preview must not change the native model or skill templates")
    emitter.Enabled=false;beam.Enabled=false
    local captured=Combat.guitarModel(template)
    assert(captured.model.Right.Handle.ParticleEmitter.Enabled and captured.model.Right.Handle.Beam.Enabled,"Old disabled captures regain particles and lightning")
    assert(not emitter.Enabled and not beam.Enabled,"Restoring preview effects leaves the saved source unchanged")
    captured.model:Destroy()
    visual.model:Destroy();template:Destroy()

    -- Exercise the real Sanguine cast/worker route, including its native setup and FX failure.
    -- BodyMover is injected so this fixture never applies forces to a real player.
    character.Parent=workspace.CurrentCamera
    local humanoid=Instance.new("Humanoid",character);humanoid.AutoRotate=true
    local sourceRoot=Instance.new("Part",character);sourceRoot.Name="HumanoidRootPart";sourceRoot.Anchored=false
    local render=Instance.new("Model",workspace.CurrentCamera);render:SetAttribute("BloxCatalogOwned",true)
    local renderRoot=Instance.new("Part",render);renderRoot.Name="HumanoidRootPart";renderRoot.Anchored=true
    local player={Character=character,GetMouse=function()return {Hit=CFrame.new(10,3,-50)}end}
    tool.Parent=character
    local actor=Combat.new(player,function()return character end,nil,nil,{close=function()end})
    local driver=actor.driver;driver.sanguine=true;driver.definition=clips
    actor.tool=tool;actor.metadata=nativeSanguine;actor.render=render;actor.renderRoot=renderRoot
    local queue,errors,effects,movers={},{},{},{}
    local pauseSetup=false
    driver.sanguineBodyMover={new=function()
        return {Create=function(_,kind)
            local mover={kind=kind,destroyed=0,Set=function()end}
            function mover:Destroy()self.destroyed+=1 end
            table.insert(movers,mover);return mover
        end}
    end}
    function actor:visual()return render,renderRoot end
    local nativeAim=actor.aimAt
    local sourceFrame=sourceRoot.CFrame
    local target=Vector3.new(10,80,-500)
    for _,key in ipairs({"Z","X","C"})do
        driver.sanguineRequest={key=key,ready=false}
        assert(nativeAim(actor,target,120,false)==target and renderRoot.CFrame.LookVector.Y>.1,
            "Z/X/C must face the display root toward the raw elevated target before FX reads it")
    end
    assert(sourceRoot.CFrame==sourceFrame and not sourceRoot.Anchored,"Aiming must never place the real source root")
    driver.sanguineRequest=nil
    function actor:aimAt(goal)self.aimGoal=goal;return goal end
    local function clipTrack(name,looped)
        local track={name=name,IsPlaying=true,Looped=looped==true,Length=.5,speed=1}
        function track:AdjustSpeed(speed)self.speed=speed end
        function track:AdjustWeight(weight)self.weight=weight end
        function track:Stop()self.IsPlaying=false end
        function track:Destroy()self.IsPlaying=false end
        return track
    end
    for _,name in ipairs({"GhoulZCharge","GhoulZ","GhoulXCharge","GhoulX","TentacleFire"})do
        local looped=name=="GhoulZCharge"or name=="GhoulXCharge"
        actor.tracks[name]={animation=Instance.new("Animation"),track=clipTrack(name,looped),
            nativeLooped=looped,nativePriority=Enum.AnimationPriority.Action}
    end
    function actor:playVisual(name,looped)
        local track=self.tracks[name].track
        track.IsPlaying=true;track.Looped=looped==true;track.Priority=Enum.AnimationPriority.Action4
        self.activeTrack=track;return track
    end
    function actor:workVisual(callback)
        local thread=coroutine.create(callback);self.workers[thread]=true;table.insert(queue,thread);return thread
    end
    function actor:deferVisual()end -- Timed helper cleanup/watchdogs are covered in SanguineMotion.
    function actor:chargeVisual(key,held,delay,release)
        self.charge={key=key,release=release};self.cooldowns[key]=math.huge;self.busyUntil=math.huge
    end
    local function flush()
        while #queue>0 do
            local thread=table.remove(queue,1)
            if coroutine.status(thread)~="dead"then
                local ok,message=coroutine.resume(thread)
                if coroutine.status(thread)=="dead"then actor.workers[thread]=nil end
                if not ok then table.insert(errors,tostring(message))end
            end
        end
    end
    function driver:effect(path,payload)
        table.insert(effects,{path=path,root=payload.Root,hold=payload.Holding,endpoint=payload.EndPosition,hitTable=payload.HitTable})
        if not payload.Root and pauseSetup then coroutine.yield()end
        if payload.Root then
            assert(payload.Root==renderRoot and payload.Root~=sourceRoot)
            if path=="Ghoul.Projectile"then error("native held FX fixture failure")end
            if path=="Ghoul.Tentacle"and not payload.Holding then
                assert(payload.EndPosition and type(payload.HitTable)=="table"and not next(payload.HitTable))
                payload.Root.Anchored=true
            end
        end
    end
    assert(actor:cast("X",true));flush()
    assert(effects[1].path=="Ghoul.Tentacle"and effects[1].root==nil,
        "Synthetic Sanguine must run the native target-free Tentacle setup before its first skill")
    assert(effects[2].path=="Ghoul.Projectile"and #errors==1 and errors[1]:find("native held FX fixture failure",1,true))
    assert(not actor.sanguineCast and not actor.charge and #actor.holds==0 and humanoid.AutoRotate,
        "A native FX worker failure must release the real-character hold/rotation and charge lock")
    for _,mover in ipairs(movers)do assert(mover.destroyed==1)end
    assert(driver.sanguineReady,"Successful setup stays initialized across casts")
    actor.busyUntil=0;table.clear(actor.cooldowns);table.clear(errors)
    assert(actor:cast("C",true));flush()
    local active=actor.sanguineCast
    assert(active and actor.charge and not humanoid.AutoRotate and #effects==3,
        "A replacement cast must not repeat setup or inherit the failed scope")
    local release=actor.charge.release
    driver:stop(actor);release();flush()
    assert(not actor.sanguineCast and not actor.charge and #actor.holds==0 and humanoid.AutoRotate)
    for _,mover in ipairs(movers)do assert(mover.destroyed==1)end
    assert(not sourceRoot.Anchored and #errors==0)

    -- InputEnd before the queued worker creates charge must survive a same-key second press.
    actor.busyUntil=0;table.clear(actor.cooldowns);actor.inputHeld.C=true
    assert(actor:cast("C",true));actor.inputHeld.C=nil;assert(actor:releaseCharge("C"))
    actor.inputHeld.C=true;flush()
    assert(actor.sanguineCast.released and not actor.charge and actor.sanguineCast.hold.Value==false,
        "An early InputEnd must not turn into a 12-second hold belonging to a later press")
    assert(actor.activeTrack.speed==1 and not humanoid.AutoRotate and effects[#effects].endpoint,
        "Early C release must emit its separate miss payload and retain position until native FX completion")
    renderRoot.Anchored=false;driver:frame(actor,sourceRoot.CFrame)
    assert(actor.activeTrack.speed==3 and humanoid.AutoRotate and renderRoot.Anchored,
        "Native C completion releases real movement while the private display root stays anchored")
    driver:stop(actor)

    -- The same edge must survive a yielding first-time native setup/require.
    actor.busyUntil=0;table.clear(actor.cooldowns);driver.sanguineReady=nil;pauseSetup=true
    actor.inputHeld.C=true;assert(actor:cast("C",true));flush()
    assert(not actor.charge)
    local pending=assert(next(actor.workers));assert(coroutine.status(pending)=="suspended")
    actor.inputHeld.C=nil;assert(actor:releaseCharge("C"));actor.inputHeld.C=true
    pauseSetup=false;table.insert(queue,pending);flush()
    assert(actor.sanguineCast.released and not actor.charge and not humanoid.AutoRotate)
    renderRoot.Anchored=false;driver:frame(actor,sourceRoot.CFrame)
    assert(humanoid.AutoRotate)
    driver:stop(actor)

    -- Stop before setup runs must not recreate the cancelled pending cast on the same rig/epoch.
    actor.busyUntil=0;table.clear(actor.cooldowns);local count=#movers
    assert(actor:cast("C",true));driver:stop(actor);flush()
    assert(not actor.sanguineCast and #movers==count and #errors==0)
    actor:close();render:Destroy()
    tool:Destroy();character:Destroy()
    return true
end
