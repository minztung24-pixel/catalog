return function(Gacha,Catalog,NativeShop)
    local user,name=NativeShop.giftContext("Gifting [Player_123] <Frostbound> Fruit Skin","Own_User")
    assert(user=="Player_123"and name=="Frostbound")
    user,name=NativeShop.giftContext("Storing <x3 Chromatic Winter 2026 Box>","Own_User")
    assert(user=="Own_User"and name=="x3 Chromatic Winter 2026 Box")
    user,name=NativeShop.giftContext("Gifting [Player_123] <Permanent Magnet}> ","Own_User")
    assert(user=="Player_123"and name=="Permanent Magnet")
    assert(Gacha.validate(Gacha.defaults()))
    for _,rows in ipairs({{}, {false}, {{id="missing",weight=100}}, {{id="1746",weight=0/0}},
        {{id="1746",weight=99}}, {{id="1746",weight=50},{id="1746",weight=50}},
        {{id="1746",weight=math.huge}}})do
        assert(not Gacha.validate(rows),"Invalid chance data accepted")
    end
    local rows={{id="1746",weight=0},{id="495",weight=25},{id="1749",weight=75}}
    for _,point in ipairs({0,.249999,.25,.999999,1})do
        local selected=Gacha.choose(rows,{NextNumber=function()return point end})
        assert(selected==(point<.25 and "495"or "1749"),"Chance boundary or zero-weight exclusion failed")
        assert(Catalog.byId[selected])
    end
    assert(Gacha.quantity({storageKey="x10 Chromatic Winter 2026 Box"})==10)
    assert(Gacha.quantity({storageKey="x3 Chromatic Winter 2026 Box"})==3)
    assert(not Gacha.quantity({storageKey="x50 Chromatic Winter 2026 Box"}))
    assert(not Gacha.quantity({storageKey="x1 Chromatic Magnet 2026 Box"}))
    local parent=Instance.new("Folder");parent.Name="PurchaseButtons"
    local slot=Instance.new("Frame",parent);slot.Name="12345"
    local button=Instance.new("TextButton",slot);button.Name="Button"
    assert(Gacha.buttonQuantity(button,parent,{X3=12345})==3)
    assert(not Gacha.buttonQuantity(button,parent,{X3=98765}),"Unrelated box must not be intercepted")
    assert(not Gacha.buttonQuantity(button,parent,{X50=12345}))
    local label=Instance.new("TextLabel",button);label.Text="<font>1,699</font>"
    local oldPrice=Instance.new("TextLabel",button);oldPrice.Text="1,990"
    assert(Gacha.buttonPrice(button)==1699,"Read the current price without treating gsub count as a numeric base")
    label.Text="199";oldPrice.Text="14% Off"
    assert(Gacha.buttonPrice(button)==199)
    label.Text="???";assert(not Gacha.buttonPrice(button),"Do not guess an unavailable native price")
    parent:Destroy()
    local function success()return "native",nil,3 end
    local before=getfenv(success)
    local a,b,c=NativeShop.present(success)
    assert(a=="native"and b==nil and c==3 and getfenv(success)==before)
    local function failure()error("Expected presentation failure")end
    before=getfenv(failure)
    assert(not pcall(NativeShop.present,failure))
    assert(getfenv(failure)==before,"Presentation environment must restore on error")
    return true
end
