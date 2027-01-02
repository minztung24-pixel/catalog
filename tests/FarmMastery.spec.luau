return function(Farm)
    local count=0
    local function check(value,message)assert(value,message);count+=1 end
    local a,b,c={},{},{}
    local mob={model=a,name="Mob",health=100,maxHealth=100,distance=3,boss=false}
    local boss={model=b,name="Boss",health=100,maxHealth=100,distance=500,boss=true}
    local other={model=c,name="Other",health=100,maxHealth=100,distance=1,boss=false}
    check(Farm.pick({mob,boss},nil,true,1,{})==boss,"Alive boss has priority")
    check(Farm.pick({mob,boss},nil,false,1,{})==mob,"Priority off chooses nearest")
    check(Farm.pick({mob,other},a,true,1,{})==mob,"Retain current living target")
    check(Farm.pick({mob,boss},a,true,1,{})==boss,"New boss interrupts mob")
    check(Farm.pick({mob,boss},nil,true,1,{[b]=20})==mob,"Temporarily skip no-damage target")
    boss.health=0;check(Farm.pick({mob,boss},b,true,1,{})==mob,"Dead target replaced");boss.health=100
    local tool=Instance.new("Tool");tool.ToolTip="Gun"
    check(Farm.isReal(tool),"Real gun accepted")
    tool:SetAttribute("BloxCatalogOwned",true);check(not Farm.isReal(tool),"Local previews excluded")
    tool:SetAttribute("BloxCatalogOwned",nil);tool.ToolTip="Wear";check(not Farm.isReal(tool),"Noncombat tools excluded");tool:Destroy()
    local meta={id=1238,name="Skull Guitar",kind="Gun",mastery=149,combat={Lvl={TAP=1,Z=150,X=300},Cooldown={TAP=1,Z=7,X=9},Cost={}}}
    check(Farm.allowed(meta,"M1"),"Native M1 unlocked")
    check(not Farm.allowed(meta,"Z"),"Mastery gate enforced")
    check(not Farm.allowed(meta,"F"),"Unsupported skill excluded")
    check(Farm.cooldown(meta,"M1")>=1.5,"Gun M1 respects reload")
    meta.mastery=600
    local adapter={aliveValue=true,present=true,rows={mob},presses={},released=0,finished=0}
    function adapter:describe()return meta end
    function adapter:finish()self.finished+=1;self:release()end
    function adapter:release()self.released+=1 end
    function adapter:begin()end
    function adapter:hasTool()return self.present end
    function adapter:alive()return self.aliveValue end
    function adapter:enemies()return self.rows end
    function adapter:blocked()return self.blockedValue end
    function adapter:hold()end
    function adapter:approach()return true end
    function adapter:patrol()self.patrolled=true end
    function adapter:equip()end
    function adapter:ready()return true end
    function adapter:press(_,key)table.insert(self.presses,key);return true end
    local farm=Farm.new(adapter)
    check(not farm:start(),"Cannot start without verification")
    farm:select({name=meta.name});check(farm:verify(),"Verify real metadata")
    farm.skills={M1=true,Z=false,X=false,C=false,V=false,F=false}
    check(farm:start(),"Start verified tool")
    farm:update(10);check(#adapter.presses==1 and adapter.presses[1]=="M1","Only enabled key is used")
    farm:update(10.7);check(#adapter.presses==1,"Cooldown blocks repeated M1")
    farm:update(12);check(#adapter.presses==2,"M1 resumes after cooldown")
    adapter.rows={boss};farm:update(12.5);check(farm.target.model==b,"Target switches after mob disappears")
    adapter.blockedValue=true;farm:update(14);check(#adapter.presses==2,"Typing/menu pauses attacks")
    adapter.blockedValue=false;adapter.rows={};farm:update(15);check(adapter.patrolled,"Empty stream searches spawn points")
    adapter.aliveValue=false;farm:update(16);check(not farm.enabled and not farm.verified,"Death stops and requires reverify")
    adapter.aliveValue=true;farm:verify();farm.skills={};check(not farm:start(),"No enabled skills cannot start")
    farm.skills={M1=true};farm:start();adapter.present=false;farm:update(20)
    check(not farm.enabled and not farm.verified,"Lost real tool stops farm")
    farm:close();check(farm.closed and adapter.finished>0 and adapter.released>0,"Close releases controls")
    check(Farm.contact({kind="Blox Fruit"},{M1=true}),"Fruit M1 uses contact height")
    check(not Farm.contact({kind="Blox Fruit"},{M1=false}),"Ranged fruit skills retain hover height")
    check(not Farm.contact({kind="Gun"},{M1=true}),"Gun M1 can aim from height")
    check(Farm.contact({kind="Sword"},{}),"Sword stays within melee range")
    adapter.present=true;adapter.aliveValue=true;adapter.rows={mob};adapter.presses={}
    local searches=0;function adapter:searchBoss()searches+=1;return true,"Unseen Boss"end
    local second=Farm.new(adapter);second:select({name=meta.name});second:verify();second.skills={M1=true};second:start()
    second:update(30);check(searches==1 and #adapter.presses==0 and not second.target,"Search unseen boss before retained mob")
    adapter.rows={mob,boss};second:update(31)
    check(second.target and second.target.boss and searches==1,"Loaded boss interrupts spawn search immediately")
    second:stop();second.preferBoss=false;adapter.rows={mob};second:verify();second:start();second:update(32)
    check(second.target and second.target.model==a and searches==1,"Boss priority OFF farms nearest NPC")
    second:close()
    local third=Farm.new(adapter);third.preferBoss=false;third:select({name=meta.name});third:verify();third.skills={M1=true};third:start()
    third:update(40);function adapter:approach()return false end
    third:update(59);check(not third.target and third.ignored[a]>59,"No-damage timer still expires while repositioning or dodging")
    third:close()
    local planner=Farm.new(adapter);planner.meta=meta;planner.skills={M1=true,Z=true,X=true};planner.target=mob
    function adapter:approach()return true end
    check(planner:nextKey(70)=="Z","Open with an available skill instead of unconditional M1")
    planner.last.Z=80;check(planner:nextKey(70)=="X","Another enabled skill fills cooldown")
    planner.last.X=80;check(planner:nextKey(70)=="M1","M1 fills gaps between skills")
    planner.last={};planner.target={health=5,maxHealth=100};check(planner:nextKey(70)=="M1","Low-health finisher saves skill energy")
    planner.skills.M1=false;check(planner:nextKey(70)=="Z","Finisher never enables a disabled M1")
    adapter.rows={mob};adapter.presses={};planner:select({name=meta.name});planner:verify();planner.skills={M1=true};planner.preferBoss=false;planner:start();planner:update(70)
    local cooldown=planner.last.M1;planner:stop();planner:start()
    check(planner.last.M1==cooldown,"OFF/ON preserves the weapon cooldown")
    local casts=0;function adapter:casting()return true end
    function adapter:castMotion(paused)if paused then casts+=1 end end
    local before=#adapter.presses;planner:update(73)
    check(#adapter.presses==before and casts==1,"Busy cast suspends movement and further inputs")
    adapter.blockedValue=true;local released=adapter.released;planner:update(74)
    check(adapter.released>released,"Typing still releases input during cast")
    adapter.blockedValue=false;adapter.casting=nil;adapter.castMotion=nil;planner:close()
    return {passed=count}
end
