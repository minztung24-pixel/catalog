local PortableModels = require(script.Parent.PortableModels)
local AngelV4 = require(script.Parent.AngelV4)
local DarkBladePreview = require(script.Parent.DarkBladePreview)
local AvatarWearables = require(script.Parent.AvatarWearables)
local FightingGunPreview = require(script.Parent.FightingGunPreview)
local NativeWeaponPoses = require(script.Parent.NativeWeaponPoses)
local LightningPreview = require(script.Parent.LightningPreview)
local Gear={}
function Gear.startSwordIdle(model,tracks)
    -- Native DarkBlade/TripleDarkBlade Unequip uses these two continuous rig clips.
    local count=0
    for _,group in ipairs(model:GetChildren())do
        if group.Name=="Right"or group.Name=="Left"or group.Name=="Head"then
            for _,entry in ipairs({{"DarkBlade","rbxassetid://15013593124"},{"Hidden","rbxassetid://15013609350"}})do
                local rig=assert(group:FindFirstChild(entry[1]),"Sword animation rig missing: "..entry[1])
                local controller=assert(rig:FindFirstChildOfClass("AnimationController"),"Sword animation controller missing")
                local animator=controller:FindFirstChildOfClass("Animator")
                if not animator then animator=Instance.new("Animator");animator.Parent=controller end
                local animation=Instance.new("Animation");animation.Name="CompanionSwordIdle";animation.AnimationId=entry[2];animation.Parent=controller
                local track=animator:LoadAnimation(animation)
                track.Looped=true;track.Priority=Enum.AnimationPriority.Idle;track:Play(.1)
                table.insert(tracks,track);count+=1
            end
        end
    end
    model:SetAttribute("WeaponIdleTrackCount",count)
    model:SetAttribute("UnequipAnimationReady",count>0)
    return count
end
function Gear.swordPoses(name)
    local result
    local ok=pcall(function()
        local shared=require(game:GetService("ReplicatedStorage").SharedComponents.WeaponToolShared)
        for _,value in pairs(debug.getupvalues(shared._rescaleTool))do
            if type(value)=="table"then
                for _,key in ipairs({name,name:lower():gsub("%s+","")})do
                    local poses=value[key]
                    if type(poses)=="table"and poses.Unequipped and typeof(poses.Unequipped.Right)=="CFrame"then result=poses;return end
                end
            end
        end
    end)
    return ok and result or nil
end
function Gear.pick(random)
    return {race=({"Shark","Draco","Cyborg"})[random:NextInteger(1,3)],wingColor="Green",
        sword=({"Dark Blade V1","Midnight Blade","Cursed Dual Katana"})[random:NextInteger(1,3)],gun="Skull Guitar"}
end
function Gear.tripleMount(model,weapon)
    local body=assert(model:FindFirstChild("LowerTorso")or model:FindFirstChild("Torso")or model:FindFirstChild("UpperTorso"))
    local attachment=body:FindFirstChild("LeftHipRigAttachment")
    local hip=attachment and attachment.Position or Vector3.new(-body.Size.X/2,-body.Size.Y/2,0)
    local target=Vector3.new(-body.Size.X/2-.15,hip.Y+.25,.1)
    local reference=DarkBladePreview.backPose(body,weapon.centerToHandle)
    local rotation=CFrame.Angles(0,math.pi/2,0)*reference.Rotation
    local group=weapon.model.Right
    local guard=group.DarkBlade:FindFirstChild("gold.002")
    assert(guard and guard:IsA("BasePart"),"Dark Blade crossguard unavailable")
    local anchor=group.Handle.CFrame:PointToObjectSpace(guard.Position)
    return CFrame.new(target)*rotation*CFrame.new(-anchor),body
end
function Gear.new(model,random,build,options)
    local choice=build or Gear.pick(random or Random.new())
    local self={entries={},tracks={}}
    local weaponAnimations={}
    local folder=Instance.new("Folder");folder.Name="CloneEquipment"
    local ok,message=pcall(function()
        if choice.race then
        AvatarWearables.stripRaceAccessories(model)
        model:SetAttribute("Race",choice.race);model:SetAttribute("DracoColor",choice.race=="Draco"and choice.wingColor or nil)
        local race=choice.race=="Angel"and AngelV4.build()or PortableModels.load(({Shark="shark",Draco="draco",Cyborg="cyborg"})[choice.race])
        model:SetAttribute("RaceVersion",choice.race=="Angel"and 4 or nil)
        race.Parent=folder
        for _,item in ipairs(race:GetChildren())do
            if choice.race=="Draco"and item.Name=="WingV2"then PortableModels.colorDraco(item,require(game.ReplicatedStorage.Assets.SkinnedRigs.Wings.DracoWings)[choice.wingColor])end
            local body=model:FindFirstChild(item:GetAttribute("RaceBody")or "")or item:GetAttribute("RaceBody")=="UpperTorso"and model:FindFirstChild("Torso")
            local handle=item:FindFirstChild(item:GetAttribute("RaceHandle")or "Handle")
            assert(body and handle,"Clone race attachment unavailable")
            local frame=item:GetAttribute("RaceC0")*item:GetAttribute("RaceC1"):Inverse()
            for _,part in ipairs(item:GetDescendants())do if part:IsA("BasePart")then
                part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.LocalTransparencyModifier=0
                table.insert(self.entries,{part=part,body=body,frame=frame*handle.CFrame:ToObjectSpace(part.CFrame),angel=item:GetAttribute("AngelWing"),level=item:GetAttribute("AngelLevel"),pivot=frame,localFrame=handle.CFrame:ToObjectSpace(part.CFrame)})
            end end
            local idle=item:FindFirstChild("Idle",true)or item.Name=="CyborgWingsV3"and item:FindFirstChildWhichIsA("Animation",true)
            local controller=item:FindFirstChildOfClass("AnimationController")
            if idle and controller then
                local animator=controller:FindFirstChildOfClass("Animator")or Instance.new("Animator",controller)
                table.insert(weaponAnimations,{animator=animator,animation=idle})
            end
        end
        end
        model:SetAttribute("Sword",choice.sword)
        if choice.gun then model:SetAttribute("Gun",choice.gun)end
        local body=assert(model:FindFirstChild("UpperTorso")or model:FindFirstChild("Torso"))
        local weapons={}
        if choice.gun then table.insert(weapons,"guitar")end
        if choice.sword then table.insert(weapons,choice.sword:match("^Dark Blade")and "sword"or choice.sword=="Triple Dark Blade"and "triple"or choice.sword=="Cursed Dual Katana"and "dual"or "midnight")end
        for _,key in ipairs(weapons)do
            local source=PortableModels.load(key)
            local itemId=key=="triple"and 1190 or key=="dual"and 1239 or 1250
            local weapon=key=="guitar"and FightingGunPreview.guitarModel(source)or DarkBladePreview.model(source,itemId)
            local singleBack=key=="sword"
            source:Destroy();weapon.model.Parent=folder
            weapon.model.Name=key=="guitar"and "CompanionSkullGuitar"or "CompanionSword"
            if key=="sword"or key=="triple"then
                DarkBladePreview.setHeld(weapon,false)
                table.insert(weaponAnimations,{model=weapon.model})
                weapon.model:SetAttribute("PoseSource",singleBack and "Dark Blade back attachment"or "Reference hip attachment")
            end
            if choice.sword=="Dark Blade V3"and key=="sword"then
                weapon.model:SetAttribute("Stage",3)
                for _,part in ipairs(weapon.model:GetDescendants())do
                    if part:IsA("BasePart")and (part.Name:lower():find("rune",1,true)or part.Name:lower():find("runa",1,true)or part.Name:lower():find("stone",1,true))then
                        part.Color=Color3.new(1,1,1);local surface=part:FindFirstChildOfClass("SurfaceAppearance");if surface then surface.Color=Color3.new(1,1,1)end
                    end
                end
            end
            local frame,tripleBody
            if key=="guitar"then frame=CFrame.new(-.2449951172,.1090087891,.6269989014,-.7071342468,-.7070792913,0,-.7070792913,.7071342468,0,0,0,-1)
            elseif key=="midnight"then frame=CFrame.new(-.0370025635,-.049987793,.6199951172,-.7071342468,.7070792913,0,-.7070792913,-.7071342468,0,0,0,1)
            elseif singleBack then
                local poses=Gear.swordPoses("Dark Blade")
                frame=poses and poses.Unequipped.Right or DarkBladePreview.backPose(body,weapon.centerToHandle)
            elseif key=="triple"or key=="sword"then
                frame,tripleBody=Gear.tripleMount(model,weapon)
            else frame=DarkBladePreview.backPose(body,weapon.centerToHandle)end
            for _,entry in ipairs(weapon.parts)do
                local mountBody,mountFrame,localFrame,motorRoot=body,frame,entry.offset,entry.rootOffset
                if key=="dual"then
                    local poses=NativeWeaponPoses["Cursed Dual Katana"].Unequipped
                    local hip=assert(DarkBladePreview.attachmentBody(model,1239,false,entry.group),"Clone katana hip unavailable")
                    local pose=assert(poses[entry.group],"Clone katana group unavailable")
                    mountBody=hip;mountFrame=CFrame.new(table.unpack(pose));localFrame=entry.groupOffset;motorRoot=entry.groupRootOffset
                elseif key=="triple"or key=="sword"and not singleBack then
                    mountBody=tripleBody
                    local spread=key=="triple"and (({Left=-1,Right=0,Head=1})[entry.group]or 0)or 0
                    local base=CFrame.new(frame.Position+Vector3.new(0,spread*.1,spread*.12))*CFrame.Angles(math.rad(spread*7),0,0)*frame.Rotation
                    mountFrame=base;localFrame=entry.groupOffset;motorRoot=entry.groupRootOffset
                end
                table.insert(self.entries,{part=entry.part,body=mountBody,frame=mountFrame*localFrame,
                    mountFrame=mountFrame,motor=entry.motor,motorRoot=motorRoot})
            end
        end
        if choice.cape then
            local player=game.Players.LocalPlayer
            local cache=player.PlayerGui:FindFirstChild("BloxCatalogCompanionAssets")
            if not cache then cache=Instance.new("Folder");cache.Name="BloxCatalogCompanionAssets";cache.Parent=player.PlayerGui end
            local character=player.Character
            local original=character and character:FindFirstChild("HunterCapeRed")
            local saved=cache:FindFirstChild("HunterCapeRed")
            if original and not saved then
                local archivable=original.Archivable;original.Archivable=true
                saved=original:Clone();original.Archivable=archivable;saved.Parent=cache
                local torso=character:FindFirstChild("UpperTorso")or character:FindFirstChild("Torso")
                for _,part in ipairs(saved:GetDescendants())do if part:IsA("BasePart")then part:SetAttribute("CloneBodyOffset",torso.CFrame:ToObjectSpace(part.CFrame))end end
            end
            assert(saved,"Hunter Cape (Red) model chưa tải; trang bị áo choàng thật một lần")
            local cape=saved:Clone();cape.Parent=folder
            for _,part in ipairs(cape:GetDescendants())do
                if part:IsA("LuaSourceContainer")or part:IsA("JointInstance")then part:Destroy()
                elseif part:IsA("BasePart")then
                    part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.LocalTransparencyModifier=0
                    table.insert(self.entries,{part=part,body=body,frame=part:GetAttribute("CloneBodyOffset")or CFrame.new(0,0,.6)})
                end
            end
            model:SetAttribute("Accessory",choice.cape)
        end
        if choice.lightningSkin then self.lightning=LightningPreview.companion(model,choice.lightningSkin);folder:SetAttribute("LightningSkinId",choice.lightningSkin)end
        local previous=model:FindFirstChild("CloneEquipment")
        if previous then previous:Destroy()end
        folder.Parent=model
        for _,entry in ipairs(weaponAnimations)do
            local animated,animationError=pcall(function()
            if entry.animator then
                local track=entry.animator:LoadAnimation(entry.animation);track.Looped=true;track:Play(.15)
                table.insert(self.tracks,track)
            else
                Gear.startSwordIdle(entry.model,self.tracks)
            end
            end)
            if not animated then folder:SetAttribute("AnimationWarning",tostring(animationError))end
        end
    end)
    if not ok then if self.lightning then self.lightning:close()end;folder:Destroy();error(message)end
    function self:refresh()end
    function self:sync()
        for _,entry in ipairs(self.entries)do if entry.part.Parent and entry.body.Parent then
            local motor=entry.motor
            local frame=motor and motor.Parent and entry.mountFrame*entry.motorRoot*motor.C0*motor.Transform*motor.C1:Inverse()or entry.frame
            if entry.angel then frame=entry.pivot*AngelV4.motion(entry.angel,entry.level,os.clock())*entry.localFrame end
            entry.part.CFrame=entry.body.CFrame*frame
        end end
    end
    function self:close()
        if self.lightning then self.lightning:close();self.lightning=nil end
        for _,track in ipairs(self.tracks)do track:Stop(0);track:Destroy()end
        table.clear(self.tracks);folder:Destroy()
    end
    self:sync()
    return self
end
return Gear
