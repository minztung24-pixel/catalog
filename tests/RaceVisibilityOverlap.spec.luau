-- Run with both live modules: spec(RaceV4, AvatarWearables).
return function(Anatomy,Wearables)
    assert(Anatomy and Wearables,"Race visibility overlap requires RaceV4 and AvatarWearables")
    local function allTransparent(sequence)
        for _,point in ipairs(sequence.Keypoints)do if point.Value~=1 then return false end end
        return true
    end
    for _,raceFirst in ipairs({true,false})do
        for _,releaseRaceFirst in ipairs({true,false})do
            local character=Instance.new("Model")
            local body=Instance.new("Part",character);body.Name="UpperTorso"
            local native=Instance.new("Model",character);native.Name="CyborgWingsV3"
            local part=Instance.new("Part",native);part.Name="RootPart";part.LocalTransparencyModifier=.25
            local weld=Instance.new("Weld",part);weld.Part0=body;weld.Part1=part
            local emitter=Instance.new("ParticleEmitter",part);emitter.Enabled=true
            emitter.Transparency=NumberSequence.new(.2)
            local disabled=Instance.new("Beam",part);disabled.Enabled=false
            local display=Instance.new("Model")
            Instance.new("Part",display).Name="UpperTorso"
            local race=Anatomy.visibility()
            local combat=Wearables.new(character,nil,display,true,true,true)
            local ok,message=xpcall(function()
                if raceFirst then race:hide(native)end
                combat:refresh();combat:sync()
                if not raceFirst then race:hide(native);combat:sync()end
                assert(part.LocalTransparencyModifier==1 and not emitter.Enabled and allTransparent(emitter.Transparency))
                part.LocalTransparencyModifier=0;emitter.Enabled=true;emitter.Transparency=NumberSequence.new(.6)
                task.wait()
                assert(part.LocalTransparencyModifier==1 and not emitter.Enabled and allTransparent(emitter.Transparency),"Native refreshes stay suppressed during the overlap")
                if releaseRaceFirst then
                    race:release(native)
                    combat:sync()
                    assert(part.LocalTransparencyModifier==1 and not emitter.Enabled,"Restoring the race must leave combat's source hidden")
                    local copy=combat.entries[native].copy.RootPart
                    assert(copy.ParticleEmitter.Enabled and not allTransparent(copy.ParticleEmitter.Transparency),"The combat mirror regains the original FX after race restoration")
                    assert(not copy.Beam.Enabled,"Initially disabled effects must stay disabled")
                    combat:close()
                else
                    combat:close()
                    assert(part.LocalTransparencyModifier==1 and not emitter.Enabled and allTransparent(emitter.Transparency),"Closing combat cannot release race suppression")
                    part.LocalTransparencyModifier=0;emitter.Enabled=true;emitter.Transparency=NumberSequence.new(.6)
                    task.wait()
                    assert(part.LocalTransparencyModifier==1 and not emitter.Enabled and allTransparent(emitter.Transparency),"The remaining race owner still enforces particle and body suppression")
                    race:release(native)
                end
                assert(part.LocalTransparencyModifier==.25 and emitter.Enabled and not disabled.Enabled,"The final owner restores native visibility instead of another owner's hidden snapshot")
                assert(math.abs(emitter.Transparency.Keypoints[1].Value-.2)<.000001,"Restore original particle transparency")
                assert(native:GetAttribute("BloxCatalogVisualHidden")==nil)
            end,debug.traceback)
            race:close();combat:close();character:Destroy();display:Destroy()
            assert(ok,message)
        end
    end
    return "Race selection/combat overlap: both acquire/release orders and particle enforcement passed"
end
