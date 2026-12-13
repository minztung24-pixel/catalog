return function(Wearables)
    for _,id in ipairs({1516,1525})do
        local real=Instance.new("Model");local torso=Instance.new("Part",real);torso.Name="UpperTorso"
        local source=Instance.new("Model");Instance.new("Part",source).Name="UpperTorso"
        local display=Instance.new("Model");Instance.new("Part",display).Name="UpperTorso"
        local tool=Instance.new("Tool",real);tool.Name="Magnet";tool.ToolTip="Fruits";tool:SetAttribute("ItemId",id)
        local fruit=Instance.new("Model",tool);fruit.Name="Fruit"
        local part=Instance.new("Part",fruit);part.Name="Handle"
        local weld=Instance.new("Weld",part);weld.Part0=torso;weld.Part1=part
        local emitter=Instance.new("ParticleEmitter",part);emitter.Enabled=true;emitter.Transparency=NumberSequence.new(.3)
        local controller=Wearables.new(real,source,display,false,true)
        controller:refresh();controller:sync()
        local copy=display:FindFirstChildWhichIsA("ParticleEmitter",true)
        assert(copy and emitter.Enabled and copy.Enabled,"Applied Magnet mirrors FX without overwriting its native Enabled state")
        assert(emitter.Transparency.Keypoints[1].Value==1 and math.abs(copy.Transparency.Keypoints[1].Value-.3)<.001,"Hide only original emission and retain the displayed transparency")
        emitter.Enabled=false;controller:sync();assert(not copy.Enabled,"Native off transitions must reach the applied fruit")
        emitter.Enabled=true;controller:sync();assert(copy.Enabled,"Native on transitions must reach the applied fruit")
        controller:close();assert(emitter.Enabled and math.abs(emitter.Transparency.Keypoints[1].Value-.3)<.001)
        real:Destroy();source:Destroy();display:Destroy()
    end
    return "Applied Magnet/base skin preserve native FX on/off transitions and restore rendering suppression"
end
