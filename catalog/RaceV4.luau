-- Equipped race anatomy only. No Awakening state, progression or input is changed here.
local V4={}
local hiddenNodes=setmetatable({},{__mode="k"})
local anatomy={MinkAccessory="Rabbit",FishmanAccessory="Shark",SkypieaAccessory="Angel",
    GhoulAccessory="Ghoul",CyborgAccessory="Cyborg",DracoAccessory="Draco",WingV2="Draco",
    SharkTail="Shark",BunnyEars="Rabbit",AngelWingsV3="Angel",SkypieaV2="Angel",CyborgWingsV3="Cyborg"}
local races={Human=true,Rabbit=true,Shark=true,Angel=true,Ghoul=true,Cyborg=true,Draco=true}
function V4.captureVersion(character)
    local active=character:FindFirstChild("RaceTransformed")
    return active and active:IsA("BoolValue")and active.Value and 4 or 1
end
function V4.preferCapture(version,count,previousVersion,previousCount)
    return count>0 and (version>previousVersion or version==previousVersion and count>=previousCount)
end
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
-- Race selection and displayed-body mirrors can suppress the same native node.
-- Share a baseline per property; particle transparency is owned only by race suppression.
function V4.baseline(node,property)
    local properties=hiddenNodes[node]
    local saved=properties and properties[property]
    if saved then return saved.value end
    local base=property=="LocalTransparencyModifier"and node:GetAttribute("BloxCatalogBaseTransparency")
    return type(base)=="number"and base or node[property]
end
function V4.hide(owner,node,property,value)
    local properties=hiddenNodes[node]
    if not properties then properties={};hiddenNodes[node]=properties end
    local saved=properties[property]
    if not saved then
        saved={value=V4.baseline(node,property),hidden=value,owners={}}
        properties[property]=saved
    end
    if property=="Enabled"and node.Enabled then saved.value=true end
    saved.owners[owner]=true;node[property]=value
    return saved.value
end
function V4.release(owner,node)
    local properties=hiddenNodes[node];if not properties then return end
    for property,saved in pairs(properties)do if saved.owners[owner]then
        saved.owners[owner]=nil
        if not next(saved.owners)then
            if node.Parent then
                local suppressed=typeof(saved.hidden)=="NumberSequence"and transparent(node[property])or node[property]==saved.hidden
                if suppressed then node[property]=saved.value end
            end
            properties[property]=nil
        end
    end end
    if not next(properties)then hiddenNodes[node]=nil end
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
                local saved={};record.nodes[node]=saved
                V4.hide(record,node,property,hidden)
                saved.connection=node:GetPropertyChangedSignal(property):Connect(function()
                    if self.roots[root]==record and node[property]~=hidden then node[property]=hidden end
                end)
                if node:IsA("ParticleEmitter")then
                    V4.hide(record,node,"Transparency",NumberSequence.new(1));node:Clear()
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
        for node in pairs(record.nodes)do V4.release(record,node)end
        if root.Parent then root:SetAttribute("BloxCatalogVisualHidden",record.attribute)end
    end
    function self:close()
        if self.closed then return end;self.closed=true
        for root in pairs(self.roots)do self:release(root)end
    end
    return self
end
return V4
