-- OP Fruit Finder | Delta companion
-- Manual alert parser + join-link helper. No game-state inspection,
-- auto-teleport, remote execution, or inventory manipulation.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
if not player then return end
local guiParent = player:WaitForChild("PlayerGui")

local old = guiParent:FindFirstChild("OPFruitFinder")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "OPFruitFinder"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(320, 350)
panel.Position = UDim2.new(0.5, -160, 0.5, -175)
panel.BackgroundColor3 = Color3.fromRGB(17, 17, 24)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", panel)
stroke.Color = Color3.fromRGB(145, 91, 235)
stroke.Thickness = 1.5

local function make(className, properties, parent)
    local item = Instance.new(className)
    for key, value in pairs(properties) do item[key] = value end
    item.Parent = parent
    return item
end

make("TextLabel", {
    Size = UDim2.new(1, -48, 0, 36), Position = UDim2.fromOffset(14, 8),
    BackgroundTransparency = 1, Text = "OP FRUIT FINDER",
    TextColor3 = Color3.fromRGB(242, 235, 255), TextSize = 18,
    Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left
}, panel)

local close = make("TextButton", {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -36, 0, 8),
    Text = "X", TextColor3 = Color3.new(1,1,1), TextSize = 14,
    Font = Enum.Font.GothamBold, BackgroundColor3 = Color3.fromRGB(55, 43, 75),
    BorderSizePixel = 0
}, panel)
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

local function caption(text, y)
    return make("TextLabel", {
        Size = UDim2.new(1, -28, 0, 18), Position = UDim2.fromOffset(14, y),
        BackgroundTransparency = 1, Text = text, TextColor3 = Color3.fromRGB(174, 168, 190),
        TextSize = 11, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left
    }, panel)
end

local function input(placeholder, y, h)
    local box = make("TextBox", {
        Size = UDim2.new(1, -28, 0, h), Position = UDim2.fromOffset(14, y),
        BackgroundColor3 = Color3.fromRGB(30, 30, 41), TextColor3 = Color3.fromRGB(245,245,250),
        PlaceholderColor3 = Color3.fromRGB(130,126,145), PlaceholderText = placeholder,
        Text = "", TextSize = 12, Font = Enum.Font.Gotham,
        ClearTextOnFocus = false, BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Left
    }, panel)
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)
    make("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}, box)
    return box
end

caption("PASTE ALERT TEXT", 52)
local alert = input("Fruit=Kitsune | Rarity=Mythical | Sea=First | ServerId=...", 73, 58)
alert.TextWrapped = true
alert.TextYAlignment = Enum.TextYAlignment.Top
caption("SERVER ID (OPTIONAL IF INCLUDED ABOVE)", 140)
local server = input("Server instance ID", 160, 34)

local status = make("TextLabel", {
    Size = UDim2.new(1, -28, 0, 42), Position = UDim2.fromOffset(14, 203),
    BackgroundTransparency = 1, Text = "Waiting for an alert.",
    TextColor3 = Color3.fromRGB(180, 175, 194), TextSize = 11,
    Font = Enum.Font.Gotham, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top
}, panel)

local function actionButton(text, y)
    local b = make("TextButton", {
        Size = UDim2.new(1, -28, 0, 34), Position = UDim2.fromOffset(14, y),
        BackgroundColor3 = Color3.fromRGB(105, 69, 177), TextColor3 = Color3.new(1,1,1),
        Text = text, TextSize = 12, Font = Enum.Font.GothamBold, BorderSizePixel = 0
    }, panel)
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    return b
end

local validate = actionButton("VALIDATE FIRST SEA ALERT", 251)
local copy = actionButton("COPY MANUAL JOIN LINK", 292)
local joinUrl = nil

local function field(text, key)
    local escaped = key:gsub("([^%w])", "%%%1")
    local value = text:match(escaped .. "%s*[:=]%s*([^|,\n]+)")
    return value and value:gsub("^%s+", ""):gsub("%s+$", "") or nil
end

validate.MouseButton1Click:Connect(function()
    local text = alert.Text
    local fruit = field(text, "Fruit")
    local rarity = field(text, "Rarity")
    local sea = field(text, "Sea")
    local id = server.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if id == "" then id = field(text, "ServerId") or field(text, "Server ID") or "" end

    if not fruit or not rarity or not sea or id == "" then
        joinUrl = nil
        status.TextColor3 = Color3.fromRGB(255, 180, 100)
        status.Text = "Missing fields. Required: Fruit, Rarity, Sea and ServerId."
        return
    end
    if rarity:lower() ~= "legendary" and rarity:lower() ~= "mythical" then
        joinUrl = nil
        status.TextColor3 = Color3.fromRGB(255, 120, 120)
        status.Text = "Filtered out: rarity is not Legendary or Mythical."
        return
    end
    if sea:lower() ~= "first" and sea:lower() ~= "first sea" then
        joinUrl = nil
        status.TextColor3 = Color3.fromRGB(255, 120, 120)
        status.Text = "Filtered out: this alert is not from First Sea."
        return
    end
    if not id:match("^[%w%-]+$") then
        joinUrl = nil
        status.TextColor3 = Color3.fromRGB(255, 120, 120)
        status.Text = "Server ID contains unsupported characters."
        return
    end

    joinUrl = "https://www.roblox.com/games/start?placeId=2753915549&gameInstanceId=" .. id
    status.TextColor3 = Color3.fromRGB(130, 235, 170)
    status.Text = "MATCH: " .. fruit .. " (" .. rarity .. ") — First Sea. Link prepared for manual opening."
end)

copy.MouseButton1Click:Connect(function()
    if not joinUrl then
        status.TextColor3 = Color3.fromRGB(255, 180, 100)
        status.Text = "Validate a matching alert first."
        return
    end
    if typeof(setclipboard) == "function" then
        setclipboard(joinUrl)
        status.Text = "Link copied. Open it manually in Roblox."
    else
        status.Text = "Clipboard helper is unavailable in this executor."
    end
end)
