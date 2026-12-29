-- TEFECİ HUB | BLOX FRUITS COMBAT V2.6 (WindUI + Smart Auto PvP + Z X C V B Spam/Combo)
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

local okUI, WindUI = pcall(function()
	return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
end)
if not okUI or type(WindUI) ~= "table" then
	warn("[TEFECİ HUB] WindUI yüklenemedi: " .. tostring(WindUI))
	return
end

local hasHookMeta = type(env.hookmetamethod) == "function"
local hasNewCClosure = type(env.newcclosure) == "function"
local hasCheckCaller = type(env.checkcaller) == "function"
local hasNamecallMethod = type(env.getnamecallmethod) == "function"
local HooksSupported = hasHookMeta and hasNewCClosure and hasCheckCaller and hasNamecallMethod
env._TFHub_Hooks = env._TFHub_Hooks or { Index = false, Namecall = false, ActiveState = nil }

local SafeZoneKeywords = { "safe zone", "safezone", "güvenli", "guvenli", "saldırılamaz", "saldirilamaz", "zona segura", "zone sûre", "sichere zone", "безопасная зона", "منطقة آمنة", "zona aman" }
local AwakeningKeywords = { "awakening", "awaken", "uyanış", "uyanis", "uyan", "despertar", "éveil", "erwachen", "пробуждение", "kebangkitan", "覚醒", "각성", "觉醒" }

local FruitOpeners = {
	ice = { { "V", 0.36, 0.06 }, { "C", 0.32, 0.06 }, { "Z", 0.30, 0.06 }, { "X", 0.30, 0.06 }, { "B", 0.30, 0.06 } },
	dough = { { "V", 0.40, 0.18 }, { "X", 0.32, 0.06 }, { "C", 0.34, 0.14 }, { "Z", 0.30, 0.06 }, { "B", 0.30, 0.06 } },
	kitsune = { { "C", 0.30, 0.06 }, { "X", 0.30, 0.06 }, { "Z", 0.30, 0.06 }, { "V", 0.32, 0.06 }, { "B", 0.30, 0.06 } },
	portal = { { "Z", 0.30, 0.06 }, { "X", 0.30, 0.06 }, { "C", 0.30, 0.06 }, { "V", 0.32, 0.06 }, { "B", 0.30, 0.06 } },
	rumble = { { "X", 0.32, 0.06 }, { "V", 0.38, 0.12 }, { "C", 0.30, 0.06 }, { "Z", 0.30, 0.06 }, { "B", 0.30, 0.06 } },
	leopard = { { "Z", 0.30, 0.06 }, { "X", 0.30, 0.06 }, { "C", 0.30, 0.06 }, { "V", 0.30, 0.06 }, { "B", 0.30, 0.06 } },
	["t-rex"] = { { "Z", 0.30, 0.06 }, { "C", 0.34, 0.06 }, { "X", 0.30, 0.06 }, { "V", 0.32, 0.06 }, { "B", 0.30, 0.06 } },
	light = { { "V", 0.35, 0.08 }, { "X", 0.30, 0.06 }, { "C", 0.30, 0.06 }, { "Z", 0.30, 0.06 }, { "B", 0.30, 0.06 } },
	magma = { { "V", 0.35, 0.08 }, { "Z", 0.30, 0.06 }, { "C", 0.30, 0.06 }, { "X", 0.30, 0.06 }, { "B", 0.30, 0.06 } },
	dragon = { { "Z", 0.32, 0.06 }, { "X", 0.35, 0.08 }, { "C", 0.38, 0.14 }, { "V", 0.35, 0.08 }, { "B", 0.30, 0.06 } },
	buddha = { { "Z", 0.30, 0.06 }, { "X", 0.30, 0.06 }, { "C", 0.30, 0.06 }, { "V", 0.30, 0.06 }, { "B", 0.30, 0.06 } },
}
local SwordCombos = { ["cursed dual katana"] = { { "Z", 0.30, 0.06 }, { "X", 0.34, 0.10 } }, cdk = { { "Z", 0.30, 0.06 }, { "X", 0.34, 0.10 } }, ["shark anchor"] = { { "Z", 0.30, 0.06 }, { "X", 0.35, 0.06 } }, ["spikey trident"] = { { "X", 0.30, 0.06 }, { "Z", 0.34, 0.06 } }, yama = { { "X", 0.30, 0.06 }, { "Z", 0.30, 0.06 } }, tushita = { { "Z", 0.30, 0.06 }, { "X", 0.30, 0.06 } } }
local StyleFinishers = { godhuman = { { "Z", 0.30, 0.06 }, { "C", 0.35, 0.14 }, { "X", 0.30, 0.06 } }, sanguine = { { "Z", 0.30, 0.06 }, { "C", 0.30, 0.06 }, { "X", 0.30, 0.06 } }, ["dragon talon"] = { { "X", 0.30, 0.06 }, { "Z", 0.30, 0.06 }, { "C", 0.35, 0.10 } }, ["electric claw"] = { { "C", 0.30, 0.06 }, { "Z", 0.30, 0.06 }, { "X", 0.30, 0.06 } } }

local Config = {
	NoM1 = false, AutoAttack = true, AutoCombo = true, ComboOnlyFrozen = false, AutoSkill = true, SkillMode = "Spam All (Z X C V B)", SelectedSkillKey = "Z", SkillInterval = 0.22,
	WeaponType = "Fighting Style & Fruit", TargetType = "Players", PrioritizePlayers = true, TargetPriority = "Closest", AttackRange = 140, AutoPunishFrozen = true, SmartRivalLock = true, OnlyCombatTargets = false, ComboData = "[]",
	SilentAim = false, SilentAimPrediction = 0.14, DynamicCamLock = false, CamSmoothness = 0.28, CamLockOnlyInCombat = false, HitboxExpander = false, HitboxSize = 12,
	AutoSmartDash = true, AutoSkillEvade = true, DashHealthThreshold = 50, AutoAirPvP = true, AutoFlashStepBehind = false, FlashStepDist = 4.5,
	AutoEnablePvP = true, AutoBusoHaki = true, AutoInstinct = true, HideInstinctUI = false, AutoRaceV3 = true, AutoRaceV4 = true, HakiCheckInterval = 1.0, AntiStun = true,
	PauseInSafeZone = true, SkipSafeZoneTargets = true, SkipPvPOffTargets = true, SkipAllies = true, SkipFriends = false,
	TargetHighlight = true, PlayerESP = false, ESPShowAllies = true, EnemyESP = false, NpcESP = false, AntiAFK = true,
	MobileNoKeySteal = false, UserInputPriority = false, LagOptimization = false, AutoSaveConfig = false,
}

local SkillKeys = { "Z", "X", "C", "V", "B" }
local SkillKeyCodes = {
	Z = Enum.KeyCode.Z,
	X = Enum.KeyCode.X,
	C = Enum.KeyCode.C,
	V = Enum.KeyCode.V,
	B = Enum.KeyCode.B,
	F = Enum.KeyCode.F,
	Q = Enum.KeyCode.Q,
	R = Enum.KeyCode.R,
	T = Enum.KeyCode.T,
	Y = Enum.KeyCode.Y,
}

local State = {
	Running = true, IsLoading = false, Status = "AUTO PVP SCAN",
	SilentAimStatus = HooksSupported and "DISABLED (Off by Default)" or "UNSUPPORTED (No Hook API)",
	TargetName = "None", TargetDist = 0, TargetHP = 0, TargetFrozen = false,
	PlayerHpPct = 100, RaceV4Pct = 0,
	InPvP = true, InSafeZone = false, SafeZoneUntil = 0, DeadLockUntil = 0, InCombat = false, Kills = 0,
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
local Window, StatusPara, ComboPara, AimStatusPara, LogsPara = nil, nil, nil, nil, nil

local function setPara(para, title, desc)
	if not para then return end
	pcall(function()
		if type(para.SetTitle) == "function" and title then para:SetTitle(tostring(title)) end
		if type(para.SetDesc) == "function" and desc then para:SetDesc(tostring(desc))
		elseif type(para.Set) == "function" then para:Set(tostring(title or ""), tostring(desc or "")) end
	end)
end

local function refreshLogUI()
	if LogsPara then
		local hdr = string.format("Errors: %d | Lines: %d", State.ErrCount, #State.Logs)
		setPara(LogsPara, hdr, (#State.Logs > 0) and table.concat(State.Logs, "\n") or "Henüz log kaydı yok.")
	end
end
local function addLog(level, msg)
	local lvl = tostring(level or "INFO")
	if lvl == "ERR" then State.ErrCount = State.ErrCount + 1 end
	table.insert(State.Logs, string.format("[%s] [%s] %s", os.date("%H:%M:%S"), lvl, tostring(msg)))
	if #State.Logs > 55 then table.remove(State.Logs, 1) end
	pcall(refreshLogUI)
end
local function copyLogsToClipboard()
	local text = (#State.Logs > 0) and table.concat(State.Logs, "\n") or "No logs."
	local clip = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard) or (syn and syn.write_clipboard) or (Clipboard and Clipboard.set)
	if clip and pcall(clip, text) then
		addLog("INFO", "Loglar panoya kopyalandı!")
		WindUI:Notify({ Title = "Logs", Content = "Panoya kopyalandı!", Duration = 2, Icon = "check" })
		return true
	end
	WindUI:Notify({ Title = "Logs", Content = "Clipboard API desteklenmiyor!", Duration = 2, Icon = "alert-triangle" })
	return false
end

local function addConn(c) if c and State.Running then table.insert(State.Conns, c) elseif c then pcall(function() c:Disconnect() end) end; return c end
local function spawnLoop(fn) if not State.Running then return nil end; local th = task.spawn(function() local ok, err = pcall(fn); if not ok and err then addLog("ERR", tostring(err)) end end); table.insert(State.Threads, th); return th end
pcall(function() addConn(LogService.MessageOut:Connect(function(msg, msgType) if State.Running then if msgType == Enum.MessageType.MessageError then addLog("ERR", msg) elseif msgType == Enum.MessageType.MessageWarning then addLog("WARN", msg) end end end)) end)

local function getRoot(c) return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart) or nil end
local function getHum(c) return c and c:FindFirstChildOfClass("Humanoid") or nil end
local function isAlive(c) if not c or not c.Parent then return false end; local h = getHum(c); if not h or h.Health <= 0 or h:GetState() == Enum.HumanoidStateType.Dead then return false end; if not getRoot(c) then return false end; local plr = Players:GetPlayerFromCharacter(c); if plr and plr.Character ~= c then return false end; return true end
local function isTradingOrSitting(c) local h = getHum(c); return h ~= nil and (h.Sit == true or h.SeatPart ~= nil) end
local function isTouchMode() return Config.MobileNoKeySteal and ((PG and PG:FindFirstChild("TouchGui") ~= nil) or (UserInputService.TouchEnabled and not UserInputService.MouseEnabled)) end
local function isSwimmingOrWaterSkating(char, hum, root)
	if not char or not hum or not root then return false end
	if hum:GetState() == Enum.HumanoidStateType.Swimming or hum.FloorMaterial == Enum.Material.Water then return true end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { char }
	local hit = Workspace:Raycast(root.Position, Vector3.new(0, -10, 0), rp)
	return hit ~= nil and (hit.Material == Enum.Material.Water or (hit.Instance and string.find(string.lower(hit.Instance.Name), "ice") ~= nil))
end

local ManualSkillKeys = { [Enum.KeyCode.Z] = true, [Enum.KeyCode.X] = true, [Enum.KeyCode.C] = true, [Enum.KeyCode.V] = true, [Enum.KeyCode.B] = true, [Enum.KeyCode.F] = true }
addConn(UserInputService.InputBegan:Connect(function(input, gp)
	if not State.Running or State.ScriptCasting then return end
	local ut = input.UserInputType
	if ut == Enum.UserInputType.Touch or ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Keyboard then State.LastManualAction = tick() end
	if Config.UserInputPriority and not gp and ut == Enum.UserInputType.Keyboard and ManualSkillKeys[input.KeyCode] then State.UserBusyUntil = tick() + 0.15 end
end))

local function fireGuiSignal(sig)
	if not sig then return false end
	if type(firesignal) == "function" and pcall(function() firesignal(sig) end) then return true end
	if type(getconnections) == "function" then
		local ok, cs = pcall(function() return getconnections(sig) end)
		if ok and type(cs) == "table" then
			local fired = false
			for _, c in ipairs(cs) do
				pcall(function()
					if type(c.Fire) == "function" then c:Fire(); fired = true
					elseif type(c.Function) == "function" then c.Function(); fired = true end
				end)
			end
			return fired
		end
	end
	return false
end

local function releaseAllHeldKeys()
	for kc in pairs(State.HeldKeys) do
		State.HeldKeys[kc] = nil
		pcall(function() VIM:SendKeyEvent(false, kc, false, game) end)
		if type(keyrelease) == "function" then pcall(keyrelease, kc.Value) end
	end
end

local function pressKey(kc, hold)
	if not kc or not State.Running or isTouchMode() then return false end
	if State.HeldKeys[kc] and (tick() - State.HeldKeys[kc]) < 0.12 then return false end
	local dur = math.clamp(tonumber(hold) or 0.05, 0.03, 0.55)
	State.ScriptCasting = true
	State.HeldKeys[kc] = tick()
	local okV = pcall(function() VIM:SendKeyEvent(true, kc, false, game) end)
	local okK = false
	if type(keypress) == "function" then okK = pcall(keypress, kc.Value) end
	State.ScriptCasting = false
	task.delay(dur, function()
		State.HeldKeys[kc] = nil
		State.ScriptCasting = true
		pcall(function() VIM:SendKeyEvent(false, kc, false, game) end)
		if type(keyrelease) == "function" then pcall(keyrelease, kc.Value) end
		State.ScriptCasting = false
	end)
	return okV or okK
end

-- SAFE ZONE & ALLY & PVP
local function isAllyOrTeammate(plr)
	if not plr or plr == LP then return true end
	local now = tick(); local cached = State.AllyCache[plr]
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
	State.AllyCache[plr] = { val = res, exp = now + 2.5 }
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
			if obj.Visible and isSafeZoneText(obj.Text) then State.SafeZoneUntil = tick() + 2.0; State.InSafeZone = true end
			addConn(obj:GetPropertyChangedSignal("Text"):Connect(function()
				if State.Running and obj.Visible and isSafeZoneText(obj.Text) then State.SafeZoneUntil = tick() + 2.0; State.InSafeZone = true end
			end))
		end
	end
	local notif = PG:FindFirstChild("Notifications", true)
	if notif then for _, ch in ipairs(notif:GetDescendants()) do chk(ch) end; addConn(notif.DescendantAdded:Connect(chk)) end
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
				if math.abs(rel.X) <= half.X + 14 and math.abs(rel.Z) <= half.Z + 14 and math.abs(pos.Y - part.Position.Y) <= 95 then return true end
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

local function isCharInSafeZone(char)
	if not char then return false end
	if char:FindFirstChildOfClass("ForceField") or char:FindFirstChild("SafeZone") or char:GetAttribute("SafeZone") == true or char:GetAttribute("InSafeZone") == true then return true end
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

local function updatePlayerZoneAndPvPState()
	local now = tick()
	if now - State.LastSafeGuiScan >= 3 then
		State.LastSafeGuiScan = now
		local m = PG and PG:FindFirstChild("Main")
		if m then
			if not State.SafeZoneGui or not State.SafeZoneGui.Parent then State.SafeZoneGui = m:FindFirstChild("SafeZone", true) end
			if not State.PvpDisabledGui or not State.PvpDisabledGui.Parent then State.PvpDisabledGui = m:FindFirstChild("PvpDisabled", true) end
		end
	end
	local rawSafe = false
	if State.SafeZoneGui and State.SafeZoneGui.Parent and isGuiActuallyVisible(State.SafeZoneGui) then
		if State.SafeZoneGui:IsA("TextLabel") then
			if State.SafeZoneGui.TextTransparency < 0.85 and isSafeZoneText(State.SafeZoneGui.Text) then rawSafe = true end
		else
			rawSafe = true
		end
	end
	if not rawSafe and LP and (LP:GetAttribute("SafeZone") == true or LP:GetAttribute("InSafeZone") == true or isCharInSafeZone(LP.Character)) then
		rawSafe = true
	end
	if rawSafe then State.SafeZoneUntil = now + 0.5 end
	State.InSafeZone = rawSafe or (now < State.SafeZoneUntil)

	local m = PG and PG:FindFirstChild("Main")
	State.InCombat = ((m and m:FindFirstChild("InCombat") and m.InCombat:IsA("GuiObject") and m.InCombat.Visible) or (LP and LP:GetAttribute("InCombat") == true) or (LP and LP.Character and LP.Character:GetAttribute("InCombat") == true) or (now - State.LastDamageTime < 15)) == true
	local pvpDis = State.PvpDisabledGui or (m and m:FindFirstChild("PvpDisabled", true))
	if pvpDis and pvpDis:IsA("GuiObject") then
		State.InPvP = not isGuiActuallyVisible(pvpDis)
	else
		State.InPvP = (LP and LP:GetAttribute("PvP") ~= false)
	end
end

-- RIVAL & THREAT
local function markCombatThreat(model, duration, isMainRival)
	if tick() < State.DeadLockUntil or not isAlive(LP and LP.Character) or not isAlive(model) then return end
	if Config.SkipSafeZoneTargets and isCharInSafeZone(model) then return end
	local plr = Players:GetPlayerFromCharacter(model)
	if plr and (isAllyOrTeammate(plr) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model))) then return end
	local untilT = tick() + (duration or 18)
	State.ThreatMap[model] = math.max(State.ThreatMap[model] or 0, untilT)
	if isMainRival then State.ActiveRival = model; State.RivalUntil = untilT end
end

local function detectAttackerOnDamage()
	if tick() < State.DeadLockUntil or not isAlive(LP and LP.Character) then return nil end
	local lc = LP.Character; local lr = getRoot(lc); if not lr then return nil end
	local bestM, bestScore = nil, math.huge
	local function check(model, isPlr)
		if not model or model == lc or not isAlive(model) or (Config.SkipSafeZoneTargets and isCharInSafeZone(model)) then return end
		local plr = isPlr and Players:GetPlayerFromCharacter(model) or nil
		if plr and (isAllyOrTeammate(plr) or isTradingOrSitting(model) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model))) then return end
		local r = getRoot(model); if not r then return end
		local d = (r.Position - lr.Position).Magnitude
		if d <= 85 then
			local score = d - (isPlr and 40 or 0)
			if score < bestScore then bestScore = score; bestM = model end
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then check(plr.Character, true) end end
	local enemies = Workspace:FindFirstChild("Enemies"); if enemies then for _, npc in ipairs(enemies:GetChildren()) do check(npc, false) end end
	if bestM then markCombatThreat(bestM, 18, true) end
	return bestM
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

-- SILENT AIM & CAM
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
	if (Config.PauseInSafeZone and State.InSafeZone) or not isAlive(tc) or tick() < State.DeadLockUntil or (Config.SkipSafeZoneTargets and isCharInSafeZone(tc)) then return end
	local now = tick(); if not State.Running or (now - State.LastFlashStep) < 1.5 then return end
	local lc = LP and LP.Character; local lr = getRoot(lc); local hum = getHum(lc); if not isCharMovable(lc, lr, hum) then return end
	local tr = getRoot(tc); if not tr then return end; local dist = (tr.Position - lr.Position).Magnitude; if dist < 5 or dist > 95 then return end
	State.LastFlashStep = now; State.FlashOverrideCF = CFrame.new(tr.Position - (tr.CFrame.LookVector * Config.FlashStepDist) + Vector3.new(0, 1, 0), tr.Position); State.FlashOverrideUntil = now + 0.25; State.Status = "FLASH STEP"
	pressKey(SkillKeyCodes.R, 0.05)
end
local function doSmartJump()
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick(); if not State.Running or (now - State.LastJump) < 0.70 then return end
	local lc = LP and LP.Character; local lr = getRoot(lc); local hum = getHum(lc); if not isCharMovable(lc, lr, hum) then return end
	State.LastJump = now; hum.Jump = true
end
local function doSmartGameDash(reason, threatModel)
	if (Config.PauseInSafeZone and State.InSafeZone) or tick() < State.DeadLockUntil then return end
	local now = tick(); if (reason == "GAP CLOSE" or reason == "STRAFE") and (now - State.LastSkillCast < 0.55) then return end
	if not State.Running or (now - State.LastDash) < 1.40 then return end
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
	pressKey(SkillKeyCodes.Q, 0.05)
end

local function restoreHitboxes() for root, orig in pairs(State.OrigHitboxes) do if root and root.Parent then root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end end; table.clear(State.OrigHitboxes) end
local function applyHitboxExpander(targets)
	if not Config.HitboxExpander then if next(State.OrigHitboxes) ~= nil then restoreHitboxes() end; return end
	local active = {}; for _, t in ipairs(targets) do local r = t.root; if r and r.Parent then active[r] = true; if not State.OrigHitboxes[r] then State.OrigHitboxes[r] = { Size = r.Size, Transparency = r.Transparency, CanCollide = r.CanCollide } end; local sz = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize); if r.Size ~= sz then r.Size = sz; r.Transparency = 0.75; r.CanCollide = false end end end
	for root, orig in pairs(State.OrigHitboxes) do if not active[root] or not root.Parent then if root and root.Parent then root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end; State.OrigHitboxes[root] = nil end end
end

-- WEAPON & SKILLS LAYER (Fighting Style & Fruit + Z X C V B)
local FruitNames = { "fruit", "meyve", "ice", "buz", "dough", "hamur", "kitsune", "portal", "rumble", "leopard", "t-rex", "light", "magma", "venom", "spirit", "control", "dragon", "ejderha", "buddha", "yeti", "gas", "flame", "quake", "shadow", "mammoth", "blizzard", "sound", "phoenix", "spider", "love", "sand", "dark", "rubber", "diamond", "barrier", "ghost", "gravity", "creation", "eagle" }
local function isFightingStyleTool(tool)
	if not tool or not tool:IsA("Tool") then return false end
	local tip = tostring(tool.ToolTip or ""); local nm = string.lower(tool.Name)
	return tip == "Melee" or tip == "Fighting Style" or string.find(nm, "combat", 1, true) or string.find(nm, "step", 1, true) or string.find(nm, "karate", 1, true) or string.find(nm, "claw", 1, true) or string.find(nm, "superhuman", 1, true) or string.find(nm, "godhuman", 1, true) or string.find(nm, "sanguine", 1, true) or string.find(nm, "breath", 1, true) or string.find(nm, "talon", 1, true)
end
local function isFruitTool(tool)
	if not tool or not tool:IsA("Tool") then return false end
	local tip = tostring(tool.ToolTip or ""); local nm = string.lower(tool.Name)
	if tip == "Blox Fruit" or tip == "Fruit" then return true end
	for _, fn in ipairs(FruitNames) do if string.find(nm, fn, 1, true) then return true end end
	return false
end
local function matchWeaponTool(tool, forceType)
	if not tool or not tool:IsA("Tool") then return false end
	local wt = forceType or Config.WeaponType
	if wt == "All" then return true end
	if wt == "Fighting Style & Fruit" then return isFightingStyleTool(tool) or isFruitTool(tool) end
	if wt == "Blox Fruit" then return isFruitTool(tool) end
	if wt == "Melee" or wt == "Fighting Style" then return isFightingStyleTool(tool) end
	local tip = tostring(tool.ToolTip or ""); local nm = string.lower(tool.Name)
	if wt == "Sword" then return tip == "Sword" or string.find(nm, "katana", 1, true) or string.find(nm, "cdk", 1, true) or string.find(nm, "yama", 1, true) or string.find(nm, "tushita", 1, true) or string.find(nm, "anchor", 1, true) or string.find(nm, "trident", 1, true) or string.find(nm, "cane", 1, true) or string.find(nm, "blade", 1, true) or string.find(nm, "sword", 1, true) end
	if wt == "Gun" then return tip == "Gun" or string.find(nm, "rifle", 1, true) or string.find(nm, "bazooka", 1, true) or string.find(nm, "guitar", 1, true) or string.find(nm, "kabucha", 1, true) end
	return false
end

local function detectEquippedLoadout()
	local m, f, s = nil, nil, nil
	local function scan(c)
		if not c then return end
		for _, ch in ipairs(c:GetChildren()) do
			if ch:IsA("Tool") then
				if not f and isFruitTool(ch) then f = ch.Name end
				if not m and isFightingStyleTool(ch) then m = ch.Name end
				if not s and matchWeaponTool(ch, "Sword") then s = ch.Name end
			end
		end
	end
	scan(LP and LP.Character); scan(LP and LP:FindFirstChildOfClass("Backpack"))
	return f, s, m
end

local function validateComboSteps(steps)
	if type(steps) ~= "table" then return {} end
	local vt = { ["Fighting Style & Fruit"] = true, ["Blox Fruit"] = true, Melee = true, ["Fighting Style"] = true, Sword = true, Gun = true }
	local clean = {}
	for _, s in ipairs(steps) do
		if type(s) == "table" and vt[s.Tool] and type(s.Key) == "string" then
			local k = string.upper(s.Key)
			if SkillKeyCodes[k] then
				table.insert(clean, { Tool = s.Tool, Key = k, Delay = math.clamp(tonumber(s.Delay) or 0.30, 0.18, 3.0), Hold = math.clamp(tonumber(s.Hold) or 0.06, 0.04, 0.60) })
			end
		end
	end
	return clean
end

local function refreshComboDisplay()
	State.ComboSteps = validateComboSteps(State.ComboSteps)
	Config.ComboData = HttpService:JSONEncode(State.ComboSteps)
	if ComboPara then
		local p = { "Loadout: " .. tostring(State.DetectedLoadout) }
		for i, s in ipairs(State.ComboSteps) do
			table.insert(p, string.format("%d. [%s: %s] (%.2fs)", i, s.Tool, s.Key, s.Delay))
		end
		setPara(ComboPara, "Active Skill Combo (Z X C V B)", #State.ComboSteps > 0 and table.concat(p, "\n") or "Combo empty.")
	end
end

local function generateBestComboForLoadout()
	local fn, sn, mn = detectEquippedLoadout()
	local fL, sL, mL = string.lower(tostring(fn or "")), string.lower(tostring(sn or "")), string.lower(tostring(mn or ""))
	local fSeq = { { "Z", 0.30, 0.06 }, { "X", 0.32, 0.06 }, { "C", 0.34, 0.10 }, { "V", 0.38, 0.12 }, { "B", 0.30, 0.06 } }
	local mSeq = { { "Z", 0.30, 0.06 }, { "X", 0.32, 0.06 }, { "C", 0.35, 0.10 } }
	local sSeq = { { "Z", 0.30, 0.06 }, { "X", 0.34, 0.08 } }
	for k, seq in pairs(FruitOpeners) do if string.find(fL, k, 1, true) then fSeq = seq; break end end
	for k, seq in pairs(StyleFinishers) do if string.find(mL, k, 1, true) then mSeq = seq; break end end
	for k, seq in pairs(SwordCombos) do if string.find(sL, k, 1, true) then sSeq = seq; break end end
	local steps, ld = {}, {}
	if mn then for _, s in ipairs(mSeq) do table.insert(steps, { Tool = "Melee", Key = s[1], Delay = s[2], Hold = s[3] }) end; table.insert(ld, mn) end
	if fn then for _, s in ipairs(fSeq) do table.insert(steps, { Tool = "Blox Fruit", Key = s[1], Delay = s[2], Hold = s[3] }) end; table.insert(ld, fn) end
	if #steps == 0 and sn then for _, s in ipairs(sSeq) do table.insert(steps, { Tool = "Sword", Key = s[1], Delay = s[2], Hold = s[3] }) end; table.insert(ld, sn) end
	if #steps == 0 then
		steps = {
			{ Tool = "Fighting Style & Fruit", Key = "Z", Delay = 0.28, Hold = 0.06 },
			{ Tool = "Fighting Style & Fruit", Key = "X", Delay = 0.28, Hold = 0.06 },
			{ Tool = "Fighting Style & Fruit", Key = "C", Delay = 0.30, Hold = 0.08 },
			{ Tool = "Fighting Style & Fruit", Key = "V", Delay = 0.34, Hold = 0.10 },
			{ Tool = "Fighting Style & Fruit", Key = "B", Delay = 0.28, Hold = 0.06 },
		}
		table.insert(ld, "Default Style & Fruit (Z-X-C-V-B)")
	end
	State.ComboSteps = steps; State.ComboStepIdx = 1; State.DetectedLoadout = table.concat(ld, " + ")
	refreshComboDisplay()
	return State.DetectedLoadout
end

local function equipSelectedWeapon(forceType)
	local char = LP and LP.Character; local hum = getHum(char); if not char or not hum or hum.Health <= 0 then return nil end
	for _, ch in ipairs(char:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then return ch end end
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

local function refreshSkillCache(forceLog)
	local now = tick(); local curTool = LP and LP.Character and LP.Character:FindFirstChildOfClass("Tool")
	if not forceLog and curTool == State.LastCachedTool and (now - State.LastSkillScan < 1.5) then return end
	State.LastCachedTool = curTool; State.LastSkillScan = now; table.clear(State.SkillCache); table.clear(State.SkillBtnCache)
	local roots = {}
	local m = PG and PG:FindFirstChild("Main")
	if m then
		local sk = m:FindFirstChild("SkillsLayer") or m:FindFirstChild("Skills")
		if sk then table.insert(roots, sk) end
	end
	local tg = PG and PG:FindFirstChild("TouchGui")
	if tg then table.insert(roots, tg) end

	local foundCount = 0
	for _, rootGui in ipairs(roots) do
		for _, obj in ipairs(rootGui:GetDescendants()) do
			if obj:IsA("GuiObject") and obj.Name ~= "Title" then
				local matchedKey = nil
				local upName = string.upper(obj.Name)
				for _, k in ipairs(SkillKeys) do
					if upName == k or string.find(upName, "^" .. k .. "[^A-Z]") or string.find(upName, "%[" .. k .. "%]") or string.find(upName, "SKILL" .. k) then
						matchedKey = k; break
					end
					if (obj:IsA("TextLabel") or obj:IsA("TextButton")) then
						local upTxt = string.upper(tostring(obj.Text or ""))
						if upTxt == k or string.find(upTxt, "^" .. k .. "[^A-Z]") or string.find(upTxt, "%[" .. k .. "%]") then
							matchedKey = k; break
						end
					end
				end
				if matchedKey then
					local slot = obj:IsA("GuiButton") and obj or obj:FindFirstAncestorWhichIsA("GuiButton") or obj.Parent
					if slot then
						local cd = slot:FindFirstChild("Cooldown", true)
						if cd and cd:IsA("GuiObject") then State.SkillCache[matchedKey] = cd end
						local btns = State.SkillBtnCache[matchedKey] or {}
						if slot:IsA("GuiButton") then table.insert(btns, slot) end
						for _, sub in ipairs(slot:GetDescendants()) do if sub:IsA("GuiButton") then table.insert(btns, sub) end end
						if #btns > 0 then State.SkillBtnCache[matchedKey] = btns; foundCount = foundCount + 1 end
					end
				end
			end
		end
	end
	if forceLog then addLog("INFO", string.format("Skill Cache [%s]: %d buton eşleşti.", curTool and curTool.Name or "None", foundCount)) end
end

local function isSkillReady(keyStr, toolType)
	local tKey = tostring(toolType or Config.WeaponType)
	if State.SkillCooldowns[tKey] and tick() < (State.SkillCooldowns[tKey][keyStr] or 0) then return false end
	refreshSkillCache()
	local cd = State.SkillCache[keyStr]
	if cd and cd.Parent and cd.Visible and (cd.Size.Y.Scale > 0.45 or cd.Size.X.Scale > 0.45) then return false end
	return true
end

local function fireSkillButtonObj(btn)
	if not btn or not btn:IsA("GuiButton") then return false end
	State.ScriptCasting = true; local fired = false
	if fireGuiSignal(btn.Activated) then fired = true end
	if fireGuiSignal(btn.MouseButton1Click) then fired = true end
	if fireGuiSignal(btn.MouseButton1Down) then fired = true end
	if type(firesignal) == "function" and pcall(firesignal, btn.TouchTap) then fired = true end
	if btn.Visible and btn.AbsoluteSize.X > 0 and btn.AbsoluteSize.Y > 0 then
		local cx = btn.AbsolutePosition.X + (btn.AbsoluteSize.X * 0.5)
		local cy = btn.AbsolutePosition.Y + (btn.AbsoluteSize.Y * 0.5)
		pcall(function()
			VIM:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
			task.delay(0.04, function() pcall(function() VIM:SendMouseButtonEvent(cx, cy, 0, false, game, 1) end) end)
		end)
		fired = true
	end
	State.ScriptCasting = false
	return fired
end

local function castSkillNow(keyStr, kc, toolType, holdSec)
	local sentKey = pressKey(kc, holdSec or 0.05)
	refreshSkillCache()
	local sentBtn = false
	local btns = State.SkillBtnCache[keyStr]
	if btns then
		for _, b in ipairs(btns) do
			if b and b.Parent and fireSkillButtonObj(b) then sentBtn = true end
		end
	end
	local tKey = tostring(toolType or Config.WeaponType)
	State.SkillCooldowns[tKey] = State.SkillCooldowns[tKey] or {}
	State.SkillCooldowns[tKey][keyStr] = tick() + 0.32
	return sentKey or sentBtn or true
end

local function triggerBloxSkill(keyName, forceToolType, targetChar, holdSec)
	if not State.Running or tick() < State.DeadLockUntil then return false end
	local lc = LP and LP.Character; if not isAlive(lc) or not isAlive(targetChar) then return false end
	if (Config.PauseInSafeZone and State.InSafeZone) or (Config.SkipSafeZoneTargets and isCharInSafeZone(targetChar)) then return false end
	local plr = Players:GetPlayerFromCharacter(targetChar)
	if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return false end
	local keyStr = string.upper(tostring(keyName or "Z"))
	local kc = SkillKeyCodes[keyStr]; if not kc then return false end
	local toolType = forceToolType or Config.WeaponType
	local curTool = lc:FindFirstChildOfClass("Tool")
	if not curTool or not matchWeaponTool(curTool, toolType) then
		equipSelectedWeapon(toolType)
	end
	if castSkillNow(keyStr, kc, toolType, holdSec) then
		State.LastSkillCast = tick()
		markCombatThreat(targetChar, 14, true)
		return true
	end
	return false
end

local function performAutoM1(targetChar, forceToolType)
	if Config.NoM1 then return end
	local lc = LP and LP.Character; if tick() < State.DeadLockUntil or not isAlive(lc) or not isAlive(targetChar) then return end
	if (Config.PauseInSafeZone and State.InSafeZone) or (Config.SkipSafeZoneTargets and isCharInSafeZone(targetChar)) then return end
	local plr = Players:GetPlayerFromCharacter(targetChar)
	if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return end
	local now = tick(); if now - State.LastSkillCast < 0.14 or now - State.LastAttack < 0.26 then return end
	local tool = equipSelectedWeapon(forceToolType or Config.WeaponType); if not tool then return end
	State.LastAttack = now; markCombatThreat(targetChar, 12, false); pcall(function() tool:Activate() end)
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
	State.RaceV4Pct = math.floor(getRaceEnergyPct(char) + 0.5)
	if hum then State.PlayerHpPct = math.floor((hum.Health / math.max(hum.MaxHealth, 1)) * 100 + 0.5) end
	if now - State.LastHakiCheck < Config.HakiCheckInterval then return end; State.LastHakiCheck = now
	if now < State.DeadLockUntil or not char or not hum or hum.Health <= 0 then return end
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
		local prev = State.EnemyLastHP[m]; if prev and h.Health < prev and recentlyAttacked and (r.Position - lr.Position).Magnitude <= 85 then markCombatThreat(m, 18, true) end; State.EnemyLastHP[m] = h.Health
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
		if plr then
			if isAllyOrTeammate(plr) or isTradingOrSitting(model) then return end
			if Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model) then return end
		end
		local r = getRoot(model); local h = getHum(model); if not r or not h then return end
		local d = (r.Position - lr.Position).Magnitude
		local isRival = (model == State.ActiveRival); local isThreat = ((State.ThreatMap[model] or 0) > now)
		if Config.OnlyCombatTargets and not (isRival or isThreat) then return end
		if d <= ((isRival or isThreat) and (Config.AttackRange * 1.45) or Config.AttackRange) then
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
local function saveConfig(name)
	ensureCfgFolder(); Config.ComboData = HttpService:JSONEncode(validateComboSteps(State.ComboSteps))
	local okJ, js = pcall(function() return HttpService:JSONEncode(Config) end); if not okJ then addLog("ERR", "Config encode hatası"); return false end
	State.CfgMemory[name] = js; if type(writefile) == "function" then pcall(function() writefile(State.CfgFolder .. "/" .. name .. ".json", js) end) end
	addLog("INFO", "Config kaydedildi: " .. name); WindUI:Notify({ Title = "Config", Content = name .. " kaydedildi!", Duration = 2, Icon = "save" }); return true
end
local function loadConfig(name)
	local raw = State.CfgMemory[name]; if not raw and type(readfile) == "function" and type(isfile) == "function" and isfile(State.CfgFolder .. "/" .. name .. ".json") then local ok, t = pcall(readfile, State.CfgFolder .. "/" .. name .. ".json"); if ok then raw = t end end
	if not raw then addLog("WARN", "Config bulunamadı: " .. name); return false end; local okJ, dec = pcall(function() return HttpService:JSONDecode(raw) end); if not okJ or type(dec) ~= "table" then addLog("ERR", "Bozuk config JSON"); return false end
	State.IsLoading = true; dec.SilentAim = false
	for k, v in pairs(dec) do if Config[k] ~= nil and type(Config[k]) == type(v) then Config[k] = v; if Controls[k] and Controls[k].Set then pcall(function() Controls[k]:Set(v) end) end end end
	local okC, steps = pcall(function() return HttpService:JSONDecode(Config.ComboData) end); if okC and type(steps) == "table" then State.ComboSteps = validateComboSteps(steps); refreshComboDisplay() end
	State.IsLoading = false; applyAdvancedLagOptimizer(Config.LagOptimization); updateESP(); addLog("INFO", "Config yüklendi: " .. name)
	WindUI:Notify({ Title = "Config", Content = name .. " yüklendi!", Duration = 2, Icon = "folder-open" }); return true
end
local function unloadHub()
	State.Running = false; env._TFHub_Hooks.ActiveState = nil; releaseAllHeldKeys(); applyAdvancedLagOptimizer(false)
	pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end); restoreHitboxes(); updateTargetHighlight(nil)
	for _, c in ipairs(State.Conns) do pcall(function() c:Disconnect() end) end; State.Conns = {}
	for _, c in ipairs(State.CharConns) do pcall(function() c:Disconnect() end) end; State.CharConns = {}
	for _, th in ipairs(State.Threads) do if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end end; State.Threads = {}
	for m in pairs(State.ESPObjects) do removeESP(m) end
	if Window and type(Window.Destroy) == "function" then pcall(function() Window:Destroy() end) end
	if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub

-- WINDUI
Window = WindUI:CreateWindow({
	Title = "TEFECİ HUB", Icon = "swords", Author = "Blox Fruits Combat V2.6",
	Folder = "TFHub_BF_WindUI", Size = UDim2.fromOffset(580, 420), Transparent = true, Theme = "Dark", SideBarWidth = 165,
})

local TabCombat   = Window:Tab({ Title = "COMBAT", Icon = "swords" })
local TabAim      = Window:Tab({ Title = "AIM", Icon = "crosshair" })
local TabMovement = Window:Tab({ Title = "MOVEMENT", Icon = "wind" })
local TabDefense  = Window:Tab({ Title = "DEFENSE", Icon = "shield" })
local TabPlayer   = Window:Tab({ Title = "PLAYER", Icon = "eye" })
local TabSettings = Window:Tab({ Title = "SETTINGS", Icon = "settings" })
local TabLogs     = Window:Tab({ Title = "LOGS", Icon = "terminal" })

StatusPara    = TabCombat:Paragraph({ Title = "Combat Status", Desc = "AUTO PVP SCAN" })
ComboPara     = TabCombat:Paragraph({ Title = "Active Skill Combo (Z X C V B)", Desc = "Auto" })
AimStatusPara = TabAim:Paragraph({ Title = "Silent Aim Status", Desc = State.SilentAimStatus })
LogsPara      = TabLogs:Paragraph({ Title = "Errors: 0 | Lines: 0", Desc = "Henüz log kaydı yok." })

Controls.AutoCombo = TabCombat:Toggle({ Title = "Auto Combo (Z X C V B)", Value = Config.AutoCombo, Callback = function(v) Config.AutoCombo = v; State.ComboStepIdx = 1 end })
Controls.AutoSkill = TabCombat:Toggle({ Title = "Auto Skill Spam (Z X C V B)", Value = Config.AutoSkill, Callback = function(v) Config.AutoSkill = v end })
Controls.AutoAttack = TabCombat:Toggle({ Title = "Auto M1", Value = Config.AutoAttack, Callback = function(v) Config.AutoAttack = v; if v and Config.NoM1 then Config.NoM1 = false end end })
Controls.NoM1 = TabCombat:Toggle({ Title = "No M1 (Skills Only)", Value = Config.NoM1, Callback = function(v) Config.NoM1 = v; if v then Config.AutoAttack = false end end })
Controls.OnlyCombatTargets = TabCombat:Toggle({ Title = "Only Lock Combat Targets", Value = Config.OnlyCombatTargets, Callback = function(v) Config.OnlyCombatTargets = v end })
Controls.WeaponType = TabCombat:Dropdown({
	Title = "Weapon Type",
	Values = { "Fighting Style & Fruit", "Blox Fruit", "Melee", "Sword", "Gun", "All" },
	Value = Config.WeaponType,
	Callback = function(v) Config.WeaponType = v; generateBestComboForLoadout() end,
})
Controls.SkillMode = TabCombat:Dropdown({ Title = "Skill Mode", Values = { "Spam All (Z X C V B)", "Cycle All", "Single Key" }, Value = Config.SkillMode, Callback = function(v) Config.SkillMode = v end })
Controls.SelectedSkillKey = TabCombat:Dropdown({ Title = "Single Skill Key", Values = { "Z", "X", "C", "V", "B" }, Value = Config.SelectedSkillKey, Callback = function(v) Config.SelectedSkillKey = v end })
Controls.SkillInterval = TabCombat:Slider({ Title = "Auto Skill Spam Speed (s)", Step = 0.02, Value = { Min = 0.10, Max = 1.5, Default = Config.SkillInterval }, Callback = function(v) Config.SkillInterval = v end })
Controls.TargetType = TabCombat:Dropdown({ Title = "Target Type", Values = { "Players", "Both", "NPCs" }, Value = Config.TargetType, Callback = function(v) Config.TargetType = v end })
Controls.TargetPriority = TabCombat:Dropdown({ Title = "Target Priority", Values = { "Closest", "LowestHP" }, Value = Config.TargetPriority, Callback = function(v) Config.TargetPriority = v end })
Controls.AttackRange = TabCombat:Slider({ Title = "Attack Range (m)", Step = 5, Value = { Min = 20, Max = 180, Default = Config.AttackRange }, Callback = function(v) Config.AttackRange = v end })
Controls.PrioritizePlayers = TabCombat:Toggle({ Title = "Prioritize Players", Value = Config.PrioritizePlayers, Callback = function(v) Config.PrioritizePlayers = v end })
Controls.SmartRivalLock = TabCombat:Toggle({ Title = "Smart Rival Lock", Value = Config.SmartRivalLock, Callback = function(v) Config.SmartRivalLock = v; if not v then State.ActiveRival = nil end end })
TabCombat:Button({ Title = "Regenerate Skill Combo", Icon = "zap", Callback = function() local ld = generateBestComboForLoadout(); WindUI:Notify({ Title = "Combo", Content = ld .. " üretildi!", Duration = 2, Icon = "zap" }) end })

Controls.SilentAim = TabAim:Toggle({ Title = "Silent Aim (2nd-Order Pred)", Value = Config.SilentAim, Callback = function(v) Config.SilentAim = v and installSilentAimHooks() or false; setPara(AimStatusPara, "Silent Aim Status", State.SilentAimStatus) end })
Controls.SilentAimPrediction = TabAim:Slider({ Title = "Prediction (s)", Step = 0.01, Value = { Min = 0, Max = 0.35, Default = Config.SilentAimPrediction }, Callback = function(v) Config.SilentAimPrediction = v end })
Controls.DynamicCamLock = TabAim:Toggle({ Title = "Dynamic Camera Lock", Value = Config.DynamicCamLock, Callback = function(v) Config.DynamicCamLock = v end })
Controls.CamSmoothness = TabAim:Slider({ Title = "Camera Smoothness", Step = 0.02, Value = { Min = 0.08, Max = 1.0, Default = Config.CamSmoothness }, Callback = function(v) Config.CamSmoothness = v end })
Controls.HitboxExpander = TabAim:Toggle({ Title = "Hitbox Expander", Value = Config.HitboxExpander, Callback = function(v) Config.HitboxExpander = v; if not v then restoreHitboxes() end end })
Controls.HitboxSize = TabAim:Slider({ Title = "Hitbox Size", Step = 1, Value = { Min = 4, Max = 30, Default = Config.HitboxSize }, Callback = function(v) Config.HitboxSize = v end })

Controls.AutoSmartDash = TabMovement:Toggle({ Title = "Smart Dash (Gap/Strafe)", Value = Config.AutoSmartDash, Callback = function(v) Config.AutoSmartDash = v end })
Controls.AutoSkillEvade = TabMovement:Toggle({ Title = "Skill Evade (Burst Strafe)", Value = Config.AutoSkillEvade, Callback = function(v) Config.AutoSkillEvade = v end })
Controls.AutoAirPvP = TabMovement:Toggle({ Title = "Air PvP Jump", Value = Config.AutoAirPvP, Callback = function(v) Config.AutoAirPvP = v end })
Controls.AutoFlashStepBehind = TabMovement:Toggle({ Title = "Flash Step Behind (R)", Value = Config.AutoFlashStepBehind, Callback = function(v) Config.AutoFlashStepBehind = v end })
Controls.FlashStepDist = TabMovement:Slider({ Title = "Flash Step Distance", Step = 0.5, Value = { Min = 2, Max = 10, Default = Config.FlashStepDist }, Callback = function(v) Config.FlashStepDist = v end })

Controls.AutoEnablePvP = TabDefense:Toggle({ Title = "Auto Enable PvP", Value = Config.AutoEnablePvP, Callback = function(v) Config.AutoEnablePvP = v end })
Controls.AutoBusoHaki = TabDefense:Toggle({ Title = "Auto Buso Haki", Value = Config.AutoBusoHaki, Callback = function(v) Config.AutoBusoHaki = v end })
Controls.AutoInstinct = TabDefense:Toggle({ Title = "Auto Ken Haki", Value = Config.AutoInstinct, Callback = function(v) Config.AutoInstinct = v end })
Controls.HideInstinctUI = TabDefense:Toggle({ Title = "Hide Instinct UI", Value = Config.HideInstinctUI, Callback = function(v) Config.HideInstinctUI = v; if v then applyHideInstinctUI() end end })
Controls.AutoRaceV3 = TabDefense:Toggle({ Title = "Auto Race V3", Value = Config.AutoRaceV3, Callback = function(v) Config.AutoRaceV3 = v end })
Controls.AutoRaceV4 = TabDefense:Toggle({ Title = "Auto Race V4", Value = Config.AutoRaceV4, Callback = function(v) Config.AutoRaceV4 = v end })
Controls.AntiStun = TabDefense:Toggle({ Title = "Anti-Stun (Safe)", Value = Config.AntiStun, Callback = function(v) Config.AntiStun = v end })
Controls.PauseInSafeZone = TabDefense:Toggle({ Title = "Pause In SafeZone", Value = Config.PauseInSafeZone, Callback = function(v) Config.PauseInSafeZone = v end })
Controls.SkipSafeZoneTargets = TabDefense:Toggle({ Title = "Skip SafeZone Targets", Value = Config.SkipSafeZoneTargets, Callback = function(v) Config.SkipSafeZoneTargets = v end })
Controls.SkipPvPOffTargets = TabDefense:Toggle({ Title = "Skip PvP OFF Targets", Value = Config.SkipPvPOffTargets, Callback = function(v) Config.SkipPvPOffTargets = v end })
Controls.SkipAllies = TabDefense:Toggle({ Title = "Skip Allies / Crew", Value = Config.SkipAllies, Callback = function(v) Config.SkipAllies = v; table.clear(State.AllyCache) end })
Controls.SkipFriends = TabDefense:Toggle({ Title = "Skip Roblox Friends", Value = Config.SkipFriends, Callback = function(v) Config.SkipFriends = v; table.clear(State.AllyCache) end })

Controls.TargetHighlight = TabPlayer:Toggle({ Title = "Target Highlight", Value = Config.TargetHighlight, Callback = function(v) Config.TargetHighlight = v; if not v then updateTargetHighlight(nil) end end })
Controls.PlayerESP = TabPlayer:Toggle({ Title = "Player ESP", Value = Config.PlayerESP, Callback = function(v) Config.PlayerESP = v; updateESP() end })
Controls.ESPShowAllies = TabPlayer:Toggle({ Title = "Show Allies in ESP", Value = Config.ESPShowAllies, Callback = function(v) Config.ESPShowAllies = v; updateESP() end })
Controls.EnemyESP = TabPlayer:Toggle({ Title = "Enemy ESP", Value = Config.EnemyESP, Callback = function(v) Config.EnemyESP = v; updateESP() end })
Controls.NpcESP = TabPlayer:Toggle({ Title = "NPC ESP", Value = Config.NpcESP, Callback = function(v) Config.NpcESP = v; updateESP() end })
Controls.AntiAFK = TabPlayer:Toggle({ Title = "Anti-AFK (Safe)", Value = Config.AntiAFK, Callback = function(v) Config.AntiAFK = v end })

Controls.MobileNoKeySteal = TabSettings:Toggle({ Title = "Block VIM Keys on Mobile", Value = Config.MobileNoKeySteal, Callback = function(v) Config.MobileNoKeySteal = v end })
Controls.UserInputPriority = TabSettings:Toggle({ Title = "User Input Priority", Value = Config.UserInputPriority, Callback = function(v) Config.UserInputPriority = v end })
Controls.LagOptimization = TabSettings:Toggle({ Title = "FPS Optimizer (Reversible)", Value = Config.LagOptimization, Callback = function(v) Config.LagOptimization = v; applyAdvancedLagOptimizer(v) end })
Controls.AutoSaveConfig = TabSettings:Toggle({ Title = "Auto Save Config", Value = Config.AutoSaveConfig, Callback = function(v) Config.AutoSaveConfig = v end })
TabSettings:Button({ Title = "Save Config Now", Icon = "save", Callback = function() saveConfig(State.SelectedCfg) end })
TabSettings:Button({ Title = "Load Saved Config", Icon = "folder-open", Callback = function() loadConfig(State.SelectedCfg) end })
TabSettings:Button({ Title = "Unload Hub", Icon = "power", Callback = unloadHub })

TabLogs:Button({ Title = "COPY LOGS", Icon = "copy", Callback = copyLogsToClipboard })
TabLogs:Button({ Title = "SCAN SKILLS UI", Icon = "search", Callback = function() refreshSkillCache(true) end })
TabLogs:Button({ Title = "CLEAR LOGS", Icon = "trash-2", Callback = function() table.clear(State.Logs); State.ErrCount = 0; refreshLogUI() end })

hookSafeZoneFolder(); hookSafeZoneNotifications(); setupDynamicCamLock(); generateBestComboForLoadout()
task.delay(1.2, function() if State.Running then generateBestComboForLoadout() end end)
addLog("INFO", "TEFECİ HUB V2.6 aktif (Auto PvP + Z X C V B Spam/Combo).")
refreshLogUI()

if LP then addConn(LP.Idled:Connect(function() if State.Running and Config.AntiAFK then local lc = LP.Character; local hum = getHum(lc); local lr = getRoot(lc); if hum and lr and hum.Health > 0 and not hum.Sit and not isSwimmingOrWaterSkating(lc, hum, lr) then hum.Jump = true end end end)) end

local function clearCombatLocksOnDeath() State.CurrentTarget = nil; State.CachedAimCF = nil; State.ActiveRival = nil; State.TargetName = "None"; State.LastDamageTime = 0; State.InCombat = false; State.DeadLockUntil = tick() + 3.0; table.clear(State.ThreatMap); restoreHitboxes(); updateTargetHighlight(nil) end
local function hookDamageDash(char)
	for _, c in ipairs(State.CharConns) do pcall(function() c:Disconnect() end) end; State.CharConns = {}
	local hum = getHum(char) or char:WaitForChild("Humanoid", 5); if not hum or not State.Running then return end; State.LastHealth = hum.Health
	task.delay(0.8, function() if State.Running then generateBestComboForLoadout() end end)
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
				applyHitboxExpander({}); updateTargetHighlight(nil); State.CurrentTarget = nil; State.CachedAimCF = nil; State.NearbyEnemyCount = 0; State.Status = "SAFE ZONE (PAUSED)"
			else
				local targets = getNearbyTargets(); applyHitboxExpander(targets); local top = targets[1]; State.NearbyEnemyCount = #targets
				if top and isAlive(top.model) and not (top.isPlayer and isTradingOrSitting(top.model)) then
					local target = top.model; State.CurrentTarget = target; State.TargetName = target.Name
					State.TargetDist = math.floor(top.dist * 10 + 0.5) / 10; State.TargetHP = math.floor(top.hum.Health + 0.5); State.TargetFrozen = top.frozen
					updateTargetHighlight(target, top.isRival)

					if Config.AutoAirPvP and (top.hum.FloorMaterial == Enum.Material.Air or (top.root.Position.Y - lr.Position.Y) > 8) then doSmartJump() end
					if Config.AutoFlashStepBehind or (Config.AutoPunishFrozen and top.frozen) then doFlashStepBehind(target) end
					if Config.AutoSmartDash then
						if top.dist > 22 and top.dist <= 75 then doSmartGameDash("GAP CLOSE", target)
						elseif top.dist < 18 and not top.frozen then doSmartGameDash("STRAFE", target) end
					end

					if Config.AutoCombo and (not Config.ComboOnlyFrozen or top.frozen) then
						if #State.ComboSteps == 0 then generateBestComboForLoadout() end
						if #State.ComboSteps > 0 and tick() >= State.NextComboAt then
							local fired = false
							for _ = 1, #State.ComboSteps do
								local step = State.ComboSteps[State.ComboStepIdx]; State.ComboStepIdx = (State.ComboStepIdx % #State.ComboSteps) + 1
								local stepTool = step.Tool
								if Config.WeaponType == "Fighting Style & Fruit" and (stepTool == "Melee" or stepTool == "Blox Fruit") then
									stepTool = "Fighting Style & Fruit"
								end
								if step and isSkillReady(step.Key, stepTool) then
									if triggerBloxSkill(step.Key, stepTool, target, step.Hold) then
										State.NextComboAt = tick() + (tonumber(step.Delay) or 0.25)
										State.Status = "COMBO [" .. step.Key .. "]"
										fired = true; break
									end
								end
							end
							if not fired then State.NextComboAt = tick() + 0.08 end
						end
					end

					if Config.AutoSkill and (tick() - State.LastSkill >= Config.SkillInterval) then
						if Config.SkillMode == "Spam All (Z X C V B)" then
							local cand = SkillKeys[State.SkillIdx]
							State.SkillIdx = (State.SkillIdx % #SkillKeys) + 1
							if triggerBloxSkill(cand, Config.WeaponType, target, 0.05) then
								State.LastSkill = tick()
								State.Status = "SPAM [" .. tostring(cand) .. "]"
							end
						elseif Config.SkillMode == "Cycle All" then
							for _ = 1, #SkillKeys do
								local cand = SkillKeys[State.SkillIdx]
								State.SkillIdx = (State.SkillIdx % #SkillKeys) + 1
								if isSkillReady(cand, Config.WeaponType) and triggerBloxSkill(cand, Config.WeaponType, target, 0.05) then
									State.LastSkill = tick()
									State.Status = "SKILL [" .. tostring(cand) .. "]"
									break
								end
							end
						else
							local k = Config.SelectedSkillKey
							if triggerBloxSkill(k, Config.WeaponType, target, 0.05) then
								State.LastSkill = tick()
								State.Status = "SKILL [" .. tostring(k) .. "]"
							end
						end
					end

					if not Config.NoM1 and Config.AutoAttack then performAutoM1(target, Config.WeaponType) end
				else
					updateTargetHighlight(nil); State.CurrentTarget = nil; State.CachedAimCF = nil; State.TargetName = "None"; State.TargetDist = 0; State.TargetHP = 0; State.TargetFrozen = false; State.Status = "AUTO PVP SCAN"
				end
			end
		else applyHitboxExpander({}); updateTargetHighlight(nil); State.CurrentTarget = nil; State.CachedAimCF = nil; State.NearbyEnemyCount = 0 end
		task.wait(0.06)
	end
end)

spawnLoop(function()
	local tickCount = 0
	while State.Running do
		tickCount = tickCount + 1; stepHakiRaceAndPvP()
		if Config.PlayerESP or Config.EnemyESP or Config.NpcESP then pcall(updateESP) end
		setPara(StatusPara, "Combat Status", string.format("%s | HP: %d%% | V4: %d%% | PvP: %s\nTarget: %s (%.1fm) | Kills: %d | FPS: %d | Ping: %dms", State.Status, State.PlayerHpPct, State.RaceV4Pct, State.InPvP and "ON" or "OFF", State.TargetName, State.TargetDist, State.Kills, State.Fps, State.PingMs))
		if tickCount % 40 == 0 then local now = tick(); for m, exp in pairs(State.ThreatMap) do if not isAlive(m) or now > exp then State.ThreatMap[m] = nil end end; for plr, c in pairs(State.AllyCache) do if not plr.Parent or now > c.exp then State.AllyCache[plr] = nil end end end
		task.wait(0.45)
	end
end)
