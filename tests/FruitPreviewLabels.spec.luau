return function(FruitModels,Catalog)
    local player=game.Players.LocalPlayer
    local gui=player.PlayerGui
    assert(not gui:FindFirstChild("__ReplicatedSpinnerInstances"),"Use an isolated fixture")
    local holder=Instance.new("Folder");holder.Name="__ReplicatedSpinnerInstances";holder.Parent=gui
    local cache=FruitModels.new(function()return false end)
    local items={}
    for _,id in ipairs({"1746","495","1749","1752","1764","1743","1769","1771"})do items[id]=assert(Catalog.byId[id])end
    local ok,why=xpcall(function()
        cache:watch(player,items)
        local sources={}
        for id,item in pairs(items)do
            local model=Instance.new("Model");model.Name="Still streaming"
            local part=Instance.new("Part",model);part.Name="Handle";part.Anchored=true
            model.Parent=holder
            assert(not cache:capture(item,model),"An arbitrary name cannot identify a skin")
            model.Name=assert(FruitModels.previewName(item))
            sources[id]=model
        end
        local deadline=os.clock()+3
        repeat task.wait()until (function()for id in pairs(items)do if not cache.models[id]then return false end end;return true end)()or os.clock()>deadline
        for id,item in pairs(items)do
            local captured=assert(cache.models[id],"Missing native DebugLabel capture: "..id)
            assert(tostring(captured:GetAttribute("ItemId"))==id)
            assert(not sources[id]:GetAttribute("ItemId"),"Never add attributes to native sources")
        end
        local wrong=sources["1746"]
        wrong:SetAttribute("ItemId",1390)
        assert(not cache:capture(items["1746"],wrong),"An explicit base ItemId overrides a matching label")
        wrong:SetAttribute("ItemId",nil);wrong:SetAttribute("BloxCatalogOwned",true)
        assert(not cache:capture(items["1746"],wrong),"Never archive local imitation models")
        holder:Destroy()
        for id,item in pairs(items)do assert(cache:load(item),"Keep model after the native reveal closes: "..id)end
    end,debug.traceback)
    cache:close();holder:Destroy()
    assert(ok,why)
    return true
end
