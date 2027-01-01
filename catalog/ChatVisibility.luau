local ChatVisibility={}
local function inWindow(node)
    local parent=node.Parent
    while parent do
        if parent.Name=="chatWindow"then return true end
        if parent.Name=="ExperienceChat"then break end
        parent=parent.Parent
    end
    return false
end
local function bubbleOwner(node)
    local list=node.Parent
    local billboard=list and list.Name=="BubbleChatList"and list.Parent
    if billboard and billboard:IsA("BillboardGui")and billboard.Parent and billboard.Parent.Name=="bubbleChat"then
        return tonumber(billboard.Name:match("^BubbleChat_(%d+)$"))
    end
end
local function hasLocalBubble(billboard)
    local list=billboard:FindFirstChild("BubbleChatList")
    if not list then return false end
    for _,node in ipairs(list:GetChildren())do
        if node:IsA("GuiObject")and node.Name:match("^Bubble0%-{%x[%x%-]*}$")then return true end
    end
    return false
end
function ChatVisibility.sender(node)
    if node:IsA("BillboardGui")and node.Parent and node.Parent.Name=="bubbleChat"then
        return tonumber(node.Name:match("^BubbleChat_(%d+)$")),"Enabled"
    end
    if node:IsA("GuiObject")then
        local owner=bubbleOwner(node)
        if owner then
            return node.Name:match("^Bubble0%-{%x[%x%-]*}$")and 0 or owner,"Visible"
        end
    end
    if node:IsA("GuiObject")and node.Parent and node.Parent.Name=="scrollView"and inWindow(node)then
        return tonumber(node.Name:match("^(%d+)%-{%x[%x%-]*}$")),"Visible"
    end
end
function ChatVisibility.new(player,core)
    core=core or game:GetService("CoreGui")
    local self={enabled=false,records={},roots={},removing={},localBubbles={},hiddenCount=0}
    local function activeLocalBubble(userId)
        local messages=self.localBubbles[userId]
        if not messages then return false end
        local now=os.clock()
        for _,expires in pairs(messages)do if expires>now then return true end end
        return false
    end
    local function restore(node,record)
        if record.hidden then
            record.hidden=false;self.hiddenCount-=1
            if node.Parent then node[record.property]=record.baseline end
        end
    end
    local function sync(node,record)
        local id,property=ChatVisibility.sender(node)
        local hide=self.enabled and id and id>0 and id~=player.UserId
        if hide and property=="Enabled"and(hasLocalBubble(node)or activeLocalBubble(id))then hide=false end
        if hide then
            record.property=property
            if not record.hidden then record.baseline=node[property];record.hidden=true;self.hiddenCount+=1 end
            if node[property]then node[property]=false end
        else restore(node,record)end
    end
    local function observe(node)
        if self.records[node]then return end
        local _,property=ChatVisibility.sender(node)
        if not property then return end
        local record={property=property};self.records[node]=record
        record.changed=node:GetPropertyChangedSignal(property):Connect(function()sync(node,record)end)
        record.name=node:GetPropertyChangedSignal("Name"):Connect(function()sync(node,record)end)
        record.removed=node.Destroying:Connect(function()
            if record.hidden then self.hiddenCount-=1 end
            self.records[node]=nil;record.changed:Disconnect();record.name:Disconnect();record.removed:Disconnect()
        end)
        sync(node,record)
    end
    local function attach(root)
        if root.Name~="ExperienceChat"or self.roots[root]then return end
        self.roots[root]=root.DescendantAdded:Connect(function(node)
            observe(node)
            self.dirty=true
            task.defer(function()if not self.closed and node.Parent then observe(node)end end)
        end)
        self.removing[root]=root.DescendantRemoving:Connect(function()self.dirty=true end)
        for _,node in ipairs(root:GetDescendants())do observe(node)end
    end
    self.added=core.ChildAdded:Connect(attach)
    for _,root in ipairs(core:GetChildren())do attach(root)end
    function self:setEnabled(value)
        assert(not self.closed,"Chat visibility closed")
        self.enabled=value==true;self.dirty=true
        return self.enabled
    end
    function self:allowLocalBubble(userId,messageId,duration)
        if self.closed or self.closing or type(userId)~="number"or type(messageId)~="string"
            or not messageId:match("^0%-{%x[%x%-]*}$")then return false end
        local messages=self.localBubbles[userId]or {};self.localBubbles[userId]=messages
        messages[messageId]=os.clock()+math.max(0,duration or 15)
        self.dirty=true;return true
    end
    local function finish()
        if self.closed then return end
        self.enabled=false
        for node,record in pairs(self.records)do
            record.changed:Disconnect();record.name:Disconnect();record.removed:Disconnect();restore(node,record)
        end
        for _,connection in pairs(self.roots)do connection:Disconnect()end
        for _,connection in pairs(self.removing)do connection:Disconnect()end
        self.added:Disconnect();table.clear(self.records);table.clear(self.roots);table.clear(self.removing);table.clear(self.localBubbles);self.closed=true
    end
    function self:close()self.closing=true;self.enabled=false end
    -- Native UI callbacks run with game identity. Keep CoreGui access in the
    -- script-created worker; toggles and cleanup only queue a state change.
    task.spawn(function()
        while not self.closed do
            local now=os.clock()
            for userId,messages in pairs(self.localBubbles)do
                for id,expires in pairs(messages)do if expires<=now then messages[id]=nil;self.dirty=true end end
                if not next(messages)then self.localBubbles[userId]=nil end
            end
            if self.closing then finish()
            elseif self.dirty then
                self.dirty=false
                for node,record in pairs(self.records)do sync(node,record)end
            end
            task.wait()
        end
    end)
    return self
end
return ChatVisibility
