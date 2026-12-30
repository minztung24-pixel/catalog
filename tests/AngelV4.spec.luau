return function(Angel,Gear)
    local source=Angel.build();assert(#source:GetChildren()==7)
    assert(#source:GetDescendants()<512 and source.AngelHalo:GetAttribute("RaceBody")=="Head")
    for _,node in ipairs(source:GetDescendants())do
        assert(not node:IsA("Sound")and not node:IsA("LuaSourceContainer"))
        if node:IsA("BasePart")then assert(not node.CanCollide and node.Anchored)end
    end
    source:Destroy()
    for _,torso in ipairs({"UpperTorso","Torso"})do
        local model=Instance.new("Model",workspace);local body=Instance.new("Part",model);body.Name=torso;body.Anchored=true;body.Position=Vector3.new(0,-10000,0)
        local head=Instance.new("Part",model);head.Name="Head";head.Anchored=true;head.Position=body.Position+Vector3.new(0,2,0)
        local gear=Gear.new(model,nil,{race="Angel"});gear:sync()
        assert(model:GetAttribute("Race")=="Angel"and model:GetAttribute("RaceVersion")==4 and model.CloneEquipment.AngelV4.AngelHalo)
        local feather=model.CloneEquipment.AngelV4["AngelWing1_1"].Feather1
        local before=feather.CFrame;body.CFrame+=Vector3.new(10,0,0);gear:sync()
        assert(math.abs((feather.Position-before.Position).X-10)<.1,"Wings follow both R6 and R15 torsos")
        assert(Angel.motion(1,1,0)~=Angel.motion(1,1,1),"Wing preview animates while idle")
        gear:close();assert(not model:FindFirstChild("CloneEquipment"));model:Destroy()
    end
    return true
end
