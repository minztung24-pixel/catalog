local RaceV4 = require(script.Parent.RaceV4)
local Wearables={}
local function hide(entry,node,property,value)
    entry.hidden[node]=true
    return RaceV4.hide(entry,node,property,value)
end
function Wearables.isRaceAccessory(item)return RaceV4.race(item)~=nil end
function Wearables.stripRaceAccessories(model)
    for _,item in ipairs(model:GetDescendants())do
        if Wearables.isRaceAccessory(item)then item:Destroy()end
    end
end
function Wearables.isFruitTool(item)
    return item:IsA("Tool")and (item.ToolTip=="Fruits"or item.ToolTip=="Blox Fruit"or item.Name:match(" Fruit$")~=nil)
end
function Wearables.isFruitEffect(item)
    return item:IsA("Model")and (item.Name:match("^KitsuneTail[123]$")or item.Name:match("^RefreshingKitsuneTail[123]$"))~=nil
end
function Wearables.stripFruitEffects(model)
    for _,item in ipairs(model:GetDescendants())do
        if Wearables.isFruitEffect(item)then item:Destroy()end
    end
end
local bodyNames={HumanoidRootPart=true,Head=true,Torso=true,UpperTorso=true,LowerTorso=true,
    ["Left Arm"]=true,["Right Arm"]=true,["Left Leg"]=true,["Right Leg"]=true,
    LeftUpperArm=true,LeftLowerArm=true,LeftHand=true,RightUpperArm=true,RightLowerArm=true,RightHand=true,
    LeftUpperLeg=true,LeftLowerLeg=true,LeftFoot=true,RightUpperLeg=true,RightLowerLeg=true,RightFoot=true}
local aliases={UpperTorso="Torso",LowerTorso="Torso",LeftHand="Left Arm",RightHand="Right Arm",
    LeftUpperArm="Left Arm",LeftLowerArm="Left Arm",RightUpperArm="Right Arm",RightLowerArm="Right Arm",
    LeftUpperLeg="Left Leg",LeftLowerLeg="Left Leg",LeftFoot="Left Leg",
    RightUpperLeg="Right Leg",RightLowerLeg="Right Leg",RightFoot="Right Leg"}
function Wearables.auraBody(part,character)
    if not part:IsA("BasePart")then return end
    local name=part.Name:match("^(.*)_BusoLayer[12]$")
    local body=name and bodyNames[name]and character:FindFirstChild(name)
    if not body then return end
    if part:IsDescendantOf(character)then return body end
    for _,joint in ipairs(part:GetChildren())do
        if joint:IsA("JointInstance")and (joint.Part0==body or joint.Part1==body)then return body end
    end
end
local function copy(source)
    local flags={}
    local all=source:GetDescendants();table.insert(all,source)
    for _,v in ipairs(all)do if not v.Archivable then flags[#flags+1]=v;v.Archivable=true end end
    local ok,result=pcall(source.Clone,source)
    for _,v in ipairs(flags)do v.Archivable=false end
    assert(ok and result,result or "Unable to copy worn item")
    local tagged=result:GetDescendants();table.insert(tagged,result)
    for _,v in ipairs(tagged)do for _,tag in ipairs(game.CollectionService:GetTags(v))do game.CollectionService:RemoveTag(v,tag)end end
    for _,v in ipairs(result:GetDescendants())do
        if v:IsA("LuaSourceContainer")or v:IsA("RemoteEvent")or v:IsA("RemoteFunction")or v:IsA("Tool")
            or v:IsA("Sound")or v:IsA("ProximityPrompt")or v:IsA("ClickDetector")or v:IsA("BillboardGui")
            then v:Destroy()
        elseif v:IsA("JointInstance")or v:IsA("WeldConstraint")or v:IsA("AnimationConstraint")then
            -- Skinned meshes need their internal rig; sever only links out of this copy.
            if not v.Part0 or not v.Part1 or v.Part0~=result and not v.Part0:IsDescendantOf(result)
                or v.Part1~=result and not v.Part1:IsDescendantOf(result)then v:Destroy()end
        elseif v:IsA("Constraint")then v:Destroy()end
    end
    local parts=result:GetDescendants();if result:IsA("BasePart")then table.insert(parts,result)end
    for _,v in ipairs(parts)do if v:IsA("BasePart")then
        v.Anchored=true;v.CanCollide=false;v.CanTouch=false;v.CanQuery=false;v.LocalTransparencyModifier=0
    end end
    return result
end
local function signature(model)
    local values,parts={},{}
    local all=model:GetDescendants();if model:IsA("BasePart")then table.insert(all,model)end
    for _,v in ipairs(all)do
        if v:IsA("BasePart")then
            parts[v]=true
            table.insert(values,v.ClassName..":"..v.Name..(v:IsA("MeshPart")and (":"..v.MeshId..":"..v.TextureID)or ""))
        elseif v:IsA("SpecialMesh")then table.insert(values,v.MeshId..":"..v.TextureId)
        elseif v:IsA("Decal")then table.insert(values,v.Texture)
        elseif v:IsA("SurfaceAppearance")then table.insert(values,tostring(v.ColorMapContent)..":"..tostring(v.NormalMapContent)..":"..tostring(v.MetalnessMapContent)..":"..tostring(v.RoughnessMapContent))end
    end
    return table.concat(values,"|"),parts
end
local function jointOffset(path)
    if not path then return CFrame.identity end
    local joint=path.joint;local step
    if joint:IsA("WeldConstraint")then step=path.rest
    else
        local c0,c1=joint.C0,joint.C1
        local transform=(joint:IsA("Motor6D")or joint:IsA("AnimationConstraint"))and joint.Transform or CFrame.identity
        step=c0*transform*c1:Inverse()
    end
    return jointOffset(path.parent)*(path.forward and step or step:Inverse())
end
function Wearables.new(character,source,target,gameOnly,hideSource,auraOnly)
    local self={entries={}}
    local folder=Instance.new("Folder",target);folder.Name="WornItems"
    local function restore(entry)
        for node in pairs(entry.hidden or {})do RaceV4.release(entry,node)end
        table.clear(entry.hidden)
    end
    function self:refresh()
        local attached,queue,edges,paths={},{},{},{}
        local roots,rootSet,proxyParts={},{},{}
        local function addRoot(item)
            if not(item:IsA("Model")or item:IsA("Folder")or item:IsA("Accoutrement")or item:IsA("BasePart")and not bodyNames[item.Name])
                or item:FindFirstChildOfClass("Humanoid")or Wearables.isFruitEffect(item)
                or gameOnly and item:IsA("Accoutrement")and not Wearables.isRaceAccessory(item)then return end
            local ancestor=item
            while ancestor do if rootSet[ancestor]then return end;ancestor=ancestor.Parent end
            for i=#roots,1,-1 do if roots[i]:IsDescendantOf(item)then rootSet[roots[i]]=nil;table.remove(roots,i)end end
            rootSet[item]=true;table.insert(roots,item)
        end
        if not auraOnly and source~=character then for _,item in ipairs(character:GetChildren())do addRoot(item)end end
        local auraBodies={}
        local candidates=character:GetDescendants()
        local characterNodes=table.clone(candidates)
        local world=workspace:FindFirstChild("_WorldOrigin")
        if world and source~=character then for _,part in ipairs(world:GetChildren())do table.insert(candidates,part)end end
        local proxies=world and world:FindFirstChild("PlayerAccessoriesProxy")
        -- Even a character clone lacks anatomy stored outside that character.
        if proxies then
            local player=game:GetService("Players"):GetPlayerFromCharacter(character)
            for _,item in ipairs(proxies:GetChildren())do if RaceV4.race(item)then
                local nodes=item:GetDescendants()
                local owned=player and RaceV4.ownedProxy(item,player)or false
                if not player then
                    -- Test/non-player rigs have no Player owner; require an external body joint.
                    local function connected(joint)
                        if not(joint:IsA("JointInstance")or joint:IsA("WeldConstraint")or joint:IsA("AnimationConstraint"))then return false end
                        local a,b=joint.Part0,joint.Part1
                        if not a or not b then return false end
                        return a.Parent==character and bodyNames[a.Name]and b:IsDescendantOf(item)
                            or b.Parent==character and bodyNames[b.Name]and a:IsDescendantOf(item)
                    end
                    for _,node in ipairs(characterNodes)do if connected(node)then owned=true;break end end
                    if not owned then for _,node in ipairs(nodes)do if connected(node)then owned=true;break end end end
                end
                if owned then
                    addRoot(item)
                    for _,node in ipairs(nodes)do
                        table.insert(candidates,node)
                        if node:IsA("BasePart")then proxyParts[node]=true end
                    end
                    table.insert(candidates,item)
                    if item:IsA("BasePart")then proxyParts[item]=true end
                end
            end end
        end
        for _,part in ipairs(candidates)do
            if source~=character and Wearables.isRaceAccessory(part)and part:IsDescendantOf(character)then addRoot(part)end
            local body=source~=character and Wearables.auraBody(part,character)
            if body then auraBodies[part]=body;addRoot(part);attached[part]=body end
        end
        for _,v in ipairs(character:GetChildren())do
            if v:IsA("BasePart")and bodyNames[v.Name]then attached[v]=v;table.insert(queue,v)end
        end
        for _,v in ipairs(candidates)do
            if v:IsA("JointInstance")or v:IsA("WeldConstraint")or v:IsA("AnimationConstraint")then
                local a,b=v.Part0,v.Part1
                if a and b then
                    edges[a]=edges[a]or {};edges[b]=edges[b]or {}
                    local rest=a.CFrame:ToObjectSpace(b.CFrame)
                    table.insert(edges[a],{part=b,joint=v,forward=true,rest=rest})
                    table.insert(edges[b],{part=a,joint=v,forward=false,rest=rest})
                end
            end
        end
        local index=1
        while index<=#queue do
            local part=queue[index];index+=1
            for _,edge in ipairs(edges[part]or {})do
                local other=edge.part
                if not attached[other]then
                    attached[other]=attached[part];paths[other]={parent=paths[part],joint=edge.joint,forward=edge.forward,rest=edge.rest}
                    table.insert(queue,other)
                end
            end
        end
        local seen={}
        for _,item in ipairs(roots)do
            if (item:IsA("Model")or item:IsA("Folder")or item:IsA("Accoutrement")or item:IsA("BasePart")and not bodyNames[item.Name])
                and not item:FindFirstChildOfClass("Humanoid")and not Wearables.isFruitEffect(item)
                and not(gameOnly and item:IsA("Accoutrement")and not Wearables.isRaceAccessory(item))then
                local stamp,parts=signature(item)
                local anchor
                for part in pairs(parts)do if attached[part]then anchor=attached[part];break end end
                if anchor then
                    seen[item]=true
                    local entry=self.entries[item]
                    local changed=not entry or entry.stamp~=stamp or not entry.copy.Parent
                    if not changed then
                        for part in pairs(parts)do if not entry.sourceParts[part]then changed=true;break end end
                        for part in pairs(entry.sourceParts)do if not parts[part]then changed=true;break end end
                    end
                    if changed then
                        if entry then restore(entry);entry.copy:Destroy()end
                        local fruitTool=item:IsA("Tool")and item or item:FindFirstAncestorWhichIsA("Tool")
                        local id=fruitTool and tostring(fruitTool:GetAttribute("ItemId"))
                        entry={copy=copy(item),parts={},bones={},joints={},meshes={},surfaces={},fx={},hidden={},stamp=stamp,sourceParts=parts,
                            liveFruitFX=fruitTool and Wearables.isFruitTool(fruitTool)and(id=="1516"or id=="1525")}
                        local function match(a,b)
                            if a:IsA("BasePart")then table.insert(entry.parts,{source=a,copy=b})
                            elseif a:IsA("Bone")then table.insert(entry.bones,{source=a,copy=b})
                            elseif a:IsA("SpecialMesh")then table.insert(entry.meshes,{source=a,copy=b})
                            elseif a:IsA("SurfaceAppearance")then table.insert(entry.surfaces,{source=a,copy=b})
                            elseif a:IsA("JointInstance")or a:IsA("AnimationConstraint")then table.insert(entry.joints,{source=a,copy=b})
                            elseif a:IsA("ParticleEmitter")or a:IsA("Beam")or a:IsA("Trail")or a:IsA("Light")then table.insert(entry.fx,{source=a,copy=b})end
                            local buckets={}
                            for _,c in ipairs(b:GetChildren())do
                                local key=c.ClassName..":"..c.Name;buckets[key]=buckets[key]or {};table.insert(buckets[key],c)
                            end
                            for _,c in ipairs(a:GetChildren())do
                                local bucket=buckets[c.ClassName..":"..c.Name]
                                if bucket and #bucket>0 then match(c,table.remove(bucket,1))end
                            end
                        end
                        match(item,entry.copy);entry.copy.Parent=folder;self.entries[item]=entry
                    end
                    for _,pair in ipairs(entry.parts)do
                        pair.body=attached[pair.source]or anchor
                        pair.aura=auraBodies[item]~=nil
                        pair.proxy=proxyParts[pair.source]==true or item:GetAttribute("RaceProxy")==true
                        pair.path=paths[pair.source]
                        pair.target=target:FindFirstChild(pair.body.Name)or target:FindFirstChild(aliases[pair.body.Name]or "")
                    end
                end
            end
        end
        for item,entry in pairs(self.entries)do if not seen[item]then restore(entry);entry.copy:Destroy();self.entries[item]=nil end end
    end
    function self:sync()
        local head=target:FindFirstChild("Head")
        local bodyHidden=hideSource and head and head.LocalTransparencyModifier>=.99
        for item,entry in pairs(self.entries)do
            local hidden=bodyHidden or item:GetAttribute("BloxCatalogVisualHidden")==true
            for _,pair in ipairs(entry.parts)do
                if pair.source.Parent and pair.target and pair.target.Parent and pair.copy.Parent then
                    local offset=not pair.aura and (hideSource or pair.proxy)and pair.path and jointOffset(pair.path)or pair.body.CFrame:ToObjectSpace(pair.source.CFrame)
                    pair.copy.CFrame=pair.target.CFrame*offset
                    pair.copy.Transparency=pair.source.Transparency
                    pair.copy.Color=pair.source.Color;pair.copy.Size=pair.source.Size;pair.copy.Material=pair.source.Material
                    pair.copy.LocalTransparencyModifier=hidden and 1 or 0
                    if hideSource then
                        hide(entry,pair.source,"LocalTransparencyModifier",1)
                    end
                end
            end
            for _,pair in ipairs(entry.bones)do if pair.source.Parent and pair.copy.Parent then pair.copy.Transform=pair.source.Transform end end
            for _,pair in ipairs(entry.meshes)do if pair.source.Parent and pair.copy.Parent then
                pair.copy.Scale=pair.source.Scale;pair.copy.Offset=pair.source.Offset;pair.copy.VertexColor=pair.source.VertexColor
            end end
            for _,pair in ipairs(entry.surfaces)do if pair.source.Parent and pair.copy.Parent then pair.copy.Color=pair.source.Color end end
            for _,pair in ipairs(entry.joints)do if pair.source.Parent and pair.copy.Parent then
                pair.copy.C0=pair.source.C0;pair.copy.C1=pair.source.C1
                if pair.source:IsA("Motor6D")or pair.source:IsA("AnimationConstraint")then pair.copy.Transform=pair.source.Transform end
            end end
            for _,pair in ipairs(entry.fx)do if pair.source.Parent and pair.copy.Parent then
                local enabled=pair.source.Enabled
                if hideSource and entry.liveFruitFX then
                    -- Keep Magnet's native Enabled timeline readable while its applied-avatar copy is shown.
                    -- Suppress only the original rendering; forcing Enabled=false loses every off transition.
                    if pair.source:IsA("Light")then
                        hide(entry,pair.source,"Brightness",0)
                        pair.copy.Brightness=RaceV4.baseline(pair.source,"Brightness")
                    else hide(entry,pair.source,"Transparency",NumberSequence.new(1))end
                elseif hideSource then
                    enabled=hide(entry,pair.source,"Enabled",false)
                else enabled=RaceV4.baseline(pair.source,"Enabled")end
                pair.copy.Enabled=not hidden and enabled
                if pair.source:IsA("ParticleEmitter")or pair.source:IsA("Beam")or pair.source:IsA("Trail")then pair.copy.Transparency=RaceV4.baseline(pair.source,"Transparency")end
            end end
        end
    end
    function self:close()
        for _,entry in pairs(self.entries)do restore(entry)end
        folder:Destroy();table.clear(self.entries)
    end
    return self
end
return Wearables
