local CollectionService=game:GetService("CollectionService")
local Seats={}
function Seats.isSeat(part)
    return typeof(part)=="Instance"and part:IsA("BasePart")and(part:IsA("Seat")or part:HasTag("ServerSeat"))
end
function Seats.occupied(part)
    if not Seats.isSeat(part)then return false end
    if part:IsA("Seat")then return part.Occupant~=nil end
    local id=part:GetAttribute("ServerSeatOccupant")
    return type(id)=="number"and id>0
end
function Seats.available(part)
    return Seats.isSeat(part)and part.Parent~=nil and part:GetAttribute("ServerSeatDisabled")~=true and not Seats.occupied(part)
end
function Seats.isUsing(player,seat)
    if not Seats.isSeat(seat)or not seat.Parent then return false end
    local character=player.Character
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false end
    if seat:IsA("Seat")then return humanoid.SeatPart==seat end
    return seat:GetAttribute("ServerSeatOccupant")==player.UserId and(humanoid.Sit or character:HasTag("ServerSeated"))
end
function Seats.current(player,tagged)
    local character=player and player.Character
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return nil end
    local native=humanoid.SeatPart
    if Seats.isSeat(native)then return native end
    if not humanoid.Sit and not character:HasTag("ServerSeated")then return nil end
    for _,seat in ipairs(tagged or CollectionService:GetTagged("ServerSeat"))do
        if Seats.isUsing(player,seat)then return seat end
    end
    return nil
end
function Seats.opposite(own)
    if not Seats.isSeat(own)or not own.Parent then return nil end
    local peer=own.Parent:FindFirstChild(own.Name=="P1"and "P2"or own.Name=="P2"and "P1"or "")
    return Seats.available(peer)and peer or nil
end
function Seats.chairParts(seat)
    local result={seat}
    if not Seats.isSeat(seat)or not seat.Parent then return result end
    -- Native ServerSeat markers and their chair meshes are siblings of the table.
    -- Permit contact only with the small chair geometry surrounding this marker.
    for _,part in ipairs(seat.Parent:GetDescendants())do
        if part~=seat and part:IsA("BasePart")and not Seats.isSeat(part)then
            local relative=seat.CFrame:ToObjectSpace(part.CFrame)
            local center=relative.Position
            if Vector2.new(center.X,center.Z).Magnitude<=2.25 then
                local fits=true
                for _,x in ipairs({-1,1})do for _,y in ipairs({-1,1})do for _,z in ipairs({-1,1})do
                    local point=relative:PointToWorldSpace(Vector3.new(x*part.Size.X/2,y*part.Size.Y/2,z*part.Size.Z/2))
                    if math.abs(point.X)>3.25 or math.abs(point.Z)>3.25 then fits=false end
                end end end
                if fits and part.Size.Magnitude<9 then table.insert(result,part)end
            end
        end
    end
    return result
end
return Seats
