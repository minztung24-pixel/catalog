return function(Movement)
    assert(Movement.speed(false)==18 and Movement.speed(true)==36,"Use Blox's unbuffed walk/run speeds, independently of the player's fruit")
    assert(Movement.travelTime(36,Movement.speed(false))==2 and Movement.travelTime(36,Movement.speed(true))==1,"Walking is slower than intentional running")
    assert(Movement.travelTime(0,36)==0 and Movement.travelTime(12,0)==math.huge,"Zero speed must not teleport the clone")
    local plan=Movement.plan({Vector3.zero,Vector3.new(10,0,0),Vector3.new(10,0,10)},3)
    assert(plan.total==20)
    assert(plan:frame(5).Position==Vector3.new(5,3,0))
    assert(plan:frame(15).Position==Vector3.new(10,3,5))
    assert(plan:frame(25).Position==Vector3.new(10,3,10))
    assert(Movement.hop(0)==0 and Movement.hop(1)==0 and Movement.hop(.5)==2.2,"Jump lands at ground level")
    local vertical=Movement.plan({Vector3.zero,Vector3.new(0,1,0)},3):frame(.5)
    assert(vertical.LookVector.X==vertical.LookVector.X,"Vertical path sections must not produce NaN heading")
    local root={CFrame=CFrame.new(0,3,0)}
    local wander=Movement.wander({},nil,{Parent=true},root,3)
    wander:Start(root.CFrame);wander.plan=Movement.plan({Vector3.zero,Vector3.new(2,0,0)},3);wander.speed=18
    local endpoint,walking,speed=wander:Step(.2)
    assert(endpoint.Position==Vector3.new(2,3,0)and walking and speed==18 and wander.phase=="Wandering","Keep the gait through the final moving frame")
    local rest,moving,restSpeed=wander:Step(.01)
    assert(rest==endpoint and not moving and restSpeed==0 and wander.phase=="Idle","Settle to idle after arriving, not during the last step")
    wander:Destroy()
    return "Walking path interpolation, ground offsets, jump arc and finite heading passed"
end
