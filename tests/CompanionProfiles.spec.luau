return function(Profiles,Settings)
    local a=Profiles.clean({team="Marines",honor="4200000",rank="Commander",title="Example",displayName="Test",sword="Triple Dark Blade"})
    local b=Profiles.clean({team="Pirates",honor=7654321,rank="Crew",title="Other",sword="Dark Blade V3"})
    assert(a.team=="Marines"and a.honor==4200000 and b.team=="Pirates"and b.honor==7654321)
    assert(Profiles.clean({honor=0/0}).honor==2500000)
    assert(Profiles.clean({honor=-4}).honor==0)
    assert(#Profiles.clean({rank=string.rep("x",100)}).rank==60)
    assert(Profiles.clean({sword="Unknown"}).sword==""and Profiles.clean({}).sword=="")
    local value=Settings.new({http=game.HttpService,raw=game.HttpService:JSONEncode({version=1,companionProfiles={a,b}})})
    assert(value.companionProfiles[1].honor==4200000 and value.companionProfiles[2].title=="Other")
    assert(value.companionProfiles[1].sword=="Triple Dark Blade"and value.companionProfiles[2].sword=="Dark Blade V3")
    value.companionProfiles[1].honor=1
    assert(value.companionProfiles[2].honor==7654321,"Friend profiles must not alias each other")
    return true
end
