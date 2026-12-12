return function(Combat)
    assert(Combat.supports(1240)and Combat.supports(1238)and Combat.supports(1108)and not Combat.supports(1250))
    local native={Lvl={Z=125,X=250,C=350},Cooldown={Z=4},Cost={},Cap=600}
    assert(Combat.combat(1240,native)==native,"Streamed Godhuman timings must take precedence over preview defaults")
    assert(Combat.combat(1240).Lvl.C==350)
    local guitar=Combat.combat(1238,nil)
    assert(guitar.Lvl.Z==150 and guitar.Lvl.X==300 and guitar.Cooldown.Z==7 and guitar.Cap==300,"A new account uses the exact previously captured Skull Guitar metadata")
    assert(Combat.combat(1238,{}).Lvl.X==300 and Combat.combat(1238,native)==native,"Empty replication data uses the snapshot; valid native data takes precedence")
    local sanguine=Combat.combat(1108,{})
    assert(sanguine.Lvl.Z==125 and sanguine.Lvl.X==250 and sanguine.Lvl.C==350 and sanguine.Cap==275)
    assert(sanguine.Cooldown.Z==5 and sanguine.Cooldown.X==7 and sanguine.Cooldown.C==11,"Unowned Sanguine uses captured combat data")
    local nativeSanguine={Lvl={Z=125,X=250,C=350},Cooldown={Z=5,X=7,C=11},Cost={Z=25,X=35,C=75},Cap=275}
    assert(Combat.combat(1108,nativeSanguine)==nativeSanguine,"Streamed Sanguine combat data takes precedence")
    assert(Combat.combat(1108,{Lvl={Z=125,X=250},Cooldown={},Cost={},Cap=275})==sanguine,"An incomplete streamed table must not hide C on an unowned account")
    assert(Combat.combat(1108,native)==sanguine,"A streamed level table without skill timings/costs must use the complete snapshot")
    local clips=Combat.sanguineDefinition(nil)
    for index,id in ipairs({14586873525,14586874599,14586875624,14586877813})do
        assert(clips.Moveset.Basic[index].AnimationId=="rbxassetid://"..id,"All four owned-reference M1s exist without a native tool")
    end
    assert(clips.Moveset.Actions.Idle.AnimationId=="rbxassetid://14586872029")
    local captured={Moveset={Basic={{AnimationId="rbxassetid://123",SpeedMult=1.2}},Actions={Idle={AnimationId="rbxassetid://14586872029 "}}}}
    local streamed=Combat.sanguineDefinition(captured)
    assert(streamed.Moveset.Basic[1]==captured.Moveset.Basic[1]and streamed.Moveset.Basic[4].AnimationId==clips.Moveset.Basic[4].AnimationId)
    assert(streamed.Moveset.Actions.Idle.AnimationId==clips.Moveset.Actions.Idle.AnimationId and captured.Moveset.Actions.Idle.AnimationId:sub(-1)==" ","Normalize the native idle without mutating WeaponData")
    local tool=Instance.new("Tool");local character=Instance.new("Model")
    tool.Name="Skull Guitar"
    local slots=Instance.new("Folder")
    local other=Instance.new("Frame",slots);other:SetAttribute("ItemName","Dark Blade")
    local slot=Instance.new("Frame",slots);slot:SetAttribute("ItemName",tool.Name)
    local calls=0
    local controller={PlayCooldownAnimation=function(_,actual,name,key,duration)
        calls+=1;assert(actual==slot and name==tool.Name and key=="n/a"and duration==1.5)
    end}
    assert(Combat.guitarReload(slots,tool,controller,1.5)and calls==0,"Cooldown UI must not delay the projectile")
    task.wait();assert(calls==1)
    assert(not Combat.guitarReload(nil,tool,controller,1.5)and calls==1)
    slots:Destroy()
    character:SetAttribute("GunCooldown",.2);character:SetAttribute("AllCooldown",.1)
    assert(math.abs(Combat.cooldown(native,"Z",tool,character,"Gun")-4.2)<.0001)
    assert(Combat.cooldown(native,"M1",tool,character,"Gun")==1.5)
    native.Cooldown.Z=0/0
    assert(not pcall(Combat.cooldown,native,"Z",tool,character,"Gun"),"Invalid cooldowns cannot strand a hotbar ability")
    local hand=Instance.new("Part",character);hand.Name="RightHand";hand.CFrame=CFrame.new(5,3,-2)
    local motor=Combat.guitarMotor(character,hand)
    assert(Combat.guitarMotor(character,hand)==motor,"Reuse one animated guitar joint")
    local rest=Combat.guitarFrame(hand,motor)
    motor.Transform=CFrame.new(0,2,0)*CFrame.Angles(0,.8,0)
    assert((Combat.guitarFrame(hand,motor).Position-rest.Position).Magnitude>1.9,"The native animated weapon joint must affect the rendered grip")
    local template=Instance.new("Model");local right=Instance.new("Folder",template);right.Name="Right"
    local handle=Instance.new("Part",right);handle.Name="Handle"
    local emitter=Instance.new("ParticleEmitter",handle);emitter.Enabled=true
    local beam=Instance.new("Beam",handle);beam.Enabled=true
    local trail=Instance.new("Trail",handle);trail.Enabled=false
    local light=Instance.new("PointLight",handle);light.Enabled=true
    local visual=Combat.guitarModel(template)
    assert(visual.model.Right.Handle.ParticleEmitter.Enabled and visual.model.Right.Handle.Beam.Enabled,"Held guitar keeps the original particle and lightning effects")
    assert(not visual.model.Right.Handle.Trail.Enabled and visual.model.Right.Handle.PointLight.Enabled,"Preserve each effect's source state")
    assert(emitter.Enabled and beam.Enabled,"Preparing a preview must not change the native model or skill templates")
    emitter.Enabled=false;beam.Enabled=false
    local captured=Combat.guitarModel(template)
    assert(captured.model.Right.Handle.ParticleEmitter.Enabled and captured.model.Right.Handle.Beam.Enabled,"Old disabled captures regain particles and lightning")
    assert(not emitter.Enabled and not beam.Enabled,"Restoring preview effects leaves the saved source unchanged")
    captured.model:Destroy()
    visual.model:Destroy();template:Destroy()
    tool:Destroy();character:Destroy()
    return true
end
