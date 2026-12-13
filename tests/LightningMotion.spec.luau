return function(Lightning)
    local model=Instance.new("Model",workspace.CurrentCamera)
    local root=Instance.new("Part",model);root.Anchored=false;root.CanCollide=false;root.CanTouch=false;root.CanQuery=false
    root.CFrame=CFrame.new(10000,10000,10000)
    local target=root.CFrame*CFrame.new(10,4,-30)
    local blink=Lightning.motion(root,target,0,function()return true end)
    assert(blink.closed and root.CFrame==target and not root.Anchored,"Blink changes the physical root without anchoring it")
    local active=true
    local dash=Lightning.motion(root,target*CFrame.new(0,0,-30),.5,function()return active end)
    task.wait(.1);assert(not dash.closed and (root.Position-target.Position).Magnitude>1,"Dragon dash advances through physics frames")
    active=false;game.RunService.PreSimulation:Wait();game.RunService.PreSimulation:Wait()
    assert(dash.closed and not dash.connection and not root.Anchored,"Stow or character replacement stops the dash connection")
    root.Anchored=true;local unchanged=root.CFrame
    local blocked=Lightning.motion(root,target,0,function()return true end)
    assert(blocked.closed and root.CFrame==unchanged,"A movement request cannot release an unrelated anchor")
    model:Destroy()
    return "Lightning physical blink, timed dash and invalidated-cast cleanup passed"
end
