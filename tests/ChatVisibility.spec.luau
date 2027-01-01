return function(Chat)
    local core=Instance.new('Folder');local root=Instance.new('ScreenGui',core);root.Name='ExperienceChat'
    local window=Instance.new('Frame',root);window.Name='chatWindow'
    local scroll=Instance.new('ScrollingFrame',window);scroll.Name='scrollView'
    local bubbles=Instance.new('ScreenGui',root);bubbles.Name='bubbleChat'
    local function row(id)local n=Instance.new('Frame');n.Name=id..'-{abcdef-1234}';n.Parent=scroll;return n end
    local own,other,system=row(123),row(456),row(0)
    local bubble=Instance.new('BillboardGui');bubble.Name='BubbleChat_456';bubble.Parent=bubbles
    local ownBubble=Instance.new('BillboardGui');ownBubble.Name='BubbleChat_123';ownBubble.Parent=bubbles
    local filter=Chat.new({UserId=123},core)
    filter:setEnabled(true);task.wait(.1)
    assert(own.Visible and ownBubble.Enabled and system.Visible,'Own chat, system messages and sending UI remain visible')
    assert(not other.Visible and not bubble.Enabled,'Hide both window row and bubble')
    other.Visible=true;task.wait();assert(not other.Visible,'React updates must not reveal hidden rows')
    local fresh=row(789);task.wait();assert(not fresh.Visible,'New senders are hidden immediately')
    filter:setEnabled(false);task.wait(.1);assert(other.Visible and fresh.Visible and bubble.Enabled,'Turning off restores native UI')
    filter:setEnabled(true);task.wait(.1);filter:close();task.wait(.1);assert(other.Visible and bubble.Enabled,'Closing Catalog restores native chat')
    core:Destroy();return true
end
