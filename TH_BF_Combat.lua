-- TF HUB | BLOX FRUITS COMBAT V.2 (OBSIDIAN DARK UI • DEEP SKILL SCAN FIX)
-- Zero M1/Button Lock • Busy Guard • Ice Safe • Clean __namecall • Logs + Skill Scanner

local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local LogService = game:GetService("LogService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer or (Players:GetPropertyChangedSignal("LocalPlayer"):Wait() and Players.LocalPlayer)
local PG = LP and (LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10))

local HUB_TAG = "_TFHub_BF_Combat_V2_Cleanup"
local CAM_BIND = "TFHubDynamicCamLock"

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env[HUB_TAG]) == "function" then pcall(env[HUB_TAG]) end

local hasHookMeta = type(env.hookmetamethod) == "function"
local hasNewCClosure = type(env.newcclosure) == "function"
local hasCheckCaller = type(env.checkcaller) == "function"
local hasNamecallMethod = type(env.getnamecallmethod) == "function"
local HooksSupported = hasHookMeta and hasNewCClosure and hasCheckCaller and hasNamecallMethod

env._TFHub_Hooks = env._TFHub_Hooks or { Index = false, Namecall = false, ActiveState = nil }

local SafeZoneKeywords = {
	"safe zone", "safezone", "güvenli", "guvenli", "saldırılamaz", "saldirilamaz", "zona segura",
	"zone sûre", "zone sure", "sichere zone", "безопасная зона", "منطقة آمنة", "zona aman", "vùng an toàn",
}
local AwakeningKeywords = {
	"awakening", "awaken", "uyanış", "uyanis", "uyan", "despertar", "éveil", "eveil", "erwachen",
	"пробуждение", "إيقاظ", "kebangkitan", "thức tỉnh", "ปลุกพลัง", "覚醒", "각성", "觉醒", "覺醒",
}

local FruitOpeners = {
	ice = { { "V", 0.40 }, { "C", 0.35 }, { "Z", 0.32 } },
	dough = { { "V", 0.42 }, { "X", 0.35 }, { "C", 0.35 } },
	kitsune = { { "C", 0.34 }, { "X", 0.34 }, { "Z", 0.32 } },
	portal = { { "Z", 0.35 }, { "X", 0.32 } },
	rumble = { { "X", 0.36 }, { "V", 0.42 }, { "C", 0.34 }, { "Z", 0.32 } },
	leopard = { { "Z", 0.32 }, { "X", 0.32 }, { "C", 0.32 } },
	["t-rex"] = { { "Z", 0.34 }, { "C", 0.36 }, { "X", 0.32 } },
	light = { { "V", 0.38 }, { "X", 0.34 }, { "C", 0.32 }, { "Z", 0.32 } },
	magma = { { "V", 0.38 }, { "Z", 0.34 }, { "C", 0.34 } },
	venom = { { "C", 0.36 }, { "X", 0.34 }, { "Z", 0.32 } },
	spirit = { { "V", 0.38 }, { "C", 0.35 }, { "X", 0.32 } },
	control = { { "Z", 0.32 }, { "C", 0.35 }, { "X", 0.34 } },
	dragon = { { "Z", 0.35 }, { "X", 0.38 }, { "C", 0.40 } },
	buddha = { { "Z", 0.35 } },
}
local SwordCombos = {
	["cursed dual katana"] = { { "Z", 0.34 }, { "X", 0.36 } }, cdk = { { "Z", 0.34 }, { "X", 0.36 } },
	["shark anchor"] = { { "Z", 0.34 }, { "X", 0.38 } }, ["spikey trident"] = { { "X", 0.34 }, { "Z", 0.36 } },
	yama = { { "X", 0.32 }, { "Z", 0.32 } }, tushita = { { "Z", 0.32 }, { "X", 0.34 } },
	["gravity cane"] = { { "Z", 0.34 }, { "X", 0.32 } }, ["fox lamp"] = { { "Z", 0.32 }, { "X", 0.34 } },
	["dark blade"] = { { "Z", 0.32 }, { "X", 0.34 } }, saber = { { "Z", 0.32 }, { "X", 0.32 } },
}
local StyleFinishers = {
	godhuman = { { "Z", 0.34 }, { "C", 0.36 }, { "X", 0.34 } },
	sanguine = { { "Z", 0.34 }, { "C", 0.34 }, { "X", 0.32 } },
	["dragon talon"] = { { "X", 0.34 }, { "Z", 0.34 }, { "C", 0.38 } },
	["electric claw"] = { { "C", 0.34 }, { "Z", 0.32 }, { "X", 0.34 } },
	["sharkman karate"] = { { "Z", 0.32 }, { "X", 0.34 }, { "C", 0.36 } },
	superhuman = { { "Z", 0.32 }, { "C", 0.34 }, { "X", 0.32 } },
}

local Config = {
	NoM1 = false, AutoAttack = false, AutoCombo = false, ComboOnlyFrozen = false,
	AutoSkill = false, SkillMode = "Cycle All", SelectedSkillKey = "Z", SkillInterval = 0.55,
	WeaponType = "Blox Fruit", TargetType = "Both", PrioritizePlayers = true, TargetPriority = "Closest",
	AttackRange = 110, AutoPunishFrozen = false, SmartRivalLock = true, ComboData = "[]",

	SilentAim = false, SilentAimPrediction = 0.14, DynamicCamLock = false, CamSmoothness = 0.28,
	CamLockOnlyInCombat = true, HitboxExpander = false, HitboxSize = 12,

	AutoSmartDash = false, AutoCriticalEscape = false, CriticalHPPercent = 25,
	AutoSkillEvade = false, DashHealthThreshold = 50, AutoAirPvP = false,
	AutoFlashStepBehind = false, FlashStepDist = 4.5,

	AutoEnablePvP = false, AutoBusoHaki = false, AutoInstinct = false, HideInstinctUI = false,
	AutoRaceV3 = false, AutoRaceV4 = false, HakiCheckInterval = 1.0, AntiStun = false,
	PauseInSafeZone = true, SkipSafeZoneTargets = true, SkipPvPOffTargets = true,
	SkipAllies = true, SkipFriends = false,

	TargetHighlight = true, PlayerESP = false, ESPShowAllies = true, EnemyESP = false, NpcESP = false, AntiAFK = true,
	MobileNoKeySteal = true, UserInputPriority = true, LagOptimization = false, AutoSaveConfig = false,
}

local SkillKeys = { "Z", "X", "C", "V", "F" }
local SkillKeyCodes = {
	Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C, V = Enum.KeyCode.V,
	F = Enum.KeyCode.F, Q = Enum.KeyCode.Q, R = Enum.KeyCode.R, T = Enum.KeyCode.T, Y = Enum.KeyCode.Y,
}

local State = {
	Running = true, IsLoading = false, Status = "STANDBY",
	SilentAimStatus = HooksSupported and "DISABLED (Off by Default)" or "UNSUPPORTED (No Executor Hook API)",
	TargetName = "None", TargetDist = 0, TargetHP = 0, TargetFrozen = false,
	InPvP = false, InSafeZone = false, SafeZoneUntil = 0, DeadLockUntil = 0, InCombat = false, Kills = 0,
	ActiveRival = nil, RivalUntil = 0, ThreatMap = setmetatable({}, { __mode = "k" }), LastDamageTime = 0,
	CurrentTarget = nil, CachedAimCF = nil, NearbyEnemyCount = 0, Fps = 60, PingMs = 0,
	LastAttack = 0, LastSkillCast = 0, LastDash = 0, LastJump = 0, LastFlashStep = 0,
	FlashOverrideUntil = 0, FlashOverrideCF = nil, LastSkill = 0, SkillIdx = 1, ComboStepIdx = 1, NextComboAt = 0,
	DetectedLoadout = "Auto", ComboSteps = {}, LastHakiCheck = 0, LastBusoTry = 0, LastKenTry = 0,
	LastPvPTry = 0, LastV3 = 0, LastV4 = 0, LastHealth = nil,
	MouseHooked = env._TFHub_Hooks.Index, NamecallHooked = env._TFHub_Hooks.Namecall,
	HighlightObj = nil, FriendCache = {}, AllyCache = {}, SafeZoneParts = {}, SafeZoneHooked = false,
	SafeZoneGui = nil, PvpDisabledGui = nil, LastSafeGuiScan = 0,
	SkillCache = {}, SkillBtnCache = {}, SkillCooldowns = {}, LastSkillScan = 0, LastCachedTool = nil,
	HeldKeys = {}, ScriptCasting = false, UserBusyUntil = 0,
	ESPObjects = setmetatable({}, { __mode = "k" }), OrigHitboxes = setmetatable({}, { __mode = "k" }),
	Conns = {}, CharConns = {}, Threads = {}, LagDescConn = nil, LagOptimized = false,
	SavedLighting = nil, SavedTerrain = nil, SavedQuality = nil, SavedEffects = setmetatable({}, { __mode = "k" }),
	CfgFolder = "TFHub_BF_Configs", SelectedCfg = "Default", CfgMemory = {},
	Logs = {}, ErrCount = 0, LogsTabBtn = nil, LogBox = nil, MainGui = nil,
	StatusLabel = nil, AimStatusLabel = nil, ComboLabel = nil,
}
env._TFHub_Hooks.ActiveState = State
local Controls = {}

local function refreshLogUI()
	if State.LogBox then State.LogBox.Text = (#State.Logs > 0) and table.concat(State.Logs, "\n") or "Henüz log kaydı yok." end
	if State.LogsTabBtn then State.LogsTabBtn.Text = (State.ErrCount > 0) and ("LOGS (" .. State.ErrCount .. ")") or "LOGS" end
end

local function addLog(level, msg)
	local lvl = tostring(level or "INFO")
	local line = string.format("[%s] [%s] %s", os.date("%H:%M:%S"), lvl, tostring(msg))
	if lvl == "ERR" then State.ErrCount = State.ErrCount + 1 end
	table.insert(State.Logs, line)
	if #State.Logs > 60 then table.remove(State.Logs, 1) end
	pcall(refreshLogUI)
end

local function copyLogsToClipboard()
	local text = (#State.Logs > 0) and table.concat(State.Logs, "\n") or "No logs recorded."
	local clip = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard)
		or (syn and type(syn.write_clipboard) == "function" and syn.write_clipboard)
		or (Clipboard and type(Clipboard.set) == "function" and Clipboard.set)
	if clip then local ok = pcall(clip, text); if ok then addLog("INFO", "Loglar panoya kopyalandı!"); return true, "COPIED!" end end
	return false, "NO CLIPBOARD API"
end

local function addConn(c)
	if c and State.Running then table.insert(State.Conns, c) elseif c then pcall(function() c:Disconnect() end) end
	return c
end

local function spawnLoop(fn)
	if not State.Running then return nil end
	local th = task.spawn(function() local ok, err = pcall(fn); if not ok and err then addLog("ERR", tostring(err)) end end)
	table.insert(State.Threads, th); return th
end

pcall(function()
	addConn(LogService.MessageOut:Connect(function(msg, msgType)
		if not State.Running then return end
		if msgType == Enum.MessageType.MessageError then addLog("ERR", msg)
		elseif msgType == Enum.MessageType.MessageWarning then addLog("WARN", msg) end
	end))
end)

local function getRoot(c) return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart) or nil end
local function getHum(c) return c and c:FindFirstChildOfClass("Humanoid") or nil end

local function isAlive(c)
	if not c or not c.Parent then return false end
	local h = getHum(c); if not h or h.Health <= 0 or h:GetState() == Enum.HumanoidStateType.Dead then return false end
	if not getRoot(c) then return false end
	local plr = Players:GetPlayerFromCharacter(c); if plr and plr.Character ~= c then return false end
	return true
end

local function isTradingOrSitting(c) local h = getHum(c); return h ~= nil and (h.Sit == true or h.SeatPart ~= nil) end

local function isCharBusy(char)
	if not char then return true end
	if char:GetAttribute("Busy") == true or char:GetAttribute("UsingSkill") == true or char:GetAttribute("Stun") == true then return true end
	if char:FindFirstChild("Busy") or char:FindFirstChild("UsingSkill") then return true end
	return false
end

local function isTouchMode()
	if not Config.MobileNoKeySteal then return false end
	if PG and PG:FindFirstChild("TouchGui") ~= nil then return true end
	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then return true end
	return false
end

local function isSwimmingOrWaterSkating(char, hum, root)
	if not char or not hum or not root then return false end
	if hum:GetState() == Enum.HumanoidStateType.Swimming or hum.FloorMaterial == Enum.Material.Water then return true end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { char }
	local hit = Workspace:Raycast(root.Position, Vector3.new(0, -10, 0), rp)
	if hit and hit.Material == Enum.Material.Water then return true end
	if hit and hit.Instance and string.find(string.lower(hit.Instance.Name), "ice") then return true end
	return false
end

local ManualSkillKeys = { [Enum.KeyCode.Z] = true, [Enum.KeyCode.X] = true, [Enum.KeyCode.C] = true, [Enum.KeyCode.V] = true, [Enum.KeyCode.F] = true, [Enum.KeyCode.B] = true }
addConn(UserInputService.InputBegan:Connect(function(input, gp)
	if not State.Running or State.ScriptCasting or not Config.UserInputPriority or gp then return end
	if input.UserInputType == Enum.UserInputType.Keyboard and ManualSkillKeys[input.KeyCode] then State.UserBusyUntil = tick() + 0.45 end
end))

local function fireGuiSignal(sig)
	if not sig then return false end
	if type(firesignal) == "function" then local ok = pcall(function() firesignal(sig) end); if ok then return true end end
	if type(getconnections) == "function" then
		local ok, cs = pcall(function() return getconnections(sig) end)
		if ok and type(cs) == "table" then
			local fired = false
			for _, c in ipairs(cs) do pcall(function() if type(c.Fire) == "function" then c:Fire(); fired = true elseif type(c.Function) == "function" then c.Function(); fired = true end end) end
			return fired
		end
	end
	return false
end

local function releaseAllHeldKeys()
	for kc in pairs(State.HeldKeys) do State.HeldKeys[kc] = nil; pcall(function() VIM:SendKeyEvent(false, kc, false, game) end) end
end

local function pressKey(kc, hold)
	if not kc or not State.Running or isTouchMode() then return false end
	State.ScriptCasting = true; State.HeldKeys[kc] = true
	local ok = pcall(function() VIM:SendKeyEvent(true, kc, false, game) end)
	State.ScriptCasting = false
	task.delay(hold or 0.05, function()
		State.HeldKeys[kc] = nil; State.ScriptCasting = true
		pcall(function() VIM:SendKeyEvent(false, kc, false, game) end)
		State.ScriptCasting = false
	end)
	return ok
end

-- ALLY / SAFE ZONE / PVP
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
	local low = string.lower(txt); for _, kw in ipairs(SafeZoneKeywords) do if string.find(low, kw, 1, true) then return true end end; return false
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

local function isCharInSafeZone(char)
	if not char then return false end
	if char:FindFirstChildOfClass("ForceField") or char:FindFirstChild("SafeZone") then return true end
	if char:GetAttribute("SafeZone") == true or char:GetAttribute("InSafeZone") == true then return true end
	local r = getRoot(char); if r and isPositionInSafeZone(r.Position) then return true end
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

local function updatePlayerZoneAndPvPState()
	local now = tick()
	if now - State.LastSafeGuiScan >= 4 then
		State.LastSafeGuiScan = now; local m = PG and PG:FindFirstChild("Main")
		if m then
			if not State.SafeZoneGui or not State.SafeZoneGui.Parent then State.SafeZoneGui = m:FindFirstChild("SafeZone", true) end
			if not State.PvpDisabledGui or not State.PvpDisabledGui.Parent then State.PvpDisabledGui = m:FindFirstChild("PvpDisabled", true) end
		end
	end
	local rawSafe = false
	if State.SafeZoneGui and State.SafeZoneGui.Parent and isGuiActuallyVisible(State.SafeZoneGui) then
		if State.SafeZoneGui:IsA("TextLabel") then if State.SafeZoneGui.TextTransparency < 0.9 and isSafeZoneText(State.SafeZoneGui.Text) then rawSafe = true end else rawSafe = true end
	end
	if not rawSafe and LP and (LP:GetAttribute("SafeZone") == true or LP:GetAttribute("InSafeZone") == true or isCharInSafeZone(LP.Character)) then rawSafe = true end
	if rawSafe then State.SafeZoneUntil = math.max(State.SafeZoneUntil, now + 0.8) end
	State.InSafeZone = rawSafe or (now < State.SafeZoneUntil)

	local m = PG and PG:FindFirstChild("Main")
	State.InCombat = ((m and m:FindFirstChild("InCombat") and m.InCombat:IsA("GuiObject") and m.InCombat.Visible)
		or (LP and LP:GetAttribute("InCombat") == true) or (LP and LP.Character and LP.Character:GetAttribute("InCombat") == true) or (now - State.LastDamageTime < 15)) == true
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

-- REMOTES & FPS OPTIMIZER
local function getCommF() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommF_") or nil end
local function getCommE() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommE") or nil end

local function isEffectClass(inst)
	return inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Smoke")
		or inst:IsA("Fire") or inst:IsA("Sparkles") or inst:IsA("Explosion")
		or inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight")
end

local function optimizeEffect(inst)
	if not inst or not inst.Parent then return end
	if isEffectClass(inst) then
		if State.SavedEffects[inst] == nil then State.SavedEffects[inst] = inst.Enabled end
		inst.Enabled = false
	end
end

local function applyAdvancedLagOptimizer(enabled)
	enabled = (enabled == true)
	if enabled == State.LagOptimized then return end
	if State.LagDescConn then pcall(function() State.LagDescConn:Disconnect() end); State.LagDescConn = nil end

	if not enabled then
		State.LagOptimized = false
		if State.SavedLighting then
			pcall(function()
				Lighting.GlobalShadows = State.SavedLighting.GlobalShadows; Lighting.FogEnd = State.SavedLighting.FogEnd
				for eff, wasEnabled in pairs(State.SavedLighting.Effects) do if eff and eff.Parent then eff.Enabled = wasEnabled end end
				for atm, oldDensity in pairs(State.SavedLighting.Atmospheres) do if atm and atm.Parent then atm.Density = oldDensity end end
				for cld, oldCover in pairs(State.SavedLighting.Clouds) do if cld and cld.Parent then cld.Cover = oldCover end end
			end)
		end
		if State.SavedTerrain then
			pcall(function()
				local terr = Workspace:FindFirstChildOfClass("Terrain")
				if terr then
					terr.WaterWaveSize = State.SavedTerrain.WaveSize; terr.WaterWaveSpeed = State.SavedTerrain.WaveSpeed
					terr.WaterReflectance = State.SavedTerrain.Reflectance; terr.WaterTransparency = State.SavedTerrain.Transparency
				end
			end)
		end
		if State.SavedQuality then pcall(function() settings().Rendering.QualityLevel = State.SavedQuality end) end
		for eff, wasEnabled in pairs(State.SavedEffects) do if eff and eff.Parent then pcall(function() eff.Enabled = wasEnabled end) end end
		table.clear(State.SavedEffects)
		return
	end

	local lightingEffects, atmospheres, clouds = {}, {}, {}
	for _, eff in ipairs(Lighting:GetChildren()) do
		if eff:IsA("PostEffect") then lightingEffects[eff] = eff.Enabled; eff.Enabled = false
		elseif eff:IsA("Atmosphere") then atmospheres[eff] = eff.Density; eff.Density = 0
		elseif eff:IsA("Clouds") then clouds[eff] = eff.Cover; eff.Cover = 0 end
	end
	pcall(function()
		State.SavedLighting = { GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd, Effects = lightingEffects, Atmospheres = atmospheres, Clouds = clouds }
		Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9
	end)
	pcall(function()
		local terr = Workspace:FindFirstChildOfClass("Terrain")
		if terr then
			State.SavedTerrain = { WaveSize = terr.WaterWaveSize, WaveSpeed = terr.WaterWaveSpeed, Reflectance = terr.WaterReflectance, Transparency = terr.WaterTransparency }
			terr.WaterWaveSize = 0; terr.WaterWaveSpeed = 0; terr.WaterReflectance = 0; terr.WaterTransparency = 0
		end
	end)
	pcall(function() State.SavedQuality = settings().Rendering.QualityLevel; settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)

	State.LagOptimized = true
	spawnLoop(function()
		for _, fn in ipairs({ "Enemies", "Characters", "_WorldOrigin" }) do
			local f = Workspace:FindFirstChild(fn)
			if f and State.Running and State.LagOptimized then
				local d = f:GetDescendants()
				for i = 1, #d do if not State.Running or not State.LagOptimized then break end; optimizeEffect(d[i]); if i % 150 == 0 then task.wait() end end
			end
		end
	end)
	State.LagDescConn = addConn(Workspace.DescendantAdded:Connect(function(d) if State.Running and State.LagOptimized then optimizeEffect(d) end end))
end

-- SILENT AIM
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
	return CFrame.new(tr.Position + (Vector3.new(vel.X, math.clamp(vel.Y, -25, 25), vel.Z) * predTime))
end

local IgnoredRemotes = { CommF_ = true, Trade = true, TradeRemote = true, Teleport = true, BuyItem = true }
local function isCombatSkillRemoteNoColon(remote, char, netFolder, remFolder)
	if IgnoredRemotes[remote.Name] then return false end
	local p = remote.Parent
	while p do
		if (char and p == char) or (netFolder and p == netFolder) then return true end
		if remFolder and p == remFolder and remote.Name == "CommE" then return true end
		p = p.Parent
	end
	return false
end

local function installSilentAimHooks()
	if not HooksSupported then State.SilentAimStatus = "UNSUPPORTED"; addLog("WARN", "Silent Aim desteklenmiyor."); return false end

	if not isTouchMode() and not State.MouseHooked and not env._TFHub_Hooks.Index and LP then
		local okM, mouse = pcall(function() return LP:GetMouse() end)
		if okM and mouse then
			local oldIndex, inHook = nil, false
			local okH, fn = pcall(function()
				return env.hookmetamethod(game, "__index", env.newcclosure(function(self, key)
					if inHook or type(oldIndex) ~= "function" then return oldIndex(self, key) end
					local st = env._TFHub_Hooks.ActiveState
					if st and st.Running and self == mouse and not env.checkcaller() then
						if tick() < st.FlashOverrideUntil and st.FlashOverrideCF and key == "Hit" then return st.FlashOverrideCF end
						if Config.SilentAim and tick() >= st.DeadLockUntil and not (Config.PauseInSafeZone and st.InSafeZone) and st.CachedAimCF then
							if key == "Hit" then return st.CachedAimCF
							elseif key == "Target" and st.CurrentTarget then return getRoot(st.CurrentTarget)
							elseif key == "UnitRay" then local cam = Workspace.CurrentCamera; if cam then return Ray.new(cam.CFrame.Position, (st.CachedAimCF.Position - cam.CFrame.Position).Unit) end end
						end
					end
					return oldIndex(self, key)
				end))
			end)
			if okH and type(fn) == "function" then oldIndex = fn; env._TFHub_Hooks.Index = true; State.MouseHooked = true
			else addLog("ERR", "Mouse __index hook başarısız: " .. tostring(fn)) end
		end
	end

	if not State.NamecallHooked and not env._TFHub_Hooks.Namecall then
		local oldNamecall = nil
		local modulesF = ReplicatedStorage:FindFirstChild("Modules")
		local netF = modulesF and modulesF:FindFirstChild("Net")
		local remF = ReplicatedStorage:FindFirstChild("Remotes")

		local okH, fn = pcall(function()
			return env.hookmetamethod(game, "__namecall", env.newcclosure(function(self, ...)
				if type(oldNamecall) ~= "function" then return end
				local method = env.getnamecallmethod()
				if method ~= "FireServer" and method ~= "InvokeServer" then return oldNamecall(self, ...) end
				if typeof(self) ~= "Instance" or env.checkcaller() then return oldNamecall(self, ...) end
				local cn = self.ClassName
				if cn ~= "RemoteEvent" and cn ~= "RemoteFunction" then return oldNamecall(self, ...) end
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
		if okH and type(fn) == "function" then oldNamecall = fn; env._TFHub_Hooks.Namecall = true; State.NamecallHooked = true
		else addLog("ERR", "Remote __namecall hook başarısız: " .. tostring(fn)) end
	end

	if State.MouseHooked or State.NamecallHooked then
		State.SilentAimStatus = isTouchMode() and "ACTIVE (Remote Only)" or "ACTIVE (Mouse + Remote)"
		addLog("INFO", "Silent Aim aktif: " .. State.SilentAimStatus)
		return true
	end
	State.SilentAimStatus = "HOOK FAILED"
	return false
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

-- HAREKET
local function isCharMovable(lc, lr, hum)
	if not lc or not lr or not hum then return false end
	if hum.Health <= 0 or hum.Sit or lr.Anchored or hum:GetState() == Enum.HumanoidStateType.Dead then return false end
	if isSwimmingOrWaterSkating(lc, hum, lr) then return false end
	return true
end

local function doFlashStepBehind(targetChar)
	if (Config.PauseInSafeZone and State.InSafeZone) or not isAlive(targetChar) or tick() < State.DeadLockUntil or tick() < State.UserBusyUntil then return end
	local now = tick(); if not State.Running or (now - State.LastFlashStep) < 1.5 then return end
	local lc = LP and LP.Character; local lr = getRoot(lc); local hum = getHum(lc)
	if not isCharMovable(lc, lr, hum) then return end
	local tr = getRoot(targetChar); if not tr then return end
	local dist = (tr.Position - lr.Position).Magnitude; if dist < 5 or dist > 95 then return end

	State.LastFlashStep = now
	State.FlashOverrideCF = CFrame.new(tr.Position - (tr.CFrame.LookVector * Config.FlashStepDist) + Vector3.new(0, 1, 0), tr.Position)
	State.FlashOverrideUntil = now + 0.25; State.Status = "FLASH STEP"
	pressKey(SkillKeyCodes.R, 0.05)

	local tg = PG and PG:FindFirstChild("TouchGui")
	if tg then
		State.ScriptCasting = true
		for _, btn in ipairs(tg:GetDescendants()) do
			if btn:IsA("GuiButton") and (string.find(string.lower(btn.Name), "flash") or string.find(string.lower(btn.Name), "soru")) then
				fireGuiSignal(btn.Activated); fireGuiSignal(btn.MouseButton1Click)
			end
		end
		State.ScriptCasting = false
	end
end

local function doSmartJump()
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick(); if not State.Running or (now - State.LastJump) < 0.70 then return end
	local lc = LP and LP.Character; local lr = getRoot(lc); local hum = getHum(lc)
	if not isCharMovable(lc, lr, hum) then return end
	State.LastJump = now; hum.Jump = true
end

local function doSmartGameDash(reason, threatModel, allTargets)
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil or tick() < State.UserBusyUntil then return end
	local now = tick(); if not State.Running or (now - State.LastDash) < 0.60 then return end
	local lc = LP and LP.Character; local lr = getRoot(lc); local hum = getHum(lc)
	if not isCharMovable(lc, lr, hum) then return end
	State.LastDash = now; State.Status = "DASH (" .. tostring(reason or "EVADE") .. ")"

	local dashDir = nil
	if (reason == "MULTI" or reason == "ESCAPE") and type(allTargets) == "table" and #allTargets >= 1 then
		local sumVec = Vector3.zero
		for i = 1, math.min(#allTargets, 4) do
			local r = allTargets[i].root
			if r and r.Parent then local v = Vector3.new(lr.Position.X - r.Position.X, 0, lr.Position.Z - r.Position.Z); if v.Magnitude > 0.1 then sumVec = sumVec + v.Unit end end
		end
		if hum.MoveDirection.Magnitude > 0.2 then local mf = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z).Unit; sumVec = (sumVec.Magnitude > 0.1) and (sumVec.Unit * 0.7 + mf * 0.3) or mf end
		if sumVec.Magnitude > 0.1 then dashDir = sumVec.Unit end
	else
		local threat = (threatModel and isAlive(threatModel) and threatModel) or (State.ActiveRival and isAlive(State.ActiveRival) and State.ActiveRival) or (State.CurrentTarget and isAlive(State.CurrentTarget) and State.CurrentTarget)
		local tr = threat and getRoot(threat)
		if tr then
			if reason == "GAP CLOSE" then local tw = Vector3.new(tr.Position.X - lr.Position.X, 0, tr.Position.Z - lr.Position.Z); if tw.Magnitude > 0.1 then dashDir = tw.Unit end
			else
				local away = Vector3.new(lr.Position.X - tr.Position.X, 0, lr.Position.Z - tr.Position.Z)
				if away.Magnitude > 0.1 then
					local dir = away.Unit; local hpPct = (hum.Health / math.max(hum.MaxHealth, 1)) * 100
					if hpPct > Config.DashHealthThreshold and reason == "STRAFE" then local side = (math.random(0, 1) == 0) and Vector3.new(-dir.Z, 0, dir.X) or Vector3.new(dir.Z, 0, -dir.X); dir = (dir * 0.45 + side * 0.85).Unit end
					dashDir = dir
				end
			end
		end
	end

	if dashDir and dashDir.Magnitude > 0.1 then
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { lc }
		local hit = Workspace:Raycast(lr.Position, dashDir * 12, rp)
		if hit and hit.Instance and hit.Instance.CanCollide then dashDir = Vector3.new(-dashDir.Z, 0, dashDir.X).Unit end
		lr.CFrame = CFrame.lookAt(lr.Position, lr.Position + dashDir)
	end

	pressKey(SkillKeyCodes.Q, 0.05)
	State.ScriptCasting = true
	for _, rootGui in ipairs({ PG and PG:FindFirstChild("TouchGui"), PG and PG:FindFirstChild("Main") }) do
		if rootGui then for _, btn in ipairs(rootGui:GetDescendants()) do if btn:IsA("GuiButton") and string.find(string.lower(btn.Name), "dash") then fireGuiSignal(btn.Activated); fireGuiSignal(btn.MouseButton1Click) end end end
	end
	State.ScriptCasting = false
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
			local sz = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize); if r.Size ~= sz then r.Size = sz; r.Transparency = 0.75; r.CanCollide = false end
		end
	end
	for root, orig in pairs(State.OrigHitboxes) do if not active[root] or not root.Parent then if root and root.Parent then root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end; State.OrigHitboxes[root] = nil end end
end

-- WEAPON & COMBO
local FruitNames = { "fruit", "meyve", "ice", "buz", "dough", "hamur", "kitsune", "portal", "rumble", "leopard", "t-rex", "light", "magma", "venom", "spirit", "control", "dragon", "ejderha", "buddha", "yeti", "gas", "flame", "quake", "shadow", "mammoth", "blizzard", "sound", "phoenix", "spider", "love", "sand", "dark", "rubber", "diamond", "barrier", "ghost" }
local function matchWeaponTool(tool, forceType)
	if not tool or not tool:IsA("Tool") then return false end
	local wt = forceType or Config.WeaponType; if wt == "All" then return true end
	local tip = tostring(tool.ToolTip or ""); local nm = string.lower(tool.Name)
	if wt == "Blox Fruit" then
		if tip == "Blox Fruit" then return true end; for _, fn in ipairs(FruitNames) do if string.find(nm, fn, 1, true) then return true end end; return false
	elseif wt == "Melee" then
		return tip == "Melee" or string.find(nm, "combat") or string.find(nm, "step") or string.find(nm, "karate") or string.find(nm, "claw") or string.find(nm, "superhuman") or string.find(nm, "godhuman") or string.find(nm, "sanguine") or string.find(nm, "breath") or string.find(nm, "talon")
	elseif wt == "Sword" then
		return tip == "Sword" or string.find(nm, "katana") or string.find(nm, "cdk") or string.find(nm, "yama") or string.find(nm, "tushita") or string.find(nm, "anchor") or string.find(nm, "trident") or string.find(nm, "cane") or string.find(nm, "blade") or string.find(nm, "lamp") or string.find(nm, "saber") or string.find(nm, "sword")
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
	local function scan(c) if not c then return end; for _, ch in ipairs(c:GetChildren()) do if ch:IsA("Tool") then if not f and matchWeaponTool(ch, "Blox Fruit") then f = ch.Name end; if not s and matchWeaponTool(ch, "Sword") then s = ch.Name end; if not m and matchWeaponTool(ch, "Melee") then m = ch.Name end end end end
	scan(LP and LP.Character); scan(LP and LP:FindFirstChildOfClass("Backpack"))
	return f, s, m
end

local function validateComboSteps(steps)
	if type(steps) ~= "table" then return {} end
	local validTools = { ["Blox Fruit"] = true, Sword = true, Melee = true, Gun = true }
	local clean = {}
	for _, s in ipairs(steps) do
		if type(s) == "table" and validTools[s.Tool] and type(s.Key) == "string" then
			local k = string.upper(s.Key)
			if SkillKeyCodes[k] then table.insert(clean, { Tool = s.Tool, Key = k, Delay = math.clamp(tonumber(s.Delay) or 0.34, 0.25, 3.0) }) end
		end
	end
	return clean
end

local function refreshComboDisplay()
	State.ComboSteps = validateComboSteps(State.ComboSteps)
	Config.ComboData = HttpService:JSONEncode(State.ComboSteps)
	if State.ComboLabel then
		local p = { "Loadout: " .. tostring(State.DetectedLoadout) }
		for i, s in ipairs(State.ComboSteps) do table.insert(p, string.format("%d. [%s: %s] (%.2fs)", i, s.Tool, s.Key, s.Delay)) end
		State.ComboLabel.Text = #State.ComboSteps > 0 and table.concat(p, "\n") or "Combo empty."
	end
end

local function generateBestComboForLoadout()
	local fn, sn, mn = detectEquippedLoadout()
	local fL, sL, mL = string.lower(tostring(fn or "")), string.lower(tostring(sn or "")), string.lower(tostring(mn or ""))
	local fSeq = { { "V", 0.38 }, { "C", 0.34 }, { "Z", 0.32 } }
	local sSeq = { { "Z", 0.34 }, { "X", 0.36 } }
	local mSeq = { { "Z", 0.34 }, { "C", 0.36 }, { "X", 0.34 } }
	for k, seq in pairs(FruitOpeners) do if string.find(fL, k, 1, true) then fSeq = seq; break end end
	for k, seq in pairs(SwordCombos) do if string.find(sL, k, 1, true) then sSeq = seq; break end end
	for k, seq in pairs(StyleFinishers) do if string.find(mL, k, 1, true) then mSeq = seq; break end end
	local steps, ld = {}, {}
	if fn then for _, s in ipairs(fSeq) do table.insert(steps, { Tool = "Blox Fruit", Key = s[1], Delay = s[2] }) end; table.insert(ld, fn) end
	if sn then for _, s in ipairs(sSeq) do table.insert(steps, { Tool = "Sword", Key = s[1], Delay = s[2] }) end; table.insert(ld, sn) end
	if mn then for _, s in ipairs(mSeq) do table.insert(steps, { Tool = "Melee", Key = s[1], Delay = s[2] }) end; table.insert(ld, mn) end
	if #steps == 0 then
		steps = { { Tool = "Blox Fruit", Key = "Z", Delay = 0.34 }, { Tool = "Blox Fruit", Key = "X", Delay = 0.34 }, { Tool = "Blox Fruit", Key = "C", Delay = 0.36 } }
		table.insert(ld, "Default Fruit")
	end
	State.ComboSteps = steps; State.ComboStepIdx = 1; State.DetectedLoadout = table.concat(ld, " + ")
	refreshComboDisplay(); return State.DetectedLoadout
end

local function equipSelectedWeapon(forceType)
	if tick() < State.UserBusyUntil then return nil end
	local char = LP and LP.Character; local hum = getHum(char); if not char or not hum or hum.Health <= 0 then return nil end
	for _, ch in ipairs(char:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then return ch end end
	if isCharBusy(char) then return nil end
	local bp = LP:FindFirstChildOfClass("Backpack")
	if bp then
		for _, ch in ipairs(bp:GetChildren()) do
			if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then
				pcall(function() hum:EquipTool(ch) end)
				return (ch.Parent == char) and ch or nil
			end
		end
	end
	return nil
end

-- DERİN SKILL SLOT TARAMA (HER DERİNLİKTE TEKİL Z/X/C/V/F SLOTUNU BULUR)
local function refreshSkillCache(forceLog)
	local now = tick()
	local curTool = LP and LP.Character and LP.Character:FindFirstChildOfClass("Tool")
	if not forceLog and curTool == State.LastCachedTool and (now - State.LastSkillScan < 2) then return end
	State.LastCachedTool = curTool; State.LastSkillScan = now
	table.clear(State.SkillCache); table.clear(State.SkillBtnCache)

	local m = PG and PG:FindFirstChild("Main"); local sk = m and m:FindFirstChild("Skills")
	if not sk then
		if forceLog then addLog("WARN", "PlayerGui.Main.Skills bulunamadı!") end
		return
	end

	local foundCount = 0
	for _, obj in ipairs(sk:GetDescendants()) do
		if obj:IsA("GuiObject") and obj.Name ~= "Title" and isGuiActuallyVisible(obj) then
			-- Üst konteyner (birden fazla skill barındıran frame) ise atla
			local keyHits = 0
			for _, okKey in ipairs(SkillKeys) do
				if obj:FindFirstChild(okKey, true) then keyHits = keyHits + 1 end
			end
			if keyHits < 2 then
				local matchedKey = nil
				for _, k in ipairs(SkillKeys) do
					if obj.Name == k or string.find(obj.Name, "^" .. k .. " ") or string.find(obj.Name, "%[" .. k .. "%]") then
						matchedKey = k; break
					end
					for _, ch in ipairs(obj:GetChildren()) do
						if ch:IsA("TextLabel") and (ch.Text == k or string.find(ch.Text, "%[" .. k .. "%]")) then
							matchedKey = k; break
						end
					end
					if matchedKey then break end
				end
				if matchedKey then
					local cd = obj:FindFirstChild("Cooldown", true)
					if cd and cd:IsA("GuiObject") then State.SkillCache[matchedKey] = cd end
					local btns = State.SkillBtnCache[matchedKey] or {}
					if obj:IsA("GuiButton") then table.insert(btns, obj) end
					for _, sub in ipairs(obj:GetDescendants()) do if sub:IsA("GuiButton") then table.insert(btns, sub) end end
					if #btns > 0 then
						State.SkillBtnCache[matchedKey] = btns
						foundCount = foundCount + 1
					end
				end
			end
		end
	end
	if forceLog or (curTool and foundCount > 0) then
		addLog("INFO", string.format("Skill Cache [%s]: %d slot bulundu.", curTool and curTool.Name or "None", foundCount))
	end
end

local function isSkillReady(keyStr, toolType)
	local tKey = tostring(toolType or Config.WeaponType)
	if State.SkillCooldowns[tKey] and tick() < (State.SkillCooldowns[tKey][keyStr] or 0) then return false end
	refreshSkillCache()
	local cd = State.SkillCache[keyStr]
	return not (cd and cd.Parent and cd.Visible and (cd.Size.Y.Scale > 0.02 or cd.Size.X.Scale > 0.02))
end

local function performAutoM1(targetChar, forceToolType)
	if Config.NoM1 or tick() < State.UserBusyUntil then return end
	local lc = LP and LP.Character
	if tick() < State.DeadLockUntil or not isAlive(lc) or not isAlive(targetChar) or (Config.PauseInSafeZone and State.InSafeZone) then return end
	if isCharBusy(lc) then return end
	local plr = Players:GetPlayerFromCharacter(targetChar)
	if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return end
	local now = tick()
	if now - State.LastSkillCast < 0.25 or now - State.LastAttack < 0.34 then return end
	local tool = equipSelectedWeapon(forceToolType or Config.WeaponType)
	if not tool then return end
	State.LastAttack = now; markCombatThreat(targetChar, 12, false)
	pcall(function() tool:Activate() end)
end

local function fireSkillButtonObj(btn)
	if not btn or not btn:IsA("GuiButton") or not btn.Visible then return false end
	State.ScriptCasting = true
	local fired = false
	if fireGuiSignal(btn.Activated) then fired = true end
	if fireGuiSignal(btn.MouseButton1Click) then fired = true end
	if type(firesignal) == "function" then
		pcall(firesignal, btn.TouchTap)
		local okD = pcall(firesignal, btn.MouseButton1Down)
		if okD then
			fired = true
			task.delay(0.06, function()
				if btn and btn.Parent then pcall(firesignal, btn.MouseButton1Up) end
			end)
		end
	end
	State.ScriptCasting = false
	return fired
end

local function castSkillNow(keyStr, kc, toolType)
	local sentKey = pressKey(kc, 0.06)
	refreshSkillCache()
	local sentBtn = false
	local btns = State.SkillBtnCache[keyStr]
	if btns then for _, b in ipairs(btns) do if b and b.Parent and fireSkillButtonObj(b) then sentBtn = true end end end
	if sentKey or sentBtn then
		local tKey = tostring(toolType or Config.WeaponType)
		State.SkillCooldowns[tKey] = State.SkillCooldowns[tKey] or {}
		State.SkillCooldowns[tKey][keyStr] = tick() + 0.40
		return true
	end
	return false
end

local function triggerBloxSkill(keyName, forceToolType, targetChar)
	if not State.Running or tick() < State.DeadLockUntil or tick() < State.UserBusyUntil then return false end
	local lc = LP and LP.Character
	if not isAlive(lc) or not isAlive(targetChar) or (Config.PauseInSafeZone and State.InSafeZone) then return false end
	if isCharBusy(lc) then return false end
	local plr = Players:GetPlayerFromCharacter(targetChar)
	if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return false end

	local keyStr = string.upper(tostring(keyName or "Z"))
	local kc = SkillKeyCodes[keyStr]; if not kc then return false end

	local curTool = lc:FindFirstChildOfClass("Tool")
	if curTool and matchWeaponTool(curTool, forceToolType) then
		if castSkillNow(keyStr, kc, forceToolType) then State.LastSkillCast = tick(); markCombatThreat(targetChar, 14, true); return true end
		return false
	else
		equipSelectedWeapon(forceToolType)
		task.spawn(function()
			local deadline = tick() + 0.25; local equipped = false
			while State.Running and tick() < deadline do
				if isCharBusy(lc) then return end
				local t = lc and lc:FindFirstChildOfClass("Tool")
				if t and matchWeaponTool(t, forceToolType) then equipped = true; break end
				RunService.Heartbeat:Wait()
			end
			if equipped and State.Running and not isCharBusy(lc) and tick() >= State.DeadLockUntil and tick() >= State.UserBusyUntil and isAlive(targetChar) and not (Config.PauseInSafeZone and State.InSafeZone) then
				State.LastCachedTool = nil
				if castSkillNow(keyStr, kc, forceToolType) then State.LastSkillCast = tick(); markCombatThreat(targetChar, 14, true) end
			end
		end)
		return true
	end
end

-- DEFENSE
local function isInstinctActive()
	local char = LP and LP.Character; if not char then return false end
	if char:GetAttribute("Observation") == true or char:GetAttribute("Ken") == true then return true end
	local m = PG and PG:FindFirstChild("Main")
	if m and (m:FindFirstChild("ObservationActive") or (m:FindFirstChild("Dodge") and m.Dodge:IsA("GuiObject") and m.Dodge.Visible)) then return true end
	for _, eff in ipairs(Lighting:GetChildren()) do
		local n = string.lower(eff.Name)
		if eff:IsA("PostEffect") and eff.Enabled and (string.find(n, "ken") or string.find(n, "obs") or string.find(n, "dodge")) then return true end
	end
	return false
end

local function applyHideInstinctUI()
	if not Config.HideInstinctUI then return end
	for _, cont in ipairs({ Lighting, Workspace.CurrentCamera }) do
		if cont then for _, eff in ipairs(cont:GetChildren()) do if eff:IsA("PostEffect") then local n = string.lower(eff.Name); if string.find(n, "ken") or string.find(n, "obs") or string.find(n, "dodge") or string.find(n, "blur") then eff.Enabled = false end end end end
	end
	local m = PG and PG:FindFirstChild("Main")
	if m then for _, g in ipairs(m:GetChildren()) do if g:IsA("GuiObject") then local n = string.lower(g.Name); if string.find(n, "observation") or string.find(n, "kenblur") or string.find(n, "vignette") or n == "dodge" then g.Visible = false end end end end
end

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
	return false
end

local function stepHakiRaceAndPvP()
	local now = tick()
	if Config.HideInstinctUI then applyHideInstinctUI() end
	if now - State.LastHakiCheck < Config.HakiCheckInterval then return end; State.LastHakiCheck = now
	if now < State.DeadLockUntil or tick() < State.UserBusyUntil then return end
	local char = LP and LP.Character; local hum = getHum(char); if not char or not hum or hum.Health <= 0 then return end
	local commF, commE = getCommF(), getCommE()

	if Config.AutoEnablePvP and not State.InPvP and not State.InSafeZone and (now - State.LastPvPTry >= 3.0) then
		State.LastPvPTry = now; if commF then pcall(function() commF:InvokeServer("EnablePvp") end) end
	end
	if Config.AutoBusoHaki and not char:FindFirstChild("HasBuso") and (now - State.LastBusoTry >= 3.0) then
		State.LastBusoTry = now; if commF then pcall(function() commF:InvokeServer("Buso") end) end
	end
	if Config.AutoInstinct and not isInstinctActive() and (now - State.LastKenTry >= 2.5) then
		State.LastKenTry = now; if commE then pcall(function() commE:FireServer("Ken", true) end) end
	end
	if Config.AutoRaceV3 and (now - State.LastV3 >= 3.5) then
		State.LastV3 = now; if commE then pcall(function() commE:FireServer("ActivateAbility") end) end; pressKey(SkillKeyCodes.T, 0.05)
	end
	if Config.AutoRaceV4 and (now - State.LastV4 >= 1.5) then
		local transformed = char:FindFirstChild("RaceTransformed") ~= nil or char:GetAttribute("RaceTransformed") == true
		if not transformed and isRaceV4Ready(char) then State.LastV4 = now; pressKey(SkillKeyCodes.Y, 0.06) end
	end
end

-- TARGET SELECTION
local function getNearbyTargets()
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return {} end
	local lc = LP and LP.Character; local lr = getRoot(lc); if not lc or not lr or not isAlive(lc) then return {} end
	local now = tick()
	for m, exp in pairs(State.ThreatMap) do if not isAlive(m) or now > exp then State.ThreatMap[m] = nil end end
	if State.ActiveRival then
		local rPlr = Players:GetPlayerFromCharacter(State.ActiveRival)
		if not isAlive(State.ActiveRival) or now > State.RivalUntil or (rPlr and Config.SkipPvPOffTargets and not isPlayerPvPEnabled(rPlr, State.ActiveRival)) then
			if State.ActiveRival.Parent and getHum(State.ActiveRival) and getHum(State.ActiveRival).Health <= 0 then State.Kills = State.Kills + 1 end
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
	if Config.TargetType == "Players" or Config.TargetType == "Both" then
		for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then consider(plr.Character, plr) end end
	end
	if Config.TargetType == "NPCs" or Config.TargetType == "Both" then
		local enemies = Workspace:FindFirstChild("Enemies"); if enemies then for _, npc in ipairs(enemies:GetChildren()) do consider(npc, nil) end end
	end

	if #list > 1 then
		table.sort(list, function(a, b)
			if Config.SmartRivalLock and a.isRival ~= b.isRival then return a.isRival end
			if Config.SmartRivalLock and a.isThreat ~= b.isThreat then return a.isThreat end
			if Config.PrioritizePlayers and a.isPlayer ~= b.isPlayer then return a.isPlayer end
			if Config.AutoPunishFrozen and a.frozen ~= b.frozen then return a.frozen end
			if Config.TargetPriority == "LowestHP" then
				if math.abs(a.hum.Health - b.hum.Health) > 0.01 then return a.hum.Health < b.hum.Health end
				return a.dist < b.dist
			else
				if math.abs(a.dist - b.dist) > 0.01 then return a.dist < b.dist end
				return a.hum.Health < b.hum.Health
			end
		end)
	end
	return list
end

-- HIGHLIGHT & ESP
local function updateTargetHighlight(targetModel, isRival)
	if not Config.TargetHighlight or not targetModel or not isAlive(targetModel) then
		if State.HighlightObj then pcall(function() State.HighlightObj:Destroy() end); State.HighlightObj = nil end
		return
	end
	if not State.HighlightObj or not State.HighlightObj.Parent then
		local hl = Instance.new("Highlight"); hl.Name = "TFHubTargetHL"; hl.FillTransparency = 0.72; hl.OutlineTransparency = 0; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = (type(gethui) == "function" and gethui()) or CoreGui; State.HighlightObj = hl
	end
	State.HighlightObj.FillColor = isRival and Color3.fromRGB(200, 200, 210) or Color3.fromRGB(115, 125, 145)
	State.HighlightObj.OutlineColor = Color3.fromRGB(255, 255, 255)
	State.HighlightObj.Adornee = targetModel
end

local function removeESP(model) local gui = State.ESPObjects[model]; if gui then pcall(function() gui:Destroy() end) end; State.ESPObjects[model] = nil end
local function createESP(model, root, isPlayer)
	local gui = Instance.new("BillboardGui"); gui.Name = "TFHub_ESP"; gui.Size = UDim2.fromOffset(145, 26); gui.StudsOffset = Vector3.new(0, 3.2, 0)
	gui.MaxDistance = 0; gui.AlwaysOnTop = true; gui.LightInfluence = 0; gui.Adornee = root; gui.Parent = (type(gethui) == "function" and gethui()) or CoreGui
	local lbl = Instance.new("TextLabel"); lbl.Name = "InfoLabel"; lbl.Size = UDim2.new(1, 0, 0, 15); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.TextStrokeTransparency = 0.5; lbl.Text = model.Name; lbl.Parent = gui
	local back = Instance.new("Frame"); back.Name = "HealthBack"; back.Position = UDim2.new(0.15, 0, 0, 17); back.Size = UDim2.new(0.7, 0, 0, 3); back.BackgroundColor3 = Color3.fromRGB(30, 30, 30); back.BorderSizePixel = 0; back.Parent = gui
	local fill = Instance.new("Frame"); fill.Name = "HealthFill"; fill.Size = UDim2.fromScale(1, 1); fill.BackgroundColor3 = isPlayer and Color3.fromRGB(210, 80, 80) or Color3.fromRGB(75, 225, 125); fill.BorderSizePixel = 0; fill.Parent = back
	State.ESPObjects[model] = gui; return gui
end

local function updateESP()
	if not State.Running then return end
	if not Config.PlayerESP and not Config.EnemyESP and not Config.NpcESP then for m in pairs(State.ESPObjects) do removeESP(m) end; return end
	local lr = getRoot(LP and LP.Character); if not lr then return end; local seen = {}
	if Config.PlayerESP then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and plr.Character then
				local ch = plr.Character; local isAlly = isAllyOrTeammate(plr)
				if isAlive(ch) and (Config.ESPShowAllies or not isAlly) then
					local r, h = getRoot(ch), getHum(ch)
					if r and h then
						seen[ch] = true; local gui = State.ESPObjects[ch]; if not gui or not gui.Parent then gui = createESP(ch, r, true) end
						gui.Adornee = r; gui.InfoLabel.TextColor3 = isAlly and Color3.fromRGB(110, 255, 160) or Color3.fromRGB(255, 110, 110)
						gui.InfoLabel.Text = string.format("%s • %.0fm", plr.DisplayName, (r.Position - lr.Position).Magnitude)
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
local function ensureCfgFolder() if type(makefolder) == "function" then pcall(function() if type(isfolder) ~= "function" or not isfolder(State.CfgFolder) then makefolder(State.CfgFolder) end end) end end
local function saveConfig(name)
	ensureCfgFolder()
	Config.ComboData = HttpService:JSONEncode(validateComboSteps(State.ComboSteps))
	local okJ, js = pcall(function() return HttpService:JSONEncode(Config) end)
	if not okJ then addLog("ERR", "Config JSON encode hatası"); return false end
	State.CfgMemory[name] = js
	if type(writefile) == "function" then pcall(function() writefile(State.CfgFolder .. "/" .. name .. ".json", js) end) end
	addLog("INFO", "Config kaydedildi: " .. name)
	return true
end
local function loadConfig(name)
	local raw = State.CfgMemory[name]
	if not raw and type(readfile) == "function" and type(isfile) == "function" and isfile(State.CfgFolder .. "/" .. name .. ".json") then
		local ok, t = pcall(readfile, State.CfgFolder .. "/" .. name .. ".json"); if ok then raw = t end
	end
	if not raw then addLog("WARN", "Config bulunamadı: " .. name); return false end
	local okJ, dec = pcall(function() return HttpService:JSONDecode(raw) end); if not okJ or type(dec) ~= "table" then addLog("ERR", "Bozuk config JSON"); return false end
	State.IsLoading = true; dec.SilentAim = false
	for k, v in pairs(dec) do
		if Config[k] ~= nil and type(Config[k]) == type(v) then
			Config[k] = v; if Controls[k] then pcall(function() Controls[k](v) end) end
		end
	end
	local okC, steps = pcall(function() return HttpService:JSONDecode(Config.ComboData) end)
	if okC and type(steps) == "table" then State.ComboSteps = validateComboSteps(steps); refreshComboDisplay() end
	State.IsLoading = false; applyAdvancedLagOptimizer(Config.LagOptimization); updateESP()
	addLog("INFO", "Config yüklendi: " .. name)
	return true
end

local function unloadHub()
	State.Running = false; env._TFHub_Hooks.ActiveState = nil
	releaseAllHeldKeys(); applyAdvancedLagOptimizer(false)
	pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end)
	restoreHitboxes(); updateTargetHighlight(nil)
	for _, c in ipairs(State.Conns) do pcall(function() c:Disconnect() end) end; State.Conns = {}
	for _, c in ipairs(State.CharConns) do pcall(function() c:Disconnect() end) end; State.CharConns = {}
	for _, th in ipairs(State.Threads) do if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end end; State.Threads = {}
	for m in pairs(State.ESPObjects) do removeESP(m) end
	if State.MainGui then pcall(function() State.MainGui:Destroy() end); State.MainGui = nil end
	if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub

-- OBSIDIAN / GRAPHITE MODERN SİYAH-GRİ UI
local function buildUI()
	local parentGui = (type(gethui) == "function" and gethui()) or CoreGui
	local sg = Instance.new("ScreenGui")
	sg.Name = "TFHub_Obsidian_V2"; sg.ResetOnSpawn = false; sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.DisplayOrder = 50; sg.Parent = parentGui; State.MainGui = sg

	local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local isMob = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local winW = isMob and math.min(368, math.floor(vp.X * 0.58)) or 470
	local winH = isMob and math.min(256, math.floor(vp.Y * 0.66)) or 340

	local BG       = Color3.fromRGB(13, 13, 16)
	local HEADER   = Color3.fromRGB(19, 19, 24)
	local CARD     = Color3.fromRGB(25, 25, 31)
	local SURFACE  = Color3.fromRGB(34, 34, 42)
	local BORDER   = Color3.fromRGB(54, 56, 68)
	local ACCENT   = Color3.fromRGB(128, 132, 148)
	local KNOB_ON  = Color3.fromRGB(240, 240, 246)
	local KNOB_OFF = Color3.fromRGB(120, 122, 134)
	local TEXT     = Color3.fromRGB(238, 238, 244)
	local SUBTEXT  = Color3.fromRGB(145, 148, 160)

	local main = Instance.new("Frame")
	main.Name = "MainWindow"; main.Size = UDim2.fromOffset(winW, winH); main.Position = UDim2.new(0, 14, 0, 46)
	main.BackgroundColor3 = BG; main.BorderSizePixel = 0; main.Active = true; main.ClipsDescendants = true; main.Parent = sg
	Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
	local mainStroke = Instance.new("UIStroke", main); mainStroke.Color = BORDER; mainStroke.Thickness = 1.2

	local grad = Instance.new("UIGradient", main)
	grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 215, 225)) })
	grad.Rotation = 90

	local header = Instance.new("Frame", main)
	header.Size = UDim2.new(1, 0, 0, 36); header.BackgroundColor3 = HEADER; header.BorderSizePixel = 0; header.Active = true
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)
	local headerLine = Instance.new("Frame", header); headerLine.Size = UDim2.new(1, 0, 0, 1); headerLine.Position = UDim2.new(0, 0, 1, -1); headerLine.BackgroundColor3 = BORDER; headerLine.BorderSizePixel = 0
	local dot = Instance.new("Frame", header); dot.Size = UDim2.fromOffset(8, 8); dot.Position = UDim2.fromOffset(12, 14); dot.BackgroundColor3 = KNOB_ON; dot.BorderSizePixel = 0; Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local titleLbl = Instance.new("TextLabel", header); titleLbl.Size = UDim2.new(1, -90, 1, 0); titleLbl.Position = UDim2.fromOffset(26, 0)
	titleLbl.BackgroundTransparency = 1; titleLbl.Font = Enum.Font.GothamBold; titleLbl.Text = "TF HUB | BLOX FRUITS V.2"; titleLbl.TextColor3 = TEXT; titleLbl.TextSize = isMob and 11 or 13; titleLbl.TextXAlignment = Enum.TextXAlignment.Left

	local minBtn = Instance.new("TextButton", header); minBtn.Size = UDim2.fromOffset(26, 22); minBtn.Position = UDim2.new(1, -60, 0, 7)
	minBtn.BackgroundColor3 = SURFACE; minBtn.Text = "—"; minBtn.Font = Enum.Font.GothamBold; minBtn.TextSize = 12; minBtn.TextColor3 = TEXT; Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6); Instance.new("UIStroke", minBtn).Color = BORDER

	local closeBtn = Instance.new("TextButton", header); closeBtn.Size = UDim2.fromOffset(26, 22); closeBtn.Position = UDim2.new(1, -30, 0, 7)
	closeBtn.BackgroundColor3 = Color3.fromRGB(48, 34, 36); closeBtn.Text = "X"; closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 11; closeBtn.TextColor3 = TEXT; Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6); Instance.new("UIStroke", closeBtn).Color = Color3.fromRGB(110, 60, 65)

	local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
	addConn(header.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = true; dragInput = inp; dragStart = inp.Position; startPos = main.Position end end))
	addConn(UserInputService.InputChanged:Connect(function(inp) if dragging and inp == dragInput then local d = inp.Position - dragStart; main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y) end end))
	addConn(UserInputService.InputEnded:Connect(function(inp) if inp == dragInput then dragging = false; dragInput = nil end end))

	local minimized = false
	minBtn.Activated:Connect(function()
		minimized = not minimized; minBtn.Text = minimized and "+" or "—"
		TweenService:Create(main, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(winW, minimized and 36 or winH) }):Play()
	end)
	closeBtn.Activated:Connect(unloadHub)

	local tabBar = Instance.new("ScrollingFrame", main); tabBar.Size = UDim2.new(1, -16, 0, 28); tabBar.Position = UDim2.fromOffset(8, 42); tabBar.BackgroundTransparency = 1; tabBar.ScrollBarThickness = 0; tabBar.CanvasSize = UDim2.fromOffset(0, 0); tabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
	local tabLayout = Instance.new("UIListLayout", tabBar); tabLayout.FillDirection = Enum.FillDirection.Horizontal; tabLayout.Padding = UDim.new(0, 6)
	local body = Instance.new("Frame", main); body.Size = UDim2.new(1, -16, 1, -78); body.Position = UDim2.fromOffset(8, 74); body.BackgroundTransparency = 1

	local tabs, tabButtons = {}, {}
	local function selectTab(name)
		for tName, page in pairs(tabs) do
			page.Visible = (tName == name)
			local btn = tabButtons[tName]
			if btn then
				local active = (tName == name)
				TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { BackgroundColor3 = active and SURFACE or HEADER, TextColor3 = active and TEXT or SUBTEXT }):Play()
				local st = btn:FindFirstChildOfClass("UIStroke"); if st then st.Color = active and ACCENT or BORDER end
			end
		end
	end

	local function createTab(name)
		local btn = Instance.new("TextButton", tabBar); btn.Size = UDim2.fromOffset(isMob and 68 or 74, 26); btn.BackgroundColor3 = HEADER; btn.Text = name; btn.Font = Enum.Font.GothamBold; btn.TextSize = 10; btn.TextColor3 = SUBTEXT; Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6); Instance.new("UIStroke", btn).Color = BORDER
		local page = Instance.new("ScrollingFrame", body); page.Size = UDim2.fromScale(1, 1); page.BackgroundTransparency = 1; page.ScrollBarThickness = 3; page.ScrollBarImageColor3 = ACCENT; page.CanvasSize = UDim2.fromOffset(0, 0); page.AutomaticCanvasSize = Enum.AutomaticSize.Y; page.Visible = false
		local pl = Instance.new("UIListLayout", page); pl.Padding = UDim.new(0, 6)
		btn.Activated:Connect(function() selectTab(name) end)
		tabs[name] = page; tabButtons[name] = btn; return page, btn
	end

	local function addLabel(page, text)
		local f = Instance.new("Frame", page); f.Size = UDim2.new(1, -6, 0, 42); f.BackgroundColor3 = HEADER; f.BorderSizePixel = 0; Instance.new("UICorner", f).CornerRadius = UDim.new(0, 7); Instance.new("UIStroke", f).Color = BORDER
		local l = Instance.new("TextLabel", f); l.Size = UDim2.new(1, -14, 1, -6); l.Position = UDim2.fromOffset(7, 3); l.BackgroundTransparency = 1; l.Font = Enum.Font.Gotham; l.TextSize = 11; l.TextColor3 = SUBTEXT; l.TextWrapped = true; l.TextXAlignment = Enum.TextXAlignment.Left; l.Text = text; return l
	end

	local function addToggle(page, title, desc, cfgKey, onChange)
		local card = Instance.new("Frame", page); card.Size = UDim2.new(1, -6, 0, 44); card.BackgroundColor3 = CARD; card.BorderSizePixel = 0; Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
		local st = Instance.new("UIStroke", card); st.Color = BORDER; st.Thickness = 1; st.Transparency = 0.4
		local tLbl = Instance.new("TextLabel", card); tLbl.Size = UDim2.new(1, -68, 0, 18); tLbl.Position = UDim2.fromOffset(10, 5); tLbl.BackgroundTransparency = 1; tLbl.Font = Enum.Font.GothamBold; tLbl.TextSize = 12; tLbl.TextColor3 = TEXT; tLbl.TextXAlignment = Enum.TextXAlignment.Left; tLbl.Text = title
		local dLbl = Instance.new("TextLabel", card); dLbl.Size = UDim2.new(1, -68, 0, 14); dLbl.Position = UDim2.fromOffset(10, 23); dLbl.BackgroundTransparency = 1; dLbl.Font = Enum.Font.Gotham; dLbl.TextSize = 10; dLbl.TextColor3 = SUBTEXT; dLbl.TextXAlignment = Enum.TextXAlignment.Left; dLbl.Text = desc
		local track = Instance.new("TextButton", card); track.Size = UDim2.fromOffset(42, 20); track.Position = UDim2.new(1, -52, 0.5, -10); track.Text = ""; track.AutoButtonColor = false; Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0); Instance.new("UIStroke", track).Color = BORDER
		local knob = Instance.new("Frame", track); knob.Size = UDim2.fromOffset(14, 14); knob.BorderSizePixel = 0; Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local function render(val)
			TweenService:Create(track, TweenInfo.new(0.18, Enum.EasingStyle.Quint), { BackgroundColor3 = val and Color3.fromRGB(78, 82, 96) or HEADER }):Play()
			TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quint), { Position = val and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = val and KNOB_ON or KNOB_OFF }):Play()
		end
		render(Config[cfgKey] == true)
		track.Activated:Connect(function()
			local nv = not Config[cfgKey]; Config[cfgKey] = nv
			if onChange then nv = onChange(nv); if nv ~= nil then Config[cfgKey] = nv end end
			render(Config[cfgKey]); if Config.AutoSaveConfig and not State.IsLoading then saveConfig(State.SelectedCfg) end
		end)
		Controls[cfgKey] = function(v) Config[cfgKey] = v; render(v) end
	end

	local function addCycle(page, title, cfgKey, values, onChange)
		local card = Instance.new("Frame", page); card.Size = UDim2.new(1, -6, 0, 38); card.BackgroundColor3 = CARD; card.BorderSizePixel = 0; Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8); local st = Instance.new("UIStroke", card); st.Color = BORDER; st.Transparency = 0.4
		local tLbl = Instance.new("TextLabel", card); tLbl.Size = UDim2.new(0.55, 0, 1, 0); tLbl.Position = UDim2.fromOffset(10, 0); tLbl.BackgroundTransparency = 1; tLbl.Font = Enum.Font.GothamBold; tLbl.TextSize = 11; tLbl.TextColor3 = TEXT; tLbl.TextXAlignment = Enum.TextXAlignment.Left; tLbl.Text = title
		local btn = Instance.new("TextButton", card); btn.Size = UDim2.new(0.42, -10, 0, 24); btn.Position = UDim2.new(0.58, 0, 0.5, -12); btn.BackgroundColor3 = SURFACE; btn.Font = Enum.Font.GothamBold; btn.TextSize = 10; btn.TextColor3 = TEXT; btn.Text = tostring(Config[cfgKey]); Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6); Instance.new("UIStroke", btn).Color = BORDER
		btn.Activated:Connect(function() local idx = table.find(values, Config[cfgKey]) or 0; local nv = values[(idx % #values) + 1]; Config[cfgKey] = nv; btn.Text = tostring(nv); if onChange then onChange(nv) end; if Config.AutoSaveConfig and not State.IsLoading then saveConfig(State.SelectedCfg) end end)
		Controls[cfgKey] = function(v) Config[cfgKey] = v; btn.Text = tostring(v) end
	end

	local function addStepSlider(page, title, cfgKey, minV, maxV, stepV, onChange)
		local card = Instance.new("Frame", page); card.Size = UDim2.new(1, -6, 0, 38); card.BackgroundColor3 = CARD; card.BorderSizePixel = 0; Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8); local st = Instance.new("UIStroke", card); st.Color = BORDER; st.Transparency = 0.4
		local tLbl = Instance.new("TextLabel", card); tLbl.Size = UDim2.new(0.55, 0, 1, 0); tLbl.Position = UDim2.fromOffset(10, 0); tLbl.BackgroundTransparency = 1; tLbl.Font = Enum.Font.GothamBold; tLbl.TextSize = 11; tLbl.TextColor3 = TEXT; tLbl.TextXAlignment = Enum.TextXAlignment.Left; tLbl.Text = title .. ": " .. tostring(Config[cfgKey])
		local minus = Instance.new("TextButton", card); minus.Size = UDim2.fromOffset(28, 24); minus.Position = UDim2.new(1, -66, 0.5, -12); minus.BackgroundColor3 = SURFACE; minus.Text = "-"; minus.Font = Enum.Font.GothamBold; minus.TextSize = 14; minus.TextColor3 = TEXT; Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 6); Instance.new("UIStroke", minus).Color = BORDER
		local plus = Instance.new("TextButton", card); plus.Size = UDim2.fromOffset(28, 24); plus.Position = UDim2.new(1, -34, 0.5, -12); plus.BackgroundColor3 = Color3.fromRGB(62, 65, 78); plus.Text = "+"; plus.Font = Enum.Font.GothamBold; plus.TextSize = 14; plus.TextColor3 = TEXT; Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 6); Instance.new("UIStroke", plus).Color = ACCENT
		local function setV(nv) nv = math.clamp(math.floor((nv / stepV) + 0.5) * stepV, minV, maxV); Config[cfgKey] = nv; tLbl.Text = title .. ": " .. string.format(stepV < 1 and "%.2f" or "%d", nv); if onChange then onChange(nv) end; if Config.AutoSaveConfig and not State.IsLoading then saveConfig(State.SelectedCfg) end end
		minus.Activated:Connect(function() setV(Config[cfgKey] - stepV) end); plus.Activated:Connect(function() setV(Config[cfgKey] + stepV) end); Controls[cfgKey] = setV
	end

	local function addButton(page, title, fn)
		local btn = Instance.new("TextButton", page); btn.Size = UDim2.new(1, -6, 0, 32); btn.BackgroundColor3 = SURFACE; btn.Font = Enum.Font.GothamBold; btn.TextSize = 11; btn.TextColor3 = TEXT; btn.Text = title; Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7); Instance.new("UIStroke", btn).Color = BORDER
		btn.Activated:Connect(function() fn(btn) end); return btn
	end

	local tCombat   = createTab("COMBAT")
	local tAim      = createTab("AIM")
	local tMovement = createTab("MOVEMENT")
	local tDefense  = createTab("DEFENSE")
	local tPlayer   = createTab("PLAYER")
	local tSettings = createTab("SETTINGS")
	local tLogs, logsBtn = createTab("LOGS"); State.LogsTabBtn = logsBtn

	State.StatusLabel = addLabel(tCombat, "STANDBY | PvP: OFF | Target: None")
	addToggle(tCombat, "Auto M1", "Uses equipped tool:Activate() safely", "AutoAttack", function(v) if v and Config.NoM1 then Config.NoM1 = false; if Controls.NoM1 then Controls.NoM1(false) end end; return v end)
	addToggle(tCombat, "No M1 (Skills Only)", "Blocks Auto M1 so only skills fire", "NoM1", function(v) if v then Config.AutoAttack = false; if Controls.AutoAttack then Controls.AutoAttack(false) end end; return v end)
	addToggle(tCombat, "Auto Combo", "Runs validated skill sequence", "AutoCombo")
	addToggle(tCombat, "Auto Skill", "Casts skills on interval", "AutoSkill")
	addCycle(tCombat, "Weapon Type", "WeaponType", { "Blox Fruit", "Melee", "Sword", "Gun", "All" })
	addCycle(tCombat, "Target Type", "TargetType", { "Players", "NPCs", "Both" })
	addCycle(tCombat, "Target Priority", "TargetPriority", { "Closest", "LowestHP" })
	addStepSlider(tCombat, "Attack Range", "AttackRange", 20, 150, 5)
	addToggle(tCombat, "Prioritize Players", "Players sorted above NPCs", "PrioritizePlayers")
	addToggle(tCombat, "Smart Rival Lock", "Focuses attackers back", "SmartRivalLock", function(v) if not v then State.ActiveRival = nil end; return v end)
	State.ComboLabel = addLabel(tCombat, "Combo: Auto")
	addButton(tCombat, "Generate Best Combo For Loadout", function() generateBestComboForLoadout() end)

	State.AimStatusLabel = addLabel(tAim, "Silent Aim: " .. State.SilentAimStatus)
	addToggle(tAim, "Silent Aim (Combat Only)", "Redirects combat remotes safely", "SilentAim", function(v)
		if v then local ok = installSilentAimHooks(); if State.AimStatusLabel then State.AimStatusLabel.Text = "Silent Aim: " .. State.SilentAimStatus end; return ok
		else State.SilentAimStatus = HooksSupported and "DISABLED" or "UNSUPPORTED"; if State.AimStatusLabel then State.AimStatusLabel.Text = "Silent Aim: " .. State.SilentAimStatus end; return false end
	end)
	addStepSlider(tAim, "Prediction", "SilentAimPrediction", 0.0, 0.35, 0.01)
	addToggle(tAim, "Dynamic Camera Lock", "Smoothly tracks target", "DynamicCamLock")
	addStepSlider(tAim, "Cam Smoothness", "CamSmoothness", 0.08, 1.0, 0.02)
	addToggle(tAim, "Hitbox Expander", "Expands target root locally", "HitboxExpander", function(v) if not v then restoreHitboxes() end; return v end)
	addStepSlider(tAim, "Hitbox Size", "HitboxSize", 4, 30, 1)

	addLabel(tMovement, "Pauses automatically while swimming or Ice water-walking.")
	addToggle(tMovement, "Smart Dash", "Auto gap-close / strafe dash", "AutoSmartDash")
	addToggle(tMovement, "Critical Escape", "Dashes away below Critical HP %", "AutoCriticalEscape")
	addStepSlider(tMovement, "Critical HP %", "CriticalHPPercent", 10, 50, 5)
	addToggle(tMovement, "Skill Evade", "Dashes on heavy burst damage", "AutoSkillEvade")
	addToggle(tMovement, "Air PvP Jump", "Jumps if target is airborne", "AutoAirPvP")
	addToggle(tMovement, "Flash Step Behind", "Sets aim behind target + R", "AutoFlashStepBehind")
	addStepSlider(tMovement, "Flash Step Dist", "FlashStepDist", 2, 10, 0.5)

	addToggle(tDefense, "Auto Enable PvP", "Enables PvP outside SafeZone", "AutoEnablePvP")
	addToggle(tDefense, "Auto Buso Haki", "Activates Aura when missing", "AutoBusoHaki")
	addToggle(tDefense, "Auto Ken Haki", "Activates Observation when off", "AutoInstinct")
	addToggle(tDefense, "Hide Instinct UI", "Hides Ken blur/vignette", "HideInstinctUI", function(v) if v then applyHideInstinctUI() end; return v end)
	addToggle(tDefense, "Auto Race V3", "Activates V3 ability", "AutoRaceV3")
	addToggle(tDefense, "Auto Race V4", "Activates V4 when full", "AutoRaceV4")
	addToggle(tDefense, "Anti-Stun (Safe)", "Clears stun without breaking physics", "AntiStun")
	addToggle(tDefense, "Pause In SafeZone", "Stops attacks in SafeZone", "PauseInSafeZone")
	addToggle(tDefense, "Skip SafeZone Targets", "Ignores SafeZone players", "SkipSafeZoneTargets")
	addToggle(tDefense, "Skip PvP OFF Targets", "Ignores PvP-disabled players", "SkipPvPOffTargets")
	addToggle(tDefense, "Skip Allies / Crew", "Ignores crew & allied team", "SkipAllies", function(v) table.clear(State.AllyCache); return v end)
	addToggle(tDefense, "Skip Friends", "Ignores Roblox friends", "SkipFriends", function(v) table.clear(State.AllyCache); return v end)

	addToggle(tPlayer, "Target Highlight", "Highlights locked target", "TargetHighlight", function(v) if not v then updateTargetHighlight(nil) end; return v end)
	addToggle(tPlayer, "Player ESP", "Shows players & distance", "PlayerESP", function(v) Config.PlayerESP = v; updateESP(); return v end)
	addToggle(tPlayer, "Show Allies in ESP", "Include allies in Player ESP", "ESPShowAllies", function(v) Config.ESPShowAllies = v; updateESP(); return v end)
	addToggle(tPlayer, "Enemy ESP", "Shows nearby enemies", "EnemyESP", function(v) Config.EnemyESP = v; updateESP(); return v end)
	addToggle(tPlayer, "NPC ESP", "Shows quest NPCs", "NpcESP", function(v) Config.NpcESP = v; updateESP(); return v end)
	addToggle(tPlayer, "Anti-AFK (Safe)", "Prevents idle kick without VirtualUser", "AntiAFK")

	addToggle(tSettings, "Mobile Touch Fix", "Avoids key simulation on touch devices", "MobileNoKeySteal")
	addToggle(tSettings, "User Input Priority", "Pauses on manual PC skill keys", "UserInputPriority")
	addToggle(tSettings, "FPS Optimizer", "Reversible lighting/effect reduction", "LagOptimization", function(v) applyAdvancedLagOptimizer(v); return v end)
	addToggle(tSettings, "Auto Save Config", "Saves settings on change", "AutoSaveConfig")
	addButton(tSettings, "Save Config Now", function() saveConfig(State.SelectedCfg) end)
	addButton(tSettings, "Load Saved Config", function() loadConfig(State.SelectedCfg) end)
	addButton(tSettings, "Unload Hub", unloadHub)

	addButton(tLogs, "COPY LOGS (Tek Tıkla Kopyala)", function(btn)
		local _, statusMsg = copyLogsToClipboard(); btn.Text = statusMsg
		task.delay(1.5, function() if btn and btn.Parent then btn.Text = "COPY LOGS (Tek Tıkla Kopyala)" end end)
	end)
	addButton(tLogs, "SCAN SKILLS UI (Skill Butonlarını Tara)", function()
		refreshSkillCache(true)
	end)
	addButton(tLogs, "CLEAR LOGS", function() table.clear(State.Logs); State.ErrCount = 0; refreshLogUI() end)

	local logContainer = Instance.new("Frame", tLogs); logContainer.Size = UDim2.new(1, -6, 0, isMob and 100 or 150); logContainer.BackgroundColor3 = HEADER; logContainer.BorderSizePixel = 0; Instance.new("UICorner", logContainer).CornerRadius = UDim.new(0, 7); Instance.new("UIStroke", logContainer).Color = BORDER
	local logScroll = Instance.new("ScrollingFrame", logContainer); logScroll.Size = UDim2.new(1, -8, 1, -8); logScroll.Position = UDim2.fromOffset(4, 4); logScroll.BackgroundTransparency = 1; logScroll.ScrollBarThickness = 4; logScroll.ScrollBarImageColor3 = ACCENT; logScroll.CanvasSize = UDim2.fromOffset(0, 0); logScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	local logBox = Instance.new("TextBox", logScroll); logBox.Size = UDim2.new(1, -6, 0, 0); logBox.AutomaticSize = Enum.AutomaticSize.Y; logBox.BackgroundTransparency = 1; logBox.Font = Enum.Font.Code; logBox.TextSize = 10; logBox.TextColor3 = TEXT; logBox.TextWrapped = true; logBox.MultiLine = true; logBox.ClearTextOnFocus = false; logBox.TextEditable = false; logBox.TextXAlignment = Enum.TextXAlignment.Left; logBox.TextYAlignment = Enum.TextYAlignment.Top; logBox.Text = "Henüz log kaydı yok."; State.LogBox = logBox

	selectTab("COMBAT")
end

-- BAŞLANGIÇ
buildUI()
hookSafeZoneFolder()
hookSafeZoneNotifications()
setupDynamicCamLock()
generateBestComboForLoadout()
addLog("INFO", "TF HUB Obsidian V.2 başlatıldı. TouchMode=" .. tostring(isTouchMode()) .. " | HooksSupported=" .. tostring(HooksSupported))
refreshLogUI()

if LP then
	addConn(LP.Idled:Connect(function()
		if not State.Running or not Config.AntiAFK then return end
		local lc = LP.Character; local hum = getHum(lc); local lr = getRoot(lc)
		if hum and lr and hum.Health > 0 and not hum.Sit and not isSwimmingOrWaterSkating(lc, hum, lr) then hum.Jump = true end
	end))
end

local function clearCombatLocksOnDeath()
	State.CurrentTarget = nil; State.CachedAimCF = nil; State.ActiveRival = nil; State.TargetName = "None"
	State.LastDamageTime = 0; State.InCombat = false; State.DeadLockUntil = tick() + 4.5
	table.clear(State.ThreatMap); restoreHitboxes(); updateTargetHighlight(nil)
end

local function hookDamageDash(char)
	for _, c in ipairs(State.CharConns) do pcall(function() c:Disconnect() end) end
	State.CharConns = {}
	local hum = getHum(char) or char:WaitForChild("Humanoid", 5)
	if not hum or not State.Running then return end
	State.LastHealth = hum.Health

	table.insert(State.CharConns, hum.Died:Connect(function() if State.Running then clearCombatLocksOnDeath() end end))
	table.insert(State.CharConns, hum.HealthChanged:Connect(function(newHp)
		if not State.Running then return end
		if newHp <= 0 then clearCombatLocksOnDeath(); return end
		if State.LastHealth and newHp < State.LastHealth and tick() >= State.DeadLockUntil then
			local dmg = State.LastHealth - newHp; State.LastDamageTime = tick()
			local attacker = Config.SmartRivalLock and detectAttackerOnDamage() or nil
			local hpPct = (newHp / math.max(hum.MaxHealth, 1)) * 100
			local burstPct = (dmg / math.max(hum.MaxHealth, 1)) * 100
			if Config.AutoCriticalEscape and hpPct <= Config.CriticalHPPercent then
				doSmartJump(); doSmartGameDash("ESCAPE", attacker, getNearbyTargets())
			elseif Config.AutoSkillEvade and burstPct >= 8 then
				doSmartJump(); doSmartGameDash("STRAFE", attacker)
			elseif Config.AutoSmartDash then
				if hpPct <= Config.DashHealthThreshold then doSmartGameDash("LOW HP", attacker)
				else doSmartGameDash("STRAFE", attacker) end
			end
		end
		State.LastHealth = newHp
	end))
end

if LP and LP.Character then hookDamageDash(LP.Character) end
if LP then
	addConn(LP.CharacterAdded:Connect(function(c)
		if State.Running then
			clearCombatLocksOnDeath(); State.DeadLockUntil = 0; State.LastCachedTool = nil
			hookDamageDash(c)
		end
	end))
end

local frames, lastTick = 0, os.clock()
addConn(RunService.RenderStepped:Connect(function()
	if not State.Running then return end
	frames = frames + 1; local now = os.clock()
	if now - lastTick >= 1 then
		State.Fps = math.floor(frames / (now - lastTick) + 0.5); frames = 0; lastTick = now
		pcall(function()
			local ns = Stats:FindFirstChild("Network"); local ssi = ns and ns:FindFirstChild("ServerStatsItem")
			local dp = ssi and ssi:FindFirstChild("Data Ping"); if dp then State.PingMs = math.floor(dp:GetValue() + 0.5) end
		end)
	end
end))

addConn(RunService.Heartbeat:Connect(function()
	if not State.Running then return end
	if Config.SilentAim and State.CurrentTarget and isAlive(State.CurrentTarget) and not (Config.PauseInSafeZone and State.InSafeZone) then
		State.CachedAimCF = getPredictedTargetCF(State.CurrentTarget)
	else
		State.CachedAimCF = nil
	end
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

					local hpPct = (hum.Health / math.max(hum.MaxHealth, 1)) * 100
					if Config.AutoCriticalEscape and hpPct <= Config.CriticalHPPercent then
						doSmartJump(); doSmartGameDash("ESCAPE", target, targets); State.Status = "CRITICAL ESCAPE"
					else
						if Config.AutoFlashStepBehind or (Config.AutoPunishFrozen and top.frozen) then doFlashStepBehind(target) end
						if Config.AutoSmartDash then
							if hpPct <= Config.DashHealthThreshold then doSmartGameDash("LOW HP", target)
							elseif top.dist > 22 and top.dist <= 65 then doSmartGameDash("GAP CLOSE", target)
							elseif top.dist < 18 and not top.frozen then doSmartGameDash("STRAFE", target) end
						end

						if Config.AutoCombo and #State.ComboSteps > 0 and (not Config.ComboOnlyFrozen or top.frozen) then
							if tick() >= State.NextComboAt then
								local fired = false
								for _ = 1, #State.ComboSteps do
									local step = State.ComboSteps[State.ComboStepIdx]
									State.ComboStepIdx = (State.ComboStepIdx % #State.ComboSteps) + 1
									local rangeOk = (step.Tool == "Blox Fruit") or (top.dist <= 35)
									if step and rangeOk and hasWeaponType(step.Tool) and isSkillReady(step.Key, step.Tool) then
										if triggerBloxSkill(step.Key, step.Tool, target) then
											State.NextComboAt = tick() + (tonumber(step.Delay) or 0.34)
											State.Status = "COMBO [" .. step.Tool .. " " .. step.Key .. "]"
											fired = true; break
										end
									end
								end
								if not fired then State.NextComboAt = tick() + 0.08 end
							end
						elseif Config.AutoSkill and (tick() - State.LastSkill >= Config.SkillInterval) then
							local k = Config.SelectedSkillKey
							if Config.SkillMode == "Cycle All" then
								for _ = 1, #SkillKeys do
									local cand = SkillKeys[State.SkillIdx]; State.SkillIdx = (State.SkillIdx % #SkillKeys) + 1
									if isSkillReady(cand, Config.WeaponType) then k = cand; break end
								end
							end
							if isSkillReady(k, Config.WeaponType) and triggerBloxSkill(k, Config.WeaponType, target) then
								State.LastSkill = tick(); State.Status = "SKILL [" .. tostring(k) .. "]"
							end
						end

						if not Config.NoM1 and Config.AutoAttack then performAutoM1(target, Config.WeaponType) end
					end
				else
					updateTargetHighlight(nil); State.CurrentTarget = nil; State.CachedAimCF = nil; State.TargetName = "None"; State.TargetDist = 0; State.TargetHP = 0; State.TargetFrozen = false; State.Status = "STANDBY"
				end
			end
		else
			applyHitboxExpander({}); updateTargetHighlight(nil); State.CurrentTarget = nil; State.CachedAimCF = nil; State.NearbyEnemyCount = 0
		end
		task.wait(0.08)
	end
end)

spawnLoop(function()
	local tickCount = 0
	while State.Running do
		tickCount = tickCount + 1
		stepHakiRaceAndPvP()
		if Config.PlayerESP or Config.EnemyESP or Config.NpcESP then pcall(updateESP) end
		if State.StatusLabel then
			State.StatusLabel.Text = string.format("%s | PvP: %s | Safe: %s\nTarget: %s (%.1fm) | Kills: %d | FPS: %d | Ping: %dms",
				State.Status, State.InPvP and "ON" or "OFF", State.InSafeZone and "YES" or "NO",
				State.TargetName, State.TargetDist, State.Kills, State.Fps, State.PingMs)
		end
		if tickCount % 40 == 0 then
			local now = tick()
			for m, exp in pairs(State.ThreatMap) do if not isAlive(m) or now > exp then State.ThreatMap[m] = nil end end
			for plr, c in pairs(State.AllyCache) do if not plr.Parent or now > c.exp then State.AllyCache[plr] = nil end end
		end
		task.wait(0.45)
	end
end)
