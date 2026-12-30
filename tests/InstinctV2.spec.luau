return function(Vision)
    assert(Vision.ratio(50,100)==.5 and Vision.ratio(110,100)==1 and Vision.ratio(-1,100)==0)
    assert(Vision.ratio(0/0,100)==0 and Vision.ratio(10,0)==0)
    local model=Instance.new("Model");model.Name="ObservationFixture"
    local root=Instance.new("Part",model);root.Name="HumanoidRootPart";root.Anchored=true
    root.Position=game.Players.LocalPlayer.Character.HumanoidRootPart.Position+Vector3.new(5,0,0)
    Instance.new("Humanoid",model)
    model:SetAttribute("Sword","Triple Dark Blade");model:SetAttribute("Gun","Skull Guitar");model:SetAttribute("Race","Cyborg")
    model:SetAttribute("Energy",75);model:SetAttribute("MaxEnergy",100)
    model.Parent=workspace.CurrentCamera;game.CollectionService:AddTag(model,"BloxCatalogObservationTarget")
    local controller=Vision.new(game.Players.LocalPlayer)
    local ok,why=xpcall(function()
        local rows=Vision.equipment(model);assert(#rows==3 and rows[1].name=="Triple Dark Blade"and rows[1].item)
        assert(Vision.targets(game.Players.LocalPlayer)[model],"Discover a local clone outside workspace.Characters")
        assert(controller:toggle());controller:update()
        local entry=assert(controller.entries[model]);assert(entry.energy.Size.X.Scale==.75)
        assert(entry.gear.Text:find("Triple Dark Blade",1,true)and #entry.icons:GetChildren()>=2)
        model:SetAttribute("Sword","Dark Blade");controller:update();assert(entry.gear.Text:find("Dark Blade",1,true))
        assert(not controller:toggle());assert(next(controller.entries)==nil and not root:FindFirstChild("BloxCatalogInstinctV2"))
        controller:toggle();model:Destroy();controller:update();assert(not controller.entries[model])
    end,debug.traceback)
    controller:close();model:Destroy();assert(ok,why);return true
end
