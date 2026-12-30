local CrewImages = require(script.Parent.CrewImages)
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
    local preset=CrewImages.find(value);if preset then return preset.key end
    local id=value:match("^rbxassetid://(%d+)$")or value:match("^(%d+)$")
    if id and #id<=20 and tonumber(id)>0 then return "rbxassetid://"..id end
    if #value<=120 and value:match("^[%w_%-%. ]+%.[Pp][Nn][Gg]$")or #value<=120 and value:match("^[%w_%-%. ]+%.[Jj][Pp][Ee]?[Gg]$")then
        if not value:find("..",1,true)then return value end
    end
    return ""
end
function Profiles.imageAsset(value)
    local image=Profiles.image(value)
    if CrewImages.find(image)then return CrewImages.resolve(image)end
    if image==""or image:match("^rbxassetid://")then return image end
    if type(getcustomasset)=="function"and type(isfile)=="function"and isfile(image)then
        local ok,result=pcall(getcustomasset,image);if ok then return result end
    end
    return ""
end
function Profiles.clean(value)
    value=type(value)=="table"and value or {}
    local team=value.team=="Marines"and "Marines"or value.team=="Neutral"and "Neutral"or "Pirates"
    local honor=tonumber(value.honor)
    honor=honor and honor==honor and math.clamp(math.floor(honor),team=="Neutral"and -10 or 0,9007199254740991)or 2500000
    local legacy=value.profileVersion~=2
    local crewName=caption(value.crewName,60,"")
    if legacy and team=="Pirates"and crewName==""then crewName=caption(value.rank,60,"")end
    local rank=caption(value.rank,60,"")
    if team~="Marines"then rank=""elseif rank==""or rank=="Sea Wanderers"then rank=honor>=2500000 and "Commander"or "Seaman Recruit"end
    local crewBounty=tonumber(value.crewBounty)
    return {profileVersion=2,team=team,honor=honor,rank=rank,crewName=crewName,
        crewBounty=crewBounty and crewBounty==crewBounty and math.clamp(math.floor(crewBounty),0,9007199254740991)or math.max(0,honor),
        crewImage=Profiles.image(value.crewImage),displayName=caption(value.displayName,60,""),title=caption(value.title,80,""),
        peopleName=caption(value.peopleName,60,""),peopleVisible=value.peopleVisible~=false,peopleStar=value.peopleStar==true,
        race=value.race=="Angel"and "Angel"or "Cyborg",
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
    local expandedHeight=660
    local reflow
    local loadSuggestion
    header.Activated:Connect(function()
        expanded=not expanded;card.Size=UDim2.new(1,0,0,expanded and expandedHeight or 32)
        if expanded and loadSuggestion then loadSuggestion()end
    end)
    local profile=Profiles.clean(api.GetCompanionProfile(index))
    local pirate=button("Pirates","Hải tặc",40,1/3,0)
    local marine=button("Marines","Hải quân",40,1/3,1/3)
    local neutral=button("Neutral","Trung lập",40,1/3,2/3)
    local function refresh()
        pirate.BackgroundColor3=profile.team=="Pirates"and Color3.fromRGB(115,78,220)or Color3.fromRGB(46,44,68)
        marine.BackgroundColor3=profile.team=="Marines"and Color3.fromRGB(115,78,220)or Color3.fromRGB(46,44,68)
        neutral.BackgroundColor3=profile.team=="Neutral"and Color3.fromRGB(115,78,220)or Color3.fromRGB(46,44,68)
        if reflow then reflow()end
    end
    pirate.Activated:Connect(function()profile.team="Pirates";refresh()end)
    marine.Activated:Connect(function()profile.team="Marines";refresh()end)
    neutral.Activated:Connect(function()profile.team="Neutral";refresh()end)
    local inputs={}
    local titleEdited=false
    local applyProfile
    for i,entry in ipairs({{"honor","Bounty / Honor cá nhân"},{"crewBounty","Crew Bounty · Tổng thưởng của nhóm"},{"displayName","Tên hiển thị (trống = avatar)"},{"title","Title tùy chỉnh (hoặc chọn trong 216)"},{"crewName","Tên nhóm trên đầu bản sao"},{"crewImage","Ảnh nhóm: ID Roblox hoặc file PNG/JPG trong Workspace"}})do
        local b=Instance.new("TextBox");b.Name=entry[1];b.Text=tostring(profile[entry[1]])
        b.PlaceholderText=entry[2];b.ClearTextOnFocus=false;b.Position=UDim2.fromOffset(0,80+(i-1)*40)
        b.Size=UDim2.new(1,-4,0,34);b.TextSize=11;b.Font=Enum.Font.Gotham;b.TextColor3=Color3.new(1,1,1)
        b.BackgroundColor3=Color3.fromRGB(41,35,59);b.Parent=card;inputs[entry[1]]=b
        local tip=Instance.new("TextLabel");tip.Name="Caption";tip.Text=entry[2];tip.TextSize=9;tip.TextColor3=Color3.fromRGB(178,168,195)
        tip.BackgroundTransparency=1;tip.Position=UDim2.fromOffset(3,0);tip.Size=UDim2.new(1,-6,0,11);tip.TextXAlignment=Enum.TextXAlignment.Left;tip.Parent=b
        if entry[1]=="displayName"or entry[1]=="crewName"then b.FocusLost:Connect(function()if applyProfile then applyProfile()end end)end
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
    local suggestions=Instance.new("TextLabel");suggestions.Name="CrewSuggestionsTitle";suggestions.Text="Ảnh đề xuất"
    suggestions.BackgroundTransparency=1;suggestions.TextColor3=Color3.fromRGB(210,199,241);suggestions.TextSize=11
    suggestions.Font=Enum.Font.GothamMedium;suggestions.TextXAlignment=Enum.TextXAlignment.Left
    suggestions.Position=UDim2.fromOffset(4,438);suggestions.Size=UDim2.new(1,-8,0,18);suggestions.Parent=card
    local choice=button("CrewSuggestionChristmas","",462);choice.Size=UDim2.new(1,-4,0,80)
    choice.BackgroundColor3=Color3.fromRGB(41,35,59)
    local border=Instance.new("UIStroke",choice);border.Thickness=1
    local thumbnail=Instance.new("ImageLabel");thumbnail.Name="Thumbnail";thumbnail.BackgroundTransparency=1
    thumbnail.Position=UDim2.fromOffset(8,8);thumbnail.Size=UDim2.fromOffset(64,64);thumbnail.ScaleType=Enum.ScaleType.Fit;thumbnail.Parent=choice
    local function choiceText(name,value,y,size)
        local label=Instance.new("TextLabel");label.Name=name;label.Text=value;label.TextSize=size;label.Font=Enum.Font.Gotham
        label.TextColor3=Color3.fromRGB(228,220,245);label.TextXAlignment=Enum.TextXAlignment.Left;label.BackgroundTransparency=1
        label.Position=UDim2.fromOffset(84,y);label.Size=UDim2.new(1,-92,0,20);label.Parent=choice;return label
    end
    choiceText("Title",CrewImages.christmas.label,13,12)
    local suggestionHint=choiceText("Hint","Bấm để chọn ảnh này",40,10)
    local function selection()
        local selected=inputs.crewImage.Text==CrewImages.christmas.key
        border.Color=selected and Color3.fromRGB(164,118,255)or Color3.fromRGB(76,62,111)
        choice:SetAttribute("Selected",selected)
    end
    local loading=false
    loadSuggestion=function(selectImage)
        if selectImage then inputs.crewImage.Text=CrewImages.christmas.key;selection()end
        if loading then return end
        loading=true;suggestionHint.Text="Đang tải ảnh…"
        task.spawn(function()
            local asset,why=CrewImages.resolve(CrewImages.christmas.key)
            loading=false;if not card.Parent then return end
            thumbnail.Image=asset
            suggestionHint.Text=asset~=""and "Bấm chọn · Lưu & áp dụng"or "Chưa tải được · Bấm thử lại"
            if inputs.crewImage.Text==CrewImages.christmas.key then preview.Image=asset end
            if asset==""and selectImage and api.SetStatus then api.SetStatus(tostring(why))end
        end)
    end
    choice.Activated:Connect(function()loadSuggestion(true)end)
    inputs.crewImage:GetPropertyChangedSignal("Text"):Connect(selection);selection()
    local hint=Instance.new("TextLabel");hint.Name="AdminHint";hint.BackgroundTransparency=1;hint.Text="40M / 50M: mức Admin cho bản sao cục bộ"
    hint.Position=UDim2.fromOffset(0,550);hint.Size=UDim2.new(1,0,0,18);hint.TextSize=10;hint.TextColor3=Color3.fromRGB(178,168,195);hint.Parent=card
    -- Keep race and Save next to the basic fields instead of below the image gallery.
    local shift=index==1 and 108 or 40
    for _,node in ipairs(card:GetChildren())do
        if node:IsA("GuiObject")and node~=header and node~=pirate and node~=marine and node~=neutral then
            node.Position+=UDim2.fromOffset(0,shift)
        end
    end
    local footer=584+shift
    local raceButtons={}
    if index==1 then
        local caption=Instance.new("TextLabel");caption.Name="CompanionRaceTitle";caption.Text="Tộc bạn 1"
        caption.BackgroundTransparency=1;caption.TextSize=11;caption.TextColor3=Color3.fromRGB(210,199,241)
        caption.TextXAlignment=Enum.TextXAlignment.Left;caption.Position=UDim2.fromOffset(4,80);caption.Size=UDim2.new(1,-8,0,18);caption.Parent=card
        for i,entry in ipairs({{"Cyborg","Cyborg"},{"Angel","Thiên thần V4"}})do
            local choice=button("Race"..entry[1],entry[2],104,.5,(i-1)*.5);raceButtons[entry[1]]=choice
            choice.Activated:Connect(function()
                local previous=profile.race;profile.race=entry[1]
                if applyProfile and not applyProfile()then profile.race=previous end
                if reflow then reflow()end
            end)
        end
    end
    local peopleOpen=false
    local people=button("PeopleOptions","★ People / Bounty-Honor ▾",footer)
    local function input(name,description,y)
        local node=Instance.new("TextBox");node.Name=name;node.Text=tostring(profile[name]or "");node.PlaceholderText=description
        node.ClearTextOnFocus=false;node.Position=UDim2.fromOffset(0,y);node.Size=UDim2.new(1,-4,0,34)
        node.BackgroundColor3=Color3.fromRGB(41,35,59);node.TextColor3=Color3.new(1,1,1);node.TextSize=11;node.Font=Enum.Font.Gotham;node.Parent=card
        local tip=Instance.new("TextLabel",node);tip.BackgroundTransparency=1;tip.Text=description;tip.TextSize=9;tip.TextColor3=Color3.fromRGB(178,168,195)
        tip.Position=UDim2.fromOffset(3,0);tip.Size=UDim2.new(1,-6,0,11);tip.TextXAlignment=Enum.TextXAlignment.Left
        inputs[name]=node;return node
    end
    local peopleName=input("peopleName","Tên trên bảng · trống = tên bản sao",footer+40)
    local showRow=button("PeopleVisible","",footer+80)
    local star=button("PeopleStar","",footer+120)
    
    showRow.Activated:Connect(function()profile.peopleVisible=not profile.peopleVisible;reflow()end)
    star.Activated:Connect(function()profile.peopleStar=not profile.peopleStar;reflow()end)
    people.Activated:Connect(function()peopleOpen=not peopleOpen;reflow()end)
    local apply=button("ApplyProfile","Lưu & áp dụng bạn "..index,index==1 and 144 or 80)
    local bottomApply=button("ApplyProfileBottom","Lưu & áp dụng bạn "..index,footer+48)
    applyProfile=function()
        local raw=inputs.crewImage.Text:match("^%s*(.-)%s*$")
        if raw~=""and Profiles.image(raw)==""then if api.SetStatus then api.SetStatus("Ảnh nhóm: nhập ID Roblox hoặc tên file PNG/JPG trong Workspace.")end;return false end
        if raw~=""and Profiles.imageAsset(raw)==""then if api.SetStatus then api.SetStatus("Không tìm thấy ảnh trong Workspace của trình chạy.")end;return false end
        for key,input in pairs(inputs)do profile[key]=input.Text end
        profile.sword=api.GetCompanionProfile(index).sword
        if not titleEdited then profile.title=api.GetCompanionProfile(index).title end
        local ok,why=api.SetCompanionProfile(index,profile)
        updateImage()
        if api.SetStatus then api.SetStatus(ok and "Đã lưu thông số bạn "..index or tostring(why))end
        return ok
    end
    apply.Activated:Connect(applyProfile);bottomApply.Activated:Connect(applyProfile)
    reflow=function()
        peopleName.Visible=peopleOpen;showRow.Visible=peopleOpen;star.Visible=peopleOpen
        for _,key in ipairs({"crewName","crewBounty","crewImage"})do inputs[key].Visible=profile.team=="Pirates"end
        preview.Visible=profile.team=="Pirates";choice.Visible=profile.team=="Pirates";suggestions.Visible=profile.team=="Pirates"
        showRow.Text=profile.peopleVisible and "Hiện tên bản sao trong People: BẬT"or "Hiện tên bản sao trong People: TẮT"
        star.Text=profile.peopleStar and "Sao băng: BẬT"or "Sao băng: TẮT"
        for race,choice in pairs(raceButtons)do choice.BackgroundColor3=profile.race==race and Color3.fromRGB(115,78,220)or Color3.fromRGB(46,44,68)end
        local bottom=footer+40+(peopleOpen and 120 or 0)
        bottomApply.Position=UDim2.fromOffset(0,bottom+8);expandedHeight=bottom+48
        card.Size=UDim2.new(1,0,0,expanded and expandedHeight or 32)
    end
    refresh();updateImage()
    return card
end
return Profiles
