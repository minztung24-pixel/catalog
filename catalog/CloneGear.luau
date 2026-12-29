local PortableModels = require(script.Parent.PortableModels)
local DarkBladePreview = require(script.Parent.DarkBladePreview)
local AvatarWearables = require(script.Parent.AvatarWearables)
local FightingGunPreview = require(script.Parent.FightingGunPreview)
local NativeWeaponPoses = require(script.Parent.NativeWeaponPoses)
local Gear={}
function Gear.pick(random)
    return {race=({"Shark","Draco","Cyborg"})[random:NextInteger(1,3)],wingColor="Green",
        sword=({"Dark Blade V1","Midnight Blade","Cursed Dual Katana"})[random:NextInteger(1,3)],gun="Skull Guitar"}
end
function Gear.new(model,random,build)
    local choice=build or Gear.pick(random or Random.new())
    local self={entries={}}
    local folder=Instance.new("Folder");folder.Name="CloneEquipment"
    local ok,message=pcall(function()
        AvatarWearables.stripRaceAccessories(model)
        model:SetAttribute("Race",choice.race);model:SetAttribute("DracoColor",choice.race=="Draco"and choice.wingColor or nil);model:SetAttribute("Sword",choice.sword);model:SetAttribute("Gun",choice.gun)
        local race=PortableModels.load(({Shark="shark",Draco="draco",Cyborg="cyborg"})[choice.race])
        race.Parent=folder
        for _,item in ipairs(race:GetChildren())do
            if choice.race=="Draco"and item.Name=="WingV2"then PortableModels.colorDraco(item,require(game.ReplicatedStorage.Assets.SkinnedRigs.Wings.DracoWings)[choice.wingColor])end
            local body=model:FindFirstChild(item:GetAttribute("RaceBody")or "")
            local handle=item:FindFirstChild(item:GetAttribute("RaceHandle")or "Handle")
            assert(body and handle,"Clone race attachment unavailable")
            local frame=item:GetAttribute("RaceC0")*item:GetAttribute("RaceC1"):Inverse()
            for _,part in ipairs(item:GetDescendants())do if part:IsA("BasePart")then
                part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.LocalTransparencyModifier=0
                table.insert(self.entries,{part=part,body=body,frame=frame*handle.CFrame:ToObjectSpace(part.CFrame)})
            end end
            local idle=item:FindFirstChild("Idle",true)or item.Name=="CyborgWingsV3"and item:FindFirstChildWhichIsA("Animation",true)
            local controller=item:FindFirstChildOfClass("AnimationController")
            if idle and controller then
                local animator=controller:FindFirstChildOfClass("Animator")or Instance.new("Animator",controller)
                local track=animator:LoadAnimation(idle);track.Looped=true;track:Play(.15)
            end
        end
        local body=assert(model:FindFirstChild("UpperTorso")or model:FindFirstChild("Torso"))
        for _,key in ipairs({"guitar",choice.sword:match("^Dark Blade")and "sword"or choice.sword=="Cursed Dual Katana"and "dual"or "midnight"})do
            local source=PortableModels.load(key)
            local weapon=key=="guitar"and FightingGunPreview.guitarModel(source)or DarkBladePreview.model(source)
            source:Destroy();weapon.model.Parent=folder
            if choice.sword=="Dark Blade V3"and key=="sword"then
                weapon.model:SetAttribute("Stage",3)
                for _,part in ipairs(weapon.model:GetDescendants())do
                    if part:IsA("BasePart")and (part.Name:lower():find("rune",1,true)or part.Name:lower():find("runa",1,true)or part.Name:lower():find("stone",1,true))then
                        part.Color=Color3.new(1,1,1);local surface=part:FindFirstChildOfClass("SurfaceAppearance");if surface then surface.Color=Color3.new(1,1,1)end
                    end
                end
            end
            local frame
            if key=="guitar"then frame=CFrame.new(-.2449951172,.1090087891,.6269989014,-.7071342468,-.7070792913,0,-.7070792913,.7071342468,0,0,0,-1)
            elseif key=="midnight"then frame=CFrame.new(-.0370025635,-.049987793,.6199951172,-.7071342468,.7070792913,0,-.7070792913,-.7071342468,0,0,0,1)
            else frame=DarkBladePreview.backPose(body,weapon.centerToHandle)end
            for _,entry in ipairs(weapon.parts)do
                if key=="dual"then
                    local poses=NativeWeaponPoses["Cursed Dual Katana"].Unequipped
                    local hip=assert(DarkBladePreview.attachmentBody(model,1239,false,entry.group),"Clone katana hip unavailable")
                    local pose=assert(poses[entry.group],"Clone katana group unavailable")
                    table.insert(self.entries,{part=entry.part,body=hip,frame=CFrame.new(table.unpack(pose))*entry.groupOffset})
                else table.insert(self.entries,{part=entry.part,body=body,frame=frame*entry.offset})end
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
        local previous=model:FindFirstChild("CloneEquipment")
        if previous then previous:Destroy()end
        folder.Parent=model
    end)
    if not ok then folder:Destroy();error(message)end
    function self:refresh()end
    function self:sync()
        for _,entry in ipairs(self.entries)do if entry.part.Parent and entry.body.Parent then entry.part.CFrame=entry.body.CFrame*entry.frame end end
    end
    function self:close()folder:Destroy()end
    self:sync()
    return self
end
return Gear
