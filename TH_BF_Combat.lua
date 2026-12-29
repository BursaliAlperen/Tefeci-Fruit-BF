-- TEFECİ HUB | BLOX FRUITS COMBAT V2.3 (TEFECİ UI v2.0.2 FIXED)
-- Fixed TefeciUI._theme • No <25% HP Retreat • Hold-Skill • 2nd-Order Pred • SafeZone Guard • Logs

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local LogService = game:GetService("LogService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")
local VIM = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer or (Players:GetPropertyChangedSignal("LocalPlayer"):Wait() and Players.LocalPlayer)
local PG = LP and (LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10))
local HUB_TAG = "_TFHub_BF_Combat_V2_Cleanup"
local CAM_BIND = "TFHubDynamicCamLock"

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env[HUB_TAG]) == "function" then pcall(env[HUB_TAG]) end

-- ============================================================================
-- TEFECİ UI Library v2.0.2 (TefeciUI._theme Düzeltmeli)
-- ============================================================================
local LOGO_URL = "https://tefeci-hub.ai.studio/assets/aistudio/ddaeba1e-6d86-4373-a208-e09d1b08dbe4_8a7ae0b7.jpeg"
local LOGO_CACHE_FILE = "tefecihub_th_logo.jpg"

local THEMES = {
  ["TH Neon"] = {
    Bg = Color3.fromRGB(7, 11, 13), Sidebar = Color3.fromRGB(10, 16, 19), Surface = Color3.fromRGB(15, 23, 27),
    SurfaceHover = Color3.fromRGB(22, 34, 40), Stroke = Color3.fromRGB(34, 62, 68), Accent = Color3.fromRGB(16, 185, 129),
    Accent2 = Color3.fromRGB(6, 182, 212), AccentText = Color3.fromRGB(4, 14, 12), Text = Color3.fromRGB(244, 252, 250),
    Muted = Color3.fromRGB(148, 178, 175), Dim = Color3.fromRGB(92, 118, 118), OffBg = Color3.fromRGB(28, 38, 42),
    Success = Color3.fromRGB(52, 211, 153), Warning = Color3.fromRGB(251, 191, 36), Error = Color3.fromRGB(251, 113, 133),
  },
  ["Amethyst"] = {
    Bg = Color3.fromRGB(10, 8, 15), Sidebar = Color3.fromRGB(15, 12, 22), Surface = Color3.fromRGB(22, 18, 32),
    SurfaceHover = Color3.fromRGB(32, 26, 46), Stroke = Color3.fromRGB(68, 48, 98), Accent = Color3.fromRGB(168, 85, 247),
    Accent2 = Color3.fromRGB(236, 72, 153), AccentText = Color3.fromRGB(255, 255, 255), Text = Color3.fromRGB(250, 245, 255),
    Muted = Color3.fromRGB(182, 168, 206), Dim = Color3.fromRGB(116, 102, 140), OffBg = Color3.fromRGB(38, 32, 52),
    Success = Color3.fromRGB(52, 211, 153), Warning = Color3.fromRGB(251, 191, 36), Error = Color3.fromRGB(251, 113, 133),
  },
  ["Crimson"] = {
    Bg = Color3.fromRGB(14, 8, 10), Sidebar = Color3.fromRGB(20, 11, 14), Surface = Color3.fromRGB(28, 16, 20),
    SurfaceHover = Color3.fromRGB(40, 22, 28), Stroke = Color3.fromRGB(92, 38, 50), Accent = Color3.fromRGB(244, 63, 94),
    Accent2 = Color3.fromRGB(251, 146, 60), AccentText = Color3.fromRGB(255, 255, 255), Text = Color3.fromRGB(255, 245, 247),
    Muted = Color3.fromRGB(204, 166, 174), Dim = Color3.fromRGB(134, 98, 106), OffBg = Color3.fromRGB(46, 28, 34),
    Success = Color3.fromRGB(52, 211, 153), Warning = Color3.fromRGB(251, 191, 36), Error = Color3.fromRGB(251, 113, 133),
  },
  ["Solar Gold"] = {
    Bg = Color3.fromRGB(13, 11, 7), Sidebar = Color3.fromRGB(19, 16, 10), Surface = Color3.fromRGB(28, 24, 15),
    SurfaceHover = Color3.fromRGB(40, 34, 21), Stroke = Color3.fromRGB(96, 76, 32), Accent = Color3.fromRGB(245, 158, 11),
    Accent2 = Color3.fromRGB(253, 224, 71), AccentText = Color3.fromRGB(18, 14, 4), Text = Color3.fromRGB(255, 251, 238),
    Muted = Color3.fromRGB(206, 192, 156), Dim = Color3.fromRGB(138, 126, 94), OffBg = Color3.fromRGB(46, 40, 26),
    Success = Color3.fromRGB(52, 211, 153), Warning = Color3.fromRGB(251, 191, 36), Error = Color3.fromRGB(251, 113, 133),
  },
  ["Obsidian White"] = {
    Bg = Color3.fromRGB(9, 9, 12), Sidebar = Color3.fromRGB(14, 14, 18), Surface = Color3.fromRGB(20, 20, 26),
    SurfaceHover = Color3.fromRGB(30, 30, 38), Stroke = Color3.fromRGB(54, 54, 68), Accent = Color3.fromRGB(255, 255, 255),
    Accent2 = Color3.fromRGB(180, 180, 198), AccentText = Color3.fromRGB(8, 8, 12), Text = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(165, 165, 182), Dim = Color3.fromRGB(110, 110, 126), OffBg = Color3.fromRGB(36, 36, 46),
    Success = Color3.fromRGB(52, 211, 153), Warning = Color3.fromRGB(251, 191, 36), Error = Color3.fromRGB(251, 113, 133),
  },
}

local ICON_GLYPHS = {
  home = "⌂", farm = "✦", pvp = "⚔", combat = "⚔", aim = "◎", esp = "◉",
  settings = "⚙", config = "☰", player = "◈", world = "◐", key = "⚿",
  shield = "⛨", bolt = "⚡", globe = "◎", bell = "●", code = "</>",
  star = "★", fire = "◆", money = "$", search = "⌕", info = "i", wind = "≋",
}

local TefeciUI = {
  Version = "2.0.2", Themes = THEMES, Flags = {}, _themeName = "TH Neon", _theme = THEMES["TH Neon"],
  _screen = nil, _notifyHolder = nil, _conns = {}, _themeCallbacks = {},
}

local function uiConnect(signal, fn) local c = signal:Connect(fn); table.insert(TefeciUI._conns, c); return c end
local function onTheme(fn) table.insert(TefeciUI._themeCallbacks, fn); pcall(fn, TefeciUI._theme) end
local function corner(inst, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 10); c.Parent = inst; return c end
local function stroke(inst, color, thick, transp)
  local s = Instance.new("UIStroke"); s.Color = color or TefeciUI._theme.Stroke; s.Thickness = thick or 1
  s.Transparency = transp or 0; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = inst; return s
end
local function grad(inst, c1, c2, rot)
  local g = Instance.new("UIGradient"); g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2) })
  g.Rotation = rot or 35; g.Parent = inst; return g
end
local function tween(inst, props, dur, style)
  local tw = TweenService:Create(inst, TweenInfo.new(dur or 0.2, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
  tw:Play(); return tw
end
local function iconOf(name) if not name then return "◆" end; return ICON_GLYPHS[string.lower(tostring(name))] or tostring(name) end

local function mountGui(gui)
  if type(gethui) == "function" then local ok = pcall(function() gui.Parent = gethui() end); if ok and gui.Parent then return true end end
  local okC = pcall(function() gui.Parent = CoreGui end); if okC and gui.Parent then return true end
  if PG then gui.Parent = PG; return gui.Parent ~= nil end
  return false
end

local function resolveLogoAsset()
  local customFn = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset)
  if not customFn then return nil end
  local ok, asset = pcall(function()
    if type(isfile) == "function" and type(writefile) == "function" then
      if not isfile(LOGO_CACHE_FILE) then local bytes = game:HttpGet(LOGO_URL); if type(bytes) == "string" and #bytes > 500 then writefile(LOGO_CACHE_FILE, bytes) end end
      if isfile(LOGO_CACHE_FILE) then return customFn(LOGO_CACHE_FILE) end
    end
    return nil
  end)
  return (ok and type(asset) == "string" and #asset > 0) and asset or nil
end

local function createLogoBadge(parent, size)
  local holder = Instance.new("Frame"); holder.Size = UDim2.new(0, size, 0, size); holder.BackgroundColor3 = Color3.fromRGB(6, 12, 14)
  holder.BorderSizePixel = 0; holder.ClipsDescendants = true; holder.Parent = parent; corner(holder, math.floor(size * 0.28))
  local st = stroke(holder, TefeciUI._theme.Accent, 1.3, 0.25); local stGrad = grad(st, TefeciUI._theme.Accent2, TefeciUI._theme.Accent, 45)
  local asset = resolveLogoAsset()
  if asset then
    local img = Instance.new("ImageLabel"); img.Size = UDim2.new(1, 0, 1, 0); img.BackgroundTransparency = 1; img.Image = asset; img.ScaleType = Enum.ScaleType.Crop; img.Parent = holder; corner(img, math.floor(size * 0.28))
  else
    local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextSize = math.floor(size * 0.46); lbl.TextColor3 = Color3.new(1, 1, 1); lbl.Text = "TH"; lbl.Parent = holder
    local lg = grad(lbl, TefeciUI._theme.Accent2, TefeciUI._theme.Accent, 30); onTheme(function(th) lg.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, th.Accent2), ColorSequenceKeypoint.new(1, th.Accent) }) end)
  end
  onTheme(function(th) stGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, th.Accent2), ColorSequenceKeypoint.new(1, th.Accent) }) end)
  return holder
end

local function makeDraggable(handle, target)
  local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
  uiConnect(handle.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      dragging = true; dragInput = input; dragStart = input.Position; startPos = target.Position; moved = false
    end
  end)
  uiConnect(UserInputService.InputChanged, function(input)
    if dragging and input == dragInput then
      local d = input.Position - dragStart; if d.Magnitude > 6 then moved = true end
      target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
  end)
  uiConnect(UserInputService.InputEnded, function(input) if input == dragInput then dragging = false; dragInput = nil end end)
  return function() return moved end
end

function TefeciUI:SetTheme(themeName)
  local t = THEMES[themeName]; if not t then return false end
  self._themeName = themeName; self._theme = t; for _, cb in ipairs(self._themeCallbacks) do pcall(cb, t) end; return true
end
function TefeciUI:Destroy()
  for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end; self._conns = {}; self._themeCallbacks = {}
  if self._screen then pcall(function() self._screen:Destroy() end); self._screen = nil; self._notifyHolder = nil end
end
function TefeciUI:_ensureNotifyHolder()
  if self._notifyHolder and self._notifyHolder.Parent then return self._notifyHolder end
  if not self._screen then local sg = Instance.new("ScreenGui"); sg.Name = "TefeciUI_v2"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 999995; mountGui(sg); self._screen = sg end
  local holder = Instance.new("Frame"); holder.Name = "Notifications"; holder.AnchorPoint = Vector2.new(1, 1); holder.Position = UDim2.new(1, -18, 1, -18); holder.Size = UDim2.new(0, 280, 1, -36); holder.BackgroundTransparency = 1; holder.Parent = self._screen
  local list = Instance.new("UIListLayout"); list.SortOrder = Enum.SortOrder.LayoutOrder; list.VerticalAlignment = Enum.VerticalAlignment.Bottom; list.Padding = UDim.new(0, 8); list.Parent = holder
  self._notifyHolder = holder; return holder
end
function TefeciUI:Notify(opts)
  opts = opts or {}; local th = self._theme; local kind = string.lower(tostring(opts.Type or "info"))
  local barColor = (kind == "success" and th.Success) or (kind == "warning" and th.Warning) or (kind == "error" and th.Error) or th.Accent
  local dur = tonumber(opts.Duration) or 3.0; local holder = self:_ensureNotifyHolder()
  local card = Instance.new("Frame"); card.Size = UDim2.new(1, 0, 0, 0); card.AutomaticSize = Enum.AutomaticSize.Y; card.BackgroundColor3 = th.Bg; card.BackgroundTransparency = 0.04; card.BorderSizePixel = 0; card.ClipsDescendants = true; card.Parent = holder; corner(card, 12); stroke(card, barColor, 1, 0.35)
  local inner = Instance.new("Frame"); inner.Size = UDim2.new(1, 0, 0, 0); inner.AutomaticSize = Enum.AutomaticSize.Y; inner.BackgroundTransparency = 1; inner.Parent = card
  local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 12); pad.PaddingRight = UDim.new(0, 12); pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 10); pad.Parent = inner
  local ll = Instance.new("UIListLayout"); ll.Padding = UDim.new(0, 3); ll.Parent = inner
  local tLbl = Instance.new("TextLabel"); tLbl.Size = UDim2.new(1, 0, 0, 16); tLbl.BackgroundTransparency = 1; tLbl.Font = Enum.Font.GothamBold; tLbl.TextSize = 12; tLbl.TextColor3 = th.Text; tLbl.TextXAlignment = Enum.TextXAlignment.Left; tLbl.Text = tostring(opts.Title or "TEFECİ HUB"); tLbl.Parent = inner
  if opts.Content then local cLbl = Instance.new("TextLabel"); cLbl.Size = UDim2.new(1, 0, 0, 0); cLbl.AutomaticSize = Enum.AutomaticSize.Y; cLbl.BackgroundTransparency = 1; cLbl.Font = Enum.Font.Gotham; cLbl.TextSize = 11; cLbl.TextColor3 = th.Muted; cLbl.TextWrapped = true; cLbl.TextXAlignment = Enum.TextXAlignment.Left; cLbl.Text = tostring(opts.Content); cLbl.Parent = inner end
  local progress = Instance.new("Frame"); progress.AnchorPoint = Vector2.new(0, 1); progress.Position = UDim2.new(0, 0, 1, 0); progress.Size = UDim2.new(1, 0, 0, 3); progress.BackgroundColor3 = barColor; progress.BorderSizePixel = 0; progress.Parent = card
  tween(progress, { Size = UDim2.new(0, 0, 0, 3) }, dur, Enum.EasingStyle.Linear)
  task.delay(dur, function() if card and card.Parent then tween(card, { BackgroundTransparency = 1 }, 0.25); task.wait(0.28); pcall(function() card:Destroy() end) end end)
end

function TefeciUI:CreateWindow(config)
  config = config or {}; self:Destroy()
  if config.Theme and THEMES[config.Theme] then self._themeName = config.Theme; self._theme = THEMES[config.Theme] end
  local title = tostring(config.Title or "TEFECİ HUB"); local subtitle = tostring(config.Subtitle or "Combat V2.3"); local toggleKey = config.Keybind or Enum.KeyCode.RightShift
  local sg = Instance.new("ScreenGui"); sg.Name = "TefeciUI_v2"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; sg.DisplayOrder = 999995; mountGui(sg); self._screen = sg

  local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
  local isMob = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
  local winW = isMob and math.min(440, math.floor(vp.X * 0.65)) or 600
  local winH = isMob and math.min(280, math.floor(vp.Y * 0.72)) or 400

  local main = Instance.new("Frame"); main.Name = "MainWindow"; main.AnchorPoint = isMob and Vector2.new(0, 0.5) or Vector2.new(0.5, 0.5)
  main.Position = isMob and UDim2.new(0, 14, 0.5, 0) or UDim2.new(0.5, 0, 0.5, 0); main.Size = UDim2.new(0, winW, 0, winH)
  main.BackgroundColor3 = TefeciUI._theme.Bg; main.BackgroundTransparency = 0.04; main.BorderSizePixel = 0; main.ClipsDescendants = true; main.Parent = sg; corner(main, 16)
  local mainScale = Instance.new("UIScale"); mainScale.Scale = 0.9; mainScale.Parent = main; tween(mainScale, { Scale = 1 }, 0.28, Enum.EasingStyle.Back)
  local outerStroke = stroke(main, TefeciUI._theme.Accent, 1.4, 0.2); local outerGrad = grad(outerStroke, TefeciUI._theme.Accent2, TefeciUI._theme.Accent, 0)
  local rotAngle = 0; uiConnect(RunService.RenderStepped, function(dt) if outerGrad and outerGrad.Parent and main.Visible then rotAngle = (rotAngle + dt * 42) % 360; outerGrad.Rotation = rotAngle end end)
  local szCon = Instance.new("UISizeConstraint"); szCon.MinSize = Vector2.new(280, 220); szCon.MaxSize = Vector2.new(720, 500); szCon.Parent = main

  local pill = Instance.new("TextButton"); pill.Visible = false; pill.Position = UDim2.new(0, 18, 0, 84); pill.Size = UDim2.new(0, 138, 0, 38)
  pill.BackgroundColor3 = TefeciUI._theme.Bg; pill.Text = ""; pill.AutoButtonColor = false; pill.Parent = sg; corner(pill, 19)
  local pillSt = stroke(pill, TefeciUI._theme.Accent, 1.3, 0.15); local pillLogo = createLogoBadge(pill, 26); pillLogo.Position = UDim2.new(0, 6, 0.5, -13)
  local pillTxt = Instance.new("TextLabel"); pillTxt.Position = UDim2.new(0, 38, 0, 0); pillTxt.Size = UDim2.new(1, -44, 1, 0); pillTxt.BackgroundTransparency = 1; pillTxt.Font = Enum.Font.GothamBold; pillTxt.TextSize = 11; pillTxt.TextColor3 = TefeciUI._theme.Text; pillTxt.TextXAlignment = Enum.TextXAlignment.Left; pillTxt.Text = title; pillTxt.Parent = pill
  local pillWasMoved = makeDraggable(pill, pill)

  local header = Instance.new("Frame"); header.Size = UDim2.new(1, 0, 0, 52); header.BackgroundColor3 = TefeciUI._theme.Sidebar; header.BorderSizePixel = 0; header.Parent = main; makeDraggable(header, main)
  local hLogo = createLogoBadge(header, 32); hLogo.Position = UDim2.new(0, 12, 0.5, -16)
  local hLine = Instance.new("Frame"); hLine.AnchorPoint = Vector2.new(0, 1); hLine.Position = UDim2.new(0, 0, 1, 0); hLine.Size = UDim2.new(1, 0, 0, 1); hLine.BackgroundColor3 = TefeciUI._theme.Stroke; hLine.BorderSizePixel = 0; hLine.Parent = header
  local tLbl = Instance.new("TextLabel"); tLbl.Position = UDim2.new(0, 52, 0, 8); tLbl.Size = UDim2.new(1, -160, 0, 18); tLbl.BackgroundTransparency = 1; tLbl.Font = Enum.Font.GothamBlack; tLbl.TextSize = isMob and 12 or 14; tLbl.TextColor3 = Color3.new(1, 1, 1); tLbl.TextXAlignment = Enum.TextXAlignment.Left; tLbl.Text = title; tLbl.Parent = header
  local titleGrad = grad(tLbl, TefeciUI._theme.Accent2, TefeciUI._theme.Accent, 0)
  local sLbl = Instance.new("TextLabel"); sLbl.Position = UDim2.new(0, 52, 0, 27); sLbl.Size = UDim2.new(1, -160, 0, 14); sLbl.BackgroundTransparency = 1; sLbl.Font = Enum.Font.Gotham; sLbl.TextSize = 10; sLbl.TextColor3 = TefeciUI._theme.Muted; sLbl.TextXAlignment = Enum.TextXAlignment.Left; sLbl.Text = subtitle; sLbl.Parent = header

  local function makeHeaderBtn(offsetX, glyph)
    local b = Instance.new("TextButton"); b.AnchorPoint = Vector2.new(1, 0.5); b.Position = UDim2.new(1, offsetX, 0.5, 0); b.Size = UDim2.new(0, 28, 0, 28); b.BackgroundColor3 = TefeciUI._theme.Surface; b.TextColor3 = TefeciUI._theme.Text; b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.Text = glyph; b.Parent = header; corner(b, 8); stroke(b, TefeciUI._theme.Stroke, 1)
    onTheme(function(th) b.BackgroundColor3 = th.Surface; b.TextColor3 = th.Text end); return b
  end
  local themeBtn = makeHeaderBtn(-78, "◈"); local minBtn = makeHeaderBtn(-45, "—"); local closeBtn = makeHeaderBtn(-12, "X")
  local themeNames = { "TH Neon", "Amethyst", "Crimson", "Solar Gold", "Obsidian White" }; local tIdx = 1
  uiConnect(themeBtn.MouseButton1Click, function() tIdx = (tIdx % #themeNames) + 1; TefeciUI:SetTheme(themeNames[tIdx]); TefeciUI:Notify({ Title = "Tema", Content = themeNames[tIdx] .. " aktif!", Type = "info", Duration = 2 }) end)

  local function setVis(v)
    if v then main.Visible = true; pill.Visible = false; mainScale.Scale = 0.92; tween(mainScale, { Scale = 1 }, 0.22, Enum.EasingStyle.Back)
    else tween(mainScale, { Scale = 0.92 }, 0.14); task.delay(0.14, function() main.Visible = false; pill.Visible = true end) end
  end
  uiConnect(minBtn.MouseButton1Click, function() setVis(false) end)
  uiConnect(pill.MouseButton1Click, function() if not pillWasMoved() then setVis(true) end end)
  uiConnect(closeBtn.MouseButton1Click, function() if type(config.OnClose) == "function" then pcall(config.OnClose) else TefeciUI:Destroy() end end)
  uiConnect(UserInputService.InputBegan, function(input, gpe) if not gpe and input.KeyCode == toggleKey then setVis(not main.Visible) end end)

  local body = Instance.new("Frame"); body.Position = UDim2.new(0, 0, 0, 52); body.Size = UDim2.new(1, 0, 1, -52); body.BackgroundTransparency = 1; body.Parent = main
  local sideW = isMob and 118 or 154
  local sidebar = Instance.new("ScrollingFrame"); sidebar.Size = UDim2.new(0, sideW, 1, 0); sidebar.BackgroundColor3 = TefeciUI._theme.Sidebar; sidebar.BorderSizePixel = 0; sidebar.ScrollBarThickness = 2; sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y; sidebar.CanvasSize = UDim2.new(0, 0, 0, 0); sidebar.Parent = body
  local sp = Instance.new("UIPadding"); sp.PaddingTop = UDim.new(0, 8); sp.PaddingBottom = UDim.new(0, 8); sp.PaddingLeft = UDim.new(0, 8); sp.PaddingRight = UDim.new(0, 8); sp.Parent = sidebar
  local sl = Instance.new("UIListLayout"); sl.Padding = UDim.new(0, 5); sl.Parent = sidebar
  local div = Instance.new("Frame"); div.Position = UDim2.new(0, sideW, 0, 0); div.Size = UDim2.new(0, 1, 1, 0); div.BackgroundColor3 = TefeciUI._theme.Stroke; div.BorderSizePixel = 0; div.Parent = body
  local pages = Instance.new("Frame"); pages.Position = UDim2.new(0, sideW + 1, 0, 0); pages.Size = UDim2.new(1, -(sideW + 1), 1, 0); pages.BackgroundTransparency = 1; pages.Parent = body

  onTheme(function(th)
    main.BackgroundColor3 = th.Bg; header.BackgroundColor3 = th.Sidebar; sidebar.BackgroundColor3 = th.Sidebar; hLine.BackgroundColor3 = th.Stroke; div.BackgroundColor3 = th.Stroke; sLbl.TextColor3 = th.Muted; pill.BackgroundColor3 = th.Bg; pillSt.Color = th.Accent; pillTxt.TextColor3 = th.Text
    outerGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, th.Accent2), ColorSequenceKeypoint.new(1, th.Accent) })
    titleGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, th.Accent2), ColorSequenceKeypoint.new(1, th.Accent) })
  end)

  local WinObj = { _tabs = {}, _active = nil }
  local function selectTab(tabObj)
    local th = TefeciUI._theme
    for _, t in ipairs(WinObj._tabs) do local active = (t == tabObj); t._page.Visible = active; tween(t._btn, { BackgroundColor3 = active and th.Accent or th.Surface, BackgroundTransparency = active and 0.1 or 0.55, TextColor3 = active and th.AccentText or th.Muted }, 0.16); t._bar.Visible = active end
    WinObj._active = tabObj
  end

  function WinObj:CreateTab(tabCfg)
    if type(tabCfg) == "string" then tabCfg = { Name = tabCfg } end; tabCfg = tabCfg or {}
    local label = tostring(tabCfg.Name or "Tab"); local glyph = iconOf(tabCfg.Icon)
    local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 0, 32); btn.BackgroundColor3 = TefeciUI._theme.Surface; btn.BackgroundTransparency = 0.55; btn.TextColor3 = TefeciUI._theme.Muted; btn.Font = Enum.Font.GothamSemibold; btn.TextSize = 11; btn.Text = "  " .. glyph .. "  " .. label; btn.TextXAlignment = Enum.TextXAlignment.Left; btn.TextTruncate = Enum.TextTruncate.AtEnd; btn.AutoButtonColor = false; btn.Parent = sidebar; corner(btn, 9)
    local bar = Instance.new("Frame"); bar.Position = UDim2.new(0, 0, 0.2, 0); bar.Size = UDim2.new(0, 3, 0.6, 0); bar.BackgroundColor3 = TefeciUI._theme.Accent2; bar.BorderSizePixel = 0; bar.Visible = false; bar.Parent = btn; corner(bar, 2)
    local page = Instance.new("ScrollingFrame"); page.Size = UDim2.new(1, 0, 1, 0); page.BackgroundTransparency = 1; page.BorderSizePixel = 0; page.ScrollBarThickness = 3; page.ScrollBarImageColor3 = TefeciUI._theme.Accent; page.AutomaticCanvasSize = Enum.AutomaticSize.Y; page.CanvasSize = UDim2.new(0, 0, 0, 0); page.Visible = false; page.Parent = pages
    local pp = Instance.new("UIPadding"); pp.PaddingTop = UDim.new(0, 10); pp.PaddingBottom = UDim.new(0, 12); pp.PaddingLeft = UDim.new(0, 10); pp.PaddingRight = UDim.new(0, 10); pp.Parent = page
    local pl = Instance.new("UIListLayout"); pl.Padding = UDim.new(0, 7); pl.Parent = page
    local Tab = { _btn = btn, _bar = bar, _page = page }; table.insert(WinObj._tabs, Tab)
    uiConnect(btn.MouseButton1Click, function() selectTab(Tab) end)
    onTheme(function(th) page.ScrollBarImageColor3 = th.Accent; bar.BackgroundColor3 = th.Accent2; if WinObj._active == Tab then btn.BackgroundColor3 = th.Accent; btn.TextColor3 = th.AccentText else btn.BackgroundColor3 = th.Surface; btn.TextColor3 = th.Muted end end)
    if #WinObj._tabs == 1 then selectTab(Tab) end

    local function card(h) local c = Instance.new("Frame"); c.Size = UDim2.new(1, 0, 0, h or 42); c.BackgroundColor3 = TefeciUI._theme.Surface; c.BorderSizePixel = 0; c.Parent = page; corner(c, 10); local st = stroke(c, TefeciUI._theme.Stroke, 1, 0.3); onTheme(function(th) c.BackgroundColor3 = th.Surface; st.Color = th.Stroke end); return c end

    function Tab:CreateParagraph(pCfg)
      pCfg = pCfg or {}; local c = card(0); c.AutomaticSize = Enum.AutomaticSize.Y
      local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10); pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 8); pad.Parent = c
      local ll = Instance.new("UIListLayout"); ll.Padding = UDim.new(0, 3); ll.Parent = c
      local t1 = Instance.new("TextLabel"); t1.Size = UDim2.new(1, 0, 0, 15); t1.BackgroundTransparency = 1; t1.Font = Enum.Font.GothamBold; t1.TextSize = 11; t1.TextColor3 = TefeciUI._theme.Text; t1.TextXAlignment = Enum.TextXAlignment.Left; t1.Text = tostring(pCfg.Title or "Bilgi"); t1.Parent = c
      local t2 = Instance.new("TextLabel"); t2.Size = UDim2.new(1, 0, 0, 0); t2.AutomaticSize = Enum.AutomaticSize.Y; t2.BackgroundTransparency = 1; t2.Font = Enum.Font.Gotham; t2.TextSize = 10; t2.TextColor3 = TefeciUI._theme.Muted; t2.TextWrapped = true; t2.TextXAlignment = Enum.TextXAlignment.Left; t2.Text = tostring(pCfg.Content or ""); t2.Parent = c
      onTheme(function(th) t1.TextColor3 = th.Text; t2.TextColor3 = th.Muted end)
      return { Set = function(_, nt, nc) if nt then t1.Text = tostring(nt) end; if nc then t2.Text = tostring(nc) end end }
    end

    function Tab:CreateButton(bCfg)
      bCfg = bCfg or {}; local btnEl = Instance.new("TextButton"); btnEl.Size = UDim2.new(1, 0, 0, 38); btnEl.BackgroundColor3 = TefeciUI._theme.Surface; btnEl.Text = ""; btnEl.AutoButtonColor = false; btnEl.Parent = page; corner(btnEl, 10)
      local st = stroke(btnEl, TefeciUI._theme.Stroke, 1, 0.3)
      local lbl = Instance.new("TextLabel"); lbl.Position = UDim2.new(0, 10, 0, 0); lbl.Size = UDim2.new(1, -60, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 11; lbl.TextColor3 = TefeciUI._theme.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = iconOf(bCfg.Icon) .. "  " .. tostring(bCfg.Name or "Button"); lbl.Parent = btnEl
      local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(1, 0.5); badge.Position = UDim2.new(1, -10, 0.5, 0); badge.Size = UDim2.new(0, 44, 0, 20); badge.BackgroundColor3 = TefeciUI._theme.Accent; badge.BackgroundTransparency = 0.85; badge.Font = Enum.Font.GothamBold; badge.TextSize = 9; badge.TextColor3 = TefeciUI._theme.Accent; badge.Text = "RUN >"; badge.Parent = btnEl; corner(badge, 6)
      uiConnect(btnEl.MouseButton1Click, function() if type(bCfg.Callback) == "function" then pcall(bCfg.Callback, badge) end end)
      onTheme(function(th) btnEl.BackgroundColor3 = th.Surface; lbl.TextColor3 = th.Text; badge.BackgroundColor3 = th.Accent; badge.TextColor3 = th.Accent; st.Color = th.Stroke end)
    end

    function Tab:CreateToggle(tCfg)
      tCfg = tCfg or {}; local state = tCfg.CurrentValue == true; if tCfg.Flag then TefeciUI.Flags[tCfg.Flag] = state end
      local row = Instance.new("TextButton"); row.Size = UDim2.new(1, 0, 0, 40); row.BackgroundColor3 = TefeciUI._theme.Surface; row.Text = ""; row.AutoButtonColor = false; row.Parent = page; corner(row, 10)
      local st = stroke(row, TefeciUI._theme.Stroke, 1, 0.3)
      local lbl = Instance.new("TextLabel"); lbl.Position = UDim2.new(0, 10, 0, 0); lbl.Size = UDim2.new(1, -64, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 11; lbl.TextColor3 = TefeciUI._theme.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = tostring(tCfg.Name or "Toggle"); lbl.Parent = row
      local track = Instance.new("Frame"); track.AnchorPoint = Vector2.new(1, 0.5); track.Position = UDim2.new(1, -10, 0.5, 0); track.Size = UDim2.new(0, 40, 0, 22); track.BackgroundColor3 = state and TefeciUI._theme.Accent or TefeciUI._theme.OffBg; track.BorderSizePixel = 0; track.Parent = row; corner(track, 11)
      local knob = Instance.new("Frame"); knob.AnchorPoint = Vector2.new(0, 0.5); knob.Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0); knob.Size = UDim2.new(0, 16, 0, 16); knob.BackgroundColor3 = state and TefeciUI._theme.AccentText or TefeciUI._theme.Muted; knob.BorderSizePixel = 0; knob.Parent = track; corner(knob, 8)
      local function apply(v, fire)
        state = v == true; if tCfg.Flag then TefeciUI.Flags[tCfg.Flag] = state end
        tween(track, { BackgroundColor3 = state and TefeciUI._theme.Accent or TefeciUI._theme.OffBg }, 0.16)
        tween(knob, { Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = state and TefeciUI._theme.AccentText or TefeciUI._theme.Muted }, 0.16, Enum.EasingStyle.Back)
        if fire and type(tCfg.Callback) == "function" then pcall(tCfg.Callback, state) end
      end
      uiConnect(row.MouseButton1Click, function() apply(not state, true) end)
      onTheme(function(th) row.BackgroundColor3 = th.Surface; st.Color = th.Stroke; lbl.TextColor3 = th.Text; track.BackgroundColor3 = state and th.Accent or th.OffBg; knob.BackgroundColor3 = state and th.AccentText or th.Muted end)
      return { Set = function(_, v) apply(v, false) end, Get = function() return state end }
    end

    function Tab:CreateSlider(sCfg)
      sCfg = sCfg or {}; local minV = tonumber(sCfg.Min) or 0; local maxV = tonumber(sCfg.Max) or 100; local inc = tonumber(sCfg.Increment) or 1
      local suffix = tostring(sCfg.Suffix or ""); local val = math.clamp(tonumber(sCfg.CurrentValue) or minV, minV, maxV)
      if sCfg.Flag then TefeciUI.Flags[sCfg.Flag] = val end
      local c = card(52)
      local lbl = Instance.new("TextLabel"); lbl.Position = UDim2.new(0, 10, 0, 6); lbl.Size = UDim2.new(1, -78, 0, 16); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 11; lbl.TextColor3 = TefeciUI._theme.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = tostring(sCfg.Name or "Slider"); lbl.Parent = c
      local vLbl = Instance.new("TextLabel"); vLbl.AnchorPoint = Vector2.new(1, 0); vLbl.Position = UDim2.new(1, -10, 0, 6); vLbl.Size = UDim2.new(0, 66, 0, 16); vLbl.BackgroundTransparency = 1; vLbl.Font = Enum.Font.GothamBold; vLbl.TextSize = 11; vLbl.TextColor3 = TefeciUI._theme.Accent; vLbl.TextXAlignment = Enum.TextXAlignment.Right; vLbl.Text = tostring(val) .. suffix; vLbl.Parent = c
      local bar = Instance.new("Frame"); bar.Position = UDim2.new(0, 10, 0, 32); bar.Size = UDim2.new(1, -20, 0, 8); bar.BackgroundColor3 = TefeciUI._theme.OffBg; bar.BorderSizePixel = 0; bar.Parent = c; corner(bar, 4)
      local fill = Instance.new("Frame"); fill.Size = UDim2.new((val - minV) / math.max(maxV - minV, 0.0001), 0, 1, 0); fill.BackgroundColor3 = TefeciUI._theme.Accent; fill.BorderSizePixel = 0; fill.Parent = bar; corner(fill, 4); local fg = grad(fill, TefeciUI._theme.Accent2, TefeciUI._theme.Accent, 0)
      local dragging = false
      local function applyVal(nv, fire)
        val = math.clamp(math.floor((nv / inc) + 0.5) * inc, minV, maxV); if sCfg.Flag then TefeciUI.Flags[sCfg.Flag] = val end
        tween(fill, { Size = UDim2.new((val - minV) / math.max(maxV - minV, 0.0001), 0, 1, 0) }, 0.08)
        vLbl.Text = string.format(inc < 1 and "%.2f" or "%d", val) .. suffix; if fire and type(sCfg.Callback) == "function" then pcall(sCfg.Callback, val) end
      end
      local function setX(x) local r = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1); applyVal(minV + (maxV - minV) * r, true) end
      uiConnect(bar.InputBegan, function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = true; setX(inp.Position.X) end end)
      uiConnect(UserInputService.InputEnded, function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
      uiConnect(UserInputService.InputChanged, function(inp) if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then setX(inp.Position.X) end end)
      onTheme(function(th) lbl.TextColor3 = th.Text; vLbl.TextColor3 = th.Accent; bar.BackgroundColor3 = th.OffBg; fg.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, th.Accent2), ColorSequenceKeypoint.new(1, th.Accent) }) end)
      return { Set = function(_, v) applyVal(tonumber(v) or minV, false) end }
    end

    function Tab:CreateDropdown(dCfg)
      dCfg = dCfg or {}; local opts = type(dCfg.Options) == "table" and dCfg.Options or {}; local idx = 1
      for i, o in ipairs(opts) do if tostring(o) == tostring(dCfg.CurrentOption) then idx = i; break end end
      local cur = opts[idx] or "None"; if dCfg.Flag then TefeciUI.Flags[dCfg.Flag] = cur end
      local b = Instance.new("TextButton"); b.Size = UDim2.new(1, 0, 0, 40); b.BackgroundColor3 = TefeciUI._theme.Surface; b.Text = ""; b.AutoButtonColor = false; b.Parent = page; corner(b, 10)
      local st = stroke(b, TefeciUI._theme.Stroke, 1, 0.3)
      local lbl = Instance.new("TextLabel"); lbl.Position = UDim2.new(0, 10, 0, 0); lbl.Size = UDim2.new(0.48, -10, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 11; lbl.TextColor3 = TefeciUI._theme.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = tostring(dCfg.Name or "Dropdown"); lbl.Parent = b
      local pillV = Instance.new("TextLabel"); pillV.AnchorPoint = Vector2.new(1, 0.5); pillV.Position = UDim2.new(1, -10, 0.5, 0); pillV.Size = UDim2.new(0.48, 0, 0, 24); pillV.BackgroundColor3 = TefeciUI._theme.OffBg; pillV.Font = Enum.Font.GothamBold; pillV.TextSize = 10; pillV.TextColor3 = TefeciUI._theme.Text; pillV.Text = tostring(cur) .. "  ▾"; pillV.Parent = b; corner(pillV, 7)
      uiConnect(b.MouseButton1Click, function() if #opts == 0 then return end; idx = (idx % #opts) + 1; cur = opts[idx]; if dCfg.Flag then TefeciUI.Flags[dCfg.Flag] = cur end; pillV.Text = tostring(cur) .. "  ▾"; if type(dCfg.Callback) == "function" then pcall(dCfg.Callback, cur) end end)
      onTheme(function(th) b.BackgroundColor3 = th.Surface; st.Color = th.Stroke; lbl.TextColor3 = th.Text; pillV.BackgroundColor3 = th.OffBg; pillV.TextColor3 = th.Text end)
      return { Set = function(_, v) cur = v; pillV.Text = tostring(v) .. "  ▾" end }
    end

    function Tab:CreateProgressBar(pCfg)
      pCfg = pCfg or {}; local maxV = math.max(tonumber(pCfg.Max) or 100, 1); local val = math.clamp(tonumber(pCfg.Value) or 0, 0, maxV)
      local c = card(46)
      local lbl = Instance.new("TextLabel"); lbl.Position = UDim2.new(0, 10, 0, 6); lbl.Size = UDim2.new(1, -66, 0, 15); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 10; lbl.TextColor3 = TefeciUI._theme.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = tostring(pCfg.Name or "Progress"); lbl.Parent = c
      local pct = Instance.new("TextLabel"); pct.AnchorPoint = Vector2.new(1, 0); pct.Position = UDim2.new(1, -10, 0, 6); pct.Size = UDim2.new(0, 52, 0, 15); pct.BackgroundTransparency = 1; pct.Font = Enum.Font.GothamBold; pct.TextSize = 10; pct.TextColor3 = TefeciUI._theme.Accent; pct.TextXAlignment = Enum.TextXAlignment.Right; pct.Text = tostring(math.floor((val / maxV) * 100)) .. "%"; pct.Parent = c
      local track = Instance.new("Frame"); track.Position = UDim2.new(0, 10, 0, 27); track.Size = UDim2.new(1, -20, 0, 7); track.BackgroundColor3 = TefeciUI._theme.OffBg; track.BorderSizePixel = 0; track.Parent = c; corner(track, 4)
      local fill = Instance.new("Frame"); fill.Size = UDim2.new(val / maxV, 0, 1, 0); fill.BackgroundColor3 = TefeciUI._theme.Accent; fill.BorderSizePixel = 0; fill.Parent = track; corner(fill, 4); local fg = grad(fill, TefeciUI._theme.Accent2, TefeciUI._theme.Accent, 0)
      onTheme(function(th) lbl.TextColor3 = th.Text; pct.TextColor3 = th.Accent; track.BackgroundColor3 = th.OffBg; fg.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, th.Accent2), ColorSequenceKeypoint.new(1, th.Accent) }) end)
      return { Set = function(_, newVal, newMax) if newMax then maxV = math.max(tonumber(newMax) or maxV, 1) end; val = math.clamp(tonumber(newVal) or 0, 0, maxV); tween(fill, { Size = UDim2.new(val / maxV, 0, 1, 0) }, 0.2); pct.Text = tostring(math.floor((val / maxV) * 100)) .. "%" end }
    end

    return Tab
  end

  return WinObj
end

-- ============================================================================
-- COMBAT CORE V2.3
-- ============================================================================
local hasHookMeta = type(env.hookmetamethod) == "function"
local hasNewCClosure = type(env.newcclosure) == "function"
local hasCheckCaller = type(env.checkcaller) == "function"
local hasNamecallMethod = type(env.getnamecallmethod) == "function"
local HooksSupported = hasHookMeta and hasNewCClosure and hasCheckCaller and hasNamecallMethod
env._TFHub_Hooks = env._TFHub_Hooks or { Index = false, Namecall = false, ActiveState = nil }

local SafeZoneKeywords = { "safe zone", "safezone", "güvenli", "guvenli", "saldırılamaz", "saldirilamaz", "zona segura", "zone sûre", "sichere zone", "безопасная зона", "منطقة آمنة", "zona aman" }
local AwakeningKeywords = { "awakening", "awaken", "uyanış", "uyanis", "uyan", "despertar", "éveil", "erwachen", "пробуждение", "kebangkitan", "覚醒", "각성", "觉醒" }

local FruitOpeners = {
	ice = { { "V", 0.42, 0.05 }, { "C", 0.36, 0.05 }, { "Z", 0.34, 0.05 } },
	dough = { { "V", 0.46, 0.22 }, { "X", 0.36, 0.05 }, { "C", 0.38, 0.16 } },
	kitsune = { { "C", 0.35, 0.05 }, { "X", 0.35, 0.05 }, { "Z", 0.34, 0.05 } },
	portal = { { "Z", 0.36, 0.05 }, { "X", 0.34, 0.05 } },
	rumble = { { "X", 0.38, 0.05 }, { "V", 0.44, 0.15 }, { "C", 0.35, 0.05 }, { "Z", 0.34, 0.05 } },
	leopard = { { "Z", 0.34, 0.05 }, { "X", 0.34, 0.05 }, { "C", 0.34, 0.05 } },
	["t-rex"] = { { "Z", 0.35, 0.05 }, { "C", 0.38, 0.05 }, { "X", 0.34, 0.05 } },
	light = { { "V", 0.40, 0.10 }, { "X", 0.35, 0.05 }, { "C", 0.34, 0.05 }, { "Z", 0.34, 0.05 } },
	magma = { { "V", 0.40, 0.10 }, { "Z", 0.35, 0.05 }, { "C", 0.35, 0.05 } },
	dragon = { { "Z", 0.36, 0.05 }, { "X", 0.40, 0.08 }, { "C", 0.44, 0.18 } },
	buddha = { { "Z", 0.36, 0.05 } },
}
local SwordCombos = { ["cursed dual katana"] = { { "Z", 0.35, 0.05 }, { "X", 0.38, 0.12 } }, cdk = { { "Z", 0.35, 0.05 }, { "X", 0.38, 0.12 } }, ["shark anchor"] = { { "Z", 0.35, 0.05 }, { "X", 0.40, 0.05 } }, ["spikey trident"] = { { "X", 0.35, 0.05 }, { "Z", 0.38, 0.05 } }, yama = { { "X", 0.34, 0.05 }, { "Z", 0.34, 0.05 } }, tushita = { { "Z", 0.34, 0.05 }, { "X", 0.35, 0.05 } } }
local StyleFinishers = { godhuman = { { "Z", 0.35, 0.05 }, { "C", 0.40, 0.18 }, { "X", 0.35, 0.05 } }, sanguine = { { "Z", 0.35, 0.05 }, { "C", 0.35, 0.05 }, { "X", 0.34, 0.05 } }, ["dragon talon"] = { { "X", 0.35, 0.05 }, { "Z", 0.35, 0.05 }, { "C", 0.40, 0.12 } }, ["electric claw"] = { { "C", 0.35, 0.05 }, { "Z", 0.34, 0.05 }, { "X", 0.35, 0.05 } } }

local Config = {
	NoM1 = false, AutoAttack = false, AutoCombo = false, ComboOnlyFrozen = false, AutoSkill = false, SkillMode = "Cycle All", SelectedSkillKey = "Z", SkillInterval = 0.55,
	WeaponType = "Blox Fruit", TargetType = "Both", PrioritizePlayers = true, TargetPriority = "Closest", AttackRange = 110, AutoPunishFrozen = false, SmartRivalLock = true, OnlyCombatTargets = true, ComboData = "[]",
	SilentAim = false, SilentAimPrediction = 0.14, DynamicCamLock = false, CamSmoothness = 0.28, CamLockOnlyInCombat = true, HitboxExpander = false, HitboxSize = 12,
	AutoSmartDash = false, AutoSkillEvade = false, DashHealthThreshold = 50, AutoAirPvP = false, AutoFlashStepBehind = false, FlashStepDist = 4.5,
	AutoEnablePvP = false, AutoBusoHaki = false, AutoInstinct = false, HideInstinctUI = false, AutoRaceV3 = false, AutoRaceV4 = false, HakiCheckInterval = 1.0, AntiStun = false,
	PauseInSafeZone = true, SkipSafeZoneTargets = true, SkipPvPOffTargets = true, SkipAllies = true, SkipFriends = false,
	TargetHighlight = true, PlayerESP = false, ESPShowAllies = true, EnemyESP = false, NpcESP = false, AntiAFK = true,
	MobileNoKeySteal = false, UserInputPriority = true, LagOptimization = false, AutoSaveConfig = false,
}

local SkillKeys = { "Z", "X", "C", "V", "F" }
local SkillKeyCodes = { Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C, V = Enum.KeyCode.V, F = Enum.KeyCode.F, Q = Enum.KeyCode.Q, R = Enum.KeyCode.R, T = Enum.KeyCode.T, Y = Enum.KeyCode.Y }

local State = {
	Running = true, IsLoading = false, Status = "STANDBY",
	SilentAimStatus = HooksSupported and "DISABLED (Off by Default)" or "UNSUPPORTED (No Hook API)",
	TargetName = "None", TargetDist = 0, TargetHP = 0, TargetFrozen = false,
	InPvP = false, InSafeZone = false, SafeZoneUntil = 0, DeadLockUntil = 0, InCombat = false, Kills = 0,
	ActiveRival = nil, RivalUntil = 0, ThreatMap = setmetatable({}, { __mode = "k" }), LastDamageTime = 0,
	LastManualAction = 0, EnemyLastHP = setmetatable({}, { __mode = "k" }), PrevVel = setmetatable({}, { __mode = "k" }),
	CurrentTarget = nil, CachedAimCF = nil, NearbyEnemyCount = 0, Fps = 60, PingMs = 0,
	LastAttack = 0, LastSkillCast = 0, LastDash = 0, LastJump = 0, LastFlashStep = 0, FlashOverrideUntil = 0, FlashOverrideCF = nil,
	LastSkill = 0, SkillIdx = 1, ComboStepIdx = 1, NextComboAt = 0, DetectedLoadout = "Auto", ComboSteps = {},
	LastHakiCheck = 0, LastBusoTry = 0, LastKenTry = 0, LastPvPTry = 0, LastV3 = 0, LastV4 = 0, LastHealth = nil,
	MouseHooked = env._TFHub_Hooks.Index, NamecallHooked = env._TFHub_Hooks.Namecall, HighlightObj = nil, FriendCache = {}, AllyCache = {},
	SafeZoneParts = {}, SafeZoneHooked = false, SafeZoneGui = nil, PvpDisabledGui = nil, LastSafeGuiScan = 0,
	SkillCache = {}, SkillBtnCache = {}, SkillCooldowns = {}, LastSkillScan = 0, LastCachedTool = nil,
	HeldKeys = {}, ScriptCasting = false, UserBusyUntil = 0,
	ESPObjects = setmetatable({}, { __mode = "k" }), OrigHitboxes = setmetatable({}, { __mode = "k" }),
	Conns = {}, CharConns = {}, Threads = {}, LagDescConn = nil, LagOptimized = false,
	SavedLighting = nil, SavedTerrain = nil, SavedQuality = nil, SavedEffects = setmetatable({}, { __mode = "k" }),
	CfgFolder = "TFHub_BF_Configs", SelectedCfg = "Default", CfgMemory = {}, Logs = {}, ErrCount = 0,
}
env._TFHub_Hooks.ActiveState = State
local Controls = {}
local StatusPara, ComboPara, AimStatusPara, LogsPara, V4Bar, HPBar = nil, nil, nil, nil, nil, nil

local function refreshLogUI() if LogsPara then local hdr = string.format("Errors: %d | Lines: %d", State.ErrCount, #State.Logs); pcall(function() LogsPara:Set(hdr, (#State.Logs > 0) and table.concat(State.Logs, "\n") or "Henüz log kaydı yok.") end) end end
local function addLog(level, msg) local lvl = tostring(level or "INFO"); if lvl == "ERR" then State.ErrCount = State.ErrCount + 1 end; table.insert(State.Logs, string.format("[%s] [%s] %s", os.date("%H:%M:%S"), lvl, tostring(msg))); if #State.Logs > 55 then table.remove(State.Logs, 1) end; pcall(refreshLogUI) end
local function copyLogsToClipboard()
	local text = (#State.Logs > 0) and table.concat(State.Logs, "\n") or "No logs."
	local clip = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard) or (syn and syn.write_clipboard) or (Clipboard and Clipboard.set)
	if clip and pcall(clip, text) then addLog("INFO", "Loglar panoya kopyalandı!"); TefeciUI:Notify({ Title = "Logs", Content = "Panoya kopyalandı!", Type = "success", Duration = 2 }); return true end
	TefeciUI:Notify({ Title = "Logs", Content = "Clipboard API desteklenmiyor!", Type = "warning", Duration = 2 }); return false
end

local function addConn(c) if c and State.Running then table.insert(State.Conns, c) elseif c then pcall(function() c:Disconnect() end) end; return c end
local function spawnLoop(fn) if not State.Running then return nil end; local th = task.spawn(function() local ok, err = pcall(fn); if not ok and err then addLog("ERR", tostring(err)) end end); table.insert(State.Threads, th); return th end
pcall(function() addConn(LogService.MessageOut:Connect(function(msg, msgType) if State.Running then if msgType == Enum.MessageType.MessageError then addLog("ERR", msg) elseif msgType == Enum.MessageType.MessageWarning then addLog("WARN", msg) end end end)) end)

local function getRoot(c) return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart) or nil end
local function getHum(c) return c and c:FindFirstChildOfClass("Humanoid") or nil end
local function isAlive(c) if not c or not c.Parent then return false end; local h = getHum(c); if not h or h.Health <= 0 or h:GetState() == Enum.HumanoidStateType.Dead then return false end; if not getRoot(c) then return false end; local plr = Players:GetPlayerFromCharacter(c); if plr and plr.Character ~= c then return false end; return true end
local function isTradingOrSitting(c) local h = getHum(c); return h ~= nil and (h.Sit == true or h.SeatPart ~= nil) end
local function isCharBusy(char) if not char then return true end; return char:GetAttribute("Busy") == true or char:GetAttribute("UsingSkill") == true or char:GetAttribute("Stun") == true or char:FindFirstChild("Busy") ~= nil or char:FindFirstChild("UsingSkill") ~= nil end
local function isTouchMode() return Config.MobileNoKeySteal and ((PG and PG:FindFirstChild("TouchGui") ~= nil) or (UserInputService.TouchEnabled and not UserInputService.MouseEnabled)) end
local function isSwimmingOrWaterSkating(char, hum, root)
	if not char or not hum or not root then return false end
	if hum:GetState() == Enum.HumanoidStateType.Swimming or hum.FloorMaterial == Enum.Material.Water then return true end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { char }
	local hit = Workspace:Raycast(root.Position, Vector3.new(0, -10, 0), rp)
	return hit ~= nil and (hit.Material == Enum.Material.Water or (hit.Instance and string.find(string.lower(hit.Instance.Name), "ice") ~= nil))
end

local ManualSkillKeys = { [Enum.KeyCode.Z] = true, [Enum.KeyCode.X] = true, [Enum.KeyCode.C] = true, [Enum.KeyCode.V] = true, [Enum.KeyCode.F] = true, [Enum.KeyCode.B] = true }
addConn(UserInputService.InputBegan:Connect(function(input, gp)
	if not State.Running or State.ScriptCasting then return end
	local ut = input.UserInputType
	if ut == Enum.UserInputType.Touch or ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Keyboard then State.LastManualAction = tick() end
	if Config.UserInputPriority and not gp and ut == Enum.UserInputType.Keyboard and ManualSkillKeys[input.KeyCode] then State.UserBusyUntil = tick() + 0.45 end
end))

local function fireGuiSignal(sig)
	if not sig then return false end
	if type(firesignal) == "function" and pcall(function() firesignal(sig) end) then return true end
	if type(getconnections) == "function" then local ok, cs = pcall(function() return getconnections(sig) end); if ok and type(cs) == "table" then local fired = false; for _, c in ipairs(cs) do pcall(function() if type(c.Fire) == "function" then c:Fire(); fired = true elseif type(c.Function) == "function" then c.Function(); fired = true end end) end; return fired end end
	return false
end
local function releaseAllHeldKeys() for kc in pairs(State.HeldKeys) do State.HeldKeys[kc] = nil; pcall(function() VIM:SendKeyEvent(false, kc, false, game) end) end end
local function pressKey(kc, hold)
	if not kc or not State.Running or isTouchMode() or State.HeldKeys[kc] then return false end
	State.ScriptCasting = true; State.HeldKeys[kc] = true; local ok = pcall(function() VIM:SendKeyEvent(true, kc, false, game) end); State.ScriptCasting = false
	task.delay(hold or 0.05, function() State.HeldKeys[kc] = nil; State.ScriptCasting = true; pcall(function() VIM:SendKeyEvent(false, kc, false, game) end); State.ScriptCasting = false end)
	return ok
end

-- SAFE ZONE & ALLY
local function isAllyOrTeammate(plr)
	if not plr or plr == LP then return true end; local now = tick(); local cached = State.AllyCache[plr]; if cached and now < cached.exp then return cached.val end; local res = false
	if Config.SkipAllies then
		if LP.Team and plr.Team and LP.Team == plr.Team and LP.Team.Name ~= "Pirates" then res = true
		else local mc = LP:GetAttribute("Crew") or (LP:FindFirstChild("Data") and LP.Data:GetAttribute("Crew")); local hc = plr:GetAttribute("Crew") or (plr:FindFirstChild("Data") and plr.Data:GetAttribute("Crew")); if mc and mc ~= "" and mc == hc then res = true else local m = PG and PG:FindFirstChild("Main"); local a = m and m:FindFirstChild("Allies"); if a and (a:FindFirstChild(plr.Name) or a:FindFirstChild(plr.DisplayName)) then res = true end end end
	end
	if not res and Config.SkipFriends then if State.FriendCache[plr.UserId] == nil then local ok, f = pcall(function() return LP:IsFriendsWith(plr.UserId) end); State.FriendCache[plr.UserId] = (ok and f == true) end; if State.FriendCache[plr.UserId] then res = true end end
	State.AllyCache[plr] = { val = res, exp = now + 2.5 }; return res
end
local function isSafeZoneText(txt) if type(txt) ~= "string" or txt == "" then return false end; local low = string.lower(txt); for _, kw in ipairs(SafeZoneKeywords) do if string.find(low, kw, 1, true) then return true end end; return false end
local function hookSafeZoneNotifications()
	if not PG then return end
	local function chk(obj) if obj:IsA("TextLabel") then if isSafeZoneText(obj.Text) then State.SafeZoneUntil = tick() + 2.5; State.InSafeZone = true end; addConn(obj:GetPropertyChangedSignal("Text"):Connect(function() if State.Running and isSafeZoneText(obj.Text) then State.SafeZoneUntil = tick() + 2.5; State.InSafeZone = true end end)) end end
	local notif = PG:FindFirstChild("Notifications", true); if notif then for _, ch in ipairs(notif:GetDescendants()) do chk(ch) end; addConn(notif.DescendantAdded:Connect(chk)) end
end
local function hookSafeZoneFolder()
	if State.SafeZoneHooked then return end
	local wo = Workspace:FindFirstChild("_WorldOrigin"); local sz = (wo and wo:FindFirstChild("SafeZones")) or Workspace:FindFirstChild("SafeZones"); if not sz then return end
	State.SafeZoneHooked = true; table.clear(State.SafeZoneParts); for _, item in ipairs(sz:GetDescendants()) do if item:IsA("BasePart") then State.SafeZoneParts[item] = true end end
	addConn(sz.DescendantAdded:Connect(function(i) if i:IsA("BasePart") then State.SafeZoneParts[i] = true end end))
	addConn(sz.DescendantRemoving:Connect(function(i) State.SafeZoneParts[i] = nil end))
end
local function isPositionInSafeZone(pos)
	if not pos then return false end; if not State.SafeZoneHooked then hookSafeZoneFolder() end
	for part in pairs(State.SafeZoneParts) do
		if part and part.Parent then
			if part:IsA("Part") and part.Shape == Enum.PartType.Ball then if (pos - part.Position).Magnitude <= (math.max(part.Size.X, part.Size.Y, part.Size.Z) * 0.5 + 16) then return true end
			else local rel = part.CFrame:PointToObjectSpace(pos); local half = part.Size * 0.5; if math.abs(rel.X) <= half.X + 16 and math.abs(rel.Z) <= half.Z + 16 and math.abs(pos.Y - part.Position.Y) <= 105 then return true end end
		else State.SafeZoneParts[part] = nil end
	end
	return false
end
local function isGuiActuallyVisible(obj) local cur = obj; while cur do if cur:IsA("GuiObject") then if not cur.Visible then return false end elseif cur:IsA("ScreenGui") then return cur.Enabled end; cur = cur.Parent end; return false end
local function isCharInSafeZone(char)
	if not char then return false end
	if char:FindFirstChildOfClass("ForceField") or char:FindFirstChild("SafeZone") or char:GetAttribute("SafeZone") == true or char:GetAttribute("InSafeZone") == true then return true end
	local plr = Players:GetPlayerFromCharacter(char); if plr and (plr:GetAttribute("SafeZone") == true or plr:GetAttribute("InSafeZone") == true) then return true end
	local r = getRoot(char); if r then if isPositionInSafeZone(r.Position) then return true end; local vel = r.AssemblyLinearVelocity; if vel.Magnitude > 4 and isPositionInSafeZone(r.Position + vel * 0.45) then return true end end
	return false
end
local function isPlayerPvPEnabled(plr, char)
	if not plr or not char or char:FindFirstChildOfClass("ForceField") or plr:GetAttribute("PvP") == false or char:GetAttribute("PvP") == false or plr:GetAttribute("PvpDisabled") == true or char:GetAttribute("PvpDisabled") == true or char:FindFirstChild("PvpDisabled") or plr:FindFirstChild("PvpDisabled") then return false end
	local data = plr:FindFirstChild("Data"); local lvl = data and data:FindFirstChild("Level"); if lvl and (lvl:IsA("IntValue") or lvl:IsA("NumberValue")) and lvl.Value < 20 then return false end
	if Config.SkipSafeZoneTargets and isCharInSafeZone(char) then return false end; return true
end
local function updatePlayerZoneAndPvPState()
	local now = tick()
	if now - State.LastSafeGuiScan >= 4 then State.LastSafeGuiScan = now; local m = PG and PG:FindFirstChild("Main"); if m then if not State.SafeZoneGui or not State.SafeZoneGui.Parent then State.SafeZoneGui = m:FindFirstChild("SafeZone", true) end; if not State.PvpDisabledGui or not State.PvpDisabledGui.Parent then State.PvpDisabledGui = m:FindFirstChild("PvpDisabled", true) end end end
	local rawSafe = false; if State.SafeZoneGui and State.SafeZoneGui.Parent and isGuiActuallyVisible(State.SafeZoneGui) then if State.SafeZoneGui:IsA("TextLabel") then if State.SafeZoneGui.TextTransparency < 0.9 and isSafeZoneText(State.SafeZoneGui.Text) then rawSafe = true end else rawSafe = true end end
	if not rawSafe and LP and (LP:GetAttribute("SafeZone") == true or LP:GetAttribute("InSafeZone") == true or isCharInSafeZone(LP.Character)) then rawSafe = true end
	if rawSafe then State.SafeZoneUntil = math.max(State.SafeZoneUntil, now + 0.8) end; State.InSafeZone = rawSafe or (now < State.SafeZoneUntil)
	local m = PG and PG:FindFirstChild("Main"); State.InCombat = ((m and m:FindFirstChild("InCombat") and m.InCombat:IsA("GuiObject") and m.InCombat.Visible) or (LP and LP:GetAttribute("InCombat") == true) or (LP and LP.Character and LP.Character:GetAttribute("InCombat") == true) or (now - State.LastDamageTime < 15)) == true
	local pvpDis = State.PvpDisabledGui or (m and m:FindFirstChild("PvpDisabled", true)); State.InPvP = (pvpDis and pvpDis:IsA("GuiObject")) and (not isGuiActuallyVisible(pvpDis)) or ((LP and LP:GetAttribute("PvP") == true) or State.InCombat)
end

-- RIVAL & THREAT
local function markCombatThreat(model, duration, isMainRival)
	if tick() < State.DeadLockUntil or not isAlive(LP and LP.Character) or not isAlive(model) then return end
	if Config.SkipSafeZoneTargets and isCharInSafeZone(model) then return end
	local plr = Players:GetPlayerFromCharacter(model); if plr and (isAllyOrTeammate(plr) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model))) then return end
	local untilT = tick() + (duration or 18); State.ThreatMap[model] = math.max(State.ThreatMap[model] or 0, untilT)
	if isMainRival then State.ActiveRival = model; State.RivalUntil = untilT end
end
local function detectAttackerOnDamage()
	if tick() < State.DeadLockUntil or not isAlive(LP and LP.Character) then return nil end
	local lc = LP.Character; local lr = getRoot(lc); if not lr then return nil end; local bestM, bestScore = nil, math.huge
	local function check(model, isPlr)
		if not model or model == lc or not isAlive(model) or (Config.SkipSafeZoneTargets and isCharInSafeZone(model)) then return end
		local plr = isPlr and Players:GetPlayerFromCharacter(model) or nil; if plr and (isAllyOrTeammate(plr) or isTradingOrSitting(model) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model))) then return end
		local r = getRoot(model); if not r then return end; local d = (r.Position - lr.Position).Magnitude; if d <= 75 then local score = d - (isPlr and 35 or 0); if score < bestScore then bestScore = score; bestM = model end end
	end
	for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then check(plr.Character, true) end end
	local enemies = Workspace:FindFirstChild("Enemies"); if enemies then for _, npc in ipairs(enemies:GetChildren()) do check(npc, false) end end
	if bestM then markCombatThreat(bestM, 18, true) end; return bestM
end

-- REMOTES & FPS OPTIMIZER
local function getCommF() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommF_") or nil end
local function getCommE() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommE") or nil end
local function isEffectClass(inst) return inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") or inst:IsA("Explosion") or inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") end
local function optimizeEffect(inst) if inst and inst.Parent and isEffectClass(inst) then if State.SavedEffects[inst] == nil then State.SavedEffects[inst] = inst.Enabled end; inst.Enabled = false end end
local function applyAdvancedLagOptimizer(enabled)
	enabled = (enabled == true); if enabled == State.LagOptimized then return end; if State.LagDescConn then pcall(function() State.LagDescConn:Disconnect() end); State.LagDescConn = nil end
	if not enabled then
		State.LagOptimized = false
		if State.SavedLighting then pcall(function() Lighting.GlobalShadows = State.SavedLighting.GlobalShadows; Lighting.FogEnd = State.SavedLighting.FogEnd; for eff, w in pairs(State.SavedLighting.Effects) do if eff and eff.Parent then eff.Enabled = w end end; for a, d in pairs(State.SavedLighting.Atmospheres) do if a and a.Parent then a.Density = d end end; for c, cv in pairs(State.SavedLighting.Clouds) do if c and c.Parent then c.Cover = cv end end end) end
		if State.SavedTerrain then pcall(function() local t = Workspace:FindFirstChildOfClass("Terrain"); if t then t.WaterWaveSize = State.SavedTerrain.WaveSize; t.WaterWaveSpeed = State.SavedTerrain.WaveSpeed; t.WaterReflectance = State.SavedTerrain.Reflectance; t.WaterTransparency = State.SavedTerrain.Transparency end end) end
		if State.SavedQuality then pcall(function() settings().Rendering.QualityLevel = State.SavedQuality end) end
		for eff, w in pairs(State.SavedEffects) do if eff and eff.Parent then pcall(function() eff.Enabled = w end) end end; table.clear(State.SavedEffects); return
	end
	local le, at, cl = {}, {}, {}; for _, eff in ipairs(Lighting:GetChildren()) do if eff:IsA("PostEffect") then le[eff] = eff.Enabled; eff.Enabled = false elseif eff:IsA("Atmosphere") then at[eff] = eff.Density; eff.Density = 0 elseif eff:IsA("Clouds") then cl[eff] = eff.Cover; eff.Cover = 0 end end
	pcall(function() State.SavedLighting = { GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd, Effects = le, Atmospheres = at, Clouds = cl }; Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9 end)
	pcall(function() local t = Workspace:FindFirstChildOfClass("Terrain"); if t then State.SavedTerrain = { WaveSize = t.WaterWaveSize, WaveSpeed = t.WaterWaveSpeed, Reflectance = t.WaterReflectance, Transparency = t.WaterTransparency }; t.WaterWaveSize = 0; t.WaterWaveSpeed = 0; t.WaterReflectance = 0; t.WaterTransparency = 0 end end)
	pcall(function() State.SavedQuality = settings().Rendering.QualityLevel; settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
	State.LagOptimized = true
	spawnLoop(function() for _, fn in ipairs({ "Enemies", "Characters", "_WorldOrigin" }) do local f = Workspace:FindFirstChild(fn); if f and State.Running and State.LagOptimized then local d = f:GetDescendants(); for i = 1, #d do if not State.Running or not State.LagOptimized then break end; optimizeEffect(d[i]); if i % 150 == 0 then task.wait() end end end end end)
	State.LagDescConn = addConn(Workspace.DescendantAdded:Connect(function(d) if State.Running and State.LagOptimized then optimizeEffect(d) end end))
end

-- 2. DERECE SILENT AIM TAHMİNİ & SIFIR ':' __namecall
local function isTargetStunnedOrFrozen(m) if not m or not m.Parent then return false end; local r, h = getRoot(m), getHum(m); if not r or not h then return false end; return r.Anchored or h.PlatformStand or h.WalkSpeed <= 3 or m:GetAttribute("Frozen") == true or m:GetAttribute("Stun") == true or m:FindFirstChild("Ice") ~= nil or m:FindFirstChild("Frozen") ~= nil end
local function getPredictedTargetCF(tc)
	local tr = getRoot(tc); if not tr then return nil end
	local vel = tr.AssemblyLinearVelocity; local prev = State.PrevVel[tc] or vel; local accel = (vel - prev) * 0.25; State.PrevVel[tc] = vel
	local t = Config.SilentAimPrediction + (math.clamp(State.PingMs / 1000, 0.03, 0.22) * 0.45)
	return CFrame.new(tr.Position + (Vector3.new(vel.X, math.clamp(vel.Y, -22, 22), vel.Z) * t) + (accel * (0.5 * t * t)))
end

local IgnoredRemotes = { CommF_ = true, Trade = true, TradeRemote = true, Teleport = true, BuyItem = true }
local function isCombatSkillRemoteNoColon(remote, char, netF, remF)
	if IgnoredRemotes[remote.Name] then return false end
	local p = remote.Parent; while p do if (char and p == char) or (netF and p == netF) then return true end; if remF and p == remF and remote.Name == "CommE" then return true end; p = p.Parent end
	return false
end

local function installSilentAimHooks()
	if not HooksSupported then State.SilentAimStatus = "UNSUPPORTED"; addLog("WARN", "Silent Aim desteklenmiyor."); return false end
	if not isTouchMode() and not State.MouseHooked and not env._TFHub_Hooks.Index and LP then
		local okM, mouse = pcall(function() return LP:GetMouse() end)
		if okM and mouse then
			local oldIndex; local okH, fn = pcall(function()
				return env.hookmetamethod(game, "__index", env.newcclosure(function(self, key)
					if type(oldIndex) ~= "function" then return end
					local st = env._TFHub_Hooks.ActiveState
					if st and st.Running and self == mouse and not env.checkcaller() then
						if tick() < st.FlashOverrideUntil and st.FlashOverrideCF and key == "Hit" then return st.FlashOverrideCF end
						if Config.SilentAim and tick() >= st.DeadLockUntil and not (Config.PauseInSafeZone and st.InSafeZone) and st.CachedAimCF then
							if key == "Hit" then return st.CachedAimCF elseif key == "Target" and st.CurrentTarget then return getRoot(st.CurrentTarget)
							elseif key == "UnitRay" then local cam = Workspace.CurrentCamera; if cam then return Ray.new(cam.CFrame.Position, (st.CachedAimCF.Position - cam.CFrame.Position).Unit) end end
						end
					end
					return oldIndex(self, key)
				end))
			end)
			if okH and type(fn) == "function" then oldIndex = fn; env._TFHub_Hooks.Index = true; State.MouseHooked = true else addLog("ERR", "Mouse hook hatası: " .. tostring(fn)) end
		end
	end
	if not State.NamecallHooked and not env._TFHub_Hooks.Namecall then
		local oldNamecall; local modulesF = ReplicatedStorage:FindFirstChild("Modules"); local netF = modulesF and modulesF:FindFirstChild("Net"); local remF = ReplicatedStorage:FindFirstChild("Remotes")
		local okH, fn = pcall(function()
			return env.hookmetamethod(game, "__namecall", env.newcclosure(function(self, ...)
				if type(oldNamecall) ~= "function" then return end
				local method = env.getnamecallmethod()
				if method ~= "FireServer" and method ~= "InvokeServer" then return oldNamecall(self, ...) end
				if typeof(self) ~= "Instance" or env.checkcaller() then return oldNamecall(self, ...) end
				local cn = self.ClassName; if cn ~= "RemoteEvent" and cn ~= "RemoteFunction" then return oldNamecall(self, ...) end
				local st = env._TFHub_Hooks.ActiveState
				if st and st.Running and Config.SilentAim and tick() >= st.DeadLockUntil and not (Config.PauseInSafeZone and st.InSafeZone) and st.CachedAimCF then
					if isCombatSkillRemoteNoColon(self, LP and LP.Character, netF, remF) then
						local pred = st.CachedAimCF; local n = select("#", ...); local args = { ... }; local changed = false
						for i = 1, n do local t = typeof(args[i]); if t == "Vector3" then args[i] = pred.Position; changed = true elseif t == "CFrame" then args[i] = pred; changed = true end end
						if changed then return oldNamecall(self, table.unpack(args, 1, n)) end
					end
				end
				return oldNamecall(self, ...)
			end))
		end)
		if okH and type(fn) == "function" then oldNamecall = fn; env._TFHub_Hooks.Namecall = true; State.NamecallHooked = true else addLog("ERR", "Remote hook hatası: " .. tostring(fn)) end
	end
	if State.MouseHooked or State.NamecallHooked then State.SilentAimStatus = isTouchMode() and "ACTIVE (Remote Only)" or "ACTIVE (Mouse + Remote)"; addLog("INFO", "Silent Aim: " .. State.SilentAimStatus); return true end
	State.SilentAimStatus = "HOOK FAILED"; return false
end

local function setupDynamicCamLock()
	pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end)
	RunService:BindToRenderStep(CAM_BIND, Enum.RenderPriority.Camera.Value + 5, function()
		if not State.Running or not Config.DynamicCamLock or tick() < State.DeadLockUntil or (Config.PauseInSafeZone and State.InSafeZone) then return end
		local target = State.CurrentTarget; if not target or not isAlive(target) or (Config.SkipSafeZoneTargets and isCharInSafeZone(target)) then return end
		if Config.CamLockOnlyInCombat and target ~= State.ActiveRival and (State.ThreatMap[target] or 0) <= tick() then return end
		local cam = Workspace.CurrentCamera; local tr = getRoot(target); local pred = getPredictedTargetCF(target)
		if cam and tr and pred then
			local lookDir = (pred.Position - cam.CFrame.Position).Unit
			if cam.CFrame.LookVector:Dot(lookDir) > 0.9994 then return end
			local alpha = math.clamp(Config.CamSmoothness + math.clamp((tr.AssemblyLinearVelocity.Magnitude / 140) + ((pred.Position - cam.CFrame.Position).Magnitude < 25 and 0.12 or 0), 0, 0.35), 0.08, 1.0)
			local goal = CFrame.lookAt(cam.CFrame.Position, pred.Position); cam.CFrame = (alpha >= 0.96) and goal or cam.CFrame:Lerp(goal, alpha)
		end
	end)
end

-- HAREKET
local function isCharMovable(lc, lr, hum) return lc and lr and hum and hum.Health > 0 and not hum.Sit and not lr.Anchored and hum:GetState() ~= Enum.HumanoidStateType.Dead and not isSwimmingOrWaterSkating(lc, hum, lr) end
local function doFlashStepBehind(tc)
	if (Config.PauseInSafeZone and State.InSafeZone) or not isAlive(tc) or tick() < State.DeadLockUntil or tick() < State.UserBusyUntil or (Config.SkipSafeZoneTargets and isCharInSafeZone(tc)) then return end
	local now = tick(); if not State.Running or (now - State.LastFlashStep) < 1.5 then return end
	local lc = LP and LP.Character; local lr = getRoot(lc); local hum = getHum(lc); if not isCharMovable(lc, lr, hum) then return end
	local tr = getRoot(tc); if not tr then return end; local dist = (tr.Position - lr.Position).Magnitude; if dist < 5 or dist > 95 then return end
	State.LastFlashStep = now; State.FlashOverrideCF = CFrame.new(tr.Position - (tr.CFrame.LookVector * Config.FlashStepDist) + Vector3.new(0, 1, 0), tr.Position); State.FlashOverrideUntil = now + 0.25; State.Status = "FLASH STEP"
	pressKey(SkillKeyCodes.R, 0.05)
	local tg = PG and PG:FindFirstChild("TouchGui"); if tg then State.ScriptCasting = true; for _, b in ipairs(tg:GetDescendants()) do if b:IsA("GuiButton") and (string.find(string.lower(b.Name), "flash") or string.find(string.lower(b.Name), "soru")) then fireGuiSignal(b.Activated); fireGuiSignal(b.MouseButton1Click) end end; State.ScriptCasting = false end
end
local function doSmartJump()
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick(); if not State.Running or (now - State.LastJump) < 0.70 then return end
	local lc = LP and LP.Character; local lr = getRoot(lc); local hum = getHum(lc); if not isCharMovable(lc, lr, hum) then return end
	State.LastJump = now; hum.Jump = true
end
local function doSmartGameDash(reason, threatModel)
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil or tick() < State.UserBusyUntil then return end
	local now = tick(); if (reason == "GAP CLOSE" or reason == "STRAFE") and (now - State.LastSkillCast < 0.80) then return end
	if not State.Running or (now - State.LastDash) < 1.50 then return end
	local lc = LP and LP.Character; local lr = getRoot(lc); local hum = getHum(lc); if not isCharMovable(lc, lr, hum) then return end
	State.LastDash = now; State.Status = "DASH (" .. tostring(reason or "STRAFE") .. ")"
	local threat = (threatModel and isAlive(threatModel) and threatModel) or (State.ActiveRival and isAlive(State.ActiveRival) and State.ActiveRival) or (State.CurrentTarget and isAlive(State.CurrentTarget) and State.CurrentTarget)
	local tr = threat and getRoot(threat); local dashDir = nil
	if tr then
		if reason == "GAP CLOSE" then local tw = Vector3.new(tr.Position.X - lr.Position.X, 0, tr.Position.Z - lr.Position.Z); if tw.Magnitude > 0.1 then dashDir = tw.Unit end
		else local away = Vector3.new(lr.Position.X - tr.Position.X, 0, lr.Position.Z - tr.Position.Z); if away.Magnitude > 0.1 then local dir = away.Unit; local side = (math.random(0, 1) == 0) and Vector3.new(-dir.Z, 0, dir.X) or Vector3.new(dir.Z, 0, -dir.X); dashDir = (dir * 0.45 + side * 0.85).Unit end end
	end
	if dashDir and dashDir.Magnitude > 0.1 then
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { lc }
		local hit = Workspace:Raycast(lr.Position, dashDir * 12, rp); if hit and hit.Instance and hit.Instance.CanCollide then dashDir = Vector3.new(-dashDir.Z, 0, dashDir.X).Unit end
		lr.CFrame = CFrame.lookAt(lr.Position, lr.Position + dashDir)
	end
	pressKey(SkillKeyCodes.Q, 0.05); State.ScriptCasting = true
	for _, rg in ipairs({ PG and PG:FindFirstChild("TouchGui"), PG and PG:FindFirstChild("Main") }) do if rg then for _, b in ipairs(rg:GetDescendants()) do if b:IsA("GuiButton") and string.find(string.lower(b.Name), "dash") then fireGuiSignal(b.Activated); fireGuiSignal(b.MouseButton1Click) end end end end
	State.ScriptCasting = false
end

local function restoreHitboxes() for root, orig in pairs(State.OrigHitboxes) do if root and root.Parent then root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end end; table.clear(State.OrigHitboxes) end
local function applyHitboxExpander(targets)
	if not Config.HitboxExpander then if next(State.OrigHitboxes) ~= nil then restoreHitboxes() end; return end
	local active = {}; for _, t in ipairs(targets) do local r = t.root; if r and r.Parent then active[r] = true; if not State.OrigHitboxes[r] then State.OrigHitboxes[r] = { Size = r.Size, Transparency = r.Transparency, CanCollide = r.CanCollide } end; local sz = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize); if r.Size ~= sz then r.Size = sz; r.Transparency = 0.75; r.CanCollide = false end end end
	for root, orig in pairs(State.OrigHitboxes) do if not active[root] or not root.Parent then if root and root.Parent then root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end; State.OrigHitboxes[root] = nil end end
end

-- WEAPON & SKILLS LAYER
local FruitNames = { "fruit", "meyve", "ice", "buz", "dough", "hamur", "kitsune", "portal", "rumble", "leopard", "t-rex", "light", "magma", "venom", "spirit", "control", "dragon", "ejderha", "buddha", "yeti", "gas", "flame", "quake", "shadow", "mammoth", "blizzard", "sound", "phoenix", "spider", "love", "sand", "dark", "rubber", "diamond", "barrier", "ghost" }
local function matchWeaponTool(tool, forceType)
	if not tool or not tool:IsA("Tool") then return false end
	local wt = forceType or Config.WeaponType; if wt == "All" then return true end
	local tip = tostring(tool.ToolTip or ""); local nm = string.lower(tool.Name)
	if wt == "Blox Fruit" then if tip == "Blox Fruit" then return true end; for _, fn in ipairs(FruitNames) do if string.find(nm, fn, 1, true) then return true end end; return false
	elseif wt == "Melee" then return tip == "Melee" or string.find(nm, "combat") or string.find(nm, "step") or string.find(nm, "karate") or string.find(nm, "claw") or string.find(nm, "superhuman") or string.find(nm, "godhuman") or string.find(nm, "sanguine") or string.find(nm, "breath") or string.find(nm, "talon")
	elseif wt == "Sword" then return tip == "Sword" or string.find(nm, "katana") or string.find(nm, "cdk") or string.find(nm, "yama") or string.find(nm, "tushita") or string.find(nm, "anchor") or string.find(nm, "trident") or string.find(nm, "cane") or string.find(nm, "blade") or string.find(nm, "lamp") or string.find(nm, "saber") or string.find(nm, "sword")
	elseif wt == "Gun" then return tip == "Gun" or string.find(nm, "rifle") or string.find(nm, "bazooka") or string.find(nm, "guitar") or string.find(nm, "kabucha") end
	return false
end
local function hasWeaponType(wt) local function scan(c) if not c then return false end; for _, ch in ipairs(c:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, wt) then return true end end; return false end; return scan(LP and LP.Character) or scan(LP and LP:FindFirstChildOfClass("Backpack")) end
local function detectEquippedLoadout() local m, f, s = nil, nil, nil; local function scan(c) if not c then return end; for _, ch in ipairs(c:GetChildren()) do if ch:IsA("Tool") then if not f and matchWeaponTool(ch, "Blox Fruit") then f = ch.Name end; if not s and matchWeaponTool(ch, "Sword") then s = ch.Name end; if not m and matchWeaponTool(ch, "Melee") then m = ch.Name end end end end; scan(LP and LP.Character); scan(LP and LP:FindFirstChildOfClass("Backpack")); return f, s, m end
local function validateComboSteps(steps) if type(steps) ~= "table" then return {} end; local vt = { ["Blox Fruit"] = true, Sword = true, Melee = true, Gun = true }; local clean = {}; for _, s in ipairs(steps) do if type(s) == "table" and vt[s.Tool] and type(s.Key) == "string" then local k = string.upper(s.Key); if SkillKeyCodes[k] then table.insert(clean, { Tool = s.Tool, Key = k, Delay = math.clamp(tonumber(s.Delay) or 0.35, 0.25, 3.0), Hold = math.clamp(tonumber(s.Hold) or 0.05, 0.04, 0.60) }) end end end; return clean end
local function refreshComboDisplay() State.ComboSteps = validateComboSteps(State.ComboSteps); Config.ComboData = HttpService:JSONEncode(State.ComboSteps); if ComboPara then local p = { "Loadout: " .. tostring(State.DetectedLoadout) }; for i, s in ipairs(State.ComboSteps) do table.insert(p, string.format("%d. [%s: %s] (%.2fs)", i, s.Tool, s.Key, s.Delay)) end; pcall(function() ComboPara:Set("Active Skill Combo", #State.ComboSteps > 0 and table.concat(p, "\n") or "Combo empty.") end) end end
local function generateBestComboForLoadout()
	local fn, sn, mn = detectEquippedLoadout(); local fL, sL, mL = string.lower(tostring(fn or "")), string.lower(tostring(sn or "")), string.lower(tostring(mn or ""))
	local fSeq, sSeq, mSeq = { { "V", 0.40, 0.05 }, { "C", 0.35, 0.05 }, { "Z", 0.34, 0.05 } }, { { "Z", 0.35, 0.05 }, { "X", 0.38, 0.05 } }, { { "Z", 0.35, 0.05 }, { "C", 0.38, 0.12 }, { "X", 0.35, 0.05 } }
	for k, seq in pairs(FruitOpeners) do if string.find(fL, k, 1, true) then fSeq = seq; break end end
	for k, seq in pairs(SwordCombos) do if string.find(sL, k, 1, true) then sSeq = seq; break end end
	for k, seq in pairs(StyleFinishers) do if string.find(mL, k, 1, true) then mSeq = seq; break end end
	local steps, ld = {}, {}; if fn then for _, s in ipairs(fSeq) do table.insert(steps, { Tool = "Blox Fruit", Key = s[1], Delay = s[2], Hold = s[3] }) end; table.insert(ld, fn) end
	if sn then for _, s in ipairs(sSeq) do table.insert(steps, { Tool = "Sword", Key = s[1], Delay = s[2], Hold = s[3] }) end; table.insert(ld, sn) end
	if mn then for _, s in ipairs(mSeq) do table.insert(steps, { Tool = "Melee", Key = s[1], Delay = s[2], Hold = s[3] }) end; table.insert(ld, mn) end
	if #steps == 0 then steps = { { Tool = "Blox Fruit", Key = "Z", Delay = 0.35, Hold = 0.05 }, { Tool = "Blox Fruit", Key = "X", Delay = 0.35, Hold = 0.05 }, { Tool = "Blox Fruit", Key = "C", Delay = 0.38, Hold = 0.05 } }; table.insert(ld, "Default Fruit") end
	State.ComboSteps = steps; State.ComboStepIdx = 1; State.DetectedLoadout = table.concat(ld, " + "); refreshComboDisplay(); return State.DetectedLoadout
end
local function equipSelectedWeapon(forceType)
	if tick() < State.UserBusyUntil then return nil end; local char = LP and LP.Character; local hum = getHum(char); if not char or not hum or hum.Health <= 0 then return nil end
	for _, ch in ipairs(char:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then return ch end end
	if isCharBusy(char) then return nil end; local bp = LP:FindFirstChildOfClass("Backpack")
	if bp then for _, ch in ipairs(bp:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then pcall(function() hum:EquipTool(ch) end); return (ch.Parent == char) and ch or nil end end end
	return nil
end

local function dumpSkillsTreeToLog()
	local m = PG and PG:FindFirstChild("Main"); local sk = m and (m:FindFirstChild("SkillsLayer") or m:FindFirstChild("Skills"))
	if not sk then addLog("WARN", "Main.SkillsLayer bulunamadı!"); return end
	local lines = {}; for _, d in ipairs(sk:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then local txt = (d:IsA("TextLabel") or d:IsA("TextButton")) and (" Text='" .. d.Text .. "'") or ""; table.insert(lines, d:GetFullName() .. " [" .. d.ClassName .. "]" .. txt); if #lines >= 20 then break end end end
	addLog("INFO", "SkillsLayer (" .. #lines .. "): " .. (#lines > 0 and table.concat(lines, "\n") or "Elinde araç yokken boş! Meyve/kılıç kuşanıp tekrar tara."))
end

local function refreshSkillCache(forceLog)
	local now = tick(); local curTool = LP and LP.Character and LP.Character:FindFirstChildOfClass("Tool")
	if not forceLog and curTool == State.LastCachedTool and (now - State.LastSkillScan < 2) then return end
	State.LastCachedTool = curTool; State.LastSkillScan = now; table.clear(State.SkillCache); table.clear(State.SkillBtnCache)
	local m = PG and PG:FindFirstChild("Main"); local sk = (m and (m:FindFirstChild("SkillsLayer") or m:FindFirstChild("Skills"))) or (PG and PG:FindFirstChild("SkillsLayer", true))
	if not sk then if forceLog then addLog("WARN", "Main.SkillsLayer yok!") end; return end
	local foundCount = 0
	for _, obj in ipairs(sk:GetDescendants()) do
		if obj:IsA("GuiObject") and obj.Name ~= "Title" and isGuiActuallyVisible(obj) then
			local keyHits = 0; for _, okKey in ipairs(SkillKeys) do if obj:FindFirstChild(okKey, true) then keyHits = keyHits + 1 end end
			if keyHits < 2 then
				local matchedKey = nil
				for _, k in ipairs(SkillKeys) do
					if obj.Name == k or string.find(obj.Name, "^" .. k .. " ") or string.find(obj.Name, "%[" .. k .. "%]") then matchedKey = k; break end
					if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and (obj.Text == k or string.find(obj.Text, "%[" .. k .. "%]")) then matchedKey = k; break end
					for _, ch in ipairs(obj:GetChildren()) do if ch:IsA("TextLabel") and (ch.Text == k or string.find(ch.Text, "%[" .. k .. "%]")) then matchedKey = k; break end end
					if matchedKey then break end
				end
				if matchedKey then
					local slot = obj:IsA("TextLabel") and obj.Parent or obj
					local cd = slot:FindFirstChild("Cooldown", true); if cd and cd:IsA("GuiObject") then State.SkillCache[matchedKey] = cd end
					local btns = State.SkillBtnCache[matchedKey] or {}; if slot:IsA("GuiButton") then table.insert(btns, slot) end
					for _, sub in ipairs(slot:GetDescendants()) do if sub:IsA("GuiButton") then table.insert(btns, sub) end end
					if #btns > 0 then State.SkillBtnCache[matchedKey] = btns; foundCount = foundCount + 1 end
				end
			end
		end
	end
	if forceLog then addLog("INFO", string.format("Skill Cache [%s]: %d buton slotu bulundu.", curTool and curTool.Name or "None", foundCount)); if foundCount == 0 then dumpSkillsTreeToLog() end end
end

local function isSkillReady(keyStr, toolType)
	local tKey = tostring(toolType or Config.WeaponType); if State.SkillCooldowns[tKey] and tick() < (State.SkillCooldowns[tKey][keyStr] or 0) then return false end
	refreshSkillCache(); local cd = State.SkillCache[keyStr]
	return not (cd and cd.Parent and cd.Visible and (cd.Size.Y.Scale > 0.02 or cd.Size.X.Scale > 0.02))
end

local function performAutoM1(targetChar, forceToolType)
	if Config.NoM1 or tick() < State.UserBusyUntil then return end
	local lc = LP and LP.Character; if tick() < State.DeadLockUntil or not isAlive(lc) or not isAlive(targetChar) or (Config.PauseInSafeZone and State.InSafeZone) or (Config.SkipSafeZoneTargets and isCharInSafeZone(targetChar)) then return end
	local plr = Players:GetPlayerFromCharacter(targetChar); if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return end
	local now = tick(); if now - State.LastSkillCast < 0.25 or now - State.LastAttack < 0.34 then return end
	local tool = equipSelectedWeapon(forceToolType or Config.WeaponType); if not tool then return end
	State.LastAttack = now; markCombatThreat(targetChar, 12, false); pcall(function() tool:Activate() end)
end

local function fireSkillButtonObj(btn)
	if not btn or not btn:IsA("GuiButton") or not btn.Visible then return false end
	State.ScriptCasting = true; local fired = false
	if fireGuiSignal(btn.Activated) then fired = true end; if fireGuiSignal(btn.MouseButton1Click) then fired = true end
	if type(firesignal) == "function" and pcall(firesignal, btn.TouchTap) then fired = true end
	State.ScriptCasting = false; return fired
end

local function castSkillNow(keyStr, kc, toolType, holdSec)
	local sentKey = pressKey(kc, holdSec or 0.05); refreshSkillCache(); local sentBtn = false; local btns = State.SkillBtnCache[keyStr]
	if btns then for _, b in ipairs(btns) do if b and b.Parent and fireSkillButtonObj(b) then sentBtn = true end end end
	if sentKey or sentBtn then local tKey = tostring(toolType or Config.WeaponType); State.SkillCooldowns[tKey] = State.SkillCooldowns[tKey] or {}; State.SkillCooldowns[tKey][keyStr] = tick() + 0.45; return true end
	return false
end

local function triggerBloxSkill(keyName, forceToolType, targetChar, holdSec)
	if not State.Running or tick() < State.DeadLockUntil or tick() < State.UserBusyUntil then return false end
	local lc = LP and LP.Character; if not isAlive(lc) or not isAlive(targetChar) or (Config.PauseInSafeZone and State.InSafeZone) or (Config.SkipSafeZoneTargets and isCharInSafeZone(targetChar)) then return false end
	local plr = Players:GetPlayerFromCharacter(targetChar); if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return false end
	local keyStr = string.upper(tostring(keyName or "Z")); local kc = SkillKeyCodes[keyStr]; if not kc then return false end
	local curTool = lc:FindFirstChildOfClass("Tool")
	if curTool and matchWeaponTool(curTool, forceToolType) then
		if castSkillNow(keyStr, kc, forceToolType, holdSec) then State.LastSkillCast = tick(); markCombatThreat(targetChar, 14, true); return true end; return false
	else
		if isCharBusy(lc) then return false end; equipSelectedWeapon(forceToolType)
		task.spawn(function()
			local deadline = tick() + 0.25; local equipped = false
			while State.Running and tick() < deadline do if isCharBusy(lc) then return end; local t = lc and lc:FindFirstChildOfClass("Tool"); if t and matchWeaponTool(t, forceToolType) then equipped = true; break end; RunService.Heartbeat:Wait() end
			if equipped and State.Running and tick() >= State.DeadLockUntil and tick() >= State.UserBusyUntil and isAlive(targetChar) and not (Config.PauseInSafeZone and State.InSafeZone) and not (Config.SkipSafeZoneTargets and isCharInSafeZone(targetChar)) then
				State.LastCachedTool = nil; if castSkillNow(keyStr, kc, forceToolType, holdSec) then State.LastSkillCast = tick(); markCombatThreat(targetChar, 14, true) end
			end
		end)
		return true
	end
end

-- DEFENSE & HAKI
local function isInstinctActive() local c = LP and LP.Character; if not c then return false end; if c:GetAttribute("Observation") == true or c:GetAttribute("Ken") == true then return true end; local m = PG and PG:FindFirstChild("Main"); if m and (m:FindFirstChild("ObservationActive") or (m:FindFirstChild("Dodge") and m.Dodge:IsA("GuiObject") and m.Dodge.Visible)) then return true end; return false end
local function applyHideInstinctUI() if not Config.HideInstinctUI then return end; for _, ct in ipairs({ Lighting, Workspace.CurrentCamera }) do if ct then for _, e in ipairs(ct:GetChildren()) do if e:IsA("PostEffect") then local n = string.lower(e.Name); if string.find(n, "ken") or string.find(n, "obs") or string.find(n, "dodge") or string.find(n, "blur") then e.Enabled = false end end end end end; local m = PG and PG:FindFirstChild("Main"); if m then for _, g in ipairs(m:GetChildren()) do if g:IsA("GuiObject") then local n = string.lower(g.Name); if string.find(n, "observation") or string.find(n, "kenblur") or string.find(n, "vignette") or n == "dodge" then g.Visible = false end end end end end
local function findToolByKeywords(char, kwList) local function chk(ct) if not ct then return nil end; for _, ch in ipairs(ct:GetChildren()) do if ch:IsA("Tool") then local n = string.lower(ch.Name); for _, kw in ipairs(kwList) do if string.find(n, kw, 1, true) then return ch end end end end end; return chk(char) or chk(LP and LP:FindFirstChildOfClass("Backpack")) end
local function getRaceEnergyPct(char) if not char then return 0 end; local awk = char:FindFirstChild("RaceEnergy"); if awk and (awk:IsA("NumberValue") or awk:IsA("IntValue")) then return math.clamp(awk.Value * 100, 0, 100) end; local ae = char:GetAttribute("RaceEnergy") or (LP and LP:GetAttribute("RaceEnergy")); if type(ae) == "number" then return math.clamp(ae * 100, 0, 100) end; return 0 end
local function isRaceV4Ready(char) return findToolByKeywords(char, AwakeningKeywords) ~= nil or getRaceEnergyPct(char) >= 99 end

local function stepHakiRaceAndPvP()
	local now = tick(); if Config.HideInstinctUI then applyHideInstinctUI() end
	local char = LP and LP.Character; local hum = getHum(char)
	if V4Bar then pcall(function() V4Bar:Set(getRaceEnergyPct(char), 100) end) end
	if HPBar and hum then pcall(function() HPBar:Set(hum.Health, math.max(hum.MaxHealth, 1)) end) end
	if now - State.LastHakiCheck < Config.HakiCheckInterval then return end; State.LastHakiCheck = now
	if now < State.DeadLockUntil or tick() < State.UserBusyUntil or not char or not hum or hum.Health <= 0 then return end
	local commF, commE = getCommF(), getCommE()
	if Config.AutoEnablePvP and not State.InPvP and not State.InSafeZone and (now - State.LastPvPTry >= 3.0) then State.LastPvPTry = now; if commF then pcall(function() commF:InvokeServer("EnablePvp") end) end end
	if Config.AutoBusoHaki and not char:FindFirstChild("HasBuso") and (now - State.LastBusoTry >= 3.0) then State.LastBusoTry = now; if commF then pcall(function() commF:InvokeServer("Buso") end) end end
	if Config.AutoInstinct and not isInstinctActive() and (now - State.LastKenTry >= 2.5) then State.LastKenTry = now; if commE then pcall(function() commE:FireServer("Ken", true) end) end end
	if Config.AutoRaceV3 and (now - State.LastV3 >= 3.5) then State.LastV3 = now; if commE then pcall(function() commE:FireServer("ActivateAbility") end) end; pressKey(SkillKeyCodes.T, 0.05) end
	if Config.AutoRaceV4 and (now - State.LastV4 >= 1.5) then local tr = char:FindFirstChild("RaceTransformed") ~= nil or char:GetAttribute("RaceTransformed") == true; if not tr and isRaceV4Ready(char) then State.LastV4 = now; pressKey(SkillKeyCodes.Y, 0.06) end end
end

-- TARGETING
local function scanOutgoingCombatHits(lr)
	local now = tick(); local recentlyAttacked = (now - State.LastManualAction < 2.2) or (now - State.LastAttack < 1.5) or (now - State.LastSkillCast < 1.5)
	local function chkModel(m)
		if not isAlive(m) or (Config.SkipSafeZoneTargets and isCharInSafeZone(m)) then return end
		local h = getHum(m); local r = getRoot(m); if not h or not r then return end
		local prev = State.EnemyLastHP[m]; if prev and h.Health < prev and recentlyAttacked and (r.Position - lr.Position).Magnitude <= 65 then markCombatThreat(m, 18, true) end; State.EnemyLastHP[m] = h.Health
	end
	for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then chkModel(plr.Character) end end
	local enemies = Workspace:FindFirstChild("Enemies"); if enemies then for _, npc in ipairs(enemies:GetChildren()) do chkModel(npc) end end
end

local function getNearbyTargets()
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return {} end
	local lc = LP and LP.Character; local lr = getRoot(lc); if not lc or not lr or not isAlive(lc) then return {} end
	local now = tick(); scanOutgoingCombatHits(lr)
	for m, exp in pairs(State.ThreatMap) do if not isAlive(m) or now > exp or (Config.SkipSafeZoneTargets and isCharInSafeZone(m)) then State.ThreatMap[m] = nil end end
	if State.ActiveRival then
		local rPlr = Players:GetPlayerFromCharacter(State.ActiveRival)
		if not isAlive(State.ActiveRival) or now > State.RivalUntil or (Config.SkipSafeZoneTargets and isCharInSafeZone(State.ActiveRival)) or (rPlr and Config.SkipPvPOffTargets and not isPlayerPvPEnabled(rPlr, State.ActiveRival)) then
			if State.ActiveRival.Parent and getHum(State.ActiveRival) and getHum(State.ActiveRival).Health <= 0 then State.Kills = State.Kills + 1 end
			State.ActiveRival = nil
		end
	end
	local list = {}
	local function consider(model, plr)
		if not model or model == lc or not model:IsA("Model") or not isAlive(model) then return end
		if Config.SkipSafeZoneTargets and isCharInSafeZone(model) then return end
		if plr then if isAllyOrTeammate(plr) or isTradingOrSitting(model) then return end; if Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model) then return end end
		local r = getRoot(model); local h = getHum(model); if not r or not h then return end; local d = (r.Position - lr.Position).Magnitude
		local isRival = (model == State.ActiveRival); local isThreat = ((State.ThreatMap[model] or 0) > now)
		if Config.OnlyCombatTargets and not (isRival or isThreat) then return end
		if d <= ((isRival or isThreat) and (Config.AttackRange * 1.45) or Config.AttackRange) then
			table.insert(list, { model = model, root = r, hum = h, dist = d, isPlayer = (plr ~= nil), isRival = isRival, isThreat = isThreat, frozen = isTargetStunnedOrFrozen(model) })
		end
	end
	if Config.TargetType == "Players" or Config.TargetType == "Both" then for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then consider(plr.Character, plr) end end end
	if Config.TargetType == "NPCs" or Config.TargetType == "Both" then local enemies = Workspace:FindFirstChild("Enemies"); if enemies then for _, npc in ipairs(enemies:GetChildren()) do consider(npc, nil) end end end
	if #list > 1 then
		table.sort(list, function(a, b)
			if Config.SmartRivalLock and a.isRival ~= b.isRival then return a.isRival end; if Config.SmartRivalLock and a.isThreat ~= b.isThreat then return a.isThreat end
			if Config.PrioritizePlayers and a.isPlayer ~= b.isPlayer then return a.isPlayer end; if Config.AutoPunishFrozen and a.frozen ~= b.frozen then return a.frozen end
			if Config.TargetPriority == "LowestHP" then if math.abs(a.hum.Health - b.hum.Health) > 0.01 then return a.hum.Health < b.hum.Health end; return a.dist < b.dist
			else if math.abs(a.dist - b.dist) > 0.01 then return a.dist < b.dist end; return a.hum.Health < b.hum.Health end
		end)
	end
	return list
end

-- HIGHLIGHT & ESP
local function updateTargetHighlight(tm, isRival)
	if not Config.TargetHighlight or not tm or not isAlive(tm) or (Config.SkipSafeZoneTargets and isCharInSafeZone(tm)) then if State.HighlightObj then pcall(function() State.HighlightObj:Destroy() end); State.HighlightObj = nil end; return end
	if not State.HighlightObj or not State.HighlightObj.Parent then local hl = Instance.new("Highlight"); hl.Name = "TFHubTargetHL"; hl.FillTransparency = 0.72; hl.OutlineTransparency = 0; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = (type(gethui) == "function" and gethui()) or CoreGui; State.HighlightObj = hl end
	State.HighlightObj.FillColor = isRival and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(6, 182, 212); State.HighlightObj.OutlineColor = Color3.fromRGB(255, 255, 255); State.HighlightObj.Adornee = tm
end
local function removeESP(m) local g = State.ESPObjects[m]; if g then pcall(function() g:Destroy() end) end; State.ESPObjects[m] = nil end
local function createESP(m, root, isP)
	local gui = Instance.new("BillboardGui"); gui.Name = "TFHub_ESP"; gui.Size = UDim2.fromOffset(145, 26); gui.StudsOffset = Vector3.new(0, 3.2, 0); gui.MaxDistance = 0; gui.AlwaysOnTop = true; gui.LightInfluence = 0; gui.Adornee = root; gui.Parent = (type(gethui) == "function" and gethui()) or CoreGui
	local lbl = Instance.new("TextLabel"); lbl.Name = "InfoLabel"; lbl.Size = UDim2.new(1, 0, 0, 15); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.TextStrokeTransparency = 0.5; lbl.Text = m.Name; lbl.Parent = gui
	local back = Instance.new("Frame"); back.Name = "HealthBack"; back.Position = UDim2.new(0.15, 0, 0, 17); back.Size = UDim2.new(0.7, 0, 0, 3); back.BackgroundColor3 = Color3.fromRGB(30, 30, 30); back.BorderSizePixel = 0; back.Parent = gui
	local fill = Instance.new("Frame"); fill.Name = "HealthFill"; fill.Size = UDim2.fromScale(1, 1); fill.BackgroundColor3 = isP and Color3.fromRGB(210, 80, 80) or Color3.fromRGB(75, 225, 125); fill.BorderSizePixel = 0; fill.Parent = back
	State.ESPObjects[m] = gui; return gui
end
local function updateESP()
	if not State.Running then return end; if not Config.PlayerESP and not Config.EnemyESP and not Config.NpcESP then for m in pairs(State.ESPObjects) do removeESP(m) end; return end
	local lr = getRoot(LP and LP.Character); if not lr then return end; local seen = {}
	if Config.PlayerESP then for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then local ch = plr.Character; local ia = isAllyOrTeammate(plr); if isAlive(ch) and (Config.ESPShowAllies or not ia) then local r, h = getRoot(ch), getHum(ch); if r and h then seen[ch] = true; local gui = State.ESPObjects[ch]; if not gui or not gui.Parent then gui = createESP(ch, r, true) end; gui.Adornee = r; gui.InfoLabel.TextColor3 = ia and Color3.fromRGB(110, 255, 160) or Color3.fromRGB(255, 110, 110); gui.InfoLabel.Text = string.format("%s • %.0fm", plr.DisplayName, (r.Position - lr.Position).Magnitude); gui.HealthBack.Visible = true; gui.HealthBack.HealthFill.Size = UDim2.fromScale(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 1) end end end end end
	if Config.EnemyESP then local en = Workspace:FindFirstChild("Enemies"); if en then local list = {}; for _, n in ipairs(en:GetChildren()) do if isAlive(n) then local r = getRoot(n); if r then table.insert(list, { m = n, r = r, d = (r.Position - lr.Position).Magnitude }) end end end; table.sort(list, function(a, b) return a.d < b.d end); for i = 1, math.min(#list, 8) do local it = list[i]; local h = getHum(it.m); seen[it.m] = true; local gui = State.ESPObjects[it.m]; if not gui or not gui.Parent then gui = createESP(it.m, it.r, false) end; gui.Adornee = it.r; gui.InfoLabel.TextColor3 = Color3.fromRGB(130, 220, 255); gui.InfoLabel.Text = string.format("[Enemy] %s • %.0fm", it.m.Name, it.d); gui.HealthBack.Visible = true; if h then gui.HealthBack.HealthFill.Size = UDim2.fromScale(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 1) end end end end
	if Config.NpcESP then local npcs = Workspace:FindFirstChild("NPCs"); if npcs then local list = {}; for _, n in ipairs(npcs:GetChildren()) do if n:IsA("Model") then local r = getRoot(n); if r then table.insert(list, { m = n, r = r, d = (r.Position - lr.Position).Magnitude }) end end end; table.sort(list, function(a, b) return a.d < b.d end); for i = 1, math.min(#list, 8) do local it = list[i]; seen[it.m] = true; local gui = State.ESPObjects[it.m]; if not gui or not gui.Parent then gui = createESP(it.m, it.r, false) end; gui.Adornee = it.r; gui.InfoLabel.TextColor3 = Color3.fromRGB(255, 220, 100); gui.InfoLabel.Text = string.format("[NPC] %s • %.0fm", it.m.Name, it.d); gui.HealthBack.Visible = false end end end
	for m in pairs(State.ESPObjects) do if not seen[m] or not m.Parent then removeESP(m) end end
end

-- CONFIG & UNLOAD
local function ensureCfgFolder() if type(makefolder) == "function" then pcall(function() if type(isfolder) ~= "function" or not isfolder(State.CfgFolder) then makefolder(State.CfgFolder) end end) end end
local function saveConfig(name) ensureCfgFolder(); Config.ComboData = HttpService:JSONEncode(validateComboSteps(State.ComboSteps)); local okJ, js = pcall(function() return HttpService:JSONEncode(Config) end); if not okJ then addLog("ERR", "Config encode hatası"); return false end; State.CfgMemory[name] = js; if type(writefile) == "function" then pcall(function() writefile(State.CfgFolder .. "/" .. name .. ".json", js) end) end; addLog("INFO", "Config kaydedildi: " .. name); return true end
local function loadConfig(name)
	local raw = State.CfgMemory[name]; if not raw and type(readfile) == "function" and type(isfile) == "function" and isfile(State.CfgFolder .. "/" .. name .. ".json") then local ok, t = pcall(readfile, State.CfgFolder .. "/" .. name .. ".json"); if ok then raw = t end end
	if not raw then addLog("WARN", "Config bulunamadı: " .. name); return false end; local okJ, dec = pcall(function() return HttpService:JSONDecode(raw) end); if not okJ or type(dec) ~= "table" then addLog("ERR", "Bozuk config JSON"); return false end
	State.IsLoading = true; dec.SilentAim = false
	for k, v in pairs(dec) do if Config[k] ~= nil and type(Config[k]) == type(v) then Config[k] = v; if Controls[k] and Controls[k].Set then pcall(function() Controls[k]:Set(v) end) end end end
	local okC, steps = pcall(function() return HttpService:JSONDecode(Config.ComboData) end); if okC and type(steps) == "table" then State.ComboSteps = validateComboSteps(steps); refreshComboDisplay() end
	State.IsLoading = false; applyAdvancedLagOptimizer(Config.LagOptimization); updateESP(); addLog("INFO", "Config yüklendi: " .. name); return true
end
local function unloadHub()
	State.Running = false; env._TFHub_Hooks.ActiveState = nil; releaseAllHeldKeys(); applyAdvancedLagOptimizer(false)
	pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end); restoreHitboxes(); updateTargetHighlight(nil)
	for _, c in ipairs(State.Conns) do pcall(function() c:Disconnect() end) end; State.Conns = {}
	for _, c in ipairs(State.CharConns) do pcall(function() c:Disconnect() end) end; State.CharConns = {}
	for _, th in ipairs(State.Threads) do if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end end; State.Threads = {}
	for m in pairs(State.ESPObjects) do removeESP(m) end; TefeciUI:Destroy()
	if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub

-- ============================================================================
-- TEFECİ UI PENCERE VE SEKMELERİ
-- ============================================================================
local Window = TefeciUI:CreateWindow({ Title = "TEFECİ HUB", Subtitle = "Blox Fruits Combat V2.3", Theme = "TH Neon", OnClose = unloadHub })
local TabCombat   = Window:CreateTab({ Name = "COMBAT", Icon = "combat" })
local TabAim      = Window:CreateTab({ Name = "AIM", Icon = "aim" })
local TabMovement = Window:CreateTab({ Name = "MOVEMENT", Icon = "wind" })
local TabDefense  = Window:CreateTab({ Name = "DEFENSE", Icon = "shield" })
local TabPlayer   = Window:CreateTab({ Name = "PLAYER", Icon = "esp" })
local TabSettings = Window:CreateTab({ Name = "SETTINGS", Icon = "settings" })
local TabLogs     = Window:CreateTab({ Name = "LOGS", Icon = "code" })

HPBar         = TabCombat:CreateProgressBar({ Name = "Player HP %", Value = 100, Max = 100 })
StatusPara    = TabCombat:CreateParagraph({ Title = "Combat Status", Content = "STANDBY • PvP: OFF • Target: None" })
ComboPara     = TabCombat:CreateParagraph({ Title = "Active Skill Combo", Content = "Auto" })
AimStatusPara = TabAim:CreateParagraph({ Title = "Silent Aim Status", Content = State.SilentAimStatus })
LogsPara      = TabLogs:CreateParagraph({ Title = "Errors: 0 | Lines: 0", Content = "Henüz log kaydı yok." })

Controls.OnlyCombatTargets = TabCombat:CreateToggle({ Name = "Only Lock Combat Targets", CurrentValue = Config.OnlyCombatTargets, Callback = function(v) Config.OnlyCombatTargets = v end })
Controls.AutoAttack = TabCombat:CreateToggle({ Name = "Auto M1", CurrentValue = Config.AutoAttack, Callback = function(v) Config.AutoAttack = v; if v and Config.NoM1 then Config.NoM1 = false; if Controls.NoM1 then Controls.NoM1:Set(false) end end end })
Controls.NoM1 = TabCombat:CreateToggle({ Name = "No M1 (Skills Only)", CurrentValue = Config.NoM1, Callback = function(v) Config.NoM1 = v; if v then Config.AutoAttack = false; if Controls.AutoAttack then Controls.AutoAttack:Set(false) end end end })
Controls.AutoCombo = TabCombat:CreateToggle({ Name = "Auto Combo (Hold Supported)", CurrentValue = Config.AutoCombo, Callback = function(v) Config.AutoCombo = v; State.ComboStepIdx = 1 end })
Controls.AutoSkill = TabCombat:CreateToggle({ Name = "Auto Skill", CurrentValue = Config.AutoSkill, Callback = function(v) Config.AutoSkill = v end })
Controls.WeaponType = TabCombat:CreateDropdown({ Name = "Weapon Type", Options = { "Blox Fruit", "Melee", "Sword", "Gun", "All" }, CurrentOption = Config.WeaponType, Callback = function(v) Config.WeaponType = v end })
Controls.TargetType = TabCombat:CreateDropdown({ Name = "Target Type", Options = { "Players", "NPCs", "Both" }, CurrentOption = Config.TargetType, Callback = function(v) Config.TargetType = v end })
Controls.TargetPriority = TabCombat:CreateDropdown({ Name = "Target Priority", Options = { "Closest", "LowestHP" }, CurrentOption = Config.TargetPriority, Callback = function(v) Config.TargetPriority = v end })
Controls.AttackRange = TabCombat:CreateSlider({ Name = "Attack Range", Min = 20, Max = 150, Increment = 5, CurrentValue = Config.AttackRange, Suffix = "m", Callback = function(v) Config.AttackRange = v end })
Controls.PrioritizePlayers = TabCombat:CreateToggle({ Name = "Prioritize Players", CurrentValue = Config.PrioritizePlayers, Callback = function(v) Config.PrioritizePlayers = v end })
Controls.SmartRivalLock = TabCombat:CreateToggle({ Name = "Smart Rival Lock", CurrentValue = Config.SmartRivalLock, Callback = function(v) Config.SmartRivalLock = v; if not v then State.ActiveRival = nil end end })
TabCombat:CreateButton({ Name = "Generate Best Skill Combo", Icon = "bolt", Callback = function() local ld = generateBestComboForLoadout(); TefeciUI:Notify({ Title = "Combo", Content = ld .. " oluşturuldu!", Type = "success", Duration = 2 }) end })

Controls.SilentAim = TabAim:CreateToggle({ Name = "Silent Aim (2nd-Order Pred)", CurrentValue = Config.SilentAim, Callback = function(v)
	if v then local ok = installSilentAimHooks(); Config.SilentAim = ok; if not ok and Controls.SilentAim then Controls.SilentAim:Set(false) end
	else Config.SilentAim = false; State.SilentAimStatus = HooksSupported and "DISABLED" or "UNSUPPORTED" end
	if AimStatusPara then AimStatusPara:Set("Silent Aim Status", State.SilentAimStatus) end
end })
Controls.SilentAimPrediction = TabAim:CreateSlider({ Name = "Prediction", Min = 0, Max = 0.35, Increment = 0.01, CurrentValue = Config.SilentAimPrediction, Suffix = "s", Callback = function(v) Config.SilentAimPrediction = v end })
Controls.DynamicCamLock = TabAim:CreateToggle({ Name = "Dynamic Camera Lock", CurrentValue = Config.DynamicCamLock, Callback = function(v) Config.DynamicCamLock = v end })
Controls.CamSmoothness = TabAim:CreateSlider({ Name = "Camera Smoothness", Min = 0.08, Max = 1.0, Increment = 0.02, CurrentValue = Config.CamSmoothness, Callback = function(v) Config.CamSmoothness = v end })
Controls.HitboxExpander = TabAim:CreateToggle({ Name = "Hitbox Expander", CurrentValue = Config.HitboxExpander, Callback = function(v) Config.HitboxExpander = v; if not v then restoreHitboxes() end end })
Controls.HitboxSize = TabAim:CreateSlider({ Name = "Hitbox Size", Min = 4, Max = 30, Increment = 1, CurrentValue = Config.HitboxSize, Callback = function(v) Config.HitboxSize = v end })

TabMovement:CreateParagraph({ Title = "Aggressive Combat & Ice Safe", Content = "HP %25 altında bile kaçmaz, savaşmaya devam eder. Ice su yürüyüşünde otomatik durur." })
Controls.AutoSmartDash = TabMovement:CreateToggle({ Name = "Smart Dash (Gap/Strafe)", CurrentValue = Config.AutoSmartDash, Callback = function(v) Config.AutoSmartDash = v end })
Controls.AutoSkillEvade = TabMovement:CreateToggle({ Name = "Skill Evade (Burst Strafe)", CurrentValue = Config.AutoSkillEvade, Callback = function(v) Config.AutoSkillEvade = v end })
Controls.AutoAirPvP = TabMovement:CreateToggle({ Name = "Air PvP Jump", CurrentValue = Config.AutoAirPvP, Callback = function(v) Config.AutoAirPvP = v end })
Controls.AutoFlashStepBehind = TabMovement:CreateToggle({ Name = "Flash Step Behind (R)", CurrentValue = Config.AutoFlashStepBehind, Callback = function(v) Config.AutoFlashStepBehind = v end })
Controls.FlashStepDist = TabMovement:CreateSlider({ Name = "Flash Step Distance", Min = 2, Max = 10, Increment = 0.5, CurrentValue = Config.FlashStepDist, Callback = function(v) Config.FlashStepDist = v end })

V4Bar = TabDefense:CreateProgressBar({ Name = "Race V4 Energy", Value = 0, Max = 100 })
Controls.AutoEnablePvP = TabDefense:CreateToggle({ Name = "Auto Enable PvP", CurrentValue = Config.AutoEnablePvP, Callback = function(v) Config.AutoEnablePvP = v end })
Controls.AutoBusoHaki = TabDefense:CreateToggle({ Name = "Auto Buso Haki", CurrentValue = Config.AutoBusoHaki, Callback = function(v) Config.AutoBusoHaki = v end })
Controls.AutoInstinct = TabDefense:CreateToggle({ Name = "Auto Ken Haki", CurrentValue = Config.AutoInstinct, Callback = function(v) Config.AutoInstinct = v end })
Controls.HideInstinctUI = TabDefense:CreateToggle({ Name = "Hide Instinct UI", CurrentValue = Config.HideInstinctUI, Callback = function(v) Config.HideInstinctUI = v; if v then applyHideInstinctUI() end end })
Controls.AutoRaceV3 = TabDefense:CreateToggle({ Name = "Auto Race V3", CurrentValue = Config.AutoRaceV3, Callback = function(v) Config.AutoRaceV3 = v end })
Controls.AutoRaceV4 = TabDefense:CreateToggle({ Name = "Auto Race V4", CurrentValue = Config.AutoRaceV4, Callback = function(v) Config.AutoRaceV4 = v end })
Controls.AntiStun = TabDefense:CreateToggle({ Name = "Anti-Stun (Safe)", CurrentValue = Config.AntiStun, Callback = function(v) Config.AntiStun = v end })
Controls.PauseInSafeZone = TabDefense:CreateToggle({ Name = "Pause In SafeZone", CurrentValue = Config.PauseInSafeZone, Callback = function(v) Config.PauseInSafeZone = v end })
Controls.SkipSafeZoneTargets = TabDefense:CreateToggle({ Name = "Skip SafeZone Targets", CurrentValue = Config.SkipSafeZoneTargets, Callback = function(v) Config.SkipSafeZoneTargets = v end })
Controls.SkipPvPOffTargets = TabDefense:CreateToggle({ Name = "Skip PvP OFF Targets", CurrentValue = Config.SkipPvPOffTargets, Callback = function(v) Config.SkipPvPOffTargets = v end })
Controls.SkipAllies = TabDefense:CreateToggle({ Name = "Skip Allies / Crew", CurrentValue = Config.SkipAllies, Callback = function(v) Config.SkipAllies = v; table.clear(State.AllyCache) end })
Controls.SkipFriends = TabDefense:CreateToggle({ Name = "Skip Roblox Friends", CurrentValue = Config.SkipFriends, Callback = function(v) Config.SkipFriends = v; table.clear(State.AllyCache) end })

Controls.TargetHighlight = TabPlayer:CreateToggle({ Name = "Target Highlight", CurrentValue = Config.TargetHighlight, Callback = function(v) Config.TargetHighlight = v; if not v then updateTargetHighlight(nil) end end })
Controls.PlayerESP = TabPlayer:CreateToggle({ Name = "Player ESP", CurrentValue = Config.PlayerESP, Callback = function(v) Config.PlayerESP = v; updateESP() end })
Controls.ESPShowAllies = TabPlayer:CreateToggle({ Name = "Show Allies in ESP", CurrentValue = Config.ESPShowAllies, Callback = function(v) Config.ESPShowAllies = v; updateESP() end })
Controls.EnemyESP = TabPlayer:CreateToggle({ Name = "Enemy ESP", CurrentValue = Config.EnemyESP, Callback = function(v) Config.EnemyESP = v; updateESP() end })
Controls.NpcESP = TabPlayer:CreateToggle({ Name = "NPC ESP", CurrentValue = Config.NpcESP, Callback = function(v) Config.NpcESP = v; updateESP() end })
Controls.AntiAFK = TabPlayer:CreateToggle({ Name = "Anti-AFK (Safe)", CurrentValue = Config.AntiAFK, Callback = function(v) Config.AntiAFK = v end })

Controls.MobileNoKeySteal = TabSettings:CreateToggle({ Name = "Block VIM Keys on Mobile", CurrentValue = Config.MobileNoKeySteal, Callback = function(v) Config.MobileNoKeySteal = v end })
Controls.UserInputPriority = TabSettings:CreateToggle({ Name = "User Input Priority", CurrentValue = Config.UserInputPriority, Callback = function(v) Config.UserInputPriority = v end })
Controls.LagOptimization = TabSettings:CreateToggle({ Name = "FPS Optimizer (Reversible)", CurrentValue = Config.LagOptimization, Callback = function(v) Config.LagOptimization = v; applyAdvancedLagOptimizer(v) end })
Controls.AutoSaveConfig = TabSettings:CreateToggle({ Name = "Auto Save Config", CurrentValue = Config.AutoSaveConfig, Callback = function(v) Config.AutoSaveConfig = v end })
TabSettings:CreateButton({ Name = "Save Config Now", Icon = "config", Callback = function() saveConfig(State.SelectedCfg) end })
TabSettings:CreateButton({ Name = "Load Saved Config", Icon = "config", Callback = function() loadConfig(State.SelectedCfg) end })
TabSettings:CreateButton({ Name = "Unload Hub", Icon = "shield", Callback = unloadHub })

TabLogs:CreateButton({ Name = "COPY LOGS (Tek Tıkla Kopyala)", Icon = "code", Callback = copyLogsToClipboard })
TabLogs:CreateButton({ Name = "SCAN SKILLS UI (SkillsLayer Tara)", Icon = "search", Callback = function() refreshSkillCache(true) end })
TabLogs:CreateButton({ Name = "CLEAR LOGS", Icon = "info", Callback = function() table.clear(State.Logs); State.ErrCount = 0; refreshLogUI() end })

-- BAŞLANGIÇ
hookSafeZoneFolder(); hookSafeZoneNotifications(); setupDynamicCamLock(); generateBestComboForLoadout()
addLog("INFO", "TEFECİ HUB V2.3 başlatıldı. TefeciUI v2.0.2 aktif.")
refreshLogUI()

if LP then addConn(LP.Idled:Connect(function() if State.Running and Config.AntiAFK then local lc = LP.Character; local hum = getHum(lc); local lr = getRoot(lc); if hum and lr and hum.Health > 0 and not hum.Sit and not isSwimmingOrWaterSkating(lc, hum, lr) then hum.Jump = true end end end)) end

local function clearCombatLocksOnDeath() State.CurrentTarget = nil; State.CachedAimCF = nil; State.ActiveRival = nil; State.TargetName = "None"; State.LastDamageTime = 0; State.InCombat = false; State.DeadLockUntil = tick() + 4.5; table.clear(State.ThreatMap); restoreHitboxes(); updateTargetHighlight(nil) end
local function hookDamageDash(char)
	for _, c in ipairs(State.CharConns) do pcall(function() c:Disconnect() end) end; State.CharConns = {}
	local hum = getHum(char) or char:WaitForChild("Humanoid", 5); if not hum or not State.Running then return end; State.LastHealth = hum.Health
	table.insert(State.CharConns, hum.Died:Connect(function() if State.Running then clearCombatLocksOnDeath() end end))
	table.insert(State.CharConns, hum.HealthChanged:Connect(function(newHp)
		if not State.Running then return end; if newHp <= 0 then clearCombatLocksOnDeath(); return end
		if State.LastHealth and newHp < State.LastHealth and tick() >= State.DeadLockUntil then
			local dmg = State.LastHealth - newHp; State.LastDamageTime = tick(); local attacker = Config.SmartRivalLock and detectAttackerOnDamage() or nil
			local burstPct = (dmg / math.max(hum.MaxHealth, 1)) * 100
			if Config.AutoSkillEvade and burstPct >= 8 then doSmartJump(); doSmartGameDash("STRAFE", attacker)
			elseif Config.AutoSmartDash then doSmartGameDash("STRAFE", attacker) end
		end
		State.LastHealth = newHp
	end))
end
if LP and LP.Character then hookDamageDash(LP.Character) end
if LP then addConn(LP.CharacterAdded:Connect(function(c) if State.Running then clearCombatLocksOnDeath(); State.DeadLockUntil = 0; State.LastCachedTool = nil; hookDamageDash(c) end end)) end

local frames, lastTick = 0, os.clock()
addConn(RunService.RenderStepped:Connect(function()
	if not State.Running then return end; frames = frames + 1; local now = os.clock()
	if now - lastTick >= 1 then State.Fps = math.floor(frames / (now - lastTick) + 0.5); frames = 0; lastTick = now; pcall(function() local ns = Stats:FindFirstChild("Network"); local ssi = ns and ns:FindFirstChild("ServerStatsItem"); local dp = ssi and ssi:FindFirstChild("Data Ping"); if dp then State.PingMs = math.floor(dp:GetValue() + 0.5) end end) end
end))

addConn(RunService.Heartbeat:Connect(function()
	if not State.Running then return end
	if State.CurrentTarget and (not isAlive(State.CurrentTarget) or (Config.SkipSafeZoneTargets and isCharInSafeZone(State.CurrentTarget))) then
		State.CurrentTarget = nil; State.CachedAimCF = nil; State.TargetName = "None"; updateTargetHighlight(nil)
	end
	State.CachedAimCF = (Config.SilentAim and State.CurrentTarget and isAlive(State.CurrentTarget) and not (Config.PauseInSafeZone and State.InSafeZone)) and getPredictedTargetCF(State.CurrentTarget) or nil
	if not Config.AntiStun then return end
	local lc = LP and LP.Character; local hum = getHum(lc); local lr = getRoot(lc)
	if not lc or not hum or not lr or hum.Health <= 0 or hum.Sit or isSwimmingOrWaterSkating(lc, hum, lr) then return end
	if hum.PlatformStand and (lc:GetAttribute("Stun") == true or lc:GetAttribute("Frozen") == true) then hum.PlatformStand = false end
	if hum.WalkSpeed < 12 and (lc:GetAttribute("Stun") == true or lc:GetAttribute("Frozen") == true) then hum.WalkSpeed = 16 end
end))

spawnLoop(function()
	while State.Running do
		updatePlayerZoneAndPvPState()
		local lc = LP and LP.Character; local hum = getHum(lc); local lr = getRoot(lc)
		if lc and hum and lr and hum.Health > 0 and not hum.Sit and tick() >= State.DeadLockUntil then
			if Config.PauseInSafeZone and State.InSafeZone then
				applyHitboxExpander({}); updateTargetHighlight(nil); State.CurrentTarget = nil; State.CachedAimCF = nil; State.NearbyEnemyCount = 0; State.Status = "SAFE ZONE"
			else
				local targets = getNearbyTargets(); applyHitboxExpander(targets); local top = targets[1]; State.NearbyEnemyCount = #targets
				if top and isAlive(top.model) and not (top.isPlayer and isTradingOrSitting(top.model)) then
					local target = top.model; State.CurrentTarget = target; State.TargetName = target.Name
					State.TargetDist = math.floor(top.dist * 10 + 0.5) / 10; State.TargetHP = math.floor(top.hum.Health + 0.5); State.TargetFrozen = top.frozen
					updateTargetHighlight(target, top.isRival)

					if Config.AutoAirPvP and (top.hum.FloorMaterial == Enum.Material.Air or (top.root.Position.Y - lr.Position.Y) > 8) then doSmartJump() end
					if Config.AutoFlashStepBehind or (Config.AutoPunishFrozen and top.frozen) then doFlashStepBehind(target) end
					if Config.AutoSmartDash then
						if top.dist > 22 and top.dist <= 65 then doSmartGameDash("GAP CLOSE", target)
						elseif top.dist < 18 and not top.frozen then doSmartGameDash("STRAFE", target) end
					end

					if Config.AutoCombo and #State.ComboSteps > 0 and (not Config.ComboOnlyFrozen or top.frozen) then
						if tick() >= State.NextComboAt then
							local fired = false
							for _ = 1, #State.ComboSteps do
								local step = State.ComboSteps[State.ComboStepIdx]; State.ComboStepIdx = (State.ComboStepIdx % #State.ComboSteps) + 1
								local rangeOk = (step.Tool == "Blox Fruit") or (top.dist <= 35)
								if step and rangeOk and hasWeaponType(step.Tool) and isSkillReady(step.Key, step.Tool) then
									if triggerBloxSkill(step.Key, step.Tool, target, step.Hold) then
										State.NextComboAt = tick() + (tonumber(step.Delay) or 0.35)
										State.Status = "COMBO [" .. step.Tool .. " " .. step.Key .. "]"
										fired = true; break
									end
								end
							end
							if not fired then State.NextComboAt = tick() + 0.08 end
						end
					elseif Config.AutoSkill and (tick() - State.LastSkill >= Config.SkillInterval) then
						local k = Config.SelectedSkillKey
						if Config.SkillMode == "Cycle All" then for _ = 1, #SkillKeys do local cand = SkillKeys[State.SkillIdx]; State.SkillIdx = (State.SkillIdx % #SkillKeys) + 1; if isSkillReady(cand, Config.WeaponType) then k = cand; break end end end
						if isSkillReady(k, Config.WeaponType) and triggerBloxSkill(k, Config.WeaponType, target, 0.05) then State.LastSkill = tick(); State.Status = "SKILL [" .. tostring(k) .. "]" end
					end

					if not Config.NoM1 and Config.AutoAttack then performAutoM1(target, Config.WeaponType) end
				else updateTargetHighlight(nil); State.CurrentTarget = nil; State.CachedAimCF = nil; State.TargetName = "None"; State.TargetDist = 0; State.TargetHP = 0; State.TargetFrozen = false; State.Status = "STANDBY" end
			end
		else applyHitboxExpander({}); updateTargetHighlight(nil); State.CurrentTarget = nil; State.CachedAimCF = nil; State.NearbyEnemyCount = 0 end
		task.wait(0.08)
	end
end)

spawnLoop(function()
	local tickCount = 0
	while State.Running do
		tickCount = tickCount + 1; stepHakiRaceAndPvP()
		if Config.PlayerESP or Config.EnemyESP or Config.NpcESP then pcall(updateESP) end
		if StatusPara then pcall(function() StatusPara:Set("Combat Status", string.format("%s | PvP: %s | Safe: %s\nTarget: %s (%.1fm) | Kills: %d | FPS: %d | Ping: %dms", State.Status, State.InPvP and "ON" or "OFF", State.InSafeZone and "YES" or "NO", State.TargetName, State.TargetDist, State.Kills, State.Fps, State.PingMs)) end) end
		if tickCount % 40 == 0 then local now = tick(); for m, exp in pairs(State.ThreatMap) do if not isAlive(m) or now > exp then State.ThreatMap[m] = nil end end; for plr, c in pairs(State.AllyCache) do if not plr.Parent or now > c.exp then State.AllyCache[plr] = nil end end end
		task.wait(0.45)
	end
end)
