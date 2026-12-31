local Locations={}
local function lookup()
    local ok,value=pcall(function()return require(game.ReplicatedStorage.Modules.IslandLocationLookup)end)
    return ok and type(value)=="table"and value.IdToValue or {}
end
local sea1={"Desert","Fountain City","Frozen Village","Jungle","Magma Village","Marine Fortress","Marine Starter","Middle Town","Pirate Starter","Pirate Village","Prison","Skylands","Underwater City"}
local sea2={"Swan's Room","Snow Mountain","Kingdom of Rose","Ice Castle","Hot  and Cold","Green Zone","Graveyard Island","Forgotten Island","Factory","Dark Arena","Cursed Ship","Colosseum","Café"}
local sea3={"Ancient Clock","Beautiful Pirate Domain","Castle on the Sea","Dragon Dojo","Floating Turtle","Friendly Arena","Great Tree","Haunted Castle","Heavenly Dimension","Hell Dimension","Hydra Island","Mansion","Port Town","Sea of Treats","Sealed Cavern","Secret Temple","Sharkman Arena","Submerged Island","Temple of Time","Tiki Outpost","l'Église de Prophétie"}
local groups={}
for _,entry in ipairs({{sea1,"sea1"},{sea2,"sea2"},{sea3,"sea3"}})do for _,name in ipairs(entry[1])do groups[name]=entry[2]end end
Locations.filters={{key="all",label="Tất cả"},{key="sea1",label="Sea 1"},{key="sea2",label="Sea 2"},{key="sea3",label="Sea 3"},{key="trials",label="Thử thách"},{key="other",label="Khác / sự kiện"}}
function Locations.entries()
    local rows={}
    for id,name in pairs(lookup())do
        if type(id)=="number"and id%1==0 and type(name)=="string"then
            table.insert(rows,{id=id,name=name,group=name:match("^Trial of ")and "trials"or groups[name]or "other"})
        end
    end
    table.sort(rows,function(a,b)return a.id<b.id end);return rows
end
function Locations.valid(id)
    return type(id)=="number"and id==id and id%1==0 and type(lookup()[id])=="string"
end
function Locations.clean(value)
    local id=tonumber(value);return Locations.valid(id)and id or 0
end
function Locations.name(value)return lookup()[Locations.clean(value)]or "Unknown"end
function Locations.search(query,filter)
    query=type(query)=="string"and query:lower():match("^%s*(.-)%s*$")or ""
    local rows={}
    for _,row in ipairs(Locations.entries())do
        if (not filter or filter=="all"or row.group==filter)and (row.name.." "..row.id):lower():find(query,1,true)then table.insert(rows,row)end
    end
    return rows
end
function Locations.mount(parent,options)
    local purple,dark=Color3.fromRGB(113,76,245),Color3.fromRGB(35,37,53)
    local closed=false;local rows,connections={},{}
    local function connect(signal,fn)table.insert(connections,signal:Connect(fn))end
    local function button(root,name,caption)
        local b=Instance.new("TextButton");b.Name=name;b.Text=caption;b.BackgroundColor3=dark;b.TextColor3=Color3.new(1,1,1)
        b.BorderSizePixel=0;b.Font=Enum.Font.GothamMedium;b.TextSize=12;b.ZIndex=5;b.Parent=root
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,6);return b
    end
    local function label(root,name,caption,y,height)
        local n=Instance.new("TextLabel");n.Name=name;n.Text=caption;n.BackgroundTransparency=1;n.ZIndex=6
        n.Position=UDim2.new(0,12,0,y);n.Size=UDim2.new(1,-24,0,height);n.Font=Enum.Font.Gotham;n.TextSize=12
        n.TextColor3=Color3.fromRGB(225,225,239);n.TextXAlignment=Enum.TextXAlignment.Left;n.TextWrapped=true;n.Parent=root;return n
    end
    local screen=Instance.new("ScreenGui");screen.Name="CatalogProfileLocationPicker"..options.index
    screen.ResetOnSpawn=false;screen.IgnoreGuiInset=true;screen.DisplayOrder=2000;screen.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    screen.Enabled=false;screen.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
    local shade=Instance.new("Frame",screen);shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.35;shade.Active=true
    local window=Instance.new("Frame",screen);window.Name="Window";window.AnchorPoint=Vector2.new(.5,.5);window.Position=UDim2.fromScale(.5,.5)
    window.Size=UDim2.fromScale(.94,.9);window.BackgroundColor3=Color3.fromRGB(21,21,32);window.BorderSizePixel=0;window.ZIndex=2;window.Active=true
    local limit=Instance.new("UISizeConstraint",window);limit.MaxSize=Vector2.new(690,680)
    Instance.new("UICorner",window).CornerRadius=UDim.new(0,10);Instance.new("UIStroke",window).Color=purple
    label(window,"Heading","LAST SEEN · PLAYER PROFILE · BẠN "..options.index,10,30).TextSize=16
    local close=button(window,"Close","Đóng");close.Position=UDim2.new(1,-80,0,48);close.Size=UDim2.fromOffset(68,32)
    local current=label(window,"Current","",47,36);current.Size=UDim2.new(1,-110,0,36)
    local search=Instance.new("TextBox",window);search.Name="Search";search.Position=UDim2.new(0,12,0,91);search.Size=UDim2.new(1,-24,0,36)
    search.BackgroundColor3=dark;search.BorderSizePixel=0;search.TextColor3=Color3.new(1,1,1);search.Font=Enum.Font.Gotham;search.TextSize=13;search.ZIndex=5
    search.Text="";search.PlaceholderText="Tìm địa điểm / ID trong game";search.ClearTextOnFocus=false
    local filterButtons={};local filter="all";local page=1;local pageSize=5
    for i,entry in ipairs(Locations.filters)do
        local b=button(window,"Filter"..entry.key,entry.label);b.Position=UDim2.new((i-1)%3/3,12,0,135+math.floor((i-1)/3)*38);b.Size=UDim2.new(1/3,-16,0,32);filterButtons[entry.key]=b
    end
    local count=label(window,"Count","",214,26)
    local list=Instance.new("ScrollingFrame",window);list.Name="Locations";list.Position=UDim2.new(0,12,0,246);list.Size=UDim2.new(1,-24,1,-334)
    list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ZIndex=3;list.ScrollBarThickness=4;list.ScrollBarImageColor3=purple
    local layout=Instance.new("UIListLayout",list);layout.Padding=UDim.new(0,6);layout.SortOrder=Enum.SortOrder.LayoutOrder
    local previous=button(window,"Previous","<");previous.Position=UDim2.new(0,12,1,-78);previous.Size=UDim2.fromOffset(44,30)
    local nextButton=button(window,"Next",">");nextButton.Position=UDim2.new(1,-56,1,-78);nextButton.Size=UDim2.fromOffset(44,30)
    local pagesLabel=label(window,"Page","",0,30);pagesLabel.Position=UDim2.new(0,65,1,-78);pagesLabel.Size=UDim2.new(1,-130,0,30);pagesLabel.TextXAlignment=Enum.TextXAlignment.Center
    local reset=button(window,"Reset","Đặt lại Unknown");reset.Position=UDim2.new(0,12,1,-40);reset.Size=UDim2.new(.4,-16,0,30)
    local note=label(window,"Note","Chỉ hiện trong Player Profile.",0,30);note.Position=UDim2.new(.4,4,1,-40);note.Size=UDim2.new(.6,-16,0,30);note.TextSize=11
    local function render()
        if closed then return end
        for _,row in ipairs(rows)do row:Destroy()end;table.clear(rows)
        local selected=Locations.clean(options.get());current.Text="Đang chọn: "..Locations.name(selected)
        local found=Locations.search(search.Text,filter);local pages=math.max(1,math.ceil(#found/pageSize));page=math.clamp(page,1,pages)
        count.Text=#found.." / "..#Locations.entries().." địa điểm gốc";pagesLabel.Text=page.." / "..pages
        previous.Active=page>1;nextButton.Active=page<pages
        for key,b in pairs(filterButtons)do b.BackgroundColor3=key==filter and purple or dark end
        for i=(page-1)*pageSize+1,math.min(page*pageSize,#found)do
            local entry=found[i];local b=button(list,"Location"..entry.id,"");b.Size=UDim2.new(1,-7,0,60);b.LayoutOrder=i
            b.BackgroundColor3=selected==entry.id and Color3.fromRGB(56,49,95)or dark
            label(b,"Name",(selected==entry.id and "✓ "or "")..entry.name,4,26).Font=Enum.Font.GothamBold
            local group=entry.group;for _,f in ipairs(Locations.filters)do if f.key==group then group=f.label end end
            label(b,"Group",group.." · ID "..entry.id,31,23).TextSize=11
            b:SetAttribute("LocationId",entry.id)
            b.Activated:Connect(function()if not closed and options.set(entry.id)then render()end end);table.insert(rows,b)
        end
        if #found==0 then local empty=label(list,"Empty","Không tìm thấy địa điểm.",0,50);table.insert(rows,empty)end
        list.CanvasSize=UDim2.fromOffset(0,math.max(50,#rows*66));list.CanvasPosition=Vector2.zero
    end
    connect(close.Activated,function()screen.Enabled=false end)
    connect(search:GetPropertyChangedSignal("Text"),function()page=1;render()end)
    for key,b in pairs(filterButtons)do connect(b.Activated,function()filter=key;page=1;render()end)end
    connect(previous.Activated,function()page=math.max(1,page-1);render()end)
    connect(nextButton.Activated,function()page+=1;render()end)
    connect(reset.Activated,function()if options.set(0)then render()end end)
    local handle={}
    function handle:open()if not closed then screen.Enabled=true;render()end end
    function handle:Destroy()
        if closed then return end;closed=true
        for _,connection in ipairs(connections)do connection:Disconnect()end;screen:Destroy()
    end
    connect(parent.Destroying,function()handle:Destroy()end)
    return handle
end
return Locations
