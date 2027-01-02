local FarmMastery = require(script.Parent.FarmMastery)
local View={}
function View.mount(parent,farm)
    local root=Instance.new("Frame");root.Name="FarmMastery";root.BackgroundTransparency=1
    root.Position=UDim2.fromOffset(0,254);root.Size=UDim2.fromOffset(340,596);root.ZIndex=24;root.Parent=parent
    local purple=Color3.fromRGB(121,79,255);local card=Color3.fromRGB(38,40,55)
    local muted=Color3.fromRGB(163,164,186);local green=Color3.fromRGB(36,164,116)
    local function label(name,text,y,height)
        local node=Instance.new("TextLabel");node.Name=name;node.Text=text;node.Font=Enum.Font.Gotham
        node.TextSize=11;node.TextColor3=muted;node.TextWrapped=true;node.TextXAlignment=Enum.TextXAlignment.Left
        node.BackgroundTransparency=1;node.Position=UDim2.fromOffset(0,y);node.Size=UDim2.fromOffset(336,height)
        node.ZIndex=root.ZIndex+1;node.Parent=root;return node
    end
    local function button(name,text,x,y,width,action)
        local node=Instance.new("TextButton");node.Name=name;node.Text=text;node.Font=Enum.Font.GothamSemibold
        node.TextSize=12;node.TextColor3=Color3.fromRGB(244,244,255);node.BackgroundColor3=card
        node.BorderSizePixel=0;node.Position=UDim2.fromOffset(x,y);node.Size=UDim2.fromOffset(width,34)
        node.ZIndex=root.ZIndex+2;node.Parent=root
        local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,7);corner.Parent=node
        node.Activated:Connect(action);return node
    end
    label("Title","▏ FARM MASTERY",0,20).TextColor3=Color3.fromRGB(177,154,255)
    label("Hint","Tự phối hợp chiêu · M1 xen kẽ · chờ chiêu đang dùng.",23,30)
    local picker;local menu;local refresh;local showMenu
    picker=button("FarmToolPicker","Chọn trang bị ▾",0,60,340,function()
        if farm.enabled then farm:stop()end
        showMenu(not menu.Visible)
    end)
    menu=Instance.new("ScrollingFrame");menu.Name="FarmToolOptions";menu.BackgroundColor3=Color3.fromRGB(27,28,42)
    menu.Position=UDim2.fromOffset(0,98);menu.Size=UDim2.fromOffset(340,154);menu.BorderSizePixel=0
    menu.ScrollBarThickness=4;menu.Visible=false;menu.ZIndex=40;menu.Parent=root
    refresh=function()
        for _,node in ipairs(menu:GetChildren())do if node:IsA("GuiObject")then node:Destroy()end end
        local rows=farm.adapter:listTools()
        for i,entry in ipairs(rows)do
            local row=button("FarmTool_"..tostring(entry.id or i),entry.name.." · "..entry.kind,4,(i-1)*37+4,324,function()
                farm:select(entry);showMenu(false)
            end)
            row.Parent=menu;row.ZIndex=41
        end
        if #rows==0 then
            local empty=label("NoRealTools","Chưa có trang bị thật trong túi.",8,34);empty.Parent=menu;empty.ZIndex=41
        end
        menu.CanvasSize=UDim2.fromOffset(0,math.max(45,#rows*37+8))
    end
    local verify=button("FarmVerify","Xác minh",0,103,164,function()showMenu(false);farm:verify()end)
    local scan=button("FarmRescan","Quét trang bị",172,103,168,function()
        if farm.enabled then farm:stop()end;showMenu(true)
    end)
    local mastery=label("FarmMasteryValue","Chưa xác minh",143,30)
    local toggle=button("FarmToggle","Farm: OFF",0,181,340,function()
        showMenu(false);if farm.enabled then farm:stop()else farm:start()end
    end)
    local boss=button("FarmBossPriority","Ưu tiên boss: ON",0,224,340,function()
        farm.preferBoss=not farm.preferBoss;farm.nextScan=0;farm:notify()
    end)
    label("SkillTitle","CHIÊU ĐƯỢC PHÉP DÙNG",269,20)
    local skillButtons={}
    for i,key in ipairs(FarmMastery.keys)do
        skillButtons[key]=button("FarmSkill_"..key,key..": OFF",(i-1)%2*172,295+math.floor((i-1)/2)*40,164,function()farm:toggleSkill(key)end)
    end
    local height=button("FarmHeight","Độ cao: 18 studs",0,420,340,function()
        farm.height=farm.height==18 and 26 or farm.height==26 and 12 or 18;farm:notify()
    end)
    local speed=button("FarmSpeed","",0,460,340,function()
        farm.speed=farm.speed==180 and 240 or farm.speed==240 and 120 or 180;farm:notify()
    end)
    local noclip=button("FarmNoclip","",0,500,340,function()
        farm.noclip=not farm.noclip
        if farm.enabled then farm.adapter:setNoclip(farm.noclip)end
        farm:notify()
    end)
    local status=label("FarmStatus","",541,54)
    local positions={}
    for _,node in ipairs(root:GetChildren())do
        if node:IsA("GuiObject")and node~=menu and node.Position.Y.Offset>=103 then positions[node]=node.Position end
    end
    showMenu=function(visible)
        menu.Visible=visible
        for node,position in pairs(positions)do node.Position=position+UDim2.fromOffset(0,visible and 160 or 0)end
        root.Size=UDim2.fromOffset(340,visible and 756 or 596)
        if parent:IsA("ScrollingFrame")then parent.CanvasSize=UDim2.fromOffset(0,visible and 1030 or 870)end
        if visible then refresh()end
    end
    local function update()
        if not root.Parent then return end
        picker.Text=farm.selected and(farm.selected.name.." ▾")or "Chọn trang bị ▾"
        mastery.Text=farm.verified and farm.meta and("✓ "..farm.meta.name.." · Mastery "..farm.meta.mastery)or "Chưa xác minh"
        mastery.TextColor3=farm.verified and Color3.fromRGB(113,226,175)or muted
        toggle.Text=farm.enabled and "Farm: ON · Bấm để dừng"or "Farm: OFF"
        toggle.BackgroundColor3=farm.enabled and green or purple
        boss.Text="Ưu tiên boss: "..(farm.preferBoss and "ON"or "OFF")
        height.Text="Né đòn: "..farm.height.." studs · M1 tự áp sát đúng tầm"
        speed.Text="Tốc độ bay: "..farm.speed.." studs/s"
        noclip.Text="Bay xuyên tường: "..(farm.noclip and "ON"or "OFF")
        noclip.BackgroundColor3=farm.noclip and green or card
        for key,node in pairs(skillButtons)do
            local available,level=false,nil
            if farm.meta then available,level=FarmMastery.allowed(farm.meta,key)end
            node.Text=not farm.meta and key.." · chờ xác minh"or not available and(key..(level and " · Mas. "..level or " · không có"))
                or key..": "..(farm.skills[key]and "ON"or "OFF")
            node.BackgroundColor3=available and farm.skills[key]and green or card
            node.TextColor3=available and Color3.fromRGB(244,244,255)or muted
            node.AutoButtonColor=available
        end
        status.Text=farm.message
    end
    farm.changed=update;update()
    root.Destroying:Connect(function()farm.changed=function()end;farm:stop()end)
    return root
end
return View
