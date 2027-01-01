return function(Chat)
    local core=Instance.new('Folder');local root=Instance.new('ScreenGui',core);root.Name='ExperienceChat'
    local window=Instance.new('Frame',root);window.Name='chatWindow'
    local scroll=Instance.new('ScrollingFrame',window);scroll.Name='scrollView'
    local bubbles=Instance.new('ScreenGui',root);bubbles.Name='bubbleChat'
    local function row(id)local n=Instance.new('Frame');n.Name=id..'-{abcdef-1234}';n.Parent=scroll;return n end
    local own,other,system=row(123),row(456),row(0)
    local bubble=Instance.new('BillboardGui');bubble.Name='BubbleChat_456';bubble.Parent=bubbles
    local list=Instance.new('Frame',bubble);list.Name='BubbleChatList'
    local incoming=Instance.new('Frame');incoming.Name='Bubble456-{abcdef-2345}';incoming.Parent=list
    local ownBubble=Instance.new('BillboardGui');ownBubble.Name='BubbleChat_123';ownBubble.Parent=bubbles
    local filter=Chat.new({UserId=123},core)
    filter:setEnabled(true);task.wait(.1)
    assert(own.Visible and ownBubble.Enabled and system.Visible,'Own chat, system messages and sending UI remain visible')
    assert(not other.Visible and not bubble.Enabled,'Hide both window row and bubble')
    local preview=Instance.new('Frame');preview.Name='Bubble0-{abcdef-3456}';preview.Parent=list
    task.wait(.1)
    assert(bubble.Enabled and preview.Visible and not incoming.Visible,'Native local preview remains visible while real incoming bubble is hidden')
    local later=Instance.new('Frame');later.Name='Bubble456-{abcdef-4567}';later.Parent=list
    task.wait(.1);assert(not later.Visible,'Incoming chat must remain hidden while a local preview is visible')
    incoming.Visible=true;task.wait();assert(not incoming.Visible,'Native rerender cannot reveal real chat')
    preview:Destroy();task.wait(.1);assert(not bubble.Enabled,'Resume hiding empty foreign billboard after the local preview expires')
    assert(not filter:allowLocalBubble(456,'456-{abcdef-3456}',1),'Only local system message IDs may enable distant previews')
    assert(filter:allowLocalBubble(456,'0-{abcdef-3456}',.5))
    task.wait(.1);list.Parent=nil
    local distant=Instance.new('Frame',bubble);distant.Name='DistantBubble'
    local ellipsis=Instance.new('TextLabel',distant);ellipsis.Name='Ellipsis'
    task.wait(.1)
    assert(bubble.Enabled and distant.Visible,'Distant ellipsis remains visible while the local message is alive even when Roblox unmounts BubbleChatList')
    distant:Destroy();list.Parent=bubble;task.wait(.1)
    assert(bubble.Enabled and not incoming.Visible,'Returning close still hides real chat')
    list.Parent=nil;distant=Instance.new('Frame',bubble);distant.Name='DistantBubble'
    task.wait(.3);assert(not bubble.Enabled,'Expired local preview must not reveal distant indicators for real incoming chat')
    distant:Destroy();list.Parent=bubble
    other.Visible=true;task.wait();assert(not other.Visible,'React updates must not reveal hidden rows')
    local fresh=row(789);task.wait();assert(not fresh.Visible,'New senders are hidden immediately')
    filter:setEnabled(false);task.wait(.1);assert(other.Visible and fresh.Visible and bubble.Enabled and incoming.Visible and later.Visible,'Turning off restores native UI')
    filter:setEnabled(true);task.wait(.1);filter:close();task.wait(.1);assert(other.Visible and bubble.Enabled,'Closing Catalog restores native chat')
    core:Destroy();return true
end
