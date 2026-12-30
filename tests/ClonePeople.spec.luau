return function(People,Actor)
    local gui=Instance.new("Folder");local screen=Instance.new("ScreenGui",gui);screen.Name="PlayerList"
    local body=Instance.new("Frame",screen);body.Name="Body";body.Size=UDim2.fromOffset(242,88)
    local clip=Instance.new("Frame",body)
    local scroll=Instance.new("ScrollingFrame",clip);scroll.Size=UDim2.fromOffset(242,88)
    local offset=Instance.new("Frame",scroll);offset.Name="OffsetUndoFrame"
    for _,team in ipairs({"Pirates","Marines","Neutral"})do
        local group=Instance.new("Frame",offset);group.Name="TeamList_"..team
    end
    local sample=Instance.new("Frame",offset.TeamList_Pirates);sample.Name="PlayerEntry_42";sample.BackgroundTransparency=.83;sample.BackgroundColor3=Color3.fromRGB(90,40,20)
    local name=Instance.new("TextLabel",sample);name.Name="PlayerName";name.TextColor3=Color3.fromRGB(170,195,220);name.TextSize=17;name.Font=Enum.Font.Gotham
    local stat=Instance.new("TextLabel",sample);stat.Name="PlayerStatDisplay";stat.TextXAlignment=Enum.TextXAlignment.Right
    local model=Instance.new("Model",workspace);model.Name="PeopleTest"
    local root=Instance.new("Part",model);root.Name="HumanoidRootPart";root.Anchored=true;root.Position=Vector3.new(0,-10000,0)
    local plate=Actor.attachInfo(model,nil,{profileVersion=2,team="Pirates",honor=30000000,crewName="El Krazy",crewBounty=31234991671,peopleStar=true},"Preview Friend")
    assert(plate.Frame.Rank.Text=="El Krazy"and plate.Frame.Bounty.Text=="Crew Bounty: 31,234,991,671")
    assert(model:GetAttribute("BountyHonor")==30000000,"People uses personal Bounty, not the crew total")
    local manager=People.new(gui,function()return {model}end);manager:step()
    local row=manager.rows[model]
    assert(row and row.Parent.Name=="TeamList_Pirates"and row.PlayerName.Text=="Preview Friend"and row.PlayerStatDisplay.Text=="30M"and row.Star.Visible)
    assert(row.BackgroundTransparency==sample.BackgroundTransparency and row.BackgroundColor3==sample.BackgroundColor3)
    assert(row.PlayerName.TextColor3==name.TextColor3 and row.PlayerName.TextSize==17 and row.PlayerStatDisplay.TextXAlignment==Enum.TextXAlignment.Right)
    assert(row.Star:GetAttribute("Shape")=="ShootingStar"and row.Star.Streak1 and row.Star.StarEdge10,"Use a shooting-star outline with streaks instead of a regular star or megaphone")
    model:SetAttribute("Team","Neutral");model:SetAttribute("BountyHonor",-10);model:SetAttribute("PeopleName","Changed");model:SetAttribute("PeopleStar",false)
    manager:step();row=manager.rows[model]
    assert(row.Parent.Name=="TeamList_Neutral"and row.PlayerStatDisplay.Text=="-10"and row.PlayerName.Text=="Changed"and not row.Star.Visible)
    model:SetAttribute("PeopleVisible",false);manager:step();assert(not manager.rows[model])
    model:SetAttribute("PeopleVisible",true);manager:step();assert(manager.rows[model])
    model:Destroy();manager:step();assert(not next(manager.rows))
    manager:close();assert(scroll.Size==UDim2.fromOffset(242,88));gui:Destroy()
    assert(People.short(29900000)=="29.9M"and People.short(0)=="0"and People.short(12000000)=="12M")
    return true
end
