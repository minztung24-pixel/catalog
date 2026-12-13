return function(Sword)
    local wrist=Instance.new("Part");local gripAttachment=Instance.new("Attachment",wrist);gripAttachment.Name="RightGripAttachment"
    gripAttachment.CFrame=CFrame.new(0,-.2,0)*CFrame.Angles(-math.pi/2,0,0)
    local second,third=Sword.grip(wrist,nil,2),Sword.grip(wrist,nil,3)
    local observed=CFrame.new(-.16157394647598267,-1.5728815793991089,.3090048134326935,0,1,0,1,0,0,0,0,-1)
    local normalized=observed.Rotation+observed.Position/7.021823207354828
    assert(second==third and (second.Position-normalized.Position).Magnitude<.000001 and second.Rotation==normalized.Rotation,"V2/V3 use the captured native joint after removing the observed HRP scale")
    assert(Sword.grip(wrist,nil,1)==gripAttachment.CFrame,"V1 retains its existing grip attachment")
    local capturedWrist=CFrame.new(0,0,0,-.299684,.878517,-.372013,.851299,.422269,.311414,.430671,-.223368,-.874428)
    local bladeDirection=(capturedWrist*second).ZVector
    assert(bladeDirection.Y<0 and bladeDirection.Z>.8,"The captured joint sends the retained blade's +Z axis down and behind the sampled native wrist")
    local native=CFrame.new(1,2,3);assert(Sword.grip(wrist,native,3)==native,"A streamed native joint takes precedence over the retained capture")
    wrist:Destroy()
    assert(Sword.keys.M1 and Sword.keys.Z and Sword.keys.X and not Sword.keys.V,"Only Dark Blade inputs are captured")
    assert(Sword.combo(4,.3)==1 and Sword.combo(2,.8)==1 and Sword.combo(1,.3)==2)
    assert(Sword.auraColor(3,Color3.new(1,0,0))==Color3.new(1,0,0)and Sword.auraColor(1,Color3.new(1,0,0))==Color3.new(1,0,0),"Every preview stage follows the selected native aura color")
    local auraBody=Instance.new("Model")
    local humanoid=Instance.new("Humanoid",auraBody)
    local inner=Instance.new("Part",humanoid);inner.Name="LeftHand_BusoLayer1";inner.Color=Color3.fromRGB(5,5,5)
    local layer=Instance.new("Part",humanoid);layer.Name="RightHand_BusoLayer1"
    layer:SetAttribute("Rainbow",true);layer.Color=Color3.fromRGB(30,80,240)
    local sentinel=Color3.fromRGB(1,1,1)
    assert(Sword.auraColor(1,sentinel,auraBody)==layer.Color,"Rainbow sword samples the actual body phase instead of a separate clock")
    layer.Name="RightHand_BusoLayer2"
    assert(Sword.auraColor(1,sentinel,auraBody)==layer.Color,"The inner black shell cannot override the outer hand aura when the selected color is the rainbow sentinel")
    layer:SetAttribute("Rainbow",nil);layer:SetAttribute("Colored",Color3.fromRGB(200,40,90));layer.Color=Color3.fromRGB(200,40,90)
    assert(Sword.auraColor(1,Color3.new(),auraBody)==layer.Color,"Static native hand colors are authoritative even before a player color value has replicated")
    layer:SetAttribute("Colored",nil);layer:SetAttribute("Rainbow",true);layer.Name="RightHand_BusoLayer1"
    inner:Destroy()
    assert(Sword.auraColor(1,Color3.new(),auraBody)==layer.Color,"A native Rainbow layer supplies its phase even without Player.BusoColor or a selected sentinel")
    layer.Color=Color3.fromRGB(180,30,90)
    assert(Sword.auraColor(3,sentinel,auraBody)==layer.Color,"Dynamic native color changes reach V3 too")
    layer:SetAttribute("Rainbow",nil);layer:SetAttribute("FadeTo",Color3.new(1,0,0))
    assert(Sword.auraColor(1,Color3.new(0,1,0),auraBody)==layer.Color,"Fade aura uses the body's currently rendered blend")
    assert(Sword.auraColor(1,Color3.new(),auraBody)==layer.Color,"A native FadeTo layer does not depend on Player.BusoColor being present")
    layer:SetAttribute("FadeTo",nil)
    assert(Sword.auraColor(1,Color3.new(0,1,0),auraBody)==Color3.new(0,1,0),"An old static layer cannot override a new selected color")
    layer.Name="RightHand_BusoLayer2"
    local colorSource=Instance.new("Part");colorSource:SetAttribute("Rainbow",true);colorSource.Color=Color3.fromRGB(20,240,60)
    local inverted=Instance.new("Weld",layer);inverted.Name="InvertedWeld";inverted.Part0=colorSource
    assert(Sword.auraColor(1,sentinel,auraBody)==colorSource.Color,"Layer2 follows the native InvertedWeld Part0 color source")
    colorSource:Destroy();inverted:Destroy()
    layer:Destroy()
    local shadow=Instance.new("Model");local worn=Instance.new("Folder",shadow);worn.Name="WornItems"
    local copiedLayer=Instance.new("Part",worn);copiedLayer.Name="RightHand_BusoLayer1"
    copiedLayer:SetAttribute("Rainbow",true);copiedLayer.Color=Color3.fromRGB(240,120,10)
    assert(Sword.auraColor(1,sentinel,auraBody,shadow)==copiedLayer.Color,"Applied shadow descendants supply the displayed phase when native layers are not available")
    local nativeLayer=Instance.new("Part",humanoid);nativeLayer.Name="RightHand_BusoLayer1"
    nativeLayer:SetAttribute("Rainbow",true);nativeLayer.Color=Color3.fromRGB(90,10,240)
    assert(Sword.auraColor(1,sentinel,auraBody,shadow)==nativeLayer.Color,"Native Humanoid phase takes precedence over a shadow's stale copied phase")
    nativeLayer:Destroy();shadow:Destroy()
    local world=Instance.new("Folder")
    local body=Instance.new("Part",auraBody);body.Name="RightHand"
    local other=Instance.new("Model");local otherBody=Instance.new("Part",other);otherBody.Name="RightHand"
    local function proxy(target,tint)
        local part=Instance.new("Part",world);part.Name="RightHand_BusoLayer2"
        local source=Instance.new("Part",world);source:SetAttribute("Rainbow",true);source.Color=tint
        local joint=Instance.new("Weld",part);joint.Name="InvertedWeld";joint.Part0=source;joint.Part1=target
        return source
    end
    proxy(otherBody,Color3.new(1,0,0))
    local ownedColor=proxy(body,Color3.new(0,0,1))
    assert(Sword.auraColor(1,sentinel,auraBody,nil,world)==ownedColor.Color,"A WorldOrigin proxy is accepted only when its weld connects to this character")
    ownedColor.Color=Color3.fromRGB(120,240,10)
    assert(Sword.auraColor(3,sentinel,auraBody,nil,world)==ownedColor.Color,"An external native color source advances the blade phase without rebuilding or a separate clock")
    body:Destroy()
    assert(Sword.auraColor(1,sentinel,auraBody,nil,world)==sentinel,"Another player's identically named proxy must never supply our phase")
    world:Destroy();other:Destroy()
    assert(Sword.auraColor(1,sentinel,auraBody)==sentinel,"Missing native state never invents a rainbow phase")
    auraBody:Destroy()
    local rig=Instance.new("Model")
    for _,name in ipairs({"UpperTorso","LowerTorso","RightHand","LeftHand"})do Instance.new("Part",rig).Name=name end
    assert(Sword.attachmentBody(rig,1239,false,"Left")==rig.LowerTorso and Sword.attachmentBody(rig,1239,false,"Right")==rig.LowerTorso,"Both stowed CDK grips use the native hip anchor, not the armpit")
    assert(Sword.attachmentBody(rig,1239,true,"Left")==rig.LeftHand and Sword.attachmentBody(rig,1239,true,"Right")==rig.RightHand)
    assert(Sword.attachmentBody(rig,1190,false,"Right")==rig.UpperTorso,"Keep the unrelated sword attachment unchanged")
    rig:Destroy()
    local owner=Instance.new("Folder")
    for _,key in ipairs({"Z","X"})do
        local deferred={};local actor={deferVisual=function(_,delay,callback)table.insert(deferred,{delay,callback})end}
        local track={TimePosition=0,AdjustSpeed=function(self,speed)self.speed=speed end};actor.activeTrack=track
        local holding=Instance.new("BoolValue",owner);holding.Value=true
        local timing=Sword.dualSkills[key];local release=Sword.dualHold(actor,track,holding,timing)
        assert(deferred[1][1]==timing.holdDelay);deferred[1][2]()
        assert(track.TimePosition==timing.holdPosition and track.speed==0 and track.Priority==Enum.AnimationPriority.Action,"CDK holds the native skill pose while the key is held")
        holding.Value=false;release();if key=="X"then assert(deferred[2][1]==.1);deferred[2][2]()end
        assert(track.speed==timing.releaseSpeed and (key~="X"or track.TimePosition==.4),"Release resumes the native skill segment rather than retaining a charge pose")
        holding:Destroy()
    end
    owner:Destroy()
    local function requestActor()
        local actor={now=0,scheduled={},releases=0,fx={}}
        function actor:deferVisual(delay,callback)table.insert(self.scheduled,{at=self.now+delay,callback=callback})end
        function actor:advance(delay)
            self.now+=delay
            local pending=self.scheduled;self.scheduled={}
            for _,job in ipairs(pending)do if job.at<=self.now then job.callback()else table.insert(self.scheduled,job)end end
        end
        local function release(self,key)
            if not self.charge or self.charge.key~=key then return false end
            self.charge=nil;self.releases+=1;table.insert(self.fx,"release:"..key);return true
        end
        function actor:releaseCharge(key)return Sword.releaseRequested(self,key,release)end
        function actor:begin(key)return Sword.beginRequest(self,key,function()return self.now end)end
        function actor:ready(request,minHold)
            self.charge={key=request.key};table.insert(self.fx,"charge:"..request.key)
            return Sword.readyRequest(self,request,minHold)
        end
        return actor
    end
    for _,key in ipairs({"Z","X"})do
        local actor=requestActor();local request=actor:begin(key)
        assert(actor:releaseCharge(key)and request.ended and not request.ready and actor.releases==0,"InputEnd before async charge setup must be retained")
        actor:ready(request,key=="Z"and .15 or 0)
        assert(actor.releases==0 and actor.fx[1]=="charge:"..key,"Queued InputEnd cannot overtake charge FX startup")
        actor:advance(0)
        if key=="Z"then
            assert(actor.releases==0)
            actor:advance(.149);assert(actor.releases==0,"A fast CDK Z tap still respects native MinHoldTime .15")
            actor:advance(.002)
        end
        assert(actor.releases==1 and actor.fx[2]=="release:"..key and not actor.charge)
        assert(not actor:releaseCharge(key)and actor.releases==1,"Fallback timers or duplicate End must not release a tap twice")
    end
    local heldActor=requestActor();local heldRequest=heldActor:begin("Z")
    heldActor:ready(heldRequest,.15);heldActor:advance(.2)
    assert(heldActor.releases==0 and heldActor.charge,"A held skill stays charged until its End event")
    assert(not heldActor:releaseCharge("X")and heldActor.charge)
    assert(heldActor:releaseCharge("Z")and heldActor.releases==1)
    local replaced=requestActor();local old=replaced:begin("Z")
    replaced:releaseCharge("Z");replaced:ready(old,.15);replaced:advance(0)
    local current=replaced:begin("X");replaced:ready(current,0);replaced:advance(.2)
    assert(replaced.releases==0 and replaced.charge.key=="X","An old minimum-hold timer cannot release a newer skill")
    replaced:releaseCharge("X");assert(replaced.releases==1)
    local cancelled=requestActor();local cancelledRequest=cancelled:begin("Z")
    cancelled:releaseCharge("Z");cancelled:ready(cancelledRequest,.15);cancelled:advance(0)
    Sword.cancelRequest(cancelled);cancelled:advance(.2)
    assert(cancelled.releases==0 and not cancelled.charge,"Detach/stop invalidation also clears the base charge and makes fallback timers inert")
    assert(not Sword.readyRequest(cancelled,cancelledRequest,.15),"Cancelled setup cannot become ready again")
    local interrupted=requestActor();local interruptedRequest=interrupted:begin("X")
    interrupted:releaseCharge("X");interrupted:begin("M1")
    assert(not interrupted.swordRequest and not Sword.readyRequest(interrupted,interruptedRequest,0),"A new M1 invalidates an unstarted sword skill")
    local cold=requestActor();local coldRequest=cold:begin("X")
    cold:advance(.02);cold:releaseCharge("X");cold:advance(1)
    cold:ready(coldRequest,0);cold:advance(0)
    assert(cold.releases==1 and coldRequest.endedAt==.02,"Async startup latency must not turn an already-ended fast tap into a charged Dark Blade cast")
    local holdOwner=Instance.new("Folder")
    local cancelledHold=Instance.new("BoolValue",holdOwner);cancelledHold.Value=true
    local resourceActor=requestActor();resourceActor.holds={cancelledHold}
    local resourceRequest=resourceActor:begin("Z");resourceRequest.hold=cancelledHold
    resourceActor:ready(resourceRequest,.15);resourceActor:begin("M1")
    assert(not cancelledHold.Parent and #resourceActor.holds==0 and not resourceActor.charge,"A replacement cast releases the old native FX hold as well as its pending request")
    holdOwner:Destroy()
    local active,created={},{}
    local function clip(id,priority,looped,weight)
        local animation=Instance.new("Animation");animation.AnimationId="rbxassetid://"..id
        return {Animation=animation,Priority=priority,Looped=looped,WeightCurrent=weight,Speed=1,TimePosition=.4}
    end
    local run=clip(10,Enum.AnimationPriority.Core,true,1)
    local jump=clip(11,Enum.AnimationPriority.Action,false,.8)
    local hold=clip(10432912847,Enum.AnimationPriority.Idle,true,.25)
    local swing=clip(10432908275,Enum.AnimationPriority.Action,false,1)
    local sourceAnimator={GetPlayingAnimationTracks=function()return active end}
    local targetAnimator={LoadAnimation=function(_,animation)
        local track={Animation=animation,IsPlaying=false,TimePosition=0}
        function track:Play(_,weight,speed)self.IsPlaying=true;self.weight=weight;self.speed=speed end
        function track:AdjustWeight(weight)self.weight=weight end
        function track:AdjustSpeed(speed)self.speed=speed end
        function track:Stop()self.IsPlaying=false end
        function track:Destroy()self.destroyed=true end
        table.insert(created,track);return track
    end}
    local motion=Sword.motion(sourceAnimator,targetAnimator,{Moveset={Basic={{AnimationId=swing.Animation.AnimationId}},Actions={Idle={AnimationId=hold.Animation.AnimationId}}}})
    active={run};assert(motion:sync()==1 and #created==1 and created[1].TimePosition==.4)
    active={run,jump,swing};assert(math.abs(motion:sync()-.2)<.0001 and #created==2,"Jump overrides the hold without duplicating native CDK M1")
    run.TimePosition=.9;run.Speed=1.7;active={run,hold}
    assert(motion:sync()==.25 and motion.hold==hold and created[2].destroyed,"Landing removes the stale jump and follows native hold weight")
    assert(created[1].TimePosition==.9 and created[1].speed==1.7,"Movement remains synchronized after equip")
    motion:close();assert(created[1].destroyed and not next(motion.tracks),"Replacing an applied rig cleans the old movement copies")
    for _,track in ipairs({run,jump,hold,swing})do track.Animation:Destroy()end
    -- Current player Animate + WeaponData: no Dark Blade Actions.Idle and no stage branch.
    local idleA=clip(507766388,Enum.AnimationPriority.Core,true,.4);idleA.Name="idle"
    idleA.Animation.AnimationId="http://www.roblox.com/asset/?id=507766388"
    local idleB=clip(507766666,Enum.AnimationPriority.Core,true,.6);idleB.Name="idle"
    local playerWalk=clip(9802959564,Enum.AnimationPriority.Core,true,1);playerWalk.Name="walk";playerWalk.Speed=1.6
    local playerRun=clip(9884584522,Enum.AnimationPriority.Core,true,1);playerRun.Name="run";playerRun.Speed=2.3
    local playerJump=clip(9884586404,Enum.AnimationPriority.Core,false,.8);playerJump.Name="jump"
    local playerFall=clip(9811521002,Enum.AnimationPriority.Core,true,1);playerFall.Name="fall"
    local toolHold=clip(507768375,Enum.AnimationPriority.Idle,true,1);toolHold.Name="toolnone"
    local playerDash=clip(17555632156,Enum.AnimationPriority.Action,false,1);playerDash.Name="FlashStepRegular"
    local nativeBladeIdle=clip(15012018860,Enum.AnimationPriority.Core,true,1);nativeBladeIdle.Name="idleDarkBlade";nativeBladeIdle.TimePosition=.7
    local bladeSwing=clip(10445052532,Enum.AnimationPriority.Action,false,1)
    local raceIdle=clip(18461641823,Enum.AnimationPriority.Core,true,1);raceIdle.Name="idleDraco"
    assert(Sword.playerDarkBladeAnimation(raceIdle)==nil and Sword.playerDarkBladeAnimation(toolHold)==nil,"Race idle and the conditional Tool Handle pose remain native player layers")
    local function liveCopy(id)
        local found,count=nil,0
        for _,copy in ipairs(created)do if not copy.destroyed and copy.Animation.AnimationId:match("%d+")==tostring(id)then found=copy;count+=1 end end
        return found,count
    end
    for stage=1,3 do
        active={idleA,idleB,toolHold}
        local definition={Stage=stage,Moveset={Basic={{AnimationId=bladeSwing.Animation.AnimationId}},Actions={}}}
        local playerMotion=Sword.motion(sourceAnimator,targetAnimator,definition,Sword.playerDarkBladeAnimation)
        playerMotion:sync()
        local standing,count=liveCopy(15012018860)
        assert(standing and count==1 and standing.Priority==Enum.AnimationPriority.Core and standing.weight==1,"Each preview stage follows the stage-independent player Dark Blade selector, including idle crossfades")
        assert(liveCopy(507768375),"Mirror a tool holding track when the native player actually supplies it")
        standing.TimePosition=.9;idleA.TimePosition=2.4;playerMotion:sync()
        assert(standing.TimePosition==.9,"Changing generic idle phases cannot rewind the differently sized Dark Blade cycle")
        active={playerWalk,toolHold,bladeSwing};playerMotion:sync()
        local walking=assert(liveCopy(15012020029))
        assert(standing.destroyed and walking.speed==1 and walking.Priority==Enum.AnimationPriority.Core,"Use the player walk state and native Dark Blade cycle speed, without a velocity threshold")
        assert(not liveCopy(10445052532),"Native M1 is not duplicated onto the independently played preview attack")
        playerRun.WeightCurrent=.2;active={playerRun,playerJump,toolHold};playerMotion:sync()
        local running=assert(liveCopy(15012021154));local jumping=assert(liveCopy(9884586404))
        assert(walking.destroyed and running.speed==1 and running.weight==.2 and not jumping.Looped and jumping.weight==.8,"A run/jump crossfade keeps native priorities, weights and non-looping motion")
        active={playerFall,playerDash};playerMotion:sync()
        assert(jumping.destroyed and liveCopy(9811521002)and liveCopy(17555632156)and not liveCopy(15012018860),"Fall/dash replaces ground stance; absent toolnone must not be fabricated")
        active={nativeBladeIdle};playerMotion:sync()
        local nativeIdle=assert(liveCopy(15012018860))
        assert(nativeIdle.TimePosition==.7,"An actual matching native Dark Blade track supplies its own phase")
        playerMotion:close()
        for _,copy in ipairs(created)do assert(copy.destroyed,"Replacing the applied Animator or unequipping releases every player motion copy")end
    end
    for _,track in ipairs({idleA,idleB,playerWalk,playerRun,playerJump,playerFall,toolHold,playerDash,nativeBladeIdle,bladeSwing,raceIdle})do track.Animation:Destroy()end
    local source=Instance.new("Model");local right=Instance.new("Folder",source);right.Name="Right"
    local handle=Instance.new("Part",right);handle.Name="Handle"
    local blade=Instance.new("Part",right);blade.Name="Blade"
    local joint=Instance.new("Motor6D",blade);joint.Part0=handle;joint.Part1=blade
    Instance.new("RemoteEvent",right)
    local trail=Instance.new("Trail",handle);trail.Enabled=false
    local auraTrail=Instance.new("Trail",blade);auraTrail.Enabled=false
    local hidden=Instance.new("Model",right);hidden.Name="Hidden"
    local wrap=Instance.new("MeshPart",hidden);wrap.Name="Wrap"
    local surface=Instance.new("SurfaceAppearance",wrap)
    local weapon=Sword.model(source)
    assert(#weapon.parts==3 and not weapon.model:FindFirstChildWhichIsA("RemoteEvent",true))
    Sword.setHeld(weapon,false)
    assert(weapon.model.Right.Hidden.Wrap.SurfaceAppearance.Color==surface.Color and surface.Color==Color3.new(1,1,1),"Stowing preserves native wrap colors without tinting the white bandages")
    assert(weapon.model.Right.Hidden.Wrap.Transparency==0,"Casted sword shows its native wrap model")
    Sword.setHeld(weapon,true)
    assert(weapon.model.Right.Hidden.Wrap.Transparency==1 and weapon.model.Right.Blade.Transparency==0,"Drawn sword hides only the wrap, preserving the working blade")
    assert(weapon.model.Right.Blade.Motor6D.Part0==weapon.model.Right.Handle,"Sword geometry must retain its animation joints")
    assert(Sword.trails(weapon.model,true)==1 and weapon.model.Right.Handle.Trail.Enabled,"Use the weapon's own M1 trail")
    assert(not weapon.model.Right.Blade.Trail.Enabled,"M1 must not enable unrelated aura trails")
    Sword.trails(weapon.model,false);assert(not weapon.model.Right.Handle.Trail.Enabled,"Unequip must stop M1 trails")
    weapon.model:Destroy();source:Destroy()
    local dualSource=Instance.new("Model")
    for _,side in ipairs({"Left","Right"})do
        local group=Instance.new("Folder",dualSource);group.Name=side
        Instance.new("Part",group).Name="Handle"
        local blade=Instance.new("Part",group);blade.Name=side=="Left"and "Blade"or "Blade.001"
        local first=Instance.new("Attachment",blade);first.Name="Attachment0"
        local last=Instance.new("Attachment",blade);last.Name="Attachment1"
        local top=Instance.new("Attachment",blade);top.Name="Attachment3"
        for index,name in ipairs({"Trail","TrailTop"})do
            local trail=Instance.new("Trail",blade);trail.Name=name;trail.Enabled=false;trail.Lifetime=.066
            trail.Color=ColorSequence.new(Color3.fromRGB(255,0,4))
            trail.Attachment0=index==1 and first or top;trail.Attachment1=last
        end
    end
    local dual=Sword.model(dualSource,1239)
    assert(#dual.m1Trails==4 and Sword.trails(dual.model,true)==0,"The captured CDK slashes are under both blades, never Handle")
    local addedAura=Instance.new("Trail",dual.model.Right.Handle);addedAura.Enabled=true
    local pending={};local swingActor={swingId=0,deferVisual=function(_,delay,callback)table.insert(pending,{delay=delay,callback=callback})end}
    local previousStop
    for combo=1,4 do
        pending={}
        local attack={Length=.8,Priority=Enum.AnimationPriority.Action4}
        Sword.swingFX(swingActor,dual,{}, {SpeedMult=2},combo,attack)
        assert(attack.Priority==Enum.AnimationPriority.Action,"All basic sword M1s, including CDK, use the captured Action priority")
        if previousStop then previousStop()end
        for _,trail in ipairs(dual.m1Trails)do
            assert(trail.Enabled and trail.Attachment0:IsDescendantOf(dual.model)and trail.Attachment1:IsDescendantOf(dual.model),"Each M1 enables both native CDK blade slash pairs with local attachment endpoints")
        end
        assert(addedAura.Enabled,"M1 must preserve aura effects added after the weapon capture")
        assert(math.abs(pending[1].delay-(combo==4 and .28 or .75))<.000001,"Use the native four-hit trail window and final clip timing")
        assert(pending[2].delay==.25,"Native HitEffect emission retains the default attack-start delay")
        pending[2].callback();previousStop=pending[1].callback
    end
    previousStop()
    for _,trail in ipairs(dual.m1Trails)do assert(not trail.Enabled,"The fourth M1 clears all four native slash trails")end
    pending={};Sword.swingFX(swingActor,dual,{VFXDelay=.13},{VFXDelay=.2},1,{Length=.8})
    assert(pending[2].delay==.13,"Weapon VFX timing takes precedence over move timing")
    Sword.setHeld(dual,false)
    for _,trail in ipairs(dual.m1Trails)do assert(not trail.Enabled,"Unequip stops CDK slashes without waiting for the scheduled callback")end
    assert(addedAura.Enabled and not dualSource.Left.Blade.Trail.Enabled,"Trail playback changes neither the source asset nor added aura effects")
    dual.model:Destroy();dualSource:Destroy()
    local hand=Instance.new("Part");local grip=Instance.new("Attachment",hand);grip.Name="RightGripAttachment";grip.CFrame=CFrame.new(0,-.3,0)*CFrame.Angles(.2,0,0)
    assert(Sword.grip(hand)==grip.CFrame,"A View-only preview uses the body's own grip, not a different sword's pose")
    local nativePose=CFrame.new(1,2,3);assert(Sword.grip(hand,nativePose)==nativePose,"Prefer the exact Dark Blade pose when it is loaded")
    local torso=Instance.new("Part");torso.Size=Vector3.new(2,2,1)
    local back=Instance.new("Attachment",torso);back.Name="BodyBackAttachment";back.Position=Vector3.new(0,0,.5)
    local pose=Sword.backPose(torso,CFrame.identity);local tip=pose*Vector3.new(0,4,0)
    assert(tip.X<pose.X and tip.Y<pose.Y,"Dark Blade points to the character's left hip, viewer's right, rather than mirroring the reference image")
    assert(pose.LookVector.Z>.99,"The wrapped blade faces the reference side instead of turning its curved edge upside down")
    assert(math.abs(pose.Z-.62)<.0001 and math.abs(pose.Y+.5)<.0001,"Preserve the previous back attachment placement")
    local equipped={Equipped={Right={1,2,3}}}
    assert(Sword.groupPose(equipped,true,"Right")==equipped.Equipped.Right)
    assert(Sword.groupPose(equipped,false,"Right")==nil,"A captured equipped-only Dark Blade pose cannot stop stowed updates")
    assert(Sword.groupPose(nil,false,"Right")==nil and Sword.groupPose(equipped,true,"Left")==nil)
    torso:Destroy()
    local frame=CFrame.new(0,3,0)
    assert(Sword.endpoint(frame,Vector3.new(0,3,-2),180,false)==Vector3.new(0,3,-180),"X travels along one full straight ray even when the cursor is close")
    assert(Sword.endpoint(frame,Vector3.new(100,50,0),28,true)==Vector3.new(28,3,0),"Z is thrown forward without following the ground cursor downwards")
    assert(Sword.endpoint(frame,frame.Position,180,false)==Vector3.new(0,3,-180),"A cursor on self cannot create a zero-length projectile")
    local goal=Vector3.new(0,3,-28)
    local first,last=Sword.slicePath(1,frame.Position,goal)
    assert(first==goal and last==goal+Vector3.new(0,0,-1),"V1 projects its stationary slice volume ahead")
    first,last=Sword.slicePath(3,frame.Position,goal)
    assert(first==frame.Position and last==goal,"V3's native slice volume travels the aimed path instead of spawning at the end and moving only one stud")
    hand:Destroy()
    local native={Lvl={Z=1,X=50},Cooldown={Z=8,X=function()return 12 end},Cost={},Cap=600}
    assert(Sword.combat(native)==native,"Prefer actual streamed legacy data")
    local tool=Instance.new("Tool");local character=Instance.new("Model")
    assert(Sword.attackSpeed({},character,1)==1)
    character:SetAttribute("AttackSpeedMultiplier",1.2)
    assert(math.abs(Sword.attackSpeed({SpeedMult=1.5},character,.9)-2)<.0001,"M1 playback and its input lock use the native animation, character and weapon speed factors")
    character:SetAttribute("BusoEnabled",true)
    assert(not Sword.hasAura(character),"Stale attributes cannot keep haki on after HasBuso is removed")
    local aura=Instance.new("Folder",character);aura.Name="HasBuso"
    assert(Sword.hasAura(character));aura:Destroy();assert(not Sword.hasAura(character))
    character:SetAttribute("FruitCooldown",.9)
    assert(Sword.cooldown(native,"Z",tool,character)==12,"Fruit cooldown modifiers cannot alter a sword")
    character:SetAttribute("SwordCooldown",.2);character:SetAttribute("AllCooldown",.1)
    assert(math.abs(Sword.cooldown(native,"X",tool,character)-12.6)<.0001)
    assert(not pcall(Sword.cooldown,native,"V",tool,character),"Unsupported skills cannot invent timings")
    tool:Destroy();character:Destroy()
    return true
end
