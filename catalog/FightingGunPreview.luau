local KitsunePreview = require(script.Parent.KitsunePreview)
local DarkBladePreview = require(script.Parent.DarkBladePreview)
local PortableModels = require(script.Parent.PortableModels)
local NativeCombatData = require(script.Parent.NativeCombatData)
local Preview,Sword=KitsunePreview,DarkBladePreview
local Combat={}
function Combat.supports(id)return id==1240 or id==1238 or id==1108 end
function Combat.combat(id,native)
    if type(native)=="table"and type(native.Lvl)=="table"and type(native.Cooldown)=="table"and type(native.Cost)=="table"
        and type(native.Cap)=="number"and type(native.Lvl.Z)=="number"and type(native.Lvl.X)=="number"
        and (id~=1240 and id~=1108 or type(native.Lvl.C)=="number")then
        local complete=true
        if id==1108 then for _,key in ipairs({"Z","X","C"})do
            local cooldown=type(native.Cooldown[key])
            if type(native.Lvl[key])~="number"or type(native.Cost[key])~="number"or cooldown~="number"and cooldown~="function"then complete=false end
        end end
        if complete then return native end
    end
    -- Captured from the owned Skull Guitar's COMBAT_DATA; new accounts do not stream this table.
    if id==1238 then return {Lvl={X=300,TAP=1,Z=150},Cap=300,Cooldown={X=9,TAP=1,Z=7},Cost={X=40,TAP=20,Z=20}}end
    if id==1108 then return NativeCombatData["Sanguine Art"]end
    -- shortcut: unloaded Godhuman uses preview timings until its native moveset is streamed.
    if id==1240 then return {Lvl={Z=125,X=250,C=350},Cooldown={Z=8/1.5,X=10/1.5,C=17/1.5},Cost={Z=30,X=40,C=50},Cap=600}end
    return native
end
function Combat.cooldown(metadata,key,tool,character,kind)
    if key=="M1"then return kind=="Gun"and 1.5 or .3 end
    local value=metadata.Cooldown[key]
    if type(value)=="function"then value=value(tool)end
    assert(type(value)=="number"and value>=0 and value<math.huge,"Missing combat cooldown")
    local reduction=(character:GetAttribute(kind.."Cooldown")or 0)+(character:GetAttribute("AllCooldown")or 0)
    return value*1.5*math.clamp(1-reduction,0,1)
end
-- Owned client73 WeaponData; these clips do not depend on owning/streaming the tool.
function Combat.sanguineDefinition(native)
    local definition={HitSound="GhoulHit",SwingSound="GhoulSwing",WeaponType="Melee",Moveset={Basic={},Actions={}}}
    local moveset=type(native)=="table"and native.Moveset or nil
    for index,id in ipairs({14586873525,14586874599,14586875624,14586877813})do
        definition.Moveset.Basic[index]=moveset and moveset.Basic and moveset.Basic[index]or {AnimationId="rbxassetid://"..id}
    end
    local idle=moveset and moveset.Actions and moveset.Actions.Idle
    idle=idle and table.clone(idle)or {AnimationId="rbxassetid://14586872029"}
    -- The native idle ID contains a trailing space; comparisons must use the same canonical ID as playback.
    idle.AnimationId=idle.AnimationId:match("^%s*(.-)%s*$")
    definition.Moveset.Actions.Idle=idle
    if type(native)=="table"then definition.SwingSound=native.SwingSound or definition.SwingSound end
    return definition
end
function Combat.sanguineMotion(source,target,definition)
    local self={source=source,target=target,tracks={}}
    local function id(animation)return animation.AnimationId:match("%d+")or animation.AnimationId:match("^%s*(.-)%s*$")end
    local excluded={}
    for _,move in ipairs(definition.Moveset.Basic)do excluded[id(move)]=true end
    local holdId=id(definition.Moveset.Actions.Idle)
    local function remove(entry)
        pcall(entry.track.Stop,entry.track,0);entry.track:Destroy();entry.animation:Destroy()
    end
    function self:sync()
        local seen,override={},0;self.hold=nil
        for _,track in ipairs(source:GetPlayingAnimationTracks())do
            local clipId=id(track.Animation)
            if clipId==holdId then self.hold=track
            elseif not excluded[clipId]then
                seen[track]=true
                local entry=self.tracks[track]
                if not entry then
                    local animation=track.Animation:Clone()
                    local ok,copy=pcall(target.LoadAnimation,target,animation)
                    if not ok then animation:Destroy();error(copy)end
                    entry={track=copy,animation=animation};self.tracks[track]=entry
                end
                local copy=entry.track;copy.Priority=track.Priority;copy.Looped=track.Looped
                if not copy.IsPlaying then copy:Play(0,track.WeightCurrent,track.Speed)
                else copy:AdjustWeight(track.WeightCurrent,0);copy:AdjustSpeed(track.Speed)end
                if math.abs(copy.TimePosition-track.TimePosition)>.03 then copy.TimePosition=track.TimePosition end
                if track.Priority~=Enum.AnimationPriority.Core and track.Priority.Value>=Enum.AnimationPriority.Action.Value then
                    override=math.max(override,track.WeightCurrent)
                end
            end
        end
        for track,entry in pairs(self.tracks)do if not seen[track]then remove(entry);self.tracks[track]=nil end end
        return math.clamp(self.hold and self.hold.WeightCurrent or 1-override,0,1)
    end
    function self:close()
        for _,entry in pairs(self.tracks)do remove(entry)end;table.clear(self.tracks)
    end
    return self
end
function Combat.sanguineM1(actor,definition,character,scale,emit,now)
    actor.sanguineAim=false;actor.sanguineDirection=nil
    actor.comboIndex=Sword.combo(actor.comboIndex,now-actor.lastM1);actor.lastM1=now
    local move=definition.Moveset.Basic[actor.comboIndex]
    local track=actor:playVisual(move.AnimationId)
    track.Priority=Enum.AnimationPriority.Action
    local speed=Sword.attackSpeed(move,character,scale);track:AdjustSpeed(speed)
    if track.Length>0 then
        local length=track.Length/speed
        actor.busyUntil=now+length*.8;actor.activeUntil=now+length+.15
        actor.durations.M1=length*.8;actor.cooldowns.M1=actor.busyUntil
    end
    emit("Ghoul.M1",{Root=actor.renderRoot,Combo=actor.comboIndex})
    actor:deferVisual(move.PushDelay or .2,function()require(game.ReplicatedStorage.Util).Sound:Play(definition.SwingSound,actor.renderRoot)end)
    return track
end
function Combat.sanguineDashGoal(root,aim,elapsed)
    local target=aim+Vector3.new(0,root.Size.Y*1.5,0)
    local direction=target-root.Position
    if direction.Magnitude<.001 then direction=root.CFrame.LookVector end
    return root.Position+direction.Unit*75*(1+.5*math.clamp(elapsed,0,1))
end
function Combat.sanguineAim(frame,point)
    -- MovesetClientRunner.aim returns Mouse.Hit.Position; Z/X/C face this full 3D target.
    -- Their range/collision decisions belong to the skill FX, not the generic preview aim ray.
    if (point-frame.Position).Magnitude<.001 then point=frame.Position+frame.LookVector end
    return point,CFrame.lookAt(frame.Position,point)
end
function Combat.sanguineRelease(root,key,point)
    -- Fresh client75 FX separates Holding from the released attack. Shared caps are 120/102;
    -- use a bounded local miss endpoint, without selecting or moving server-owned victims.
    local delta=point-root.Position
    if delta.Magnitude<.001 then delta=root.CFrame.LookVector end
    local endpoint=root.Position+delta.Unit*math.min(delta.Magnitude,key=="X"and 120 or 102)
    local payload={Root=root,EndPosition=endpoint}
    if key=="C"then payload.HitTable={}end
    -- Tentacle supplies its own MasterClock timestamp and random seed defaults.
    return payload
end
function Combat.sanguineHold(character,key,bodyMover)
    local humanoid,root=character.Humanoid,character.HumanoidRootPart
    local saved=humanoid.AutoRotate
    local scope={movers={}}
    function scope:close()
        if self.closed then return end;self.closed=true
        for _,mover in ipairs(self.movers)do mover:Destroy()end;table.clear(self.movers)
        if humanoid.Parent then humanoid.AutoRotate=saved end
    end
    function scope:update(goal)
        if not self.closed and goal and (goal-root.Position).Magnitude>.001 then
            self.gyro:Set(CFrame.lookAt(root.Position,goal))
        end
    end
    function scope:dash(velocity)
        if self.position then
            self.position:Destroy()
            local index=table.find(self.movers,self.position);if index then table.remove(self.movers,index)end
            self.position=nil
        end
        local mover=bodyMover.new(character):Create("BodyVelocity",{Velocity=velocity})
        table.insert(self.movers,mover);return mover
    end
    local ok,message=pcall(function()
        humanoid.AutoRotate=false
        local controller=bodyMover.new(character)
        scope.gyro=controller:Create("BodyGyro",{CFrame=root.CFrame});table.insert(scope.movers,scope.gyro)
        local kind=key=="X"and "BodyVelocity"or "BodyPosition"
        local mover=controller:Create(kind,key=="X"and {Velocity=Vector3.new(0,.0001,0)}or {Position=root.Position})
        table.insert(scope.movers,mover);if kind=="BodyPosition"then scope.position=mover end
    end)
    if not ok then scope:close();error(message)end
    return scope
end
function Combat.sanguineDashMotion(scope,root,target,ray,step,clock,current,effect)
    -- Native Z emits its ray endpoint before movement, then trades the position lock for
    -- velocity for at most .2s, probes each step, and brakes for one final Stepped frame.
    local delta=target-root.Position
    local direction=delta.Magnitude>.001 and delta.Unit or root.CFrame.LookVector
    local _,endpoint=ray(root.Position,delta)
    effect(endpoint)
    step();if not current()then return false end
    local velocity=direction*delta.Magnitude*5
    local mover=scope:dash(velocity)
    local started=clock();local previous=started-1/60
    while clock()-started<.2 and current()do
        local now=clock();local dt=now-previous
        if ray(root.Position,direction*(5+root.Velocity.Magnitude*dt))then break end
        previous=now;step()
    end
    if not current()then return false end
    mover:Set(velocity*.1);step()
    return current()
end
function Combat.stopSanguine(actor)
    if actor.sanguineCast then actor.sanguineCast:close()end
end
function Combat.sanguinePlay(actor,name,source)
    local entry=actor.tracks[name]
    if not entry then
        source=source or game.ReplicatedStorage.Storage.Anims:FindFirstChild(name,true)
        assert(source and source:IsA("Animation"),"Missing native animation "..name)
        local animation=source:Clone()
        local ok,track=pcall(actor.animator.LoadAnimation,actor.animator,animation)
        if not ok then animation:Destroy();error(track)end
        -- Native Anims:Get loads the baked loop/priority unchanged. The common visual player
        -- overwrites both, so capture them before its first Play and reuse one track per Animator.
        entry={animation=animation,track=track,nativeLooped=track.Looped,nativePriority=track.Priority}
        actor.tracks[name]=entry
    end
    local track=actor:playVisual(name,entry.nativeLooped)
    track.Priority=entry.nativePriority
    return track
end
function Combat.sanguineSkill(actor,key,held,emit,dash,releaseMotion,playNative)
    Combat.stopSanguine(actor)
    local root,tool,epoch=actor.renderRoot,actor.tool,actor.epoch
    local cast={key=key,tracks={},workers={},deadline=os.clock()+13.5}
    actor.sanguineCast=cast;actor.sanguineAim=true;actor.sanguineDirection=nil
    local hold=Instance.new("BoolValue",tool);hold.Value=true;table.insert(actor.holds,hold);cast.hold=hold
    cast.started=os.clock();local movementReleased=false
    local function releaseMovement()
        if movementReleased then return end;movementReleased=true
        if releaseMotion then releaseMotion()end
    end
    function cast:current()
        return not self.closed and actor.sanguineCast==self and actor.tool==tool
            and actor.renderRoot==root and actor.epoch==epoch and not actor.closed
    end
    function cast:close()
        if self.closed then return end;self.closed=true
        hold.Value=false;hold:Destroy()
        local index=table.find(actor.holds,hold);if index then table.remove(actor.holds,index)end
        local ok,message=pcall(releaseMovement)
        for track in pairs(self.tracks)do
            pcall(track.Stop,track,.1)
            if actor.activeTrack==track then actor.activeTrack=nil end
        end
        for thread in pairs(self.workers)do
            if thread~=coroutine.running()then
                pcall(task.cancel,thread)
                if actor.workers then actor.workers[thread]=nil end
            end
        end
        table.clear(self.workers)
        if actor.sanguineCast==self then
            actor.sanguineCast=nil;actor.sanguineAim=false;actor.sanguineDirection=nil
            actor.aimYaw=nil;actor.aimGoal=nil
            if not actor.charge or actor.charge==self.charge then
                actor.charge=nil;actor.busyUntil=0
                if actor.cooldowns and actor.cooldowns[key]==math.huge then
                    actor.cooldowns[key]=os.clock()+(actor.durations[key]or 0)
                end
            end
            if actor.inputHeld then actor.inputHeld[key]=nil end
        end
        if not ok then error(message)end
    end
    local function guarded(callback)
        if not cast:current()then return end
        local ok,message=xpcall(callback,debug.traceback)
        if not ok then pcall(cast.close,cast);error(message)end
    end
    local function later(delay,callback)
        actor:deferVisual(delay,function()guarded(callback)end)
    end
    local function play(name)
        local track=playNative and playNative(name)or actor:playVisual(name)
        cast.tracks[track]=true;return track
    end
    function cast:observe()
        if self.key=="C"and self.released and self.releaseFXStarted and not self.cCompleted and not root.Anchored then
            guarded(function()
                self.cCompleted=true
                local track=self.cTrack
                if actor.activeTrack==track then track:AdjustWeight(1);track:AdjustSpeed(3)end
                releaseMovement()
                actor.busyUntil=os.clock()
            end)
        end
    end
    local ok,message=xpcall(function()
        local track=play(key=="Z"and "GhoulZCharge"or key=="X"and "GhoulXCharge"or "TentacleFire")
        if key=="C"then
            cast.cTrack=track;track:AdjustWeight(10,.1);track:AdjustSpeed(0);track.TimePosition=.15
        end
        emit(key=="Z"and "Ghoul.Grab"or key=="X"and "Ghoul.Projectile"or "Ghoul.Tentacle",{Root=root,Holding=hold})
        actor:chargeVisual(key,held,key=="Z"and 1/60 or 0,function()
            guarded(function()
                if cast.released then return end
                cast.released=true;hold.Value=false
                -- Install cleanup before animation/FX/dash callbacks, which can fail on unloaded assets.
                later(2,function()
                    local index=table.find(actor.holds,hold);if index then table.remove(actor.holds,index)end
                    hold:Destroy()
                end)
                cast.deadline=os.clock()+(key=="X"and 5 or key=="C"and 3 or 1.2)
                later(key=="X"and 5 or key=="C"and 3 or 1.2,function()cast:close()end)
                local goal=actor.aimGoal or root.Position+root.CFrame.LookVector
                local direction=goal-root.Position
                actor.sanguineDirection=direction.Magnitude>.001 and direction.Unit or root.CFrame.LookVector
                if key=="X"then releaseMovement()end
                if key=="Z"then
                    track:Stop(.1);play("GhoulZ"):AdjustSpeed(1.35)
                    local target=Combat.sanguineDashGoal(root,goal,os.clock()-cast.started)
                    actor.sanguineDirection=(target-root.Position).Unit
                    dash(target,.2,function(endpoint)
                        if cast:current()then emit("Ghoul.Grab",{Root=root,DashPosition=endpoint})end
                    end,function()
                        if not cast:current()then return end
                        releaseMovement()
                        -- No server-selected victim: complete the native miss branch.
                        emit("Ghoul.Grab",{Hit=false,Grab=true,Root=root,DashPosition=root.Position,DashCFrame=root.CFrame})
                    end)
                elseif key=="X"then
                    track:Stop(.1);play("GhoulX")
                    emit("Ghoul.Projectile",Combat.sanguineRelease(root,key,goal))
                else
                    -- Native C resumes the same track. Its miss FX owns the display-root anchor
                    -- lifetime; observe that completion instead of inventing a server-return timer.
                    track:AdjustSpeed(1)
                    actor.busyUntil=math.huge
                    local shot=Combat.sanguineRelease(root,key,goal)
                    emit("Ghoul.Tentacle",shot)
                    later(2.6,function()
                        local chain=table.clone(shot);chain.Chain=true
                        emit("Ghoul.Tentacle",chain)
                    end)
                end
            end)
        end)
        cast.charge=actor.charge
        -- Independent watchdog covers a lost input-end or an interrupted common release callback.
        later(13.5,function()if not cast.released then cast:close()end end)
    end,debug.traceback)
    if not ok then pcall(cast.close,cast);error(message)end
    return hold
end

local gunGrip=CFrame.new(-1.5285577774,-.8353595734,-.2120666504,-.1632519513,-.9730014801,.1631472558,.9860206246,-.1553221792,.0603208244,-.033351928,.1707140505,.9847560525)
local gunBack=CFrame.new(-.2449951172,.1090087891,.6269989014,-.7071342468,-.7070792913,0,-.7070792913,.7071342468,0,0,0,-1)
-- Captured from the currently owned TAP/Z/X Shared modules; presentation only.
Combat.guitarConfig=table.freeze({speed=300,lifetime=3,spawnOffset=Vector3.new(0,0,-5),charge=.1,impactDelay=.15,radialTail=.05,
    zRange=1000,zDiameter=24,zExtend=1,zDissipate=2,zEndLag=.25,xCharge=.7,xAnimationDelay=1,xDuration=5,xEndLag=.4,xGroundDistance=40})
function Combat.guitarDefinition(native)
    local definition=type(native)=='table'and table.clone(native)or {WeaponType='Gun'}
    definition.Moveset=type(definition.Moveset)=='table'and table.clone(definition.Moveset)or {}
    for name,id in pairs({OffensiveIdle='130371931911016',Shoot='80658570637808'})do
        local value=definition.Moveset[name]
        local clip=type(value)=='table'and type(value.AnimationId)=='string'and value.AnimationId:match('^%s*(.-)%s*$')
        local valid=clip and(clip:match('^rbxassetid://%d+$')or clip:match('^%d+$'))
        local copy=type(value)=='table'and table.clone(value)or {}
        copy.AnimationId=valid and(clip:match('^%d+$')and 'rbxassetid://'..clip or clip)or 'rbxassetid://'..id
        definition.Moveset[name]=copy
    end
    return definition
end
local function guitarCurrent(actor,request)
    return not actor.closed and actor.epoch==request.epoch and actor.tool==request.tool
        and request.tool and request.tool.Parent==request.character
end
local function guitarPlay(actor,name,looped)
    local track=actor:playVisual(name,looped);track.Priority=Enum.AnimationPriority.Action4
    return track
end
function Combat.guitarShot(actor,request,root,goal,player,api)
    local config=Combat.guitarConfig
    if not guitarCurrent(actor,request)then return false end
    local delta=goal-root.Position
    local direction=delta.Magnitude>.001 and delta.Unit or root.CFrame.LookVector
    local origin=root.Position
    local spawn=origin+direction*(-config.spawnOffset.Z)
    local projectile=Instance.new('Part');projectile.Name='BloxCatalogGuitarProjectile'
    projectile.Size=Vector3.one;projectile.Transparency=1;projectile.Anchored=true
    projectile.CanCollide=false;projectile.CanTouch=false;projectile.CanQuery=false
    projectile:SetAttribute('BloxCatalogOwned',true)
    projectile.CFrame=CFrame.lookAt(spawn,spawn+direction);projectile.Parent=api.projectileParent or workspace.CurrentCamera
    actor.proxies[projectile]=true
    local function destroy()
        actor.proxies[projectile]=nil;projectile:Destroy()
    end
    local ok,why=pcall(api.effect,'SoulGuitar.LeftClick',{player=player,projectilePart=projectile})
    if not ok then destroy();error(why)end
    if not guitarCurrent(actor,request)then destroy();return false end
    -- The effect has now installed its Fired listener, including a yielding first require.
    actor:deferVisual(config.charge,function()
        if not guitarCurrent(actor,request)or not projectile.Parent then destroy();return end
        projectile:SetAttribute('Fired',true)
        actor:workVisual(function()
            local elapsed,position=0,spawn
            local hit=api.raycast(origin,spawn-origin)
            while not hit and elapsed<config.lifetime and guitarCurrent(actor,request)and projectile.Parent do
                local dt=math.min(api.waitStep(),config.lifetime-elapsed)
                if not guitarCurrent(actor,request)or not projectile.Parent then destroy();return end
                local step=direction*config.speed*dt
                hit=api.raycast(position,step)
                position=hit and hit.Position or position+step
                projectile.CFrame=CFrame.lookAt(position,position+direction);elapsed+=dt
            end
            if not guitarCurrent(actor,request)or not projectile.Parent then destroy();return end
            if hit then
                projectile.CFrame=CFrame.lookAt(hit.Position,hit.Position+direction)
                local emitted,message=pcall(api.effect,'SoulGuitar.LeftClickImpact',{player=player,hitPos=hit.Position})
                if not emitted then destroy();error(message)end
                actor:deferVisual(config.impactDelay,destroy)
            else destroy()end
        end)
    end)
    return projectile
end
function Combat.guitarSkill(actor,request,root,player,api)
    local config=Combat.guitarConfig;local key=request.key
    if not guitarCurrent(actor,request)then return false end
    local function current()return guitarCurrent(actor,request)and actor.guitarRequest==request end
    local function release()
        if not current()or request.released then return end
        request.released=true
        local now=(api.clock or os.clock)()
        if key=='Z'then
            actor.busyUntil=now+config.zExtend+config.zDissipate+config.zEndLag;actor.activeUntil=actor.busyUntil+.2
            guitarPlay(actor,'GuitarZFire')
            local delta=actor.aimGoal-root.Position
            local direction=delta.Magnitude>.001 and delta.Unit or root.CFrame.LookVector
            api.effect('SoulGuitar.Z',{player=player,origin=root.Position,goalPos=root.Position+direction*config.zRange,
                beamDissipateAfter=config.zDissipate,beamExtendsForTime=config.zExtend,beamDiameter=config.zDiameter})
        else
            actor.busyUntil=now+config.xDuration+config.xEndLag;actor.activeUntil=actor.busyUntil+.2
            -- El Diablo is centered on the caster's ground, not the mouse cursor.
            local hit=api.raycast(root.Position,Vector3.new(0,-config.xGroundDistance,0))
            local origin=hit and hit.Position or root.Position
            api.effect('SoulGuitar.XBeam',{player=player,origin=origin,lastsFor=config.xDuration})
        end
        actor.activeUntil=actor.busyUntil+.2
    end
    local ok,why=xpcall(function()
        guitarPlay(actor,'Guitar'..key..'Charge',true)
        if key=='X'then
            api.effect('SoulGuitar.XChargeUp',{player=player,origin=root.Position,hrp=root,chargeUpFor=config.xCharge})
            if not current()then return end
        end
        actor:chargeVisual(key,key=='Z'and request.held,key=='X'and config.xCharge or 0,release)
        request.ready=true
        if key=='X'then
            -- InputEnd never shortens X. Force the native fixed windup even while X is held.
            actor:deferVisual(config.xCharge,function()if current()then api.release('X')end end)
            actor:deferVisual(config.xAnimationDelay,function()if current()then guitarPlay(actor,'GuitarXFire')end end)
        elseif request.ended or request.held and actor.inputHeld.Z~=true then
            actor:workVisual(function()if current()then actor:releaseCharge('Z')end end)
        end
    end,debug.traceback)
    if not ok then
        if current()then
            actor.charge=nil;actor.guitarRequest=nil;actor.busyUntil=0;actor.activeUntil=0
            actor.cooldowns[key]=(api.clock or os.clock)()+(actor.durations[key]or 0)
        end
        error(why)
    end
    return true
end
function Combat.guitarModel(source)
    local weapon=Sword.model(source)
    for _,node in ipairs(weapon.model:GetDescendants())do
        if node:IsA("ParticleEmitter")or node:IsA("Beam")then node.Enabled=true end
    end
    return weapon
end
function Combat.guitarMotor(model,body)
    local name="SkullGuitar_WeaponWeldRightEquipped"
    local motor=body:FindFirstChild(name)
    if motor and motor:IsA("Motor6D")and motor.Part0==body and motor.Part1 then return motor end
    local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.one*.01
    handle.Transparency=1;handle.CanCollide=false;handle.CanTouch=false;handle.CanQuery=false;handle.Massless=true
    handle.Parent=model
    motor=Instance.new("Motor6D");motor.Name=name;motor.Part0=body;motor.Part1=handle;motor.C0=gunGrip;motor.Parent=body
    return motor
end
function Combat.guitarFrame(body,motor)
    return body.CFrame*motor.C0*motor.Transform*motor.C1:Inverse()
end
function Combat.guitarReload(container,tool,controller,duration)
    if type(controller)=='table'and type(controller.set)=='function'and type(controller.read)=='function'then
        -- Modern ToolBackpack renders its own native two-gradient radial from this shared state.
        -- Owned-reference hotbar sweep lasts 1.55s for a 1.5s shot lock.
        task.defer(function()if tool.Parent then controller.set(tool.Name,1,duration+Combat.guitarConfig.radialTail)end end)
        return true
    end
    if not container then return false end
    for _,slot in ipairs(container:GetChildren())do
        if slot:GetAttribute("ItemName")==tool.Name or slot.Name=='Slot_'..tool.Name then
            task.defer(function()
                if slot.Parent then
                    if type(controller.PlayCooldownAnimation)=="function"then controller:PlayCooldownAnimation(slot,tool.Name,"n/a",duration)
                    elseif type(controller.playCooldown)=="function"then controller.playCooldown(tool.Name,"n/a",duration)end
                end
            end)
            return true
        end
    end
    return false
end
function Combat.guitarMotion(source,target,definition)
    local self={target=target,tracks={}}
    local excluded={}
    local function id(animation)return animation.AnimationId:match("%d+$")or animation.AnimationId end
    for _,clip in pairs(definition.Moveset)do if type(clip)=="table"and clip.AnimationId then excluded[id(clip)]=true end end
    local holdId=id(definition.Moveset.OffensiveIdle)
    local function remove(entry)
        pcall(entry.track.Stop,entry.track,0);entry.track:Destroy();entry.animation:Destroy()
    end
    function self:sync()
        local seen,hold,override={},nil,0
        self.hold=nil
        for _,track in ipairs(source:GetPlayingAnimationTracks())do
            local clipId=id(track.Animation)
            if clipId==holdId then hold=track.WeightCurrent;self.hold=track
            elseif not excluded[clipId]then
                seen[track]=true
                local entry=self.tracks[track]
                if not entry then
                    local animation=track.Animation:Clone()
                    local ok,copy=pcall(target.LoadAnimation,target,animation)
                    if not ok then animation:Destroy();error(copy)end
                    entry={track=copy,animation=animation};self.tracks[track]=entry
                end
                local copy=entry.track
                copy.Priority=track.Priority;copy.Looped=track.Looped
                if not copy.IsPlaying then copy:Play(0,track.WeightCurrent,track.Speed)
                else copy:AdjustWeight(track.WeightCurrent,0);copy:AdjustSpeed(track.Speed)end
                if math.abs(copy.TimePosition-track.TimePosition)>.03 then copy.TimePosition=track.TimePosition end
                if track.Priority~=Enum.AnimationPriority.Core and track.Priority.Value>=Enum.AnimationPriority.Action.Value then override=math.max(override,track.WeightCurrent)end
            end
        end
        for track,entry in pairs(self.tracks)do if not seen[track]then remove(entry);self.tracks[track]=nil end end
        return math.clamp(hold or 1-override,0,1)
    end
    function self:close()
        for _,entry in pairs(self.tracks)do remove(entry)end;table.clear(self.tracks)
    end
    return self
end
function Combat.new(player,sourceFor,notify,syncBody,archive)
    local storage=game.ReplicatedStorage
    local run=game:GetService("RunService")
    local retained
    local driver={ownedRender=true,label="Combat",keys={M1=true,Z=true,X=true,C=true},effects={},hidden={},suppressed={}}
    local actor=Preview.new(player,sourceFor,notify,driver)
    local baseAttach,baseDetach,baseRelease,baseAim=actor.attach,actor.detach,actor.releaseCharge,actor.aimAt
    local renderName="BloxCatalogCombat_"..game.HttpService:GenerateGUID(false)
    function actor:aimAt(point,range,planar)
        local cast,request=self.sanguineCast,driver.sanguineRequest
        local key=cast and cast.key or request and not request.ready and request.key
        if driver.sanguine and (key=="Z"or key=="X"or key=="C")then
            local root=assert(self.renderRoot,"Aim visual unavailable")
            assert(self.render~=player.Character and self.render~=sourceFor()
                and root:IsDescendantOf(self.render)and self.render:GetAttribute("BloxCatalogOwned")==true,
                "Sanguine aim requires the independent display root")
            local goal,frame=Combat.sanguineAim(root.CFrame,point)
            self.aimGoal=goal;self.aimYaw=frame.Rotation
            -- Native held FX reads Root.CFrame when Holding changes, before the next render step.
            Preview.place(self.render,root,frame)
            self.tool:SetAttribute("BloxCatalogAimGoal",goal)
            self.tool:SetAttribute("BloxCatalogAimDirection",frame.LookVector)
            return goal
        end
        return baseAim(self,point,range,planar)
    end
    function driver:animation(name)return name end
    function driver:updateUI()end
    function driver:push(goal,duration)
        local root=assert(player.Character and player.Character:FindFirstChild("HumanoidRootPart"))
        local delta=goal-root.Position
        local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={player.Character,workspace.CurrentCamera,workspace:FindFirstChild("_WorldOrigin")}
        local hit=workspace:Raycast(root.Position,delta,params)
        if hit then delta=delta.Unit*math.max(0,hit.Distance-2)end
        local mover=require(storage.Util).BodyMover.new(player.Character):Create("BodyVelocity",{Duration=duration,Velocity=delta/duration})
        if self.sanguine then self.sanguineVelocity=mover end
        return root.Position+delta
    end
    function driver:frame(a,frame)
        if self.sanguine and a.sanguineCast and (not a.sanguineCast:current()or os.clock()>=a.sanguineCast.deadline)then
            Combat.stopSanguine(a)
        end
        if self.sanguine and a.sanguineCast then a.sanguineCast:observe()end
        if self.sanguineCFrameRoot and self.sanguineCFrameRoot==a.renderRoot and a.render~=player.Character
            and a.render~=sourceFor()and a.render:GetAttribute("BloxCatalogOwned")==true then
            -- Native Tentacle unanchors its supplied root when its release finishes. It is a
            -- manually placed display rig here; keep its physics isolated after observing that edge.
            a.renderRoot.Anchored=true
        end
        local cast=self.sanguine and a.sanguineCast
        if cast and a.sanguineAim and a.aimGoal
            and (not cast.released or a.activeTrack and a.activeTrack.IsPlaying and not a.activeTrack.Looped)then
            local delta=cast.released and a.sanguineDirection or a.aimGoal-frame.Position
            if delta and delta.Magnitude>.001 then return CFrame.lookAt(frame.Position,frame.Position+delta)end
        end
        if not a.charge and (a.activeTrack and a.activeTrack.Looped or os.clock()>=(a.activeUntil or 0))then a.aimYaw=nil end
        if self.sanguine and a.sanguineAim and a.aimYaw and a.aimGoal and a.activeTrack and not a.activeTrack.Looped then
            local delta=a.sanguineDirection or a.aimGoal-frame.Position
            if delta.Magnitude>.001 then return CFrame.lookAt(frame.Position,frame.Position+delta)end
        end
        return a.aimYaw and CFrame.new(frame.Position)*a.aimYaw or frame
    end
    function driver:stop(a)
        self.sanguineRequest=nil
        self.sanguineCFrameRoot=nil
        if a then Combat.stopSanguine(a)end
        if a then a.guitarRequest=nil end
        if a then a.sanguineAim=nil;a.sanguineDirection=nil end
        if self.motion then self.motion:close();self.motion=nil end
        if self.sanguineHold then self.sanguineHold:close();self.sanguineHold=nil end
        if self.sanguineVelocity then self.sanguineVelocity:Destroy();self.sanguineVelocity=nil end
        Preview.restoreAppearance(self.hidden)
        for node,saved in pairs(self.suppressed)do if node.Parent then node:SetAttribute("BloxCatalogVisualHidden",saved.value)end end
        table.clear(self.suppressed)
    end
    function driver:effect(path,payload)
        local node=storage.EffectContainer
        for name in path:gmatch("[^.]+")do node=assert(node:FindFirstChild(name),"Missing native effect "..path)end
        -- Native effects spawn workers which must use normal client script permissions.
        local identity=type(getthreadidentity)=="function"and getthreadidentity()
        if identity and type(setthreadidentity)=="function"then setthreadidentity(2)end
        local ok,message=pcall(function()
            self.effects[path]=self.effects[path]or require(node)
            if path:find("SoulGuitar.",1,true)and not self.lightningReady then
                -- Initialize the native heartbeat's lazy Global cache on a normal client thread.
                local visited={}
                local function prime(callback,depth)
                    if visited[callback]or depth>3 then return end;visited[callback]=true
                    for _,value in pairs(debug.getupvalues(callback))do if type(value)=="function"then
                        if debug.info(value,"n")=="updateBranches"then value();self.lightningReady=true;return end
                        prime(value,depth+1);if self.lightningReady then return end
                    end end
                end
                prime(require(storage.Util.LightningBolt2).new,0)
                assert(self.lightningReady,"Native lightning initialization unavailable")
            end
            self.effects[path](payload)
        end)
        if identity and type(setthreadidentity)=="function"then setthreadidentity(identity)end
        assert(ok,message)
    end
    local function emit(path,payload)
        if not driver.sanguine then actor:workVisual(function()driver:effect(path,payload)end);return end
        local cast,epoch,tool,root=actor.sanguineCast,actor.epoch,actor.tool,actor.renderRoot
        local thread=actor:workVisual(function()
            local running=coroutine.running()
            local ok,message=xpcall(function()
                if actor.epoch~=epoch or actor.tool~=tool or not tool or tool.Parent~=player.Character
                    or actor.renderRoot~=root or cast and not cast:current()then return end
                assert(payload.Root==root and root~=player.Character.HumanoidRootPart and actor.render~=player.Character
                    and actor.render~=sourceFor()and root:IsDescendantOf(actor.render)
                    and actor.render:GetAttribute("BloxCatalogOwned")==true,
                    "Sanguine FX requires the independent display root")
                if cast and cast.key=="C"and path=="Ghoul.Tentacle"and not payload.Holding then
                    cast.releaseFXStarted=true;driver.sanguineCFrameRoot=root
                end
                driver:effect(path,payload)
            end,debug.traceback)
            if cast then cast.workers[running]=nil end
            if not ok then
                if cast and cast:current()then pcall(cast.close,cast)end
                error(message)
            end
        end)
        if cast and thread then cast.workers[thread]=true end
    end
    local guitarApi={effect=function(path,payload)return driver:effect(path,payload)end,
        waitStep=function()return run.Heartbeat:Wait()end,
        release=function(key)return baseRelease(actor,key)end,
        raycast=function(origin,delta)
            local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
            local ignore={}
            for _,node in pairs({player.Character,actor.render,actor.renderSource,workspace.CurrentCamera,workspace:FindFirstChild('_WorldOrigin')})do
                if typeof(node)=='Instance'then table.insert(ignore,node)end
            end
            params.FilterDescendantsInstances=ignore
            return workspace:Raycast(origin,delta,params)
        end}
    local function gunSource()
        if not retained then retained=archive:loadAll()end
        local cache=player.PlayerGui:FindFirstChild("WeaponAssetCache")
        local native=cache and cache:FindFirstChild("SkullGuitar")
        local source=native and native:FindFirstChild("TemplateWeapon")
        if not source then
            for _,model in ipairs(retained:GetChildren())do if model:GetAttribute("VisualSourceId")=="native1238"then source=model;break end end
        end
        if not source then source=PortableModels.load("guitar");source:SetAttribute("VisualSourceId","native1238");source.Parent=retained end
        assert(source,"Game chưa tải model Skull Guitar")
        archive:save("native1238","Skull Guitar",source)
        return source
    end
    function driver:update(a)
        if not a.tool or not a.tool.Parent then return end
        local held=a.tool.Parent==player.Character
        if held and not a.render then a:visual()end
        if held and self.sanguine then
            if self.sanguineHold and a.sanguineCast and not a.sanguineCast.released then self.sanguineHold:update(a.aimGoal)end
            local source=player.Character.Humanoid:FindFirstChildOfClass("Animator")
            if not self.motion or self.motion.target~=a.animator or self.motion.source~=source then
                if self.motion then self.motion:close();self.motion=nil end
                for name,entry in pairs(a.tracks)do if name:match("^base%d*$")then
                    entry.track:Stop(0);entry.track:Destroy();entry.animation:Destroy();a.tracks[name]=nil
                end end
                if source then self.motion=Combat.sanguineMotion(source,a.animator,self.definition)end
            end
            self.holdWeight=self.motion and self.motion:sync()or 1
            -- Keep the movement mirror alive through long release animations and Apply rebuilds.
            a.activeUntil=math.huge
        end
        if held and self.weapon then
            local hand=a.render:FindFirstChild("RightHand")or a.render:FindFirstChild("Right Arm")
            if hand then self.gunMotor=Combat.guitarMotor(a.render,hand)end
            if not self.motion or self.motion.target~=a.animator then
                if self.motion then self.motion:close()end
                for name,entry in pairs(a.tracks)do if name:match("^base%d*$")then
                    entry.track:Stop(0);entry.track:Destroy();entry.animation:Destroy();a.tracks[name]=nil
                end end
                self.motion=Combat.guitarMotion(player.Character.Humanoid.Animator,a.animator,self.definition)
            end
            self.holdWeight=self.motion:sync()
        end
        if held and not a.charge and os.clock()>=(a.busyUntil or 0)then
            local idle=self.gun and self.definition.Moveset.OffensiveIdle.AnimationId or self.definition.Moveset.Actions.Idle.AnimationId
            local velocity=player.Character.HumanoidRootPart.AssemblyLinearVelocity
            if not self.gun and not self.sanguine and Vector3.new(velocity.X,0,velocity.Z).Magnitude>2 then
                local animator=player.Character.Humanoid:FindFirstChildOfClass("Animator")
                for _,track in ipairs(animator and animator:GetPlayingAnimationTracks()or {})do
                    if track.Priority.Value<=Enum.AnimationPriority.Movement.Value and track.WeightCurrent>.5 then idle=track.Animation.AnimationId end
                end
            end
            if not a.activeTrack or not a.activeTrack.IsPlaying or a.activeTrack.Looped then
                if a.idleName~=idle or not a.activeTrack or not a.activeTrack.IsPlaying or not a.activeTrack.Looped then
                    a.idleName=idle
                    local track=a:playVisual(idle,true)
                    -- Match the native hold's priority and blend during movement.
                    if self.gun then track.Priority=Enum.AnimationPriority.Action
                    elseif self.sanguine then track.Priority=Enum.AnimationPriority.Action end
                end
                if self.sanguine and a.activeTrack then
                    local native=self.motion and self.motion.hold
                    a.activeTrack.Priority=native and native.Priority or Enum.AnimationPriority.Action
                    a.activeTrack:AdjustWeight(self.holdWeight or 1,0)
                    a.activeTrack:AdjustSpeed(native and native.Speed or self.definition.Moveset.Actions.Idle.SpeedMult or 1)
                    if native and math.abs(a.activeTrack.TimePosition-native.TimePosition)>.03 then a.activeTrack.TimePosition=native.TimePosition end
                end
                if self.gun and a.activeTrack then
                    a.activeTrack:AdjustWeight(self.holdWeight or 1,0)
                    local native=self.motion and self.motion.hold
                    if native then
                        a.activeTrack:AdjustSpeed(native.Speed)
                        if math.abs(a.activeTrack.TimePosition-native.TimePosition)>.03 then a.activeTrack.TimePosition=native.TimePosition end
                    end
                end
                a.activeUntil=math.huge
            end
        end
        if not self.weapon then return end
        local model=a.render or sourceFor()or player.Character
        if not held then model=Preview.activeVisual(model)end
        local body=model:FindFirstChild(held and "RightHand"or "UpperTorso")or model:FindFirstChild(held and "Right Arm"or "Torso")
        if not body then self.weapon.model.Parent=nil;return end
        self.weapon.model.Parent=workspace.CurrentCamera
        local frame=held and self.gunMotor and Combat.guitarFrame(body,self.gunMotor)or body.CFrame*gunBack
        for _,entry in ipairs(self.weapon.parts)do entry.part.CFrame=frame*entry.offset end
        for _,display in ipairs({player.Character,model})do
            local roots=display:GetChildren();local worn=display:FindFirstChild("WornItems")
            if worn then for _,node in ipairs(worn:GetChildren())do table.insert(roots,node)end end
            for _,native in ipairs(roots)do
                local name=native:GetAttribute("WeaponName")
                if type(name)=="string"and self.gunNames[name:gsub("%s",""):lower()]then
                    if not self.suppressed[native]then self.suppressed[native]={value=native:GetAttribute("BloxCatalogVisualHidden")}end
                    native:SetAttribute("BloxCatalogVisualHidden",true);Preview.hideAppearance(native,self.hidden,true)
                end
            end
        end
    end
    function actor:releaseCharge(key)
        local guitar=driver.gun and self.guitarRequest
        if guitar and guitar.key==key then
            if not guitar.ready then guitar.ended=true;return true end
            if key=='X'then return false end -- X's fixed windup releases through guitarApi.
        end
        local request=driver.sanguine and driver.sanguineRequest
        if request and request.key==key and not request.ready then
            -- InputEnd can precede the deferred cast worker (or a yielding first-time FX require).
            -- Remember this edge even if the same key is pressed again before setup completes.
            request.ended=true;return true
        end
        return baseRelease(self,key)
    end
    function actor:attach(tool,metadata)
        self:detach();driver.gun=tool:GetAttribute("ItemId")==1238
        driver.sanguine=tool:GetAttribute("ItemId")==1108
        driver.sanguineReady=nil
        driver.label=driver.gun and "Skull Guitar"or driver.sanguine and "Sanguine Art"or "Godhuman"
        driver.keys.C=not driver.gun
        local definitions=require(storage.Modules.WeaponData)
        driver.definition=definitions[driver.gun and "SkullGuitar"or driver.sanguine and "sanguineart"or "godhuman"]
        if driver.gun then driver.definition=Combat.guitarDefinition(driver.definition)end
        if driver.sanguine then driver.definition=Combat.sanguineDefinition(driver.definition)end
        driver.gunNames={}
        for name,definition in pairs(definitions)do if type(name)=="string"and type(definition)=="table"and definition.WeaponType=="Gun"then driver.gunNames[name:gsub("%s",""):lower()]=true end end
        local weapon
        if driver.gun then weapon=Combat.guitarModel(gunSource());weapon.model.Name="BloxCatalogSkullGuitarVisual"end
        local ok,message=pcall(function()
            baseAttach(self,tool,metadata)
            driver.weapon=weapon
            run:BindToRenderStep(renderName,Enum.RenderPriority.Last.Value+2,function()
                if self.render and self.render.Parent then
                    local frame=Preview.displayFrame(player.Character,self.renderSource or player.Character)
                    if self.dashRoot and self.dashRoot.Parent then frame=self.dashRoot.CFrame end
                    Preview.place(self.render,self.renderRoot,driver:frame(self,frame))
                end
                if syncBody then syncBody()end
                driver:update(self)
            end)
        end)
        if not ok then self:detach();if weapon then weapon.model:Destroy()end;error(message)end
    end
    function actor:detach()
        run:UnbindFromRenderStep(renderName);baseDetach(self)
        driver.gunMotor=nil
        if driver.weapon then driver.weapon.model:Destroy();driver.weapon=nil end
        self.comboIndex=0;self.lastM1=-math.huge
    end
    function actor:cast(key,held)
        if not self.tool or self.tool.Parent~=player.Character or not driver.keys[key]then return false end
        local now=os.clock()
        if now<(self.busyUntil or 0)or now<(self.cooldowns[key]or 0)then return false end
        if driver.sanguine then Combat.stopSanguine(self)end
        local request
        if driver.gun then
            request={key=key,ready=key=='M1',held=held and self.inputHeld[key]==true,
                epoch=self.epoch,tool=self.tool,character=player.Character}
            if key~='M1'then self.guitarRequest=request end
        end
        if driver.sanguine then
            request={key=key,ready=key=="M1",held=held and self.inputHeld[key]==true}
            driver.sanguineRequest=request
        end
        local cooldown=Combat.cooldown(self.metadata,key,self.tool,player.Character,driver.gun and "Gun"or "Melee")
        self.durations[key]=cooldown;self.cooldowns[key]=now+cooldown
        self.tool:SetAttribute("BloxCatalogCombatError",nil)
        self.busyUntil=now+(key=="M1"and .3 or .7);self.activeUntil=now+1
        local epoch,tool=self.epoch,self.tool
        self:workVisual(function()
            if driver.gun and(not guitarCurrent(self,request)or key~='M1'and self.guitarRequest~=request)then return end
            if driver.sanguine and (self.epoch~=epoch or self.tool~=tool or tool.Parent~=player.Character
                or driver.sanguineRequest~=request)then return end
            local model,root=self:visual()
            self.aimRange=driver.gun and(key=='M1'and Combat.guitarConfig.speed*Combat.guitarConfig.lifetime or Combat.guitarConfig.zRange)or driver.sanguine and 120 or 60
            self.aimPlanar=not driver.gun and not driver.sanguine and key~='X'
            local goal=self:aimAt(player:GetMouse().Hit.Position,self.aimRange,self.aimPlanar)
            local humanoid=player.Character.Humanoid
            if driver.sanguine and not driver.sanguineReady then
                -- Client73 setup initializes the native Tentacle effect with no character target.
                driver:effect("Ghoul.Tentacle",{Root=nil});driver.sanguineReady=true
            end
            if key=="M1"then
                if driver.gun then
                    self:playVisual(driver.definition.Moveset.Shoot.AnimationId)
                    local backpack=player.PlayerGui:FindFirstChild("Backpack")
                    local hotbar=backpack and backpack:FindFirstChild("Hotbar")
                    local ui=storage.Controllers.UI
                    local mobile=ui:FindFirstChild("MobileUIController")
                    local hud=ui:FindFirstChild("HUD")
                    local reload=mobile or hud and hud:FindFirstChild("ContextButtons")
                    local modern=storage.Controllers:FindFirstChild('ToolBackpack')
                    modern=modern and modern:FindFirstChild('Cooldowns')
                    if modern then reload=modern end
                    if reload then Combat.guitarReload(hotbar and hotbar:FindFirstChild("Container"),self.tool,require(reload),cooldown)end
                    Combat.guitarShot(self,request,root,goal,player,guitarApi)
                elseif driver.sanguine then
                    Combat.sanguineM1(self,driver.definition,player.Character,
                        require(storage.Modules.FruitM1Speed).getWeaponCooldownScale(player.Character,"Melee"),emit,now)
                    require(storage.Util.CameraShaker):Shake(require(storage.Util.CameraShaker.Main).Presets.CombatBump)
                else
                    self.comboIndex=Sword.combo(self.comboIndex,now-self.lastM1);self.lastM1=now
                    local move=driver.definition.Moveset.Basic[self.comboIndex]
                    local track=self:playVisual(move.AnimationId)
                    local speed=Sword.attackSpeed(move,player.Character,require(storage.Modules.FruitM1Speed).getWeaponCooldownScale(player.Character,"Melee"))
                    track:AdjustSpeed(speed)
                    if track.Length>0 then
                        local length=track.Length/speed;self.busyUntil=now+length*.8;self.activeUntil=now+length+.15
                        self.durations.M1=length*.8;self.cooldowns.M1=self.busyUntil
                    end
                    require(storage.Util).Sound:Play(driver.definition.SwingSound,root)
                    require(storage.Util.CameraShaker):Shake(require(storage.Util.CameraShaker.Main).Presets.CombatBump)
                end
            elseif driver.gun then
                Combat.guitarSkill(self,request,root,player,guitarApi)
            elseif driver.sanguine then
                if driver.sanguineHold then driver.sanguineHold:close()end
                local movement=Combat.sanguineHold(player.Character,key,driver.sanguineBodyMover or require(storage.Util.BodyMover))
                driver.sanguineHold=movement
                movement:update(goal)
                Combat.sanguineSkill(self,key,held,emit,function(target,_,effect,complete)
                    local cast=self.sanguineCast
                    local thread=self:workVisual(function()
                        local running=coroutine.running()
                        local ok,message=xpcall(function()
                            if not cast:current()then return end
                            local physicalRoot=player.Character.HumanoidRootPart
                            local ray=require(storage.Util.Ray)
                            local function probe(origin,delta)
                                return ray(origin,delta,{workspace.Characters,workspace.Enemies})
                            end
                            if Combat.sanguineDashMotion(movement,physicalRoot,target,probe,
                                function()run.Stepped:Wait()end,os.clock,function()return cast:current()end,effect)then
                                require(storage.Util.ClampCharacterPhysics)(physicalRoot,300)
                                Preview.place(self.render,self.renderRoot,driver:frame(self,
                                    Preview.displayFrame(player.Character,self.renderSource or player.Character)))
                                complete()
                            end
                        end,debug.traceback)
                        cast.workers[running]=nil
                        if not ok then pcall(cast.close,cast);error(message)end
                    end)
                    if thread then cast.workers[thread]=true end
                end,function()
                    movement:close()
                    if driver.sanguineHold==movement then driver.sanguineHold=nil end
                end,function(name)return Combat.sanguinePlay(self,name)end)
                request.ready=true
                if request.ended or request.held and self.inputHeld[key]~=true then
                    local cast=self.sanguineCast
                    -- Queue after the held FX worker so even an early tap initializes the native
                    -- charge visuals before Holding becomes false. Never bind to a later press.
                    self:workVisual(function()
                        if driver.sanguineRequest==request and self.sanguineCast==cast and cast:current()then
                            self:releaseCharge(key)
                        end
                    end)
                end
            else
                local hold=Instance.new("BoolValue",self.tool);hold.Value=true;table.insert(self.holds,hold)
                local started=os.clock()
                self:playVisual("SuperhumanV2"..key,key=="X")
                emit("SuperhumanV2."..key,{Stage=1,Character=model,Root=root,Humanoid=humanoid,HoldValue=hold,ChargeTime=.4,MinHold=.3})
                self:chargeVisual(key,held,.3,function()
                    hold.Value=false
                    local target=self.aimGoal;local direction=(target-root.Position).Unit
                    if key=="X"then
                        if os.clock()-started>.5 then
                            self:playVisual("SuperhumanV2X")
                            emit("SuperhumanV2.X",{Stage=3,Character=model,CFrame=root.CFrame,Timestamp=require(storage.Util).MasterClock:GetTime(),ClapDelay=.2,HeldScale=math.clamp(os.clock()-started,0.5,1)})
                        else
                            self:playVisual("SuperhumanV2XTap")
                            local position=Instance.new("Vector3Value",self.tool);position.Value=root.Position;self.proxies[position]=true
                            emit("SuperhumanV2.X",{Stage=2,Character=model,CFrame=root.CFrame,Lifetime=.4,Distance=(target-root.Position).Magnitude,PositionObject=position,Timestamp=require(storage.Util).MasterClock:GetTime()})
                            self:deferVisual(.4,function()position.Value=target end)
                            self:deferVisual(2,function()position:Destroy();self.proxies[position]=nil end)
                        end
                    elseif key=="Z"then
                        self:playVisual("SuperhumanV2Z")
                        emit("SuperhumanV2.Z",{Stage=2,Character=model,Root=root,Humanoid=humanoid,Duration=.35,Timestamp=require(storage.Util).MasterClock:GetTime(),Velocity=direction*120})
                        driver:push(target,.35)
                    else
                        self:playVisual("SuperhumanV2C")
                        emit("SuperhumanV2.C",{Stage=2,Char=model,TargetPosition=target,Timestamp=require(storage.Util).MasterClock:GetTime(),TravelTime=.4})
                        driver:push(target,.4)
                    end
                    self:deferVisual(1,function()
                        local index=table.find(self.holds,hold);if index then table.remove(self.holds,index)end
                        hold:Destroy()
                    end)
                end)
            end
            self.tool:SetAttribute("BloxCatalogLastLocalSkill",key)
        end)
        return true
    end
    local close=actor.close
    function actor:close()close(self);archive:close();if retained then retained:Destroy()end end
    return actor
end
return Combat
