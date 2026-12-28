-- TEFECİ HUB • BLOX FRUITS AAA+ (Smart Safe Zone + Auto PvP Detect • Silent Aim %100 • Freeze Punish • Anti-Stun • Pro Dash • Kill Aura • Haki/V3/V4 • ESP • Auto Lag • Auto Save/Load)
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer or (Players:GetPropertyChangedSignal("LocalPlayer"):Wait() and Players.LocalPlayer)
local PG = LP and (LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10))
local HUB_TAG = "_TefeciHub_BF_Full_Cleanup"

local function safeCall(fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, res = pcall(fn, ...)
	return ok and res or nil
end

local function safeGetEnv()
	if type(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then return env end
	end
	return _G
end

local env = safeGetEnv()
if type(env[HUB_TAG]) == "function" then pcall(env[HUB_TAG]) end

local function ensureFn(name, fallback)
	if type(env[name]) ~= "function" then env[name] = fallback end
end
ensureFn("hookmetamethod", function(_, _, hookFn) return hookFn end)
ensureFn("newcclosure", function(fn) return fn end)
ensureFn("checkcaller", function() return true end)

-- ============================================================================
-- GÖMÜLÜ TEFECI HUB UI (NO LOADSTRING)
-- ============================================================================
local TefeciUI = {}
TefeciUI.__index = TefeciUI

local Themes = {
	CyberBlue = { Accent = Color3.fromRGB(56, 189, 248), AccentBright = Color3.fromRGB(140, 222, 255), AccentDeep = Color3.fromRGB(18, 106, 166) },
	Crimson = { Accent = Color3.fromRGB(244, 63, 94), AccentBright = Color3.fromRGB(253, 164, 175), AccentDeep = Color3.fromRGB(159, 18, 57) },
	Emerald = { Accent = Color3.fromRGB(52, 211, 153), AccentBright = Color3.fromRGB(167, 243, 208), AccentDeep = Color3.fromRGB(6, 120, 87) },
	Gold = { Accent = Color3.fromRGB(251, 191, 36), AccentBright = Color3.fromRGB(253, 230, 138), AccentDeep = Color3.fromRGB(161, 98, 7) },
	Amethyst = { Accent = Color3.fromRGB(168, 85, 247), AccentBright = Color3.fromRGB(216, 180, 254), AccentDeep = Color3.fromRGB(107, 33, 168) },
}

local Palette = {
	Bg = Color3.fromRGB(15, 19, 30), Panel = Color3.fromRGB(24, 30, 46), Card = Color3.fromRGB(34, 42, 64),
	CardAlt = Color3.fromRGB(45, 55, 82), CardHover = Color3.fromRGB(56, 68, 102), SlotBg = Color3.fromRGB(19, 24, 38),
	Shadow = Color3.fromRGB(6, 8, 13), TopRim = Color3.fromRGB(128, 150, 202), Ink = Color3.fromRGB(4, 5, 7),
	Accent = Themes.CyberBlue.Accent, AccentBright = Themes.CyberBlue.AccentBright, AccentDeep = Themes.CyberBlue.AccentDeep,
	Text = Color3.fromRGB(255, 255, 255), SubText = Color3.fromRGB(208, 219, 238),
	Green = Color3.fromRGB(74, 222, 128), GreenDeep = Color3.fromRGB(26, 124, 68),
	Red = Color3.fromRGB(248, 113, 113), RedDeep = Color3.fromRGB(158, 38, 44),
	Yellow = Color3.fromRGB(250, 204, 21), YellowDeep = Color3.fromRGB(162, 122, 14),
}

local Fonts = { UI = Enum.Font.Arial, Bold = Enum.Font.ArialBold }

local SoundPresets = {
	click = { Id = "rbxassetid://6895079853", Pitch = 1.04, Volume = 0.55 },
	hover = { Id = "rbxassetid://6895079853", Pitch = 1.48, Volume = 0.14 },
	toggle_on = { Id = "rbxassetid://876939830", Pitch = 1.18, Volume = 0.55 },
	toggle_off = { Id = "rbxassetid://876939830", Pitch = 0.88, Volume = 0.50 },
	dropdown = { Id = "rbxassetid://6042053626", Pitch = 1.12, Volume = 0.52 },
	select = { Id = "rbxassetid://6895079853", Pitch = 1.24, Volume = 0.55 },
	notify_ok = { Id = "rbxassetid://4590662766", Pitch = 1.14, Volume = 0.55 },
	notify_warn = { Id = "rbxassetid://4590662766", Pitch = 0.90, Volume = 0.55 },
	notify_err = { Id = "rbxassetid://4590657391", Pitch = 0.96, Volume = 0.60 },
	notify_info = { Id = "rbxassetid://4590662766", Pitch = 1.04, Volume = 0.50 },
}

local IconRegistry = {
	anchor = 10709761530, backpack = 10709769841, bell = 10709811706, compass = 10709811445,
	crown = 10709818626, info = 10723415903, minus = 10734896206, palette = 10734910430,
	scan = 10734942565, search = 10734943674, settings = 10734950309, shield = 10734951847,
	sword = 10734975486, swords = 10734975692, terminal = 10747361993, volume2 = 10747375679,
	volumex = 10747375880, x = 10747384394, zap = 10747384847, alerttriangle = 10709753149,
}
local IconAliases = { logo = "crown", hub = "crown", tefeci = "crown", radar = "scan" }

local function resolveIcon(iconNameOrAsset)
	if type(iconNameOrAsset) == "number" then return "rbxassetid://" .. tostring(iconNameOrAsset) end
	if typeof(iconNameOrAsset) == "string" then
		if string.match(iconNameOrAsset, "^rbxassetid://") or string.match(iconNameOrAsset, "^http") then return iconNameOrAsset end
		if string.match(iconNameOrAsset, "^%d+$") then return "rbxassetid://" .. iconNameOrAsset end
		local key = string.gsub(string.lower(iconNameOrAsset), "[%s_%-%.%/&]+", "")
		local id = IconRegistry[key] or (IconAliases[key] and IconRegistry[IconAliases[key]])
		if id then return "rbxassetid://" .. tostring(id) end
	end
	return "rbxassetid://" .. tostring(IconRegistry.compass)
end

local function safeUIParent()
	if type(gethui) == "function" then local h = safeCall(gethui); if h then return h end end
	local okC = pcall(function() local f = Instance.new("Folder"); f.Name = "_TEFECI_UI_Check"; f.Parent = CoreGui; f:Destroy() end)
	return okC and CoreGui or PG
end

local function addInkStroke(target, thickness)
	local st = Instance.new("UIStroke"); st.Color = Palette.Ink; st.Thickness = thickness or 2
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.LineJoinMode = Enum.LineJoinMode.Round; st.Parent = target
	return st
end

local function addTopHighlight(card, zIdx, insetX)
	local rim = Instance.new("Frame"); rim.Name = "CartoonRim"; rim.Size = UDim2.new(1, -(insetX or 16), 0, 1)
	rim.Position = UDim2.new(0, math.floor((insetX or 16) * 0.5), 0, 1); rim.BackgroundColor3 = Palette.TopRim
	rim.BackgroundTransparency = 0.44; rim.BorderSizePixel = 0; rim.ZIndex = zIdx or 60; rim.Parent = card
	return rim
end

local function addCardShadow(card, cornerRadius, zIdx)
	local sh = Instance.new("Frame"); sh.Name = "CardShadow"; sh.Size = UDim2.new(1, 0, 1, 3); sh.Position = UDim2.new(0, 0, 0, 2)
	sh.BackgroundColor3 = Palette.Shadow; sh.BackgroundTransparency = 0.40; sh.BorderSizePixel = 0
	sh.ZIndex = math.max((zIdx or 60) - 1, 1); sh.Parent = card; Instance.new("UICorner", sh).CornerRadius = UDim.new(0, cornerRadius or 9)
	return sh
end

local function addSubtleGradient(target, rotation, topBoost, bottomShade)
	local grad = Instance.new("UIGradient"); grad.Rotation = rotation or 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.0, Color3.fromRGB(topBoost or 255, topBoost or 255, topBoost or 255)),
		ColorSequenceKeypoint.new(1.0, Color3.fromRGB(bottomShade or 218, bottomShade or 224, bottomShade or 236)),
	}); grad.Parent = target
	return grad
end

local function createIconSlot(parentGuiObj, iconName, slotPx, posUDim2, color3, bgColor, zIdx)
	local px = slotPx or 24; local half = math.floor(px * 0.5); local baseZ = zIdx or (parentGuiObj.ZIndex or 60)
	local slot = Instance.new("Frame"); slot.Name = "IconSlot"; slot.Size = UDim2.new(0, px, 0, px); slot.AnchorPoint = Vector2.new(0.5, 0.5)
	slot.Position = UDim2.new(posUDim2.X.Scale, posUDim2.X.Offset + half, posUDim2.Y.Scale, posUDim2.Y.Offset + half)
	slot.BackgroundColor3 = bgColor or Palette.SlotBg; slot.BorderSizePixel = 0; slot.ClipsDescendants = true; slot.ZIndex = baseZ; slot.Parent = parentGuiObj
	Instance.new("UICorner", slot).CornerRadius = UDim.new(0, 6); addInkStroke(slot, 1.5)
	local slotScale = Instance.new("UIScale"); slotScale.Scale = 1; slotScale.Parent = slot
	local iconPx = math.max(px - 10, 11)
	local img = Instance.new("ImageLabel"); img.Name = "CartoonIcon"; img.Size = UDim2.new(0, iconPx, 0, iconPx); img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = UDim2.new(0.5, 0, 0.5, 0); img.BackgroundTransparency = 1; img.BorderSizePixel = 0
	img.Image = resolveIcon(iconName); img.ImageColor3 = color3 or Palette.Text; img.ScaleType = Enum.ScaleType.Fit; img.ZIndex = baseZ; img.Parent = slot
	return slot, img, slotScale
end

local function makeDraggable(handle, target, conns, onClickCallback, onReleaseCallback, onDragMoveCallback)
	local dragging, dragStart, startPos, movedDistance, activeTween = false, nil, nil, 0, nil
	table.insert(conns, handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true; dragStart = input.Position; startPos = target.Position; movedDistance = 0
		end
	end))
	table.insert(conns, UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart; movedDistance = math.max(movedDistance, delta.Magnitude)
			local goal = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			if activeTween then activeTween:Cancel() end
			if target and target.Parent then
				activeTween = TweenService:Create(target, TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = goal })
				activeTween:Play()
			end
			if type(onDragMoveCallback) == "function" then pcall(onDragMoveCallback) end
		end
	end))
	table.insert(conns, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if dragging then
				dragging = false
				if movedDistance < 6 and type(onClickCallback) == "function" then pcall(onClickCallback)
				elseif type(onReleaseCallback) == "function" then pcall(onReleaseCallback) end
			end
		end
	end))
end

local function toneColor(tone)
	if tone == "ok" or tone == "green" then return Palette.Green
	elseif tone == "err" or tone == "red" then return Palette.Red
	elseif tone == "warn" or tone == "yellow" then return Palette.Yellow end
	return Palette.Accent
end

local function toneFill(tone)
	if tone == "ok" or tone == "green" then return Palette.GreenDeep
	elseif tone == "err" or tone == "red" then return Palette.RedDeep
	elseif tone == "warn" or tone == "yellow" then return Palette.YellowDeep end
	return Palette.AccentDeep
end

function TefeciUI:CreateWindow(opts)
	opts = type(opts) == "table" and opts or {}
	local winTitle = tostring(opts.Title or "TEFECI HUB")
	local winSub = tostring(opts.Subtitle or "Cartoon AAA • Blox Fruits")
	local baseW, baseH = tonumber(opts.Width) or 650, tonumber(opts.Height) or 420
	local soundEnabled, hoverSoundEnabled = opts.Sound ~= false, opts.HoverSound ~= false
	local toggleKeyCode = Enum.KeyCode[tostring(opts.ToggleKey or "RightShift")] or Enum.KeyCode.RightShift
	local onFpsSample = type(opts.OnFpsSample) == "function" and opts.OnFpsSample or nil

	local parentGui = safeUIParent()
	local old = parentGui and parentGui:FindFirstChild("TEFECI_UI_Root")
	local prevMainPos, prevLeftPos = nil, nil
	if old then
		local oldMain = old:FindFirstChild("MainWindow"); if oldMain and oldMain:IsA("Frame") then prevMainPos = oldMain.Position end
		local oldLeft = old:FindFirstChild("DraggableLeftHubButton"); if oldLeft and oldLeft:IsA("GuiObject") then prevLeftPos = oldLeft.Position end
		pcall(function() old:Destroy() end)
	end

	local sg = Instance.new("ScreenGui")
	sg.Name = "TEFECI_UI_Root"; sg.ResetOnSpawn = false; sg.DisplayOrder = 1000
	sg.IgnoreGuiInset = true; sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; sg.Parent = parentGui

	local conns, tweens, animatedBorders = {}, {}, {}
	local destroyed, isOpen, closeAllDropdowns = false, true, nil
	local soundFolder = Instance.new("Folder"); soundFolder.Name = "CartoonSFX"; soundFolder.Parent = sg
	local soundCache = {}
	local lastHoverSfx = 0

	local function playSound(presetName)
		if destroyed or not soundEnabled then return end
		if presetName == "hover" then
			if not hoverSoundEnabled then return end
			local now = os.clock(); if now - lastHoverSfx < 0.06 then return end; lastHoverSfx = now
		end
		local preset = SoundPresets[presetName] or SoundPresets.click
		local snd = soundCache[presetName]
		if not snd or not snd.Parent then
			snd = Instance.new("Sound"); snd.Name = "SFX_" .. tostring(presetName); snd.SoundId = preset.Id; snd.Parent = soundFolder; soundCache[presetName] = snd
		end
		snd.PlaybackSpeed = (preset.Pitch or 1.05) + (math.random(-2, 2) * 0.01); snd.Volume = math.clamp(preset.Volume or 0.52, 0, 2)
		pcall(function() if type(SoundService.PlayLocalSound) == "function" then SoundService:PlayLocalSound(snd) else snd.TimePosition = 0; snd:Play() end end)
	end

	local function addAnimatedBorder(target, cornerRadius, colorA, colorB, speed, zIdx)
		local rimFrame = Instance.new("Frame"); rimFrame.Name = "AnimatedCartoonBorder"; rimFrame.Size = UDim2.new(1, -2, 1, -2); rimFrame.Position = UDim2.new(0, 1, 0, 1)
		rimFrame.BackgroundTransparency = 1; rimFrame.BorderSizePixel = 0; rimFrame.ZIndex = zIdx or ((target.ZIndex or 50) + 1); rimFrame.Parent = target
		Instance.new("UICorner", rimFrame).CornerRadius = UDim.new(0, math.max((cornerRadius or 10) - 1, 2))
		local st = Instance.new("UIStroke"); st.Color = Color3.new(1, 1, 1); st.Thickness = 1.6; st.Transparency = 0.16
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.LineJoinMode = Enum.LineJoinMode.Round; st.Parent = rimFrame
		local c1, c2 = colorA or Palette.AccentBright, colorB or Palette.AccentDeep
		local grad = Instance.new("UIGradient")
		grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0.0, c1), ColorSequenceKeypoint.new(0.35, Palette.Text), ColorSequenceKeypoint.new(0.65, c2), ColorSequenceKeypoint.new(1.0, c1) })
		grad.Rotation = 0; grad.Parent = st
		local entry = { Gradient = grad, Stroke = st, Frame = rimFrame, Speed = tonumber(speed) or 95, Active = true }
		table.insert(animatedBorders, entry); return entry
	end

	local function setAnimatedBorderColors(entry, c1, c2)
		if entry and entry.Gradient and entry.Gradient.Parent then
			entry.Gradient.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0.0, c1), ColorSequenceKeypoint.new(0.35, Palette.Text), ColorSequenceKeypoint.new(0.65, c2), ColorSequenceKeypoint.new(1.0, c1) })
		end
	end

	local function anim(obj, info, props)
		if destroyed or not obj or not obj.Parent then return nil end
		local tw = TweenService:Create(obj, info, props); table.insert(tweens, tw)
		tw.Completed:Once(function() local idx = table.find(tweens, tw); if idx then table.remove(tweens, idx) end end)
		tw:Play(); return tw
	end

	local function bindHover(obj, normalColor, hoverColor, slotScale, withHoverTick)
		table.insert(conns, obj.MouseEnter:Connect(function()
			if withHoverTick then playSound("hover") end
			anim(obj, TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = hoverColor })
			if slotScale then anim(slotScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.08 }) end
		end))
		table.insert(conns, obj.MouseLeave:Connect(function()
			anim(obj, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = normalColor })
			if slotScale then anim(slotScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }) end
		end))
	end

	local notifBox = Instance.new("Frame"); notifBox.Name = "NotifStack"; notifBox.Size = UDim2.new(0, 315, 1, -28); notifBox.BackgroundTransparency = 1
	notifBox.AnchorPoint = Vector2.new(1, 1); notifBox.Position = UDim2.new(1, -14, 1, -14); notifBox.ZIndex = 700; notifBox.Parent = sg
	local notifLayout = Instance.new("UIListLayout"); notifLayout.Padding = UDim.new(0, 8); notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom; notifLayout.SortOrder = Enum.SortOrder.LayoutOrder; notifLayout.Parent = notifBox

	local leftBtn = Instance.new("TextButton"); leftBtn.Name = "DraggableLeftHubButton"; leftBtn.Size = UDim2.new(0, 198, 0, 38)
	leftBtn.Position = prevLeftPos or UDim2.new(0, 14, 0.5, -19); leftBtn.BackgroundColor3 = Palette.AccentDeep; leftBtn.BorderSizePixel = 0
	leftBtn.Text = ""; leftBtn.AutoButtonColor = false; leftBtn.Visible = true; leftBtn.ZIndex = 120; leftBtn.Parent = sg
	Instance.new("UICorner", leftBtn).CornerRadius = UDim.new(0, 10); addInkStroke(leftBtn, 2.2); addTopHighlight(leftBtn, 121, 18); addSubtleGradient(leftBtn, 90, 255, 205)
	local leftBtnBorder = addAnimatedBorder(leftBtn, 10, Palette.AccentBright, Palette.Green, 110, 122)
	createIconSlot(leftBtn, "logo", 24, UDim2.new(0, 8, 0.5, -12), Palette.AccentBright, Palette.SlotBg, 121)

	local leftBtnLbl = Instance.new("TextLabel"); leftBtnLbl.Size = UDim2.new(1, -46, 1, 0); leftBtnLbl.Position = UDim2.new(0, 40, 0, 0); leftBtnLbl.BackgroundTransparency = 1
	leftBtnLbl.Font = Fonts.Bold; leftBtnLbl.TextSize = 11; leftBtnLbl.TextXAlignment = Enum.TextXAlignment.Left
	leftBtnLbl.Text = "TEFECI HUB  • OPEN"; leftBtnLbl.TextColor3 = Palette.Text; leftBtnLbl.ZIndex = 121; leftBtnLbl.Parent = leftBtn

	local function snapLeftButton()
		if destroyed or not leftBtn or not leftBtn.Parent or not leftBtn.Visible then return end
		local cam = Workspace.CurrentCamera; local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local btnW, btnH = math.max(leftBtn.AbsoluteSize.X, 198), math.max(leftBtn.AbsoluteSize.Y, 38)
		local snapX = (leftBtn.AbsolutePosition.X + btnW * 0.5 <= vp.X * 0.5) and 14 or math.max(14, vp.X - btnW - 14)
		local clampedY = math.clamp(leftBtn.AbsolutePosition.Y, 14, math.max(14, vp.Y - btnH - 14))
		anim(leftBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0, snapX, 0, clampedY) })
	end

	local main = Instance.new("Frame"); main.Name = "MainWindow"; main.Size = UDim2.new(0, baseW, 0, baseH); main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = prevMainPos or UDim2.new(0.5, 0, 0.5, 0); main.BackgroundColor3 = Palette.Bg; main.BorderSizePixel = 0; main.ClipsDescendants = true
	main.Visible = true; main.ZIndex = 50; main.Parent = sg; Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14); addInkStroke(main, 2.6)
	local mainBorder = addAnimatedBorder(main, 14, Palette.AccentBright, Palette.AccentDeep, 65, 52)

	local mainScale = Instance.new("UIScale"); mainScale.Scale = 1; mainScale.Parent = main
	local function recalcScale()
		if destroyed then return end
		local cam = Workspace.CurrentCamera; local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local fit = math.clamp(math.min((vp.X - 24) / baseW, (vp.Y - 24) / baseH, 1.05), 0.56, 1.05)
		mainScale:SetAttribute("Fit", fit); if isOpen and main.Visible then mainScale.Scale = fit end; snapLeftButton()
		if type(closeAllDropdowns) == "function" then pcall(closeAllDropdowns) end
	end
	recalcScale()

	local camConn = nil
	local function bindCamera()
		if camConn then camConn:Disconnect(); camConn = nil end
		local cam = Workspace.CurrentCamera; if cam then camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(recalcScale); table.insert(conns, camConn) end
	end
	bindCamera(); table.insert(conns, Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() bindCamera(); recalcScale() end))

	local function setOpen(state)
		if destroyed then return end
		if type(closeAllDropdowns) == "function" then pcall(closeAllDropdowns) end
		isOpen = state; leftBtnLbl.Text = "TEFECI HUB  " .. (isOpen and "• OPEN" or "• CLOSED")
		local fit = mainScale:GetAttribute("Fit") or 1; local curPos = main.Position
		if isOpen then
			main.Visible = true; mainScale.Scale = math.max(fit * 0.86, 0.25)
			anim(mainScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = fit })
			anim(leftBtn, TweenInfo.new(0.16), { BackgroundColor3 = Palette.AccentDeep }); setAnimatedBorderColors(leftBtnBorder, Palette.AccentBright, Palette.Green)
		else
			anim(mainScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = math.max(fit * 0.88, 0.2) })
			local twOut = anim(main, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(curPos.X.Scale, curPos.X.Offset, curPos.Y.Scale, curPos.Y.Offset + 12) })
			anim(leftBtn, TweenInfo.new(0.16), { BackgroundColor3 = Palette.Card }); setAnimatedBorderColors(leftBtnBorder, Palette.Yellow, Palette.Red)
			if twOut then twOut.Completed:Once(function() if not destroyed and not isOpen then main.Visible = false; main.Position = curPos end end)
			else main.Visible = false; main.Position = curPos end
		end
	end

	makeDraggable(leftBtn, leftBtn, conns, function() playSound("click"); setOpen(not isOpen) end, snapLeftButton)
	table.insert(conns, UserInputService.InputBegan:Connect(function(inp, gp)
		if destroyed or gp or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if inp.KeyCode == toggleKeyCode and leftBtn.Visible then playSound("click"); setOpen(not isOpen) end
	end))

	local topBar = Instance.new("Frame"); topBar.Name = "TopBar"; topBar.Size = UDim2.new(1, -16, 0, 46); topBar.Position = UDim2.new(0, 8, 0, 8)
	topBar.BackgroundColor3 = Palette.Panel; topBar.BorderSizePixel = 0; topBar.ZIndex = 55; topBar.Parent = main
	Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10); addInkStroke(topBar, 2.2); addTopHighlight(topBar, 56, 16); addSubtleGradient(topBar, 90, 255, 224)
	createIconSlot(topBar, "logo", 30, UDim2.new(0, 9, 0.5, -15), Palette.AccentBright, Palette.Card, 56)

	local titleLbl = Instance.new("TextLabel"); titleLbl.Size = UDim2.new(1, -296, 0, 20); titleLbl.Position = UDim2.new(0, 48, 0, 6); titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Fonts.Bold; titleLbl.TextSize = 13; titleLbl.TextXAlignment = Enum.TextXAlignment.Left; titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.Text = winTitle; titleLbl.TextColor3 = Palette.Text; titleLbl.ZIndex = 56; titleLbl.Parent = topBar

	local subLbl = Instance.new("TextLabel"); subLbl.Size = UDim2.new(1, -296, 0, 14); subLbl.Position = UDim2.new(0, 48, 0, 25); subLbl.BackgroundTransparency = 1
	subLbl.Font = Fonts.UI; subLbl.TextSize = 10; subLbl.TextXAlignment = Enum.TextXAlignment.Left; subLbl.TextTruncate = Enum.TextTruncate.AtEnd
	subLbl.Text = winSub; subLbl.TextColor3 = Palette.SubText; subLbl.ZIndex = 56; subLbl.Parent = topBar

	local statusPill = Instance.new("TextLabel"); statusPill.Name = "StatusPill"; statusPill.Size = UDim2.new(0, 134, 0, 26); statusPill.Position = UDim2.new(1, -240, 0.5, -13)
	statusPill.BackgroundColor3 = toneFill("ok"); statusPill.BorderSizePixel = 0; statusPill.Font = Fonts.Bold; statusPill.TextSize = 10
	statusPill.Text = "READY • 60 FPS"; statusPill.TextColor3 = Palette.Text; statusPill.ZIndex = 56; statusPill.Parent = topBar
	Instance.new("UICorner", statusPill).CornerRadius = UDim.new(0, 7); addInkStroke(statusPill, 2)
	local pillBorder = addAnimatedBorder(statusPill, 7, Palette.Green, Palette.AccentBright, 120, 57)

	local muteBtn = Instance.new("TextButton"); muteBtn.Size = UDim2.new(0, 26, 0, 26); muteBtn.Position = UDim2.new(1, -100, 0.5, -13)
	muteBtn.BackgroundColor3 = Palette.CardAlt; muteBtn.BorderSizePixel = 0; muteBtn.Text = ""; muteBtn.AutoButtonColor = false; muteBtn.ZIndex = 56; muteBtn.Parent = topBar
	Instance.new("UICorner", muteBtn).CornerRadius = UDim.new(0, 7); addInkStroke(muteBtn, 2); bindHover(muteBtn, Palette.CardAlt, Palette.CardHover, nil, true)
	local muteIcon = Instance.new("ImageLabel"); muteIcon.Size = UDim2.new(0, 15, 0, 15); muteIcon.AnchorPoint = Vector2.new(0.5, 0.5); muteIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	muteIcon.BackgroundTransparency = 1; muteIcon.Image = resolveIcon("volume2"); muteIcon.ImageColor3 = Palette.AccentBright; muteIcon.ZIndex = 56; muteIcon.Parent = muteBtn

	local minBtn = Instance.new("TextButton"); minBtn.Size = UDim2.new(0, 26, 0, 26); minBtn.Position = UDim2.new(1, -68, 0.5, -13)
	minBtn.BackgroundColor3 = Palette.CardAlt; minBtn.BorderSizePixel = 0; minBtn.Text = ""; minBtn.AutoButtonColor = false; minBtn.ZIndex = 56; minBtn.Parent = topBar
	Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 7); addInkStroke(minBtn, 2); bindHover(minBtn, Palette.CardAlt, Palette.CardHover, nil, true)
	local minIcon = Instance.new("ImageLabel"); minIcon.Size = UDim2.new(0, 14, 0, 14); minIcon.AnchorPoint = Vector2.new(0.5, 0.5); minIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	minIcon.BackgroundTransparency = 1; minIcon.Image = resolveIcon("minus"); minIcon.ImageColor3 = Palette.Text; minIcon.ZIndex = 56; minIcon.Parent = minBtn

	local closeBtn = Instance.new("TextButton"); closeBtn.Size = UDim2.new(0, 26, 0, 26); closeBtn.Position = UDim2.new(1, -36, 0.5, -13)
	closeBtn.BackgroundColor3 = Color3.fromRGB(185, 48, 52); closeBtn.BorderSizePixel = 0; closeBtn.Text = ""; closeBtn.AutoButtonColor = false; closeBtn.ZIndex = 56; closeBtn.Parent = topBar
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7); addInkStroke(closeBtn, 2); bindHover(closeBtn, Color3.fromRGB(185, 48, 52), Color3.fromRGB(214, 62, 66), nil, true)
	local closeIcon = Instance.new("ImageLabel"); closeIcon.Size = UDim2.new(0, 14, 0, 14); closeIcon.AnchorPoint = Vector2.new(0.5, 0.5); closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	closeIcon.BackgroundTransparency = 1; closeIcon.Image = resolveIcon("x"); closeIcon.ImageColor3 = Palette.Text; closeIcon.ZIndex = 56; closeIcon.Parent = closeBtn

	makeDraggable(topBar, main, conns, nil, nil, function() if type(closeAllDropdowns) == "function" then pcall(closeAllDropdowns) end end)
	table.insert(conns, muteBtn.MouseButton1Click:Connect(function()
		soundEnabled = not soundEnabled; muteIcon.Image = resolveIcon(soundEnabled and "volume2" or "volumex")
		muteIcon.ImageColor3 = soundEnabled and Palette.AccentBright or Palette.Red; if soundEnabled then playSound("toggle_on") end
	end))
	table.insert(conns, minBtn.MouseButton1Click:Connect(function() playSound("click"); setOpen(false) end))
	table.insert(conns, closeBtn.MouseButton1Click:Connect(function() playSound("click"); setOpen(false) end))

	local tabCol = Instance.new("ScrollingFrame"); tabCol.Name = "TabSidebar"; tabCol.Size = UDim2.new(0, 168, 1, -68); tabCol.Position = UDim2.new(0, 8, 0, 60)
	tabCol.BackgroundColor3 = Palette.Panel; tabCol.BorderSizePixel = 0; tabCol.ScrollBarThickness = 3; tabCol.ScrollBarImageColor3 = Palette.Ink
	tabCol.CanvasSize = UDim2.new(0, 0, 0, 0); tabCol.AutomaticCanvasSize = Enum.AutomaticSize.Y; tabCol.ZIndex = 55; tabCol.Parent = main
	Instance.new("UICorner", tabCol).CornerRadius = UDim.new(0, 10); addInkStroke(tabCol, 2)
	local tabLayout = Instance.new("UIListLayout"); tabLayout.Padding = UDim.new(0, 7); tabLayout.Parent = tabCol
	local tabPad = Instance.new("UIPadding"); tabPad.PaddingTop = UDim.new(0, 7); tabPad.PaddingBottom = UDim.new(0, 7); tabPad.PaddingLeft = UDim.new(0, 7); tabPad.PaddingRight = UDim.new(0, 7); tabPad.Parent = tabCol

	local pageArea = Instance.new("Frame"); pageArea.Name = "PageArea"; pageArea.Size = UDim2.new(1, -190, 1, -68); pageArea.Position = UDim2.new(0, 182, 0, 60)
	pageArea.BackgroundColor3 = Palette.Panel; pageArea.BorderSizePixel = 0; pageArea.ClipsDescendants = true; pageArea.ZIndex = 55; pageArea.Parent = main
	Instance.new("UICorner", pageArea).CornerRadius = UDim.new(0, 10); addInkStroke(pageArea, 2)

	local activeDropdownClose, activeDropdownTracker = nil, nil
	closeAllDropdowns = function()
		if activeDropdownTracker then activeDropdownTracker:Disconnect(); activeDropdownTracker = nil end
		if type(activeDropdownClose) == "function" then local fn = activeDropdownClose; activeDropdownClose = nil; pcall(fn) end
	end

	local dropOverlay = Instance.new("Frame"); dropOverlay.Name = "TopDropdownOverlay"; dropOverlay.Size = UDim2.new(1, 0, 1, 0)
	dropOverlay.BackgroundTransparency = 1; dropOverlay.ZIndex = 500; dropOverlay.Parent = sg
	local dropBackdrop = Instance.new("TextButton"); dropBackdrop.Size = UDim2.new(1, 0, 1, 0); dropBackdrop.BackgroundTransparency = 1
	dropBackdrop.Text = ""; dropBackdrop.AutoButtonColor = false; dropBackdrop.Visible = false; dropBackdrop.ZIndex = 501; dropBackdrop.Parent = dropOverlay
	table.insert(conns, dropBackdrop.MouseButton1Click:Connect(function() playSound("click"); closeAllDropdowns() end))

	local dropPopup = Instance.new("Frame"); dropPopup.Size = UDim2.new(0, 220, 0, 0); dropPopup.BackgroundColor3 = Palette.Panel
	dropPopup.BorderSizePixel = 0; dropPopup.ClipsDescendants = true; dropPopup.Visible = false; dropPopup.ZIndex = 510; dropPopup.Parent = dropOverlay
	Instance.new("UICorner", dropPopup).CornerRadius = UDim.new(0, 9); addInkStroke(dropPopup, 2.2); addTopHighlight(dropPopup, 511, 14)
	addAnimatedBorder(dropPopup, 9, Palette.AccentBright, Palette.Green, 130, 512)

	local dropScroll = Instance.new("ScrollingFrame"); dropScroll.Size = UDim2.new(1, -8, 1, -10); dropScroll.Position = UDim2.new(0, 4, 0, 5)
	dropScroll.BackgroundTransparency = 1; dropScroll.BorderSizePixel = 0; dropScroll.ScrollBarThickness = 3; dropScroll.ScrollBarImageColor3 = Palette.Ink
	dropScroll.CanvasSize = UDim2.new(0, 0, 0, 0); dropScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; dropScroll.ZIndex = 514; dropScroll.Parent = dropPopup
	local dropListLayout = Instance.new("UIListLayout"); dropListLayout.Padding = UDim.new(0, 4); dropListLayout.SortOrder = Enum.SortOrder.LayoutOrder; dropListLayout.Parent = dropScroll

	local function getPingMs()
		local ok, ms = pcall(function()
			local net = Stats:FindFirstChild("Network"); local ssi = net and net:FindFirstChild("ServerStatsItem")
			local dataPing = ssi and ssi:FindFirstChild("Data Ping")
			if dataPing then return math.floor(dataPing:GetValue() + 0.5) end
			return LP and math.floor(LP:GetNetworkPing() * 1000 + 0.5) or 0
		end)
		return (ok and type(ms) == "number" and ms > 0) and ms or 0
	end

	local frames, lastTick = 0, os.clock()
	table.insert(conns, RunService.RenderStepped:Connect(function(dt)
		if destroyed then return end
		local stepDt = math.min(dt or 0.016, 0.05)
		for i = #animatedBorders, 1, -1 do
			local b = animatedBorders[i]
			if not b.Gradient or not b.Gradient.Parent then table.remove(animatedBorders, i)
			elseif b.Active then b.Gradient.Rotation = (b.Gradient.Rotation + b.Speed * stepDt) % 360 end
		end
		frames = frames + 1
		local now = os.clock()
		if now - lastTick >= 1 then
			local fps = math.floor(frames / (now - lastTick) + 0.5); local ping = getPingMs(); frames = 0; lastTick = now
			statusPill.Text = ping > 0 and string.format("LIVE • %d FPS • %dms", fps, ping) or string.format("LIVE • %d FPS", fps)
			local tone = fps >= 45 and "ok" or (fps >= 28 and "warn" or "err")
			statusPill.BackgroundColor3 = toneFill(tone); setAnimatedBorderColors(pillBorder, toneColor(tone), Palette.AccentBright)
			if onFpsSample then pcall(onFpsSample, fps, ping) end
		end
	end))

	local window = { ScreenGui = sg, MainFrame = main, LeftButton = leftBtn, Tabs = {}, ActiveTab = nil, Conns = conns }

	function window:SetTheme(themeName)
		local t = Themes[tostring(themeName or "")]
		if t then
			Palette.Accent, Palette.AccentBright, Palette.AccentDeep = t.Accent, t.AccentBright, t.AccentDeep
			setAnimatedBorderColors(mainBorder, Palette.AccentBright, Palette.AccentDeep)
			if isOpen then anim(leftBtn, TweenInfo.new(0.16), { BackgroundColor3 = Palette.AccentDeep }); setAnimatedBorderColors(leftBtnBorder, Palette.AccentBright, Palette.Green) end
			for _, tabItem in ipairs(window.Tabs) do
				if window.ActiveTab == tabItem then
					anim(tabItem.Button, TweenInfo.new(0.16), { BackgroundColor3 = Palette.AccentDeep })
					if tabItem.ActivePill then tabItem.ActivePill.BackgroundColor3 = Palette.AccentBright end
					if tabItem.Border then setAnimatedBorderColors(tabItem.Border, Palette.AccentBright, Palette.AccentDeep) end
				end
			end
		end
	end

	local notifCounter = 0
	function window:Notify(title, message, tone, duration, iconName)
		if destroyed then return end
		notifCounter = notifCounter + 1; local dur = math.max(tonumber(duration) or 3.4, 0.8)
		local normTone = string.lower(tostring(tone or "info")); local col, fill = toneColor(normTone), toneFill(normTone)
		local defaultIcon, sfxKey = "info", "notify_info"
		if normTone == "ok" or normTone == "green" then defaultIcon, sfxKey = "crown", "notify_ok"
		elseif normTone == "err" or normTone == "red" then defaultIcon, sfxKey = "alerttriangle", "notify_err"
		elseif normTone == "warn" or normTone == "yellow" then defaultIcon, sfxKey = "bell", "notify_warn" end
		playSound(sfxKey)

		local slotHolder = Instance.new("Frame"); slotHolder.LayoutOrder = notifCounter; slotHolder.Size = UDim2.new(1, 0, 0, 58)
		slotHolder.BackgroundTransparency = 1; slotHolder.ZIndex = 701; slotHolder.Parent = notifBox
		local card = Instance.new("TextButton"); card.Size = UDim2.new(1, 0, 1, 0); card.Position = UDim2.new(0, 340, 0, 0)
		card.BackgroundColor3 = Palette.Panel; card.BorderSizePixel = 0; card.Text = ""; card.AutoButtonColor = false; card.ClipsDescendants = true
		card.ZIndex = 702; card.Parent = slotHolder; Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10); addInkStroke(card, 2.2)
		addTopHighlight(card, 703, 14); addAnimatedBorder(card, 10, col, fill, 155, 704)

		local bar = Instance.new("Frame"); bar.Size = UDim2.new(0, 5, 1, -14); bar.Position = UDim2.new(0, 6, 0, 6)
		bar.BackgroundColor3 = col; bar.BorderSizePixel = 0; bar.ZIndex = 705; bar.Parent = card; Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
		createIconSlot(card, iconName or defaultIcon, 24, UDim2.new(0, 16, 0.5, -13), col, Palette.SlotBg, 705)

		local tLbl = Instance.new("TextLabel"); tLbl.Size = UDim2.new(1, -56, 0, 16); tLbl.Position = UDim2.new(0, 48, 0, 7)
		tLbl.BackgroundTransparency = 1; tLbl.Font = Fonts.Bold; tLbl.TextSize = 11; tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.TextTruncate = Enum.TextTruncate.AtEnd; tLbl.Text = tostring(title or "TEFECI HUB"); tLbl.TextColor3 = col; tLbl.ZIndex = 705; tLbl.Parent = card
		local mLbl = Instance.new("TextLabel"); mLbl.Size = UDim2.new(1, -56, 0, 20); mLbl.Position = UDim2.new(0, 48, 0, 25)
		mLbl.BackgroundTransparency = 1; mLbl.Font = Fonts.UI; mLbl.TextSize = 10; mLbl.TextXAlignment = Enum.TextXAlignment.Left
		mLbl.TextTruncate = Enum.TextTruncate.AtEnd; mLbl.Text = tostring(message or ""); mLbl.TextColor3 = Palette.Text; mLbl.ZIndex = 705; mLbl.Parent = card

		local dismissed = false
		local function dismissCard()
			if dismissed or destroyed or not slotHolder or not slotHolder.Parent then return end; dismissed = true
			local out = anim(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0, 340, 0, 0) })
			if out then out.Completed:Once(function() if slotHolder and slotHolder.Parent then slotHolder:Destroy() end end) else slotHolder:Destroy() end
		end
		table.insert(conns, card.MouseButton1Click:Connect(function() playSound("click"); dismissCard() end))
		anim(card, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0, 0, 0, 0) })
		task.delay(dur, dismissCard)
	end

	function window:AddTab(name, iconName, tabOpts)
		tabOpts = type(tabOpts) == "table" and tabOpts or {}; local showSearch = tabOpts.Searchable == true
		local tabName = tostring(name or "Tab"); local orderCounter = 0
		local function nextOrder() orderCounter = orderCounter + 1; return orderCounter end

		local btn = Instance.new("TextButton"); btn.Name = "TabBtn_" .. tabName; btn.Size = UDim2.new(1, 0, 0, 36)
		btn.BackgroundColor3 = Palette.Card; btn.BorderSizePixel = 0; btn.Text = ""; btn.AutoButtonColor = false; btn.ZIndex = 58; btn.Parent = tabCol
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8); addInkStroke(btn, 2); addTopHighlight(btn, 59, 14); addSubtleGradient(btn, 90, 255, 224)
		local tabBorder = addAnimatedBorder(btn, 8, Palette.AccentBright, Palette.AccentDeep, 105, 60); tabBorder.Active = false; tabBorder.Stroke.Transparency = 1
		local activePill = Instance.new("Frame"); activePill.Size = UDim2.new(0, 4, 0, 0); activePill.AnchorPoint = Vector2.new(0, 0.5)
		activePill.Position = UDim2.new(0, 3, 0.5, 0); activePill.BackgroundColor3 = Palette.AccentBright; activePill.BorderSizePixel = 0; activePill.ZIndex = 61; activePill.Parent = btn
		Instance.new("UICorner", activePill).CornerRadius = UDim.new(1, 0)
		local _, _, tabSlotScale = createIconSlot(btn, iconName or tabName, 22, UDim2.new(0, 10, 0.5, -11), Palette.Text, Palette.SlotBg, 61)
		local tabLbl = Instance.new("TextLabel"); tabLbl.Size = UDim2.new(1, -46, 1, 0); tabLbl.Position = UDim2.new(0, 40, 0, 0); tabLbl.BackgroundTransparency = 1
		tabLbl.Font = Fonts.Bold; tabLbl.TextSize = 11; tabLbl.TextXAlignment = Enum.TextXAlignment.Left; tabLbl.TextTruncate = Enum.TextTruncate.AtEnd
		tabLbl.Text = tabName; tabLbl.TextColor3 = Palette.Text; tabLbl.ZIndex = 61; tabLbl.Parent = btn

		local searchBar, topOffset = nil, 7
		if showSearch then
			searchBar = Instance.new("TextBox"); searchBar.Name = "TabSearch_" .. tabName; searchBar.Size = UDim2.new(1, -18, 0, 28)
			searchBar.Position = UDim2.new(0, 7, 0, 7); searchBar.BackgroundColor3 = Palette.Card; searchBar.BorderSizePixel = 0
			searchBar.Font = Fonts.UI; searchBar.TextSize = 10; searchBar.Text = ""; searchBar.PlaceholderText = "Search in " .. tabName .. "..."
			searchBar.PlaceholderColor3 = Palette.SubText; searchBar.TextColor3 = Palette.Text; searchBar.ClearTextOnFocus = false; searchBar.Visible = false; searchBar.ZIndex = 60; searchBar.Parent = pageArea
			Instance.new("UICorner", searchBar).CornerRadius = UDim.new(0, 7); addInkStroke(searchBar, 1.6); createIconSlot(searchBar, "search", 18, UDim2.new(0, 5, 0.5, -9), Palette.AccentBright, Palette.SlotBg, 60)
			local sPad = Instance.new("UIPadding"); sPad.PaddingLeft = UDim.new(0, 30); sPad.PaddingRight = UDim.new(0, 8); sPad.Parent = searchBar; topOffset = 40
		end

		local page = Instance.new("ScrollingFrame"); page.Name = "Page_" .. tabName; page.Size = UDim2.new(1, -14, 1, -(topOffset + 7))
		page.Position = UDim2.new(0, 7, 0, topOffset); page.BackgroundTransparency = 1; page.BorderSizePixel = 0; page.ScrollBarThickness = 3; page.ScrollBarImageColor3 = Palette.Ink
		page.CanvasSize = UDim2.new(0, 0, 0, 0); page.AutomaticCanvasSize = Enum.AutomaticSize.Y; page.Visible = false; page.ZIndex = 58; page.Parent = pageArea
		local lay = Instance.new("UIListLayout"); lay.Padding = UDim.new(0, 8); lay.SortOrder = Enum.SortOrder.LayoutOrder; lay.Parent = page
		local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 2); pad.PaddingBottom = UDim.new(0, 10); pad.Parent = page

		local searchableEntries = {}
		local function registerSearchable(guiObj, textKey, isPermanent) table.insert(searchableEntries, { Obj = guiObj, Key = string.lower(tostring(textKey or "")), Permanent = isPermanent == true }) end
		if searchBar then
			table.insert(conns, searchBar:GetPropertyChangedSignal("Text"):Connect(function()
				local q = string.lower(searchBar.Text or "")
				for _, entry in ipairs(searchableEntries) do entry.Obj.Visible = (entry.Permanent or q == "") and true or (string.find(entry.Key, q, 1, true) ~= nil) end
			end))
		end

		local tab = { Name = tabName, Button = btn, Page = page, Border = tabBorder, ActivePill = activePill, SlotScale = tabSlotScale }; table.insert(window.Tabs, tab)
		local function activate(silent)
			if not silent then playSound("click") end; closeAllDropdowns()
			for _, t in ipairs(window.Tabs) do
				local sel = (t == tab); t.Page.Visible = sel
				if sel then
					t.Page.Position = UDim2.new(0, 7, 0, topOffset + 10); anim(t.Page, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0, 7, 0, topOffset) })
					if t.SlotScale then t.SlotScale.Scale = 0.84; anim(t.SlotScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.05 }) end
				elseif t.SlotScale then anim(t.SlotScale, TweenInfo.new(0.14), { Scale = 1.0 }) end
				anim(t.Button, TweenInfo.new(0.16), { BackgroundColor3 = sel and Palette.AccentDeep or Palette.Card })
				if t.ActivePill then t.ActivePill.BackgroundColor3 = Palette.AccentBright; anim(t.ActivePill, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = sel and UDim2.new(0, 4, 0, 20) or UDim2.new(0, 4, 0, 0) }) end
				if t.Border then t.Border.Active = sel; t.Border.Stroke.Transparency = sel and 0.14 or 1; setAnimatedBorderColors(t.Border, Palette.AccentBright, Palette.AccentDeep) end
				local slot = t.Button:FindFirstChild("IconSlot"); if slot and slot:IsA("Frame") then anim(slot, TweenInfo.new(0.15), { BackgroundColor3 = sel and Palette.Bg or Palette.SlotBg }) end
			end
			if searchBar then searchBar.Visible = true end
			for _, other in ipairs(window.Tabs) do if other ~= tab then local os = pageArea:FindFirstChild("TabSearch_" .. other.Name); if os and os:IsA("TextBox") then os.Visible = false end end end
			window.ActiveTab = tab
		end
		table.insert(conns, btn.MouseButton1Click:Connect(function() activate(false) end))
		if #window.Tabs == 1 then activate(true) end

		function tab:AddStatusCard(title, initialText, height, iconOverride, accentTone)
			local card = Instance.new("Frame"); card.LayoutOrder = nextOrder(); card.Size = UDim2.new(1, -6, 0, height or 68)
			card.BackgroundColor3 = Palette.Card; card.BorderSizePixel = 0; card.ZIndex = 60; card.Parent = page
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10); addInkStroke(card, 2); addTopHighlight(card, 61, 16); addCardShadow(card, 10, 60)
			local cardBorder = addAnimatedBorder(card, 10, toneColor(accentTone or "accent"), toneFill(accentTone or "accent"), 75, 62)
			local stripe = Instance.new("Frame"); stripe.Size = UDim2.new(0, 4, 1, -14); stripe.Position = UDim2.new(0, 6, 0, 7)
			stripe.BackgroundColor3 = toneColor(accentTone or "accent"); stripe.BorderSizePixel = 0; stripe.ZIndex = 61; stripe.Parent = card; Instance.new("UICorner", stripe).CornerRadius = UDim.new(1, 0)
			createIconSlot(card, iconOverride or title or "info", 22, UDim2.new(0, 15, 0, 7), Palette.AccentBright, Palette.SlotBg, 61)
			local hdr = Instance.new("TextLabel"); hdr.Size = UDim2.new(1, -54, 0, 20); hdr.Position = UDim2.new(0, 45, 0, 8); hdr.BackgroundTransparency = 1
			hdr.Font = Fonts.Bold; hdr.TextSize = 10; hdr.TextXAlignment = Enum.TextXAlignment.Left; hdr.Text = string.upper(tostring(title or "STATUS")); hdr.TextColor3 = Palette.Text; hdr.ZIndex = 61; hdr.Parent = card
			local body = Instance.new("TextLabel"); body.Size = UDim2.new(1, -28, 1, -34); body.Position = UDim2.new(0, 15, 0, 30); body.BackgroundTransparency = 1
			body.Font = Fonts.UI; body.TextSize = 10; body.TextWrapped = true; body.TextXAlignment = Enum.TextXAlignment.Left; body.TextYAlignment = Enum.TextYAlignment.Top
			body.Text = tostring(initialText or ""); body.TextColor3 = Palette.Text; body.ZIndex = 61; body.Parent = card; registerSearchable(card, tostring(title or "") .. " " .. tostring(initialText or ""), true)
			return { Set = function(_, text, tone) body.Text = tostring(text or ""); anim(card, TweenInfo.new(0.16), { BackgroundColor3 = tone and toneFill(tone) or Palette.Card }); if tone then anim(stripe, TweenInfo.new(0.16), { BackgroundColor3 = toneColor(tone) }); setAnimatedBorderColors(cardBorder, toneColor(tone), toneFill(tone)) end end }
		end

		function tab:AddToggle(label, defaultVal, callback, iconOverride)
			local state = defaultVal == true
			local row = Instance.new("TextButton"); row.LayoutOrder = nextOrder(); row.Size = UDim2.new(1, -6, 0, 38)
			row.BackgroundColor3 = Palette.Card; row.BorderSizePixel = 0; row.Text = ""; row.AutoButtonColor = false; row.ZIndex = 60; row.Parent = page
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9); addInkStroke(row, 2); addTopHighlight(row, 61, 16); addCardShadow(row, 9, 60)
			local _, _, slotScale = createIconSlot(row, iconOverride or label or "settings", 22, UDim2.new(0, 8, 0.5, -11), Palette.Text, Palette.SlotBg, 61)
			bindHover(row, Palette.Card, Palette.CardHover, slotScale, true)
			local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -98, 1, 0); lbl.Position = UDim2.new(0, 38, 0, 0); lbl.BackgroundTransparency = 1
			lbl.Font = Fonts.UI; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextTruncate = Enum.TextTruncate.AtEnd; lbl.Text = tostring(label or "Toggle"); lbl.TextColor3 = Palette.Text; lbl.ZIndex = 61; lbl.Parent = row
			local track = Instance.new("Frame"); track.Size = UDim2.new(0, 44, 0, 20); track.Position = UDim2.new(1, -52, 0.5, -10); track.BorderSizePixel = 0; track.ZIndex = 61; track.Parent = row
			Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0); addInkStroke(track, 2)
			local knob = Instance.new("Frame"); knob.Size = UDim2.new(0, 14, 0, 14); knob.BackgroundColor3 = Palette.Text; knob.BorderSizePixel = 0; knob.ZIndex = 62; knob.Parent = track
			Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0); addInkStroke(knob, 1.5)
			local function syncVisual(v, instant)
				anim(knob, TweenInfo.new(instant and 0 or 0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = v and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7) })
				anim(track, TweenInfo.new(instant and 0 or 0.16), { BackgroundColor3 = v and toneFill("ok") or toneFill("err") })
			end
			syncVisual(state, true); registerSearchable(row, label, false)
			table.insert(conns, row.MouseButton1Click:Connect(function() state = not state; playSound(state and "toggle_on" or "toggle_off"); syncVisual(state, false); if type(callback) == "function" then pcall(callback, state) end end))
			return { Set = function(_, v, fc) state = v == true; syncVisual(state, false); if fc and type(callback) == "function" then pcall(callback, state) end end, Get = function() return state end }
		end

		function tab:AddToggleGroup(options, defaultIndex, callback)
			local optsList = type(options) == "table" and options or { "Option 1", "Option 2" }
			local selectedIdx = math.clamp(tonumber(defaultIndex) or 1, 1, math.max(#optsList, 1)); local buttons = {}
			local row = Instance.new("Frame"); row.LayoutOrder = nextOrder(); row.Size = UDim2.new(1, -6, 0, 38)
			row.BackgroundColor3 = Palette.Card; row.BorderSizePixel = 0; row.ZIndex = 60; row.Parent = page
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9); addInkStroke(row, 2); addTopHighlight(row, 61, 16); addCardShadow(row, 9, 60)
			local listLay = Instance.new("UIListLayout"); listLay.FillDirection = Enum.FillDirection.Horizontal; listLay.Padding = UDim.new(0, 6); listLay.SortOrder = Enum.SortOrder.LayoutOrder; listLay.Parent = row
			local rowPad = Instance.new("UIPadding"); rowPad.PaddingTop = UDim.new(0, 5); rowPad.PaddingBottom = UDim.new(0, 5); rowPad.PaddingLeft = UDim.new(0, 5); rowPad.PaddingRight = UDim.new(0, 5); rowPad.Parent = row
			local count = math.max(#optsList, 1)
			local function refreshGroup(instant)
				local info = TweenInfo.new(instant and 0 or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				for i, item in ipairs(buttons) do anim(item.Btn, info, { BackgroundColor3 = (i == selectedIdx) and toneFill("ok") or Palette.Panel }) end
			end
			for i, optText in ipairs(optsList) do
				local b = Instance.new("TextButton"); b.LayoutOrder = i; b.Size = UDim2.new(1 / count, -math.floor(((count - 1) * 6) / count), 1, 0)
				b.BorderSizePixel = 0; b.Font = Fonts.Bold; b.TextSize = 10; b.TextTruncate = Enum.TextTruncate.AtEnd; b.Text = tostring(optText); b.TextColor3 = Palette.Text; b.AutoButtonColor = false; b.ZIndex = 61; b.Parent = row
				Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6); addInkStroke(b, 1.5); table.insert(buttons, { Btn = b, Value = tostring(optText) })
				table.insert(conns, b.MouseButton1Click:Connect(function() playSound("click"); selectedIdx = i; refreshGroup(false); if type(callback) == "function" then pcall(callback, tostring(optText), i) end end))
			end
			refreshGroup(true); registerSearchable(row, table.concat(optsList, " "), false)
			return {
				Set = function(_, valOrIdx, fc)
					local targetIdx = nil
					if type(valOrIdx) == "number" then targetIdx = math.clamp(math.floor(valOrIdx), 1, #optsList)
					else local s = tostring(valOrIdx or ""); for i, v in ipairs(optsList) do if tostring(v) == s then targetIdx = i; break end end end
					if targetIdx then selectedIdx = targetIdx; refreshGroup(false); if fc and type(callback) == "function" then pcall(callback, tostring(optsList[selectedIdx]), selectedIdx) end end
				end,
				Get = function() return optsList[selectedIdx], selectedIdx end,
			}
		end

		function tab:AddSlider(label, minV, maxV, defaultV, suffix, callback, iconOverride)
			minV, maxV = tonumber(minV) or 0, tonumber(maxV) or 100; if maxV < minV then minV, maxV = maxV, minV end
			local val = math.clamp(tonumber(defaultV) or minV, minV, maxV)
			local card = Instance.new("Frame"); card.LayoutOrder = nextOrder(); card.Size = UDim2.new(1, -6, 0, 52)
			card.BackgroundColor3 = Palette.Card; card.BorderSizePixel = 0; card.ZIndex = 60; card.Parent = page
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9); addInkStroke(card, 2); addTopHighlight(card, 61, 16); addCardShadow(card, 9, 60)
			createIconSlot(card, iconOverride or label or "settings", 20, UDim2.new(0, 8, 0, 6), Palette.Text, Palette.SlotBg, 61)
			local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(0.64, -42, 0, 18); lbl.Position = UDim2.new(0, 36, 0, 7); lbl.BackgroundTransparency = 1
			lbl.Font = Fonts.UI; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = tostring(label or "Slider"); lbl.TextColor3 = Palette.Text; lbl.ZIndex = 61; lbl.Parent = card
			local valBox = Instance.new("TextBox"); valBox.Size = UDim2.new(0.32, -10, 0, 18); valBox.Position = UDim2.new(0.68, 0, 0, 6); valBox.BackgroundColor3 = Palette.Panel
			valBox.BorderSizePixel = 0; valBox.Font = Fonts.Bold; valBox.TextSize = 10; valBox.TextColor3 = Palette.Text; valBox.ClearTextOnFocus = true; valBox.ZIndex = 61; valBox.Parent = card
			Instance.new("UICorner", valBox).CornerRadius = UDim.new(0, 5); addInkStroke(valBox, 1.3)
			local bar = Instance.new("Frame"); bar.Size = UDim2.new(1, -24, 0, 10); bar.Position = UDim2.new(0, 12, 0, 32); bar.BackgroundColor3 = Palette.Panel; bar.BorderSizePixel = 0; bar.ZIndex = 61; bar.Parent = card
			Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0); addInkStroke(bar, 1.5)
			local fill = Instance.new("Frame"); fill.Size = UDim2.new(0, 0, 1, 0); fill.BackgroundColor3 = Palette.Accent; fill.BorderSizePixel = 0; fill.ZIndex = 62; fill.Parent = bar; Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
			local thumb = Instance.new("Frame"); thumb.Size = UDim2.new(0, 14, 0, 14); thumb.AnchorPoint = Vector2.new(0.5, 0.5); thumb.Position = UDim2.new(0, 0, 0.5, 0); thumb.BackgroundColor3 = Palette.Text; thumb.BorderSizePixel = 0; thumb.ZIndex = 63; thumb.Parent = bar
			Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0); addInkStroke(thumb, 1.6)
			local function formatDisplay(v) return tostring(v) .. (suffix and (" " .. tostring(suffix)) or "") end
			local function renderVal(v)
				val = math.clamp(math.floor((tonumber(v) or minV) * 10 + 0.5) / 10, minV, maxV)
				local ratio = (maxV > minV) and ((val - minV) / (maxV - minV)) or 0
				valBox.Text = formatDisplay(val); anim(fill, TweenInfo.new(0.08), { Size = UDim2.new(ratio, 0, 1, 0), BackgroundColor3 = Palette.Accent }); anim(thumb, TweenInfo.new(0.08), { Position = UDim2.new(ratio, 0, 0.5, 0) })
			end
			renderVal(val); registerSearchable(card, label, false)
			table.insert(conns, valBox.Focused:Connect(function() playSound("click"); valBox.Text = tostring(val) end))
			table.insert(conns, valBox.FocusLost:Connect(function()
				local parsed = tonumber(string.match(valBox.Text or "", "[%-+]?%d*%.?%d+"))
				if parsed then renderVal(parsed); if type(callback) == "function" then pcall(callback, val) end else valBox.Text = formatDisplay(val) end
			end))
			local dragging = false
			local function applyX(xPos) local rel = math.clamp((xPos - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1); renderVal(minV + (maxV - minV) * rel); if type(callback) == "function" then pcall(callback, val) end end
			table.insert(conns, bar.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = true; playSound("click"); applyX(inp.Position.X) end end))
			table.insert(conns, UserInputService.InputChanged:Connect(function(inp) if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then applyX(inp.Position.X) end end))
			table.insert(conns, UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end end))
			return { Set = function(_, v, fc) renderVal(v); if fc and type(callback) == "function" then pcall(callback, val) end end, Get = function() return val end }
		end

		function tab:AddDropdown(label, items, callback, iconOverride)
			local list = type(items) == "table" and items or {}; local selectedSingle = list[1] or "None"; local isThisOpen = false
			local head = Instance.new("TextButton"); head.LayoutOrder = nextOrder(); head.Size = UDim2.new(1, -6, 0, 38)
			head.BackgroundColor3 = Palette.Card; head.BorderSizePixel = 0; head.Text = ""; head.AutoButtonColor = false; head.ZIndex = 60; head.Parent = page
			Instance.new("UICorner", head).CornerRadius = UDim.new(0, 9); addInkStroke(head, 2); addTopHighlight(head, 61, 16); addCardShadow(head, 9, 60)
			local _, _, slotScale = createIconSlot(head, iconOverride or label or "compass", 22, UDim2.new(0, 8, 0.5, -11), Palette.AccentBright, Palette.SlotBg, 61)
			bindHover(head, Palette.Card, Palette.CardHover, slotScale, true)
			local headLbl = Instance.new("TextLabel"); headLbl.Size = UDim2.new(1, -76, 1, 0); headLbl.Position = UDim2.new(0, 38, 0, 0); headLbl.BackgroundTransparency = 1
			headLbl.Font = Fonts.Bold; headLbl.TextSize = 11; headLbl.TextXAlignment = Enum.TextXAlignment.Left; headLbl.TextTruncate = Enum.TextTruncate.AtEnd; headLbl.TextColor3 = Palette.Text; headLbl.ZIndex = 61; headLbl.Parent = head
			local arrowBadge = Instance.new("TextLabel"); arrowBadge.Size = UDim2.new(0, 22, 0, 22); arrowBadge.Position = UDim2.new(1, -30, 0.5, -11); arrowBadge.BackgroundColor3 = Palette.Panel
			arrowBadge.BorderSizePixel = 0; arrowBadge.Font = Fonts.Bold; arrowBadge.TextSize = 10; arrowBadge.Text = "▾"; arrowBadge.TextColor3 = Palette.Text; arrowBadge.ZIndex = 61; arrowBadge.Parent = head
			Instance.new("UICorner", arrowBadge).CornerRadius = UDim.new(0, 6); addInkStroke(arrowBadge, 1.3)
			local function refreshHeadText() headLbl.Text = string.format("%s: %s", tostring(label or "Select"), tostring(selectedSingle)) end
			refreshHeadText(); registerSearchable(head, tostring(label or "") .. " " .. table.concat(list, " "), false)

			local function closeSelf()
				if not isThisOpen then return end; isThisOpen = false
				if activeDropdownTracker then activeDropdownTracker:Disconnect(); activeDropdownTracker = nil end
				arrowBadge.Text = "▾"; dropBackdrop.Visible = false
				local tw = anim(dropPopup, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, dropPopup.AbsoluteSize.X > 0 and dropPopup.AbsoluteSize.X or 220, 0, 0) })
				if tw then tw.Completed:Once(function() if not isThisOpen and not destroyed then dropPopup.Visible = false end end) else dropPopup.Visible = false end
			end
			local function populatePopup()
				for _, ch in ipairs(dropScroll:GetChildren()) do if ch:IsA("TextButton") then ch:Destroy() end end
				local shown = 0
				for idx, item in ipairs(list) do
					local itemStr = tostring(item); shown = shown + 1; local sel = (tostring(selectedSingle) == itemStr); local normalBg = sel and toneFill("ok") or Palette.Card
					local opt = Instance.new("TextButton"); opt.LayoutOrder = idx; opt.Size = UDim2.new(1, -2, 0, 28); opt.BackgroundColor3 = normalBg; opt.BorderSizePixel = 0
					opt.Font = sel and Fonts.Bold or Fonts.UI; opt.TextSize = 10; opt.TextXAlignment = Enum.TextXAlignment.Left; opt.TextTruncate = Enum.TextTruncate.AtEnd
					opt.Text = (sel and "  ✓  " or "  •  ") .. itemStr; opt.TextColor3 = Palette.Text; opt.AutoButtonColor = false; opt.ZIndex = 516; opt.Parent = dropScroll
					Instance.new("UICorner", opt).CornerRadius = UDim.new(0, 6); addInkStroke(opt, 1.4); bindHover(opt, normalBg, sel and Palette.GreenDeep or Palette.CardHover, nil, false)
					table.insert(conns, opt.MouseButton1Click:Connect(function() playSound("select"); selectedSingle = itemStr; refreshHeadText(); closeAllDropdowns(); if type(callback) == "function" then pcall(callback, selectedSingle) end end))
				end
				return shown
			end
			local function computePopupBounds(targetH)
				local cam = Workspace.CurrentCamera; local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
				local wPx = math.max(head.AbsoluteSize.X, 195); local xPos = math.clamp(head.AbsolutePosition.X, 8, math.max(8, vp.X - wPx - 8))
				local belowY = head.AbsolutePosition.Y + head.AbsoluteSize.Y + 4; local aboveY = head.AbsolutePosition.Y - targetH - 4
				return xPos, (belowY + targetH <= vp.Y - 8 or belowY <= aboveY) and belowY or math.max(8, aboveY), wPx
			end
			table.insert(conns, head.MouseButton1Click:Connect(function()
				if activeDropdownClose == closeSelf then playSound("click"); closeSelf(); activeDropdownClose = nil; return end
				closeAllDropdowns(); playSound("dropdown"); isThisOpen = true; activeDropdownClose = closeSelf; arrowBadge.Text = "▴"
				local shownCount = populatePopup(); local totalH = math.clamp(shownCount * 32 + 8, 36, 152) + 10; local xPos, yPos, wPx = computePopupBounds(totalH)
				activeDropdownTracker = RunService.RenderStepped:Connect(function()
					if not isThisOpen or destroyed or not head or not head.Parent or not head.Visible then closeAllDropdowns(); return end
					local nx, ny, nw = computePopupBounds(totalH); dropPopup.Position = UDim2.new(0, nx, 0, ny)
					if dropPopup.Size.X.Offset ~= nw then dropPopup.Size = UDim2.new(0, nw, 0, dropPopup.Size.Y.Offset) end
				end)
				dropBackdrop.Visible = true; dropPopup.Position = UDim2.new(0, xPos, 0, yPos); dropPopup.Size = UDim2.new(0, wPx, 0, 0); dropPopup.Visible = true
				anim(dropPopup, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, wPx, 0, totalH) })
			end))
			return {
				Refresh = function(_, newItems, keepSelection) list = type(newItems) == "table" and newItems or {}; if not keepSelection or not table.find(list, selectedSingle) then selectedSingle = list[1] or "None" end; refreshHeadText(); if isThisOpen then populatePopup() end end,
				Set = function(_, value, fc) local vStr = tostring(value or ""); if vStr ~= "" then selectedSingle = vStr; refreshHeadText(); if fc and type(callback) == "function" then pcall(callback, selectedSingle) end end end,
				Get = function() return selectedSingle end,
			}
		end

		function tab:AddInput(placeholder, callback, iconOverride)
			local tb = Instance.new("TextBox"); tb.LayoutOrder = nextOrder(); tb.Size = UDim2.new(1, -6, 0, 36); tb.BackgroundColor3 = Palette.Card; tb.BorderSizePixel = 0
			tb.Font = Fonts.UI; tb.TextSize = 10; tb.Text = ""; tb.PlaceholderText = tostring(placeholder or "Type here..."); tb.PlaceholderColor3 = Palette.SubText
			tb.TextColor3 = Palette.Text; tb.ClearTextOnFocus = false; tb.ZIndex = 60; tb.Parent = page
			Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 9); addInkStroke(tb, 2); addTopHighlight(tb, 61, 16); addCardShadow(tb, 9, 60)
			local hasIcon = iconOverride ~= nil; if hasIcon then createIconSlot(tb, iconOverride, 20, UDim2.new(0, 8, 0.5, -10), Palette.Text, Palette.SlotBg, 60) end
			local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, hasIcon and 36 or 12); pad.PaddingRight = UDim.new(0, 12); pad.Parent = tb
			registerSearchable(tb, placeholder, false)
			table.insert(conns, tb.Focused:Connect(function() playSound("click"); anim(tb, TweenInfo.new(0.14), { BackgroundColor3 = Palette.CardAlt }) end))
			table.insert(conns, tb.FocusLost:Connect(function() anim(tb, TweenInfo.new(0.14), { BackgroundColor3 = Palette.Card }); if type(callback) == "function" then pcall(callback, tb.Text) end end))
			return tb
		end

		function tab:AddButton(label, callback, tone, iconOverride)
			local baseCol = tone and toneFill(tone) or Palette.CardAlt; local hoverCol = tone and toneColor(tone) or Palette.CardHover
			local btn = Instance.new("TextButton"); btn.LayoutOrder = nextOrder(); btn.Size = UDim2.new(1, -6, 0, 38)
			btn.BackgroundColor3 = baseCol; btn.BorderSizePixel = 0; btn.Text = ""; btn.AutoButtonColor = false; btn.ZIndex = 60; btn.Parent = page
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9); addInkStroke(btn, 2); addTopHighlight(btn, 61, 16); addCardShadow(btn, 9, 60); addSubtleGradient(btn, 90, 255, 224)
			if tone then addAnimatedBorder(btn, 9, toneColor(tone), baseCol, 110, 62) end
			local hasIcon = iconOverride ~= nil; local slotScale = nil
			if hasIcon then _, _, slotScale = createIconSlot(btn, iconOverride, 22, UDim2.new(0, 8, 0.5, -11), Palette.Text, Palette.SlotBg, 61) end
			bindHover(btn, baseCol, tone and baseCol or hoverCol, slotScale, true)
			local btnLbl = Instance.new("TextLabel"); btnLbl.Size = UDim2.new(1, hasIcon and -46 or -16, 1, 0); btnLbl.Position = UDim2.new(0, hasIcon and 38 or 8, 0, 0)
			btnLbl.BackgroundTransparency = 1; btnLbl.Font = Fonts.Bold; btnLbl.TextSize = 11; btnLbl.TextXAlignment = hasIcon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
			btnLbl.TextTruncate = Enum.TextTruncate.AtEnd; btnLbl.Text = tostring(label or "Action"); btnLbl.TextColor3 = Palette.Text; btnLbl.ZIndex = 61; btnLbl.Parent = btn
			registerSearchable(btn, label, false)
			table.insert(conns, btn.MouseButton1Click:Connect(function()
				playSound("click"); if slotScale then slotScale.Scale = 0.80; anim(slotScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.06 }) end
				if type(callback) == "function" then pcall(callback) end
			end))
			return btn
		end

		function tab:AddLogBox(title, height, iconOverride)
			local logs = {}
			local card = Instance.new("Frame"); card.LayoutOrder = nextOrder(); card.Size = UDim2.new(1, -6, 0, height or 94)
			card.BackgroundColor3 = Palette.Card; card.BorderSizePixel = 0; card.ZIndex = 60; card.Parent = page
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10); addInkStroke(card, 2); addTopHighlight(card, 61, 16); addCardShadow(card, 10, 60)
			createIconSlot(card, iconOverride or "info", 20, UDim2.new(0, 10, 0, 7), Palette.AccentBright, Palette.SlotBg, 61)
			local hdr = Instance.new("TextLabel"); hdr.Size = UDim2.new(1, -46, 0, 18); hdr.Position = UDim2.new(0, 38, 0, 8); hdr.BackgroundTransparency = 1
			hdr.Font = Fonts.Bold; hdr.TextSize = 10; hdr.TextXAlignment = Enum.TextXAlignment.Left; hdr.Text = string.upper(tostring(title or "ACTIVITY LOG")); hdr.TextColor3 = Palette.Text; hdr.ZIndex = 61; hdr.Parent = card
			local txt = Instance.new("TextLabel"); txt.Size = UDim2.new(1, -24, 1, -35); txt.Position = UDim2.new(0, 12, 0, 31); txt.BackgroundTransparency = 1
			txt.Font = Fonts.UI; txt.TextSize = 10; txt.TextWrapped = true; txt.TextXAlignment = Enum.TextXAlignment.Left; txt.TextYAlignment = Enum.TextYAlignment.Top
			txt.Text = "Waiting for events..."; txt.TextColor3 = Palette.Text; txt.ZIndex = 61; txt.Parent = card; registerSearchable(card, title, false)
			return {
				Push = function(_, line, tone)
					table.insert(logs, 1, string.format("[%s] %s", os.date("%H:%M:%S"), tostring(line or "")))
					if #logs > 6 then table.remove(logs, 7) end
					txt.Text = table.concat(logs, "\n"); txt.TextColor3 = tone and toneColor(tone) or Palette.Text
				end,
			}
		end
		return tab
	end

	function window:Destroy()
		if destroyed then return end; destroyed = true; closeAllDropdowns(); table.clear(animatedBorders)
		for _, tw in ipairs(tweens) do pcall(function() tw:Cancel() end) end; table.clear(tweens)
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end; table.clear(conns)
		if sg and sg.Parent then pcall(function() sg:Destroy() end) end
	end
	return window
end

-- ============================================================================
-- BLOX FRUITS AAA+ • SMART SAFE ZONE + SILENT AIM + FREEZE PUNISH + ANTI-STUN
-- ============================================================================
local Config = {
	AutoAttack = false, KillAura = false, WeaponType = "Melee", TargetType = "Both", TargetPriority = "Closest", AttackRange = 85,
	AutoBehind = false, BehindDistance = 4.5, BehindHeight = 1.5,
	AutoPunishFrozen = true, AutoSmartDash = false, DashMode = "Hybrid", DashHealthThreshold = 45,
	SilentAim = false, SilentAimPrediction = 0.14, AutoAimSkills = true,
	AutoSkill = false, SkillMode = "Cycle All", SelectedSkillKey = "Z", SkillInterval = 0.55, QuickSkillBar = false,
	AutoBusoHaki = false, AutoInstinct = false, AutoRaceV3 = false, AutoRaceV4 = false, HakiCheckInterval = 1.2,
	AntiStun = false, SpeedEnabled = false, WalkSpeed = 45, InfGeppo = false, CombatNoClip = false,
	SmartSafeZone = true, SafeEscapeHP = 28, SafeReturnHP = 75, SkipSafeZoneTargets = true,
	PlayerESP = false, EnemyESP = false,
	Theme = "CyberBlue", AutoLagOptimizer = true, LagOptimization = false, AutoSaveConfig = true, AutoLoadLastConfig = true,
}

local SkillKeys = { "Z", "X", "C", "V", "F" }
local SkillKeyCodes = { Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C, V = Enum.KeyCode.V, F = Enum.KeyCode.F, Q = Enum.KeyCode.Q, Y = Enum.KeyCode.Y }

local ConfigSystem = { Folder = "TefeciHub_BF", LastFile = "TefeciHub_BF/_last.txt", DefaultName = "AutoSave", Memory = {}, Presets = {}, Selected = "", Status = "Ready", SaveNameInput = "", AutoSaveToken = 0 }

local State = {
	Running = true, IsLoadingConfig = false,
	Status = "STANDBY", TargetName = "None", TargetDist = 0, TargetHP = 0, TargetFrozen = false,
	InPvP = false, InSafeZone = false, IsRetreating = false, LastDamageTime = 0,
	CurrentTarget = nil, PingMs = 0, LowFpsStreak = 0,
	LastAttack = 0, LastDash = 0, LastSkill = 0, SkillIdx = 1, LastHakiCheck = 0, LastV3 = 0, LastV4 = 0,
	LastHealth = nil, BehindBodyPos = nil, MouseHooked = false,
	ESPObjects = setmetatable({}, { __mode = "k" }), Conns = {}, Threads = {}, Window = nil,
	StatusCard = nil, HakiStatusCard = nil, ConfigStatusCard = nil, LogBox = nil, QuickBarFrame = nil, LagDescConn = nil, OriginalLighting = nil,
}
local UIControls = {}

local function addConn(conn) if conn and State.Running then table.insert(State.Conns, conn) elseif conn then pcall(function() conn:Disconnect() end) end; return conn end
local function spawnLoop(fn) if not State.Running then return nil end; local th = task.spawn(function() pcall(fn) end); table.insert(State.Threads, th); return th end
local function pushLog(line, tone) if State.Running and State.LogBox then pcall(State.LogBox.Push, State.LogBox, tostring(line or ""), tone) end end
local function notifyUser(title, msg, tone, dur)
	if not State.Running then return end
	if State.Window then pcall(State.Window.Notify, State.Window, tostring(title), tostring(msg), tone, dur or 2.5) end
	pushLog(string.format("[%s] %s", tostring(title), tostring(msg)), tone)
end

local function pressKey(kc, hold)
	if not kc or not State.Running then return false end
	return pcall(function()
		VIM:SendKeyEvent(true, kc, false, game)
		task.delay(hold or 0.05, function() if State.Running then pcall(function() VIM:SendKeyEvent(false, kc, false, game) end) end end)
	end)
end

local function getRoot(c) return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c.PrimaryPart) or nil end
local function getHum(c) return c and c:FindFirstChildOfClass("Humanoid") or nil end
local function isAlive(c) local h = getHum(c); return h ~= nil and h.Health > 0 end

-- ============================================================================
-- SMART SAFE ZONE & AUTO PVP DETECTION
-- ============================================================================
local function getSafeZoneParts()
	local parts = {}
	local wo = Workspace:FindFirstChild("_WorldOrigin")
	local szFolder = (wo and wo:FindFirstChild("SafeZones")) or Workspace:FindFirstChild("SafeZones")
	if szFolder then for _, item in ipairs(szFolder:GetDescendants()) do if item:IsA("BasePart") then table.insert(parts, item) end end end
	return parts
end

local function isPositionInSafeZone(pos)
	if not pos then return false end
	for _, part in ipairs(getSafeZoneParts()) do
		local rel = part.CFrame:PointToObjectSpace(pos); local half = part.Size * 0.5
		if math.abs(rel.X) <= half.X and math.abs(rel.Y) <= half.Y and math.abs(rel.Z) <= half.Z then return true end
	end
	return false
end

local function isLocalPlayerInSafeZone()
	local mainGui = PG and PG:FindFirstChild("Main")
	local szGui = mainGui and mainGui:FindFirstChild("SafeZone")
	if szGui and szGui:IsA("GuiObject") and szGui.Visible then return true end
	local r = getRoot(LP and LP.Character)
	return r and isPositionInSafeZone(r.Position) or false
end

local function detectPvPState()
	local mainGui = PG and PG:FindFirstChild("Main")
	if mainGui then
		local pvpDis = mainGui:FindFirstChild("PvpDisabled"); if pvpDis and pvpDis:IsA("GuiObject") then return not pvpDis.Visible end
		local inCbt = mainGui:FindFirstChild("InCombat"); if inCbt and inCbt:IsA("GuiObject") and inCbt.Visible then return true end
	end
	if LP and (LP:GetAttribute("PvP") == true or LP:GetAttribute("InCombat") == true) then return true end
	local ch = LP and LP.Character
	if ch and (ch:GetAttribute("PvP") == true or ch:GetAttribute("InCombat") == true) then return true end
	return (tick() - State.LastDamageTime < 15)
end

local function getNearestSafeZonePart(fromPos)
	local best, bestDist = nil, math.huge
	for _, part in ipairs(getSafeZoneParts()) do
		local d = (part.Position - fromPos).Magnitude
		if d < bestDist then bestDist = d; best = part end
	end
	return best, bestDist
end

-- ============================================================================
-- REMOTES & LAG OPTIMIZER
-- ============================================================================
local function getCommF() local rem = ReplicatedStorage:FindFirstChild("Remotes"); return rem and rem:FindFirstChild("CommF_") or nil end
local function getCommE() local rem = ReplicatedStorage:FindFirstChild("Remotes"); return rem and rem:FindFirstChild("CommE") or nil end
local function getNetRemote(name) local mod = ReplicatedStorage:FindFirstChild("Modules"); local net = mod and mod:FindFirstChild("Net"); return net and net:FindFirstChild(name) or nil end

local function optimizeInstance(inst)
	if not inst or not inst.Parent then return end
	if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") or inst:IsA("Explosion") then
		pcall(function() inst.Enabled = false end)
	elseif inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
		pcall(function() inst.Enabled = false end)
	elseif inst:IsA("BasePart") then
		pcall(function() inst.CastShadow = false; inst.Reflectance = 0; if inst.Material ~= Enum.Material.SmoothPlastic and not inst:IsA("Terrain") then inst.Material = Enum.Material.SmoothPlastic end end)
	elseif inst:IsA("Decal") or inst:IsA("Texture") then
		pcall(function() inst.Transparency = 1 end)
	end
end

local function applyAdvancedLagOptimizer(enabled)
	if State.LagDescConn then pcall(function() State.LagDescConn:Disconnect() end); State.LagDescConn = nil end
	if not enabled then
		if State.OriginalLighting then pcall(function() Lighting.GlobalShadows = State.OriginalLighting.GlobalShadows; Lighting.FogEnd = State.OriginalLighting.FogEnd end) end
		return
	end
	if not State.OriginalLighting then pcall(function() State.OriginalLighting = { GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd } end) end
	pcall(function()
		Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9
		for _, eff in ipairs(Lighting:GetChildren()) do if eff:IsA("PostEffect") or eff:IsA("Atmosphere") or eff:IsA("Clouds") then pcall(function() eff.Enabled = false end) end end
		local terr = Workspace:FindFirstChildOfClass("Terrain")
		if terr then terr.WaterWaveSize = 0; terr.WaterWaveSpeed = 0; terr.WaterReflectance = 0; terr.WaterTransparency = 0 end
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	task.spawn(function()
		local descendants = Workspace:GetDescendants()
		for i = 1, #descendants do if not State.Running or not Config.LagOptimization then break end; optimizeInstance(descendants[i]); if i % 300 == 0 then task.wait() end end
	end)
	State.LagDescConn = addConn(Workspace.DescendantAdded:Connect(function(desc) if State.Running and Config.LagOptimization then optimizeInstance(desc) end end))
	pushLog("Gelişmiş Lag Önleyici aktif!", "ok")
end

-- ============================================================================
-- FREEZE / STUN DETECTION + SILENT AIM %100 HOOK
-- ============================================================================
local function isTargetStunnedOrFrozen(model)
	if not model or not model.Parent then return false end
	local r = getRoot(model); local h = getHum(model); if not r or not h then return false end
	if r.Anchored or h.PlatformStand or h.WalkSpeed <= 3 then return true end
	if model:GetAttribute("Frozen") == true or model:GetAttribute("Stun") == true or model:GetAttribute("Busy") == true then return true end
	if model:FindFirstChild("Ice") or model:FindFirstChild("Frozen") or model:FindFirstChild("Stun") or model:FindFirstChild("IceCube") then return true end
	return false
end

local function getPredictedTargetCF(targetChar)
	local tr = getRoot(targetChar); if not tr then return nil end
	local vel = Vector3.zero; pcall(function() vel = tr.AssemblyLinearVelocity end)
	return CFrame.new(tr.Position + (vel * Config.SilentAimPrediction))
end

local function setupSilentAimHook()
	if State.MouseHooked or not LP then return end
	local ok, mouse = pcall(function() return LP:GetMouse() end)
	if not ok or not mouse or type(env.hookmetamethod) ~= "function" then return end
	local oldIndex
	local hooked = pcall(function()
		oldIndex = env.hookmetamethod(game, "__index", env.newcclosure(function(self, key)
			if State.Running and Config.SilentAim and not env.checkcaller() and self == mouse then
				local target = State.CurrentTarget
				if target and target.Parent and isAlive(target) then
					local tr = getRoot(target)
					if tr then
						if key == "Hit" then return getPredictedTargetCF(target) or tr.CFrame
						elseif key == "Target" then return tr end
					end
				end
			end
			return oldIndex(self, key)
		end))
	end)
	if hooked then State.MouseHooked = true; pushLog("Silent Aim (%100 Hit) hook aktif!", "ok") end
end

-- ============================================================================
-- WEAPON EQUIP & FAST ATTACK / KILL AURA
-- ============================================================================
local function matchWeaponTool(tool)
	if not tool or not tool:IsA("Tool") then return false end
	if Config.WeaponType == "All" then return true end
	local tip = tostring(tool.ToolTip or ""); local nm = string.lower(tool.Name)
	if Config.WeaponType == "Melee" then
		return tip == "Melee" or string.find(nm, "combat") or string.find(nm, "step") or string.find(nm, "karate") or string.find(nm, "claw") or string.find(nm, "superhuman") or string.find(nm, "godhuman") or string.find(nm, "sanguine")
	elseif Config.WeaponType == "Sword" then
		return tip == "Sword" or string.find(nm, "katana") or string.find(nm, "blade") or string.find(nm, "sword") or string.find(nm, "yoru") or string.find(nm, "cdk") or string.find(nm, "ttk")
	elseif Config.WeaponType == "Blox Fruit" then
		return tip == "Blox Fruit" or string.find(nm, "fruit")
	end
	return false
end

local function equipSelectedWeapon()
	local char = LP and LP.Character; local hum = getHum(char); if not char or not hum or hum.Health <= 0 then return nil end
	for _, ch in ipairs(char:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch) then return ch end end
	local bp = LP:FindFirstChildOfClass("Backpack")
	if bp then for _, ch in ipairs(bp:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch) then pcall(function() hum:EquipTool(ch) end); return ch end end end
	return char:FindFirstChildOfClass("Tool")
end

local function performFastAttack(targetChar, multiTargets)
	local now = tick(); if now - State.LastAttack < 0.12 then return end; State.LastAttack = now
	local tool = equipSelectedWeapon(); if tool then pcall(function() tool:Activate() end) end
	local regAtk = getNetRemote("RE/RegisterAttack"); local regHit = getNetRemote("RE/RegisterHit"); local tRoot = getRoot(targetChar)
	if regAtk and regAtk:IsA("RemoteEvent") then pcall(function() regAtk:FireServer(0) end) end
	if regHit and regHit:IsA("RemoteEvent") and tRoot then
		local extra = {}
		if type(multiTargets) == "table" then for _, m in ipairs(multiTargets) do local r = getRoot(m); if r and r ~= tRoot then table.insert(extra, { m, r }) end end end
		pcall(function() regHit:FireServer(tRoot, extra) end)
	end
end

-- ============================================================================
-- AUTO HAKI • INSTINCT • RACE V3 • RACE V4
-- ============================================================================
local function stepHakiAndRace()
	local now = tick(); if now - State.LastHakiCheck < Config.HakiCheckInterval then return end; State.LastHakiCheck = now
	local char = LP and LP.Character; if not char or not isAlive(char) then return end
	if Config.AutoBusoHaki and not char:FindFirstChild("HasBuso") then local commF = getCommF(); if commF then pcall(function() commF:InvokeServer("Buso") end) end end
	if Config.AutoInstinct then
		local obs = LP:FindFirstChild("PlayerGui") and LP.PlayerGui:FindFirstChild("Main")
		local kenActive = char:GetAttribute("Observation") == true or (obs and obs:FindFirstChild("ObservationActive") ~= nil)
		if not kenActive then local commE = getCommE(); if commE then pcall(function() commE:FireServer("Ken", true) end) end end
	end
	if Config.AutoRaceV3 and (now - State.LastV3 >= 3.0) then State.LastV3 = now; local commE = getCommE(); if commE then pcall(function() commE:FireServer("ActivateAbility") end) end end
	if Config.AutoRaceV4 and (now - State.LastV4 >= 2.5) then
		local transformed = char:FindFirstChild("RaceTransformed") ~= nil or char:GetAttribute("RaceTransformed") == true
		if not transformed then local awk = char:FindFirstChild("RaceEnergy"); if awk and awk:IsA("NumberValue") and awk.Value >= 1 then State.LastV4 = now; pressKey(SkillKeyCodes.Y, 0.08) end end
	end
end

-- ============================================================================
-- TARGETING • PRO DASH • ANTI-STUN • SMART SAFE ZONE • FREEZE PUNISH
-- ============================================================================
local function getNearbyTargets()
	local lc = LP and LP.Character; local lr = getRoot(lc); if not lc or not lr or not isAlive(lc) then return {} end
	local list = {}
	local function consider(model, isPlayer)
		if not model or model == lc or not model:IsA("Model") or not isAlive(model) then return end
		local r = getRoot(model); local h = getHum(model); if not r or not h then return end
		if isPlayer and Config.SkipSafeZoneTargets and isPositionInSafeZone(r.Position) then return end
		local d = (r.Position - lr.Position).Magnitude
		if d <= Config.AttackRange then table.insert(list, { model = model, root = r, hum = h, dist = d, frozen = isTargetStunnedOrFrozen(model) }) end
	end
	if Config.TargetType == "Players" or Config.TargetType == "Both" then for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then consider(plr.Character, true) end end end
	if Config.TargetType == "NPCs" or Config.TargetType == "Both" then local enemies = Workspace:FindFirstChild("Enemies"); if enemies then for _, npc in ipairs(enemies:GetChildren()) do consider(npc, false) end end end
	table.sort(list, function(a, b)
		if Config.AutoPunishFrozen and a.frozen ~= b.frozen then return a.frozen end
		if Config.TargetPriority == "LowestHP" then return a.hum.Health < b.hum.Health end
		return a.dist < b.dist
	end)
	return list
end

local function clearBehindHold() if State.BehindBodyPos then pcall(function() State.BehindBodyPos:Destroy() end); State.BehindBodyPos = nil end end

local function moveBehindTarget(targetChar, overrideDist)
	local lc = LP and LP.Character; local lr = getRoot(lc); local tr = getRoot(targetChar)
	if not lc or not lr or not tr then clearBehindHold(); return end
	local goalCF = tr.CFrame * CFrame.new(0, Config.BehindHeight, overrideDist or Config.BehindDistance)
	if not State.BehindBodyPos or State.BehindBodyPos.Parent ~= lr then
		clearBehindHold()
		local bp = Instance.new("BodyPosition"); bp.Name = "TefeciBehindBP"; bp.MaxForce = Vector3.new(1e6, 1e6, 1e6); bp.P = 32000; bp.D = 1800
		bp.Position = goalCF.Position; bp.Parent = lr; State.BehindBodyPos = bp
	else State.BehindBodyPos.Position = goalCF.Position end
	lr.CFrame = CFrame.lookAt(lr.Position, Vector3.new(tr.Position.X, lr.Position.Y, tr.Position.Z))
end

local function doProDash(targetChar)
	local now = tick(); if not State.Running or (now - State.LastDash) < 0.85 then return end; State.LastDash = now; State.Status = "PRO DASH"
	if Config.DashMode == "Key (Q)" or Config.DashMode == "Hybrid" then pressKey(SkillKeyCodes.Q, 0.06) end
	if Config.DashMode == "CFrame Dodge" or Config.DashMode == "Hybrid" then
		local lr = getRoot(LP and LP.Character)
		if lr then
			local tr = targetChar and getRoot(targetChar); local sideDir = (math.random(1, 2) == 1) and 1 or -1
			local dodgeOffset = tr and (CFrame.lookAt(lr.Position, tr.Position).RightVector * (14 * sideDir) + CFrame.lookAt(lr.Position, tr.Position).LookVector * -10) or (lr.CFrame.RightVector * (16 * sideDir))
			pcall(function() lr.CFrame = lr.CFrame + dodgeOffset end)
		end
	end
end

local function triggerBloxSkill(keyName, targetChar)
	if not State.Running then return false end
	local kc = SkillKeyCodes[string.upper(tostring(keyName or "Z"))]; if not kc then return false end
	if Config.AutoAimSkills and targetChar then
		local tr = getRoot(targetChar); local cam = Workspace.CurrentCamera
		if tr and cam then local pred = getPredictedTargetCF(targetChar); pcall(function() cam.CFrame = CFrame.lookAt(cam.CFrame.Position, pred and pred.Position or tr.Position) end) end
	end
	equipSelectedWeapon(); return pressKey(kc, 0.08)
end

local function stepAntiStunAndMovement()
	local lc = LP and LP.Character; local hum = getHum(lc); local lr = getRoot(lc); if not lc or not hum or hum.Health <= 0 then return end
	if Config.AntiStun then
		pcall(function()
			if hum.PlatformStand then hum.PlatformStand = false end; if hum.Sit then hum.Sit = false end
			for _, obj in ipairs(lc:GetDescendants()) do if (obj:IsA("BodyVelocity") or obj:IsA("BodyAngularVelocity") or obj:IsA("LinearVelocity")) and obj.Name ~= "TefeciBehindBP" then obj:Destroy() end end
			if hum.WalkSpeed < 16 then hum.WalkSpeed = Config.SpeedEnabled and Config.WalkSpeed or 20 end
		end)
	end
	if Config.SpeedEnabled and hum.WalkSpeed < Config.WalkSpeed then pcall(function() hum.WalkSpeed = Config.WalkSpeed end) end
	if Config.CombatNoClip and (Config.AutoBehind or Config.AutoPunishFrozen) then for _, p in ipairs(lc:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end end end

	State.InSafeZone = isLocalPlayerInSafeZone(); State.InPvP = detectPvPState()
	if Config.SmartSafeZone and lr then
		local hpPct = (hum.Health / math.max(hum.MaxHealth, 1)) * 100
		if State.IsRetreating then
			if hpPct >= Config.SafeReturnHP then
				State.IsRetreating = false; notifyUser("Smart Safe Zone", "Can doldu (%" .. math.floor(hpPct) .. "), savaşa dönülüyor!", "ok", 2.5)
			else
				State.Status = "SAFE RETREAT (HEALING)"; clearBehindHold()
				if not State.InSafeZone then
					local szPart, szDist = getNearestSafeZonePart(lr.Position)
					if szPart and szDist <= 1500 and not State.InPvP then pcall(function() lr.CFrame = szPart.CFrame + Vector3.new(0, 5, 0) end)
					elseif lr.Position.Y < 450 then pcall(function() lr.CFrame = lr.CFrame + Vector3.new(0, 140, 0) end) end
				end
			end
		elseif State.InPvP and hpPct <= Config.SafeEscapeHP then
			State.IsRetreating = true; clearBehindHold(); notifyUser("Smart Safe Zone", "PvP'de düşük can (%" .. math.floor(hpPct) .. ")! Güvenli alana kaçılıyor.", "warn", 3)
		end
	else State.IsRetreating = false end
end

local function stepCombat()
	local lc = LP and LP.Character; local hum = getHum(lc)
	if not lc or not hum or hum.Health <= 0 then clearBehindHold(); State.CurrentTarget = nil; State.TargetName = "None"; State.TargetDist = 0; State.TargetHP = 0; State.TargetFrozen = false; State.Status = "RESPAWNING"; return end
	if State.IsRetreating then clearBehindHold(); return end
	local targets = getNearbyTargets(); local top = targets[1]
	if not top then clearBehindHold(); State.CurrentTarget = nil; State.TargetName = "None"; State.TargetDist = 0; State.TargetHP = 0; State.TargetFrozen = false; State.Status = State.InSafeZone and "IN SAFE ZONE" or "STANDBY"; return end

	local target = top.model; State.CurrentTarget = target; State.TargetName = target.Name
	State.TargetDist = math.floor(top.dist * 10 + 0.5) / 10; State.TargetHP = math.floor(top.hum.Health + 0.5); State.TargetFrozen = top.frozen

	if Config.AutoSmartDash and ((hum.Health / math.max(hum.MaxHealth, 1)) * 100 <= Config.DashHealthThreshold) then doProDash(target) end

	if Config.AutoPunishFrozen and top.frozen then
		State.Status = "PUNISHING FROZEN!"; moveBehindTarget(target, 3.0)
		local multi = {}; for i = 1, math.min(#targets, 5) do table.insert(multi, targets[i].model) end
		performFastAttack(target, multi)
	elseif Config.AutoBehind then moveBehindTarget(target) else clearBehindHold() end

	if Config.AutoAttack or Config.KillAura then
		if not (Config.AutoPunishFrozen and top.frozen) then State.Status = Config.KillAura and "KILL AURA" or "ATTACKING" end
		local multi = {}; if Config.KillAura then for i = 1, math.min(#targets, 6) do table.insert(multi, targets[i].model) end end
		performFastAttack(target, multi)
	end

	if Config.AutoSkill then
		local now = tick()
		if now - State.LastSkill >= Config.SkillInterval then
			State.LastSkill = now; local keyToUse = Config.SelectedSkillKey
			if Config.SkillMode == "Cycle All" then keyToUse = SkillKeys[State.SkillIdx] or "Z"; State.SkillIdx = (State.SkillIdx % #SkillKeys) + 1 end
			if triggerBloxSkill(keyToUse, target) then State.Status = "SKILL [" .. tostring(keyToUse) .. "]" end
		end
	end
end

-- ============================================================================
-- PLAYER & ENEMY ESP
-- ============================================================================
local function removeESP(model) local gui = State.ESPObjects[model]; if gui then pcall(function() gui:Destroy() end) end; State.ESPObjects[model] = nil end

local function createESP(model, root, isPlayer)
	local gui = Instance.new("BillboardGui"); gui.Name = "TefeciBF_ESP"; gui.Size = UDim2.fromOffset(135, 24); gui.StudsOffset = Vector3.new(0, 3.2, 0)
	gui.MaxDistance = 1200; gui.AlwaysOnTop = true; gui.LightInfluence = 0; gui.Adornee = root; gui.Parent = safeUIParent()
	local lbl = Instance.new("TextLabel"); lbl.Name = "InfoLabel"; lbl.Size = UDim2.new(1, 0, 0, 14); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10; lbl.TextStrokeTransparency = 0.6; lbl.TextColor3 = isPlayer and Color3.fromRGB(255, 110, 110) or Color3.fromRGB(130, 220, 255); lbl.Text = model.Name; lbl.Parent = gui
	local back = Instance.new("Frame"); back.Name = "HealthBack"; back.Position = UDim2.new(0.15, 0, 0, 16); back.Size = UDim2.new(0.7, 0, 0, 3); back.BackgroundColor3 = Color3.fromRGB(30, 30, 30); back.BorderSizePixel = 0; back.Parent = gui
	local fill = Instance.new("Frame"); fill.Name = "HealthFill"; fill.Size = UDim2.fromScale(1, 1); fill.BackgroundColor3 = isPlayer and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(75, 225, 125); fill.BorderSizePixel = 0; fill.Parent = back
	State.ESPObjects[model] = gui; return gui
end

local function updateESP()
	if not State.Running then return end
	if not Config.PlayerESP and not Config.EnemyESP then for m in pairs(State.ESPObjects) do removeESP(m) end; return end
	local lr = getRoot(LP and LP.Character); if not lr then return end; local seen = {}
	if Config.PlayerESP then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and plr.Character and isAlive(plr.Character) then
				local r = getRoot(plr.Character); local h = getHum(plr.Character)
				if r and h and (r.Position - lr.Position).Magnitude <= 1200 then
					seen[plr.Character] = true
					local gui = State.ESPObjects[plr.Character]; if not gui or not gui.Parent then gui = createESP(plr.Character, r, true) end
					gui.Adornee = r; gui.InfoLabel.Text = string.format("%s • %.0fm%s", plr.DisplayName, (r.Position - lr.Position).Magnitude, isTargetStunnedOrFrozen(plr.Character) and " [FROZEN]" or "")
					gui.HealthBack.HealthFill.Size = UDim2.fromScale(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 1)
				end
			end
		end
	end
	if Config.EnemyESP then
		local enemies = Workspace:FindFirstChild("Enemies")
		if enemies then
			local list = {}
			for _, npc in ipairs(enemies:GetChildren()) do if isAlive(npc) then local r = getRoot(npc); if r then local d = (r.Position - lr.Position).Magnitude; if d <= 700 then table.insert(list, { m = npc, r = r, d = d }) end end end end
			table.sort(list, function(a, b) return a.d < b.d end)
			for i = 1, math.min(#list, 10) do
				local it = list[i]; local h = getHum(it.m); seen[it.m] = true
				local gui = State.ESPObjects[it.m]; if not gui or not gui.Parent then gui = createESP(it.m, it.r, false) end
				gui.Adornee = it.r; gui.InfoLabel.Text = string.format("%s • %.0fm%s", it.m.Name, it.d, isTargetStunnedOrFrozen(it.m) and " [FROZEN]" or "")
				if h then gui.HealthBack.HealthFill.Size = UDim2.fromScale(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 1) end
			end
		end
	end
	for m in pairs(State.ESPObjects) do if not seen[m] or not m.Parent or not isAlive(m) then removeESP(m) end end
end

-- ============================================================================
-- CONFIG SYSTEM (AUTO SAVE • AUTO LOAD • CREATE • DELETE)
-- ============================================================================
local function sanitizeCfgName(raw) if type(raw) ~= "string" then return "" end; return string.gsub(string.gsub(string.match(raw, "^%s*(.-)%s*$") or "", "[^%w_%-%s]", ""), "%s+", "_") end
local function hasFS() return type(writefile) == "function" and type(readfile) == "function" end
local function ensureCfgFolder() if type(makefolder) == "function" then pcall(function() if type(isfolder) ~= "function" or not isfolder(ConfigSystem.Folder) then makefolder(ConfigSystem.Folder) end end) end end

local function updateConfigStatusCard()
	if State.ConfigStatusCard then
		local active = ConfigSystem.Selected ~= "" and ConfigSystem.Selected or ConfigSystem.DefaultName
		pcall(State.ConfigStatusCard.Set, State.ConfigStatusCard, string.format("Active: %s | AutoSave: %s | AutoLoad: %s\nStatus: %s", active, Config.AutoSaveConfig and "ON" or "OFF", Config.AutoLoadLastConfig and "ON" or "OFF", ConfigSystem.Status), Config.AutoSaveConfig and "ok" or "accent")
	end
end

local function scanConfigs()
	ensureCfgFolder(); local list, seen = {}, {}
	if type(listfiles) == "function" then
		local ok, files = pcall(function() return listfiles(ConfigSystem.Folder) end)
		if ok and type(files) == "table" then for _, p in ipairs(files) do local fn = string.match(tostring(p), "([^/\\]+)%.json$"); if fn and not seen[fn] then seen[fn] = true; table.insert(list, fn) end end end
	end
	for n in pairs(ConfigSystem.Memory) do if not seen[n] then seen[n] = true; table.insert(list, n) end end
	table.sort(list); ConfigSystem.Presets = list; if #list > 0 and ConfigSystem.Selected == "" then ConfigSystem.Selected = list[1] end
	if UIControls.SavedConfig then UIControls.SavedConfig:Refresh(#list > 0 and list or { "None" }, true); if ConfigSystem.Selected ~= "" then UIControls.SavedConfig:Set(ConfigSystem.Selected, false) end end
end

local function syncUIFromConfig()
	State.IsLoadingConfig = true
	pcall(function()
		for k, ctrl in pairs(UIControls) do if Config[k] ~= nil and type(ctrl.Set) == "function" then ctrl:Set(Config[k], false) end end
		if State.Window and Themes[tostring(Config.Theme)] then State.Window:SetTheme(Config.Theme) end
		if State.QuickBarFrame then State.QuickBarFrame.Visible = Config.QuickSkillBar end
	end)
	State.IsLoadingConfig = false
end

local function saveConfigPreset(rawName, isAuto)
	local name = sanitizeCfgName(rawName); if name == "" then name = sanitizeCfgName(ConfigSystem.Selected) end; if name == "" or name == "None" then name = ConfigSystem.DefaultName end
	ensureCfgFolder(); local payload = {}; for k, v in pairs(Config) do if type(v) == "boolean" or type(v) == "number" or type(v) == "string" then payload[k] = v end end
	local jsonText = HttpService:JSONEncode(payload); ConfigSystem.Memory[name] = jsonText
	if hasFS() then pcall(function() writefile(ConfigSystem.Folder .. "/" .. name .. ".json", jsonText); writefile(ConfigSystem.LastFile, name) end) end
	ConfigSystem.Selected = name; ConfigSystem.Status = (isAuto and "Auto-Saved: " or "Saved: ") .. name; scanConfigs(); updateConfigStatusCard(); return true, ConfigSystem.Status
end

local function scheduleAutoSave(reason)
	if not State.Running or not Config.AutoSaveConfig or State.IsLoadingConfig then return end
	ConfigSystem.AutoSaveToken = ConfigSystem.AutoSaveToken + 1; local tok = ConfigSystem.AutoSaveToken
	task.delay(0.8, function()
		if not State.Running or not Config.AutoSaveConfig or tok ~= ConfigSystem.AutoSaveToken then return end
		local targetName = (ConfigSystem.Selected ~= "" and ConfigSystem.Selected ~= "None") and ConfigSystem.Selected or ConfigSystem.DefaultName
		local ok, msg = saveConfigPreset(targetName, true); if ok then pushLog(msg .. " (" .. tostring(reason or "Change") .. ")", "info") end
	end)
end

local function loadConfigPreset(rawName)
	local name = sanitizeCfgName(rawName ~= nil and rawName or ConfigSystem.Selected); if name == "" or name == "None" then return false, "No config selected" end
	local jsonText = ConfigSystem.Memory[name]
	if not jsonText and hasFS() then local ok, content = pcall(function() return readfile(ConfigSystem.Folder .. "/" .. name .. ".json") end); if ok and type(content) == "string" then jsonText = content end end
	if not jsonText then return false, "Not found: " .. name end
	local ok, decoded = pcall(function() return HttpService:JSONDecode(jsonText) end); if not ok or type(decoded) ~= "table" then return false, "Invalid JSON" end
	for k, v in pairs(decoded) do if Config[k] ~= nil and type(Config[k]) == type(v) then Config[k] = v end end
	if hasFS() then pcall(function() writefile(ConfigSystem.LastFile, name) end) end
	ConfigSystem.Selected = name; ConfigSystem.Status = "Loaded: " .. name; syncUIFromConfig(); applyAdvancedLagOptimizer(Config.LagOptimization); updateESP()
	if UIControls.SavedConfig then UIControls.SavedConfig:Set(name, false) end; updateConfigStatusCard(); return true, ConfigSystem.Status
end

local function deleteConfigPreset(rawName)
	local name = sanitizeCfgName(rawName ~= nil and rawName or ConfigSystem.Selected); if name == "" or name == "None" then return false, "No config selected" end
	ConfigSystem.Memory[name] = nil
	if type(delfile) == "function" then local path = ConfigSystem.Folder .. "/" .. name .. ".json"; pcall(function() if type(isfile) ~= "function" or isfile(path) then delfile(path) end end) end
	if ConfigSystem.Selected == name then ConfigSystem.Selected = "" end; ConfigSystem.Status = "Deleted: " .. name; scanConfigs(); updateConfigStatusCard(); return true, ConfigSystem.Status
end

local function unloadHub()
	if Config.AutoSaveConfig then local targetName = (ConfigSystem.Selected ~= "" and ConfigSystem.Selected ~= "None") and ConfigSystem.Selected or ConfigSystem.DefaultName; pcall(saveConfigPreset, targetName, true) end
	State.Running = false; clearBehindHold()
	for i = 1, #State.Conns do if State.Conns[i] then pcall(function() State.Conns[i]:Disconnect() end) end end; State.Conns = {}
	for i = 1, #State.Threads do local th = State.Threads[i]; if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end end; State.Threads = {}
	for m in pairs(State.ESPObjects) do removeESP(m) end
	if State.QuickBarFrame then pcall(function() State.QuickBarFrame:Destroy() end) end
	if State.Window then pcall(State.Window.Destroy, State.Window) end
	if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub

-- ============================================================================
-- QUICK SKILL BAR (Z / X / C / V / F)
-- ============================================================================
local function buildQuickSkillBar(parentGui)
	local qb = Instance.new("Frame"); qb.Name = "BFQuickSkillBar"; qb.Size = UDim2.new(0, 146, 0, 102); qb.AnchorPoint = Vector2.new(1, 0.5)
	qb.Position = UDim2.new(1, -10, 0.5, 0); qb.BackgroundColor3 = Palette.Panel; qb.BackgroundTransparency = 0.1; qb.BorderSizePixel = 0; qb.Visible = Config.QuickSkillBar; qb.ZIndex = 45; qb.Parent = parentGui
	State.QuickBarFrame = qb; Instance.new("UICorner", qb).CornerRadius = UDim.new(0, 8); addInkStroke(qb, 1.8)
	local gridHold = Instance.new("Frame"); gridHold.Size = UDim2.new(1, -10, 1, -10); gridHold.Position = UDim2.new(0, 5, 0, 5); gridHold.BackgroundTransparency = 1; gridHold.Parent = qb
	local gl = Instance.new("UIGridLayout"); gl.CellSize = UDim2.new(0, 42, 0, 42); gl.CellPadding = UDim2.new(0, 4, 0, 4); gl.Parent = gridHold
	for _, keyName in ipairs(SkillKeys) do
		local b = Instance.new("TextButton"); b.Text = keyName; b.Font = Fonts.Bold; b.TextSize = 13; b.TextColor3 = Palette.Text; b.BackgroundColor3 = Palette.Card; b.BorderSizePixel = 0; b.Parent = gridHold
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6); addInkStroke(b, 1.4)
		addConn(b.MouseButton1Click:Connect(function() if State.Running then triggerBloxSkill(keyName, State.CurrentTarget) end end))
	end
	local qbDragging, qbDragStart, qbStartPos = false, nil, nil
	addConn(qb.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then qbDragging = true; qbDragStart = inp.Position; qbStartPos = qb.Position end end))
	addConn(UserInputService.InputChanged:Connect(function(inp) if qbDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then local d = inp.Position - qbDragStart; qb.Position = UDim2.new(qbStartPos.X.Scale, qbStartPos.X.Offset + d.X, qbStartPos.Y.Scale, qbStartPos.Y.Offset + d.Y) end end))
	addConn(UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then qbDragging = false end end))
end

-- ============================================================================
-- PENCERE & SEKMELER
-- ============================================================================
local win = TefeciUI:CreateWindow({
	Title = "TEFECİ HUB • BLOX FRUITS AAA+",
	Subtitle = "Smart Safe Zone • Silent Aim %100 • Freeze Punish • Anti-Stun",
	Width = 650,
	Height = 420,
	OnFpsSample = function(fps, ping)
		State.PingMs = ping
		if Config.AutoLagOptimizer and not Config.LagOptimization then
			if fps > 0 and fps < 28 then
				State.LowFpsStreak = State.LowFpsStreak + 1
				if State.LowFpsStreak >= 3 then
					State.LowFpsStreak = 0; Config.LagOptimization = true
					if UIControls.LagOptimization then UIControls.LagOptimization:Set(true, false) end
					applyAdvancedLagOptimizer(true)
					notifyUser("Auto Lag Optimizer", "Düşük FPS (" .. fps .. ") algılandı, Gelişmiş Lag Önleyici açıldı!", "warn", 3)
					scheduleAutoSave("AutoLagTrigger")
				end
			else State.LowFpsStreak = 0 end
		end
	end,
})
State.Window = win

local tCombat = win:AddTab("Combat", "sword", { Searchable = true })
local tSkills = win:AddTab("Skills & Aim", "crown", { Searchable = true })
local tHaki   = win:AddTab("Haki & V3/V4", "shield", { Searchable = true })
local tMove   = win:AddTab("Safe & Move", "zap", { Searchable = true })
local tCfg    = win:AddTab("System", "settings", { Searchable = true })

State.StatusCard = tCombat:AddStatusCard("Combat Status", "STANDBY • PvP: OFF • Target: None", 68, "swords", "accent")
State.HakiStatusCard = tHaki:AddStatusCard("Haki & Race Status", "Buso: - | V4: -", 62, "shield", "accent")
State.ConfigStatusCard = tCfg:AddStatusCard("Config & Auto-Save", "Ready", 66, "backpack", "ok")
State.LogBox = tCfg:AddLogBox("Activity Log", 96, "terminal")

-- COMBAT TAB
UIControls.AutoAttack = tCombat:AddToggle("Auto Attack (Fast M1)", Config.AutoAttack, function(v) Config.AutoAttack = v; scheduleAutoSave("AutoAttack") end, "sword")
UIControls.KillAura = tCombat:AddToggle("Kill Aura (Multi-Target NPC/Player)", Config.KillAura, function(v) Config.KillAura = v; scheduleAutoSave("KillAura") end, "swords")
UIControls.AutoPunishFrozen = tCombat:AddToggle("Auto Punish Frozen/Stun (Ice -> M1)", Config.AutoPunishFrozen, function(v) Config.AutoPunishFrozen = v; scheduleAutoSave("AutoPunishFrozen") end, "zap")
UIControls.WeaponType = tCombat:AddToggleGroup({ "Melee", "Sword", "Blox Fruit", "All" }, 1, function(w) Config.WeaponType = w; scheduleAutoSave("WeaponType") end)
UIControls.TargetType = tCombat:AddToggleGroup({ "Players", "NPCs", "Both" }, 3, function(t) Config.TargetType = t; scheduleAutoSave("TargetType") end)
UIControls.TargetPriority = tCombat:AddToggleGroup({ "Closest", "LowestHP" }, 1, function(p) Config.TargetPriority = p; scheduleAutoSave("TargetPriority") end)
UIControls.AutoBehind = tCombat:AddToggle("Auto Behind Target", Config.AutoBehind, function(v) Config.AutoBehind = v; if not v then clearBehindHold() end; scheduleAutoSave("AutoBehind") end, "compass")
UIControls.BehindDistance = tCombat:AddSlider("Behind Distance", 2, 12, Config.BehindDistance, " studs", function(v) Config.BehindDistance = v; scheduleAutoSave("BehindDistance") end, "radar")
UIControls.BehindHeight = tCombat:AddSlider("Behind Height Offset", -4, 10, Config.BehindHeight, " studs", function(v) Config.BehindHeight = v; scheduleAutoSave("BehindHeight") end, "compass")
UIControls.AttackRange = tCombat:AddSlider("Target Range", 15, 140, Config.AttackRange, " studs", function(v) Config.AttackRange = v; scheduleAutoSave("AttackRange") end, "radar")
UIControls.AutoSmartDash = tCombat:AddToggle("Auto Pro Dash (Damage/Low HP)", Config.AutoSmartDash, function(v) Config.AutoSmartDash = v; scheduleAutoSave("AutoSmartDash") end, "zap")
UIControls.DashMode = tCombat:AddToggleGroup({ "Key (Q)", "CFrame Dodge", "Hybrid" }, 3, function(m) Config.DashMode = m; scheduleAutoSave("DashMode") end)
UIControls.DashHealthThreshold = tCombat:AddSlider("Dash HP Threshold", 15, 85, Config.DashHealthThreshold, "%", function(v) Config.DashHealthThreshold = v; scheduleAutoSave("DashHealthThreshold") end, "shield")

-- SKILLS & AIM & ESP TAB
UIControls.SilentAim = tSkills:AddToggle("Silent Aim (%100 Hit - Player/NPC)", Config.SilentAim, function(v) Config.SilentAim = v; if v then setupSilentAimHook() end; scheduleAutoSave("SilentAim") end, "crown")
UIControls.SilentAimPrediction = tSkills:AddSlider("Silent Aim Prediction", 0, 0.35, Config.SilentAimPrediction, "s", function(v) Config.SilentAimPrediction = v; scheduleAutoSave("SilentAimPrediction") end, "radar")
UIControls.AutoAimSkills = tSkills:AddToggle("Auto Aim Camera at Target", Config.AutoAimSkills, function(v) Config.AutoAimSkills = v; scheduleAutoSave("AutoAimSkills") end, "radar")
UIControls.AutoSkill = tSkills:AddToggle("Auto Skill (Z/X/C/V/F)", Config.AutoSkill, function(v) Config.AutoSkill = v; scheduleAutoSave("AutoSkill") end, "crown")
UIControls.SkillMode = tSkills:AddToggleGroup({ "Cycle All", "Single Key" }, 1, function(m) Config.SkillMode = m; scheduleAutoSave("SkillMode") end)
UIControls.SelectedSkillKey = tSkills:AddDropdown("Single Skill Key", SkillKeys, function(k) Config.SelectedSkillKey = k; scheduleAutoSave("SelectedSkillKey") end, "sword")
UIControls.SkillInterval = tSkills:AddSlider("Skill Interval", 0.2, 3.0, Config.SkillInterval, "s", function(v) Config.SkillInterval = v; scheduleAutoSave("SkillInterval") end, "settings")
UIControls.QuickSkillBar = tSkills:AddToggle("Quick Skill Bar", Config.QuickSkillBar, function(v) Config.QuickSkillBar = v; if State.QuickBarFrame then State.QuickBarFrame.Visible = v end; scheduleAutoSave("QuickSkillBar") end, "zap")
UIControls.PlayerESP = tSkills:AddToggle("Player ESP (Frozen Tag)", Config.PlayerESP, function(v) Config.PlayerESP = v; updateESP(); scheduleAutoSave("PlayerESP") end, "radar")
UIControls.EnemyESP = tSkills:AddToggle("Enemy / Boss ESP", Config.EnemyESP, function(v) Config.EnemyESP = v; updateESP(); scheduleAutoSave("EnemyESP") end, "radar")

-- HAKI & V3/V4 TAB
UIControls.AutoBusoHaki = tHaki:AddToggle("Auto Buso Haki (Aura)", Config.AutoBusoHaki, function(v) Config.AutoBusoHaki = v; scheduleAutoSave("AutoBusoHaki") end, "shield")
UIControls.AutoInstinct = tHaki:AddToggle("Auto Instinct (Ken Haki)", Config.AutoInstinct, function(v) Config.AutoInstinct = v; scheduleAutoSave("AutoInstinct") end, "radar")
UIControls.AutoRaceV3 = tHaki:AddToggle("Auto Race V3", Config.AutoRaceV3, function(v) Config.AutoRaceV3 = v; scheduleAutoSave("AutoRaceV3") end, "zap")
UIControls.AutoRaceV4 = tHaki:AddToggle("Auto Race V4 (Awakening)", Config.AutoRaceV4, function(v) Config.AutoRaceV4 = v; scheduleAutoSave("AutoRaceV4") end, "crown")
UIControls.HakiCheckInterval = tHaki:AddSlider("Haki/Race Check Interval", 0.5, 5, Config.HakiCheckInterval, "s", function(v) Config.HakiCheckInterval = v; scheduleAutoSave("HakiCheckInterval") end, "settings")

-- SAFE ZONE & MOVEMENT TAB
UIControls.SmartSafeZone = tMove:AddToggle("Smart Safe Zone (Auto PvP Detect)", Config.SmartSafeZone, function(v) Config.SmartSafeZone = v; if not v then State.IsRetreating = false end; scheduleAutoSave("SmartSafeZone") end, "shield")
UIControls.SkipSafeZoneTargets = tMove:AddToggle("Skip SafeZone Targets", Config.SkipSafeZoneTargets, function(v) Config.SkipSafeZoneTargets = v; scheduleAutoSave("SkipSafeZoneTargets") end, "shield")
UIControls.SafeEscapeHP = tMove:AddSlider("Safe Escape HP %", 10, 60, Config.SafeEscapeHP, "%", function(v) Config.SafeEscapeHP = v; scheduleAutoSave("SafeEscapeHP") end, "alerttriangle")
UIControls.SafeReturnHP = tMove:AddSlider("Safe Return HP %", 40, 100, Config.SafeReturnHP, "%", function(v) Config.SafeReturnHP = v; scheduleAutoSave("SafeReturnHP") end, "shield")
UIControls.AntiStun = tMove:AddToggle("Anti-Stun & Anti-Knockback", Config.AntiStun, function(v) Config.AntiStun = v; scheduleAutoSave("AntiStun") end, "shield")
UIControls.SpeedEnabled = tMove:AddToggle("WalkSpeed Booster", Config.SpeedEnabled, function(v) Config.SpeedEnabled = v; scheduleAutoSave("SpeedEnabled") end, "zap")
UIControls.WalkSpeed = tMove:AddSlider("WalkSpeed", 16, 150, Config.WalkSpeed, "", function(v) Config.WalkSpeed = v; scheduleAutoSave("WalkSpeed") end, "settings")
UIControls.InfGeppo = tMove:AddToggle("Infinite Geppo (Sky Jump)", Config.InfGeppo, function(v) Config.InfGeppo = v; scheduleAutoSave("InfGeppo") end, "compass")
UIControls.CombatNoClip = tMove:AddToggle("Combat NoClip (Behind/Punish)", Config.CombatNoClip, function(v) Config.CombatNoClip = v; scheduleAutoSave("CombatNoClip") end, "shield")

-- SYSTEM TAB
UIControls.Theme = tCfg:AddDropdown("Theme", { "CyberBlue", "Crimson", "Emerald", "Gold", "Amethyst" }, function(themeName) Config.Theme = themeName; win:SetTheme(themeName); scheduleAutoSave("Theme") end, "palette")
UIControls.AutoLagOptimizer = tCfg:AddToggle("Auto Lag Optimizer (FPS < 28)", Config.AutoLagOptimizer, function(v) Config.AutoLagOptimizer = v; scheduleAutoSave("AutoLagOptimizer") end, "zap")
UIControls.LagOptimization = tCfg:AddToggle("Gelişmiş Lag Önleyici (Manuel)", Config.LagOptimization, function(v) Config.LagOptimization = v; applyAdvancedLagOptimizer(v); scheduleAutoSave("LagOptimization") end, "zap")
UIControls.AutoSaveConfig = tCfg:AddToggle("Auto Save Config", Config.AutoSaveConfig, function(v) Config.AutoSaveConfig = v; updateConfigStatusCard(); if v then scheduleAutoSave("AutoSaveEnabled") end end, "backpack")
UIControls.AutoLoadLastConfig = tCfg:AddToggle("Auto Load Config on Startup", Config.AutoLoadLastConfig, function(v) Config.AutoLoadLastConfig = v; updateConfigStatusCard(); scheduleAutoSave("AutoLoadLastConfig") end, "compass")

scanConfigs()
UIControls.SavedConfig = tCfg:AddDropdown("Saved Config", #ConfigSystem.Presets > 0 and ConfigSystem.Presets or { "None" }, function(p) if p ~= "None" then ConfigSystem.Selected = p; updateConfigStatusCard() end end, "backpack")
local cfgNameInput = tCfg:AddInput("Yeni Config Adı (ör: Ice_PvP)", function(t) ConfigSystem.SaveNameInput = tostring(t or "") end, "info")
tCfg:AddButton("Config Oluştur / Kaydet", function()
	local targetName = sanitizeCfgName(cfgNameInput.Text ~= "" and cfgNameInput.Text or ConfigSystem.SaveNameInput)
	local _, msg = saveConfigPreset(targetName, false); notifyUser("Config", msg, "ok", 2)
end, "ok", "backpack")
tCfg:AddButton("Seçili Config Yükle", function() local okL, msg = loadConfigPreset(ConfigSystem.Selected); notifyUser("Config", msg, okL and "ok" or "warn", 2) end, "ok", "compass")
tCfg:AddButton("Seçili Config Sil", function() local okD, msg = deleteConfigPreset(ConfigSystem.Selected); notifyUser("Config", msg, okD and "warn" or "err", 2) end, "warn", "x")
tCfg:AddButton("Unload Hub", unloadHub, "err", "info")

-- ============================================================================
-- DÖNGÜLER & HOOKLAR
-- ============================================================================
local function hookDamageDash(char)
	local hum = getHum(char); if not hum then return end
	State.LastHealth = hum.Health
	addConn(hum.HealthChanged:Connect(function(newHp)
		if not State.Running then return end
		if State.LastHealth and newHp < State.LastHealth then
			State.LastDamageTime = tick()
			if Config.AutoSmartDash then doProDash(State.CurrentTarget) end
		end
		State.LastHealth = newHp
	end))
end

if LP and LP.Character then hookDamageDash(LP.Character) end
if LP then addConn(LP.CharacterAdded:Connect(function(c) if State.Running then clearBehindHold(); State.IsRetreating = false; task.wait(0.2); hookDamageDash(c) end end)) end

addConn(UserInputService.JumpRequest:Connect(function()
	if State.Running and Config.InfGeppo then
		local hum = getHum(LP and LP.Character)
		if hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end))

buildQuickSkillBar(safeUIParent())
setupSilentAimHook()

if hasFS() and Config.AutoLoadLastConfig then
	local okL, last = pcall(function() return readfile(ConfigSystem.LastFile) end)
	local targetPreset = (okL and type(last) == "string" and sanitizeCfgName(last) ~= "") and sanitizeCfgName(last) or ConfigSystem.DefaultName
	local loaded, msg = loadConfigPreset(targetPreset)
	if loaded then notifyUser("Auto Load", msg, "ok", 2.5) end
end
updateConfigStatusCard()

addConn(RunService.Heartbeat:Connect(function() if State.Running then stepAntiStunAndMovement() end end))
spawnLoop(function() while State.Running do stepCombat(); task.wait(0.08) end end)
spawnLoop(function() while State.Running do stepHakiAndRace(); task.wait(0.35) end end)
spawnLoop(function() while State.Running do if Config.PlayerESP or Config.EnemyESP then pcall(updateESP) end; task.wait(0.55) end end)
spawnLoop(function()
	while State.Running do
		task.wait(0.8); if not State.Running then break end
		local frz = State.TargetFrozen and " [FROZEN!]" or ""
		local txt = string.format("%s | PvP: %s | SafeZone: %s\nTarget: %s%s (%.1fm) | HP: %d | Ping: %dms",
			State.Status, State.InPvP and "ON" or "OFF", State.InSafeZone and "YES" or "NO",
			State.TargetName, frz, State.TargetDist, State.TargetHP, State.PingMs)
		if State.StatusCard then pcall(State.StatusCard.Set, State.StatusCard, txt, State.IsRetreating and "err" or (State.TargetFrozen and "ok" or (State.Status ~= "STANDBY" and "warn" or "accent"))) end
		local c = LP and LP.Character; local buso = c and c:FindFirstChild("HasBuso") ~= nil
		local v4 = c and (c:FindFirstChild("RaceTransformed") ~= nil or c:GetAttribute("RaceTransformed") == true)
		local hTxt = string.format("Buso: %s | Instinct: %s | V3: %s | V4: %s",
			buso and "ACTIVE" or "OFF", Config.AutoInstinct and "AUTO" or "OFF", Config.AutoRaceV3 and "AUTO" or "OFF", v4 and "TRANSFORMED" or (Config.AutoRaceV4 and "READY" or "OFF"))
		if State.HakiStatusCard then pcall(State.HakiStatusCard.Set, State.HakiStatusCard, hTxt, buso and "ok" or "warn") end
	end
end)
