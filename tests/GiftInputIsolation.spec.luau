return function(Shop)
    local screen=Instance.new("ScreenGui");screen.Name="CatalogInputFixture"
    local panel=Instance.new("Frame");panel.Name="Panel";panel.BackgroundTransparency=1
    panel.Position=UDim2.fromOffset(100,100);panel.Size=UDim2.fromOffset(200,200);panel.Parent=screen
    screen.Parent=game:GetService("Players").LocalPlayer.PlayerGui
    task.wait()
    local playerGui={FindFirstChild=function(_,name)return name=="BloxCatalogSim"and screen or nil end}
    local inset=game:GetService("GuiService"):GetGuiInset()
    local inside={Position=panel.AbsolutePosition+panel.AbsoluteSize/2+inset}
    local outside={Position=panel.AbsolutePosition-Vector2.new(10,10)+inset}
    local ok,why=xpcall(function()
        assert(Shop.catalogInputBlocked(playerGui,inside),"Catalog owns verification clicks inside its panel")
        assert(not Shop.catalogInputBlocked(playerGui,outside),"Shop keeps input outside Catalog")
        panel.Visible=false
        assert(not Shop.catalogInputBlocked(playerGui,inside))
        panel.Visible=true;screen.Enabled=false
        assert(not Shop.catalogInputBlocked(playerGui,inside))
    end,debug.traceback)
    screen:Destroy();assert(ok,why)
    return true
end
