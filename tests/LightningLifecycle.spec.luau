-- Run with the isolated preview/FX fixture; no server calls or owned tools.
return function(Lightning,player)
    local actor=Lightning.new(player,function()return player.Character end)
    local tool=Instance.new("Tool");tool.RequiresHandle=false;tool.Parent=player.Character
    local metadata={Cooldown={TAP=.1,Z=0,X=8,C=12,V=28.5,F=0}}
    local owner
    local ok,why=xpcall(function()
        actor:attach(tool,metadata)
        owner=actor.driver.owner
        assert(owner and owner.Parent,"Base attach cleanup must finish before the palette owner is created")
        assert(owner.LightningFruitVFXColor.Default and owner.LightningFruitVFXColor.Shifted)
        for _,key in ipairs({"M1","Z","X","C","V","F"})do
            actor.busyUntil=0;actor.cooldowns[key]=0
            assert(actor:cast(key,false))
            assert(owner:GetAttribute("FX_"..key),"Missing valid payload for "..key)
        end
        actor:detach()
        assert(not actor.driver.owner)
        actor.driver:update(actor)
        actor:attach(tool,metadata)
        assert(actor.driver.owner and actor.driver.owner~=owner)
        actor.driver.owner:Destroy()
    end,debug.traceback)
    actor:close();tool:Destroy();if owner then owner:Destroy()end
    assert(ok,why);return true
end
