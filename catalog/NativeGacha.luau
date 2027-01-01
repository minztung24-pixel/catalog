local Catalog = require(script.Parent.Catalog)
local Inventory = require(script.Parent.Inventory)
local RobloxPrompt = require(script.Parent.RobloxPrompt)
local NativeShop = require(script.Parent.NativeShop)
local Equipment = require(script.Parent.Equipment)
local NativeGacha={}
function NativeGacha.suppressRewardPreview(item)
    return type(item)=="table"and item.id=="495"
end
function NativeGacha.shouldPreview(item)
    return type(item)=="table"and item.category=="Fruit Skins"and item.isPhysicalFruit==true and not NativeGacha.suppressRewardPreview(item)
end
function NativeGacha.summary(ids)
    local rows,byId={},{}
    for _,id in ipairs(ids)do
        local row=byId[id]
        if not row then local item=assert(Catalog.byId[id]);row={id=id,name=item.title and item.title~=""and item.title or item.name,count=0};byId[id]=row;table.insert(rows,row)end
        row.count+=1
    end
    return rows
end
function NativeGacha.solvePreviewPose(model,root)
    local links={}
    local function add(a,b,c0,c1)
        if not(a and b and a:IsDescendantOf(model)and b:IsDescendantOf(model))then return end
        links[a]=links[a]or {};links[b]=links[b]or {}
        table.insert(links[a],{part=b,offset=c0*c1:Inverse()})
        table.insert(links[b],{part=a,offset=c1*c0:Inverse()})
    end
    for _,node in ipairs(model:GetDescendants())do
        if node:IsA("JointInstance")then
            add(node.Part0,node.Part1,node.C0*(node:IsA("Motor6D")and node.Transform or CFrame.new()),node.C1)
        elseif node:IsA("WeldConstraint")then
            if node.Part0 and node.Part1 then add(node.Part0,node.Part1,CFrame.new(),node.Part1.CFrame:ToObjectSpace(node.Part0.CFrame))end
        elseif node:IsA("RigidConstraint")and node.Attachment0 and node.Attachment1 then
            local a0,a1=node.Attachment0,node.Attachment1
            local p0,p1=a0:FindFirstAncestorWhichIsA("BasePart"),a1:FindFirstAncestorWhichIsA("BasePart")
            if p0 and p1 then
                local f0=a0:IsA("Bone")and a0.TransformedWorldCFrame or a0.WorldCFrame
                local f1=a1:IsA("Bone")and a1.TransformedWorldCFrame or a1.WorldCFrame
                add(p0,p1,p0.CFrame:ToObjectSpace(f0),p1.CFrame:ToObjectSpace(f1))
            end
        end
    end
    local seen={[root]=true};local queue={root};local i=1
    while i<=#queue do
        local part=queue[i];i+=1
        for _,link in ipairs(links[part]or {})do if not seen[link.part]then
            seen[link.part]=true;link.part.CFrame=part.CFrame*link.offset;table.insert(queue,link.part)
        end end
    end
    return seen
end
function NativeGacha.restorePreviewEffects(model,source)
    if not(model:GetAttribute("BloxCatalogOwned")and source:GetAttribute("BloxCatalogOwned"))then return false end
    local states={}
    local function visit(a,b,isRoot)
        if a.ClassName~=b.ClassName and not(isRoot and a:IsA("Tool")and b:IsA("Model"))then return false end
        local enabled=a:GetAttribute("BloxCatalogEffectEnabled")
        if enabled~=nil then
            if type(enabled)~="boolean"or not(a:IsA("ParticleEmitter")or a:IsA("Beam")or a:IsA("Trail")or a:IsA("Light"))then return false end
            table.insert(states,{node=b,enabled=enabled})
        end
        local occurrences={}
        for _,child in ipairs(a:GetChildren())do
            local key=child.ClassName.."\0"..child.Name
            occurrences[key]=(occurrences[key]or 0)+1
            local count,found=0,nil
            for _,candidate in ipairs(b:GetChildren())do if candidate.ClassName==child.ClassName and candidate.Name==child.Name then
                count+=1;if count==occurrences[key]then found=candidate;break end
            end end
            if not found or not visit(child,found)then return false end
        end
        return true
    end
    if not visit(source,model,true)then return false end
    for _,state in ipairs(states)do state.node:SetAttribute("BloxCatalogEffectEnabled",state.enabled)end
    return true
end
function NativeGacha.previewModel(source,item,name)
    if typeof(source)~="Instance"or not(source:IsA("Tool")or source:IsA("Model"))or #source:GetDescendants()>3000 then return nil end
    if source:GetAttribute("BloxCatalogIconPreview")then return nil end
    local sourceId=source:GetAttribute("ItemId")
    if sourceId~=nil and tostring(sourceId)~=item.id then return nil end
    local copy=source:Clone();if not copy then return nil end
    local model
    if copy:IsA("Model")then model=copy
    else
        model=Instance.new("Model")
        for _,child in ipairs(copy:GetChildren())do child.Parent=model end
        copy:Destroy()
    end
    local collection=game:GetService("CollectionService")
    local function strip(node)for _,tag in ipairs(collection:GetTags(node))do collection:RemoveTag(node,tag)end end
    strip(model)
    for _,node in ipairs(model:GetDescendants())do
        strip(node)
        if node:IsA("LuaSourceContainer")or node:IsA("RemoteEvent")or node:IsA("RemoteFunction")or node:IsA("UnreliableRemoteEvent")
            or node:IsA("BindableEvent")or node:IsA("BindableFunction")or node:IsA("ProximityPrompt")or node:IsA("ClickDetector")or node:IsA("Sound")then node:Destroy()
        elseif node:IsA("BasePart")then node.Anchored=true;node.CanCollide=false;node.CanTouch=false;node.CanQuery=false end
    end
    local fruit=model:FindFirstChild("Fruit")
    local part=model:FindFirstChild("Handle")or fruit and fruit:FindFirstChild("RootPart")or model:FindFirstChildWhichIsA("BasePart",true)
    if not part then model:Destroy();return nil end
    -- Native Replicator and PreviewModel require a Model, PrimaryPart and __Size.
    -- Templates may have been captured while held/rotated in the world. Align
    -- their authored rig axes before measuring, rather than baking that pose
    -- into the reward camera's size and facing direction.
    local axis=fruit and fruit:FindFirstChild("RootPart")or part
    local connected=NativeGacha.solvePreviewPose(model,axis)
    if axis and axis:IsA("BasePart")then
        model.PrimaryPart=axis;model:PivotTo(CFrame.new())
    end
    model.PrimaryPart=nil
    local center,size=model:GetBoundingBox()
    model.WorldPivot=center;model:PivotTo(CFrame.new())
    part.PivotOffset=part.CFrame:ToObjectSpace(model:GetPivot())
    model.PrimaryPart=part
    -- One anchored assembly root lets Motor6Ds continue animating the rig.
    -- Anchoring every mesh freezes wing/body motion in the reward preview.
    for _,node in ipairs(model:GetDescendants())do if node:IsA("BasePart")then node.Anchored=node==part or not connected[node]end end
    model:SetAttribute("__Size",Vector3.new(math.max(size.X,.1),math.max(size.Y,.1),math.max(size.Z,.1)))
    model:SetAttribute("ItemId",tonumber(item.id));model:SetAttribute("BloxCatalogOwned",true)
    model:SetAttribute("BloxCatalogRollPreview",true)
    model.Name=name
    return model
end
-- Give only this presentation call the caller's module importer. Updated game
-- UI performs lazy requires from Open; restore its original environment even
-- when it errors. Global require and purchase handlers are never replaced.
function NativeGacha.present(spinner,winners,pool,boxName)
    return NativeShop.present(spinner.Open,spinner,winners,pool,boxName)
end
function NativeGacha.closeShop()
    local ui=game:GetService("ReplicatedStorage").Controllers.UI
    for _,name in ipairs({"GachaWindow","Shop"})do
        local controller=require(ui[name])
        if type(controller.Close)=="function"then NativeShop.present(controller.Close,controller,name=="GachaWindow"and true or nil)end
    end
end
local defaults={{"1746",32},{"495",23},{"1749",22},{"1752",15},{"1764",5.5},{"1743",1},{"1769",1},{"1771",.5}}
local bonusTrack={{"1746",4},{"495",6},{"1749",18},{"1752",25},{"1764",75},{"1743",100},{"1769",125},{"1771",175}}
local cycleLength=bonusTrack[#bonusTrack][2]
function NativeGacha.progress(value)
    local n=type(value)=="table"and value.rolls
    if not(type(n)=="number"and n==n and n>=0 and n<=9007199254740981 and n%1==0)then n=0 end
    -- Older saves kept accumulating after the last reward. Resume at the
    -- position within the cycle without granting old rewards again.
    return {rolls=n%cycleLength}
end
function NativeGacha.milestones(value)
    local progress=NativeGacha.progress(value)
    local rows={}
    for _,v in ipairs(bonusTrack)do table.insert(rows,{id=v[1],limit=v[2],rolls=math.min(progress.rolls,v[2]),received=progress.rolls>=v[2]})end
    return rows
end
local function progressLimit(label)
    if not(label:IsA("TextLabel")or label:IsA("TextButton"))then return nil end
    local plain=label.Text:gsub("<[^>]*>","")
    return tonumber(plain:match("^%s*%d+%s*/%s*(%d+)%s*$"))
end
-- Shop tiles use layout keys rather than item IDs. Match the complete Winter
-- milestone group, never a lone fraction elsewhere in the Shop.
function NativeGacha.progressLabels(root)
    local byLimit,byId={},{}
    for _,v in ipairs(bonusTrack)do byLimit[v[2]]=v[1];byId[v[1]]=true end
    local nodes=root:GetDescendants();local targets,banners={},{}
    for _,node in ipairs(nodes)do
        if progressLimit(node)==175 then
            local parent=node.Parent
            while parent and parent~=root do
                if banners[parent]then break end
                local found={}
                for _,child in ipairs(parent:GetDescendants())do
                    local limit=progressLimit(child);if byLimit[limit]then found[limit]=true end
                end
                local complete=true
                for limit in pairs(byLimit)do if not found[limit]then complete=false;break end end
                if complete then banners[parent]=true;break end
                parent=parent.Parent
            end
        end
    end
    for _,node in ipairs(nodes)do
        if node:IsA("TextLabel")or node:IsA("TextButton")then
            local limit=progressLimit(node);local parent=node.Parent;local layoutId
            while parent and parent~=root do
                if byId[parent.Name]then targets[node]=parent.Name;break end
                local index=tonumber(parent.Name:match("^Fruit(%d+)$"))
                if index and bonusTrack[index]then layoutId=bonusTrack[index][1]end
                if banners[parent]then targets[node]=byLimit[limit]or layoutId;break end
                parent=parent.Parent
            end
        end
    end
    return targets
end
function NativeGacha.counterText(template,rolls,limit)
    local count=0
    local function replace(chunk)
        return(chunk:gsub("%d+",function(value)
            count+=1
            return count==1 and tostring(rolls)or count==2 and tostring(limit)or value
        end))
    end
    local parts,cursor={},1
    while true do
        local first,last=template:find("<[^>]*>",cursor)
        if not first then table.insert(parts,replace(template:sub(cursor)));break end
        table.insert(parts,replace(template:sub(cursor,first-1)))
        table.insert(parts,template:sub(first,last));cursor=last+1
    end
    return table.concat(parts)
end
function NativeGacha.advanceProgress(value,quantity)
    assert(type(quantity)=="number"and quantity%1==0 and quantity>=1 and quantity<=10,"Invalid roll count")
    local rolls=NativeGacha.progress(value).rolls;local awards={}
    for _=1,quantity do
        rolls+=1
        for _,v in ipairs(bonusTrack)do if rolls==v[2]then table.insert(awards,v[1])end end
        if rolls==cycleLength then rolls=0 end
    end
    return {rolls=rolls},awards
end
function NativeGacha.award(state,ids)
    local before={}
    for _,id in ipairs(ids)do
        local row=state.items[id]
        if not Catalog.byId[id]or row and row.eating then return false,"Finish eating before rolling."end
        if not before[id]then before[id]={row=row,count=row and row.count or 0}end
    end
    local undo=state.lastClear
    local group=state.allShop and state.allShop.enabled
    for _,id in ipairs(ids)do
        local ok,why=Inventory.add(state,Catalog.byId[id])
        if not ok then
            local rollbackError
            for key,saved in pairs(before)do
                local row=state.items[key]
                if row and row.count~=saved.count then
                    local restored,message
                    if saved.row then
                        restored,message=true,nil
                        if state.native then restored,message=state.native:sync(row.item,saved.count,row.tool and row.tool.Parent~=nil,row.equipped)end
                        if restored then row.count=saved.count end
                    else restored,message=Inventory.clear(state,key)end
                    if not restored then rollbackError=tostring(message)end
                end
            end
            state.lastClear=undo;if state.allShop then state.allShop.enabled=group end
            return false,tostring(why)..(rollbackError and " / rollback: "..rollbackError or "")
        end
    end
    return true
end
function NativeGacha.defaults()
    local rows={};for _,v in ipairs(defaults)do table.insert(rows,{id=v[1],weight=v[2]})end;return rows
end
function NativeGacha.validate(rows)
    if type(rows)~="table"or #rows<1 or #rows>100 then return false,"Choose at least one Fruit."end
    local total,seen=0,{}
    for _,r in ipairs(rows)do
        if type(r)~="table"or type(r.id)~="string"then return false,"Invalid Fruit chance."end
        local item=Catalog.byId[r.id]
        if not item or not (item.category=="Fruits"or item.isPhysicalFruit)or seen[r.id]then return false,"Invalid or duplicate Fruit."end
        local n=r.weight
        if type(n)~="number"or n~=n or n<0 or n>100 then return false,"Each chance must be between 0 and 100%."end
        total+=n;seen[r.id]=true
    end
    if math.abs(total-100)>.001 then return false,string.format("Chances must total 100%% (now %.2f%%).",total)end
    return true
end
function NativeGacha.choose(rows,random)
    local ok,why=NativeGacha.validate(rows);assert(ok,why)
    local point=(random or Random.new()):NextNumber()*100
    local total,last=0,nil
    for _,r in ipairs(rows)do if r.weight>0 then total+=r.weight;last=r.id;if point<total then return r.id end end end
    return assert(last)
end
function NativeGacha.quantity(item)
    if type(item)~="table"then return nil end
    local n=(item.storageKey or item.name or ""):match("^[xX](%d+)%s+Chromatic Winter 2026 Box$")
    n=tonumber(n);return (n==1 or n==3 or n==10)and n or nil
end
function NativeGacha.buttonQuantity(button,ancestor,products)
    local node=button
    while node and node~=ancestor do
        -- The React update names each purchase frame with its ItemConfig id.
        for key,id in pairs(products)do
            if node.Name==tostring(id)then
                local n=tonumber(key:match("^X(%d+)$"))
                return (n==1 or n==3 or n==10)and n or nil
            end
        end
        node=node.Parent
    end
    return nil
end
function NativeGacha.buttonPrice(button)
    local price
    for _,node in ipairs(button:GetDescendants())do
        if node:IsA("TextLabel")then
            local digits=node.Text:gsub("<[^>]*>",""):match("(%d[%d,]*)")
            if digits then
                -- gsub also returns a replacement count; pass only its text to tonumber.
                local value=tonumber((digits:gsub(",","")))
                if value and value>=100 then price=math.min(price or value,value)end
            end
        end
    end
    return price
end
function NativeGacha.mountChoice(playerGui,quantity,pick,owner)
    local rs=game:GetService("ReplicatedStorage")
    local products=require(rs.Modules.Gacha.SharedGachaConfig).PURCHASE_ITEMS.PremiumChromaticWinterGacha26
    local id=assert(products["X"..quantity],"Native roll product unavailable")
    local React=require(rs.Packages.React)
    local ReactRoblox=require(rs.Packages.ReactRoblox)
    local component=require(rs.React.Components.Shop.ConfirmationDialog)
    local scrim=require(rs.React.Components.Shop.Scrim)
    local gui=Instance.new("ScreenGui");owner.gui=gui
    gui.Name="BloxCatalogPurchaseChoice";gui.ResetOnSpawn=false
    gui.IgnoreGuiInset=true;gui.ScreenInsets=Enum.ScreenInsets.None;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    local order=85;for _,node in ipairs(playerGui:GetChildren())do if node:IsA("ScreenGui")then order=math.max(order,node.DisplayOrder)end end
    gui.DisplayOrder=order+1;gui:SetAttribute("Simulation",true);gui.Parent=playerGui
    local root=ReactRoblox.createRoot(gui);owner.root=root
    NativeShop.present(root.render,root,React.createElement(scrim,{Size=UDim2.fromScale(1,1),ZIndex=3}, {
        Choice=React.createElement(component,{ItemId=id,ZIndex=4,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
            OnBuy=function()pick("Buy",id)end,OnGift=function()pick("Gift",id)end,OnCancel=function()pick("Cancel",id)end})
    }))
end
function NativeGacha.new(playerGui,state,onChange,enabled,sourceFor,mountChoice)
    local savedValid=NativeGacha.validate(state.rollOdds)
    state.rollProgress=NativeGacha.progress(state.rollProgress)
    local self={rows=savedValid and state.rollOdds or NativeGacha.defaults(),covers={},labels={},closed=false}
    local rs=game:GetService("ReplicatedStorage")
    local purchaseItems
    local restorePreviewRenderer
    local previewMotion,previewDestroyed
    local function clearPreviewMotion()
        if previewDestroyed then previewDestroyed:Disconnect();previewDestroyed=nil end
        if previewMotion then previewMotion:close();previewMotion=nil end
    end
    local previewCopies,preparedById,previewHolder={},{},nil
    local function clearPreviews()
        for _,model in ipairs(previewCopies)do model:Destroy()end
        table.clear(previewCopies)
        table.clear(preparedById)
        if previewHolder and previewHolder.Parent and #previewHolder:GetChildren()==0 then previewHolder:Destroy()end
        previewHolder=nil
    end
    local function clearSpinnerOwner()
        self.ownsSpinner=nil
        self.spinSession=nil
        if self.giftLayer then
            local layer=self.giftLayer;self.giftLayer=nil
            if layer.root.Parent and layer.root.DisplayOrder==layer.applied then layer.root.DisplayOrder=layer.original end
        end
        self.lastPreviewInstance=nil
        clearPreviewMotion()
        if self.spinnerClose then self.spinnerClose:Disconnect();self.spinnerClose=nil end
        if restorePreviewRenderer then restorePreviewRenderer();restorePreviewRenderer=nil end
    end
    local function active()return not self.closed and enabled()and state.balance.applied end
    local function preparePreviews(ids,append)
        if not append then clearPreviews()end
        if not sourceFor then return end
        local holder=playerGui:FindFirstChild("__ReplicatedSpinnerInstances")
        if not holder then holder=Instance.new("Folder");holder.Name="__ReplicatedSpinnerInstances";holder.Parent=playerGui;previewHolder=holder end
        local config=require(rs.ItemConfig)
        local seen,missing={},{}
        for _,id in ipairs(ids)do if not seen[id]and not preparedById[id]and NativeGacha.shouldPreview(Catalog.byId[id])then
            seen[id]=true
            local definition=config.tryGet(tonumber(id));local name=definition and definition.Index.DebugLabel
            if name then
                local source=sourceFor(Catalog.byId[id])
                if self.closed then return end
                local model=source and NativeGacha.previewModel(source,Catalog.byId[id],name)
                if model then
                    table.insert(previewCopies,model);preparedById[id]=model
                    if not holder:FindFirstChild(name)then model.Parent=holder end
                else table.insert(missing,id)end
            elseif not name then
                table.insert(missing,id)
            end
        end end
        self.missingPreviewIds=missing
        playerGui:SetAttribute("BloxCatalogMissingRollModels",table.concat(missing,","))
    end
    local function restoreLabels()
        for label,saved in pairs(self.labels)do
            if label.Parent and label.Text==saved.written then label.Text=saved.original end
            self.labels[label]=nil
        end
    end
    function self:resetProgress()
        if self.prompt or self.pending or self.ownsSpinner or self.preparing then return false,"Finish the current roll first."end
        state.rollProgress={rolls=0};self.lastBonusAwards={}
        self:refreshProgress()
        onChange("Bonus milestones reset. Received items kept.")
        return true
    end
    function self:openShop(spin)
        local ok,why=pcall(function()
            local controller=require(spin and rs.Controllers.UI.GachaWindow or rs.Controllers.UI.Shop)
            if spin then NativeShop.present(controller.Open,controller,"PremiumChromaticWinterGacha26")
            else NativeShop.present(controller.Open,controller)end
        end)
        return ok,not ok and tostring(why)or nil
    end
    function self:refreshProgress()
        if self.closed or not (active()or self.giftProgress)then restoreLabels();return end
        local byId={};for _,row in ipairs(NativeGacha.milestones(state.rollProgress))do byId[row.id]=row end
        local weights={};for _,row in ipairs(self.rows)do weights[row.id]=row.weight end
        for _,rootName in ipairs({"ShopMenuRoot","GachaWindowRoot","GachaWindow","PremiumChromaticWinterGacha26_Window"})do
            local root=playerGui:FindFirstChild(rootName)
            if root then for label,id in pairs(NativeGacha.progressLabels(root))do
                local plain=label.Text:gsub("<[^>]*>","")
                if progressLimit(label)or plain:match("^%d+%.?%d*%%$")then
                    local row=byId[id]
                    if row then
                        local saved=self.labels[label]
                        if not saved then saved={original=label.Text};self.labels[label]=saved
                        elseif label.Text~=saved.written then saved.original=label.Text end
                        if progressLimit(label)then saved.written=NativeGacha.counterText(label.Text,row.rolls,row.limit)
                        else saved.written=string.format("%g%%",weights[row.id]or 0)end
                        label.Text=saved.written
                    end
                end
            end end
        end
        for label in pairs(self.labels)do if not label.Parent then self.labels[label]=nil end end
    end
    local function closePrompt()
        if self.prompt then self.prompt:close();self.prompt=nil end
        self.quote=nil
    end
    function self:closeChoice()
        local choice=self.choice;self.choice=nil
        if choice then
            if choice.root then pcall(choice.root.unmount,choice.root)end
            if choice.gui then choice.gui:Destroy()end
        end
    end
    function self:choosePurchase(quantity,price)
        if not active()then return false,"Apply visual balance first."end
        if not(quantity==1 or quantity==3 or quantity==10)then return false,"Choose 1, 3 or 10 rolls."end
        if self.choice or self.prompt or self.pending or self.preparing or self.ownsSpinner then return false,"Finish the current purchase first."end
        local choice={};self.choice=choice
        local ok,why=pcall(function()
            local function pick(action,id)
                if NativeShop.catalogInputBlocked(playerGui)then return end
                if self.choice~=choice then return end;self:closeChoice()
                if not active()then return end
                if action=="Buy"then local good,message=self:checkout(quantity,price);if not good then onChange(message)end
                elseif action=="Gift"then
                    local good,message=false,"Native Gift unavailable."
                    if self.onGift then good,message=self.onGift({id=tostring(id)})end
                    if not good then onChange(message or "Native Gift unavailable.")end
                end
            end
            (mountChoice or NativeGacha.mountChoice)(playerGui,quantity,pick,choice)
        end)
        if not ok then self:closeChoice()end
        return ok,not ok and tostring(why)or nil
    end
    function self:setRows(rows)
        local ok,why=NativeGacha.validate(rows);if not ok then return false,why end
        self.rows={};for _,r in ipairs(rows)do table.insert(self.rows,{id=r.id,weight=r.weight})end
        state.rollOdds=self.rows
        return true
    end
    function self:queue(quantity)
        if not active()or not (quantity==1 or quantity==3 or quantity==10)then return false end
        self.pending=quantity;return true
    end
    function self:spinGift(quantity,onCommit)
        if self.choice or self.prompt or self.pending then return false,"Finish the current purchase first."end
        return self:spin(quantity,onCommit,true)
    end
    function self:cancelPurchase()
        if self.quote and self.quote.paid then return false,"Đóng xác nhận lượt mua đã hoàn tất trước."end
        self.pending=nil;self:closeChoice();closePrompt()
        return true
    end
    function self:spin(quantity,onCommit,gift)
        local function available()return not self.closed and (gift or active())end
        if not available()then return false,"Apply visual balance first."end
        if not (quantity==1 or quantity==3 or quantity==10)then return false,"Choose 1, 3 or 10 rolls."end
        local valid,why=NativeGacha.validate(self.rows);if not valid then return false,why end
        if self.preparing then return false,"Preparing the current roll."end
        self.preparing=true
        local session,append,presentationTouched,committed
        local ok,err=xpcall(function()
            local spinner=require(rs.Controllers.UI.Spinner)
            append=spinner:IsOpen()and gift and self.ownsSpinner and self.spinSession and self.spinSession.gift
            assert(not spinner:IsOpen()or append,"Finish the current spin first.")
            session=append and self.spinSession or {gift=gift==true,grants={}}
            local rarity=require(rs.Modules.Asset.RarityUtil)
            local pool,winners,awards={},{},{}
            local nextProgress,bonusAwards=NativeGacha.advanceProgress(state.rollProgress,quantity)
            local function entry(id)
                local item=assert(Catalog.byId[id])
                return {StorageName=item.storageKey,ImageName=item.name,DisplayName=item.title and item.title~=""and item.title or item.name,ItemId=tonumber(id),ItemType="PhysicalMoveset",
                    Rarity=assert(rarity.tryGetRarity(item.rarity)),Attributes={IgnoreInNotifications=true}}
            end
            for _,r in ipairs(self.rows)do if r.weight>0 then table.insert(pool,entry(r.id))end end
            for _=1,quantity do
                local id=NativeGacha.choose(self.rows)
                local winner=entry(id);winner._UID=game.HttpService:GenerateGUID(false)
                table.insert(winners,winner);table.insert(awards,id)
            end
            local grants=table.clone(awards)
            for _,id in ipairs(bonusAwards)do
                table.insert(grants,id)
                local winner=entry(id);winner._UID=game.HttpService:GenerateGUID(false);winner.Attributes.BonusItem=true
                table.insert(winners,winner)
            end
            -- Leave the Gacha scene before the native world-space reward
            -- preview starts, so its dragon backdrop/title cannot overlap it.
            NativeGacha.closeShop()
            preparePreviews(grants,append)
            assert(available(),"Roll cancelled while preparing models.")
            assert(append and spinner:IsOpen()and self.ownsSpinner and self.spinSession==session
                or not append and not spinner:IsOpen(),"The current spin changed while preparing this gift.")
            -- Only the existing presentation controller runs. No purchase or
            -- gacha remotes, receipt signals, or server rewards are invoked.
            if not append then
                clearSpinnerOwner()
                self.ownsSpinner=true
                self.spinSession=session
                local preview=require(rs.Controllers.UI.Spinner.Components.PreviewModel)
                local original=preview.new
                local originalFind=preview.TryFindById
                local wrapper=function(config,...)
                    clearPreviewMotion()
                    self.lastPreviewedId=config and config.ItemId
                    local item=config and Catalog.byId[tostring(config.ItemId)]
                    if NativeGacha.suppressRewardPreview(item)then
                        self.lastPreviewInstance=nil
                        NativeShop.present(preview.Destroy)
                        local supplied=config.Instance
                        if typeof(supplied)=="Instance"and supplied.Parent==nil then supplied:Destroy()end
                        return function()end
                    end
                    local staged=config and preparedById[tostring(config.ItemId)]
                    local stateSource,fresh
                    if item and sourceFor and NativeGacha.shouldPreview(item)and not self.closed then
                        stateSource=sourceFor(item)
                        fresh=stateSource and NativeGacha.previewModel(stateSource,item,staged and staged.Name or stateSource.Name)
                        if fresh then staged=fresh end
                    end
                    if staged then
                        local supplied=config.Instance
                        config=table.clone(config);config.Instance=fresh or staged:Clone()
                        -- The native replicator can reuse an older scene copy.
                        -- Render this roll's validated model and its effect flags.
                        if typeof(supplied)=="Instance"and supplied.Parent==nil then supplied:Destroy()end
                    end
                    local result=table.pack(NativeShop.present(original,config,...))
                    local model=config and config.Instance
                    if typeof(model)=="Instance"and model:GetAttribute("BloxCatalogOwned")and model:IsDescendantOf(workspace)then
                        self.lastPreviewInstance=model
                        if stateSource or staged then NativeGacha.restorePreviewEffects(model,stateSource or staged)end
                        previewMotion=Equipment.fruitMotion(model,function()end)
                        previewDestroyed=model.Destroying:Connect(clearPreviewMotion)
                        previewMotion:setActive(true)
                    end
                    return table.unpack(result,1,result.n)
                end
                local findWrapper=function(holder,id)
                    local item=Catalog.byId[tostring(id)]
                    if item and not NativeGacha.shouldPreview(item)then return nil end
                    return originalFind(holder,id)
                end
                preview.new=wrapper
                preview.TryFindById=findWrapper
                restorePreviewRenderer=function()
                    if preview.new==wrapper then preview.new=original end
                    if preview.TryFindById==findWrapper then preview.TryFindById=originalFind end
                end
                self.spinnerClose=spinner.OnClose(function()
                    clearSpinnerOwner();clearPreviews()
                    task.defer(function()
                        if not session.committed or session.notified or not available()then return end
                        session.notified=true
                        self.lastSummary=NativeGacha.summary(session.grants)
                        NativeShop.notify("Congratulations! You unboxed...")
                        for _,row in ipairs(self.lastSummary)do NativeShop.notify("<Color=Green><"..row.name.."><Color=/> <Color=White>("..row.count.."x)<Color=/>")end
                        onChange("Roll rewards received: "..#session.grants.." item(s).")
                    end)
                end)
            end
            local character=game:GetService("Players").LocalPlayer.Character
            local tool=character and character:FindFirstChildOfClass("Tool")
            if tool and tool:GetAttribute("BloxCatalogOwned")then character.Humanoid:UnequipTools()end
            presentationTouched=true
            NativeGacha.present(spinner,winners,pool,"PremiumChromaticWinterGacha26")
            assert(spinner:IsOpen(),"Native Spinner could not open.")
            if gift then
                local root=playerGui:FindFirstChild("GiftClaimRoot")
                local reward=playerGui:FindFirstChild("SpinnerWindow")
                if root and reward and root:IsA("ScreenGui")and reward:IsA("ScreenGui")then
                    local layer=self.giftLayer
                    if not layer then layer={root=root,original=root.DisplayOrder};self.giftLayer=layer end
                    layer.applied=math.max(layer.original,reward.DisplayOrder+1);root.DisplayOrder=layer.applied
                end
            end
            local added,message=NativeGacha.award(state,grants);assert(added,message)
            state.rollProgress=nextProgress;self.lastBonusAwards=bonusAwards
            self.lastAwards=awards
            session.committed=true
            committed=true
            for _,id in ipairs(grants)do table.insert(session.grants,id)end
            if gift then self.giftProgress=true end
            if onCommit then onCommit()end
            local names={};for _,id in ipairs(bonusAwards)do table.insert(names,Catalog.byId[id].name)end
            local unavailable={};for _,id in ipairs(self.missingPreviewIds or {})do table.insert(unavailable,Catalog.byId[id].name)end
            onChange("Local roll complete: "..quantity.." result(s)."..(#names>0 and " Bonus: "..table.concat(names,", ")or "")..(#unavailable>0 and " · Chưa có model gốc: "..table.concat(unavailable,", ")or ""),
                #names>0 and "<Color=Yellow>Bonus unlocked: "..table.concat(names,", ").."<Color=/>"or nil)
            self:refreshProgress()
            playerGui:SetAttribute("BloxCatalogLastRollCount",quantity)
        end,debug.traceback)
        self.preparing=false
        if not ok and session and self.ownsSpinner and self.spinSession==session and(not append or presentationTouched)then
            local loaded,spinner=pcall(require,rs.Controllers.UI.Spinner)
            if loaded then pcall(spinner.Close,spinner)end
            clearSpinnerOwner()
        end
        if not ok and(not append or self.spinSession~=session)then clearPreviews()end
        return ok or committed==true,not ok and tostring(err)or nil
    end
    function self:checkout(quantity,price,item)
        if not active()then return false,"Apply visual balance first."end
        if not (quantity==1 or quantity==3 or quantity==10)then return false,"Choose 1, 3 or 10 rolls."end
        if self.choice or self.prompt or self.pending then return false,"Finish the current purchase first."end
        local ok,why=NativeGacha.validate(self.rows);if not ok then return false,why end
        local cost=Inventory.shopPrice(state,price)
        if not cost or cost>state.balance.robux then return false,"Insufficient visual Robux."end
        local visualItem=item
        if not visualItem then
            local loaded,result=pcall(function()
                local products=purchaseItems or require(rs.Modules.Gacha.SharedGachaConfig).PURCHASE_ITEMS.PremiumChromaticWinterGacha26
                local definition=require(rs.ItemConfig).tryGet(products["X"..quantity])
                local sprite=definition and definition.Display and definition.Display.Sprite
                if not sprite or type(sprite.Image)~="string"then return nil end
                return {icon=sprite.Image,
                    iconRectOffset=sprite.ImageRectOffset and {sprite.ImageRectOffset.X,sprite.ImageRectOffset.Y},
                    iconRectSize=sprite.ImageRectSize and {sprite.ImageRectSize.X,sprite.ImageRectSize.Y}}
            end)
            if loaded then visualItem=result end
        end
        visualItem=visualItem or Catalog.byId["1746"]
        local balance=state.balance
        local q={quantity=quantity,price=price,cost=cost,available=balance.robux,balance=balance,discount=balance.plusDiscount,item=item}
        self.quote=q
        local function show(completed)
            self.prompt=RobloxPrompt.open(playerGui,{productName="Spin",icon=visualItem.icon,
                iconRectOffset=visualItem.iconRectOffset,iconRectSize=visualItem.iconRectSize,
                balance=balance.robux,price=price,cost=cost,
                plusOffer=not q.discount,
                onPlus=function()
                    if self.quote~=q or q.paid or not active()or state.balance~=balance or balance.robux~=q.available or balance.plusDiscount~=q.discount then return end
                    closePrompt();balance.plusDiscount=true;q.discount=true;q.cost=Inventory.shopPrice(state,price);cost=q.cost
                    self.quote=q;show(false);onChange("Visual Plus enabled.")
                end,
                discountLabel=cost<price and ("Saving "..(price-cost).." with Plus")or nil,resultText="You have successfully bought Spin."},completed,function()
                if self.quote~=q or not active()or state.balance~=balance or balance.robux~=q.available or balance.plusDiscount~=q.discount then closePrompt();onChange("Balance changed. Open checkout again.");return end
                if not self.prompt:ready()or q.paid then return end
                q.paid=true;balance.robux-=cost
                self.prompt:close();self.prompt=nil
                show(true);onChange("Simulated Spin purchase completed.")
            end,function()
                local paid=q.paid;closePrompt();if paid then self:queue(quantity)end
            end)
        end
        show(false);return true
    end
    local function visible(node)
        while node and node~=playerGui do
            if node:IsA("GuiObject")and not node.Visible or node:IsA("ScreenGui")and not node.Enabled then return false end
            node=node.Parent
        end
        return true
    end
    local function restore(button,cover)
        cover.connection:Disconnect();cover.clone:Destroy()
        if button.Parent then button.Visible=cover.visible;button.Interactable=cover.interactable;button.Selectable=cover.selectable end
        self.covers[button]=nil
    end
    function self:refresh()
        self:refreshProgress()
        for button,cover in pairs(self.covers)do if not active()or not button.Parent then restore(button,cover)end end
        if not active()then if self.prompt then closePrompt()end;self:closeChoice();self.pending=nil;return end
        if not purchaseItems then
            local ok,config=pcall(function()return require(rs.Modules.Gacha.SharedGachaConfig)end)
            if ok then purchaseItems=config.PURCHASE_ITEMS.PremiumChromaticWinterGacha26 end
        end
        for _,rootName in ipairs({"ShopMenuRoot","GachaWindowRoot","GachaWindow","PremiumChromaticWinterGacha26_Window"})do
            local root=playerGui:FindFirstChild(rootName)
            if root then for _,button in ipairs(root:GetDescendants())do
                if button:IsA("GuiButton")and not button:GetAttribute("BloxCatalogRollCover")and not self.covers[button]then
                    local ancestor=button.Parent
                    while ancestor and ancestor~=root and ancestor.Name~="PurchaseButtons"do
                        if ancestor:GetAttribute("BloxCatalogRollCover")then ancestor=nil;break end
                        ancestor=ancestor.Parent
                    end
                    if ancestor and ancestor.Name=="PurchaseButtons"then
                        local quantity=NativeGacha.buttonQuantity(button,ancestor,purchaseItems or {})
                        if quantity==1 or quantity==3 or quantity==10 then
                            local clone=button:Clone()
                            if clone then
                                for _,n in ipairs(clone:GetDescendants())do if n:IsA("LuaSourceContainer")then n:Destroy()end end
                                local collection=game:GetService("CollectionService")
                                local nodes=clone:GetDescendants();table.insert(nodes,clone)
                                for _,n in ipairs(nodes)do for _,tag in ipairs(collection:GetTags(n))do collection:RemoveTag(n,tag)end end
                                clone.Name="BloxCatalogRollCover";clone:SetAttribute("BloxCatalogRollCover",true);clone.Interactable=true;clone.Active=true
                                local cover={clone=clone,visible=button.Visible,interactable=button.Interactable,selectable=button.Selectable}
                                cover.connection=clone.Activated:Connect(function(input)
                                    if NativeShop.catalogInputBlocked(playerGui,input)then return end
                                    if not active()or not visible(clone)then return end
                                    local price=NativeGacha.buttonPrice(button)
                                    if not price then onChange("Native roll price unavailable. Reopen Shop.");return end
                                    local ok,why=self:choosePurchase(quantity,price);if not ok then onChange(why)end
                                end)
                                self.covers[button]=cover;clone.Parent=button.Parent;button.Visible=false;button.Interactable=false;button.Selectable=false
                            end
                        end
                    end
                end
            end end
        end
        if self.pending and not self.prompt and not playerGui:FindFirstChild("BloxCatalogCheckout")then
            local quantity=self.pending;self.pending=nil
            local ok,why=self:spin(quantity);if not ok then onChange(why)end
        end
    end
    function self:close()
        self.closed=true;self.pending=nil;closePrompt()
        self:closeChoice()
        restoreLabels()
        if self.heartbeat then self.heartbeat:Disconnect();self.heartbeat=nil end
        for button,cover in pairs(self.covers)do restore(button,cover)end
        if self.ownsSpinner then
            local ok,spinner=pcall(require,rs.Controllers.UI.Spinner)
            if ok and spinner:IsOpen()then pcall(spinner.Close,spinner)end
        end
        clearSpinnerOwner()
        clearPreviews()
    end
    self.heartbeat=game:GetService("RunService").Heartbeat:Connect(function(dt)
        if self.prompt then self.prompt:step(dt)end
    end)
    return self
end
return NativeGacha
