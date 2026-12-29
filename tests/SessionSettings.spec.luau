return function(Session)
 local state={items={},balance={robux=500,applied=true,plusDiscount=true},allShop={enabled=false,added={}}}
 local catalog={['1']={id='1'},['2']={id='2'}};local flags={Visual=true,Balance=true}
 local data={version=1,balance=state.balance,flags={Visual=false},allShop={enabled=true,added={['1']=true,missing=true}},held='2',items={
  ['1']={count=3,hotbar=true},['2']={count=1,equipped=true,variant='V3'},['missing']={count=2},['bad']={count=0/0}}}
 local pending=Session.restore(data,state,catalog,flags)
 assert(state.items['1'].count==3 and #pending==2 and pending[2].held and pending[2].variant=='V3')
 assert(state.balance.robux==500 and state.balance.plusDiscount and not flags.Visual and flags.Balance)
 assert(state.allShop.enabled and state.allShop.added['1']and not state.allShop.added.missing)
 local copy=Session.snapshot(state,flags);assert(copy.items['1'].count==3 and not copy.items['1'].hotbar)
 local character=Instance.new('Model');Instance.new('Humanoid',character)
 local native=Instance.new('Tool',character);native:SetAttribute('DragonType','East')
 state.items['1'].nativeTool=native;state.items['1'].equipped=true;state.items['1'].skinId='2'
 local held=Session.snapshot(state,flags)
 assert(held.held=='1'and held.items['1'].hotbar and held.items['1'].skin=='2'and held.items['1'].variant=='East')
 local restored=Session.restore(held,{items={},balance={}},catalog,flags)
 assert(restored[#restored].held and restored[#restored].variant=='East')
 native:SetAttribute('DragonType','North')
 native:SetAttribute('BloxCatalogSkinItemId','2')
 local north=Session.restore(Session.snapshot(state,flags),{items={},balance={}},catalog,flags)
 assert(north[#north].held and north[#north].variant=='North'and north[#north].skin==catalog['2'],'Reload retains the North form and its equipped skin together')
 native:SetAttribute('BloxCatalogDarkBladeStage',2)
 local v2=Session.snapshot(state,flags);assert(v2.items['1'].variant=='V2')
 local v2Pending=Session.restore(v2,{items={},balance={}},catalog,flags)
 assert(v2Pending[#v2Pending].variant=='V2','Reload must retain Dark Blade V2 instead of V1')
 character:Destroy();state.items['1'].nativeTool=nil
 local untouched={items={},balance={robux=10}}
 Session.restore({version=1,balance={robux=math.huge},items={['1']={count=-1}}},untouched,catalog,flags)
 assert(not next(untouched.items)and untouched.balance.robux==10)
 local http=game.HttpService;local files={};local env={}
 local api={http=http,gameId=1,userId=2,env=env,readfile=function(path)return files[path]end,writefile=function(path,value)files[path]=value end}
 local settings=Session.new(api);assert(not settings:load());assert(settings:save(copy))
 assert(Session.new(api):load().items['1'].count==3)
 copy.balance.robux=200;assert(settings:save(copy));files['BloxCatalog_Session_1_2.json']='broken'
 assert(Session.new(api):load().balance.robux==500,'Recover the previous valid setup when the main file is damaged')
 local fruitCatalog={a={id='a',category='Fruits'},b={id='b',isPhysicalFruit=true}}
 local target={items={},balance={}}
 Session.restore({version=1,rollOdds={{id='a',weight=25},{id='b',weight=75}}},target,fruitCatalog,{})
 assert(target.rollOdds[2].weight==75)
 local saved=Session.snapshot(target,{})
 local roundTrip={items={},balance={}}
 Session.restore(saved,roundTrip,fruitCatalog,{})
 assert(roundTrip.rollOdds[1].weight==25)
 Session.restore({version=1,rollOdds={{id='a',weight=100},{id='a',weight=0}}},roundTrip,fruitCatalog,{})
 assert(roundTrip.rollOdds[1].weight==25,'Invalid duplicate odds must not replace saved settings')
 target.rollProgress={rolls=75}
 local milestoneSave=Session.snapshot(target,{})
 target.rollProgress.rolls=100
 assert(milestoneSave.rollProgress.rolls==75,'Snapshot must not share mutable progress')
 Session.restore(milestoneSave,roundTrip,fruitCatalog,{})
 assert(roundTrip.rollProgress.rolls==75,'Reload keeps bonus progress and prevents repeat rewards')
 return true
end
