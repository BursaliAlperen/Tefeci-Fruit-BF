-- TEFECİ HUB | BLOX FRUITS V2.9 (WindUI • Auto PvP On • No CFrame TP • No Z/X/C/V/B Auto-Press)
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VIM = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer or (Players:GetPropertyChangedSignal("LocalPlayer"):Wait() and Players.LocalPlayer)
local PG = LP and (LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10))
local HUB_TAG = "_TFHub_BF_Combat_V2_Cleanup"
local CAM_BIND = "TFHubDynamicCamLock"

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env[HUB_TAG]) == "function" then pcall(env[HUB_TAG]) end

local okUI, WindUI = pcall(function()
	return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
end)
if not okUI or type(WindUI) ~= "table" then
	warn("[TEFECİ HUB] WindUI yüklenemedi: " .. tostring(WindUI))
	return
end

local Config = {
	-- Fighting Style <-> Fruit geçişi (Z/X/C/V/B basımı YOK)
	AutoSwapStyleFruit = true,
	SwapMode = "Smart (Near Style / Far Fruit)",
	SwapInterval = 1.1,
	StyleCloseRange = 28,

	-- Hareket & Flash Step (CFrame TP YOK)
	AutoSmartDash = true,
	AutoSkillEvade = true,
	AutoAirPvP = true,
	AutoFlashStepBehind = true,
	FlashCooldown = 1.4,

	-- Defans & Oto PvP Açma & V4
	AutoEnablePvP = true,
	PvPCheckInterval = 2.0,
	AutoBusoHaki = true,
	AutoInstinct = true,
	AutoRaceV3 = true,
	AutoRaceV4 = true,
	V4ForceSpamY = true,
	AntiStun = true,
	PauseInSafeZone = true,
	SkipSafeZoneTargets = true,
	SkipPvPOffTargets = true,
	SkipAllies = true,
	SkipFriends = false,

	-- Hedef & Görsel
	AttackRange = 140,
	TargetHighlight = true,
	DynamicCamLock = false,
	AntiAFK = true,
}

local State = {
	Running = true,
	InSafeZone = false,
	SafeZoneUntil = 0,
	InPvP = false,
	CurrentTarget = nil,
	LastSwap = 0,
	SwapToggle = false,
	LastDash = 0,
	LastJump = 0,
	LastFlash = 0,
	LastHaki = 0,
	LastBuso = 0,
	LastKen = 0,
	LastPvP = 0,
	LastV3 = 0,
	LastV4 = 0,
	LastHealth = nil,
	HighlightObj = nil,
	AllyCache = {},
	FriendCache = {},
	Conns = {},
	CharConns = {},
	Threads = {},
}

local Window, StatusPara = nil, nil

local function addConn(c)
	if c and State.Running then table.insert(State.Conns, c) elseif c then pcall(function() c:Disconnect() end) end
	return c
end
local function spawnLoop(fn)
	if not State.Running then return nil end
	local th = task.spawn(function() pcall(fn) end)
	table.insert(State.Threads, th)
	return th
end
local function setPara(para, title, desc)
	if not para then return end
	pcall(function()
		if type(para.SetTitle) == "function" then para:SetTitle(tostring(title)) end
		if type(para.SetDesc) == "function" then para:SetDesc(tostring(desc)) end
	end)
end

local function getRoot(c) return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart) end
local function getHum(c) return c and c:FindFirstChildOfClass("Humanoid") end
local function isAlive(c)
	if not c or not c.Parent then return false end
	local h, r = getHum(c), getRoot(c)
	if not h or not r or h.Health <= 0 or h:GetState() == Enum.HumanoidStateType.Dead then return false end
	local plr = Players:GetPlayerFromCharacter(c)
	return not (plr and plr.Character ~= c)
end
local function isTradingOrSitting(c)
	local h = getHum(c)
	return h ~= nil and (h.Sit == true or h.SeatPart ~= nil)
end

local function tapKey(kc, hold)
	if not kc or not State.Running then return end
	local dur = math.clamp(tonumber(hold) or 0.06, 0.04, 0.20)
	pcall(function() VIM:SendKeyEvent(true, kc, false, game) end)
	task.delay(dur, function()
		pcall(function() VIM:SendKeyEvent(false, kc, false, game) end)
	end)
end

local function fireGuiSignal(sig)
	if not sig then return false end
	if type(firesignal) == "function" and pcall(function() firesignal(sig) end) then return true end
	if type(getconnections) == "function" then
		local ok, cs = pcall(function() return getconnections(sig) end)
		if ok and type(cs) == "table" then
			for _, c in ipairs(cs) do
				pcall(function()
					if type(c.Fire) == "function" then c:Fire() elseif type(c.Function) == "function" then c.Function() end
				end)
			end
			return true
		end
	end
	return false
end

local FruitKeywords = { "fruit", "meyve", "ice", "buz", "dough", "kitsune", "portal", "rumble", "leopard", "t-rex", "light", "magma", "venom", "spirit", "control", "dragon", "buddha", "yeti", "gas", "flame", "quake", "shadow", "mammoth", "blizzard", "sound", "phoenix", "spider", "love", "sand", "dark", "rubber", "diamond", "barrier", "ghost", "gravity", "tiger" }
local function isStyleTool(tool)
	if not tool or not tool:IsA("Tool") then return false end
	local tip, nm = tostring(tool.ToolTip or ""), string.lower(tool.Name)
	return tip == "Melee" or tip == "Fighting Style" or string.find(nm, "combat", 1, true) or string.find(nm, "step", 1, true) or string.find(nm, "karate", 1, true) or string.find(nm, "claw", 1, true) or string.find(nm, "superhuman", 1, true) or string.find(nm, "godhuman", 1, true) or string.find(nm, "sanguine", 1, true) or string.find(nm, "talon", 1, true)
end
local function isFruitTool(tool)
	if not tool or not tool:IsA("Tool") then return false end
	local tip, nm = tostring(tool.ToolTip or ""), string.lower(tool.Name)
	if tip == "Blox Fruit" or tip == "Fruit" then return true end
	for _, kw in ipairs(FruitKeywords) do if string.find(nm, kw, 1, true) then return true end end
	return false
end
local function findTool(wantStyle)
	local char = LP and LP.Character
	local bp = LP and LP:FindFirstChildOfClass("Backpack")
	local pred = wantStyle and isStyleTool or isFruitTool
	if char then for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") and pred(t) then return t end end end
	if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") and pred(t) then return t end end end
	return nil
end
local function equipTool(tool)
	local char, hum = LP and LP.Character, getHum(LP and LP.Character)
	if not tool or not char or not hum or hum.Health <= 0 then return false end
	if tool.Parent == char then return true end
	pcall(function() hum:EquipTool(tool) end)
	return tool.Parent == char
end

local function isAlly(plr)
	if not plr or plr == LP then return true end
	local now = tick(); local c = State.AllyCache[plr]
	if c and now < c.exp then return c.val end
	local res = false
	if Config.SkipAllies then
		if LP.Team and plr.Team and LP.Team == plr.Team and LP.Team.Name ~= "Pirates" then res = true end
		local mc = LP:GetAttribute("Crew"); local hc = plr:GetAttribute("Crew")
		if mc and mc ~= "" and mc == hc then res = true end
	end
	if not res and Config.SkipFriends then
		if State.FriendCache[plr.UserId] == nil then
			local ok, f = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
			State.FriendCache[plr.UserId] = (ok and f == true)
		end
		res = State.FriendCache[plr.UserId] == true
	end
	State.AllyCache[plr] = { val = res, exp = now + 2.5 }
	return res
end

local function isSafeZoneChar(char)
	if not char then return false end
	if char:FindFirstChildOfClass("ForceField") or char:FindFirstChild("SafeZone") or char:GetAttribute("SafeZone") == true or char:GetAttribute("InSafeZone") == true then return true end
	local plr = Players:GetPlayerFromCharacter(char)
	return plr and (plr:GetAttribute("SafeZone") == true or plr:GetAttribute("InSafeZone") == true) or false
end

local function isPvPTarget(plr, char)
	if not plr or not char or not isAlive(char) or isTradingOrSitting(char) then return false end
	if isAlly(plr) then return false end
	if char:FindFirstChildOfClass("ForceField") then return false end
	if Config.SkipPvPOffTargets then
		if plr:GetAttribute("PvP") == false or char:GetAttribute("PvP") == false then return false end
		if plr:GetAttribute("PvpDisabled") == true or char:GetAttribute("PvpDisabled") == true then return false end
		if char:FindFirstChild("PvpDisabled") or plr:FindFirstChild("PvpDisabled") then return false end
	end
	if Config.SkipSafeZoneTargets and isSafeZoneChar(char) then return false end
	return true
end

local function updateZoneState()
	local now = tick()
	local m = PG and PG:FindFirstChild("Main")
	local szGui = m and m:FindFirstChild("SafeZone", true)
	local pvpDis = m and m:FindFirstChild("PvpDisabled", true)
	local rawSafe = (szGui and szGui:IsA("GuiObject") and szGui.Visible)
		or (LP and (LP:GetAttribute("SafeZone") == true or LP:GetAttribute("InSafeZone") == true or isSafeZoneChar(LP.Character)))
		or false
	if rawSafe then State.SafeZoneUntil = now + 0.6 end
	State.InSafeZone = rawSafe or (now < State.SafeZoneUntil)

	local attrPvP = LP and LP:GetAttribute("PvP")
	if attrPvP == true then
		State.InPvP = true
	elseif pvpDis and pvpDis:IsA("GuiObject") then
		State.InPvP = not pvpDis.Visible
	else
		State.InPvP = (attrPvP ~= false)
	end
end

local function tryEnablePvP()
	local char = LP and LP.Character
	if not char or not isAlive(char) or State.InSafeZone then return false end
	local rem = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = rem and rem:FindFirstChild("CommF_")
	local fired = false

	if commF then
		local ok1 = pcall(function() commF:InvokeServer("EnablePvp") end)
		if ok1 then fired = true end
		pcall(function() commF:FireServer("EnablePvp") end)
	end

	if PG then
		for _, g in ipairs(PG:GetDescendants()) do
			if g:IsA("GuiButton") and g.Visible then
				local n = string.lower(g.Name)
				local t = string.lower(tostring((g:IsA("TextButton") and g.Text) or ""))
				if string.find(n, "pvp", 1, true) or string.find(t, "pvp", 1, true) then
					if fireGuiSignal(g.Activated) or fireGuiSignal(g.MouseButton1Click) then
						fired = true
					end
				end
			end
		end
	end
	return fired
end

local function pickTarget()
	if Config.PauseInSafeZone and State.InSafeZone then return nil, math.huge end
	local lc, lr = LP and LP.Character, getRoot(LP and LP.Character)
	if not lc or not lr or not isAlive(lc) then return nil, math.huge end
	local best, bestD = nil, Config.AttackRange
	for _, plr in ipairs(Players:GetPlayers()) do
		local ch = plr.Character
		if plr ~= LP and ch and isPvPTarget(plr, ch) then
			local r = getRoot(ch)
			if r then
				local d = (r.Position - lr.Position).Magnitude
				if d <= bestD then bestD = d; best = ch end
			end
		end
	end
	return best, bestD
end

local function updateHighlight(tm)
	if not Config.TargetHighlight or not tm or not isAlive(tm) then
		if State.HighlightObj then pcall(function() State.HighlightObj:Destroy() end); State.HighlightObj = nil end
		return
	end
	if not State.HighlightObj or not State.HighlightObj.Parent then
		local hl = Instance.new("Highlight")
		hl.Name = "TFHubTargetHL"
		hl.FillTransparency = 0.72
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = (type(gethui) == "function" and gethui()) or CoreGui
		State.HighlightObj = hl
	end
	State.HighlightObj.Adornee = tm
end

local function doFlashStepBehind(target)
	if not Config.AutoFlashStepBehind or not isAlive(target) then return end
	if Config.PauseInSafeZone and State.InSafeZone then return end
	local now = tick(); if now - State.LastFlash < Config.FlashCooldown then return end
	local lc, lr = LP and LP.Character, getRoot(LP and LP.Character)
	local tr = getRoot(target)
	if not lc or not lr or not tr then return end
	local dist = (tr.Position - lr.Position).Magnitude
	if dist < 4 or dist > 95 then return end

	State.LastFlash = now
	local dir = Vector3.new(tr.Position.X - lr.Position.X, 0, tr.Position.Z - lr.Position.Z)
	if dir.Magnitude > 0.1 then
		lr.CFrame = CFrame.lookAt(lr.Position, lr.Position + dir.Unit)
	end
	tapKey(Enum.KeyCode.R, 0.05)
end

local function doSmartDash(target, dist)
	if not Config.AutoSmartDash or (Config.PauseInSafeZone and State.InSafeZone) then return end
	local now = tick(); if now - State.LastDash < 1.35 then return end
	local lc, lr, hum = LP and LP.Character, getRoot(LP and LP.Character), getHum(LP and LP.Character)
	if not lc or not lr or not hum or hum.Health <= 0 or hum.Sit or lr.Anchored then return end
	State.LastDash = now
	local tr = target and getRoot(target)
	if tr then
		local dir = (dist and dist > 22)
			and Vector3.new(tr.Position.X - lr.Position.X, 0, tr.Position.Z - lr.Position.Z)
			or Vector3.new(lr.Position.X - tr.Position.X, 0, lr.Position.Z - tr.Position.Z)
		if dir.Magnitude > 0.1 then
			local side = Vector3.new(-dir.Unit.Z, 0, dir.Unit.X) * ((math.random(0, 1) == 0) and 1 or -1)
			local aimDir = (dist and dist > 22) and dir.Unit or (dir.Unit * 0.4 + side * 0.85).Unit
			lr.CFrame = CFrame.lookAt(lr.Position, lr.Position + aimDir)
		end
	end
	tapKey(Enum.KeyCode.Q, 0.05)
end

local function tryTriggerRaceV4()
	if not Config.AutoRaceV4 then return end
	local char = LP and LP.Character; if not char or not isAlive(char) then return end
	if char:GetAttribute("RaceTransformed") == true or char:FindFirstChild("RaceTransformed") then return end
	local now = tick(); if now - State.LastV4 < (Config.V4ForceSpamY and 1.1 or 2.5) then return end
	State.LastV4 = now

	if PG then
		for _, g in ipairs(PG:GetDescendants()) do
			if g:IsA("GuiButton") and g.Visible then
				local n = string.lower(g.Name)
				if string.find(n, "awaken", 1, true) or string.find(n, "race", 1, true) or string.find(n, "v4", 1, true) then
					fireGuiSignal(g.Activated); fireGuiSignal(g.MouseButton1Click)
				end
			end
		end
	end
	tapKey(Enum.KeyCode.Y, 0.12)
	local rem = ReplicatedStorage:FindFirstChild("Remotes")
	local commE = rem and rem:FindFirstChild("CommE")
	if commE then pcall(function() commE:FireServer("RaceV4") end) end
end

local function stepDefenseAndHaki()
	local now = tick()
	local char, hum = LP and LP.Character, getHum(LP and LP.Character)
	if not char or not hum or hum.Health <= 0 then return end

	if Config.AutoEnablePvP and not State.InSafeZone and (now - State.LastPvP >= Config.PvPCheckInterval) then
		State.LastPvP = now
		if not State.InPvP then
			tryEnablePvP()
		end
	end

	if now - State.LastHaki < 0.9 then return end; State.LastHaki = now
	local rem = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = rem and rem:FindFirstChild("CommF_")
	local commE = rem and rem:FindFirstChild("CommE")

	if Config.AutoBusoHaki and not char:FindFirstChild("HasBuso") and (now - State.LastBuso > 3.0) then
		State.LastBuso = now; if commF then pcall(function() commF:InvokeServer("Buso") end) end
	end
	if Config.AutoInstinct and (now - State.LastKen > 2.6) then
		State.LastKen = now; if commE then pcall(function() commE:FireServer("Ken", true) end) end
	end
	if Config.AutoRaceV3 and (now - State.LastV3 > 3.5) then
		State.LastV3 = now
		if commE then pcall(function() commE:FireServer("ActivateAbility") end) end
		tapKey(Enum.KeyCode.T, 0.06)
	end
	tryTriggerRaceV4()
end

local function stepStyleFruitSwap(target, dist)
	if not Config.AutoSwapStyleFruit then return end
	local now = tick(); if now - State.LastSwap < Config.SwapInterval then return end
	State.LastSwap = now

	local mode = Config.SwapMode
	local wantStyle = true
	if mode == "Style Only" then
		wantStyle = true
	elseif mode == "Fruit Only" then
		wantStyle = false
	elseif mode == "Alternate" then
		State.SwapToggle = not State.SwapToggle
		wantStyle = State.SwapToggle
	else
		wantStyle = (target ~= nil and dist <= Config.StyleCloseRange)
	end

	local tool = findTool(wantStyle) or findTool(not wantStyle)
	if tool then equipTool(tool) end
end

local function unloadHub()
	State.Running = false
	pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end)
	updateHighlight(nil)
	for _, c in ipairs(State.Conns) do pcall(function() c:Disconnect() end) end; State.Conns = {}
	for _, c in ipairs(State.CharConns) do pcall(function() c:Disconnect() end) end; State.CharConns = {}
	for _, th in ipairs(State.Threads) do if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end end; State.Threads = {}
	if Window and type(Window.Destroy) == "function" then pcall(function() Window:Destroy() end) end
	if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub

Window = WindUI:CreateWindow({
	Title = "TEFECİ HUB",
	Icon = "shield",
	Author = "BF V2.9 • Auto PvP + Manual Skills",
	Folder = "TFHub_BF_V29",
	Size = UDim2.fromOffset(560, 410),
	Transparent = true,
	Theme = "Dark",
	SideBarWidth = 160,
})

local TabMain = Window:Tab({ Title = "DEF & SWAP", Icon = "shield" })
local TabMove = Window:Tab({ Title = "MOVE / FLASH", Icon = "wind" })
local TabMisc = Window:Tab({ Title = "MISC", Icon = "settings" })

StatusPara = TabMain:Paragraph({ Title = "Durum", Desc = "Hazır • Oto PvP aktif • CFrame TP yok • Z/X/C/V/B basımı yok." })

TabMain:Toggle({ Title = "Auto Enable PvP (Oto PvP Aç)", Value = Config.AutoEnablePvP, Callback = function(v) Config.AutoEnablePvP = v end })
TabMain:Slider({ Title = "PvP Açma Tekrarı (s)", Step = 0.5, Value = { Min = 1.0, Max = 8.0, Default = Config.PvPCheckInterval }, Callback = function(v) Config.PvPCheckInterval = v end })
TabMain:Button({ Title = "Şimdi PvP Aç", Icon = "swords", Callback = function()
	local ok = tryEnablePvP()
	WindUI:Notify({ Title = "PvP", Content = ok and "PvP açma isteği gönderildi." or "SafeZone veya remote engeli var.", Duration = 2, Icon = "swords" })
end })
TabMain:Toggle({ Title = "Auto Style <-> Fruit Swap", Value = Config.AutoSwapStyleFruit, Callback = function(v) Config.AutoSwapStyleFruit = v end })
TabMain:Dropdown({
	Title = "Swap Modu",
	Values = { "Smart (Near Style / Far Fruit)", "Alternate", "Style Only", "Fruit Only" },
	Value = Config.SwapMode,
	Callback = function(v) Config.SwapMode = v end,
})
TabMain:Slider({ Title = "Geçiş Aralığı (s)", Step = 0.1, Value = { Min = 0.4, Max = 3.0, Default = Config.SwapInterval }, Callback = function(v) Config.SwapInterval = v end })
TabMain:Toggle({ Title = "Auto Buso Haki", Value = Config.AutoBusoHaki, Callback = function(v) Config.AutoBusoHaki = v end })
TabMain:Toggle({ Title = "Auto Ken Haki", Value = Config.AutoInstinct, Callback = function(v) Config.AutoInstinct = v end })
TabMain:Toggle({ Title = "Auto Race V3", Value = Config.AutoRaceV3, Callback = function(v) Config.AutoRaceV3 = v end })
TabMain:Toggle({ Title = "Auto Race V4 (Y + GUI)", Value = Config.AutoRaceV4, Callback = function(v) Config.AutoRaceV4 = v end })
TabMain:Toggle({ Title = "V4 Hızlı Y Tetikle", Value = Config.V4ForceSpamY, Callback = function(v) Config.V4ForceSpamY = v end })

TabMove:Toggle({ Title = "Flash Step Yönlendir (R)", Value = Config.AutoFlashStepBehind, Callback = function(v) Config.AutoFlashStepBehind = v end })
TabMove:Slider({ Title = "Flash Step Bekleme (s)", Step = 0.1, Value = { Min = 0.6, Max = 4.0, Default = Config.FlashCooldown }, Callback = function(v) Config.FlashCooldown = v end })
TabMove:Toggle({ Title = "Akıllı Dash (Q)", Value = Config.AutoSmartDash, Callback = function(v) Config.AutoSmartDash = v end })
TabMove:Toggle({ Title = "Hasarda Akıllı Jump + Evade", Value = Config.AutoSkillEvade, Callback = function(v) Config.AutoSkillEvade = v end })
TabMove:Toggle({ Title = "Air PvP Jump", Value = Config.AutoAirPvP, Callback = function(v) Config.AutoAirPvP = v end })

TabMisc:Toggle({ Title = "Anti-Stun", Value = Config.AntiStun, Callback = function(v) Config.AntiStun = v end })
TabMisc:Toggle({ Title = "SafeZone'da Duraklat", Value = Config.PauseInSafeZone, Callback = function(v) Config.PauseInSafeZone = v end })
TabMisc:Toggle({ Title = "Hedef Highlight", Value = Config.TargetHighlight, Callback = function(v) Config.TargetHighlight = v; if not v then updateHighlight(nil) end end })
TabMisc:Toggle({ Title = "Dynamic Cam Lock", Value = Config.DynamicCamLock, Callback = function(v) Config.DynamicCamLock = v end })
TabMisc:Toggle({ Title = "Anti-AFK", Value = Config.AntiAFK, Callback = function(v) Config.AntiAFK = v end })
TabMisc:Button({ Title = "Unload Hub", Icon = "power", Callback = unloadHub })

pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end)
RunService:BindToRenderStep(CAM_BIND, Enum.RenderPriority.Camera.Value + 4, function()
	if not State.Running or not Config.DynamicCamLock or (Config.PauseInSafeZone and State.InSafeZone) then return end
	local t = State.CurrentTarget; if not t or not isAlive(t) then return end
	local cam, tr = Workspace.CurrentCamera, getRoot(t)
	if cam and tr then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, tr.Position) end
end)

local function hookChar(char)
	for _, c in ipairs(State.CharConns) do pcall(function() c:Disconnect() end) end
	State.CharConns = {}
	local hum = getHum(char) or char:WaitForChild("Humanoid", 5)
	if not hum or not State.Running then return end
	State.LastHealth = hum.Health
	table.insert(State.CharConns, hum.HealthChanged:Connect(function(hp)
		if not State.Running or hp <= 0 then return end
		if State.LastHealth and hp < State.LastHealth and not (Config.PauseInSafeZone and State.InSafeZone) then
			local dmg = State.LastHealth - hp
			if Config.AutoSkillEvade and (dmg / math.max(hum.MaxHealth, 1)) >= 0.08 then
				if tick() - State.LastJump > 0.7 then State.LastJump = tick(); hum.Jump = true end
				doSmartDash(State.CurrentTarget, 12)
			end
		end
		State.LastHealth = hp
	end))
end
if LP and LP.Character then hookChar(LP.Character) end
if LP then
	addConn(LP.CharacterAdded:Connect(function(c) if State.Running then hookChar(c) end end))
	addConn(LP.Idled:Connect(function()
		if State.Running and Config.AntiAFK then
			local hum = getHum(LP.Character)
			if hum and hum.Health > 0 and not hum.Sit then hum.Jump = true end
		end
	end))
end

addConn(RunService.Heartbeat:Connect(function()
	if not State.Running or not Config.AntiStun then return end
	local char, hum = LP and LP.Character, getHum(LP and LP.Character)
	if not char or not hum or hum.Health <= 0 then return end
	if hum.PlatformStand and (char:GetAttribute("Stun") == true or char:GetAttribute("Frozen") == true) then hum.PlatformStand = false end
	if hum.WalkSpeed < 12 and (char:GetAttribute("Stun") == true or char:GetAttribute("Frozen") == true) then hum.WalkSpeed = 16 end
end))

spawnLoop(function()
	while State.Running do
		updateZoneState()
		stepDefenseAndHaki()

		local lc, lr, hum = LP and LP.Character, getRoot(LP and LP.Character), getHum(LP and LP.Character)
		if lc and lr and hum and hum.Health > 0 and not hum.Sit then
			if Config.PauseInSafeZone and State.InSafeZone then
				State.CurrentTarget = nil; updateHighlight(nil)
				setPara(StatusPara, "Durum", "SAFE ZONE • Duraklatıldı")
			else
				local target, dist = pickTarget()
				State.CurrentTarget = target
				updateHighlight(target)

				if target then
					stepStyleFruitSwap(target, dist)
					doFlashStepBehind(target)
					doSmartDash(target, dist)
					local th = getHum(target)
					if Config.AutoAirPvP and th and th.FloorMaterial == Enum.Material.Air and (tick() - State.LastJump > 0.75) then
						State.LastJump = tick(); hum.Jump = true
					end
					setPara(StatusPara, "Durum", string.format("Hedef: %s (%.1fm) • PvP: %s", target.Name, dist, State.InPvP and "ON" or "OFF"))
				else
					stepStyleFruitSwap(nil, math.huge)
					setPara(StatusPara, "Durum", string.format("Hedef aranıyor • PvP: %s", State.InPvP and "ON" or "OFF"))
				end
			end
		end
		task.wait(0.10)
	end
end)
