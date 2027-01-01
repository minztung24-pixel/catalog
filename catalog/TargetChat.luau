local CloneChat = require(script.Parent.CloneChat)
local TargetChat={}
function TargetChat.escape(text)
    return text:gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('"','&quot;')
end
function TargetChat.new(player,api)
    api=api or {}
    local players=api.players or game:GetService('Players')
    local input=api.input or game:GetService('UserInputService')
    local self={last=-math.huge,token=0,nativeIds={},pendingDisplays=setmetatable({},{__mode='k'})}
    local service=api.display and nil or game:GetService('TextChatService')
    if service then
        self.displayed=service.BubbleDisplayed:Connect(function(adornee,message)
            local pending=self.pendingDisplays[adornee]
            while pending and pending[1]and pending[1].expires<=os.clock()do table.remove(pending,1)end
            local request=pending and table.remove(pending,1)
            if request then
                local id='Bubble'..message.MessageId;self.nativeIds[id]=true
                local config=service:FindFirstChildOfClass('BubbleChatConfiguration')
                if api.visibility then api.visibility:allowLocalBubble(request.userId,message.MessageId,config and config.BubbleDuration or 15)end
                task.delay((config and config.BubbleDuration or 15)+2,function()self.nativeIds[id]=nil end)
            end
        end)
        task.spawn(function()
            repeat task.wait(.1)until self.closed
            local root=game:GetService('CoreGui'):FindFirstChild('ExperienceChat')
            if root then for _,node in ipairs(root:GetDescendants())do
                if self.nativeIds[node.Name]and node:IsA('GuiObject')and node.Parent.Name=='BubbleChatList'then node.Visible=false end
            end end
        end)
    end
    local function display(actor,text)
        if api.display then return api.display(actor,text)end
        local target=actor.player
        assert(actor.model:FindFirstChild('Head'),'Chờ nhân vật đối phương tải xong')
        local channel=game:GetService('TextChatService').TextChannels:FindFirstChild('RBXGeneral')
        assert(channel,'Chưa có kênh chat Here')
        local pending=self.pendingDisplays[actor.model]or {};self.pendingDisplays[actor.model]=pending
        local request={userId=target.UserId,expires=os.clock()+2};table.insert(pending,request)
        local function removePending()
            for index,value in ipairs(pending)do if value==request then table.remove(pending,index);break end end
        end
        local ok,why=pcall(service.DisplayBubble,service,actor.model,text)
        if not ok then removePending();error(why)end
        task.delay(2,removePending)
        channel:DisplaySystemMessage('<font color="#FF5252">'..TargetChat.escape(target.DisplayName)..':</font> '..TargetChat.escape(text),'BloxCatalogLocalPreview')
    end
    self.sequence=CloneChat.new({http=api.http or game.HttpService,read=api.read or readfile,write=api.write or writefile,
        path=api.path or 'BloxCatalog_LocalChat_'..game.GameId..'_'..player.UserId..'.json',display=display})
    function self:select(userId)
        local target=players:GetPlayerByUserId(userId)
        assert(target and target~=player,'Chọn một người chơi khác')
        self.targetId=target.UserId;return target
    end
    function self:nearest()
        local character=player.Character
        local origin=character and character:FindFirstChild('HumanoidRootPart')
        if not origin then return nil end
        local nearest,distance
        for _,candidate in ipairs(players:GetPlayers())do if candidate~=player then
            local model=candidate.Character
            local root=model and model.Parent and model:FindFirstChild('HumanoidRootPart')
            local humanoid=model and model:FindFirstChildOfClass('Humanoid')
            if root and(not humanoid or humanoid.Health>0)then
                local delta=(root.Position-origin.Position).Magnitude
                if not distance or delta<distance or delta==distance and candidate.UserId<nearest.UserId then nearest,distance=candidate,delta end
            end
        end end
        return nearest
    end
    function self:target()
        if self.autoNearest then return self:nearest()end
        return self.targetId and players:GetPlayerByUserId(self.targetId)
    end
    local function actor()
        if self.closed then return nil end
        local target=self:target()
        if not(target and target.Character and target.Character.Parent)then return nil end
        return {model=target.Character,player=target}
    end
    function self:manual(text)
        local target=actor();if not target then return false,'Chọn đối phương đang có trong server trước' end
        return self.sequence:say(target,text)
    end
    function self:save(text)
        local ok,why=self.sequence:save(text)
        if ok then self.finished=false;self.last=-math.huge;if self.onChanged then self.onChanged()end end
        return ok,why
    end
    function self:reset()return self:save(table.concat(self.sequence.lines,'\n'))end
    function self:next()
        local target=actor();if not target then return false,'Chọn đối phương đang có trong server trước'end
        if #self.sequence.lines==0 then return false,'Lưu danh sách câu chat trước'end
        if self.finished and not self.loop then return false,'Đã hết danh sách; bấm Reset về câu 1'end
        local now=(api.clock or os.clock)();if now-self.last<.3 then return false,'Chờ một chút'end
        self.token+=1
        local index=self.sequence.nextIndex
        local ok,why=self.sequence:afterTrade(target,self.token)
        if ok then
            self.last=now;self.finished=index==#self.sequence.lines and not self.loop
            if self.onChanged then self.onChanged()end
        end
        return ok,why
    end
    if api.bindInput~=false then
        self.key=input.InputBegan:Connect(function(key,processed)
            if self.hotkeyEnabled==false or processed or input:GetFocusedTextBox()or key.KeyCode~=Enum.KeyCode.L then return end
            local ok,why=self:next()
            if api.notify then api.notify(ok and 'Đã hiện câu chat tiếp theo · chỉ máy bạn'or why)end
        end)
    end
    function self:close()
        self.closed=true;if self.key then self.key:Disconnect()end
        if self.displayed then self.displayed:Disconnect()end
        table.clear(self.pendingDisplays)
    end
    return self
end
return TargetChat
