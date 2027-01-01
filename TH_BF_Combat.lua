-- TEFECİ HUB • BLOX FRUITS (V7.5 ALLY-SAFE • CREW/ALLY FIX • AIR JUMP • SMART DASH • AUTO FRUIT M1)
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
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
	ice = { { "V", 0.45 }, { "C", 0.36 }, { "Z", 0.30 }, { "M1", 0.16 } },
	dough = { { "V", 0.42 }, { "X", 0.38 }, { "C", 0.34 }, { "Z", 0.30 }, { "M1", 0.16 } },
	kitsune = { { "C", 0.34 }, { "X", 0.34 }, { "Z", 0.30 }, { "M1", 0.14 } },
	portal = { { "Z", 0.36 }, { "X", 0.32 } },
	rumble = { { "X", 0.38 }, { "V", 0.42 }, { "C", 0.34 }, { "Z", 0.30 } },
	leopard = { { "Z", 0.32 }, { "X", 0.32 }, { "C", 0.32 }, { "M1", 0.14 } },
	["t-rex"] = { { "Z", 0.34 }, { "C", 0.36 }, { "X", 0.32 }, { "M1", 0.15 } },
	light = { { "V", 0.40 }, { "X", 0.34 }, { "C", 0.32 }, { "Z", 0.30 }, { "M1", 0.16 } },
	magma = { { "V", 0.40 }, { "Z", 0.34 }, { "C", 0.34 } },
	venom = { { "C", 0.36 }, { "X", 0.34 }, { "Z", 0.30 } },
	spirit = { { "V", 0.40 }, { "C", 0.36 }, { "X", 0.32 } },
	control = { { "Z", 0.32 }, { "C", 0.36 }, { "X", 0.34 } },
	buddha = { { "Z", 0.36 }, { "M1", 0.14 } },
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
	Language = LangOptions[1],
	AutoEnablePvP = true,
	AutoFruitM1 = true, FruitM1Range = 42, FruitM1Interval = 0.14, FruitM1ClickMouse = true,
	AutoAttack = false, SmartRivalLock = true,
	WeaponType = "Blox Fruit", TargetType = "Players", PrioritizePlayers = true, TargetPriority = "Closest", AttackRange = 120,
	AutoPunishFrozen = true,
	AutoCombo = true, FruitOnlyCombo = true, SmartFruitMatch = true, ComboOnlyFrozen = false, AutoGenComboOnLoad = true, ComboData = "[]",
	AutoFlashStepBehind = true, FlashStepDist = 5.0, FlashStepCooldown = 0.85, FlashStepHardTP = true,
	AutoSmartDash = true, DashCooldown = 0.36, DashImpulse = 32, DashStrafeFlip = true, DashGapClose = true, DashEvadeOnHit = true,
	AutoMultiJump = true, JumpCooldown = 0.28, AirFloatAssist = true, AirHeightMatch = true, MaxAirJumps = 6, DashHealthThreshold = 50,
	SilentAim = true, SilentAimPrediction = 0.14, AutoPingPrediction = true,
	SilentCamTurn = true, CamTurnDeadzone = 0.995, FaceTargetOnSkill = true, InstantCamSnap = true,
	DynamicCamLock = true, CamSmoothness = 0.85, CamLockOnlyInCombat = false,
	AutoSkill = true, SkillMode = "Smart Priority", SelectedSkillKey = "Z", SkillInterval = 0.22, SkillSmartAim = true, SkillHoldCharged = true,
	SkillSpam = true, SmartSkillSpam = true, SkillSpamFruitOnly = true, SkillSpamBurstAll = false, SkillSpamIncludeM1 = true, SkillSpamInterval = 0.13,
	AutoBusoHaki = true, AutoInstinct = false, SmartKenTrick = false, HideInstinctUI = false, AutoRaceV3 = false, AutoRaceV4 = true, HakiCheckInterval = 0.65,
	SkipAllies = true, SkipCrew = true, SkipFriends = true, SkipSafeZoneTargets = true, SkipPvPOffTargets = true, PauseInSafeZone = true, AntiStun = false, AntiAFK = true,
	TargetHighlight = true, PlayerESP = false, ESPShowAllies = false, EnemyESP = false, NpcESP = false,
	AutoLagOptimizer = true, LagOptimization = true, StripAccessoriesOnLag = true, CleanExistingEffects = true,
	AutoSaveConfig = true, AutoLoadConfig = true,
}

local SkillKeys = { "Z", "X", "C", "V", "F" }
local SkillPriorityOrder = { "V", "C", "X", "Z", "F" }
local ChargedSkills = { X = true, C = true, V = true }
local SkillRanges = { Z = 68, X = 75, C = 85, V = 95, F = 110 }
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
	Fps = 60, PingMs = 0, LowFpsStreak = 0, LastAttack = 0, LastFruitM1 = 0, FruitM1Count = 0,
	LastDash = 0, DashDirSign = 1, LastJump = 0, AirJumpCount = 0,
	LastFlashStep = 0, FlashOverrideUntil = 0, FlashOverrideCF = nil,
	LastSkill = 0, LastSpam = 0, SpamIdx = 1, SkillIdx = 1, SkillCooldownUntil = {}, ComboStepIdx = 1, NextComboAt = 0, ComboStallCount = 0,
	DetectedLoadout = "Auto", DetectedFruit = nil, BuildTool = "Blox Fruit", BuildKey = "V", BuildDelay = 0.34, ComboSteps = {},
	LastHakiCheck = 0, LastBusoTry = 0, LastKenTry = 0, LastPvPTry = 0, LastV3 = 0, LastV4 = 0, LastHealth = nil,
	MouseHooked = false, HighlightObj = nil, FriendCache = {}, AllyCache = {},
	SafeZoneParts = {}, SafeZoneHooked = false, SafeZoneGui = nil, PvpDisabledGui = nil, LastSafeGuiScan = 0,
	SkillCache = {}, LastSkillScan = 0, SkillBtnCache = {}, LastSkillBtnScan = 0,
	ESPObjects = setmetatable({}, { __mode = "k" }),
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
local function sendLeftClick()
	if not State.Running then return end
	pcall(function()
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local cx, cy = math.floor(vp.X * 0.5), math.floor(vp.Y * 0.5)
		VIM:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
		task.delay(0.03, function()
			if State.Running then pcall(function() VIM:SendMouseButtonEvent(cx, cy, 0, false, game, 1) end) end
		end)
	end)
end

-- GENİŞLETİLMİŞ MÜTTEFİK / CREW / ARKADAŞ KONTROLÜ
local function getPlayerCrewTag(plr)
	if not plr then return nil end
	local attr = plr:GetAttribute("Crew") or plr:GetAttribute("CrewName")
	if type(attr) == "string" and attr ~= "" then return string.lower(attr) end
	local data = plr:FindFirstChild("Data")
	if data then
		local dAttr = data:GetAttribute("Crew") or data:GetAttribute("CrewName")
		if type(dAttr) == "string" and dAttr ~= "" then return string.lower(dAttr) end
		local crewVal = data:FindFirstChild("Crew")
		if crewVal and crewVal:IsA("ValueBase") and tostring(crewVal.Value) ~= "" then return string.lower(tostring(crewVal.Value)) end
	end
	local ls = plr:FindFirstChild("leaderstats")
	if ls then
		local crewVal = ls:FindFirstChild("Crew") or ls:FindFirstChild("Alliance")
		if crewVal and crewVal:IsA("ValueBase") and tostring(crewVal.Value) ~= "" then return string.lower(tostring(crewVal.Value)) end
	end
	return nil
end

local function isAllyOrTeammate(plr)
	if not plr or plr == LP then return true end
	local now = tick()
	local cached = State.AllyCache[plr]
	if cached and now < cached.exp then return cached.val end

	local res = false
	if Config.SkipAllies then
		if LP.Team and plr.Team and LP.Team == plr.Team and LP.Team.Name ~= "Pirates" then
			res = true
		end
		if not res then
			local m = PG and PG:FindFirstChild("Main")
			local a = m and m:FindFirstChild("Allies")
			if a and (a:FindFirstChild(plr.Name) or a:FindFirstChild(plr.DisplayName)) then
				res = true
			end
		end
	end

	if not res and Config.SkipCrew then
		local myCrew = getPlayerCrewTag(LP)
		local hisCrew = getPlayerCrewTag(plr)
		if myCrew and hisCrew and myCrew == hisCrew then
			res = true
		end
	end

	if not res and Config.SkipFriends then
		if State.FriendCache[plr.UserId] == nil then
			local ok, f = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
			State.FriendCache[plr.UserId] = (ok and f == true)
		end
		if State.FriendCache[plr.UserId] then res = true end
	end

	State.AllyCache[plr] = { val = res, exp = now + 2.0 }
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

local function isSafeTarget(model, plr)
	if not isAlive(model) then return false end
	if plr then
		if plr == LP or isAllyOrTeammate(plr) or isTradingOrSitting(model) then return false end
		if Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model) then return false end
		if Config.SkipSafeZoneTargets and isCharInSafeZone(model) then return false end
	end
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
	local plr = Players:GetPlayerFromCharacter(model)
	if not isSafeTarget(model, plr) then return end
	local untilT = tick() + (duration or 14)
	State.ThreatMap[model] = math.max(State.ThreatMap[model] or 0, untilT)
	if isMainRival then State.ActiveRival = model; State.RivalUntil = untilT end
end

local function detectAttackerOnDamage()
	local lc, lr = LP and LP.Character, getRoot(LP and LP.Character)
	if not lr then return nil end
	local bestM, bestScore = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and plr.Character and isSafeTarget(plr.Character, plr) then
			local model = plr.Character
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
	if bestM then markCombatThreat(bestM, 16, true) end
	return bestM
end

-- REMOTES, AUTO PVP FIX & LAG OPTIMIZER
local function getCommF() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommF_") or nil end
local function getCommE() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommE") or nil end

local function tryEnablePvP()
	if State.InSafeZone then return false end
	local commF = getCommF()
	if commF then
		pcall(function() commF:InvokeServer("EnablePvp") end)
		pcall(function() commF:FireServer("EnablePvp") end)
	end
	local m = PG and PG:FindFirstChild("Main")
	if m then
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("GuiButton") and d.Visible then
				local n = string.lower(d.Name)
				if string.find(n, "pvp", 1, true) then
					fireGuiSignal(d.MouseButton1Down); fireGuiSignal(d.Activated); fireGuiSignal(d.MouseButton1Click)
				end
			end
		end
	end
	return true
end

local function optimizeEffect(inst)
	if not inst or not inst.Parent then return end
	if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") or inst:IsA("Explosion") then
		pcall(function() inst.Enabled = false; inst:Destroy() end)
	elseif inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
		pcall(function() inst.Enabled = false end)
	elseif Config.StripAccessoriesOnLag and inst:IsA("Accessory") then
		local plr = Players:GetPlayerFromCharacter(inst.Parent)
		if plr and plr ~= LP then
			pcall(function() inst:Destroy() end)
		end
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
		if terr then
			terr.WaterWaveSize = 0; terr.WaterWaveSpeed = 0; terr.WaterReflectance = 0; terr.WaterTransparency = 0
			terr.Decoration = false
		end
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	if Config.CleanExistingEffects then
		task.spawn(function()
			for i, d in ipairs(Workspace:GetDescendants()) do
				if i % 400 == 0 then task.wait() end
				optimizeEffect(d)
			end
		end)
	end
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
	if not Config.FaceTargetOnSkill or not isSafeTarget(targetChar, Players:GetPlayerFromCharacter(targetChar)) then return end
	local lr, pred = getRoot(LP and LP.Character), getPredictedTargetCF(targetChar)
	if not lr or not pred then return end
	local lookPos = Vector3.new(pred.Position.X, lr.Position.Y, pred.Position.Z)
	if (lookPos - lr.Position).Magnitude > 0.5 then
		lr.CFrame = CFrame.lookAt(lr.Position, lookPos)
	end
end

local function pickInstantTarget()
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return nil end
	local lc, lr = LP and LP.Character, getRoot(LP and LP.Character)
	if not lc or not lr or not isAlive(lc) then return nil end
	local now = tick()
	if Config.SmartRivalLock and State.ActiveRival and now < State.RivalUntil then
		local rPlr = Players:GetPlayerFromCharacter(State.ActiveRival)
		if isSafeTarget(State.ActiveRival, rPlr) then
			return State.ActiveRival
		else
			State.ActiveRival = nil
		end
	end
	local best, bestScore = nil, math.huge
	if Config.TargetType == "Players" or Config.TargetType == "Both" then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and plr.Character and isSafeTarget(plr.Character, plr) then
				local pc, pr = plr.Character, getRoot(plr.Character)
				if pr then
					local d = (pr.Position - lr.Position).Magnitude
					if d <= Config.AttackRange * 1.25 then
						local hum = getHum(pc)
						local score = (Config.TargetPriority == "LowestHP") and ((hum and hum.Health or 9999) + d * 10) or d
						if Config.AutoPunishFrozen and isTargetStunnedOrFrozen(pc) then score = score - 40 end
						if score < bestScore then bestScore = score; best = pc end
					end
				end
			end
		end
	end
	if (not best and Config.TargetType == "NPCs") or (Config.TargetType == "Both" and not Config.PrioritizePlayers and not best) then
		local enemies = Workspace:FindFirstChild("Enemies")
		if enemies then
			for _, npc in ipairs(enemies:GetChildren()) do
				local nr = getRoot(npc)
				if nr and isSafeTarget(npc, nil) then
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
					if target and isSafeTarget(target, Players:GetPlayerFromCharacter(target)) then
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
		if not target or not isSafeTarget(target, Players:GetPlayerFromCharacter(target)) then return end
		State.CurrentTarget = target
		local inCombat = (target == State.ActiveRival) or (Config.AutoAttack or Config.AutoFruitM1 or Config.AutoCombo or Config.AutoSkill or Config.SkillSpam)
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

-- AIR JUMP + OTO DASH + FLASH STEP
local function doFlashStepBehind(targetChar)
	if (Config.PauseInSafeZone and State.InSafeZone) or not isSafeTarget(targetChar, Players:GetPlayerFromCharacter(targetChar)) or tick() < State.DeadLockUntil then return end
	local now = tick()
	if not State.Running or (now - State.LastFlashStep) < (tonumber(Config.FlashStepCooldown) or 0.85) then return end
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
	State.FlashOverrideCF = behindCF; State.FlashOverrideUntil = now + 0.35; State.Status = "BACK FLASH STEP!"
	if Config.FlashStepHardTP then pcall(function() lr.AssemblyLinearVelocity = Vector3.zero; lr.CFrame = behindCF end) end
	pressKey(SkillKeyCodes.R, 0.08)
end

local function doSmartJump(targetModel, forceHeightClimb)
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick()
	local cd = forceHeightClimb and math.min(tonumber(Config.JumpCooldown) or 0.28, 0.22) or (tonumber(Config.JumpCooldown) or 0.28)
	if not State.Running or (now - State.LastJump) < cd then return end
	local lc, hum, lr = LP and LP.Character, getHum(LP and LP.Character), getRoot(LP and LP.Character)
	if not lc or not hum or not lr or hum.Health <= 0 or hum.Sit then return end
	local grounded = hum.FloorMaterial ~= Enum.Material.Air
	if grounded then State.AirJumpCount = 0 end
	local maxAir = tonumber(Config.MaxAirJumps) or 6
	if not grounded and State.AirJumpCount >= maxAir then return end
	State.LastJump = now
	if not grounded then State.AirJumpCount = State.AirJumpCount + 1 end
	hum:ChangeState(Enum.HumanoidStateType.Jumping)
	hum.Jump = true
	if Config.AirFloatAssist then
		local v = lr.AssemblyLinearVelocity
		local desiredY = math.max(v.Y, 18)
		if targetModel and isAlive(targetModel) then
			local tr = getRoot(targetModel)
			if tr then
				local yDiff = tr.Position.Y - lr.Position.Y
				if yDiff > 4 then desiredY = math.clamp(18 + yDiff * 0.9, 22, 46)
				elseif math.abs(yDiff) <= 6 and not grounded then desiredY = math.max(v.Y, 12) end
			end
		end
		lr.AssemblyLinearVelocity = Vector3.new(v.X, math.clamp(desiredY, -10, 46), v.Z)
	end
end

local function doSmartGameDash(reason, threatModel)
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick()
	if not State.Running or (now - State.LastDash) < (tonumber(Config.DashCooldown) or 0.36) then return end
	local lc, lr, hum = LP and LP.Character, getRoot(LP and LP.Character), getHum(LP and LP.Character)
	if not lr or not hum or hum.Health <= 0 or hum.Sit then return end
	State.LastDash = now
	if Config.DashStrafeFlip then State.DashDirSign = -State.DashDirSign end
	State.Status = "SMART DASH [" .. tostring(reason or "EVADE") .. "]"
	pressKey(SkillKeyCodes.Q, 0.06)
	local imp = tonumber(Config.DashImpulse) or 32
	if imp > 0 and threatModel and isAlive(threatModel) then
		local tr = getRoot(threatModel)
		if tr then
			local flatToTarget = Vector3.new(tr.Position.X - lr.Position.X, 0, tr.Position.Z - lr.Position.Z)
			if flatToTarget.Magnitude > 0.5 then
				local fwd = flatToTarget.Unit
				local right = Vector3.new(-fwd.Z, 0, fwd.X) * State.DashDirSign
				local moveDir = right
				if reason == "GAP CLOSE" then moveDir = (fwd * 0.85 + right * 0.25).Unit
				elseif reason == "LOW HP" then moveDir = (-fwd * 0.72 + right * 0.55).Unit
				elseif reason == "BURST" then moveDir = (-fwd * 0.40 + right * 0.90).Unit
				elseif reason == "MULTI" then moveDir = (-fwd * 0.50 + right * 0.85).Unit end
				local curV = lr.AssemblyLinearVelocity
				local nextVel = moveDir * imp
				lr.AssemblyLinearVelocity = Vector3.new(nextVel.X, math.clamp(curV.Y, -22, 38), nextVel.Z)
			end
		end
	end
end

-- WEAPON, AUTO FRUIT M1 & FRUIT-ONLY COMBO
local function matchWeaponTool(tool, forceType)
	if not tool or not tool:IsA("Tool") then return false end
	local wt = forceType or Config.WeaponType
	if wt == "All" then return true end
	local tip = tostring(tool.ToolTip or "")
	local nm = string.lower(tool.Name)
	if wt == "Blox Fruit" then
		return tip == "Blox Fruit" or string.find(nm, "fruit") or string.find(nm, "dough") or string.find(nm, "ice") or string.find(nm, "kitsune") or string.find(nm, "portal") or string.find(nm, "rumble") or string.find(nm, "buddha") or string.find(nm, "leopard") or string.find(nm, "t-rex") or string.find(nm, "light")
	elseif wt == "Melee" then
		return tip == "Melee" or string.find(nm, "combat") or string.find(nm, "godhuman") or string.find(nm, "sanguine") or string.find(nm, "talon")
	elseif wt == "Sword" then
		return tip == "Sword" or string.find(nm, "katana") or string.find(nm, "blade") or string.find(nm, "sword")
	elseif wt == "Gun" then
		return tip == "Gun" or string.find(nm, "rifle") or string.find(nm, "guitar")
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
	State.DetectedFruit = fn
	local fL = string.lower(tostring(fn or ""))
	local fSeq = FruitOpeners.dough
	if Config.SmartFruitMatch then
		for k, seq in pairs(FruitOpeners) do if string.find(fL, k, 1, true) then fSeq = seq; break end end
	end
	local steps = {}
	for _, s in ipairs(fSeq) do table.insert(steps, { Tool = "Blox Fruit", Key = s[1], Delay = s[2], MaxDist = (s[1] == "M1" and Config.FruitM1Range or (SkillRanges[s[1]] or 85)) }) end
	if not Config.FruitOnlyCombo then
		local sL, mL = string.lower(tostring(sn or "")), string.lower(tostring(mn or ""))
		local sSeq, mSeq = SwordBridges.cdk, StyleFinishers.godhuman
		for k, seq in pairs(SwordBridges) do if string.find(sL, k, 1, true) then sSeq = seq; break end end
		for k, seq in pairs(StyleFinishers) do if string.find(mL, k, 1, true) then mSeq = seq; break end end
		if sn then for _, s in ipairs(sSeq) do table.insert(steps, { Tool = "Sword", Key = s[1], Delay = s[2], MaxDist = 75 }) end end
		if mn then for _, s in ipairs(mSeq) do table.insert(steps, { Tool = "Melee", Key = s[1], Delay = s[2], MaxDist = 68 }) end end
	end
	State.ComboSteps = steps; State.ComboStepIdx = 1
	State.DetectedLoadout = (fn or "Blox Fruit") .. (Config.FruitOnlyCombo and " [FRUIT ONLY]" or (" + " .. (sn or "No Sword") .. " + " .. (mn or "No Melee")))
	refreshComboDisplay()
	return State.DetectedLoadout
end

local function equipSelectedWeapon(forceType)
	local char, hum = LP and LP.Character, getHum(LP and LP.Character)
	if not char or not hum or hum.Health <= 0 then return nil end
	local wantType = Config.FruitOnlyCombo and "Blox Fruit" or (forceType or Config.WeaponType)
	local cur = char:FindFirstChildOfClass("Tool")
	if cur and matchWeaponTool(cur, wantType) then return cur end
	local bp = LP:FindFirstChildOfClass("Backpack")
	if bp then
		for _, ch in ipairs(bp:GetChildren()) do
			if ch:IsA("Tool") and matchWeaponTool(ch, wantType) then pcall(function() hum:EquipTool(ch) end); return ch end
		end
	end
	return cur
end

local function performFruitM1(targetChar, dist)
	if not Config.AutoFruitM1 or not isSafeTarget(targetChar, Players:GetPlayerFromCharacter(targetChar)) or (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return false end
	if dist and dist > (tonumber(Config.FruitM1Range) or 42) then return false end
	local now = tick()
	if (now - State.LastFruitM1) < (tonumber(Config.FruitM1Interval) or 0.14) then return false end
	local tool = equipSelectedWeapon("Blox Fruit")
	if not tool or not matchWeaponTool(tool, "Blox Fruit") then return false end
	State.LastFruitM1 = now; State.FruitM1Count = State.FruitM1Count + 1
	markCombatThreat(targetChar, 12, false)
	snapCharacterToTarget(targetChar)
	pcall(function() tool:Activate() end)
	if Config.FruitM1ClickMouse then sendLeftClick() end
	return true
end

local function refreshSkillButtonsCache()
	local now = tick()
	if now - State.LastSkillBtnScan < 3.0 then return end
	State.LastSkillBtnScan = now; table.clear(State.SkillBtnCache)
	local m = PG and PG:FindFirstChild("Main"); local sk = m and m:FindFirstChild("Skills"); if not sk then return end
	for _, d in ipairs(sk:GetDescendants()) do
		if d:IsA("GuiButton") then
			for _, k in ipairs(SkillKeys) do
				if d.Name == k or string.find(d.Name, "^" .. k .. "%f[%A]") then State.SkillBtnCache[k] = d end
			end
		end
	end
end

local function isSkillReady(keyStr, toolType)
	if keyStr == "M1" then return true end
	local now = tick()
	local cKey = tostring(toolType or "Blox Fruit") .. "_" .. tostring(keyStr)
	local localExp = State.SkillCooldownUntil[cKey]
	if localExp and now < localExp then return false end
	if now - State.LastSkillScan >= 2.5 then
		State.LastSkillScan = now; table.clear(State.SkillCache)
		local m = PG and PG:FindFirstChild("Main"); local sk = m and m:FindFirstChild("Skills")
		if sk then
			for _, d in ipairs(sk:GetDescendants()) do
				for _, k in ipairs(SkillKeys) do
					if d.Name == k or string.find(d.Name, "^" .. k .. " ") then
						local cd = d:FindFirstChild("Cooldown", true)
						if cd and cd:IsA("GuiObject") then State.SkillCache[k] = cd end
					end
				end
			end
		end
	end
	local cd = State.SkillCache[keyStr]
	if cd and cd.Parent and cd.Visible and cd.Size.Y.Scale > 0.08 then return false end
	return true
end

local function isSkillSmartReady(keyStr, dist, frozen, toolTag)
	if not isSkillReady(keyStr, toolTag) then return false end
	if not Config.SmartSkillSpam and not Config.SkillSmartAim then return true end
	local maxR = SkillRanges[keyStr] or 75
	if keyStr == "F" then return dist > 14 and dist <= maxR end
	if frozen then return dist <= maxR + 20 end
	return dist <= maxR
end

local function performNormalAttack(targetChar, forceToolType)
	if not isSafeTarget(targetChar, Players:GetPlayerFromCharacter(targetChar)) or (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick(); if now - State.LastAttack < 0.18 then return end
	State.LastAttack = now; markCombatThreat(targetChar, 12, false)
	local tool = equipSelectedWeapon(forceToolType)
	snapCharacterToTarget(targetChar)
	if tool then pcall(function() tool:Activate() end) end
	if Config.FruitM1ClickMouse then sendLeftClick() end
end

local function triggerBloxSkill(keyName, forceToolType, targetChar, fastSpam)
	if not State.Running or not isSafeTarget(targetChar, Players:GetPlayerFromCharacter(targetChar)) or (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return false end
	markCombatThreat(targetChar, 14, true)
	local keyStr = string.upper(tostring(keyName or "Z"))
	if keyStr == "M1" then
		local tr, lr = getRoot(targetChar), getRoot(LP and LP.Character)
		local d = (tr and lr) and (tr.Position - lr.Position).Magnitude or 20
		if Config.FruitOnlyCombo then return performFruitM1(targetChar, d) end
		performNormalAttack(targetChar, forceToolType); return true
	end
	local kc = SkillKeyCodes[keyStr]; if not kc then return false end
	local toolType = Config.FruitOnlyCombo and "Blox Fruit" or forceToolType
	local equipped = equipSelectedWeapon(toolType)
	if Config.FruitOnlyCombo and equipped and not matchWeaponTool(equipped, "Blox Fruit") then return false end
	local holdTime = fastSpam and 0.05 or ((Config.SkillHoldCharged and ChargedSkills[keyStr]) and 0.20 or 0.08)
	local cdSec = fastSpam and (ChargedSkills[keyStr] and 0.55 or 0.35) or 0.45
	State.SkillCooldownUntil["Blox Fruit_" .. keyStr] = tick() + cdSec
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

local function runPvPSkillSpam(targetChar, dist, frozen)
	if not Config.SkillSpam or not isSafeTarget(targetChar, Players:GetPlayerFromCharacter(targetChar)) then return false end
	local now = tick()
	if (now - State.LastSpam) < (tonumber(Config.SkillSpamInterval) or 0.13) then return false end
	State.LastSpam = now
	local order = frozen and { "V", "C", "X", "Z", "F" } or SkillPriorityOrder
	local fired = false
	if Config.SkillSpamBurstAll and not Config.SmartSkillSpam then
		for _, k in ipairs(order) do
			if isSkillReady(k, "Blox Fruit") then triggerBloxSkill(k, "Blox Fruit", targetChar, true); fired = true end
		end
	else
		for _, k in ipairs(order) do
			if isSkillSmartReady(k, dist, frozen, "Blox Fruit") then
				fired = triggerBloxSkill(k, "Blox Fruit", targetChar, true)
				if fired then State.Status = "SMART SPAM [" .. k .. "]"; break end
			end
		end
	end
	if not fired and Config.SkillSpamIncludeM1 and Config.AutoFruitM1 then
		if performFruitM1(targetChar, dist) then fired = true; State.Status = "FRUIT M1 SPAM" end
	end
	return fired
end

local function pickNextAutoSkill(dist, frozen)
	if Config.SkillMode == "Single Key" then
		local k = Config.SelectedSkillKey
		if isSkillSmartReady(k, dist, frozen, "Blox Fruit") then return k end
		return nil
	elseif Config.SkillMode == "Smart Priority" then
		for _, k in ipairs(SkillPriorityOrder) do if isSkillSmartReady(k, dist, frozen, "Blox Fruit") then return k end end
		return nil
	else
		for _ = 1, #SkillKeys do
			local cand = SkillKeys[State.SkillIdx]; State.SkillIdx = (State.SkillIdx % #SkillKeys) + 1
			if isSkillSmartReady(cand, dist, frozen, "Blox Fruit") then return cand end
		end
		return nil
	end
end

-- HAKI / V3 / V4
local function isInstinctActive()
	local char = LP and LP.Character; if not char then return false end
	if char:GetAttribute("Observation") == true or char:GetAttribute("Ken") == true then return true end
	local m = PG and PG:FindFirstChild("Main")
	if m and (m:FindFirstChild("ObservationActive") or (m:FindFirstChild("Dodge") and m.Dodge:IsA("GuiObject") and m.Dodge.Visible)) then return true end
	return false
end

local function applyHideInstinctUI()
	if not Config.HideInstinctUI then return end
	for _, cont in ipairs({ Lighting, Workspace.CurrentCamera }) do
		if cont then
			for _, eff in ipairs(cont:GetChildren()) do
				if eff:IsA("BlurEffect") or eff:IsA("ColorCorrectionEffect") then
					local n = string.lower(eff.Name)
					if string.find(n, "ken") or string.find(n, "obs") or string.find(n, "dodge") or string.find(n, "blur") then eff.Enabled = false end
				end
			end
		end
	end
end

local function findAwakeningTool(char)
	local function chk(cont)
		if not cont then return nil end
		for _, ch in ipairs(cont:GetChildren()) do
			if ch:IsA("Tool") then
				local n = string.lower(ch.Name)
				for _, kw in ipairs(AwakeningKeywords) do if string.find(n, kw, 1, true) then return ch end end
			end
		end
	end
	return chk(char) or chk(LP and LP:FindFirstChildOfClass("Backpack"))
end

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
	local t = findAwakeningTool(char)
	if t then
		pcall(function()
			local rf = t:FindFirstChildOfClass("RemoteFunction")
			if rf then rf:InvokeServer(true) end
			if t.Parent ~= char and hum then hum:EquipTool(t) end
			t:Activate()
		end)
	end
	pressKey(SkillKeyCodes.Y, 0.14)
end

local function stepHakiRaceAndPvP()
	local now = tick()
	if Config.HideInstinctUI then applyHideInstinctUI() end
	if now - State.LastHakiCheck < Config.HakiCheckInterval then return end
	State.LastHakiCheck = now
	if now < State.DeadLockUntil then return end
	local char, hum = LP and LP.Character, getHum(LP and LP.Character)
	if not char or not hum or hum.Health <= 0 then return end
	local commF, commE = getCommF(), getCommE()
	if Config.AutoEnablePvP and not State.InPvP and not State.InSafeZone and (now - State.LastPvPTry >= 2.5) then
		State.LastPvPTry = now; tryEnablePvP()
	end
	if Config.AutoBusoHaki and not char:FindFirstChild("HasBuso") and (now - State.LastBusoTry >= 3.0) then
		State.LastBusoTry = now; if commF then pcall(function() commF:InvokeServer("Buso") end) end
	end
	local kenActive = isInstinctActive()
	if Config.SmartKenTrick then
		local wantKen = now < State.KenUntil
		if wantKen and not kenActive and commE then pcall(function() commE:FireServer("Ken", true) end)
		elseif not wantKen and kenActive and commE then pcall(function() commE:FireServer("Ken", false) end) end
	elseif Config.AutoInstinct and not kenActive and (now - State.LastKenTry >= 2.5) then
		State.LastKenTry = now; if commE then pcall(function() commE:FireServer("Ken", true) end) end
	end
	if Config.AutoRaceV3 and (now - State.LastV3 >= 3.0) then
		State.LastV3 = now; if commE then pcall(function() commE:FireServer("ActivateAbility") end) end
	end
	if Config.AutoRaceV4 and (now - State.LastV4 >= 0.45) and isRaceV4Ready(char) then
		State.LastV4 = now; activateRaceV4(char, hum)
	end
end

-- TARGET LIST, HIGHLIGHT & ESP
local function getNearbyTargets()
	local now = tick()
	if now - State.LastTargetCache < 0.10 and #State.CachedTargets > 0 then return State.CachedTargets end
	State.LastTargetCache = now
	if (Config.PauseInSafeZone and State.InSafeZone) or now < State.DeadLockUntil then State.CachedTargets = {}; return State.CachedTargets end
	local lc, lr = LP and LP.Character, getRoot(LP and LP.Character)
	if not lc or not lr or not isAlive(lc) then State.CachedTargets = {}; return State.CachedTargets end
	for m, exp in pairs(State.ThreatMap) do
		local mPlr = Players:GetPlayerFromCharacter(m)
		if not isSafeTarget(m, mPlr) or now > exp then State.ThreatMap[m] = nil end
	end
	if State.ActiveRival then
		local rPlr = Players:GetPlayerFromCharacter(State.ActiveRival)
		if not isSafeTarget(State.ActiveRival, rPlr) or now > State.RivalUntil then
			if State.ActiveRival.Parent and getHum(State.ActiveRival) and getHum(State.ActiveRival).Health <= 0 then
				State.Kills = State.Kills + 1
				WindUI:Notify({ Title = "Target Eliminated!", Content = "Kills: " .. State.Kills, Duration = 2 })
			end
			State.ActiveRival = nil
		end
	end
	local list = {}
	local function consider(model, plr)
		if not model or model == lc or not model:IsA("Model") or not isSafeTarget(model, plr) then return end
		local r, h = getRoot(model), getHum(model)
		if not r or not h then return end
		local d = (r.Position - lr.Position).Magnitude
		local isRival = Config.SmartRivalLock and (model == State.ActiveRival)
		local isThreat = Config.SmartRivalLock and ((State.ThreatMap[model] or 0) > now)
		if d <= ((isRival or isThreat) and (Config.AttackRange * 1.45) or Config.AttackRange * 1.25) then
			table.insert(list, { model = model, root = r, hum = h, dist = d, isPlayer = (plr ~= nil), isRival = isRival, isThreat = isThreat, frozen = isTargetStunnedOrFrozen(model) })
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
		if Config.SmartRivalLock and a.isThreat ~= b.isThreat then return a.isThreat end
		if Config.PrioritizePlayers and a.isPlayer ~= b.isPlayer then return a.isPlayer end
		if Config.AutoPunishFrozen and a.frozen ~= b.frozen then return a.frozen end
		if Config.TargetPriority == "LowestHP" then return a.hum.Health < b.hum.Health end
		return a.dist < b.dist
	end)
	State.CachedTargets = list
	return list
end

local function updateTargetHighlight(targetModel, isRival)
	if not Config.TargetHighlight or not targetModel or not isSafeTarget(targetModel, Players:GetPlayerFromCharacter(targetModel)) then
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

local function removeESP(model) local gui = State.ESPObjects[model]; if gui then pcall(function() gui:Destroy() end) end; State.ESPObjects[model] = nil end
local function createESP(model, root, isPlayer)
	local gui = Instance.new("BillboardGui"); gui.Name = "TefeciBF_ESP"; gui.Size = UDim2.fromOffset(145, 26); gui.StudsOffset = Vector3.new(0, 3.2, 0)
	gui.MaxDistance = 0; gui.AlwaysOnTop = true; gui.LightInfluence = 0; gui.Adornee = root; gui.Parent = (type(gethui) == "function" and gethui()) or CoreGui
	local lbl = Instance.new("TextLabel"); lbl.Name = "InfoLabel"; lbl.Size = UDim2.new(1, 0, 0, 15); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.TextStrokeTransparency = 0.5; lbl.Text = model.Name; lbl.Parent = gui
	local back = Instance.new("Frame"); back.Name = "HealthBack"; back.Position = UDim2.new(0.15, 0, 0, 17); back.Size = UDim2.new(0.7, 0, 0, 3); back.BackgroundColor3 = Color3.fromRGB(30, 30, 30); back.BorderSizePixel = 0; back.Parent = gui
	local fill = Instance.new("Frame"); fill.Name = "HealthFill"; fill.Size = UDim2.fromScale(1, 1); fill.BackgroundColor3 = isPlayer and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(75, 225, 125); fill.BorderSizePixel = 0; fill.Parent = back
	State.ESPObjects[model] = gui; return gui
end

local function updateESP()
	if not State.Running then return end
	if not Config.PlayerESP and not Config.EnemyESP and not Config.NpcESP then for m in pairs(State.ESPObjects) do removeESP(m) end; return end
	local lr = getRoot(LP and LP.Character); if not lr then return end; local seen = {}
	if Config.PlayerESP then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and plr.Character and isAlive(plr.Character) then
				local isAlly = isAllyOrTeammate(plr)
				if Config.ESPShowAllies or not isAlly then
					local r, h = getRoot(plr.Character), getHum(plr.Character)
					if r and h then
						seen[plr.Character] = true; local gui = State.ESPObjects[plr.Character] or createESP(plr.Character, r, true)
						local pvpOff = not isPlayerPvPEnabled(plr, plr.Character)
						local tag = (isAlly and " [ALLY]" or "") .. (pvpOff and " [PvP OFF]" or "") .. (plr.Character == State.ActiveRival and " [RIVAL]" or "")
						gui.Adornee = r; gui.InfoLabel.TextColor3 = isAlly and Color3.fromRGB(110, 255, 160) or (pvpOff and Color3.fromRGB(180, 180, 180) or Color3.fromRGB(255, 110, 110))
						gui.InfoLabel.Text = string.format("%s • %.0fm%s", plr.DisplayName, (r.Position - lr.Position).Magnitude, tag)
						gui.HealthBack.Visible = true; gui.HealthBack.HealthFill.Size = UDim2.fromScale(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 1)
					end
				end
			end
		end
	end
	for m in pairs(State.ESPObjects) do if not seen[m] or not m.Parent then removeESP(m) end end
end

-- CONFIG SAVE / LOAD / DELETE
local function unpackDropVal(v) if type(v) == "table" then return tostring(v[1] or v.Title or v.Name or "") end; return tostring(v or "") end
local function sanitizeName(s) return string.gsub(string.gsub(unpackDropVal(s), "[^%w_%-]", ""), "^%s*(.-)%s*$", "%1") end
local function ensureCfgFolder() if type(makefolder) == "function" then pcall(function() if type(isfolder) ~= "function" or not isfolder(State.CfgFolder) then makefolder(State.CfgFolder) end end) end end
local function scanConfigs()
	ensureCfgFolder(); local list, seen = {}, {}
	if type(listfiles) == "function" then
		local ok, f = pcall(function() return listfiles(State.CfgFolder) end)
		if ok and type(f) == "table" then for _, p in ipairs(f) do local fn = string.match(tostring(p), "([^/\\]+)%.json$"); if fn and not seen[fn] then seen[fn] = true; table.insert(list, fn) end end end
	end
	for n in pairs(State.CfgMemory) do if not seen[n] then seen[n] = true; table.insert(list, n) end end
	table.sort(list); State.CfgList = list
	if #list > 0 and (State.SelectedCfg == "" or not table.find(list, State.SelectedCfg)) then State.SelectedCfg = list[1] end
	if Controls.SavedConfig then pcall(function() if Controls.SavedConfig.Refresh then Controls.SavedConfig:Refresh(#list > 0 and list or { "None" }) end end) end
	return list
end
local function generateAutoCfgName() scanConfigs(); local p, i = "PvP_" .. string.gsub(Config.WeaponType, "%s+", "") .. "_", 1; while table.find(State.CfgList, p .. i) do i = i + 1 end; return p .. i end
local function saveConfigNamed(rawName)
	ensureCfgFolder(); Config.ComboData = HttpService:JSONEncode(State.ComboSteps)
	local name = sanitizeName(rawName); if name == "" or name == "None" then name = sanitizeName(State.SelectedCfg) end; if name == "" or name == "None" then name = generateAutoCfgName() end
	local js = HttpService:JSONEncode(Config); State.CfgMemory[name] = js
	if type(writefile) == "function" then pcall(function() writefile(State.CfgFolder .. "/" .. name .. ".json", js); writefile(State.CfgLastFile, name) end) end
	State.SelectedCfg = name; scanConfigs(); return name
end
local function scheduleAutoSave()
	if not State.Running or not Config.AutoSaveConfig or State.IsLoading then return end
	State.AutoSaveToken = State.AutoSaveToken + 1; local tok = State.AutoSaveToken
	task.delay(0.8, function() if State.Running and Config.AutoSaveConfig and tok == State.AutoSaveToken then saveConfigNamed(State.SelectedCfg) end end)
end
local function loadConfigNamed(rawName)
	local name = sanitizeName(rawName); if name == "" or name == "None" then name = sanitizeName(State.SelectedCfg) end; if name == "" or name == "None" then return nil end
	local raw = State.CfgMemory[name]
	if not raw and type(readfile) == "function" and type(isfile) == "function" and isfile(State.CfgFolder .. "/" .. name .. ".json") then local ok, t = pcall(readfile, State.CfgFolder .. "/" .. name .. ".json"); if ok then raw = t end end
	if not raw then return nil end
	local okJ, dec = pcall(function() return HttpService:JSONDecode(raw) end); if not okJ or type(dec) ~= "table" then return nil end
	State.IsLoading = true
	for k, v in pairs(dec) do if Config[k] ~= nil and type(Config[k]) == type(v) then Config[k] = v; if Controls[k] then pcall(function() if Controls[k].Set then Controls[k]:Set(v) elseif Controls[k].Select then Controls[k]:Select(v) end end) end end end
	local okC, steps = pcall(function() return HttpService:JSONDecode(Config.ComboData) end); if okC and type(steps) == "table" and #steps > 0 then State.ComboSteps = steps; refreshComboDisplay() end
	State.IsLoading = false; State.SelectedCfg = name; applyAdvancedLagOptimizer(Config.LagOptimization); updateESP(); return name
end
local function deleteConfigNamed(rawName)
	local name = sanitizeName(rawName); if name == "" or name == "None" then name = sanitizeName(State.SelectedCfg) end; if name == "" or name == "None" then return false end
	State.CfgMemory[name] = nil; if type(delfile) == "function" and type(isfile) == "function" and isfile(State.CfgFolder .. "/" .. name .. ".json") then pcall(delfile, State.CfgFolder .. "/" .. name .. ".json") end
	if State.SelectedCfg == name then State.SelectedCfg = "" end; scanConfigs(); return true
end

-- WINDUI FULL
local function uiSafe(fn) local ok, res = pcall(fn); return ok and res or nil end
local Window = WindUI:CreateWindow({ Title = "TEFECİ HUB • V7.5 ALLY-SAFE", Icon = "sword", Author = "Crew/Ally Safe • Air Jump • Smart Dash • Auto Fruit M1", Folder = "TefeciHub_BF", Size = UDim2.fromOffset(540, 390), Theme = "Dark" })
local TabCombat = Window:Tab({ Title = "Combat", Icon = "swords" })
local TabMove   = Window:Tab({ Title = "Air Jump & Dash", Icon = "wind" })
local TabCombo  = Window:Tab({ Title = "Fruit Combo", Icon = "layers" })
local TabSkills = Window:Tab({ Title = "Aim & ESP", Icon = "crosshair" })
local TabHaki   = Window:Tab({ Title = "Haki & V4", Icon = "shield" })
local TabSafe   = Window:Tab({ Title = "Safe & Ally", Icon = "zap" })
local TabSystem = Window:Tab({ Title = "System", Icon = "settings" })

local StatusPara = uiSafe(function() return TabCombat:Paragraph({ Title = "Combat Status", Desc = "STANDBY • PvP: OFF • Kills: 0" }) end)
local HakiPara   = uiSafe(function() return TabHaki:Paragraph({ Title = "Haki & Race Status", Desc = "Buso: OFF | V3: OFF | V4: OFF" }) end)
Controls.ComboPreview = uiSafe(function() return TabCombo:Paragraph({ Title = "Active Smart Combo", Desc = "" }) end)

uiSafe(function() TabCombat:Button({ Title = "⚡ Force Enable PvP Now", Callback = function() tryEnablePvP(); WindUI:Notify({ Title = "PvP", Content = "EnablePvp sent!", Duration = 2 }) end }) end)
Controls.AutoEnablePvP = uiSafe(function() return TabCombat:Toggle({ Title = "Auto Enable PvP (Fix)", Value = Config.AutoEnablePvP, Callback = function(v) Config.AutoEnablePvP = v; if v then tryEnablePvP() end; scheduleAutoSave() end }) end)
Controls.AutoFruitM1 = uiSafe(function() return TabCombat:Toggle({ Title = "Auto Fruit M1 (Dough/Kitsune/Buddha)", Value = Config.AutoFruitM1, Callback = function(v) Config.AutoFruitM1 = v; scheduleAutoSave() end }) end)
Controls.FruitM1Range = uiSafe(function() return TabCombat:Slider({ Title = "Fruit M1 Range", Value = { Min = 15, Max = 80, Default = Config.FruitM1Range }, Step = 2, Callback = function(v) Config.FruitM1Range = v; scheduleAutoSave() end }) end)
Controls.FruitM1Interval = uiSafe(function() return TabCombat:Slider({ Title = "Fruit M1 Speed (s)", Value = { Min = 0.08, Max = 0.50, Default = Config.FruitM1Interval }, Step = 0.02, Callback = function(v) Config.FruitM1Interval = v; scheduleAutoSave() end }) end)
Controls.FruitM1ClickMouse = uiSafe(function() return TabCombat:Toggle({ Title = "Fruit M1 Virtual Mouse Click", Value = Config.FruitM1ClickMouse, Callback = function(v) Config.FruitM1ClickMouse = v; scheduleAutoSave() end }) end)
Controls.SkillSpam = uiSafe(function() return TabCombat:Toggle({ Title = "Smart Fruit Spam", Value = Config.SkillSpam, Callback = function(v) Config.SkillSpam = v; scheduleAutoSave() end }) end)
Controls.SmartSkillSpam = uiSafe(function() return TabCombat:Toggle({ Title = "Smart Range/Stun Filter", Value = Config.SmartSkillSpam, Callback = function(v) Config.SmartSkillSpam = v; scheduleAutoSave() end }) end)
Controls.SkillSpamBurstAll = uiSafe(function() return TabCombat:Toggle({ Title = "Burst All Ready Keys (No Filter)", Value = Config.SkillSpamBurstAll, Callback = function(v) Config.SkillSpamBurstAll = v; scheduleAutoSave() end }) end)
Controls.SkillSpamIncludeM1 = uiSafe(function() return TabCombat:Toggle({ Title = "Include Fruit M1 In Spam", Value = Config.SkillSpamIncludeM1, Callback = function(v) Config.SkillSpamIncludeM1 = v; scheduleAutoSave() end }) end)
Controls.SkillSpamInterval = uiSafe(function() return TabCombat:Slider({ Title = "Skill Spam Interval (s)", Value = { Min = 0.04, Max = 0.60, Default = Config.SkillSpamInterval }, Step = 0.02, Callback = function(v) Config.SkillSpamInterval = v; scheduleAutoSave() end }) end)
Controls.SmartRivalLock = uiSafe(function() return TabCombat:Toggle({ Title = "Ultra Smart Rival Lock", Value = Config.SmartRivalLock, Callback = function(v) Config.SmartRivalLock = v; if not v then State.ActiveRival = nil end; scheduleAutoSave() end }) end)
Controls.AttackRange = uiSafe(function() return TabCombat:Slider({ Title = "PvP Lock Range", Value = { Min = 20, Max = 220, Default = Config.AttackRange }, Step = 5, Callback = function(v) Config.AttackRange = v; scheduleAutoSave() end }) end)

Controls.AutoMultiJump = uiSafe(function() return TabMove:Toggle({ Title = "Smart Air Jump + Geppo", Value = Config.AutoMultiJump, Callback = function(v) Config.AutoMultiJump = v; scheduleAutoSave() end }) end)
Controls.AirHeightMatch = uiSafe(function() return TabMove:Toggle({ Title = "Auto Climb When Enemy Flies", Value = Config.AirHeightMatch, Callback = function(v) Config.AirHeightMatch = v; scheduleAutoSave() end }) end)
Controls.AirFloatAssist = uiSafe(function() return TabMove:Toggle({ Title = "Air Float / Hover Assist", Value = Config.AirFloatAssist, Callback = function(v) Config.AirFloatAssist = v; scheduleAutoSave() end }) end)
Controls.AutoSmartDash = uiSafe(function() return TabMove:Toggle({ Title = "Smart Auto Dash (Q + Strafe)", Value = Config.AutoSmartDash, Callback = function(v) Config.AutoSmartDash = v; scheduleAutoSave() end }) end)
Controls.DashGapClose = uiSafe(function() return TabMove:Toggle({ Title = "Dash Gap-Close To Target", Value = Config.DashGapClose, Callback = function(v) Config.DashGapClose = v; scheduleAutoSave() end }) end)
Controls.DashEvadeOnHit = uiSafe(function() return TabMove:Toggle({ Title = "Dash Evade When Hit", Value = Config.DashEvadeOnHit, Callback = function(v) Config.DashEvadeOnHit = v; scheduleAutoSave() end }) end)
Controls.AutoFlashStepBehind = uiSafe(function() return TabMove:Toggle({ Title = "Auto Flash Step Behind (R)", Value = Config.AutoFlashStepBehind, Callback = function(v) Config.AutoFlashStepBehind = v; scheduleAutoSave() end }) end)

Controls.AutoCombo = uiSafe(function() return TabCombo:Toggle({ Title = "Enable Smart Auto Combo", Value = Config.AutoCombo, Callback = function(v) Config.AutoCombo = v; State.ComboStepIdx = 1; scheduleAutoSave() end }) end)
Controls.FruitOnlyCombo = uiSafe(function() return TabCombo:Toggle({ Title = "Strict Fruit-Only Lock", Value = Config.FruitOnlyCombo, Callback = function(v) Config.FruitOnlyCombo = v; generateBestComboForLoadout(); scheduleAutoSave() end }) end)
Controls.SmartFruitMatch = uiSafe(function() return TabCombo:Toggle({ Title = "Smart Fruit Match (Dough/Ice/etc.)", Value = Config.SmartFruitMatch, Callback = function(v) Config.SmartFruitMatch = v; generateBestComboForLoadout(); scheduleAutoSave() end }) end)
uiSafe(function() TabCombo:Button({ Title = "Rebuild Combo For Equipped Fruit", Callback = function() local ld = generateBestComboForLoadout(); WindUI:Notify({ Title = "Combo", Content = ld, Duration = 2.5 }) end }) end)

Controls.InstantCamSnap = uiSafe(function() return TabSkills:Toggle({ Title = "Instant Aim Lock (0ms Snap)", Value = Config.InstantCamSnap, Callback = function(v) Config.InstantCamSnap = v; scheduleAutoSave() end }) end)
Controls.DynamicCamLock = uiSafe(function() return TabSkills:Toggle({ Title = "Dynamic Camera Lock", Value = Config.DynamicCamLock, Callback = function(v) Config.DynamicCamLock = v; scheduleAutoSave() end }) end)
Controls.SilentAim = uiSafe(function() return TabSkills:Toggle({ Title = "360° Silent Aim (Mouse Hook)", Value = Config.SilentAim, Callback = function(v) Config.SilentAim = v; if v then setupSilentMouseHook() end; scheduleAutoSave() end }) end)
Controls.TargetHighlight = uiSafe(function() return TabSkills:Toggle({ Title = "Target Highlight", Value = Config.TargetHighlight, Callback = function(v) Config.TargetHighlight = v; if not v then updateTargetHighlight(nil) end; scheduleAutoSave() end }) end)
Controls.PlayerESP = uiSafe(function() return TabSkills:Toggle({ Title = "Player ESP", Value = Config.PlayerESP, Callback = function(v) Config.PlayerESP = v; updateESP(); scheduleAutoSave() end }) end)
Controls.ESPShowAllies = uiSafe(function() return TabSkills:Toggle({ Title = "Show Allies in ESP", Value = Config.ESPShowAllies, Callback = function(v) Config.ESPShowAllies = v; updateESP(); scheduleAutoSave() end }) end)

Controls.AutoBusoHaki = uiSafe(function() return TabHaki:Toggle({ Title = "Auto Buso Haki", Value = Config.AutoBusoHaki, Callback = function(v) Config.AutoBusoHaki = v; scheduleAutoSave() end }) end)
Controls.AutoInstinct = uiSafe(function() return TabHaki:Toggle({ Title = "Auto Instinct", Value = Config.AutoInstinct, Callback = function(v) Config.AutoInstinct = v; scheduleAutoSave() end }) end)
Controls.AutoRaceV3 = uiSafe(function() return TabHaki:Toggle({ Title = "Auto Race V3", Value = Config.AutoRaceV3, Callback = function(v) Config.AutoRaceV3 = v; scheduleAutoSave() end }) end)
Controls.AutoRaceV4 = uiSafe(function() return TabHaki:Toggle({ Title = "Auto Race V4", Value = Config.AutoRaceV4, Callback = function(v) Config.AutoRaceV4 = v; scheduleAutoSave() end }) end)

Controls.SkipAllies = uiSafe(function() return TabSafe:Toggle({ Title = "Skip Allies (Team/Allies GUI)", Value = Config.SkipAllies, Callback = function(v) Config.SkipAllies = v; table.clear(State.AllyCache); scheduleAutoSave() end }) end)
Controls.SkipCrew = uiSafe(function() return TabSafe:Toggle({ Title = "Skip Crew Members", Value = Config.SkipCrew, Callback = function(v) Config.SkipCrew = v; table.clear(State.AllyCache); scheduleAutoSave() end }) end)
Controls.SkipFriends = uiSafe(function() return TabSafe:Toggle({ Title = "Skip Friends", Value = Config.SkipFriends, Callback = function(v) Config.SkipFriends = v; table.clear(State.AllyCache); scheduleAutoSave() end }) end)
Controls.SkipSafeZoneTargets = uiSafe(function() return TabSafe:Toggle({ Title = "Skip SafeZone Targets", Value = Config.SkipSafeZoneTargets, Callback = function(v) Config.SkipSafeZoneTargets = v; scheduleAutoSave() end }) end)
Controls.SkipPvPOffTargets = uiSafe(function() return TabSafe:Toggle({ Title = "Skip PvP OFF", Value = Config.SkipPvPOffTargets, Callback = function(v) Config.SkipPvPOffTargets = v; scheduleAutoSave() end }) end)
Controls.PauseInSafeZone = uiSafe(function() return TabSafe:Toggle({ Title = "Pause In SafeZone", Value = Config.PauseInSafeZone, Callback = function(v) Config.PauseInSafeZone = v; scheduleAutoSave() end }) end)
Controls.AntiAFK = uiSafe(function() return TabSafe:Toggle({ Title = "Anti-AFK", Value = Config.AntiAFK, Callback = function(v) Config.AntiAFK = v; scheduleAutoSave() end }) end)

Controls.LagOptimization = uiSafe(function() return TabSystem:Toggle({ Title = "Ultra FPS Optimizer", Value = Config.LagOptimization, Callback = function(v) Config.LagOptimization = v; applyAdvancedLagOptimizer(v); scheduleAutoSave() end }) end)
Controls.StripAccessoriesOnLag = uiSafe(function() return TabSystem:Toggle({ Title = "Strip Enemy Accessories", Value = Config.StripAccessoriesOnLag, Callback = function(v) Config.StripAccessoriesOnLag = v; scheduleAutoSave() end }) end)
scanConfigs()
Controls.SavedConfig = uiSafe(function() return TabSystem:Dropdown({ Title = "Saved Configs", Values = #State.CfgList > 0 and State.CfgList or { "None" }, Value = State.CfgList[1] or "None", Callback = function(v) local s = sanitizeName(v); if s ~= "" and s ~= "None" then State.SelectedCfg = s end end }) end)
uiSafe(function() TabSystem:Button({ Title = "Save Config", Callback = function() local nm = saveConfigNamed(State.SelectedCfg); if nm then WindUI:Notify({ Title = "Config", Content = "Saved: " .. nm, Duration = 2 }) end end }) end)
uiSafe(function() TabSystem:Button({ Title = "Load Config", Callback = function() local nm = loadConfigNamed(State.SelectedCfg); WindUI:Notify({ Title = "Config", Content = nm and ("Loaded: " .. nm) or "Not found!", Duration = 2 }) end }) end)

local function unloadHub()
	if Config.AutoSaveConfig then saveConfigNamed(State.SelectedCfg) end
	State.Running = false
	pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end)
	updateTargetHighlight(nil)
	for _, c in ipairs(State.Conns) do pcall(function() c:Disconnect() end) end; State.Conns = {}
	for _, th in ipairs(State.Threads) do if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end end; State.Threads = {}
	for m in pairs(State.ESPObjects) do removeESP(m) end
	pcall(function() Window:Destroy() end)
	if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub
uiSafe(function() TabSystem:Button({ Title = "Unload Hub", Callback = unloadHub }) end)

-- STARTUP
applyAdvancedLagOptimizer(Config.LagOptimization); hookSafeZoneFolder(); hookSafeZoneNotifications()
setupSilentMouseHook(); setupDynamicCamLock()
if Config.AutoLoadConfig and type(readfile) == "function" and type(isfile) == "function" and isfile(State.CfgLastFile) then
	local okL, last = pcall(readfile, State.CfgLastFile); if okL and type(last) == "string" then loadConfigNamed(last) end
end
if Config.AutoGenComboOnLoad or #State.ComboSteps == 0 then generateBestComboForLoadout() end

local frames, lastTick = 0, os.clock()
addConn(RunService.RenderStepped:Connect(function()
	if not State.Running then return end
	frames = frames + 1; local now = os.clock()
	if now - lastTick >= 1 then State.Fps = math.floor(frames / (now - lastTick) + 0.5); frames = 0; lastTick = now end
end))

spawnLoop(function()
	while State.Running do
		updatePlayerZoneAndPvPState()
		stepHakiRaceAndPvP()
		local lc, hum, lr = LP and LP.Character, getHum(LP and LP.Character), getRoot(LP and LP.Character)
		if lc and hum and lr and hum.Health > 0 and not hum.Sit and tick() >= State.DeadLockUntil then
			if Config.PauseInSafeZone and State.InSafeZone then
				updateTargetHighlight(nil); State.CurrentTarget = nil; State.Status = "SAFE ZONE"
			else
				local targets = getNearbyTargets()
				local top = targets[1]
				State.NearbyEnemyCount = #targets
				if top and isSafeTarget(top.model, Players:GetPlayerFromCharacter(top.model)) then
					local target = top.model
					State.CurrentTarget = target
					State.TargetName = target.Name
					State.TargetDist = math.floor(top.dist)
					State.TargetHP = math.floor(top.hum.Health)
					State.TargetFrozen = top.frozen
					updateTargetHighlight(target, target == State.ActiveRival)

					if Config.AutoFlashStepBehind or (Config.AutoPunishFrozen and top.frozen) then doFlashStepBehind(target) end
					if Config.AutoMultiJump then
						local yDiff = top.root and (top.root.Position.Y - lr.Position.Y) or 0
						if Config.AirHeightMatch and yDiff > 5 then doSmartJump(target, true)
						elseif #targets >= 2 or (top.dist < 24 and hum.FloorMaterial == Enum.Material.Air) then doSmartJump(target, false) end
					end
					if Config.AutoSmartDash then
						local hpPct = (hum.Health / math.max(hum.MaxHealth, 1)) * 100
						if hpPct <= Config.DashHealthThreshold then doSmartGameDash("LOW HP", target)
						elseif #targets >= 3 then doSmartGameDash("MULTI", target)
						elseif Config.DashGapClose and top.dist > 22 and top.dist <= 75 then doSmartGameDash("GAP CLOSE", target)
						elseif top.dist < 18 and not top.frozen then doSmartGameDash("STRAFE", target) end
					end

					local didFruitM1 = false
					if Config.AutoFruitM1 and top.dist <= (tonumber(Config.FruitM1Range) or 42) then
						didFruitM1 = performFruitM1(target, top.dist)
					end

					local isPvPTarget = top.isPlayer == true
					local didSpam = (isPvPTarget and (State.InPvP or Config.AutoEnablePvP)) and runPvPSkillSpam(target, top.dist, top.frozen) or false
					if (not didSpam) and Config.AutoCombo and #State.ComboSteps > 0 and tick() >= State.NextComboAt then
						local step = State.ComboSteps[State.ComboStepIdx]
						State.ComboStepIdx = (State.ComboStepIdx % #State.ComboSteps) + 1
						local stepTool = Config.FruitOnlyCombo and "Blox Fruit" or step.Tool
						if step and top.dist <= (step.MaxDist or 95) and isSkillReady(step.Key, stepTool) then
							triggerBloxSkill(step.Key, stepTool, target, false)
							State.NextComboAt = tick() + (tonumber(step.Delay) or 0.34)
							State.Status = "COMBO [" .. step.Key .. "]"
						else
							State.NextComboAt = tick() + 0.08
						end
					elseif not didSpam and didFruitM1 then
						State.Status = "AUTO FRUIT M1 [" .. tostring(State.DetectedFruit or "Fruit") .. "]"
					end
				else
					State.CurrentTarget = nil; State.TargetName = "None"; State.TargetDist = 0; State.TargetHP = 0; State.Status = "STANDBY"
					updateTargetHighlight(nil)
				end
			end
		end
		task.wait(0.05)
	end
end)

spawnLoop(function() while State.Running do if Config.PlayerESP then pcall(updateESP) end; task.wait(0.65) end end)
spawnLoop(function()
	while State.Running do
		task.wait(0.8); if not State.Running then break end
		local c = LP and LP.Character
		local buso = c and c:FindFirstChild("HasBuso") ~= nil
		local v4 = c and (c:FindFirstChild("RaceTransformed") ~= nil or c:GetAttribute("RaceTransformed") == true)
		if StatusPara then
			pcall(function() StatusPara:SetDesc(string.format("%s | PvP: %s | Safe: %s | FPS: %d\nTarget: %s (%dm) | HP: %d | Kills: %d",
				State.Status, State.InPvP and "ON" or "OFF", State.InSafeZone and "YES" or "NO", State.Fps,
				State.TargetName, State.TargetDist, State.TargetHP, State.Kills)) end)
		end
		if HakiPara then
			pcall(function() HakiPara:SetDesc(string.format("Buso: %s | V4: %s | Fruit: %s | M1: %d",
				buso and "ACTIVE" or "OFF", v4 and "TRANSFORMED" or (Config.AutoRaceV4 and "AUTO" or "OFF"),
				tostring(State.DetectedFruit or "None"), State.FruitM1Count)) end)
		end
	end
end)
