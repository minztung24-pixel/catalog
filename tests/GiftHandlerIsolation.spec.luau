return function(Shop,Inventory)
    local prior=getfenv(Shop.purchases)
    local originalGuard=Shop.catalogInputBlocked
    local wrappers={}
    local blocked,active=true,false
    local buys,gifts,actions=0,0,0
    local root=Instance.new("Folder")
    local binding
    setfenv(Shop.purchases,setmetatable({hookfunction=function(target,wrapper)
        wrappers[target]=wrapper
        return function(props)return props end
    end},{__index=prior}))
    Shop.catalogInputBlocked=function()return blocked end
    local ok,why=xpcall(function()
        binding=Shop.purchases(root,Inventory.new(),function()end,function()return active end)
        binding:refresh();assert(not binding.error,binding.error)
        local storage=game:GetService("ReplicatedStorage")
        local confirmation=require(storage.React.Components.Shop.ConfirmationDialog)
        local component=require(storage.React.Components.Shop)
        local props=wrappers[confirmation]({ItemId=1786,
            OnBuy=function()buys+=1 end,OnGift=function()gifts+=1 end})
        local shop=wrappers[component]({OnInteraction=function()actions+=1 end})
        props.OnBuy();props.OnGift();shop.OnInteraction({Type="GiftProduct",ItemId=1786})
        assert(buys==0 and gifts==0 and actions==0,"One Catalog verification click cannot also trigger Shop")
        blocked=false
        props.OnBuy();props.OnGift();shop.OnInteraction({Type="GiftProduct",ItemId=1786})
        assert(buys==1 and gifts==1 and actions==1,"Unrelated Shop input retains its original callbacks")
        active=true;blocked=true
        props=wrappers[confirmation]({ItemId=399,OnBuy=function()buys+=1 end,OnGift=function()gifts+=1 end})
        props.OnBuy();props.OnGift()
        assert(buys==1 and gifts==1,"Applied local balance must not enable duplicate handlers")
    end,debug.traceback)
    if binding then binding:close()end
    Shop.catalogInputBlocked=originalGuard;setfenv(Shop.purchases,prior)
    root:Destroy();assert(ok,why)
    return true
end
