local KitsunePreview = require(script.Parent.KitsunePreview)
local FightingGunPreview = require(script.Parent.FightingGunPreview)
local Lightning={}
function Lightning.supports(item)return item and item.id=="460"and item.skinId=="464"end
function Lightning.icon()
    local sprite=require(game.ReplicatedStorage.ItemConfig).tryGet(464).Skin.EquippedAdorneeSprite
    return {icon=sprite.Image,iconRectOffset={sprite.ImageRectOffset.X,sprite.ImageRectOffset.Y},iconRectSize={sprite.ImageRectSize.X,sprite.ImageRectSize.Y}}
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
    local attach,detach,close=actor.attach,actor.detach,actor.close
    -- Client73 supplies input poses; client71 Lightning2 supplies replicated FX contracts.
    -- Victims and charged upgrades selected by the server are absent from this local preview.
    local function ownsRender(a)
        return a.render and a.renderRoot and not a.borrowed and a.render~=player.Character
            and a.render~=sourceFor()and a.renderRoot:IsDescendantOf(a.render)
            and a.render:GetAttribute("BloxCatalogOwned")==true
    end
    function driver:animation(name)return name end
    function driver:updateUI()end
    local function removeResource(a,skill,node)
        skill.resources[node]=nil;a.proxies[node]=nil;node:Destroy()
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
            if skill.hold then skill.hold.Value=false;skill.hold:Destroy()end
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
        if not a.tool or a.tool.Parent~=player.Character then self:stop(a);return end
        if not a.renderRoot or not a.render or not self.owner then return end
        assert(ownsRender(a),"Lightning FX requires an isolated preview rig")
        -- Keep the passive render alive; skill lifetime is bounded separately by skill.deadline.
        a.activeUntil=math.huge
        if not self.proxy or self.proxy.Parent~=a.render then
            if self.motion then self.motion:close();self.motion=nil end
            if self.proxy then self.proxy:Destroy()end
            local proxy=Instance.new("Folder");proxy.Name="LightningOrbs";proxy.Parent=a.render;self.proxy=proxy
            proxy:SetAttribute("Absorbed",0)
            for i=1,4 do local orb=Instance.new("Folder",proxy);orb.Name="LightningOrb_"..i;orb:SetAttribute("IgnoreCharge",true)end
            a.renderRoot:SetAttribute("LightningSkin",self.purple and "Purple"or "Blue")
            emit("Passive",{Player=self.owner,Character=a.render,Root=a.renderRoot,Proxy=proxy})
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
    end
    function actor:detach()
        detach(self);driver:stop()
        if driver.owner then game.Debris:AddItem(driver.owner,20);driver.owner=nil end
    end
    function actor:cast(key,held)
        if not self.tool or self.tool.Parent~=player.Character or not driver.keys[key]then return false end
        local now=os.clock()
        if now<(self.busyUntil or 0)or now<(self.cooldowns[key]or 0)then return false end
        local cooldown=self.metadata.Cooldown[key=="M1"and "TAP"or key]or 0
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
                -- No absorption proxy: basic Z must not invent server-owned charged/hidden branches.
                payload.Proxy=nil;emit("ZHeld",payload,skill)
            elseif key=="X"then
                play("Lightning_XHold",true);emit("X",payload,skill)
            elseif key=="C"then
                -- Ordinary client73 onC aliases XHold/XFire. The dragon avatar contract is
                -- R15_CHold/CLaunch (also captured in onZ's LL3 branch); CWindup/CHold belong
                -- to Assets.Phase0.Dragon and are played by Lightning2.C, never on this avatar.
                play("Lightning_R15_CHold",true,Enum.AnimationPriority.Idle)
                skill.fxNames["LightningC_"..owner.Name]=true;emit("C",payload,skill)
            elseif key=="V"then
                play("Lightning_VHold",true)
                payload.SIZE_AND_HITBOX_MULTIPLIER=1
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
                        local flight=math.max(.05,(goal-root.Position).Magnitude/150)
                        local hitbox=part("BloxCatalogLightningProjectile",frame,flight+.5)
                        payload.Hitbox=hitbox;payload.Speed=150
                        later(flight,function()hitbox:SetAttribute("Exploding",true)end)
                        later(.05,function()play("Lightning_ZFire")end)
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
                        play("Lightning_R15_CLaunch",false,Enum.AnimationPriority.Action2)
                        payload.endPoint=goal;payload.timeUntilReachedEndPoint=.4
                        payload.distTravelledForward=(goal-root.Position).Magnitude
                        skill.rootDrivenUntil=os.clock()+.4;skill.deadline=os.clock()+2.5
                        later(.4,function()
                            -- Without a server-selected EnemyRoot, use the native miss branch.
                            local miss=table.clone(payload);miss.Stage=4;miss.Lifetime=1
                            miss.StartCFrame=CFrame.lookAt(goal,goal+frame.LookVector)
                            miss.EndCFrame=miss.StartCFrame*CFrame.new(0,0,-60)
                            emit("C",miss,skill)
                        end)
                    elseif key=="V"then
                        payload.TargetPosition=goal;payload.Duration=1;payload.Speed=1;payload.Absorbed=0
                        payload.SIZE_AND_HITBOX_MULTIPLIER=1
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
                        root.CFrame=ending+Vector3.new(0,root.Size.Y*1.5,0)
                        skill.rootDrivenUntil=os.clock()+.2
                        if os.clock()-skill.started>=.2 then
                            payload.Stage=3;payload.StartCFrame2=payload.StartCFrame;payload.CaughtRoots={}
                        end
                        -- Native tap placement applies only to the preview root. Do not pass newCF:
                        -- the native effect only applies that field for the real LocalPlayer.
                    end
                    emit(key,payload,skill)
                end,debug.traceback)
                if not ok then if driver.skill==skill then driver:finish(self)end;error(why)end
            end)
            self.tool:SetAttribute("BloxCatalogLastLocalSkill",key)
            self.tool:SetAttribute("BloxCatalogCombatError",nil)
        end)
        return true
    end
    function actor:close()close(self)end
    return actor
end
return Lightning
