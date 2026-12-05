return function(source)
    for _,cached in ipairs({"return 17","invalid lua",false})do
        local fetches,writes=0,0
        local env=setmetatable({
            readfile=function()assert(cached);return cached end,
            writefile=function(_,value)assert(value=="return 17");writes+=1 end,
            game={HttpGet=function()fetches+=1;return "return 17"end},
        },{__index=getfenv()})
        local chunk=assert(loadstring(source));setfenv(chunk,env)
        assert(chunk()==17)
        assert(fetches==(cached=="return 17"and 0 or 1)and writes==fetches,"Warm loader skips the large download; invalid cache fetches a valid replacement")
    end
    return true
end
