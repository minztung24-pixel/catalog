local Movement={}
function Movement.speed(running)return running and 36 or 18 end
function Movement.travelTime(distance,speed)
    if distance==0 then return 0 end
    return speed>0 and distance/speed or math.huge
end
function Movement.hop(alpha,height)
    if alpha<=0 or alpha>=1 then return 0 end
    return 4*alpha*(1-alpha)*(height or 2.2)
end
function Movement.plan(points,offset)
    assert(#points>=2,"A walking route needs two points")
    local lengths,total={},0
    for i=2,#points do lengths[i]=(points[i]-points[i-1]).Magnitude;total+=lengths[i]end
    local self={total=total}
    function self:frame(distance)
        distance=math.clamp(distance,0,total)
        for i=2,#points do
            if distance<=lengths[i]or i==#points then
                local a,b=points[i-1],points[i]
                local position=a:Lerp(b,lengths[i]>.001 and distance/lengths[i]or 1)+Vector3.new(0,offset,0)
                local direction=Vector3.new(b.X-a.X,0,b.Z-a.Z)
                if direction.Magnitude<.001 then direction=Vector3.new(0,0,-1)end
                return CFrame.lookAt(position,position+direction)
            end
            distance-=lengths[i]
        end
    end
    return self
end
local function params(api,character)
    local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances={character,api.Workspace.CurrentCamera};p.RespectCanCollide=true;p.IgnoreWater=true
    return p
end
function Movement.floor(api,character,point)
    local hit=api.Workspace:Raycast(point+Vector3.new(0,6,0),Vector3.new(0,-30,0),params(api,character))
    return hit and hit.Normal.Y>.8 and hit.Position or nil
end
local bodyNames={HumanoidRootPart=true,Head=true,Torso=true,UpperTorso=true,LowerTorso=true,
    ["Left Arm"]=true,["Right Arm"]=true,["Left Leg"]=true,["Right Leg"]=true,
    LeftUpperArm=true,LeftLowerArm=true,LeftHand=true,RightUpperArm=true,RightLowerArm=true,RightHand=true,
    LeftUpperLeg=true,LeftLowerLeg=true,LeftFoot=true,RightUpperLeg=true,RightLowerLeg=true,RightFoot=true}
function Movement.profile(model,root,offset)
    local low,high=Vector3.new(math.huge,math.huge,math.huge),Vector3.new(-math.huge,-math.huge,-math.huge)
    for _,part in ipairs(model:GetChildren())do if part:IsA("BasePart")and bodyNames[part.Name]then
        local relative=root.CFrame:ToObjectSpace(part.CFrame);local half=part.Size/2
        for _,x in ipairs({-1,1})do for _,y in ipairs({-1,1})do for _,z in ipairs({-1,1})do
            local point=relative:PointToWorldSpace(Vector3.new(x*half.X,y*half.Y,z*half.Z))
            low=low:Min(point);high=high:Max(point)
        end end end
    end end
    local full=high-low
    assert(full.Y<100 and full.Y>.1,"Clone body bounds unavailable")
    low+=Vector3.new(-.08,.18,-.08);high+=Vector3.new(.08,-.04,.08)
    local size=high-low
    local seatedLow=math.max(low.Y,-root.Size.Y*.35)
    return {size=size,center=(low+high)/2,radius=math.max(size.X,size.Z)/2+.05,height=full.Y+.1,offset=offset,
        seatedSize=Vector3.new(size.X,high.Y-seatedLow,size.Z),seatedCenter=Vector3.new((low.X+high.X)/2,(seatedLow+high.Y)/2,(low.Z+high.Z)/2)}
end
function Movement.guard(api,character,model,root,offset)
    local profile=Movement.profile(model,root,offset)
    local probe=Instance.new("Part");probe.Name="CatalogCloneBodyProbe";probe.Anchored=true;probe.Transparency=1
    probe.CanCollide=false;probe.CanTouch=false;probe.CanQuery=false;probe.Size=profile.size
    probe.Parent=api.Workspace.CurrentCamera or api.Workspace
    local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude;ray.RespectCanCollide=true;ray.IgnoreWater=true
    local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Exclude;overlap.RespectCanCollide=true;overlap.MaxParts=1
    local excluded={character,model,probe}
    if api.Workspace.CurrentCamera then table.insert(excluded,api.Workspace.CurrentCamera)end
    local self={profile=profile,checks=0,blocked=0}
    local function setup(mode,ignored)
        local filter=table.clone(excluded)
        for _,part in ipairs(ignored or {})do table.insert(filter,part)end
        ray.FilterDescendantsInstances=filter;overlap.FilterDescendantsInstances=filter
        return mode=="seated"and profile.seatedSize or profile.size,mode=="seated"and profile.seatedCenter or profile.center
    end
    function self:Clear(frame,mode,ignored)
        if self.closed then return false end
        local size,center=setup(mode,ignored)
        probe.Size=size;probe.CFrame=frame*CFrame.new(center);self.checks+=1
        local hits=api.Workspace:GetPartsInPart(probe,overlap)
        if hits[1]then self.lastHit=hits[1];self.blocked+=1;return false end
        return true
    end
    function self:Sweep(from,to,mode,ignored)
        if self.closed then return false end
        local size,center=setup(mode,ignored)
        local _,angle=from.Rotation:ToObjectSpace(to.Rotation):ToAxisAngle()
        local steps=math.max(1,math.ceil((to.Position-from.Position).Magnitude/2),math.ceil(math.abs(angle)/(math.pi/16)))
        local previous=from
        if not self:Clear(from,mode,ignored)then return false end
        for i=1,steps do
            local frame=from:Lerp(to,i/steps)
            local a,b=previous*CFrame.new(center),frame*CFrame.new(center)
            local delta=b.Position-a.Position
            if delta.Magnitude>.0001 then
                local hit=api.Workspace:Blockcast(a,size,delta,ray);self.checks+=1
                if hit then self.lastHit=hit.Instance;self.blocked+=1;return false end
            end
            if not self:Clear(frame,mode,ignored)then return false end
            previous=frame
        end
        return true
    end
    function self:Destroy()if self.closed then return end;self.closed=true;probe:Destroy()end
    return self
end
function Movement.path(api,start,finish,guard)
    local profile=guard and guard.profile
    local path=api.PathfindingService:CreatePath({AgentRadius=profile and profile.radius or 1.5,AgentHeight=profile and profile.height or 4,AgentCanJump=false,WaypointSpacing=3})
    local ok=pcall(path.ComputeAsync,path,start,finish)
    local points
    if ok and path.Status==Enum.PathStatus.Success then
        points={start}
        for _,v in ipairs(path:GetWaypoints())do
            if v.Action==Enum.PathWaypointAction.Jump then points=nil;break end
            if(v.Position-points[#points]).Magnitude>.1 then points[#points+1]=v.Position end
        end
        if points and(finish-points[#points]).Magnitude>.1 then points[#points+1]=finish end
    end
    path:Destroy()
    if not points or #points<2 then return nil end
    if guard then
        local previous
        for i=2,#points do
            local a,b=points[i-1],points[i]
            if math.abs(a.Y-start.Y)>.75 or math.abs(b.Y-start.Y)>.75 then return nil end
            local delta=Vector3.new(b.X-a.X,0,b.Z-a.Z)
            if delta.Magnitude>.001 then
                local from=CFrame.lookAt(a+Vector3.new(0,profile.offset,0),a+Vector3.new(0,profile.offset,0)+delta)
                local to=CFrame.new(b+Vector3.new(0,profile.offset,0))*from.Rotation
                if previous and not guard:Sweep(previous,from)then return nil end
                if not guard:Sweep(from,to)then return nil end
                previous=to
            end
        end
    end
    return points
end
function Movement.wander(api,character,model,root,offset,guard)
    local self={active=false,closed=false,busy=false,elapsed=0,phase="Idle"}
    local random=Random.new()
    function self:Start(frame)
        if self.active then return end
        self.active=true;self.anchor=frame;self.home=frame.Position-Vector3.new(0,offset,0)
        self.wait=random:NextNumber(1.5,3.5)
    end
    function self:Destroy()self.closed=true;self.plan=nil end
    function self:Step(dt)
        if not self.active or self.closed then return self.anchor,false,0,false end
        if self.plan then
            self.elapsed+=dt
            local distance=self.elapsed*self.speed
            local frame=self.plan:frame(distance)
            local height=self.jumpAt and Movement.hop((self.elapsed-self.jumpAt)/.65,1.8)or 0
            frame+=Vector3.new(0,height,0)
            if guard and not guard:Sweep(root.CFrame,frame)then
                self.plan=nil;self.anchor=root.CFrame;self.wait=1.5;self.phase="Idle"
                return self.anchor,false,0,false
            end
            if distance>=self.plan.total then
                self.anchor=self.plan:frame(self.plan.total);self.plan=nil;self.wait=random:NextNumber(1.5,4);self.phase="Wandering"
                -- This frame still travels to the endpoint. Settle to idle on the next frame.
                return self.anchor,true,self.speed,false
            end
            self.phase="Wandering"
            return frame,true,self.speed,height>.01
        end
        self.phase="Idle";self.wait-=dt
        if self.wait<=0 and not self.busy then
            self.busy=true
            task.spawn(function()
                for _=1,4 do
                    if self.closed or not model.Parent then break end
                    local angle=random:NextNumber(0,math.pi*2)
                    local radius=random:NextNumber(4,14)
                    local target=self.home+Vector3.new(math.cos(angle),0,math.sin(angle))*radius
                    local floor=Movement.floor(api,character,target)
                    local start=root.Position-Vector3.new(0,offset,0)
                    if floor and math.abs(floor.Y-self.home.Y)<1.5 and(floor-start).Magnitude>3 then
                        local points=Movement.path(api,start,floor,guard)
                        if points and not self.closed and model.Parent then
                            local plan=Movement.plan(points,offset)
                            if plan.total<=35 then
                                self.plan=plan;self.elapsed=0;self.speed=Movement.speed(false)
                                self.jumpAt=nil
                                break
                            end
                        end
                    end
                end
                self.busy=false;self.wait=random:NextNumber(1.5,3)
            end)
        end
        return self.anchor,false,0,false
    end
    return self
end
return Movement
