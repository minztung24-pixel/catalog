return function(Sword)
    local frame=CFrame.new(0,20,0)
    local raised=Sword.dualAim(frame,Vector3.new(0,0,-30))
    assert(raised.Y==4,"Native low aim adds four studs before deriving the dash direction")
    local aim=Vector3.new(0,20,-500)
    local start,distance,life=Sword.dualDash(frame,aim,.2)
    assert(distance==175 and life==.15 and start.LookVector==frame.LookVector)
    start,distance,life=Sword.dualDash(frame,aim,1.1)
    assert(distance==425 and math.abs(life-.31875)<.000001,"Full charge extends range, while native lifetime scales with distance")
    for _,sample in ipairs({{134.62471,.15},{282.74509,.212058815},{387.27783,.290458374}})do
        start,distance,life=Sword.dualDash(frame,aim,5,function(_,delta)
            assert(delta.Magnitude==425);return {Distance=sample[1]}
        end)
        assert(math.abs(life-sample[2])<.00001,"Recorded wall-clipped distances retain their native travel time")
    end
    local model=Instance.new("Model",workspace.CurrentCamera)
    local root=Instance.new("Part",model);root.Name="HumanoidRootPart";root.CFrame=CFrame.new(0,50000,0)
    local humanoid=Instance.new("Humanoid",model);humanoid.AutoRotate=false
    local movers={};local factory={new=function()return {Create=function(_,kind,settings)
        local m={kind=kind,settings=settings,count=0}
        function m:Set(value)self.value=value end
        function m:Destroy()self.count+=1 end
        movers[#movers+1]=m;return m
    end}end}
    local current=true
    local scope=Sword.dualMotion(model,function()return root.Position+Vector3.new(0,0,-100)end,factory,function()return current end)
    assert(movers[2].kind=="BodyPosition"and movers[2].settings.Position==Vector3.new(0,50004,5))
    scope:release();assert(movers[2].count==1 and movers[3].settings.Velocity==Vector3.new(0,.01,0))
    local goal=CFrame.new(10,50000,-30);scope:dash(goal,.05)
    local deadline=os.clock()+1
    repeat game.RunService.PreSimulation:Wait()until scope.closed or os.clock()>deadline
    assert(scope.closed and (root.Position-goal.Position).Magnitude<1,"Physical dash reaches its destination without an anchored source root")
    assert(not root.Anchored and not humanoid.AutoRotate,"Cleanup restores the original rotation state")
    scope:close();for _,m in ipairs(movers)do assert(m.count==1)end
    scope=Sword.dualMotion(model,function()return root.Position+Vector3.new(0,0,-100)end,factory,function()return current end)
    current=false;task.wait(.05);assert(scope.closed,"Unequip/replacement cancels movement before another frame")
    humanoid.AutoRotate=true
    assert(not pcall(Sword.dualMotion,model,function()return aim end,{new=function()return {Create=function()error("failed mover")end}end})and humanoid.AutoRotate,"Initialization failure restores rotation without leaving a hold behind")
    model:Destroy()
    return true
end
