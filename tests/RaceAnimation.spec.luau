return function(States,V4)
    for name,animation in pairs({AngelWingsV3="AngelWingsV3",SkypieaV2="AngelWingsV2",BunnyEars="BunnyEars",SharkTail="SharkmanIdle"})do
        local model=Instance.new("Model");model.Name=name
        local root=Instance.new("Part",model)
        local idle=Instance.new("Animation",root);idle.Name=animation
        assert(States.raceAnimation(model)==idle,name.." must use its authored idle")
        model:Destroy()
    end
    local character=Instance.new("Model")
    assert(V4.captureVersion(character)==1)
    local active=Instance.new("BoolValue",character);active.Name="RaceTransformed"
    assert(V4.captureVersion(character)==1)
    active.Value=true;assert(V4.captureVersion(character)==4)
    assert(not V4.preferCapture(1,10,4,2),"Base anatomy must never replace a V4 capture")
    assert(V4.preferCapture(4,2,1,10),"Verified V4 must replace a larger base sample")
    assert(not V4.preferCapture(4,1,4,2),"Do not replace a complete set with fewer pieces")
    character:Destroy();return true
end
