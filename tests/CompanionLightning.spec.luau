return function(Lightning)
    local player=game.Players.LocalPlayer
    local palette=player:FindFirstChild("LightningFruitVFXColor")
    local original=palette and palette:GetAttributes()
    local rig=Instance.new("Model",workspace);rig.Name="CompanionLightningFixture"
    local root=Instance.new("Part",rig);root.Name="HumanoidRootPart";root.Anchored=true;root.CFrame=CFrame.new(0,-400,0)
    local human=Instance.new("Humanoid",rig)
    local fx
    local ok,why=xpcall(function()
        fx=Lightning.companion(rig,464)
        assert(fx.skin==464 and fx.owner.Parent==rig)
        assert(#fx.owner.LightningOrbs:GetChildren()==4,"Applied Lightning keeps all four native passive orbs")
        assert(fx.owner.LightningFruitVFXColor.Default and fx.owner.LightningFruitVFXColor.Shifted)
        assert(root:GetAttribute("LightningSkin")==nil,"Companion FX cannot rewrite the source character's skin state")
        if palette then for key,value in pairs(original)do assert(palette:GetAttribute(key)==value)end end
        fx:close();assert(fx.owner.Parent==nil and rig.Parent==workspace,"Closing a passive must not destroy its clone")
        fx=Lightning.companion(rig,461);assert(fx.skin==461);fx:close()
    end,debug.traceback)
    if fx then fx:close()end;rig:Destroy();assert(ok,why)
    return true
end
