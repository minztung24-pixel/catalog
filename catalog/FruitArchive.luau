local FruitVisuals = require(script.Parent.FruitVisuals)
local PortableFruits = require(script.Parent.PortableFruits)
local Http=game:GetService("HttpService")
local FruitArchive={}
local indexPath="blox-catalog-captured-fruits-v1.json"
local backupPath="blox-catalog-captured-fruits-v1.backup.json"
local function physical(item)
    return type(item.id)=="string"and item.id:match("^%d+$")and (item.category=="Fruits"or item.isPhysicalFruit)
end
local function validEntry(id,entry)
    return type(id)=="string"and id:match("^%d+$")and type(entry)=="table"
        and type(entry.file)=="string"and entry.file:match("^blox%-catalog%-captured%-fruit%-"..id.."%-%x+%.rbxm$")
        and entry.metadata==entry.file:gsub("%.rbxm$",".json")
end
-- A visual-content key excludes world poses and animated Transform values.
-- It is only a cache key, not a security or authenticity check.
function FruitArchive.captureKey(source)
    local rows={}
    for _,node in ipairs(source:GetDescendants())do
        local row={node.ClassName,node.Name,node.Parent.Name}
        if node:IsA("BasePart")then
            table.insert(row,tostring(node.Size));table.insert(row,tostring(node.Color));table.insert(row,node.Transparency)
        end
        if node:IsA("MeshPart")then table.insert(row,tostring(node.MeshContent));table.insert(row,tostring(node.TextureContent))
        elseif node:IsA("SurfaceAppearance")then
            table.insert(row,tostring(node.ColorMapContent));table.insert(row,tostring(node.NormalMapContent))
        elseif node:IsA("SpecialMesh")then
            table.insert(row,node.MeshId);table.insert(row,node.TextureId);table.insert(row,tostring(node.Scale))
        elseif node:IsA("Bone")then table.insert(row,tostring(node.CFrame))
        elseif node:IsA("JointInstance")then table.insert(row,tostring(node.C0));table.insert(row,tostring(node.C1))
        end
        table.insert(rows,row)
    end
    local bytes=Http:JSONEncode(rows);local hash=5381
    for i=1,#bytes do hash=(hash*33+string.byte(bytes,i))%4294967296 end
    return string.format("%08x:%d",hash,#bytes)
end
function FruitArchive.new(ops,onResult)
    ops=ops or {exists=isfile,read=readfile,write=writefile,uri=getcustomasset,
        fetch=function(path,revision)return game:HttpGet("https://raw.githubusercontent.com/minztung24-pixel/catalog/main/assets/fruits/"..path.."?v="..tostring(revision or 113))end,
        objects=function(uri)return game:GetObjects(uri)end,
        export=typeof(saveinstance)=="function"and function(root,path)
            saveinstance(root,{FileName=path,ShowStatus=false})
        end}
    local enabled=typeof(ops.exists)=="function"and typeof(ops.read)=="function"and typeof(ops.uri)=="function"and typeof(ops.objects)=="function"
    local archive={entries={},errors={},closed=false,pending={}}
    local function readIndex(path)
        local ok,result=pcall(function()
            if not ops.exists(path)then return end
            local bytes=ops.read(path);assert(#bytes<=128*1024,"Capture index too large")
            local index=Http:JSONDecode(bytes)
            assert(index.schemaVersion==1 and type(index.entries)=="table","Invalid capture index")
            local count=0
            for id,entry in pairs(index.entries)do
                count+=1;assert(count<=100 and validEntry(id,entry),"Invalid capture index entry")
            end
            return index.entries
        end)
        return ok and result or nil
    end
    if enabled then archive.entries=readIndex(indexPath)or readIndex(backupPath)or {}end
    function archive:available(item)
        if not enabled or self.closed or not physical(item)or self.errors[item.id]then return false end
        local entry=self.entries[item.id]
        if not validEntry(item.id,entry)then
            return PortableFruits[item.id]~=nil and type(ops.fetch)=="function"and type(ops.write)=="function"
        end
        local ok,exists=pcall(function()return ops.exists(entry.file)and ops.exists(entry.metadata)end)
        return ok and exists or PortableFruits[item.id]~=nil and type(ops.fetch)=="function"and type(ops.write)=="function"
    end
    local function readModel(item,entry,metadata)
        local objects,model
        local ok,message=pcall(function()
            assert(validEntry(item.id,entry),"Invalid capture path")
            local bytes=ops.read(entry.file);assert(#bytes>0 and #bytes<=8*1024*1024,"Invalid capture size")
            if not metadata then
                local json=ops.read(entry.metadata);assert(#json<=2*1024*1024,"Capture metadata too large")
                metadata=Http:JSONDecode(json)
            end
            local identity=type(getthreadidentity)=="function"and getthreadidentity()
            local scoped=identity and type(setthreadidentity)=="function"
            if scoped then setthreadidentity(8)end
            local loaded,result=pcall(function()return ops.objects(ops.uri(entry.file))end)
            if scoped then setthreadidentity(identity)end
            assert(loaded,result);objects=result
            assert(type(objects)=="table"and #objects==1 and typeof(objects[1])=="Instance"and objects[1]:IsA("Tool"),"Expected one captured Tool")
            model=objects[1]
            assert(not model:FindFirstChildWhichIsA("LuaSourceContainer",true)
                and not model:FindFirstChildWhichIsA("RemoteEvent",true)
                and not model:FindFirstChildWhichIsA("UnreliableRemoteEvent",true)
                and not model:FindFirstChildWhichIsA("RemoteFunction",true),"Captured model contains executable objects")
            FruitVisuals.restore(model,metadata,item.id)
            assert(not archive.closed,"Capture archive closed while loading")
        end)
        if not ok then
            if type(objects)=="table"then for _,node in pairs(objects)do if typeof(node)=="Instance"then node:Destroy()end end end
            return nil,tostring(message)
        end
        return model
    end
    function archive:load(item)
        if not self:available(item)then return nil end
        local entry=self.entries[item.id]
        local bundle=PortableFruits[item.id]
        local checked,present=pcall(function()return entry and validEntry(item.id,entry)and ops.exists(entry.file)and ops.exists(entry.metadata)end)
        if not checked then return nil,tostring(present)end
        if present and bundle and bundle.revision then
            local current,revision=pcall(function()
                local json=ops.read(entry.metadata);assert(#json<=2*1024*1024)
                return Http:JSONDecode(json).visualRevision
            end)
            if not current or revision~=bundle.revision then present=false end
        end
        if not present then
            if not bundle then return nil end
            local file="blox-catalog-captured-fruit-"..item.id.."-"..tostring(bundle.revision or 78)..".rbxm"
            entry={file=file,metadata=file:gsub("%.rbxm$",".json")}
            local ok,message=pcall(function()
                local cached=ops.exists(file)and ops.exists(entry.metadata)
                    and #ops.read(file)==bundle.modelSize and #ops.read(entry.metadata)==bundle.metadataSize
                if not cached then
                    local bytes=ops.fetch(item.id..".rbxm",bundle.revision);local json=ops.fetch(item.id..".json",bundle.revision)
                    assert(type(bytes)=="string"and #bytes==bundle.modelSize and #bytes<=8*1024*1024,"Portable fruit download incomplete")
                    assert(type(json)=="string"and #json==bundle.metadataSize and #json<=2*1024*1024,"Portable fruit metadata incomplete")
                    assert(not self.closed,"Fruit archive closed")
                    ops.write(file,bytes);ops.write(entry.metadata,json)
                end
            end)
            if not ok then return nil,tostring(message)end
        end
        local model,message=readModel(item,entry)
        if not model then self.errors[item.id]=message end
        return model,message
    end
    function archive:save(item,source)
        if not enabled or self.closed or not physical(item)or typeof(ops.export)~="function"or typeof(ops.write)~="function"then return nil,"Model exporter unavailable"end
        local copy,verified
        local ok,message=pcall(function()
            assert(source:IsA("Tool")and source:GetAttribute("BloxCatalogOwned")and tostring(source:GetAttribute("ItemId"))==item.id,"Export only a sanitized physical capture")
            assert(#source:GetDescendants()<=3000 and (source:FindFirstChildWhichIsA("MeshPart",true)or source:FindFirstChildWhichIsA("SpecialMesh",true)),"Capture has no mesh yet")
            local key=FruitArchive.captureKey(source)
            local previous=self.entries[item.id]
            if previous and previous.captureKey==key and ops.exists(previous.file)and ops.exists(previous.metadata)then return end
            copy=source:Clone()
            local all={copy}
            for _,node in ipairs(copy:GetDescendants())do table.insert(all,node)end
            for _,node in ipairs(all)do
                if node:IsA("ValueBase")or node:IsA("TouchTransmitter")then node:Destroy()end
            end
            copy:SetAttribute("ItemId",tonumber(item.id));copy:SetAttribute("BloxCatalogOwned",true)
            local metadata=FruitVisuals.metadata(copy)
            local bundle=PortableFruits[item.id]
            if bundle and bundle.revision then metadata.visualRevision=bundle.revision end
            all={copy};for _,node in ipairs(copy:GetDescendants())do table.insert(all,node)end
            for _,node in ipairs(all)do
                for key in pairs(node:GetAttributes())do node:SetAttribute(key,nil)end
            end
            FruitVisuals.restore(copy,metadata,item.id)
            local json=Http:JSONEncode(metadata);assert(#json<=2*1024*1024,"Capture metadata too large")
            local file="blox-catalog-captured-fruit-"..item.id.."-"..Http:GenerateGUID(false):gsub("-","")..".rbxm"
            local entry={file=file,metadata=file:gsub("%.rbxm$",".json"),captureKey=key}
            assert(not ops.exists(entry.file)and not ops.exists(entry.metadata),"Capture already exists")
            ops.export(copy,entry.file)
            local deadline=os.clock()+10
            while not ops.exists(entry.file)and not self.closed and os.clock()<deadline do task.wait(.1)end
            assert(not self.closed and ops.exists(entry.file),"Capture export did not finish")
            verified=assert(readModel(item,entry,metadata))
            ops.write(entry.metadata,json)
            assert(ops.read(entry.metadata)==json,"Capture metadata write failed")
            local entries=table.clone(self.entries);entries[item.id]=entry
            local index=Http:JSONEncode({schemaVersion=1,entries=entries})
            -- Keep the last validated index if an interrupted write damages the current one.
            local old=readIndex(indexPath)
            if old then ops.write(backupPath,Http:JSONEncode({schemaVersion=1,entries=old}))end
            assert(not self.closed,"Capture archive closed before commit")
            ops.write(indexPath,index)
            assert(ops.read(indexPath)==index,"Capture index write failed")
            self.entries=entries;self.errors[item.id]=nil
        end)
        if copy then copy:Destroy()end
        if verified then verified:Destroy()end
        if not ok then return nil,tostring(message)end
        return true
    end
    function archive:enqueue(item,source)
        if self.closed or not enabled or typeof(ops.export)~="function"then return end
        local saved=self.entries[item.id]
        if saved and saved.captureKey==FruitArchive.captureKey(source)and ops.exists(saved.file)and ops.exists(saved.metadata)then return end
        local previous=self.pending[item.id]
        if previous then previous:Destroy()end
        self.pending[item.id]=source:Clone()
        if self.worker then return end
        self.worker=task.delay(.5,function()
            while not self.closed do
                local id,copy=next(self.pending)
                if not id then break end
                self.pending[id]=nil
                local ok,message=self:save({id=id,category="Fruits"},copy)
                copy:Destroy()
                if not self.closed and onResult then onResult(id,ok,message)end
            end
            self.worker=nil
        end)
    end
    function archive:clearErrors()table.clear(self.errors)end
    function archive:close()
        self.closed=true
        for _,copy in pairs(self.pending)do copy:Destroy()end
        table.clear(self.pending)
    end
    return archive
end
return FruitArchive
