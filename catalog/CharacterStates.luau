local KitsuneSkin = require(script.Parent.KitsuneSkin)
local CharacterControls = require(script.Parent.CharacterControls)
local PortableModels = require(script.Parent.PortableModels)
local RaceV4 = require(script.Parent.RaceV4)
local States={}
States.V4=RaceV4
States.controls={
    {key="T",name="Race Ability",action="BoundActionRaceAbility",order=1,offset=Vector2.new(321,0)},
    {key="J",name="Aura",action="BoundActionBuso",order=3,offset=Vector2.new(107,107),ids={1445}},
    {key="E",name="Instinct",action="BoundActionKen",order=4,offset=Vector2.new(0,107),ids={1458,1459}},
    {key="R",name="Flash Step",action="BoundActionSoru",order=5,offset=Vector2.new(0,0),ids={1460}},
}
States.races={
    {id=1461,name="Human",legacy="Human",ability="Last Resort"},
    {id=1462,name="Rabbit",legacy="Mink",ability="Agility"},
    {id=1463,name="Shark",legacy="Fishman",ability="Water Body"},
    {id=1464,name="Angel",legacy="Skypiea",ability="Heavenly Blood"},
    {id=1465,name="Ghoul",legacy="Ghoul",ability="Heightened Senses"},
    {id=1466,name="Cyborg",legacy="Cyborg",ability="Energy Core"},
    {id=1467,name="Draco",legacy="Draco",ability="Primordial Reign"},
}
States.stateIds={Awakening=1237,["Summon Sea Beast"]=1158,["Last Resort"]=1152,Agility=1153,
    ["Water Body"]=1154,["Heavenly Blood"]=1155,["Heightened Senses"]=1179,["Energy Core"]=1196,["Primordial Reign"]=1263}
function States.race(name)
    for _,race in ipairs(States.races)do if race.name==name or race.legacy==name then return race end end
end
function States.statusTools(name)
    local race=States.race(name)
    return race and {"Awakening",race.ability,"Summon Sea Beast"}or {}
end
function States.missingControls(owned,added)
    local result={}
    for _,def in ipairs(States.controls)do
        if not owned(def)and not (added and added[def.key])then table.insert(result,def)end
    end
    return result
end
function States.visibleControl(node)
    while node do
        if node:IsA("GuiObject")and not node.Visible or node:IsA("ScreenGui")and not node.Enabled then return false end
        node=node.Parent
    end
    return true
end

function States.isRaceAccessory(item)return RaceV4.race(item)~=nil end
function States.pruneRace(character,race)
    for _,item in ipairs(character:GetDescendants())do
        local owner=RaceV4.race(item)
        if owner and owner~=race then item:Destroy()end
    end
end
States.dracoColors={{id="Black",name="Vàng · viền đen"},{id="Green",name="Vàng · viền xanh"}}
function States.startEmbers(root,effect,world)
    local before={}
    for _,node in ipairs(world:GetChildren())do before[node]=true end
    local failure
    local worker=task.spawn(function()
        local ok,message=pcall(effect,{Root=root})
        if not ok then failure=message end
    end)
    local self={folders={}}
    for _,node in ipairs(world:GetChildren())do
        if not before[node]and node:IsA("Folder")then
            node.Name="BloxCatalogKitsuneEmbers";node:SetAttribute("BloxCatalogOwned",true)
            table.insert(self.folders,node)
        end
    end
    function self:close()
        if self.closed then return end;self.closed=true
        pcall(task.cancel,worker)
        for _,folder in ipairs(self.folders)do folder:Destroy()end
    end
    if failure or #self.folders~=1 then
        self:close();error(failure or "Native Kitsune embers did not create a visual container")
    end
    return self
end
function States.attachment(weld,character)
    if not weld:IsA("JointInstance")or not weld.Part0 or not weld.Part1 then return end
    if weld.Part0.Parent==character then return weld.Part0.Name,weld.C0,weld.C1 end
    if weld.Part1.Parent==character then return weld.Part1.Name,weld.C1,weld.C0 end
end
function States.raceAttachment(item,character)
    local joints=item:GetDescendants()
    if not item:IsDescendantOf(character)then
        for _,node in ipairs(character:GetDescendants())do if node:IsA("JointInstance")then table.insert(joints,node)end end
    end
    for _,weld in ipairs(joints)do
        local body,c0,c1=States.attachment(weld,character)
        if body then
            local attached=weld.Part0.Parent==character and weld.Part1 or weld.Part0
            if attached and attached:IsDescendantOf(item)then return body,c0,c1,attached.Name end
        end
    end
end
function States.savedDracoEntry(item,metadata)
    local body,handle
    if item.Name=="DracoAccessory"and item:IsA("Accoutrement")then body,handle="Head","Handle"
    elseif item.Name=="WingV2"and item:IsA("Model")then body,handle="UpperTorso","RootPart"
    else return end
    local part=item:FindFirstChild(handle)
    if not part or not part:IsA("BasePart")then return end
    local c0,c1=item:GetAttribute("RaceC0"),item:GetAttribute("RaceC1")
    if typeof(c0)~="CFrame"or typeof(c1)~="CFrame"then
        for _,joint in ipairs(item:GetDescendants())do if joint:IsA("JointInstance")then
            if joint.Part1==part and (not joint.Part0 or not joint.Part0:IsDescendantOf(item))then c0,c1=joint.C0,joint.C1;break
            elseif joint.Part0==part and (not joint.Part1 or not joint.Part1:IsDescendantOf(item))then c0,c1=joint.C1,joint.C0;break end
        end end
    end
    if (typeof(c0)~="CFrame"or typeof(c1)~="CFrame")and metadata and metadata.body==body and metadata.handle==handle then
        local function frame(values)
            if type(values)~="table"or #values~=12 then return end
            for _,v in ipairs(values)do if type(v)~="number"or v~=v or math.abs(v)>10000 then return end end
            return CFrame.new(table.unpack(values))
        end
        c0,c1=frame(metadata.c0),frame(metadata.c1)
    end
    if typeof(c0)~="CFrame"or typeof(c1)~="CFrame"then return end
    local version=item:GetAttribute("RaceVersion")or metadata and metadata.version or 1
    return {body=body,handle=handle,c0=c0,c1=c1,version=version==4 and 4 or 1}
end
States.colorDraco=PortableModels.colorDraco
function States.raceAnimation(copy)
    if copy.Name=="WingV2"then return copy:FindFirstChild("Idle",true)end
    if copy.Name=="CyborgWingsV3"then return copy:FindFirstChildWhichIsA("Animation",true)end
end
function States.playRaceIdle(copy)
    local idle=States.raceAnimation(copy)
    local controller=copy:FindFirstChildOfClass("AnimationController")
    if not(idle and idle:IsA("Animation")and controller)then return end
    local animator=controller:FindFirstChildOfClass("Animator")or Instance.new("Animator",controller)
    local track=animator:LoadAnimation(idle);track.Looped=true
    track.Priority=Enum.AnimationPriority.Action;track:Play(.15)
    return track
end
function States.hornAttachment(copy,head,factor)
    local handle=assert(copy:FindFirstChild("Handle"),"Draco horns have no handle")
    handle.Size*=factor
    for _,node in ipairs(handle:GetChildren())do
        if node:IsA("Attachment")then node.CFrame=CFrame.new(node.Position*factor)*node.CFrame.Rotation
        elseif node:IsA("SpecialMesh")then node.Scale*=factor end
    end
    local hat,anchor=handle:FindFirstChild("HatAttachment"),head:FindFirstChild("HatAttachment")
    if hat and anchor then return anchor.CFrame,hat.CFrame end
end
local function cleanRaceCopy(copy)
    local nodes=copy:GetDescendants();table.insert(nodes,copy)
    for _,node in ipairs(nodes)do
        for _,tag in ipairs(game.CollectionService:GetTags(node))do game.CollectionService:RemoveTag(node,tag)end
        if node:IsA("LuaSourceContainer")then node:Destroy()
        elseif node:IsA("JointInstance")or node:IsA("WeldConstraint")or node:IsA("AnimationConstraint")then
            if not node.Part0 or not node.Part1 or not node.Part0:IsDescendantOf(copy)or not node.Part1:IsDescendantOf(copy)then node:Destroy()end
        elseif node:IsA("BasePart")then node.Anchored=true;node.CanCollide=false;node.CanTouch=false;node.CanQuery=false end
    end
end
local modules=setmetatable({},{__mode="k"})
local function cached(node)
    assert(node,"Native preview resource unavailable")
    if modules[node]then return modules[node]end
    local result
    local worker=task.spawn(function()result=table.pack(pcall(require,node))end)
    local deadline=os.clock()+3
    while not result and os.clock()<deadline do task.wait(.03)end
    if not result then pcall(task.cancel,worker);error("Native resource timed out: "..node.Name)end
    assert(result[1],result[2]);modules[node]=result[2];return result[2]
end
function States.new(player)
    local self={added={},tools={},stateSlots={},stateParents={},visuals={},connections={},templates={},raceEpoch=0,dracoColor="Black"}
    self.actionPrefix="BloxCatalogContext_"..game.HttpService:GenerateGUID(false).."_"
    local storage=game:GetService("ReplicatedStorage")
    local templateCache=storage:FindFirstChild("BloxCatalogRaceTemplates")
    if not templateCache then
        templateCache=Instance.new("Folder");templateCache.Name="BloxCatalogRaceTemplates"
        templateCache:SetAttribute("BloxCatalogOwned",true);templateCache.Parent=storage
    end
    local function readTemplates()
        table.clear(self.templates)
        for _,copy in ipairs(templateCache:GetChildren())do
            local name=RaceV4.race(copy);local body=copy:GetAttribute("RaceBody")
            local c0,c1=copy:GetAttribute("RaceC0"),copy:GetAttribute("RaceC1")
            if name and type(body)=="string"and typeof(c0)=="CFrame"and typeof(c1)=="CFrame"then
                self.templates[name]=self.templates[name]or {}
                table.insert(self.templates[name],{copy=copy,body=body,c0=c0,c1=c1,handle=copy:GetAttribute("RaceHandle")or "Handle",version=copy:GetAttribute("RaceVersion")or 1,scale=copy:GetAttribute("RaceScale")})
            end
        end
    end
    readTemplates()
    local hasCyborgWings=false
    for _,entry in ipairs(self.templates.Cyborg or {})do if entry.copy.Name=="CyborgWingsV3"then hasCyborgWings=true end end
    if not hasCyborgWings then
        local ok,cyborg=pcall(PortableModels.load,"cyborg")
        if ok then
            if #cyborg:GetChildren()>#(self.templates.Cyborg or {})then
                for _,entry in ipairs(self.templates.Cyborg or {})do entry.copy:Destroy()end
                for _,item in ipairs(cyborg:GetChildren())do item.Parent=templateCache end
            end
            cyborg:Destroy();readTemplates()
        end
    end
    if not self.templates.Shark then
        local ok,shark=pcall(PortableModels.load,"shark")
        if ok then
            for _,item in ipairs(shark:GetChildren())do item.Parent=templateCache end
            shark:Destroy();readTemplates()
        end
    end
    local function loadSavedDraco()
        local hasHorns=false
        for _,entry in ipairs(self.templates.Draco or {})do if entry.copy.Name=="DracoAccessory"then hasHorns=true end end
        for _,entry in ipairs(self.templates.Draco or {})do if entry.copy.Name=="WingV2"then
            local plate=entry.copy:FindFirstChild("Cube.007")
            local surface=plate and plate:FindFirstChildOfClass("SurfaceAppearance")
            if surface and entry.copy:GetAttribute("RaceWingPalette")~="Black"then
                States.colorDraco(entry.copy,cached(storage.Assets.SkinnedRigs.Wings.DracoWings).Black)
                entry.copy:SetAttribute("RaceWingPalette","Black")
            end
            if hasHorns then return end
        end end
        local bundledOk,bundled=pcall(PortableModels.load,"draco")
        if bundledOk then
            for _,copy in ipairs(bundled:GetChildren())do
                local old=templateCache:FindFirstChild(copy.Name)
                if old and (typeof(old:GetAttribute("RaceC0"))~="CFrame"or typeof(old:GetAttribute("RaceC1"))~="CFrame")then old:Destroy();old=nil end
                if not old then copy.Parent=templateCache end
            end
            bundled:Destroy();readTemplates()
            if self.templates.Draco and #self.templates.Draco>=2 then return end
        else self.savedRaceError=tostring(bundled)end
        local indexFile="blox-catalog-saved-draco-index.json"
        if type(isfile)~="function"or type(readfile)~="function"or type(getcustomasset)~="function"or not isfile(indexFile)then return end
        local objects
        local ok,message=pcall(function()
            local raw=readfile(indexFile);assert(#raw<=64*1024,"Chỉ mục Draco quá lớn")
            local index=game.HttpService:JSONDecode(raw)
            assert(type(index)=="table"and index.schemaVersion==1 and type(index.file)=="string"
                and index.file:match("^blox%-catalog%-saved%-draco%-[%x%-]+%.rbxm$")and isfile(index.file),"Chỉ mục mẫu Draco không hợp lệ")
            assert(#readfile(index.file)<=4*1024*1024,"File Draco quá lớn")
            objects=game:GetObjects(getcustomasset(index.file))
            assert(#objects==1 and #objects[1]:GetDescendants()<=2000,"File Draco không hợp lệ")
            local candidates={}
            for _,item in ipairs(objects[1]:GetChildren())do
                local metadata;for _,row in ipairs(index.parts or {})do if row.name==item.Name then metadata=row end end
                local entry=States.savedDracoEntry(item,metadata)
                if entry then candidates[item.Name]={item=item,entry=entry}end
            end
            assert(candidates.DracoAccessory and candidates.WingV2,"File Draco thiếu sừng hoặc cánh")
            for name,candidate in pairs(candidates)do
                if not templateCache:FindFirstChild(name)then
                    local copy=candidate.item:Clone();local entry=candidate.entry;cleanRaceCopy(copy)
                    if name=="WingV2"then
                        local palettes=cached(storage.Assets.SkinnedRigs.Wings.DracoWings)
                        States.colorDraco(copy,assert(palettes[index.color or "Black"],"Màu cánh Draco không hợp lệ"))
                        copy:SetAttribute("RaceWingPalette",index.color or "Black")
                    end
                    copy:SetAttribute("RaceBody",entry.body);copy:SetAttribute("RaceHandle",entry.handle)
                    copy:SetAttribute("RaceC0",entry.c0);copy:SetAttribute("RaceC1",entry.c1);copy:SetAttribute("RaceVersion",entry.version)
                    copy.Parent=templateCache
                end
            end
        end)
        for _,node in ipairs(objects or {})do node:Destroy()end
        self.savedRaceError=not ok and tostring(message)or nil
        readTemplates()
    end
    local function contextParents()
        local pg=player:FindFirstChildOfClass("PlayerGui")
        local main=pg and pg:FindFirstChild("Main")
        local hud=main and main:FindFirstChild("BottomHUDList")
        local mobile=pg and (pg:FindFirstChild("HUDTouchRoot")or pg:FindFirstChild("MobileContextButtons"))
        return hud and hud:FindFirstChild("UniversalContextButtons"),mobile and mobile:FindFirstChild("ContextButtonFrame")
    end
    function self:owns(def)
        local desktop,mobile=contextParents()
        for _,parent in pairs({desktop,mobile})do
            local button=parent:FindFirstChild(def.action)
            if button and button:IsA("GuiObject")and States.visibleControl(button)and not button:GetAttribute("BloxCatalogOwned")then return true end
        end
        return false
    end
    function self:missing()return States.missingControls(function(def)return self:owns(def)end,self.added)end
    function self:addControl(def)
        if self:owns(def)or self.added[def.key]then return false end
        local parent=contextParents();assert(parent,"Wait for the native hotbar")
        local controllers=storage:FindFirstChild("Controllers")
        local ui=controllers and controllers:FindFirstChild("UI")
        local mobile=ui and ui:FindFirstChild("MobileUIController")
        local template=mobile and mobile:FindFirstChild("UniversalContextButtonTemplate")
        if not template then template=parent:FindFirstChild("BoundActionBuso")or parent:FindFirstChild("BoundActionRaceAbility")or parent:FindFirstChild("BoundActionSoru")end
        assert(template,"Native context-button template unavailable")
        local button=template:Clone();button.Name="BloxCatalogContext_"..def.key
        for _,node in ipairs(button:GetDescendants())do
            if node:IsA("TextLabel")and (node.Name=="Counter"or node.Name=="CooldownLabel")then node.Text=""end
            if node:IsA("GuiObject")and (node.Name=="Cooldown"or node.Name=="LockedFrame"or node.Name=="SelectedGlow")then node.Visible=false end
        end
        button:SetAttribute("BloxCatalogOwned",true);button.LayoutOrder=def.order
        local icon=assert(button:FindFirstChild("Icon",true));icon.Image="rbxassetid://16930268184"
        icon.ImageRectSize=Vector2.new(107,107);icon.ImageRectOffset=def.offset;icon.Size=UDim2.fromScale(.65,.6)
        local label=assert(button:FindFirstChild("Label",true));label.Text=def.key
        for _,node in ipairs(button:GetDescendants())do
            if node:IsA("TextLabel")and (node.Name=="HotkeyLabel"or node.Parent.Name=="HotkeyLabel")then node.Text=def.key;node.Visible=true end
            if node.Name=="HotkeyIcon"and node:IsA("GuiObject")then node.Visible=false end
        end
        label.AnchorPoint=Vector2.new(.5,1);label.Position=UDim2.fromScale(.5,1)
        local target=button:IsA("GuiButton")and button or button:FindFirstChildWhichIsA("GuiButton",true)
        if target then table.insert(self.connections,target.Activated:Connect(function()
            local ok,selected=pcall(self.activateControl,self,def.key)
            if not ok then button:SetAttribute("BloxCatalogControlError",tostring(selected));return end
            button:SetAttribute("Selected",selected)
            local glow=button:FindFirstChild("SelectedGlow",true)
            if glow and glow:IsA("ImageLabel")then glow.ImageTransparency=button:GetAttribute("Selected")and 0 or 1 end
        end))end
        button.Visible=true;button.Parent=parent;self.added[def.key]=button
        local action=self.actionPrefix..def.key
        game.ContextActionService:BindActionAtPriority(action,function(_,state)
            if state~=Enum.UserInputState.Begin or game.UserInputService:GetFocusedTextBox()then return Enum.ContextActionResult.Pass end
            if not self.added[def.key]then return Enum.ContextActionResult.Pass end
            local ok,selected=pcall(self.activateControl,self,def.key)
            if ok then button:SetAttribute("Selected",selected)else button:SetAttribute("BloxCatalogControlError",tostring(selected))end
            return Enum.ContextActionResult.Sink
        end,false,10002,Enum.KeyCode[def.key])
        return true
    end
    function self:activateControl(key)
        if not self.controlPreview then self.controlPreview=CharacterControls.new(player,function()return self:currentRace()end)end
        return self.controlPreview:activate(key)
    end
    game.ContextActionService:BindActionAtPriority(self.actionPrefix.."Race",function(_,state)
        if state~=Enum.UserInputState.Begin or not self.raceProjection or self.added.T or game.UserInputService:GetFocusedTextBox()then return Enum.ContextActionResult.Pass end
        local ok,message=pcall(self.activateControl,self,"T")
        if not ok and player.Character then player.Character:SetAttribute("BloxCatalogControlError",tostring(message))end
        return Enum.ContextActionResult.Sink
    end,false,10003,Enum.KeyCode.T,Enum.KeyCode.DPadUp)
    game.ContextActionService:BindActionAtPriority(self.actionPrefix.."InstinctV2",function(_,state)
        if state~=Enum.UserInputState.Begin or self.added.E or game.UserInputService:GetFocusedTextBox()then return Enum.ContextActionResult.Pass end
        local ok,message=pcall(self.activateControl,self,"E")
        if not ok and player.Character then player.Character:SetAttribute("BloxCatalogControlError",tostring(message))end
        return Enum.ContextActionResult.Sink
    end,false,10003,Enum.KeyCode.E)
    function self:addMissing()
        local count=0
        for _,def in ipairs(self:missing())do if self:addControl(def)then count+=1 end end
        return count
    end
    function self:currentRace()
        if self.selected then return self.selected end
        local data=player:FindFirstChild("Data");local race=data and data:FindFirstChild("Race")
        return States.race(race and race.Value or "Human")
    end
    function self:addState(slot)
        assert(not self.closed,"State preview closed")
        assert(slot>=5 and slot<=7 and slot%1==0,"State slots are 5, 6, 7")
        if self.snapshotSlots then self.snapshotSlots()end
        local backpack=assert(player:FindFirstChildOfClass("Backpack"),"Wait for Backpack")
        local name=States.statusTools(self:currentRace().name)[slot-4]
        local old=self.stateSlots[slot]
        if old and old.Parent and old.Name==name then return false end
        if old and old:GetAttribute("BloxCatalogState")then
            old:Destroy();local index=table.find(self.tools,old);if index then table.remove(self.tools,index)end
        end
        if not self.stateStash then
            self.stateStash=Instance.new("Folder",player:FindFirstChildOfClass("PlayerGui"));self.stateStash.Name="BloxCatalogStateStash"
        end
        if slot==6 then
            for _,root in pairs({backpack,player.Character})do for _,tool in ipairs(root:GetChildren())do
                if tool:IsA("Tool")and tool.Name~=name then
                    for _,race in ipairs(States.races)do if tool.Name==race.ability and not tool:GetAttribute("BloxCatalogState")then
                        self.stateParents[tool]=self.stateParents[tool]or tool.Parent;tool.Parent=self.stateStash
                    end end
                end
            end end
        end
        local tool=backpack:FindFirstChild(name)or player.Character and player.Character:FindFirstChild(name)or self.stateStash:FindFirstChild(name)
        local owned=false
        if not tool then
            tool=Instance.new("Tool");tool.Name=name;tool.RequiresHandle=false;tool.CanBeDropped=false
            tool.Enabled=false;tool.ManualActivationOnly=true;tool:SetAttribute("BloxCatalogOwned",true)
            tool:SetAttribute("ItemId",assert(States.stateIds[name],"Unknown native state Tool"))
            tool:SetAttribute("BloxCatalogState",true);table.insert(self.tools,tool);owned=true
        end
        tool.Parent=backpack
        if self.placeTool then
            local ok,message=pcall(self.placeTool,tool,slot)
            if not ok then if owned then tool:Destroy()end;error(message)end
        end
        self.stateSlots[slot]=tool
        if slot==6 and tool.Name~=self:currentRace().ability then return self:addState(6)end
        return true
    end
    function self:addStateTools()
        local count=0
        for slot=5,7 do if self:addState(slot)then count+=1 end end
        return count
    end
    function self:restoreRace(internal)
        if self.controlPreview then self.controlPreview:clearRace()end
        self.raceEpoch+=1
        self.selected=nil
        self.selectedProjection=nil
        if self.raceVisibility then self.raceVisibility:close();self.raceVisibility=nil end
        self.raceProjection=nil
        for _,track in ipairs(self.raceTracks or {})do pcall(track.Stop,track,0);track:Destroy()end;self.raceTracks={}
        for _,item in ipairs(self.visuals)do item:Destroy()end;table.clear(self.visuals)
        -- Native controllers own their anatomy; restoring a preview must never destroy it.
        if not internal and self.stateSlots[6]then self:addState(6)end
    end
    function self:hideRaceItem(item)
        if not States.isRaceAccessory(item)then return end
        if not self.raceVisibility then self.raceVisibility=RaceV4.visibility()end
        self.raceVisibility:hide(item)
    end
    function self:syncRaceItem(item)
        if not self.selected then return end
        local owner=RaceV4.race(item);if not owner then return end
        local projected=false;local ancestor=item
        while ancestor and self.selectedProjection do
            if ancestor:GetAttribute("BloxCatalogRaceProjection")==self.selectedProjection then projected=true;break end
            ancestor=ancestor.Parent
        end
        local keep=owner==self.selected.name and (not self.selectedProjection or projected)
        if keep then
            if self.raceVisibility then self.raceVisibility:release(item)end
            if item:GetAttribute("BloxCatalogVisualHidden")==true then item:SetAttribute("BloxCatalogVisualHidden",nil)end
        else self:hideRaceItem(item)end
    end
    function self:hideRaceCopies()
        if not self.selected then return end
        local sources={}
        if player.Character then table.insert(sources,player.Character)end
        local body=self.bodySource and self.bodySource()
        if body and body~=player.Character then table.insert(sources,body)end
        for _,combat in pairs({self.combat,self.swordCombat,self.gunCombat,self.meleeCombat,self.magnetCombat,self.lightningCombat,self.northCombat})do
            if combat.render then table.insert(sources,combat.render)end
        end
        for _,source in ipairs(sources)do for _,item in ipairs(source:GetDescendants())do
            self:syncRaceItem(item)
        end end
        local world=workspace:FindFirstChild("_WorldOrigin")
        local proxies=world and world:FindFirstChild("PlayerAccessoriesProxy")
        if proxies then for _,item in ipairs(proxies:GetChildren())do
            if RaceV4.ownedProxy(item,player)then self:syncRaceItem(item)
            elseif self.raceVisibility then self.raceVisibility:release(item)end
        end end
    end
    local proxyContainer,proxyAdded
    local proxyWatchers={}
    local function unwatchProxy(item)
        local connections=proxyWatchers[item];if not connections then return end
        proxyWatchers[item]=nil
        for _,connection in ipairs(connections)do connection:Disconnect()end
        if self.raceVisibility then self.raceVisibility:release(item)end
    end
    local function clearProxyWatchers()
        if proxyAdded then proxyAdded:Disconnect();proxyAdded=nil end
        for item in pairs(proxyWatchers)do unwatchProxy(item)end
        proxyContainer=nil
    end
    local function watchProxies()
        local world=workspace:FindFirstChild("_WorldOrigin")
        local container=world and world:FindFirstChild("PlayerAccessoriesProxy")
        if container==proxyContainer then return end
        clearProxyWatchers();proxyContainer=container
        if not container then return end
        local function watch(item)
            if proxyWatchers[item]then return end
            local function sync()
                if self.closed then return end
                if self.selected and RaceV4.ownedProxy(item,player)then self:syncRaceItem(item)
                elseif self.raceVisibility then self.raceVisibility:release(item)end
            end
            proxyWatchers[item]={item:GetAttributeChangedSignal("Owner"):Connect(sync),
                item:GetPropertyChangedSignal("Name"):Connect(sync),item.AncestryChanged:Connect(function()
                    if item.Parent~=proxyContainer then unwatchProxy(item)end
                end)}
            sync()
        end
        proxyAdded=container.ChildAdded:Connect(watch)
        for _,item in ipairs(container:GetChildren())do watch(item)end
    end
    watchProxies()
    function self:setDracoColor(color)
        assert(color=="Black"or color=="Green","Màu cánh Draco không hợp lệ")
        local palette=assert(cached(storage.Assets.SkinnedRigs.Wings.DracoWings)[color],"Chưa tải màu cánh Draco")
        self.dracoColor=color
        for _,copy in ipairs(self.visuals)do if copy.Name=="WingV2"then States.colorDraco(copy,palette)end end
        return true
    end
    local function remember(character)
        local groups={}
        local owner=game:GetService("Players"):GetPlayerFromCharacter(character)
        local candidates=character:GetDescendants()
        local world=workspace:FindFirstChild("_WorldOrigin")
        local proxies=world and world:FindFirstChild("PlayerAccessoriesProxy")
        if proxies and owner then for _,item in ipairs(proxies:GetChildren())do
            if RaceV4.ownedProxy(item,owner)then table.insert(candidates,item)end
        end end
        for _,item in ipairs(candidates)do
            local race=RaceV4.race(item)
            if race and not item:GetAttribute("BloxCatalogOwned")then
                groups[race]=groups[race]or {};table.insert(groups[race],item)
            end
        end
        for name,items in pairs(groups)do
            -- Equipped anatomy does not attest an active Awakening or its gear state.
            local version=1
            local saved={}
            for _,item in ipairs(items)do
                if not RaceV4.ready(item)then continue end
                local flag=item.Archivable;item.Archivable=true;local copy=item:Clone();item.Archivable=flag
                do
                    local body,c0,c1,handle=States.raceAttachment(item,character)
                    if body then
                        cleanRaceCopy(copy)
                        copy:SetAttribute("RaceBody",body);copy:SetAttribute("RaceC0",c0);copy:SetAttribute("RaceC1",c1)
                        copy:SetAttribute("RaceVersion",version)
                        local root=character:FindFirstChild("HumanoidRootPart")
                        local scale=root and root.Size.Y/2 or 1;copy:SetAttribute("RaceScale",scale)
                        copy:SetAttribute("RaceHandle",handle)
                        copy:SetAttribute("RaceProxy",item.Parent==proxies)
                        copy:SetAttribute("RaceSource",item.Parent==proxies and "Proxy"or "Character")
                        table.insert(saved,{copy=copy,body=body,c0=c0,c1=c1,handle=handle,version=version,scale=scale})
                    end
                end
                if #saved==0 or saved[#saved].copy~=copy then copy:Destroy()end
            end
            local previous=self.templates[name]or {};local previousVersion=previous[1]and previous[1].version or 0
            if name=="Draco"then
                for _,entry in ipairs(saved)do
                    local index;for i,old in ipairs(previous)do if old.copy.Name==entry.copy.Name then index=i;break end end
                    if not index or entry.version>=(previous[index].version or 1)then
                        if index then previous[index].copy:Destroy();previous[index]=entry else table.insert(previous,entry)end
                        entry.copy.Parent=templateCache
                    else entry.copy:Destroy()end
                end
                self.templates[name]=previous
            elseif #saved==#items and #saved>0 and (#saved>#previous or #saved==#previous and version>=previousVersion)then
                for _,old in ipairs(self.templates[name]or {})do old.copy:Destroy()end
                for _,entry in ipairs(saved)do entry.copy.Parent=templateCache end
                self.templates[name]=saved
            else
                for _,entry in ipairs(saved)do entry.copy:Destroy()end
            end
        end
    end
    function self:scanRaces()
        readTemplates()
        for _,other in ipairs(game:GetService("Players"):GetPlayers())do if other.Character then remember(other.Character)end end
        loadSavedDraco()
    end
    function self:selectRace(name)
        assert(not self.closed,"Race preview closed")
        local race=assert(States.race(name),"Unknown race");self:scanRaces();watchProxies()
        local character=assert(player.Character,"Wait for your character")
        local data=player:FindFirstChild("Data");local actual=data and data:FindFirstChild("Race")
        local native=States.race(self.raceProjection and self.raceProjection.original or actual and actual.Value or "Human")
        local templates=self.templates[race.name]
        assert(native and native.name==race.name or race.name=="Human"or templates and #templates>0,
            race.name=="Draco"and self.savedRaceError or "Chưa tải đủ ngoại hình tộc "..race.name..". Đứng gần người đang trang bị tộc đó rồi Quét mẫu.")
        self:restoreRace(true)
        local epoch=self.raceEpoch
        if native and native.name==race.name and race.name~="Draco"then
            self.selected=race;self:hideRaceCopies();if self.stateSlots[6]then self:addState(6)end;return true
        end
        local ok,message=pcall(function()
        self.selectedProjection=self.actionPrefix..epoch
        for _,item in ipairs(character:GetDescendants())do
            self:hideRaceItem(item)
        end
        for _,entry in ipairs(templates or {})do
            assert(self.raceEpoch==epoch and character==player.Character and not self.closed,"Race preview replaced")
            local body=character:FindFirstChild(entry.body);assert(body,"Race attachment body unavailable")
            local copy=entry.copy:Clone();table.insert(self.visuals,copy);copy:SetAttribute("BloxCatalogOwned",true)
            copy:SetAttribute("BloxCatalogRace",race.name);copy:SetAttribute("BloxCatalogVisualHidden",nil)
            copy:SetAttribute("RaceVersion",entry.version)
            copy:SetAttribute("BloxCatalogRaceProjection",self.selectedProjection)
            copy:SetAttribute("Owner",nil)
            cleanRaceCopy(copy)
            local nodes=copy:GetDescendants();table.insert(nodes,copy)
            for _,node in ipairs(nodes)do
                if node:IsA("LuaSourceContainer")or node:IsA("JointInstance")and (not node.Part0 or not node.Part1 or not node.Part0:IsDescendantOf(copy)or not node.Part1:IsDescendantOf(copy))then node:Destroy()
                elseif node:IsA("BasePart")then node.Anchored=false;node.CanCollide=false;node.CanTouch=false;node.Massless=true;node.LocalTransparencyModifier=0 end
            end
            local c0,c1=entry.c0,entry.c1
            if copy.Name=="DracoAccessory"then
                -- shortcut: legacy captures keep their size until a live Draco supplies RaceScale.
                local factor=type(entry.scale)=="number"and entry.scale>0 and entry.scale<math.huge and character.HumanoidRootPart.Size.Y/2/entry.scale or 1
                local hat0,hat1=States.hornAttachment(copy,body,factor);c0,c1=hat0 or c0,hat1 or c1
            end
            local handle=assert(copy:FindFirstChild(entry.handle or "Handle",true));handle.CFrame=body.CFrame*c0*c1:Inverse()
            local weld=Instance.new("Weld",handle);weld.Part0=body;weld.Part1=handle;weld.C0=c0;weld.C1=c1
            copy.Parent=character
            if copy.Name=="WingV2"then
                States.colorDraco(copy,cached(storage.Assets.SkinnedRigs.Wings.DracoWings)[self.dracoColor])
                assert(self.raceEpoch==epoch and character==player.Character and not self.closed,"Race preview replaced")
            end
            local track=States.playRaceIdle(copy)
            if track then self.raceTracks=self.raceTracks or {};table.insert(self.raceTracks,track)end
        end
        self.selected=race
        self:hideRaceCopies()
        if actual and actual.Value~=race.legacy then
            -- Preview state must not trigger the game's real race accessory controller.
            self.raceProjection={node=actual,original=actual.Value,written=actual.Value}
        end
        if self.stateSlots[6]then self:addState(6)end
        end)
        if not ok then if self.raceEpoch==epoch then self:restoreRace()end;error(message)end
        return true
    end
    local function watchRace(character)
        if self.raceWatcher then self.raceWatcher:Disconnect()end
        self.raceWatcher=character.DescendantAdded:Connect(function(node)
            if not self.selected then return end
            local item=node
            while item and item~=character do
                if States.isRaceAccessory(item)then
                    self:syncRaceItem(item)
                    break
                end
                item=item.Parent
            end
        end)
    end
    if player.Character then watchRace(player.Character)end
    table.insert(self.connections,player.CharacterAdded:Connect(watchRace))
    function self:clearPermanent()
        if self.tailSync then self.tailSync:Disconnect();self.tailSync=nil end
        if self.combat then self.combat:detach()end
        if self.magnetCombat then self.magnetCombat:detach()end
        if self.lightningCombat then self.lightningCombat:detach()end
        if self.northCombat then self.northCombat:detach()end
        if self.embers then self.embers:close();self.embers=nil end
        for _,item in ipairs(self.tails or {})do item:Destroy()end;self.tails=nil
        if self.skin then self.skin:close();self.skin=nil end
    end
    function self:permanent(name,tool,metadata)
        self:clearPermanent()
        if name=="Dragon-Dragon"and tool and tool:GetAttribute("BloxCatalogSkinId")==1780 then
            assert(self.northCombat,"Frostbound world equipment unavailable"):attach(tool,metadata);return
        end
        if name=="Lightning-Lightning"and tool then
            assert(self.lightningCombat,"Lightning preview unavailable"):attach(tool,metadata);return
        end
        if name=="Magnet-Magnet"and tool and tool:GetAttribute("BloxCatalogSkinId")==1538 then
            assert(self.magnetCombat,"Arcsteel preview unavailable"):attach(tool,metadata);return
        end
        if name~="Kitsune-Kitsune"then return end
        if tool and tool:GetAttribute("BloxCatalogSkinId")==1046 then self.skin=KitsuneSkin.new(storage)end
        if self.combat and tool then self.combat:attach(tool,metadata,self.skin)end
        local character=assert(player.Character)
        for i=1,3 do if character:FindFirstChild("KitsuneTail"..i)then return end end
        local effects=storage:FindFirstChild("EffectContainer");local kitsune=effects and effects:FindFirstChild("Kitsune")
        local tail=cached(kitsune and kitsune:FindFirstChild("Tail"))
        local embers=cached(kitsune and kitsune:FindFirstChild("Embers"))
        for i=1,3 do if character:FindFirstChild("KitsuneTail"..i)then return end end
        self.tails={}
        local function update(count,full,transformed)
            if self.embers and (not full or transformed)then self.embers:close();self.embers=nil end
            local ids={};if not transformed then for i=1,count do table.insert(ids,i)end end
            if #self.tails~=#ids then
                for _,model in ipairs(self.tails)do if model.Parent then model:Destroy()end end;table.clear(self.tails)
                tail({Root=character.HumanoidRootPart,Ids=ids,Tool=tool})
                for i=1,3 do local model=character:FindFirstChild("KitsuneTail"..i)
                    if model then
                        model:SetAttribute("BloxCatalogOwned",true);table.insert(self.tails,model)
                        if self.skin then self.skin:recolor(model)end
                    end
                end
            end
            if full and not transformed and not self.embers then
                self.embers=States.startEmbers(character.HumanoidRootPart,embers,workspace._WorldOrigin)
                if self.skin then for _,folder in ipairs(self.embers.folders)do self.skin:recolor(folder)end end
            end
        end
        local ok,message=pcall(update,3,true,false)
        if ok and self.combat and tool then self.combat.onStateChanged=update end
        if not ok then self:clearPermanent();error(message)end
        self.tailSync=game:GetService("RunService").RenderStepped:Connect(function()
            local target=self.combat and self.combat:displayCharacter()or character
            local torso=target and target:FindFirstChild("LowerTorso")
            if not torso then return end
            for _,model in ipairs(self.tails or {})do
                local root=model:FindFirstChild("RootPart");local weld=root and root:FindFirstChild("Weld")
                if weld and weld:IsA("JointInstance")and weld.Part0~=torso then weld.Part0=torso end
            end
        end)
    end
    function self:reset()
        self:restoreRace(true)
        if self.controlPreview then self.controlPreview:reset()end
        for _,def in ipairs(States.controls)do game.ContextActionService:UnbindAction(self.actionPrefix..def.key)end
        for key,button in pairs(self.added)do button:Destroy();self.added[key]=nil end
        for _,tool in ipairs(self.tools)do tool:Destroy()end;table.clear(self.tools)
        for tool,parent in pairs(self.stateParents)do
            if tool.Parent==self.stateStash then tool.Parent=parent.Parent and parent or player:FindFirstChildOfClass("Backpack")end
        end
        table.clear(self.stateParents);table.clear(self.stateSlots)
        if self.restoreSlots then self.restoreSlots()end
        if self.stateStash then self.stateStash:Destroy();self.stateStash=nil end
    end
    table.insert(self.connections,player.CharacterRemoving:Connect(function()
        self:clearPermanent();self:reset()
        for _,combat in pairs({self.swordCombat,self.meleeCombat,self.gunCombat})do combat:detach()end
    end))
    local elapsed=0
    self.contextSaved={}
    table.insert(self.connections,game:GetService("RunService").Heartbeat:Connect(function(dt)
        elapsed+=dt;if elapsed<.5 then return end;elapsed=0
        local desktop=contextParents()
        local dodge=desktop and desktop:FindFirstChild("BoundActionDodge")
        if dodge then
            if not self.contextSaved[dodge]then self.contextSaved[dodge]={visible=dodge.Visible}end
            dodge.Visible=false
        end
        for _,def in ipairs(States.controls)do
            local button=self.added[def.key]
            if button and (not button.Parent or self:owns(def))then button:Destroy();self.added[def.key]=nil;game.ContextActionService:UnbindAction(self.actionPrefix..def.key)end
        end
        watchProxies()
        self:hideRaceCopies()
        if self.raceProjection and self.raceProjection.node.Value~=self.raceProjection.written then self:restoreRace()end
    end))
    function self:close()
        self.closed=true
        clearProxyWatchers()
        game.ContextActionService:UnbindAction(self.actionPrefix.."Race")
        game.ContextActionService:UnbindAction(self.actionPrefix.."InstinctV2")
        if self.raceWatcher then self.raceWatcher:Disconnect();self.raceWatcher=nil end
        if self.swordCombat then self.swordCombat:close()end
        if self.meleeCombat then self.meleeCombat:close()end
        if self.gunCombat then self.gunCombat:close()end
        if self.lightningCombat then self.lightningCombat:close()end
        if self.northCombat then self.northCombat:close()end
        self:clearPermanent()
        self:reset();for _,connection in ipairs(self.connections)do connection:Disconnect()end
        for node,saved in pairs(self.contextSaved)do if node.Parent then node.Visible=saved.visible end end
        -- Keep captured anatomy across Catalog reloads; never replace V4 with a base sample.
    end
    return self
end
return States
