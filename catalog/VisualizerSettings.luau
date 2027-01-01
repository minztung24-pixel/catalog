local GameTitles = require(script.Parent.GameTitles)
local CompanionProfiles = require(script.Parent.CompanionProfiles)
local Settings={}
function Settings.new(api)
    local legacy="BloxCatalog_Visualizer_"..tostring(api.placeId)..".json"
    local file=api.gameId and api.userId and ("BloxCatalog_Visualizer_"..api.gameId.."_"..api.userId..".json")or legacy
    local function companionDefaults()
        return {mode="display",role="off",color="blue",roleColor="red",ownerShine="white",
            adminShine="white",developerShine="white",creatorShine="white",direction="right",height=0.75,size=1}
    end
    local data={version=1,hideRoom=true,username="",avatar="",weapon="",
        cachedAvatarName="",cachedAvatarId=0,cachedDisplayName="",
        pack="",customBundle="",developer=false,developerMode="developer",developerColor="blue",
        developerRole="off",developerRoleColors={owner="red",admin="red",developer="red",creator="red"},
        developerOwnerShine="white",developerAdminShine="white",
        developerDeveloperShine="white",developerCreatorShine="white",
        cloneTitleMode="follow",cloneRole="follow",cloneGameTitle="",companionGameTitles={"",""},
        companionTitles={companionDefaults(),companionDefaults()},
        companionProfiles={CompanionProfiles.clean(),CompanionProfiles.clean()},companionUsernames={"",""},companionPacks={"default","default"},
        developerShineDirection="right",developerHeight=0.75,developerSize=1,
        page="avatar",collapsed=false,race="",dracoColor="Black",controls={},stateSlots={},
        autoExecute=false}
    local disk=type(api.readfile)=="function" and type(api.writefile)=="function"
    local raw=api.raw
    if not raw and disk then
        local paths={file,file..".backup"}
        if file~=legacy then table.insert(paths,legacy);table.insert(paths,legacy..".backup")end
        for _,path in ipairs(paths)do
            local ok,value=pcall(api.readfile,path)
            if ok and type(value)=="string"then
                local valid,decoded=pcall(api.http.JSONDecode,api.http,value)
                if valid and type(decoded)=="table"and decoded.version==1 then raw=value;break end
            end
        end
    end
    if not raw and disk and game.GameId==994732206 then
        local ok,previous=pcall(api.readfile,"THT_Item_Visualizer_"..tostring(api.placeId)..".json")
        if ok and type(previous)=="string"then
            local decoded,value=pcall(function()return api.http:JSONDecode(previous)end)
            if decoded and type(value)=="table"then
                value.weapon="";value.autoExecute=false
                local encoded,text=pcall(function()return api.http:JSONEncode(value)end)
                if encoded then raw=text end
            end
        end
    end
    if not raw and api.env then raw=api.env.__BloxCatalogVisualizerSettings end
    if type(raw)=="string" then
        local ok,value=pcall(function() return api.http:JSONDecode(raw) end)
        if ok and type(value)=="table" and value.version==1 then
            if type(value.cachedAvatarName)=="string"and #value.cachedAvatarName<=40 and value.cachedAvatarName:match("^[%w_]*$")
                and type(value.cachedAvatarId)=="number"and value.cachedAvatarId>0 and value.cachedAvatarId%1==0
                and type(value.cachedDisplayName)=="string"and #value.cachedDisplayName<=100 then
                data.cachedAvatarName=value.cachedAvatarName;data.cachedAvatarId=value.cachedAvatarId;data.cachedDisplayName=value.cachedDisplayName
            end
            if type(value.hideRoom)=="boolean" then data.hideRoom=value.hideRoom end
            if type(value.username)=="string" and #value.username<=40
                and (value.username=="" or value.username:match("^[%w_]+$")) then data.username=value.username end
            if type(value.avatar)=="string" and #value.avatar<=40
                and (value.avatar=="" or value.avatar:match("^[%w_]+$")) then data.avatar=value.avatar end
            if type(value.weapon)=="string" and #value.weapon<=40
                and value.weapon:match("^[%w_]*$") then data.weapon=value.weapon end
            if value.pack=="community" or value.pack=="aura" then data.pack=value.pack end
            if type(value.customBundle)=="string" and #value.customBundle<=16 and value.customBundle:match("^%d+$") then data.customBundle=value.customBundle end
            if value.pack=="custom" and data.customBundle~="" then data.pack="custom" end
            if type(value.developer)=="boolean" then data.developer=value.developer end
            if value.developerMode=="developer" or value.developerMode=="creator"
                or value.developerMode=="owner" or value.developerMode=="admin"
                or value.developerMode=="display" then data.developerMode=value.developerMode end
            if value.developerRole=="off" or value.developerRole=="owner"
                or value.developerRole=="admin" or value.developerRole=="developer"
                or value.developerRole=="creator" then
                data.developerRole=value.developerRole end
            if value.cloneTitleMode=="follow" or value.cloneTitleMode=="off"
                or value.cloneTitleMode=="developer" or value.cloneTitleMode=="creator"
                or value.cloneTitleMode=="owner" or value.cloneTitleMode=="admin"
                or value.cloneTitleMode=="display" then data.cloneTitleMode=value.cloneTitleMode end
            if value.cloneRole=="follow" or value.cloneRole=="off"
                or value.cloneRole=="owner" or value.cloneRole=="admin"
                or value.cloneRole=="developer" or value.cloneRole=="creator" then data.cloneRole=value.cloneRole end
            if GameTitles.valid(value.cloneGameTitle)then data.cloneGameTitle=value.cloneGameTitle end
            if type(value.companionGameTitles)=="table"then
                for index=1,2 do
                    if GameTitles.valid(value.companionGameTitles[index])then data.companionGameTitles[index]=value.companionGameTitles[index]end
                end
            end
            if type(value.companionTitles)=="table" then
                for index=1,2 do
                    local saved=value.companionTitles[index]
                    if type(saved)=="table" then
                        local style=data.companionTitles[index]
                        if saved.mode=="off" or saved.mode=="developer" or saved.mode=="creator"
                            or saved.mode=="owner" or saved.mode=="admin"
                            or saved.mode=="display" then style.mode=saved.mode end
                        if saved.role=="off" or saved.role=="owner" or saved.role=="admin"
                            or saved.role=="developer" or saved.role=="creator" then style.role=saved.role end
                        if saved.color=="blue" or saved.color=="sky" or saved.color=="navy" or saved.color=="red"
                            or saved.color=="yellow" then style.color=saved.color end
                        if saved.roleColor=="blue" or saved.roleColor=="sky" or saved.roleColor=="navy"
                            or saved.roleColor=="red" or saved.roleColor=="yellow" then
                            style.roleColor=saved.roleColor end
                        for _,field in ipairs({"ownerShine","adminShine","developerShine","creatorShine"}) do
                            if saved[field]=="white" or saved[field]=="yellow" or saved[field]=="red" then
                                style[field]=saved[field]
                            end
                        end
                        if saved.direction=="right" or saved.direction=="left" then
                            style.direction=saved.direction end
                        if type(saved.height)=="number" and saved.height==saved.height then
                            style.height=math.clamp(saved.height,0,3) end
                        if type(saved.size)=="number" and saved.size==saved.size then
                            style.size=math.clamp(saved.size,0.7,1.6) end
                    end
                end
            end
            if type(value.companionUsernames)=="table" then
                for index=1,2 do
                    local name=value.companionUsernames[index]
                    if type(name)=="string" and (name==""
                        or (#name>=3 and #name<=20 and name:match("^[%w_]+$"))) then
                        data.companionUsernames[index]=name
                    end
                end
            end
            if type(value.companionProfiles)=="table"then for i=1,2 do data.companionProfiles[i]=CompanionProfiles.clean(value.companionProfiles[i])end end
            if type(value.companionPacks)=="table" then
                for index=1,2 do
                    local pack=value.companionPacks[index]
                    if pack=="default" or pack=="community" or pack=="aura" then
                        data.companionPacks[index]=pack
                    end
                end
            end
            if value.developerRoleShine=="white" or value.developerRoleShine=="yellow"
                or value.developerRoleShine=="red" then
                data.developerOwnerShine=value.developerRoleShine
                data.developerAdminShine=value.developerRoleShine
            end
            for _,entry in ipairs({{"developerOwnerShine","owner"},
                {"developerAdminShine","admin"},{"developerDeveloperShine","developer"},
                {"developerCreatorShine","creator"}}) do
                local selected=value[entry[1]]
                if selected=="white" or selected=="yellow" or selected=="red" then
                    data[entry[1]]=selected
                end
            end
            if value.developerColor=="blue" or value.developerColor=="sky" or value.developerColor=="navy" or value.developerColor=="red"
                or value.developerColor=="yellow" then data.developerColor=value.developerColor end
            if type(value.developerRoleColors)=="table" then
                for _,role in ipairs({"owner","admin","developer","creator"}) do
                    local selected=value.developerRoleColors[role]
                    if selected=="blue" or selected=="sky" or selected=="navy" or selected=="red"
                        or selected=="yellow" then data.developerRoleColors[role]=selected end
                end
            end
            if value.developerShineDirection=="right" or value.developerShineDirection=="left" then
                data.developerShineDirection=value.developerShineDirection end
            if type(value.developerHeight)=="number" and value.developerHeight==value.developerHeight then
                data.developerHeight=math.clamp(value.developerHeight,0,3) end
            if type(value.developerSize)=="number" and value.developerSize==value.developerSize then
                data.developerSize=math.clamp(value.developerSize,0.7,1.6) end
            if value.page=="avatar" or value.page=="weapons" or value.page=="effects" or value.page=="clone"or value.page=="states"or value.page=="chat"then data.page=value.page end
            if type(value.collapsed)=="boolean" then data.collapsed=value.collapsed end
            if type(value.race)=="string"and ({Human=true,Rabbit=true,Shark=true,Angel=true,Ghoul=true,Cyborg=true,Draco=true})[value.race]then data.race=value.race end
            if value.dracoColor=="Black"or value.dracoColor=="Green"then data.dracoColor=value.dracoColor end
            for _,key in ipairs({"T","J","E","R"})do if type(value.controls)=="table"and value.controls[key]==true then data.controls[key]=true end end
            for slot=5,7 do if type(value.stateSlots)=="table"and value.stateSlots[tostring(slot)]==true then data.stateSlots[tostring(slot)]=true end end
            if type(value.autoExecute)=="boolean" then data.autoExecute=value.autoExecute end
        end
    end
    local function save()
        local ok,encoded=pcall(function() return api.http:JSONEncode(data) end)
        if not ok then return false end
        if api.env then api.env.__BloxCatalogVisualizerSettings=encoded end
        if not disk then return false end
        local read,previous=pcall(api.readfile,file)
        local written=pcall(function()
            if read then
                local valid,decoded=pcall(function()return api.http:JSONDecode(previous)end)
                if valid and type(decoded)=="table"and decoded.version==1 then api.writefile(file..".backup",previous)end
            end
            api.writefile(file,encoded)
            assert(api.readfile(file)==encoded,"Settings write failed")
        end)
        if not written and read then pcall(api.writefile,file,previous)end
        return written
    end
    return data,save,disk,file
end

function Settings.decode(raw,http)
    assert(type(raw)=="string"and #raw<=65536,"Mã cấu hình quá dài")
    raw=raw:gsub("^CATALOG1:","")
    local value=http:JSONDecode(raw)
    assert(type(value)=="table"and value.version==1,"Mã cấu hình không hợp lệ")
    return Settings.new({http=http,raw=raw})
end
return Settings
