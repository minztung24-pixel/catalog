return function(Gear)
    for sword=1,2 do
        local choice=Gear.pick({NextInteger=function(_,low,high)
            assert(low==1 and high==2);return sword
        end})
        assert(choice.race=="Draco"and choice.wingColor=="Green")
        assert(choice.sword==({"Dark Blade V1","Midnight Blade"})[sword]and choice.gun=="Skull Guitar")
    end
    return true
end
