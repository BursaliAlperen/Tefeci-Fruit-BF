-- TEFECI FRUIT BF V1 UI module
local UI = {}
function UI.Init(context)
    local playerGui = context.Player:WaitForChild("PlayerGui")
    local gui = Instance.new("ScreenGui")
    gui.Name = "TefeciFruitBFV1"
    gui.ResetOnSpawn = false
    gui.Parent = playerGui
    local frame = Instance.new("Frame")
    frame.Name = "MainPanel"
    frame.AnchorPoint = Vector2.new(0.5,0.5)
    frame.Position = UDim2.fromScale(0.5,0.5)
    frame.Size = UDim2.fromOffset(350,400)
    frame.BackgroundColor3 = context.Styles.Colors.Panel
    frame.BorderSizePixel = 0
    frame.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0,16)
    corner.Parent = frame
    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(15,12)
    title.Size = UDim2.new(1,-30,0,30)
    title.Font = Enum.Font.GothamBold
    title.Text = "TEFECI FRUIT | BF V1"
    title.TextSize = 15
    title.TextColor3 = context.Styles.Colors.Text
    title.Parent = frame
    context.Gui = gui
    context.Panel = frame
end
return UI
