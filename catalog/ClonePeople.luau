-- Companion rows live in the game's existing list; no Player instances are created.
local People={}
local tag="BloxCatalogPeopleEntry"
function People.makeStar(parent)
    -- Five-point outline and three trailing streaks match the requested shooting-star badge.
    local icon=Instance.new("Frame");icon.Name="Star";icon.BackgroundTransparency=1
    icon.Size=UDim2.fromOffset(20,20);icon:SetAttribute("Shape","ShootingStar");icon.Parent=parent
    local function line(name,a,b)
        local delta=b-a;local node=Instance.new("Frame");node.Name=name;node.BorderSizePixel=0
        node.BackgroundColor3=Color3.new(1,1,1);node.AnchorPoint=Vector2.new(.5,.5)
        node.Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2)
        node.Size=UDim2.fromOffset(delta.Magnitude,1.6);node.Rotation=math.deg(math.atan2(delta.Y,delta.X))
        node.Parent=icon;Instance.new("UICorner",node).CornerRadius=UDim.new(0,1)
    end
    local points={}
    for i=0,9 do
        local angle=-math.pi/2+i*math.pi/5;local radius=i%2==0 and 6.7 or 3.1
        points[i+1]=Vector2.new(13.2+math.cos(angle)*radius,7+math.sin(angle)*radius)
    end
    for i=1,10 do line("StarEdge"..i,points[i],points[i%10+1])end
    line("Streak1",Vector2.new(.5,17),Vector2.new(7,9))
    line("Streak2",Vector2.new(4,19),Vector2.new(10,12))
    line("Streak3",Vector2.new(1,11),Vector2.new(5.5,6))
    return icon
end
function People.styleRow(row,offset)
    local sample
    for _,node in ipairs(offset:GetDescendants())do
        if node.Name:match("^PlayerEntry_")and node:IsA("GuiObject")then sample=node;break end
    end
    row.BackgroundTransparency=sample and sample.BackgroundTransparency or 1
    if sample then row.BackgroundColor3=sample.BackgroundColor3 end
    local padding=34
    if sample then
        for _,node in ipairs(sample:GetDescendants())do
            if node:IsA("TextLabel")and(node.Name=="PlayerName"or node.Name=="PlayerStatDisplay")then
                local label=row[node.Name]
                label.FontFace=node.FontFace;label.TextSize=node.TextSize;label.TextColor3=node.TextColor3
                label.TextXAlignment=node.TextXAlignment;label.TextYAlignment=node.TextYAlignment
                if node.Name=="PlayerName"then
                    local measured=node.AbsolutePosition.X-sample.AbsolutePosition.X
                    if measured>=24 and measured<=60 then padding=measured end
                end
            end
        end
    end
    row.PlayerName.Position=UDim2.fromOffset(padding,0)
    row.PlayerName.Size=UDim2.new(1,-padding-68,1,0)
    row.Star.Position=UDim2.new(0,padding-27,.5,-10)
end
function People.short(value)
    local n=tonumber(value)or 0
    local unit,divisor="",1
    if math.abs(n)>=1000000000 then unit="B";divisor=1000000000
    elseif math.abs(n)>=1000000 then unit="M";divisor=1000000
    elseif math.abs(n)>=1000 then unit="K";divisor=1000 end
    local number=string.format(divisor==1 and "%.0f"or "%.1f",n/divisor):gsub("%.0$","")
    return number..unit
end
function People.new(gui,targets)
    local self={rows={},writes={},closed=false}
    local collection=game:GetService("CollectionService")
    targets=targets or function()return collection:GetTagged(tag)end
    local function write(node,key,value)
        local props=self.writes[node];if not props then props={};self.writes[node]=props end
        local previous=props[key]
        if not previous or node[key]~=previous.last then previous={original=node[key]};props[key]=previous end
        node[key]=value;previous.last=value
    end
    local function restore()
        for node,props in pairs(self.writes)do
            if node.Parent then for key,entry in pairs(props)do if node[key]==entry.last then node[key]=entry.original end end end
        end
        table.clear(self.writes)
    end
    local function text(parent,name,value,x,width)
        local label=Instance.new("TextLabel");label.Name=name;label.BackgroundTransparency=1;label.Text=value
        label.Font=Enum.Font.BuilderSansMedium;label.TextSize=15;label.TextColor3=Color3.new(1,1,1)
        label.TextXAlignment=Enum.TextXAlignment.Left;label.TextTruncate=Enum.TextTruncate.AtEnd
        label.Position=UDim2.new(0,x,0,0);label.Size=UDim2.new(1,width,1,0);label.Parent=parent;return label
    end
    function self:step()
        if self.closed then return end
        local screen=gui:FindFirstChild("PlayerList")
        local offset=screen and screen:FindFirstChild("OffsetUndoFrame",true)
        local valid={};local totals={};local count=0
        if offset then
            for _,model in ipairs(targets())do
                if model:IsDescendantOf(workspace)and model:GetAttribute("PeopleVisible")~=false then
                    local team=model:GetAttribute("Team")or "Pirates"
                    local group=offset:FindFirstChild("TeamList_"..team)
                    if group then
                        valid[model]=true;count+=1
                        local row=self.rows[model]
                        if not row or row.Parent~=group then
                            if row then row:Destroy()end
                            row=Instance.new("Frame");row.Name="BloxCatalogCloneRow";row:SetAttribute("BloxCatalogOwned",true)
                            row.BorderSizePixel=0;row.BackgroundTransparency=1
                            row.Size=UDim2.new(1,0,0,40);row.LayoutOrder=100+count
                            text(row,"PlayerName","",30,-98)
                            local stat=text(row,"PlayerStatDisplay","",0,0);stat.Position=UDim2.new(1,-64,0,0);stat.Size=UDim2.fromOffset(64,40)
                            People.makeStar(row)
                            row.Parent=group;self.rows[model]=row
                        end
                        local star=model:GetAttribute("PeopleStar")==true
                        row.Star.Visible=star
                        People.styleRow(row,offset)
                        row.PlayerName.Text=model:GetAttribute("PeopleName")or model:GetAttribute("DisplayName")or model.Name
                        local honor=model:GetAttribute("BountyHonor")or 0
                        row.PlayerStatDisplay.Text=People.short(honor)
                        totals[team]=(totals[team]or 0)+honor
                    end
                end
            end
        end
        for model,row in pairs(self.rows)do if not valid[model]then row:Destroy();self.rows[model]=nil end end
        if not offset or count==0 then
            restore()
            if offset then for _,node in ipairs(offset:GetDescendants())do
                if node.Name=="TeamEntry"and node:GetAttribute("BloxCatalogOwned")then node:Destroy()end
            end end
            return
        end
        for team,amount in pairs(totals)do
            local group=offset:FindFirstChild("TeamList_"..team)
            local entry=group and group:FindFirstChild("TeamEntry")
            if not entry and group then
                entry=Instance.new("Frame");entry.Name="TeamEntry";entry:SetAttribute("BloxCatalogOwned",true)
                entry.BackgroundColor3=Color3.fromRGB(92,94,101);entry.BackgroundTransparency=.2
                entry.Size=UDim2.new(1,0,0,24);entry.LayoutOrder=-1
                text(entry,"TeamName",team,10,-80)
                local stat=text(entry,"PlayerStatDisplay","",0,0);stat.Position=UDim2.new(1,-64,0,0);stat.Size=UDim2.new(0,64,1,0)
                entry.Parent=group
            end
            local stat=entry and entry:FindFirstChild("PlayerStatDisplay",true)
            if stat then
                local real=0
                for _,player in ipairs(game.Players:GetPlayers())do
                    if player.Team and player.Team.Name==team then
                        local folder=player:FindFirstChild("leaderstats");local value=folder and folder:FindFirstChild("Bounty/Honor")
                        if value then real+=value.Value end
                    end
                end
                write(stat,"Text",People.short(real+amount))
            end
        end
        -- Auto-size on the native team frames drives their true combined height.
        local scroll=offset.Parent
        if scroll and scroll:IsA("ScrollingFrame")then
            local height=math.max(88,offset.AbsoluteSize.Y)
            write(scroll,"CanvasSize",UDim2.fromOffset(0,height))
            write(scroll,"Size",UDim2.new(1,-4,0,math.min(height,320)))
            local body=scroll.Parent and scroll.Parent.Parent
            if body and body.Name=="Body"then write(body,"Size",UDim2.new(1,0,0,math.min(height,320)))end
        end
        -- Restore an emptied team's total, keeping current totals owned until the next tick.
        for node,props in pairs(self.writes)do
            if node:IsA("TextLabel")then
                local group=node:FindFirstAncestorWhichIsA("Frame")
                while group and not group.Name:match("^TeamList_")do group=group.Parent end
                if group and not totals[group.Name:sub(10)]then
                    local entry=props.Text;if entry and node.Text==entry.last then node.Text=entry.original end
                    self.writes[node]=nil
                end
            end
        end
        for _,group in ipairs(offset:GetChildren())do
            if group.Name:match("^TeamList_")and not totals[group.Name:sub(10)]then
                local entry=group:FindFirstChild("TeamEntry");if entry and entry:GetAttribute("BloxCatalogOwned")then entry:Destroy()end
            end
        end
    end
    function self:close()
        self.closed=true;if self.connection then self.connection:Disconnect()end
        for _,row in pairs(self.rows)do row:Destroy()end;table.clear(self.rows);restore()
        local screen=gui:FindFirstChild("PlayerList")
        if screen then for _,node in ipairs(screen:GetDescendants())do if node.Name=="TeamEntry"and node:GetAttribute("BloxCatalogOwned")then node:Destroy()end end end
    end
    local elapsed=0
    self.connection=game:GetService("RunService").Heartbeat:Connect(function(dt)
        elapsed+=dt;if elapsed>=.25 then elapsed=0;self:step()end
    end)
    return self
end
return People
