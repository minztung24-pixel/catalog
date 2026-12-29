local GameTitleData = require(script.Parent.GameTitleData)
local GameTitles = {entries=GameTitleData, byId={}}
for _,row in ipairs(GameTitleData)do
    assert(not GameTitles.byId[row.id],"Duplicate title ID")
    GameTitles.byId[row.id]=row
end
function GameTitles.valid(id)
    return type(id)=="string"and (id==""or GameTitles.byId[id]~=nil)
end
function GameTitles.search(query,filter)
    query=type(query)=="string"and query:lower():match("^%s*(.-)%s*$")or ""
    local result={}
    for _,row in ipairs(GameTitleData)do
        local matches=not filter or filter=="all"or row.source==filter
        if filter=="admin"then matches=row.source=="admin"or row.adminRelated==true end
        if filter=="obtainable"then matches=row.availability=="obtainable"or row.availability=="conditional"end
        if filter=="event"then matches=row.availability=="event"or row.availability=="unavailable"end
        local text=table.concat({row.name,row.id,tostring(row.index),row.owner or "",row.description}," "):lower()
        if matches and text:find(query,1,true)then table.insert(result,row)end
    end
    return result
end
function GameTitles.caption(row)
    local labels={player="Người chơi",admin="Admin / staff",creator="Creator"}
    local states={obtainable="Có thể lấy",conditional="Có điều kiện",exclusive="Được cấp riêng",event="Sự kiện",unavailable="Đã ngừng / bị lỗi"}
    return labels[row.source].." · "..states[row.availability]
end
function GameTitles.new()
    local entries,selected={},{}
    local closed=false
    local controller={}
    local function layout(e)
        if not e.gui or not e.gui.Parent then return end
        local head=e.gui.Adornee
        local badge=e.model:FindFirstChild("LocalDeveloperNameplate",true)
        local lift=2.6
        if badge and badge:IsA("BillboardGui")and badge.Enabled and badge.Adornee then
            lift=math.max(lift,badge.Adornee.Position.Y-head.Position.Y+badge.StudsOffsetWorldSpace.Y+1.2)
        end
        e.gui.StudsOffset=Vector3.zero;e.gui.StudsOffsetWorldSpace=Vector3.new(0,lift,0)
    end
    local function detach(key)
        local e=entries[key];if not e then return end
        entries[key]=nil
        if e.destroying then e.destroying:Disconnect()end
        if e.added then e.added:Disconnect()end
        for _,c in ipairs(e.badgeConnections or {})do c:Disconnect()end
        if e.gui then e.gui:Destroy()end
    end
    local function render(key)
        local e=entries[key];if not e then return end
        if e.gui then e.gui:Destroy();e.gui=nil end
        local row=GameTitles.byId[selected[key]]
        if not row or not e.model.Parent then return end
        local head=e.model:FindFirstChild("Head",true)or e.model:FindFirstChild("HumanoidRootPart",true)
        if not head or not head:IsA("BasePart")then return end
        local assets=game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
        local guiFolder=assets and assets:FindFirstChild("GUI")
        local template=guiFolder and guiFolder:FindFirstChild("TitleBBG")
        local gui=template and template:IsA("BillboardGui")and template:Clone()or Instance.new("BillboardGui")
        gui.Name="CatalogCloneGameTitle";gui.Adornee=head
        gui.ExtentsOffset=Vector3.zero;gui.ExtentsOffsetWorldSpace=Vector3.zero;gui.SizeOffset=Vector2.zero
        gui.Enabled=true;gui.AlwaysOnTop=true;gui.MaxDistance=90;gui.LightInfluence=0
        gui.Size=UDim2.fromOffset(360,36)
        -- Dedicated row above the existing badge/name block; never replaces the real player's title.
        gui.StudsOffset=Vector3.new(0,2.6,0);gui.StudsOffsetWorldSpace=Vector3.zero
        local label=gui:FindFirstChildWhichIsA("TextLabel",true)
        if not label then
            label=Instance.new("TextLabel");label.BackgroundTransparency=1
            label.Font=Enum.Font.SourceSansBold;label.TextStrokeTransparency=0
            label.Parent=gui
        end
        label.Name="Label";label.AnchorPoint=Vector2.zero;label.Position=UDim2.fromScale(0,0)
        label.Size=UDim2.fromScale(1,1);label.Visible=true;label.RichText=false
        label.Text="["..row.name.."]";label.TextColor3=Color3.fromRGB(table.unpack(row.color))
        label.TextScaled=false;label.TextSize=24;label.TextWrapped=false;label.TextTruncate=Enum.TextTruncate.AtEnd
        gui:SetAttribute("TitleId",row.id);gui:SetAttribute("TitleIndex",row.index)
        gui.Parent=head;e.gui=gui;layout(e)
    end
    function controller:Set(key,id)
        if closed or (key~="clone"and key~="friend1"and key~="friend2")or not GameTitles.valid(id)then return false end
        selected[key]=id;render(key);return true
    end
    function controller:Get(key)return selected[key]or ""end
    function controller:Attach(key,model)
        if closed then return end
        local e=entries[key]
        if e and e.model==model then render(key);return end
        detach(key)
        if not model then return end
        entries[key]={model=model}
        e=entries[key];e.badgeConnections={}
        local function watchBadge(badge)
            if badge.Name~="LocalDeveloperNameplate"or not badge:IsA("BillboardGui")then return end
            for _,c in ipairs(e.badgeConnections)do c:Disconnect()end;table.clear(e.badgeConnections)
            table.insert(e.badgeConnections,badge:GetPropertyChangedSignal("StudsOffsetWorldSpace"):Connect(function()layout(e)end))
            table.insert(e.badgeConnections,badge:GetPropertyChangedSignal("Enabled"):Connect(function()layout(e)end))
            layout(e)
        end
        local badge=model:FindFirstChild("LocalDeveloperNameplate",true);if badge then watchBadge(badge)end
        e.added=model.DescendantAdded:Connect(watchBadge)
        e.destroying=model.Destroying:Connect(function()detach(key)end)
        render(key)
    end
    function controller:Destroy()
        if closed then return end;closed=true
        for key in pairs(entries)do detach(key)end
    end
    return controller
end
return GameTitles
