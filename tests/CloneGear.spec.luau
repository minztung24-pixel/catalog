return function(Gear)
    for race=1,3 do for sword=1,3 do
        local calls=0
        local choice=Gear.pick({NextInteger=function(_,low,high)
            assert(low==1 and high==3);calls+=1;return calls==1 and race or sword
        end})
        assert(calls==2 and choice.race==({"Shark","Draco","Cyborg"})[race]and choice.wingColor=="Green")
        assert(choice.sword==({"Dark Blade V1","Midnight Blade","Cursed Dual Katana"})[sword]and choice.gun=="Skull Guitar")
    end end
    return true
end
