wait(1)

local PolyWindow = require(Hidden:WaitChild("Modules"):WaitChild("PolyWindow"))

local button:UIButton = script.Parent
local textinput:UIButton = script.Parent.Parent:WaitChild("Theme")
local minmax:UITextInput = script.Parent.Parent:WaitChild("MinMax")

local function get_minmax(window)
    local rawText = minmax.Text

    local parts = string.split(rawText, ":")

    local co = window:getContentOffset()

    local minX = tonumber(parts[1]) or co.X
    local minY = tonumber(parts[2]) or co.Y
    local maxX = tonumber(parts[3]) or math.huge
    local maxY = tonumber(parts[4]) or math.huge
    
    return Vector2.New(minX, minY), Vector2.New(maxX, maxY)
end

print("INIT FUNC")
local testFunc = function()
    --print("== PolyWindow test start ==")

    local content

    if textinput.Text == "Lemonade" then
        content = Instance.New("UIImage")::UIImage
        content.SizeOffset = Vector2.New(250,250)
        content.PositionRelative = Vector2.New(0.5,0.5)
        content.PositionOffset = Vector2.New(0,0)
        content.PivotPoint = Vector2.New(0.5,0.5)
        content.Image = PTImageAsset.FromID(276488)
    else
        content = Instance.New("UILabel")::UILabel
        content.Color = Color.New(0,0,0,0)
        content.Text = "Put anything in here lol"
        content.TextColor = Color.FromHex("#E8EDF2")
        content.SizeRelative = Vector2.New(1, 1)
        content.HorizontalAlignment = Enums.HorizontalAlignment.Center
        content.VerticalAlignment = Enums.VerticalAlignment.Middle
    end

    --print(textinput.Text)

    local ok, window = pcall(function()
        return PolyWindow:create(content, Vector2.New(460, 320), textinput.Text)
    end)
    --print("create ok:", ok)
    if not ok then warn(window); return end

    window:bindEvent("introCallback", function()
        window.minSize, window.maxSize = get_minmax(window)
        print("SET MINMAXSZ!!")
    end)
    
    local header = window:getPlugin("Header")
    header:setLabel("Test Window")
    header:addButton("error test", function() error("intentional test error") end)
    header:addButton("flip", function() print("flip pressed") end)

    --print("== test end ==")
end

local function themeSelect()
    local c = Instance.New("UIScrollView")::UIScrollView
    c.PositionRelative = Vector2.Zero
    c.PositionOffset = Vector2.Zero
    c.SizeRelative = Vector2.One
    c.SizeOffset = Vector2.Zero
    c.PivotPoint = Vector2.Zero
    c.Name = "the engine creates like a billion gd nodes in this menu lmao"

    local layout = Instance.New("UIVLayout")::UIVLayout
    layout.PositionRelative = Vector2.Zero
    layout.PositionOffset = Vector2.Zero
    layout.SizeRelative = Vector2.One
    layout.SizeOffset = Vector2.Zero
    layout.PivotPoint = Vector2.Zero

    layout.Parent = c

    local window = PolyWindow:create(c, Vector2.New(600, 420), textinput.Text)

    local function hide()
        c.Visible = false
    end
    local function unhide()
        c.Visible = true
    end

    --[[window:bindEvent("moveStart", function()
        hide()
    end)
    window:bindEvent("moveEnd", function()
        unhide()
    end)
    window:bindEvent("resizeStart", function()
        hide()
    end)
    window:bindEvent("resizeEnd", function()
        unhide()
    end)]]

    local themes:Folder = window.settings.themes
    for i, theme:Script in pairs(themes:GetChildren()) do
        local sb = Instance.New("UIButton")::UIButton
        sb.Text = theme.Name
        sb.PositionRelative = Vector2.Zero
        sb.PositionOffset = Vector2.Zero
        sb.SizeRelative = Vector2.New(1,0)
        sb.SizeOffset = Vector2.New(0,400)
        sb.PivotPoint = Vector2.Zero

        sb.Clicked:Connect(function(...)
            textinput.Text = theme.Name
        end)

        sb.Parent = layout

        --print("PREPARE FOR CRASH FOR WHATEVER REASON")
        --DO NOT TRY SETTING CONTENT TO c (IT WILL CRASH POLYTORIA)
        local sbwin = PolyWindow:create(Instance.New("UILabel"), Vector2.New(460, 320), theme.Name)
        sbwin:setParent(sb)
    end
end

print("CONNECTING")
button.Clicked:Connect(testFunc)
textinput.Clicked:Connect(themeSelect)