local KitsunePreview = require(script.Parent.KitsunePreview)
local PortableModels = require(script.Parent.PortableModels)
local LightningPreview = require(script.Parent.LightningPreview)
local North={}
function North.supports(item)return item and item.id=="1771"and item.skinId=="1780"end
function North.icon()
    local sprite=assert(require(game.ReplicatedStorage.ItemConfig).tryGet(1780).Skin.EquippedAdorneeSprite)
    return {icon=sprite.Image,iconRectOffset=sprite.ImageRectOffset and {sprite.ImageRectOffset.X,sprite.ImageRectOffset.Y},
        iconRectSize=sprite.ImageRectSize and {sprite.ImageRectSize.X,sprite.ImageRectSize.Y}}
end
local function value(parent,class,name,initial)
    local node=parent:FindFirstChild(name)
    if not node then node=Instance.new(class);node.Name=name;node.Parent=parent end
    node.Value=initial;return node
end
function North.new(player,sourceFor,notify)
    local storage=game:GetService("ReplicatedStorage")
    local driver={label="Frostbound",ownedRender=true,floorDistance=38,keys={M1=true,Z=true,X=true,C=true,V=true,F=true},effects={}}
    local actor=KitsunePreview.new(player,sourceFor,notify,driver)
    local attach,detach=actor.attach,actor.detach
    local function current()return actor.tool and actor.tool.Parent==player.Character and not actor.closed end
    local function emit(name,payload)
        actor:workVisual(function()
            if not current()or payload.Character and payload.Character~=actor.render then return end
            local fn=driver.effects[name]
            if not fn then fn=require(require(storage.Effect).getModule("Dragon2."..name));driver.effects[name]=fn end
            local identity=type(getthreadidentity)=="function"and getthreadidentity()
            if identity and type(setthreadidentity)=="function"then setthreadidentity(2)end
            local ok,why=xpcall(fn,debug.traceback,payload)
            if identity and type(setthreadidentity)=="function"then setthreadidentity(identity)end
            if not ok then actor.tool:SetAttribute("BloxCatalogCombatError",tostring(why));if notify then notify("Frostbound: "..tostring(why))end end
        end)
    end
    function driver:animation(name)return name end
    function driver:pose(a,name,looped)
        if not a.transformed then
            local track=a:playVisual(name,looped);track.Priority=Enum.AnimationPriority.Action4;return track
        end
        local north=assert(a.render:FindFirstChild("WesternDragonRig"))
        local animator=north.Rig.AnimationController.Animator
        if self.poseAnimator~=animator then self:clearPoses();self.poseAnimator=animator end
        self.poseTracks=self.poseTracks or {}
        local track=self.poseTracks[name]
        if not track then
            track=animator:LoadAnimation(require(storage.Util.Anims):GetRaw(name));self.poseTracks[name]=track
        end
        if self.poseTrack and self.poseTrack~=track then self.poseTrack:Stop(.1)end
        self.poseTrack=track;track.Looped=looped==true;track.Priority=Enum.AnimationPriority.Action4;track:Play(.1)
        a.tool:SetAttribute("BloxCatalogCombatAnimation",name)
        return track
    end
    function driver:clearPoses()
        for _,track in pairs(self.poseTracks or {})do track:Stop();track:Destroy()end
        self.poseTracks=nil;self.poseAnimator=nil;self.poseTrack=nil
    end
    function driver:clearLocomotion()
        for _,track in pairs(self.locomotionTracks or {})do track:Stop();track:Destroy()end
        self.locomotionTracks=nil;self.locomotionRender=nil
    end
    function driver:syncLocomotion(a)
        if a.transformed then self:clearLocomotion();return end
        if self.locomotionRender~=a.render then
            self:clearLocomotion();self.locomotionRender=a.render;self.locomotionTracks={}
            for name,entry in pairs(a.tracks)do
                if name:match("^base")then entry.track:Stop()end
            end
        end
        local humanoid=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        local animator=humanoid and humanoid:FindFirstChildOfClass("Animator")
        local live={}
        for _,source in ipairs(animator and animator:GetPlayingAnimationTracks()or {})do
            local name=source.Animation and source.Animation.Name:lower()or ""
            local movement=name:find("dash",1,true)or name:find("dodge",1,true)or name:find("jump",1,true)or name:find("fall",1,true)
            if source.Animation and (not self.skill or movement or source.Priority.Value<=Enum.AnimationPriority.Movement.Value)then
                local copy=self.locomotionTracks[source]
                if not copy then copy=a.animator:LoadAnimation(source.Animation);self.locomotionTracks[source]=copy end
                copy.Looped=source.Looped;copy.Priority=source.Priority
                if not copy.IsPlaying then copy:Play(.1)end
                copy:AdjustWeight(source.WeightCurrent,.1);copy:AdjustSpeed(source.Speed)
                if math.abs(copy.TimePosition-source.TimePosition)>.15 then copy.TimePosition=source.TimePosition end
                live[source]=true
            end
        end
        for source,copy in pairs(self.locomotionTracks)do
            if not live[source]then copy:Stop(.1);copy:Destroy();self.locomotionTracks[source]=nil end
        end
    end
    function driver:updateUI(a)
        if not current()then return end
        local controller=require(storage.Controllers.ToolSkills)
        if not controller.IsInitialized or not controller:GetIfBound(a.tool)or self.skillOverride then return end
        local binding=require(storage.Controllers.UI.Skills):GetBinding()
        if not binding then return end
        local rows={}
        for _,row in ipairs(binding.Skills)do
            local key=row.Key;local copy=table.clone(row)
            copy.ReadCooldown=function()
                local deadline=a.cooldowns[key]or 0
                return deadline==math.huge and 1 or math.clamp((deadline-os.clock())/math.max(.001,a.durations[key]or 0),0,1)
            end
            copy.OnActivated=function()if current()then a:cast(key,false)end end
            table.insert(rows,copy)
        end
        self.skillOverride={Title="FROSTBOUND",Skills=rows,Tap=binding.Tap}
        controller:SetOverride(a.tool,self.skillOverride)
    end
    function driver:prepareVisual(model)
        local old=model:FindFirstChild("LightningOrbs");if old then old:Destroy()end
    end
    function driver:locomotion()end
    function driver:frame(a,frame)
        if a.transformed then frame=KitsunePreview.displayFrame(player.Character,a.render)
        else
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        frame=root and root.CFrame or frame
        end
        return self.skill and a.aimYaw and CFrame.new(frame.Position)*a.aimYaw or frame
    end
    function driver:stop()
        self:clearPoses()
        self:clearLocomotion()
        if self.pin then self.pin:Disconnect();self.pin=nil end
        if self.skillOverride and actor.tool then
            require(storage.Controllers.ToolSkills):SetOverride(actor.tool,nil);self.skillOverride=nil
        end
        if self.skill then
            if self.skill.hold then self.skill.hold.Value=false end
            if actor.render then
                if self.effects["TransformedNorth.Z"]then pcall(self.effects["TransformedNorth.Z"],{ID=4,Character=actor.render})end
                if self.skill.cast then
                    for name,id in pairs({["TransformedNorth.X"]=3,["TransformedNorth.C"]=3,["TransformedNorth.F"]=2})do
                        if self.effects[name]then pcall(self.effects[name],{ID=id,Cast=self.skill.cast})end
                    end
                end
            end
            self.skill=nil
        end
        if self.dress then self.dress();self.dress=nil end
        if self.walk then self.walk:Stop();self.walk:Destroy();self.walk=nil end
        self.rigModel=nil;self.rigJoints=nil;self.form=nil
        if self.movement then self.movement:close();self.movement=nil end
        if self.camera then
            player.CameraMinZoomDistance=self.camera.min;player.CameraMaxZoomDistance=self.camera.max
            if self.camera.humanoid.Parent then self.camera.humanoid.CameraOffset=self.camera.offset end
            self.camera=nil
        end
    end
    function driver:move(delta,duration)
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root or delta.Magnitude<.01 then return end
        local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={player.Character,workspace.CurrentCamera,workspace:FindFirstChild("_WorldOrigin")}
        local hit=workspace:Raycast(root.Position,delta,params)
        if hit then delta=delta.Unit*math.max(0,hit.Distance-3)end
        if self.movement then self.movement:close()end
        self.movement=LightningPreview.motion(root,root.CFrame+delta,duration,current)
    end
    function driver:transformedVisual()
        local source=sourceFor()or player.Character
        local saved=source.Archivable;source.Archivable=true;local model=source:Clone();source.Archivable=saved
        for _,n in ipairs(model:GetDescendants())do
            if n:IsA("LuaSourceContainer")or n:IsA("Tool")then n:Destroy()
            elseif n:IsA("BasePart")then n.Transparency=1
            elseif n:IsA("Decal")then n.Transparency=1
            elseif n:IsA("ParticleEmitter")or n:IsA("Beam")or n:IsA("Trail")then n.Enabled=false end
        end
        local humanoid=model:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.AutomaticScalingEnabled=false end
        local prefab=PortableModels.load("north")
        local accessory=assert(prefab:FindFirstChild("WesternDragonRig"))
        accessory:SetAttribute("DragonForm","North")
        accessory.Parent=model;prefab:Destroy()
        local root=assert(model:FindFirstChild("HumanoidRootPart"));local handle=assert(accessory:FindFirstChild("Handle"))
        if humanoid then humanoid.HipHeight=self.floorDistance-root.Size.Y/2 end
        local pivot=Instance.new("Model");accessory.Parent=pivot;pivot.PrimaryPart=handle
        pivot:PivotTo(root.CFrame*CFrame.new(0,-1.078125,0));accessory.Parent=model;pivot:Destroy()
        local weld=Instance.new("Weld");weld.Name="BloxCatalogNorthWeld";weld.Part0=root;weld.Part1=handle
        weld.C0=CFrame.new(0,-1.078125,0);weld.Parent=handle
        root:SetAttribute("NorthDragonSkin","NSTDSKINfrostbound")
        return model
    end
    function driver:syncRig(a)
        local north=a.transformed and a.render:FindFirstChild("WesternDragonRig")
        if not north then return end
        if self.rigModel~=north then
            self.rigModel=north;self.rigJoints={}
            for _,n in ipairs(north:GetDescendants())do
                if n:IsA("BasePart")then n.Anchored=true
                elseif n:IsA("AlignPosition")or n:IsA("AlignOrientation")then n.Enabled=false
                elseif n:IsA("Motor6D")and n.Part0 and n.Part1 then table.insert(self.rigJoints,n)end
            end
            self.rigUtil=require(require(storage.Effect).getModule("Dragon2.TransformedNorth.Rig"))
        end
        north.Handle.CFrame=a.renderRoot.CFrame*CFrame.new(0,-1.078125,0)
        for _=1,3 do for _,joint in ipairs(self.rigJoints)do
            joint.Part1.CFrame=joint.Part0.CFrame*joint.C0*joint.Transform*joint.C1:Inverse()
        end end
        local rig=north:FindFirstChild("Rig")
        local mouth=self.rigUtil.mouthPosition(north:FindFirstChild("Neck8",true))
        if rig and mouth then
            for _,name in ipairs({"HeadProxy","HeadProxy1"})do
                local part=rig:FindFirstChild(name)
                if part then part.CFrame=CFrame.lookAt(mouth,mouth+a.renderRoot.CFrame.LookVector)end
            end
        end
    end
    function driver:update(a)
        if not current()then return end
        if not a.renderRoot then a:visual()end
        if not a.renderRoot then return end
        a.activeUntil=math.huge;a.meter=100
        a.renderRoot:SetAttribute("NorthDragonSkin","NSTDSKINfrostbound")
        if self.mouse then self.mouse.Value=player:GetMouse().Hit.Position end
        if self.headAim then self.headAim.Value=a.renderRoot.CFrame.LookVector end
        if self.form~=a.render then
            if self.walk then self.walk:Stop();self.walk:Destroy();self.walk=nil end
            if self.pin then self.pin:Disconnect();self.pin=nil end
            local root=a.renderRoot
            root.Anchored=true
            self.pin=root:GetPropertyChangedSignal("Anchored"):Connect(function()if root.Parent and not root.Anchored then root.Anchored=true end end)
            if self.dress then self.dress();self.dress=nil end
            self.form=a.render
            local north=a.render:FindFirstChild("WesternDragonRig")
            if north then self.dress=require(require(storage.Effect).getModule("Dragon2.TransformedNorth.Preview")).dress(a.render,north)end
        end
        self:syncRig(a)
        self:syncLocomotion(a)
        if a.transformed then
            local north=a.render:FindFirstChild("WesternDragonRig")
            local moving=not self.skill and player.Character.Humanoid.MoveDirection.Magnitude>.05
            if moving and not self.walk then
                local animations=require(storage.EffectContainer.Dragon2.Controllers.DragonFlight.FlightAnimations)
                self.walk=north.Rig.AnimationController.Animator:LoadAnimation(require(storage.Util.Anims):GetRaw(animations.NORTHERN_WALK))
                self.walk.Looped=true;self.walk.Priority=Enum.AnimationPriority.Movement;self.walk:Play(.15)
            elseif not moving and self.walk then self.walk:Stop(.15);self.walk:Destroy();self.walk=nil end
        end
        if a.transformed and not self.camera then
            local humanoid=player.Character:FindFirstChildOfClass("Humanoid")
            self.camera={min=player.CameraMinZoomDistance,max=player.CameraMaxZoomDistance,offset=humanoid.CameraOffset,humanoid=humanoid}
            humanoid.CameraOffset=Vector3.new(0,35,0);player.CameraMaxZoomDistance=math.max(250,player.CameraMaxZoomDistance);player.CameraMinZoomDistance=100
        elseif not a.transformed and self.camera then
            local saved=self.camera;self.camera=nil
            player.CameraMinZoomDistance=saved.min;player.CameraMaxZoomDistance=saved.max
            if saved.humanoid.Parent then saved.humanoid.CameraOffset=saved.offset end
        end
    end
    function actor:attach(tool,metadata)
        attach(self,tool,metadata)
        local previous=player.Character and player.Character:FindFirstChild("LightningOrbs")
        if previous then
            driver.suspended={proxy=previous,character=player.Character}
            previous.Parent=player:FindFirstChildOfClass("PlayerGui")
        end
        driver.hold=value(tool,"BoolValue","Holding",false)
        driver.mouse=value(tool,"Vector3Value","MousePos",Vector3.zero)
        driver.headAim=value(tool,"Vector3Value","HeadAim",Vector3.new(0,0,-1))
        value(tool,"BoolValue","IsTransformed",false)
        value(tool,"NumberValue","Rage",100);value(tool,"NumberValue","Fury",100)
        self.transformed=false;self.meter=100
        self:visual();driver:update(self)
    end
    function actor:detach()
        driver:stop();detach(self)
        local saved=driver.suspended;driver.suspended=nil
        if saved and saved.proxy.Parent and saved.character==player.Character then
            saved.proxy.Parent=saved.character
            local root=saved.character:FindFirstChild("HumanoidRootPart")
            if root then
                local ok,why=pcall(require(storage.EffectContainer.Lightning2.Passive),{
                    Player=player,Character=saved.character,Root=root,Proxy=saved.proxy})
                if not ok then warn("[Blox Catalog] Lightning restore: "..tostring(why))end
            end
        elseif saved and saved.proxy.Parent then
            if saved.character.Parent then saved.proxy.Parent=saved.character else saved.proxy:Destroy()end
        end
        if driver.owner then driver.owner:Destroy();driver.owner=nil end
        driver.scopeModel=nil;driver.form=nil
    end
    local function scope()
        local model,root=actor:visual()
        if driver.scopeModel~=model then
            if driver.owner then driver.owner:Destroy()end
            local owner=Instance.new("Folder");owner.Name="BloxCatalogNorth_"..game.HttpService:GenerateGUID(false);owner.Parent=workspace.CurrentCamera
            local palette=Instance.new("Folder");palette.Name="DragonFruitVFXColor";palette.Parent=owner
            for _,name in ipairs({"Default","Shifted"})do local channel=Instance.new("Folder");channel.Name=name;channel.Parent=palette end
            require(storage.Util.SkinVFX).updateVFXFolder(palette,1780)
            local proxy={Name=owner.Name,Character=model,Parent=owner.Parent,SourcePlayer=owner,CharacterRemoving=model.Destroying}
            function proxy:FindFirstChild(...)return owner:FindFirstChild(...)end
            function proxy:WaitForChild(...)return owner:WaitForChild(...)end
            function proxy:GetAttribute(...)return owner:GetAttribute(...)end
            function proxy:SetAttribute(...)return owner:SetAttribute(...)end
            function proxy:IsA(name)return name=="Player"end
            function proxy:GetFullName()return owner.Name end
            local tool=Instance.new("Tool");tool.Name="Dragon-Dragon";tool.RequiresHandle=false;tool.Enabled=false;tool.Parent=model
            driver.hold=value(tool,"BoolValue","Holding",false)
            driver.mouse=value(tool,"Vector3Value","MousePos",Vector3.zero)
            driver.headAim=value(tool,"Vector3Value","HeadAim",root.CFrame.LookVector)
            value(tool,"BoolValue","IsTransformed",actor.transformed==true)
            value(model,"BoolValue","Dragon",actor.transformed==true)
            driver.owner,driver.player,driver.tool,driver.scopeModel=owner,proxy,tool,model
        end
        return model,root,driver.player,driver.tool
    end
    local function serverTime()return workspace:GetServerTimeNow()end
    local function finish(skill)
        if driver.skill~=skill then return end
        skill.hold.Value=false;driver.skill=nil
        if driver.poseTrack and driver.poseTrack.Looped then driver.poseTrack:Stop(.15)end
        if actor.activeTrack and actor.activeTrack.Looped then actor.activeTrack:Stop(.15);actor.activeTrack=nil end
        if actor.cooldowns[skill.key]==math.huge then actor.cooldowns[skill.key]=os.clock()+(actor.durations[skill.key]or 0)end
        actor.busyUntil=os.clock()+.25;actor.charge=nil
    end
    function actor:cast(key,held)
        if not current()or not driver.keys[key]or driver.skill or os.clock()<(self.cooldowns[key]or 0)then return false end
        local model,root,owner,tool=scope()
        self.aimRange=320;self.aimPlanar=false
        local goal=self:aimAt(player:GetMouse().Hit.Position,key=="M1"and 300 or 320,false)
        local forward=Vector3.new(goal.X-root.Position.X,0,goal.Z-root.Position.Z)
        forward=forward.Magnitude>.01 and forward.Unit or root.CFrame.LookVector
        local skill={key=key,hold=driver.hold,cast=math.random(100000000,999999999),started=os.clock()}
        driver.skill=skill;skill.hold.Value=true
        self.durations[key]=self.metadata.Cooldown[key=="M1"and "TAP"or key]or 0
        self.cooldowns[key]=math.huge;self.busyUntil=math.huge
        local payload={Character=model,Root=root,player=owner,Player=owner,plr=owner,Tool=tool,
            Holding=skill.hold,HoldValue=skill.hold,Mouse=driver.mouse,UserMouse=driver.mouse,
            Humanoid=model:FindFirstChildOfClass("Humanoid"),Time=serverTime(),Cast=skill.cast}
        local function send(name,extra)
            local data=table.clone(payload);for k,v in pairs(extra or {})do data[k]=v end;emit(name,data)
        end
        local function later(delay,callback)self:deferVisual(delay,function()if driver.skill==skill then callback()end end)end
        local function release()
            if driver.skill~=skill then return end
            skill.hold.Value=false
            local target=driver.mouse.Value;local now=serverTime()
            if key=="Z"then driver:pose(self,self.transformed and "Northern Dragon Northern Z Release"or "Dragon2ZFire")
            elseif key=="X"then driver:pose(self,self.transformed and "Northern Dragon Northern X Release"or "Dragon2XDash")
            elseif key=="C"then
                if self.transformed then driver:pose(self,"Northern Dragon Northern C Release")
                elseif self.activeTrack then self.activeTrack:Stop(.15)end
            elseif key=="F"then driver:pose(self,self.transformed and "Northern Dragon Northern F ReleaseLoop"or "Dragon2FDash",self.transformed)end
            if key=="Z"then
                if self.transformed then send("TransformedNorth.Z",{ID=3,Target=target,Converge=.12,At=os.clock()-skill.started})end
                local head=self.transformed and model.WesternDragonRig.Rig:FindFirstChild("HeadProxy")or model:FindFirstChild("Head")or root
                local frame=CFrame.lookAt(head.Position,target)
                send("Z",{ID=2,Head=head,CFrame=frame,ExplosionPosition=target,Distance=(head.Position-target).Magnitude,
                    Scale=self.transformed and 1.5 or 1,SuperCharge=self.transformed and 2 or nil,Offset=CFrame.new(0,0,-2),
                    Life=.18,chargeTime=os.clock()-skill.started,SpawnTime=now,RayData={Hit=false,Water=false,Norm=Vector3.yAxis},
                    TrinityHeld=self.transformed or nil,Transformed=self.transformed and model.Dragon or nil})
                later(2,function()finish(skill)end)
            elseif key=="X"then
                if self.transformed then
                    local origin=root.Position;local ending=origin+forward*math.min(280,(target-origin).Magnitude)
                    send("TransformedNorth.X",{ID=6,From=origin,To=ending,Look=forward,Scale=.55,Dash=.4,Grip=Vector3.new(0,10,-70),Pin=Vector3.new(0,10,-165),Time=now})
                    local apex=ending+Vector3.yAxis*330
                    later(.4,function()send("TransformedNorth.X",{ID=7,Combo=false,Rise=.5,Spin=.45,Slashes=5,SlashTime=.2,SlashHit=.7,Apex=apex,Time=serverTime()})end)
                    later(1.4,function()send("TransformedNorth.X",{ID=8,Apex=apex,Target=target,Normal=Vector3.yAxis,Freeze=.45,BlastAfter=.35,DropTime=.36,Accel=3,Time=serverTime()})end)
                    later(4,function()finish(skill)end)
                else
                    local height=payload.Humanoid.HipHeight+root.Size.Y/2
                    if payload.Humanoid.RigType==Enum.HumanoidRigType.R6 then
                        local leg=model:FindFirstChild("Left Leg");height+=leg and leg.Size.Y or 2
                    end
                    send("X",{ID=2,Look=CFrame.lookAt(root.Position,root.Position+forward),Time=now,Duration=.4,ExternalMotion=root,
                        AimPosition=target,DashSpeed=200,Height=height,Hit=false})
                    driver:move(forward*80,.4)
                    later(.5,function()finish(skill)end)
                end
            elseif key=="C"then
                if self.transformed then
                    send("TransformedNorth.C",{ID=1,Center=target,Mouth=root.Position+Vector3.yAxis*90,Facing=forward,Normal=Vector3.yAxis,
                        Seed=math.random(1,9999999),Time=now,Timeline={charge=6.37,allOut=.31,draw=1.02,connected=2.22,roarHit=.2,
                            portals=0,ignite=.77,boom=8.285,land=7.92,drop=.34,lock=1.72,fire=7.57,landed=.72,realm=3.42}})
                    later(2.22,function()send("TransformedNorth.C",{ID=2,Miss=true})end)
                    later(10,function()send("TransformedNorth.C",{ID=3});finish(skill)end)
                else later(.5,function()finish(skill)end)end
            elseif key=="F"then
                if self.transformed then
                    local from=root.Position;local top=from+forward*180+Vector3.yAxis*150
                    send("TransformedNorth.F",{ID=1,Mode="Air",From=from,Top=top,Handover=top+forward*10,Forward=forward,
                        Start=CFrame.lookAt(from,from+forward),Crouch=false,Time=now,
                        Timeline={crouch=0,flightSpeed=150,aegisEnd=6.295,spinEnd=1.015,leap=.75,spinAt=.465,glideSpeed=50,engulfAt=.795,blowAt=1.295}})
                    driver:move(top-from,.75)
                    later(6.5,function()finish(skill)end)
                else send("F",{Stage=1,Look=root.CFrame});driver:move(forward*90,.6);later(.6,function()finish(skill)end)end
            elseif key~="M1"then finish(skill)end
        end
        if key=="V"then
            if not self.transformed then driver:pose(self,"Dragon2VHybrid")end
            if not self.transformed then
                local floor=root.CFrame*CFrame.new(0,-(payload.Humanoid.HipHeight+root.Size.Y/2),0)
                send("TransformedNorth.V",{hrp=root,started=serverTime(),floor=floor,floorNormal=Vector3.yAxis,airborne=false,casterHeight=payload.Humanoid.HipHeight+root.Size.Y/2})
            end
            later(1.7,function()
                local previous=self.transformed;self.transformed=not previous
                local ok,why=pcall(self.rebuildVisual,self)
                if not ok then
                    self.transformed=previous;pcall(self.rebuildVisual,self);finish(skill);error(why)
                end
                driver.scopeModel=nil;scope();driver:update(self)
                if self.transformed then driver:pose(self,"North Dragon Transformation")end
                later(1,function()finish(skill)end)
            end)
        elseif key=="M1"then
            if self.transformed then
                driver:pose(self,"Northern Dragon North Z Start")
                send("Transformed.M1",{NorthernIce=true,Head=model.WesternDragonRig.Rig.HeadProxy,Holding=skill.hold,
                    headAim=driver.headAim,Lifetime=2,MaxDistance=300,realMaxDistance=300,percentageofMax=1,FadeIn=.3,FadeOut=1.2,position=root.Position})
                self.charge={key=key,release=function()skill.hold.Value=false;later(1.2,function()finish(skill)end)end}
                later(2,function()skill.hold.Value=false;finish(skill)end)
            else
                self.comboIndex=(self.comboIndex or 0)%3+1
                driver:pose(self,"Dragon2M"..self.comboIndex)
                send("M1",{Combo=self.comboIndex,MaxCombo=3,CFrame=root.CFrame});later(.35,function()finish(skill)end)
            end
        else
            local poses=self.transformed and {Z="Northern Dragon North Z Start",X="Northern Dragon Northern X Charge",C="Northern Dragon Northern C Charge",F="Northern Dragon Northern F Charge"}
                or {Z="Dragon2ZCharge",X="Dragon2XCharge",C="Dragon2CJump",F="Dragon2FWindup"}
            driver:pose(self,assert(poses[key]),key=="Z"or key=="X")
            if key=="C"and not self.transformed then later(.2,function()if skill.hold.Value then driver:pose(self,"Dragon2CLoop",true)end end)end
            if key=="Z"then
                if self.transformed then
                    send("TransformedNorth.Z",{ID=1})
                    later(.3,function()if skill.hold.Value then send("TransformedNorth.Z",{ID=2,Seed=math.random()*999,
                        Wild={Drift=35,Spin=.55,Reach=1.5,Lag=.07,CenterFollow=14,ChaosRamp=5,Converge=.12,Radius=130,RadiusSwing=.65,
                            ChaosGrowth=.5,NormalFollow=8,AimRange=400,Jitter=1.4,GrowTime=.12,Rate=.9}})end end)
                else send("Z",{ID=1,Head=model:FindFirstChild("Head")or root,Start=serverTime(),Charge=1,WindUp=.35,Offset=CFrame.new(0,0,-2)})end
            elseif key=="X"and not self.transformed then send("X",{ID=1,ChargeTime=.35})
            elseif key=="C"and not self.transformed then
                send("C",{ID=1,Position=root.Position})
                send("C",{ID=2,Timestamp=serverTime(),Life=.5,Dist=150,Devi=8,Dely=.1,HoldMin=.4,HoldMax=8})
            elseif key=="F"and not self.transformed then send("F",{Stage=0,Boost=true})end
            self.charge={key=key,release=release};later(held and 8 or .35,function()if self.charge and self.charge.key==key then self:releaseCharge(key)end end)
        end
        self.tool:SetAttribute("BloxCatalogLastLocalSkill",key)
        return true
    end
    return actor
end
return North
