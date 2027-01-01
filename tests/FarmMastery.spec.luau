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
    return {passed=count}
end
