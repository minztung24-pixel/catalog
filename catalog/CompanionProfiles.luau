local CrewImages = require(script.Parent.CrewImages)
local Catalog = require(script.Parent.Catalog)
local ProfileLocations = require(script.Parent.ProfileLocations)
local Profiles={}
function Profiles.fightingStyles()
    local rows={}
    for _,item in ipairs(Catalog.databases.Skills)do
        if item.idType=="Moveset"and item.gameCategory=="Fighting Style"then table.insert(rows,item)end
    end
    table.sort(rows,function(a,b)return a.name<b.name end);return rows
end
function Profiles.fightingStyle(value)
    if tonumber(value)==0 then return 0 end
    for _,item in ipairs(Profiles.fightingStyles())do if tonumber(item.id)==tonumber(value)then return tonumber(item.id)end end
    return 1108
end
function Profiles.showcaseItems()
    local rows={}
    for _,item in pairs(Catalog.byId)do
        if not item.hiddenInCatalog and(item.rarity=="Mythical"or item.rarity=="Legendary")and
            (item.category=="Swords"or item.category=="Guns"or item.isPhysicalFruit or item.category=="Wardrobe")then table.insert(rows,item)end
    end
    table.sort(rows,function(a,b)return a.category==b.category and a.name<b.name or a.category<b.category end)
    return rows
end
function Profiles.showcase(value)
    local source=type(value)=="table"and value or {1190,460,1771,1238,1239,1277}
    local allowed={};for _,item in ipairs(Profiles.showcaseItems())do allowed[tonumber(item.id)]=true end
    local rows,seen={},{}
    for i=1,6 do local id=tonumber(source[i]);id=allowed[id]and not seen[id]and id or 0;rows[i]=id;if id~=0 then seen[id]=true end end
    return rows
end
local function whole(value,low,high,fallback)
    local n=tonumber(value)
    return n and n==n and n>=low and n<=high and math.floor(n)or fallback
end
function Profiles.backgrounds()
    local ok,data=pcall(function()return require(game.ReplicatedStorage.Modules.ProfileBackgrounds)end)
    if not ok then return {}end
    local rows={}
    for id,name in pairs(data.IdToNameMap)do
        local definition=data.List[name]
        if tonumber(id)and definition and type(definition.Image)=="string"then table.insert(rows,{id=tonumber(id),name=name,image=definition.Image})end
    end
    table.sort(rows,function(a,b)return a.id<b.id end);return rows
end
function Profiles.teamColor(team)
    local native=game:GetService("Teams"):FindFirstChild(team)
    if native then return native.TeamColor.Color end
    return team=="Pirates"and Color3.fromRGB(255,89,89)or team=="Marines"and Color3.fromRGB(175,221,255)or Color3.fromRGB(163,162,165)
end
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
    local modern=(tonumber(value.profileVersion)or 0)>=3
    local bounty=modern and whole(value.bounty,0,9007199254740991,2500000)or team=="Pirates"and honor or 0
    local marineHonor=modern and whole(value.marineHonor,0,9007199254740991,0)or team=="Marines"and honor or 0
    local neutralHonor=modern and whole(value.neutralHonor,-10,9007199254740991,-10)or team=="Neutral"and honor or -10
    honor=team=="Pirates"and bounty or team=="Marines"and marineHonor or neutralHonor
    local legacy=(tonumber(value.profileVersion)or 0)<2
    local crewName=caption(value.crewName,60,"")
    if legacy and team=="Pirates"and crewName==""then crewName=caption(value.rank,60,"")end
    local rank=caption(value.rank,60,"")
    if team~="Marines"then rank=""elseif rank==""or rank=="Sea Wanderers"then rank=honor>=2500000 and "Commander"or "Seaman Recruit"end
    local crewBounty=tonumber(value.crewBounty)
    return {profileVersion=3,team=team,honor=honor,bounty=bounty,marineHonor=marineHonor,neutralHonor=neutralHonor,rank=rank,crewName=crewName,
        crewBounty=crewBounty and crewBounty==crewBounty and math.clamp(math.floor(crewBounty),0,9007199254740991)or math.max(0,honor),
        crewImage=Profiles.image(value.crewImage),displayName=caption(value.displayName,60,""),title=caption(value.title,80,""),
        peopleName=caption(value.peopleName,60,""),peopleVisible=value.peopleVisible~=false,peopleStar=value.peopleStar==true,peopleVerified=value.peopleVerified==true,
        race=(value.race=="Draco"or value.race=="Angel")and "Draco"or "Cyborg",wingColor=value.wingColor=="Green"and "Green"or "Black",lightningSkin=value.lightningSkin==0 and 0 or value.lightningSkin==461 and 461 or 464,
        lastSeenLocation=ProfileLocations.clean(value.lastSeenLocation),
        level=whole(value.level,1,1000000,1),background=whole(value.background,0,1000000,0),
        showcase=Profiles.showcase(value.showcase),fightingStyle=Profiles.fightingStyle(value.fightingStyle),raceVersion=4,
        sword=(value.sword=="Dark Blade V3"or value.sword=="Triple Dark Blade")and value.sword or ""}
end
function Profiles.mount(parent,api,index,order)
    if not api or not api.GetCompanionProfile then return end
    local profile=Profiles.clean(api.GetCompanionProfile(index))
    local card=Instance.new("Frame");card.Name="Friend"..index.."Profile";card.BackgroundTransparency=1
    card.LayoutOrder=order;card.ClipsDescendants=true;card.Parent=parent
    local expanded,crewOpen,peopleOpen=true,false,false
    local inputs,raceButtons,lightningButtons,wingButtons={},{},{},{}
    local reflow,applyProfile
    local function button(name,label,width,x)
        local b=Instance.new("TextButton");b.Name=name;b.Text=label;b.Size=UDim2.new(width or 1,-4,0,32)
        b.Position=UDim2.fromScale(x or 0,0);b.BackgroundColor3=Color3.fromRGB(64,55,96);b.TextColor3=Color3.new(1,1,1)
        b.Font=Enum.Font.GothamMedium;b.TextSize=11;b.BorderSizePixel=0;b.Parent=card
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,6);return b
    end
    local function input(key,caption)
        local b=Instance.new("TextBox");b.Name=key;b.Text=tostring(profile[key]or "");b.PlaceholderText=caption;b.ClearTextOnFocus=false
        b.Size=UDim2.new(1,-4,0,42);b.BackgroundColor3=Color3.fromRGB(41,35,59);b.TextColor3=Color3.new(1,1,1)
        b.TextSize=12;b.Font=Enum.Font.Gotham;b.BorderSizePixel=0;b.Parent=card;inputs[key]=b
        local padding=Instance.new("UIPadding",b);padding.PaddingTop=UDim.new(0,12)
        local label=Instance.new("TextLabel",b);label.Name="Caption";label.Text=caption;label.BackgroundTransparency=1
        label.Position=UDim2.fromOffset(6,-10);label.Size=UDim2.new(1,-12,0,14);label.TextSize=10
        label.TextColor3=Color3.fromRGB(178,168,195);label.Font=Enum.Font.Gotham;label.TextXAlignment=Enum.TextXAlignment.Left
        if key=="displayName"or key=="crewName"or key=="peopleName"then b.FocusLost:Connect(function()if applyProfile then applyProfile()end end)end
        return b
    end
    local header=button("Toggle","Thông số bạn "..index.." · Phe / Bounty [+]")
    header.Activated:Connect(function()expanded=not expanded;reflow()end)
    local teams={}
    for i,entry in ipairs({{"Pirates","Hải tặc"},{"Marines","Hải quân"},{"Neutral","Trung lập"}})do
        local b=button(entry[1],entry[2],1/3,(i-1)/3);teams[entry[1]]=b
        b.Activated:Connect(function()local previous=profile.team;profile.team=entry[1];if applyProfile and not applyProfile()then profile.team=previous end;reflow()end)
    end
    local bounty=input("bounty","Bounty · Hải tặc")
    local marineHonor=input("marineHonor","Honor · Hải quân")
    local neutralHonor=input("neutralHonor","Chỉ số Trung lập")
    for _,node in ipairs({bounty,marineHonor,neutralHonor})do node.FocusLost:Connect(function()if applyProfile then applyProfile()end end)end
    local presets={}
    for i,n in ipairs({10,20,30,40,50})do
        local b=button("Bounty"..n,n.."M"..(n>=40 and " Admin"or ""),.2,(i-1)*.2);presets[i]=b
        b.Activated:Connect(function()local node=profile.team=="Pirates"and bounty or profile.team=="Marines"and marineHonor or neutralHonor;node.Text=tostring(n*1000000);applyProfile()end)
    end
    local name=input("displayName","Tên hiển thị (trống = avatar)")
    if index==1 then for i,entry in ipairs({{"Cyborg","Cyborg · V4"},{"Draco","Draco · V4"}})do
        local b=button("Race"..entry[1],entry[2],.5,(i-1)*.5);raceButtons[entry[1]]=b
        b.Activated:Connect(function()local previous=profile.race;profile.race=entry[1];if not applyProfile()then profile.race=previous end;reflow()end)
    end end
    if index==1 then for i,entry in ipairs({{"Black","Vàng · viền đen"},{"Green","Vàng · viền xanh"}})do
        local b=button("Wing"..entry[1],entry[2],.5,(i-1)*.5);wingButtons[entry[1]]=b
        b.Activated:Connect(function()local previous=profile.wingColor;profile.wingColor=entry[1];if not applyProfile()then profile.wingColor=previous end;reflow()end)
    end end
    for i,entry in ipairs({{0,"Lightning: Tắt"},{461,"Lightning: Blue"},{464,"Lightning: Purple"}})do
        local b=button("Lightning"..entry[1],entry[2],1/3,(i-1)/3);b.TextSize=10;lightningButtons[entry[1]]=b
        b.Activated:Connect(function()local previous=profile.lightningSkin;profile.lightningSkin=entry[1];if not applyProfile()then profile.lightningSkin=previous end;reflow()end)
    end
    local crew=button("CrewOptions","Nhóm Hải tặc · Tên / Ảnh [+]")
    local crewName=input("crewName","Tên nhóm trên đầu bản sao")
    local crewBounty=input("crewBounty","Crew Bounty · Tổng thưởng của nhóm")
    local crewImage=input("crewImage","Ảnh nhóm: ID Roblox hoặc file PNG/JPG")
    local preview=Instance.new("ImageLabel",card);preview.Name="CrewPreview";preview.BackgroundTransparency=1;preview.Size=UDim2.fromOffset(56,56);preview.ScaleType=Enum.ScaleType.Fit
    local function updateImage()preview.Image=Profiles.imageAsset(crewImage.Text)end
    crewImage.FocusLost:Connect(updateImage)
    local imageButton=button("PreviewCrewImage","Xem ảnh nhóm",.76,.24)
    imageButton.Activated:Connect(updateImage)
    local choice=button("CrewSuggestionChristmas","");choice.Size=UDim2.new(1,-4,0,66)
    local thumbnail=Instance.new("ImageLabel",choice);thumbnail.Name="Thumbnail";thumbnail.BackgroundTransparency=1
    thumbnail.Position=UDim2.fromOffset(5,5);thumbnail.Size=UDim2.fromOffset(56,56);thumbnail.ScaleType=Enum.ScaleType.Fit
    local label=Instance.new("TextLabel",choice);label.Name="Hint";label.BackgroundTransparency=1;label.Text=CrewImages.christmas.label.."\nBấm để chọn ảnh"
    label.TextWrapped=true;label.Position=UDim2.fromOffset(70,4);label.Size=UDim2.new(1,-78,1,-8);label.TextColor3=Color3.new(1,1,1);label.TextSize=11;label.Font=Enum.Font.Gotham
    local function selection()choice:SetAttribute("Selected",crewImage.Text==CrewImages.christmas.key)end
    local loading=false
    local function loadSuggestion(selectImage)
        if selectImage then crewImage.Text=CrewImages.christmas.key;selection()end
        if loading then return end;loading=true
        task.spawn(function()
            local asset,why=CrewImages.resolve(CrewImages.christmas.key);loading=false;if not card.Parent then return end
            thumbnail.Image=asset;if crewImage.Text==CrewImages.christmas.key then preview.Image=asset end
            if selectImage and asset==""and api.SetStatus then api.SetStatus(tostring(why))end
        end)
    end
    choice.Activated:Connect(function()loadSuggestion(true)end)
    crewImage:GetPropertyChangedSignal("Text"):Connect(selection);selection()
    crew.Activated:Connect(function()crewOpen=not crewOpen;if crewOpen then loadSuggestion()end;reflow()end)
    local people=button("PeopleOptions","People · Tên / Biểu tượng [+]")
    local peopleName=input("peopleName","Tên trên People · trống = tên bản sao")
    local level=input("level","Level hồ sơ · nhập thủ công")
    level.FocusLost:Connect(function()if applyProfile then applyProfile()end end)
    local backgroundOpen=false
    local backgroundButton=button("ProfileBackgrounds","Chọn nền hồ sơ [+]")
    local backgrounds=Profiles.backgrounds()
    local backgroundList=Instance.new("ScrollingFrame",card);backgroundList.Name="ProfileBackgroundList";backgroundList.BackgroundTransparency=1
    backgroundList.BorderSizePixel=0;backgroundList.Size=UDim2.new(1,-4,0,154);backgroundList.Active=true;backgroundList.ClipsDescendants=true
    backgroundList.ScrollBarThickness=4;backgroundList.ScrollingDirection=Enum.ScrollingDirection.Y;backgroundList.CanvasSize=UDim2.fromOffset(0,#backgrounds*60)
    for i,entry in ipairs(backgrounds)do
        local b=button("Background"..entry.id,"");b.Parent=backgroundList;b.Size=UDim2.new(1,-8,0,54);b.Position=UDim2.fromOffset(0,(i-1)*60)
        local image=Instance.new("ImageLabel",b);image.Image=entry.image;image.BackgroundTransparency=1;image.Position=UDim2.fromOffset(4,4);image.Size=UDim2.fromOffset(108,46);image.ScaleType=Enum.ScaleType.Crop
        local name=Instance.new("TextLabel",b);name.Text=entry.name;name.TextWrapped=true;name.BackgroundTransparency=1;name.TextSize=11;name.Font=Enum.Font.Gotham
        name.TextColor3=Color3.new(1,1,1);name.Position=UDim2.fromOffset(120,2);name.Size=UDim2.new(1,-124,1,-4)
        b.Activated:Connect(function()profile.background=entry.id;applyProfile();reflow()end)
    end
    backgroundButton.Activated:Connect(function()backgroundOpen=not backgroundOpen;reflow()end)
    local showRow=button("PeopleVisible","");local star=button("PeopleStar","");local verified=button("PeopleVerified","")
    people.Activated:Connect(function()peopleOpen=not peopleOpen;reflow()end)
    showRow.Activated:Connect(function()profile.peopleVisible=not profile.peopleVisible;applyProfile();reflow()end)
    star.Activated:Connect(function()profile.peopleStar=not profile.peopleStar;applyProfile();reflow()end)
    verified.Activated:Connect(function()profile.peopleVerified=not profile.peopleVerified;applyProfile();reflow()end)
    local apply=button("ApplyProfile","Lưu & áp dụng bạn "..index)
    local lastSeen=button("LastSeenOptions","")
    local locationPicker=ProfileLocations.mount(card,{index=index,get=function()return profile.lastSeenLocation end,set=function(id)
        local previous=profile.lastSeenLocation;profile.lastSeenLocation=id
        if not applyProfile()then profile.lastSeenLocation=previous;return false end
        reflow();return true
    end})
    lastSeen.Activated:Connect(function()locationPicker:open()end)
    local styleToggle=button("FightingStyleOptions","")
    local styleOpen=false
    local styles=Profiles.fightingStyles()
    local styleList=Instance.new("ScrollingFrame",card);styleList.Name="FightingStyleChoices";styleList.BackgroundTransparency=1
    styleList.BorderSizePixel=0;styleList.Size=UDim2.new(1,-4,0,174);styleList.Active=true;styleList.ClipsDescendants=true;styleList.ScrollBarThickness=4
    styleList.CanvasSize=UDim2.fromOffset(0,(#styles+1)*42)
    local function chooseStyle(id)
        local previous=profile.fightingStyle;profile.fightingStyle=id
        if not applyProfile()then profile.fightingStyle=previous end;reflow()
    end
    local noStyle=button("FightingStyle0","Không trang bị fighting style");noStyle.Parent=styleList;noStyle.Size=UDim2.new(1,-8,0,36)
    noStyle.Activated:Connect(function()chooseStyle(0)end)
    for i,item in ipairs(styles)do
        local b=button("FightingStyle"..item.id,"");b.Parent=styleList;b.Size=UDim2.new(1,-8,0,36);b.Position=UDim2.fromOffset(0,i*42)
        local icon=Instance.new("ImageLabel",b);icon.Name="Icon";icon.BackgroundTransparency=1;icon.Size=UDim2.fromOffset(32,32);icon.Position=UDim2.fromOffset(2,2)
        local asset=Catalog.iconFor(item);icon.Image=asset.icon;icon.ImageRectOffset=Vector2.new(table.unpack(asset.iconRectOffset or {0,0}));icon.ImageRectSize=Vector2.new(table.unpack(asset.iconRectSize or {0,0}))
        local label=Instance.new("TextLabel",b);label.BackgroundTransparency=1;label.Position=UDim2.fromOffset(39,0);label.Size=UDim2.new(1,-43,1,0)
        label.Text=item.name..(asset.icon==""and " · chưa có icon gốc"or "");label.Font=Enum.Font.Gotham;label.TextSize=10;label.TextWrapped=true;label.TextColor3=Color3.new(1,1,1)
        b.Activated:Connect(function()chooseStyle(tonumber(item.id))end)
    end
    styleToggle.Activated:Connect(function()styleOpen=not styleOpen;reflow()end)
    local showcaseToggle=button("ShowcaseOptions","Profile Showcase · 6 ô [+]")
    local showcaseOpen,slotOpen=false,1;local slots={}
    local showcaseList=Instance.new("ScrollingFrame",card);showcaseList.Name="ShowcaseChoices";showcaseList.BackgroundTransparency=1
    showcaseList.BorderSizePixel=0;showcaseList.Size=UDim2.new(1,-4,0,180);showcaseList.Active=true;showcaseList.ClipsDescendants=true;showcaseList.ScrollBarThickness=4
    local choices=Profiles.showcaseItems();showcaseList.CanvasSize=UDim2.fromOffset(0,(#choices+1)*42)
    for i=1,6 do
        local b=button("ShowcaseSlot"..i,"",.5,(i-1)%2*.5);b.TextSize=10;b.TextWrapped=true;slots[i]=b
        b.Activated:Connect(function()slotOpen=i;reflow()end)
    end
    local function choose(id)
        local previous=table.clone(profile.showcase)
        for i,current in ipairs(profile.showcase)do if id~=0 and i~=slotOpen and current==id then profile.showcase[i]=profile.showcase[slotOpen]end end
        profile.showcase[slotOpen]=id
        if not applyProfile()then profile.showcase=previous end;reflow()
    end
    local empty=button("ShowcaseEmpty","Bỏ món ở ô đang chọn");empty.Parent=showcaseList;empty.Size=UDim2.new(1,-8,0,36);empty.Activated:Connect(function()choose(0)end)
    for i,item in ipairs(choices)do
        local b=button("ShowcaseItem"..item.id,"");b.Parent=showcaseList;b.Size=UDim2.new(1,-8,0,36);b.Position=UDim2.fromOffset(0,i*42)
        local icon=Instance.new("ImageLabel",b);icon.Name="Icon";icon.BackgroundTransparency=1;icon.Image=item.icon
        icon.ImageRectOffset=Vector2.new(table.unpack(item.iconRectOffset or {0,0}));icon.ImageRectSize=Vector2.new(table.unpack(item.iconRectSize or {0,0}));icon.Size=UDim2.fromOffset(32,32);icon.Position=UDim2.fromOffset(2,2)
        local name=Instance.new("TextLabel",b);name.BackgroundTransparency=1;name.Position=UDim2.fromOffset(39,0);name.Size=UDim2.new(1,-43,1,0)
        name.Text=item.name;name.Font=Enum.Font.Gotham;name.TextSize=10;name.TextWrapped=true;name.TextColor3=Color3.new(1,1,1)
        b.Activated:Connect(function()choose(tonumber(item.id))end)
    end
    showcaseToggle.Activated:Connect(function()showcaseOpen=not showcaseOpen;reflow()end)
    applyProfile=function()
        local raw=crewImage.Text:match("^%s*(.-)%s*$")
        if profile.team=="Pirates"and raw~=""and(Profiles.image(raw)==""or Profiles.imageAsset(raw)=="")then
            if api.SetStatus then api.SetStatus("Ảnh nhóm: nhập ID Roblox hoặc tên file PNG/JPG có trong Workspace.")end;return false
        end
        local candidate=table.clone(profile);for key,node in pairs(inputs)do candidate[key]=node.Text end
        candidate.sword=api.GetCompanionProfile(index).sword;candidate.title=""
        local ok,why=api.SetCompanionProfile(index,candidate)
        if ok then profile=Profiles.clean(candidate);updateImage()end
        if api.SetStatus then api.SetStatus(ok and "Đã lưu thông số bạn "..index or tostring(why))end
        if reflow then reflow()end;return ok
    end
    apply.Activated:Connect(applyProfile)
    reflow=function()
        for _,node in ipairs(card:GetChildren())do if node:IsA("GuiObject")then node.Visible=false end end
        local y=0
        local function row(nodes,height)
            for _,node in ipairs(nodes)do node.Visible=true;node.Position=UDim2.new(node.Position.X.Scale,node.Position.X.Offset,0,y)end
            y+=(height or 32)+8
        end
        header.Text="Thông số bạn "..index.." · Phe / Bounty "..(expanded and "[-]"or "[+]");row({header})
        if expanded then
            row({teams.Pirates,teams.Marines,teams.Neutral})
            for team,b in pairs(teams)do
                b.BackgroundColor3=profile.team==team and Profiles.teamColor(team)or Color3.fromRGB(46,44,68)
                b.TextColor3=profile.team==team and team~="Pirates"and Color3.fromRGB(20,24,34)or Color3.new(1,1,1)
                b.Text=(profile.team==team and "✓ "or "")..({Pirates="Hải tặc",Marines="Hải quân",Neutral="Trung lập"})[team]
            end
            row({bounty},42);row({marineHonor},42)
            if profile.team=="Neutral"then row({neutralHonor},42)end
            row(presets);row({name},42)
            if index==1 then
                row({raceButtons.Cyborg,raceButtons.Draco})
                for race,b in pairs(raceButtons)do b.BackgroundColor3=profile.race==race and Color3.fromRGB(115,78,220)or Color3.fromRGB(46,44,68)end
                if profile.race=="Draco"then
                    row({wingButtons.Black,wingButtons.Green})
                    for color,b in pairs(wingButtons)do b.BackgroundColor3=profile.wingColor==color and Color3.fromRGB(115,78,220)or Color3.fromRGB(46,44,68)end
                end
            end
            row({lightningButtons[0],lightningButtons[461],lightningButtons[464]})
            for skin,b in pairs(lightningButtons)do b.BackgroundColor3=profile.lightningSkin==skin and Color3.fromRGB(115,78,220)or Color3.fromRGB(46,44,68)end
            if profile.team=="Pirates"then
                crew.Text="Nhóm Hải tặc · Tên / Ảnh "..(crewOpen and "[-]"or "[+]");row({crew})
                if crewOpen then row({crewName},42);row({crewBounty},42);row({crewImage},42);row({preview,imageButton},56);row({choice},66)end
            end
            people.Text="People · Tên / Biểu tượng "..(peopleOpen and "[-]"or "[+]");row({people})
            if peopleOpen then
                showRow.Text="Hiện trong People: "..(profile.peopleVisible and "BẬT"or "TẮT")
                star.Text="Sao băng: "..(profile.peopleStar and "BẬT"or "TẮT")
                verified.Text="Tích xanh (hiển thị): "..(profile.peopleVerified and "BẬT"or "TẮT")
                row({peopleName},42);row({level},42);row({showRow});row({star});row({verified})
                local selected="Mặc định";for _,entry in ipairs(backgrounds)do if entry.id==profile.background then selected=entry.name end end
                backgroundButton.Text="Nền: "..selected..(backgroundOpen and " [-]"or " [+]");row({backgroundButton})
                if backgroundOpen then row({backgroundList},154)end
            end
            lastSeen.Text="Last Seen: "..ProfileLocations.name(profile.lastSeenLocation).." · Chọn [+]";row({lastSeen})
            local style=Catalog.byId[tostring(profile.fightingStyle)]
            styleToggle.Text="Skill hồ sơ: "..(style and style.name or "Tắt")..(styleOpen and " [-]"or " [+]");row({styleToggle})
            if styleOpen then row({styleList},174)end
            showcaseToggle.Text="Profile Showcase · 6 ô "..(showcaseOpen and "[-]"or "[+]");row({showcaseToggle})
            if showcaseOpen then
                for i,b in ipairs(slots)do local item=Catalog.byId[tostring(profile.showcase[i])];b.Text=i.." · "..(item and item.name or "Trống");b.BackgroundColor3=i==slotOpen and Color3.fromRGB(115,78,220)or Color3.fromRGB(46,44,68)end
                for i=1,6,2 do row({slots[i],slots[i+1]})end
                row({showcaseList},180)
            end
            row({apply})
        end
        card.Size=UDim2.new(1,0,0,y-8)
    end
    reflow();updateImage();return card
end
return Profiles
