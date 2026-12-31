return function(Clones,Profiles,Settings)
 local saved=Settings.new({http=game.HttpService,raw=game.HttpService:JSONEncode({version=1,companionProfiles={{lightningSkin=464,sword="Triple Dark Blade"},{lightningSkin=0}}})})
 local a=Clones.gearBuild(saved.companionProfiles[1],1)
 assert(a.lightningSkin==464 and a.sword=="Triple Dark Blade")
 assert(Clones.gearBuild(saved.companionProfiles[2],2)==nil)
 local restored=Settings.new({http=game.HttpService,raw=game.HttpService:JSONEncode({version=1,companionProfiles=saved.companionProfiles})})
 assert(Clones.gearBuild(restored.companionProfiles[1],1).lightningSkin==464,"Reapplying must use the saved companion skin")
 saved.companionProfiles[1]=Profiles.clean({lightningSkin=461})
 assert(Clones.gearBuild(saved.companionProfiles[1],1).lightningSkin==461)
 return true
end
