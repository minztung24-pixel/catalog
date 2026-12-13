return function(Equipment)
    local tool=Instance.new("Tool")
    tool:SetAttribute("ItemId",1409)
    local fruit=Instance.new("Model",tool);fruit.Name="Fruit"
    local main=Instance.new("Model",fruit);main.Name="ControlModel"
    local charge=Instance.new("Model",fruit);charge.Name="ChargeModel"
    Instance.new("AnimationController",main);Instance.new("AnimationController",charge)
    local calls,finished=0,0
    local effect=function(args)
        assert(args.Fruit==fruit)
        calls+=1
        while fruit:IsDescendantOf(workspace)do task.wait()end
        finished+=1
    end
    assert(not Equipment.controlMotion(tool,function()end,effect),"Never attach local controllers to genuine Tools")
    tool:SetAttribute("BloxCatalogOwned",true)
    local motion=assert(Equipment.controlMotion(tool,function()end,effect))
    motion:setActive(true);task.wait();assert(calls==0,"Do not start effects in Backpack or detached models")
    tool.Parent=workspace
    motion:setActive(true);task.wait();assert(calls==1)
    motion:setActive(true);task.wait();assert(calls==1,"Do not duplicate a running controller")
    tool.Parent=nil;motion:setActive(false);task.wait(.05)
    assert(finished==1 and tool:GetAttribute("BloxCatalogAnimationStatus")=="Stopped")
    tool.Parent=workspace;motion:setActive(true);task.wait();assert(calls==2,"Re-equip restarts the native controller")
    tool.Parent=nil;motion:close();task.wait(.05);assert(finished==2)
    motion:setActive(true);task.wait();assert(calls==2,"Close prevents a delayed restart")
    tool:Destroy()
    local magnet=Instance.new("Tool");magnet:SetAttribute("ItemId",1516);magnet:SetAttribute("BloxCatalogOwned",true)
    local fruit=Instance.new("Model",magnet);fruit.Name="Fruit"
    Instance.new("AnimationController",fruit)
    assert(not Equipment.magnetMotion(magnet,function()end,effect),"A partial Magnet rig must not enter the native controller")
    local part=Instance.new("MeshPart",fruit)
    local bone=Instance.new("Bone",part);bone.Name="MainController"
    local calls,finished=0,0
    local effect=function(args)
        assert(args.Fruit==fruit);calls+=1
        while fruit:IsDescendantOf(workspace)do task.wait()end
        finished+=1
    end
    local motion=assert(Equipment.magnetMotion(magnet,function()end,effect))
    motion:setActive(true);task.wait();assert(calls==0)
    magnet.Parent=workspace;motion:setActive(true);motion:setActive(true);task.wait();assert(calls==1)
    magnet.Parent=nil;motion:setActive(false);task.wait(.05);assert(finished==1)
    magnet.Parent=workspace;motion:setActive(true);task.wait();assert(calls==2)
    magnet.Parent=nil;motion:close();task.wait(.05);assert(finished==2)
    motion:setActive(true);task.wait();assert(calls==2)
    magnet:Destroy()
    return "Native Control and Magnet guards, activation, no duplicates, unequip cleanup and restart passed"
end
