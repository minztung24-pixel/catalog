return function(Seats,Actor)
    local folder=Instance.new("Folder")
    local character=Instance.new("Model")
    local humanoid=Instance.new("Humanoid",character);humanoid.Sit=true
    local player={UserId=4242,Character=character}
    local first=Instance.new("Model",folder)
    local own=Instance.new("Part",first);own.Name="P1";own:AddTag("ServerSeat");own:SetAttribute("ServerSeatOccupant",4242)
    local peer=Instance.new("Part",first);peer.Name="P2";peer:AddTag("ServerSeat")
    local unrelated=Instance.new("Model",folder)
    local wrong=Instance.new("Part",unrelated);wrong.Name="P2";wrong:AddTag("ServerSeat");wrong:SetAttribute("ServerSeatOccupant",99)
    local ok,why=xpcall(function()
        assert(not humanoid.SeatPart and Seats.current(player,{wrong,peer,own})==own,"Resolve native ServerSeat without Humanoid.SeatPart")
        assert(Actor.opposite(own)==peer,"Use the same table's custom opposite chair")
        assert(Seats.isUsing(player,own)and not Seats.isUsing(player,wrong))
        peer:SetAttribute("ServerSeatOccupant",99);assert(not Actor.opposite(own),"Never take an occupied chair")
        peer:SetAttribute("ServerSeatOccupant",nil);peer:SetAttribute("ServerSeatDisabled",true)
        assert(not Actor.opposite(own),"Never take a disabled chair")
        peer:SetAttribute("ServerSeatDisabled",nil);assert(Actor.opposite(own)==peer)
        own:SetAttribute("ServerSeatOccupant",nil);assert(not Seats.current(player,{own,peer,wrong})and not Seats.isUsing(player,own),"Releasing a server seat ends its context")
        local fake=Instance.new("Part",first);fake.Name="Unrelated";fake:SetAttribute("ServerSeatOccupant",4242)
        assert(not Seats.isSeat(fake)and not Seats.current(player,{fake}),"Occupant attributes alone cannot turn arbitrary parts into chairs")
        local classic=Instance.new("Seat",first);classic.Name="Classic"
        assert(Seats.isSeat(classic)and Seats.available(classic),"Keep legacy native Seat support")
        peer.CFrame=CFrame.new(0,3,12)
        local chair=Instance.new("Part",first);chair.Size=Vector3.new(3,5,3);chair.Position=peer.Position
        local tableTop=Instance.new("Part",first);tableTop.Size=Vector3.new(6,.3,6);tableTop.Position=peer.Position+Vector3.new(0,1,-5.5)
        local wall=Instance.new("Part",first);wall.Size=Vector3.new(20,8,1);wall.Position=peer.Position
        local contact=Seats.chairParts(peer)
        assert(table.find(contact,peer)and table.find(contact,chair),"Permit contact with the target chair only while sitting")
        assert(not table.find(contact,own)and not table.find(contact,tableTop)and not table.find(contact,wall),"Table, walls and the other chair must remain collidable")
    end,debug.traceback)
    folder:Destroy();character:Destroy();assert(ok,why)
    return true
end
