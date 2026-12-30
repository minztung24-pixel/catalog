return function(Gear)
    for _,kind in ipairs({"R6","R15"})do
        local rig=Instance.new("Model");rig.Parent=workspace
        local upper=Instance.new("Part",rig);upper.Name=kind=="R6"and "Torso"or "UpperTorso";upper.Size=Vector3.new(2,2,1);upper.CFrame=CFrame.new(0,-400,0);upper.Anchored=true;upper.Transparency=1
        local hip=upper
        if kind=="R15"then
            hip=Instance.new("Part",rig);hip.Name="LowerTorso";hip.Size=Vector3.new(2,.4,1);hip.CFrame=upper.CFrame*CFrame.new(0,-1.2,0);hip.Anchored=true;hip.Transparency=1
            local attachment=Instance.new("Attachment",hip);attachment.Name="LeftHipRigAttachment";attachment.Position=Vector3.new(-.5,-.2,0)
        end
        local gear
        local ok,why=xpcall(function()
            gear=Gear.new(rig,nil,{sword="Triple Dark Blade"})
            local sword=rig.CloneEquipment.CompanionSword
            assert(sword:GetAttribute("PoseSource")=="Reference hip attachment")
            local guard=sword.Right.DarkBlade:FindFirstChild("gold.002")
            local attachment=hip:FindFirstChild("LeftHipRigAttachment")
            local hipPoint=attachment and attachment.Position or Vector3.new(-hip.Size.X/2,-hip.Size.Y/2,0)
            local expected=Vector3.new(-hip.Size.X/2-.15,hipPoint.Y+.25,.1)
            local actual=hip.CFrame:PointToObjectSpace(guard.Position)
            assert((actual-expected).Magnitude<.01,"Visible crossguard must meet the hip rather than float behind the back")
            assert(actual.X<-hip.Size.X/2 and math.abs(actual.Z)<.3,"The visible guard must sit outside the body, not on its inner hip joint")
            assert(#gear.tracks==6,"All three blades keep their native idle animations")
            local before=guard.Position
            hip.CFrame+=Vector3.new(3,0,0);gear:sync()
            assert((guard.Position-before-Vector3.new(3,0,0)).Magnitude<.01,"The hip mount must follow the pelvis")
            gear:close();gear=Gear.new(rig,nil,{sword="Dark Blade V1"},{singleSwordMount="Back"})
            local single=rig.CloneEquipment.CompanionSword
            assert(single:GetAttribute("PoseSource")=="Dark Blade back attachment","Trade's single Dark Blade must not use the Triple hip mount")
            local singleGuard=single.Right.DarkBlade:FindFirstChild("gold.002")
            local mounted
            for _,entry in ipairs(gear.entries)do if entry.part==singleGuard then mounted=entry.body end end
            assert(mounted==upper and #gear.tracks==2,"Single Dark Blade follows the upper body and retains both animation tracks")
        end,debug.traceback)
        if gear then gear:close()end
        rig:Destroy();assert(ok,kind..": "..tostring(why))
    end
    return true
end
