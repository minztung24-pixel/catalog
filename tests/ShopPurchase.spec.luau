return function(Shop,Inventory,Prompt)
    local definition={Index={IdType="Moveset",ItemId=123}}
    local owned=false;local config={match=function()return {unwrap=function()return definition end}end}
    local replication={IsOwned={readClient=function(id)assert(id==123);return owned end}}
    assert(not Shop.ownsPermanent(123,config,replication));owned=true;assert(Shop.ownsPermanent(123,config,replication))
    definition={Index={IdType="Redeemable"}};config.Query={select=function()return {{Index={IdType="Moveset",ItemId=123},Variant={IsFoundation=true},Moveset={}}}end}
    assert(Shop.ownsPermanent(999,config,replication),"An owned Permanent uses Equip instead of local Buy")
    local a={id="399",name="Permanent Dragon",category="Permanent"}
    local b={id="1517",name="Permanent Magnet",category="Permanent"}
    local state=Inventory.new();Inventory.setBalance(state,"5000")
    assert(Inventory.add(state,a));local undo={keep=true};state.lastClear=undo
    state.native={sync=function(_,item)if item==b then return false,"Second grant failed"end;return true end}
    assert(not Shop.commitPurchase(state,{a,b},999))
    assert(state.items[a.id].count==1 and not state.items[b.id]and state.balance.robux==5000 and state.lastClear==undo)
    state.native=nil
    local saved=Prompt.open
    Prompt.open=function(_,data,done,onBuy,onCancel)
        local view={data=data,done=done,age=0,buy=onBuy,cancel=onCancel}
        function view:step(dt)self.age+=dt end
        function view:ready()return self.age>=2.8 end
        function view:close()self.closed=true end
        return view
    end
    local pg=Instance.new("Folder");local enabled=true
    local bind=Shop.purchases(pg,state,function()end,function()return enabled end,function(id)
        assert(id==1757);return {item={name="2026 Ultimate Bundle"},price=999,awards={a,b}}
    end)
    local ok,why=pcall(function()
        assert(bind:checkout(1757));bind.view.buy();assert(state.balance.robux==5000)
        bind.view.cancel();assert(not bind.quote and state.items[a.id].count==1)
        assert(bind:checkout(1757));bind.view.data.onPlus()
        assert(bind.view.data.cost==900 and state.balance.plusDiscount)
        local view=bind.view;view:step(2.8);view.buy();view.buy()
        assert(state.balance.robux==4100 and state.items[a.id].count==2 and state.items[b.id].count==1)
        assert(bind.view.done);bind.view.cancel()
        assert(bind:checkout(1757));view=bind.view;view:step(2.8);state.balance.robux=4000;view.buy()
        assert(not bind.quote and state.balance.robux==4000 and state.items[a.id].count==2)
        assert(bind:checkout(1757));view=bind.view;view:step(2.8);enabled=false;view.buy()
        assert(state.balance.robux==4000 and state.items[b.id].count==1)
    end)
    bind:close();pg:Destroy();Prompt.open=saved;assert(ok,why);return true
end
