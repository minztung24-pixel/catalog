return function(Gacha,Inventory,Shop,Received)
    local realGame=game;local storage=game:GetService('ReplicatedStorage')
    local root=Instance.new('Folder')
    local gifts=Instance.new('ScreenGui',root);gifts.Name='GiftClaimRoot';gifts.DisplayOrder=3;gifts.Enabled=true
    local screen=Instance.new('ScreenGui',root);screen.Name='SpinnerWindow';screen.DisplayOrder=3;screen.Enabled=false
    local spinner={open=false,winners={},listeners={}}
    function spinner:IsOpen()return self.open end
    function spinner.OnClose(callback)
        local record={callback=callback};table.insert(spinner.listeners,record)
        return {Disconnect=function()record.closed=true end}
    end
    function spinner:Open(winners)
        self.open=true;screen.Enabled=true
        for _,winner in ipairs(winners)do table.insert(self.winners,winner)end
    end
    function spinner:Close()
        self.open=false;screen.Enabled=false
        for _,record in ipairs(table.clone(self.listeners))do if not record.closed then record.callback()end end
    end
    local preview={new=function()end,TryFindById=function()end,Destroy=function()end}
    local originalNew,originalFind=preview.new,preview.TryFindById
    local oldEnv=getfenv(Gacha.new);local oldClose,oldNotify=Gacha.closeShop,Shop.notify
    local notifications=0;local binding
    setfenv(Gacha.new,setmetatable({game={HttpService=realGame.HttpService,GetService=function(_,name)
        if name=='Players'then return {LocalPlayer={Character=nil}}end
        return realGame:GetService(name)
    end},require=function(module)
        if module==storage.Controllers.UI.Spinner then return spinner end
        if module==storage.Controllers.UI.Spinner.Components.PreviewModel then return preview end
        return oldEnv.require(module)
    end},{__index=oldEnv}))
    Gacha.closeShop=function()end;Shop.notify=function()notifications+=1;return true end
    local ok,why=xpcall(function()
        local state=Inventory.new();binding=Gacha.new(root,state,function()end,function()return false end)
        local identity={userId=123,username='FixtureSender',displayName='Fixture'}
        local index=0;local received=Received.new(state,{guid=function()index+=1;return 'gift-session-'..index end,now=function()return 100 end,
            spin=function(quantity,commit)return binding:spinGift(quantity,commit)end})
        local rows={}
        for _,quantity in ipairs({1,3,10})do local added,row=received:add(identity,quantity);assert(added);table.insert(rows,row)end
        for index,row in ipairs(rows)do
            assert(received:claim(row.uid),'Claim the next gift while its previous reveal is still open')
            assert(not received:claim(row.uid),'Never award the same gift twice')
            assert(#received:pending()==3-index and #received:rows('History',{})==index,'Move exactly one gift from pending to claimed per click')
            assert(gifts.Enabled and gifts.DisplayOrder>screen.DisplayOrder,'Gifts stays visible and interactive above the reward scene')
            assert(binding.ownsSpinner and binding.spinSession.gift and spinner:IsOpen(),'Claims append to the same owned native presentation')
        end
        assert(state.rollProgress.rolls==14,'Progress counts every claimed roll exactly once')
        local total=0;for _,row in pairs(state.items)do total+=row.count end
        assert(total==#binding.spinSession.grants and total==#spinner.winners,'Every appended winner is retained and awarded once, including bonuses')
        local session=binding.spinSession;assert(#spinner.listeners==1,'Use one close handler for the complete gift session')
        spinner:Close();task.wait()
        assert(not binding.ownsSpinner and not binding.spinSession and gifts.Enabled and gifts.DisplayOrder==3)
        assert(preview.new==originalNew and preview.TryFindById==originalFind,'Restore the native renderer after closing the combined reveal')
        local summary=0;for _,row in ipairs(binding.lastSummary)do summary+=row.count end
        assert(summary==total and notifications>0 and session.notified,'Summarize the combined session once')
        spinner.open=true;screen.Enabled=true
        local before=#spinner.winners
        assert(not binding:spinGift(1)and spinner:IsOpen()and #spinner.winners==before,'Do not append to or close an unrelated native spin')
        spinner.open=false;screen.Enabled=false;received:close()
    end,debug.traceback)
    if binding then binding:close()end
    Gacha.closeShop=oldClose;Shop.notify=oldNotify;setfenv(Gacha.new,oldEnv)
    root:Destroy();assert(ok,why);return true
end
