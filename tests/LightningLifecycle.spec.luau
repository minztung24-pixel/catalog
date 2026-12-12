-- Inject the real Lightning module. All rigs, tools, tracks and FX below are local fixtures.
return function(Lightning)
    local character=Instance.new("Model");character.Name="LightningLifecycleSource"
    local sourceRoot=Instance.new("Part",character);sourceRoot.Name="HumanoidRootPart"
    sourceRoot.Anchored=false;sourceRoot.CFrame=CFrame.new(10,5,20)
    local humanoid=Instance.new("Humanoid",character);Instance.new("Animator",humanoid)
    character.Parent=workspace.CurrentCamera
    local player={Character=character,GetMouse=function()return {Hit=CFrame.new(10,5,-60)}end}
    local source=character
    local actor=Lightning.new(player,function()return source end)
    local driver=actor.driver
    local tool=Instance.new("Tool",character);tool.RequiresHandle=false
    local render=Instance.new("Model");render:SetAttribute("BloxCatalogOwned",true)
    local root=Instance.new("Part",render);root.Name="HumanoidRootPart";root.Anchored=true
    render.Parent=workspace.CurrentCamera
    actor.tool=tool;actor.metadata={Cooldown={TAP=.1,Z=0,X=8,C=12,V=28.5,F=0}}
    actor.render=render;actor.renderRoot=root;actor.renderSource=source
    driver.owner=Instance.new("Folder",workspace.CurrentCamera)
    local owner=driver.owner;driver.mouse=Instance.new("Vector3Value",owner)
    local queue,delays,tracks,errors,calls={},{},{},{},{}
    local function ready()
        driver.proxy=driver.proxy or Instance.new("Folder",render)
        driver.motion={sync=function()end,close=function()end}
        actor.busyUntil=0;table.clear(actor.cooldowns)
    end
    function actor:visual()return render,root end
    function actor:aimAt(goal)self.aimYaw=CFrame.Angles(0,1,0);self.aimGoal=goal;return goal end
    function actor:workVisual(callback)table.insert(queue,callback)end
    function actor:deferVisual(_,callback)table.insert(delays,callback)end
    function actor:playVisual(_,looped)
        local track={Looped=looped==true,IsPlaying=true,Stop=function(self)self.IsPlaying=false end}
        self.activeTrack=track;table.insert(tracks,track);return track
    end
    function actor:chargeVisual(key,held,delay,release)
        self.charge={key=key,release=release}
        self.cooldowns[key]=math.huge;self.busyUntil=math.huge;self.activeUntil=math.huge
    end
    local function flush()
        local count=0
        while #queue>0 do
            count+=1;assert(count<30,"Worker loop")
            local ok,why=pcall(table.remove(queue,1));if not ok then table.insert(errors,tostring(why))end
        end
    end
    local function idle()
        assert(not driver.skill and not actor.charge and actor.busyUntil~=math.huge)
        assert(not actor.aimYaw and not actor.aimGoal and not actor.activeTrack,"Aim and skill pose must release")
        for _,track in ipairs(tracks)do assert(not track.IsPlaying,"No looping skill animation may survive")end
        assert(root.Anchored,"Only the visual root stays anchored for frame placement")
        assert(not sourceRoot.Anchored and sourceRoot.CFrame==CFrame.new(10,5,20),"FX must never mutate the source")
    end
    local ok,why=xpcall(function()
        for _,name in ipairs({"Passive","M1","ZHeld","Z","X","C","V","F"})do
            driver.effects[name]=function(payload)
                assert(payload.Root==root and payload.Character==render and payload.Root~=sourceRoot)
                calls[name]=(calls[name]or 0)+1
                if name=="C"or name=="F"then root.Anchored=false end -- Native FX writes to its supplied root.
            end
        end
        actor.aimYaw=CFrame.Angles(0,1,0);actor.aimGoal=Vector3.one
        local frame=driver:frame(actor,CFrame.new(1000,1000,1000))
        assert(frame==sourceRoot.CFrame and not actor.aimYaw,"Idle must follow physics, not stale frame/aim")
        sourceRoot.CFrame=CFrame.new(30,9,40)*CFrame.Angles(0,.7,0)
        assert(driver:frame(actor,frame)==sourceRoot.CFrame,"Walking, jumping and turning must advance the preview")
        sourceRoot.CFrame=CFrame.new(10,5,20)
        for _,purple in ipairs({false,true})do
            driver.purple=purple
            for _,key in ipairs({"M1","Z","X","C","V","F"})do
                ready();assert(actor:cast(key,false));flush()
                assert(actor.charge and driver.skill,"Charge must have an owner and bounded deadline")
                local hold=driver.skill.hold
                assert(actor:releaseCharge(key));flush()
                assert(not hold.Value)
                for _,track in ipairs(tracks)do
                    assert(not track.Looped or not track.IsPlaying,"Release must stop M1/C/F hold loops")
                end
                local resource=next(driver.skill.resources)
                driver.skill.deadline=0;driver:frame(actor,CFrame.identity);idle()
                if resource then assert(resource.Parent,"Completed FX must retain their own timed resources")end
            end
        end
        assert(#errors==0,table.concat(errors,"\n"))
        for _,name in ipairs({"M1","ZHeld","Z","X","C","V","F"})do
            assert((calls[name]or 0)>=2,"Both default and Purple must dispatch "..name)
        end

        ready();assert(actor:cast("F",true));flush()
        local expiredHold=driver.skill.hold
        driver.skill.deadline=0;driver:frame(actor,CFrame.identity);idle()
        assert(not expiredHold.Parent and actor.cooldowns.F~=math.huge,"Watchdog must release an interrupted hold")

        -- A queued cast or late release cannot resurrect a cancelled skill or clobber a newer one.
        ready();assert(actor:cast("C",true));driver:stop(actor);flush();idle()
        ready();assert(actor:cast("F",true));flush()
        local release=actor.charge.release;local hold=driver.skill.hold
        driver:stop(actor);assert(not hold.Parent);idle()
        ready();assert(actor:cast("Z",false));flush()
        local replacement=driver.skill;release();assert(driver.skill==replacement)
        driver.skill.deadline=0;driver:frame(actor,CFrame.identity);idle()

        -- An FX failure after root mutation must also release the charge lock and animation.
        driver.effects.C=function()root.Anchored=false;error("fixture FX failure")end
        ready();assert(actor:cast("C",true));flush();idle()
        assert(#errors==1 and errors[1]:find("fixture FX failure",1,true))
        table.clear(errors)
        driver.effects.F=function(payload)
            if payload.Stage==2 then root.Anchored=false;error("fixture release failure")end
        end
        ready();assert(actor:cast("F",false));flush();assert(actor:releaseCharge("F"));flush();idle()
        assert(#errors==1 and errors[1]:find("fixture release failure",1,true))
        table.clear(errors)

        -- Defense against accidentally supplying either the character or a shared applied avatar.
        source=render;ready();assert(actor:cast("Z",false));flush()
        assert(#errors==1 and errors[1]:find("isolated preview rig",1,true))
        source=character;driver:finish(actor);idle()
        actor:detach();assert(not driver.owner and not driver.skill and not driver.proxy)
        driver:update(actor);assert(not driver.proxy,"Unequipped preview must not restart passive FX")
    end,debug.traceback)
    actor:close();render:Destroy();owner:Destroy();character:Destroy()
    assert(ok,why)
    return "Lightning/Purple movement, release, timeout, cancellation, FX error and source isolation assertions passed"
end
