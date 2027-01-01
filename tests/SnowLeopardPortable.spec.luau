return function(Archive,Gacha,Equipment,Catalog,readBundle,objects)
    local item=Catalog.byId['1743'];local files,fetches={},0
    local stale='blox-catalog-captured-fruit-1743-abcdef.rbxm'
    files[stale]='stale';files[stale:gsub('%.rbxm$','.json')]='{"visualRevision":113}'
    files['blox-catalog-captured-fruits-v1.json']=game.HttpService:JSONEncode({schemaVersion=1,entries={['1743']={file=stale,metadata=stale:gsub('%.rbxm$','.json')}}})
    local ops={exists=function(p)return files[p]~=nil end,read=function(p)return assert(files[p])end,write=function(p,b)files[p]=b end,uri=function(p)return p end,
        fetch=function(p,revision)assert(revision==116);fetches+=1;return readBundle(p)end,objects=function()return objects('1743.rbxm')end}
    local archive=Archive.new(ops);local source=assert(archive:load(item));local count=0
    for _,part in ipairs(source:GetDescendants())do if part:IsA('MeshPart')then
        assert(math.abs(part.Size.X/part.MeshSize.X-.7)<.0001,'Snow meshes must use the same bind scale as Tiger')
        count+=1
    end end
    assert(count==6 and Gacha.shouldPreview(item))
    local hat=assert(source:FindFirstChild('Hat1',true))
    assert(math.abs(hat.Position.Y-.99491004)<.0001,'Keep the star stem close to the head')
    local model=assert(Gacha.previewModel(source,item,'SnowLeopardTest'));source:Destroy();archive:close()
    model.Parent=workspace;model:PivotTo(workspace.CurrentCamera.CFrame*CFrame.new(0,0,-8))
    local motion=Equipment.fruitMotion(model,function()end);motion:setActive(true)
    local deadline=os.clock()+12
    repeat task.wait(.1)until model:GetAttribute('BloxCatalogAnimationStatus')=='Ready'or os.clock()>deadline
    local ok,result=pcall(function()
        assert(model:GetAttribute('BloxCatalogAnimationStatus')=='Ready','Native idle must load')
        local root=model:FindFirstChild('RootPart',true);local head=root:FindFirstChild('Body4',true)
        local before=head.TransformedWorldCFrame;task.wait(.37)
        assert(head.TransformedWorldCFrame~=before,'The native head/eye binding must move')
        local eye=assert(model:FindFirstChild('eye.005',true));assert(eye.Parent==model.Fruit,'Keep native eye rig, without an external cosmetic follower')
        local idle=model:FindFirstChild('Idle',true);assert(idle.AnimationId=='rbxassetid://70394923210713','Preserve the original Snow idle')
        return {meshes=count,meshBindScale=.7,nativeEyeAnimation=true,starLowering=.08,staleCacheReplaced=true}
    end)
    motion:close();model:Destroy();assert(ok,result)
    archive=Archive.new(ops);source=assert(archive:load(item));source:Destroy();archive:close();assert(fetches==2,'Valid corrected cache must survive restart without downloading again')
    return result
end
