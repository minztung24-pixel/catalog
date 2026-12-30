local ReceivedGifts = require(script.Parent.ReceivedGifts)
local GiftRecipients = require(script.Parent.GiftRecipients)
local Session={}
local function integer(value,max)return type(value)=="number"and value==value and value>=0 and value<=max and value%1==0 end
function Session.snapshot(state,flags)
    local data={version=1,giftRecipients=GiftRecipients.clean(state.giftRecipients),items={},balance=table.clone(state.balance),flags=table.clone(flags),held=nil,rollOdds=state.rollOdds,
        rollProgress=state.rollProgress and {rolls=state.rollProgress.rolls},gifts={},receivedGifts=ReceivedGifts.clean(state.receivedGifts),
        hiddenGiftEntries=ReceivedGifts.cleanHidden(state.hiddenGiftEntries)}
    for i,gift in ipairs(state.gifts or {})do
        if i>50 then break end
        table.insert(data.gifts,{id=gift.id,name=gift.name,recipient=gift.recipient,uid=gift.uid,sentAt=gift.sentAt,cost=gift.cost})
    end
    if state.allShop then data.allShop={enabled=state.allShop.enabled,added=table.clone(state.allShop.added)}end
    for id,row in pairs(state.items)do
        local tool=row.tool or row.nativeTool
        data.items[id]={count=row.count,hotbar=tool~=nil and tool.Parent~=nil,equipped=row.equipped==true,
            unlockAll=row.unlockAll==true,skin=tool and tool:GetAttribute("BloxCatalogSkinItemId")or row.skinId,
            variant=tool and (tool:GetAttribute("BloxCatalogDarkBladeStage")==3 and "V3"or tool:GetAttribute("BloxCatalogDarkBladeStage")==2 and "V2"or tool:GetAttribute("DragonType"))or row.variant}
        if tool and tool.Parent and tool.Parent:FindFirstChildOfClass("Humanoid")then data.held=id end
    end
    return data
end
function Session.restore(data,state,catalog,flags)
    if type(data)~="table"or data.version~=1 then return {} end
    state.giftRecipients=GiftRecipients.clean(data.giftRecipients)
    state.receivedGifts=ReceivedGifts.clean(data.receivedGifts)
    state.hiddenGiftEntries=ReceivedGifts.cleanHidden(data.hiddenGiftEntries)
    if type(data.gifts)=="table"then
        state.gifts={};local seen={}
        for i,gift in ipairs(data.gifts)do
            if i>50 then break end
            if type(gift)=="table"and type(gift.id)=="string"and gift.id:match("^%d+$")
                and type(gift.name)=="string"and #gift.name<=200 and type(gift.recipient)=="string"
                and #gift.recipient>=3 and #gift.recipient<=20 and gift.recipient:match("^[A-Za-z0-9_]+$")
                and type(gift.uid)=="string"and #gift.uid>0 and #gift.uid<=64 and gift.uid:match("^[%w_%-]+$")and not seen[gift.uid]
                and integer(gift.sentAt,4102444800)and gift.sentAt>0 and integer(gift.cost,9007199254740991)then
                seen[gift.uid]=true;table.insert(state.gifts,{id=gift.id,name=gift.name,recipient=gift.recipient,
                    uid=gift.uid,sentAt=gift.sentAt,cost=gift.cost})
            end
        end
    end
    if type(data.rollProgress)=="table"and integer(data.rollProgress.rolls,9007199254740981)then state.rollProgress={rolls=data.rollProgress.rolls}end
    if type(data.rollOdds)=="table"and #data.rollOdds<=100 then
        local rows,total,seen={},0,{}
        for _,row in ipairs(data.rollOdds)do
            local item=type(row)=="table"and catalog[row.id]
            local value=type(row)=="table"and row.weight
            if not item or not (item.category=="Fruits"or item.isPhysicalFruit)or seen[row.id]
                or type(value)~="number"or value~=value or value<0 or value>100 then rows={};total=0;break end
            seen[row.id]=true;total+=value;table.insert(rows,{id=row.id,weight=value})
        end
        if #rows>0 and math.abs(total-100)<.001 then state.rollOdds=rows end
    end
    local pending={}
    if type(data.items)=="table"then for id,saved in pairs(data.items)do
        local item=type(id)=="string"and catalog[id]
        if item and type(saved)=="table"and integer(saved.count,9007199254740991)and saved.count>0 then
            state.items[id]={item=item,count=saved.count,unlockAll=saved.unlockAll==true}
            if saved.hotbar or saved.equipped then
                table.insert(pending,{item=item,variant=(saved.variant=="V2"or saved.variant=="V3"or saved.variant=="East"or saved.variant=="West"or saved.variant=="North")and saved.variant or nil,
                    skin=type(saved.skin)=="string"and catalog[saved.skin]or nil,held=data.held==id})
            end
        end
    end end
    if type(data.balance)=="table"and integer(data.balance.robux,9007199254740991)then
        state.balance={robux=data.balance.robux,applied=data.balance.applied==true,plusDiscount=data.balance.plusDiscount==true}
    end
    if type(data.flags)=="table"then for key in pairs(flags)do if type(data.flags[key])=="boolean"then flags[key]=data.flags[key]end end end
    if state.allShop and type(data.allShop)=="table"and type(data.allShop.added)=="table"then
        for id,added in pairs(data.allShop.added)do if added==true and state.items[id]then state.allShop.added[id]=true end end
        state.allShop.enabled=data.allShop.enabled==true and next(state.allShop.added)~=nil
    end
    table.sort(pending,function(a,b)if a.held~=b.held then return not a.held end;return a.item.id<b.item.id end)
    return pending
end
function Session.new(api)
    local file="BloxCatalog_Session_"..api.gameId.."_"..api.userId..".json"
    local self={};local last
    local function decode(raw)
        if type(raw)~="string"or #raw>1024*1024 then return end
        local ok,data=pcall(api.http.JSONDecode,api.http,raw)
        if ok and type(data)=="table"and data.version==1 then return data end
    end
    function self:load()
        if type(api.readfile)=="function"then for _,path in ipairs({file,file..".backup"})do
            local ok,raw=pcall(api.readfile,path);local data=ok and decode(raw)
            if data then last=raw;return data end
        end end
        return decode(api.env.__BloxCatalogSession)
    end
    function self:save(data)
        local raw=api.http:JSONEncode(data)
        if raw==last then return true end
        api.env.__BloxCatalogSession=raw
        if type(api.writefile)=="function"then
            if last then local ok,why=pcall(api.writefile,file..".backup",last);if not ok then return false,why end end
            local ok,why=pcall(api.writefile,file,raw);if not ok then return false,why end
        end
        last=raw;return true
    end
    return self
end
return Session
