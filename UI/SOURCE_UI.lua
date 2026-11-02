-- TEFECI FRUIT | BF V1
-- Premium mobile-first companion UI. Visual alerts and manual tools only.
-- No hidden-state inspection, auto-teleport, fruit collection, or inventory remotes.

local UI = {}
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local function make(class, props, parent)
    local obj = Instance.new(class)
    for key, value in pairs(props or {}) do obj[key] = value end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 12)}, obj)
end

local function outline(obj, color, transparency, thickness)
    return make("UIStroke", {
        Color = color, Transparency = transparency or 0.25,
        Thickness = thickness or 1
    }, obj)
end

local function text(parent, value, size, color, font, xAlign)
    return make("TextLabel", {
        BackgroundTransparency = 1, Text = value, TextSize = size or 12,
        TextColor3 = color, Font = font or Enum.Font.Gotham,
        TextXAlignment = xAlign or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, parent)
end

local function button(parent, value, size, color, accent)
    local b = make("TextButton", {
        Size = size, BackgroundColor3 = color, BorderSizePixel = 0,
        Text = value, TextColor3 = accent or Color3.fromRGB(245,242,255),
        TextSize = 11, Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, parent)
    round(b, 10)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(.15), {
            BackgroundColor3 = Color3.fromRGB(66,48,91)
        }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(.18), {BackgroundColor3 = color}):Play()
    end)
    return b
end

function UI.Init(context)
    local player = context.Player or Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local old = playerGui:FindFirstChild("TefeciFruitBFV1")
    if old then old:Destroy() end

    local styles = context.Styles
    local palette = styles and styles.Colors or {}
    local C = {
        bg = palette.Background or Color3.fromRGB(9,10,17),
        panel = palette.Panel or Color3.fromRGB(18,19,30),
        card = palette.Card or Color3.fromRGB(27,29,43),
        card2 = Color3.fromRGB(35,37,54),
        white = palette.Text or Color3.fromRGB(246,243,255),
        muted = palette.Muted or Color3.fromRGB(151,151,174),
        accent = Color3.fromRGB(205,116,255),
        accent2 = Color3.fromRGB(117,102,255),
        green = palette.Success or Color3.fromRGB(100,222,163),
        red = palette.Error or Color3.fromRGB(255,105,126),
        gold = Color3.fromRGB(255,203,111)
    }

    local gui = make("ScreenGui", {
        Name = "TefeciFruitBFV1", ResetOnSpawn = false,
        IgnoreGuiInset = true, DisplayOrder = 50,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, playerGui)

    local shade = make("Frame", {
        Size = UDim2.fromScale(1,1), BackgroundColor3 = Color3.new(0,0,0),
        BackgroundTransparency = .42, BorderSizePixel = 0
    }, gui)

    local panel = make("Frame", {
        Name = "MainWindow", AnchorPoint = Vector2.new(.5,.5),
        Position = UDim2.fromScale(.5,.51), Size = UDim2.fromOffset(390,560),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true
    }, gui)
    round(panel, 20)
    outline(panel, C.accent, .12, 1.4)
    local scale = make("UIScale", {Scale = 1}, panel)

    local function fit()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        scale.Scale = math.clamp(math.min(viewport.X / 430, viewport.Y / 620), .72, 1)
    end
    fit()
    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
    end

    -- Header / draggable title strip
    local header = make("Frame", {
        Size = UDim2.new(1,0,0,76), BackgroundColor3 = C.panel,
        BorderSizePixel = 0
    }, panel)
    local accentLine = make("Frame", {
        Size = UDim2.new(1,0,0,2), BackgroundColor3 = C.accent,
        BorderSizePixel = 0
    }, header)
    local brandMark = make("Frame", {
        Position = UDim2.fromOffset(16,17), Size = UDim2.fromOffset(40,40),
        BackgroundColor3 = C.card2, BorderSizePixel = 0
    }, header)
    round(brandMark, 13)
    text(brandMark, "TF", 15, C.accent, Enum.Font.GothamBlack, Enum.TextXAlignment.Center).Size = UDim2.fromScale(1,1)
    local title = text(header, "TEFECİ FRUİT", 15, C.white, Enum.Font.GothamBlack)
    title.Position, title.Size = UDim2.fromOffset(66,14), UDim2.fromOffset(220,22)
    local subtitle = text(header, "B F   /   SPAWN INTELLIGENCE", 8, C.muted, Enum.Font.GothamBold)
    subtitle.Position, subtitle.Size = UDim2.fromOffset(67,39), UDim2.fromOffset(220,15)
    local version = text(header, "V1", 9, C.accent, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    version.Position, version.Size = UDim2.new(1,-78,0,16), UDim2.fromOffset(28,20)
    local close = button(header, "×", UDim2.fromOffset(29,29), C.card2, C.white)
    close.Position = UDim2.new(1,-43,0,23)
    close.TextSize = 19
    close.MouseButton1Click:Connect(function()
        TweenService:Create(panel, TweenInfo.new(.2, Enum.EasingStyle.Quint), {
            Position = UDim2.fromScale(.5,.54), BackgroundTransparency = 1
        }):Play()
        task.wait(.22)
        gui:Destroy()
    end)

    local dragging, dragStart, startPos = false, nil, nil
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, panel.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)

    -- Live status strip
    local status = make("Frame", {
        Position = UDim2.fromOffset(13,87), Size = UDim2.new(1,-26,0,37),
        BackgroundColor3 = C.card, BorderSizePixel = 0
    }, panel)
    round(status, 10)
    local pulse = make("Frame", {
        Position = UDim2.fromOffset(12,14), Size = UDim2.fromOffset(8,8),
        BackgroundColor3 = C.gold, BorderSizePixel = 0
    }, status)
    round(pulse, 8)
    local statusText = text(status, "FEED NOT CONFIGURED", 9, C.gold, Enum.Font.GothamBold)
    statusText.Position, statusText.Size = UDim2.fromOffset(28,0), UDim2.new(1,-40,1,0)

    -- Tab bar
    local nav = make("Frame", {
        Position = UDim2.fromOffset(13,134), Size = UDim2.new(1,-26,0,42),
        BackgroundColor3 = C.panel, BorderSizePixel = 0
    }, panel)
    round(nav, 11)
    local body = make("Frame", {
        Position = UDim2.fromOffset(13,187), Size = UDim2.new(1,-26,1,-200),
        BackgroundTransparency = 1
    }, panel)

    local pageNames = {"RADAR","STORAGE","FILTERS","FEED","STYLE"}
    local pages, tabs = {}, {}
    local active = "RADAR"
    local function newPage(name)
        local page = make("ScrollingFrame", {
            Name = name, Size = UDim2.fromScale(1,1),
            BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 2, ScrollBarImageColor3 = C.accent,
            CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false
        }, body)
        make("UIListLayout", {
            Padding = UDim.new(0,10), SortOrder = Enum.SortOrder.LayoutOrder
        }, page)
        make("UIPadding", {
            PaddingTop = UDim.new(0,2), PaddingBottom = UDim.new(0,12),
            PaddingLeft = UDim.new(0,1), PaddingRight = UDim.new(0,1)
        }, page)
        pages[name] = page
        return page
    end
    for i,name in ipairs(pageNames) do
        local tab = button(nav, name, UDim2.new((i-1)/5,3,0,5), UDim2.new(1/5,-6,1,-10), C.card)
        tab.TextSize = 8
        tabs[name] = tab
        tab.MouseButton1Click:Connect(function()
            active = name
            for n,p in pairs(pages) do p.Visible = n == name end
            for n,b in pairs(tabs) do
                b.BackgroundColor3 = n == name and C.accent2 or C.card
                b.TextColor3 = n == name and C.white or C.muted
            end
        end)
    end
    for _,name in ipairs(pageNames) do newPage(name) end

    local function section(parent, heading, caption)
        local wrap = make("Frame", {
            Size = UDim2.new(1,0,0,48), BackgroundTransparency = 1
        }, parent)
        local h = text(wrap, heading, 13, C.white, Enum.Font.GothamBold)
        h.Size = UDim2.new(1,0,0,22)
        local d = text(wrap, caption, 9, C.muted, Enum.Font.Gotham)
        d.Position, d.Size = UDim2.fromOffset(0,23), UDim2.new(1,0,0,18)
        return wrap
    end

    local function card(parent, height)
        local c = make("Frame", {
            Size = UDim2.new(1,0,0,height), BackgroundColor3 = C.card,
            BorderSizePixel = 0
        }, parent)
        round(c, 13)
        outline(c, Color3.fromRGB(95,87,125), .78, 1)
        return c
    end

    -- RADAR PAGE
    local radar = pages.RADAR
    section(radar, "Spawn radar", "Your command center for trusted community alerts")
    local hero = card(radar, 126)
    local heroTag = text(hero, "FIRST SEA  /  TRACKING PROFILE", 8, C.accent, Enum.Font.GothamBold)
    heroTag.Position, heroTag.Size = UDim2.fromOffset(14,12), UDim2.new(1,-28,0,16)
    local heroTitle = text(hero, "No active spawn", 20, C.white, Enum.Font.GothamBlack)
    heroTitle.Position, heroTitle.Size = UDim2.fromOffset(14,35), UDim2.new(1,-28,0,30)
    local heroDesc = text(hero, "When a valid alert arrives, it will appear here.", 9, C.muted)
    heroDesc.Position, heroDesc.Size = UDim2.fromOffset(14,70), UDim2.new(1,-28,0,18)
    local heroPill = make("Frame", {
        Position = UDim2.new(1,-100,1,-29), Size = UDim2.fromOffset(86,18),
        BackgroundColor3 = C.card2, BorderSizePixel = 0
    }, hero)
    round(heroPill, 8)
    text(heroPill, "AWAITING DATA", 7, C.gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center).Size = UDim2.fromScale(1,1)

    section(radar, "Quick overview", "Current session summary")
    local stats = make("Frame", {Size = UDim2.new(1,0,0,75), BackgroundTransparency = 1}, radar)
    local statsLayout = make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0,8),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, stats)
    local function stat(x, name, value, tint)
        local box = make("Frame", {
            Size = UDim2.new(1/3,-6,1,0), BackgroundColor3 = C.card,
            BorderSizePixel = 0
        }, stats)
        round(box, 12)
        text(box, name, 8, C.muted, Enum.Font.GothamBold).Position = UDim2.fromOffset(10,9)
        text(box, value, 18, tint, Enum.Font.GothamBlack).Position = UDim2.fromOffset(10,29)
    end
    stat(0,"ALERTS","0",C.white)
    stat(1,"LEGENDARY","ON",C.gold)
    stat(2,"MYTHICAL","ON",C.accent)
    section(radar, "How it works", "Simple, transparent and user-controlled")
    local guide = card(radar, 86)
    text(guide, "01   Trusted Discord source", 10, C.white, Enum.Font.GothamBold).Position = UDim2.fromOffset(13,10)
    text(guide, "02   Verified fields + 20 minute freshness", 9, C.muted).Position = UDim2.fromOffset(13,32)
    text(guide, "03   Review the alert and join manually", 9, C.muted).Position = UDim2.fromOffset(13,53)

    -- STORAGE PAGE
    local store = pages.STORAGE
    section(store, "My fruit log", "A local session checklist; it never changes game inventory")
    local storageCard = card(store, 94)
    text(storageCard, "SESSION STORAGE", 9, C.accent, Enum.Font.GothamBold).Position = UDim2.fromOffset(13,12)
    local storageCount = text(storageCard, "0 fruits recorded", 17, C.white, Enum.Font.GothamBlack)
    storageCount.Position, storageCount.Size = UDim2.fromOffset(13,35), UDim2.new(1,-26,0,25)
    local storageHint = text(storageCard, "Entries are added only after your manual confirmation.", 8, C.muted)
    storageHint.Position, storageHint.Size = UDim2.fromOffset(13,66), UDim2.new(1,-26,0,15)
    local empty = card(store, 78)
    text(empty, "Your log is empty", 12, C.white, Enum.Font.GothamBold).Position = UDim2.fromOffset(13,12)
    text(empty, "Use your own notes to track fruits you have confirmed.", 9, C.muted).Position = UDim2.fromOffset(13,38)

    -- FILTERS PAGE
    local filters = pages.FILTERS
    section(filters, "Alert filters", "Choose which community alerts you want to see")
    local filterState = {Legendary = true, Mythical = true, FirstSea = true}
    local function toggleRow(parent, titleText, desc, key, y)
        local row = card(parent, 62)
        row.LayoutOrder = y
        text(row, titleText, 11, C.white, Enum.Font.GothamBold).Position = UDim2.fromOffset(13,8)
        text(row, desc, 8, C.muted).Position = UDim2.fromOffset(13,31)
        local toggle = button(row, "ON", UDim2.fromOffset(48,25), C.accent2, C.white)
        toggle.Position = UDim2.new(1,-61,.5,-12)
        toggle.MouseButton1Click:Connect(function()
            filterState[key] = not filterState[key]
            toggle.Text = filterState[key] and "ON" or "OFF"
            toggle.BackgroundColor3 = filterState[key] and C.accent2 or C.card2
            if context.Filter and key ~= "FirstSea" then context.Filter.Enabled[key] = filterState[key] end
        end)
    end
    toggleRow(filters,"Legendary fruits","Show legendary rarity alerts","Legendary",1)
    toggleRow(filters,"Mythical fruits","Show mythical rarity alerts","Mythical",2)
    toggleRow(filters,"First Sea only","Ignore alerts from other seas","FirstSea",3)

    -- FEED PAGE
    local feed = pages.FEED
    section(feed, "Feed connection", "Bridge diagnostics and setup checklist")
    local feedCard = card(feed, 126)
    text(feedCard, "CONNECTION STATUS", 8, C.accent, Enum.Font.GothamBold).Position = UDim2.fromOffset(13,12)
    local feedState = text(feedCard, "Not connected", 16, C.gold, Enum.Font.GothamBlack)
    feedState.Position, feedState.Size = UDim2.fromOffset(13,34), UDim2.new(1,-26,0,25)
    text(feedCard, "Add the Render service URL in your private setup.", 8, C.muted).Position = UDim2.fromOffset(13,67)
    text(feedCard, "The client must never contain your Discord bot token.", 8, C.red).Position = UDim2.fromOffset(13,87)
    local feedNote = card(feed, 90)
    text(feedNote, "SOURCE REQUIREMENTS", 9, C.white, Enum.Font.GothamBold).Position = UDim2.fromOffset(13,11)
    text(feedNote, "A permitted Discord channel must publish structured spawn alerts with a full JobId.", 9, C.muted).Position = UDim2.fromOffset(13,34)
    text(feedNote, "No real source is configured yet.", 8, C.gold).Position = UDim2.fromOffset(13,62)

    -- STYLE PAGE
    local looks = pages.STYLE
    section(looks, "Visual identity", "Choose the atmosphere of your radar")
    local themes = styles and styles.Themes or {}
    local themeOrder = {"Pink","Halloween","Snow"}
    for index,name in ipairs(themeOrder) do
        local theme = themes[name]
        local b = card(looks, 68)
        b.LayoutOrder = index
        local swatchColor = theme and theme.Accent or C.accent
        local swatch = make("Frame", {
            Position = UDim2.fromOffset(12,15), Size = UDim2.fromOffset(36,36),
            BackgroundColor3 = swatchColor, BorderSizePixel = 0
        }, b)
        round(swatch, 10)
        text(b, name, 11, C.white, Enum.Font.GothamBold).Position = UDim2.fromOffset(59,11)
        text(b, "Apply this theme to your panel background", 8, C.muted).Position = UDim2.fromOffset(59,34)
        local apply = button(b, "APPLY", UDim2.fromOffset(58,26), C.card2, C.white)
        apply.Position = UDim2.new(1,-72,.5,-13)
        apply.MouseButton1Click:Connect(function()
            if theme and theme.Background then
                local wallpaper = panel:FindFirstChild("ThemeBackground")
                if not wallpaper then
                    wallpaper = make("ImageLabel", {
                        Name = "ThemeBackground", Size = UDim2.fromScale(1,1),
                        BackgroundTransparency = 1, ImageTransparency = .84,
                        ScaleType = Enum.ScaleType.Crop, ZIndex = 0
                    }, panel)
                end
                wallpaper.Image = theme.Background
                statusText.Text = "THEME APPLIED: " .. string.upper(name)
                statusText.TextColor3 = swatchColor
            end
        end)
    end

    -- Tabs become active after every page has been created.
    for name, tab in pairs(tabs) do
        tab.BackgroundColor3 = name == active and C.accent2 or C.card
        tab.TextColor3 = name == active and C.white or C.muted
    end
    pages.RADAR.Visible = true

    -- Entrance motion
    panel.Position = UDim2.fromScale(.5,.54)
    panel.BackgroundTransparency = 1
    TweenService:Create(panel, TweenInfo.new(.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.fromScale(.5,.51), BackgroundTransparency = 0
    }):Play()

    context.Gui = gui
    context.Panel = panel
    context.UI = {Pages = pages, Status = statusText, HeroTitle = heroTitle}
end

return UI
