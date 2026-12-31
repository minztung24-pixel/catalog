local Catalog = require(script.Parent.Catalog)
local CompanionProfiles = require(script.Parent.CompanionProfiles)
local Profiles=CompanionProfiles
local View={}
local function copy(value)
 if type(value)~="table"then return value end
 local out={};for k,v in pairs(value)do out[k]=copy(v)end;return out
end
function View.build(model,profile,defaults,statNames)
 profile=Profiles.clean(profile)
 local data=copy(defaults)
 data.Level=profile.level;data.BackgroundIndex=profile.background;data.Verified=profile.peopleVerified;data.IsStarCreator=profile.peopleStar;data.IsDeveloper=false
 data.CrewName=profile.team=="Pirates"and profile.crewName or "";data.IsInCrew=data.CrewName~=""
 data.TitleText=model:GetAttribute("GameTitleText")or "";data.TitleColor=model:GetAttribute("GameTitleColor")or Color3.new(1,1,1)
 data.Race=model:GetAttribute("Race")or "Human";data.RaceLevel=math.max(0,(model:GetAttribute("RaceVersion")or 1)-1)
 data.StatusId=0;data.SubStatusId=0;data.Online=false;data.LastLocation=0
 for key in pairs(data.Settings)do data.Settings[key]="Nobody"end
 for _,key in ipairs({"AccessoriesVisible","CombatToolsVisible","CrewVisible","LevelVisible","RaceVisible","ShowcaseVisible"})do data.Settings[key]="Everyone"end
 local sword=model:GetAttribute("Sword")or profile.sword
 data.EquippedSword=sword=="Triple Dark Blade"and 1190 or sword:match("^Dark Blade")and 1250 or 0
 data.EquippedGun=model:GetAttribute("Gun")=="Skull Guitar"and 1238 or 0
 data.EquippedAccessory=model:GetAttribute("Accessory")=="Hunter Cape (Red)"and 1215 or 0
 data.EquippedFruit=profile.lightningSkin==464 and 460 or profile.lightningSkin==461 and 1427 or 0
 data.EquippedFightingStyle=0
 local owned={}
 local function own(id)if id and id~=0 and Catalog.byId[tostring(id)]then owned[id]=true end end
 for i,id in ipairs(profile.showcase)do
  data["ShowcaseSlot"..i.."Id"]=id;data["ShowcaseSlot"..i.."Quantity"]=id~=0 and 1 or 0
  local item=Catalog.byId[tostring(id)];data["ShowcaseSlot"..i.."Rarity"]=item and ({Common=1,Uncommon=2,Rare=3,Legendary=4,Mythical=5})[item.rarity]or 0;own(id)
 end
 for _,key in ipairs({"EquippedSword","EquippedGun","EquippedAccessory","EquippedFruit"})do own(data[key])end
 local counts={Swords=0,Guns=0};local totals={Swords=0,Guns=0}
 for _,item in pairs(Catalog.byId)do if totals[item.category]then totals[item.category]+=1;if owned[tonumber(item.id)]then counts[item.category]+=1 end end end
 local specs={{"Bounty",profile.team=="Pirates"and profile.honor or 0},{"Honor",profile.team=="Marines"and profile.honor or 0},{"Swords Unlocked",counts.Swords,totals.Swords},{"Guns Unlocked",counts.Guns,totals.Guns}}
 local ids={};for id,name in pairs(statNames)do ids[name]=id-1 end
 for i,s in ipairs(specs)do
  local n=math.clamp(s[2],0,4294967295)
  data["Stat"..i]={StatId=ids[s[1]]or 0,Progression=s[3]and n or n%65536,MaxProgression=s[3]or math.floor(n/65536)}
 end
 local items={};for id in pairs(owned)do table.insert(items,{ItemId=id})end;table.sort(items,function(a,b)return a.ItemId<b.ItemId end)
 return {UserId=model:GetAttribute("UserId"),IsLocalPlayer=false,IsPreviewMode=true,OwnedBackgrounds={},NewBackgrounds={},FishIndex=nil,ProfileData=data},items
end
-- Locate the native loader's existing React setters. No profile remote is replaced or invoked.
function View.binding(page)
 if type(debug.getupvalues)~="function"then return end
 local seen={}
 local function find(fn,depth)
  if depth>5 or seen[fn]then return end;seen[fn]=true
  local ok,values=pcall(debug.getupvalues,fn);if not ok then return end
  if typeof(values[11])=="Instance"and values[11].Name=="GetPlayerProfileData"and type(values[8])=="table"and values[8].DEFAULT_LOADED_PLAYER
   and type(values[4])=="function"and type(values[6])=="function"and type(values[9])=="function"and type(values[5])=="table"and type(values[5].current)=="number"then
   return {loaded=values[4],opened=values[6],loading=values[9],token=values[5],defaults=values[8].DEFAULT_PROFILE_DATA}
  end
  for _,value in pairs(values)do if type(value)=="function"then local result=find(value,depth+1);if result then return result end end end
 end
 return find(page.open,0)
end
local function escape(value)return value:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")end
function View.new(options)
 local self={};options=options or {}
 local function present(fn,...)if options.present then return options.present(fn,...)end;return fn(...)end
 local function restoreName()
  if self.cache and self.cache[self.userId]==self.userInfo then self.cache[self.userId]=self.previousInfo end
  self.cache=nil;self.previousInfo=nil;self.userInfo=nil
 end
 function self:close(keepNative)
  self.generation=(self.generation or 0)+1
  if self.connection then self.connection:Disconnect();self.connection=nil end
  if self.attributes then self.attributes:Disconnect();self.attributes=nil end
  if self.destroying then self.destroying:Disconnect();self.destroying=nil end
  if self.model and self.page and not keepNative then present(self.page.close)end
  self.model=nil;self.update=nil;restoreName()
 end
 function self:refresh()if self.update then self.update()end end
 function self:Destroy()
  self:close()
 end
 function self:open(model)
  self:close()
  local generation=self.generation
  local rs=game.ReplicatedStorage;local hud=require(rs.Controllers.UI.HUD)
  self.page=hud:GetPageControllerAsync("PlayerProfile")
  local binding=View.binding(self.page)
  if not binding then return false,"Bộ nhận dữ liệu Profile gốc đã thay đổi; chưa mở hồ sơ bản sao."end
  local component=require(rs.React.Components.PlayerProfile.Content.ProfileContentFrame)
  local cacheFunction=debug.getupvalues(component)[1];local cache=type(cacheFunction)=="function"and debug.getupvalues(cacheFunction)[1]
  if type(cache)~="table"then return false,"Chưa nối được tên hồ sơ gốc."end
  self.names=self.names or rs.Remotes.GetPlayerStatDisplayNames:InvokeServer()
  if self.generation~=generation or not model.Parent then return false,"Đã hủy mở hồ sơ bản sao cũ."end
  present(hud.CloseOthers,hud,"PlayerProfile")
  self.model=model;self.userId=model:GetAttribute("UserId");self.cache=cache;self.previousInfo=cache[self.userId]
  local function update()
   if self.model~=model or not model.Parent then return end
   local index=model:GetAttribute("CompanionIndex")
   local profile=options.profile and options.profile(index)or {}
   local loaded,items=View.build(model,profile,binding.defaults,self.names)
   self.userInfo={Username=model:GetAttribute("Username"),DisplayName=escape(model:GetAttribute("PeopleName")or model:GetAttribute("DisplayName")or model.Name),IsVerified=profile.peopleVerified==true,IsFriend=false}
   cache[self.userId]=self.userInfo;self.loaded=loaded;self.items=items
   binding.token.current+=1
   self.expectedToken=binding.token.current
   present(binding.loaded,loaded);present(binding.loading,false);present(binding.opened,true)
  end
  self.update=update;update()
  self.attributes=model.AttributeChanged:Connect(function()
   if self.pending then return end;self.pending=true
   task.defer(function()self.pending=false;if self.model==model then update()end end)
  end)
  self.destroying=model.Destroying:Connect(function()self:close()end)
  local elapsed=0
  self.connection=game.RunService.Heartbeat:Connect(function(dt)
   elapsed+=dt;if elapsed<.25 then return end;elapsed=0
   if not self.page.isOpen()or binding.token.current~=self.expectedToken then self:close(true)end
  end)
  return true
 end
 return self
end
return View
