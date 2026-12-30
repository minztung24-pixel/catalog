local Catalog = require(script.Parent.Catalog)
local Players=game:GetService("Players")
local Collection=game:GetService("CollectionService")
local Vision={}
function Vision.ratio(current,maximum)
    if type(current)~="number"or current~=current or type(maximum)~="number"or maximum~=maximum or maximum<=0 then return 0 end
    return math.clamp(current/maximum,0,1)
end
function Vision.equipment(model,owner)
    local rows,seen={},{}
    local function add(name)
        if type(name)~="string"or name==""or seen[name]then return end
        seen[name]=true
        local id=Catalog.byToolName[name]or Catalog.byToolName[name:gsub(" V%d$","")]
        table.insert(rows,{name=name,item=id and Catalog.byId[id]or nil})
    end
    for _,key in ipairs({"DevilFruit","FightingStyle","Sword","Gun","Accessory","Race"})do
        local name=model:GetAttribute(key)
        if not name and owner then
            local data=owner:FindFirstChild("Data");local node=data and data:FindFirstChild(key)
            name=node and node:IsA("StringValue")and node.Value or nil
        end
        add(name)
    end
    for _,container in ipairs({model,owner and owner:FindFirstChildOfClass("Backpack")or model})do
        for _,tool in ipairs(container:GetChildren())do if tool:IsA("Tool")then add(tool.Name)end end
    end
    return rows
end
function Vision.targets(player)
    local targets={}
    local function add(model)
        if typeof(model)=="Instance"and model:IsA("Model")and model~=player.Character and model.Parent
            and model:FindFirstChildOfClass("Humanoid")and model:FindFirstChild("HumanoidRootPart")then targets[model]=true end
    end
    for _,peer in ipairs(Players:GetPlayers())do add(peer.Character)end
    for _,name in ipairs({"Characters","Enemies"})do
        local folder=workspace:FindFirstChild(name)
        if folder then for _,model in ipairs(folder:GetChildren())do add(model)end end
    end
    for _,model in ipairs(Collection:GetTagged("BloxCatalogObservationTarget"))do add(model)end
    return targets
end
local function overlay(model)
    local gui=Instance.new("BillboardGui");gui.Name="BloxCatalogInstinctV2";gui.Adornee=model.HumanoidRootPart
    gui.Size=UDim2.fromOffset(180,94);gui.AlwaysOnTop=true;gui.MaxDistance=200
    gui.StudsOffsetWorldSpace=Vector3.new(0,-3.2,0);gui.Parent=model.HumanoidRootPart
    local function bar(name,y,color)
        local back=Instance.new("Frame");back.Name=name;back.BorderSizePixel=0;back.BackgroundColor3=Color3.fromRGB(20,28,35)
        back.BackgroundTransparency=.15;back.Position=UDim2.fromOffset(10,y);back.Size=UDim2.fromOffset(160,7);back.Parent=gui
        local fill=Instance.new("Frame");fill.Name="Fill";fill.BorderSizePixel=0;fill.BackgroundColor3=color
        fill.Size=UDim2.fromScale(1,1);fill.Parent=back;return fill
    end
    local function label(name,y,height)
        local node=Instance.new("TextLabel");node.Name=name;node.Font=Enum.Font.SourceSansSemibold
        node.TextSize=11;node.TextColor3=Color3.new(1,1,1);node.TextStrokeTransparency=.3;node.RichText=false
        node.BackgroundTransparency=1;node.Position=UDim2.fromOffset(0,y);node.Size=UDim2.new(1,0,0,height);node.Parent=gui;return node
    end
    local health=bar("Health",0,Color3.fromRGB(55,255,30))
    local energy=bar("Energy",9,Color3.fromRGB(0,190,238))
    local stats=label("Stats",17,15)
    local gear=label("Equipment",61,30);gear.TextWrapped=true
    local icons=Instance.new("Frame");icons.Name="Icons";icons.BackgroundTransparency=1
    icons.Position=UDim2.fromOffset(10,34);icons.Size=UDim2.fromOffset(160,26);icons.Parent=gui
    local highlight=Instance.new("Highlight");highlight.Name="BloxCatalogInstinctTarget";highlight.Adornee=model
    highlight.FillTransparency=.85;highlight.OutlineColor=Color3.fromRGB(200,240,255)
    highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;highlight.Parent=gui
    return {gui=gui,health=health,energy=energy,stats=stats,gear=gear,icons=icons}
end
local function energyFor(model,owner)
    local value=model:FindFirstChild("Energy")or owner and owner:FindFirstChild("Energy")
    local current=tonumber(model:GetAttribute("Energy"))
    local maximum=tonumber(model:GetAttribute("MaxEnergy"))
    if value and(value:IsA("NumberValue")or value:IsA("IntValue"))then
        current=value.Value;maximum=value:GetAttribute("MaxValue")or value:GetAttribute("MaxEnergy")or maximum
    end
    if not maximum then
        local node=model:FindFirstChild("MaxEnergy")or owner and owner:FindFirstChild("MaxEnergy")
        maximum=node and(node:IsA("NumberValue")or node:IsA("IntValue"))and node.Value or nil
    end
    return current,maximum
end
function Vision.new(player)
    local self={entries={},enabled=false,elapsed=0}
    local function clear()
        for _,entry in pairs(self.entries)do entry.gui:Destroy()end;table.clear(self.entries)
        if self.tint then self.tint:Destroy();self.tint=nil end
    end
    function self:update()
        if not self.enabled then return end
        local targets=Vision.targets(player)
        local ownRoot=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        for model in pairs(targets)do
            if ownRoot and(model.HumanoidRootPart.Position-ownRoot.Position).Magnitude>200 then targets[model]=nil end
        end
        for model,entry in pairs(self.entries)do
            if not targets[model]or not entry.gui.Parent then entry.gui:Destroy();self.entries[model]=nil end
        end
        for model in pairs(targets)do
            local entry=self.entries[model]or overlay(model);self.entries[model]=entry
            local humanoid=model:FindFirstChildOfClass("Humanoid")
            local owner=Players:GetPlayerFromCharacter(model)
            local energy,maxEnergy=energyFor(model,owner)
            entry.health.Size=UDim2.fromScale(Vision.ratio(humanoid.Health,humanoid.MaxHealth),1)
            entry.energy.Size=UDim2.fromScale(Vision.ratio(energy,maxEnergy),1)
            entry.stats.Text=math.floor(humanoid.Health).." / "..math.floor(humanoid.MaxHealth).." HP · "..(energy and tostring(math.floor(energy))or "—").." EN"
            local names,rows={},Vision.equipment(model,owner)
            for _,row in ipairs(rows)do table.insert(names,row.name)end
            local signature=table.concat(names," · ")
            if entry.signature~=signature then
                entry.signature=signature;entry.gear.Text=signature~=""and signature or "Chưa có trang bị hiển thị"
                entry.icons:ClearAllChildren();local position=0
                for _,row in ipairs(rows)do
                    local item=row.item
                    if item and item.icon and item.icon~=""and position<6 then
                        local icon=Instance.new("ImageLabel");icon.Name="Item_"..item.id;icon.Image=item.icon
                        icon.ImageRectOffset=item.iconRectOffset and Vector2.new(table.unpack(item.iconRectOffset))or Vector2.zero
                        icon.ImageRectSize=item.iconRectSize and Vector2.new(table.unpack(item.iconRectSize))or Vector2.zero
                        icon.BackgroundTransparency=.4;icon.BackgroundColor3=Color3.fromRGB(30,30,40)
                        icon.Position=UDim2.fromOffset(position*27,0);icon.Size=UDim2.fromOffset(25,25);icon.Parent=entry.icons;position+=1
                    end
                end
            end
        end
    end
    function self:toggle()
        if self.closed then return false end
        self.enabled=not self.enabled
        if self.enabled then
            self.tint=Instance.new("ColorCorrectionEffect");self.tint.Name="BloxCatalogInstinctV2Tint"
            self.tint.Saturation=-.45;self.tint.TintColor=Color3.fromRGB(210,240,255);self.tint.Parent=workspace.CurrentCamera
            self:update()
        else clear()end
        return self.enabled
    end
    self.connection=game:GetService("RunService").Heartbeat:Connect(function(dt)
        self.elapsed+=dt;if self.elapsed<.3 then return end;self.elapsed=0
        if self.enabled then local ok,why=pcall(self.update,self);self.error=not ok and tostring(why)or nil end
    end)
    function self:reset()self.enabled=false;clear()end
    function self:close()self.closed=true;self.connection:Disconnect();self:reset()end
    return self
end
return Vision
