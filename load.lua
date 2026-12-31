local path="blox-catalog-client-12.107.lua"
local source,chunk
if type(readfile)=="function"then
    local ok,value=pcall(readfile,path)
    if ok and type(value)=="string"then source=value;chunk=loadstring(source,"Catalog v12.107")end
end
if not chunk then
    source=game:HttpGet("https://raw.githubusercontent.com/minztung24-pixel/catalog/main/client.lua?v=12.107")
    chunk=assert(loadstring(source,"Catalog v12.107"))
    if type(writefile)=="function"then pcall(writefile,path,source)end
end
return chunk()
