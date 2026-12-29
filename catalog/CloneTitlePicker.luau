local GameTitles = require(script.Parent.GameTitles)
local Picker={}
function Picker.mount(panel,state)
    if type(state)~="table"or type(state.SetCloneGameTitle)~="function"then return nil end
    for _,child in ipairs(panel:GetChildren())do
        if child:IsA("GuiObject")and child.LayoutOrder>=9 then child.LayoutOrder+=1 end
    end
    local purple=Color3.fromRGB(113,76,245)
    local dark=Color3.fromRGB(35,37,53)
    local connections,rows={},{}
    local closed=false
    local function connect(signal,fn)table.insert(connections,signal:Connect(fn))end
    local function text(parent,name,caption,y,height)
        local label=Instance.new("TextLabel");label.Name=name;label.BackgroundTransparency=1;label.ZIndex=6
        label.Position=UDim2.new(0,12,0,y);label.Size=UDim2.new(1,-24,0,height)
        label.Font=Enum.Font.Gotham;label.TextSize=12;label.TextColor3=Color3.fromRGB(225,225,239)
        label.TextXAlignment=Enum.TextXAlignment.Left;label.TextWrapped=true;label.Text=caption;label.Parent=parent
        return label
    end
    local function button(parent,name,caption)
        local b=Instance.new("TextButton");b.Name=name;b.Text=caption;b.BackgroundColor3=dark;b.ZIndex=5
        b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamMedium;b.TextSize=12;b.BorderSizePixel=0
        local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,6);corner.Parent=b
        b.Parent=parent;return b
    end
    local open=button(panel,"GameTitles","Titles trong game · "..#GameTitles.entries)
    open.LayoutOrder=9;open.Size=UDim2.new(1,0,0,34);open.BackgroundColor3=purple
    local screen=Instance.new("ScreenGui");screen.Name="CatalogCloneTitlePicker"
    screen.ResetOnSpawn=false;screen.IgnoreGuiInset=true;screen.DisplayOrder=2000;screen.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    screen.Enabled=false;screen.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
    local shade=Instance.new("Frame");shade.Name="Backdrop";shade.Size=UDim2.fromScale(1,1)
    shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.35;shade.Active=true;shade.Parent=screen
    local window=Instance.new("Frame");window.Name="Window";window.AnchorPoint=Vector2.new(.5,.5)
    window.Active=true;window.ZIndex=2
    window.Position=UDim2.fromScale(.5,.5);window.Size=UDim2.fromScale(.94,.9)
    window.BackgroundColor3=Color3.fromRGB(21,21,32);window.BorderSizePixel=0;window.Parent=screen
    local limit=Instance.new("UISizeConstraint");limit.MaxSize=Vector2.new(690,680);limit.Parent=window
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,10);corner.Parent=window
    local stroke=Instance.new("UIStroke");stroke.Color=purple;stroke.Parent=window
    text(window,"Heading","TITLES · BẢN SAO",10,28).TextSize=18
    local close=button(window,"Close","Đóng");close.Position=UDim2.new(1,-80,0,10);close.Size=UDim2.fromOffset(68,28)
    local targets={{key="clone",label="Bản sao"},{key="friend1",label="Bạn 1"},{key="friend2",label="Bạn 2"}}
    local target="clone";local filter="all";local page=1;local pageSize=6
    local targetButtons,filterButtons={},{}
    for i,t in ipairs(targets)do
        local b=button(window,"Target"..t.key,t.label);b.Position=UDim2.new((i-1)/3,12,0,46);b.Size=UDim2.new(1/3,-16,0,30)
        targetButtons[t.key]=b
    end
    local current=text(window,"Current","",80,27)
    local clear=button(window,"ClearTitle","Bỏ title");clear.Position=UDim2.new(1,-100,0,80);clear.Size=UDim2.fromOffset(88,27)
    current.Size=UDim2.new(1,-115,0,27)
    local search=Instance.new("TextBox");search.Name="Search";search.Position=UDim2.new(0,12,0,114)
    search.Size=UDim2.new(1,-24,0,34);search.BackgroundColor3=dark;search.BorderSizePixel=0;search.ZIndex=5
    search.Font=Enum.Font.Gotham;search.TextSize=13;search.TextColor3=Color3.new(1,1,1)
    search.PlaceholderText="Tìm title / số thứ tự / tên Admin, Creator";search.ClearTextOnFocus=false;search.Text="";search.Parent=window
    local filters={{key="all",label="Tất cả"},{key="admin",label="Admin"},{key="creator",label="Creator"},
        {key="obtainable",label="Có thể lấy"},{key="event",label="Sự kiện / cũ"}}
    for i,f in ipairs(filters)do
        local b=button(window,"Filter"..f.key,f.label);b.Position=UDim2.new((i-1)/5,12,0,156);b.Size=UDim2.new(1/5,-15,0,32)
        filterButtons[f.key]=b
    end
    local count=text(window,"Count","",193,25)
    local list=Instance.new("ScrollingFrame");list.Name="Titles";list.Position=UDim2.new(0,12,0,222)
    list.Size=UDim2.new(1,-24,1,-310);list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ZIndex=3
    list.ScrollBarThickness=4;list.ScrollBarImageColor3=purple;list.Parent=window
    local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,6);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=list
    local empty=text(list,"Empty","Không tìm thấy title.",0,50);empty.Visible=false
    local prev=button(window,"Previous","<");prev.Position=UDim2.new(0,12,1,-78);prev.Size=UDim2.fromOffset(45,28)
    local nextButton=button(window,"Next",">");nextButton.Position=UDim2.new(1,-57,1,-78);nextButton.Size=UDim2.fromOffset(45,28)
    local pageLabel=text(window,"Page","",0,28);pageLabel.Position=UDim2.new(0,65,1,-78);pageLabel.Size=UDim2.new(1,-130,0,28);pageLabel.TextXAlignment=Enum.TextXAlignment.Center
    local note=text(window,"Note","",0,40);note.Position=UDim2.new(0,12,1,-45);note.TextSize=11
    local function selected()return state.GetCloneGameTitle(target)end
    local function render()
        if closed then return end
        for _,row in ipairs(rows)do row:Destroy()end;table.clear(rows)
        local found=GameTitles.search(search.Text,filter);local pages=math.max(1,math.ceil(#found/pageSize));page=math.clamp(page,1,pages)
        local chosen=GameTitles.byId[selected()]
        current.Text="Đang chọn: "..(chosen and chosen.name or "Tắt")
        for key,b in pairs(targetButtons)do b.BackgroundColor3=key==target and purple or dark end
        for key,b in pairs(filterButtons)do b.BackgroundColor3=key==filter and purple or dark end
        count.Text=#found.." / "..#GameTitles.entries.." title · "..(target=="clone"and "Bản sao"or target=="friend1"and "Bạn 1"or "Bạn 2")
        pageLabel.Text=page.." / "..pages;prev.Active=page>1;nextButton.Active=page<pages
        empty.Visible=#found==0
        note.Text=filter=="admin"and "Admin: gồm title nhận khi thắng staff. Title riêng của Admin không đồng nghĩa có thể tự lấy."
            or filter=="creator"and "Creator: title rơi có điều kiện và title được cấp riêng. STAR chưa công khai tên hiển thị được ghi bằng tài khoản."
            or "Chọn title để hiện trên bản sao. Mỗi bản sao và mỗi bạn lưu lựa chọn riêng."
        for i=(page-1)*pageSize+1,math.min(page*pageSize,#found)do
            local row=found[i]
            local b=button(list,"Title"..row.index,"");b.Size=UDim2.new(1,-7,0,76);b.LayoutOrder=i
            b:SetAttribute("TitleId",row.id);b.BackgroundColor3=selected()==row.id and Color3.fromRGB(56,49,95)or dark
            local name=text(b,"TitleName",string.format("#%03d  %s",row.index,row.name),5,22)
            name.TextColor3=Color3.fromRGB(table.unpack(row.color));name.Font=Enum.Font.GothamBold
            local label=text(b,"Classification",GameTitles.caption(row),28,18);label.TextSize=11
            local description=text(b,"Description",row.description~=""and row.description or "Game chưa công khai điều kiện của title này.",47,25);description.TextSize=10
            if row.sprite then
                local icon=Instance.new("ImageLabel");icon.Name="NativeIcon";icon.BackgroundTransparency=1
                icon.Image=row.sprite.Image;icon.ImageRectOffset=Vector2.new(row.sprite.ImageRectOffset.x,row.sprite.ImageRectOffset.y)
                icon.ImageRectSize=Vector2.new(row.sprite.ImageRectSize.x,row.sprite.ImageRectSize.y)
                icon.Position=UDim2.new(1,-49,0,5);icon.Size=UDim2.fromOffset(40,40);icon.Parent=b
                name.Size=UDim2.new(1,-65,0,22);label.Size=UDim2.new(1,-65,0,18)
            end
            b.Activated:Connect(function()
                if closed then return end
                if state.SetCloneGameTitle(target,row.id)then render()end
            end)
            table.insert(rows,b)
        end
        list.CanvasSize=UDim2.fromOffset(0,math.max(50,#rows*82));list.CanvasPosition=Vector2.zero
    end
    connect(open.Activated,function()screen.Enabled=true;render()end)
    connect(close.Activated,function()screen.Enabled=false end)
    connect(clear.Activated,function()state.SetCloneGameTitle(target,"");render()end)
    connect(search:GetPropertyChangedSignal("Text"),function()page=1;render()end)
    for key,b in pairs(targetButtons)do connect(b.Activated,function()target=key;render()end)end
    for key,b in pairs(filterButtons)do connect(b.Activated,function()filter=key;page=1;render()end)end
    connect(prev.Activated,function()page=math.max(1,page-1);render()end)
    connect(nextButton.Activated,function()page+=1;render()end)
    local handle={}
    function handle:Destroy()
        if closed then return end;closed=true
        for _,c in ipairs(connections)do c:Disconnect()end;table.clear(connections)
        screen:Destroy();open:Destroy()
    end
    connect(panel.Destroying,function()handle:Destroy()end)
    return handle
end
return Picker
