return function(Images)
    local entry=Images.christmas
    assert(Images.find(entry.file)==entry,"Existing local selections migrate to the preset key")
    local png="\137PNG\13\10\26\10"..string.rep("x",entry.bytes-8)
    local data,fetches,writes=nil,0,0
    local api={read=function(path)assert(path==entry.file);if not data then error("missing")end;return data end,
        write=function(path,value)assert(path==entry.file);writes+=1;data=value end,
        asset=function(path)assert(path==entry.file);return "rbxasset://crew-fixture.png"end,
        fetch=function(url)assert(url==entry.url);fetches+=1;return png end}
    assert(Images.resolve(entry.key,api)=="rbxasset://crew-fixture.png"and fetches==1 and writes==1)
    assert(Images.resolve(entry.key,api)~=""and fetches==1,"Warm cache must not fetch the image again")
    data="truncated";assert(Images.resolve(entry.key,api)~=""and fetches==2 and writes==2)
    data=nil;api.fetch=function()return "not an image"end
    local asset,why=Images.resolve(entry.key,api);assert(asset==""and why)
    api.fetch=function()return png end;assert(Images.resolve(entry.key,api)~="","A failed download can be retried")
    assert(Images.resolve("preset:unknown",api)=="")
    return true
end
