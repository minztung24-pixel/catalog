return function(Shop,Inventory,Session)
    local state=Inventory.new();Inventory.setBalance(state,"1000")
    local item={id="399",name="Permanent Dragon",category="Permanent"}
    assert(Inventory.buyGift(state,item,"Bot_123",100))
    local gift=state.gifts[1]
    assert(gift.uid and gift.sentAt and gift.cost==100 and state.balance.robux==900)
    local player={UserId=123,Name="Own_User"}
    local original={{UID="real",ItemId=399,SentAt=1,ClaimedAt=1}}
    local rows=Shop.historyRows(state.gifts,original,player,{Bot_123=456})
    assert(#rows==2 and #original==1 and rows[2]==original[1],"Restore Shop sends alongside unchanged native history")
    assert(rows[1].CatalogOutgoing and rows[1].RecipientName=="Bot_123"and rows[1].RecipientUserId==456)
    assert(Shop.outgoingCaption(rows[1]):find("to @Bot_123",1,true)and not Shop.outgoingCaption(rows[1]):find("sent you",1,true),"Never turn an outgoing recipient into the sender")
    assert(#Shop.historyRows(state.gifts,rows,player)==2,"Refresh deduplicates old generated rows")
    assert(#Shop.historyRows(state.gifts,{{UID="CatalogReceived_old",ClaimedAt=1},{UID="BloxCatalog_old",ClaimedAt=1},original[1]},player)==2,"Drop stale Give records before projecting Shop sends")
    local function element(props)return {props=props}end
    local title=element({Text="@Sender sent you"})
    local stamp=element({Text="Original timestamp"})
    local thumb=element({Image="sender avatar"})
    local labels=element({children={Title=title,Timestamp=stamp}})
    local sender=element({children={Labels=labels,Thumbnail=thumb}})
    local message=element({Text="..."})
    local details=element({children={Sender=sender,Message=message}})
    local react={cloneElement=function(old,changes)local props=table.clone(old.props);for k,v in pairs(changes)do props[k]=v end;return element(props)end}
    local rendered=Shop.outgoingDetails(details,rows[1],react)
    local sent=rendered.props.children.Sender.props.children
    assert(sent.Labels.props.children.Title.props.Text:find("to @Bot_123",1,true))
    assert(sent.Thumbnail.props.Image:find("id=456",1,true))
    assert(sent.Labels.props.children.Timestamp==stamp and rendered.props.children.Message==message,"Retain native date and note styling")
    assert(title.props.Text=="@Sender sent you"and thumb.props.Image=="sender avatar","Do not mutate incoming/native elements")
    local snapshot=Session.snapshot(state,{})
    state.gifts[1].recipient="Changed_123"
    local restored=Inventory.new();Session.restore(snapshot,restored,{}, {})
    assert(#restored.gifts==1 and restored.gifts[1].recipient=="Bot_123"and restored.gifts[1].cost==100)
    table.insert(snapshot.gifts,table.clone(snapshot.gifts[1]))
    table.insert(snapshot.gifts,{id="399",uid="bad",name="Invalid",recipient="<invalid>",sentAt=1,cost=0})
    Session.restore(snapshot,restored,{}, {});assert(#restored.gifts==1,"Reject duplicates and invalid history")
    Inventory.resetGiftHistory(restored)
    assert(#Shop.historyRows(restored.gifts,original,player)==1 and #original==1)
    local empty=Session.snapshot(restored,{})
    Session.restore(empty,state,{}, {});assert(#state.gifts==0,"Reset persists across reload")
    return true
end
