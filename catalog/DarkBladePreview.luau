local KitsunePreview = require(script.Parent.KitsunePreview)
local Preview=KitsunePreview
local NativeWeaponPoses = require(script.Parent.NativeWeaponPoses)
local Sword={keys={M1=true,Z=true,X=true}}
function Sword.supports(id)return id==1250 or id==1239 or id==1190 end
function Sword.icon()
    return {icon="rbxassetid://126465832526701",iconRectOffset={153,457},iconRectSize={150,150}}
end
function Sword.combo(previous,elapsed)return elapsed>.75 and 1 or previous%4+1 end
function Sword.attackSpeed(move,character,cooldownScale)
    return (move.SpeedMult or 1)*(character:GetAttribute("AttackSpeedMultiplier")or 1)/cooldownScale
end
function Sword.trails(model,enabled,captured,clearOnStop)
    local count=0
    for _,node in ipairs(captured or model:GetDescendants())do if node:IsA("Trail")and node.Parent and (captured or node.Parent.Name=="Handle")then
        if not enabled and clearOnStop~=false then node:Clear()end
        node.Enabled=enabled;count+=1
    end end
    return count
end
function Sword.swingFX(actor,weapon,definition,move,combo,track)
    -- CombatUtil.ToggleLoadMovesetAnims gives every basic sword attack Action.
    track.Priority=Enum.AnimationPriority.Action
    actor.swingId=(actor.swingId or 0)+1;local swing=actor.swingId
    -- CombatUtil.AttackStart enables CDK's original blade trails, not a separate slash module.
    Sword.trails(weapon.model,true,weapon.m1Trails)
    actor:deferVisual(combo==4 and math.max(.1,track.Length/(move.SpeedMult or 1)*.7)or .75,function()
        if actor.swingId==swing then Sword.trails(weapon.model,false,weapon.m1Trails,weapon.m1Trails==nil)end
    end)
    actor:deferVisual(definition.VFXDelay or move.VFXDelay or .25,function()
        for _,node in ipairs(weapon.model:GetDescendants())do
            if node:IsA("ParticleEmitter")and node.Name=="HitEffect"then node:Emit(node:GetAttribute("EmitCount")or 1)end
        end
    end)
end
function Sword.cancelRequest(actor)
    local request=actor.swordRequest
    if request and request.motion then request.motion:close();request.motion=nil end
    if request and not request.released then
        if actor.charge and actor.charge.key==request.key then actor.charge=nil end
        local hold=request.hold
        if hold then
            hold.Value=false;hold:Destroy()
            if actor.swordHold==hold then actor.swordHold=nil end
            local index=actor.holds and table.find(actor.holds,hold);if index then table.remove(actor.holds,index)end
        end
    end
    actor.swordRequest=nil
end
function Sword.beginRequest(actor,key,clock)
    Sword.cancelRequest(actor)
    if key=="M1"then return end
    local request={key=key,ready=false,ended=false,clock=clock or os.clock}
    actor.swordRequest=request
    return request
end
function Sword.releaseRequested(actor,key,baseRelease)
    local request=actor.swordRequest
    if not request or request.key~=key then return baseRelease(actor,key)end
    if request.released then return false end
    if not request.ended then request.endedAt=request.clock()end
    request.ended=true
    if not request.ready then return true end
    local remaining=request.releaseAt-request.clock()
    if remaining>0 then
        if not request.pending then
            request.pending=true
            actor:deferVisual(remaining,function()
                if actor.swordRequest==request then request.pending=nil;actor:releaseCharge(key)end
            end)
        end
        return true
    end
    request.released=true
    return baseRelease(actor,key)
end
function Sword.readyRequest(actor,request,minHold)
    if not request or actor.swordRequest~=request or request.ready then return false end
    if not actor.charge then actor.swordRequest=nil;return true end
    request.ready=true;request.releaseAt=request.clock()+(minHold or 0)
    if request.ended then
        -- Let queued charge FX start before their hold flag is released.
        actor:deferVisual(0,function()
            if actor.swordRequest==request then actor:releaseCharge(request.key)end
        end)
    end
    return true
end
function Sword.hasAura(character)return character and character:FindFirstChild("HasBuso")~=nil end
function Sword.grip(body,native,stage)
    if native then return native end
    if stage==2 or stage==3 then
        return CFrame.new(table.unpack(NativeWeaponPoses["Dark Blade"].Equipped.Right))
    end
    local attachment=body:FindFirstChild("RightGripAttachment")
    local base=attachment and attachment.CFrame or CFrame.new(0,-body.Size.Y/2,0)*CFrame.Angles(-math.pi/2,0,0)
    return base
end
function Sword.backPose(body,centerToHandle)
    local attachment=body:FindFirstChild("BodyBackAttachment")
    local back=attachment and attachment.Position or Vector3.new(0,0,body.Size.Z/2)
    -- shortcut: back-attachment fallback until the native unequipped dummy is streamed.
    return CFrame.new(back+Vector3.new(0,-body.Size.Y*.25,.12))*CFrame.Angles(0,0,math.rad(120))*CFrame.Angles(0,math.pi,0)*centerToHandle
end
function Sword.groupPose(poses,held,group)
    local phase=poses and poses[held and "Equipped"or "Unequipped"]
    return phase and phase[group]
end
function Sword.endpoint(frame,point,distance,planar)
    local near=Preview.aim(frame,point,distance,planar)
    return frame.Position+(near-frame.Position).Unit*distance
end
function Sword.slicePath(stage,origin,goal)
    if stage==3 then return origin,goal end
    return goal,goal+(goal-origin).Unit
end
function Sword.setHeld(weapon,held)
    for _,entry in ipairs(weapon.parts)do
        if entry.hidden then
            entry.part.Transparency=held and 1 or 0
        end
    end
    if not held then Sword.trails(weapon.model,false,weapon.m1Trails)end
end
function Sword.auraColor(stage,color,character,shadow,world)
    local function sample(node)
        if not node:IsA("BasePart")or not node.Name:match("_BusoLayer[12]$")then return end
        local weld=node:FindFirstChild("InvertedWeld")
        local source=weld and weld:IsA("JointInstance")and weld.Part0 or node
        if source and (source:GetAttribute("Rainbow")or source:GetAttribute("FadeTo")or typeof(source:GetAttribute("Colored"))=="Color3")then return source.Color end
    end
    -- Native layers live under Humanoid; some Layer2 proxies move to _WorldOrigin.
    for _,node in ipairs(character and character:GetDescendants()or {})do
        local current=sample(node);if current then return current end
    end
    world=world or workspace:FindFirstChild("_WorldOrigin")
    for _,node in ipairs(character and world and world:GetChildren()or {})do
        local weld=node:FindFirstChild("InvertedWeld")
        if weld and weld:IsA("JointInstance")and
            (weld.Part0 and weld.Part0:IsDescendantOf(character)or weld.Part1 and weld.Part1:IsDescendantOf(character))then
            local current=sample(node);if current then return current end
        end
    end
    for _,node in ipairs(shadow and shadow~=character and shadow:GetDescendants()or {})do
        local current=sample(node);if current then return current end
    end
    return color
end
function Sword.attachmentBody(display,itemId,held,group)
    local name=held and ({Left="LeftHand",Right="RightHand",Head="Head"})[group]
        or (itemId==1239 and "LowerTorso"or "UpperTorso")
    local alias=held and ({Left="Left Arm",Right="Right Arm",Head="Head"})[group]or "Torso"
    return name and display:FindFirstChild(name)or alias and display:FindFirstChild(alias)
end
Sword.dualSkills={
    Z={minHold=.15,maxHold=2,holdDelay=.17,holdPosition=.22,releaseSpeed=3,distance=240,life=1,swingDelay=.05},
    X={holdDelay=.25,holdPosition=.3,releaseDelay=.1,releasePosition=.4,releaseSpeed=1.6,distance=175,chargeTime=.8,chargedBoost=250,distMult=.00075},
}
function Sword.dualAim(frame,point)
    if point.Y<frame.Y-2 then point+=Vector3.yAxis*4 end
    return (point-frame.Position).Magnitude>.001 and point or frame.Position+frame.LookVector
end
function Sword.dualDash(frame,point,elapsed,cast)
    local timing=Sword.dualSkills.X
    -- shortcut: only tap/full-charge range was captured; replace the threshold when an intermediate native server trace is available.
    local charged=elapsed>=timing.holdDelay+timing.chargeTime
    local distance=timing.distance+(charged and timing.chargedBoost or 0)
    local aim=Sword.dualAim(frame,point)
    local direction=(aim-frame.Position).Unit
    local hit=cast and cast(frame.Position,direction*distance)
    if hit then distance=math.clamp(hit.Distance,0,distance)end
    return CFrame.lookAt(frame.Position,frame.Position+direction),distance,math.max(.15,distance*timing.distMult)
end
function Sword.dualMotion(character,aim,BodyMover,valid)
    local root=assert(character:FindFirstChild("HumanoidRootPart"))
    local humanoid=assert(character:FindFirstChildOfClass("Humanoid"))
    local original=humanoid.AutoRotate;humanoid.AutoRotate=false
    local scope={};local gyro,position
    function scope:close()
        if self.closed then return end;self.closed=true
        if self.connection then self.connection:Disconnect()end
        if position then position:Destroy();position=nil end
        if self.hover then self.hover:Destroy();self.hover=nil end
        if gyro then gyro:Destroy()end
        if humanoid.Parent then humanoid.AutoRotate=original end
    end
    function scope:release()
        if position then position:Destroy();position=nil end
        self.hover=BodyMover.new(character):Create("BodyVelocity",{Duration=4,Velocity=Vector3.new(0,.01,0)})
    end
    function scope:dash(goal,duration)
        self.origin=root.CFrame;self.goal=goal;self.started=os.clock();self.duration=duration
    end
    local ok,message=pcall(function()
    gyro=BodyMover.new(character):Create("BodyGyro",{CFrame=CFrame.lookAt(root.Position,Sword.dualAim(root.CFrame,aim()))})
    position=BodyMover.new(character):Create("BodyPosition",{Position=(CFrame.lookAt(root.Position,Sword.dualAim(root.CFrame,aim()))*CFrame.new(0,4,5)).Position})
    scope.connection=game.RunService.PreSimulation:Connect(function()
        if not root.Parent or not humanoid.Parent or valid and not valid()then scope:close();return end
        gyro:Set(CFrame.lookAt(root.Position,Sword.dualAim(root.CFrame,aim())))
        if scope.goal then
            if root.Anchored then scope:close();return end
            local alpha=math.clamp((os.clock()-scope.started)/scope.duration,0,1)
            root.CFrame=scope.origin:Lerp(scope.goal,math.sin(alpha*math.pi/2));root.AssemblyLinearVelocity=Vector3.zero
            if alpha>=1 then scope:close()end
        end
    end)
    end)
    if not ok then scope:close();error(message)end
    return scope
end
function Sword.dualHold(actor,track,holding,timing)
    track.Priority=Enum.AnimationPriority.Action
    actor:deferVisual(timing.holdDelay,function()
        if actor.activeTrack==track and holding.Parent and holding.Value then track.TimePosition=timing.holdPosition;track:AdjustSpeed(0)end
    end)
    return function()
        local function release()
            if actor.activeTrack~=track then return end
            if timing.releasePosition then track.TimePosition=timing.releasePosition end
            track:AdjustSpeed(timing.releaseSpeed)
        end
        if timing.releaseDelay then actor:deferVisual(timing.releaseDelay,release)else release()end
    end
end
-- client74 Character.Animate.calculatePlayAnimation: the player Dark Blade branch
-- uses this same profile for every stage. Running/walking comes from the live
-- player tracks (Global.Running), not the preview body's velocity or NPC names.
local playerDarkBlade={idle="rbxassetid://15012018860",walk="rbxassetid://15012020029",run="rbxassetid://15012021154"}
local playerGroundNames={idle="idle",IdleAnim="idle",idleDarkBlade="idle",walk="walk",WalkAnim="walk",walkDarkBlade="walk",walkHover="walk",run="run",RunAnim="run",runDarkBlade="run",runHover="run"}
local playerGroundIds={
    ["507766388"]="idle",["507766666"]="idle",["507766951"]="idle",
    ["9802959564"]="walk",["9884584522"]="run",
    ["15012018860"]="idle",["15012020029"]="walk",["15012021154"]="run",
}
function Sword.playerDarkBladeAnimation(track)
    -- Preserve race idle, emotes, jump/fall, dash, toolnone and other player layers.
    local name=playerGroundNames[track.Name]or playerGroundNames[track.Animation.Name]
        or playerGroundIds[track.Animation.AnimationId:match("%d+")]
    if name then return playerDarkBlade[name],1 end
end
function Sword.motion(source,target,definition,replace)
    local self={target=target,source=source,tracks={}}
    local excluded={}
    local function id(animation)return animation.AnimationId:match("%d+")or animation.AnimationId end
    for _,move in ipairs(definition.Moveset.Basic)do excluded[id(move)]=true end
    local actions=definition.Moveset.Actions or {}
    for _,move in pairs(actions)do if move.AnimationId then excluded[id(move)]=true end end
    local idle=definition.Moveset.Idle or actions.Idle
    local holdId=idle and id(idle)
    local function remove(entry)
        pcall(entry.track.Stop,entry.track,0);entry.track:Destroy();entry.animation:Destroy()
    end
    function self:sync()
        local seen,requests,override={},{},0;self.hold=nil
        for _,track in ipairs(source:GetPlayingAnimationTracks())do
            local clipId=id(track.Animation)
            if clipId==holdId then self.hold=track
            elseif not excluded[clipId]then
                local animationId,speed
                if replace then animationId,speed=replace(track)end
                local key=animationId or track
                local request=requests[key]
                if request then
                    request.weight=math.clamp(request.weight+track.WeightCurrent,0,1)
                    if track.WeightCurrent>request.track.WeightCurrent then request.track=track end
                else requests[key]={track=track,animationId=animationId,speed=speed,weight=track.WeightCurrent}end
                if track.Priority~=Enum.AnimationPriority.Core and track.Priority.Value>=Enum.AnimationPriority.Action.Value then override=math.max(override,track.WeightCurrent)end
            end
        end
        for key,request in pairs(requests)do
                local track=request.track
                seen[key]=true
                local entry=self.tracks[key]
                if not entry then
                    local animation=track.Animation:Clone()
                    if request.animationId then animation.AnimationId=request.animationId end
                    local ok,copy=pcall(target.LoadAnimation,target,animation)
                    if not ok then animation:Destroy();error(copy)end
                    entry={track=copy,animation=animation};self.tracks[key]=entry
                end
                local copy=entry.track;copy.Priority=track.Priority;copy.Looped=track.Looped
                local speed=request.speed or track.Speed
                if not copy.IsPlaying then copy:Play(0,request.weight,speed)
                else copy:AdjustWeight(request.weight,0);copy:AdjustSpeed(speed)end
                -- Different locomotion assets have different cycle lengths. Keep the
                -- player profile's own clock; synchronize phase only for identical clips.
                if (not request.animationId or id(track.Animation)==id(entry.animation))and math.abs(copy.TimePosition-track.TimePosition)>.03 then copy.TimePosition=track.TimePosition end
        end
        for track,entry in pairs(self.tracks)do if not seen[track]then remove(entry);self.tracks[track]=nil end end
        return math.clamp(self.hold and self.hold.WeightCurrent or 1-override,0,1)
    end
    function self:close()
        for _,entry in pairs(self.tracks)do remove(entry)end;table.clear(self.tracks)
    end
    return self
end
function Sword.combat(native)
    if type(native)=="table"and native.Lvl and native.Cooldown and native.Cost and native.Cap then return native end
    -- shortcut: unloaded legacy movesets use local preview timings; prefer streamed data when available.
    return {Lvl={Z=1,X=50},Cooldown={Z=8.5/1.5,X=13/1.5},Cost={Z=20,X=40},Cap=600}
end
function Sword.cooldown(metadata,key,tool,character)
    local base=metadata.Cooldown[key];if type(base)=="function"then base=base(tool)end
    assert(type(base)=="number"and base>=0 and base<math.huge,"Missing Dark Blade cooldown")
    local reduction=(character:GetAttribute("SwordCooldown")or 0)+(character:GetAttribute("AllCooldown")or 0)
        +(character:GetAttribute("Sword"..key.."Cooldown")or 0)
    return base*1.5*(tool:GetAttribute("Cooldown"..key)or 1)*math.clamp(1-reduction,0,1)
end
function Sword.model(source,itemId)
    assert(source and #source:GetDescendants()<=512,"Invalid Dark Blade display model")
    assert(source:FindFirstChild("Right")and source.Right:FindFirstChild("Handle"),"Dark Blade grip unavailable")
    local model=source:Clone();local right=model:FindFirstChild("Right")
    local handle=right and right:FindFirstChild("Handle")
    assert(handle and handle:IsA("BasePart"),"Dark Blade grip unavailable")
    local bounds=source:GetBoundingBox()
    local weapon={model=model,parts={},centerToHandle=CFrame.new(-bounds.Position)*source.Right.Handle.CFrame}
    model.Name="BloxCatalogDarkBladeVisual";model:SetAttribute("BloxCatalogOwned",true)
    local nodes=model:GetDescendants();table.insert(nodes,model)
    for _,node in ipairs(nodes)do
        local blade=node:IsA("BasePart")and (game.CollectionService:HasTag(node,"Blade")or node.Name:lower():match("^blade")~=nil)
        for _,tag in ipairs(game.CollectionService:GetTags(node))do game.CollectionService:RemoveTag(node,tag)end
        if node:IsA("LuaSourceContainer")or node:IsA("RemoteEvent")or node:IsA("RemoteFunction")or node:IsA("UnreliableRemoteEvent")then node:Destroy()
        elseif node:IsA("BasePart")then
            node.Anchored=true;node.CanCollide=false;node.CanTouch=false;node.CanQuery=false
            local hidden=node.Name=="Hidden"or node:FindFirstAncestor("Hidden")~=nil
            if hidden then node.Transparency=1 end
            local motor
            for _,joint in ipairs(node:GetChildren())do if joint:IsA("Motor6D")and joint.Part1==node and joint.Part0 and joint.Part0:IsDescendantOf(model)then motor=joint;break end end
            local group=node;while group.Parent and group.Parent~=model do group=group.Parent end
            local groupHandle=group:FindFirstChild("Handle")or handle
            table.insert(weapon.parts,{part=node,group=group.Name,groupOffset=groupHandle.CFrame:ToObjectSpace(node.CFrame),offset=handle.CFrame:ToObjectSpace(node.CFrame),motor=motor,blade=blade,hidden=hidden,
                groupRootOffset=motor and groupHandle.CFrame:ToObjectSpace(motor.Part0.CFrame),rootOffset=motor and handle.CFrame:ToObjectSpace(motor.Part0.CFrame)})
        end
    end
    if itemId==1239 then
        -- Capture before aura creation so swing cleanup cannot disable added aura trails.
        weapon.m1Trails={}
        for _,node in ipairs(model:GetDescendants())do if node:IsA("Trail")then table.insert(weapon.m1Trails,node)end end
    end
    return weapon
end
function Sword.new(player,sourceFor,prepare,notify,syncBody)
    local storage=game.ReplicatedStorage
    local run=game:GetService("RunService")
    local renderName="BloxCatalogDarkBlade_"..game:GetService("HttpService"):GenerateGUID(false)
    local driver={label="Dark Blade",keys=Sword.keys,effects={},hidden={},suppressed={},ownedRender=true}
    local actor=Preview.new(player,sourceFor,notify,driver)
    local attach,detach,baseRelease,baseAim=actor.attach,actor.detach,actor.releaseCharge,actor.aimAt
    function actor:aimAt(point,range,planar)
        if driver.itemId~=1239 or not self.swordRequest or self.swordRequest.key~="X"then return baseAim(self,point,range,planar)end
        local root=self.renderRoot;point=Sword.dualAim(root.CFrame,point)
        self.aimGoal=point;self.aimYaw=Preview.facing(root.CFrame,point).Rotation
        self.tool:SetAttribute("BloxCatalogAimGoal",point)
        return point
    end
    function actor:releaseCharge(key)return Sword.releaseRequested(self,key,baseRelease)end
    function driver:animation(name)return name end
    function driver:updateUI()end
    function driver:frame(a,frame)
        if a.activeTrack and a.activeTrack.Looped or self.itemId==1250 and not a.charge and os.clock()>=(a.busyUntil or 0)
            and (not a.activeTrack or not a.activeTrack.IsPlaying)then a.aimYaw=nil end
        return frame
    end
    function driver:clearAura()
        if self.auraCleanup then self.auraCleanup();self.auraCleanup=nil end
        for _,node in ipairs(self.auraNodes or {})do if node.Parent then node:Destroy()end end
        self.auraNodes=nil;self.auraState=nil
        self.auraRecolor=nil
    end
    function driver:stop(a)
        Sword.cancelRequest(a)
        if self.unwatch then self.unwatch();self.unwatch=nil;self.followDisplay=nil end
        if self.motion then self.motion:close();self.motion=nil end
        self:clearAura()
        if a.tool then a.tool:SetAttribute("BloxCatalogAuraActive",false)end
        if self.weapon then Sword.trails(self.weapon.model,false,self.weapon.m1Trails)end
    end
    function driver:aura(a,held)
        local character=player.Character
        local enabled=held and Sword.hasAura(character)
        local value=player:FindFirstChild("BusoColor")
        local selected=value and value.Value or Color3.new()
        local color=enabled and Sword.auraColor(self.stage,selected,character,a.renderSource or sourceFor())or selected
        local enchant=a.tool:GetAttribute("Enchant")or self.weapon.model:GetAttribute("Enchant")or "Base"
        local disabled=self.weapon.model:GetAttribute("DisableBusoAura")==true
        local state=enabled and tostring(selected)..tostring(enchant)..tostring(disabled)or "off"
        if self.auraState==state then
            if self.auraRecolor then self.auraRecolor.Value=color end
            a.tool:SetAttribute("BloxCatalogAuraColor",color)
            return
        end
        self:clearAura();self.auraState=state
        a.tool:SetAttribute("BloxCatalogAuraActive",false)
        if not enabled then return end
        local before={};for _,node in ipairs(self.weapon.model:GetDescendants())do before[node]=true end
        for _,entry in ipairs(self.weapon.parts)do if entry.blade then game.CollectionService:AddTag(entry.part,"Blade")end end
        local ok,cleanup,recolor=pcall(function()
            local scripts=player:FindFirstChild("PlayerScripts");local visuals=scripts and scripts:FindFirstChild("AuraVisuals")
            return require(assert(visuals and visuals:FindFirstChild("AuraifyWeapon"),"Native haki visuals unavailable"))(self.weapon.model,color,enchant,disabled)
        end)
        for _,entry in ipairs(self.weapon.parts)do if entry.blade then game.CollectionService:RemoveTag(entry.part,"Blade")end end
        self.auraNodes={}
        for _,node in ipairs(self.weapon.model:GetDescendants())do if not before[node]then
            table.insert(self.auraNodes,node)
            if node:IsA("BasePart")then node.CanCollide=false;node.CanTouch=false;node.CanQuery=false end
        end end
        if ok then self.auraCleanup=cleanup;self.auraRecolor=recolor;a.tool:SetAttribute("BloxCatalogAuraError",nil)
        else a.tool:SetAttribute("BloxCatalogAuraError",tostring(cleanup))end
        a.tool:SetAttribute("BloxCatalogAuraActive",ok);a.tool:SetAttribute("BloxCatalogAuraColor",color)
    end
    function driver:update(a)
        if not self.weapon then return end
        if not a.tool or not a.tool.Parent then self.weapon.model.Parent=nil;return end
        local held=a.tool.Parent==player.Character
        self.weapon.model.Parent=workspace.CurrentCamera
        if self.held~=held then
            self.held=held;Sword.setHeld(self.weapon,held)
            local sequence=self.definition.EquipAnimation[held and "Equip"or "Unequip"]
            for _,step in ipairs(sequence.AnimationSequence)do if step.Animate then step.Animate(self.weapon.model)end end
        end
        if held then
            if not a.render then a:visual()end
            if self.itemId==1239 or self.itemId==1250 then
                local source=player.Character.Humanoid:FindFirstChildOfClass("Animator")
                if self.motion and (self.motion.target~=a.animator or self.motion.source~=source)then self.motion:close();self.motion=nil end
                if not self.motion and source then
                    for name,entry in pairs(a.tracks)do if name:match("^base%d*$")then
                        entry.track:Stop(0);entry.track:Destroy();entry.animation:Destroy();a.tracks[name]=nil
                    end end
                    self.motion=Sword.motion(source,a.animator,self.definition,self.itemId==1250 and Sword.playerDarkBladeAnimation or nil)
                end
                self.holdWeight=self.motion and self.motion:sync()or 1
            end
            if self.itemId==1250 then
                a.activeUntil=math.huge
            elseif not a.charge and os.clock()>=(a.busyUntil or 0)and (not a.activeTrack or not a.activeTrack.IsPlaying or a.activeTrack.Looped or os.clock()>(a.activeUntil or 0))then
                local name=self.definition.Moveset.Actions.Idle.AnimationId
                if a.idleName~=name or not a.activeTrack or not a.activeTrack.IsPlaying or not a.activeTrack.Looped then a.idleName=name;a:playVisual(name,true)end
                if self.itemId==1239 and a.activeTrack then
                    local native=self.motion and self.motion.hold
                    a.activeTrack.Priority=native and native.Priority or Enum.AnimationPriority.Idle
                    a.activeTrack:AdjustWeight(self.holdWeight or 1,0)
                    a.activeTrack:AdjustSpeed(native and native.Speed or 1)
                    if native and math.abs(a.activeTrack.TimePosition-native.TimePosition)>.03 then a.activeTrack.TimePosition=native.TimePosition end
                end
                a.activeUntil=math.huge
            end
        elseif self.motion then
            self.motion:close();self.motion=nil
        end
        local display=a.render or sourceFor()or player.Character
        if not held then display=Preview.activeVisual(display)end
        local head=display and display:FindFirstChild("Head")
        if not held and head and head.LocalTransparencyModifier>=.99 then self.weapon.model.Parent=nil;return end
        local body=display and display:FindFirstChild(held and "RightHand"or "UpperTorso")
            or display and display:FindFirstChild(held and "Right Arm"or "Torso")
        if not body then self.weapon.model.Parent=nil;return end
        for _,model in ipairs({player.Character,display})do if model then
            local roots=model:GetChildren();local worn=model:FindFirstChild("WornItems")
            if worn then for _,node in ipairs(worn:GetChildren())do table.insert(roots,node)end end
            for _,node in ipairs(roots)do
                local name=node:GetAttribute("WeaponName")
                local definition=type(name)=="string"and self.definitions[name:gsub("%s",""):lower()]
                if definition and definition.WeaponType=="Sword"or self.replaced[name]then
                    if not self.suppressed[node]then self.suppressed[node]={value=node:GetAttribute("BloxCatalogVisualHidden")}end
                    node:SetAttribute("BloxCatalogVisualHidden",true)
                    Preview.hideAppearance(node,self.hidden,true)
                end
            end
        end end
        self.weapon.model.Parent=workspace.CurrentCamera
        if self.followDisplay~=display then
            if self.unwatch then self.unwatch()end
            self.followDisplay=display
            self.unwatch=Preview.watchPlacement(display,function()
                if self.weapon and a.tool and a.tool.Parent and self.followDisplay==display then
                    self:position(display,a.tool.Parent==player.Character)
                end
            end)
        end
        self:position(display,held)
        self:aura(a,held)
    end
    function driver:position(display,held)
        local body=display:FindFirstChild(held and "RightHand"or "UpperTorso")or display:FindFirstChild(held and "Right Arm"or "Torso")
        if not body then return end
        local offset=held and Sword.grip(body,self.grip,self.itemId==1250 and self.stage)or self.back or Sword.backPose(body,self.weapon.centerToHandle)
        for _,entry in ipairs(self.weapon.parts)do
            local motor=entry.motor
            local pose=Sword.groupPose(self.poses,held,entry.group)
            if self.itemId~=1250 then
                local groupBody=Sword.attachmentBody(display,self.itemId,held,entry.group)or body
                local groupPose=pose and CFrame.new(table.unpack(pose))or (held and Sword.grip(groupBody)or offset)
                -- shortcut: an unowned sword without a streamed dummy uses the body grip until its native pose is available.
                entry.part.CFrame=groupBody.CFrame*groupPose*(motor and entry.groupRootOffset*motor.C0*motor.Transform*motor.C1:Inverse()or entry.groupOffset)
            else entry.part.CFrame=body.CFrame*offset*(motor and entry.rootOffset*motor.C0*motor.Transform*motor.C1:Inverse()or entry.offset)end
        end
    end
    function driver:effect(path,payload)
        if not self.effects[path]then
            local node=storage.EffectContainer
            for name in path:gmatch("[^.]+")do node=assert(node:FindFirstChild(name),"Missing native Dark Blade FX: "..path)end
            self.effects[path]=require(node)
        end
        self.effects[path](payload)
    end
    function driver:push(velocity,duration)
        require(storage.Util).BodyMover.new(player.Character):Create("BodyVelocity",{Duration=duration,Velocity=velocity})
    end
    function driver:emit(a,path,payload)
        local tool,epoch=a.tool,a.epoch
        task.defer(function()
            if a.tool~=tool or a.epoch~=epoch then return end
            -- Native FX owns child coroutines; allow its stop flag to run after the body is replaced.
            local ok,message=pcall(self.effect,self,path,payload)
            if not ok and a.tool==tool and a.epoch==epoch then tool:SetAttribute("BloxCatalogCombatError",tostring(message))end
        end)
    end
    function actor:attach(tool,metadata,originals)
        self:detach()
        local source=prepare(tool)
        local weapon=Sword.model(source,tool:GetAttribute("ItemId"))
        local ok,message=pcall(function()
            driver.itemId=tool:GetAttribute("ItemId")
            driver.label=tool.Name
            driver.definitions=require(storage.Modules.WeaponData)
            driver.definition=driver.definitions[({[1250]="darkblade",[1239]="curseddualkatana",[1190]="tripledarkblade"})[driver.itemId]]
            driver.moves=driver.definition.Moveset.Basic;driver.poses=NativeWeaponPoses[tool.Name]
            assert(#driver.moves==4,"Dark Blade combo changed")
            driver.replaced={};for _,saved in ipairs(originals or {})do driver.replaced[saved.tool.Name]=true end
            driver.grip=nil;driver.back=nil;driver.held=nil
            local shared=require(storage.SharedComponents.WeaponToolShared)
            for _,value in pairs(debug.getupvalues(shared._rescaleTool))do
                local poses=type(value)=="table"and value["Dark Blade"]
                if type(poses)=="table"and poses.Equipped and poses.Equipped.Right and poses.Unequipped and poses.Unequipped.Right then
                    driver.grip,driver.back=poses.Equipped.Right,poses.Unequipped.Right
                end
            end
            tool:SetAttribute("BloxCatalogNativePoseReady",driver.grip~=nil and driver.back~=nil)
            tool:SetAttribute("BloxCatalogPoseReference",driver.back and "Dark Blade native"or "Dark Blade reference image")
            tool:SetAttribute("BloxCatalogBackPoseReady",true)
            driver.stage=tool:GetAttribute("BloxCatalogDarkBladeStage")or 1
            if driver.stage==3 then for _,entry in ipairs(weapon.parts)do
                local part=entry.part
                if part.Name:lower():find("rune",1,true)or part.Name:lower():find("runa",1,true)or part.Name:lower():find("stone",1,true)then
                    part.Color=Color3.new(1,1,1)
                    local surface=part:FindFirstChildOfClass("SurfaceAppearance");if surface then surface.Color=Color3.new(1,1,1)end
                end
            end end
            if driver.stage==3 then for _,node in ipairs(weapon.model.Right.Handle:GetChildren())do
                if node:IsA("Trail")then node.Color=ColorSequence.new(Color3.new(1,1,1))end
            end end
            attach(self,tool,metadata);driver.weapon=weapon;driver:update(self)
            -- Refresh the combat frame, then the applied rig, before attaching the sword.
            run:BindToRenderStep(renderName,Enum.RenderPriority.Last.Value+1,function()
                if self.render and self.render.Parent and player.Character then
                    local frame=Preview.displayFrame(player.Character,self.renderSource or player.Character)
                    frame=driver:frame(self,frame)
                    if self.aimYaw then frame=CFrame.new(frame.Position)*self.aimYaw end
                    if self.borrowed then self.render:SetAttribute("BloxCatalogCombatFrame",frame)
                    else Preview.place(self.render,self.renderRoot,frame)end
                end
                if syncBody then syncBody()end
                driver:update(self)
            end)
            tool:SetAttribute("BloxCatalogM1TrailReady",Sword.trails(weapon.model,false,weapon.m1Trails)>0)
            tool:SetAttribute("BloxCatalogHotbarOnly",nil)
        end)
        if not ok then run:UnbindFromRenderStep(renderName);weapon.model:Destroy();detach(self);error(message)end
    end
    function actor:detach()
        Sword.cancelRequest(self)
        run:UnbindFromRenderStep(renderName)
        detach(self)
        if driver.weapon then driver.weapon.model:Destroy();driver.weapon=nil end
        for node,saved in pairs(driver.suppressed)do if node.Parent then node:SetAttribute("BloxCatalogVisualHidden",saved.value)end end
        table.clear(driver.suppressed)
        Preview.restoreAppearance(driver.hidden)
        self.comboIndex=0;self.lastM1=-math.huge;self.swingId=0
        self.swordHold=nil
    end
    function actor:cast(key,held)
        if not self.tool or self.tool.Parent~=player.Character or self.closed or not Sword.keys[key]then return false end
        local now=os.clock()
        if now<(self.cooldowns[key]or 0)or now<(self.busyUntil or 0)then return false end
        local duration=key=="M1"and .3 or Sword.cooldown(self.metadata,key,self.tool,player.Character)
        local request=Sword.beginRequest(self,key)
        local tool,epoch=self.tool,self.epoch
        self.durations[key]=duration;self.cooldowns[key]=now+duration
        self.busyUntil=now+(key=="M1"and .3 or .65);self.activeUntil=now+1.2
        self:workVisual(function()
            if self.tool~=tool or self.epoch~=epoch or request and self.swordRequest~=request then return end
            local model,root=self:visual();driver:update(self)
            if self.tool~=tool or self.epoch~=epoch or request and self.swordRequest~=request then return end
            self.aimRange=key=="M1"and 12 or driver.itemId==1239 and Sword.dualSkills[key].distance or key=="Z"and 28 or 180;self.aimPlanar=key~="X"
            self:aimAt(player:GetMouse().Hit.Position,self.aimRange,self.aimPlanar)
            if key=="M1"then
                self.comboIndex=Sword.combo(self.comboIndex,now-self.lastM1);self.lastM1=now
                local move=driver.moves[self.comboIndex]
                local track=self:playVisual(move.AnimationId)
                local speed=Sword.attackSpeed(move,player.Character,require(storage.Modules.FruitM1Speed).getWeaponCooldownScale(player.Character,"Sword"))
                track:AdjustSpeed(speed)
                if track.Length>0 then
                    local length=track.Length/speed
                    self.busyUntil=now+length*.8;self.activeUntil=now+length+.15
                    self.durations.M1=length*.8;self.cooldowns.M1=self.busyUntil
                end
                require(storage.Util.CameraShaker):Shake(require(storage.Util.CameraShaker.Main).Presets.CombatBump)
                self.aimTrackUntil=now+.2
                Sword.swingFX(self,driver.weapon,driver.definition,move,self.comboIndex,track)
                self:deferVisual(move.PushDelay or .2,function()
                    require(storage.Util).Sound:Play(driver.definition.SwingSound or "SwordSwing",root)
                    if move.PushForce then
                        driver:push(root.CFrame.LookVector*move.PushForce,.15)
                    end
                end)
            elseif driver.itemId==1239 then
                local timing=Sword.dualSkills[key]
                local hold=Instance.new("BoolValue",self.tool);hold.Value=true;table.insert(self.holds,hold)
                request.hold=hold
                if key=="X"then
                    request.motion=Sword.dualMotion(player.Character,function()return player:GetMouse().Hit.Position end,require(storage.Util.BodyMover),function()
                        return not self.closed and self.tool==tool and self.epoch==epoch and self.swordRequest==request and tool.Parent==player.Character
                    end)
                    self:deferVisual(timing.holdDelay+timing.chargeTime,function()
                        if self.swordRequest==request and hold.Parent and hold.Value then
                            driver:emit(self,"CursedDualKatana.X",{ActionID=4,Character=model,Player=player})
                        end
                    end)
                end
                local track=self:playVisual("CursedDualKatana"..key)
                local releasePose=Sword.dualHold(self,track,hold,timing)
                local stamp=require(storage.Util).MasterClock:GetTime()
                if self.swordRequest~=request then return end
                driver:emit(self,"CursedDualKatana."..key,{ActionID=1,Root=root,Character=model,Humanoid=player.Character.Humanoid,
                    HoldValue=hold,MinHoldTime=timing.minHold,MaxHoldTime=timing.maxHold,Timestamp=stamp,Player=player})
                self:chargeVisual(key,held,timing.holdDelay,function()
                    hold.Value=false
                    releasePose()
                    local frame=CFrame.lookAt(root.Position,self.aimGoal)
                    local destination=root.Position+frame.LookVector*timing.distance
                    if key=="Z"then
                        local position=Instance.new("Vector3Value",self.tool);position.Value=root.Position;self.proxies[position]=true
                        driver:emit(self,"CursedDualKatana.Z",{ActionID=2,Character=model,DelayUntilSwing=timing.swingDelay,
                            ProjectileCFrame=frame,PositionObject=position,Timestamp=stamp,Life=timing.life,Distance=timing.distance,Player=player})
                        game.TweenService:Create(position,TweenInfo.new(timing.life),{Value=destination}):Play()
                        self:deferVisual(timing.life+.2,function()position:Destroy();self.proxies[position]=nil end)
                    else
                        request.motion:release()
                        self:deferVisual(timing.releaseDelay,function()
                            if self.swordRequest~=request or request.motion.closed then return end
                            local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
                            params.FilterDescendantsInstances={player.Character,workspace.CurrentCamera,workspace:FindFirstChild("_WorldOrigin"),workspace:FindFirstChild("Characters"),workspace:FindFirstChild("Enemies")}
                            local start,distance,life=Sword.dualDash(root.CFrame,player:GetMouse().Hit.Position,(request.endedAt or os.clock())-now,function(origin,delta)
                                return workspace:Raycast(origin,delta,params)
                            end)
                            local physical=player.Character.HumanoidRootPart
                            request.motion:dash(start*CFrame.new(0,0,-distance)+(physical.Position-root.Position),life)
                            -- The native FX tweens its own root. Keep that tween separate from the display rig's placement loop.
                            local proxy=Instance.new("Model",workspace.CurrentCamera);proxy.Name="BloxCatalogCDKDash";self.proxies[proxy]=true
                            local effectRoot=Instance.new("Part",proxy);effectRoot.Name="HumanoidRootPart";effectRoot.CFrame=start;effectRoot.Anchored=true
                            effectRoot.Transparency=1;effectRoot.CanCollide=false;effectRoot.CanQuery=false;effectRoot.CanTouch=false
                            driver:emit(self,"CursedDualKatana.X",{ActionID=2,StartCFrame=start,UserRoot=effectRoot,Lifetime=life,Distance=distance,Timestamp=stamp,Player=player})
                            self.activeUntil=os.clock()+life+.3;self.busyUntil=os.clock()+life
                            self:deferVisual(life+1,function()proxy:Destroy();self.proxies[proxy]=nil end)
                        end)
                    end
                    self:deferVisual(3,function()hold:Destroy()end)
                end)
                if timing.maxHold then self:deferVisual(timing.maxHold,function()if self.charge and self.charge.key==key then self:releaseCharge(key)end end)end
            else
                local function release()
                    if self.swordHold then self.swordHold.Value=false;self.swordHold=nil end
                    local distance=key=="Z"and 28 or 180
                    local goal=self:aimAt(Sword.endpoint(root.CFrame,player:GetMouse().Hit.Position,distance,key=="Z"),distance,key=="Z")
                    local origin=root.Position;local delta=goal-origin
                    local payload={player=player,hrp=root,origin=origin,fireDir=delta.Unit,Stage=driver.stage}
                    self:playVisual(key=="Z"and "DarkBladeZ"or "DarkBladeX")
                    if key=="Z"then
                        local charged=driver.stage==3 and held and (request.endedAt or os.clock())-now>=.25
                        if charged then
                            local nativeRoot=player.Character.HumanoidRootPart
                            local destination=nativeRoot.Position+delta
                            driver:effect("WeaponReworks.DarkBladeDash",{hrp=nativeRoot,cframe=CFrame.lookAt(destination,destination+delta.Unit)})
                        end
                        payload.startSlicesPosition,payload.endSlicesPosition=Sword.slicePath(driver.stage,origin,goal);payload.duration=.6
                        driver:emit(self,"Yoru2.SphereSlicesV"..driver.stage,payload)
                    else
                        local charged=driver.stage==3 and held and (request.endedAt or os.clock())-now>=.35
                        distance=charged and 300 or 180
                        goal=self:aimAt(Sword.endpoint(root.CFrame,player:GetMouse().Hit.Position,distance,false),distance,false)
                        local direction=(goal-origin).Unit;local muzzle=math.min(10,math.max(0,(goal-origin).Magnitude-.1))
                        payload.origin=origin+direction*(muzzle-10)
                        payload.fireDir=direction;payload.targetPos=goal;payload.specialActivated=charged==true
                        payload.fliesFor=math.max(.05,(goal-origin-direction*muzzle).Magnitude/(charged and 300 or 180))
                        payload.ClockTime=require(storage.Util).MasterClock:GetTime()
                        driver:effect("Yoru2.InitialSlash",payload)
                        driver:emit(self,"Yoru2.SlashV"..driver.stage,payload)
                    end
                end
                if key=="Z"and driver.stage==3 and held then
                    self:chargeVisual(key,held,.25,release)
                    self:deferVisual(.26,function()self:releaseCharge(key)end)
                elseif key=="X"and driver.stage==3 then
                    local track=self:playVisual("DarkBladeXCharge");track.Looped=true
                    local hold=Instance.new("BoolValue",root);hold.Value=true;table.insert(self.holds,hold);self.swordHold=hold
                    request.hold=hold
                    local tool,epoch=self.tool,self.epoch
                    task.spawn(function()
                        local ok,message=pcall(driver.effect,driver,"WeaponReworks.DarkBladeHeld",{hrp=root,player=player,chargeTime=.4,skill1Held=hold,special=driver.stage==3})
                        if not ok and self.tool==tool and self.epoch==epoch then tool:SetAttribute("BloxCatalogCombatError",tostring(message))end
                    end)
                    self:chargeVisual(key,held,.35,release)
                else release()end
            end
            Sword.readyRequest(self,request,driver.itemId==1239 and (key=="Z"and Sword.dualSkills.Z.minHold or key=="X"and Sword.dualSkills.X.holdDelay)or 0)
            self.tool:SetAttribute("BloxCatalogLastLocalSkill",key);self.tool:SetAttribute("BloxCatalogCombatError",nil)
        end)
        return true
    end
    return actor
end
return Sword
