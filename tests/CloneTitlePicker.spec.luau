return function(Picker,Titles)
 local frame=Instance.new("Frame");local values={clone="",friend1="",friend2=""}
 local existing={};for _,gui in ipairs(game.Players.LocalPlayer.PlayerGui:GetChildren())do existing[gui]=true end
 local picker=Picker.mount(frame,{GetCloneGameTitle=function(key)return values[key]end,SetCloneGameTitle=function(key,id)
  if not Titles.valid(id)then return false end;values[key]=id;return true
 end})
 local screen;for _,gui in ipairs(game.Players.LocalPlayer.PlayerGui:GetChildren())do if gui.Name=='CatalogCloneTitlePicker'and not existing[gui]then screen=gui end end
 local window=assert(screen).Window
 local function click(button)for _,c in ipairs(getconnections(button.Activated))do if c.Function then c.Function()end end end
 assert(frame.GameTitles.Text=="Titles trong game · 216")
 click(frame.GameTitles);assert(screen.Enabled)
 click(window.Targetfriend1);window.Search.Text="Equal to the Heavens"
 task.wait();local choice
 for _,b in ipairs(window.Titles:GetChildren())do if b:GetAttribute("TitleId")=="Equal to the Heavens"then choice=b end end
 assert(choice);click(choice);assert(values.friend1=="Equal to the Heavens"and values.friend2=="")
 click(window.Targetfriend2);assert(window.Current.Text=="Đang chọn: Tắt")
 click(window.Targetfriend1);assert(window.Current.Text:find("Equal to the Heavens",1,true))
 click(window.ClearTitle);assert(values.friend1=="")
 click(window.Close);assert(not screen.Enabled)
 picker:Destroy();assert(not frame:FindFirstChild("GameTitles")and screen.Parent==nil);frame:Destroy()
 return true
end
