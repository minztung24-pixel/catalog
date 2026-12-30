-- User-supplied crew logo presets. Keep a stable key in saved profiles.
local Images={}
Images.christmas={key="preset:christmas",label="Giáng sinh",bytes=1198242,
    file="blox-catalog-crew-christmas-plush-edbcbbb4a265.png",
    url="https://raw.githubusercontent.com/minztung24-pixel/catalog/main/assets/crew/christmas-plush-edbcbbb4a265.png"}
local cached,busy={},{}
function Images.find(key)return(key==Images.christmas.key or key==Images.christmas.file)and Images.christmas or nil end
function Images.resolve(key,services)
    local entry=Images.find(key);if not entry then return "","Ảnh đề xuất không tồn tại."end
    key=entry.key
    local custom=services~=nil
    if not custom and cached[key]then return cached[key]end
    if not custom and busy[key]then
        repeat task.wait(.05)until not busy[key]
        if cached[key]then return cached[key]end
    end
    local api=services or {read=readfile,write=writefile,asset=getcustomasset,fetch=function(url)return game:HttpGet(url)end}
    if type(api.read)~="function"or type(api.write)~="function"or type(api.asset)~="function"then
        return "","Trình chạy chưa hỗ trợ ảnh nhóm từ file cục bộ."
    end
    if not custom then busy[key]=true end
    local ok,result=pcall(function()
        local function valid(data)return type(data)=="string"and #data==entry.bytes and data:sub(1,8)=="\137PNG\13\10\26\10"end
        local read,data=pcall(api.read,entry.file)
        if not read or not valid(data)then
            assert(type(api.fetch)=="function","Không tải được ảnh đề xuất.")
            data=api.fetch(entry.url);assert(valid(data),"Ảnh đề xuất tải chưa đầy đủ. Bấm lại để thử.")
            api.write(entry.file,data)
        end
        local asset=api.asset(entry.file)
        assert(type(asset)=="string"and asset~="","Không mở được ảnh đề xuất.")
        return asset
    end)
    if not custom then busy[key]=nil;if ok then cached[key]=result end end
    return ok and result or "",not ok and tostring(result)or nil
end
return Images
