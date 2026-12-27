return function(Gacha,Inventory)
    local progress={rolls=0};local all={}
    for _=1,17 do
        local awards;progress,awards=Gacha.advanceProgress(progress,10)
        for _,id in ipairs(awards)do assert(not all[id],"Bonus awarded twice");all[id]=true end
    end
    local final;progress,final=Gacha.advanceProgress(progress,5)
    assert(progress.rolls==175 and #final==1 and final[1]=="1771")
    all["1771"]=true
    local milestones=Gacha.milestones(progress)
    assert(#milestones==8)
    for _,row in ipairs(milestones)do assert(all[row.id]and row.received and row.rolls==row.limit)end
    local after,extra=Gacha.advanceProgress(progress,10);assert(#extra==0 and after.rolls==185)
    assert(Gacha.progress({rolls=0/0}).rolls==0 and Gacha.progress({rolls=-1}).rolls==0)
    local crossed,awards=Gacha.advanceProgress({rolls=3},3)
    assert(crossed.rolls==6 and #awards==2 and awards[1]=="1746"and awards[2]=="495")
    local state=Inventory.new();assert(Gacha.award(state,{"1746","1746","495"}))
    assert(state.items["1746"].count==2 and state.items["495"].count==1,"Random and bonus copies stack")
    local failure=Inventory.new()
    failure.native={sync=function(_,item)return item.id~="495","fixture failure"end,restore=function()return true end}
    assert(not Gacha.award(failure,{"1746","495"}))
    assert(not next(failure.items)and failure.lastClear==nil,"Failed grants roll back without consuming progress or Undo Clear")
    local root=Instance.new("Folder")
    local gui=Instance.new("ScreenGui",root);gui.Name="PremiumChromaticWinterGacha26_Window"
    local tile=Instance.new("Frame",gui);tile.Name="1746"
    local label=Instance.new("TextLabel",tile);label.Text="0/4"
    local chance=Instance.new("TextLabel",tile);chance.Text="32%"
    state.balance.applied=true;state.rollProgress={rolls=3}
    local binding=Gacha.new(root,state,function()end,function()return true end)
    local shop=Instance.new("ScreenGui",root);shop.Name="ShopMenuRoot"
    local banner=Instance.new("Frame",shop);banner.Name="ChromaticBanner"
    local outer={}
    for index,row in ipairs(Gacha.milestones(state.rollProgress))do
        local tile=Instance.new("Frame",banner);tile.Name="Fruit"..index
        local value=Instance.new("TextLabel",tile);value.Text="0/"..row.limit;outer[row.id]=value
    end
    outer["1746"].RichText=true;outer["1746"].Text='<font color="#ffff00">0</font>/4'
    local outerChance=Instance.new("TextLabel",outer["1746"].Parent);outerChance.Text="32%"
    local unrelated=Instance.new("TextLabel",shop);unrelated.Text="0/4"
    assert(binding:setRows({{id="1746",weight=100}}))
    binding:refreshProgress();assert(label.Text=="3/4")
    assert(outer["1746"].Text=='<font color="#ffff00">3</font>/4',"Outer Shop keeps native styling and matches inner progress")
    assert(outer["1771"].Text=="3/175"and unrelated.Text=="0/4","Only the complete Winter banner is synchronized")
    assert(outerChance.Text=="100%","Shop odds follow the same local pool as the inner window")
    state.rollProgress={rolls=78};binding:refreshProgress()
    assert(label.Text=="4/4"and outer["1746"].Text=='<font color="#ffff00">4</font>/4')
    assert(outer["1764"].Text=="75/75"and outer["1743"].Text=="78/100"and outer["1771"].Text=="78/175")
    banner:Destroy()
    banner=Instance.new("Frame",shop);banner.Name="RemountedBanner"
    for index,row in ipairs(Gacha.milestones(state.rollProgress))do
        local tile=Instance.new("Frame",banner);tile.Name=tostring(index)
        local value=Instance.new("TextLabel",tile);value.Text="0/"..row.limit;outer[row.id]=value
    end
    binding:refreshProgress();assert(outer["1771"].Text=="78/175","Reopened Shop uses persisted progress")
    state.rollProgress={rolls=3};binding:refreshProgress()
    assert(chance.Text=="100%","Native chance label follows the configured local pool")
    label.Text="1/4";binding:refreshProgress();assert(label.Text=="3/4")
    assert(binding:resetProgress()and state.rollProgress.rolls==0 and state.items["1746"].count==2,"Reset keeps received items")
    binding:refreshProgress();assert(label.Text=="0/4")
    assert(outer["1771"].Text=="0/175","Reset synchronizes both surfaces immediately")
    binding:close();assert(label.Text=="1/4","Restore the latest native progress when the simulator closes")
    assert(chance.Text=="32%","Restore the native chance label")
    root:Destroy()
    return true
end
