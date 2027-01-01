local CloneChat = require(script.Parent.CloneChat)
local TargetChat={}
function TargetChat.escape(text)
    return text:gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('"','&quot;')
end
function TargetChat.new(player,api)
    api=api or {}
    local players=api.players or game:GetService('Players')
    local input=api.input or game:GetService('UserInputService')
    local self={last=-math.huge,token=0,bubbles={}}
    local function display(actor,text)
        if api.display then return api.display(actor,text)end
        local target=actor.player
        local head=assert(actor.model:FindFirstChild('Head')or actor.model:FindFirstChild('HumanoidRootPart'),'Chờ nhân vật đối phương tải xong')
        local channel=game:GetService('TextChatService').TextChannels:FindFirstChild('RBXGeneral')
        assert(channel,'Chưa có kênh chat Here')
        channel:DisplaySystemMessage('<font color="#FF5252">'..TargetChat.escape(target.DisplayName)..':</font> '..TargetChat.escape(text),'BloxCatalogLocalPreview')
        local old=self.bubbles[target.UserId];if old then old:Destroy()end
        local bubble=Instance.new('BillboardGui');bubble.Name='CatalogLocalChatBubble';bubble:SetAttribute('BloxCatalogOwned',true)
        bubble.Adornee=head;bubble.AlwaysOnTop=true;bubble.MaxDistance=100
        local length=utf8.len(text)or #text
        bubble.Size=UDim2.fromOffset(math.clamp(length*7+24,70,260),math.clamp(math.ceil(length/32)*20+14,34,154))
        bubble.StudsOffsetWorldSpace=Vector3.new(0,head.Size.Y/2+2,0)
        local label=Instance.new('TextLabel');label.Size=UDim2.fromScale(1,1);label.BorderSizePixel=0
        label.BackgroundColor3=Color3.fromRGB(250,250,250);label.TextColor3=Color3.fromRGB(45,45,45)
        label.TextSize=14;label.Font=Enum.Font.Gotham;label.TextWrapped=true;label.RichText=false;label.Text=text;label.Parent=bubble
        local corner=Instance.new('UICorner');corner.CornerRadius=UDim.new(0,12);corner.Parent=label
        bubble.Parent=player:FindFirstChildOfClass('PlayerGui');self.bubbles[target.UserId]=bubble
        task.delay(6,function()if self.bubbles[target.UserId]==bubble then self.bubbles[target.UserId]=nil end;bubble:Destroy()end)
    end
    self.sequence=CloneChat.new({http=api.http or game.HttpService,read=api.read or readfile,write=api.write or writefile,
        path=api.path or 'BloxCatalog_LocalChat_'..game.GameId..'_'..player.UserId..'.json',display=display})
    function self:select(userId)
        local target=players:GetPlayerByUserId(userId)
        assert(target and target~=player,'Chọn một người chơi khác')
        self.targetId=target.UserId;return target
    end
    function self:target()return self.targetId and players:GetPlayerByUserId(self.targetId)end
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
        for _,bubble in pairs(self.bubbles)do bubble:Destroy()end;table.clear(self.bubbles)
    end
    return self
end
return TargetChat
