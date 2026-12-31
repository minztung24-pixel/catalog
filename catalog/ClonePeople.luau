-- Local data adapter for the existing native PlayerList and dropdown.
local People={}
function People.short(value)
 local n=tonumber(value)or 0;local unit,divisor="",1
 if math.abs(n)>=1000000000 then unit="B";divisor=1000000000 elseif math.abs(n)>=1000000 then unit="M";divisor=1000000 elseif math.abs(n)>=1000 then unit="K";divisor=1000 end
 return string.format(divisor==1 and "%.0f"or "%.1f",n/divisor):gsub("%.0$","")..unit
end
function People.identity(model)
 local id=model:GetAttribute("UserId");local username=model:GetAttribute("Username")
 if type(id)~="number"or id%1~=0 or id<=0 or type(username)~="string"or not username:match("^[%w_]+$")then return end
 local player={UserId=id,Name=username,Parent=game.Players,MembershipType=Enum.MembershipType.None,HasRobloxSubscription=false,__companion=model}
 function player:GetPropertyChangedSignal(key)return model:GetAttributeChangedSignal(key=="DisplayName"and "PeopleName"or key)end
 function player:GetAttribute(key)return model:GetAttribute(key)end
 return setmetatable(player,{__index=function(_,key)
  if key=="DisplayName"then return model:GetAttribute("PeopleName")or model:GetAttribute("DisplayName")or username end
  if key=="HasVerifiedBadge"then return model:GetAttribute("HasVerifiedBadge")==true end
 end})
end
function People.profile(model)
 local crew=model:GetAttribute("Team")=="Pirates"and(model:GetAttribute("CrewName")or "")or ""
 return {TitleText=model:GetAttribute("GameTitleText")or "",TitleColor=model:GetAttribute("GameTitleColor"),Level=model:GetAttribute("PeopleLevel")or 1,BackgroundIndex=model:GetAttribute("PeopleBackground"),Settings={LevelVisible="Everyone",CrewVisible="Everyone"},IsInCrew=crew~="",CrewName=crew,Verified=model:GetAttribute("PeopleVerified")==true}
end
function People.badge(row,enabled)
 local container=row:FindFirstChild("PlayerName",true)
 if not container then return end
 local label=container:IsA("TextLabel")and container or container:FindFirstChild("PlayerName")
 if not label or not label:IsA("TextLabel")then return end
 local holder=label.Parent
 local icon=holder:FindFirstChild("BloxCatalogVerifiedBadge")
 if not enabled then if icon then icon:Destroy()end;return end
 if not icon then
  icon=Instance.new("ImageLabel");icon.Name="BloxCatalogVerifiedBadge";icon.Image="rbxasset://textures/ui/VerifiedBadgeNameIcon.png"
  icon.BackgroundTransparency=1;icon.Size=UDim2.fromOffset(16,16);icon.AnchorPoint=Vector2.new(0,.5);icon.Parent=holder
 end
 icon.Position=UDim2.new(0,math.min(label.TextBounds.X+4,math.max(0,holder.AbsoluteSize.X-16)),.5,0)
end
function People.merge(snapshot,entries)
 local result=table.clone(snapshot);result.teams={};local teams,seen={},{}
 for _,team in ipairs(snapshot.teams)do
  local copy=table.clone(team);copy.players=table.clone(team.players);copy.stats=table.clone(team.stats)
  teams[team.name]=copy;table.insert(result.teams,copy)
  for _,row in ipairs(team.players)do seen[row.userId]=true end
 end
 local added=0
 for _,player in pairs(entries)do
  local model=player.__companion;local team=teams[model:GetAttribute("Team")or "Pirates"]
  if team and not seen[player.UserId]then
   seen[player.UserId]=true;added+=1
   table.insert(team.players,{player=player,userId=player.UserId,isLocal=false,stats={["Bounty/Honor"]=model:GetAttribute("BountyHonor")or 0}})
  end
 end
 if added==0 then return snapshot end
 for _,team in ipairs(result.teams)do
  team.showEntry=not team.isNeutral or #team.players>0
  table.sort(team.players,function(a,b)local av,bv=a.stats["Bounty/Honor"]or 0,b.stats["Bounty/Honor"]or 0;return av~=bv and av>bv or av==bv and a.userId<b.userId end)
  for _,stat in ipairs(snapshot.gameStats)do
   local total=0;for _,row in ipairs(team.players)do if type(row.stats[stat.name])=="number"then total+=row.stats[stat.name]end end
   team.stats[stat.name]=total
  end
 end
 result.playerCount=(snapshot.playerCount or 0)+added;result.teamCount=#result.teams
 return result
end
function People.new(gui,targets,options)
 options=options or {};local self={entries={},models={},closed=false,original={}}
 targets=targets or function()return game:GetService("CollectionService"):GetTagged("BloxCatalogPeopleEntry")end
 local function present(fn,...)if options.present then return options.present(fn,...)end;return fn(...)end
 local function bind()
  if self.controller then return true end
  local ok,ui=pcall(function()return options.controller or require(game.ReplicatedStorage.Controllers.UI.PlayerList)end)
  if not ok or not ui or not ui._store or not ui._social or not ui._profiles then return false end
  self.controller=ui
  local function replace(object,key,make)
   local original=object[key];local wrapped=make(original);object[key]=wrapped
   table.insert(self.original,{object=object,key=key,original=original,wrapped=wrapped});return original
  end
  self.snapshot=replace(ui._store,"GetSnapshot",function(original)return function(store)return People.merge(original(store),self.entries)end end)
  self.fire=replace(ui._store.Changed,"Fire",function(original)return function(signal,snapshot,...)return original(signal,People.merge(snapshot,self.entries),...)end end)
  replace(ui._social,"Get",function(original)return function(social,id)
   local player=self.entries[id]
   if player then return {relationship={isBlocked=false,isFollowing=false,friendStatus=Enum.FriendStatus.NotFriend},iconInfo={isPlaceOwner=false,specialGroup=player.__companion:GetAttribute("PeopleStar")and "Star"or nil}}end
   return original(social,id)
  end end)
  replace(ui._profiles,"Get",function(original)return function(profiles,id)local player=self.entries[id];return player and People.profile(player.__companion)or original(profiles,id)end end)
  replace(ui._profiles,"Request",function(original)return function(profiles,player)
   if type(player)=="table"and player.__companion then present(profiles.Changed.Fire,profiles.Changed,player.UserId);return end
   return original(profiles,player)
  end end)
  replace(ui,"_handleAction",function(original)return function(controller,action)
   local player=action.Player
   if type(player)=="table"and player.__companion then
    if action.Type=="ViewProfile"and options.viewProfile then return options.viewProfile(player.__companion)end
    if action.Type=="ViewProfile"or action.Type=="Examine"then return original(controller,action)end
    if options.tell then options.tell("Bản sao chỉ hiển thị cục bộ. View Profile / Examine dùng đúng tài khoản đã xác minh.")end
    return
   end
   return original(controller,action)
  end end)
  return true
 end
 function self:step()
  if self.closed or not bind()then return end
  local entries,models,signature={},{},{}
  local candidates=targets()
  table.sort(candidates,function(a,b)return (a:GetAttribute("CompanionIndex")or 99)<(b:GetAttribute("CompanionIndex")or 99)end)
  for _,model in ipairs(candidates)do
   if model:IsDescendantOf(workspace)and model:GetAttribute("PeopleVisible")~=false then
    local id=model:GetAttribute("UserId")
    if id and not entries[id]and not game.Players:GetPlayerByUserId(id)then
     local player=self.models[model]or People.identity(model)
     if player then
      entries[id]=player;models[model]=player
      table.insert(signature,table.concat({id,player.DisplayName,model:GetAttribute("Team")or "",model:GetAttribute("BountyHonor")or 0,model:GetAttribute("CrewName")or "",tostring(model:GetAttribute("PeopleStar")),tostring(model:GetAttribute("PeopleVerified")),model:GetAttribute("PeopleLevel")or 1,model:GetAttribute("PeopleBackground")or 0,model:GetAttribute("GameTitleText")or ""},"|"))
     end
    end
   end
  end
  table.sort(signature);signature=table.concat(signature,"\n")
  self.entries=entries;self.models=models
  if signature~=self.signature then
   self.signature=signature
   present(self.controller._store.Changed.Fire,self.controller._store.Changed,self.snapshot(self.controller._store))
   present(self.controller._social.Changed.Fire,self.controller._social.Changed)
   present(self.controller._profiles.Changed.Fire,self.controller._profiles.Changed)
  end
  local screen=gui and gui:FindFirstChild("PlayerList")
  if screen then for id,player in pairs(self.entries)do
   local row=screen:FindFirstChild("PlayerEntry_"..id,true)
   if row then People.badge(row,player.__companion:GetAttribute("PeopleVerified")==true)end
  end end
 end
 function self:close()
  if self.closed then return end;self.closed=true
  if self.connection then self.connection:Disconnect()end
  self.entries={};self.models={}
  for i=#self.original,1,-1 do local entry=self.original[i];if entry.object[entry.key]==entry.wrapped then entry.object[entry.key]=entry.original end end
  if self.controller then present(self.controller._store.Changed.Fire,self.controller._store.Changed,self.snapshot(self.controller._store))end
 end
 local elapsed=0
 self.connection=game.RunService.Heartbeat:Connect(function(dt)elapsed+=dt;if elapsed>=.25 then elapsed=0;self:step()end end)
 return self
end
return People
