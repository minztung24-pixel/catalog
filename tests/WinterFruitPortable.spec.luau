return function(FruitArchive,FruitModels,FruitVisuals,Equipment,Gacha,Catalog,readBundle,getBundleObjects)
    local results={}
    for _,id in ipairs({'1746','495','1749','1752','1764','1743','1769','1771','1777'})do
        local item=assert(Catalog.byId[id]);local files,fetches={},0
        local ops={exists=function(path)return files[path]~=nil end,read=function(path)return assert(files[path])end,
            write=function(path,bytes)files[path]=bytes end,uri=function(path)return path end,
            fetch=function(path)fetches+=1;return readBundle(path)end,
            objects=function()return getBundleObjects(id..'.rbxm')end}
        if id=='1771'then
            local stale='blox-catalog-captured-fruit-1771-abcdef.rbxm'
            files['blox-catalog-captured-fruits-v1.json']=game.HttpService:JSONEncode({schemaVersion=1,entries={['1771']={file=stale,metadata=stale:gsub('%.rbxm$','.json')}}})
            files[stale]='old cached model';files[stale:gsub('%.rbxm$','.json')]='{"schemaVersion":1}'
        end
        local cache=FruitModels.new(function()return false end);cache.archive=FruitArchive.new(ops)
        assert(cache:available(item),'Winter model missing from portable manifest: '..id)
        local source=assert(cache:load(item))
        local meta=game.HttpService:JSONDecode(readBundle(id..'.json'))
        assert(#FruitVisuals.differences(meta.expected,FruitVisuals.snapshot(source))==0,'Archive changed supplied geometry/rig')
        local model=assert(Gacha.previewModel(source,item,'WinterPreview'))
        assert(model:GetAttribute('__Size').Magnitude<40,'Paused proxy parts must not inflate the reward camera bounds')
        local binding=Equipment.fruitEffects(model);binding:setActive(true)
        local enabled=0
        for _,node in ipairs(model:GetDescendants())do
            local authored=node:GetAttribute('BloxCatalogEffectEnabled')
            if authored~=nil then assert(node.Enabled==authored,'Template effect not restored: '..node:GetFullName());enabled+=1 end
            assert(not(node:IsA('LuaSourceContainer')or node:IsA('RemoteEvent')or node:IsA('Sound')))
        end
        assert(enabled==#(meta.effectStates or {}),'Effect states lost while building reward preview')
        binding:close();model:Destroy();cache:close()
        cache=FruitModels.new(function()return false end);cache.archive=FruitArchive.new(ops)
        assert(cache:load(item),'Restart failed to load portable cache')
        assert(fetches==2,'Valid restart cache must not download again')
        cache:close()
        table.insert(results,{id=id,coldLoad=true,restartCache=true,effectStates=enabled,staleCacheReplaced=id=='1771'or nil})
    end
    return results
end
