-- Local incoming-gift simulation. Never sends a gift/claim request to the server.
local Catalog = require(script.Parent.Catalog)
local Gifts={PREFIX="CatalogReceived_",MAX_PENDING=1000,MAX_RECORDS=1500}
local products={[1]=1785,[3]=1786,[10]=1787}
function Gifts.item(id)
    local item=Catalog.byId[tostring(id)]
    return item and item.idType=="Redeemable"and(item.category=="Permanent"or item.category=="Premium")and item or nil
end
local function integer(n,max)return type(n)=="number"and n==n and n>=0 and n<=max and n%1==0 end
local function giftNote(value)
    if type(value)~="string"then return ""end
    local ok,cut=pcall(utf8.offset,value,51)
    return ok and(cut and value:sub(1,cut-1)or value)or ""
end
function Gifts.owns(uid)return type(uid)=="string"and uid:sub(1,#Gifts.PREFIX)==Gifts.PREFIX end
function Gifts.cleanHidden(value)
    local result={Gifts={},History={}}
    if type(value)~="table"then return result end
    for category,target in pairs(result)do
        local source=value[category]
        if type(source)=="table"then
            local count=0
            for uid,hidden in pairs(source)do
                if hidden==true and type(uid)=="string"and #uid>0 and #uid<=160 then
                    count+=1;if count>1000 then break end
                    target[uid]=true
                end
            end
        end
    end
    return result
end
function Gifts.clean(rows)
    local result,seen={},{}
    if type(rows)~="table"then return result end
    for i,row in ipairs(rows)do
        if i>Gifts.MAX_RECORDS then break end
        if type(row)=="table"and Gifts.owns(row.uid)and #row.uid<=80 and row.uid:match("^[%w_%-]+$")and not seen[row.uid]
            and(products[row.quantity]==row.itemId or row.quantity==1 and Gifts.item(row.itemId))and integer(row.userId,9007199254740991)and row.userId>0
            and type(row.username)=="string"and #row.username>=3 and #row.username<=20 and row.username:match("^[%w_]+$")
            and integer(row.sentAt,4102444800)and row.sentAt>0
            and (row.claimedAt==nil or integer(row.claimedAt,4102444800)and row.claimedAt>=row.sentAt)then
            seen[row.uid]=true
            table.insert(result,{uid=row.uid,itemId=row.itemId,quantity=row.quantity,userId=row.userId,username=row.username,
                displayName=type(row.displayName)=="string"and row.displayName:sub(1,100)or row.username,
                sentAt=row.sentAt,claimedAt=row.claimedAt,message=giftNote(row.message)})
        end
    end
    return result
end
function Gifts.new(state,options)
    state.receivedGifts=Gifts.clean(state.receivedGifts)
    state.hiddenGiftEntries=Gifts.cleanHidden(state.hiddenGiftEntries)
    local self={busy={},closed=false}
    local function changed(message)
        state.receivedGiftRevision=(state.receivedGiftRevision or 0)+1
        if options.onChange then
            local ok,why=pcall(options.onChange,message)
            if not ok then warn("[Catalog Give] "..tostring(why))end
        end
    end
    function self:pending()
        local rows={};for _,row in ipairs(state.receivedGifts)do if not row.claimedAt then table.insert(rows,row)end end
        return rows
    end
    function self:add(identity,quantity,message,itemId)
        if self.closed then return false,"Give đã đóng."end
        if not products[quantity]then return false,"Chọn x1, x3 hoặc x10."end
        if itemId and(quantity~=1 or not Gifts.item(itemId))then return false,"Chọn quà Permanent / Premium hợp lệ."end
        if #self:pending()>=Gifts.MAX_PENDING then return false,"Nhận bớt quà trước (tối đa 1000 quà chờ)."end
        local row={uid=Gifts.PREFIX..options.guid(),itemId=itemId or products[quantity],quantity=quantity,
            userId=identity and identity.userId,username=identity and identity.username,
            displayName=identity and identity.displayName,sentAt=options.now(),message=giftNote(message)}
        if #Gifts.clean({row})~=1 then return false,"Xác minh tài khoản người gửi trước."end
        table.insert(state.receivedGifts,1,row)
        while #state.receivedGifts>Gifts.MAX_RECORDS do
            for i=#state.receivedGifts,1,-1 do if state.receivedGifts[i].claimedAt then table.remove(state.receivedGifts,i);break end end
        end
        changed("Đã thêm quà x"..quantity.." từ @"..row.username.." · mô phỏng cục bộ.")
        return true,row
    end
    function self:claim(uid)
        if self.closed then return false,"Give đã đóng."end
        local row
        for _,value in ipairs(state.receivedGifts)do if value.uid==uid then row=value;break end end
        if not row or row.claimedAt then return false,"Quà không còn hoặc đã nhận."end
        if next(self.busy)then return false,"Đang nhận quà, vui lòng đợi."end
        self.busy[uid]=true;changed()
        local committed=false
        local grant=products[row.quantity]==row.itemId and options.spin or options.grant
        if type(grant)~="function"then self.busy[uid]=nil;return false,"Chưa kết nối phần nhận vật phẩm."end
        local called,ok,why=pcall(grant,products[row.quantity]==row.itemId and row.quantity or Gifts.item(row.itemId),function()
            -- No yield between inventory award and marking this gift claimed.
            row.claimedAt=math.max(row.sentAt,options.now());committed=true
            state.receivedGiftRevision=(state.receivedGiftRevision or 0)+1
        end)
        self.busy[uid]=nil
        changed(committed and ("Đã nhận quà từ @"..row.username)or "Chưa nhận quà: "..tostring(called and why or ok))
        return committed,not committed and tostring(called and why or ok)or nil
    end
    function self:rows(category,native)
        local rows={}
        local hidden=state.hiddenGiftEntries[category]or {}
        for _,row in ipairs(native or {})do if not hidden[row.UID]and not Gifts.owns(row.UID)then table.insert(rows,row)end end
        for _,row in ipairs(state.receivedGifts)do
            if not hidden[row.uid]and(category=="Gifts"and not row.claimedAt or category=="History"and row.claimedAt)then
                table.insert(rows,{UID=row.uid,ItemId=row.itemId,SenderUserId=row.userId,SenderName=row.username,
                    SentAt=row.sentAt,ClaimedAt=row.claimedAt,IsFailure=false,
                    Message=row.message~=""and row.message or nil})
            end
        end
        table.sort(rows,function(a,b)local x,y=a.ClaimedAt or a.SentAt,b.ClaimedAt or b.SentAt;if x~=y then return x>y end;return a.UID<b.UID end)
        return table.freeze(rows)
    end
    function self:resetHistory()
        state.receivedGifts=self:pending();changed("Đã reset lịch sử Give; giữ quà chưa nhận.")
    end
    function self:clearAll()
        if next(self.busy)then return false,"Đợi nhận quà xong rồi xóa."end
        state.receivedGifts={};changed()
        return true
    end
    function self:close()self.closed=true end
    return self
end
return Gifts
