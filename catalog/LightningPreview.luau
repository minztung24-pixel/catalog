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
    local driver={ownedRender=true,label="Lightning",keys={M1=true,Z=true,X=true,C=true,V=true,F=true},effects={}}
    local actor=KitsunePreview.new(player,sourceFor,notify,driver)
    local attach,detach,close=actor.attach,actor.detach,actor.close
    local function ownsRender(a)
        return a.render and a.renderRoot and not a.borrowed and a.render~=player.Character
            and a.render~=sourceFor()and a.renderRoot:IsDescendantOf(a.render)
            and a.render:GetAttribute("BloxCatalogOwned")==true
    end
    function driver:animation(name)return name end
    function driver:updateUI()end
    function driver:finish(a,completed)
        local skill=self.skill;self.skill=nil
        if skill then
            if skill.hold and skill.hold.Parent then skill.hold.Value=false;skill.hold:Destroy()end
            local index=skill.hold and table.find(a.holds,skill.hold)
            if index then table.remove(a.holds,index)end
            for track in pairs(skill.tracks)do pcall(track.Stop,track,.1)end
            if not completed then for node in pairs(skill.resources)do a.proxies[node]=nil;node:Destroy()end end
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
    local function emit(name,payload,skill)
        local epoch,owner=actor.epoch,driver.owner
        actor:workVisual(function()
            if actor.epoch~=epoch or driver.owner~=owner or not actor.tool or actor.tool.Parent~=player.Character
                or skill and driver.skill~=skill then return end
            local ok,why=xpcall(function()
                assert(payload.Root==actor.renderRoot and payload.Character==actor.render and ownsRender(actor),
                    "Lightning FX requires an isolated preview rig")
                driver:effect(name,payload)
            end,debug.traceback)
            if not ok then
                if skill and driver.skill==skill then driver:finish(actor)end
                error(why)
            end
        end)
    end
    function driver:stop(a)
        self:finish(a or actor)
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
        local skill={tracks={},resources={},deadline=now+13.5};driver.skill=skill
        self.durations[key]=cooldown;self.cooldowns[key]=now+cooldown;self.busyUntil=now+.3
        local function play(name,looped)
            local track=self:playVisual(name,looped)
            if track then skill.tracks[track]=true end
        end
        self:workVisual(function()
            if driver.skill~=skill then return end
            local ok,why=xpcall(function()
            local model,root=self:visual();driver:update(self)
            local goal=self:aimAt(player:GetMouse().Hit.Position,180,key=="F")
            driver.mouse.Value=goal;self.aimRange=180;self.aimPlanar=key=="F"
            local hold=Instance.new("BoolValue",self.tool);hold.Value=true;table.insert(self.holds,hold);skill.hold=hold
            local frame=CFrame.lookAt(root.Position,goal)
            local payload={player=driver.owner,Player=driver.owner,Root=root,Character=model,Origin=root.Position,
                Proxy=driver.proxy,Holding=hold,MousePos=driver.mouse,StartCFrame=frame,EndCFrame=CFrame.new(goal),Stage=1,
                Range=180,Speed=150,Duration=1,Absorbed=0,SIZE_AND_HITBOX_MULTIPLIER=1}
            if key=="M1"then
                local targets=Instance.new("Folder",model);targets.Name="LightningM1Targets";payload.Proxy=targets
                skill.resources[targets]=true;self.proxies[targets]=true
                self:deferVisual(6,function()targets:Destroy();self.proxies[targets]=nil end)
            end
            play(({M1="Lightning_M1Loop",Z="Lightning_ZHold",X="Lightning_XHold",C="Lightning_CWindup",V="Lightning_VHold",F="Lightning_ZHold"})[key],true)
            emit(key=="M1"and "M1"or key=="Z"and "ZHeld"or key,payload,skill)
            self:chargeVisual(key,held,key=="V"and .6 or .25,function()
                if driver.skill~=skill then return end
                skill.deadline=os.clock()+1.2
                hold.Value=false
                for track in pairs(skill.tracks)do if track.Looped then track:Stop(.1)end end
                if key=="M1"then return end
                payload=table.clone(payload);payload.Stage=2
                if key=="Z"then
                    local hitbox=Instance.new("Part",workspace.CurrentCamera);hitbox.Name="BloxCatalogLightningProjectile"
                    hitbox.CFrame=frame;hitbox.Transparency=1;hitbox.CanCollide=false;hitbox.CanTouch=false;hitbox.CanQuery=false
                    payload.Hitbox=hitbox;self.proxies[hitbox]=true
                    skill.resources[hitbox]=true
                    self:deferVisual(1.2,function()hitbox:Destroy();self.proxies[hitbox]=nil end)
                    play("Lightning_ZFire")
                elseif key=="X"then
                    local cloud=Instance.new("Part",workspace.CurrentCamera);cloud.Name="BloxCatalogLightningCloudProxy"
                    cloud.Anchored=true;cloud.Transparency=1;cloud.CanCollide=false;cloud.CanTouch=false;cloud.CanQuery=false
                    cloud.CFrame=CFrame.new(goal+Vector3.new(0,40,0));payload.CloudProxy=cloud
                    payload.CloudId="BloxCatalogLightningCloud_"..game.HttpService:GenerateGUID(false)
                    payload.CloudScale=1;payload.SizeMult=1;payload.Height=40;self.proxies[cloud]=true
                    skill.resources[cloud]=true
                    self:deferVisual(5,function()cloud:Destroy();self.proxies[cloud]=nil end)
                    play("Lightning_XFire")
                elseif key=="C"then payload.Position=goal;payload.endPoint=goal;payload.EndPoint2=goal;payload.dur=.4;payload.timeUntilReachedEndPoint=.4;payload.distTravelledForward=(goal-root.Position).Magnitude
                elseif key=="V"then payload.TargetPosition=goal;play("Lightning_VFire")
                elseif key=="F"then payload.DashDist=90;payload.StartCFrame2=frame;payload.newCF=CFrame.new(goal);payload.CaughtRoots={}end
                emit(key,payload,skill)
            end)
            self.tool:SetAttribute("BloxCatalogLastLocalSkill",key)
            end,debug.traceback)
            if not ok then if driver.skill==skill then driver:finish(self)end;error(why)end
        end)
        return true
    end
    function actor:close()close(self)end
    return actor
end
return Lightning
