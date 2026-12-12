-- Equipped race anatomy only. No Awakening state, progression or input is changed here.
local V4={}
local anatomy={MinkAccessory="Rabbit",FishmanAccessory="Shark",SkypieaAccessory="Angel",
    GhoulAccessory="Ghoul",CyborgAccessory="Cyborg",DracoAccessory="Draco",WingV2="Draco",
    SharkTail="Shark",BunnyEars="Rabbit",AngelWingsV3="Angel",CyborgWingsV3="Cyborg"}
local races={Human=true,Rabbit=true,Shark=true,Angel=true,Ghoul=true,Cyborg=true,Draco=true}
function V4.race(item)
    if not(item:IsA("Model")or item:IsA("Accoutrement")or item:IsA("Folder")or item:IsA("BasePart")or item:IsA("Attachment"))then return end
    local name=item:GetAttribute("BloxCatalogOwned")and item:GetAttribute("BloxCatalogRace")
    return anatomy[item.Name]or races[name]and name
end
function V4.ownedProxy(item,player)
    return V4.race(item)~=nil and item:GetAttribute("Owner")==player.Name
end
function V4.ready(item)
    local nodes=item:GetDescendants();if #nodes>2000 then return false end
    table.insert(nodes,item)
    for _,node in ipairs(nodes)do if node:IsA("MeshPart")and node.MeshId==""then return false end end
    return true
end
local function hiddenProperty(node)
    if node:IsA("BasePart")then return "LocalTransparencyModifier",1 end
    if node:IsA("Decal")or node:IsA("Texture")then return "Transparency",1 end
    if node:IsA("ParticleEmitter")or node:IsA("Beam")or node:IsA("Trail")or node:IsA("Light")
        or node:IsA("Fire")or node:IsA("Smoke")or node:IsA("Sparkles")or node:IsA("Highlight")
        or node:IsA("BillboardGui")or node:IsA("SurfaceGui")then return "Enabled",false end
end
local function transparent(sequence)
    for _,point in ipairs(sequence.Keypoints)do if point.Value~=1 or point.Envelope~=0 then return false end end
    return true
end
function V4.visibility()
    local self={roots={}}
    function self:hide(root)
        if self.closed then return end
        local record=self.roots[root]
        if not record then
            record={attribute=root:GetAttribute("BloxCatalogVisualHidden"),nodes={}}
            self.roots[root]=record
            local function hideNode(node)
                local property,hidden=hiddenProperty(node)
                if not property or record.nodes[node]then return end
                local saved={property=property,value=node[property],hidden=hidden};record.nodes[node]=saved
                node[property]=hidden
                saved.connection=node:GetPropertyChangedSignal(property):Connect(function()
                    if self.roots[root]==record and node[property]~=hidden then node[property]=hidden end
                end)
                if node:IsA("ParticleEmitter")then
                    saved.transparency=node.Transparency;node.Transparency=NumberSequence.new(1);node:Clear()
                    saved.particles=node:GetPropertyChangedSignal("Transparency"):Connect(function()
                        if self.roots[root]==record and not transparent(node.Transparency)then node.Transparency=NumberSequence.new(1)end
                    end)
                elseif node:IsA("Trail")then node:Clear()end
            end
            record.added=root.DescendantAdded:Connect(hideNode)
            hideNode(root)
            for _,node in ipairs(root:GetDescendants())do hideNode(node)end
            root:SetAttribute("BloxCatalogVisualHidden",true)
            record.changed=root:GetAttributeChangedSignal("BloxCatalogVisualHidden"):Connect(function()
                if self.roots[root]==record and root:GetAttribute("BloxCatalogVisualHidden")~=true then root:SetAttribute("BloxCatalogVisualHidden",true)end
            end)
            record.removed=root.AncestryChanged:Connect(function()
                if not root.Parent then self:release(root)end
            end)
        end
    end
    function self:release(root)
        local record=self.roots[root];if not record then return end
        self.roots[root]=nil;record.added:Disconnect();record.changed:Disconnect();record.removed:Disconnect()
        for _,saved in pairs(record.nodes)do
            saved.connection:Disconnect();if saved.particles then saved.particles:Disconnect()end
        end
        for node,saved in pairs(record.nodes)do
            if node.Parent and node[saved.property]==saved.hidden then node[saved.property]=saved.value end
            if node.Parent and saved.transparency and transparent(node.Transparency)then node.Transparency=saved.transparency end
        end
        if root.Parent then root:SetAttribute("BloxCatalogVisualHidden",record.attribute)end
    end
    function self:close()
        if self.closed then return end;self.closed=true
        for root in pairs(self.roots)do self:release(root)end
    end
    return self
end
return V4
