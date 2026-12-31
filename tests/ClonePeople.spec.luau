return function(People,Actor)
 local model=Instance.new("Model",workspace);model:SetAttribute("UserId",987654321012);model:SetAttribute("Username","Preview_Friend")
 local root=Instance.new("Part",model);root.Name="HumanoidRootPart";root.Anchored=true;root.Position=Vector3.new(0,-10000,0)
 Actor.attachInfo(model,nil,{profileVersion=2,team="Pirates",honor=50000000,crewName="VFX",peopleStar=true,peopleVerified=true,level=2810,background=22},"Zenith_VFX")
 local function signal()return {Fire=function(self,value)self.last=value;self.count=(self.count or 0)+1 end}end
 local raw={gameStats={{name="Bounty/Honor",order=1}},teamCount=3,playerCount=1,teams={}}
 for i,team in ipairs({"Marines","Pirates","Neutral"})do table.insert(raw.teams,{id=team,name=team,order=i,isNeutral=team=="Neutral",players={},stats={["Bounty/Honor"]=0},showEntry=false})end
 table.insert(raw.teams[2].players,{userId=5,player={},stats={["Bounty/Honor"]=2000000}});raw.teams[2].stats["Bounty/Honor"]=2000000
 local store={Changed=signal(),GetSnapshot=function()return raw end}
 local requests,actions=0,0
 local native={_store=store,_social={Changed=signal(),Get=function()return {native=true}end},_profiles={Changed=signal(),Get=function()return {native=true}end,Request=function()requests+=1 end},_handleAction=function()actions+=1 end}
 local original=store.GetSnapshot
 local options={controller=native};local manager=People.new(nil,function()return {model}end,options)
 manager:step();local player=manager.entries[987654321012];assert(player and typeof(player)=="table","Do not create a fake Player instance")
 local merged=store:GetSnapshot();assert(merged.playerCount==2 and merged.teams[2].players[1].player==player,"Native sorting puts the 50M row before 2M")
 assert(merged.teams[2].stats["Bounty/Honor"]==52000000 and raw.teams[2].stats["Bounty/Honor"]==2000000,"Never mutate the server snapshot")
 assert(merged.teams[1].showEntry and merged.teams[2].showEntry)
 assert(native._social:Get(player.UserId).iconInfo.specialGroup=="Star","Use the game's original Star badge atlas, not drawn lines")
 assert(player.DisplayName=="Zenith_VFX"and player.Name=="Preview_Friend")
 local profile=native._profiles:Get(player.UserId);assert(profile.CrewName=="VFX"and profile.IsInCrew)
 assert(profile.Level==2810 and profile.BackgroundIndex==22 and profile.Verified and profile.Settings.LevelVisible=="Everyone")
 model:SetAttribute("GameTitleText","Equal to the Heavens");model:SetAttribute("GameTitleColor",Color3.new(1,1,0));manager:step()
 assert(native._profiles:Get(player.UserId).TitleText=="Equal to the Heavens"and native._profiles:Get(player.UserId).TitleColor==Color3.new(1,1,0))
 local row=Instance.new("Frame");local holder=Instance.new("Frame",row);holder.Name="PlayerName"
 local label=Instance.new("TextLabel",holder);label.Name="PlayerName";label.Text="Zenith_VFX"
 People.badge(row,true);assert(holder.BloxCatalogVerifiedBadge.Image=="rbxasset://textures/ui/VerifiedBadgeNameIcon.png")
 People.badge(row,false);assert(not holder:FindFirstChild("BloxCatalogVerifiedBadge"));row:Destroy()
 native._profiles:Request(player);assert(requests==0,"Opening local metadata must not request a nonexistent server Player profile")
 native:_handleAction({Type="RequestFriend",Player=player});assert(actions==0,"Never send a social action for a local facade")
 native:_handleAction({Type="ViewProfile",Player=player});assert(actions==1)
 local viewed;options.viewProfile=function(target)viewed=target;return true end
 native:_handleAction({Type="ViewProfile",Player=player});assert(viewed==model and actions==1,'Local View Profile must open the configured companion data')
 model:SetAttribute("Team","Neutral");model:SetAttribute("BountyHonor",-10);manager:step()
 assert(store:GetSnapshot().teams[3].players[1].player==player and not native._profiles:Get(player.UserId).IsInCrew)
 model:SetAttribute("PeopleVisible",false);manager:step();assert(store:GetSnapshot()==raw)
 manager:close();assert(store.GetSnapshot==original and store.Changed.last==raw)
 model:Destroy();return true
end
