--!strict
local Picker={}
type Api={GetCompanionProfile:(number)->any,SetCompanionSword:(number,string)->(boolean,string?),SetStatus:((string)->())?}
function Picker.mount(parent:Instance,api:Api,index:number,order:number):Frame
    local row=Instance.new("Frame")
    row.Name="Friend"..index.."SwordPicker";row.LayoutOrder=order
    row.Size=UDim2.new(1,0,0,52);row.BackgroundTransparency=1
    local label=Instance.new("TextLabel")
    label.Name="Caption";label.Text="Sword bạn "..index;label.TextSize=10;label.Font=Enum.Font.GothamMedium
    label.BackgroundTransparency=1;label.TextColor3=Color3.fromRGB(178,167,206)
    label.TextXAlignment=Enum.TextXAlignment.Left;label.Size=UDim2.new(1,0,0,16);label.Parent=row
    local buttons:{[string]:TextButton}={}
    local function refresh()
        local profile=api.GetCompanionProfile(index)
        local selected=profile.sword
        if selected==""or selected==nil then selected=index==1 and "Dark Blade V3"or ""end
        for sword,button in pairs(buttons)do
            button.BackgroundColor3=sword==selected and Color3.fromRGB(112,77,226)or Color3.fromRGB(47,48,69)
            button.Text=(sword==selected and "✓ "or "")..(sword=="Dark Blade V3"and "Dark Blade"or sword)
        end
    end
    for choice,sword in ipairs({"Dark Blade V3","Triple Dark Blade"})do
        local button=Instance.new("TextButton")
        button.Name=choice==1 and "DarkBlade"or "TripleDarkBlade"
        button.Position=UDim2.new((choice-1)*.52,0,0,20);button.Size=UDim2.new(.48,0,0,32)
        button.TextColor3=Color3.new(1,1,1);button.Font=Enum.Font.GothamMedium;button.TextSize=11;button.BorderSizePixel=0
        local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,6);corner.Parent=button
        button.Activated:Connect(function()
            local ok,why=api.SetCompanionSword(index,sword)
            if ok then refresh()end
            if api.SetStatus then api.SetStatus(ok and "Sword bạn "..index..": "..sword or tostring(why))end
        end)
        buttons[sword]=button;button.Parent=row
    end
    refresh();row.Parent=parent
    return row
end
return Picker
