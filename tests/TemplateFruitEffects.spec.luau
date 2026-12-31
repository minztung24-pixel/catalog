return function(Equipment,FruitVisuals)
    local tool=Instance.new("Tool");tool:SetAttribute("ItemId",1771);tool:SetAttribute("BloxCatalogOwned",true)
    local part=Instance.new("Part",tool);part.Name="Handle"
    local halo=Instance.new("ParticleEmitter",part);halo.Name="Halo";halo.Enabled=false
    halo:SetAttribute("HybridTemplateEffectEnabled",true)
    local burst=Instance.new("ParticleEmitter",part);burst.Name="Burst";burst.Enabled=false;burst:SetAttribute("EmitCount",3)
    local beam=Instance.new("Beam",part);beam.Enabled=false;beam:SetAttribute("HybridTemplateEffectEnabled",true)
    local hidden=Instance.new("PointLight",part);hidden.Enabled=true;hidden:SetAttribute("HybridTemplateEffectEnabled",false)
    local meta=FruitVisuals.metadata(tool)
    assert(#meta.effectStates==3,"Remember only explicit template effect states")
    local copy=tool:Clone()
    for _,node in ipairs(copy:GetDescendants())do for key in pairs(node:GetAttributes())do node:SetAttribute(key,nil)end end
    FruitVisuals.restore(copy,meta,"1771")
    assert(copy.Handle.Halo:GetAttribute("BloxCatalogEffectEnabled")==true,"Restore state removed by export")
    local binding=Equipment.fruitEffects(copy)
    binding:setActive(true)
    assert(copy.Handle.Halo.Enabled and copy.Handle.Beam.Enabled,"Held/reward copies must show recorded halo and beams")
    assert(not copy.Handle.Burst.Enabled,"Do not turn marker bursts into continuous emitters")
    assert(not copy.Handle.PointLight.Enabled,"An explicitly disabled effect must stay disabled")
    assert(not halo.Enabled and not beam.Enabled and hidden.Enabled,"Never mutate source template")
    binding:setActive(false)
    assert(not copy.Handle.Halo.Enabled and not copy.Handle.Beam.Enabled and copy.Handle.PointLight.Enabled,"Restore stored state on deactivation")
    binding:setActive(true);binding:close();binding:setActive(true)
    assert(not copy.Handle.Halo.Enabled,"Closed bindings cannot relight a discarded preview")
    local foreign=tool:Clone();foreign:SetAttribute("BloxCatalogOwned",nil)
    local untouched=Equipment.fruitEffects(foreign);untouched:setActive(true)
    assert(not foreign.Handle.Halo.Enabled,"Only animate Catalog-owned visuals")
    local invalid=game.HttpService:JSONDecode(game.HttpService:JSONEncode(meta))
    invalid.effectStates[1].node=1
    assert(not pcall(FruitVisuals.restore,tool,invalid,"1771"),"Reject non-effect state targets")
    binding:close();untouched:close();foreign:Destroy();copy:Destroy();tool:Destroy()
    return true
end
