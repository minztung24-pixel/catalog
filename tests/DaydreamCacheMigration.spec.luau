return function(FruitArchive,FruitModels,FruitVisuals,Gacha,Catalog,readBundle,getBundleObjects)
    local item=Catalog.byId['1764'];local files={};local downloads,parsed=0,0
    local stale='blox-catalog-captured-fruit-1764-deadbeef.rbxm'
    files['blox-catalog-captured-fruits-v1.json']=game.HttpService:JSONEncode({schemaVersion=1,entries={['1764']={file=stale,metadata=stale:gsub('%.rbxm$','.json')}}})
    files[stale]='stale captured model'
    files[stale:gsub('%.rbxm$','.json')]='{"schemaVersion":1,"visualRevision":113}'
    local ops={exists=function(path)return files[path]~=nil end,read=function(path)return assert(files[path])end,
        write=function(path,value)files[path]=value end,uri=function(path)return path end,
        fetch=function(path,revision)
            assert(revision==114,'Use a fresh URL for the corrected Daydream metadata')
            downloads+=1;return readBundle(path)
        end,
        objects=function(path)
            assert(path=='blox-catalog-captured-fruit-1764-114.rbxm','Do not parse the broken local capture')
            parsed+=1;return getBundleObjects('1764.rbxm')
        end}
    local function open()
        local cache=FruitModels.new(function()return false end);cache.archive=FruitArchive.new(ops)
        return cache
    end
    local cache=open();local tool=assert(cache:load(item))
    local meta=game.HttpService:JSONDecode(readBundle('1764.json'))
    assert(meta.visualRevision==114)
    assert(#FruitVisuals.differences(meta.expected,FruitVisuals.snapshot(tool))==0)
    local preview=assert(Gacha.previewModel(tool,item,'DaydreamPortalRegression'))
    local size=preview:GetAttribute('__Size')
    assert(size.Magnitude<10,'Daydream preview bounds must not include flung captured parts')
    local meshes=0
    for _,node in ipairs(preview:GetDescendants())do if node:IsA('MeshPart')and node.Transparency<1 then meshes+=1 end end
    assert(meshes==5,'Restore the complete five-mesh Daydream model')
    preview:Destroy();cache:close()
    cache=open();assert(cache:load(item));cache:close()
    assert(downloads==2 and parsed==2,'A second startup must reuse the corrected versioned disk cache')
    assert(files[stale]=='stale captured model','Keep the old capture available for rollback')
    return {coldMigration=true,restartCache=true,meshes=meshes,size=tostring(size),oldCaptureKept=true}
end
