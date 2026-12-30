-- Self-contained visual preview: six feathered wings and a halo, without race remotes.
local Angel={}
local function part(parent,name,size,frame,color,kind)
    local node=Instance.new(kind or "Part");node.Name=name;node.Size=size;node.CFrame=frame
    node.Color=color;node.Material=Enum.Material.SmoothPlastic;node.Anchored=true;node.CanCollide=false
    node.CanTouch=false;node.CanQuery=false;node.CastShadow=false;node.Parent=parent;return node
end
local function mount(parent,name,body,frame)
    local group=Instance.new("Model");group.Name=name;group.Parent=parent
    local root=part(group,"RootPart",Vector3.new(.1,.1,.1),CFrame.identity,Color3.new(1,1,1));root.Transparency=1
    group:SetAttribute("RaceBody",body);group:SetAttribute("RaceHandle","RootPart")
    group:SetAttribute("RaceC0",frame);group:SetAttribute("RaceC1",CFrame.identity)
    group:SetAttribute("RaceVersion",4);return group
end
function Angel.build()
    local model=Instance.new("Model");model.Name="AngelV4";model:SetAttribute("VisualPreview",true)
    local white=Color3.fromRGB(250,247,237);local gold=Color3.fromRGB(255,218,94)
    for _,side in ipairs({-1,1})do for level=1,3 do
        local angle=({42,3,-35})[level]*side
        local group=mount(model,"AngelWing"..side.."_"..level,"UpperTorso",CFrame.new(side*.28,.5-(level-1)*.28,.62)*CFrame.Angles(0,0,math.rad(angle)))
        group:SetAttribute("AngelWing",side);group:SetAttribute("AngelLevel",level)
        local scale=level==1 and 1 or level==2 and .92 or .78
        part(group,"WingArm",Vector3.new(2.2*scale,.16,.19),CFrame.new(side*1.15*scale,0,0)*CFrame.Angles(0,0,side*.08),white)
        for i=1,13 do
            local t=(i-1)/12
            local length=(.62+math.sin(t*math.pi*.85)*.7)*scale
            local frame=CFrame.new(side*(.42+t*2.25)*scale,-length*.36,-.025)*CFrame.Angles(0,0,side*(-.23-t*.5))
            part(group,"Feather"..i,Vector3.new(.24*scale,length,.1),frame,white,"WedgePart")
        end
        for i=1,8 do
            local t=(i-1)/7
            part(group,"CoverFeather"..i,Vector3.new(.26*scale,.5*scale,.13),CFrame.new(side*(.35+t*1.8)*scale,-.1,.075)*CFrame.Angles(0,0,-side*.35),Color3.fromRGB(230,230,226),"WedgePart")
        end
    end end
    local halo=mount(model,"AngelHalo","Head",CFrame.new(0,1.15,0));halo:SetAttribute("AngelHalo",true)
    for i=1,32 do
        local angle=i*math.pi/16
        local node=part(halo,"HaloSegment"..i,Vector3.new(.16,.09,.09),CFrame.new(math.cos(angle)*.75,0,math.sin(angle)*.75)*CFrame.Angles(0,-angle-math.pi/2,0),gold)
        node.Material=Enum.Material.Neon
    end
    return model
end
function Angel.motion(side,level,time)
    return CFrame.Angles(0,math.sin(time*1.7+(level or 1)*.35)*.075*(side or 1),0)
end
return Angel
