return function(Chat)
    local core=Instance.new('Folder');local character=Instance.new('Model',core)
    local me={UserId=123};local other={UserId=456,Name='Target',DisplayName='Target',Character=character}
    local files,shown={},{};local now=0
    local api={bindInput=false,http=game.HttpService,path='fixture',clock=function()return now end,
        players={GetPlayerByUserId=function(_,id)return id==456 and other or nil end},
        read=function(p)return files[p]end,write=function(p,s)files[p]=s end,
        display=function(actor,text)table.insert(shown,{target=actor.player.UserId,text=text})end}
    local chat=Chat.new(me,api)
    assert(not chat:next(),'Require an explicit target')
    chat:select(456);assert(chat:save('one\ntwo'))
    assert(chat:manual('manual')and chat.sequence.nextIndex==1,'Manual mode must not consume the sequence')
    assert(chat:next());assert(not chat:next(),'Throttle repeated key input')
    now=1;assert(chat:next());now=2;assert(not chat:next(),'Stop at the end by default')
    assert(chat:reset()and #chat.sequence.lines==2 and chat.sequence.nextIndex==1)
    assert(chat:next());now=3;chat.loop=true;assert(chat:next());now=4;assert(chat:next(),'Optional loop returns to the first line')
    assert(shown[1].text=='manual'and shown[2].text=='one'and shown[3].text=='two')
    local restored=Chat.new(me,api);assert(#restored.sequence.lines==2 and restored.sequence.nextIndex==2)
    other.Character=nil;now=5;assert(not chat:next(),'Do not switch to another target when the selected player leaves')
    assert(Chat.escape('<x>&')=='&lt;x&gt;&amp;')
    local listener,focused;other.Character=character
    api.bindInput=true;api.input={InputBegan={Connect=function(_,fn)listener=fn;return {Disconnect=function()listener=nil end}end},GetFocusedTextBox=function()return focused end}
    local hot=Chat.new(me,api);hot:select(456);assert(hot:save('hotkey'))
    local before=#shown;focused={};listener({KeyCode=Enum.KeyCode.L},false);assert(#shown==before)
    focused=nil;listener({KeyCode=Enum.KeyCode.L},true);assert(#shown==before)
    hot.hotkeyEnabled=false;listener({KeyCode=Enum.KeyCode.L},false);assert(#shown==before)
    hot.hotkeyEnabled=true;now=6;listener({KeyCode=Enum.KeyCode.L},false);assert(#shown==before+1)
    hot:close();assert(listener==nil)
    local myModel=Instance.new('Model',core);local myRoot=Instance.new('Part',myModel);myRoot.Name='HumanoidRootPart';myRoot.Position=Vector3.new(0,0,0)
    me.Character=myModel
    local root=Instance.new('Part',character);root.Name='HumanoidRootPart';root.Position=Vector3.new(10,0,0)
    local secondModel=Instance.new('Model',core);local secondRoot=Instance.new('Part',secondModel);secondRoot.Name='HumanoidRootPart';secondRoot.Position=Vector3.new(5,0,0)
    local second={UserId=789,Character=secondModel}
    api.players.GetPlayers=function()return {me,other,second}end
    other.Character=character;chat.autoNearest=true
    assert(chat:target()==second,'Automatically pick nearest other player')
    secondRoot.Position=Vector3.new(20,0,0);assert(chat:target()==other,'Re-evaluate nearest player before every display')
    root.Position=Vector3.new(20,0,0);assert(chat:target()==other,'Ties resolve by stable user id')
    local humanoid=Instance.new('Humanoid',character);humanoid.Health=0;assert(chat:target()==second,'Skip dead characters')
    second.Character=nil;assert(chat:target()==nil,'No valid nearby player produces no target')
    chat.autoNearest=false;assert(chat:target()==other,'Manual target selection is retained when automatic mode turns off')
    chat:close();restored:close();core:Destroy();return true
end
