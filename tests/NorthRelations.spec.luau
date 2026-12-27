return function(Catalog)
    local north=assert(Catalog.byId["1777"])
    local frost=assert(Catalog.byId["1771"])
    local permanent=assert(Catalog.byId["399"])
    assert(Catalog.permanentFor(north)==permanent)
    assert(Catalog.permanentFor(frost)==permanent)
    assert(north.fruitForm=="North"and frost.fruitForm=="North"and frost.baseFruitId==north.id)
    assert(Catalog.matches(permanent,"Permanent Dragon (North)"))
    assert(not Catalog.permanentFor(permanent))
    local found=Catalog.search("Permanent Dragon (North)","Permanent")
    assert(#found==1 and found[1].id=="399","North uses the genuine shared Permanent ID")
    return true
end
