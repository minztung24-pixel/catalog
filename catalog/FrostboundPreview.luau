local NativeShop = require(script.Parent.NativeShop)
local Frostbound={}
local keys={M1="TAP",Z="Z",X="X",C="C",V="V",F="F"}
function Frostbound.supports(item)
    return item and item.id=="1771"and item.skinId=="1780"
end

-- Own only the keys started by this preview. Delayed tap releases cannot release
-- a newer hold, and input never falls through to the player's equipped fruit.
function Frostbound.controls(client,metadata,clock,valid)
    local self={held={},cooldowns={},durations={}}
    clock=clock or os.clock
    function self:remaining(key)
        if self.held[key]then return 1 end
        return math.clamp(((self.cooldowns[key]or 0)-clock())/math.max(.001,self.durations[key]or 0),0,1)
    end
    function self:down(key,point)
        if self.closed or not keys[key]or not valid()or self.held[key]or self:remaining(key)>0 then return false end
        if next(self.held)then return false end
        local token={};self.held[key]=token
        local ok,why=pcall(client.SkillDown,keys[key],point)
        if not ok then self.held[key]=nil;return false,tostring(why)end
        return true,token
    end
    function self:up(key,token)
        if self.closed or not self.held[key]or token and token~=self.held[key]then return false end
        self.held[key]=nil
        if not valid()then return false end
        local ok,why=pcall(client.SkillUp,keys[key])
        local duration=metadata.Cooldown[key=="M1"and "TAP"or key]or 0
        self.durations[key]=duration;self.cooldowns[key]=clock()+duration
        return ok,not ok and tostring(why)or nil
    end
    function self:close()
        if self.closed then return end
        if valid()then for key in pairs(self.held)do pcall(client.SkillUp,keys[key])end end
        self.closed=true;table.clear(self.held)
    end
    return self
end

function Frostbound.new(player,notify,onModeChanged)
    local self={};local storage=game:GetService("ReplicatedStorage")
    local playerGui=player:WaitForChild("PlayerGui")
    local actions=game:GetService("ContextActionService")
    local input=game:GetService("UserInputService")
    local action="BloxCatalogFrostbound_"..game:GetService("HttpService"):GenerateGUID(false)
    local function report(message)if notify then notify(message)end end
    local function owns(session)
        return self.session==session and not session.closed and session.controller.TryGetCurrentClass()==session.class
    end
    function self:close()
        local session=self.session;if not session then return end
        if session.controls then session.controls:close()end
        session.closed=true;self.session=nil
        actions:UnbindAction(action)
        game:GetService("RunService"):UnbindFromRenderStep(action.."Camera")
        for _,connection in ipairs(session.connections)do connection:Disconnect()end
        if session.root then pcall(session.root.unmount,session.root)end
        if session.gui then session.gui:Destroy()end
        if session.controller.TryGetCurrentClass()==session.class then
            pcall(session.controller.Destroy);pcall(session.controller.SetBackdrop,nil)
        end
        if onModeChanged then onModeChanged(false)end
    end
    local function pointer()
        local point=player:GetMouse().Hit.Position
        if point.X~=point.X or point.Magnitude==math.huge then
            local frame=workspace.CurrentCamera.CFrame;point=frame.Position+frame.LookVector*1000
        end
        return point
    end
    function self:tap(key)
        local session=self.session
        if not session or not session.controls then return false end
        local ok,token=session.controls:down(key,pointer())
        if not ok then return false,token end
        task.delay(.12,function()
            if owns(session)then session.controls:up(key,token)end
        end)
        return true
    end
    local function render(session)
        local React=require(storage.Packages.React)
        local Skills=require(storage.React.Components.Skills)
        local Binding=require(storage.React.Contexts.Skills.Binding)
        local Button=require(storage.React.Components.Button)
        local constants=require(storage.React.CONSTANTS)
        local rows={}
        for _,row in ipairs(session.skillRows)do
            local key=row[1]
            table.insert(rows,{Key=key,KeyLabel=key,Name=row[3],Detail="Mas. "..session.metadata.Lvl[key],
                IsLocked=not session.ready,
                OnActivated=function()self:tap(key)end,
                ReadCooldown=function()return session.controls and session.controls:remaining(key)or 1 end})
        end
        local mastery=table.freeze({Text="Mastery 600 (MAX)",Detail="",Alpha=1})
        local binding={Key=action,Priority=10000,Title="FROSTBOUND · DRAGON (NORTH)",Skills=rows,
            ReadMastery=function()return mastery end,ReadMeter=session.readMeter,
            Tap={Key="M1",Name="M1",KeyLabel="M1",IsLocked=not session.ready,OnActivated=function()self:tap("M1")end},
            OnAction=function(payload)
                if payload.Type=="Tap"then self:tap("M1")end
            end}
        NativeShop.present(session.root.render,session.root,React.createElement(Binding.Provider,{value=binding},{
            Skills=React.createElement(Skills,{Size=UDim2.fromScale(1,1),OnAction=binding.OnAction}),
            Back=React.createElement(Button,{Text="Back",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-18,0,16),
                Size=UDim2.fromOffset(110,42),ZIndex=10,
                BackgroundColor3=constants.COLOR.PRIMARY.BACKGROUND,ElevatedBackgroundColor3=constants.COLOR.LEGACY.BUTTON_BORDER,
                OnClick=function()self:close()end}),
            Title=React.createElement("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromScale(.15,.025),
                Size=UDim2.fromScale(.7,.06),FontFace=constants.FONT.FACE.BODY_BOLD,TextSize=32,
                TextColor3=Color3.fromRGB(95,210,255),TextStrokeTransparency=0,
                Text=session.ready and "Frostbound <Dragon (North)>"or "Loading Frostbound..."}),
            Hint=React.createElement("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,1),
                Position=UDim2.fromScale(.5,.98),Size=UDim2.fromOffset(550,30),FontFace=constants.FONT.FACE.BODY,
                TextSize=16,TextColor3=constants.COLOR.PALETTE.WHITE,TextStrokeTransparency=0,
                Text="M1  ·  Z  X  C  V  F"})
        }))
    end
    function self:open(item)
        if self.destroyed then return false,"Preview closed"end
        if not Frostbound.supports(item)then return false,"Unsupported Frostbound skin"end
        if self.session then return true end
        if playerGui:FindFirstChild("BloxCatalogCheckout")or playerGui:FindFirstChild("BloxCatalogPurchaseChoice")then
            return false,"Close the current checkout first."
        end
        local controller=require(storage.Controllers.SceneController)
        if controller.TryGetCurrentClass()then return false,"Close the current Shop Preview first."end
        local session={controller=controller,connections={},character=player.Character,ready=false,started=os.clock()}
        self.session=session
        local ok,why=xpcall(function()
            local config=require(storage.ItemConfig)
            local skin=assert(config.tryGet(1780))
            assert(skin.Skin.Physical==1771 and skin.Skin.Adornee==1778,"Native Frostbound definition changed")
            local service=require(storage.ItemReplicationService)
            session.metadata=assert(service:ReadItem(service.KEYS.COMBAT_DATA,1778,nil),"Native North combat metadata unavailable")
            session.skillRows=assert(require(storage.FruitSkills)["Dragon-Dragon"])[1]
            local factory=assert(controller.Scenes["Dragon (North)-Dragon (North)"],"Native North preview unavailable").new
            local camera=require(storage.Controllers.CameraController)
            local before=getfenv(camera.new)
            setfenv(camera.new,setmetatable({require=require},{__index=before}))
            controller.SetBackdrop("WinterScene")
            local built,cls=pcall(NativeShop.present,factory,{SkinStorageName=skin.Index.StorageKey})
            setfenv(camera.new,before)
            assert(built,cls);session.class=cls
            assert(owns(session),"Preview changed while loading")
            cls.Data.Scene:Init()
            cls.PlaySequence({Name="CatalogInteractiveFrostbound",OnFinish=function()
                if not owns(session)then return end
                cls.Camera.SetCameraType("Inspect");session.ready=true
            end})
            session.client=assert(cls.Rig.RigClient,"Native preview input unavailable")
            local framing=require(storage.Controllers.SceneController.SceneControllerUtil)
            game:GetService("RunService"):BindToRenderStep(action.."Camera",Enum.RenderPriority.Camera.Value,function(dt)
                if not owns(session)or not session.ready then return end
                local rig=cls.Rig.TryGetRig();local root=rig and rig:FindFirstChild("HumanoidRootPart")
                if not root then return end
                local transformed=rig:FindFirstChild("WesternDragonRig")~=nil
                local floor=cls.Data.Scene._FloorAttachment.WorldPosition
                local offset=root.Position-floor
                if transformed and not session.formOffset then session.formOffset=offset end
                local origin=transformed and floor+Vector3.yAxis*72+(offset-(session.formOffset or offset))or root.Position+Vector3.yAxis*2
                local goal=framing.solveInspectionCF(workspace.CurrentCamera,{CameraController=cls.Camera.CameraController,
                    ComputeScreenOffsetSize=cls.Camera.GetViewportOffsetFn(),ViewportOffset=cls.Camera.GetViewportOffset(),
                    Size=transformed and Vector3.new(460,280,100)or Vector3.new(16,14,4),Origin=origin,Zoom=cls.Camera.GetZoom()})
                session.cameraFrame=(session.cameraFrame or goal):Lerp(goal,1-math.exp(-dt*8))
                cls.Camera.SetCFrame(session.cameraFrame)
            end)
            session.controls=Frostbound.controls(session.client,session.metadata,nil,function()
                return owns(session)and session.ready and player.Character==session.character
            end)
            session.gui=Instance.new("ScreenGui");session.gui.Name="BloxCatalogFrostboundPreview"
            session.gui:SetAttribute("Simulation",true);session.gui:SetAttribute("ItemId",1771)
            session.gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets;session.gui.ResetOnSpawn=false
            local order=85;for _,gui in ipairs(playerGui:GetChildren())do if gui:IsA("ScreenGui")then order=math.max(order,gui.DisplayOrder)end end
            session.gui.DisplayOrder=order+1;session.gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;session.gui.Parent=playerGui
            session.root=require(storage.Packages.ReactRoblox).createRoot(session.gui)
            render(session)
            actions:BindActionAtPriority(action,function(_,state,io)
                if not owns(session)then return Enum.ContextActionResult.Pass end
                local key=io.UserInputType==Enum.UserInputType.MouseButton1 and "M1"or io.KeyCode.Name
                if not keys[key]then return Enum.ContextActionResult.Pass end
                if state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then
                    session.controls:up(key);return Enum.ContextActionResult.Sink
                end
                if input:GetFocusedTextBox()then return Enum.ContextActionResult.Pass end
                if key=="M1"then
                    local point=input:GetMouseLocation()
                    for _,gui in ipairs(playerGui:GetGuiObjectsAtPosition(point.X,point.Y))do
                        if gui:IsA("GuiButton")or gui:IsA("TextBox")then return Enum.ContextActionResult.Pass end
                    end
                end
                if state==Enum.UserInputState.Begin then session.controls:down(key,pointer())end
                return Enum.ContextActionResult.Sink
            end,false,10002,Enum.UserInputType.MouseButton1,Enum.KeyCode.Z,Enum.KeyCode.X,Enum.KeyCode.C,Enum.KeyCode.V,Enum.KeyCode.F)
            table.insert(session.connections,player.CharacterRemoving:Connect(function()self:close()end))
            table.insert(session.connections,input.WindowFocusReleased:Connect(function()
                local held={};for key in pairs(session.controls.held)do table.insert(held,key)end
                for _,key in ipairs(held)do session.controls:up(key)end
            end))
            local elapsed,rendered=0,false
            table.insert(session.connections,game:GetService("RunService").Heartbeat:Connect(function(dt)
                if not owns(session)then self:close();return end
                if os.clock()-session.started>30 and not session.ready then self:close();report("Frostbound preview could not finish loading. Reopen Preview.");return end
                elapsed+=dt;if elapsed<.1 then return end;elapsed=0
                if next(session.controls.held)then session.client.SendPos(pointer())end
                if session.ready and not rendered then
                    rendered=true
                    local rig=cls.Rig.TryGetRig()
                    local tool=require(storage.Modules.Rig.TestRigUtil).tryFindMovesetTool(player)
                    if rig and tool then
                        session.rig=rig
                        session.readMeter=require(storage.Controllers.ToolSkills.Meters).create({Tool=tool,Character=rig,ReadFlame=function()end})
                    end
                    render(session);session.gui:SetAttribute("Ready",true)
                end
            end))
            if onModeChanged then onModeChanged(true)end
            report("Frostbound Preview · M1 / Z X C V F · Back to exit")
        end,debug.traceback)
        if not ok then
            self:close()
            if not session.class and not controller.TryGetCurrentClass()then pcall(controller.Destroy)end
            return false,tostring(why)
        end
        return true
    end
    function self:destroy()self:close();self.destroyed=true end
    return self
end
return Frostbound
