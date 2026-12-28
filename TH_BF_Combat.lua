-- TEFECİ HUB • BLOX FRUITS (MOBILE TOUCH FIX • NO BUTTON LOCK • AI v2 • SURVIVAL • 0-ERROR)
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
-- Never fabricate exploit-only APIs: fake hooks can recurse or silently report success.
local function hasHookApi()
	return type(env.hookmetamethod) == "function"
		and type(env.newcclosure) == "function"
		and type(env.checkcaller) == "function"
		and type(env.getnamecallmethod) == "function"
end

local function httpGetSafe(url)
	local ok, res = pcall(function() return game:HttpGet(url) end)
	if ok and type(res) == "string" and #res > 100 then return res end
	local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (syn and syn.request)
	if req then local okR, r = pcall(req, { Url = url, Method = "GET" }); if okR and r and type(r.Body) == "string" and #r.Body > 100 then return r.Body end end
	return nil
end

local WindUI = nil
for _, url in ipairs({ "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua", "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua" }) do
	local src = httpGetSafe(url)
	if src then local fn = loadstring(src); if fn then local okU, lib = pcall(fn); if okU and type(lib) == "table" then WindUI = lib; break end end end
end
if not WindUI then warn("[TefeciHub] WindUI failed to load!"); return end

-- 14+ LANGUAGES • LIPIS FLAG-ICONS API (https://flagicons.lipis.dev/flags/4x3/{code}.svg)
local Languages = {
	{ Code = "en", Flag = "🇺🇸", Lipis = "us", Name = "English" }, { Code = "tr", Flag = "🇹🇷", Lipis = "tr", Name = "Türkçe" },
	{ Code = "es", Flag = "🇪🇸", Lipis = "es", Name = "Español" }, { Code = "pt", Flag = "🇧🇷", Lipis = "br", Name = "Português" },
	{ Code = "fr", Flag = "🇫🇷", Lipis = "fr", Name = "Français" }, { Code = "de", Flag = "🇩🇪", Lipis = "de", Name = "Deutsch" },
	{ Code = "ru", Flag = "🇷🇺", Lipis = "ru", Name = "Русский" }, { Code = "ar", Flag = "🇸🇦", Lipis = "sa", Name = "العربية" },
	{ Code = "id", Flag = "🇮🇩", Lipis = "id", Name = "Bahasa Indonesia" }, { Code = "vi", Flag = "🇻🇳", Lipis = "vn", Name = "Tiếng Việt" },
	{ Code = "th", Flag = "🇹🇭", Lipis = "th", Name = "ไทย" }, { Code = "ja", Flag = "🇯🇵", Lipis = "jp", Name = "日本語" },
	{ Code = "ko", Flag = "🇰🇷", Lipis = "kr", Name = "한국어" }, { Code = "zh", Flag = "🇨🇳", Lipis = "cn", Name = "中文" },
}
local SafeZoneKeywords = {
	"safe zone", "safezone", "güvenli", "guvenli", "saldırılamaz", "saldirilamaz", "zona segura", "no puedes atacar",
	"zone sûre", "zone sure", "sichere zone", "безопасная зона", "منطقة آمنة", "zona aman", "vùng an toàn", "เขตปลอดภัย", "セーフゾーン", "안전 지대", "安全区", "安全區",
}
local AwakeningKeywords = {
	"awakening", "awaken", "uyanış", "uyanis", "uyan", "despertar", "éveil", "eveil", "erwachen",
	"пробуждение", "إيقاظ", "kebangkitan", "thức tỉnh", "ปลุกพลัง", "覚醒", "각성", "觉醒", "覺醒",
}
local V3Keywords = {
	"last resort", "son tesis", "agility", "water body", "heavenly blood", "energy core", "ancient powers", "primordial",
}

local function detectSystemLocale()
	local loc = "en-us"; pcall(function() loc = string.lower(LocalizationService.RobloxLocaleId or "en-us") end)
	local short = string.match(loc, "^(%a+)") or "en"
	for _, l in ipairs(Languages) do if l.Code == short then return l.Flag .. " " .. l.Name .. " (" .. l.Code .. ")" end end
	return "🇺🇸 English (en)"
end
local LangOptions = { "Auto (" .. detectSystemLocale() .. ")" }
for _, l in ipairs(Languages) do table.insert(LangOptions, string.format("%s %s (%s)", l.Flag, l.Name, l.Code)) end

-- SKILL-ONLY COMBOS (NO M1)
local FruitOpeners = {
	ice = { { "V", 0.34 }, { "C", 0.28 }, { "Z", 0.24 } }, dough = { { "V", 0.34 }, { "X", 0.28 }, { "C", 0.26 } },
	kitsune = { { "C", 0.26 }, { "X", 0.26 }, { "Z", 0.24 } }, portal = { { "Z", 0.28 }, { "X", 0.24 } },
	rumble = { { "X", 0.30 }, { "V", 0.34 }, { "C", 0.26 }, { "Z", 0.24 } }, leopard = { { "Z", 0.25 }, { "X", 0.25 }, { "C", 0.25 } },
	["t-rex"] = { { "Z", 0.26 }, { "C", 0.28 }, { "X", 0.25 } }, light = { { "V", 0.32 }, { "X", 0.26 }, { "C", 0.25 }, { "Z", 0.24 } },
	magma = { { "V", 0.32 }, { "Z", 0.26 }, { "C", 0.26 } }, venom = { { "C", 0.28 }, { "X", 0.26 }, { "Z", 0.24 } },
	spirit = { { "V", 0.32 }, { "C", 0.28 }, { "X", 0.25 } }, control = { { "Z", 0.25 }, { "C", 0.28 }, { "X", 0.26 } },
	dragon = { { "Z", 0.28 }, { "X", 0.30 }, { "C", 0.32 } }, buddha = { { "Z", 0.28 } },
	yeti = { { "Z", 0.26 }, { "X", 0.26 }, { "C", 0.28 } }, gas = { { "Z", 0.26 }, { "X", 0.26 }, { "C", 0.28 } },
}
local SwordCombos = {
	["cursed dual katana"] = { { "Z", 0.26 }, { "X", 0.28 } }, cdk = { { "Z", 0.26 }, { "X", 0.28 } },
	["shark anchor"] = { { "Z", 0.26 }, { "X", 0.30 } }, ["spikey trident"] = { { "X", 0.26 }, { "Z", 0.28 } },
	yama = { { "X", 0.25 }, { "Z", 0.25 } }, tushita = { { "Z", 0.25 }, { "X", 0.26 } },
	["gravity cane"] = { { "Z", 0.26 }, { "X", 0.25 } }, ["fox lamp"] = { { "Z", 0.25 }, { "X", 0.26 } },
	["dark blade"] = { { "Z", 0.25 }, { "X", 0.26 } }, ["true triple katana"] = { { "Z", 0.26 }, { "X", 0.26 } },
	rengoku = { { "Z", 0.25 }, { "X", 0.26 } }, saber = { { "Z", 0.25 }, { "X", 0.25 } },
}
local StyleFinishers = {
	godhuman = { { "Z", 0.26 }, { "C", 0.28 }, { "X", 0.26 } }, sanguine = { { "Z", 0.26 }, { "C", 0.26 }, { "X", 0.25 } },
	["dragon talon"] = { { "X", 0.26 }, { "Z", 0.26 }, { "C", 0.30 } }, ["electric claw"] = { { "C", 0.26 }, { "Z", 0.25 }, { "X", 0.26 } },
	["sharkman karate"] = { { "Z", 0.25 }, { "X", 0.26 }, { "C", 0.28 } }, ["death step"] = { { "C", 0.26 }, { "Z", 0.25 }, { "X", 0.26 } },
	superhuman = { { "Z", 0.25 }, { "C", 0.26 }, { "X", 0.25 } }, ["dragon breath"] = { { "Z", 0.25 }, { "X", 0.26 }, { "C", 0.28 } },
}

local Config = {
	Language = LangOptions[1], NoM1 = false, MobileNoKeySteal = true, AutoEnablePvP = false, AutoAttack = false, KillAura = false, SmartRivalLock = true,
	WeaponType = "Blox Fruit", TargetType = "Both", PrioritizePlayers = true, TargetPriority = "Closest", AttackRange = 110,
	AutoPunishFrozen = true, AutoAirPvP = true, AutoCombo = false, ComboOnlyFrozen = false, AutoGenComboOnLoad = true, ComboData = "[]",
	AutoFlashStepBehind = false, FlashStepDist = 4.5, AutoSmartDash = true, AutoMultiJump = true,
	AutoCriticalEscape = true, CriticalHPPercent = 25, AutoSkillEvade = true, DashHealthThreshold = 50,
	HitboxExpander = false, HitboxSize = 12, SilentAim = true, SilentAimPrediction = 0.14,
	DynamicCamLock = false, CamSmoothness = 0.28, CamLockOnlyInCombat = true,
	AutoSkill = false, SkillMode = "Cycle All", SelectedSkillKey = "Z", SkillInterval = 0.45,
	AutoBusoHaki = false, AutoInstinct = false, SmartKenTrick = false, HideInstinctUI = false, AutoRaceV3 = false, AutoRaceV4 = false, HakiCheckInterval = 1.0,
	SkipAllies = true, SkipFriends = false, SkipSafeZoneTargets = true, SkipPvPOffTargets = true, PauseInSafeZone = true, AntiStun = false, AntiAFK = true,
	TargetHighlight = true, PlayerESP = false, ESPShowAllies = true, EnemyESP = false, NpcESP = false,
	AutoLagOptimizer = true, LagOptimization = true, DynamicFPSScaler = true, AutoSaveConfig = true, AutoLoadConfig = true,
}

local SkillKeys = { "Z", "X", "C", "V", "F" }
local SkillKeyCodes = { Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C, V = Enum.KeyCode.V, F = Enum.KeyCode.F, Q = Enum.KeyCode.Q, R = Enum.KeyCode.R, T = Enum.KeyCode.T, Y = Enum.KeyCode.Y, E = Enum.KeyCode.E, Space = Enum.KeyCode.Space }

local State = {
	Running = true, IsLoading = false, Status = "STANDBY", TargetName = "None", TargetDist = 0, TargetHP = 0, TargetFrozen = false,
	InPvP = false, InSafeZone = false, SafeZoneUntil = 0, DeadLockUntil = 0, InCombat = false, Kills = 0,
	ActiveRival = nil, RivalUntil = 0, ThreatMap = setmetatable({}, { __mode = "k" }),
	LastDamageTime = 0, KenUntil = 0, CurrentTarget = nil, NearbyEnemyCount = 0,
	Fps = 60, PingMs = 0, LowFpsStreak = 0, LastAttack = 0, LastSkillCast = 0, LastDash = 0, LastJump = 0, LastFlashStep = 0, FlashOverrideUntil = 0, FlashOverrideCF = nil,
	LastSkill = 0, SkillIdx = 1, ComboStepIdx = 1, NextComboAt = 0, DetectedLoadout = "Auto",
	BuildTool = "Blox Fruit", BuildKey = "V", BuildDelay = 0.28, ComboSteps = {},
	LastHakiCheck = 0, LastBusoTry = 0, LastKenTry = 0, LastPvPTry = 0, LastV3 = 0, LastV4 = 0, LastHealth = nil,
	LastHeartbeatScan = 0, MouseHooked = false, NamecallHooked = false, HighlightObj = nil, FriendCache = {}, AllyCache = {},
	SafeZoneParts = {}, SafeZoneHooked = false, SafeZoneGui = nil, PvpDisabledGui = nil, LastSafeGuiScan = 0,
	SkillCache = {}, SkillBtnCache = {}, LastSkillScan = 0, LastCachedTool = nil,
	ESPObjects = setmetatable({}, { __mode = "k" }), OrigHitboxes = setmetatable({}, { __mode = "k" }),
	Conns = {}, Threads = {}, LagDescConn = nil, OriginalLighting = nil, AutoSaveToken = 0,
	CfgFolder = "TefeciHub_BF_Configs", CfgLastFile = "TefeciHub_BF_Last.txt", SelectedCfg = "", InputCfgName = "", CfgList = {}, CfgMemory = {},
}
local Controls = {}

local function addConn(c) if c and State.Running then table.insert(State.Conns, c) elseif c then pcall(function() c:Disconnect() end) end; return c end
local function spawnLoop(fn) if not State.Running then return end; local th = task.spawn(function() pcall(fn) end); table.insert(State.Threads, th); return th end
local function getRoot(c) return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart) or nil end
local function getHum(c) return c and c:FindFirstChildOfClass("Humanoid") or nil end
local function isAlive(c)
	if not c or not c.Parent then return false end
	local h = getHum(c); if not h or h.Health <= 0 or h:GetState() == Enum.HumanoidStateType.Dead then return false end
	if not getRoot(c) then return false end
	local plr = Players:GetPlayerFromCharacter(c); if plr and plr.Character ~= c then return false end
	return true
end

-- Water safety: never run automated movement/attacks while the local character is swimming.
local function isLocalSwimming()
	local char = LP and LP.Character
	local hum = getHum(char)
	if not hum then return false end
	local ok, state = pcall(function() return hum:GetState() end)
	if ok and state == Enum.HumanoidStateType.Swimming then return true end
	local root = getRoot(char)
	if root then
		local okMat, material = pcall(function() return hum.FloorMaterial end)
		if okMat and material == Enum.Material.Water then return true end
	end
	return false
end
local function isTradingOrSitting(c) local h = getHum(c); return h ~= nil and (h.Sit == true or h.SeatPart ~= nil) end
local function isTouchMode()
	if Config.MobileNoKeySteal and ((PG and PG:FindFirstChild("TouchGui") ~= nil) or (UserInputService.TouchEnabled and not UserInputService.MouseEnabled)) then
		return true
	end
	return false
end
local function fireGuiSignal(sig)
	if not sig then return false end
	if type(firesignal) == "function" then
		local ok = pcall(function() firesignal(sig) end)
		if ok then return true end
	end
	if type(getconnections) == "function" then
		local ok, cs = pcall(function() return getconnections(sig) end)
		if ok and type(cs) == "table" and #cs > 0 then
			local fired = false
			for _, c in ipairs(cs) do
				local success = pcall(function()
					if type(c.Fire) == "function" then c:Fire()
					elseif type(c.Function) == "function" then c.Function() end
				end)
				fired = fired or success
			end
			return fired
		end
	end
	return false
end

-- Fire one activation per control; don't synthesize Down/Up + Activated + Click.
local function fireGuiButtonOnce(btn)
	if not btn or not btn:IsA("GuiButton") or not btn.Parent then return false end
	if not isGuiActuallyVisible(btn) then return false end
	local interactable = true
	pcall(function() if btn.Interactable == false then interactable = false end end)
	if not interactable or btn.Active == false then return false end
	if fireGuiSignal(btn.Activated) then return true end
	return fireGuiSignal(btn.MouseButton1Click)
end
local function pressKey(kc, hold)
	if not kc or not State.Running or isTouchMode() then return false end
	local ok = pcall(function() VIM:SendKeyEvent(true, kc, false, game) end)
	if not ok then return false end
	-- Always release the synthetic key, even if the hub unloads during the hold.
	task.delay(hold or 0.05, function()
		pcall(function() VIM:SendKeyEvent(false, kc, false, game) end)
	end)
	return true
end

-- ALLY / PREDICTIVE SAFE ZONE / PVP CHECK
local function isAllyOrTeammate(plr)
	if not plr or plr == LP then return true end
	local now = tick(); local cached = State.AllyCache[plr]; if cached and now < cached.exp then return cached.val end
	local res = false
	if Config.SkipAllies then
		if LP.Team and plr.Team and LP.Team == plr.Team and LP.Team.Name ~= "Pirates" then res = true
		else
			local mc = LP:GetAttribute("Crew") or (LP:FindFirstChild("Data") and LP.Data:GetAttribute("Crew"))
			local hc = plr:GetAttribute("Crew") or (plr:FindFirstChild("Data") and plr.Data:GetAttribute("Crew"))
			if mc and mc ~= "" and mc == hc then res = true
			else local m = PG and PG:FindFirstChild("Main"); local a = m and m:FindFirstChild("Allies"); if a and (a:FindFirstChild(plr.Name) or a:FindFirstChild(plr.DisplayName)) then res = true end end
		end
	end
	if not res and Config.SkipFriends then
		if State.FriendCache[plr.UserId] == nil then local ok, f = pcall(function() return LP:IsFriendsWith(plr.UserId) end); State.FriendCache[plr.UserId] = (ok and f == true) end
		if State.FriendCache[plr.UserId] then res = true end
	end
	State.AllyCache[plr] = { val = res, exp = now + 2.5 }; return res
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
			addConn(obj:GetPropertyChangedSignal("Text"):Connect(function() if State.Running and isSafeZoneText(obj.Text) then State.SafeZoneUntil = tick() + 2.5; State.InSafeZone = true end end))
		end
	end
	local notif = PG:FindFirstChild("Notifications", true)
	if notif then for _, ch in ipairs(notif:GetDescendants()) do chk(ch) end; addConn(notif.DescendantAdded:Connect(chk)) end
end

local function hookSafeZoneFolder()
	if State.SafeZoneHooked then return end
	local wo = Workspace:FindFirstChild("_WorldOrigin"); local sz = (wo and wo:FindFirstChild("SafeZones")) or Workspace:FindFirstChild("SafeZones")
	if not sz then return end; State.SafeZoneHooked = true; table.clear(State.SafeZoneParts)
	for _, item in ipairs(sz:GetDescendants()) do if item:IsA("BasePart") then State.SafeZoneParts[item] = true end end
	addConn(sz.DescendantAdded:Connect(function(i) if i:IsA("BasePart") then State.SafeZoneParts[i] = true end end))
	addConn(sz.DescendantRemoving:Connect(function(i) State.SafeZoneParts[i] = nil end))
end

local function isPositionInSafeZone(pos)
	if not pos then return false end; if not State.SafeZoneHooked then hookSafeZoneFolder() end
	for part in pairs(State.SafeZoneParts) do
		if part and part.Parent then
			if part:IsA("Part") and part.Shape == Enum.PartType.Ball then
				if (pos - part.Position).Magnitude <= (math.max(part.Size.X, part.Size.Y, part.Size.Z) * 0.5 + 16) then return true end
			else
				local rel = part.CFrame:PointToObjectSpace(pos); local half = part.Size * 0.5
				if math.abs(rel.X) <= half.X + 16 and math.abs(rel.Z) <= half.Z + 16 and math.abs(pos.Y - part.Position.Y) <= 105 then return true end
			end
		else State.SafeZoneParts[part] = nil end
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
	local now = tick(); if now - State.LastSafeGuiScan < 4 then return end; State.LastSafeGuiScan = now
	local m = PG and PG:FindFirstChild("Main"); if not m then return end
	if not State.SafeZoneGui or not State.SafeZoneGui.Parent then State.SafeZoneGui = m:FindFirstChild("SafeZone", true) end
	if not State.PvpDisabledGui or not State.PvpDisabledGui.Parent then State.PvpDisabledGui = m:FindFirstChild("PvpDisabled", true) end
end

local function isCharInSafeZone(char)
	if not char then return false end
	if char:FindFirstChildOfClass("ForceField") or char:FindFirstChild("SafeZone") then return true end
	if char:GetAttribute("SafeZone") == true or char:GetAttribute("InSafeZone") == true then return true end
	local r = getRoot(char)
	if r then
		if isPositionInSafeZone(r.Position) then return true end
		local vel = r.AssemblyLinearVelocity
		if vel.Magnitude > 4 and isPositionInSafeZone(r.Position + vel * 0.65) then return true end
	end
	return false
end

local function isPlayerPvPEnabled(plr, char)
	if not plr or not char then return false end
	if char:FindFirstChildOfClass("ForceField") then return false end
	if plr:GetAttribute("PvP") == false or char:GetAttribute("PvP") == false then return false end
	if plr:GetAttribute("PvpDisabled") == true or char:GetAttribute("PvpDisabled") == true then return false end
	if char:FindFirstChild("PvpDisabled") or plr:FindFirstChild("PvpDisabled") then return false end
	local data = plr:FindFirstChild("Data"); local lvl = data and data:FindFirstChild("Level")
	if lvl and (lvl:IsA("IntValue") or lvl:IsA("NumberValue")) and lvl.Value < 20 then return false end
	if Config.SkipSafeZoneTargets and isCharInSafeZone(char) then return false end
	return true
end

local function checkRawSafeZone()
	refreshSafeZoneRefs()
	if State.SafeZoneGui and State.SafeZoneGui.Parent and isGuiActuallyVisible(State.SafeZoneGui) then
		if State.SafeZoneGui:IsA("TextLabel") then if State.SafeZoneGui.TextTransparency < 0.9 and isSafeZoneText(State.SafeZoneGui.Text) then return true end else return true end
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
	if pvpDis and pvpDis:IsA("GuiObject") then State.InPvP = not isGuiActuallyVisible(pvpDis) else State.InPvP = (LP and LP:GetAttribute("PvP") == true) or State.InCombat end
end

-- RIVAL & THREAT
local function markCombatThreat(model, duration, isMainRival)
	if tick() < State.DeadLockUntil or not isAlive(LP and LP.Character) or not isAlive(model) then return end
	local plr = Players:GetPlayerFromCharacter(model)
	if plr and (isAllyOrTeammate(plr) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model))) then return end
	local untilT = tick() + (duration or 14)
	State.ThreatMap[model] = math.max(State.ThreatMap[model] or 0, untilT)
	if isMainRival then State.ActiveRival = model; State.RivalUntil = untilT end
end

local function detectAttackerOnDamage()
	if tick() < State.DeadLockUntil or not isAlive(LP and LP.Character) then return nil end
	local lc = LP.Character; local lr = getRoot(lc); if not lr then return nil end
	local bestM, bestScore = nil, math.huge
	local function check(model, isPlr)
		if not model or model == lc or not isAlive(model) then return end
		local plr = isPlr and Players:GetPlayerFromCharacter(model) or nil
		if plr and (isAllyOrTeammate(plr) or isTradingOrSitting(model) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model))) then return end
		local r = getRoot(model); if not r then return end
		local d = (r.Position - lr.Position).Magnitude
		if d <= 75 then local score = d - (isPlr and 35 or 0); if score < bestScore then bestScore = score; bestM = model end end
	end
	for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then check(plr.Character, true) end end
	local enemies = Workspace:FindFirstChild("Enemies"); if enemies then for _, npc in ipairs(enemies:GetChildren()) do check(npc, false) end end
	if bestM then markCombatThreat(bestM, 16, true) end
	return bestM
end

-- REMOTES & ULTRA FPS LAG OPTIMIZER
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
		local original = State.OriginalLighting
		if original then
			pcall(function()
				Lighting.GlobalShadows = original.GlobalShadows
				Lighting.FogEnd = original.FogEnd
				for inst, wasEnabled in pairs(original.Effects or {}) do
					if inst and inst.Parent then inst.Enabled = wasEnabled end
				end
				local terr = original.Terrain
				if terr and terr.Instance and terr.Instance.Parent then
					terr.Instance.WaterWaveSize = terr.WaterWaveSize
					terr.Instance.WaterWaveSpeed = terr.WaterWaveSpeed
					terr.Instance.WaterReflectance = terr.WaterReflectance
					terr.Instance.WaterTransparency = terr.WaterTransparency
				end
				if original.QualityLevel ~= nil then settings().Rendering.QualityLevel = original.QualityLevel end
			end)
			State.OriginalLighting = nil
		end
		return
	end
	if not State.OriginalLighting then
		local snapshot = { GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd, Effects = {} }
		for _, eff in ipairs(Lighting:GetChildren()) do
			if eff:IsA("PostEffect") or eff:IsA("Clouds") then snapshot.Effects[eff] = eff.Enabled end
		end
		local terr = Workspace:FindFirstChildOfClass("Terrain")
		if terr then snapshot.Terrain = { Instance = terr, WaterWaveSize = terr.WaterWaveSize, WaterWaveSpeed = terr.WaterWaveSpeed, WaterReflectance = terr.WaterReflectance, WaterTransparency = terr.WaterTransparency } end
		pcall(function() snapshot.QualityLevel = settings().Rendering.QualityLevel end)
		State.OriginalLighting = snapshot
	end
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 9e9
		for _, eff in ipairs(Lighting:GetChildren()) do
			if eff:IsA("PostEffect") or eff:IsA("Clouds") then eff.Enabled = false end
		end
		local terr = Workspace:FindFirstChildOfClass("Terrain")
		if terr then terr.WaterWaveSize = 0; terr.WaterWaveSpeed = 0; terr.WaterReflectance = 0; terr.WaterTransparency = 0 end
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	task.spawn(function()
		for _, fn in ipairs({ "Enemies", "Characters", "_WorldOrigin" }) do
			local f = Workspace:FindFirstChild(fn)
			if f and State.Running and Config.LagOptimization then
				local d = f:GetDescendants()
				for i = 1, #d do
					if not State.Running or not Config.LagOptimization then break end
					optimizeEffect(d[i]); if i % 150 == 0 then task.wait() end
				end
			end
		end
	end)
	State.LagDescConn = addConn(Workspace.DescendantAdded:Connect(function(d) if State.Running and Config.LagOptimization then optimizeEffect(d) end end))
end

-- PRO SILENT AIM (DYNAMIC PING + Y-CLAMP + MOUSE HOOK + SKILL REMOTE NAMECALL HOOK)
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
	local vel = tr.AssemblyLinearVelocity
	local pingSec = math.clamp(State.PingMs / 1000, 0.03, 0.22)
	local predTime = Config.SilentAimPrediction + (pingSec * 0.45)
	local clampedVel = Vector3.new(vel.X, math.clamp(vel.Y, -25, 25), vel.Z)
	return CFrame.new(tr.Position + (clampedVel * predTime))
end

local function setupSilentMouseHook()
	if State.MouseHooked or not LP then return end
	local ok, mouse = pcall(function() return LP:GetMouse() end)
	if not ok or not mouse or not hasHookApi() then return end
	local oldIndex
	local hooked = pcall(function()
		oldIndex = env.hookmetamethod(game, "__index", env.newcclosure(function(self, key)
			if self == mouse and State.Running and not env.checkcaller() then
				if tick() < State.FlashOverrideUntil and State.FlashOverrideCF and key == "Hit" then return State.FlashOverrideCF end
				if Config.SilentAim and tick() >= State.DeadLockUntil and not (Config.PauseInSafeZone and State.InSafeZone) then
					local target = State.CurrentTarget
					if target and isAlive(target) then
						local tr = getRoot(target); local pred = getPredictedTargetCF(target)
						if tr and pred then
							if key == "Hit" then return pred elseif key == "Target" then return tr
							elseif key == "UnitRay" then local cam = Workspace.CurrentCamera; if cam then return Ray.new(cam.CFrame.Position, (pred.Position - cam.CFrame.Position).Unit) end end
						end
					end
				end
			end
			return oldIndex(self, key)
		end))
	end)
	if hooked then State.MouseHooked = true end
end

local function setupSilentNamecallHook()
	if State.NamecallHooked or not hasHookApi() then return end
	local oldNamecall
	local hooked = pcall(function()
		oldNamecall = env.hookmetamethod(game, "__namecall", env.newcclosure(function(self, ...)
			if State.Running and Config.SilentAim and tick() >= State.DeadLockUntil and not (Config.PauseInSafeZone and State.InSafeZone) and not env.checkcaller() then
				local method = env.getnamecallmethod()
				if (method == "FireServer" or method == "InvokeServer") and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) then
					local char = LP and LP.Character
					if char and self:IsDescendantOf(char) then
						local target = State.CurrentTarget
						if target and isAlive(target) then
							local pred = getPredictedTargetCF(target)
							if pred then
								local args = { ... }
								local changed = false
								for i = 1, #args do
									local t = typeof(args[i])
									if t == "Vector3" then args[i] = pred.Position; changed = true
									elseif t == "CFrame" then args[i] = pred; changed = true end
								end
								if changed then return oldNamecall(self, unpack(args)) end
							end
						end
					end
				end
			end
			return oldNamecall(self, ...)
		end))
	end)
	if hooked then State.NamecallHooked = true end
end

local function setupDynamicCamLock()
	pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end)
	RunService:BindToRenderStep(CAM_BIND, Enum.RenderPriority.Camera.Value + 5, function()
		if not State.Running or not Config.DynamicCamLock or tick() < State.DeadLockUntil then return end
		if Config.PauseInSafeZone and State.InSafeZone then return end
		local target = State.CurrentTarget; if not target or not isAlive(target) then return end
		if Config.CamLockOnlyInCombat and target ~= State.ActiveRival and not (Config.AutoCombo or Config.AutoSkill) then return end
		local cam = Workspace.CurrentCamera; local tr = getRoot(target); local pred = getPredictedTargetCF(target)
		if cam and tr and pred then
			local velMag = tr.AssemblyLinearVelocity.Magnitude; local dist = (pred.Position - cam.CFrame.Position).Magnitude
			local alpha = math.clamp(Config.CamSmoothness + math.clamp((velMag / 140) + (dist < 25 and 0.12 or 0), 0, 0.35), 0.08, 1.0)
			local goal = CFrame.lookAt(cam.CFrame.Position, pred.Position)
			cam.CFrame = (alpha >= 0.96) and goal or cam.CFrame:Lerp(goal, alpha)
		end
	end)
end

local function doFlashStepBehind(targetChar)
	if isLocalSwimming() or (Config.PauseInSafeZone and State.InSafeZone) or not isAlive(targetChar) or tick() < State.DeadLockUntil then return end
	local now = tick(); if not State.Running or (now - State.LastFlashStep) < 1.5 then return end
	local tr = getRoot(targetChar); local lr = getRoot(LP and LP.Character); if not tr or not lr then return end
	local dist = (tr.Position - lr.Position).Magnitude; if dist < 5 or dist > 95 then return end
	State.LastFlashStep = now; State.FlashOverrideCF = tr.CFrame * CFrame.new(0, 1, Config.FlashStepDist); State.FlashOverrideUntil = now + 0.25; State.Status = "SILENT SORU!"
	pressKey(SkillKeyCodes.R, 0.05)
	local tg = PG and PG:FindFirstChild("TouchGui")
	if tg then for _, btn in ipairs(tg:GetDescendants()) do if btn:IsA("GuiButton") and (string.find(string.lower(btn.Name), "flash") or string.find(string.lower(btn.Name), "soru")) then fireGuiButtonOnce(btn) end end end
end

local function doSmartJump()
	if isLocalSwimming() or (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick(); if not State.Running or (now - State.LastJump) < 0.65 then return end
	local hum = getHum(LP and LP.Character); if not hum or hum.Health <= 0 or hum.Sit then return end
	State.LastJump = now; hum.Jump = true
end

local function doSmartGameDash(reason, threatModel, allTargets)
	if isLocalSwimming() or (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick(); if not State.Running or (now - State.LastDash) < 0.55 then return end
	local lc = LP and LP.Character; local lr = getRoot(lc); local hum = getHum(lc)
	if not lr or not hum or hum.Health <= 0 or hum.Sit then return end
	State.LastDash = now; State.Status = "SMART DASH (" .. tostring(reason or "EVADE") .. ")"

	if (reason == "MULTI" or reason == "ESCAPE") and type(allTargets) == "table" and #allTargets >= 1 then
		local sumVec = Vector3.zero
		for i = 1, math.min(#allTargets, 4) do
			local r = allTargets[i].root
			if r and r.Parent then
				local v = Vector3.new(lr.Position.X - r.Position.X, 0, lr.Position.Z - r.Position.Z)
				if v.Magnitude > 0.1 then sumVec = sumVec + v.Unit end
			end
		end
		if sumVec.Magnitude < 0.2 and allTargets[1].root then
			local v = Vector3.new(lr.Position.X - allTargets[1].root.Position.X, 0, lr.Position.Z - allTargets[1].root.Position.Z).Unit
			sumVec = Vector3.new(-v.Z, 0, v.X)
		end
		if sumVec.Magnitude > 0.1 then lr.CFrame = CFrame.lookAt(lr.Position, lr.Position + sumVec.Unit) end
	else
		local threat = (threatModel and isAlive(threatModel) and threatModel) or (State.ActiveRival and isAlive(State.ActiveRival) and State.ActiveRival) or (State.CurrentTarget and isAlive(State.CurrentTarget) and State.CurrentTarget)
		local tr = threat and getRoot(threat)
		if tr then
			if reason == "GAP CLOSE" then
				local tw = Vector3.new(tr.Position.X - lr.Position.X, 0, tr.Position.Z - lr.Position.Z)
				if tw.Magnitude > 0.1 then lr.CFrame = CFrame.lookAt(lr.Position, lr.Position + tw.Unit) end
			else
				local away = Vector3.new(lr.Position.X - tr.Position.X, 0, lr.Position.Z - tr.Position.Z)
				if away.Magnitude > 0.1 then
					local dir = away.Unit; local hpPct = (hum.Health / math.max(hum.MaxHealth, 1)) * 100
					if hpPct > Config.DashHealthThreshold and reason == "STRAFE" then
						local side = (math.random(0, 1) == 0) and Vector3.new(-dir.Z, 0, dir.X) or Vector3.new(dir.Z, 0, -dir.X)
						dir = (dir * 0.45 + side * 0.85).Unit
					end
					lr.CFrame = CFrame.lookAt(lr.Position, lr.Position + dir)
				end
			end
		end
	end

	pressKey(SkillKeyCodes.Q, 0.05)
	for _, rootGui in ipairs({ PG and PG:FindFirstChild("TouchGui"), PG and PG:FindFirstChild("Main") }) do
		if rootGui then
			for _, btn in ipairs(rootGui:GetDescendants()) do
				if btn:IsA("GuiButton") and string.find(string.lower(btn.Name), "dash") then
					fireGuiButtonOnce(btn)
				end
			end
		end
	end
end

local function restoreHitboxes()
	for root, orig in pairs(State.OrigHitboxes) do if root and root.Parent then root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end end
	table.clear(State.OrigHitboxes)
end

local function applyHitboxExpander(targets)
	if not Config.HitboxExpander then if next(State.OrigHitboxes) ~= nil then restoreHitboxes() end; return end
	local active = {}
	for _, t in ipairs(targets) do
		local r = t.root
		if r and r.Parent then
			active[r] = true; if not State.OrigHitboxes[r] then State.OrigHitboxes[r] = { Size = r.Size, Transparency = r.Transparency, CanCollide = r.CanCollide } end
			local sz = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
			if r.Size ~= sz then r.Size = sz; r.Transparency = 0.75; r.CanCollide = false end
		end
	end
	for root, orig in pairs(State.OrigHitboxes) do
		if not active[root] or not root.Parent then
			if root and root.Parent then root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end
			State.OrigHitboxes[root] = nil
		end
	end
end

-- WEAPON & RANGE-AWARE SKILL-ONLY COMBO (NO M1)
local FruitNames = { "fruit", "meyve", "ice", "buz", "dough", "hamur", "kitsune", "portal", "rumble", "leopard", "t-rex", "light", "magma", "venom", "spirit", "control", "dragon", "ejderha", "buddha", "yeti", "gas", "flame", "alev", "quake", "shadow", "mammoth", "blizzard", "sound", "phoenix", "spider", "love", "sand", "dark", "rubber", "diamond", "barrier", "ghost", "chop", "spin", "spring", "bomb", "smoke", "spike", "rocket" }
local function matchWeaponTool(tool, forceType)
	if not tool or not tool:IsA("Tool") then return false end
	local wt = forceType or Config.WeaponType; if wt == "All" then return true end
	local tip = tostring(tool.ToolTip or ""); local nm = string.lower(tool.Name)
	if wt == "Blox Fruit" then
		if tip == "Blox Fruit" then return true end
		for _, fn in ipairs(FruitNames) do if string.find(nm, fn, 1, true) then return true end end
		return false
	elseif wt == "Melee" then
		return tip == "Melee" or string.find(nm, "combat") or string.find(nm, "step") or string.find(nm, "karate") or string.find(nm, "claw") or string.find(nm, "superhuman") or string.find(nm, "godhuman") or string.find(nm, "sanguine") or string.find(nm, "breath") or string.find(nm, "talon") or string.find(nm, "nefes")
	elseif wt == "Sword" then
		return tip == "Sword" or string.find(nm, "katana") or string.find(nm, "cdk") or string.find(nm, "yama") or string.find(nm, "tushita") or string.find(nm, "anchor") or string.find(nm, "trident") or string.find(nm, "cane") or string.find(nm, "blade") or string.find(nm, "lamp") or string.find(nm, "rengoku") or string.find(nm, "saber") or string.find(nm, "sword")
	elseif wt == "Gun" then
		return tip == "Gun" or string.find(nm, "rifle") or string.find(nm, "bazooka") or string.find(nm, "guitar") or string.find(nm, "kabucha")
	end
	return false
end

local function hasWeaponType(wt)
	local function scan(c) if not c then return false end; for _, ch in ipairs(c:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, wt) then return true end end; return false end
	return scan(LP and LP.Character) or scan(LP and LP:FindFirstChildOfClass("Backpack"))
end

local function detectEquippedLoadout()
	local m, f, s = nil, nil, nil
	local function scan(c)
		if not c then return end
		for _, ch in ipairs(c:GetChildren()) do
			if ch:IsA("Tool") then
				if not f and matchWeaponTool(ch, "Blox Fruit") then f = ch.Name end
				if not s and matchWeaponTool(ch, "Sword") then s = ch.Name end
				if not m and matchWeaponTool(ch, "Melee") then m = ch.Name end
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
	local fSeq = { { "V", 0.30 }, { "C", 0.28 }, { "Z", 0.25 } }
	local sSeq = { { "Z", 0.26 }, { "X", 0.28 } }
	local mSeq = { { "Z", 0.26 }, { "C", 0.28 }, { "X", 0.26 } }
	for k, seq in pairs(FruitOpeners) do if string.find(fL, k, 1, true) then fSeq = seq; break end end
	for k, seq in pairs(SwordCombos) do if string.find(sL, k, 1, true) then sSeq = seq; break end end
	for k, seq in pairs(StyleFinishers) do if string.find(mL, k, 1, true) then mSeq = seq; break end end
	local steps, ld = {}, {}
	if fn then for _, s in ipairs(fSeq) do table.insert(steps, { Tool = "Blox Fruit", Key = s[1], Delay = s[2] }) end; table.insert(ld, fn) end
	if sn then for _, s in ipairs(sSeq) do table.insert(steps, { Tool = "Sword", Key = s[1], Delay = s[2] }) end; table.insert(ld, sn) end
	if mn then for _, s in ipairs(mSeq) do table.insert(steps, { Tool = "Melee", Key = s[1], Delay = s[2] }) end; table.insert(ld, mn) end
	if #steps == 0 then steps = { { Tool = "Blox Fruit", Key = "Z", Delay = 0.26 }, { Tool = "Blox Fruit", Key = "X", Delay = 0.26 }, { Tool = "Blox Fruit", Key = "C", Delay = 0.28 } }; table.insert(ld, "Default Fruit") end
	State.ComboSteps = steps; State.ComboStepIdx = 1; State.DetectedLoadout = table.concat(ld, " + ")
	refreshComboDisplay(); return State.DetectedLoadout
end

local function equipSelectedWeapon(forceType)
	local char = LP and LP.Character; local hum = getHum(char); if not char or not hum or hum.Health <= 0 then return nil end
	for _, ch in ipairs(char:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then return ch end end
	local bp = LP:FindFirstChildOfClass("Backpack")
	if bp then for _, ch in ipairs(bp:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then pcall(function() hum:EquipTool(ch) end); return ch end end end
	return char:FindFirstChildOfClass("Tool")
end

local function refreshSkillCache(force)
	local now = tick()
	local curTool = LP and LP.Character and LP.Character:FindFirstChildOfClass("Tool")
	local stale = false
	for _, buttons in pairs(State.SkillBtnCache) do
		for _, btn in ipairs(buttons) do if not btn or not btn.Parent then stale = true; break end end
		if stale then break end
	end
	if not force and not stale and curTool == State.LastCachedTool and now - State.LastSkillScan < 3 then return end
	State.LastCachedTool = curTool
	State.LastSkillScan = now
	table.clear(State.SkillCache); table.clear(State.SkillBtnCache)
	if not PG then return end
	local seenRows = {}
	local function matchesKey(obj, key)
		local name = string.upper(tostring(obj.Name or ""))
		if name == key or string.match(name, "^" .. key .. "[%s_%-]") or string.find(name, "%[" .. key .. "%]") then return true end
		if obj:IsA("TextLabel") or obj:IsA("TextButton") then
			local value = string.upper(tostring(obj.Text or ""))
			if value == key or string.find(value, "%[" .. key .. "%]") then return true end
		end
		return false
	end
	-- Search the whole PlayerGui because mobile skill controls may not live in Main.Skills.
	for _, d in ipairs(PG:GetDescendants()) do
		for _, k in ipairs(SkillKeys) do
			if matchesKey(d, k) then
				local row = d:IsA("TextLabel") and d.Parent or d
				if row then
					seenRows[k] = seenRows[k] or {}
				end
				if row and not seenRows[k][row] then
					seenRows[k][row] = true
					local cd = row:FindFirstChild("Cooldown", true)
					if cd and cd:IsA("GuiObject") then State.SkillCache[k] = cd end
					local btns, seenButtons = {}, {}
					if row:IsA("GuiButton") then table.insert(btns, row); seenButtons[row] = true end
					for _, sub in ipairs(row:GetDescendants()) do
						if sub:IsA("GuiButton") and not seenButtons[sub] then table.insert(btns, sub); seenButtons[sub] = true end
					end
					if #btns > 0 then
						State.SkillBtnCache[k] = State.SkillBtnCache[k] or {}
						for _, btn in ipairs(btns) do table.insert(State.SkillBtnCache[k], btn) end
					end
				end
			end
		end
	end
end

local function isSkillReady(keyStr)
	if keyStr == "M1" then return not Config.NoM1 end
	refreshSkillCache()
	local cd = State.SkillCache[keyStr]
	return not (cd and cd.Parent and cd.Visible and (cd.Size.Y.Scale > 0.02 or cd.Size.X.Scale > 0.02))
end

local function performRealAttack(targetChar, allTargets, forceToolType)
	if Config.NoM1 then return end
	if tick() < State.DeadLockUntil or not isAlive(LP and LP.Character) or not isAlive(targetChar) or (Config.PauseInSafeZone and State.InSafeZone) then return end
	local plr = Players:GetPlayerFromCharacter(targetChar)
	if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return end
	local now = tick()
	if now - State.LastSkillCast < 0.16 then return end
	if now - State.LastAttack < 0.28 then return end
	State.LastAttack = now
	markCombatThreat(targetChar, 12, false)
	local tool = equipSelectedWeapon(forceToolType or Config.WeaponType)
	if tool then
		pcall(function() tool:Activate() end)
		if not isTouchMode() then pcall(function() VirtualUser:ClickButton1(Vector2.new()) end) end
	end
end

-- REAL HAKI / INSTINCT / V3 / V4
local function isInstinctActive()
	local char = LP and LP.Character; if not char then return false end
	if char:GetAttribute("Observation") == true or char:GetAttribute("Ken") == true then return true end
	local m = PG and PG:FindFirstChild("Main")
	if m and (m:FindFirstChild("ObservationActive") or (m:FindFirstChild("Dodge") and m.Dodge:IsA("GuiObject") and m.Dodge.Visible)) then return true end
	for _, eff in ipairs(Lighting:GetChildren()) do local n = string.lower(eff.Name); if (eff:IsA("BlurEffect") or eff:IsA("ColorCorrectionEffect")) and eff.Enabled and (string.find(n, "ken") or string.find(n, "obs") or string.find(n, "dodge")) then return true end end
	return false
end

local function applyHideInstinctUI()
	if not Config.HideInstinctUI then return end
	for _, cont in ipairs({ Lighting, Workspace.CurrentCamera }) do
		if cont then for _, eff in ipairs(cont:GetChildren()) do if eff:IsA("BlurEffect") or eff:IsA("ColorCorrectionEffect") then local n = string.lower(eff.Name); if string.find(n, "ken") or string.find(n, "obs") or string.find(n, "dodge") or string.find(n, "blur") then eff.Enabled = false end end end end
	end
	local m = PG and PG:FindFirstChild("Main")
	if m then for _, g in ipairs(m:GetChildren()) do if g:IsA("GuiObject") then local n = string.lower(g.Name); if string.find(n, "observation") or string.find(n, "kenblur") or string.find(n, "vignette") or n == "dodge" then g.Visible = false end end end end
end
addConn(Lighting.ChildAdded:Connect(function(eff)
	if State.Running and Config.HideInstinctUI and (eff:IsA("BlurEffect") or eff:IsA("ColorCorrectionEffect")) then
		local n = string.lower(eff.Name); if string.find(n, "ken") or string.find(n, "obs") or string.find(n, "dodge") or string.find(n, "blur") then eff.Enabled = false end
	end
end))

local function findToolByKeywords(char, kwList)
	local function chk(cont)
		if not cont then return nil end
		for _, ch in ipairs(cont:GetChildren()) do
			if ch:IsA("Tool") then local n = string.lower(ch.Name); for _, kw in ipairs(kwList) do if string.find(n, kw, 1, true) then return ch end end end
		end
	end
	return chk(char) or chk(LP and LP:FindFirstChildOfClass("Backpack"))
end

local function isRaceV4Ready(char)
	if findToolByKeywords(char, AwakeningKeywords) then return true end
	local awk = char:FindFirstChild("RaceEnergy")
	if awk and (awk:IsA("NumberValue") or awk:IsA("IntValue")) and awk.Value >= 0.99 then return true end
	local attrE = char:GetAttribute("RaceEnergy") or (LP and LP:GetAttribute("RaceEnergy"))
	if type(attrE) == "number" and attrE >= 0.99 then return true end
	local m = PG and PG:FindFirstChild("Main"); local bar = m and m:FindFirstChild("RaceEnergy", true)
	if bar and bar:IsA("GuiObject") and bar.Size.X.Scale >= 0.98 then return true end
	return false
end

local function activateRaceV3(char, hum, commE)
	if commE then pcall(function() commE:FireServer("ActivateAbility") end) end
	local v3Tool = findToolByKeywords(char, V3Keywords)
	if v3Tool then
		local prev = char:FindFirstChildOfClass("Tool")
		pcall(function()
			local rf = v3Tool:FindFirstChildOfClass("RemoteFunction"); if rf then rf:InvokeServer(true) end
			if v3Tool.Parent ~= char and hum then hum:EquipTool(v3Tool) end
			v3Tool:Activate()
			if prev and prev ~= v3Tool and hum then task.delay(0.12, function() pcall(function() if prev.Parent then hum:EquipTool(prev) end end) end) end
		end)
	end
	pressKey(SkillKeyCodes.T, 0.05)
end

local function activateRaceV4(char, hum)
	local prevTool = char:FindFirstChildOfClass("Tool")
	local t = findToolByKeywords(char, AwakeningKeywords)
	if t then
		pcall(function()
			local rf = t:FindFirstChildOfClass("RemoteFunction"); if rf then rf:InvokeServer(true) end
			if t.Parent ~= char and hum then hum:EquipTool(t) end
			t:Activate()
			if prevTool and prevTool ~= t and hum then
				task.delay(0.15, function() pcall(function() if prevTool.Parent then hum:EquipTool(prevTool) end end) end)
			end
		end)
	end
	pressKey(SkillKeyCodes.Y, 0.08)
	local tg = PG and PG:FindFirstChild("TouchGui")
	if tg then
		for _, btn in ipairs(tg:GetDescendants()) do
			if btn:IsA("GuiButton") then
				local bn = string.lower(btn.Name)
				if string.find(bn, "v4") or string.find(bn, "race") then fireGuiButtonOnce(btn)
				else for _, kw in ipairs(AwakeningKeywords) do if string.find(bn, kw, 1, true) then fireGuiButtonOnce(btn); break end end end
			end
		end
	end
end

local function stepHakiRaceAndPvP()
	local now = tick()
	if Config.HideInstinctUI then applyHideInstinctUI() end
	if now - State.LastHakiCheck < Config.HakiCheckInterval then return end; State.LastHakiCheck = now
	if now < State.DeadLockUntil then return end
	local char = LP and LP.Character; local hum = getHum(char); if not char or not hum or hum.Health <= 0 then return end
	local commF, commE = getCommF(), getCommE()

	if Config.AutoEnablePvP and not State.InPvP and not State.InSafeZone and (now - State.LastPvPTry >= 3.0) then State.LastPvPTry = now; if commF then pcall(function() commF:InvokeServer("EnablePvp") end) end end
	if Config.AutoBusoHaki and not char:FindFirstChild("HasBuso") and (now - State.LastBusoTry >= 3.0) then State.LastBusoTry = now; if commF then pcall(function() commF:InvokeServer("Buso") end) end end

	local kenActive = isInstinctActive()
	if Config.SmartKenTrick then
		local wantKen = now < State.KenUntil
		if wantKen and not kenActive and commE then pcall(function() commE:FireServer("Ken", true) end) elseif not wantKen and kenActive and commE then pcall(function() commE:FireServer("Ken", false) end) end
	elseif Config.AutoInstinct and not kenActive and (now - State.LastKenTry >= 2.5) then
		State.LastKenTry = now; if commE then pcall(function() commE:FireServer("Ken", true) end) end
	end

	if Config.AutoRaceV3 and (now - State.LastV3 >= 3.5) then State.LastV3 = now; activateRaceV3(char, hum, commE) end
	if Config.AutoRaceV4 and (now - State.LastV4 >= 1.2) then
		local transformed = char:FindFirstChild("RaceTransformed") ~= nil or char:GetAttribute("RaceTransformed") == true
		if not transformed and isRaceV4Ready(char) then State.LastV4 = now; activateRaceV4(char, hum) end
	end
end

local function getNearbyTargets()
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return {} end
	local lc = LP and LP.Character; local lr = getRoot(lc); if not lc or not lr or not isAlive(lc) then return {} end
	local now = tick()
	for m, exp in pairs(State.ThreatMap) do if not isAlive(m) or now > exp then State.ThreatMap[m] = nil end end
	if State.ActiveRival then
		local rPlr = Players:GetPlayerFromCharacter(State.ActiveRival)
		if not isAlive(State.ActiveRival) or now > State.RivalUntil or (rPlr and Config.SkipPvPOffTargets and not isPlayerPvPEnabled(rPlr, State.ActiveRival)) then
			if State.ActiveRival.Parent and getHum(State.ActiveRival) and getHum(State.ActiveRival).Health <= 0 then
				State.Kills = State.Kills + 1; WindUI:Notify({ Title = "Target Eliminated!", Content = "Kills: " .. State.Kills, Duration = 2 })
			end
			State.ActiveRival = nil
		end
	end

	local list = {}
	local function consider(model, plr)
		if not model or model == lc or not model:IsA("Model") or not isAlive(model) then return end
		if plr then
			if isAllyOrTeammate(plr) or isTradingOrSitting(model) then return end
			if Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model) then return end
			if Config.SkipSafeZoneTargets and isCharInSafeZone(model) then return end
		end
		local r = getRoot(model); local h = getHum(model); if not r or not h then return end
		local d = (r.Position - lr.Position).Magnitude
		local isRival = Config.SmartRivalLock and (model == State.ActiveRival)
		local isThreat = Config.SmartRivalLock and ((State.ThreatMap[model] or 0) > now)
		if d <= ((isRival or isThreat) and (Config.AttackRange * 1.45) or Config.AttackRange) then
			table.insert(list, { model = model, root = r, hum = h, dist = d, isPlayer = (plr ~= nil), isRival = isRival, isThreat = isThreat, frozen = isTargetStunnedOrFrozen(model) })
		end
	end
	if Config.TargetType == "Players" or Config.TargetType == "Both" then for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then consider(plr.Character, plr) end end end
	if Config.TargetType == "NPCs" or Config.TargetType == "Both" then local enemies = Workspace:FindFirstChild("Enemies"); if enemies then for _, npc in ipairs(enemies:GetChildren()) do consider(npc, nil) end end end
	table.sort(list, function(a, b)
		if Config.SmartRivalLock and a.isRival ~= b.isRival then return a.isRival end
		if Config.SmartRivalLock and a.isThreat ~= b.isThreat then return a.isThreat end
		if Config.PrioritizePlayers and a.isPlayer ~= b.isPlayer then return a.isPlayer end
		if Config.AutoPunishFrozen and a.frozen ~= b.frozen then return a.frozen end
		if Config.TargetPriority == "LowestHP" then
			if a.hum.Health == b.hum.Health then return a.dist < b.dist end
			return a.hum.Health < b.hum.Health
		end
		return a.dist < b.dist
	end)
	return list
end

local function fireSkillButtonObj(btn)
	return fireGuiButtonOnce(btn)
end

local function castSkillNow(keyStr, kc)
	local key = string.upper(tostring(keyStr or ""))
	-- Use exactly one input path: keyboard on desktop, visible skill button on touch.
	local dispatched = pressKey(kc, 0.06)
	if not dispatched then
		refreshSkillCache(false)
		local btns = State.SkillBtnCache[key]
		local usable = false
		if btns then
			for _, btn in ipairs(btns) do
				if btn and btn.Parent and isGuiActuallyVisible(btn) then usable = true; break end
			end
		end
		if not usable then refreshSkillCache(true); btns = State.SkillBtnCache[key] end
		if btns then
			for _, btn in ipairs(btns) do
				if fireSkillButtonObj(btn) then dispatched = true; break end
			end
		end
	end
	if dispatched then State.LastSkillCast = tick() end
	return dispatched
end

local function triggerBloxSkill(keyName, forceToolType, targetChar)
	if not State.Running or tick() < State.DeadLockUntil or not isAlive(LP and LP.Character) or not isAlive(targetChar) or (Config.PauseInSafeZone and State.InSafeZone) then return false end
	local plr = Players:GetPlayerFromCharacter(targetChar)
	if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return false end
	markCombatThreat(targetChar, 14, true)
	local keyStr = string.upper(tostring(keyName or "Z"))
	if keyStr == "M1" then return false end
	local kc = SkillKeyCodes[keyStr]; if not kc then return false end
	local curTool = LP and LP.Character and LP.Character:FindFirstChildOfClass("Tool")
	local alreadyEquipped = curTool and matchWeaponTool(curTool, forceToolType)
	if alreadyEquipped then
		return castSkillNow(keyStr, kc)
	end
	local requestedTool = equipSelectedWeapon(forceToolType)
	if not requestedTool then return false end
	task.delay(0.12, function()
		if not State.Running or tick() < State.DeadLockUntil or not isAlive(targetChar) or (Config.PauseInSafeZone and State.InSafeZone) then return end
		local equipped = LP and LP.Character and LP.Character:FindFirstChildOfClass("Tool")
		if equipped and matchWeaponTool(equipped, forceToolType) then castSkillNow(keyStr, kc) end
	end)
	return true
end

-- HIGHLIGHT & ESP
local function updateTargetHighlight(targetModel, isRival)
	if not Config.TargetHighlight or not targetModel or not isAlive(targetModel) then if State.HighlightObj then pcall(function() State.HighlightObj:Destroy() end); State.HighlightObj = nil end; return end
	if not State.HighlightObj or not State.HighlightObj.Parent then
		local hl = Instance.new("Highlight"); hl.Name = "TefeciTargetHL"; hl.FillTransparency = 0.72; hl.OutlineTransparency = 0; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = (type(gethui) == "function" and gethui()) or CoreGui; State.HighlightObj = hl
	end
	State.HighlightObj.FillColor = isRival and Color3.fromRGB(255, 45, 75) or Color3.fromRGB(56, 189, 248)
	State.HighlightObj.OutlineColor = isRival and Color3.fromRGB(255, 220, 60) or Color3.fromRGB(255, 255, 255)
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
		local cf = Workspace:FindFirstChild("Characters")
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then
				local ch = plr.Character or (cf and cf:FindFirstChild(plr.Name)); local isAlly = isAllyOrTeammate(plr)
				if ch and isAlive(ch) and (Config.ESPShowAllies or not isAlly) then
					local r, h = getRoot(ch), getHum(ch)
					if r and h then
						seen[ch] = true; local gui = State.ESPObjects[ch]; if not gui or not gui.Parent then gui = createESP(ch, r, true) end
						local pvpOff = not isPlayerPvPEnabled(plr, ch)
						local tag = (isAlly and " [ALLY]" or "") .. (pvpOff and " [PvP OFF]" or "") .. (ch == State.ActiveRival and " [RIVAL]" or "") .. (isTargetStunnedOrFrozen(ch) and " [FROZEN]" or "")
						gui.Adornee = r; gui.InfoLabel.TextColor3 = isAlly and Color3.fromRGB(110, 255, 160) or (pvpOff and Color3.fromRGB(180, 180, 180) or Color3.fromRGB(255, 110, 110))
						gui.InfoLabel.Text = string.format("%s • %.0fm%s", plr.DisplayName, (r.Position - lr.Position).Magnitude, tag)
						gui.HealthBack.Visible = true; gui.HealthBack.HealthFill.Size = UDim2.fromScale(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 1)
					end
				end
			end
		end
	end
	if Config.EnemyESP then
		local en = Workspace:FindFirstChild("Enemies")
		if en then
			local list = {}; for _, n in ipairs(en:GetChildren()) do if isAlive(n) then local r = getRoot(n); if r then table.insert(list, { m = n, r = r, d = (r.Position - lr.Position).Magnitude }) end end end
			table.sort(list, function(a, b) return a.d < b.d end)
			for i = 1, math.min(#list, 8) do
				local it = list[i]; local h = getHum(it.m); seen[it.m] = true
				local gui = State.ESPObjects[it.m]; if not gui or not gui.Parent then gui = createESP(it.m, it.r, false) end
				gui.Adornee = it.r; gui.InfoLabel.TextColor3 = Color3.fromRGB(130, 220, 255); gui.InfoLabel.Text = string.format("[Enemy] %s • %.0fm", it.m.Name, it.d)
				gui.HealthBack.Visible = true; if h then gui.HealthBack.HealthFill.Size = UDim2.fromScale(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 1) end
			end
		end
	end
	if Config.NpcESP then
		local npcs = Workspace:FindFirstChild("NPCs")
		if npcs then
			local list = {}; for _, n in ipairs(npcs:GetChildren()) do if n:IsA("Model") then local r = getRoot(n); if r then table.insert(list, { m = n, r = r, d = (r.Position - lr.Position).Magnitude }) end end end
			table.sort(list, function(a, b) return a.d < b.d end)
			for i = 1, math.min(#list, 8) do
				local it = list[i]; seen[it.m] = true
				local gui = State.ESPObjects[it.m]; if not gui or not gui.Parent then gui = createESP(it.m, it.r, false) end
				gui.Adornee = it.r; gui.InfoLabel.TextColor3 = Color3.fromRGB(255, 220, 100); gui.InfoLabel.Text = string.format("[NPC] %s • %.0fm", it.m.Name, it.d); gui.HealthBack.Visible = false
			end
		end
	end
	for m in pairs(State.ESPObjects) do if not seen[m] or not m.Parent then removeESP(m) end end
end

-- CONFIG SAVE / LOAD
local function unpackDropVal(v) if type(v) == "table" then return tostring(v[1] or v.Title or v.Name or "") end; return tostring(v or "") end
local function sanitizeName(s) return string.gsub(string.gsub(unpackDropVal(s), "[^%w_%-]", ""), "^%s*(.-)%s*$", "%1") end
local function ensureCfgFolder() if type(makefolder) == "function" then pcall(function() if type(isfolder) ~= "function" or not isfolder(State.CfgFolder) then makefolder(State.CfgFolder) end end) end end
local function scanConfigs()
	ensureCfgFolder(); local list, seen = {}, {}
	if type(listfiles) == "function" then local ok, f = pcall(function() return listfiles(State.CfgFolder) end); if ok and type(f) == "table" then for _, p in ipairs(f) do local fn = string.match(tostring(p), "([^/\\]+)%.json$"); if fn and not seen[fn] then seen[fn] = true; table.insert(list, fn) end end end end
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
	local okJ, dec = pcall(function() return HttpService:JSONDecode(raw) end)
	if not okJ or type(dec) ~= "table" then return nil end
	State.IsLoading = true
	for k, v in pairs(dec) do
		if Config[k] ~= nil and type(Config[k]) == type(v) then
			Config[k] = v
			if Controls[k] then pcall(function() if Controls[k].Set then Controls[k]:Set(v) elseif Controls[k].Select then Controls[k]:Select(v) end end) end
		end
	end
	local okC, steps = pcall(function() return HttpService:JSONDecode(Config.ComboData) end)
	local validSteps = {}
	if okC and type(steps) == "table" then
		for _, step in ipairs(steps) do
			if type(step) == "table"
				and (step.Tool == "Blox Fruit" or step.Tool == "Sword" or step.Tool == "Melee" or step.Tool == "Gun")
				and type(step.Key) == "string" and SkillKeyCodes[string.upper(step.Key)]
				and tonumber(step.Delay) then
				table.insert(validSteps, { Tool = step.Tool, Key = string.upper(step.Key), Delay = math.clamp(tonumber(step.Delay), 0.15, 2.0) })
			end
		end
	end
	State.ComboSteps = validSteps
	State.ComboStepIdx = 1
	refreshComboDisplay()
	State.IsLoading = false
	State.SelectedCfg = name
	applyAdvancedLagOptimizer(Config.LagOptimization)
	updateESP()
	return name
end
local function deleteConfigNamed(rawName)
	local name = sanitizeName(rawName); if name == "" or name == "None" then name = sanitizeName(State.SelectedCfg) end; if name == "" or name == "None" then return false end
	State.CfgMemory[name] = nil; if type(delfile) == "function" and type(isfile) == "function" and isfile(State.CfgFolder .. "/" .. name .. ".json") then pcall(delfile, State.CfgFolder .. "/" .. name .. ".json") end
	if State.SelectedCfg == name then State.SelectedCfg = "" end; scanConfigs(); return true
end

-- WINDUI WINDOW
local function uiSafe(fn) local ok, res = pcall(fn); return ok and res or nil end
local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
local windowWidth = math.clamp(viewport.X - 24, 300, 520)
local windowHeight = math.clamp(viewport.Y - 32, 300, 620)
local Window = WindUI:CreateWindow({ Title = "TEFECİ HUB • ULTRA SMART", Icon = "sword", Author = "Mobile Touch Fix • AI v2 • Survival", Folder = "TefeciHub_BF", Size = UDim2.fromOffset(windowWidth, windowHeight), Theme = "Dark" })
local TabCombat = Window:Tab({ Title = "Combat", Icon = "swords" })
local TabCombo  = Window:Tab({ Title = "Combo Builder", Icon = "layers" })
local TabSkills = Window:Tab({ Title = "Aim & ESP", Icon = "crosshair" })
local TabHaki   = Window:Tab({ Title = "Haki & V3/V4", Icon = "shield" })
local TabSafe   = Window:Tab({ Title = "Safe & Ally", Icon = "zap" })
local TabSystem = Window:Tab({ Title = "System", Icon = "settings" })

local StatusPara = uiSafe(function() return TabCombat:Paragraph({ Title = "Combat Status", Desc = "STANDBY • PvP: OFF • Kills: 0" }) end)
local HakiPara   = uiSafe(function() return TabHaki:Paragraph({ Title = "Haki & Race Status", Desc = "Buso: OFF | V3: OFF | V4: OFF" }) end)
Controls.ComboPreview = uiSafe(function() return TabCombo:Paragraph({ Title = "Active Skill Combo", Desc = "" }) end)

uiSafe(function() TabCombat:Button({ Title = "⚡ Quick Enable Skill PvP (No M1)", Callback = function()
	Config.NoM1 = false; Config.AutoAttack = false; Config.AutoEnablePvP = true; Config.SmartRivalLock = true; Config.SilentAim = true; Config.AutoCombo = true; Config.AutoSmartDash = true; Config.AutoMultiJump = true; Config.AutoCriticalEscape = true; Config.AutoAirPvP = true
	for _, k in ipairs({ "AutoEnablePvP", "SmartRivalLock", "SilentAim", "AutoCombo", "AutoSmartDash", "AutoMultiJump", "AutoCriticalEscape", "AutoAirPvP" }) do if Controls[k] and Controls[k].Set then pcall(function() Controls[k]:Set(true) end) end end
	if Controls.AutoAttack and Controls.AutoAttack.Set then pcall(function() Controls.AutoAttack:Set(false) end) end
	generateBestComboForLoadout(); scheduleAutoSave(); WindUI:Notify({ Title = "Skill PvP", Content = "AI v2 + Survival + Mobile Fix enabled!", Duration = 2.5 })
end }) end)
Controls.NoM1 = uiSafe(function() return TabCombat:Toggle({ Title = "Disable Auto M1 (Manual M1 Still Works)", Value = Config.NoM1, Callback = function(v) Config.NoM1 = v; if v then Config.AutoAttack = false; if Controls.AutoAttack and Controls.AutoAttack.Set then pcall(function() Controls.AutoAttack:Set(false) end) end end; scheduleAutoSave() end }) end)
Controls.MobileNoKeySteal = uiSafe(function() return TabCombat:Toggle({ Title = "Mobile Touch Fix (No Button Lock)", Value = Config.MobileNoKeySteal, Callback = function(v) Config.MobileNoKeySteal = v; scheduleAutoSave() end }) end)
Controls.AutoEnablePvP = uiSafe(function() return TabCombat:Toggle({ Title = "Auto Enable PvP", Value = Config.AutoEnablePvP, Callback = function(v) Config.AutoEnablePvP = v; scheduleAutoSave() end }) end)
Controls.SmartRivalLock = uiSafe(function() return TabCombat:Toggle({ Title = "Ultra Smart Rival Lock", Value = Config.SmartRivalLock, Callback = function(v) Config.SmartRivalLock = v; if not v then State.ActiveRival = nil end; scheduleAutoSave() end }) end)
Controls.AutoAirPvP = uiSafe(function() return TabCombat:Toggle({ Title = "Air PvP Tracking (Auto Jump)", Value = Config.AutoAirPvP, Callback = function(v) Config.AutoAirPvP = v; scheduleAutoSave() end }) end)
Controls.AutoAttack = uiSafe(function() return TabCombat:Toggle({ Title = "Auto Attack (M1)", Value = Config.AutoAttack, Callback = function(v) Config.AutoAttack = v; if v then Config.NoM1 = false; if Controls.NoM1 and Controls.NoM1.Set then pcall(function() Controls.NoM1:Set(false) end) end end; scheduleAutoSave() end }) end)
Controls.KillAura = uiSafe(function() return TabCombat:Toggle({ Title = "Kill Aura (M1)", Value = Config.KillAura, Callback = function(v) Config.KillAura = v; scheduleAutoSave() end }) end)
Controls.PrioritizePlayers = uiSafe(function() return TabCombat:Toggle({ Title = "Prioritize Players Over NPCs", Value = Config.PrioritizePlayers, Callback = function(v) Config.PrioritizePlayers = v; scheduleAutoSave() end }) end)
Controls.AutoFlashStepBehind = uiSafe(function() return TabCombat:Toggle({ Title = "Silent Flash Step Behind (R)", Value = Config.AutoFlashStepBehind, Callback = function(v) Config.AutoFlashStepBehind = v; scheduleAutoSave() end }) end)
Controls.FlashStepDist = uiSafe(function() return TabCombat:Slider({ Title = "Flash Step Distance", Value = { Min = 2, Max = 10, Default = Config.FlashStepDist }, Step = 0.5, Callback = function(v) Config.FlashStepDist = v; scheduleAutoSave() end }) end)
Controls.AutoPunishFrozen = uiSafe(function() return TabCombat:Toggle({ Title = "Auto Punish Frozen", Value = Config.AutoPunishFrozen, Callback = function(v) Config.AutoPunishFrozen = v; scheduleAutoSave() end }) end)
Controls.WeaponType = uiSafe(function() return TabCombat:Dropdown({ Title = "Weapon Type", Values = { "Blox Fruit", "Melee", "Sword", "Gun", "All" }, Value = Config.WeaponType, Callback = function(v) Config.WeaponType = unpackDropVal(v); scheduleAutoSave() end }) end)
Controls.TargetType = uiSafe(function() return TabCombat:Dropdown({ Title = "Target Type", Values = { "Players", "NPCs", "Both" }, Value = Config.TargetType, Callback = function(v) Config.TargetType = unpackDropVal(v); scheduleAutoSave() end }) end)
Controls.TargetPriority = uiSafe(function() return TabCombat:Dropdown({ Title = "Target Priority", Values = { "Closest", "LowestHP" }, Value = Config.TargetPriority, Callback = function(v) Config.TargetPriority = unpackDropVal(v); scheduleAutoSave() end }) end)
Controls.AttackRange = uiSafe(function() return TabCombat:Slider({ Title = "360° Target Range", Value = { Min = 15, Max = 150, Default = Config.AttackRange }, Step = 5, Callback = function(v) Config.AttackRange = v; scheduleAutoSave() end }) end)
Controls.AutoSmartDash = uiSafe(function() return TabCombat:Toggle({ Title = "Always Smart Auto Dash", Value = Config.AutoSmartDash, Callback = function(v) Config.AutoSmartDash = v; scheduleAutoSave() end }) end)
Controls.AutoMultiJump = uiSafe(function() return TabCombat:Toggle({ Title = "Anti-Sandwich Jump + Dash", Value = Config.AutoMultiJump, Callback = function(v) Config.AutoMultiJump = v; scheduleAutoSave() end }) end)
Controls.AutoCriticalEscape = uiSafe(function() return TabCombat:Toggle({ Title = "Critical HP Escape (<25%)", Value = Config.AutoCriticalEscape, Callback = function(v) Config.AutoCriticalEscape = v; scheduleAutoSave() end }) end)
Controls.AutoSkillEvade = uiSafe(function() return TabCombat:Toggle({ Title = "Auto Skill Evade (Burst)", Value = Config.AutoSkillEvade, Callback = function(v) Config.AutoSkillEvade = v; scheduleAutoSave() end }) end)
Controls.DashHealthThreshold = uiSafe(function() return TabCombat:Slider({ Title = "Smart Dash HP %", Value = { Min = 15, Max = 85, Default = Config.DashHealthThreshold }, Step = 5, Callback = function(v) Config.DashHealthThreshold = v; scheduleAutoSave() end }) end)

Controls.AutoCombo = uiSafe(function() return TabCombo:Toggle({ Title = "Enable Smart Auto Combo", Value = Config.AutoCombo, Callback = function(v) Config.AutoCombo = v; State.ComboStepIdx = 1; scheduleAutoSave() end }) end)
Controls.ComboOnlyFrozen = uiSafe(function() return TabCombo:Toggle({ Title = "Only Combo When Frozen", Value = Config.ComboOnlyFrozen, Callback = function(v) Config.ComboOnlyFrozen = v; scheduleAutoSave() end }) end)
Controls.AutoGenComboOnLoad = uiSafe(function() return TabCombo:Toggle({ Title = "Auto Generate From Loadout", Value = Config.AutoGenComboOnLoad, Callback = function(v) Config.AutoGenComboOnLoad = v; scheduleAutoSave() end }) end)
uiSafe(function() TabCombo:Button({ Title = "Generate Best Skill Combo", Callback = function() local ld = generateBestComboForLoadout(); scheduleAutoSave(); WindUI:Notify({ Title = "Combo", Content = ld .. " generated!", Duration = 3 }) end }) end)
uiSafe(function() TabCombo:Dropdown({ Title = "Manual Step Tool", Values = { "Blox Fruit", "Sword", "Melee", "Gun" }, Value = State.BuildTool, Callback = function(v) State.BuildTool = unpackDropVal(v) end }) end)
uiSafe(function() TabCombo:Dropdown({ Title = "Manual Step Key", Values = { "V", "C", "X", "Z", "F" }, Value = State.BuildKey, Callback = function(v) State.BuildKey = unpackDropVal(v) end }) end)
uiSafe(function() TabCombo:Slider({ Title = "Manual Step Delay (s)", Value = { Min = 0.15, Max = 1.50, Default = State.BuildDelay }, Step = 0.05, Callback = function(v) State.BuildDelay = v end }) end)
uiSafe(function() TabCombo:Button({ Title = "+ Add Combo Step", Callback = function() table.insert(State.ComboSteps, { Tool = State.BuildTool, Key = State.BuildKey, Delay = State.BuildDelay }); refreshComboDisplay(); scheduleAutoSave() end }) end)
uiSafe(function() TabCombo:Button({ Title = "- Remove Last Step", Callback = function() if #State.ComboSteps > 0 then table.remove(State.ComboSteps); State.ComboStepIdx = 1; refreshComboDisplay(); scheduleAutoSave() end end }) end)
uiSafe(function() TabCombo:Button({ Title = "Clear All Steps", Callback = function() State.ComboSteps = {}; State.ComboStepIdx = 1; refreshComboDisplay(); scheduleAutoSave() end }) end)

Controls.DynamicCamLock = uiSafe(function() return TabSkills:Toggle({ Title = "Dynamic Camera Lock", Value = Config.DynamicCamLock, Callback = function(v) Config.DynamicCamLock = v; scheduleAutoSave() end }) end)
Controls.CamSmoothness = uiSafe(function() return TabSkills:Slider({ Title = "Camera Smoothness", Value = { Min = 0.08, Max = 1.0, Default = Config.CamSmoothness }, Step = 0.02, Callback = function(v) Config.CamSmoothness = v; scheduleAutoSave() end }) end)
Controls.CamLockOnlyInCombat = uiSafe(function() return TabSkills:Toggle({ Title = "CamLock Only In Combat", Value = Config.CamLockOnlyInCombat, Callback = function(v) Config.CamLockOnlyInCombat = v; scheduleAutoSave() end }) end)
Controls.SilentAim = uiSafe(function() return TabSkills:Toggle({ Title = "Pro Silent Aim (Mouse + Remote)", Value = Config.SilentAim, Callback = function(v) Config.SilentAim = v; if v then setupSilentMouseHook(); setupSilentNamecallHook() end; scheduleAutoSave() end }) end)
Controls.SilentAimPrediction = uiSafe(function() return TabSkills:Slider({ Title = "Silent Aim Prediction", Value = { Min = 0, Max = 0.35, Default = Config.SilentAimPrediction }, Step = 0.01, Callback = function(v) Config.SilentAimPrediction = v; scheduleAutoSave() end }) end)
Controls.HitboxExpander = uiSafe(function() return TabSkills:Toggle({ Title = "Hitbox Expander", Value = Config.HitboxExpander, Callback = function(v) Config.HitboxExpander = v; if not v then restoreHitboxes() end; scheduleAutoSave() end }) end)
Controls.HitboxSize = uiSafe(function() return TabSkills:Slider({ Title = "Hitbox Size", Value = { Min = 4, Max = 35, Default = Config.HitboxSize }, Step = 1, Callback = function(v) Config.HitboxSize = v; scheduleAutoSave() end }) end)
Controls.AutoSkill = uiSafe(function() return TabSkills:Toggle({ Title = "Auto Skill", Value = Config.AutoSkill, Callback = function(v) Config.AutoSkill = v; scheduleAutoSave() end }) end)
Controls.SkillMode = uiSafe(function() return TabSkills:Dropdown({ Title = "Skill Mode", Values = { "Cycle All", "Single Key" }, Value = Config.SkillMode, Callback = function(v) Config.SkillMode = unpackDropVal(v); scheduleAutoSave() end }) end)
Controls.SelectedSkillKey = uiSafe(function() return TabSkills:Dropdown({ Title = "Single Skill Key", Values = SkillKeys, Value = Config.SelectedSkillKey, Callback = function(v) Config.SelectedSkillKey = unpackDropVal(v); scheduleAutoSave() end }) end)
Controls.SkillInterval = uiSafe(function() return TabSkills:Slider({ Title = "Skill Interval (s)", Value = { Min = 0.20, Max = 3.0, Default = Config.SkillInterval }, Step = 0.05, Callback = function(v) Config.SkillInterval = v; scheduleAutoSave() end }) end)
Controls.TargetHighlight = uiSafe(function() return TabSkills:Toggle({ Title = "Target Highlight", Value = Config.TargetHighlight, Callback = function(v) Config.TargetHighlight = v; if not v then updateTargetHighlight(nil) end; scheduleAutoSave() end }) end)
Controls.PlayerESP = uiSafe(function() return TabSkills:Toggle({ Title = "Player ESP (Unlimited)", Value = Config.PlayerESP, Callback = function(v) Config.PlayerESP = v; updateESP(); scheduleAutoSave() end }) end)
Controls.ESPShowAllies = uiSafe(function() return TabSkills:Toggle({ Title = "Show Allies in Player ESP", Value = Config.ESPShowAllies, Callback = function(v) Config.ESPShowAllies = v; updateESP(); scheduleAutoSave() end }) end)
Controls.EnemyESP = uiSafe(function() return TabSkills:Toggle({ Title = "Enemy / Boss ESP", Value = Config.EnemyESP, Callback = function(v) Config.EnemyESP = v; updateESP(); scheduleAutoSave() end }) end)
Controls.NpcESP = uiSafe(function() return TabSkills:Toggle({ Title = "Friendly / Quest NPC ESP", Value = Config.NpcESP, Callback = function(v) Config.NpcESP = v; updateESP(); scheduleAutoSave() end }) end)

Controls.AutoBusoHaki = uiSafe(function() return TabHaki:Toggle({ Title = "Auto Buso Haki (Aura)", Value = Config.AutoBusoHaki, Callback = function(v) Config.AutoBusoHaki = v; scheduleAutoSave() end }) end)
Controls.AutoInstinct = uiSafe(function() return TabHaki:Toggle({ Title = "Auto Instinct (Ken Always On)", Value = Config.AutoInstinct, Callback = function(v) Config.AutoInstinct = v; scheduleAutoSave() end }) end)
Controls.SmartKenTrick = uiSafe(function() return TabHaki:Toggle({ Title = "Smart Ken Trick", Value = Config.SmartKenTrick, Callback = function(v) Config.SmartKenTrick = v; scheduleAutoSave() end }) end)
Controls.HideInstinctUI = uiSafe(function() return TabHaki:Toggle({ Title = "Hide Instinct UI & Blur", Value = Config.HideInstinctUI, Callback = function(v) Config.HideInstinctUI = v; if v then applyHideInstinctUI() end; scheduleAutoSave() end }) end)
Controls.AutoRaceV3 = uiSafe(function() return TabHaki:Toggle({ Title = "Auto Race V3 (Tool + Remote + T)", Value = Config.AutoRaceV3, Callback = function(v) Config.AutoRaceV3 = v; scheduleAutoSave() end }) end)
Controls.AutoRaceV4 = uiSafe(function() return TabHaki:Toggle({ Title = "Auto Race V4 (Tool + Remote + Y)", Value = Config.AutoRaceV4, Callback = function(v) Config.AutoRaceV4 = v; scheduleAutoSave() end }) end)
Controls.HakiCheckInterval = uiSafe(function() return TabHaki:Slider({ Title = "Haki/Race Check (s)", Value = { Min = 0.4, Max = 5.0, Default = Config.HakiCheckInterval }, Step = 0.1, Callback = function(v) Config.HakiCheckInterval = v; scheduleAutoSave() end }) end)

Controls.PauseInSafeZone = uiSafe(function() return TabSafe:Toggle({ Title = "Auto Pause In SafeZone", Value = Config.PauseInSafeZone, Callback = function(v) Config.PauseInSafeZone = v; scheduleAutoSave() end }) end)
Controls.SkipSafeZoneTargets = uiSafe(function() return TabSafe:Toggle({ Title = "Skip SafeZone Targets (Predictive)", Value = Config.SkipSafeZoneTargets, Callback = function(v) Config.SkipSafeZoneTargets = v; scheduleAutoSave() end }) end)
Controls.SkipPvPOffTargets = uiSafe(function() return TabSafe:Toggle({ Title = "Skip PvP OFF Players", Value = Config.SkipPvPOffTargets, Callback = function(v) Config.SkipPvPOffTargets = v; scheduleAutoSave() end }) end)
Controls.SkipAllies = uiSafe(function() return TabSafe:Toggle({ Title = "Skip Allies / Crew / Marines", Value = Config.SkipAllies, Callback = function(v) Config.SkipAllies = v; table.clear(State.AllyCache); scheduleAutoSave() end }) end)
Controls.SkipFriends = uiSafe(function() return TabSafe:Toggle({ Title = "Skip Roblox Friends", Value = Config.SkipFriends, Callback = function(v) Config.SkipFriends = v; table.clear(State.AllyCache); scheduleAutoSave() end }) end)
Controls.AntiStun = uiSafe(function() return TabSafe:Toggle({ Title = "Anti-Stun & Anti-Knockback", Value = Config.AntiStun, Callback = function(v) Config.AntiStun = v; scheduleAutoSave() end }) end)
Controls.AntiAFK = uiSafe(function() return TabSafe:Toggle({ Title = "Anti-AFK (Prevent Idle Kick)", Value = Config.AntiAFK, Callback = function(v) Config.AntiAFK = v; scheduleAutoSave() end }) end)

Controls.Language = uiSafe(function() return TabSystem:Dropdown({ Title = "Language (14+ Flags / Lipis)", Values = LangOptions, Value = Config.Language, Callback = function(v) Config.Language = unpackDropVal(v); scheduleAutoSave() end }) end)
Controls.LagOptimization = uiSafe(function() return TabSystem:Toggle({ Title = "Ultra FPS Optimizer", Value = Config.LagOptimization, Callback = function(v) Config.LagOptimization = v; applyAdvancedLagOptimizer(v); scheduleAutoSave() end }) end)
Controls.AutoLagOptimizer = uiSafe(function() return TabSystem:Toggle({ Title = "Auto Lag Optimizer (FPS < 35)", Value = Config.AutoLagOptimizer, Callback = function(v) Config.AutoLagOptimizer = v; scheduleAutoSave() end }) end)
Controls.DynamicFPSScaler = uiSafe(function() return TabSystem:Toggle({ Title = "Dynamic FPS Scaler (ESP/UI)", Value = Config.DynamicFPSScaler, Callback = function(v) Config.DynamicFPSScaler = v; scheduleAutoSave() end }) end)
Controls.AutoSaveConfig = uiSafe(function() return TabSystem:Toggle({ Title = "Auto Save Config", Value = Config.AutoSaveConfig, Callback = function(v) Config.AutoSaveConfig = v; if v then scheduleAutoSave() end end }) end)
Controls.AutoLoadConfig = uiSafe(function() return TabSystem:Toggle({ Title = "Auto Load Config", Value = Config.AutoLoadConfig, Callback = function(v) Config.AutoLoadConfig = v; scheduleAutoSave() end }) end)

scanConfigs()
Controls.SavedConfig = uiSafe(function() return TabSystem:Dropdown({ Title = "Saved Configs", Values = #State.CfgList > 0 and State.CfgList or { "None" }, Value = State.CfgList[1] or "None", Callback = function(v) local s = sanitizeName(v); if s ~= "" and s ~= "None" then State.SelectedCfg = s end end }) end)
uiSafe(function() TabSystem:Input({ Title = "Config Name (Empty = Auto)", Placeholder = "e.g. Fruit_Combo", Callback = function(t) State.InputCfgName = tostring(t or "") end }) end)
uiSafe(function() TabSystem:Button({ Title = "Create / Save Config", Callback = function() local nm = saveConfigNamed(State.InputCfgName); if nm then WindUI:Notify({ Title = "Config", Content = "Saved: " .. nm, Duration = 2 }) end end }) end)
uiSafe(function() TabSystem:Button({ Title = "Load Selected Config", Callback = function() local nm = loadConfigNamed(State.SelectedCfg); WindUI:Notify({ Title = "Config", Content = nm and ("Loaded: " .. nm) or "Not found!", Duration = 2 }) end }) end)
uiSafe(function() TabSystem:Button({ Title = "Delete Selected Config", Callback = function() if deleteConfigNamed(State.SelectedCfg) then WindUI:Notify({ Title = "Config", Content = "Deleted!", Duration = 2 }) end end }) end)

local function unloadHub()
	if Config.AutoSaveConfig then pcall(function() saveConfigNamed(State.SelectedCfg) end) end
	applyAdvancedLagOptimizer(false)
	State.Running = false; pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end); restoreHitboxes(); updateTargetHighlight(nil)
	for _, c in ipairs(State.Conns) do pcall(function() c:Disconnect() end) end; State.Conns = {}
	for _, th in ipairs(State.Threads) do if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end end; State.Threads = {}
	for m in pairs(State.ESPObjects) do removeESP(m) end
	pcall(function() Window:Destroy() end); if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub
uiSafe(function() TabSystem:Button({ Title = "Unload Hub", Callback = unloadHub }) end)

-- STARTUP
pcall(function() VirtualUser:CaptureController() end)
applyAdvancedLagOptimizer(Config.LagOptimization); hookSafeZoneFolder(); hookSafeZoneNotifications()
if LP then addConn(LP.Idled:Connect(function() if State.Running and Config.AntiAFK then pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end) end end)) end

local function clearCombatLocksOnDeath()
	State.CurrentTarget = nil; State.ActiveRival = nil; State.TargetName = "None"
	State.LastDamageTime = 0; State.KenUntil = 0; State.InCombat = false
	State.DeadLockUntil = tick() + 4.5
	table.clear(State.ThreatMap); restoreHitboxes(); updateTargetHighlight(nil)
end

local function hookDamageDash(char)
	local hum = getHum(char); if not hum then return end; State.LastHealth = hum.Health
	addConn(hum.Died:Connect(function()
		if State.Running then clearCombatLocksOnDeath() end
	end))
	addConn(hum.HealthChanged:Connect(function(newHp)
		if not State.Running then return end
		if newHp <= 0 then clearCombatLocksOnDeath(); return end
		if State.LastHealth and newHp < State.LastHealth and tick() >= State.DeadLockUntil then
			local dmg = State.LastHealth - newHp; State.LastDamageTime = tick(); State.KenUntil = tick() + 1.8
			local attacker = Config.SmartRivalLock and detectAttackerOnDamage() or nil
			local hpPct, burstPct = (newHp / math.max(hum.MaxHealth, 1)) * 100, (dmg / math.max(hum.MaxHealth, 1)) * 100
			if Config.AutoCriticalEscape and hpPct <= Config.CriticalHPPercent then
				doSmartJump()
				doSmartGameDash("ESCAPE", attacker, getNearbyTargets())
			elseif Config.AutoSkillEvade and burstPct >= 8 then
				doSmartJump()
				doSmartGameDash("STRAFE", attacker)
			elseif Config.AutoSmartDash then
				if hpPct <= Config.DashHealthThreshold then doSmartGameDash("LOW HP", attacker)
				else doSmartGameDash("STRAFE", attacker) end
			end
		end
		State.LastHealth = newHp
	end))
end
if LP and LP.Character then hookDamageDash(LP.Character) end
if LP then addConn(LP.CharacterAdded:Connect(function(c)
	if State.Running then
		clearCombatLocksOnDeath()
		State.DeadLockUntil = 0
		State.LastCachedTool = nil
		task.wait(0.25); hookDamageDash(c)
	end
end)) end

setupSilentMouseHook(); setupSilentNamecallHook(); setupDynamicCamLock()
if Config.AutoLoadConfig and type(readfile) == "function" and type(isfile) == "function" and isfile(State.CfgLastFile) then
	local okL, last = pcall(readfile, State.CfgLastFile); if okL and type(last) == "string" then loadConfigNamed(last) end
end
if Config.AutoGenComboOnLoad or #State.ComboSteps == 0 then generateBestComboForLoadout() end

local frames, lastTick = 0, os.clock()
addConn(RunService.RenderStepped:Connect(function()
	if not State.Running then return end
	frames = frames + 1; local now = os.clock()
	if now - lastTick >= 1 then
		local fps = math.floor(frames / (now - lastTick) + 0.5); State.Fps = fps; frames = 0; lastTick = now
		local pingOk, pingValue = pcall(function()
			local network = Stats:FindFirstChild("Network")
			local serverStats = network and network:FindFirstChild("ServerStatsItem")
			local dataPing = serverStats and serverStats:FindFirstChild("Data Ping")
			return dataPing and dataPing:GetValue() or nil
		end)
		if pingOk and type(pingValue) == "number" then State.PingMs = math.max(0, math.floor(pingValue + 0.5)) end
		if Config.AutoLagOptimizer and not Config.LagOptimization and fps > 0 and fps < 35 then
			State.LowFpsStreak = State.LowFpsStreak + 1
			if State.LowFpsStreak >= 2 then State.LowFpsStreak = 0; Config.LagOptimization = true; pcall(function() Controls.LagOptimization:Set(true) end); applyAdvancedLagOptimizer(true) end
		else State.LowFpsStreak = 0 end
	end
end))

addConn(RunService.Heartbeat:Connect(function()
	if not State.Running then return end
	local lc = LP and LP.Character; local hum = getHum(lc); local lr = getRoot(lc)
	if not lc or not hum or not lr or hum.Health <= 0 or hum.Sit or tick() < State.DeadLockUntil then
		if State.CurrentTarget ~= nil then State.CurrentTarget = nil; State.TargetName = "None"; updateTargetHighlight(nil) end
		return
	end
	if Config.AntiStun and not isLocalSwimming() then
		-- Do not modify humanoid control state while swimming; the game owns water movement.
		if hum.PlatformStand then hum.PlatformStand = false end
	end
	local now = tick(); if now - State.LastHeartbeatScan < 0.06 then return end; State.LastHeartbeatScan = now
	State.InSafeZone = isLocalPlayerInSafeZone()
	if Config.PauseInSafeZone and State.InSafeZone then
		if State.CurrentTarget ~= nil or State.ActiveRival ~= nil then
			State.CurrentTarget = nil; State.ActiveRival = nil; State.TargetName = "None"; updateTargetHighlight(nil)
		end
		return
	end
	if State.CurrentTarget and (not isAlive(State.CurrentTarget) or isTradingOrSitting(State.CurrentTarget) or (Config.SkipSafeZoneTargets and isCharInSafeZone(State.CurrentTarget))) then
		State.CurrentTarget = nil; State.TargetName = "None"; updateTargetHighlight(nil)
	end
	if State.ActiveRival and (not isAlive(State.ActiveRival) or isTradingOrSitting(State.ActiveRival)) then State.ActiveRival = nil end
	if (Config.TargetType == "Players" or Config.TargetType == "Both") and Config.PrioritizePlayers then
		local bestC, bestD = nil, Config.AttackRange
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and plr.Character and not isAllyOrTeammate(plr) then
				local pc = plr.Character; local pr = getRoot(pc)
				if pr and isAlive(pc) and not isTradingOrSitting(pc) and not (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, pc)) then
					local d = (pr.Position - lr.Position).Magnitude
					if d <= bestD and not (Config.SkipSafeZoneTargets and isCharInSafeZone(pc)) then bestD = d; bestC = pc end
				end
			end
		end
		if bestC and State.CurrentTarget ~= bestC then State.CurrentTarget = bestC; State.TargetName = bestC.Name; State.TargetDist = math.floor(bestD * 10 + 0.5) / 10; updateTargetHighlight(bestC, bestC == State.ActiveRival) end
	end
end))

spawnLoop(function()
	while State.Running do
		updatePlayerZoneAndPvPState()
		local lc = LP and LP.Character; local hum = getHum(lc); local lr = getRoot(lc)
		if lc and hum and lr and hum.Health > 0 and not hum.Sit and tick() >= State.DeadLockUntil then
			if Config.PauseInSafeZone and State.InSafeZone then
				applyHitboxExpander({}); updateTargetHighlight(nil); State.CurrentTarget = nil; State.NearbyEnemyCount = 0; State.Status = "SAFE ZONE • PROTECTED"
			else
				local targets = getNearbyTargets(); applyHitboxExpander(targets); local top = targets[1]; State.NearbyEnemyCount = #targets
				if top and isAlive(top.model) and not (top.isPlayer and isTradingOrSitting(top.model)) then
					local target = top.model; State.CurrentTarget = target; State.TargetName = target.Name
					State.TargetDist = math.floor(top.dist * 10 + 0.5) / 10; State.TargetHP = math.floor(top.hum.Health + 0.5); State.TargetFrozen = top.frozen
					updateTargetHighlight(target, top.isRival)

					if Config.AutoAirPvP and (top.hum.FloorMaterial == Enum.Material.Air or (top.root.Position.Y - lr.Position.Y) > 8) then
						doSmartJump()
					end

					local hpPct = (hum.Health / math.max(hum.MaxHealth, 1)) * 100
					if Config.AutoCriticalEscape and hpPct <= Config.CriticalHPPercent then
						doSmartJump()
						doSmartGameDash("ESCAPE", target, targets)
						State.Status = "CRITICAL ESCAPE!"
					else
						if Config.AutoMultiJump and #targets >= 2 then doSmartJump(); if #targets >= 3 or top.dist < 22 then doSmartGameDash("MULTI", target, targets) end end
						if Config.AutoFlashStepBehind or (Config.AutoPunishFrozen and top.frozen) then doFlashStepBehind(target) end
						if Config.AutoSmartDash then
							if hpPct <= Config.DashHealthThreshold then doSmartGameDash("LOW HP", target)
							elseif top.dist > 22 and top.dist <= 65 then doSmartGameDash("GAP CLOSE", target)
							elseif top.dist < 18 and not top.frozen then doSmartGameDash("STRAFE", target) end
						end

						if Config.AutoCombo and #State.ComboSteps > 0 and (not Config.ComboOnlyFrozen or top.frozen) then
							local readyAt = top.frozen and math.min(State.NextComboAt, tick() + 0.12) or State.NextComboAt
							if tick() >= readyAt then
								local fired = false
								for _ = 1, #State.ComboSteps do
									local step = State.ComboSteps[State.ComboStepIdx]
									State.ComboStepIdx = (State.ComboStepIdx % #State.ComboSteps) + 1
									local rangeOk = step and ((step.Tool == "Blox Fruit") or (top.dist <= 35))
									if step and step.Key ~= "M1" and rangeOk and hasWeaponType(step.Tool) and isSkillReady(step.Key) then
										triggerBloxSkill(step.Key, step.Tool, target)
										State.NextComboAt = tick() + (tonumber(step.Delay) or 0.26) + (math.random() * 0.03)
										State.Status = (top.frozen and "PUNISH [" or "COMBO [") .. step.Tool .. " " .. step.Key .. "]"
										fired = true
										break
									end
								end
								if not fired then State.NextComboAt = tick() + 0.05 end
							end
						elseif Config.AutoSkill and (tick() - State.LastSkill >= Config.SkillInterval) then
							local k = Config.SelectedSkillKey
							if Config.SkillMode == "Cycle All" then for _ = 1, #SkillKeys do local cand = SkillKeys[State.SkillIdx]; State.SkillIdx = (State.SkillIdx % #SkillKeys) + 1; if isSkillReady(cand) then k = cand; break end end end
							if isSkillReady(k) and triggerBloxSkill(k, Config.WeaponType, target) then State.LastSkill = tick(); State.Status = "SKILL [" .. tostring(k) .. "]" end
						end

						if not Config.NoM1 and (Config.AutoAttack or Config.KillAura) then
							performRealAttack(target, targets, Config.WeaponType)
						end
					end
				else updateTargetHighlight(nil); State.CurrentTarget = nil; State.TargetName = "None"; State.TargetDist = 0; State.TargetHP = 0; State.TargetFrozen = false; State.Status = "STANDBY" end
			end
		else applyHitboxExpander({}); updateTargetHighlight(nil); State.CurrentTarget = nil; State.NearbyEnemyCount = 0 end
		task.wait(0.08)
	end
end)

-- PHASE 4: MEMORY CLEANUP LOOP (20s) + DYNAMIC FPS SCALING
spawnLoop(function()
	while State.Running do
		task.wait(20)
		if not State.Running then break end
		local now = tick()
		for m, exp in pairs(State.ThreatMap) do if not isAlive(m) or now > exp then State.ThreatMap[m] = nil end end
		for plr, c in pairs(State.AllyCache) do if not plr.Parent or now > c.exp then State.AllyCache[plr] = nil end end
		for m in pairs(State.ESPObjects) do if not m or not m.Parent or not isAlive(m) then removeESP(m) end end
	end
end)

spawnLoop(function() while State.Running do stepHakiRaceAndPvP(); task.wait(0.35) end end)
spawnLoop(function()
	while State.Running do
		if Config.PlayerESP or Config.EnemyESP or Config.NpcESP then pcall(updateESP) end
		local waitT = (Config.DynamicFPSScaler and State.Fps > 0 and State.Fps < 30) and 1.4 or 0.6
		task.wait(waitT)
	end
end)
spawnLoop(function()
	while State.Running do
		local waitT = (Config.DynamicFPSScaler and State.Fps > 0 and State.Fps < 30) and 1.4 or 0.8
		task.wait(waitT); if not State.Running then break end
		local frz = State.TargetFrozen and " [FROZEN!]" or ""; local rvl = (State.ActiveRival == State.CurrentTarget and State.CurrentTarget ~= nil) and " [RIVAL]" or ""
		if StatusPara then pcall(function() StatusPara:SetDesc(string.format("%s | NoM1: %s | PvP: %s | SafeZone: %s | Enemies: %d\nTarget: %s%s%s (%.1fm) | HP: %d | Kills: %d | FPS: %d | Ping: %dms",
			State.Status, Config.NoM1 and "YES" or "NO", State.InPvP and "ON" or "OFF", State.InSafeZone and "YES" or "NO", State.NearbyEnemyCount,
			State.TargetName, rvl, frz, State.TargetDist, State.TargetHP, State.Kills, State.Fps, State.PingMs)) end) end
		local c = LP and LP.Character; local buso = c and c:FindFirstChild("HasBuso") ~= nil
		local v4 = c and (c:FindFirstChild("RaceTransformed") ~= nil or c:GetAttribute("RaceTransformed") == true)
		local v4Status = v4 and "TRANSFORMED" or ((Config.AutoRaceV4 and c and isRaceV4Ready(c)) and "READY" or (Config.AutoRaceV4 and "CHARGING" or "OFF"))
		if HakiPara then pcall(function() HakiPara:SetDesc(string.format("Buso: %s | Ken: %s | V3: %s | V4: %s\nLang: %s", buso and "ACTIVE" or "OFF", Config.SmartKenTrick and "SMART" or (Config.AutoInstinct and "ON" or "OFF"), Config.AutoRaceV3 and "AUTO" or "OFF", v4Status, tostring(Config.Language))) end) end
	end
end)
