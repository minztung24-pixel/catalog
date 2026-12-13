return function(Preview)
    local function fixture(transformed,contact)
        local model=Instance.new("Model")
        local root=Instance.new("Part",model);root.Name="HumanoidRootPart";root.CFrame=CFrame.new(0,5,0)
        Instance.new("Humanoid",model)
        local tool=Instance.new("Tool",model)
        local victim=Instance.new("Model")
        local victimRoot=Instance.new("Part",victim);victimRoot.Name="HumanoidRootPart";victimRoot.CFrame=CFrame.new(0,5,-30)
        if contact then Instance.new("Humanoid",victim)end
        local actor={render=model,renderRoot=root,tool=tool,holds={},transformed=transformed,
            aimGoal=victimRoot.Position,aimHit={Instance=victimRoot}}
        local clock,queue,events,tracks=0,{},{},{}
        local function later(delay,callback)table.insert(queue,{clock+delay,callback})end
        function actor:deferVisual(delay,callback)later(delay,callback)end
        function actor:chargeVisual(_,_,_,release)self.release=release end
        local function advance(duration)
            local goal=clock+duration
            while true do
                table.sort(queue,function(a,b)return a[1]<b[1]end)
                if not queue[1]or queue[1][1]>goal then break end
                local next=table.remove(queue,1);clock=next[1];next[2]()
            end
            clock=goal
        end
        local context={player="fixture",later=later}
        context.play=function(name)
            local track={name=name,Length=1,TimePosition=.98,speed=1}
            function track:AdjustSpeed(value)self.speed=value end
            tracks[#tracks+1]=track;return track
        end
        context.emit=function(name,payload,complete)events[#events+1]={name=name,payload=payload,complete=complete}end
        context.dash=function(goal,duration)actor.dash={goal=goal,duration=duration}end
        context.makeProxy=function()
            local proxy=Instance.new("Model",model);local part=Instance.new("Part",proxy);part.CFrame=root.CFrame
            actor.proxy=part;return proxy,part
        end
        context.moveProxy=function(proxy,frame,duration)
            events[#events+1]={name="move",frame=frame,duration=duration};proxy.CFrame=frame
        end
        context.finishProxy=function(proxy)proxy:Destroy();actor.proxyClosed=true end
        return actor,context,events,tracks,advance,function()model:Destroy();victim:Destroy()end
    end
    do
        local actor,context,events,tracks,advance,close=fixture(false,false)
        Preview.skill(actor,"Z",true,context);advance(.02)
        assert(tracks[1].speed==0,"Holding Z preserves the authored end pose")
        actor.aimGoal=Vector3.new(4,5,-40)
        actor.release()
        assert(#events==1 and not events[1].payload.holding.Value,"End drops the hold before any orb is launched")
        events[1].complete()
        assert(#events==4 and tracks[1].speed==1,"Only completed ZCharge can hand its orb position to the three throws")
        for index=1,3 do
            local event=events[index+1]
            assert(event.name=="Z"and event.payload.index==index and event.payload.raycastHitSomething)
            assert(event.payload.goalPos==actor.aimGoal and not event.payload.victimRoot,"Release-time wall contact must reach native impact FX")
        end
        close()
    end
    do
        local actor,context,events,_,advance,close=fixture(false,false)
        Preview.skill(actor,"X",true,context)
        assert(events[1].name=="X"and events[1].payload.ID==1 and events[1].payload.Character==actor.render)
        actor.release();events[1].complete()
        local points=events[2].payload.DashPoints
        assert(events[2].name=="X"and events[2].payload.ID==2)
        assert(points[2].X>0 and points[3].X<0 and points[4].Position==actor.aimGoal,"Native X receives a real alternating zigzag ending at the aimed point")
        advance(.36)
        assert(events[3].payload.ID==3 and events[3].payload.CFrame==points[4],"X impact follows the final segment")
        close()
    end
    for _,transformed in ipairs({false,true})do
        local actor,context,events,_,advance,close=fixture(transformed,true)
        local original=actor.renderRoot.CFrame
        Preview.skill(actor,"F",true,context)
        assert(events[1].name=="FCharge"and events[1].payload.transformed==transformed)
        actor.release()
        assert(events[2].name==(transformed and "FTransformed"or "F")and actor.dash)
        advance(.5)
        assert(events[3].name==(transformed and "FSlashesTransformed"or "FSlashes"))
        advance(.5)
        local hits=0
        for _,event in ipairs(events)do if event.name=="FHit"then
            hits+=1;assert(event.payload.index==hits and event.payload.victimRoot and event.payload.transformed==transformed)
        end end
        assert(hits==(transformed and 4 or 3),"F contact dispatches each native hit phase")
        assert(actor.renderRoot.CFrame==original,"Skill FX never move the source actor; dashes use a proxy")
        close()
    end
    do
        local actor,context,events,_,advance,close=fixture(true,true)
        Preview.skill(actor,"X",false,context)
        actor.release()
        assert(events[1].payload.ID==2 and events[1].payload.Character~=actor.render)
        actor.proxy.CFrame=CFrame.new(actor.aimGoal)
        events[1].complete()
        assert(events[2].payload.ID==3 and events[2].payload.RiseCF.LookVector.Y>.99,"Enhanced X rises through its native FX phase")
        advance(2);assert(not actor.proxyClosed,"A delayed native phase must retain its proxy until completion")
        events[2].complete()
        assert(actor.proxyClosed and events[#events].payload.ID==4,"Enhanced X lands only after the native rise/fall phase completes")
        close()
    end
    do
        local actor,context,events,_,advance,close=fixture(true,true)
        Preview.skill(actor,"Z",false,context);actor.release();advance(.5)
        assert(events[1].name=="ZTransformed"and events[2].name=="ZTransformedHit")
        local payload=events[2].payload
        assert(payload.victimRoot and #payload.pelletTargetPositions==payload.numPellets and payload.pelletFliesFor>0,"Enhanced Z contact supplies the native pellet contract")
        close()
    end
    local rig=Instance.new("Model")
    local root=Instance.new("Part",rig)
    for _,name in ipairs({"Arm.L.001","Arm.R.001"})do local bone=Instance.new("Bone",root);bone.Name=name;bone.CFrame=CFrame.new(3,2,1)end
    local attachments=Preview.effectHands(rig)
    root.CFrame=CFrame.new(12,8,-4);rig:FindFirstChild('Arm.L.001',true).Transform=CFrame.new(1,0,0)
    attachments:sync()
    assert(rig.LeftHand.CFrame==rig:FindFirstChild('Arm.L.001',true).TransformedWorldCFrame and rig.RightHand.Transparency==1,"Native held effects follow animated fox forelegs without requiring a humanoid hand")
    attachments:close();assert(not rig:FindFirstChild('LeftHand'));rig:Destroy()
    assert(Preview.foxLocomotion(Enum.HumanoidStateType.Jumping,Vector3.new(0,50,0))=="KitsuneJump")
    assert(Preview.foxLocomotion(Enum.HumanoidStateType.Freefall,Vector3.new(0,-50,0))=="KitsuneFall")
    assert(Preview.foxLocomotion(Enum.HumanoidStateType.Running,Vector3.zero)=="KitsuneIdle")
    assert(Preview.foxLocomotion(Enum.HumanoidStateType.Running,Vector3.new(12,0,0))=="KitsuneRun")
    for _,direction in ipairs({Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis})do
        assert(Preview.foxDash(CFrame.identity,direction)==({[Vector3.xAxis]="FullKitsuneDashRight",[-Vector3.xAxis]="FullKitsuneDashLeft",[Vector3.zAxis]="FullKitsuneDashBack",[-Vector3.zAxis]="FullKitsuneDashForward"})[direction])
    end
    return "Kitsune hold/release, wall impact, enhanced phases and directional locomotion passed"
end
