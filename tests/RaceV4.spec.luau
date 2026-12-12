return function(Anatomy)
    local proxy=Instance.new("Model");proxy.Name="SharkTail"
    local part=Instance.new("Part",proxy);part.Name="RootPart";part.LocalTransparencyModifier=.25
    local emitter=Instance.new("ParticleEmitter",part);emitter.Enabled=true
    local beam=Instance.new("Beam",part);beam.Enabled=false
    proxy:SetAttribute("Owner","LocalFixture");proxy:SetAttribute("WeldTo","LowerTorso")
    assert(Anatomy.race(proxy)=="Shark"and Anatomy.ownedProxy(proxy,{Name="LocalFixture"}))
    assert(not Anatomy.ownedProxy(proxy,{Name="OtherFixture"}),"Never claim another player's proxy")
    proxy.Name="AngelWingsV3";assert(Anatomy.race(proxy)=="Angel")
    proxy.Name="BunnyEars";assert(Anatomy.race(proxy)=="Rabbit")
    proxy.Name="CyborgWingsV3";assert(Anatomy.race(proxy)=="Cyborg")
    assert(Anatomy.ready(proxy),"Equipped appearance does not require RaceTransformed or gear")
    local pending=Instance.new("MeshPart",proxy)
    assert(not Anatomy.ready(proxy),"Do not retain a native mesh-loader placeholder")
    pending:Destroy()
    proxy.Name="UnrelatedCosmetic";assert(not Anatomy.race(proxy)and not Anatomy.ownedProxy(proxy,{Name="LocalFixture"}))
    proxy.Name="SharkTail"
    local world=Instance.new("Folder");proxy.Parent=world
    local visibility=Anatomy.visibility()
    visibility:hide(proxy)
    assert(part.LocalTransparencyModifier==1 and not emitter.Enabled and not beam.Enabled)
    assert(emitter.Transparency.Keypoints[1].Value==1,"Explicit native Emit calls must stay invisible too")
    part.LocalTransparencyModifier=0;emitter.Enabled=true
    task.wait()
    assert(part.LocalTransparencyModifier==1 and not emitter.Enabled,"Native refreshes cannot expose a hidden race")
    local late=Instance.new("Trail");late.Enabled=true;late.Parent=part
    task.wait();assert(not late.Enabled,"Suppress effects added after their proxy was hidden")
    visibility:release(proxy)
    assert(part.LocalTransparencyModifier==.25 and emitter.Enabled and not beam.Enabled and late.Enabled,"Restore original values, including effects that started disabled")
    assert(proxy:GetAttribute("BloxCatalogVisualHidden")==nil)
    assert(emitter.Transparency.Keypoints[1].Value==0,"Restore the native particle transparency")
    part.LocalTransparencyModifier=.5;emitter.Enabled=false
    visibility:hide(proxy);visibility:close();visibility:close()
    assert(part.LocalTransparencyModifier==.5 and not emitter.Enabled,"Cleanup is idempotent and preserves the second snapshot")
    for _,raceFirst in ipairs({true,false})do
        for _,releaseRaceFirst in ipairs({true,false})do
            local raceOwner=Anatomy.visibility();local mirrorOwner={}
            part.LocalTransparencyModifier=.25;emitter.Enabled=true;emitter.Transparency=NumberSequence.new(.2)
            if raceFirst then raceOwner:hide(proxy)end
            Anatomy.hide(mirrorOwner,part,"LocalTransparencyModifier",1)
            Anatomy.hide(mirrorOwner,emitter,"Enabled",false)
            if not raceFirst then raceOwner:hide(proxy)end
            assert(Anatomy.baseline(part,"LocalTransparencyModifier")==.25 and Anatomy.baseline(emitter,"Enabled"),"Both owners must read the native baseline")
            assert(math.abs(Anatomy.baseline(emitter,"Transparency").Keypoints[1].Value-.2)<.000001)
            local function releaseMirror()
                Anatomy.release(mirrorOwner,part);Anatomy.release(mirrorOwner,emitter)
            end
            if releaseRaceFirst then
                raceOwner:release(proxy)
                assert(part.LocalTransparencyModifier==1 and not emitter.Enabled,"Race restoration cannot release a displayed-body owner's suppression")
                assert(math.abs(emitter.Transparency.Keypoints[1].Value-.2)<.000001,"Only race selection owns particle transparency suppression")
                releaseMirror()
            else
                releaseMirror()
                part.LocalTransparencyModifier=0;emitter.Enabled=true;emitter.Transparency=NumberSequence.new(.6)
                task.wait()
                assert(part.LocalTransparencyModifier==1 and not emitter.Enabled and emitter.Transparency.Keypoints[1].Value==1,"Race enforcement survives the other owner's release")
                raceOwner:release(proxy)
            end
            assert(part.LocalTransparencyModifier==.25 and emitter.Enabled and not beam.Enabled)
            assert(math.abs(emitter.Transparency.Keypoints[1].Value-.2)<.000001)
            releaseMirror();raceOwner:close()
        end
    end
    world:Destroy()
    assert(not Anatomy.state and not Anatomy.template,"Anatomy selection must not gate on or fabricate Awakening state")
    return "Equipped native anatomy, hydration, proxy ownership and visibility lifecycle passed"
end
