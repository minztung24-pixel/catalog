return function(Indicators)
    for _,count in ipairs({0,1,99,100,1000})do assert(Indicators.caption(count)==(count>=100 and "99+"or tostring(count)))end
    assert(Indicators.total(2,1,100,1)==102)
    local player=Instance.new("Folder");player:SetAttribute("GiftCount",2)
    local pending=1;local received={pending=function()return table.create(pending,true)end}
    local indicator=Indicators.new(player,{},received)
    local ok,why=xpcall(function()
        assert(player:GetAttribute("GiftCount")==3)
        task.wait();indicator:refresh();assert(player:GetAttribute("GiftCount")==3,"Projection must not accumulate its own writes")
        player:SetAttribute("GiftCount",4);task.wait();indicator:refresh();assert(player:GetAttribute("GiftCount")==5)
        pending=100;indicator:refresh();task.wait();indicator:refresh();assert(player:GetAttribute("GiftCount")==104)
        pending=0;indicator:refresh();assert(player:GetAttribute("GiftCount")==4)
    end,debug.traceback)
    indicator:close();assert(player:GetAttribute("GiftCount")==4);player:Destroy();assert(ok,why);return true
end
