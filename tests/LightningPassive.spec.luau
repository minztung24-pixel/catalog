return function(Lightning)
    local character=Instance.new("Model");local root=Instance.new("Part",character);root.Name="HumanoidRootPart"
    local humanoid=Instance.new("Humanoid",character);humanoid.RequiresNeck=false
    root.CFrame=CFrame.new(1,5,10);root.Anchored=true;character.Parent=workspace.CurrentCamera
    local player={Character=character};local source=character;local owner=Instance.new("Folder",workspace.CurrentCamera)
    local calls=0;local payload
    local function effect(data)calls+=1;payload=data end
    local passive=Lightning.passive(player,function()return source end,owner,effect,true)
    local ok,why=xpcall(function()
        assert(calls==1 and payload.Root~=root and payload.Character==character and payload.Character.Humanoid==humanoid,"Native Passive requires the original humanoid while its root remains isolated from combat")
        assert(payload.Proxy==passive.proxy and #passive.proxy:GetChildren()==4)
        assert(passive.root:GetAttribute("LightningSkin")=="Purple")
        assert(passive.root.Anchored and not passive.root.CanCollide and not passive.root.CanQuery)
        root.CFrame=CFrame.new(10,7,8);game.RunService.RenderStepped:Wait();game.RunService.RenderStepped:Wait()
        assert((passive.root.Position-root.Position).Magnitude<.01,"The stowed fruit still follows the physical character: "..tostring(passive.root.Position).." vs "..tostring(root.Position))
        local shown=Instance.new("Model",workspace.CurrentCamera)
        local shownRoot=Instance.new("Part",shown);shownRoot.Name="HumanoidRootPart";shownRoot.Anchored=true;shownRoot.CFrame=CFrame.new(20,10,4)
        source=shown;game.RunService.RenderStepped:Wait();game.RunService.RenderStepped:Wait()
        assert((passive.root.Position-shownRoot.Position).Magnitude<.01,"Apply retargets the passive without re-emitting or duplicating orbs")
        assert(calls==1 and #passive.proxy:GetChildren()==4)
        shown:Destroy();source=character
        passive:close();passive:close();assert(not passive.model.Parent,"Clearing the applied fruit releases its own passive")
    end,debug.traceback)
    passive:close();character:Destroy();owner:Destroy();assert(ok,why)
    return "Persistent fruit passive starts before M1, follows stow/Apply and closes independently"
end
