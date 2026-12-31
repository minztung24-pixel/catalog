local Catalog = require(script.Parent.Catalog)
local GivePanel={}
function GivePanel.eligible(item)
    local name=(item.name or ""):lower()
    return item.idType=="Redeemable"and item.id~="236"and not(name:find("bundle",1,true)and name:find("2025",1,true))
end
function GivePanel.new(options)
    local self={username="",quantity=1,generation=0}
    local text,button,box,make=options.text,options.button,options.box,options.make
    function self:render(parent)
        local identity=self.identity
        parent.Active=true;parent.ClipsDescendants=true
        local join,global
        local function updateRecipients()
            if not join then return end
            local current=options.recipients and options.recipients:get(self.identity)
            join.Text=current and current.server and "Leave Server"or "Join Server"
            global.Text=current and current.global and "On Global: BẬT"or "On Global: TẮT"
            for _,node in ipairs({join,global})do node.Active=self.identity~=nil;node.AutoButtonColor=self.identity~=nil;node.TextTransparency=self.identity and 0 or .45 end
        end
        text(parent,"GiveTitle","GIVE · Quà gửi cho mình",UDim2.fromOffset(4,0),UDim2.new(1,-8,0,28),15)
        text(parent,"GiveScope","Mô phỏng cục bộ · không phải quà gửi thật",UDim2.fromOffset(4,29),UDim2.new(1,-8,0,30),11,true)
        local input=box(parent,"GiveSender","@username người gửi",UDim2.fromOffset(4,66),UDim2.new(.68,-8,0,38));input.Text=self.username
        input:GetPropertyChangedSignal("Text"):Connect(function()
            if self.closed or not input.Parent or input.Text==self.username then return end
            self.username=input.Text;self.identity=nil;self.generation+=1;updateRecipients()
            local preview=parent:FindFirstChild("SenderPreview");if preview then preview:Destroy()end
        end)
        button(parent,"ResolveGiveSender",self.resolving and "Đang tìm…"or "Xác minh",UDim2.new(.68,4,0,66),UDim2.new(.32,-8,0,38),function()
            if self.resolving then return end
            self.username=input.Text
            if options.activate then
                local ok,why=options.activate();if not ok then options.tell(why);return end
            end
            self.resolving=true;self.generation+=1;local token=self.generation;local name=self.username
            parent.ResolveGiveSender.Text="Đang tìm…"
            task.spawn(function()
                local called,result,why=pcall(options.resolve,name)
                self.resolving=false
                if self.closed then return end
                if token~=self.generation then options.render();return end
                if called and result then self.identity=result;self.username=result.username
                else options.tell(tostring(called and why or result))end
                options.render()
            end)
        end)
        local function toggleRecipient(scope)
            if not options.recipients then options.tell("Danh sách Shop Gift chưa sẵn sàng.");return end
            local current=options.recipients:get(self.identity)
            local ok,why=options.recipients:set(self.identity,scope,not(current and current[scope]))
            if not ok then options.tell(why);return end
            options.render()
        end
        join=button(parent,"JoinGiftServer","Join Server",UDim2.fromOffset(4,112),UDim2.new(.55,-8,0,38),function()toggleRecipient("server")end)
        global=button(parent,"ToggleGiftGlobal","On Global: TẮT",UDim2.new(.55,4,0,112),UDim2.new(.45,-8,0,38),function()toggleRecipient("global")end)
        updateRecipients()
        if identity then
            local preview=make("Frame",parent,{Name="SenderPreview",Position=UDim2.fromOffset(4,160),Size=UDim2.new(1,-8,0,58),BackgroundTransparency=1})
            make("ImageLabel",preview,{Name="SenderAvatar",Image="rbxthumb://type=AvatarHeadShot&id="..identity.userId.."&w=150&h=150",
                Size=UDim2.fromOffset(52,52),BackgroundTransparency=1})
            text(preview,"SenderName",identity.displayName.."\n@"..identity.username,UDim2.fromOffset(62,0),UDim2.new(1,-66,1,0),13)
            preview:SetAttribute("SenderUserId",identity.userId)
        else text(parent,"SenderHint","Xác minh username để khớp tên và avatar.",UDim2.fromOffset(4,160),UDim2.new(1,-8,0,58),12,true)end
        for i,q in ipairs({1,3,10})do
            button(parent,"GiveQuantity"..q,"x"..q,UDim2.new((i-1)/3,4,0,228),UDim2.new(1/3,-8,0,38),function()
                self.quantity=q;options.render()
            end,self.quantity==q and options.colors.edge or nil)
        end
        button(parent,"CreateReceivedGift","Thêm rương x"..self.quantity.." cho mình",UDim2.fromOffset(4,274),UDim2.new(1,-8,0,40),function()
            if options.activate then
                local ok,why=options.activate();if not ok then options.tell(why);return end
            end
            local ok,why=options.received:add(self.identity,self.quantity)
            if not ok then options.tell(why)end
        end,options.colors.green)
        text(parent,"GiveItemsTitle","Quà Premium / Permanent",UDim2.fromOffset(4,458),UDim2.new(1,-8,0,24),13)
        local search=box(parent,"GiveItemSearch","Tìm quà Premium / Permanent",UDim2.fromOffset(4,488),UDim2.new(1,-8,0,34))
        search.Text=self.query or ""
        local results=make("ScrollingFrame",parent,{Name="GiveItemResults",Position=UDim2.fromOffset(4,528),Size=UDim2.new(1,-8,0,180),BackgroundTransparency=1,BorderSizePixel=0,Active=true,ClipsDescendants=true,ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=4,CanvasSize=UDim2.fromOffset(0,0)})
        local function items()
            results:ClearAllChildren();local y=0
            for _,category in ipairs({"Premium","Permanent"})do for _,item in ipairs(Catalog.databases[category])do
                if GivePanel.eligible(item)and Catalog.matches(item,search.Text)then
                    local choice=button(results,"SelectGive_"..item.id,"",UDim2.fromOffset(0,y),UDim2.new(1,-8,0,58),function()
                        self.itemId=tonumber(item.id);self.itemName=item.name;self.query=search.Text;options.render()
                    end,self.itemId==tonumber(item.id)and options.colors.edge or nil)
                    local icon=make("ImageLabel",choice,{Name="ItemIcon",Image=item.icon or "",BackgroundTransparency=1,Position=UDim2.fromOffset(5,5),Size=UDim2.fromOffset(48,48),ScaleType=Enum.ScaleType.Fit})
                    if item.iconRectOffset then icon.ImageRectOffset=Vector2.new(table.unpack(item.iconRectOffset))end
                    if item.iconRectSize then icon.ImageRectSize=Vector2.new(table.unpack(item.iconRectSize))end
                    local caption=text(choice,"ItemName",item.name,UDim2.fromOffset(62,4),UDim2.new(1,-68,1,-8),12)
                    caption.TextWrapped=true;caption.TextXAlignment=Enum.TextXAlignment.Left
                    choice:SetAttribute("ItemId",tonumber(item.id));y+=64
                end
            end end
            results.CanvasSize=UDim2.fromOffset(0,y)
            self.query=search.Text
        end
        search:GetPropertyChangedSignal("Text"):Connect(items);items()
        button(parent,"CreateReceivedItem",self.itemName and("Nhận: "..self.itemName)or "Chọn quà trong danh sách",UDim2.fromOffset(4,716),UDim2.new(1,-8,0,38),function()
            if not self.itemId then options.tell("Chọn quà Premium / Permanent trước.");return end
            if options.activate then local ok,why=options.activate();if not ok then options.tell(why);return end end
            local ok,why=options.received:add(self.identity,1,nil,self.itemId)
            if not ok then options.tell(why)end
        end,options.colors.green)
        button(parent,"OpenReceivedGifts","Mở Gifts / History",UDim2.fromOffset(4,324),UDim2.new(1,-8,0,38),options.open)
        button(parent,"ResetGiftHistory","Xóa Gifts / History",UDim2.fromOffset(4,370),UDim2.new(1,-8,0,34),options.reset)
        local rows=options.received:pending()
        text(parent,"PendingCount",#rows.." quà chưa nhận",UDim2.fromOffset(4,416),UDim2.new(1,-8,0,28),13)
        for i,row in ipairs(rows)do
            if i>20 then break end
            local card=make("Frame",parent,{Name="ReceivedGift_"..row.uid,Position=UDim2.fromOffset(4,770+(i-1)*112),Size=UDim2.new(1,-8,0,104),BackgroundColor3=options.colors.surface,BorderSizePixel=0})
            card:SetAttribute("SenderUserId",row.userId);card:SetAttribute("Quantity",row.quantity)
            make("ImageLabel",card,{Name="SenderAvatar",Image="rbxthumb://type=AvatarHeadShot&id="..row.userId.."&w=150&h=150",Position=UDim2.fromOffset(5,5),Size=UDim2.fromOffset(42,42),BackgroundTransparency=1})
            text(card,"SenderName","@"..row.username.."\n"..(Catalog.byId[tostring(row.itemId)]and Catalog.byId[tostring(row.itemId)].name or "Chromatic Gacha Box x"..row.quantity),UDim2.fromOffset(54,2),UDim2.new(1,-62,0,50),12)
            button(card,"ClaimReceivedGift",options.received.busy[row.uid]and "Đang nhận…"or "Nhận quà",UDim2.fromOffset(6,58),UDim2.new(1,-12,0,38),function()
                local ok,why=options.received:claim(row.uid);if not ok then options.tell(why)end
            end,options.colors.green)
        end
        local y=778+math.min(#rows,20)*112
        if #rows>20 then text(parent,"MorePending","Mở Gifts để xem tất cả "..#rows.." quà.",UDim2.fromOffset(4,y),UDim2.new(1,-8,0,28),12);y+=32 end
        text(parent,"SentHistoryTitle","Đã gửi · lịch sử script",UDim2.fromOffset(4,y),UDim2.new(1,-8,0,28),13)
        for i,gift in ipairs(options.state.gifts or {})do
            text(parent,"SentGift"..i,"→ @"..gift.recipient.." · "..gift.name,UDim2.fromOffset(4,y+32+(i-1)*44),UDim2.new(1,-8,0,40),11,true)
        end
    end
    function self:close()self.closed=true;self.generation+=1 end
    return self
end
return GivePanel
