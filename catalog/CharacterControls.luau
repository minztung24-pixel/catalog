local InstinctV2 = require(script.Parent.InstinctV2)
local Controls={}
function Controls.new(player,raceFor)
    local self={owned={},vision={},effects={},workers={},cooldowns={}}
    local storage=game.ReplicatedStorage
    local function cleanVision()
        if self.instinct then self.instinct:reset()end
        for _,node in ipairs(self.vision)do node:Destroy()end;table.clear(self.vision)
    end
    function self:activate(key)
        local character=assert(player.Character,"Wait for character")
        local root=assert(character:FindFirstChild("HumanoidRootPart"),"Wait for character")
        if key=="J"then
            local own=self.owned.aura
            if own then own:Destroy();self.owned.aura=nil;return false end
            if character:FindFirstChild("HasBuso")then return true end
            own=Instance.new("Folder");own.Name="HasBuso";own:SetAttribute("BloxCatalogOwned",true);own.Parent=character
            self.owned.aura=own;return true
        elseif key=="E"then
            if not self.instinct then self.instinct=InstinctV2.new(player)end
            return self.instinct:toggle()
        elseif key=="R"then
            if os.clock()<(self.cooldowns.R or 0)then return false end
            self.cooldowns.R=os.clock()+3
            local point=player:GetMouse().Hit.Position;local delta=point-root.Position
            delta=Vector3.new(delta.X,0,delta.Z)
            if delta.Magnitude<1 then return false end
            delta=delta.Unit*math.min(delta.Magnitude,55)
            local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances={character,workspace.CurrentCamera,workspace:FindFirstChild("_WorldOrigin")}
            local hit=workspace:Raycast(root.Position,delta,params)
            if hit then delta=delta.Unit*math.max(0,hit.Distance-3)end
            local effect=require(storage.EffectContainer.Shared.Soru)
            task.spawn(effect,{CFrame=root.CFrame,Character=character,Mode=2})
            root.CFrame+=delta
            task.spawn(effect,{CFrame=root.CFrame,Character=character,Mode=2})
            return true
        elseif key=="T"then
            if os.clock()<(self.cooldowns.T or 0)then return false end
            local race=assert(raceFor(),"Select a race")
            local aura=require(storage.FX):WaitForChild("RaceV3Auras")
            assert(aura and aura:FindFirstChild(race.legacy.."V3"),"Game chưa tải hiệu ứng kỹ năng tộc "..race.name)
            self.cooldowns.T=os.clock()+30
            local world=workspace:WaitForChild("_WorldOrigin");local before={}
            for _,node in ipairs(world:GetChildren())do before[node]=true end
            local rootBefore={};for _,node in ipairs(root:GetChildren())do rootBefore[node]=true end
            character:SetAttribute("BloxCatalogControlError",nil)
            local thread=task.spawn(function()
                local ok,message=pcall(require(storage.EffectContainer.RaceAura),{Character=character,Race=race.legacy,Index=1,Duration=6,Timestamp=require(storage.Util).MasterClock:GetTime()})
                if not ok then character:SetAttribute("BloxCatalogControlError",tostring(message))end
            end)
            table.insert(self.workers,thread)
            if race.name=="Draco"then
                table.insert(self.workers,task.spawn(function()
                    local ok,message=pcall(require(storage.EffectContainer.DracoRace.Roar),{ID=1,player=player,Head=character.Head,Duration=1.5})
                    if not ok then character:SetAttribute("BloxCatalogControlError",tostring(message))end
                end))
            end
            for _,node in ipairs(world:GetChildren())do if not before[node]and (node.Name=="RaceAuraEffect"or node.Name=="RoarModel")then table.insert(self.effects,node)end end
            for _,node in ipairs(root:GetChildren())do if not rootBefore[node]and node:IsA("Attachment")and node:FindFirstChild("Glow")then table.insert(self.effects,node)end end
            return true
        end
        error("Unknown context control")
    end
    function self:clearRace()
        for _,thread in ipairs(self.workers)do pcall(task.cancel,thread)end;table.clear(self.workers)
        for _,node in ipairs(self.effects)do node:Destroy()end;table.clear(self.effects)
        self.cooldowns.T=nil
    end
    function self:reset()
        cleanVision()
        for _,node in pairs(self.owned)do node:Destroy()end;table.clear(self.owned)
        self:clearRace()
        table.clear(self.cooldowns)
    end
    function self:close()self:reset();if self.instinct then self.instinct:close()end end
    return self
end
return Controls
