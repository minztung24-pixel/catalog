return function(Gear)
    for race=1,2 do for sword=1,2 do
        local count=0
        local choice=Gear.pick({NextInteger=function(_,low,high)
            assert(low==1 and high==2);count+=1;return count==1 and race or sword
        end})
        assert(choice.race==({"Draco","Shark"})[race])
        assert(choice.sword==({"Dark Blade V1","Midnight Blade"})[sword]and choice.gun=="Skull Guitar")
    end end
    return true
end
