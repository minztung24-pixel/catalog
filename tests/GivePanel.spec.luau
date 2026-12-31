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
    local function label(host,name,value,position,size)
        return make("TextLabel",host,{Name=name,Text=value,Position=position,Size=size})
    end
    local function render()
        parent:ClearAllChildren();table.clear(callbacks);panel:render(parent)
    end
    panel=GivePanel.new({state={gifts={}},colors={edge=Color3.new(),green=Color3.new(),surface=Color3.new()},
        make=make,text=label,
        button=function(host,name,value,position,size,callback)
            callbacks[name]=callback
            return make("TextButton",host,{Name=name,Text=value,Position=position,Size=size})
        end,
        box=function(host,name,placeholder,position,size)return make("TextBox",host,{Name=name,Text="",Position=position,Size=size})end,
        tell=function(message)table.insert(notices,message)end,render=render,open=function()end,reset=function()end,
        activate=function()activations+=1;return true end,
        resolve=function(name)
            resolves+=1;task.wait(.03)
            return {userId=123,username="Sender_123",displayName="Sender"}
        end,
        recipients={get=function()return panel.membership end,set=function(_,identity,scope,on)
            if not identity then return false,"Verify first"end
            panel.membership=panel.membership or {};panel.membership[scope]=on;return true
        end},
        received={busy={},pending=function()return {{uid="a",userId=123,username="Sender",quantity=1},{uid="b",userId=123,username="Sender",quantity=3}}end,add=function(_,identity,quantity)
            assert(identity and identity.username=="Sender_123"and quantity==3)
            created+=1;return true
        end}})
    render()
    assert(parent.Active and parent.ClipsDescendants and parent.GiveItemResults.Active and parent.GiveItemResults.ClipsDescendants)
    assert(parent.JoinGiftServer.Position.Y.Offset>parent.ResolveGiveSender.Position.Y.Offset)
    local controls={parent.OpenReceivedGifts,parent.ResetGiftHistory,parent.PendingCount,parent.GiveItemsTitle,parent.GiveItemSearch,parent.GiveItemResults,parent.CreateReceivedItem,parent.ReceivedGift_a,parent.ReceivedGift_b,parent.SentHistoryTitle}
    for i=2,#controls do assert(controls[i].Position.Y.Offset>=controls[i-1].Position.Y.Offset+controls[i-1].Size.Y.Offset,"Give sections must not overlap")end
    assert(not GivePanel.eligible({idType="Redeemable",name="Ultimate Bundle 2025"})and GivePanel.eligible({idType="Redeemable",name="Permanent Blade"}))
    assert(not GivePanel.eligible({id="236",idType="Redeemable",name="Discounted Permanent Dragon"}),"Internal Dragon upgrade receipt is not a gift choice")
    local first=parent.GiveItemResults:FindFirstChildWhichIsA("TextButton")
    assert(first and first.ItemIcon.Image~=""and first.ItemName.Text~=""and first.Size.Y.Offset==58,"Every gift choice shows its catalog icon and name")
    assert(first.ItemIcon.ImageRectSize.Magnitude>0,"Gift icons preserve the inventory atlas crop")
    callbacks.JoinGiftServer();assert(not panel.membership,"Unverified identity cannot join")
    parent.GiveSender.Text="sender_123";task.wait()
    callbacks.ResolveGiveSender()
    assert(panel.resolving and parent.ResolveGiveSender.Text=="Đang tìm…")
    task.wait(.08)
    assert(panel.identity and panel.identity.userId==123 and resolves==1)
    callbacks.JoinGiftServer();assert(panel.membership.server and not panel.membership.global)
    callbacks.ToggleGiftGlobal();assert(panel.membership.global)
    callbacks.ToggleGiftGlobal();assert(not panel.membership.global)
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
