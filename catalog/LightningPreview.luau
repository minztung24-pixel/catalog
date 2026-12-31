local KitsunePreview = require(script.Parent.KitsunePreview)
local FightingGunPreview = require(script.Parent.FightingGunPreview)
local Lightning={}
-- The captured table reports zero for Z/F because their native release path
-- supplies the cooldown. Local previews have no server release packet, so use
-- bounded preview timings for these missing values rather than allowing spam.
local previewCooldowns={Z=6,X=12,C=18,V=42.75,F=3,TAP=.15}
function Lightning.cooldown(metadata,key,tool,character)
    local tag=key=="M1"and "TAP"or key
    local value=metadata and metadata.Cooldown and metadata.Cooldown[tag]
    if type(value)=="function"then value=value(tool)end
    local duration=type(value)=="number"and value==value and value>0 and value<math.huge and value*1.5 or previewCooldowns[tag]
    assert(type(duration)=="number"and duration>0,"Missing Lightning preview cooldown: "..tostring(key))
    local reduction=character and ((character:GetAttribute("FruitCooldown")or 0)+(character:GetAttribute("AllCooldown")or 0)
        +(character:GetAttribute("Fruit"..key.."Cooldown")or 0))or 0
    local multiplier=tool and tool:GetAttribute("Cooldown"..key)or 1
    if type(multiplier)~="number"or multiplier~=multiplier or multiplier<=0 then multiplier=1 end
    return duration*multiplier*math.clamp(1-reduction,0,1)
end
function Lightning.remaining(actor,key,now)
    local deadline=actor.cooldowns[key]or 0
    local duration=actor.durations[key]or 0
    local charging=deadline==math.huge
    local remaining=charging and duration or math.max(0,deadline-(now or os.clock()))
    return remaining,charging and 1 or math.clamp(remaining/math.max(.001,duration),0,1),charging
end
function Lightning.skillRows(actor,binding,current,clock)
    local rows={};clock=clock or os.clock
    for _,row in ipairs(binding.Skills)do
        local copy=table.clone(row);local key=row.Key
        local remaining,_,charging=Lightning.remaining(actor,key,clock())
        copy.KeyLabel=charging and key.." · Giữ"or remaining>0 and ("%s · %.1fs"):format(key,remaining)or row.KeyLabel or key
        copy.ReadCooldown=function()local _,alpha=Lightning.remaining(actor,key,clock());return alpha end
        copy.OnActivated=function()if current()then return actor:cast(key,false)end end
        table.insert(rows,copy)
    end
    return rows
end
function Lightning.motion(root,goal,duration,valid)
    local origin,parent,started=root.CFrame,root.Parent,os.clock()
    local motion={}
    function motion:close()
        self.closed=true
        if self.connection then self.connection:Disconnect();self.connection=nil end
    end
    local function step()
        if root.Parent~=parent or not root.Parent or root.Anchored or valid and not valid()then motion:close();return end
        local alpha=duration>0 and math.clamp((os.clock()-started)/duration,0,1)or 1
        root.CFrame=origin:Lerp(goal,math.sqrt(alpha));root.AssemblyLinearVelocity=Vector3.zero
        if alpha>=1 then motion:close()end
    end
    if duration>0 then motion.connection=game.RunService.PreSimulation:Connect(step)end
    step();return motion
end
function Lightning.supports(item)return item and item.id=="460"and item.skinId=="464"end
function Lightning.icon()
    local sprite=require(game.ReplicatedStorage.ItemConfig).tryGet(464).Skin.EquippedAdorneeSprite
    return {icon=sprite.Image,iconRectOffset={sprite.ImageRectOffset.X,sprite.ImageRectOffset.Y},iconRectSize={sprite.ImageRectSize.X,sprite.ImageRectSize.Y}}
end
function Lightning.companion(character,skin)
    assert(skin==461 or skin==464,"Unsupported companion Lightning skin")
    local root=assert(character:FindFirstChild("HumanoidRootPart"))
    assert(character:FindFirstChildOfClass("Humanoid"),"Companion humanoid unavailable")
    local owner=Instance.new("Folder");owner.Name="BloxCatalogCompanionLightning";owner:SetAttribute("BloxCatalogOwned",true)
    local palette=Instance.new("Folder",owner);palette.Name="LightningFruitVFXColor"
    for _,name in ipairs({"Default","Shifted"})do local channel=Instance.new("Folder",palette);channel.Name=name end
    local proxy=Instance.new("Folder",owner);proxy.Name="LightningOrbs";proxy:SetAttribute("Absorbed",0)
    for i=1,4 do local orb=Instance.new("Folder",proxy);orb.Name="LightningOrb_"..i end
    local self={owner=owner,skin=skin}
    function self:close()if self.closed then return end;self.closed=true;owner:Destroy()end
    local ok,why=xpcall(function()
        require(game.ReplicatedStorage.Util.SkinVFX).updateVFXFolder(palette,skin)
        owner.Parent=character
        local effect=require(game.ReplicatedStorage.EffectContainer.Lightning2.Passive)
        local identity=type(getthreadidentity)=="function"and getthreadidentity()
        if identity and type(setthreadidentity)=="function"then setthreadidentity(2)end
        local played,message=xpcall(effect,debug.traceback,{Player=owner,Character=character,Root=root,Proxy=proxy})
        if identity and type(setthreadidentity)=="function"then setthreadidentity(identity)end
        assert(played,message)
    end,debug.traceback)
    if not ok then self:close();error(why)end
    return self
end
-- Fruit passive lifetime belongs to the applied fruit, not to a held combat Tool/rig.
function Lightning.passive(player,sourceFor,owner,effect,purple)
    local character=assert(player.Character);assert(character:FindFirstChildOfClass("Humanoid"),"Lightning passive requires the native humanoid")
    local self={character=character}
    local model=Instance.new("Model");model.Name="BloxCatalogLightningPassive";model:SetAttribute("BloxCatalogOwned",true)
    local root=Instance.new("Part",model);root.Name="HumanoidRootPart";root.Anchored=true;root.Transparency=1
    root.CanCollide=false;root.CanTouch=false;root.CanQuery=false;model.PrimaryPart=root
    root:SetAttribute("LightningSkin",purple and "Purple"or "Blue")
    local proxy=Instance.new("Folder",model);proxy.Name="LightningOrbs";proxy:SetAttribute("Absorbed",0)
    for i=1,4 do local orb=Instance.new("Folder",proxy);orb.Name="LightningOrb_"..i end
    model.Parent=workspace.CurrentCamera;self.model=model;self.root=root;self.proxy=proxy
    local function update()
        local character=player.Character;local physical=character and character:FindFirstChild("HumanoidRootPart")
        if not physical then return end
        local display=sourceFor()or character
        if player==game.Players.LocalPlayer then display=KitsunePreview.activeVisual(display)end
        root.CFrame=KitsunePreview.displayFrame(character,display)
    end
    function self:close()
        if self.closed then return end;self.closed=true
        if self.connection then self.connection:Disconnect()end
        model:Destroy() -- Native Passive observes Root/Proxy removal and disconnects its own FX.
    end
    local ok,why=xpcall(function()
        update()
        -- Native Passive listens to this humanoid's MoveDirection and Died; only its FX root
        -- is separate, so a weapon swap or Apply cannot destroy the persistent orb scope.
        effect({Player=owner,Character=character,Root=root,Proxy=proxy})
        self.connection=game.RunService.RenderStepped:Connect(update)
    end,debug.traceback)
    if not ok then self:close();error(why)end
    return self
end
-- ZHeld's native absorption workers wait for exact states 1 and 2, even after release.
function Lightning.drainCharge(proxy)
    if not proxy or proxy:GetAttribute("Draining")then return end
    proxy:SetAttribute("Draining",true)
    task.spawn(function()
        proxy:SetAttribute("Absorbed",1)
        game.RunService.Heartbeat:Wait();game.RunService.Heartbeat:Wait()
        proxy:SetAttribute("Absorbed",2)
        game.RunService.Heartbeat:Wait();game.RunService.Heartbeat:Wait()
        proxy:Destroy()
    end)
end
function Lightning.nativeSkin(player,tool)
    local palette=assert(player:FindFirstChild("LightningFruitVFXColor"),"Lightning palette has not loaded")
    local saved={};local nodes=palette:GetDescendants();table.insert(nodes,palette)
    for _,node in ipairs(nodes)do saved[node]=node:GetAttributes()end
    local old=tool:GetAttribute("FruitSkinId")
    local root=player.Character.HumanoidRootPart;local color=root:GetAttribute("LightningSkin")
    require(game.ReplicatedStorage.Util.SkinVFX).updateVFXFolder(palette,464)
    tool:SetAttribute("FruitSkinId",464);root:SetAttribute("LightningSkin","Purple")
    return function()
        for node,attrs in pairs(saved)do if node.Parent then
            for name in pairs(node:GetAttributes())do node:SetAttribute(name,nil)end
            for name,value in pairs(attrs)do node:SetAttribute(name,value)end
        end end
        if tool.Parent then tool:SetAttribute("FruitSkinId",old)end
        if root.Parent then root:SetAttribute("LightningSkin",color)end
    end
end
function Lightning.new(player,sourceFor,notify)
    local storage=game.ReplicatedStorage
    local driver={ownedRender=true,label="Lightning",keys={M1=true,Z=true,X=true,C=true,V=true,F=true},effects={},scopes={}}
    local actor=KitsunePreview.new(player,sourceFor,notify,driver)
    local attach,detach,close,releaseCharge,aimAt=actor.attach,actor.detach,actor.close,actor.releaseCharge,actor.aimAt
    function actor:aimAt(point,range,planar)
        if driver.skill and (driver.skill.key=="C"or driver.skill.key=="V")then
            -- Sky Judgement takes the native mouse target, including targets beyond a wall.
            -- Its cloud ray comes down from above; the projectile's horizontal ray is unrelated.
            local root=assert(self.renderRoot)
            if (point-root.Position).Magnitude<.01 then point=root.Position+root.CFrame.LookVector end
            self.aimGoal=point;self.aimYaw=KitsunePreview.facing(root.CFrame,point).Rotation
            return point
        end
        return aimAt(self,point,range,planar)
    end
    -- Client73 supplies input poses; client71 Lightning2 supplies replicated FX contracts.
    -- Captured miss branches remain isolated; no server victims or damage are reconstructed.
    local function ownsRender(a)
        return a.render and a.renderRoot and not a.borrowed and a.render~=player.Character
            and a.render~=sourceFor()and a.renderRoot:IsDescendantOf(a.render)
            and a.render:GetAttribute("BloxCatalogOwned")==true
    end
    function driver:animation(name)return name end
    function driver:updateUI(a,now)
        if now<(self.uiRefreshAt or 0)then return end
        self.uiRefreshAt=now+.1
        local controller=require(storage.Controllers.ToolSkills)
        if not controller.IsInitialized or not controller:GetIfBound(a.tool)then return end
        local binding=require(storage.Controllers.UI.Skills):GetBinding()
        if not binding then return end
        if not self.baseSkillBinding then self.baseSkillBinding=binding end
        local rows=Lightning.skillRows(a,self.baseSkillBinding,function()
            return not a.closed and a.tool and a.tool.Parent==player.Character
        end)
        local labels={};for _,row in ipairs(rows)do table.insert(labels,row.KeyLabel or row.Key or "")end
        local signature=table.concat(labels,"\0")
        if self.uiSignature==signature and self.skillOverride then return end
        self.uiSignature=signature
        self.uiController=controller
        self.skillOverride={Title=self.baseSkillBinding.Title or "LIGHTNING",Skills=rows,Tap=self.baseSkillBinding.Tap}
        controller:SetOverride(a.tool,self.skillOverride)
    end
    function driver:move(a,skill,goal,duration)
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not root or root.Anchored then return end
        if skill.movement then skill.movement:close()end
        -- Apply can change the display body's floor height; keep the physical root's offset.
        local offset=root.Position-a.renderRoot.Position
        local destination=CFrame.new(goal.Position+offset)*goal.Rotation
        local tool,epoch=a.tool,a.epoch
        skill.movement=Lightning.motion(root,destination,duration,function()
            return self.skill==skill and a.tool==tool and a.epoch==epoch
                and player.Character==character and tool.Parent==character
        end)
    end
    local function removeResource(a,skill,node)
        skill.resources[node]=nil;a.proxies[node]=nil
        if node==skill.zProxy then Lightning.drainCharge(node)else node:Destroy()end
    end
    local function captureNamedFX(skill)
        local world=workspace:FindFirstChild("_WorldOrigin")
        if world then for name in pairs(skill.fxNames)do
            local node=world:FindFirstChild(name)
            if node then skill.fxNodes[node]=true end
        end end
    end
    local function clearNamedFX(skill)
        captureNamedFX(skill)
        -- C's miss stage renames its folder to Destroying; retain the exact instance first.
        for node in pairs(skill.fxNodes)do node:Destroy()end
        table.clear(skill.fxNodes)
    end
    function driver:finish(a,completed)
        local skill=self.skill;self.skill=nil
        if skill then
            skill.cancelled=not completed or not skill.released
            if skill.movement then skill.movement:close();skill.movement=nil end
            if skill.hold then skill.hold.Value=false;skill.hold:Destroy()end
            if skill.zProxy then removeResource(a,skill,skill.zProxy)end
            local index=skill.hold and table.find(a.holds,skill.hold)
            if index then table.remove(a.holds,index)end
            for track in pairs(skill.tracks)do pcall(track.Stop,track,.1)end
            a.inputHeld[skill.key]=nil
            if skill.cancelled then
                for node in pairs(skill.resources)do removeResource(a,skill,node)end
                clearNamedFX(skill)
            end
            -- Allow held FX to see false and fade out before bounding a stuck worker.
            -- The common actor cancels all workers immediately on detach/close.
            a:deferVisual(2,function()
                for thread in pairs(skill.workers)do
                    if thread~=coroutine.running()then pcall(task.cancel,thread);a.workers[thread]=nil end
                end
                table.clear(skill.workers)
            end)
            a:deferVisual(20,function()
                clearNamedFX(skill)
                for node in pairs(skill.resources)do removeResource(a,skill,node)end
                self.scopes[skill]=nil
            end)
        end
        a.activeTrack=nil;a.aimYaw=nil;a.aimGoal=nil;a.aimTrackUntil=nil
        a.charge=nil;a.busyUntil=0
        for key,deadline in pairs(a.cooldowns)do
            if deadline==math.huge then a.cooldowns[key]=os.clock()+(a.durations[key]or 0)end
        end
        if ownsRender(a)then a.renderRoot.Anchored=true end
    end
    function driver:frame(a,frame)
        if self.skill and os.clock()>=self.skill.deadline then self:finish(a,true)end
        if not self.skill then a.aimYaw=nil;a.aimGoal=nil;a.aimTrackUntil=nil end
        local character=player.Character;local root=character and character:FindFirstChild("HumanoidRootPart")
        if not root then return frame end
        -- ownedRender must follow physics even when the source avatar's displayed root is cached.
        frame=root.CFrame
        local source=a.renderSource
        if source and type(source:GetAttribute("VisualFloorDistance"))=="number"then
            frame=KitsunePreview.displayFrame(character,source)
        end
        if self.skill and a.aimYaw then frame=CFrame.new(frame.Position)*a.aimYaw end
        -- Native C writes only this isolated root; do not overwrite its dash every frame.
        if self.skill and self.skill.rootDrivenUntil and os.clock()<self.skill.rootDrivenUntil
            and ownsRender(a)then frame=a.renderRoot.CFrame end
        if ownsRender(a)then a.renderRoot.Anchored=true end
        return frame
    end
    function driver:effect(name,payload)
        if not self.effects[name]then self.effects[name]=require(storage.EffectContainer.Lightning2[name])end
        local identity=type(getthreadidentity)=="function"and getthreadidentity()
        if identity and type(setthreadidentity)=="function"then setthreadidentity(2)end
        local ok,why=xpcall(self.effects[name],debug.traceback,payload)
        if identity and type(setthreadidentity)=="function"then setthreadidentity(identity)end
        assert(ok,why)
    end
    local function work(skill,callback)
        local epoch,owner,tool=actor.epoch,driver.owner,actor.tool
        local thread=actor:workVisual(function()
            local running=coroutine.running()
            local ok,why=xpcall(function()
                if actor.epoch~=epoch or driver.owner~=owner or actor.tool~=tool
                    or not tool or tool.Parent~=player.Character or skill and driver.skill~=skill then return end
                if skill and skill.render then
                    assert(actor.render==skill.render and ownsRender(actor),"Lightning FX requires an isolated preview rig")
                end
                callback()
            end,debug.traceback)
            if skill then skill.workers[running]=nil end
            if not ok then
                if skill and driver.skill==skill then driver:finish(actor)end
                error(why)
            end
        end)
        if skill and thread then skill.workers[thread]=true end
    end
    local function emit(name,payload,skill)
        work(skill,function()
            if name=="V"and payload.Stage==2 then
                -- V's native fallback may select another player's nearby ThunderNuke.
                -- Wait only for this cast's sphere and never enter that fallback.
                local deadline=os.clock()+1
                local world=workspace:FindFirstChild("_WorldOrigin")
                while driver.skill==skill and world and not world:FindFirstChild(payload.Player.Name.."_ThunderNuke")
                    and os.clock()<deadline do task.wait()end
                if driver.skill~=skill then return end
                assert(world and world:FindFirstChild(payload.Player.Name.."_ThunderNuke"),
                    "Lightning preview sphere was not created; refusing native V fallback")
            end
            assert(payload.Root==actor.renderRoot and payload.Character==actor.render and ownsRender(actor),
                "Lightning FX requires an isolated preview rig")
            if skill then
                assert(payload.Player==payload.player and payload.Player.Character==actor.render
                    and payload.Player.SourcePlayer==skill.owner,"Lightning FX requires an isolated player facade")
            end
            if skill then captureNamedFX(skill)end
            driver:effect(name,payload)
            if skill then captureNamedFX(skill)end
        end)
    end
    function driver:stop(a)
        a=a or actor;self:finish(a)
        if self.skillOverride then
            if self.uiController and a.tool then self.uiController:SetOverride(a.tool,nil)end
            self.skillOverride=nil;self.baseSkillBinding=nil;self.uiController=nil;self.uiRefreshAt=nil;self.uiSignature=nil
        end
        for skill in pairs(self.scopes)do
            clearNamedFX(skill)
            for node in pairs(skill.resources)do removeResource(a,skill,node)end
            for thread in pairs(skill.workers)do
                if thread~=coroutine.running()then pcall(task.cancel,thread);a.workers[thread]=nil end
            end
            table.clear(skill.workers)
        end
        table.clear(self.scopes)
        if self.motion then self.motion:close();self.motion=nil end
        if self.proxy then self.proxy:Destroy();self.proxy=nil end
    end
    function driver:update(a)
        if (not a.tool or not a.tool.Parent)and self.passive then self.passive:close();self.passive=nil end
        if self.passive and self.passive.character~=player.Character then self.passive:close();self.passive=nil end
        local character=player.Character
        if a.tool and a.tool.Parent and self.owner and not self.passive and character and character:FindFirstChildOfClass("Humanoid")
            and (self.passiveAttemptTool~=a.tool or self.passiveAttemptCharacter~=character)then
            self.passiveAttemptTool=a.tool;self.passiveAttemptCharacter=character
            local ok,result=pcall(Lightning.passive,player,sourceFor,self.owner,function(payload)self:effect("Passive",payload)end,self.purple)
            a.tool:SetAttribute("BloxCatalogPassiveError",not ok and tostring(result)or nil)
            assert(ok,result);self.passive=result
        end
        if not a.tool or a.tool.Parent~=player.Character then self:stop(a);return end
        if not a.renderRoot or not a.render or not self.owner then return end
        assert(ownsRender(a),"Lightning FX requires an isolated preview rig")
        -- Keep the passive render alive; skill lifetime is bounded separately by skill.deadline.
        a.activeUntil=math.huge
        if not self.proxy or self.proxy.Parent~=a.render then
            if self.motion then self.motion:close();self.motion=nil end
            if self.proxy then self.proxy:Destroy()end
            local proxy=Instance.new("Folder");proxy.Name="LightningCombatScope";proxy.Parent=a.render;self.proxy=proxy
            proxy:SetAttribute("Absorbed",0)
            a.renderRoot:SetAttribute("LightningSkin",self.purple and "Purple"or "Blue")
            for name,entry in pairs(a.tracks)do if name:match("^base%d*$")then entry.track:Stop(0);entry.track:Destroy();entry.animation:Destroy();a.tracks[name]=nil end end
            local humanoid=player.Character:FindFirstChildOfClass("Humanoid")
            local animator=humanoid and humanoid:FindFirstChildOfClass("Animator")
            if animator then self.motion=FightingGunPreview.guitarMotion(animator,a.animator,{Moveset={OffensiveIdle={AnimationId="-1"}}})end
        end
        if self.motion then self.motion:sync()end
        if self.mouse and a.aimGoal then self.mouse.Value=a.aimGoal end
    end
    function actor:attach(tool,metadata)
        attach(self,tool,metadata)
        driver.owner=Instance.new("Folder",workspace.CurrentCamera);driver.owner.Name="BloxCatalogLightning_"..game.HttpService:GenerateGUID(false)
        driver.owner:SetAttribute("BloxCatalogOwned",true)
        local palette=Instance.new("Folder",driver.owner);palette.Name="LightningFruitVFXColor"
        for _,name in ipairs({"Default","Shifted"})do local channel=Instance.new("Folder",palette);channel.Name=name end
        driver.purple=tool:GetAttribute("BloxCatalogSkinId")==464
        require(storage.Util.SkinVFX).updateVFXFolder(palette,driver.purple and 464 or 461)
        driver.mouse=Instance.new("Vector3Value",driver.owner)
        driver:update(self)
    end
    function actor:detach()
        detach(self);driver:stop()
        if driver.passive then driver.passive:close();driver.passive=nil end
        driver.passiveAttemptTool=nil;driver.passiveAttemptCharacter=nil
        if driver.owner then game.Debris:AddItem(driver.owner,20);driver.owner=nil end
    end
    function actor:releaseCharge(key)
        local skill=driver.skill
        if skill and skill.key==key and not skill.ready then skill.ended=true;return true end
        return releaseCharge(self,key)
    end
    function actor:cast(key,held)
        if not self.tool or self.tool.Parent~=player.Character or not driver.keys[key]then return false end
        local now=os.clock()
        if now<(self.busyUntil or 0)or now<(self.cooldowns[key]or 0)then return false end
        local cooldown=Lightning.cooldown(self.metadata,key,self.tool,player.Character)
        driver:finish(self)
        local skill={key=key,started=now,tracks={},resources={},workers={},fxNames={},fxNodes={},deadline=now+13.5}
        driver.skill=skill;driver.scopes[skill]=true
        self.durations[key]=cooldown;self.cooldowns[key]=now+cooldown;self.busyUntil=now+.3
        local function play(name,looped,priority,layer)
            -- playVisual replaces the preceding track; native M1 overlays windup and loop.
            if layer then self.activeTrack=nil end
            local track=self:playVisual(name,looped)
            if track then track.Priority=priority or Enum.AnimationPriority.Action;skill.tracks[track]=true end
            return track
        end
        local function later(delay,callback)
            self:deferVisual(delay,function()work(skill,callback)end)
        end
        local function resource(node,lifetime)
            skill.resources[node]=true;self.proxies[node]=true
            -- This cleanup must still run after a newer cast replaces the skill.
            self:deferVisual(lifetime,function()removeResource(self,skill,node)end)
            return node
        end
        local function part(name,frame,lifetime)
            local node=Instance.new("Part");node.Name=name;node.Anchored=true;node.Transparency=1
            node.CanCollide=false;node.CanTouch=false;node.CanQuery=false;node.CFrame=frame
            node.Parent=workspace.CurrentCamera
            return resource(node,lifetime)
        end
        local function aim(root,range)
            local goal=self:aimAt(player:GetMouse().Hit.Position,range,false)
            if (goal-root.Position).Magnitude<.01 then goal=root.Position+root.CFrame.LookVector end
            driver.mouse.Value=goal
            return goal,CFrame.lookAt(root.Position,goal)
        end
        local function ray(origin,delta)
            local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
            local ignore={player.Character,self.render}
            for _,name in ipairs({"_WorldOrigin","Characters","Enemies"})do
                local node=workspace:FindFirstChild(name);if node then table.insert(ignore,node)end
            end
            params.FilterDescendantsInstances=ignore
            return workspace:Raycast(origin,delta,params)
        end
        work(skill,function()
            local model,root=self:visual();driver:update(self)
            skill.render=model
            -- Unique palette/name scope prevents an older C/V cleanup from deleting a newer cast.
            local owner=resource(Instance.new("Folder",driver.owner),45)
            owner.Name="BloxCatalogLightningCast_"..game.HttpService:GenerateGUID(false);skill.owner=owner
            model.Name=owner.Name -- ZHeld locates a world proxy by Character.Name.
            local palette=driver.owner:FindFirstChild("LightningFruitVFXColor")
            if palette then palette:Clone().Parent=owner end
            -- X stage 3 and M1's Purple accents read Player.Character directly. A Folder is not
            -- Player-like. Captured SetParentOverrideWithColor accepts this table's non-nil
            -- Parent/FindFirstChild; SyncColorsOnChange resolves SourcePlayer to the private scope.
            local fxPlayer={Name=owner.Name,Character=model,SourcePlayer=owner,Parent=owner.Parent}
            function fxPlayer:FindFirstChild(...)return owner:FindFirstChild(...)end
            skill.player=fxPlayer
            local range=key=="F"and 115 or key=="M1"and 80 or 180
            local goal,frame=aim(root,range);self.aimRange=range;self.aimPlanar=false
            local hold=Instance.new("BoolValue",self.tool);hold.Name="LightningPreviewHolding";hold.Value=true
            table.insert(self.holds,hold);skill.hold=hold;skill.started=os.clock()
            local payload={player=fxPlayer,Player=fxPlayer,Root=root,Character=model,Origin=root.Position,
                Proxy=driver.proxy,Holding=hold,MousePos=driver.mouse,StartCFrame=frame,EndCFrame=CFrame.new(goal),Stage=1}
            if key=="M1"then
                local targets=resource(Instance.new("Folder",model),15);targets.Name="LightningM1Targets"
                payload.Proxy=targets;payload.Range=80
                play("Lightning_M1Windup",false,Enum.AnimationPriority.Action)
                play("Lightning_M1Loop",true,Enum.AnimationPriority.Idle,true)
                emit("M1",payload,skill)
            elseif key=="Z"then
                play("Lightning_ZHold",true)
                payload.Proxy=nil;payload.Hidden=true;emit("ZHeld",payload,skill)
                -- Captured equipped-fruit pacing: orb 1 at .15s, orb 2/R15 hold at ~1.2s.
                later(.15,function()
                    if skill.released then return end
                    local proxy=resource(Instance.new("Folder",workspace._WorldOrigin),15)
                    proxy.Name="LightningZHeld_"..model.Name;proxy:SetAttribute("Absorbed",1);skill.zProxy=proxy
                end)
                later(1.2,function()
                    if skill.released or not skill.zProxy then return end
                    skill.zProxy:SetAttribute("Absorbed",2);skill.dragon=true
                    play("Lightning_R15_CHold",true,Enum.AnimationPriority.Idle)
                    skill.fxNames["LightningC_"..owner.Name]=true
                    local dragon=table.clone(payload);dragon.Proxy=skill.zProxy;emit("C",dragon,skill)
                end)
            elseif key=="X"then
                play("Lightning_XHold",true);emit("X",payload,skill)
            elseif key=="C"then
                -- Live native C/Sky Judgement uses X's hold, then XCharged Stage 2.
                -- Lightning2.C is the separate upgraded Dragon Grab contract.
                play("Lightning_XHold",true);emit("X",payload,skill)
            elseif key=="V"then
                play("Lightning_VHold",true)
                payload.SIZE_AND_HITBOX_MULTIPLIER=.85
                payload.EndCFrame=CFrame.new(root.Position+Vector3.new(0,340,0))
                driver.proxy:SetAttribute("Absorbed",0)
                -- The recorded fully charged native V absorbs four orbs.
                for i=1,4 do later(i*.5,function()
                    if not skill.released then driver.proxy:SetAttribute("Absorbed",i)end
                end)end
                skill.fxNames[owner.Name.."_ThunderNuke"]=true;emit("V",payload,skill)
            else
                -- Native F has FX and body movers, but no ZHold or other skill animation.
                emit("F",payload,skill)
            end
            self:chargeVisual(key,held,key=="F"and .05 or key=="V"and .6 or .25,function()
                if driver.skill~=skill then return end
                local ok,why=xpcall(function()
                    assert(ownsRender(self)and self.render==model and self.renderRoot==root,
                        "Lightning FX requires an isolated preview rig")
                    skill.released=true;hold.Value=false
                    for track in pairs(skill.tracks)do if track.Looped then track:Stop(.1)end end
                    goal,frame=aim(root,range)
                    payload=table.clone(payload);payload.Stage=2;payload.Origin=root.Position
                    payload.StartCFrame=frame;payload.EndCFrame=CFrame.new(goal)
                    skill.deadline=os.clock()+1.2
                    if key=="M1"then return end
                    if key=="Z"then
                        if skill.zProxy then removeResource(self,skill,skill.zProxy)end
                        if skill.dragon then
                            -- Native held Z: C's 180-stud/.5s dash followed by its miss tail.
                            local destination=root.Position+frame.LookVector*180
                            local hit=ray(root.Position,destination-root.Position)
                            if hit then destination=hit.Position end
                            local distance=(destination-root.Position).Magnitude
                            local duration=math.max(.001,distance/360)
                            payload.endPoint=destination;payload.distTravelledForward=distance
                            payload.timeUntilReachedEndPoint=duration
                            skill.rootDrivenUntil=os.clock()+duration+.05;skill.deadline=os.clock()+duration+1
                            later(.05,function()play("Lightning_R15_CLaunch")end)
                            driver:move(self,skill,CFrame.new(destination)*frame.Rotation,duration)
                            emit("C",payload,skill)
                            later(duration,function()
                                local ending=table.clone(payload);ending.Stage=4
                                ending.Origin=destination;ending.StartCFrame=CFrame.new(destination)*frame.Rotation
                                local tail=ray(destination,frame.LookVector*200)
                                local endPoint=tail and tail.Position or destination+frame.LookVector*200
                                ending.EndCFrame=CFrame.new(endPoint)*frame.Rotation
                                ending.Lifetime=math.max(.001,(endPoint-destination).Magnitude/800)
                                emit("C",ending,skill)
                            end)
                        else
                            local flight=math.max(.05,(goal-root.Position).Magnitude/150)
                            local hitbox=part("BloxCatalogLightningProjectile",frame,flight+.5)
                            payload.Hitbox=hitbox;payload.Speed=150
                            later(flight,function()hitbox:SetAttribute("Exploding",true)end)
                            later(.05,function()play("Lightning_ZFire")end)
                            emit("Z",payload,skill)
                        end
                    elseif key=="X"then
                        local cloud=part("BloxCatalogLightningCloudProxy",CFrame.new(goal+Vector3.new(0,40,0)),5.5)
                        cloud:SetAttribute("Position",goal)
                        payload.CloudProxy=cloud;payload.CloudId="BloxCatalogLightningCloud_"..game.HttpService:GenerateGUID(false)
                        payload.CloudScale=.55;payload.SizeMult=1;payload.Height=40
                        -- Stage 2 positions clouds using StartCFrame, not CloudProxy.CFrame.
                        payload.StartCFrame=CFrame.new(goal);skill.fxNames[payload.CloudId]=true
                        skill.deadline=os.clock()+5.25
                        later(.05,function()play("Lightning_XFire")end)
                        -- Server strike cadence was not captured. Reconstruct three local aim strikes.
                        for _,delay in ipairs({.5,2,3.5})do later(delay,function()
                            local strike=table.clone(payload);strike.Stage=3
                            strike.Result=ray(goal+Vector3.new(0,40,0),Vector3.new(0,-120,0))
                                or {Position=goal,Normal=Vector3.new(0,1,0)}
                            emit("X",strike,skill)
                        end)end
                        later(5,function()
                            local ending=table.clone(payload);ending.Stage=4;emit("X",ending,skill)
                            later(.05,function()removeResource(self,skill,cloud)end)
                        end)
                    elseif key=="C"then
                        later(.05,function()play("Lightning_XFire")end)
                        payload.TargetPosition=goal;payload.Height=200;payload.SIZE_AND_HITBOX_MULTIPLIER=.7
                        skill.deadline=os.clock()+2.5
                        emit("XCharged",payload,skill)
                    elseif key=="V"then
                        local origin=root.Position+Vector3.new(0,340,0)
                        payload.TargetPosition=goal;payload.Duration=5
                        payload.StartCFrame=CFrame.lookAt(origin,goal);payload.EndCFrame=CFrame.lookAt(goal,goal+(goal-origin).Unit)
                        payload.Range=(goal-origin).Magnitude;payload.Speed=payload.Range/1000
                        payload.Absorbed=driver.proxy:GetAttribute("Absorbed")or 0
                        payload.SIZE_AND_HITBOX_MULTIPLIER=.85
                        skill.deadline=os.clock()+12
                        later(.05,function()play("Lightning_VFire")end)
                    elseif key=="F"then
                        local result=ray(root.Position,goal-root.Position)
                        if result then goal=result.Position end
                        local delta=goal-root.Position
                        local distance=math.min(115,delta.Magnitude)
                        if distance<.01 then delta=frame.LookVector;distance=0 end
                        local destination=root.Position+delta.Unit*distance
                        local horizontal=Vector3.new(frame.LookVector.X,0,frame.LookVector.Z)
                        if horizontal.Magnitude<.01 then horizontal=Vector3.new(0,0,-1)end
                        local ending=CFrame.lookAt(destination,destination+horizontal)
                        payload.StartCFrame=CFrame.lookAt(root.Position,root.Position+delta.Unit)
                        payload.Position0=root.Position;payload.DashDist=distance
                        local landing=ending+Vector3.new(0,root.Size.Y*1.5,0)
                        local charged=os.clock()-skill.started>=.2
                        driver:move(self,skill,landing,charged and .1 or 0)
                        root.CFrame=landing
                        skill.rootDrivenUntil=os.clock()+.2
                        -- Captured held misses use Stage 2 as well; Stage 3 is a caught-target branch.
                        if charged then payload.Position1=destination end
                        -- Keep native FX isolated; movement is applied separately to the local root.
                    end
                    if key~="C"and key~="Z"then emit(key,payload,skill)end
                end,debug.traceback)
                if not ok then if driver.skill==skill then driver:finish(self)end;error(why)end
            end)
            skill.ready=true
            if skill.ended then
                -- A quick InputEnd can precede yielding rig/FX setup. Initialize the held FX
                -- first, then release exactly this cast instead of losing the End event.
                self:workVisual(function()
                    if driver.skill==skill and self.charge and self.charge.key==key then releaseCharge(self,key)end
                end)
            end
            self.tool:SetAttribute("BloxCatalogLastLocalSkill",key)
            self.tool:SetAttribute("BloxCatalogCombatError",nil)
        end)
        return true
    end
    function actor:close()close(self)end
    return actor
end
return Lightning
