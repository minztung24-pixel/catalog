local RobloxPrompt = require(script.Parent.RobloxPrompt)
local Catalog = require(script.Parent.Catalog)
local Inventory = require(script.Parent.Inventory)
local ReceivedGifts = require(script.Parent.ReceivedGifts)
local Collection=game:GetService("CollectionService")
local Run=game:GetService("RunService")
local NativeShop={}

function NativeShop.catalogInputBlocked(playerGui,input)
    local gui=playerGui:FindFirstChild("BloxCatalogSim")
    if not gui or not gui.Enabled then return false end
    local panel=gui:FindFirstChild("Panel")
    if not panel or not panel.Visible then return false end
    local userInput=game:GetService("UserInputService")
    local focused=userInput:GetFocusedTextBox()
    if focused and focused:IsDescendantOf(gui)then return true end
    local guiService=game:GetService("GuiService")
    local selected=guiService.SelectedObject
    if selected and userInput:GetLastInputType().Name:match("^Gamepad")and selected:IsDescendantOf(gui)then return true end
    local position=input and input.Position or userInput:GetMouseLocation()
    local inset=guiService:GetGuiInset()
    local x,y=position.X-inset.X,position.Y-inset.Y
    local origin,size=panel.AbsolutePosition,panel.AbsoluteSize
    -- Reserve the visible Catalog panel before the native global input router.
    -- Its GUI hit list also contains passive/hidden game layers above this panel.
    return x>=origin.X and y>=origin.Y and x<origin.X+size.X and y<origin.Y+size.Y
end

function NativeShop.giftContext(caption,ownName)
    local username=caption:match("^Gifting%s*%[([A-Za-z0-9_]+)%]")
    local name=caption:match("<([^<>]+)>")
    if caption:match("^Storing%s*<")then username=ownName end
    if name then name=name:gsub("}%s*$",""):match("^%s*(.-)%s*$")end
    return username,name
end

function NativeShop.present(fn,...)
    assert(type(fn)=="function","Native UI presentation method unavailable")
    if type(getfenv)~="function"or type(setfenv)~="function"then return fn(...)end
    local original=getfenv(fn)
    setfenv(fn,setmetatable({require=require},{__index=original}))
    local result=table.pack(pcall(fn,...))
    setfenv(fn,original)
    if not result[1]then error(result[2],0)end
    return table.unpack(result,2,result.n)
end

function NativeShop.closeOutgoing(playerGui)
    local screen=playerGui:FindFirstChild("GiftWindow")
    if not screen or not screen.Enabled then return end
    local window=screen:FindFirstChild("Window")
    local content=window and window:FindFirstChild("Content")
    local buttons=content and content:FindFirstChild("Buttons")
    local cancel=buttons and buttons:FindFirstChild("Cancel")
    if cancel and type(getconnections)=="function"then
        for _,entry in ipairs(getconnections(cancel.Activated))do
            if entry.Enabled~=false and type(entry.Function)=="function"then
                NativeShop.present(entry.Function)
                if not screen.Enabled then return end
            end
        end
    end
    local controller=require(game:GetService("ReplicatedStorage").Controllers.UI.GiftWindow)
    NativeShop.present(controller.Close,controller)
end

function NativeShop.notify(message)
    local storage=game:GetService("ReplicatedStorage")
    local notification=storage:FindFirstChild("Notification")
    if notification then
        local ok,displayed=pcall(function()return require(notification).new(message):Display()end)
        if ok and displayed~=false then return true end
    end
    -- The modern Notify path lazily requires CaveDungeon from its caller's
    -- script context. Feed its existing queue directly when that context is
    -- unavailable; rendering and expiry still belong to the game controller.
    local ok,err=pcall(function()
        local feed=require(storage.Controllers.UI.NotificationFeed)
        local queue=require(storage.React.Util.NotificationQueue)
        assert(feed.IsInitialized and type(feed._Entries)=="table"and type(feed._NextId)=="number"and feed._OnEntriesChanged,"Native notification feed unavailable")
        local entries=queue.push(feed._Entries,{Type="Default",Text=message},feed._NextId,os.clock(),nil)
        feed._NextId+=1;feed._Entries=entries;feed._OnEntriesChanged:Fire()
    end)
    return ok,not ok and tostring(err)or nil
end

function NativeShop.giftProducts(products,config)
    local result={}
    for name,product in pairs(products)do
        if product.gift==true and product.IsForSale~=false then
            local definition=config.tryGet(product.ItemId)
            local display=definition and definition.Display
            local sprite=display and display.Sprite
            if definition and definition.Index.IdType=="Redeemable"and sprite and type(sprite.Image)=="string"then
                local item={id=tostring(definition.Index.ItemId),name=display.Name or definition.Index.StorageKey,
                    storageKey=definition.Index.StorageKey,category=product.subtype=="Fruit"and "Permanent"or "Premium",
                    idType="Redeemable",icon=sprite.Image,shopGift=true}
                if typeof(sprite.ImageRectOffset)=="Vector2"then item.iconRectOffset={sprite.ImageRectOffset.X,sprite.ImageRectOffset.Y}end
                if typeof(sprite.ImageRectSize)=="Vector2"then item.iconRectSize={sprite.ImageRectSize.X,sprite.ImageRectSize.Y}end
                result[name]=item
            end
        end
    end
    return result
end

function NativeShop.new(playerGui,state,onChange,enabled,resolveProduct)
    local binding={phase="Idle"}
    local products
    local function productNamed(name)
        if not name then return nil end
        if resolveProduct then return resolveProduct(name)end
        for _,item in ipairs(Catalog.databases.Permanent)do if item.name==name then return item end end
        if not products and type(getloadedmodules)=="function"then
            local storage=game:GetService("ReplicatedStorage")
            local shop,config=storage:FindFirstChild("Shop"),storage:FindFirstChild("ItemConfig")
            local loaded={};for _,node in pairs(getloadedmodules())do loaded[node]=true end
            if loaded[shop]and loaded[config]then
                local ok,result=pcall(function()
                    local library=require(shop)
                    return NativeShop.giftProducts(library.mapToLegacy(library.LIBRARY.ALL),require(config))
                end)
                if ok then products=result end
            end
        end
        if not products then return nil end
        local item=products[name]
        if item then return item end
        for _,candidate in pairs(products)do
            if candidate.name==name then
                if item and item.id~=candidate.id then return nil end
                item=candidate
            end
        end
        return item
    end
    local original,overlay,connection,savedVisible,savedInteractable,savedSelectable
    local checkout,view,quote,processing,heartbeat
    local pendingNotice
    local elapsed,dotElapsed,dots=0,0,0
    local function closeDialog(animated)
        if view then view:close(animated);view=nil end
        checkout=nil
    end
    local function restoreProcessing()
        if not processing then return end
        local p=processing;processing=nil
        if p.overlay.Parent then p.overlay.Visible=p.visible end
        if p.text.Parent then p.text.Text=p.caption end
        if p.image.Parent then
            p.image.Image=p.sprite;p.image.ImageRectOffset=p.offset;p.image.ImageRectSize=p.size;p.image.Rotation=p.rotation
        end
    end
    local function dismiss(animated)
        closeDialog(animated);restoreProcessing();quote=nil;binding.phase="Idle";elapsed=0
    end
    local function startProcessing(frame,item)
        local native=frame:FindFirstChild("Overlay")
        local loading=native and native:FindFirstChild("Loading")
        local image=loading and loading:FindFirstChild("ImageLabel")
        local text=loading and loading:FindFirstChild("TextLabel")
        if not native or not native:IsA("GuiObject") or not image or not image:IsA("ImageLabel")
            or not text or not text:IsA("TextLabel")then return false,"Native Processing Purchase UI unavailable. Reopen Gift." end
        if native.Visible then return false,"Gift is busy. Wait for its current operation." end
        processing={overlay=native,visible=native.Visible,image=image,sprite=image.Image,offset=image.ImageRectOffset,
            size=image.ImageRectSize,rotation=image.Rotation,text=text,caption=text.Text}
        image.Image=item.icon;image.ImageRectOffset=item.iconRectOffset and Vector2.new(table.unpack(item.iconRectOffset))or Vector2.zero
        image.ImageRectSize=item.iconRectSize and Vector2.new(table.unpack(item.iconRectSize))or Vector2.zero
        image.Rotation=0;text.Text="Processing Purchase";native.Visible=true
        dotElapsed=0;dots=0
        return true
    end
    local function window(includeHidden)
        local gui=playerGui:FindFirstChild("GiftWindow")
        local frame=gui and gui:FindFirstChild("Window")
        if not frame or not frame:IsA("GuiObject") then return nil end
        local node=frame
        while node and node~=playerGui do
            if not includeHidden and (node:IsA("GuiObject") and not node.Visible or node:IsA("ScreenGui") and not node.Enabled)then return nil end
            node=node.Parent
        end
        return frame
    end
    local function selection(frame)
        local footer=frame:FindFirstChild("Footer")
        local context=footer and footer:FindFirstChild("Context")
        local content=frame:FindFirstChild("Content")
        local buttons=content and content:FindFirstChild("Buttons")
        local button=buttons and buttons:FindFirstChild("Purchase")
        local label=button and button:FindFirstChild("TextLabel")
        if not button or not button:IsA("GuiButton") or not label or not label:IsA("TextLabel") then return nil end
        local username,name
        if context and context:IsA("TextLabel")then
            local player=game:GetService("Players").LocalPlayer
            username,name=NativeShop.giftContext(context.Text,player and player.Name)
        end
        local item=productNamed(name)
        local plain=label.Text:gsub("<[^>]*>","")
        local digits=plain:match("(%d[%d,%s]*)%s*$")
        local price=digits and tonumber((digits:gsub("[,%s]","")))
        return button,label,item,username,price
    end
    local function clear()
        dismiss()
        if connection then connection:Disconnect();connection=nil end
        if overlay then overlay:Destroy();overlay=nil end
        if original and original.Parent then
            original.Visible=savedVisible;original.Interactable=savedInteractable;original.Selectable=savedSelectable
        end
        original=nil
    end
    local function active()
        return not binding.closed and state.balance.applied and enabled()
    end
    function binding:openGift(item)
        if not active()then return false,"Apply visual balance first."end
        local ok,err=pcall(function()
            local storage=game:GetService("ReplicatedStorage")
            local shop=require(storage.Shop)
            local product
            if type(shop.match)=="function"then
                local matched=shop.match(tonumber(item.id))
                local native=matched and matched:asNullable()
                product=native and native:ToLegacy():asNullable()
            end
            for _,candidate in pairs(shop.mapToLegacy(shop.LIBRARY.ALL))do
                if not product and candidate.gift==true and tonumber(candidate.ItemId)==tonumber(item.id)then product=candidate;break end
            end
            assert(product,"This item has no native gift product.")
            local controller=require(storage.Controllers.UI.GiftWindow)
            NativeShop.present(controller.Open,controller,{shopData=product,purchaseLocation="Shop",onClose=function()end})
        end)
        return ok,not ok and tostring(err)or nil
    end
    local function scheduleNotices(q)
        if q and active()then pendingNotice={balance=q.balance,username=q.username,itemName=q.item.name,elapsed=0}end
    end
    local function closeNativeGift(q)
        task.spawn(function()
            if quote~=q or not active()or not q.screen or not q.screen.Parent or q.screen.Enabled then return end
            -- Native Cancel calls Close(onClose); calling Close alone leaves the shop's gift lock set.
            if type(getconnections)=="function" and q.cancel and q.cancel.Parent and q.cancel:IsA("GuiButton")then
                local ok,handler=pcall(function()
                    local found
                    for _,entry in ipairs(getconnections(q.cancel.Activated))do
                        if entry.Enabled~=false and type(entry.Function)=="function"then
                            if found then return nil end
                            found=entry.Function
                        end
                    end
                    return found
                end)
                if ok and handler and pcall(handler)then
                    q.screen:SetAttribute("BloxCatalogClosePath","NativeCancel")
                    return
                end
            end
            -- shortcut: without readable Cancel connections, use Close until the controller exposes its owner's onClose callback.
            local controllers=game:GetService("ReplicatedStorage"):FindFirstChild("Controllers")
            local ui=controllers and controllers:FindFirstChild("UI")
            local module=ui and ui:FindFirstChild("GiftWindow")
            if not module or not module:IsA("ModuleScript")then return end
            local loaded,controller=pcall(require,module)
            if loaded and quote==q and active()and q.screen.Parent and not q.screen.Enabled
                and type(controller)=="table" and type(controller.Close)=="function"then
                pcall(controller.Close,controller)
                q.screen:SetAttribute("BloxCatalogClosePath","ControllerFallback")
            end
        end)
    end
    local validQuote
    local function show(completed)
        local q=quote
        view=RobloxPrompt.open(playerGui,{
            productName=q.item.name:gsub("^Permanent%s+",""),icon=q.item.icon,
            iconRectOffset=q.item.iconRectOffset,iconRectSize=q.item.iconRectSize,
            balance=state.balance.robux,price=q.price,cost=q.cost,
            plusOffer=not q.discount,
            onPlus=function()
                if binding.phase~="Confirm"or not validQuote()then return end
                closeDialog()
                state.balance.plusDiscount=true;q.discount=true;q.cost=Inventory.shopPrice(state,q.price)
                show(false);onChange("Visual Plus enabled.")
            end,
            discountLabel=q.discount and q.cost<q.price and ("Saving "..(q.price-q.cost).." with Plus")or nil,
            resultText="You have successfully bought "..q.item.name:gsub("^Permanent%s+","").."."
        },completed,function()binding:confirm()end,function()binding:cancel(true)end)
        checkout=view.gui
        binding.phase=completed and "Completed"or "Confirm";elapsed=0
    end
    function binding:cancel(animated,silent)
        local completed=self.phase=="Completed" and quote
        dismiss(animated)
        if silent then pendingNotice=nil
        elseif completed then scheduleNotices(completed)end
    end
    local function quoteMatches(button,item,username,price)
        return quote and button==quote.button and item==quote.item and username==quote.username
            and price==quote.price and state.balance==quote.balance and state.balance.robux==quote.available
            and state.balance.plusDiscount==quote.discount
    end
    validQuote=function()
        local frame=active() and window()
        if not frame then return false end
        local button,_,item,username,price=selection(frame)
        return quoteMatches(button,item,username,price)
    end
    function binding:step(dt)
        if type(dt)~="number" or dt<0 or dt~=dt or dt==math.huge then return end
        if view then view:step(dt)end
        if pendingNotice then
            local p=pendingNotice
            if not active()or state.balance~=p.balance then pendingNotice=nil
            else
                p.elapsed+=dt
                if not p.sent and p.elapsed+1e-8>=.1 then
                    p.sent=true
                    onChange(nil,"Sending gift <Color=Yellow><"..p.itemName.."><Color=/> to "..p.username.."...")
                end
                if pendingNotice==p and active()and state.balance==p.balance and p.elapsed+1e-8>=.32 then
                    pendingNotice=nil
                    onChange(nil,"<Color=Green>Gift sent successfully!<Color=/>")
                end
            end
        end
        if self.closed or not quote or self.phase=="Completed"then return end
        if not validQuote()then dismiss();onChange("Selection or balance changed. Open Gift again.");return end
        elapsed+=dt
        if processing then
            dotElapsed+=dt
            if dotElapsed>=.33 then
                dotElapsed%=.33;dots=dots%3+1
                processing.text.Text="Processing Purchase"..string.rep(".",dots)
            end
        end
        if self.phase=="Preparing" and elapsed>=.33 then
            -- Local preview has no server wait: show one authored processing-dot interval first.
            show(false)
        elseif self.phase=="Purchasing" and elapsed>=.33 then
            local q=quote
            restoreProcessing()
            local ok,message=Inventory.buyGift(state,q.item,q.username,q.price)
            if ok then
                show(true)
                if q.screen and q.screen.Parent then q.screen.Enabled=false end
                closeNativeGift(q)
                if self.onPurchase then
                    local called,why=pcall(self.onPurchase,q.item,q.username,q.price)
                    if not called then onChange(tostring(why))end
                end
                message="Simulated gift: "..q.item.name.." → "..q.username..". Not delivered."
            else dismiss()end
            onChange(message)
        end
    end
    function binding:confirm()
        if not quote or not view or self.phase~="Confirm" or not view:ready()then return false end
        if not validQuote()then
            dismiss();onChange("Selection or balance changed. Open Gift again.");return false
        end
        closeDialog(true);self.phase="Purchasing";elapsed=0
        return true
    end
    function binding:buy()
        if quote then return false,"Close the current checkout first." end
        local frame=active() and window()
        if not frame then return false end
        local button,_,item,username,price=selection(frame)
        local message="Select a player or Store, and a native giftable product."
        if button==original and item and username then
            local cost=Inventory.shopPrice(state,price)
            if not cost then message="Shop price unavailable."
            elseif #username<3 or #username>20 then message="Invalid gift recipient."
            elseif cost>state.balance.robux then message="Insufficient visual Robux."
            else
                local ok,err=startProcessing(frame,item)
                if not ok then onChange(err);return false,err end
                quote={button=button,item=item,username=username,price=price,cost=cost,
                    discount=state.balance.plusDiscount,balance=state.balance,available=state.balance.robux,
                    cancel=frame.Content.Buttons:FindFirstChild("Cancel"),
                    screen=frame:FindFirstAncestorWhichIsA("ScreenGui")}
                self.phase="Preparing";elapsed=0;return true
            end
        end
        onChange(message)
        return false,message
    end
    function binding:refresh()
        if active()and self.phase=="Completed"then
            if not window()then return end
            scheduleNotices(quote)
            dismiss()
        end
        local frame=active() and window(true)
        if not frame then clear();return end
        -- Keep the real button covered while Gift is hidden, so reopening stays in preview mode.
        if not window()then dismiss()end
        local button,label,item,username,price=selection(frame)
        if not button then clear();return end
        if quote and not quoteMatches(button,item,username,price)then
            dismiss()
        end
        if original~=button or not overlay or not overlay.Parent then
            clear()
            local clone=button:Clone()
            if not clone then return end
            for _,node in ipairs(clone:GetDescendants())do
                if node:IsA("LuaSourceContainer") or node:IsA("RemoteEvent") or node:IsA("RemoteFunction")
                    or node:IsA("BindableEvent") or node:IsA("BindableFunction")then node:Destroy()end
            end
            for _,node in ipairs(clone:GetDescendants())do
                for _,tag in ipairs(Collection:GetTags(node))do Collection:RemoveTag(node,tag)end
            end
            for _,tag in ipairs(Collection:GetTags(clone))do Collection:RemoveTag(clone,tag)end
            original=button;overlay=clone
            savedVisible,savedInteractable,savedSelectable=button.Visible,button.Interactable,button.Selectable
            overlay.Name="BloxCatalogVisualPurchase"
            overlay:SetAttribute("LocalSimulation",true)
            overlay.Interactable=true;overlay.Active=true;overlay.Selectable=true
            overlay.Parent=button.Parent
            connection=overlay.Activated:Connect(function(input)
                if not NativeShop.catalogInputBlocked(playerGui,input)then self:buy()end
            end)
        end
        original.Visible=false;original.Interactable=false;original.Selectable=false
        overlay.Visible=savedVisible
        overlay.Position=button.Position;overlay.Size=button.Size;overlay.AnchorPoint=button.AnchorPoint
        overlay.Rotation=button.Rotation;overlay.ZIndex=button.ZIndex
        overlay.BackgroundColor3=button.BackgroundColor3;overlay.BackgroundTransparency=button.BackgroundTransparency
        local trans=button:FindFirstChild("Trans")
        local copy=overlay:FindFirstChild("Trans")
        if trans and copy and trans:IsA("Frame") and copy:IsA("Frame")then
            copy.BackgroundColor3=trans.BackgroundColor3;copy.BackgroundTransparency=trans.BackgroundTransparency
        end
        overlay.TextLabel.Text=label.Text
    end
    function binding:close()
        if heartbeat then heartbeat:Disconnect();heartbeat=nil end
        self.closed=true;pendingNotice=nil;clear()
    end
    if Run:IsRunning() and Run:IsClient()then heartbeat=Run.Heartbeat:Connect(function(dt)binding:step(dt)end)end
    return binding
end
function NativeShop.commitPurchase(state,awards,price)
    local cost=Inventory.shopPrice(state,price)
    if not state.balance.applied or not cost or cost>state.balance.robux then return false,"Insufficient visual Robux."end
    if type(awards)~="table"or #awards<1 or #awards>50 then return false,"Native product contents unavailable."end
    local prior={};local undo=state.lastClear
    for _,item in ipairs(awards)do
        if type(item)~="table"or type(item.id)~="string"then return false,"Invalid product contents."end
        if not prior[item.id]then local row=state.items[item.id];prior[item.id]={item=item,count=row and row.count or 0}end
    end
    for _,item in ipairs(awards)do
        local ok,why=Inventory.add(state,item)
        if not ok then
            local failures={}
            for id,saved in pairs(prior)do
                local row=state.items[id]
                if row and row.count~=saved.count then
                    if saved.count==0 then
                        local restored,errorText=Inventory.clear(state,id);if not restored then table.insert(failures,tostring(errorText))end
                    else
                        local restored,errorText=true,nil
                        if state.native then restored,errorText=state.native:sync(saved.item,saved.count,row.tool and row.tool.Parent~=nil,row.equipped)end
                        if restored then row.count=saved.count else table.insert(failures,tostring(errorText))end
                    end
                end
            end
            state.lastClear=undo
            return false,tostring(why)..(#failures>0 and " / rollback: "..table.concat(failures,"; ")or "")
        end
    end
    state.balance.robux-=cost
    return true,cost
end

function NativeShop.purchases(playerGui,state,onChange,enabled,resolveProduct)
    local self={hooks={}};local storage=game:GetService("ReplicatedStorage")
    local function active()return not self.closed and enabled()and state.balance.applied end
    local function dismiss()
        if self.view then self.view:close();self.view=nil end
        self.quote=nil
    end
    local function product(id)
        local config=require(storage.ItemConfig)
        local definition=config.match(id):unwrap()
        assert(definition.Index.IdType=="Redeemable","No native purchase product")
        local native=require(storage.Shop).match(id):unwrap():ToLegacy():unwrap()
        assert(not native.nostore,"This product needs its own native redemption flow")
        local item=Catalog.byId[tostring(id)]
        if not item then
            local sprite=assert(definition.Display.Sprite,"Native product icon unavailable")
            item={id=tostring(id),name=definition.Display.Name or definition.Index.StorageKey,
                storageKey=definition.Index.StorageKey,idType="Redeemable",category="Premium",rarity="Premium",title="",
                icon=sprite.Image,shopGift=true}
            if typeof(sprite.ImageRectOffset)=="Vector2"then item.iconRectOffset={sprite.ImageRectOffset.X,sprite.ImageRectOffset.Y}end
            if typeof(sprite.ImageRectSize)=="Vector2"then item.iconRectSize={sprite.ImageRectSize.X,sprite.ImageRectSize.Y}end
        end
        local price=definition.Economy and definition.Economy.RobuxPrice
        assert(Inventory.shopPrice(state,price),"Native product price unavailable")
        local awards={item}
        if native.StoreAll==true then
            awards={}
            for _,name in ipairs(native.Fruits or {})do
                local child=assert(config.tryGet(name,"Redeemable"),"Missing bundle product: "..tostring(name))
                local childId=tostring(child.Index.ItemId)
                local entry=Catalog.byId[childId]
                if not entry then
                    local sprite=assert(child.Display.Sprite,"Bundle icon unavailable")
                    entry={id=childId,name=child.Display.Name or name,storageKey=child.Index.StorageKey,
                        idType="Redeemable",category="Premium",rarity="Premium",title="",icon=sprite.Image}
                    if typeof(sprite.ImageRectOffset)=="Vector2"then entry.iconRectOffset={sprite.ImageRectOffset.X,sprite.ImageRectOffset.Y}end
                    if typeof(sprite.ImageRectSize)=="Vector2"then entry.iconRectSize={sprite.ImageRectSize.X,sprite.ImageRectSize.Y}end
                end
                table.insert(awards,entry)
            end
            assert(#awards>0,"Bundle contents unavailable")
        end
        return {item=item,price=price,awards=awards}
    end
    function self:checkout(id)
        if not active()then return false,"Apply visual balance first."end
        if self.quote or playerGui:FindFirstChild("BloxCatalogCheckout")then return false,"Close the current checkout first."end
        local ok,q=pcall(resolveProduct or product,id);if not ok then return false,tostring(q)end
        q.balance=state.balance;q.available=q.balance.robux;q.discount=q.balance.plusDiscount
        q.cost=Inventory.shopPrice(state,q.price)
        if q.cost>q.available then return false,"Insufficient visual Robux."end
        self.quote=q
        local function valid()
            return active()and self.quote==q and state.balance==q.balance and state.balance.robux==q.available
                and state.balance.plusDiscount==q.discount
        end
        local function show(completed)
            local item=q.item
            self.view=RobloxPrompt.open(playerGui,{productName=item.name,icon=item.icon,
                iconRectOffset=item.iconRectOffset,iconRectSize=item.iconRectSize,balance=state.balance.robux,
                price=q.price,cost=q.cost,plusOffer=not q.discount,
                discountLabel=q.cost<q.price and ("Saving "..(q.price-q.cost).." with Plus")or nil,
                onPlus=function()
                    if not valid()or q.paid then return end
                    self.view:close();self.view=nil;state.balance.plusDiscount=true;q.discount=true
                    q.cost=Inventory.shopPrice(state,q.price);show(false);onChange("Visual Plus enabled.")
                end,
                resultText="You have successfully bought "..item.name.."."},completed,function()
                if self.quote~=q or q.paid then return end
                if not valid()then dismiss();onChange("Balance changed. Open Buy again.");return end
                if not self.view:ready()then return end
                local purchased,why=NativeShop.commitPurchase(state,q.awards,q.price)
                if not purchased then dismiss();onChange(why);return end
                q.paid=true;self.view:close();self.view=nil;show(true)
                onChange("Purchased locally: "..item.name)
            end,function()
                if self.quote~=q then return end
                local paid=q.paid;dismiss()
                if paid then onChange(nil,"<Color=Green>Successfully purchased <"..item.name..">!<Color=/>")end
            end)
        end
        local shown,why=pcall(show,false)
        if not shown then dismiss();return false,tostring(why)end
        return true
    end
    local function buy(id,cancel)
        if not active()then return false end
        if cancel then cancel()end
        local ok,why=self:checkout(id);if not ok then onChange(why)end
        return true
    end
    function self:cancel()dismiss()end
    function self:refresh()
        if self.closed then return end
        if not active()and self.quote then dismiss()end
        if next(self.hooks)or type(hookfunction)~="function"then return end
        local ok,why=pcall(function()
            local confirmation=require(storage.React.Components.Shop.ConfirmationDialog)
            local shop=require(storage.React.Components.Shop)
            assert(type(confirmation)=="function"and type(shop)=="function","Native Shop UI changed")
            local originalConfirmation
            originalConfirmation=hookfunction(confirmation,function(props)
                local updated=table.clone(props)
                for _,key in ipairs({"OnBuy","OnGift"})do
                    if type(props[key])=="function"then
                        updated[key]=function(...)
                            if NativeShop.catalogInputBlocked(playerGui)then return end
                            return props[key](...)
                        end
                    end
                end
                -- Winter spin purchases already use their own local spinner checkout.
                if active()and not(props.ItemId>=1785 and props.ItemId<=1788)then
                    updated.OnBuy=function()
                        if NativeShop.catalogInputBlocked(playerGui)then return end
                        if not active()then if props.OnCancel then props.OnCancel()end;return end
                        buy(props.ItemId,props.OnCancel)
                    end
                end
                return originalConfirmation(updated)
            end)
            self.hooks[confirmation]=originalConfirmation
            local originalShop
            originalShop=hookfunction(shop,function(props)
                if type(props.OnInteraction)=="function"then
                    local updated=table.clone(props)
                    updated.OnInteraction=function(action)
                        if NativeShop.catalogInputBlocked(playerGui)then return end
                        if action.Type=="PurchaseProduct"and active()then
                            buy(action.ItemId)
                            return
                        end
                        return props.OnInteraction(action)
                    end
                    return originalShop(updated)
                end
                return originalShop(props)
            end)
            self.hooks[shop]=originalShop
        end)
        if not ok then
            for fn,original in pairs(self.hooks)do pcall(hookfunction,fn,original)end;table.clear(self.hooks)
            self.error=tostring(why)
        end
    end
    self.connection=Run.Heartbeat:Connect(function(dt)if self.view then self.view:step(dt)end end)
    function self:close()
        self.closed=true;dismiss();self.connection:Disconnect()
        for fn,original in pairs(self.hooks)do pcall(hookfunction,fn,original)end;table.clear(self.hooks)
    end
    return self
end
function NativeShop.outgoingCaption(gift)
    local function escape(value)return tostring(value):gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;"):gsub('"',"&quot;")end
    return 'You sent <font color="#55FF55">&lt;'..escape(gift.ItemName)..'&gt;</font> to @'..escape(gift.RecipientName)
end
function NativeShop.isOutgoing(uid)return type(uid)=="string"and uid:sub(1,12)=="BloxCatalog_"end
function NativeShop.outgoingDetails(element,gift,React)
    local children=table.clone(element.props.children)
    local sender=children.Sender;local senderChildren=table.clone(sender.props.children)
    local labels=senderChildren.Labels;local labelChildren=table.clone(labels.props.children)
    labelChildren.Title=React.cloneElement(labelChildren.Title,{Text=NativeShop.outgoingCaption(gift)})
    senderChildren.Labels=React.cloneElement(labels,{children=labelChildren})
    senderChildren.Thumbnail=React.cloneElement(senderChildren.Thumbnail,{Image=gift.RecipientUserId and("rbxthumb://type=AvatarHeadShot&id="..gift.RecipientUserId.."&w=150&h=150")or ""})
    children.Sender=React.cloneElement(sender,{children=senderChildren})
    return React.cloneElement(element,{children=children})
end
function NativeShop.historyRows(gifts,nativeRows,player,recipientIds)
    local rows={}
    for _,row in ipairs(nativeRows or {})do
        local uid=row.UID
        if not ReceivedGifts.owns(uid)and not(type(uid)=="string"and uid:sub(1,12)=="BloxCatalog_")then table.insert(rows,row)end
    end
    for _,gift in ipairs(gifts or {})do
        local id=tonumber(gift.id)
        if id and gift.uid and gift.sentAt and gift.cost then
            table.insert(rows,{UID="BloxCatalog_"..gift.uid,ItemId=id,SenderUserId=player.UserId,SenderName=player.Name,
                SentAt=gift.sentAt,ClaimedAt=gift.sentAt,IsFailure=false,CatalogOutgoing=true,
                RecipientName=gift.recipient,RecipientUserId=recipientIds and recipientIds[gift.recipient],ItemName=gift.name})
        end
    end
    table.sort(rows,function(a,b)local x,y=a.ClaimedAt or a.SentAt or 0,b.ClaimedAt or b.SentAt or 0;if x~=y then return x>y end;return a.UID<b.UID end)
    return table.freeze(rows)
end
function NativeShop.history(playerGui,state,onChange,enabled,received)
    local self={};local storage=game:GetService("ReplicatedStorage")
    local network,target,original,changed
    local claimTarget,claimOriginal,busyTarget,busyOriginal,claimChanged
    local caches={};local recipientIds,recipientPending={},{}
    local rowTarget,rowOriginal
    local function restoreClaims()
        if claimTarget and claimOriginal then pcall(hookfunction,claimTarget,claimOriginal)end
        if busyTarget and busyOriginal then pcall(hookfunction,busyTarget,busyOriginal)end
        claimTarget=nil;claimOriginal=nil;busyTarget=nil;busyOriginal=nil
    end
    local function active()return not self.closed and enabled()end
    function self:reset()
        self:refresh()
        if not self.ready then return false,self.error or "Chưa kết nối được Gifts. Mở lại Gifts rồi thử."end
        if received and next(received.busy)then return false,"Đợi nhận quà xong rồi xóa."end
        local hidden=ReceivedGifts.cleanHidden(state.hiddenGiftEntries)
        for _,category in ipairs({"Gifts","History"})do
            for _,row in ipairs(original(category)or {})do hidden[category][row.UID]=true end
        end
        state.hiddenGiftEntries=ReceivedGifts.cleanHidden(hidden)
        Inventory.resetGiftHistory(state);caches={}
        if received then received:clearAll()end
        self.lastRevision=nil;self:refresh()
        onChange("Đã xóa hiển thị Gifts và Claimed Gifts.")
        return true
    end
    function self:refresh()
        if self.closed then return end
        if not network and type(hookfunction)=="function"and debug and type(debug.getupvalues)=="function"then
            local ok,why=pcall(function()
                network=require(storage.Controllers.UI.GiftClaimWindow.GiftNetwork)
                for _,value in pairs(debug.getupvalues(network.onChanged))do
                    if type(value)=="table"and type(value.Fire)=="function"and type(value.Connect)=="function"then
                        assert(not changed,"Ambiguous native History signal");changed=value
                    end
                end
                assert(changed,"Native History signal unavailable")
                local React=require(storage.Packages.React)
                local rowModule=storage.React.Components.GiftClaim.GiftList.GiftRow
                local details=require(rowModule.Details)
                local function outgoingDetails(props)
                    local nativeProps=table.clone(props);local gift=nativeProps.CatalogGift;nativeProps.CatalogGift=nil
                    return NativeShop.outgoingDetails(details(nativeProps),gift,React)
                end
                rowTarget=require(rowModule)
                rowOriginal=hookfunction(rowTarget,function(props)
                    local result=rowOriginal(props)
                    if not active()or not props.Gift or not props.Gift.CatalogOutgoing then return result end
                    local outer=table.clone(result.props.children);local context=outer.ContextLayer
                    local inner=table.clone(context.props.children);local detailProps=table.clone(inner.Details.props)
                    detailProps.CatalogGift=props.Gift
                    inner.Details=React.createElement(outgoingDetails,detailProps)
                    outer.ContextLayer=React.cloneElement(context,{children=inner})
                    return React.cloneElement(result,{children=outer})
                end)
                target=network.getEntries
                original=hookfunction(target,function(category)
                    local native=original(category)
                    if (category~="History"and category~="Gifts")or not active()then return native end
                    local current=tostring(state.giftHistoryRevision or 0)..":"..tostring(state.receivedGiftRevision or 0)
                    local saved=caches[category]
                    if not saved or saved.base~=native or saved.revision~=current then
                        local rows=native
                        if category=="History"then
                            rows=NativeShop.historyRows(state.gifts,rows,game:GetService("Players").LocalPlayer,recipientIds)
                        end
                        if received then rows=received:rows(category,rows)end
                        saved={base=native,revision=current,rows=rows};caches[category]=saved
                    end
                    return saved.rows
                end)
                self.entries=target
                if received then
                    for _,value in pairs(debug.getupvalues(network.onClaimingChanged))do
                        if type(value)=="table"and type(value.Fire)=="function"and type(value.Connect)=="function"then claimChanged=value end
                    end
                    busyTarget=network.getIfClaiming
                    busyOriginal=hookfunction(busyTarget,function(uid)
                        if NativeShop.isOutgoing(uid)then return false end
                        if ReceivedGifts.owns(uid)then return received.busy[uid]==true end
                        return busyOriginal(uid)
                    end)
                    claimTarget=network.claimAsync
                    claimOriginal=hookfunction(claimTarget,function(uid)
                        if NativeShop.isOutgoing(uid)then return false end
                        if not ReceivedGifts.owns(uid)then return claimOriginal(uid)end
                        if not active()then return false end
                        if claimChanged then task.defer(function()claimChanged:Fire(uid)end)end
                        local ok,why=received:claim(uid)
                        if claimChanged then claimChanged:Fire(uid)end
                        if not ok then onChange(why)end
                        return ok
                    end)
                end
                self.ready=true;self.error=nil
            end)
            if not ok then
                if rowTarget and rowOriginal then pcall(hookfunction,rowTarget,rowOriginal)end;rowTarget=nil;rowOriginal=nil
                if target and original then pcall(hookfunction,target,original);target=nil;original=nil end
                restoreClaims();network=nil;changed=nil;self.ready=false;self.error=tostring(why)
            end
        end
        if network then for _,gift in ipairs(state.gifts or {})do
            local name=gift.recipient
            if not recipientIds[name]and not recipientPending[name]then
                recipientPending[name]=true
                task.spawn(function()
                    local ok,id=pcall(function()return game:GetService("Players"):GetUserIdFromNameAsync(name)end)
                    if self.closed then return end
                    if ok and type(id)=="number"and id>0 then recipientIds[name]=id;caches={};if changed then changed:Fire("History")end end
                end)
            end
        end end
        if not network and not self.error then self.error="Trình chạy chưa hỗ trợ kết nối Gifts (hookfunction/debug.getupvalues)."end
        local current=tostring(state.giftHistoryRevision or 0)..":"..tostring(state.receivedGiftRevision or 0)
        if changed and self.lastRevision~=current then
            self.lastRevision=current;caches={};changed:Fire("History");changed:Fire("Gifts")
        end
    end
    function self:close()
        self.closed=true;self.ready=false;restoreClaims()
        if rowTarget and rowOriginal then pcall(hookfunction,rowTarget,rowOriginal)end
        if target and original then pcall(hookfunction,target,original)end
        if changed then changed:Fire("History");changed:Fire("Gifts")end
    end
    return self
end
return NativeShop
