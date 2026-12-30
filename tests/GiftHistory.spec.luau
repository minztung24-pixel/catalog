return function(Shop,Inventory,Session)
    local state=Inventory.new();Inventory.setBalance(state,"1000")
    local item={id="399",name="Permanent Dragon",category="Permanent"}
    assert(Inventory.buyGift(state,item,"Bot_123",100))
    local gift=state.gifts[1]
    assert(gift.uid and gift.sentAt and gift.cost==100 and state.balance.robux==900)
    local player={UserId=123,Name="Own_User"}
    local original={{UID="real",ItemId=399,SentAt=1,ClaimedAt=1}}
    local rows=Shop.historyRows(state.gifts,original,player)
    assert(#rows==1 and #original==1 and rows[1]==original[1],"Outgoing purchases do not belong in native Claimed Gifts")
    assert(#Shop.historyRows(state.gifts,{{UID="CatalogReceived_old",ClaimedAt=1},{UID="BloxCatalog_old",ClaimedAt=1},original[1]},player)==1,"Drop stale generated rows before projecting current received gifts")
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
