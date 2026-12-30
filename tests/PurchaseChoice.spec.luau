return function(Gacha,Inventory)
    local root=Instance.new("Folder")
    local state=Inventory.new();Inventory.setBalance(state,"5000")
    local choose,enabled,closed,buys,gifts=true,true,0,0,0
    local binding=Gacha.new(root,state,function()end,function()return enabled end,nil,function(_,quantity,pick,owner)
        assert(quantity==1 or quantity==3 or quantity==10)
        choose=pick
        owner.root={unmount=function()closed+=1 end}
        owner.gui=Instance.new("Folder",root)
    end)
    binding.checkout=function(_,quantity,price)assert(quantity==3 and price==575);buys+=1;return true end
    binding.onGift=function(item)assert(item.id=="1787");gifts+=1;return true end
    local ok,why=pcall(function()
        assert(not binding:choosePurchase(2,199)and not binding.choice)
        assert(binding:choosePurchase(1,199))
        assert(not binding:choosePurchase(3,575),"One choice at a time")
        local old=choose;choose("Cancel",1785)
        assert(not binding.choice and buys==0 and gifts==0 and state.balance.robux==5000)
        assert(binding:choosePurchase(3,575));old("Buy",1785)
        assert(binding.choice and buys==0,"An old callback cannot close a newer choice")
        choose("Buy",1786);choose("Buy",1786);assert(buys==1 and not binding.choice)
        assert(binding:choosePurchase(10,1699));choose("Gift",1787);assert(gifts==1 and buys==1)
        assert(binding:choosePurchase(1,199));enabled=false;choose("Buy",1785)
        assert(buys==1 and not binding.choice and state.balance.robux==5000)
        enabled=true;assert(binding:choosePurchase(3,575));local cancelled=choose
        assert(binding:cancelPurchase());cancelled("Gift",1786)
        assert(buys==1 and gifts==1 and not binding.choice,"Give must invalidate an old outgoing choice callback")
        binding.quote={paid=true};assert(not binding:cancelPurchase(),"Do not discard a paid spin")
        binding.quote=nil
        assert(binding:choosePurchase(3,575));binding:close();choose("Buy",1786)
        assert(buys==1 and gifts==1 and closed==6 and not binding.choice)
    end)
    binding:close();root:Destroy();assert(ok,why);return true
end
