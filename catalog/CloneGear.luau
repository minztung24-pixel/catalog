local PortableModels = require(script.Parent.PortableModels)
local DarkBladePreview = require(script.Parent.DarkBladePreview)
local AvatarWearables = require(script.Parent.AvatarWearables)
local FightingGunPreview = require(script.Parent.FightingGunPreview)
local Gear={}
function Gear.pick(random)
    return {race="Draco",wingColor="Green",
        sword=random:NextInteger(1,2)==1 and "Dark Blade V1"or "Midnight Blade",gun="Skull Guitar"}
end
function Gear.new(model,random)
    local choice=Gear.pick(random or Random.new())
    local self={entries={}}
    local folder=Instance.new("Folder");folder.Name="CloneEquipment"
    local ok,message=pcall(function()
        AvatarWearables.stripRaceAccessories(model)
        model:SetAttribute("Race",choice.race);model:SetAttribute("DracoColor",choice.wingColor);model:SetAttribute("Sword",choice.sword);model:SetAttribute("Gun",choice.gun)
        local race=PortableModels.load("draco")
        race.Parent=folder
        for _,item in ipairs(race:GetChildren())do
            if item.Name=="WingV2"then PortableModels.colorDraco(item,require(game.ReplicatedStorage.Assets.SkinnedRigs.Wings.DracoWings)[choice.wingColor])end
            local body=model:FindFirstChild(item:GetAttribute("RaceBody")or "")
            local handle=item:FindFirstChild(item:GetAttribute("RaceHandle")or "Handle")
            assert(body and handle,"Clone race attachment unavailable")
            local frame=item:GetAttribute("RaceC0")*item:GetAttribute("RaceC1"):Inverse()
            for _,part in ipairs(item:GetDescendants())do if part:IsA("BasePart")then
                part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.LocalTransparencyModifier=0
                table.insert(self.entries,{part=part,body=body,frame=frame*handle.CFrame:ToObjectSpace(part.CFrame)})
            end end
            local idle=item:FindFirstChild("Idle",true);local controller=item:FindFirstChildOfClass("AnimationController")
            if idle and controller then
                local animator=controller:FindFirstChildOfClass("Animator")or Instance.new("Animator",controller)
                local track=animator:LoadAnimation(idle);track.Looped=true;track:Play(.15)
            end
        end
        local body=assert(model:FindFirstChild("UpperTorso")or model:FindFirstChild("Torso"))
        for _,key in ipairs({"guitar",choice.sword=="Dark Blade V1"and "sword"or "midnight"})do
            local source=PortableModels.load(key)
            local weapon=key=="guitar"and FightingGunPreview.guitarModel(source)or DarkBladePreview.model(source)
            source:Destroy();weapon.model.Parent=folder
            local frame
            if key=="guitar"then frame=CFrame.new(-.2449951172,.1090087891,.6269989014,-.7071342468,-.7070792913,0,-.7070792913,.7071342468,0,0,0,-1)
            elseif key=="midnight"then frame=CFrame.new(-.0370025635,-.049987793,.6199951172,-.7071342468,.7070792913,0,-.7070792913,-.7071342468,0,0,0,1)
            else frame=DarkBladePreview.backPose(body,weapon.centerToHandle)end
            for _,entry in ipairs(weapon.parts)do table.insert(self.entries,{part=entry.part,body=body,frame=frame*entry.offset})end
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
