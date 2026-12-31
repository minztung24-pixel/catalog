return function(Locations,Profiles,Settings)
 local native=require(game.ReplicatedStorage.Modules.IslandLocationLookup)
 local castle=native.ValueToId['Castle on the Sea'];local cafe=native.ValueToId['Café']
 assert(Locations.valid(castle)and Locations.name(castle)=='Castle on the Sea')
 assert(not Locations.valid(-1)and not Locations.valid(63)and not Locations.valid(0/0))
 assert(Locations.clean('3')==castle and Locations.clean(100000)==0 and Locations.clean(math.huge)==0)
 local rows=Locations.entries();local count=0;for _ in pairs(native.IdToValue)do count+=1 end
 assert(#rows==count and rows[1].id==0,'Use all current native location IDs, including Unknown')
 assert(#Locations.search('Castle on','sea3')==1 and #Locations.search('Castle on','sea1')==0)
 assert(#Locations.search('Trial of','trials')==7 and #Locations.search('does not exist','all')==0)
 local first=Profiles.clean({lastSeenLocation=castle});local second=Profiles.clean({lastSeenLocation=cafe})
 local restored=Settings.new({http=game.HttpService,raw=game.HttpService:JSONEncode({version=1,companionProfiles={first,second}})})
 assert(restored.companionProfiles[1].lastSeenLocation==castle and restored.companionProfiles[2].lastSeenLocation==cafe)
 assert(Profiles.clean({}).lastSeenLocation==0 and Profiles.clean({lastSeenLocation=63}).lastSeenLocation==0)
 local root=Instance.new('Frame');local selected=cafe;local applied=0
 local gui=game.Players.LocalPlayer.PlayerGui;local before={};for _,n in ipairs(gui:GetChildren())do before[n]=true end
 local picker=Locations.mount(root,{index=2,get=function()return selected end,set=function(id)selected=id;applied+=1;return true end})
 local screen;for _,n in ipairs(gui:GetChildren())do if not before[n]and n.Name=='CatalogProfileLocationPicker2'then screen=n end end
 assert(screen and not screen.Enabled);picker:open();assert(screen.Enabled)
 local w=screen.Window
 local function click(node)for _,c in ipairs(getconnections(node.Activated))do if c.Function then c.Function()end end end
 click(w.Filtersea3);w.Search.Text='Castle on';task.wait()
 assert(w.Locations.Location3 and w.Locations.Location3.Name=='Location'..castle)
 click(w.Locations.Location3);assert(selected==castle and applied==1 and w.Current.Text:find('Castle on the Sea',1,true))
 click(w.Close);assert(not screen.Enabled);picker:open();assert(w.Current.Text:find('Castle on the Sea',1,true))
 click(w.Reset);assert(selected==0 and w.Current.Text:find('Unknown',1,true))
 root:Destroy();assert(screen.Parent==nil,'Destroying the parent must clean up its separate picker screen')
 return true
end
