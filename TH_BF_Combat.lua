-- TEFECİ HUB • BLOX FRUITS (V4 INSTANT LOCK • GUARANTEED BACK FLASH STEP • ZERO-LAG)
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer or (Players:GetPropertyChangedSignal("LocalPlayer"):Wait() and Players.LocalPlayer)
local PG = LP and (LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10))
local HUB_TAG, CAM_BIND = "_TefeciHub_BF_PvP_Cleanup", "TefeciDynamicCamLock"

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env[HUB_TAG]) == "function" then pcall(env[HUB_TAG]) end
local function ensureFn(n, fb) if type(env[n]) ~= "function" then env[n] = fb end end
ensureFn("hookmetamethod", function(_, _, fn) return fn end)
ensureFn("newcclosure", function(fn) return fn end)
ensureFn("checkcaller", function() return true end)
ensureFn("getnamecallmethod", function() return "" end)

local function httpGetSafe(url)
	local ok, res = pcall(function() return game:HttpGet(url) end)
	if ok and type(res) == "string" and #res > 100 then return res end
	local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (syn and syn.request)
	if req then
		local okR, r = pcall(req, { Url = url, Method = "GET" })
		if okR and r and type(r.Body) == "string" and #r.Body > 100 then return r.Body end
	end
	return nil
end

local WindUI = nil
for _, url in ipairs({
	"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
	"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
}) do
	local src = httpGetSafe(url)
	if src then
		local fn = loadstring(src)
		if fn then
			local okU, lib = pcall(fn)
			if okU and type(lib) == "table" then WindUI = lib; break end
		end
	end
end
if not WindUI then warn("[TefeciHub] WindUI failed to load!"); return end

local Languages = {
	{ Code = "en", Flag = "🇺🇸", Name = "English" }, { Code = "tr", Flag = "🇹🇷", Name = "Türkçe" },
	{ Code = "es", Flag = "🇪🇸", Name = "Español" }, { Code = "pt", Flag = "🇧🇷", Name = "Português" },
	{ Code = "fr", Flag = "🇫🇷", Name = "Français" }, { Code = "de", Flag = "🇩🇪", Name = "Deutsch" },
	{ Code = "ru", Flag = "🇷🇺", Name = "Русский" }, { Code = "ar", Flag = "🇸🇦", Name = "العربية" },
	{ Code = "id", Flag = "🇮🇩", Name = "Bahasa Indonesia" }, { Code = "vi", Flag = "🇻🇳", Name = "Tiếng Việt" },
	{ Code = "th", Flag = "🇹🇭", Name = "ไทย" }, { Code = "ja", Flag = "🇯🇵", Name = "日本語" },
	{ Code = "ko", Flag = "🇰🇷", Name = "한국어" }, { Code = "zh", Flag = "🇨🇳", Name = "中文" },
}
local SafeZoneKeywords = {
	"safe zone", "safezone", "güvenli", "guvenli", "saldırılamaz", "saldirilamaz", "zona segura", "no puedes atacar",
	"zone sûre", "zone sure", "sichere zone", "безопасная зона", "منطقة آمنة", "zona aman", "vùng an toàn", "เขตปลอดภัย", "セーフゾーン", "안전 지대", "安全区", "安全區",
}
local AwakeningKeywords = {
	"awakening", "awaken", "uyanış", "uyanis", "uyan", "despertar", "éveil", "eveil", "erwachen",
	"пробуждение", "إيقاظ", "kebangkitan", "thức tỉnh", "ปลุกพลัง", "覚醒", "각성", "觉醒", "覺醒",
}

local function detectSystemLocale()
	local loc = "en-us"
	pcall(function() loc = string.lower(LocalizationService.RobloxLocaleId or "en-us") end)
	local short = string.match(loc, "^(%a+)") or "en"
	for _, l in ipairs(Languages) do
		if l.Code == short then return l.Flag .. " " .. l.Name .. " (" .. l.Code .. ")" end
	end
	return "🇺🇸 English (en)"
end
local LangOptions = { "Auto (" .. detectSystemLocale() .. ")" }
for _, l in ipairs(Languages) do table.insert(LangOptions, string.format("%s %s (%s)", l.Flag, l.Name, l.Code)) end

local FruitOpeners = {
	ice = { { "V", 0.45 }, { "C", 0.36 }, { "Z", 0.30 } },
	dough = { { "V", 0.42 }, { "X", 0.38 }, { "C", 0.34 } },
	kitsune = { { "C", 0.34 }, { "X", 0.34 }, { "Z", 0.30 } },
	portal = { { "Z", 0.36 }, { "X", 0.32 } },
	rumble = { { "X", 0.38 }, { "V", 0.42 }, { "C", 0.34 }, { "Z", 0.30 } },
	leopard = { { "Z", 0.32 }, { "X", 0.32 }, { "C", 0.32 } },
	["t-rex"] = { { "Z", 0.34 }, { "C", 0.36 }, { "X", 0.32 } },
	light = { { "V", 0.40 }, { "X", 0.34 }, { "C", 0.32 }, { "Z", 0.30 } },
	magma = { { "V", 0.40 }, { "Z", 0.34 }, { "C", 0.34 } },
	venom = { { "C", 0.36 }, { "X", 0.34 }, { "Z", 0.30 } },
	spirit = { { "V", 0.40 }, { "C", 0.36 }, { "X", 0.32 } },
	control = { { "Z", 0.32 }, { "C", 0.36 }, { "X", 0.34 } },
	buddha = { { "Z", 0.36 } },
}
local SwordBridges = {
	["cursed dual katana"] = { { "Z", 0.32 }, { "X", 0.36 } },
	cdk = { { "Z", 0.32 }, { "X", 0.36 } },
	["shark anchor"] = { { "X", 0.34 }, { "Z", 0.32 } },
	["gravity cane"] = { { "Z", 0.34 }, { "X", 0.32 } },
	["spikey trident"] = { { "X", 0.34 }, { "Z", 0.30 } },
	["dragon trident"] = { { "X", 0.34 }, { "Z", 0.30 } },
	["dark blade"] = { { "X", 0.34 }, { "Z", 0.30 } },
	["true triple katana"] = { { "X", 0.34 }, { "Z", 0.30 } },
	ttk = { { "X", 0.34 }, { "Z", 0.30 } },
}
local StyleFinishers = {
	godhuman = { { "Z", 0.32 }, { "C", 0.36 }, { "X", 0.32 }, { "M1", 0.20 } },
	sanguine = { { "Z", 0.34 }, { "C", 0.34 }, { "X", 0.32 }, { "M1", 0.20 } },
	["dragon talon"] = { { "X", 0.34 }, { "Z", 0.34 }, { "C", 0.38 }, { "M1", 0.20 } },
	["electric claw"] = { { "C", 0.34 }, { "Z", 0.32 }, { "X", 0.34 }, { "M1", 0.20 } },
	["sharkman karate"] = { { "Z", 0.32 }, { "X", 0.34 }, { "C", 0.36 }, { "M1", 0.20 } },
	["death step"] = { { "C", 0.34 }, { "Z", 0.32 }, { "X", 0.34 }, { "M1", 0.20 } },
	superhuman = { { "Z", 0.32 }, { "C", 0.34 }, { "X", 0.32 }, { "M1", 0.20 } },
}

local Config = {
	Language = LangOptions[1], AutoEnablePvP = false, AutoAttack = false, KillAura = false, SmartRivalLock = true,
	WeaponType = "Melee", TargetType = "Players", PrioritizePlayers = true, TargetPriority = "Closest", AttackRange = 120,
	AutoPunishFrozen = true, AutoCombo = false, ComboOnlyFrozen = false, AutoGenComboOnLoad = true, ComboData = "[]",
	AutoFlashStepBehind = true, FlashStepDist = 5.0, FlashStepCooldown = 0.85, FlashStepHardTP = true,
	AutoSmartDash = true, DashCooldown = 0.42, DashImpulse = 26, DashStrafeFlip = true,
	AutoMultiJump = true, JumpCooldown = 0.34, AirFloatAssist = true, DashHealthThreshold = 50,
	HitboxExpander = false, HitboxSize = 12, SilentAim = true, SilentAimPrediction = 0.14, AutoPingPrediction = true,
	SilentCamTurn = true, CamTurnDeadzone = 0.995, FaceTargetOnSkill = true, InstantCamSnap = true,
	DynamicCamLock = true, CamSmoothness = 0.85, CamLockOnlyInCombat = false,
	AutoSkill = false, SkillMode = "Smart Priority", SelectedSkillKey = "Z", SkillInterval = 0.28, SkillSmartAim = false, SkillHoldCharged = true,
	AutoBusoHaki = false, AutoInstinct = false, SmartKenTrick = false, HideInstinctUI = false, AutoRaceV3 = false, AutoRaceV4 = true, HakiCheckInterval = 0.65,
	SkipAllies = true, SkipFriends = false, SkipSafeZoneTargets = true, SkipPvPOffTargets = true, PauseInSafeZone = true, AntiStun = false, AntiAFK = true,
	TargetHighlight = true, PlayerESP = false, ESPShowAllies = true, EnemyESP = false, NpcESP = false,
	AutoLagOptimizer = true, LagOptimization = true, AutoSaveConfig = true, AutoLoadConfig = true,
}

local SkillKeys = { "Z", "X", "C", "V", "F" }
local SkillPriorityOrder = { "Z", "X", "C", "V", "F" }
local ChargedSkills = { X = true, C = true, V = true }
local SkillKeyCodes = {
	Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C, V = Enum.KeyCode.V, F = Enum.KeyCode.F,
	Q = Enum.KeyCode.Q, R = Enum.KeyCode.R, T = Enum.KeyCode.T, Y = Enum.KeyCode.Y, E = Enum.KeyCode.E, Space = Enum.KeyCode.Space
}

local State = {
	Running = true, IsLoading = false, Status = "STANDBY", TargetName = "None", TargetDist = 0, TargetHP = 0, TargetFrozen = false,
	InPvP = false, InSafeZone = false, SafeZoneUntil = 0, DeadLockUntil = 0, InCombat = false, Kills = 0,
	ActiveRival = nil, RivalUntil = 0, ThreatMap = setmetatable({}, { __mode = "k" }),
	LastDamageTime = 0, KenUntil = 0, CurrentTarget = nil, LockedCamTarget = nil, CamTargetLockUntil = 0, NearbyEnemyCount = 0,
	CachedTargets = {}, LastTargetCache = 0,
	Fps = 60, PingMs = 0, LowFpsStreak = 0, LastAttack = 0, LastDash = 0, DashDirSign = 1, LastJump = 0, AirJumpCount = 0,
	LastFlashStep = 0, FlashOverrideUntil = 0, FlashOverrideCF = nil,
	LastSkill = 0, SkillIdx = 1, SkillCooldownUntil = {}, ComboStepIdx = 1, NextComboAt = 0, ComboStallCount = 0, DetectedLoadout = "Auto",
	BuildTool = "Blox Fruit", BuildKey = "V", BuildDelay = 0.34, ComboSteps = {},
	LastHakiCheck = 0, LastBusoTry = 0, LastKenTry = 0, LastPvPTry = 0, LastV3 = 0, LastV4 = 0, LastHealth = nil,
	LastHeartbeatScan = 0, MouseHooked = false, HighlightObj = nil, FriendCache = {}, AllyCache = {},
	SafeZoneParts = {}, SafeZoneHooked = false, SafeZoneGui = nil, PvpDisabledGui = nil, LastSafeGuiScan = 0,
	SkillCache = {}, LastSkillScan = 0, SkillBtnCache = {}, LastSkillBtnScan = 0,
	ESPObjects = setmetatable({}, { __mode = "k" }), OrigHitboxes = setmetatable({}, { __mode = "k" }),
	Conns = {}, CharConns = {}, Threads = {}, LagDescConn = nil, OriginalLighting = nil, AutoSaveToken = 0,
	CfgFolder = "TefeciHub_BF_Configs", CfgLastFile = "TefeciHub_BF_Last.txt", SelectedCfg = "", InputCfgName = "", CfgList = {}, CfgMemory = {},
}
local Controls = {}

local function addConn(c)
	if c and State.Running then table.insert(State.Conns, c) elseif c then pcall(function() c:Disconnect() end) end
	return c
end
local function spawnLoop(fn)
	if not State.Running then return end
	local th = task.spawn(function() pcall(fn) end)
	table.insert(State.Threads, th)
	return th
end
local function getRoot(c) return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart) or nil end
local function getHum(c) return c and c:FindFirstChildOfClass("Humanoid") or nil end
local function isAlive(c)
	if not c or not c.Parent then return false end
	local h = getHum(c)
	if not h or h.Health <= 0 or h:GetState() == Enum.HumanoidStateType.Dead then return false end
	if not getRoot(c) then return false end
	local plr = Players:GetPlayerFromCharacter(c)
	if plr and plr.Character ~= c then return false end
	return true
end
local function isTradingOrSitting(c) local h = getHum(c); return h ~= nil and (h.Sit == true or h.SeatPart ~= nil) end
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
			return #cs > 0
		end
	end
	return false
end
local function pressKey(kc, hold)
	if not kc or not State.Running then return false end
	pcall(function() VIM:SendKeyEvent(true, kc, false, game) end)
	task.delay(hold or 0.07, function()
		if State.Running then pcall(function() VIM:SendKeyEvent(false, kc, false, game) end) end
	end)
	return true
end

-- ALLY / SAFE ZONE / PVP CHECK
local function isAllyOrTeammate(plr)
	if not plr or plr == LP then return true end
	local now = tick()
	local cached = State.AllyCache[plr]
	if cached and now < cached.exp then return cached.val end
	local res = false
	if Config.SkipAllies then
		if LP.Team and plr.Team and LP.Team == plr.Team and LP.Team.Name ~= "Pirates" then
			res = true
		else
			local mc = LP:GetAttribute("Crew") or (LP:FindFirstChild("Data") and LP.Data:GetAttribute("Crew"))
			local hc = plr:GetAttribute("Crew") or (plr:FindFirstChild("Data") and plr.Data:GetAttribute("Crew"))
			if mc and mc ~= "" and mc == hc then
				res = true
			else
				local m = PG and PG:FindFirstChild("Main")
				local a = m and m:FindFirstChild("Allies")
				if a and (a:FindFirstChild(plr.Name) or a:FindFirstChild(plr.DisplayName)) then res = true end
			end
		end
	end
	if not res and Config.SkipFriends then
		if State.FriendCache[plr.UserId] == nil then
			local ok, f = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
			State.FriendCache[plr.UserId] = (ok and f == true)
		end
		if State.FriendCache[plr.UserId] then res = true end
	end
	State.AllyCache[plr] = { val = res, exp = now + 3.0 }
	return res
end

local function isSafeZoneText(txt)
	if type(txt) ~= "string" or txt == "" then return false end
	local low = string.lower(txt)
	for _, kw in ipairs(SafeZoneKeywords) do if string.find(low, kw, 1, true) then return true end end
	return false
end

local function hookSafeZoneNotifications()
	if not PG then return end
	local function chk(obj)
		if obj:IsA("TextLabel") then
			if isSafeZoneText(obj.Text) then State.SafeZoneUntil = tick() + 2.5; State.InSafeZone = true end
			addConn(obj:GetPropertyChangedSignal("Text"):Connect(function()
				if State.Running and isSafeZoneText(obj.Text) then State.SafeZoneUntil = tick() + 2.5; State.InSafeZone = true end
			end))
		end
	end
	local notif = PG:FindFirstChild("Notifications", true)
	if notif then
		for _, ch in ipairs(notif:GetDescendants()) do chk(ch) end
		addConn(notif.DescendantAdded:Connect(chk))
	end
end

local function hookSafeZoneFolder()
	if State.SafeZoneHooked then return end
	local wo = Workspace:FindFirstChild("_WorldOrigin")
	local sz = (wo and wo:FindFirstChild("SafeZones")) or Workspace:FindFirstChild("SafeZones")
	if not sz then return end
	State.SafeZoneHooked = true
	table.clear(State.SafeZoneParts)
	for _, item in ipairs(sz:GetDescendants()) do if item:IsA("BasePart") then State.SafeZoneParts[item] = true end end
	addConn(sz.DescendantAdded:Connect(function(i) if i:IsA("BasePart") then State.SafeZoneParts[i] = true end end))
	addConn(sz.DescendantRemoving:Connect(function(i) State.SafeZoneParts[i] = nil end))
end

local function isPositionInSafeZone(pos)
	if not pos then return false end
	if not State.SafeZoneHooked then hookSafeZoneFolder() end
	for part in pairs(State.SafeZoneParts) do
		if part and part.Parent then
			if part:IsA("Part") and part.Shape == Enum.PartType.Ball then
				if (pos - part.Position).Magnitude <= (math.max(part.Size.X, part.Size.Y, part.Size.Z) * 0.5 + 14) then return true end
			else
				local rel = part.CFrame:PointToObjectSpace(pos)
				local half = part.Size * 0.5
				if math.abs(rel.X) <= half.X + 14 and math.abs(rel.Z) <= half.Z + 14 and math.abs(pos.Y - part.Position.Y) <= 100 then return true end
			end
		else
			State.SafeZoneParts[part] = nil
		end
	end
	return false
end

local function isGuiActuallyVisible(obj)
	local cur = obj
	while cur do
		if cur:IsA("GuiObject") then if not cur.Visible then return false end
		elseif cur:IsA("ScreenGui") then return cur.Enabled end
		cur = cur.Parent
	end
	return false
end

local function refreshSafeZoneRefs()
	local now = tick()
	if now - State.LastSafeGuiScan < 4 then return end
	State.LastSafeGuiScan = now
	local m = PG and PG:FindFirstChild("Main")
	if not m then return end
	if not State.SafeZoneGui or not State.SafeZoneGui.Parent then State.SafeZoneGui = m:FindFirstChild("SafeZone", true) end
	if not State.PvpDisabledGui or not State.PvpDisabledGui.Parent then State.PvpDisabledGui = m:FindFirstChild("PvpDisabled", true) end
end

local function isCharInSafeZone(char)
	if not char then return false end
	if char:FindFirstChildOfClass("ForceField") or char:FindFirstChild("SafeZone") then return true end
	if char:GetAttribute("SafeZone") == true or char:GetAttribute("InSafeZone") == true then return true end
	local plr = Players:GetPlayerFromCharacter(char)
	if plr and (plr:GetAttribute("SafeZone") == true or plr:GetAttribute("InSafeZone") == true) then return true end
	local r = getRoot(char)
	if r and isPositionInSafeZone(r.Position) then return true end
	return false
end

local function isPlayerPvPEnabled(plr, char)
	if not plr or not char then return false end
	if char:FindFirstChildOfClass("ForceField") then return false end
	if plr:GetAttribute("PvP") == false or char:GetAttribute("PvP") == false then return false end
	if plr:GetAttribute("PvpDisabled") == true or char:GetAttribute("PvpDisabled") == true then return false end
	if char:FindFirstChild("PvpDisabled") or plr:FindFirstChild("PvpDisabled") then return false end
	local data = plr:FindFirstChild("Data")
	local lvl = data and data:FindFirstChild("Level")
	if lvl and (lvl:IsA("IntValue") or lvl:IsA("NumberValue")) and lvl.Value < 20 then return false end
	if Config.SkipSafeZoneTargets and isCharInSafeZone(char) then return false end
	return true
end

local function checkRawSafeZone()
	refreshSafeZoneRefs()
	if State.SafeZoneGui and State.SafeZoneGui.Parent and isGuiActuallyVisible(State.SafeZoneGui) then
		if State.SafeZoneGui:IsA("TextLabel") then
			if State.SafeZoneGui.TextTransparency < 0.9 and isSafeZoneText(State.SafeZoneGui.Text) then return true end
		else
			return true
		end
	end
	if LP and (LP:GetAttribute("SafeZone") == true or LP:GetAttribute("InSafeZone") == true) then return true end
	if isCharInSafeZone(LP and LP.Character) then return true end
	return false
end

local function isLocalPlayerInSafeZone()
	local now = tick()
	if checkRawSafeZone() then State.SafeZoneUntil = math.max(State.SafeZoneUntil, now + 0.8); return true end
	return now < State.SafeZoneUntil
end

local function updatePlayerZoneAndPvPState()
	State.InSafeZone = isLocalPlayerInSafeZone()
	local m = PG and PG:FindFirstChild("Main")
	State.InCombat = ((m and m:FindFirstChild("InCombat") and m.InCombat:IsA("GuiObject") and m.InCombat.Visible)
		or (LP and LP:GetAttribute("InCombat") == true) or (LP and LP.Character and LP.Character:GetAttribute("InCombat") == true) or (tick() - State.LastDamageTime < 15)) == true
	local pvpDis = State.PvpDisabledGui or (m and m:FindFirstChild("PvpDisabled", true))
	if pvpDis and pvpDis:IsA("GuiObject") then
		State.InPvP = not isGuiActuallyVisible(pvpDis)
	else
		State.InPvP = (LP and LP:GetAttribute("PvP") == true) or State.InCombat
	end
end

-- RIVAL & THREAT
local function markCombatThreat(model, duration, isMainRival)
	if not isAlive(model) then return end
	local plr = Players:GetPlayerFromCharacter(model)
	if plr and (isAllyOrTeammate(plr) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model))) then return end
	local untilT = tick() + (duration or 14)
	State.ThreatMap[model] = math.max(State.ThreatMap[model] or 0, untilT)
	if isMainRival then State.ActiveRival = model; State.RivalUntil = untilT end
end

local function detectAttackerOnDamage()
	local lc, lr = LP and LP.Character, getRoot(LP and LP.Character)
	if not lr then return nil end
	local bestM, bestScore = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and plr.Character then
			local model = plr.Character
			if isAlive(model) and not isAllyOrTeammate(plr) and not isTradingOrSitting(model) and not (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model)) then
				local r = getRoot(model)
				if r then
					local d = (r.Position - lr.Position).Magnitude
					if d <= 75 then
						local score = d - 35
						if score < bestScore then bestScore = score; bestM = model end
					end
				end
			end
		end
	end
	if bestM then markCombatThreat(bestM, 16, true) end
	return bestM
end

-- REMOTES & LAG OPTIMIZER
local function getCommF() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommF_") or nil end
local function getCommE() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommE") or nil end
local function getNetRemote(n) local m = ReplicatedStorage:FindFirstChild("Modules"); local net = m and m:FindFirstChild("Net"); return net and net:FindFirstChild(n) or nil end

local function optimizeEffect(inst)
	if not inst or not inst.Parent then return end
	if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") or inst:IsA("Explosion") or inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
		inst.Enabled = false
	end
end

local function applyAdvancedLagOptimizer(enabled)
	if State.LagDescConn then pcall(function() State.LagDescConn:Disconnect() end); State.LagDescConn = nil end
	if not enabled then
		if State.OriginalLighting then
			pcall(function()
				Lighting.GlobalShadows = State.OriginalLighting.GlobalShadows
				Lighting.FogEnd = State.OriginalLighting.FogEnd
			end)
		end
		return
	end
	if not State.OriginalLighting then
		pcall(function() State.OriginalLighting = { GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd } end)
	end
	pcall(function()
		Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9
		for _, eff in ipairs(Lighting:GetChildren()) do
			if eff:IsA("PostEffect") or eff:IsA("Atmosphere") or eff:IsA("Clouds") then eff.Enabled = false end
		end
		local terr = Workspace:FindFirstChildOfClass("Terrain")
		if terr then terr.WaterWaveSize = 0; terr.WaterWaveSpeed = 0; terr.WaterReflectance = 0; terr.WaterTransparency = 0 end
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	State.LagDescConn = addConn(Workspace.DescendantAdded:Connect(function(d)
		if State.Running and Config.LagOptimization then optimizeEffect(d) end
	end))
end

-- AIM / INSTANT LOCK / PREDICTION
local function isTargetStunnedOrFrozen(model)
	if not model or not model.Parent then return false end
	local r, h = getRoot(model), getHum(model)
	if not r or not h then return false end
	if r.Anchored or h.PlatformStand or h.WalkSpeed <= 3 then return true end
	if model:GetAttribute("Frozen") == true or model:GetAttribute("Stun") == true or model:GetAttribute("Busy") == true then return true end
	if model:FindFirstChild("Ice") or model:FindFirstChild("Frozen") or model:FindFirstChild("Stun") or model:FindFirstChild("IceCube") then return true end
	return false
end

local function getEffectivePrediction()
	local base = tonumber(Config.SilentAimPrediction) or 0.14
	if Config.AutoPingPrediction and State.PingMs > 0 then
		return math.clamp(base + (State.PingMs / 1000) * 0.65, 0.04, 0.42)
	end
	return base
end

local function getPredictedTargetCF(targetChar)
	local tr = getRoot(targetChar)
	if not tr then return nil end
	return CFrame.new(tr.Position + (tr.AssemblyLinearVelocity * getEffectivePrediction()) + Vector3.new(0, 0.5, 0))
end

local function snapCharacterToTarget(targetChar)
	if not Config.FaceTargetOnSkill or not isAlive(targetChar) then return end
	local lr, pred = getRoot(LP and LP.Character), getPredictedTargetCF(targetChar)
	if not lr or not pred then return end
	local lookPos = Vector3.new(pred.Position.X, lr.Position.Y, pred.Position.Z)
	if (lookPos - lr.Position).Magnitude > 0.5 then
		lr.CFrame = CFrame.lookAt(lr.Position, lookPos)
	end
end

-- ANLIK HEDEF SEÇİMİ (0-GECİKME)
local function pickInstantTarget()
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return nil end
	local lc, lr = LP and LP.Character, getRoot(LP and LP.Character)
	if not lc or not lr or not isAlive(lc) then return nil end
	local now = tick()

	if Config.SmartRivalLock and State.ActiveRival and isAlive(State.ActiveRival) and now < State.RivalUntil then
		local rPlr = Players:GetPlayerFromCharacter(State.ActiveRival)
		if not (rPlr and Config.SkipSafeZoneTargets and isCharInSafeZone(State.ActiveRival)) then
			return State.ActiveRival
		end
	end

	local best, bestScore = nil, math.huge
	if Config.TargetType == "Players" or Config.TargetType == "Both" then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and plr.Character and not isAllyOrTeammate(plr) then
				local pc, pr = plr.Character, getRoot(plr.Character)
				if pr and isAlive(pc) and not isTradingOrSitting(pc) then
					if not (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, pc)) then
						local d = (pr.Position - lr.Position).Magnitude
						if d <= Config.AttackRange * 1.25 then
							local score = (Config.TargetPriority == "LowestHP") and ((getHum(pc) and getHum(pc).Health or 9999) + d * 10) or d
							if score < bestScore then bestScore = score; best = pc end
						end
					end
				end
			end
		end
	end
	if not best and (Config.TargetType == "NPCs" or Config.TargetType == "Both") then
		local enemies = Workspace:FindFirstChild("Enemies")
		if enemies then
			for _, npc in ipairs(enemies:GetChildren()) do
				local nr = getRoot(npc)
				if nr and isAlive(npc) then
					local d = (nr.Position - lr.Position).Magnitude
					if d <= Config.AttackRange and d < bestScore then bestScore = d; best = npc end
				end
			end
		end
	end
	return best
end

local function setupSilentMouseHook()
	if State.MouseHooked or not LP then return end
	local ok, mouse = pcall(function() return LP:GetMouse() end)
	if not ok or not mouse or type(env.hookmetamethod) ~= "function" then return end
	local oldIndex
	local hooked = pcall(function()
		oldIndex = env.hookmetamethod(game, "__index", env.newcclosure(function(self, key)
			if self == mouse and State.Running and not env.checkcaller() then
				if tick() < State.FlashOverrideUntil and State.FlashOverrideCF and key == "Hit" then return State.FlashOverrideCF end
				if Config.SilentAim and tick() >= State.DeadLockUntil and not (Config.PauseInSafeZone and State.InSafeZone) then
					local target = State.CurrentTarget or pickInstantTarget()
					if target and isAlive(target) then
						local tr, pred = getRoot(target), getPredictedTargetCF(target)
						if tr and pred then
							if key == "Hit" then return pred
							elseif key == "Target" then return tr
							elseif key == "UnitRay" then
								local cam = Workspace.CurrentCamera
								if cam then return Ray.new(cam.CFrame.Position, (pred.Position - cam.CFrame.Position).Unit) end
							end
						end
					end
				end
			end
			return oldIndex(self, key)
		end))
	end)
	if hooked then State.MouseHooked = true end
end

local function setupDynamicCamLock()
	pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end)
	RunService:BindToRenderStep(CAM_BIND, Enum.RenderPriority.Camera.Value + 5, function()
		if not State.Running or tick() < State.DeadLockUntil then return end
		if Config.PauseInSafeZone and State.InSafeZone then return end
		if not (Config.DynamicCamLock or Config.SilentCamTurn) then return end

		local target = pickInstantTarget()
		if not target or not isAlive(target) then return end
		State.CurrentTarget = target

		local inCombat = (target == State.ActiveRival) or (Config.AutoAttack or Config.AutoCombo or Config.AutoSkill or Config.KillAura)
		if Config.CamLockOnlyInCombat and not inCombat then return end

		local cam, pred = Workspace.CurrentCamera, getPredictedTargetCF(target)
		if not cam or not pred then return end
		local toTarget = pred.Position - cam.CFrame.Position
		if toTarget.Magnitude < 1 then return end

		local goal = CFrame.lookAt(cam.CFrame.Position, pred.Position)
		if Config.InstantCamSnap or Config.CamSmoothness >= 0.92 then
			cam.CFrame = goal
		else
			local dot = cam.CFrame.LookVector:Dot(toTarget.Unit)
			if Config.SilentCamTurn and not Config.DynamicCamLock and dot > (tonumber(Config.CamTurnDeadzone) or 0.995) then return end
			cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(Config.CamSmoothness, 0.15, 0.95))
		end
	end)
end

-- GARANTİ ARKAYA FLASH STEP (SORU)
local function doFlashStepBehind(targetChar)
	if (Config.PauseInSafeZone and State.InSafeZone) or not isAlive(targetChar) or tick() < State.DeadLockUntil then return end
	local now = tick()
	local cd = tonumber(Config.FlashStepCooldown) or 0.85
	if not State.Running or (now - State.LastFlashStep) < cd then return end

	local tr, lr = getRoot(targetChar), getRoot(LP and LP.Character)
	if not tr or not lr then return end
	local dist = (tr.Position - lr.Position).Magnitude
	if dist < 2.5 or dist > 110 then return end

	State.LastFlashStep = now
	local backDir = -tr.CFrame.LookVector
	local flatBack = Vector3.new(backDir.X, 0, backDir.Z)
	if flatBack.Magnitude < 0.1 then flatBack = Vector3.new(0, 0, -1) else flatBack = flatBack.Unit end
	local behindPos = tr.Position + flatBack * (tonumber(Config.FlashStepDist) or 5.0) + Vector3.new(0, 1.2, 0)
	local behindCF = CFrame.lookAt(behindPos, tr.Position + Vector3.new(0, 0.5, 0))

	State.FlashOverrideCF = behindCF
	State.FlashOverrideUntil = now + 0.35
	State.Status = "BACK FLASH STEP!"

	if Config.FlashStepHardTP then
		pcall(function()
			lr.AssemblyLinearVelocity = Vector3.zero
			lr.CFrame = behindCF
		end)
	end

	pressKey(SkillKeyCodes.R, 0.08)
	local tg = PG and PG:FindFirstChild("TouchGui")
	if tg then
		for _, btn in ipairs(tg:GetDescendants()) do
			if btn:IsA("GuiButton") and (string.find(string.lower(btn.Name), "flash") or string.find(string.lower(btn.Name), "soru")) then
				fireGuiSignal(btn.MouseButton1Down); fireGuiSignal(btn.Activated); fireGuiSignal(btn.MouseButton1Click)
			end
		end
	end
end

local function doSmartJump(targetModel)
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick()
	if not State.Running or (now - State.LastJump) < (tonumber(Config.JumpCooldown) or 0.34) then return end
	local lc, hum, lr = LP and LP.Character, getHum(LP and LP.Character), getRoot(LP and LP.Character)
	if not lc or not hum or not lr or hum.Health <= 0 or hum.Sit then return end
	local grounded = hum.FloorMaterial ~= Enum.Material.Air
	if grounded then State.AirJumpCount = 0 end
	if not grounded and State.AirJumpCount >= 4 then return end
	State.LastJump = now
	if not grounded then State.AirJumpCount = State.AirJumpCount + 1 end
	hum.Jump = true
	if Config.AirFloatAssist and not grounded then
		local v = lr.AssemblyLinearVelocity
		local desiredY = math.max(v.Y, 14)
		if targetModel and isAlive(targetModel) then
			local tr = getRoot(targetModel)
			if tr and (tr.Position.Y - lr.Position.Y) > 6 then desiredY = math.max(desiredY, 24) end
		end
		lr.AssemblyLinearVelocity = Vector3.new(v.X, math.clamp(desiredY, -12, 42), v.Z)
	end
end

local function doSmartGameDash(reason, threatModel)
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick()
	if not State.Running or (now - State.LastDash) < (tonumber(Config.DashCooldown) or 0.42) then return end
	local lc, lr, hum = LP and LP.Character, getRoot(LP and LP.Character), getHum(LP and LP.Character)
	if not lr or not hum or hum.Health <= 0 or hum.Sit then return end
	State.LastDash = now
	if Config.DashStrafeFlip then State.DashDirSign = -State.DashDirSign end
	State.Status = "SMART DASH (" .. tostring(reason or "EVADE") .. ")"
	pressKey(SkillKeyCodes.Q, 0.06)

	local imp = tonumber(Config.DashImpulse) or 26
	if imp > 0 and threatModel and isAlive(threatModel) then
		local tr = getRoot(threatModel)
		if tr then
			local flatToTarget = Vector3.new(tr.Position.X - lr.Position.X, 0, tr.Position.Z - lr.Position.Z)
			if flatToTarget.Magnitude > 0.5 then
				local fwd = flatToTarget.Unit
				local right = Vector3.new(-fwd.Z, 0, fwd.X) * State.DashDirSign
				local moveDir = right
				if reason == "GAP CLOSE" then moveDir = (fwd * 0.75 + right * 0.35).Unit
				elseif reason == "LOW HP" then moveDir = (-fwd * 0.70 + right * 0.55).Unit
				elseif reason == "MULTI" then moveDir = (-fwd * 0.45 + right * 0.85).Unit end
				local curV = lr.AssemblyLinearVelocity
				local nextVel = moveDir * imp
				lr.AssemblyLinearVelocity = Vector3.new(nextVel.X, math.clamp(curV.Y, -25, 35), nextVel.Z)
			end
		end
	end
end

local function restoreHitboxes()
	for root, orig in pairs(State.OrigHitboxes) do
		if root and root.Parent then root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end
	end
	table.clear(State.OrigHitboxes)
end

local function applyHitboxExpander(targets)
	if not Config.HitboxExpander then
		if next(State.OrigHitboxes) ~= nil then restoreHitboxes() end
		return
	end
	local active = {}
	local sz = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
	for i = 1, math.min(#targets, 4) do
		local r = targets[i].root
		if r and r.Parent then
			active[r] = true
			if not State.OrigHitboxes[r] then State.OrigHitboxes[r] = { Size = r.Size, Transparency = r.Transparency, CanCollide = r.CanCollide } end
			if math.abs(r.Size.X - sz.X) > 0.5 then r.Size = sz; r.Transparency = 0.8; r.CanCollide = false end
		end
	end
	for root, orig in pairs(State.OrigHitboxes) do
		if not active[root] or not root.Parent then
			if root and root.Parent then root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end
			State.OrigHitboxes[root] = nil
		end
	end
end

-- WEAPON & COMBO
local function matchWeaponTool(tool, forceType)
	if not tool or not tool:IsA("Tool") then return false end
	local wt = forceType or Config.WeaponType
	if wt == "All" then return true end
	local tip = tostring(tool.ToolTip or "")
	local nm = string.lower(tool.Name)
	if wt == "Melee" then
		return tip == "Melee" or string.find(nm, "combat") or string.find(nm, "step") or string.find(nm, "karate") or string.find(nm, "claw") or string.find(nm, "superhuman") or string.find(nm, "godhuman") or string.find(nm, "sanguine") or string.find(nm, "talon")
	elseif wt == "Blox Fruit" then
		return tip == "Blox Fruit" or string.find(nm, "fruit")
	elseif wt == "Sword" then
		return tip == "Sword" or string.find(nm, "katana") or string.find(nm, "blade") or string.find(nm, "sword") or string.find(nm, "trident") or string.find(nm, "anchor") or string.find(nm, "cane") or string.find(nm, "scythe") or string.find(nm, "yoru")
	elseif wt == "Gun" then
		return tip == "Gun" or string.find(nm, "rifle") or string.find(nm, "bazooka") or string.find(nm, "guitar") or string.find(nm, "kabucha")
	end
	return false
end

local function detectEquippedLoadout()
	local m, f, s = nil, nil, nil
	local function scan(c)
		if not c then return end
		for _, ch in ipairs(c:GetChildren()) do
			if ch:IsA("Tool") then
				if not m and matchWeaponTool(ch, "Melee") then m = ch.Name end
				if not f and matchWeaponTool(ch, "Blox Fruit") then f = ch.Name end
				if not s and matchWeaponTool(ch, "Sword") then s = ch.Name end
			end
		end
	end
	scan(LP and LP.Character); scan(LP and LP:FindFirstChildOfClass("Backpack"))
	return f, s, m
end

local function refreshComboDisplay()
	Config.ComboData = HttpService:JSONEncode(State.ComboSteps)
	if Controls.ComboPreview then
		local p = { "Loadout: " .. tostring(State.DetectedLoadout) }
		for i, s in ipairs(State.ComboSteps) do table.insert(p, string.format("%d. [%s: %s] (%.2fs)", i, s.Tool, s.Key, s.Delay)) end
		pcall(function() Controls.ComboPreview:SetDesc(#State.ComboSteps > 0 and table.concat(p, "\n") or "Combo empty!") end)
	end
end

local function generateBestComboForLoadout()
	local fn, sn, mn = detectEquippedLoadout()
	local fL, sL, mL = string.lower(tostring(fn or "")), string.lower(tostring(sn or "")), string.lower(tostring(mn or ""))
	local fSeq, sSeq, mSeq = { { "V", 0.45 }, { "C", 0.36 }, { "Z", 0.30 } }, { { "Z", 0.32 }, { "X", 0.36 } }, { { "Z", 0.32 }, { "C", 0.34 }, { "X", 0.32 }, { "M1", 0.20 } }
	for k, seq in pairs(FruitOpeners) do if string.find(fL, k, 1, true) then fSeq = seq; break end end
	for k, seq in pairs(SwordBridges) do if string.find(sL, k, 1, true) then sSeq = seq; break end end
	for k, seq in pairs(StyleFinishers) do if string.find(mL, k, 1, true) then mSeq = seq; break end end
	local steps = {}
	if fn then for _, s in ipairs(fSeq) do table.insert(steps, { Tool = "Blox Fruit", Key = s[1], Delay = s[2] }) end end
	if sn then for _, s in ipairs(sSeq) do table.insert(steps, { Tool = "Sword", Key = s[1], Delay = s[2] }) end end
	if mn then for _, s in ipairs(mSeq) do table.insert(steps, { Tool = "Melee", Key = s[1], Delay = s[2] }) end end
	if #steps == 0 then steps = { { Tool = "Melee", Key = "Z", Delay = 0.32 }, { Tool = "Melee", Key = "X", Delay = 0.32 }, { Tool = "Melee", Key = "M1", Delay = 0.20 } } end
	State.ComboSteps = steps; State.ComboStepIdx = 1
	State.DetectedLoadout = (fn or "No Fruit") .. " + " .. (sn or "No Sword") .. " + " .. (mn or "No Melee")
	refreshComboDisplay(); return State.DetectedLoadout
end

local function equipSelectedWeapon(forceType)
	local char, hum = LP and LP.Character, getHum(LP and LP.Character)
	if not char or not hum or hum.Health <= 0 then return nil end
	local cur = char:FindFirstChildOfClass("Tool")
	if cur and (not forceType or matchWeaponTool(cur, forceType)) then return cur end
	local bp = LP:FindFirstChildOfClass("Backpack")
	if bp then
		for _, ch in ipairs(bp:GetChildren()) do
			if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then
				pcall(function() hum:EquipTool(ch) end)
				return ch
			end
		end
	end
	return cur
end

local function refreshSkillButtonsCache()
	local now = tick()
	if now - State.LastSkillBtnScan < 3.0 then return end
	State.LastSkillBtnScan = now
	table.clear(State.SkillBtnCache)
	local m = PG and PG:FindFirstChild("Main")
	local sk = m and m:FindFirstChild("Skills")
	if not sk then return end
	for _, d in ipairs(sk:GetDescendants()) do
		if d:IsA("GuiButton") then
			for _, k in ipairs(SkillKeys) do
				if d.Name == k or string.find(d.Name, "^" .. k .. "%f[%A]") then
					State.SkillBtnCache[k] = d
				end
			end
		end
	end
end

local function isSkillReady(keyStr, toolType)
	if keyStr == "M1" then return true end
	local now = tick()
	local cKey = tostring(toolType or "Default") .. "_" .. tostring(keyStr)
	local localExp = State.SkillCooldownUntil[cKey]
	if localExp and now < localExp then return false end
	return true
end

local function performRealAttack(targetChar, allTargets, forceToolType)
	if not isAlive(targetChar) or (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local plr = Players:GetPlayerFromCharacter(targetChar)
	if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return end
	local now = tick()
	if now - State.LastAttack < 0.16 then return end
	State.LastAttack = now
	markCombatThreat(targetChar, 12, false)
	local tool = equipSelectedWeapon(forceToolType)
	if tool then pcall(function() tool:Activate() end) end
	local regAtk, regHit = getNetRemote("RE/RegisterAttack"), getNetRemote("RE/RegisterHit")
	local tRoot, lr = getRoot(targetChar), getRoot(LP and LP.Character)
	if not tRoot or not lr or (tRoot.Position - lr.Position).Magnitude > 70 then return end
	if regAtk and regAtk:IsA("RemoteEvent") then pcall(function() regAtk:FireServer(0) end) end
	if regHit and regHit:IsA("RemoteEvent") then
		local hits = { { targetChar, tRoot } }
		if type(allTargets) == "table" then
			for _, m in ipairs(allTargets) do
				if m ~= targetChar and isAlive(m) then
					local r = getRoot(m)
					if r and (r.Position - lr.Position).Magnitude <= 70 then table.insert(hits, { m, r }) end
				end
			end
		end
		pcall(function() regHit:FireServer(tRoot, hits) end)
	end
end

local function isSkillInEffectiveRange(keyStr, dist, frozen)
	if not Config.SkillSmartAim then return true end
	if keyStr == "F" then return dist > 15 end
	if keyStr == "V" then return dist <= 95 or frozen end
	if keyStr == "C" then return dist <= 85 or frozen end
	if keyStr == "X" then return dist <= 75 end
	return dist <= 68
end

local function triggerBloxSkill(keyName, forceToolType, targetChar)
	if not State.Running or not isAlive(targetChar) or (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return false end
	local plr = Players:GetPlayerFromCharacter(targetChar)
	if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return false end
	markCombatThreat(targetChar, 14, true)

	local keyStr = string.upper(tostring(keyName or "Z"))
	if keyStr == "M1" then performRealAttack(targetChar, { targetChar }, forceToolType); return true end
	local kc = SkillKeyCodes[keyStr]; if not kc then return false end

	local equipped = equipSelectedWeapon(forceToolType)
	local toolTag = forceToolType or (equipped and equipped.Name) or Config.WeaponType
	local holdTime = (Config.SkillHoldCharged and ChargedSkills[keyStr]) and 0.22 or 0.08
	State.SkillCooldownUntil[tostring(toolTag) .. "_" .. keyStr] = tick() + 0.36

	snapCharacterToTarget(targetChar)
	pressKey(kc, holdTime)

	refreshSkillButtonsCache()
	local btn = State.SkillBtnCache[keyStr]
	if btn and btn.Parent then
		fireGuiSignal(btn.MouseButton1Down); fireGuiSignal(btn.Activated)
		task.delay(holdTime, function() pcall(function() fireGuiSignal(btn.MouseButton1Up) end) end)
	end
	if equipped then pcall(function() equipped:Activate() end) end
	return true
end

local function pickNextAutoSkill(dist, frozen)
	local curTool = LP and LP.Character and LP.Character:FindFirstChildOfClass("Tool")
	local toolTag = (curTool and curTool.Name) or Config.WeaponType
	if Config.SkillMode == "Single Key" then
		local k = Config.SelectedSkillKey
		if isSkillReady(k, toolTag) and isSkillInEffectiveRange(k, dist, frozen) then return k end
		return nil
	elseif Config.SkillMode == "Smart Priority" then
		for _, k in ipairs(SkillPriorityOrder) do
			if isSkillReady(k, toolTag) and isSkillInEffectiveRange(k, dist, frozen) then return k end
		end
		return nil
	else
		for _ = 1, #SkillKeys do
			local cand = SkillKeys[State.SkillIdx]
			State.SkillIdx = (State.SkillIdx % #SkillKeys) + 1
			if isSkillReady(cand, toolTag) and isSkillInEffectiveRange(cand, dist, frozen) then return cand end
		end
		return nil
	end
end

-- HAKI / V3 / V4
local function isRaceV4Ready(char)
	if not char then return false end
	if char:FindFirstChild("RaceTransformed") or char:GetAttribute("RaceTransformed") == true then return false end
	local function normVal(v) return (type(v) == "number") and ((v > 1.05) and (v / 100) or v) or 0 end
	local awk = char:FindFirstChild("RaceEnergy") or (LP and LP:FindFirstChild("RaceEnergy"))
	if awk and (awk:IsA("NumberValue") or awk:IsA("IntValue")) and normVal(awk.Value) >= 0.98 then return true end
	if normVal(char:GetAttribute("RaceEnergy") or (LP and LP:GetAttribute("RaceEnergy"))) >= 0.98 then return true end
	return false
end

local function activateRaceV4(char, hum)
	local commE = getCommE()
	if commE then
		pcall(function() commE:FireServer("RaceV4") end)
		pcall(function() commE:FireServer("ActivateAbility") end)
		pcall(function() commE:FireServer("Awakening", true) end)
	end
	pressKey(SkillKeyCodes.Y, 0.14)
end

local function stepHakiRaceAndPvP()
	local now = tick()
	if now - State.LastHakiCheck < Config.HakiCheckInterval then return end
	State.LastHakiCheck = now
	if now < State.DeadLockUntil then return end
	local char, hum = LP and LP.Character, getHum(LP and LP.Character)
	if not char or not hum or hum.Health <= 0 then return end
	local commF, commE = getCommF(), getCommE()
	if Config.AutoEnablePvP and not State.InPvP and not State.InSafeZone and (now - State.LastPvPTry >= 3.0) then
		State.LastPvPTry = now; if commF then pcall(function() commF:InvokeServer("EnablePvp") end) end
	end
	if Config.AutoBusoHaki and not char:FindFirstChild("HasBuso") and (now - State.LastBusoTry >= 3.0) then
		State.LastBusoTry = now; if commF then pcall(function() commF:InvokeServer("Buso") end) end
	end
	if Config.AutoRaceV3 and (now - State.LastV3 >= 3.0) then
		State.LastV3 = now; if commE then pcall(function() commE:FireServer("ActivateAbility") end) end
	end
	if Config.AutoRaceV4 and (now - State.LastV4 >= 0.45) and isRaceV4Ready(char) then
		State.LastV4 = now; activateRaceV4(char, hum)
	end
end

-- TARGET LIST
local function getNearbyTargets()
	local now = tick()
	if now - State.LastTargetCache < 0.10 and #State.CachedTargets > 0 then return State.CachedTargets end
	State.LastTargetCache = now
	if (Config.PauseInSafeZone and State.InSafeZone) or now < State.DeadLockUntil then State.CachedTargets = {}; return State.CachedTargets end
	local lc, lr = LP and LP.Character, getRoot(LP and LP.Character)
	if not lc or not lr or not isAlive(lc) then State.CachedTargets = {}; return State.CachedTargets end
	local list = {}
	local function consider(model, plr)
		if not model or model == lc or not model:IsA("Model") or not isAlive(model) then return end
		if plr and (isAllyOrTeammate(plr) or isTradingOrSitting(model)) then return end
		if plr and Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model) then return end
		if plr and Config.SkipSafeZoneTargets and isCharInSafeZone(model) then return end
		local r, h = getRoot(model), getHum(model)
		if not r or not h then return end
		local d = (r.Position - lr.Position).Magnitude
		if d <= Config.AttackRange * 1.35 then
			table.insert(list, { model = model, root = r, hum = h, dist = d, isPlayer = (plr ~= nil), isRival = (model == State.ActiveRival), frozen = isTargetStunnedOrFrozen(model) })
		end
	end
	if Config.TargetType == "Players" or Config.TargetType == "Both" then
		for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then consider(plr.Character, plr) end end
	end
	if Config.TargetType == "NPCs" or Config.TargetType == "Both" then
		local enemies = Workspace:FindFirstChild("Enemies")
		if enemies then for _, npc in ipairs(enemies:GetChildren()) do consider(npc, nil) end end
	end
	table.sort(list, function(a, b)
		if Config.SmartRivalLock and a.isRival ~= b.isRival then return a.isRival end
		if Config.PrioritizePlayers and a.isPlayer ~= b.isPlayer then return a.isPlayer end
		if Config.TargetPriority == "LowestHP" then return a.hum.Health < b.hum.Health end
		return a.dist < b.dist
	end)
	State.CachedTargets = list
	return list
end

-- HIGHLIGHT
local function updateTargetHighlight(targetModel, isRival)
	if not Config.TargetHighlight or not targetModel or not isAlive(targetModel) then
		if State.HighlightObj then pcall(function() State.HighlightObj:Destroy() end); State.HighlightObj = nil end
		return
	end
	if not State.HighlightObj or not State.HighlightObj.Parent then
		local hl = Instance.new("Highlight"); hl.Name = "TefeciTargetHL"; hl.FillTransparency = 0.72; hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = (type(gethui) == "function" and gethui()) or CoreGui
		State.HighlightObj = hl
	end
	State.HighlightObj.FillColor = isRival and Color3.fromRGB(255, 45, 75) or Color3.fromRGB(56, 189, 248)
	State.HighlightObj.Adornee = targetModel
end

-- CONFIG HELPERS
local function unpackDropVal(v) if type(v) == "table" then return tostring(v[1] or v.Title or v.Name or "") end; return tostring(v or "") end
local function scheduleAutoSave() end

-- WINDUI WINDOW
local function uiSafe(fn) local ok, res = pcall(fn); return ok and res or nil end
local Window = WindUI:CreateWindow({ Title = "TEFECİ HUB • V4 INSTANT LOCK", Icon = "sword", Author = "0ms Aim Lock • Guaranteed Back Flash Step", Folder = "TefeciHub_BF", Size = UDim2.fromOffset(520, 360), Theme = "Dark" })
local TabCombat = Window:Tab({ Title = "Combat", Icon = "swords" })
local TabSkills = Window:Tab({ Title = "Aim & Flash", Icon = "crosshair" })
local TabHaki   = Window:Tab({ Title = "Haki & V4", Icon = "shield" })

local StatusPara = uiSafe(function() return TabCombat:Paragraph({ Title = "Combat Status", Desc = "STANDBY" }) end)

Controls.AutoEnablePvP = uiSafe(function() return TabCombat:Toggle({ Title = "Auto Enable PvP", Value = Config.AutoEnablePvP, Callback = function(v) Config.AutoEnablePvP = v end }) end)
Controls.AutoAttack = uiSafe(function() return TabCombat:Toggle({ Title = "Auto Attack (Fast M1)", Value = Config.AutoAttack, Callback = function(v) Config.AutoAttack = v end }) end)
Controls.KillAura = uiSafe(function() return TabCombat:Toggle({ Title = "Kill Aura (360°)", Value = Config.KillAura, Callback = function(v) Config.KillAura = v end }) end)
Controls.AttackRange = uiSafe(function() return TabCombat:Slider({ Title = "PvP Lock Range", Value = { Min = 20, Max = 220, Default = Config.AttackRange }, Step = 5, Callback = function(v) Config.AttackRange = v end }) end)

Controls.InstantCamSnap = uiSafe(function() return TabSkills:Toggle({ Title = "Instant Aim Lock (0ms Snap)", Value = Config.InstantCamSnap, Callback = function(v) Config.InstantCamSnap = v end }) end)
Controls.DynamicCamLock = uiSafe(function() return TabSkills:Toggle({ Title = "Dynamic Camera Lock", Value = Config.DynamicCamLock, Callback = function(v) Config.DynamicCamLock = v end }) end)
Controls.CamSmoothness = uiSafe(function() return TabSkills:Slider({ Title = "Cam Smoothness (If Snap OFF)", Value = { Min = 0.1, Max = 1.0, Default = Config.CamSmoothness }, Step = 0.05, Callback = function(v) Config.CamSmoothness = v end }) end)
Controls.SilentAim = uiSafe(function() return TabSkills:Toggle({ Title = "360° Silent Aim", Value = Config.SilentAim, Callback = function(v) Config.SilentAim = v; if v then setupSilentMouseHook() end end }) end)
Controls.AutoFlashStepBehind = uiSafe(function() return TabSkills:Toggle({ Title = "Auto Flash Step Behind (R)", Value = Config.AutoFlashStepBehind, Callback = function(v) Config.AutoFlashStepBehind = v end }) end)
Controls.FlashStepHardTP = uiSafe(function() return TabSkills:Toggle({ Title = "Guarantee Back Pos (Micro-TP)", Value = Config.FlashStepHardTP, Callback = function(v) Config.FlashStepHardTP = v end }) end)
Controls.FlashStepDist = uiSafe(function() return TabSkills:Slider({ Title = "Back Distance", Value = { Min = 2.5, Max = 10, Default = Config.FlashStepDist }, Step = 0.5, Callback = function(v) Config.FlashStepDist = v end }) end)
Controls.AutoSkill = uiSafe(function() return TabSkills:Toggle({ Title = "Auto Skill (Z/X/C/V/F)", Value = Config.AutoSkill, Callback = function(v) Config.AutoSkill = v end }) end)
Controls.SkillInterval = uiSafe(function() return TabSkills:Slider({ Title = "Skill Interval (s)", Value = { Min = 0.14, Max = 2.0, Default = Config.SkillInterval }, Step = 0.02, Callback = function(v) Config.SkillInterval = v end }) end)

Controls.AutoRaceV3 = uiSafe(function() return TabHaki:Toggle({ Title = "Auto Race V3", Value = Config.AutoRaceV3, Callback = function(v) Config.AutoRaceV3 = v end }) end)
Controls.AutoRaceV4 = uiSafe(function() return TabHaki:Toggle({ Title = "Auto Race V4", Value = Config.AutoRaceV4, Callback = function(v) Config.AutoRaceV4 = v end }) end)
Controls.LagOptimization = uiSafe(function() return TabHaki:Toggle({ Title = "Ultra FPS Optimizer", Value = Config.LagOptimization, Callback = function(v) Config.LagOptimization = v; applyAdvancedLagOptimizer(v) end }) end)

local function unloadHub()
	State.Running = false
	pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end)
	restoreHitboxes(); updateTargetHighlight(nil)
	for _, c in ipairs(State.Conns) do pcall(function() c:Disconnect() end) end; State.Conns = {}
	for _, th in ipairs(State.Threads) do if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end end; State.Threads = {}
	pcall(function() Window:Destroy() end)
	if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub

-- STARTUP
applyAdvancedLagOptimizer(Config.LagOptimization); hookSafeZoneFolder(); hookSafeZoneNotifications()
setupSilentMouseHook(); setupDynamicCamLock()
generateBestComboForLoadout()

local frames, lastTick = 0, os.clock()
addConn(RunService.RenderStepped:Connect(function()
	if not State.Running then return end
	frames = frames + 1; local now = os.clock()
	if now - lastTick >= 1 then
		State.Fps = math.floor(frames / (now - lastTick) + 0.5); frames = 0; lastTick = now
		pcall(function()
			local dp = Stats.Network.ServerStatsItem["Data Ping"]
			if dp and dp.GetValue then State.PingMs = math.floor(dp:GetValue() + 0.5) end
		end)
	end
end))

-- HER HEARTBEAT'TE ANLIK HEDEF & YÖN SENKRONU
addConn(RunService.Heartbeat:Connect(function()
	if not State.Running then return end
	local lc, hum, lr = LP and LP.Character, getHum(LP and LP.Character), getRoot(LP and LP.Character)
	if not lc or not hum or not lr or hum.Health <= 0 or hum.Sit or tick() < State.DeadLockUntil then return end
	local target = pickInstantTarget()
	State.CurrentTarget = target
	if target then
		State.TargetName = target.Name
		local tr = getRoot(target)
		if tr then State.TargetDist = math.floor((tr.Position - lr.Position).Magnitude * 10 + 0.5) / 10 end
		updateTargetHighlight(target, target == State.ActiveRival)
		if Config.FaceTargetOnSkill then snapCharacterToTarget(target) end
	else
		State.TargetName = "None"; State.TargetDist = 0; updateTargetHighlight(nil)
	end
end))

spawnLoop(function()
	while State.Running do
		updatePlayerZoneAndPvPState()
		local lc, hum = LP and LP.Character, getHum(LP and LP.Character)
		if lc and hum and hum.Health > 0 and not hum.Sit and tick() >= State.DeadLockUntil then
			local targets = getNearbyTargets()
			applyHitboxExpander(targets)
			local top = targets[1]
			if top and isAlive(top.model) then
				local target = top.model
				State.TargetHP = math.floor(top.hum.Health + 0.5)
				if Config.AutoFlashStepBehind or (Config.AutoPunishFrozen and top.frozen) then
					doFlashStepBehind(target)
				end
				if Config.AutoMultiJump and #targets >= 2 then doSmartJump(target) end
				if Config.AutoSmartDash then
					local hpPct = (hum.Health / math.max(hum.MaxHealth, 1)) * 100
					if hpPct <= Config.DashHealthThreshold then doSmartGameDash("LOW HP", target)
					elseif top.dist > 22 and top.dist <= 65 then doSmartGameDash("GAP CLOSE", target) end
				end
				if Config.AutoAttack or Config.KillAura then
					local multi = {}
					if Config.KillAura then for i = 1, math.min(#targets, 5) do table.insert(multi, targets[i].model) end end
					performRealAttack(target, multi)
				end
				if Config.AutoSkill and (tick() - State.LastSkill >= Config.SkillInterval) then
					local k = pickNextAutoSkill(top.dist, top.frozen)
					if k and triggerBloxSkill(k, nil, target) then State.LastSkill = tick(); State.Status = "SKILL [" .. k .. "]" end
				end
			else
				State.Status = "STANDBY"
			end
		end
		task.wait(0.06)
	end
end)

spawnLoop(function() while State.Running do stepHakiRaceAndPvP(); task.wait(0.35) end end)
spawnLoop(function()
	while State.Running do
		task.wait(0.75)
		if StatusPara then
			pcall(function()
				StatusPara:SetDesc(string.format("%s | Target: %s (%.1fm) | HP: %d | FPS: %d | Ping: %dms",
					State.Status, State.TargetName, State.TargetDist, State.TargetHP, State.Fps, State.PingMs))
			end)
		end
	end
end)
