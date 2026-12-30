return function(Movement)
    local folder=Instance.new("Folder");folder.Name="CatalogCollisionFixture";folder.Parent=workspace
    local model=Instance.new("Model",folder)
    local origin=Vector3.new(25000,3000,25000)
    local function part(parent,name,size,position,collide)
        local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=position;p.Anchored=true;p.CanCollide=collide;p.Transparency=1;p.Parent=parent;return p
    end
    local root=part(model,"HumanoidRootPart",Vector3.new(2,2,1),origin+Vector3.new(0,3,0),false)
    part(model,"Torso",Vector3.new(2,2,1),root.Position,false)
    part(model,"Head",Vector3.new(2,1,1),root.Position+Vector3.new(0,1.5,0),false)
    for _,side in ipairs({-1,1})do
        part(model,side<0 and "Left Arm"or "Right Arm",Vector3.new(1,2,1),root.Position+Vector3.new(side*1.5,0,0),false)
        part(model,side<0 and "Left Leg"or "Right Leg",Vector3.new(1,2,1),root.Position+Vector3.new(side*.5,-2,0),false)
    end
    part(model,"DecorativeWings",Vector3.new(30,30,30),root.Position,false)
    part(folder,"Floor",Vector3.new(100,1,100),origin-Vector3.new(0,.5,0),true)
    local wall=part(folder,"Wall",Vector3.new(1,12,18),origin+Vector3.new(8,5,0),true)
    local tableTop=part(folder,"Table",Vector3.new(6,3,6),origin+Vector3.new(-8,1.5,0),true)
    part(folder,"Decoration",Vector3.new(1,8,8),origin+Vector3.new(4,4,0),false)
    local supplied
    local api={Workspace=workspace,PathfindingService={CreatePath=function(_,options)
        supplied=options
        return {Status=Enum.PathStatus.Success,ComputeAsync=function()end,GetWaypoints=function()return {{Position=origin},{Position=origin+Vector3.new(16,0,0)}}end,Destroy=function()end}
    end}}
    local guard=Movement.guard(api,model,model,root,3)
    local ok,why=xpcall(function()
        assert(guard.profile.radius>2 and guard.profile.height>5,"Use body dimensions, not fixed small agents or decorative wings")
        assert(guard:Clear(root.CFrame),"The floor should not block an upright clone")
        assert(not guard:Sweep(root.CFrame,root.CFrame+Vector3.new(16,0,0)),"A large frame step must not tunnel through a wall")
        assert(not guard:Clear(root.CFrame+Vector3.new(8,0,0)),"Detect an initial wall overlap")
        assert(not guard:Sweep(root.CFrame,root.CFrame-Vector3.new(16,0,0)),"The body must not pass through a table")
        assert(guard:Sweep(root.CFrame+Vector3.new(0,0,-14),root.CFrame+Vector3.new(16,0,-14)),"A route around the wall stays usable")
        assert(not Movement.path(api,origin,origin+Vector3.new(16,0,0),guard),"Reject unsafe navigation segments before spawn")
        assert(supplied.AgentRadius==guard.profile.radius and supplied.AgentHeight==guard.profile.height)
        wall.CanCollide=false
        assert(guard:Sweep(root.CFrame,root.CFrame+Vector3.new(16,0,0)),"Ignore non-colliding decoration")
        wall.CanCollide=true
        local wander=Movement.wander(api,model,model,root,3,guard)
        wander:Start(root.CFrame);wander.plan=Movement.plan({origin,origin+Vector3.new(16,0,0)},3);wander.speed=36;wander.elapsed=0
        local stopped,walking=wander:Step(.5)
        assert(stopped.Position==root.Position and not walking and not wander.plan,"Wandering must stop at walls too")
        wander:Destroy()
    end,debug.traceback)
    guard:Destroy();folder:Destroy();assert(ok,why)
    return true
end
