return function(Titles,Settings)
    assert(#Titles.entries==216 and #Titles.search("","all")==216)
    local indices={}
    for _,r in ipairs(Titles.entries)do
        assert(not indices[r.index]);indices[r.index]=true
        assert(Titles.byId[r.id]==r and #r.color==3)
        for _,c in ipairs(r.color)do assert(c>=0 and c<=255)end
    end
    assert(Titles.byId["true egglord"]~=Titles.byId["True Egglord"],"Case-sensitive native IDs must survive")
    assert(Titles.byId["Innovator"].availability=="event"and Titles.byId["Bread Chaser"].source=="player")
    assert(Titles.byId["Realm Creator"].source=="player","Do not infer creator category from the name")
    local obtainable={};for _,r in ipairs(Titles.search("","obtainable"))do obtainable[r.id]=true end
    assert(obtainable["Equal to the Heavens"]and not obtainable.Youtuber and not obtainable["rip_family"])
    assert(#Titles.search("  Uzoth  ","creator")==1)
    assert(#Titles.search("%[", "all")==0,"Search must use literal matching")
    local models={}
    local function model()
        local m=Instance.new("Model");m.Parent=workspace
        local h=Instance.new("Part");h.Name="Head";h.Anchored=true;h.Transparency=1;h.Parent=m
        table.insert(models,m);return m
    end
    local c=Titles.new();local a,b=model(),model()
    assert(c:Set("clone","Leviathan")and c:Set("friend1","Youtuber"))
    assert(not c:Set("real","Leviathan")and not c:Set("clone","invalid"))
    c:Attach("clone",a);c:Attach("friend1",b)
    assert(a.Head.CatalogCloneGameTitle.Label.Text=="[Leviathan]")
    assert(a.Head.CatalogCloneGameTitle.ExtentsOffsetWorldSpace==Vector3.zero,"Native template extent offset must not push titles offscreen")
    assert(b.Head.CatalogCloneGameTitle.Label.Text=="[YouTuber]")
    assert(c:Set("clone","")and not a.Head:FindFirstChild("CatalogCloneGameTitle"))
    assert(b.Head:FindFirstChild("CatalogCloneGameTitle"),"Targets are independent")
    assert(c:Set("clone","Leviathan"));a:Destroy();local replacement=model();c:Attach("clone",replacement)
    assert(replacement.Head.CatalogCloneGameTitle:GetAttribute("TitleId")=="Leviathan")
    c:Destroy();assert(not replacement.Head:FindFirstChild("CatalogCloneGameTitle"));assert(not c:Set("clone","Leviathan"))
    for _,m in ipairs(models)do m:Destroy()end
    local files={};local api={http=game:GetService("HttpService"),placeId=123,
        readfile=function(p)assert(files[p]);return files[p]end,writefile=function(p,v)files[p]=v end}
    local data,save=Settings.new(api);data.cloneGameTitle="true egglord";data.companionGameTitles={"Leviathan","Youtuber"};assert(save())
    local loaded=Settings.new(api);assert(loaded.cloneGameTitle=="true egglord"and loaded.companionGameTitles[2]=="Youtuber")
    api.raw=api.http:JSONEncode({version=1,cloneGameTitle="unknown",companionGameTitles={"Leviathan","<b>fake</b>"}})
    loaded=Settings.new(api);assert(loaded.cloneGameTitle==""and loaded.companionGameTitles[1]=="Leviathan"and loaded.companionGameTitles[2]=="")
    return true
end
