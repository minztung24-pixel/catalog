return function(Lightning)
    local character=Instance.new('Model',workspace.CurrentCamera)
    local tool=Instance.new('Tool',character);tool.RequiresHandle=false
    local metadata={Cooldown={Z=0,F=0,X=8,C=12,V=28.5,TAP=.1}}
    assert(Lightning.cooldown(metadata,'Z',tool,character)==6,'Zero native Z data needs a local release cooldown')
    assert(Lightning.cooldown(metadata,'F',tool,character)==3,'Zero native F data must not permit continuous blinks')
    assert(Lightning.cooldown(metadata,'X',tool,character)==12)
    character:SetAttribute('FruitCooldown',.2);tool:SetAttribute('CooldownX',.5)
    assert(math.abs(Lightning.cooldown(metadata,'X',tool,character)-4.8)<.00001)
    character:SetAttribute('FruitCooldown',nil);tool:SetAttribute('CooldownX',nil)
    local now,calls,nativeCalls=100,0,0
    local actor={cooldowns={},durations={}}
    function actor:cast(key)
        if now<(self.cooldowns[key]or 0)then return false end
        calls+=1;self.durations[key]=Lightning.cooldown(metadata,key,tool,character);self.cooldowns[key]=now+self.durations[key];return true
    end
    local binding={Skills={{Key='Z',KeyLabel='Z',OnActivated=function()nativeCalls+=1 end},{Key='F'}}}
    local current=true
    local rows=Lightning.skillRows(actor,binding,function()return current end,function()return now end)
    assert(rows[1].OnActivated()and not rows[1].OnActivated()and calls==1 and nativeCalls==0,'UI clicks must use the local cooldown gate')
    assert(rows[1].ReadCooldown()==1)
    now=103
    assert(rows[1].ReadCooldown()==.5)
    rows=Lightning.skillRows(actor,binding,function()return current end,function()return now end)
    assert(rows[1].KeyLabel:find('3.0s',1,true)and binding.Skills[1].KeyLabel=='Z','Show remaining seconds without mutating native rows')
    now=107;assert(rows[1].ReadCooldown()==0 and rows[1].OnActivated())
    current=false;assert(rows[2].OnActivated()==nil and calls==2)
    actor.cooldowns.Z=math.huge;actor.durations.Z=6
    local remaining,alpha,charging=Lightning.remaining(actor,'Z',now)
    assert(remaining==6 and alpha==1 and charging,'Held skills remain locked until release')
    local player={Character=character}
    local live=Lightning.new(player,function()return character end)
    live.tool=tool;live.metadata=metadata
    function live:workVisual()return nil end
    function live:deferVisual()end
    assert(live:cast('Z',false)and not live:cast('Z',false),'The real Lightning actor must reject a repeated key')
    assert(live.durations.Z==6 and live.cooldowns.Z>os.clock())
    live.busyUntil=0;live.cooldowns.Z=os.clock()-1
    assert(live:cast('Z',false),'The real actor unlocks after the cooldown ends')
    local cleared=0
    live.driver.skillOverride={};live.driver.uiController={SetOverride=function(_,bound,override)assert(bound==tool and override==nil);cleared+=1 end}
    live:close();assert(cleared==1,'Restore the original skill UI when closing the preview');character:Destroy()
    return 'Lightning cooldown gate, countdown labels, native row isolation and release locking passed'
end
