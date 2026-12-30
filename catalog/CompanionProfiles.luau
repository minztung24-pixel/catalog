local Profiles={}
local function caption(value,limit,fallback)
    if type(value)~="string"then return fallback end
    value=value:gsub("%c"," ")
    local ok,cut=pcall(utf8.offset,value,limit+1)
    return ok and(cut and value:sub(1,cut-1)or value)or fallback
end
function Profiles.image(value)
    if type(value)~="string"then return ""end
    value=value:match("^%s*(.-)%s*$")
    local id=value:match("^rbxassetid://(%d+)$")or value:match("^(%d+)$")
    if id and #id<=20 and tonumber(id)>0 then return "rbxassetid://"..id end
    if #value<=120 and value:match("^[%w_%-%. ]+%.[Pp][Nn][Gg]$")or #value<=120 and value:match("^[%w_%-%. ]+%.[Jj][Pp][Ee]?[Gg]$")then
        if not value:find("..",1,true)then return value end
    end
    return ""
end
function Profiles.imageAsset(value)
    local image=Profiles.image(value)
    if image==""or image:match("^rbxassetid://")then return image end
    if type(getcustomasset)=="function"and type(isfile)=="function"and isfile(image)then
        local ok,result=pcall(getcustomasset,image);if ok then return result end
    end
    return ""
end
function Profiles.clean(value)
    value=type(value)=="table"and value or {}
    local honor=tonumber(value.honor)
    return {team=value.team=="Marines"and "Marines"or "Pirates",
        honor=honor and honor==honor and math.clamp(math.floor(honor),0,9007199254740991)or 2500000,
        rank=caption(value.rank,60,"Sea Wanderers"),
        crewName=caption(value.crewName,60,""),
        crewImage=Profiles.image(value.crewImage),
        displayName=caption(value.displayName,60,""),
        title=caption(value.title,80,""),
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
    header.Activated:Connect(function()expanded=not expanded;card.Size=UDim2.new(1,0,0,expanded and 496 or 32)end)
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
    for i,entry in ipairs({{"honor","Bounty / Honor"},{"rank","Cấp bậc / nhóm mặc định"},{"displayName","Tên hiển thị (trống = avatar)"},{"title","Title tùy chỉnh (hoặc chọn trong 216)"},{"crewName","Tên nhóm trên đầu bản sao"},{"crewImage","Ảnh nhóm: ID Roblox hoặc file PNG/JPG trong Workspace"}})do
        local b=Instance.new("TextBox");b.Name=entry[1];b.Text=tostring(profile[entry[1]])
        b.PlaceholderText=entry[2];b.ClearTextOnFocus=false;b.Position=UDim2.fromOffset(0,80+(i-1)*40)
        b.Size=UDim2.new(1,-4,0,34);b.TextSize=11;b.Font=Enum.Font.Gotham;b.TextColor3=Color3.new(1,1,1)
        b.BackgroundColor3=Color3.fromRGB(41,35,59);b.Parent=card;inputs[entry[1]]=b
        local tip=Instance.new("TextLabel");tip.Name="Caption";tip.Text=entry[2];tip.TextSize=9;tip.TextColor3=Color3.fromRGB(178,168,195)
        tip.BackgroundTransparency=1;tip.Position=UDim2.fromOffset(3,0);tip.Size=UDim2.new(1,-6,0,11);tip.TextXAlignment=Enum.TextXAlignment.Left;tip.Parent=b
        if entry[1]=="title"then b:GetPropertyChangedSignal("Text"):Connect(function()titleEdited=true end)end
    end
    for i,millions in ipairs({10,20,30,40,50})do
        button("Bounty"..millions,millions.."M"..(millions>=40 and " Admin"or ""),326,.2,(i-1)*.2).Activated:Connect(function()
            inputs.honor.Text=tostring(millions*1000000)
        end)
    end
    local preview=Instance.new("ImageLabel");preview.Name="CrewPreview";preview.BackgroundTransparency=1
    preview.Position=UDim2.fromOffset(4,368);preview.Size=UDim2.fromOffset(64,64);preview.Parent=card
    local function updateImage()preview.Image=Profiles.imageAsset(inputs.crewImage.Text)end
    inputs.crewImage.FocusLost:Connect(updateImage)
    button("PreviewCrewImage","Xem ảnh nhóm",378,.72,.28).Activated:Connect(updateImage)
    local hint=Instance.new("TextLabel");hint.Name="AdminHint";hint.BackgroundTransparency=1;hint.Text="40M / 50M: mức Admin cho bản sao cục bộ"
    hint.Position=UDim2.fromOffset(0,434);hint.Size=UDim2.new(1,0,0,18);hint.TextSize=10;hint.TextColor3=Color3.fromRGB(178,168,195);hint.Parent=card
    button("ApplyProfile","Lưu & áp dụng bạn "..index,458).Activated:Connect(function()
        local raw=inputs.crewImage.Text:match("^%s*(.-)%s*$")
        if raw~=""and Profiles.image(raw)==""then if api.SetStatus then api.SetStatus("Ảnh nhóm: nhập ID Roblox hoặc tên file PNG/JPG trong Workspace.")end;return end
        if raw~=""and Profiles.imageAsset(raw)==""then if api.SetStatus then api.SetStatus("Không tìm thấy ảnh trong Workspace của trình chạy.")end;return end
        for key,input in pairs(inputs)do profile[key]=input.Text end
        profile.sword=api.GetCompanionProfile(index).sword
        if not titleEdited then profile.title=api.GetCompanionProfile(index).title end
        local ok,why=api.SetCompanionProfile(index,profile)
        updateImage()
        if api.SetStatus then api.SetStatus(ok and "Đã lưu thông số bạn "..index or tostring(why))end
    end)
    refresh();updateImage()
    return card
end
return Profiles
