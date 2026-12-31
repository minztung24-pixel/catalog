return function(View,Profiles)
 local constants=require(game.ReplicatedStorage.React.Components.PlayerProfile.CONSTANTS)
 local names=game.ReplicatedStorage.Remotes.GetPlayerStatDisplayNames:InvokeServer()
 local model=Instance.new('Model');model:SetAttribute('UserId',1994122448);model:SetAttribute('CompanionIndex',1)
 model:SetAttribute('Race','Draco');model:SetAttribute('RaceVersion',3);model:SetAttribute('Sword','Triple Dark Blade');model:SetAttribute('Gun','Skull Guitar');model:SetAttribute('Accessory','Hunter Cape (Red)')
 model:SetAttribute('GameTitleText','Equal to the Heavens');model:SetAttribute('GameTitleColor',Color3.new(1,1,0))
 local profile=Profiles.clean({level=3000,profileVersion=3,bounty=50000000,marineHonor=9876543,fightingStyle=1240,team='Pirates',crewName='VFX',race='Draco',wingColor='Green',lightningSkin=464,background=2,lastSeenLocation=3})
 local loaded,items=View.build(model,profile,constants.DEFAULT_PROFILE_DATA,names);local p=loaded.ProfileData
 assert(loaded.UserId==1994122448 and not loaded.IsLocalPlayer and loaded.IsPreviewMode,'The native profile must be a read-only local view')
 assert(p.Level==3000 and p.Race=='Draco'and p.RaceLevel==3 and p.CrewName=='VFX'and p.BackgroundIndex==2)
 assert(p.LastLocation==3 and p.Settings.LocationVisible=='Everyone'and p.Settings.JoinServer=='Nobody')
 assert(p.TitleText=='Equal to the Heavens'and p.TitleColor==Color3.new(1,1,0))
 assert(p.EquippedSword==1190 and p.EquippedFruit==460 and p.EquippedGun==1238 and p.EquippedAccessory==1215)
 assert(p.ShowcaseSlot1Id==1190 and p.ShowcaseSlot2Id==460 and p.ShowcaseSlot3Id==1771 and p.ShowcaseSlot4Id==1238 and p.ShowcaseSlot5Id==1239 and p.ShowcaseSlot6Id==1277)
 local owned={};for _,item in ipairs(items)do owned[item.ItemId]=true end
 assert(owned[p.EquippedSword]and owned[1771]and owned[p.EquippedFruit])
 assert(p.Stat1.Progression+p.Stat1.MaxProgression*65536==50000000 and p.Stat2.Progression+p.Stat2.MaxProgression*65536==9876543,'Native Bounty/Honor encoding must match the selected faction')
 assert(names[p.Stat1.StatId+1]=='Bounty'and names[p.Stat2.StatId+1]=='Honor'and names[p.Stat3.StatId+1]=='Swords Unlocked'and names[p.Stat4.StatId+1]=='Guns Unlocked','Native statistic IDs start at zero')
 profile.team='Marines';profile.lightningSkin=0
 local marine=View.build(model,profile,constants.DEFAULT_PROFILE_DATA,names).ProfileData
 assert(not marine.IsInCrew and marine.CrewName==''and marine.EquippedFruit==0)
 assert(marine.Stat2.Progression+marine.Stat2.MaxProgression*65536==9876543 and marine.Stat1.Progression+marine.Stat1.MaxProgression*65536==50000000)
 assert(p.EquippedFightingStyle==1240 and owned[1240])
 assert(p.Stat3.Progression==42 and p.Stat3.MaxProgression==42 and p.Stat4.Progression==14 and p.Stat4.MaxProgression==14)
 assert(#items>=56,'The complete collection must include all weapons, not only visible showcase entries')
 profile.fightingStyle=1108;local alternate=View.build(model,profile,constants.DEFAULT_PROFILE_DATA,names).ProfileData
 assert(alternate.EquippedFightingStyle==1108)
 assert(constants.DEFAULT_PROFILE_DATA.Level==0 and constants.DEFAULT_PROFILE_DATA.Settings.LevelVisible=='Nobody','Do not mutate native defaults')
 local page=require(game.ReplicatedStorage.Controllers.UI.HUD):GetPageControllerAsync('PlayerProfile')
 assert(View.binding(page),'Native profile setter binding missing')
 model:Destroy();return true
end
