local Recipients={}
function Recipients.clean(rows)
    local result,seen={},{}
    for _,row in ipairs(type(rows)=="table"and rows or {})do
        if #result>=100 then break end
        if type(row)=="table"and type(row.userId)=="number"and row.userId%1==0 and row.userId>0 and row.userId<=9007199254740991
            and type(row.username)=="string"and #row.username>=3 and #row.username<=20 and row.username:match("^[A-Za-z0-9_]+$")
            and type(row.displayName)=="string"and #row.displayName<=240 and not row.displayName:find("%c")and not seen[row.userId]
            and(row.server==true or row.global==true)then
            seen[row.userId]=true
            table.insert(result,{userId=row.userId,username=row.username,displayName=row.displayName,server=row.server==true,global=row.global==true})
        end
    end
    return result
end
function Recipients.matches(identity,query)
    query=(query or ""):lower():gsub("%s","")
    return query==""or identity.username:lower():find(query,1,true)~=nil or identity.displayName:lower():find(query,1,true)~=nil
end
local function upvalues(fn)
    if type(debug.getupvalues)~="function"then return {}end
    local ok,values=pcall(debug.getupvalues,fn);return ok and values or {}
end
local function constructor(fn)
    if type(fn)~="function"or type(debug.getconstants)~="function"then return false end
    local ok,values=pcall(debug.getconstants,fn);if not ok then return false end
    local found={};for _,value in pairs(values)do if type(value)=="string"then found[value]=true end end
    return found.Thumbnail and found.Friends and found.Username and found.IsFriend
end
function Recipients.native(gui,present)
    local screen=gui:FindFirstChild("GiftWindow");if not screen or not screen.Enabled then return end
    local window=screen:FindFirstChild("Window");local content=window and window:FindFirstChild("Content")
    local nav=content and content:FindFirstChild("Navigation");local list=content and content:FindFirstChild("PlayerList")
    local search=nav and nav:FindFirstChild("SearchFrame");search=search and search:FindFirstChild("TextBox")
    if not list or not search or type(getconnections)~="function"then return end
    local category
    local server=nav:FindFirstChild("ServerButton")
    if server then for _,connection in ipairs(getconnections(server.Activated))do
        if connection.Function then for _,value in pairs(upvalues(connection.Function))do
            if value=="Server"or value=="Global"then category=value end
        end end
    end end
    if not category then return end
    local add
    for _,connection in ipairs(getconnections(search:GetPropertyChangedSignal("Text")))do
        if connection.Function then for _,value in pairs(upvalues(connection.Function))do if constructor(value)then add=value;break end end end
        if add then break end
    end
    if not add then return end
    return {list=list,category=category,query=search.Text,token=add,add=function(identity,isFriend)
        present(add,{UserId=identity.userId,Name=identity.username,DisplayName=identity.displayName,IsFriend=isFriend})
        return list:FindFirstChild((identity.username..":"..identity.displayName):lower())
    end,clear=function(row)
        local context=window:FindFirstChild("Context",true)
        if context and context.Text:find("Gifting ["..(row:GetAttribute("Username")or "").."]",1,true)then
            for _,connection in ipairs(getconnections(row.TextButton.Activated))do
                if connection.Function and connection.Enabled~=false then present(connection.Function);break end
            end
        end
    end}
end
function Recipients.new(gui,state,options)
    options=options or {};state.giftRecipients=Recipients.clean(state.giftRecipients)
    local self={owned={},closed=false}
    function self:get(identity)
        if identity then for _,row in ipairs(state.giftRecipients)do if row.userId==identity.userId then return row end end end
    end
    function self:set(identity,scope,enabled)
        if scope~="server"and scope~="global"then return false,"Chế độ danh sách không hợp lệ."end
        local checked=Recipients.clean({type(identity)=="table"and{userId=identity.userId,username=identity.username,displayName=identity.displayName,server=true}or false})[1]
        if not checked then return false,"Xác minh username trước khi thêm người vào danh sách."end
        local row=self:get(identity)
        if not row then
            if #state.giftRecipients>=100 then return false,"Danh sách đã đủ 100 người."end
            row=checked;row.server=false;table.insert(state.giftRecipients,row)
        end
        row.username=checked.username;row.displayName=checked.displayName;row[scope]=enabled==true
        state.giftRecipients=Recipients.clean(state.giftRecipients)
        self:refresh();if options.onChange then options.onChange()end
        return true
    end
    function self:refresh()
        if self.closed then return end
        local view=options.view and options.view()or Recipients.native(gui,options.present or function(fn,...)return fn(...)end)
        if not view then return end
        if self.token~=view.token then
            for _,row in pairs(self.owned)do row:SetAttribute("BloxCatalogGiftRecipient",nil);row:SetAttribute("Username",nil)end
            self.token=view.token;table.clear(self.owned)
        end
        for _,entry in ipairs(state.giftRecipients)do
            local enabled=view.category=="Server"and entry.server or view.category=="Global"and entry.global
            local row=self.owned[entry.userId]
            local key=(entry.username..":"..entry.displayName):lower()
            if enabled and(not row or not row.Parent)then
                -- Existing real rows remain under the native controller's ownership.
                local existing=view.list:FindFirstChild(key)
                if not existing then
                    row=view.add(entry,view.category=="Global"and entry.global)
                    if row then
                        row:SetAttribute("BloxCatalogGiftRecipient",true);row:SetAttribute("Username",entry.username)
                        self.owned[entry.userId]=row
                    end
                end
            end
        end
        for id,row in pairs(self.owned)do
            if row.Parent~=view.list then self.owned[id]=nil
            else
                local entry=self:get({userId=id})
                local enabled=entry and(view.category=="Server"and entry.server or view.category=="Global"and entry.global)
                if not enabled and view.clear then view.clear(row)end
                row.Visible=enabled==true and Recipients.matches(entry,view.query)
                local gift=row:FindFirstChild("Gift",true);local friend=gift and gift:FindFirstChild("Friends")
                if friend then friend.Visible=view.category=="Global"and enabled==true end
            end
        end
    end
    local elapsed=0
    self.connection=game:GetService("RunService").PreRender:Connect(function(dt)
        elapsed+=dt;if elapsed>=.1 then elapsed=0;self:refresh()end
    end)
    function self:close()
        if self.closed then return end;self.closed=true;self.connection:Disconnect()
        if next(self.owned)and options.closeWindow then pcall(options.closeWindow)end
        for _,row in pairs(self.owned)do if row.Parent then row:Destroy()end end
        table.clear(self.owned)
    end
    return self
end
return Recipients
