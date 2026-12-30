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
    local ok,row=gifts:add(identity,3,"Enjoy!");assert(ok and row.itemId==1786)
    local native={{UID="real",ItemId=1,SenderUserId=321,SenderName="Real_User",SentAt=10}}
    local rows=gifts:rows("Gifts",native)
    assert(#rows==2 and #native==1 and rows[1].SenderUserId==123 and rows[1].SenderName=="Sender_123")
    assert(rows[1].Message=="Enjoy!"and not rows[1].Message:find("simulation",1,true))
    state.hiddenGiftEntries.Gifts.real=true
    assert(#gifts:rows("Gifts",native)==1 and #native==1)
    state.hiddenGiftEntries.Gifts.real=nil
    assert(not gifts:claim(row.uid)and not row.claimedAt and #gifts:pending()==1)
    mode="throw";assert(not gifts:claim(row.uid)and not row.claimedAt and not next(gifts.busy))
    mode="ok";now=110;assert(gifts:claim(row.uid)and row.claimedAt==110)
    assert(not gifts:claim(row.uid)and #gifts:pending()==0)
    local history=gifts:rows("History",{})
    assert(#history==1 and history[1].UID==row.uid and history[1].ClaimedAt==110 and history[1].Message=="Enjoy!"and #gifts:rows("Gifts",{})==0,"A received gift moves to Claimed Gifts after a successful claim")
    assert(#gifts:rows("History",history)==1,"A projected row must not duplicate on refresh")
    local _,second=gifts:add(identity,10);mode="postCommitError"
    assert(gifts:claim(second.uid)and not gifts:claim(second.uid),"A post-grant UI error must never enable duplicate awards")
    local _,pending=gifts:add(identity,1)
    local pendingRows=gifts:rows("Gifts",{})
    assert(#pendingRows==1 and pendingRows[1].Message==nil,"A gift without a sender note has no generated footer")
    local noteState=Inventory.new()
    local noteGifts=Gifts.new(noteState,{now=function()return now end,guid=function()return "unicode"end})
    assert(noteGifts:add(identity,1,string.rep("quà",20)))
    assert(utf8.len(noteGifts:rows("Gifts",{})[1].Message)==50,"Notes retain valid UTF-8 at the native 50-character limit")
    noteGifts:close()
    local snapshot=Session.snapshot(state,{})
    local restored=Inventory.new();Session.restore(snapshot,restored,{}, {})
    assert(#restored.receivedGifts==3 and restored.receivedGifts[1].uid==pending.uid)
    assert(restored.receivedGifts[2].claimedAt==110 and restored.receivedGifts[3].userId==123)
    snapshot.receivedGifts[1].quantity=99
    assert(#Gifts.clean(snapshot.receivedGifts)==2,"Reject malformed saved quantities")
    gifts:resetHistory();assert(#state.receivedGifts==1 and state.receivedGifts[1]==pending)
    assert(not gifts:claim("CatalogReceived_unknown"))
    assert(Gifts.owns("CatalogReceived_unknown")and not Gifts.owns("real"))
    for _=2,Gifts.MAX_PENDING do assert(gifts:add(identity,1))end
    assert(not gifts:add(identity,1)and #gifts:pending()==Gifts.MAX_PENDING)
    local copy=Gifts.clean(state.receivedGifts);table.insert(copy,copy[1]);assert(#Gifts.clean(copy)==Gifts.MAX_PENDING)
    gifts.busy[pending.uid]=true
    assert(not gifts:clearAll()and #gifts:pending()==Gifts.MAX_PENDING,"Reset cannot race with an award")
    gifts.busy[pending.uid]=nil
    state.hiddenGiftEntries.History.nativeClaim=true
    local cleared=Session.snapshot(state,{})
    local reloaded=Inventory.new();Session.restore(cleared,reloaded,{}, {})
    assert(reloaded.hiddenGiftEntries.History.nativeClaim)
    assert(gifts:clearAll()and #gifts:pending()==0 and #gifts:rows("History",{})==0)
    assert(#gifts:rows("History",{{UID="nativeClaim"},{UID="newNativeClaim",ClaimedAt=1}})==1)
    local clean=Gifts.cleanHidden({Gifts={[1]=true,bad="true",good=true},History=false})
    assert(clean.Gifts.good and not clean.Gifts.bad and not clean.Gifts[1]and next(clean.History)==nil)
    gifts:close();assert(not gifts:add(identity,1)and not gifts:claim(pending.uid))
    local premiumState=Inventory.new();local committed=false
    local premium=Gifts.new(premiumState,{guid=function()return "premium"end,now=function()return 100 end,
        grant=function(item,commit)assert(item.id=="390");commit();committed=true;return true end})
    local added,row=premium:add(identity,1,nil,390);assert(added and row.itemId==390)
    assert(#premium:rows("Gifts",{})==1 and premium:claim(row.uid)and committed)
    assert(#premium:rows("Gifts",{})==0 and #premium:rows("History",{})==1)
    return true
end
