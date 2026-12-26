return function(Gacha,Inventory,Prompt)
    local original=Prompt.open
    local current
    Prompt.open=function(_,data,completed,onBuy,onCancel)
        local view={data=data,completed=completed,age=0}
        function view:ready()return self.age>=2.8 end
        function view:step(dt)self.age+=dt end
        function view:close()self.closed=true end
        view.buy=onBuy;view.cancel=onCancel;current=view
        return view
    end
    local root=Instance.new("Folder")
    local state=Inventory.new();Inventory.setBalance(state,"5000")
    local enabled=true
    local binding=Gacha.new(root,state,function()end,function()return enabled end)
    local ok,why=pcall(function()
        assert(not binding:checkout(2,199)and state.balance.robux==5000)
        assert(binding:checkout(3,575))
        assert(current.data.iconRectOffset and current.data.iconRectSize,"Fallback spritesheet icon must keep its crop")
        assert(not binding:checkout(1,199),"Only one quote may be open")
        local quote=current
        quote.buy();assert(state.balance.robux==5000,"Early Buy must not charge")
        quote:step(2.8);quote.cancel()
        assert(state.balance.robux==5000 and not binding.pending,"Cancel cannot queue a roll")
        assert(binding:checkout(3,575))
        quote=current;quote:step(2.8);quote.buy()
        assert(state.balance.robux==4425 and current.completed)
        quote.buy();assert(state.balance.robux==4425,"Repeated callback must not charge twice")
        current.cancel();assert(binding.pending==3,"A completed purchase queues the selected count")
        binding.pending=nil
        assert(binding:checkout(10,1699))
        quote=current;quote:step(2.8);state.balance.robux=4000
        quote.buy();assert(state.balance.robux==4000 and not binding.prompt,"Stale balance cancels quote")
        assert(binding:checkout(1,199))
        quote=current;quote:step(2.8);enabled=false
        quote.buy();assert(state.balance.robux==4000,"Disabled simulation must not charge")
        enabled=true;assert(binding:checkout(1,199))
        assert(current.data.plusOffer and type(current.data.onPlus)=="function")
        current.data.onPlus()
        assert(state.balance.plusDiscount and current.data.cost==180 and current.data.discountLabel)
        assert(not current.data.plusOffer and state.balance.robux==4000,"Plus re-quotes without charging")
        quote=current;quote:step(2.8);binding:close();quote.buy()
        assert(state.balance.robux==4000 and not binding.pending,"Closed callbacks cannot charge or roll")
    end)
    binding:close();root:Destroy();Prompt.open=original
    assert(ok,why)
    return true
end
