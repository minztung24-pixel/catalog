return function(Clips)
    local defaults=Clips.resolve(nil,nil,"R15")
    assert(defaults.idle and defaults.fallbackIdle)
    local ids={walk="11",run="11",idle="12",jump="13",fall="14",fallbackWalk="11",fallbackRun="11",fallbackIdle="12",fallbackJump="13",fallbackFall="14",rig="R15",blox=true}
    for _,idle in ipairs({false,true})do
        local loaded={}
        local animator={LoadAnimation=function(_,animation)
            local t={Animation=animation,Length=1,IsPlaying=false,plays=0}
            function t:Play(_,_,rate)self.IsPlaying=true;self.Speed=rate;self.plays+=1 end
            function t:Stop()self.IsPlaying=false end
            function t:AdjustSpeed(rate)self.Speed=rate end
            function t:Destroy()self.destroyed=true end
            table.insert(loaded,t);return t
        end}
        local controller={FindFirstChildOfClass=function()return animator end}
        local model={FindFirstChildOfClass=function()return controller end,IsDescendantOf=function()return true end}
        local api={Instance=Instance,Enum=Enum,Workspace=workspace,playIdle=idle,clock=os.clock,task={spawn=function(fn)fn()end,wait=task.wait}}
        local driver=Clips.create(api,model,ids,function()return true end)
        assert(driver:Step({grounded=true,speed=18,amount=1,running=false})and driver.pose=="walk")
        local walk=driver.active
        assert(walk.Speed==1)
        assert(driver:Step({grounded=true,speed=18,amount=1,running=false})and walk.plays==1,"Do not restart a moving gait every frame")
        local resting=driver:Step({grounded=true,speed=0,amount=0})
        if idle then
            assert(resting and driver.pose=="idle"and driver.active.Looped and driver.active.Priority==Enum.AnimationPriority.Idle)
            assert(not walk.IsPlaying,"Replace the walking clip with a living idle pose after arrival")
        else assert(not resting and not driver.active,"Keep the existing behavior for companion mirroring")end
        assert(driver:Step({grounded=true,speed=18,amount=1,running=false})and driver.pose=="walk"and walk.plays==2)
        driver:Destroy()
        for _,track in ipairs(loaded)do assert(track.destroyed and not track.IsPlaying)end
    end
    return true
end
