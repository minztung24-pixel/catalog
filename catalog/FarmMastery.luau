local NativeCombatData = require(script.Parent.NativeCombatData)
local Farm={};Farm.__index=Farm
Farm.keys={"M1","Z","X","C","V","F"}
function Farm.contact(meta,skills)
    return meta.kind=="Melee"or meta.kind=="Sword"or meta.kind=="Blox Fruit"and skills and skills.M1==true
end
local categories={Melee="Skills",["Blox Fruit"]="Permanent",Sword="Swords",Gun="Guns"}
local function nativeKey(key)return key=="M1"and "TAP"or key end
local function scalar(tool,name)
    local value=tool:FindFirstChild(name)
    return value and value:IsA("ValueBase")and tonumber(value.Value)or tonumber(tool:GetAttribute(name))
end
function Farm.isReal(tool)
    return tool:IsA("Tool")and categories[tool.ToolTip]~=nil
        and not tool:GetAttribute("BloxCatalogOwned")and not tool:GetAttribute("ClientCatalogOwned")
        and not tool:GetAttribute("BloxCatalogVisualWeapon")and not tool:GetAttribute("BloxCatalogAbility")
end
function Farm.pick(rows,current,preferBoss,now,ignored)
    local best,retained
    for _,row in ipairs(rows)do
        if row.health>0 and not(ignored[row.model]and ignored[row.model]>now)then
            if row.model==current then retained=row end
            if not best or preferBoss and row.boss and not best.boss
                or (not preferBoss or row.boss==best.boss)and row.distance<best.distance then best=row end
        end
    end
    if retained and not(preferBoss and best and best.boss and not retained.boss)then return retained end
    return best
end
function Farm.allowed(meta,key)
    local k=nativeKey(key);local level=meta.combat.Lvl[k]
    if key=="M1"and meta.kind~="Blox Fruit"then level=level or 1 end
    return type(level)=="number"and meta.mastery>=level,level
end
function Farm.cooldown(meta,key)
    local k=nativeKey(key);local base=tonumber(meta.combat.Cooldown[k])or 0
    if key=="M1"then
        return math.max(base,meta.tapCooldown or(meta.kind=="Gun"and 1.5 or .45))+.08
    end
    -- Continuous skills are tapped, never held indefinitely. The native controller
    -- still owns cooldown/energy validation; this is only a conservative scheduler.
    return math.max(base,.8)+.35
end
function Farm:nextKey(now)
    local function ready(key)
        return self.skills[key]and Farm.allowed(self.meta,key)and now>=(self.last[key]or 0)
            and self.adapter:ready(self.meta,key)
    end
    -- Finish low-health targets with M1 rather than spending another major skill.
    if self.target and self.target.maxHealth>0 and self.target.health/self.target.maxHealth<=.12 and ready("M1")then return "M1"end
    local skills={"Z","X","C","V","F"}
    for offset=1,#skills do
        local index=((self.skillCursor or 0)+offset-1)%#skills+1
        if ready(skills[index])then return skills[index],index end
    end
    if ready("M1")then return "M1"end
end
function Farm.new(adapter)
    return setmetatable({adapter=adapter,enabled=false,verified=false,skills={},preferences={},
        ignored=setmetatable({},{__mode="k"}),last={},preferBoss=true,height=18,speed=180,noclip=true,message="Chọn trang bị thật rồi bấm Xác minh.",
        cooldownsById={},changed=function()end,nextScan=0,nextMetadata=0,nextAction=0,closed=false},Farm)
end
function Farm:notify(message)
    if message then self.message=message end
    self.changed(self)
end
function Farm:select(entry)
    self:stop();self.selected=entry;self.verified=false;self.meta=nil;self.target=nil
    self:notify(entry and "Đã chọn "..entry.name.." · cần xác minh."or "Chọn trang bị thật.")
end
function Farm:verify()
    self:stop();self.verified=false
    if not self.selected then self:notify("Chưa chọn trang bị.");return false end
    local ok,meta=pcall(self.adapter.describe,self.adapter,self.selected)
    if not ok then self:notify("Không xác minh được: "..tostring(meta));return false end
    self.meta=meta;self.verified=true
    local id=tostring(meta.id)
    self.skills=self.preferences[id]or {M1=true,Z=true,X=true,C=true,V=false,F=false}
    self.preferences[id]=self.skills
    self:notify("Đã xác minh "..meta.name.." · Mastery "..meta.mastery)
    return true
end
function Farm:toggleSkill(key)
    if not table.find(Farm.keys,key)then return end
    if self.meta and not Farm.allowed(self.meta,key)then return end
    self.skills[key]=not self.skills[key]
    if self.enabled and not self.skills[key]and self.lastKey==key then self.adapter:release()end
    self:notify()
end
function Farm:start()
    if self.closed or not self.verified or not self.meta then self:notify("Chọn và xác minh trang bị trước.");return false end
    local any=false;for _,key in ipairs(Farm.keys)do if self.skills[key]and Farm.allowed(self.meta,key)then any=true end end
    if not any then self:notify("Bật ít nhất một đòn đã mở khóa.");return false end
    local ok,why=pcall(self.adapter.begin,self.adapter,self.meta)
    if not ok then self:notify("Chưa bật farm: "..tostring(why));return false end
    local id=tostring(self.meta.id)
    self.last=self.cooldownsById[id]or {};self.cooldownsById[id]=self.last
    self.enabled=true;self.nextScan=0;self.nextAction=0;self.target=nil;self.skillCursor=0
    self:notify("Farm ON · đang tìm boss/quái đang sống.");return true
end
function Farm:stop()
    self.enabled=false;self.target=nil
    self.adapter:finish()
    self:notify("Farm OFF · đã dừng bay và nhả phím.")
end
function Farm:update(now)
    if self.closed or not self.enabled then return end
    if not self.adapter:hasTool(self.meta)then
        self:stop();self.verified=false;self:notify("Trang bị thật không còn trong túi. Chọn và xác minh lại.");return
    end
    if not self.adapter:alive()then
        self:stop();self.verified=false;self:notify("Nhân vật đã chết. Xác minh rồi bật lại sau hồi sinh.");return
    end
    if self.adapter:blocked()then self.adapter:release();self.adapter:hold();self:notify("Tạm dừng đánh khi nhập chữ hoặc mở menu.");return end
    if now>=self.nextMetadata then
        self.nextMetadata=now+1
        local ok,meta=pcall(self.adapter.describe,self.adapter,self.selected)
        if ok then self.meta=meta end
    end
    if self.adapter.casting and self.adapter:casting()then
        if self.adapter.castMotion then self.adapter:castMotion(true)end
        self:notify("Đang dùng "..tostring(self.lastKey or "chiêu").." · chờ chiêu hoàn tất")
        return
    end
    if self.adapter.castMotion then self.adapter:castMotion(false)end
    if now>=self.nextScan then
        self.nextScan=now+.35
        local row=Farm.pick(self.adapter:enemies(),self.target and self.target.model,self.preferBoss,now,self.ignored)
        if not row or not self.target or row.model~=self.target.model then
            self.adapter:release();self.target=row;self.damageAt=now;self.engagedAt=nil;self.travelAt=now;self.health=row and row.health
        else self.target=row end
        if row then
            if row.health<(self.health or row.health)then self.damageAt=now;self.health=row.health end
            self:notify((row.boss and "Boss: "or "Quái: ")..row.name.." · HP "..math.ceil(row.health).."/"..math.ceil(row.maxHealth))
        else self:notify("Đang tìm boss/quái · chờ xuất hiện trong server.")end
    end
    if self.preferBoss and not(self.target and self.target.boss)and self.adapter.searchBoss then
        local searching,name=self.adapter:searchBoss(now,self.speed,self.noclip)
        if searching then
            self.adapter:release();self.target=nil;self:notify("Đang tìm boss: "..tostring(name).." · kiểm tra spawn trong server")
            return
        end
    end
    if not self.target then self.adapter:patrol(now,self.adapter.searchBoss and false or self.preferBoss);return end
    if self.engagedAt and now-(self.damageAt or now)>18 then
        self.ignored[self.target.model]=now+25;self.target=nil;self.nextScan=0
        self.adapter:release();self:notify("Không nhận sát thương · chuyển mục tiêu khác.");return
    end
    local ready=self.adapter:approach(self.target,self.meta,self.height,self.skills,self.speed,self.noclip)
    if not ready then
        if not self.engagedAt then self.damageAt=now end
        if now-(self.travelAt or now)>60 then self.ignored[self.target.model]=now+45;self.target=nil;self.nextScan=0 end
        return
    end
    self.travelAt=now
    if now<self.nextAction then return end
    self.adapter:equip(self.meta)
    local key,index=self:nextKey(now)
    if not key then self:notify("Đang chờ hồi chiêu / năng lượng · "..self.meta.name);return end
    if self.adapter:press(self.meta,key,self.target)then
        self.engagedAt=self.engagedAt or now;self.lastKey=key
        self.last[key]=now+Farm.cooldown(self.meta,key)
        if index then self.skillCursor=index end
        self.nextAction=now+(key=="M1"and math.min(.65,Farm.cooldown(self.meta,key))or .4)
    end
end
function Farm:close()
    if self.closed then return end;self:stop();self.closed=true
    if self.connection then self.connection:Disconnect()end
    if self.collisionConnection then self.collisionConnection:Disconnect()end
    self.changed=function()end
end

function Farm.runtime(player,options)
    options=options or {}
    local rs=game:GetService("ReplicatedStorage");local ws=game:GetService("Workspace")
    local uis=game:GetService("UserInputService");local pg=player:WaitForChild("PlayerGui")
    local a={player=player,held={},epoch=0,patrolVisited=setmetatable({},{__mode="k"})}
    local function module(name)return require(rs:WaitForChild(name,3))end
    local function containers()return {player.Character,player:FindFirstChildOfClass("Backpack"),pg:FindFirstChild("BloxCatalogAbilityStash")}end
    local function root()local c=player.Character;return c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")end
    function a:listTools()
        local out={};local seen={}
        for _,container in pairs(containers())do for _,tool in ipairs(container:GetChildren())do
            if Farm.isReal(tool)and not seen[tool]then seen[tool]=true;table.insert(out,{tool=tool,name=tool.Name,kind=tool.ToolTip,id=tool:GetAttribute("ItemId")})end
        end end
        table.sort(out,function(x,y)return x.kind==y.kind and x.name<y.name or x.kind<y.kind end);return out
    end
    function a:hasTool(meta)
        if not meta or not meta.tool or not meta.tool.Parent or not Farm.isReal(meta.tool)then return false end
        for _,container in pairs(containers())do if meta.tool.Parent==container then return true end end;return false
    end
    function a:describe(entry)
        assert(self:hasTool(entry),"Không tìm thấy trang bị thật")
        self.config=self.config or module("ItemConfig");self.service=self.service or module("ItemReplicationService")
        local id=tonumber(entry.tool:GetAttribute("ItemId"));local config=id and self.config.tryGet(id)
        assert(config and config.Index.IdType=="Moveset","Đây không phải trang bị chiến đấu thật")
        local name=config.Index.StorageKey;local combat=self.service:ReadItem(self.service.KEYS.COMBAT_DATA,id,nil)
        local folders=pg:FindFirstChild("MovesetModules");local folder=folders and folders:FindFirstChild(name)
        local aggregate=folder and folder:FindFirstChild("LegacyDataAggregate")
        if not combat and aggregate then combat=require(aggregate)end
        combat=combat or NativeCombatData[name]
        assert(type(combat)=="table"and type(combat.Lvl)=="table"and type(combat.Cooldown)=="table","Chưa tải dữ liệu chiêu. Cầm trang bị một lần rồi xác minh lại.")
        local mastery=self.service:ReadItem(self.service.KEYS.MASTERY,id,nil)or scalar(entry.tool,"Level")
        assert(type(mastery)=="number"and mastery>=1 and mastery<=600,"Mastery thật chưa sẵn sàng")
        return {id=id,tool=entry.tool,name=name,kind=entry.tool.ToolTip,mastery=mastery,combat=combat,tapCooldown=scalar(entry.tool,"Cooldown")}
    end
    function a:alive()local r,h=root();return r~=nil and h~=nil and h.Health>0 end
    function a:equip(meta)
        local _,hum=root();if meta.tool.Parent~=player.Character and hum then hum:EquipTool(meta.tool)end
    end
    function a:begin(meta)
        assert(self:alive(),"Chờ nhân vật hồi sinh")
        self.input=self.input or uis:CreateVirtualInput()
        assert(self.input,"Môi trường này chưa hỗ trợ điều khiển tự động")
        if options.prepare then options.prepare(categories[meta.kind])end
        assert(self:hasTool(meta),"Trang bị đã thay đổi sau khi gỡ preview")
        self.originalTool=player.Character:FindFirstChildOfClass("Tool")
        self.began=true;self.sessionGeneration=(self.sessionGeneration or 0)+1;self.farmTool=meta.tool
        self:equip(meta);self.epoch+=1
    end
    function a:release()
        self.epoch+=1
        for key,position in pairs(self.held)do
            pcall(function()
                if key=="M1"then self.input:SendMouseButton(position,Enum.UserInputType.MouseButton1,false)
                else self.input:SendKey(false,Enum.KeyCode[key])end
            end)
        end
        self.held={}
    end
    function a:clearMotion()
        if self.position then self.position:Destroy();self.position=nil end
        if self.orientation then self.orientation:Destroy();self.orientation=nil end
        if self.attachment then self.attachment:Destroy();self.attachment=nil end
        local r,h=root();if h and self.savedHumanoid==h then h.AutoRotate=self.autoRotate end
        if r and self.motionRoot==r then r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero end
        self.motionRoot=nil;self.savedHumanoid=nil
        self.recovery=nil;self.progressAt=nil;self.escapeUntil=nil
    end
    function a:finish()
        self:release();self:clearMotion()
        self:setNoclip(false)
        local _,h=root()
        local camera=ws.CurrentCamera
        if self.camera==camera and self.savedCameraType then
            camera.CameraType=self.savedCameraType;camera.CameraSubject=self.savedCameraSubject
        end
        self.camera=nil;self.savedCameraType=nil
        if self.began and h then
            local original=self.originalTool;local farmTool=self.farmTool;local character=player.Character
            local generation=self.sessionGeneration
            local function restore()
                if self.sessionGeneration~=generation or player.Character~=character or h.Health<=0 then return true end
                local current=character:FindFirstChildOfClass("Tool")
                if current and current~=farmTool and current~=original then return true end
                if original and original.Parent and Farm.isReal(original)then
                    if current==original then return true end;h:EquipTool(original)
                else
                    if not current then return true end;h:UnequipTools()
                end
                return false
            end
            if not restore()then task.spawn(function()
                -- A native cast may defer an equip until its animation ends.
                -- Releasing farm input never cancels or fabricates that cast.
                for _=1,25 do task.wait(.1);if restore()then break end end
            end)end
        end
        self.began=false;self.originalTool=nil;self.patrolPoint=nil
    end
    function a:enemies()
        local r=root();local folder=ws:FindFirstChild("Enemies");local out={}
        if not r or not folder then return out end
        for _,model in ipairs(folder:GetChildren())do
            local h=model:FindFirstChildOfClass("Humanoid");local part=model:FindFirstChild("HumanoidRootPart")
            if h and part and h.Health>0 and not game.Players:GetPlayerFromCharacter(model)
                and not model:GetAttribute("BloxCatalogOwned")and not model:GetAttribute("BloxCatalogClone")then
                table.insert(out,{model=model,root=part,health=h.Health,maxHealth=h.MaxHealth,name=model.Name,
                    boss=model:GetAttribute("IsBoss")==true or model.Name:find("[Boss]",1,true)~=nil,
                    distance=(r.Position-part.Position).Magnitude})
            end
        end;return out
    end
    function a:blocked()
        if uis:GetFocusedTextBox()or game:GetService("GuiService").MenuIsOpen then return true end
        local main=pg:FindFirstChild("Main")
        for _,name in ipairs({"Dialogue","Shop","Inventory","Gifts"})do
            local node=main and main:FindFirstChild(name)
            if node and node:IsA("GuiObject")and node.Visible then return true end
        end
        return false
    end
    function a:hold()local r=root();if r and self.position then self.position.Position=r.Position end end
    function a:setNoclip(enabled)
        self.collisionSaved=self.collisionSaved or setmetatable({},{__mode="k"})
        if enabled then
            self.recovery=nil
            local character=player.Character
            for _,part in ipairs(character and character:GetDescendants()or {})do if part:IsA("BasePart")then
                if self.collisionSaved[part]==nil then self.collisionSaved[part]=part.CanCollide end
                part.CanCollide=false
            end end
        else
            for part,value in pairs(self.collisionSaved)do if part.Parent then part.CanCollide=value end end
            self.collisionSaved=setmetatable({},{__mode="k"})
        end
    end
    function a:updateCamera(dt,target)
        local camera=ws.CurrentCamera;local r,h=root();if not camera or not r then return end
        if self.camera~=camera then
            self.camera=camera;self.savedCameraType=camera.CameraType;self.savedCameraSubject=camera.CameraSubject
            local back=camera.CFrame.Position-r.Position;back=Vector3.new(back.X,0,back.Z)
            self.cameraBack=back.Magnitude>1 and back.Unit or Vector3.zAxis
        end
        local focus=r.Position+Vector3.new(0,1.5,0)
        local distance=26
        if target and target.root.Parent and(target.root.Position-r.Position).Magnitude<80 then
            focus=focus:Lerp(target.root.Position,.3)
            distance=math.clamp(26+(target.root.Position-r.Position).Magnitude*.25,26,42)
        end
        camera.CameraType=Enum.CameraType.Scriptable;camera.CameraSubject=h
        local desired=CFrame.lookAt(focus+self.cameraBack*distance+Vector3.new(0,12,0),focus)
        camera.CFrame=camera.CFrame:Lerp(desired,1-math.exp(-dt*12));camera.Focus=CFrame.new(focus)
    end
    function a:searchBoss(now,speed,noclip)
        self.travelSpeed=speed;self.flyNoclip=noclip;self:setNoclip(noclip)
        if self.nextBossSweep and now<self.nextBossSweep then return false end
        local r=root();if not r then return false end
        local origin=ws:FindFirstChild("_WorldOrigin");local folder=origin and origin:FindFirstChild("EnemySpawns")
        self.bossVisited=self.bossVisited or setmetatable({},{__mode="k"})
        local point=self.bossPoint
        if point and(not point.Parent or(point.Position-r.Position).Magnitude<65 or now>(self.bossDeadline or now))then
            self.bossVisited[point]=true;self.bossPoint=nil;point=nil
        end
        if not point then
            local distance
            for _,candidate in ipairs(folder and folder:GetChildren()or {})do
                if candidate:IsA("BasePart")and candidate.Name:lower():find("boss",1,true)
                    and candidate:GetAttribute("Active")~=false and not self.bossVisited[candidate]then
                    local d=(candidate.Position-r.Position).Magnitude
                    if not distance or d<distance then point=candidate;distance=d end
                end
            end
            if not point then
                self.nextBossSweep=now+45;self.bossVisited={};return false
            end
            self.bossPoint=point;self.bossDeadline=now+math.clamp((point.Position-r.Position).Magnitude/(speed or 180)+10,15,95)
            task.spawn(function()pcall(player.RequestStreamAroundAsync,player,point.Position,3)end)
        end
        self:move(point.Position+Vector3.new(0,24,0))
        return true,point.Name
    end
    function a:recover()
        local r=root();if not r or self.recovery then return end
        local ground=ws:Raycast(r.Position,Vector3.new(0,-300,0),self.ray)
        if not ground then return end
        local origin=ws:FindFirstChild("_WorldOrigin");local spawns=origin and origin:FindFirstChild("EnemySpawns")
        local nearest,distance
        for _,point in ipairs(spawns and spawns:GetChildren()or {})do
            if point:IsA("BasePart")and point:GetAttribute("Active")~=false and not point.Name:find("[Boss]",1,true)then
                local d=(point.Position-ground.Position).Magnitude
                if d<2800 and(not distance or d<distance)then nearest=point;distance=d end
            end
        end
        if nearest then self.recovery={phase="land",ground=ground.Position+Vector3.new(0,3,0),destination=nearest.Position,started=os.clock()}end
    end
    function a:move(goal)
        local r,h=root();if not r or not h then return false end
        if self.motionRoot~=r then
            self:clearMotion();self.motionRoot=r;self.savedHumanoid=h;self.autoRotate=h.AutoRotate;h.AutoRotate=false
            local attachment=Instance.new("Attachment");attachment.Name="CatalogFarmAttachment";attachment.Parent=r;self.attachment=attachment
            local position=Instance.new("AlignPosition");position.Name="CatalogFarmPosition"
            position.Mode=Enum.PositionAlignmentMode.OneAttachment;position.Attachment0=attachment
            position.MaxForce=math.max(80000,r.AssemblyMass*ws.Gravity*12);position.MaxVelocity=self.travelSpeed or 180
            position.Responsiveness=15;position.ApplyAtCenterOfMass=true;position.Position=r.Position;position.Parent=r;self.position=position
            local orientation=Instance.new("AlignOrientation");orientation.Name="CatalogFarmOrientation"
            orientation.Mode=Enum.OrientationAlignmentMode.OneAttachment;orientation.Attachment0=attachment
            orientation.MaxTorque=math.max(50000,r.AssemblyMass*5000);orientation.Responsiveness=15;orientation.Parent=r;self.orientation=orientation
        end
        self.ray=self.ray or RaycastParams.new();self.ray.ExcludeInstances={player.Character,ws:FindFirstChild("Enemies")}
        self.ray.RespectCanCollide=true
        local delta=goal-r.Position
        local now=os.clock()
        if not self.progressAt then self.progressAt=now;self.progressPosition=r.Position end
        if not self.flyNoclip and now-self.progressAt>2 then
            if(self.progressPosition-r.Position).Magnitude<2 and delta.Magnitude>8 then
                self.escapeUntil=now+3;self.escapeAngle=((self.escapeAngle or -45)+45)%360
                self:recover()
            end
            self.progressAt=now;self.progressPosition=r.Position
        end
        local recovery=self.recovery
        if recovery then
            self.position.MaxVelocity=25
            if now-recovery.started>45 then self.recovery=nil
            elseif recovery.phase=="land"then
                goal=recovery.ground
                if(r.Position-goal).Magnitude<4 then
                    recovery.phase="waiting"
                    task.spawn(function()
                        local path=game:GetService("PathfindingService"):CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=6})
                        local ok=pcall(path.ComputeAsync,path,recovery.ground,recovery.destination)
                        if ok and path.Status==Enum.PathStatus.Success then recovery.points=path:GetWaypoints();recovery.index=2;recovery.phase="walk"
                        else recovery.phase="failed"end
                        path:Destroy()
                    end)
                end
            elseif recovery.phase=="walk"then
                local point=recovery.points[recovery.index]
                if not point or recovery.index>3 and not ws:Raycast(r.Position,Vector3.new(0,90,0),self.ray)then
                    self.recovery=nil
                else
                    goal=point.Position+Vector3.new(0,3,0)
                    if point.Action==Enum.PathWaypointAction.Jump then goal+=Vector3.new(0,4,0)end
                    if(r.Position-goal).Magnitude<3 then recovery.index+=1 end
                end
            elseif recovery.phase=="failed"then self.recovery=nil
            else goal=r.Position end
        else self.position.MaxVelocity=self.travelSpeed or 180 end
        delta=goal-r.Position
        if not recovery and not self.flyNoclip and delta.Magnitude>8 then
            local size=Vector3.new(3,4,3)
            local function clear(step)return not ws:Blockcast(CFrame.new(r.Position),size,step,self.ray)end
            if self.escapeUntil and now<self.escapeUntil then
                local flat=Vector3.new(delta.X,0,delta.Z)
                flat=flat.Magnitude>.1 and flat.Unit or Vector3.zAxis
                local step=CFrame.Angles(0,math.rad(self.escapeAngle or 0),0):VectorToWorldSpace(flat)*22
                goal=r.Position+step;delta=step
            end
            if not clear(delta.Unit*math.min(delta.Magnitude,26))then
                -- Exit roofs horizontally before climbing; climb over walls only
                -- when the space above is clear. Never disable map collisions.
                local flat=Vector3.new(delta.X,0,delta.Z)
                flat=flat.Magnitude>.1 and flat.Unit or r.CFrame.LookVector
                local candidates={Vector3.new(0,24,0),flat*24}
                for _,angle in ipairs({45,-45,90,-90,180})do
                    table.insert(candidates,CFrame.Angles(0,math.rad(angle),0):VectorToWorldSpace(flat)*24)
                end
                local chosen
                for _,step in ipairs(candidates)do if clear(step)then chosen=step;break end end
                goal=r.Position+(chosen or Vector3.zero)
            end
        end
        self.position.Position=goal
        return not recovery and(r.Position-goal).Magnitude<7
    end
    function a:approach(target,meta,height,skills,speed,noclip)
        if not target.root.Parent or target.health<=0 then return false end
        local r=root();if not r then return false end
        self.travelSpeed=speed or 180;self.flyNoclip=noclip==true;self:setNoclip(self.flyNoclip)
        local contact=Farm.contact(meta,skills)
        local above=contact and 2.5 or height
        local _,hum=root();local now=os.clock()
        if hum and self.lastHealth and hum.Health<self.lastHealth then self.dodgeUntil=now+.85 end
        self.lastHealth=hum and hum.Health
        local dodging=self.dodgeUntil and now<self.dodgeUntil
        if dodging then above=height+14 end
        local horizontal=Vector3.new(r.Position.X-target.root.Position.X,0,r.Position.Z-target.root.Position.Z).Magnitude
        local y=horizontal>65 and math.max(r.Position.Y,target.root.Position.Y+above+25)or target.root.Position.Y+above
        local behind=-target.root.CFrame.LookVector
        behind=Vector3.new(behind.X,0,behind.Z);behind=behind.Magnitude>.1 and behind.Unit or Vector3.zAxis
        local goal=Vector3.new(target.root.Position.X,y,target.root.Position.Z)+behind*(contact and 5 or 8)
        local arrived=self:move(goal)
        local flat=Vector3.new(target.root.Position.X,r.Position.Y,target.root.Position.Z)
        if self.orientation and(flat-r.Position).Magnitude>.1 then self.orientation.CFrame=CFrame.lookAt(r.Position,flat)end
        if not arrived then self:release()end
        local vertical=math.abs(r.Position.Y-target.root.Position.Y)
        return not dodging and arrived and horizontal<(contact and 8 or 14)and(not contact or vertical<4)
    end
    function a:patrol(now,preferBoss)
        local r=root();if not r or self:blocked()then self:hold();return end
        if not self.patrolPoint or not self.patrolPoint.Parent then
            local origin=ws:FindFirstChild("_WorldOrigin");local spawns=origin and origin:FindFirstChild("EnemySpawns")
            local best,bestScore
            for _,point in ipairs(spawns and spawns:GetChildren()or {})do if point:IsA("BasePart")and point:GetAttribute("Active")~=false then
                local age=self.patrolVisited[point]
                if not age or now-age>45 then
                    local distance=(point.Position-r.Position).Magnitude
                    local boss=point.Name:find("[Boss]",1,true)~=nil
                    local score=distance-(preferBoss and boss and 10000 or 0)
                    if not bestScore or score<bestScore then best=point;bestScore=score end
                end
            end end
            self.patrolPoint=best;self.patrolStarted=now
            self.patrolTimeout=best and math.clamp((best.Position-r.Position).Magnitude/45+12,18,150)or 18
            if best and not self.streaming then self.streaming=true;task.spawn(function()
                pcall(player.RequestStreamAroundAsync,player,best.Position,3);self.streaming=false
            end)end
        end
        local point=self.patrolPoint
        if point then
            local goal=point.Position+Vector3.new(0,24,0)
            if self:move(goal)or now-(self.patrolStarted or now)>(self.patrolTimeout or 18)then self.patrolVisited[point]=now;self.patrolPoint=nil end
        else self:hold()end
    end
    function a:ready(meta,key)
        local energy=player.Character and player.Character:FindFirstChild("Energy")
        local cost=meta.combat.Cost and tonumber(meta.combat.Cost[nativeKey(key)])or 0
        if energy and energy:IsA("ValueBase")and energy.Value<cost then return false end
        if self.held.M1 or next(self.held)then return false end
        local holding=meta.tool:FindFirstChild("Holding");if holding and holding.Value then return false end
        return true
    end
    function a:casting()
        if next(self.held)then return true end
        local character=player.Character
        for _,name in ipairs({"Busy","Stun"})do
            local node=character and character:FindFirstChild(name)
            if node and node:IsA("ValueBase")and(node.Value==true or type(node.Value)=="number"and node.Value>0)then return true end
        end
        local tool=character and character:FindFirstChildOfClass("Tool")
        local holding=tool and tool:FindFirstChild("Holding")
        return holding and holding.Value==true or false
    end
    function a:castMotion(casting)
        if self.position then
            if not casting and not self.position.Enabled then local r=root();if r then self.position.Position=r.Position end end
            self.position.Enabled=not casting
        end
        if self.orientation then self.orientation.Enabled=not casting end
    end
    function a:press(meta,key,target)
        if not self:hasTool(meta)or meta.tool.Parent~=player.Character or self:blocked()then return false end
        local camera=ws.CurrentCamera;if not camera then return false end
        local aim=target.root.Position;local r=root();if not r then return false end
        local point,visible=camera:WorldToScreenPoint(aim);if not visible then return false end
        local position=Vector2.new(point.X,point.Y)
        for _,node in ipairs(pg:GetGuiObjectsAtPosition(position.X,position.Y))do if node.Active then return false end end
        self.input:SendMousePosition(position)
        self.held[key]=position
        local ok,why=pcall(function()
            if key=="M1"then self.input:SendMouseButton(position,Enum.UserInputType.MouseButton1,true)
            else self.input:SendKey(true,Enum.KeyCode[key])end
        end)
        if not ok then self:release();error(why)end
        local epoch=self.epoch
        task.delay(key=="M1"and .1 or .25,function()if self.epoch==epoch then self:release()end end)
        return true
    end
    local farm=Farm.new(a);local elapsed=0
    local run=game:GetService("RunService")
    farm.collisionConnection=run.PreSimulation:Connect(function()if farm.enabled then a:setNoclip(farm.noclip)end end)
    farm.connection=run.Heartbeat:Connect(function(dt)
        local ok,why=xpcall(function()
            if farm.enabled then a:updateCamera(dt,farm.target);a.travelSpeed=farm.speed;a.flyNoclip=farm.noclip end
            elapsed+=dt;if elapsed<.1 then return end;elapsed=0
            farm:update(os.clock())
        end,debug.traceback)
        if not ok then farm:stop();farm:notify("Farm đã dừng: "..tostring(why))end
    end)
    return farm
end
return Farm
