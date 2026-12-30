return function(Profiles,Settings)
    assert(Profiles.image("3025004395")=="rbxassetid://3025004395")
    assert(Profiles.image("crew.png")=="crew.png"and Profiles.image("../crew.png")==""and Profiles.image("https://unknown/a.png")=="")
    local custom=Profiles.clean({crewName="Test Crew",crewImage="3025004395",honor=50000000})
    local saved=Settings.new({http=game.HttpService,raw=game.HttpService:JSONEncode({version=1,companionProfiles={custom}})})
    assert(saved.companionProfiles[1].crewName=="Test Crew"and saved.companionProfiles[1].crewImage=="rbxassetid://3025004395"and saved.companionProfiles[1].honor==50000000)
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
    assert(utf8.len(Profiles.clean({crewName=string.rep("Nhóm",30)}).crewName)==60)
    local frame=Instance.new("Frame");local applied
    local card=Profiles.mount(frame,{GetCompanionProfile=function()return Profiles.clean({sword="Triple Dark Blade"})end,
        SetCompanionProfile=function(_,profile)applied=Profiles.clean(profile);return true end},1,1)
    local function click(name)
        for _,c in ipairs(getconnections(card[name].Activated))do if c.Function then c.Function()end end
    end
    click("Bounty40");assert(card.honor.Text=="40000000")
    click("Bounty50");card.crewName.Text="Saved Crew";card.crewImage.Text="3025004395";click("ApplyProfile")
    assert(applied and applied.honor==50000000 and applied.crewName=="Saved Crew"and applied.crewImage=="rbxassetid://3025004395"and applied.sword=="Triple Dark Blade")
    click("Toggle");assert(card.Size.Y.Offset==616)
    click("CrewSuggestionChristmas");task.wait(.1)
    assert(card.crewImage.Text=="preset:christmas"and card.CrewSuggestionChristmas:GetAttribute("Selected"))
    assert(card.CrewPreview.Image~=""and card.CrewSuggestionChristmas.Thumbnail.Image==card.CrewPreview.Image)
    click("ApplyProfile");assert(applied.crewImage=="preset:christmas"and applied.crewName=="Saved Crew"and applied.sword=="Triple Dark Blade")
    local restored=Settings.new({http=game.HttpService,raw=game.HttpService:JSONEncode({version=1,companionProfiles={applied}})})
    assert(restored.companionProfiles[1].crewImage=="preset:christmas")
    frame:Destroy()
    return true
end
