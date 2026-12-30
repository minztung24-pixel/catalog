local Profiles={}
function Profiles.clean(value)
    value=type(value)=="table"and value or {}
    local honor=tonumber(value.honor)
    return {team=value.team=="Marines"and "Marines"or "Pirates",
        honor=honor and honor==honor and math.clamp(math.floor(honor),0,9007199254740991)or 2500000,
        rank=type(value.rank)=="string"and value.rank:sub(1,60)or "Sea Wanderers",
        displayName=type(value.displayName)=="string"and value.displayName:sub(1,60)or "",
        title=type(value.title)=="string"and value.title:sub(1,80)or "",
        sword=(value.sword=="Dark Blade V3"or value.sword=="Triple Dark Blade")and value.sword or ""}
end
function Profiles.mount(parent,api,index,order)
    if not api or not api.GetCompanionProfile then return end
    local card=Instance.new("Frame");card.Name="Friend"..index.."Profile";card.BackgroundTransparency=1
    card.LayoutOrder=order;card.Size=UDim2.new(1,0,0,32);card.ClipsDescendants=true;card.Parent=parent
    local function button(name,label,y,width,x)
        local b=Instance.new("TextButton");b.Name=name;b.Text=label;b.Position=UDim2.new(x or 0,0,0,y)
        b.Size=UDim2.new(width or 1,-4,0,32);b.BackgroundColor3=Color3.fromRGB(64,55,96);b.TextColor3=Color3.new(1,1,1)
        b.Font=Enum.Font.GothamMedium;b.TextSize=11;b.BorderSizePixel=0;b.Parent=card
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,6);return b
    end
    local header=button("Toggle","Thông số bạn "..index.." · Phe / Bounty / Title ▾",0)
    local expanded=false
    header.Activated:Connect(function()expanded=not expanded;card.Size=UDim2.new(1,0,0,expanded and 292 or 32)end)
    local profile=Profiles.clean(api.GetCompanionProfile(index))
    local pirate=button("Pirates","Hải tặc",40,.5,0)
    local marine=button("Marines","Hải quân",40,.5,.5)
    local function refresh()
        pirate.BackgroundColor3=profile.team=="Pirates"and Color3.fromRGB(115,78,220)or Color3.fromRGB(46,44,68)
        marine.BackgroundColor3=profile.team=="Marines"and Color3.fromRGB(115,78,220)or Color3.fromRGB(46,44,68)
    end
    pirate.Activated:Connect(function()profile.team="Pirates";refresh()end)
    marine.Activated:Connect(function()profile.team="Marines";refresh()end)
    local inputs={}
    local titleEdited=false
    for i,entry in ipairs({{"honor","Bounty / Honor"},{"rank","Nhóm / cấp bậc"},{"displayName","Tên hiển thị (trống = avatar)"},{"title","Title tùy chỉnh (hoặc chọn trong 216)"}})do
        local b=Instance.new("TextBox");b.Name=entry[1];b.Text=tostring(profile[entry[1]])
        b.PlaceholderText=entry[2];b.ClearTextOnFocus=false;b.Position=UDim2.fromOffset(0,80+(i-1)*40)
        b.Size=UDim2.new(1,-4,0,34);b.TextSize=11;b.Font=Enum.Font.Gotham;b.TextColor3=Color3.new(1,1,1)
        b.BackgroundColor3=Color3.fromRGB(41,35,59);b.Parent=card;inputs[entry[1]]=b
        local tip=Instance.new("TextLabel");tip.Name="Caption";tip.Text=entry[2];tip.TextSize=9;tip.TextColor3=Color3.fromRGB(178,168,195)
        tip.BackgroundTransparency=1;tip.Position=UDim2.fromOffset(3,0);tip.Size=UDim2.new(1,-6,0,11);tip.TextXAlignment=Enum.TextXAlignment.Left;tip.Parent=b
        if entry[1]=="title"then b:GetPropertyChangedSignal("Text"):Connect(function()titleEdited=true end)end
    end
    button("ApplyProfile","Áp dụng thông số bạn "..index,240).Activated:Connect(function()
        for key,input in pairs(inputs)do profile[key]=input.Text end
        profile.sword=api.GetCompanionProfile(index).sword
        if not titleEdited then profile.title=api.GetCompanionProfile(index).title end
        local ok,why=api.SetCompanionProfile(index,profile)
        if api.SetStatus then api.SetStatus(ok and "Đã cập nhật thông số bạn "..index or tostring(why))end
    end)
    refresh()
    return card
end
return Profiles
