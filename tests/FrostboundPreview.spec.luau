return function(Preview)
    assert(Preview.supports({id="1771",skinId="1780"}))
    assert(not Preview.supports({id="1771",skinId="1779"})and not Preview.supports({id="1777",skinId="1780"}))
    local now,active=0,true;local calls={}
    local input=Preview.controls({SkillDown=function(key,point)table.insert(calls,{"down",key,point})end,
        SkillUp=function(key)table.insert(calls,{"up",key})end}, {Cooldown={TAP=.5,Z=5,X=7,C=10,V=1,F=3.5}},function()return now end,function()return active end)
    local goal=Vector3.new(10,5,20)
    assert(not input:down("Q",goal))
    local ok,first=input:down("M1",goal);assert(ok and calls[1][2]=="TAP"and calls[1][3]==goal)
    assert(not input:down("Z",goal),"Don't interrupt a held native skill")
    assert(input:remaining("M1")==1 and input:up("M1",first))
    assert(calls[2][2]=="TAP"and not input:down("M1",goal))
    now=.5;local again,second=input:down("M1",goal);assert(again)
    assert(not input:up("M1",first),"Old tap release cannot end a newer hold")
    assert(input:up("M1",second))
    assert(input:down("Z",goal));input:up("Z");now=3
    assert(input:remaining("Z")>0 and input:remaining("Z")<1)
    active=false;assert(not input:down("C",goal));active=true
    now=10;assert(input:down("C",goal));input:close()
    assert(calls[#calls][1]=="up"and calls[#calls][2]=="C")
    assert(not input:down("V",goal)and not input:up("C"))
    return true
end
