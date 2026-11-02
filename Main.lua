-- TEFECİ FRUİT | BF V1 - bootstrap
-- Loads every client Lua module in order. Loading UI remains visible until
-- all modules have downloaded, compiled, and initialized successfully.
-- Discord Python service runs separately; it is not a Lua module.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
if not player then return end

local BASE = "https://raw.githubusercontent.com/BursaliAlperen/Tefeci-Fruit-BF/main/"
local MODULES = {
    {name="SOURCE_STYLES", path="UI/SOURCE_STYLES.lua"},
    {name="SOURCE_UI_ANIM", path="UI/SOURCE_UI_ANIM.lua"},
    {name="SOURCE_UI_SOUND", path="UI/SOURCE_UI_SOUND.lua"},
    {name="SOURCE_AUTO_FILTER", path="AUTO/SOURCE_AUTO_FILTER.lua"},
    {name="SOURCE_AUTO_FRUIT", path="AUTO/SOURCE_AUTO_FRUIT.lua"},
    {name="SOURCE_AUTO_FEED", path="AUTO/SOURCE_AUTO_FEED.lua"},
    {name="SOURCE_AUTO_STORAGE", path="AUTO/SOURCE_AUTO_STORAGE.lua"},
    {name="SOURCE_UI", path="UI/SOURCE_UI.lua"},
}

local gui = Instance.new("ScreenGui")
gui.Name = "TefeciFruitLoader"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = player:WaitForChild("PlayerGui")

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1,1)
backdrop.BackgroundColor3 = Color3.fromRGB(8,9,15)
backdrop.BorderSizePixel = 0
backdrop.Parent = gui

local card = Instance.new("Frame")
card.AnchorPoint = Vector2.new(.5,.5)
card.Position = UDim2.fromScale(.5,.5)
card.Size = UDim2.fromOffset(310,150)
card.BackgroundColor3 = Color3.fromRGB(20,21,32)
card.BorderSizePixel = 0
card.Parent = backdrop
Instance.new("UICorner",card).CornerRadius = UDim.new(0,16)
local outline = Instance.new("UIStroke",card)
outline.Color = Color3.fromRGB(220,105,255)
outline.Transparency = .15

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(18,15)
title.Size = UDim2.new(1,-36,0,28)
title.Font = Enum.Font.GothamBlack
title.Text = "TEFECİ FRUİT | BF V1"
title.TextColor3 = Color3.fromRGB(248,243,255)
title.TextSize = 15
title.Parent = card

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Position = UDim2.fromOffset(18,53)
status.Size = UDim2.new(1,-36,0,24)
status.Font = Enum.Font.Gotham
status.Text = "Starting secure module loader..."
status.TextColor3 = Color3.fromRGB(170,166,190)
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = card

local barBack = Instance.new("Frame")
barBack.Position = UDim2.fromOffset(18,94)
barBack.Size = UDim2.new(1,-36,0,7)
barBack.BackgroundColor3 = Color3.fromRGB(43,42,59)
barBack.BorderSizePixel = 0
barBack.Parent = card
Instance.new("UICorner",barBack).CornerRadius = UDim.new(1,0)
local bar = Instance.new("Frame")
bar.Size = UDim2.fromScale(0,1)
bar.BackgroundColor3 = Color3.fromRGB(220,105,255)
bar.BorderSizePixel = 0
bar.Parent = barBack
Instance.new("UICorner",bar).CornerRadius = UDim.new(1,0)

local function setProgress(index, message)
    status.Text = message
    TweenService:Create(bar,TweenInfo.new(.18),{Size=UDim2.fromScale(index/#MODULES,1)}):Play()
end

local function fail(message)
    status.Text = "LOAD FAILED: "..tostring(message)
    status.TextColor3 = Color3.fromRGB(255,120,135)
    warn("[TEFECI FRUIT V1] "..tostring(message))
    -- Intentionally do not destroy the loading screen on any failure.
end

local loaded = {}
for index, entry in ipairs(MODULES) do
    setProgress(index-1,"Downloading "..entry.name.."...")
    local ok, source = pcall(function()
        return game:HttpGet(BASE..entry.path)
    end)
    if not ok or type(source) ~= "string" or #source < 10 then
        fail(entry.path.." could not be downloaded")
        return
    end

    local compileOk, chunk = pcall(loadstring, source)
    if not compileOk or type(chunk) ~= "function" then
        fail(entry.path.." compile error: "..tostring(chunk))
        return
    end

    local runOk, module = pcall(chunk)
    if not runOk or type(module) ~= "table" then
        fail(entry.path.." must return a module table: "..tostring(module))
        return
    end
    loaded[entry.name] = module
    setProgress(index, "Loaded "..entry.name.." ("..index.."/"..#MODULES..")")
end

local context = {
    Player = player,
    HttpService = HttpService,
    Modules = loaded,
    Config = {ProductId=2753915549, FeedPollSeconds=8, AlertTTLSeconds=1200}
}

-- Initialize in dependency order. UI is initialized last, so the loading
-- overlay cannot disappear while any required dependency is still loading.
local initOrder = {
    "SOURCE_STYLES","SOURCE_UI_ANIM","SOURCE_UI_SOUND",
    "SOURCE_AUTO_FILTER","SOURCE_AUTO_FRUIT","SOURCE_AUTO_FEED",
    "SOURCE_AUTO_STORAGE","SOURCE_UI"
}
for index, name in ipairs(initOrder) do
    local module = loaded[name]
    if type(module.Init) == "function" then
        local ok, err = pcall(module.Init, context)
        if not ok then
            fail(name.." initialization error: "..tostring(err))
            return
        end
    end
    setProgress(#MODULES, "Initializing "..name.." ("..index.."/"..#initOrder..")")
end

setProgress(#MODULES,"All modules loaded successfully.")
task.wait(.35)
TweenService:Create(backdrop,TweenInfo.new(.25),{BackgroundTransparency=1}):Play()
TweenService:Create(card,TweenInfo.new(.25),{BackgroundTransparency=1}):Play()
task.wait(.27)
gui:Destroy()
print("[TEFECI FRUIT V1] All client modules loaded.")
