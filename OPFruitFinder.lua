-- TEFECİ FRUİT | BF V1
-- Modern mobile companion UI with spawn-feed toast and selectable backgrounds.
-- Alert parsing, rarity filters, manual join-link helper and session watchlist.
-- Does NOT inspect hidden game state, auto-teleport, execute remote code,
-- or modify the Roblox inventory. Storage entries are manually confirmed.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("OPFruitFinder")
if old then old:Destroy() end
local oldV1 = playerGui:FindFirstChild("TefeciFruitBFV1")
if oldV1 then oldV1:Destroy() end

local C = {
    bg = Color3.fromRGB(10, 11, 17), panel = Color3.fromRGB(17, 19, 29),
    card = Color3.fromRGB(25, 28, 41), card2 = Color3.fromRGB(31, 34, 49),
    purple = Color3.fromRGB(151, 104, 255), pink = Color3.fromRGB(222, 111, 255),
    white = Color3.fromRGB(244, 242, 255), muted = Color3.fromRGB(148, 149, 170),
    green = Color3.fromRGB(105, 226, 166), red = Color3.fromRGB(255, 111, 126),
    gold = Color3.fromRGB(255, 203, 103), blue = Color3.fromRGB(105, 174, 255)
}
local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function corner(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, obj)
end
local function stroke(obj, color, thickness, transparency)
    return make("UIStroke", {Color = color, Thickness = thickness or 1, Transparency = transparency or 0.2}, obj)
end
local function tween(obj, duration, props, style)
    local t = TweenService:Create(obj, TweenInfo.new(duration, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end
local function label(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1, Text = text, TextSize = size or 12,
        TextColor3 = color or C.white, Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center
    }, parent)
end
local function button(parent, text, pos, size, color)
    local b = make("TextButton", {
        Position = pos, Size = size, BackgroundColor3 = color or C.card2,
        BorderSizePixel = 0, Text = text, TextColor3 = C.white,
        TextSize = 11, Font = Enum.Font.GothamBold, AutoButtonColor = false
    }, parent)
    corner(b, 9)
    b.MouseEnter:Connect(function() tween(b, .16, {BackgroundColor3 = C.purple}) end)
    b.MouseLeave:Connect(function() tween(b, .2, {BackgroundColor3 = color or C.card2}) end)
    return b
end
local function icon(parent, glyph, pos, tint)
    -- Lightweight vector-style glyph badge; no external image asset required.
    local holder = make("Frame", {Position = pos, Size = UDim2.fromOffset(30,30), BackgroundColor3 = C.card2, BorderSizePixel = 0}, parent)
    corner(holder, 9)
    label(holder, glyph, 17, tint or C.purple, Enum.Font.GothamBold).Size = UDim2.fromScale(1,1)
    return holder
end

local gui = make("ScreenGui", {Name="TefeciFruitBFV1", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=40}, playerGui)
local shade = make("Frame", {Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.new(0,0,0), BackgroundTransparency=1, Visible=false}, gui)
local panel = make("Frame", {
    AnchorPoint=Vector2.new(.5,.5), Position=UDim2.fromScale(.5,.53),
    Size=UDim2.fromOffset(382,530), BackgroundColor3=C.bg, BackgroundTransparency=.08,
    BorderSizePixel=0, ClipsDescendants=true
}, gui)
corner(panel, 20)
local edge = stroke(panel, C.pink, 1.6, .08)
local scale = make("UIScale", {Scale=.92}, panel)
local wallpaper = make("ImageLabel", {
    Name="SelectedBackground", Position=UDim2.fromScale(0,0), Size=UDim2.fromScale(1,1),
    BackgroundColor3=C.bg, BackgroundTransparency=0, BorderSizePixel=0,
    Image="rbxassetid://1367762188", ImageTransparency=.25,
    ScaleType=Enum.ScaleType.Crop, ZIndex=1
}, panel)
corner(wallpaper,20)
local wallpaperTint = make("Frame", {
    Name="WallpaperTint", Size=UDim2.fromScale(1,1), BackgroundColor3=C.bg,
    BackgroundTransparency=.28, BorderSizePixel=0, ZIndex=1
}, panel)
corner(wallpaperTint,20)

local top = make("Frame", {Size=UDim2.new(1,0,0,76), BackgroundColor3=C.panel, BackgroundTransparency=.06, BorderSizePixel=0}, panel)
icon(top, "✦", UDim2.fromOffset(15,19), C.pink).ZIndex=3
local title = label(top, "TEFECİ FRUİT | BF V1", 13, C.white, Enum.Font.GothamBlack)
title.Position, title.Size = UDim2.fromOffset(55,12), UDim2.fromOffset(270,25)
local sub = label(top, "FIRST SEA  /  LIVE SPAWN RADAR", 8, C.muted, Enum.Font.GothamBold)
sub.Position, sub.Size = UDim2.fromOffset(56,40), UDim2.fromOffset(260,16)
local close = button(top, "×", UDim2.new(1,-45,0,17), UDim2.fromOffset(29,29), C.card2)
close.TextSize = 20
close.MouseButton1Click:Connect(function()
    tween(panel, .22, {BackgroundTransparency=1, Position=UDim2.fromScale(.5,.54)})
    tween(scale,.22,{Scale=.88})
    task.wait(.23)
    gui:Destroy()
end)

local nav = make("Frame", {Position=UDim2.fromOffset(13,86), Size=UDim2.new(1,-26,0,40), BackgroundColor3=C.panel, BackgroundTransparency=.04, BorderSizePixel=0}, panel)
corner(nav, 11)
local pages = {}
local currentPage = "FINDER"
local content = make("Frame", {Position=UDim2.fromOffset(13,136), Size=UDim2.new(1,-26,1,-149), BackgroundTransparency=1}, panel)
local function newPage(name)
    local p = make("ScrollingFrame", {Name=name, Size=UDim2.fromScale(1,1), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=2, ScrollBarImageColor3=C.purple, CanvasSize=UDim2.new(0,0,0,0), Visible=false}, content)
    make("UIListLayout", {Padding=UDim.new(0,10), SortOrder=Enum.SortOrder.LayoutOrder}, p)
    make("UIPadding", {PaddingBottom=UDim.new(0,8)}, p)
    pages[name] = p
    return p
end
local finder = newPage("FINDER")
local storage = newPage("STORAGE")
local settings = newPage("FILTERS")
local liveFeed = newPage("LIVE FEED")
local appearance = newPage("APPEARANCE")
local navButtons = {}
local function showPage(name)
    currentPage = name
    for n,p in pairs(pages) do p.Visible = (n==name) end
    for n,b in pairs(navButtons) do
        tween(b,.16,{BackgroundColor3=n==name and C.purple or C.card})
    end
end
for i,name in ipairs({"FINDER","STORAGE","FILTERS","LIVE FEED","LOOKS"}) do
    local b = button(nav, name, UDim2.new((i-1)/5,2,0,4), UDim2.new(1/5,-4,1,-8), C.card)
    b.TextSize = 8
    navButtons[name]=b
    b.MouseButton1Click:Connect(function() showPage(name) end)
end

local function section(parent, titleText, desc)
    local wrap = make("Frame", {Size=UDim2.new(1,-2,0,52), BackgroundTransparency=1}, parent)
    local t = label(wrap,titleText,13,C.white,Enum.Font.GothamBold)
    t.Size=UDim2.new(1,0,0,22)
    local d = label(wrap,desc or "",9,C.muted)
    d.Position=UDim2.fromOffset(0,24); d.Size=UDim2.new(1,0,0,18)
    return wrap
end
local function textBox(parent, placeholder, height)
    local box = make("TextBox", {Size=UDim2.new(1,-2,0,height or 42), BackgroundColor3=C.card, BorderSizePixel=0, Text="", PlaceholderText=placeholder, PlaceholderColor3=C.muted, TextColor3=C.white, TextSize=11, Font=Enum.Font.Gotham, ClearTextOnFocus=false, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Center}, parent)
    corner(box,10)
    make("UIPadding",{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,10)},box)
    return box
end
local function action(parent, text, color)
    local b=button(parent,text,UDim2.new(),UDim2.new(1,-2,0,39),color or C.purple)
    b.LayoutOrder=99
    return b
end

-- FINDER PAGE
section(finder,"Alert scanner","Paste a notifier alert. Matching is local and manual.")
local alertBox=textBox(finder,"Fruit=Kitsune | Rarity=Mythical | Sea=First | ServerId=...",68)
alertBox.TextWrapped=true
alertBox.TextYAlignment=Enum.TextYAlignment.Top
local serverBox=textBox(finder,"Server instance ID (optional if in alert)",38)
local resultCard=make("Frame",{Size=UDim2.new(1,-2,0,88),BackgroundColor3=C.panel,BorderSizePixel=0},finder)
corner(resultCard,12); stroke(resultCard,C.purple,1,.55)
icon(resultCard,"⌕",UDim2.fromOffset(11,12),C.blue)
local resultTitle=label(resultCard,"READY TO SCAN",11,C.white,Enum.Font.GothamBold)
resultTitle.Position=UDim2.fromOffset(51,10); resultTitle.Size=UDim2.new(1,-62,0,20)
local resultText=label(resultCard,"Waiting for a pasted alert.",9,C.muted)
resultText.Position=UDim2.fromOffset(51,34); resultText.Size=UDim2.new(1,-62,0,42); resultText.TextWrapped=true; resultText.TextYAlignment=Enum.TextYAlignment.Top
local validate=action(finder,"SCAN + APPLY RARITY FILTER")
local copy=action(finder,"COPY MANUAL SERVER LINK",C.card2)
local joinUrl=nil
local lastMatch=nil
local function field(text,key)
    local pattern=key:gsub("([^%w])","%%%1")
    local value=text:match(pattern.."%s*[:=]%s*([^|,\n]+)")
    return value and value:gsub("^%s+",""):gsub("%s+$","") or nil
end
local function validJobId(value)
    return type(value)=="string" and #value==36 and value:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") ~= nil
end
local function setResult(ok,heading,message,color)
    resultTitle.Text=heading
    resultText.Text=message
    resultTitle.TextColor3=color
    resultText.TextColor3=C.muted
    tween(resultCard,.18,{BackgroundColor3=ok and Color3.fromRGB(22,35,34) or C.panel})
end
local function scanAlert()
    local raw=alertBox.Text
    local fruit=field(raw,"Fruit")
    local rarity=field(raw,"Rarity")
    local sea=field(raw,"Sea")
    local id=serverBox.Text:gsub("^%s+",""):gsub("%s+$","")
    if id=="" then id=field(raw,"ServerId") or field(raw,"Server ID") or "" end
    if not fruit or not rarity or not sea or id=="" then
        joinUrl=nil; setResult(false,"INCOMPLETE ALERT","Required: Fruit, Rarity, Sea and full JobId.",C.gold); return
    end
    local rank=rarity:lower()
    if (rank=="legendary" and not _G.OPFF_Legendary) or (rank=="mythical" and not _G.OPFF_Mythical) then
        joinUrl=nil; setResult(false,"FILTERED OUT",rarity.." filter is disabled in Filters.",C.gold); return
    end
    if rank~="legendary" and rank~="mythical" then
        joinUrl=nil; setResult(false,"RARITY NOT TRACKED","Only Legendary and Mythical alerts are accepted.",C.red); return
    end
    if sea:lower()~="first" and sea:lower()~="first sea" then
        joinUrl=nil; setResult(false,"WRONG SEA","This companion is configured for First Sea only.",C.red); return
    end
    if not validJobId(id) then
        joinUrl=nil; setResult(false,"INVALID JOBID","A full 36-character Roblox JobId is required. Short display IDs are rejected.",C.red); return
    end
    joinUrl="https://www.roblox.com/games/start?placeId=2753915549&gameInstanceId="..id
    lastMatch={fruit=fruit,rarity=rarity,sea="First Sea",id=id,stored=false}
    setResult(true,"MATCH FOUND  •  "..rank:upper(),fruit.." / "..rarity.." / First Sea. Server link is ready for manual opening.",C.green)
end
validate.MouseButton1Click:Connect(scanAlert)
copy.MouseButton1Click:Connect(function()
    if not joinUrl then setResult(false,"NO VALID LINK","Scan a matching alert first.",C.gold); return end
    if typeof(setclipboard)=="function" then
        setclipboard(joinUrl); setResult(true,"LINK COPIED","Open the Roblox server link manually.",C.green)
    else
        setResult(false,"CLIPBOARD UNAVAILABLE","Your executor does not expose setclipboard.",C.gold)
    end
end)

-- LIVE FEED PAGE: connects only to the user's own read-only Discord bridge.
section(liveFeed,"Discord spawn feed","Private relay • First Sea • Legendary / Mythical • Full JobId")
local feedUrlBox=textBox(liveFeed,"https://YOUR-HOST/api/latest?token=YOUR_SECRET",46)
local feedStatus=label(liveFeed,"DISCONNECTED  •  Add your private HTTPS feed URL.",9,C.muted)
feedStatus.Size=UDim2.new(1,-2,0,34)
feedStatus.TextWrapped=true
feedStatus.TextYAlignment=Enum.TextYAlignment.Top
local connectFeed=action(liveFeed,"CONNECT LIVE FEED",C.purple)
local disconnectFeed=action(liveFeed,"DISCONNECT FEED",C.card2)
local feedEnabled=false
local feedUrl=""
local lastFeedAlertId=nil
local function updateFeedStatus(message,color)
    feedStatus.Text=message
    feedStatus.TextColor3=color or C.muted
end

-- Animated bottom-right toast for newly received fruit-spawn alerts.
local activeToast=nil
local toastSequence=0
local function showFruitToast(alert)
    toastSequence=toastSequence+1
    local sequence=toastSequence
    if activeToast then activeToast:Destroy() activeToast=nil end

    local toast=make("Frame",{
        Name="FruitSpawnToast", AnchorPoint=Vector2.new(1,1),
        Position=UDim2.new(1,330,1,-16), Size=UDim2.fromOffset(316,96),
        BackgroundColor3=C.panel, BackgroundTransparency=.04,
        BorderSizePixel=0, ZIndex=5
    },gui)
    activeToast=toast
    corner(toast,15)
    stroke(toast,C.pink,1.4,.08)

    local accent=make("Frame",{
        Position=UDim2.fromOffset(0,12), Size=UDim2.fromOffset(3,72),
        BackgroundColor3=C.pink, BorderSizePixel=0, ZIndex=6
    },toast)
    corner(accent,3)

    local kicker=label(toast,"NEW FRUIT SPAWN",8,C.pink,Enum.Font.GothamBlack)
    kicker.Position=UDim2.fromOffset(13,10)
    kicker.Size=UDim2.fromOffset(190,15)
    kicker.ZIndex=6

    local fruitName=label(toast,tostring(alert.fruit or "Unknown Fruit"),14,C.white,Enum.Font.GothamBlack)
    fruitName.Position=UDim2.fromOffset(13,29)
    fruitName.Size=UDim2.fromOffset(202,22)
    fruitName.ZIndex=6

    local details=label(toast,tostring(alert.rarity or "Unknown").."  •  "..tostring(alert.location or "Unknown island"),8,C.muted)
    details.Position=UDim2.fromOffset(13,55)
    details.Size=UDim2.fromOffset(205,17)
    details.TextTruncate=Enum.TextTruncate.AtEnd
    details.ZIndex=6

    local picture=make("ImageLabel",{
        Name="FruitNotificationImage", AnchorPoint=Vector2.new(1,.5),
        Position=UDim2.new(1,-10,.5,0), Size=UDim2.fromOffset(76,76),
        BackgroundColor3=C.card, BorderSizePixel=0,
        Image="rbxassetid://6368131849", ScaleType=Enum.ScaleType.Crop, ZIndex=6
    },toast)
    corner(picture,11)
    stroke(picture,C.pink,1,.25)

    tween(toast,.38,{Position=UDim2.new(1,-14,1,-18)},Enum.EasingStyle.Back)
    task.delay(5.5,function()
        if sequence==toastSequence and toast.Parent then
            tween(toast,.28,{Position=UDim2.new(1,330,1,-18)},Enum.EasingStyle.Quint)
            task.wait(.3)
            if sequence==toastSequence and toast.Parent then toast:Destroy() end
            if activeToast==toast then activeToast=nil end
        end
    end)
end
connectFeed.MouseButton1Click:Connect(function()
    local candidate=feedUrlBox.Text:gsub("^%s+",""):gsub("%s+$","")
    if not candidate:match("^https://") or not candidate:find("/api/latest",1,true) then
        updateFeedStatus("INVALID URL  •  Use your HTTPS /api/latest?token=... endpoint.",C.red)
        return
    end
    feedUrl=candidate
    feedEnabled=true
    updateFeedStatus("CONNECTING  •  Checking your private Discord relay...",C.gold)
end)
disconnectFeed.MouseButton1Click:Connect(function()
    feedEnabled=false
    feedUrl=""
    updateFeedStatus("DISCONNECTED  •  Feed polling stopped.",C.muted)
end)
task.spawn(function()
    while gui.Parent do
        if feedEnabled and feedUrl~="" then
            local requestOk,response=pcall(function() return game:HttpGet(feedUrl) end)
            if requestOk and type(response)=="string" then
                local decodeOk,payload=pcall(function() return HttpService:JSONDecode(response) end)
                if decodeOk and type(payload)=="table" and payload.ok==true then
                    local alert=payload.alert
                    if type(alert)=="table" and alert.id and tostring(alert.id)~=lastFeedAlertId then
                        lastFeedAlertId=tostring(alert.id)
                        local age=tonumber(alert.age_seconds) or 999999
                        local valid=alert.sea=="First Sea"
                            and (alert.rarity=="Legendary" or alert.rarity=="Mythical")
                            and validJobId(alert.job_id)
                            and age>=0 and age<=1200
                            and type(alert.fruit)=="string" and alert.fruit~=""
                        if valid then
                            alertBox.Text="Fruit="..alert.fruit.." | Rarity="..alert.rarity.." | Sea=First Sea"
                            serverBox.Text=alert.job_id
                            scanAlert()
                            if joinUrl then
                                updateFeedStatus("LIVE MATCH  •  "..alert.fruit.." / "..alert.rarity.." / "..tostring(alert.location or "Unknown island"),C.green)
                                showFruitToast(alert)
                            else
                                updateFeedStatus("ALERT FILTERED  •  Check your rarity toggles or alert format.",C.gold)
                            end
                        else
                            updateFeedStatus("ALERT REJECTED  •  Sea, rarity, age or full JobId did not pass validation.",C.red)
                        end
                    elseif alert==nil then
                        updateFeedStatus("CONNECTED  •  No fresh matching fruit-spawn alert yet.",C.green)
                    else
                        updateFeedStatus("CONNECTED  •  Waiting for a new matching spawn alert.",C.green)
                    end
                else
                    updateFeedStatus("FEED ERROR  •  Invalid JSON or unauthorized endpoint.",C.red)
                end
            else
                updateFeedStatus("CONNECTION ERROR  •  Check HTTPS URL, token and host.",C.red)
            end
        end
        task.wait(15)
    end
end)

-- STORAGE PAGE: session-only watchlist; user confirms storage manually.
section(storage,"Fruit storage tracker","Session watchlist — no inventory changes are made.")
local storageInfo=make("Frame",{Size=UDim2.new(1,-2,0,64),BackgroundColor3=C.panel,BorderSizePixel=0},storage)
corner(storageInfo,11)
local storageCount=label(storageInfo,"0",22,C.green,Enum.Font.GothamBlack)
storageCount.Position=UDim2.fromOffset(13,7); storageCount.Size=UDim2.fromOffset(55,28)
local storageDesc=label(storageInfo,"MANUALLY CONFIRMED AS STORED",8,C.muted,Enum.Font.GothamBold)
storageDesc.Position=UDim2.fromOffset(72,12); storageDesc.Size=UDim2.new(1,-80,0,22)
local storageList=make("Frame",{Size=UDim2.new(1,-2,0,8),BackgroundTransparency=1},storage)
local storageLayout=make("UIListLayout",{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder},storageList)
local storageEntries={}
local function refreshStorage()
    for _,child in ipairs(storageList:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
    local count=0
    for _,entry in ipairs(storageEntries) do
        if entry.stored then
            count=count+1
            local row=make("Frame",{Size=UDim2.new(1,0,0,48),BackgroundColor3=C.card,BorderSizePixel=0},storageList)
            corner(row,9)
            label(row,entry.fruit,11,C.white,Enum.Font.GothamBold).Position=UDim2.fromOffset(11,5)
            local meta=label(row,entry.rarity.."  •  "..entry.sea,8,C.muted)
            meta.Position=UDim2.fromOffset(11,25); meta.Size=UDim2.new(1,-20,0,15)
        end
    end
    storageCount.Text=tostring(count)
    storageList.Size=UDim2.new(1,-2,0,math.max(8,count*55))
    storage.CanvasSize=UDim2.new(0,0,0,130+count*55)
end
local markStored=action(storage,"MARK LATEST MATCH AS STORED",C.green)
markStored.TextColor3=Color3.fromRGB(12,20,18)
markStored.MouseButton1Click:Connect(function()
    if not lastMatch then setResult(false,"NO MATCH","Scan a fruit alert before confirming storage.",C.gold); return end
    if not lastMatch.stored then
        lastMatch.stored=true
        table.insert(storageEntries,lastMatch)
        refreshStorage()
    end
    markStored.Text="LATEST MATCH CONFIRMED"
end)
local clearStorage=action(storage,"CLEAR SESSION WATCHLIST",C.card2)
clearStorage.MouseButton1Click:Connect(function()
    table.clear(storageEntries)
    if lastMatch then lastMatch.stored=false end
    markStored.Text="MARK LATEST MATCH AS STORED"
    refreshStorage()
end)

-- FILTERS PAGE
section(settings,"Rarity filters","Choose which alert rarities the scanner accepts.")
_G.OPFF_Legendary=true
_G.OPFF_Mythical=true
local function filterRow(name,desc,initial,tint,callback)
    local row=make("Frame",{Size=UDim2.new(1,-2,0,66),BackgroundColor3=C.card,BorderSizePixel=0},settings)
    corner(row,11); stroke(row,tint,1,.72)
    local dot=make("Frame",{Position=UDim2.fromOffset(13,19),Size=UDim2.fromOffset(27,27),BackgroundColor3=tint,BorderSizePixel=0},row)
    corner(dot,9)
    label(dot,"✦",14,C.bg,Enum.Font.GothamBlack).Size=UDim2.fromScale(1,1)
    local t=label(row,name,12,C.white,Enum.Font.GothamBold)
    t.Position=UDim2.fromOffset(51,10); t.Size=UDim2.fromOffset(170,20)
    local d=label(row,desc,8,C.muted)
    d.Position=UDim2.fromOffset(51,33); d.Size=UDim2.fromOffset(190,17)
    local toggle=button(row,initial and "ON" or "OFF",UDim2.new(1,-65,.5,-15),UDim2.fromOffset(52,30),initial and tint or C.card2)
    local enabled=initial
    toggle.MouseButton1Click:Connect(function()
        enabled=not enabled
        toggle.Text=enabled and "ON" or "OFF"
        tween(toggle,.18,{BackgroundColor3=enabled and tint or C.card2})
        callback(enabled)
    end)
end
filterRow("LEGENDARY","High-tier fruit alerts",true,C.gold,function(v) _G.OPFF_Legendary=v end)
filterRow("MYTHICAL","Ultra-rare fruit alerts",true,C.pink,function(v) _G.OPFF_Mythical=v end)
-- LOOKS PAGE: selectable background artwork from the supplied asset IDs.
section(appearance,"BACKGROUND COLLECTION","Choose the wallpaper shown behind the interface.")
local currentThemeLabel=label(appearance,"ACTIVE THEME  •  PINK",9,C.pink,Enum.Font.GothamBold)
currentThemeLabel.Size=UDim2.new(1,-2,0,22)
local themes={
    {name="PINK",id="1367762188",tint=C.pink},
    {name="HALLOWEEN",id="84734368934173",tint=C.gold},
    {name="SNOW",id="7225303800",tint=C.blue}
}
local function applyTheme(theme)
    wallpaper.Image="rbxassetid://"..theme.id
    currentThemeLabel.Text="ACTIVE THEME  •  "..theme.name
    currentThemeLabel.TextColor3=theme.tint
    tween(edge,.2,{Color=theme.tint})
end
for _,theme in ipairs(themes) do
    local row=make("Frame",{
        Size=UDim2.new(1,-2,0,66),BackgroundColor3=C.card,
        BackgroundTransparency=.08,BorderSizePixel=0
    },appearance)
    corner(row,12)
    stroke(row,theme.tint,.9,.65)
    local preview=make("ImageLabel",{
        Position=UDim2.fromOffset(8,7),Size=UDim2.fromOffset(52,52),
        BackgroundColor3=C.panel,BorderSizePixel=0,
        Image="rbxassetid://"..theme.id,ScaleType=Enum.ScaleType.Crop
    },row)
    corner(preview,9)
    local name=label(row,theme.name,11,C.white,Enum.Font.GothamBlack)
    name.Position=UDim2.fromOffset(70,8)
    name.Size=UDim2.fromOffset(130,20)
    local asset=label(row,"ASSET  "..theme.id,8,C.muted)
    asset.Position=UDim2.fromOffset(70,31)
    asset.Size=UDim2.fromOffset(130,16)
    local choose=button(row,"APPLY",UDim2.new(1,-76,.5,-15),UDim2.fromOffset(66,30),theme.tint)
    choose.MouseButton1Click:Connect(function()
        applyTheme(theme)
    end)
end
local themeHint=make("Frame",{Size=UDim2.new(1,-2,0,54),BackgroundColor3=C.panel,BorderSizePixel=0},appearance)
corner(themeHint,10)
local themeHintText=label(themeHint,"Backgrounds are loaded from the Roblox asset IDs you supplied. If an asset is private, moderated, or not an image, Roblox may show a blank preview.",8,C.muted)
themeHintText.Position=UDim2.fromOffset(11,7)
themeHintText.Size=UDim2.new(1,-22,1,-14)
themeHintText.TextWrapped=true
themeHintText.TextYAlignment=Enum.TextYAlignment.Top
applyTheme(themes[1])

local note=make("Frame",{Size=UDim2.new(1,-2,0,75),BackgroundColor3=C.panel,BorderSizePixel=0},settings)
corner(note,10)
local noteText=label(note,"STORAGE NOTE\nThis tool cannot access or change your Blox Fruits inventory. Use the tracker to record a storage action you completed yourself.",9,C.muted)
noteText.Position=UDim2.fromOffset(12,8); noteText.Size=UDim2.new(1,-24,1,-16); noteText.TextWrapped=true; noteText.TextYAlignment=Enum.TextYAlignment.Top

-- Keep scroll areas sized to their UIListLayouts.
for _,page in pairs(pages) do
    local layout=page:FindFirstChildOfClass("UIListLayout")
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize=UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+12)
    end)
end
showPage("FINDER")
shade.Visible=true
tween(shade,.22,{BackgroundTransparency=.48})
tween(panel,.3,{BackgroundTransparency=0,Position=UDim2.fromScale(.5,.5)})
tween(scale,.32,{Scale=1})
