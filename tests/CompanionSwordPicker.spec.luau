return function(Picker,Profiles)
    local host=Instance.new("Frame")
    local values={Profiles.clean({title="Keep A"}),Profiles.clean({title="Keep B"})}
    local rejected=false
    local api={GetCompanionProfile=function(i)return values[i]end,SetCompanionSword=function(i,sword)
        if rejected then return false,"Fixture rejection"end
        local copy=table.clone(values[i]);copy.sword=sword;values[i]=Profiles.clean(copy);return true
    end,SetCompanionProfile=function(i,profile)values[i]=Profiles.clean(profile);return true end}
    local function invoke(button)
        for _,connection in ipairs(getconnections(button.Activated))do if connection.Function then return connection.Function()end end
        error("Missing selector callback")
    end
    local ok,why=xpcall(function()
        local a=Picker.mount(host,api,1,12);local b=Picker.mount(host,api,2,17)
        assert(a.Visible and b.Visible and a.LayoutOrder==12 and b.LayoutOrder==17)
        invoke(a.TripleDarkBlade)
        assert(values[1].sword=="Triple Dark Blade"and values[2].sword=="")
        assert(a.TripleDarkBlade.Text:find("✓",1,true))
        invoke(b.DarkBlade)
        assert(values[1].sword=="Triple Dark Blade"and values[2].sword=="Dark Blade V3")
        local profile=Profiles.mount(host,api,1,14)
        invoke(a.DarkBlade);invoke(profile.ApplyProfile)
        assert(values[1].sword=="Dark Blade V3"and values[1].title=="Keep A","Profile Apply must preserve the Spawn sword selector")
        rejected=true;invoke(a.TripleDarkBlade)
        assert(values[1].sword=="Dark Blade V3"and a.DarkBlade.Text:find("✓",1,true),"Rejected changes must retain selection")
    end,debug.traceback)
    host:Destroy();assert(ok,why)
    return true
end
