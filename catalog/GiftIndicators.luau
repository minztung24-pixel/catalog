-- Project local pending gifts into the native Shop's existing count binding.
-- Keep the latest external count separately and restore it when Catalog closes.
local Indicators={}
function Indicators.caption(count)return count>=100 and "99+"or tostring(count)end
function Indicators.total(native,code,localCount,hidden)
    return math.max(0,(tonumber(native)or 0)+(tonumber(code)or 0)-(hidden or 0))+(localCount or 0)
end
function Indicators.new(player,state,received,history)
    local self={base=player:GetAttribute("GiftCount"),writing=false}
    self.connection=player:GetAttributeChangedSignal("GiftCount"):Connect(function()
        local value=player:GetAttribute("GiftCount");if value~=self.written then self.base=value end
    end)
    function self:refresh()
        if self.closed then return end
        local hidden=0
        if history and history.hiddenPendingCount then hidden=history:hiddenPendingCount()end
        local code=tonumber(player:GetAttribute("CodeGiftCount"))or 0
        local count=Indicators.total(self.base,code,#received:pending(),hidden)
        self.count=count
        local value=count-code
        if player:GetAttribute("GiftCount")~=value then
            self.written=value;self.writing=true;player:SetAttribute("GiftCount",value);self.writing=false
        end
    end
    function self:close()
        if self.closed then return end
        self.closed=true;self.connection:Disconnect()
        player:SetAttribute("GiftCount",self.base)
    end
    self:refresh()
    return self
end
return Indicators
