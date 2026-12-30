return function(GivePanel)
    local parent=Instance.new("Frame")
    local callbacks,notices={},{}
    local resolves,activations,created=0,0,0
    local panel
    local function make(class,host,props)
        local node=Instance.new(class)
        for key,value in pairs(props)do node[key]=value end
        node.Parent=host;return node
    end
    local function label(host,name,value)
        return make("TextLabel",host,{Name=name,Text=value})
    end
    local function render()
        parent:ClearAllChildren();table.clear(callbacks);panel:render(parent)
    end
    panel=GivePanel.new({state={gifts={}},colors={edge=Color3.new(),green=Color3.new(),surface=Color3.new()},
        make=make,text=label,
        button=function(host,name,value,position,size,callback)
            callbacks[name]=callback
            return make("TextButton",host,{Name=name,Text=value})
        end,
        box=function(host,name)return make("TextBox",host,{Name=name,Text=""})end,
        tell=function(message)table.insert(notices,message)end,render=render,open=function()end,reset=function()end,
        activate=function()activations+=1;return true end,
        resolve=function(name)
            resolves+=1;task.wait(.03)
            return {userId=123,username="Sender_123",displayName="Sender"}
        end,
        received={pending=function()return {}end,add=function(_,identity,quantity)
            assert(identity and identity.username=="Sender_123"and quantity==3)
            created+=1;return true
        end}})
    render()
    parent.GiveSender.Text="sender_123";task.wait()
    callbacks.ResolveGiveSender()
    assert(panel.resolving and parent.ResolveGiveSender.Text=="Đang tìm…")
    task.wait(.08)
    assert(panel.identity and panel.identity.userId==123 and resolves==1)
    task.wait()
    assert(panel.identity,"Canonical text assigned during render must not invalidate verification")
    callbacks.GiveQuantity3();task.wait()
    assert(panel.identity and panel.quantity==3,"Quantity render must preserve verified sender")
    callbacks.CreateReceivedGift()
    assert(created==1 and activations==2)
    local old=parent.GiveSender
    render();old.Text="stale_name";task.wait()
    assert(panel.identity and panel.username=="Sender_123","Destroyed textbox events must not overwrite current form")
    parent.GiveSender.Text="Another_User";task.wait()
    assert(not panel.identity)
    callbacks.ResolveGiveSender()
    parent.GiveSender.Text="Changed_User";task.wait(.08)
    assert(not panel.identity,"An outdated async lookup cannot verify a newly edited name")
    panel:close();parent:Destroy()
    return true
end
