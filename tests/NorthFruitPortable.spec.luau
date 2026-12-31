-- readBundle/getBundleObjects are injected local fixture readers; never read live Tools.
return function(FruitArchive,FruitModels,FruitVisuals,Catalog,readBundle,getBundleObjects)
 local Http=game:GetService('HttpService')
 local rows={}
 for _,id in ipairs({'1777','1771'})do
  local item=assert(Catalog.byId[id]);local files,fetches,objectReads={},{},0
  assert(item.category=='Fruits'or item.isPhysicalFruit,'Use the physical fruit, not its moveset/permanent')
  local ops={
   exists=function(path)return files[path]~=nil end,
   read=function(path)return assert(files[path],'Missing isolated cache file')end,
   write=function(path,bytes)files[path]=bytes end,
   uri=function(path)return path end,
   fetch=function(path)
    assert(path==id..'.rbxm'or path==id..'.json','Download only the selected fruit')
    fetches[path]=(fetches[path]or 0)+1
    return readBundle(path)
   end,
   objects=function(path)
    assert(path=='blox-catalog-captured-fruit-'..id..'-113.rbxm')
    objectReads+=1
    return getBundleObjects(id..'.rbxm')
   end,
  }
  local cache=FruitModels.new(function()return false end)
  cache.archive=FruitArchive.new(ops)
  assert(next(cache.archive.entries)==nil,'No session capture/index dependency')
  assert(cache:available(item),'Enable Equip before the first download')
  local loaded=assert(cache:load(item))
  local expected=Http:JSONDecode(readBundle(id..'.json')).expected
  assert(#FruitVisuals.differences(expected,FruitVisuals.snapshot(loaded))==0,'Portable model retains measured visual/rig properties')
  assert(loaded:GetAttribute('ItemId')==tonumber(id)and loaded:GetAttribute('BloxCatalogOwned'))
  for _,node in ipairs(loaded:GetDescendants())do
   assert(not(node:IsA('LuaSourceContainer')or node:IsA('RemoteEvent')or node:IsA('RemoteFunction')or node:IsA('Sound')),'Visual archives must be sanitized')
  end
  assert(loaded==cache:load(item)and objectReads==1,'Reuse the parsed model')
  assert(fetches[id..'.rbxm']==1 and fetches[id..'.json']==1)
  cache:close()
  cache=FruitModels.new(function()return false end);cache.archive=FruitArchive.new(ops)
  assert(cache:load(item),'Restart loads from portable disk cache without a capture index')
  assert(fetches[id..'.rbxm']==1 and fetches[id..'.json']==1 and objectReads==2,'No repeat download for valid cached bytes')
  cache:close()
  -- A short/stale download must fail before parsing a model or displaying Equip success.
  local badOps=table.clone(ops)
  badOps.exists=function()return false end
  badOps.fetch=function(path)return path:match('%.rbxm$')and 'truncated' or readBundle(path)end
  badOps.objects=function()error('Truncated model must never be parsed')end
  local bad=FruitArchive.new(badOps)
  local model,message=bad:load(item)
  assert(not model and message:find('download incomplete',1,true),'Reject an incomplete portable download')
  bad:close()
  table.insert(rows,{id=id,name=item.name,visualParity=true,coldDownload=true,restartCache=true,truncatedDownloadRejected=true})
 end
 return rows
end
