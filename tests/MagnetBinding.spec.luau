return function(Equipment)
    for _,id in ipairs({1516,1525})do
        local tool=Instance.new("Tool")
        tool:SetAttribute("ItemId",id)
        local handle=Instance.new("Part",tool);handle.Name="Handle"
        local fruit=Instance.new("Model",tool);fruit.Name="Fruit"
        local root=Instance.new("MeshPart",fruit);root.Name="RootPart"
        root.CFrame=CFrame.new(20,6,15)*CFrame.Angles(.2,.4,.1)
        local bone=Instance.new("Bone",root);bone.Name="Exhaust";bone.CFrame=CFrame.new(0,1,0)
        local part=Instance.new("Part",fruit);part.Name="ExhaustVFX"
        local attachment=Instance.new("Attachment",part);attachment.Name="ExhaustBoneAttachment"
        attachment.CFrame=CFrame.new(.01,2.11,.07)*CFrame.Angles(math.pi,0,0)
        local weld=Instance.new("WeldConstraint",part);weld.Part0=handle;weld.Part1=part
        local align=Instance.new("AlignPosition",attachment);align.Attachment0=attachment;align.Mode=Enum.PositionAlignmentMode.OneAttachment
        align.Position=Vector3.new(-30,6,83)
        assert(not Equipment.magnetBoneBinding(tool),"Never repair genuine tools")
        tool:SetAttribute("BloxCatalogOwned",true);tool.Parent=workspace
        local binding=assert(Equipment.magnetBoneBinding(tool));binding:sync()
        assert(not weld.Parent and not align.Enabled and part.Anchored,"Release the stale Handle weld and world-space forces")
        assert(((part.CFrame*attachment.CFrame).Position-bone.TransformedWorldCFrame.Position).Magnitude<.0001)
        bone.Transform=CFrame.new(0,2,0)*CFrame.Angles(.2,.3,.4);binding:sync()
        assert(((part.CFrame*attachment.CFrame).Position-bone.TransformedWorldCFrame.Position).Magnitude<.0001,"Exhaust follows the animated bone, not a captured world position")
        binding:close();binding:close();assert(not part.Anchored)
        tool:Destroy()
    end
    return "Base/Skin exhaust follows the native animated-bone transform; stale welds/forces and cleanup verified"
end
