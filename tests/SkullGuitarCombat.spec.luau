return function(Combat)
    local fallback=Combat.guitarDefinition(nil)
    assert(fallback.Moveset.Shoot.AnimationId=='rbxassetid://80658570637808'and fallback.Moveset.OffensiveIdle.AnimationId=='rbxassetid://130371931911016','Unstreamed/new accounts keep the captured native hold and shooting clips')
    local native={Moveset={Shoot={AnimationId='rbxassetid://123 ',SpeedMult=1.2}}}
    local definition=Combat.guitarDefinition(native)
    assert(definition.Moveset.Shoot.AnimationId=='rbxassetid://123'and definition.Moveset.Shoot.SpeedMult==1.2
        and native.Moveset.Shoot.AnimationId=='rbxassetid://123 ','Prefer native clips without mutating streamed WeaponData')
    local radialTool=Instance.new('Tool',workspace.CurrentCamera);radialTool.Name='Skull Guitar'
    local radialCalls=0
    local radial={read=function()end,set=function(name,alpha,duration,text)
        radialCalls+=1;assert(name=='Skull Guitar'and alpha==1 and duration==1.55 and text==nil)
    end}
    assert(Combat.guitarReload(nil,radialTool,radial,1.5)and radialCalls==0,'Modern radial cooldown does not depend on obsolete ItemName attributes or block projectile setup')
    task.wait();assert(radialCalls==1,'Drive the actual ToolBackpack cooldown API once per accepted shot')
    radialTool:Destroy()
    local parent=Instance.new('Folder',workspace.CurrentCamera)
    local character=Instance.new('Model',parent)
    local root=Instance.new('Part',character);root.Name='HumanoidRootPart';root.Anchored=true
    local humanoid=Instance.new('Humanoid',character)
    local tool=Instance.new('Tool',character);tool.RequiresHandle=false;tool.Name='Skull Guitar';tool:SetAttribute('ItemId',1238)
    local player={Character=character,PlayerGui=Instance.new('Folder',parent),GetMouse=function()return {Hit=CFrame.new(40,80,-100)}end}
    local now,timers,effects,played=0,{},{},{}
    local actor={tool=tool,epoch=1,proxies={},inputHeld={},cooldowns={},durations={Z=10.5,X=13.5}}
    local function advance(untilTime)
        while true do
            table.sort(timers,function(a,b)return a.at<b.at or a.at==b.at and a.index<b.index end)
            if not timers[1]or timers[1].at>untilTime then break end
            local task=table.remove(timers,1);now=math.max(now,task.at);task.run()
        end
        now=math.max(now,untilTime)
    end
    local serial=0
    function actor:deferVisual(delay,callback)serial+=1;table.insert(timers,{at=now+delay,index=serial,run=callback})end
    function actor:workVisual(callback)return callback()end
    function actor:playVisual(name,looped)
        table.insert(played,{name=name,looped=looped});return {Priority=Enum.AnimationPriority.Core}
    end
    local function forcedRelease(key)
        local charge=actor.charge;if not charge or charge.key~=key then return false end
        actor.charge=nil;actor.cooldowns[key]=now+actor.durations[key];charge.release();return true
    end
    function actor:releaseCharge(key)
        local request=self.guitarRequest
        if request and request.key==key and not request.ready then request.ended=true;return true end
        if key=='X'then return false end
        return forcedRelease(key)
    end
    function actor:chargeVisual(key,held,delay,release)
        self.charge={key=key,release=release};self.cooldowns[key]=math.huge
        if not held then self:deferVisual(delay,function()self:releaseCharge(key)end)end
    end
    local ray=function()end
    local api={projectileParent=parent,clock=function()return now end,
        effect=function(path,payload)table.insert(effects,{path=path,payload=payload,at=now})end,
        waitStep=function()now+=.1;return .1 end,
        raycast=function(origin,delta)return ray(origin,delta)end,release=forcedRelease}
    local function request(key,held)
        local value={key=key,epoch=actor.epoch,tool=tool,character=character,held=held}
        if key~='M1'then actor.guitarRequest=value end
        return value
    end
    local function reset()
        timers={};effects={};played={};now=0;actor.charge=nil;actor.guitarRequest=nil;actor.epoch+=1
        actor.inputHeld={};actor.cooldowns={};actor.busyUntil=0
        for part in pairs(actor.proxies)do part:Destroy()end;table.clear(actor.proxies)
        ray=function()end
    end
    local config=Combat.guitarConfig
    assert(config.speed==300 and config.lifetime==3 and config.charge==.1 and config.impactDelay==.15)
    assert(config.zDiameter==24 and config.zExtend==1 and config.zDissipate==2 and config.xCharge==.7 and config.xDuration==5)
    local stepCount,listenerFired=0,false
    ray=function(origin,delta)
        stepCount+=1
        if stepCount>1 then assert(math.abs(delta.Magnitude-30)<.001,'Projectile speed is 300 studs/second')end
        if stepCount==3 then return {Position=origin+delta*.5}end
    end
    api.effect=function(path,payload)
        table.insert(effects,{path=path,payload=payload,at=now})
        if path=='SoulGuitar.LeftClick'then
            payload.projectilePart:GetAttributeChangedSignal('Fired'):Connect(function()listenerFired=true end)
        end
    end
    local shot=Combat.guitarShot(actor,request('M1'),root,Vector3.new(0,40,-100),player,api)
    assert(not shot:GetAttribute('Fired')and math.abs((shot.Position-root.Position).Magnitude-5)<.001)
    advance(.099);assert(not shot:GetAttribute('Fired'),'Wait the native charge before firing')
    advance(.1);task.wait();assert(listenerFired and effects[2].path=='SoulGuitar.LeftClickImpact')
    assert(effects[2].payload.hitPos.Y>0,'M1 aiming must preserve elevation')
    assert(shot.Parent,'Keep the native projectile for the impact destroy delay');advance(1);assert(not shot.Parent)
    reset();local distance=0
    ray=function(_,delta)if delta.Magnitude>5.01 then distance+=delta.Magnitude end end
    shot=Combat.guitarShot(actor,request('M1'),root,Vector3.new(0,0,-100),player,api)
    advance(.1);assert(not shot.Parent and math.abs(distance-900)<.001 and #effects==1,'A miss expires after 3 seconds without a fake impact')
    reset();shot=Combat.guitarShot(actor,request('M1'),root,Vector3.new(0,0,-100),player,api)
    actor.epoch+=1;advance(.1);assert(not shot.Parent and #effects==1,'Unequipping cancels pending shots before Fired')
    reset();api.effect=function()error('fixture load failure')end
    assert(not pcall(Combat.guitarShot,actor,request('M1'),root,Vector3.new(0,0,-10),player,api)and not next(actor.proxies),'FX initialization failures must not leak a projectile')
    api.effect=function(path,payload)table.insert(effects,{path=path,payload=payload,at=now})end
    reset();actor.aimGoal=Vector3.new(30,100,-100)
    local z=request('Z',true);z.ended=true
    assert(Combat.guitarSkill(actor,z,root,player,api))
    assert(z.released and not actor.charge and effects[1].path=='SoulGuitar.Z','An input-end before worker setup still releases Z once')
    local payload=effects[1].payload
    assert(math.abs((payload.goalPos-payload.origin).Magnitude-1000)<.001 and payload.goalPos.Y>0)
    assert(payload.beamDiameter==24 and payload.beamDissipateAfter==2 and payload.beamExtendsForTime==1)
    reset();actor.inputHeld.X=true;actor.aimGoal=Vector3.new(500,0,500)
    ray=function()return {Position=Vector3.new(0,-3,0)}end
    local x=request('X',true);assert(Combat.guitarSkill(actor,x,root,player,api))
    assert(not actor:releaseCharge('X')and #effects==1,'X input-end cannot shorten the fixed windup')
    advance(.69);assert(#effects==1);advance(.7)
    assert(x.released and #effects==2 and effects[2].path=='SoulGuitar.XBeam'and effects[2].payload.lastsFor==5)
    assert(effects[2].payload.origin==Vector3.new(0,-3,0),'X is centered on the caster ground, not the cursor')
    assert(played[#played].name=='GuitarXCharge');advance(1);assert(played[#played].name=='GuitarXFire','Match the native one-second animation transition')
    assert(actor.cooldowns.X<math.huge and actor.busyUntil>=6,'Keep release cooldown and active lifetime finite')
    reset();x=request('X',true);Combat.guitarSkill(actor,x,root,player,api);actor.epoch+=1;advance(2)
    assert(#effects==1,'Unequipping during X windup must not fire a later beam')
    reset();api.effect=function()error('fixture native FX failure')end
    assert(not pcall(Combat.guitarSkill,actor,request('X',true),root,player,api))
    assert(not actor.charge and not actor.guitarRequest and actor.cooldowns.X<math.huge,'Failed charge FX cannot leave an infinite input lock')
    -- Exercise the actual driver input-end path before its deferred cast worker runs.
    local actual=Combat.new(player,function()return character end,nil,nil,{close=function()end})
    local driver=actual.driver;driver.gun=true;driver.definition={Moveset={Shoot={AnimationId='rbxassetid://1'}}}
    actual.tool=tool;actual.metadata=Combat.combat(1238);actual.render=character;actual.renderRoot=root
    local queue,actualFx={},{ }
    function actual:visual()return character,root end
    function actual:aimAt(goal,range,planar)assert(not planar and range==1000);self.aimGoal=goal;return goal end
    function actual:playVisual()return {}end
    function actual:workVisual(callback)table.insert(queue,callback)end
    function actual:deferVisual()end
    function actual:chargeVisual(key,_,_,release)self.charge={key=key,release=release};self.cooldowns[key]=math.huge end
    function driver:effect(path,payload)table.insert(actualFx,{path=path,payload=payload})end
    actual.inputHeld.Z=true;assert(actual:cast('Z',true));assert(actual:releaseCharge('Z'));actual.inputHeld.Z=nil
    while #queue>0 do table.remove(queue,1)()end
    assert(#actualFx==1 and actualFx[1].path=='SoulGuitar.Z'and not actual.charge,'Fast Z input must reach the real driver release path')
    actual.render=nil;actual.renderRoot=nil;actual:close()
    parent:Destroy();return true
end
