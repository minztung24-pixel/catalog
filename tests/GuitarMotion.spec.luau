return function(Combat)
    local function clip(id)
        local animation=Instance.new("Animation");animation.AnimationId="rbxassetid://"..id;return animation
    end
    local run={Animation=clip(10),Priority=Enum.AnimationPriority.Core,Looped=true,WeightCurrent=1,Speed=1.7,TimePosition=.4}
    local jump={Animation=clip(11),Priority=Enum.AnimationPriority.Action,Looped=false,WeightCurrent=.8,Speed=1,TimePosition=.2}
    local hold={Animation=clip(1),Priority=Enum.AnimationPriority.Action,Looped=true,WeightCurrent=.25,Speed=1,TimePosition=.3}
    local active={run};local created={}
    local source={GetPlayingAnimationTracks=function()return active end}
    local target={LoadAnimation=function(_,animation)
        local track={Animation=animation,TimePosition=0,IsPlaying=false}
        function track:Play(_,weight,speed)self.IsPlaying=true;self.weight=weight;self.speed=speed end
        function track:AdjustWeight(weight)self.weight=weight end
        function track:AdjustSpeed(speed)self.speed=speed end
        function track:Stop()self.IsPlaying=false end
        function track:Destroy()self.destroyed=true end
        table.insert(created,track);return track
    end}
    local motion=Combat.guitarMotion(source,target,{Moveset={OffensiveIdle={AnimationId="rbxassetid://1"},Shoot={AnimationId="rbxassetid://2"}}})
    assert(motion:sync()==1 and #created==1 and created[1].TimePosition==.4 and created[1].speed==1.7)
    active={run,jump}
    assert(math.abs(motion:sync()-.2)<.0001 and #created==2,"Jump/dash blends must override the stationary guitar hold")
    run.TimePosition=.9;run.WeightCurrent=.3
    active={run,hold}
    assert(motion:sync()==.25 and #created==2 and created[2].destroyed,"Native hold weight wins; no duplicate weapon animation is mirrored")
    assert(motion.hold==hold,"The hold phase comes from the native weapon track")
    assert(created[1].TimePosition==.9 and created[1].weight==.3,"Movement phase and blend update after equip")
    motion:close();assert(created[1].destroyed and not next(motion.tracks))
    run.Animation:Destroy();jump.Animation:Destroy();hold.Animation:Destroy()
    return true
end
