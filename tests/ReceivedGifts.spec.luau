return function(Gifts,Session,Inventory)
    local state=Inventory.new();local now,sequence=100,0;local notices={}
    local mode="fail";local gifts
    local identity={userId=123,username="Sender_123",displayName="Sender"}
    gifts=Gifts.new(state,{now=function()return now end,guid=function()sequence+=1;return "test-"..sequence end,
        onChange=function(message)table.insert(notices,message or "changed")end,
        spin=function(quantity,commit)
            assert(not gifts:claim(state.receivedGifts[1].uid),"Concurrent claims must be rejected")
            if mode=="fail"then return false,"Models unavailable"end
            if mode=="throw"then error("Spinner failed")end
            assert(quantity==1 or quantity==3 or quantity==10)
            commit()
            if mode=="postCommitError"then error("UI notification failed after grant")end
            return true
        end})
    for _,q in ipairs({0,2,9,11})do assert(not gifts:add(identity,q))end
    assert(not gifts:add({userId=0,username="bad"},1))
    local ok,row=gifts:add(identity,3);assert(ok and row.itemId==1786)
    local native={{UID="real",ItemId=1,SenderUserId=321,SenderName="Real_User",SentAt=10}}
    local rows=gifts:rows("Gifts",native)
    assert(#rows==2 and #native==1 and rows[1].SenderUserId==123 and rows[1].SenderName=="Sender_123")
    assert(not gifts:claim(row.uid)and not row.claimedAt and #gifts:pending()==1)
    mode="throw";assert(not gifts:claim(row.uid)and not row.claimedAt and not next(gifts.busy))
    mode="ok";now=110;assert(gifts:claim(row.uid)and row.claimedAt==110)
    assert(not gifts:claim(row.uid)and #gifts:pending()==0)
    assert(#gifts:rows("History",{})==1 and #gifts:rows("Gifts",{})==0)
    local _,second=gifts:add(identity,10);mode="postCommitError"
    assert(gifts:claim(second.uid)and not gifts:claim(second.uid),"A post-grant UI error must never enable duplicate awards")
    local _,pending=gifts:add(identity,1)
    local snapshot=Session.snapshot(state,{})
    local restored=Inventory.new();Session.restore(snapshot,restored,{}, {})
    assert(#restored.receivedGifts==3 and restored.receivedGifts[1].uid==pending.uid)
    assert(restored.receivedGifts[2].claimedAt==110 and restored.receivedGifts[3].userId==123)
    snapshot.receivedGifts[1].quantity=99
    assert(#Gifts.clean(snapshot.receivedGifts)==2,"Reject malformed saved quantities")
    gifts:resetHistory();assert(#state.receivedGifts==1 and state.receivedGifts[1]==pending)
    assert(not gifts:claim("CatalogReceived_unknown"))
    assert(Gifts.owns("CatalogReceived_unknown")and not Gifts.owns("real"))
    for _=2,50 do assert(gifts:add(identity,1))end
    assert(not gifts:add(identity,1)and #gifts:pending()==50)
    local copy=Gifts.clean(state.receivedGifts);table.insert(copy,copy[1]);assert(#Gifts.clean(copy)==50)
    gifts:close();assert(not gifts:add(identity,1)and not gifts:claim(pending.uid))
    return true
end
