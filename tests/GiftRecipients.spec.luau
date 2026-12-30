return function(Recipients,Session)
    local state={giftRecipients={},items={},balance={robux=0}}
    local identity={userId=123,username="Sender_123",displayName="Sender"}
    local list=Instance.new("Frame");local mode,query,token="Server","",{}
    local additions,clears,changes=0,0,0
    local manager=Recipients.new(Instance.new("Folder"),state,{onChange=function()changes+=1 end,view=function()
        return {list=list,category=mode,query=query,token=token,clear=function()clears+=1 end,add=function(entry,friend)
            additions+=1
            local row=Instance.new("Frame");row.Name=(entry.username..":"..entry.displayName):lower()
            local button=Instance.new("TextButton",row);button.Name="TextButton"
            local gift=Instance.new("Frame",button);gift.Name="Gift"
            local icon=Instance.new("ImageLabel",gift);icon.Name="Friends";icon.Visible=friend
            row.Parent=list;return row
        end}
    end})
    assert(not manager:set(nil,"server",true))
    assert(manager:set(identity,"server",true));local row=manager.owned[123]
    assert(row and row.Visible and not row.TextButton.Gift.Friends.Visible)
    manager:refresh();assert(additions==1,"Refresh cannot duplicate native rows")
    list:ClearAllChildren();mode="Global";token={};manager:refresh()
    assert(not manager.owned[123],"Join Server alone cannot leak into Global")
    assert(manager:set(identity,"global",true));row=manager.owned[123]
    assert(row.Visible and row.TextButton.Gift.Friends.Visible,"Global uses the native Friends badge")
    query="sENder";manager:refresh();assert(row.Visible)
    query="[missing%";manager:refresh();assert(not row.Visible,"Search uses literal matching")
    query="";manager:refresh();assert(row.Visible)
    query="hidden by search";manager:refresh();assert(not row.Visible)
    assert(manager:set(identity,"global",false));assert(not row.Visible and clears==1,"Turning Global off must clear a selected recipient even when search already hid the row")
    query=""
    row.Visible=true;manager:refresh();assert(not row.Visible,"Native refresh cannot retain an off entry")
    assert(manager:set(identity,"global",true));assert(row.Visible and additions==2)
    local saved=Session.snapshot(state,{})
    local restored={items={},balance={}};Session.restore(saved,restored,{},{} )
    assert(restored.giftRecipients[1].server and restored.giftRecipients[1].global)
    assert(manager:set(identity,"server",false));assert(manager:get(identity).global)
    assert(manager:set(identity,"global",false));assert(not manager:get(identity))
    local bad=Recipients.clean({{userId=0,username="Bad",displayName="Bad",server=true},{userId=123,username="../bad",displayName="Bad",global=true}})
    assert(#bad==0 and changes>=6)
    manager:close();list:Destroy()
    return true
end
