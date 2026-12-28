-- TEFECİ HUB • BLOX FRUITS (0-LEAK SAFE ZONE • HUGE FOV • PVP ON ONLY • TRADE LOCK • ZERO LAG)
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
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
if not WindUI then warn("[TefeciHub] WindUI yuklenemedi!"); return end

local FruitOpeners = {
	ice = { { "V", 0.55 }, { "C", 0.45 }, { "Z", 0.38 } }, dough = { { "V", 0.50 }, { "X", 0.45 }, { "C", 0.40 } },
	kitsune = { { "C", 0.40 }, { "X", 0.40 }, { "Z", 0.35 } }, portal = { { "Z", 0.42 }, { "X", 0.38 } },
	rumble = { { "X", 0.45 }, { "V", 0.50 }, { "C", 0.40 }, { "Z", 0.35 } }, leopard = { { "Z", 0.38 }, { "X", 0.38 }, { "C", 0.38 } },
	["t-rex"] = { { "Z", 0.40 }, { "C", 0.42 }, { "X", 0.38 } }, light = { { "V", 0.48 }, { "X", 0.40 }, { "C", 0.38 }, { "Z", 0.35 } },
	magma = { { "V", 0.48 }, { "Z", 0.40 }, { "C", 0.40 } }, venom = { { "C", 0.42 }, { "X", 0.40 }, { "Z", 0.35 } },
	spirit = { { "V", 0.48 }, { "C", 0.42 }, { "X", 0.38 } }, control = { { "Z", 0.38 }, { "C", 0.42 }, { "X", 0.40 } },
	buddha = { { "Z", 0.42 } },
}
local StyleFinishers = {
	godhuman = { { "Z", 0.38 }, { "C", 0.42 }, { "X", 0.38 }, { "M1", 0.28 } }, sanguine = { { "Z", 0.40 }, { "C", 0.40 }, { "X", 0.38 }, { "M1", 0.28 } },
	["dragon talon"] = { { "X", 0.40 }, { "Z", 0.40 }, { "C", 0.45 }, { "M1", 0.28 } }, ["electric claw"] = { { "C", 0.40 }, { "Z", 0.38 }, { "X", 0.40 }, { "M1", 0.28 } },
	["sharkman karate"] = { { "Z", 0.38 }, { "X", 0.40 }, { "C", 0.42 }, { "M1", 0.28 } }, ["death step"] = { { "C", 0.40 }, { "Z", 0.38 }, { "X", 0.40 }, { "M1", 0.28 } },
	superhuman = { { "Z", 0.38 }, { "C", 0.40 }, { "X", 0.38 }, { "M1", 0.28 } },
}

local Config = {
	AutoEnablePvP = false, AutoAttack = false, KillAura = false, SmartRivalLock = true,
	WeaponType = "Melee", TargetType = "Both", PrioritizePlayers = true, TargetPriority = "Closest", AttackRange = 100,
	AutoPunishFrozen = true, AutoCombo = false, ComboOnlyFrozen = false, AutoGenComboOnLoad = true, ComboData = "[]",
	AutoFlashStepBehind = false, FlashStepDist = 4.5, AutoSmartDash = true, DashHealthThreshold = 50,
	HitboxExpander = false, HitboxSize = 12, SilentAim = true, SilentAimPrediction = 0.14, ShowFOV = false, FOVRadius = 450,
	DynamicCamLock = false, CamSmoothness = 0.28, CamLockOnlyInCombat = true,
	AutoSkill = false, SkillMode = "Cycle All", SelectedSkillKey = "Z", SkillInterval = 0.60,
	AutoBusoHaki = false, AutoInstinct = false, SmartKenTrick = false, HideInstinctUI = false, AutoRaceV3 = false, AutoRaceV4 = false, HakiCheckInterval = 1.2,
	SkipAllies = true, SkipFriends = false, SkipSafeZoneTargets = true, SkipPvPOffTargets = true, PauseInSafeZone = true, AntiStun = false, AntiAFK = true,
	TargetHighlight = true, PlayerESP = false, ESPShowAllies = true, EnemyESP = false, NpcESP = false,
	AutoLagOptimizer = true, LagOptimization = true, AutoSaveConfig = true, AutoLoadConfig = true,
}

local SkillKeys = { "Z", "X", "C", "V", "F" }
local SkillKeyCodes = { Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C, V = Enum.KeyCode.V, F = Enum.KeyCode.F, Q = Enum.KeyCode.Q, R = Enum.KeyCode.R, Y = Enum.KeyCode.Y, E = Enum.KeyCode.E }

local State = {
	Running = true, IsLoading = false, Status = "STANDBY", TargetName = "None", TargetDist = 0, TargetHP = 0, TargetFrozen = false,
	InPvP = false, InSafeZone = false, SafeZoneUntil = 0, InCombat = false, Kills = 0,
	ActiveRival = nil, RivalUntil = 0, ThreatMap = setmetatable({}, { __mode = "k" }),
	LastDamageTime = 0, KenUntil = 0, CurrentTarget = nil,
	PingMs = 0, LowFpsStreak = 0, LastAttack = 0, LastDash = 0, LastFlashStep = 0, FlashOverrideUntil = 0, FlashOverrideCF = nil,
	LastSkill = 0, SkillIdx = 1, ComboStepIdx = 1, NextComboAt = 0, DetectedLoadout = "Auto",
	BuildTool = "Blox Fruit", BuildKey = "V", BuildDelay = 0.40, ComboSteps = {},
	LastHakiCheck = 0, LastBusoTry = 0, LastKenTry = 0, LastPvPTry = 0, LastV3 = 0, LastV4 = 0, LastHealth = nil,
	MouseHooked = false, HighlightObj = nil, FOVCircle = nil, FriendCache = {}, AllyCache = {},
	SafeZoneParts = {}, SafeZoneHooked = false, GuiTextLabels = {}, PgHooked = false, SkillCache = {}, LastSkillScan = 0,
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
	local h = getHum(c)
	if not h or h.Health <= 0 or h:GetState() == Enum.HumanoidStateType.Dead then return false end
	if not getRoot(c) then return false end
	local plr = Players:GetPlayerFromCharacter(c)
	if plr and plr.Character ~= c then return false end
	return true
end

local function isTradingOrSitting(c)
	local h = getHum(c)
	return h ~= nil and (h.Sit == true or h.SeatPart ~= nil)
end

local function fireGuiSignal(sig)
	if not sig then return false end
	if type(firesignal) == "function" and pcall(function() firesignal(sig) end) then return true end
	if type(getconnections) == "function" then
		local ok, cs = pcall(function() return getconnections(sig) end)
		if ok and type(cs) == "table" then for _, c in ipairs(cs) do pcall(function() if type(c.Fire) == "function" then c:Fire() elseif type(c.Function) == "function" then c.Function() end end) end; return #cs > 0 end
	end
	return false
end

local function pressKey(kc, hold)
	if not kc or not State.Running then return false end
	VIM:SendKeyEvent(true, kc, false, game)
	task.delay(hold or 0.06, function()
		if State.Running then VIM:SendKeyEvent(false, kc, false, game) end
	end)
	return true
end

-- CACHED ALLY / FRIEND + 0-LEAK SAFE ZONE + PVP ON/OFF CHECK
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
			local myCrew = LP:GetAttribute("Crew") or (LP:FindFirstChild("Data") and LP.Data:GetAttribute("Crew"))
			local hisCrew = plr:GetAttribute("Crew") or (plr:FindFirstChild("Data") and plr.Data:GetAttribute("Crew"))
			if myCrew and myCrew ~= "" and myCrew == hisCrew then
				res = true
			else
				local m = PG and PG:FindFirstChild("Main"); local allies = m and m:FindFirstChild("Allies")
				if allies and (allies:FindFirstChild(plr.Name) or allies:FindFirstChild(plr.DisplayName)) then res = true end
			end
		end
	end
	if not res and Config.SkipFriends then
		if State.FriendCache[plr.UserId] == nil then
			local ok, isF = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
			State.FriendCache[plr.UserId] = (ok and isF == true)
		end
		if State.FriendCache[plr.UserId] then res = true end
	end
	State.AllyCache[plr] = { val = res, exp = now + 2.5 }
	return res
end

local function hookSafeZoneFolder()
	if State.SafeZoneHooked then return end
	local wo = Workspace:FindFirstChild("_WorldOrigin")
	local sz = (wo and wo:FindFirstChild("SafeZones")) or Workspace:FindFirstChild("SafeZones")
	if not sz then return end
	State.SafeZoneHooked = true
	table.clear(State.SafeZoneParts)
	for _, item in ipairs(sz:GetDescendants()) do
		if item:IsA("BasePart") then State.SafeZoneParts[item] = true end
	end
	addConn(sz.DescendantAdded:Connect(function(item)
		if item:IsA("BasePart") then State.SafeZoneParts[item] = true end
	end))
	addConn(sz.DescendantRemoving:Connect(function(item)
		State.SafeZoneParts[item] = nil
	end))
end

local function hookPlayerGuiLabels()
	if State.PgHooked or not PG then return end
	State.PgHooked = true
	table.clear(State.GuiTextLabels)
	for _, obj in ipairs(PG:GetDescendants()) do
		if obj:IsA("TextLabel") or obj:IsA("TextButton") then State.GuiTextLabels[obj] = true end
	end
	addConn(PG.DescendantAdded:Connect(function(obj)
		if obj:IsA("TextLabel") or obj:IsA("TextButton") then State.GuiTextLabels[obj] = true end
	end))
	addConn(PG.DescendantRemoving:Connect(function(obj)
		State.GuiTextLabels[obj] = nil
	end))
end

local function isPositionInSafeZone(pos)
	if not pos then return false end
	if not State.SafeZoneHooked then hookSafeZoneFolder() end
	for part in pairs(State.SafeZoneParts) do
		if part and part.Parent then
			if part:IsA("Part") and part.Shape == Enum.PartType.Ball then
				local rad = math.max(part.Size.X, part.Size.Y, part.Size.Z) * 0.5 + 12
				if (pos - part.Position).Magnitude <= rad then return true end
			else
				local rel = part.CFrame:PointToObjectSpace(pos)
				local half = part.Size * 0.5
				if math.abs(rel.X) <= half.X + 12 and math.abs(rel.Z) <= half.Z + 12 and math.abs(pos.Y - part.Position.Y) <= 90 then
					return true
				end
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
		if cur:IsA("GuiObject") then
			if not cur.Visible then return false end
		elseif cur:IsA("ScreenGui") then
			return cur.Enabled
		end
		cur = cur.Parent
	end
	return false
end

local function isCharInSafeZone(char)
	if not char then return false end
	if char:FindFirstChildOfClass("ForceField") or char:FindFirstChild("SafeZone") then return true end
	if char:GetAttribute("SafeZone") == true or char:GetAttribute("InSafeZone") == true then return true end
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
	if not State.PgHooked then hookPlayerGuiLabels() end
	for lbl in pairs(State.GuiTextLabels) do
		if lbl and lbl.Parent then
			if lbl.Visible and lbl.TextTransparency < 0.9 then
				local txt = string.lower(lbl.Text)
				if string.find(txt, "safe zone") or txt == "safezone" then
					if isGuiActuallyVisible(lbl) then return true end
				end
			end
		else
			State.GuiTextLabels[lbl] = nil
		end
	end
	if LP and (LP:GetAttribute("SafeZone") == true or LP:GetAttribute("InSafeZone") == true) then return true end
	if isCharInSafeZone(LP and LP.Character) then return true end
	return false
end

local function isLocalPlayerInSafeZone()
	local now = tick()
	if checkRawSafeZone() then
		State.SafeZoneUntil = now + 0.6
		return true
	end
	return now < State.SafeZoneUntil
end

local function updatePlayerZoneAndPvPState()
	State.InSafeZone = isLocalPlayerInSafeZone()
	local m = PG and PG:FindFirstChild("Main")
	local inCbt = (m and m:FindFirstChild("InCombat") and m.InCombat:IsA("GuiObject") and m.InCombat.Visible)
		or (LP and LP:GetAttribute("InCombat") == true) or (LP and LP.Character and LP.Character:GetAttribute("InCombat") == true) or (tick() - State.LastDamageTime < 15)
	State.InCombat = inCbt == true
	local pvpDis = m and m:FindFirstChild("PvpDisabled", true)
	if pvpDis and pvpDis:IsA("GuiObject") then State.InPvP = not pvpDis.Visible else State.InPvP = (LP and LP:GetAttribute("PvP") == true) or State.InCombat end
end

-- RIVAL & THREAT INTELLIGENCE
local function markCombatThreat(model, duration, isMainRival)
	if not isAlive(model) then return end
	local plr = Players:GetPlayerFromCharacter(model)
	if plr and (isAllyOrTeammate(plr) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, model))) then return end
	local untilT = tick() + (duration or 14)
	State.ThreatMap[model] = math.max(State.ThreatMap[model] or 0, untilT)
	if isMainRival then State.ActiveRival = model; State.RivalUntil = untilT end
end

local function detectAttackerOnDamage()
	local lc = LP and LP.Character; local lr = getRoot(lc); if not lr then return nil end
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

-- REMOTES & ZERO-GC LAG OPTIMIZER
local function getCommF() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommF_") or nil end
local function getCommE() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommE") or nil end
local function getNetRemote(n) local m = ReplicatedStorage:FindFirstChild("Modules"); local net = m and m:FindFirstChild("Net"); return net and net:FindFirstChild(n) or nil end

local function optimizeInstance(inst)
	if not inst or not inst.Parent then return end
	if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") or inst:IsA("Explosion") then
		inst.Enabled = false
	elseif inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
		inst.Enabled = false
	elseif inst:IsA("BasePart") then
		inst.CastShadow = false
		inst.Reflectance = 0
		if inst.Material ~= Enum.Material.SmoothPlastic and not inst:IsA("Terrain") then inst.Material = Enum.Material.SmoothPlastic end
	elseif inst:IsA("Decal") or inst:IsA("Texture") then
		inst.Transparency = 1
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
		for _, eff in ipairs(Lighting:GetChildren()) do if eff:IsA("PostEffect") or eff:IsA("Atmosphere") or eff:IsA("Clouds") then eff.Enabled = false end end
		local terr = Workspace:FindFirstChildOfClass("Terrain"); if terr then terr.WaterWaveSize = 0; terr.WaterWaveSpeed = 0; terr.WaterReflectance = 0; terr.WaterTransparency = 0 end
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	task.spawn(function()
		for _, folder in ipairs(Workspace:GetChildren()) do
			if not State.Running or not Config.LagOptimization then break end
			if not folder:IsA("Terrain") and not folder:IsA("Camera") then
				local desc = folder:GetDescendants()
				for i = 1, #desc do
					if not State.Running or not Config.LagOptimization then break end
					optimizeInstance(desc[i])
					if i % 200 == 0 then task.wait() end
				end
				task.wait()
			end
		end
	end)
	State.LagDescConn = addConn(Workspace.DescendantAdded:Connect(function(d)
		if State.Running and Config.LagOptimization then optimizeInstance(d) end
	end))
end

-- FREEZE, SILENT MOUSE HOOK, DYNAMIC CAMERA LOCK, FLASH STEP, SMART DASH & HITBOX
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
	return CFrame.new(tr.Position + (tr.AssemblyLinearVelocity * Config.SilentAimPrediction) + Vector3.new(0, 0.5, 0))
end

local function setupSilentMouseHook()
	if State.MouseHooked or not LP then return end
	local ok, mouse = pcall(function() return LP:GetMouse() end)
	if not ok or not mouse or type(env.hookmetamethod) ~= "function" then return end
	local oldIndex
	local hooked = pcall(function()
		oldIndex = env.hookmetamethod(game, "__index", env.newcclosure(function(self, key)
			if State.Running and not env.checkcaller() and self == mouse then
				if tick() < State.FlashOverrideUntil and State.FlashOverrideCF and key == "Hit" then return State.FlashOverrideCF end
				if Config.SilentAim and not (Config.PauseInSafeZone and State.InSafeZone) then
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

local function setupDynamicCamLock()
	pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end)
	RunService:BindToRenderStep(CAM_BIND, Enum.RenderPriority.Camera.Value + 5, function()
		if not State.Running or not Config.DynamicCamLock then return end
		if Config.PauseInSafeZone and State.InSafeZone then return end
		local target = State.CurrentTarget
		if not target or not isAlive(target) then return end
		if Config.CamLockOnlyInCombat and target ~= State.ActiveRival and not (Config.AutoAttack or Config.AutoCombo or Config.AutoSkill) then return end

		local cam = Workspace.CurrentCamera; local tr = getRoot(target); local pred = getPredictedTargetCF(target)
		if cam and tr and pred then
			local velMag = tr.AssemblyLinearVelocity.Magnitude
			local dist = (pred.Position - cam.CFrame.Position).Magnitude
			local dynBoost = math.clamp((velMag / 140) + (dist < 25 and 0.12 or 0), 0, 0.35)
			local alpha = math.clamp(Config.CamSmoothness + dynBoost, 0.08, 1.0)
			local goal = CFrame.lookAt(cam.CFrame.Position, pred.Position)
			cam.CFrame = (alpha >= 0.96) and goal or cam.CFrame:Lerp(goal, alpha)
		end
	end)
end

local function doFlashStepBehind(targetChar)
	if Config.PauseInSafeZone and isLocalPlayerInSafeZone() then return end
	if not isAlive(targetChar) then return end
	local now = tick(); if not State.Running or (now - State.LastFlashStep) < 1.5 then return end
	local tr = getRoot(targetChar); local lr = getRoot(LP and LP.Character); if not tr or not lr then return end
	local dist = (tr.Position - lr.Position).Magnitude; if dist < 5 or dist > 95 then return end
	State.LastFlashStep = now; State.FlashOverrideCF = tr.CFrame * CFrame.new(0, 1, Config.FlashStepDist); State.FlashOverrideUntil = now + 0.25; State.Status = "SILENT SORU!"
	pressKey(SkillKeyCodes.R, 0.06)
	local tg = PG and PG:FindFirstChild("TouchGui")
	if tg then for _, btn in ipairs(tg:GetDescendants()) do if btn:IsA("GuiButton") and (string.find(string.lower(btn.Name), "flash") or string.find(string.lower(btn.Name), "soru")) then fireGuiSignal(btn.Activated); fireGuiSignal(btn.MouseButton1Click) end end end
end

local function doSmartGameDash(reason, threatModel)
	if Config.PauseInSafeZone and isLocalPlayerInSafeZone() then return end
	local now = tick(); if not State.Running or (now - State.LastDash) < 0.95 then return end
	local lc = LP and LP.Character; local lr = getRoot(lc); local hum = getHum(lc)
	if not lr or not hum or hum.Health <= 0 or hum.Sit then return end

	State.LastDash = now
	State.Status = "SMART DASH (" .. tostring(reason or "EVADE") .. ")"

	local threat = (threatModel and isAlive(threatModel) and threatModel) or (State.ActiveRival and isAlive(State.ActiveRival) and State.ActiveRival) or (State.CurrentTarget and isAlive(State.CurrentTarget) and State.CurrentTarget)
	local tr = threat and getRoot(threat)
	if tr then
		local away = Vector3.new(lr.Position.X - tr.Position.X, 0, lr.Position.Z - tr.Position.Z)
		if away.Magnitude > 0.1 then
			local dir = away.Unit
			local hpPct = (hum.Health / math.max(hum.MaxHealth, 1)) * 100
			if hpPct > Config.DashHealthThreshold and reason == "STRAFE" then
				local side = (math.random(0, 1) == 0) and Vector3.new(-dir.Z, 0, dir.X) or Vector3.new(dir.Z, 0, -dir.X)
				dir = (dir * 0.45 + side * 0.85).Unit
			end
			lr.CFrame = CFrame.lookAt(lr.Position, lr.Position + dir)
		end
	end

	pressKey(SkillKeyCodes.Q, 0.06)
	local tg = PG and PG:FindFirstChild("TouchGui"); local db = tg and tg:FindFirstChild("Dash", true)
	if db and db:IsA("GuiButton") then fireGuiSignal(db.Activated); fireGuiSignal(db.MouseButton1Click) end
end

local function restoreHitboxes()
	for root, orig in pairs(State.OrigHitboxes) do if root and root.Parent then root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end end
	table.clear(State.OrigHitboxes)
end

local function applyHitboxExpander(targets)
	if not Config.HitboxExpander then
		if next(State.OrigHitboxes) ~= nil then restoreHitboxes() end
		return
	end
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

-- WEAPON & SMART COMBO GENERATOR
local function matchWeaponTool(tool, forceType)
	if not tool or not tool:IsA("Tool") then return false end
	local wt = forceType or Config.WeaponType; if wt == "All" then return true end
	local tip = tostring(tool.ToolTip or ""); local nm = string.lower(tool.Name)
	if wt == "Melee" then return tip == "Melee" or string.find(nm, "combat") or string.find(nm, "step") or string.find(nm, "karate") or string.find(nm, "claw") or string.find(nm, "superhuman") or string.find(nm, "godhuman") or string.find(nm, "sanguine")
	elseif wt == "Blox Fruit" then return tip == "Blox Fruit" or string.find(nm, "fruit")
	elseif wt == "Gun" then return tip == "Gun" or string.find(nm, "rifle") or string.find(nm, "bazooka") or string.find(nm, "guitar") or string.find(nm, "kabucha") end
	return false
end

local function detectEquippedLoadout()
	local meleeTool, fruitTool = nil, nil
	local function scan(cont)
		if not cont then return end
		for _, ch in ipairs(cont:GetChildren()) do
			if ch:IsA("Tool") then
				if not meleeTool and matchWeaponTool(ch, "Melee") then meleeTool = ch.Name end
				if not fruitTool and matchWeaponTool(ch, "Blox Fruit") then fruitTool = ch.Name end
			end
		end
	end
	scan(LP and LP.Character); scan(LP and LP:FindFirstChildOfClass("Backpack"))
	return fruitTool, meleeTool
end

local function refreshComboDisplay()
	Config.ComboData = HttpService:JSONEncode(State.ComboSteps)
	if Controls.ComboPreview then
		local parts = { "Loadout: " .. tostring(State.DetectedLoadout) }
		for i, s in ipairs(State.ComboSteps) do table.insert(parts, string.format("%d. [%s: %s] (%.2fs)", i, s.Tool, s.Key, s.Delay)) end
		pcall(function() Controls.ComboPreview:SetDesc(#State.ComboSteps > 0 and table.concat(parts, "\n") or "Kombo boş! Aşağıdan oluştur veya ekle.") end)
	end
end

local function generateBestComboForLoadout()
	local fruitName, meleeName = detectEquippedLoadout()
	local fLow = string.lower(tostring(fruitName or "")); local mLow = string.lower(tostring(meleeName or ""))
	local fSeq = { { "V", 0.50 }, { "C", 0.42 }, { "Z", 0.35 } }
	local mSeq = { { "Z", 0.38 }, { "C", 0.40 }, { "X", 0.38 }, { "M1", 0.25 } }
	for key, seq in pairs(FruitOpeners) do if string.find(fLow, key, 1, true) then fSeq = seq; break end end
	for key, seq in pairs(StyleFinishers) do if string.find(mLow, key, 1, true) then mSeq = seq; break end end
	local steps = {}
	if fruitName then for _, s in ipairs(fSeq) do table.insert(steps, { Tool = "Blox Fruit", Key = s[1], Delay = s[2] }) end end
	if meleeName then for _, s in ipairs(mSeq) do table.insert(steps, { Tool = "Melee", Key = s[1], Delay = s[2] }) end end
	if #steps == 0 then steps = { { Tool = "Melee", Key = "Z", Delay = 0.38 }, { Tool = "Melee", Key = "X", Delay = 0.38 }, { Tool = "Melee", Key = "M1", Delay = 0.25 } } end
	State.ComboSteps = steps; State.ComboStepIdx = 1; State.DetectedLoadout = (fruitName or "No Fruit") .. " + " .. (meleeName or "No Melee")
	refreshComboDisplay(); return State.DetectedLoadout
end

local function equipSelectedWeapon(forceType)
	local char = LP and LP.Character; local hum = getHum(char); if not char or not hum or hum.Health <= 0 then return nil end
	for _, ch in ipairs(char:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then return ch end end
	local bp = LP:FindFirstChildOfClass("Backpack")
	if bp then for _, ch in ipairs(bp:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then pcall(function() hum:EquipTool(ch) end); return ch end end end
	return char:FindFirstChildOfClass("Tool")
end

local function refreshSkillCache()
	local now = tick()
	if now - State.LastSkillScan < 5 then return end
	State.LastSkillScan = now
	table.clear(State.SkillCache)
	local m = PG and PG:FindFirstChild("Main"); local sk = m and m:FindFirstChild("Skills")
	if not sk then return end
	for _, d in ipairs(sk:GetDescendants()) do
		for _, k in ipairs(SkillKeys) do
			if d.Name == k or string.find(d.Name, "^" .. k .. " ") then
				local cd = d:FindFirstChild("Cooldown", true)
				if cd and cd:IsA("GuiObject") then State.SkillCache[k] = cd end
			end
		end
	end
end

local function isSkillReady(keyStr)
	if keyStr == "M1" then return true end
	refreshSkillCache()
	local cd = State.SkillCache[keyStr]
	if cd and cd.Parent and cd.Visible and cd.Size.Y.Scale > 0.02 then return false end
	return true
end

local function performRealAttack(targetChar, allTargets, forceToolType)
	if not isAlive(targetChar) then return end
	if Config.PauseInSafeZone and isLocalPlayerInSafeZone() then return end
	local plr = Players:GetPlayerFromCharacter(targetChar)
	if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return end
	local now = tick(); if now - State.LastAttack < 0.22 then return end; State.LastAttack = now
	markCombatThreat(targetChar, 12, false)
	local tool = equipSelectedWeapon(forceToolType)
	if tool then pcall(function() tool:Activate() end) end
	local regAtk = getNetRemote("RE/RegisterAttack"); local regHit = getNetRemote("RE/RegisterHit")
	local tRoot = getRoot(targetChar); local lr = getRoot(LP and LP.Character)
	if not tRoot or not lr or (tRoot.Position - lr.Position).Magnitude > 65 then return end
	if regAtk and regAtk:IsA("RemoteEvent") then pcall(function() regAtk:FireServer(0) end) end
	if regHit and regHit:IsA("RemoteEvent") then
		local bladeHits = { { targetChar, tRoot } }
		if type(allTargets) == "table" then for _, m in ipairs(allTargets) do if m ~= targetChar and isAlive(m) then local r = getRoot(m); if r and (r.Position - lr.Position).Magnitude <= 65 then table.insert(bladeHits, { m, r }) end end end end
		pcall(function() regHit:FireServer(tRoot, bladeHits) end)
	end
end

-- INSTINCT (KEN) + EVENT-DRIVEN UI HIDE + SMART AUTO V4
local function isInstinctActive()
	local char = LP and LP.Character
	if not char then return false end
	if char:GetAttribute("Observation") == true or char:GetAttribute("Ken") == true then return true end
	local main = PG and PG:FindFirstChild("Main")
	if main then
		if main:FindFirstChild("ObservationActive") then return true end
		local dodge = main:FindFirstChild("Dodge")
		if dodge and dodge:IsA("GuiObject") and dodge.Visible then return true end
	end
	for _, eff in ipairs(Lighting:GetChildren()) do
		local n = string.lower(eff.Name)
		if (eff:IsA("BlurEffect") or eff:IsA("ColorCorrectionEffect")) and eff.Enabled and (string.find(n, "ken") or string.find(n, "obs") or string.find(n, "dodge")) then
			return true
		end
	end
	return false
end

local function applyHideInstinctUI()
	if not Config.HideInstinctUI then return end
	for _, container in ipairs({ Lighting, Workspace.CurrentCamera }) do
		if container then
			for _, eff in ipairs(container:GetChildren()) do
				if eff:IsA("BlurEffect") or eff:IsA("ColorCorrectionEffect") then
					local n = string.lower(eff.Name)
					if string.find(n, "ken") or string.find(n, "obs") or string.find(n, "dodge") or string.find(n, "blur") then
						eff.Enabled = false
					end
				end
			end
		end
	end
	local main = PG and PG:FindFirstChild("Main")
	if main then
		for _, gui in ipairs(main:GetChildren()) do
			if gui:IsA("GuiObject") then
				local n = string.lower(gui.Name)
				if string.find(n, "observation") or string.find(n, "kenblur") or string.find(n, "vignette") or n == "dodge" then
					gui.Visible = false
				end
			end
		end
	end
end

addConn(Lighting.ChildAdded:Connect(function(eff)
	if State.Running and Config.HideInstinctUI and (eff:IsA("BlurEffect") or eff:IsA("ColorCorrectionEffect")) then
		local n = string.lower(eff.Name)
		if string.find(n, "ken") or string.find(n, "obs") or string.find(n, "dodge") or string.find(n, "blur") then
			eff.Enabled = false
		end
	end
end))

local function isRaceV4Ready(char)
	local bp = LP and LP:FindFirstChildOfClass("Backpack")
	if (bp and bp:FindFirstChild("Awakening")) or char:FindFirstChild("Awakening") then return true end
	local awk = char:FindFirstChild("RaceEnergy")
	if awk and (awk:IsA("NumberValue") or awk:IsA("IntValue")) and awk.Value >= 0.99 then return true end
	local attrE = char:GetAttribute("RaceEnergy") or (LP and LP:GetAttribute("RaceEnergy"))
	if type(attrE) == "number" and attrE >= 0.99 then return true end
	local main = PG and PG:FindFirstChild("Main")
	local bar = main and main:FindFirstChild("RaceEnergy", true)
	if bar and bar:IsA("GuiObject") and bar.Size.X.Scale >= 0.98 then return true end
	return false
end

local function activateRaceV4(char, hum)
	local bp = LP and LP:FindFirstChildOfClass("Backpack")
	local awkTool = char:FindFirstChild("Awakening") or (bp and bp:FindFirstChild("Awakening"))
	if awkTool and awkTool:IsA("Tool") then
		pcall(function()
			if awkTool.Parent ~= char and hum then hum:EquipTool(awkTool) end
			awkTool:Activate()
			local rf = awkTool:FindFirstChildOfClass("RemoteFunction")
			if rf then rf:InvokeServer(true) end
		end)
	end
	pressKey(SkillKeyCodes.Y, 0.12)
	local tg = PG and PG:FindFirstChild("TouchGui")
	if tg then
		for _, btn in ipairs(tg:GetDescendants()) do
			if btn:IsA("GuiButton") and (string.find(string.lower(btn.Name), "awaken") or string.find(string.lower(btn.Name), "v4") or string.find(string.lower(btn.Name), "race")) then
				fireGuiSignal(btn.Activated); fireGuiSignal(btn.MouseButton1Click)
			end
		end
	end
end

local function stepHakiRaceAndPvP()
	local now = tick()
	if Config.HideInstinctUI then applyHideInstinctUI() end
	if now - State.LastHakiCheck < Config.HakiCheckInterval then return end
	State.LastHakiCheck = now
	local char = LP and LP.Character; local hum = getHum(char)
	if not char or not hum or hum.Health <= 0 then return end
	local commF, commE = getCommF(), getCommE()

	if Config.AutoEnablePvP and not State.InPvP and not State.InSafeZone and (now - State.LastPvPTry >= 3.0) then
		State.LastPvPTry = now; if commF then pcall(function() commF:InvokeServer("EnablePvp") end) end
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
		State.LastKenTry = now
		if commE then pcall(function() commE:FireServer("Ken", true) end) end
		task.delay(0.15, function() if State.Running and Config.AutoInstinct and not isInstinctActive() then pressKey(SkillKeyCodes.E, 0.06) end end)
	end

	if Config.AutoRaceV3 and (now - State.LastV3 >= 3.0) then
		State.LastV3 = now; if commE then pcall(function() commE:FireServer("ActivateAbility") end) end
	end

	if Config.AutoRaceV4 and (now - State.LastV4 >= 1.5) then
		local transformed = char:FindFirstChild("RaceTransformed") ~= nil or char:GetAttribute("RaceTransformed") == true
		if not transformed and isRaceV4Ready(char) then
			State.LastV4 = now
			activateRaceV4(char, hum)
		end
	end
end

local function getNearbyTargets()
	if Config.PauseInSafeZone and isLocalPlayerInSafeZone() then return {} end
	local lc = LP and LP.Character; local lr = getRoot(lc); if not lc or not lr or not isAlive(lc) then return {} end
	local now = tick()

	for m, exp in pairs(State.ThreatMap) do
		if not isAlive(m) or now > exp then State.ThreatMap[m] = nil end
	end
	if State.ActiveRival then
		local rPlr = Players:GetPlayerFromCharacter(State.ActiveRival)
		if not isAlive(State.ActiveRival) or now > State.RivalUntil or (rPlr and Config.SkipPvPOffTargets and not isPlayerPvPEnabled(rPlr, State.ActiveRival)) then
			if State.ActiveRival.Parent and getHum(State.ActiveRival) and getHum(State.ActiveRival).Health <= 0 then
				State.Kills = State.Kills + 1
				WindUI:Notify({ Title = "Target Eliminated!", Content = "Yeni hedefe geçiliyor! Toplam Kill: " .. State.Kills, Duration = 2 })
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
		local maxR = (isRival or isThreat) and (Config.AttackRange * 1.45) or Config.AttackRange
		if d <= maxR then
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
		if Config.TargetPriority == "LowestHP" then return a.hum.Health < b.hum.Health end; return a.dist < b.dist
	end)
	return list
end

local function triggerBloxSkill(keyName, forceToolType, targetChar)
	if not State.Running or not isAlive(targetChar) then return false end
	if Config.PauseInSafeZone and isLocalPlayerInSafeZone() then return false end
	local plr = Players:GetPlayerFromCharacter(targetChar)
	if plr and (isTradingOrSitting(targetChar) or (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, targetChar))) then return false end
	markCombatThreat(targetChar, 14, true)
	local keyStr = string.upper(tostring(keyName or "Z"))
	if keyStr == "M1" then performRealAttack(targetChar, { targetChar }, forceToolType); return true end
	local kc = SkillKeyCodes[keyStr]; if not kc then return false end
	equipSelectedWeapon(forceToolType)
	task.delay(0.03, function()
		if not State.Running or not isAlive(targetChar) then return end
		if Config.PauseInSafeZone and isLocalPlayerInSafeZone() then return end
		pressKey(kc, 0.08)
		local m = PG and PG:FindFirstChild("Main"); local sk = m and m:FindFirstChild("Skills")
		if sk then
			for _, d in ipairs(sk:GetChildren()) do
				if (d:IsA("TextButton") or d:IsA("ImageButton")) and (d.Name == keyStr or string.find(d.Name, "^" .. keyStr)) then
					fireGuiSignal(d.MouseButton1Down); fireGuiSignal(d.Activated)
					task.delay(0.08, function() fireGuiSignal(d.MouseButton1Up) end)
				end
			end
		end
	end)
	return true
end

-- TARGET HIGHLIGHT + UNLIMITED DISTANCE PLAYER / ENEMY / NPC ESP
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
	local lbl = Instance.new("TextLabel"); lbl.Name = "InfoLabel"; lbl.Size = UDim2.new(1, 0, 0, 15); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11; lbl.TextStrokeTransparency = 0.5; lbl.TextColor3 = isPlayer and Color3.fromRGB(255, 110, 110) or Color3.fromRGB(130, 220, 255); lbl.Text = model.Name; lbl.Parent = gui
	local back = Instance.new("Frame"); back.Name = "HealthBack"; back.Position = UDim2.new(0.15, 0, 0, 17); back.Size = UDim2.new(0.7, 0, 0, 3); back.BackgroundColor3 = Color3.fromRGB(30, 30, 30); back.BorderSizePixel = 0; back.Parent = gui
	local fill = Instance.new("Frame"); fill.Name = "HealthFill"; fill.Size = UDim2.fromScale(1, 1); fill.BackgroundColor3 = isPlayer and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(75, 225, 125); fill.BorderSizePixel = 0; fill.Parent = back
	State.ESPObjects[model] = gui; return gui
end

local function updateESP()
	if not State.Running then return end
	if not Config.PlayerESP and not Config.EnemyESP and not Config.NpcESP then for m in pairs(State.ESPObjects) do removeESP(m) end; return end
	local lr = getRoot(LP and LP.Character); if not lr then return end; local seen = {}

	if Config.PlayerESP then
		local charsFolder = Workspace:FindFirstChild("Characters")
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then
				local char = plr.Character or (charsFolder and charsFolder:FindFirstChild(plr.Name))
				local isAlly = isAllyOrTeammate(plr)
				if char and isAlive(char) and (Config.ESPShowAllies or not isAlly) then
					local r = getRoot(char); local h = getHum(char)
					if r and h then
						seen[char] = true; local gui = State.ESPObjects[char]; if not gui or not gui.Parent then gui = createESP(char, r, true) end
						local pvpOff = not isPlayerPvPEnabled(plr, char)
						local tag = (isAlly and " [ALLY]" or "") .. (pvpOff and " [PvP OFF]" or "") .. (char == State.ActiveRival and " [RIVAL]" or "") .. (isTargetStunnedOrFrozen(char) and " [FROZEN]" or "")
						gui.Adornee = r; gui.InfoLabel.TextColor3 = isAlly and Color3.fromRGB(110, 255, 160) or (pvpOff and Color3.fromRGB(180, 180, 180) or Color3.fromRGB(255, 110, 110))
						gui.InfoLabel.Text = string.format("%s • %.0fm%s", plr.DisplayName, (r.Position - lr.Position).Magnitude, tag)
						gui.HealthBack.Visible = true; gui.HealthBack.HealthFill.Size = UDim2.fromScale(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 1)
					end
				end
			end
		end
	end

	if Config.EnemyESP then
		local enemies = Workspace:FindFirstChild("Enemies")
		if enemies then
			local list = {}
			for _, npc in ipairs(enemies:GetChildren()) do if isAlive(npc) then local r = getRoot(npc); if r then table.insert(list, { m = npc, r = r, d = (r.Position - lr.Position).Magnitude }) end end end
			table.sort(list, function(a, b) return a.d < b.d end)
			for i = 1, math.min(#list, 25) do
				local it = list[i]; local h = getHum(it.m); seen[it.m] = true
				local gui = State.ESPObjects[it.m]; if not gui or not gui.Parent then gui = createESP(it.m, it.r, false) end
				gui.Adornee = it.r; gui.InfoLabel.TextColor3 = Color3.fromRGB(130, 220, 255)
				gui.InfoLabel.Text = string.format("[Enemy] %s • %.0fm%s", it.m.Name, it.d, isTargetStunnedOrFrozen(it.m) and " [FROZEN]" or "")
				gui.HealthBack.Visible = true; if h then gui.HealthBack.HealthFill.Size = UDim2.fromScale(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 1) end
			end
		end
	end

	if Config.NpcESP then
		local npcs = Workspace:FindFirstChild("NPCs")
		if npcs then
			local list = {}
			for _, npc in ipairs(npcs:GetChildren()) do if npc:IsA("Model") then local r = getRoot(npc); if r then table.insert(list, { m = npc, r = r, d = (r.Position - lr.Position).Magnitude }) end end end
			table.sort(list, function(a, b) return a.d < b.d end)
			for i = 1, math.min(#list, 25) do
				local it = list[i]; seen[it.m] = true
				local gui = State.ESPObjects[it.m]; if not gui or not gui.Parent then gui = createESP(it.m, it.r, false) end
				gui.Adornee = it.r; gui.InfoLabel.TextColor3 = Color3.fromRGB(255, 220, 100)
				gui.InfoLabel.Text = string.format("[NPC] %s • %.0fm", it.m.Name, it.d)
				gui.HealthBack.Visible = false
			end
		end
	end

	for m in pairs(State.ESPObjects) do if not seen[m] or not m.Parent then removeESP(m) end end
end

-- SAVE / LOAD + OTO CONFIG İSİMLENDİRME
local function unpackDropVal(v) if type(v) == "table" then return tostring(v[1] or v.Title or v.Name or "") end; return tostring(v or "") end
local function sanitizeName(s) return string.gsub(string.gsub(unpackDropVal(s), "[^%w_%-]", ""), "^%s*(.-)%s*$", "%1") end
local function ensureCfgFolder() if type(makefolder) == "function" then pcall(function() if type(isfolder) ~= "function" or not isfolder(State.CfgFolder) then makefolder(State.CfgFolder) end end) end end

local function scanConfigs()
	ensureCfgFolder(); local list, seen = {}, {}
	if type(listfiles) == "function" then
		local ok, files = pcall(function() return listfiles(State.CfgFolder) end)
		if ok and type(files) == "table" then for _, p in ipairs(files) do local fn = string.match(tostring(p), "([^/\\]+)%.json$"); if fn and not seen[fn] then seen[fn] = true; table.insert(list, fn) end end end
	end
	for n in pairs(State.CfgMemory) do if not seen[n] then seen[n] = true; table.insert(list, n) end end
	table.sort(list); State.CfgList = list
	if #list > 0 and (State.SelectedCfg == "" or not table.find(list, State.SelectedCfg)) then State.SelectedCfg = list[1] end
	if Controls.SavedConfig then
		pcall(function() if Controls.SavedConfig.Refresh then Controls.SavedConfig:Refresh(#list > 0 and list or { "None" }) end end)
		if State.SelectedCfg ~= "" then pcall(function() if Controls.SavedConfig.Select then Controls.SavedConfig:Select(State.SelectedCfg) elseif Controls.SavedConfig.Set then Controls.SavedConfig:Set(State.SelectedCfg) end end) end
	end
	return list
end

local function generateAutoCfgName()
	scanConfigs(); local prefix = "PvP_" .. string.gsub(Config.WeaponType, "%s+", "") .. "_"; local idx = 1
	while table.find(State.CfgList, prefix .. tostring(idx)) do idx = idx + 1 end
	return prefix .. tostring(idx)
end

local function saveConfigNamed(rawName)
	ensureCfgFolder(); Config.ComboData = HttpService:JSONEncode(State.ComboSteps)
	local name = sanitizeName(rawName); if name == "" or name == "None" then name = sanitizeName(State.SelectedCfg) end; if name == "" or name == "None" then name = generateAutoCfgName() end
	local jsonText = HttpService:JSONEncode(Config); State.CfgMemory[name] = jsonText
	if type(writefile) == "function" then
		pcall(function() writefile(State.CfgFolder .. "/" .. name .. ".json", jsonText) end)
		pcall(function() writefile("TefeciHub_BF_" .. name .. ".json", jsonText) end)
		pcall(function() writefile(State.CfgLastFile, name) end)
	end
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
	if not raw and type(readfile) == "function" and type(isfile) == "function" then
		for _, path in ipairs({ State.CfgFolder .. "/" .. name .. ".json", "TefeciHub_BF_" .. name .. ".json" }) do
			if isfile(path) then local ok, txt = pcall(readfile, path); if ok and type(txt) == "string" then raw = txt; break end end
		end
	end
	if not raw then return nil end
	local okJ, dec = pcall(function() return HttpService:JSONDecode(raw) end); if not okJ or type(dec) ~= "table" then return nil end
	State.IsLoading = true
	for k, v in pairs(dec) do
		if Config[k] ~= nil and type(Config[k]) == type(v) then
			Config[k] = v; if Controls[k] then pcall(function() if Controls[k].Set then Controls[k]:Set(v) elseif Controls[k].Select then Controls[k]:Select(v) end end) end
		end
	end
	local okC, steps = pcall(function() return HttpService:JSONDecode(Config.ComboData) end)
	if okC and type(steps) == "table" and #steps > 0 then State.ComboSteps = steps; refreshComboDisplay() end
	State.IsLoading = false; State.SelectedCfg = name
	if type(writefile) == "function" then pcall(function() writefile(State.CfgLastFile, name) end) end
	applyAdvancedLagOptimizer(Config.LagOptimization); updateESP(); return name
end

local function deleteConfigNamed(rawName)
	local name = sanitizeName(rawName); if name == "" or name == "None" then name = sanitizeName(State.SelectedCfg) end; if name == "" or name == "None" then return false end
	State.CfgMemory[name] = nil
	if type(delfile) == "function" and type(isfile) == "function" then
		for _, p in ipairs({ State.CfgFolder .. "/" .. name .. ".json", "TefeciHub_BF_" .. name .. ".json" }) do if isfile(p) then pcall(delfile, p) end end
	end
	if State.SelectedCfg == name then State.SelectedCfg = "" end; scanConfigs(); return true
end

-- WINDUI WINDOW
local Window = WindUI:CreateWindow({ Title = "TEFECİ HUB • ULTRA SMART", Icon = "sword", Author = "0-Leak Safe • Huge FOV • PvP ON Only", Folder = "TefeciHub_BF", Size = UDim2.fromOffset(520, 360), Theme = "Dark" })
local TabCombat = Window:Tab({ Title = "Combat", Icon = "swords" })
local TabCombo  = Window:Tab({ Title = "Combo Builder", Icon = "layers" })
local TabSkills = Window:Tab({ Title = "Aim & ESP", Icon = "crosshair" })
local TabHaki   = Window:Tab({ Title = "Haki & V3/V4", Icon = "shield" })
local TabSafe   = Window:Tab({ Title = "Safe & Ally", Icon = "zap" })
local TabSystem = Window:Tab({ Title = "System", Icon = "settings" })

local StatusPara = TabCombat:Paragraph({ Title = "Combat Status", Desc = "STANDBY • PvP: OFF • Kills: 0" })
local HakiPara   = TabHaki:Paragraph({ Title = "Haki & Race Status", Desc = "Buso: OFF | V4: OFF" })
Controls.ComboPreview = TabCombo:Paragraph({ Title = "Active Smart Combo", Desc = "" })

TabCombat:Button({ Title = "⚡ Quick Enable All PvP Essentials", Callback = function()
	Config.AutoEnablePvP = true; Config.SmartRivalLock = true; Config.AutoAttack = true; Config.SilentAim = true; Config.AutoCombo = true; Config.AutoSmartDash = true
	for _, k in ipairs({ "AutoEnablePvP", "SmartRivalLock", "AutoAttack", "SilentAim", "AutoCombo", "AutoSmartDash" }) do
		if Controls[k] and Controls[k].Set then pcall(function() Controls[k]:Set(true) end) end
	end
	scheduleAutoSave()
	WindUI:Notify({ Title = "PvP Mode", Content = "Tüm PvP özellikleri aktif edildi!", Duration = 2.5 })
end })
Controls.AutoEnablePvP = TabCombat:Toggle({ Title = "Auto Enable PvP", Value = Config.AutoEnablePvP, Callback = function(v) Config.AutoEnablePvP = v; scheduleAutoSave() end })
Controls.SmartRivalLock = TabCombat:Toggle({ Title = "Ultra Smart Rival Lock (Active Duel)", Value = Config.SmartRivalLock, Callback = function(v) Config.SmartRivalLock = v; if not v then State.ActiveRival = nil end; scheduleAutoSave() end })
Controls.AutoAttack = TabCombat:Toggle({ Title = "Auto Attack (Real Anim M1)", Value = Config.AutoAttack, Callback = function(v) Config.AutoAttack = v; scheduleAutoSave() end })
Controls.KillAura = TabCombat:Toggle({ Title = "Kill Aura (NPC & Player)", Value = Config.KillAura, Callback = function(v) Config.KillAura = v; scheduleAutoSave() end })
Controls.PrioritizePlayers = TabCombat:Toggle({ Title = "Prioritize Players Over NPCs", Value = Config.PrioritizePlayers, Callback = function(v) Config.PrioritizePlayers = v; scheduleAutoSave() end })
Controls.AutoFlashStepBehind = TabCombat:Toggle({ Title = "Silent Flash Step Behind (R / Soru)", Value = Config.AutoFlashStepBehind, Callback = function(v) Config.AutoFlashStepBehind = v; scheduleAutoSave() end })
Controls.FlashStepDist = TabCombat:Slider({ Title = "Flash Step Distance", Value = { Min = 2, Max = 10, Default = Config.FlashStepDist }, Step = 0.5, Callback = function(v) Config.FlashStepDist = v; scheduleAutoSave() end })
Controls.AutoPunishFrozen = TabCombat:Toggle({ Title = "Auto Punish Frozen (Ice -> Soru + M1)", Value = Config.AutoPunishFrozen, Callback = function(v) Config.AutoPunishFrozen = v; scheduleAutoSave() end })
Controls.WeaponType = TabCombat:Dropdown({ Title = "Weapon Type", Values = { "Melee", "Blox Fruit", "Gun", "All" }, Value = Config.WeaponType, Callback = function(v) Config.WeaponType = unpackDropVal(v); scheduleAutoSave() end })
Controls.TargetType = TabCombat:Dropdown({ Title = "Target Type", Values = { "Players", "NPCs", "Both" }, Value = Config.TargetType, Callback = function(v) Config.TargetType = unpackDropVal(v); scheduleAutoSave() end })
Controls.TargetPriority = TabCombat:Dropdown({ Title = "Target Priority", Values = { "Closest", "LowestHP" }, Value = Config.TargetPriority, Callback = function(v) Config.TargetPriority = unpackDropVal(v); scheduleAutoSave() end })
Controls.AttackRange = TabCombat:Slider({ Title = "Target Range", Value = { Min = 15, Max = 140, Default = Config.AttackRange }, Step = 5, Callback = function(v) Config.AttackRange = v; scheduleAutoSave() end })
Controls.AutoSmartDash = TabCombat:Toggle({ Title = "Ultra Smart Auto Dash (Evade & Strafe)", Value = Config.AutoSmartDash, Callback = function(v) Config.AutoSmartDash = v; scheduleAutoSave() end })
Controls.DashHealthThreshold = TabCombat:Slider({ Title = "Smart Dash HP Threshold %", Value = { Min = 15, Max = 85, Default = Config.DashHealthThreshold }, Step = 5, Callback = function(v) Config.DashHealthThreshold = v; scheduleAutoSave() end })

Controls.AutoCombo = TabCombo:Toggle({ Title = "Enable Smart Auto Combo", Value = Config.AutoCombo, Callback = function(v) Config.AutoCombo = v; State.ComboStepIdx = 1; scheduleAutoSave() end })
Controls.ComboOnlyFrozen = TabCombo:Toggle({ Title = "Only Combo When Target Frozen/Stun", Value = Config.ComboOnlyFrozen, Callback = function(v) Config.ComboOnlyFrozen = v; scheduleAutoSave() end })
Controls.AutoGenComboOnLoad = TabCombo:Toggle({ Title = "Auto Generate Combo From Loadout", Value = Config.AutoGenComboOnLoad, Callback = function(v) Config.AutoGenComboOnLoad = v; scheduleAutoSave() end })
TabCombo:Button({ Title = "Generate Best Combo (Fruit + Melee)", Callback = function() local ld = generateBestComboForLoadout(); scheduleAutoSave(); WindUI:Notify({ Title = "Smart Combo", Content = ld .. " kombosu oluşturuldu!", Duration = 3 }) end })
TabCombo:Dropdown({ Title = "Manual Step Tool", Values = { "Blox Fruit", "Melee", "Gun" }, Value = State.BuildTool, Callback = function(v) State.BuildTool = unpackDropVal(v) end })
TabCombo:Dropdown({ Title = "Manual Step Key", Values = { "V", "C", "X", "Z", "F", "M1" }, Value = State.BuildKey, Callback = function(v) State.BuildKey = unpackDropVal(v) end })
TabCombo:Slider({ Title = "Manual Step Delay (s)", Value = { Min = 0.20, Max = 1.50, Default = State.BuildDelay }, Step = 0.05, Callback = function(v) State.BuildDelay = v end })
TabCombo:Button({ Title = "+ Add Combo Step", Callback = function() table.insert(State.ComboSteps, { Tool = State.BuildTool, Key = State.BuildKey, Delay = State.BuildDelay }); refreshComboDisplay(); scheduleAutoSave() end })
TabCombo:Button({ Title = "- Remove Last Step", Callback = function() if #State.ComboSteps > 0 then table.remove(State.ComboSteps); State.ComboStepIdx = 1; refreshComboDisplay(); scheduleAutoSave() end end })
TabCombo:Button({ Title = "Clear All Steps", Callback = function() State.ComboSteps = {}; State.ComboStepIdx = 1; refreshComboDisplay(); scheduleAutoSave() end })

Controls.DynamicCamLock = TabSkills:Toggle({ Title = "Dynamic Camera Lock (Smooth)", Value = Config.DynamicCamLock, Callback = function(v) Config.DynamicCamLock = v; scheduleAutoSave() end })
Controls.CamSmoothness = TabSkills:Slider({ Title = "Camera Lock Smoothness", Value = { Min = 0.08, Max = 1.0, Default = Config.CamSmoothness }, Step = 0.02, Callback = function(v) Config.CamSmoothness = v; scheduleAutoSave() end })
Controls.CamLockOnlyInCombat = TabSkills:Toggle({ Title = "CamLock Only In Combat/Attack", Value = Config.CamLockOnlyInCombat, Callback = function(v) Config.CamLockOnlyInCombat = v; scheduleAutoSave() end })
Controls.SilentAim = TabSkills:Toggle({ Title = "Silent Aim (Mouse Hook)", Value = Config.SilentAim, Callback = function(v) Config.SilentAim = v; if v then setupSilentMouseHook() end; scheduleAutoSave() end })
Controls.SilentAimPrediction = TabSkills:Slider({ Title = "Silent Aim Prediction", Value = { Min = 0, Max = 0.35, Default = Config.SilentAimPrediction }, Step = 0.01, Callback = function(v) Config.SilentAimPrediction = v; scheduleAutoSave() end })
Controls.ShowFOV = TabSkills:Toggle({ Title = "Show Silent Aim FOV Circle", Value = Config.ShowFOV, Callback = function(v) Config.ShowFOV = v; scheduleAutoSave() end })
Controls.FOVRadius = TabSkills:Slider({ Title = "FOV Circle Radius (Huge)", Value = { Min = 50, Max = 1200, Default = Config.FOVRadius }, Step = 15, Callback = function(v) Config.FOVRadius = v; scheduleAutoSave() end })
Controls.HitboxExpander = TabSkills:Toggle({ Title = "Hitbox Expander (M1/Skill)", Value = Config.HitboxExpander, Callback = function(v) Config.HitboxExpander = v; if not v then restoreHitboxes() end; scheduleAutoSave() end })
Controls.HitboxSize = TabSkills:Slider({ Title = "Hitbox Size", Value = { Min = 4, Max = 35, Default = Config.HitboxSize }, Step = 1, Callback = function(v) Config.HitboxSize = v; scheduleAutoSave() end })
Controls.AutoSkill = TabSkills:Toggle({ Title = "Auto Skill (Real Buttons)", Value = Config.AutoSkill, Callback = function(v) Config.AutoSkill = v; scheduleAutoSave() end })
Controls.SkillMode = TabSkills:Dropdown({ Title = "Skill Mode", Values = { "Cycle All", "Single Key" }, Value = Config.SkillMode, Callback = function(v) Config.SkillMode = unpackDropVal(v); scheduleAutoSave() end })
Controls.SelectedSkillKey = TabSkills:Dropdown({ Title = "Single Skill Key", Values = SkillKeys, Value = Config.SelectedSkillKey, Callback = function(v) Config.SelectedSkillKey = unpackDropVal(v); scheduleAutoSave() end })
Controls.SkillInterval = TabSkills:Slider({ Title = "Skill Interval (s)", Value = { Min = 0.25, Max = 3.0, Default = Config.SkillInterval }, Step = 0.05, Callback = function(v) Config.SkillInterval = v; scheduleAutoSave() end })
Controls.TargetHighlight = TabSkills:Toggle({ Title = "Target Highlight (Glow)", Value = Config.TargetHighlight, Callback = function(v) Config.TargetHighlight = v; if not v then updateTargetHighlight(nil) end; scheduleAutoSave() end })
Controls.PlayerESP = TabSkills:Toggle({ Title = "Player ESP (Unlimited Distance)", Value = Config.PlayerESP, Callback = function(v) Config.PlayerESP = v; updateESP(); scheduleAutoSave() end })
Controls.ESPShowAllies = TabSkills:Toggle({ Title = "Show Allies in Player ESP", Value = Config.ESPShowAllies, Callback = function(v) Config.ESPShowAllies = v; updateESP(); scheduleAutoSave() end })
Controls.EnemyESP = TabSkills:Toggle({ Title = "Enemy / Boss ESP (Unlimited)", Value = Config.EnemyESP, Callback = function(v) Config.EnemyESP = v; updateESP(); scheduleAutoSave() end })
Controls.NpcESP = TabSkills:Toggle({ Title = "Friendly / Quest NPC ESP (Unlimited)", Value = Config.NpcESP, Callback = function(v) Config.NpcESP = v; updateESP(); scheduleAutoSave() end })

Controls.AutoBusoHaki = TabHaki:Toggle({ Title = "Auto Buso Haki (Aura)", Value = Config.AutoBusoHaki, Callback = function(v) Config.AutoBusoHaki = v; scheduleAutoSave() end })
Controls.AutoInstinct = TabHaki:Toggle({ Title = "Auto Instinct (Oto İçgüdü Aç)", Value = Config.AutoInstinct, Callback = function(v) Config.AutoInstinct = v; scheduleAutoSave() end })
Controls.SmartKenTrick = TabHaki:Toggle({ Title = "Smart Ken Trick (Save Dodges)", Value = Config.SmartKenTrick, Callback = function(v) Config.SmartKenTrick = v; scheduleAutoSave() end })
Controls.HideInstinctUI = TabHaki:Toggle({ Title = "Hide Instinct UI & Blur (İçgüdü UI Gizle)", Value = Config.HideInstinctUI, Callback = function(v) Config.HideInstinctUI = v; if v then applyHideInstinctUI() end; scheduleAutoSave() end })
Controls.AutoRaceV3 = TabHaki:Toggle({ Title = "Auto Race V3", Value = Config.AutoRaceV3, Callback = function(v) Config.AutoRaceV3 = v; scheduleAutoSave() end })
Controls.AutoRaceV4 = TabHaki:Toggle({ Title = "Auto Race V4 (Dolunca Oto Aç)", Value = Config.AutoRaceV4, Callback = function(v) Config.AutoRaceV4 = v; scheduleAutoSave() end })
Controls.HakiCheckInterval = TabHaki:Slider({ Title = "Haki/Race Check (s)", Value = { Min = 0.4, Max = 5.0, Default = Config.HakiCheckInterval }, Step = 0.1, Callback = function(v) Config.HakiCheckInterval = v; scheduleAutoSave() end })

Controls.PauseInSafeZone = TabSafe:Toggle({ Title = "Auto Pause Combat In SafeZone", Value = Config.PauseInSafeZone, Callback = function(v) Config.PauseInSafeZone = v; scheduleAutoSave() end })
Controls.SkipSafeZoneTargets = TabSafe:Toggle({ Title = "Skip SafeZone Targets", Value = Config.SkipSafeZoneTargets, Callback = function(v) Config.SkipSafeZoneTargets = v; scheduleAutoSave() end })
Controls.SkipPvPOffTargets = TabSafe:Toggle({ Title = "Skip PvP OFF Players (Sadece PvP ON)", Value = Config.SkipPvPOffTargets, Callback = function(v) Config.SkipPvPOffTargets = v; scheduleAutoSave() end })
Controls.SkipAllies = TabSafe:Toggle({ Title = "Skip Allies / Crew / Marines", Value = Config.SkipAllies, Callback = function(v) Config.SkipAllies = v; table.clear(State.AllyCache); scheduleAutoSave() end })
Controls.SkipFriends = TabSafe:Toggle({ Title = "Skip Roblox Friends", Value = Config.SkipFriends, Callback = function(v) Config.SkipFriends = v; table.clear(State.AllyCache); scheduleAutoSave() end })
Controls.AntiStun = TabSafe:Toggle({ Title = "Anti-Stun & Anti-Knockback", Value = Config.AntiStun, Callback = function(v) Config.AntiStun = v; scheduleAutoSave() end })
Controls.AntiAFK = TabSafe:Toggle({ Title = "Anti-AFK (Atılmayı Önle)", Value = Config.AntiAFK, Callback = function(v) Config.AntiAFK = v; scheduleAutoSave() end })

Controls.LagOptimization = TabSystem:Toggle({ Title = "Gelişmiş Lag Önleyici (Başta Zorunlu)", Value = Config.LagOptimization, Callback = function(v) Config.LagOptimization = v; applyAdvancedLagOptimizer(v); scheduleAutoSave() end })
Controls.AutoLagOptimizer = TabSystem:Toggle({ Title = "Auto Lag Optimizer (FPS < 35)", Value = Config.AutoLagOptimizer, Callback = function(v) Config.AutoLagOptimizer = v; scheduleAutoSave() end })
Controls.AutoSaveConfig = TabSystem:Toggle({ Title = "Auto Save Config", Value = Config.AutoSaveConfig, Callback = function(v) Config.AutoSaveConfig = v; if v then scheduleAutoSave() end end })
Controls.AutoLoadConfig = TabSystem:Toggle({ Title = "Auto Load Config", Value = Config.AutoLoadConfig, Callback = function(v) Config.AutoLoadConfig = v; scheduleAutoSave() end })

scanConfigs()
Controls.SavedConfig = TabSystem:Dropdown({ Title = "Saved Configs", Values = #State.CfgList > 0 and State.CfgList or { "None" }, Value = State.CfgList[1] or "None", Callback = function(v) local s = sanitizeName(v); if s ~= "" and s ~= "None" then State.SelectedCfg = s end end })
TabSystem:Input({ Title = "Config Name (Boş = Oto İsim)", Placeholder = "ör: Ice_Combo", Callback = function(t) State.InputCfgName = tostring(t or "") end })
TabSystem:Button({ Title = "Create / Save Config", Callback = function() local nm = saveConfigNamed(State.InputCfgName); if nm then WindUI:Notify({ Title = "Config", Content = "Kaydedildi: " .. nm, Duration = 2 }) end end })
TabSystem:Button({ Title = "Load Selected Config", Callback = function() local nm = loadConfigNamed(State.SelectedCfg); WindUI:Notify({ Title = "Config", Content = nm and ("Yüklendi: " .. nm) or "Config bulunamadı!", Duration = 2 }) end })
TabSystem:Button({ Title = "Delete Selected Config", Callback = function() if deleteConfigNamed(State.SelectedCfg) then WindUI:Notify({ Title = "Config", Content = "Silindi!", Duration = 2 }) end end })

local function unloadHub()
	if Config.AutoSaveConfig then saveConfigNamed(State.SelectedCfg) end
	State.Running = false; pcall(function() RunService:UnbindFromRenderStep(CAM_BIND) end); restoreHitboxes(); updateTargetHighlight(nil)
	if State.FOVCircle then pcall(function() State.FOVCircle:Remove() end); State.FOVCircle = nil end
	for _, c in ipairs(State.Conns) do pcall(function() c:Disconnect() end) end; State.Conns = {}
	for _, th in ipairs(State.Threads) do if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end end; State.Threads = {}
	for m in pairs(State.ESPObjects) do removeESP(m) end
	pcall(function() Window:Destroy() end); if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub
TabSystem:Button({ Title = "Unload Hub", Callback = unloadHub })

-- MANDATORY STARTUP LAG OPTIMIZER + SAFE ZONE & PLAYERGUI HOOK + ANTI-AFK
Config.LagOptimization = true
pcall(function() Controls.LagOptimization:Set(true) end)
applyAdvancedLagOptimizer(true)
hookSafeZoneFolder()
hookPlayerGuiLabels()

if LP then
	addConn(LP.Idled:Connect(function()
		if State.Running and Config.AntiAFK then
			pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
		end
	end))
end

if type(Drawing) == "table" and type(Drawing.new) == "function" then
	pcall(function() local c = Drawing.new("Circle"); c.Thickness = 2.5; c.NumSides = 64; c.Filled = false; c.Color = Color3.fromRGB(56, 189, 248); c.Visible = false; State.FOVCircle = c end)
end

local function hookDamageDash(char)
	local hum = getHum(char); if not hum then return end; State.LastHealth = hum.Health
	addConn(hum.HealthChanged:Connect(function(newHp)
		if not State.Running then return end
		if State.LastHealth and newHp < State.LastHealth then
			local dmg = State.LastHealth - newHp
			State.LastDamageTime = tick()
			State.KenUntil = tick() + 1.8
			local attacker = Config.SmartRivalLock and detectAttackerOnDamage() or nil
			if Config.AutoSmartDash then
				local hpPct = (newHp / math.max(hum.MaxHealth, 1)) * 100
				local burstPct = (dmg / math.max(hum.MaxHealth, 1)) * 100
				if hpPct <= Config.DashHealthThreshold then
					doSmartGameDash("LOW HP", attacker)
				elseif burstPct >= 9 then
					doSmartGameDash("BURST", attacker)
				else
					doSmartGameDash("STRAFE", attacker)
				end
			end
		end
		State.LastHealth = newHp
	end))
end
if LP and LP.Character then hookDamageDash(LP.Character) end
if LP then addConn(LP.CharacterAdded:Connect(function(c) if State.Running then State.ActiveRival = nil; table.clear(State.ThreatMap); task.wait(0.2); hookDamageDash(c) end end)) end

setupSilentMouseHook(); setupDynamicCamLock()
if Config.AutoLoadConfig and type(readfile) == "function" and type(isfile) == "function" and isfile(State.CfgLastFile) then
	local okL, last = pcall(readfile, State.CfgLastFile); if okL and type(last) == "string" then loadConfigNamed(last) end
end
if Config.AutoGenComboOnLoad or #State.ComboSteps == 0 then generateBestComboForLoadout() end

local frames, lastTick = 0, os.clock()
addConn(RunService.RenderStepped:Connect(function()
	if not State.Running then return end
	if State.FOVCircle then local cam = Workspace.CurrentCamera; if Config.ShowFOV and cam then State.FOVCircle.Visible = true; State.FOVCircle.Radius = Config.FOVRadius; State.FOVCircle.Position = cam.ViewportSize * 0.5 else State.FOVCircle.Visible = false end end
	frames = frames + 1; local now = os.clock()
	if now - lastTick >= 1 then
		local fps = math.floor(frames / (now - lastTick) + 0.5); frames = 0; lastTick = now
		local dp = Stats.Network.ServerStatsItem["Data Ping"]
		if dp then State.PingMs = math.floor(dp:GetValue() + 0.5) end
		if Config.AutoLagOptimizer and not Config.LagOptimization and fps > 0 and fps < 35 then
			State.LowFpsStreak = State.LowFpsStreak + 1
			if State.LowFpsStreak >= 2 then
				State.LowFpsStreak = 0; Config.LagOptimization = true
				pcall(function() Controls.LagOptimization:Set(true) end)
				applyAdvancedLagOptimizer(true)
				WindUI:Notify({ Title = "Auto Lag", Content = "Düşük FPS (" .. fps .. ")! Lag Önleyici açıldı.", Duration = 3 })
			end
		else State.LowFpsStreak = 0 end
	end
end))

-- INSTANT PLAYER PROXIMITY LOCK + PVP ON ONLY + 0-LEAK SAFE ZONE & TRADE LOCK + DEAD/RESET CLEANUP
addConn(RunService.Heartbeat:Connect(function()
	if not State.Running then return end
	State.InSafeZone = isLocalPlayerInSafeZone()

	if Config.PauseInSafeZone and State.InSafeZone then
		if State.CurrentTarget ~= nil then
			State.CurrentTarget = nil; State.TargetName = "None"; updateTargetHighlight(nil)
		end
		return
	end

	if State.CurrentTarget and (not isAlive(State.CurrentTarget) or isTradingOrSitting(State.CurrentTarget)) then
		State.CurrentTarget = nil; State.TargetName = "None"; updateTargetHighlight(nil)
	end
	if State.ActiveRival and (not isAlive(State.ActiveRival) or isTradingOrSitting(State.ActiveRival)) then
		State.ActiveRival = nil
	end

	local lc = LP and LP.Character; local hum = getHum(lc); local lr = getRoot(lc)
	if not lc or not hum or not lr or hum.Health <= 0 or hum.Sit then return end

	if Config.AntiStun then
		if hum.PlatformStand then hum.PlatformStand = false end
		if hum.WalkSpeed < 12 then hum.WalkSpeed = 16 end
		for _, o in ipairs(lc:GetChildren()) do
			if o:IsA("BodyVelocity") or o:IsA("BodyAngularVelocity") or o:IsA("LinearVelocity") then o:Destroy() end
		end
	end

	if (Config.TargetType == "Players" or Config.TargetType == "Both") and Config.PrioritizePlayers then
		local bestPlrChar, bestDist = nil, Config.AttackRange
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP and plr.Character and not isAllyOrTeammate(plr) then
				local pc = plr.Character
				local pr = getRoot(pc)
				if pr and isAlive(pc) and not isTradingOrSitting(pc) and not (Config.SkipPvPOffTargets and not isPlayerPvPEnabled(plr, pc)) then
					local d = (pr.Position - lr.Position).Magnitude
					if d <= bestDist and not (Config.SkipSafeZoneTargets and isCharInSafeZone(pc)) then
						bestDist = d
						bestPlrChar = pc
					end
				end
			end
		end
		if bestPlrChar and State.CurrentTarget ~= bestPlrChar then
			State.CurrentTarget = bestPlrChar
			State.TargetName = bestPlrChar.Name
			State.TargetDist = math.floor(bestDist * 10 + 0.5) / 10
			updateTargetHighlight(bestPlrChar, bestPlrChar == State.ActiveRival)
		end
	end
end))

spawnLoop(function()
	while State.Running do
		updatePlayerZoneAndPvPState()
		local lc = LP and LP.Character; local hum = getHum(lc)
		if lc and hum and hum.Health > 0 and not hum.Sit then
			if Config.PauseInSafeZone and State.InSafeZone then
				applyHitboxExpander({}); updateTargetHighlight(nil); State.CurrentTarget = nil; State.Status = "SAFE ZONE • PROTECTED"
			else
				local targets = getNearbyTargets(); applyHitboxExpander(targets); local top = targets[1]
				if top and isAlive(top.model) and not (top.isPlayer and isTradingOrSitting(top.model)) then
					local target = top.model; State.CurrentTarget = target; State.TargetName = target.Name
					State.TargetDist = math.floor(top.dist * 10 + 0.5) / 10; State.TargetHP = math.floor(top.hum.Health + 0.5); State.TargetFrozen = top.frozen
					updateTargetHighlight(target, top.isRival)
					if Config.AutoFlashStepBehind or (Config.AutoPunishFrozen and top.frozen) then doFlashStepBehind(target) end
					if Config.AutoSmartDash then
						local hpPct = (hum.Health / math.max(hum.MaxHealth, 1)) * 100
						if hpPct <= Config.DashHealthThreshold then
							doSmartGameDash("LOW HP", target)
						elseif top.isPlayer and top.dist < 16 and not top.frozen then
							doSmartGameDash("STRAFE", target)
						end
					end
					if Config.AutoAttack or Config.KillAura then
						State.Status = (Config.AutoPunishFrozen and top.frozen) and "PUNISHING FROZEN!" or (top.isRival and "FIGHTING RIVAL!" or (Config.KillAura and "KILL AURA" or "ATTACKING"))
						local multi = {}; if Config.KillAura then for i = 1, math.min(#targets, 6) do table.insert(multi, targets[i].model) end end; performRealAttack(target, multi)
					end
					if Config.AutoCombo and #State.ComboSteps > 0 and (not Config.ComboOnlyFrozen or top.frozen) then
						if tick() >= State.NextComboAt then
							local step = State.ComboSteps[State.ComboStepIdx]; State.ComboStepIdx = (State.ComboStepIdx % #State.ComboSteps) + 1
							if step and isSkillReady(step.Key) then triggerBloxSkill(step.Key, step.Tool, target); State.NextComboAt = tick() + (tonumber(step.Delay) or 0.40); State.Status = "COMBO [" .. step.Tool .. " " .. step.Key .. "]"
							else State.NextComboAt = tick() + 0.05 end
						end
					elseif Config.AutoSkill and (tick() - State.LastSkill >= Config.SkillInterval) then
						local k = Config.SelectedSkillKey
						if Config.SkillMode == "Cycle All" then for _ = 1, #SkillKeys do local cand = SkillKeys[State.SkillIdx]; State.SkillIdx = (State.SkillIdx % #SkillKeys) + 1; if isSkillReady(cand) then k = cand; break end end end
						if isSkillReady(k) and triggerBloxSkill(k, nil, target) then State.LastSkill = tick(); State.Status = "SKILL [" .. tostring(k) .. "]" end
					end
				else updateTargetHighlight(nil); State.CurrentTarget = nil; State.TargetName = "None"; State.TargetDist = 0; State.TargetHP = 0; State.TargetFrozen = false; State.Status = "STANDBY" end
			end
		else applyHitboxExpander({}); updateTargetHighlight(nil); State.CurrentTarget = nil end
		task.wait(0.05)
	end
end)

spawnLoop(function() while State.Running do stepHakiRaceAndPvP(); task.wait(0.35) end end)
spawnLoop(function() while State.Running do if Config.PlayerESP or Config.EnemyESP or Config.NpcESP then pcall(updateESP) end; task.wait(0.55) end end)
spawnLoop(function()
	while State.Running do
		task.wait(0.8); if not State.Running then break end
		local frz = State.TargetFrozen and " [FROZEN!]" or ""; local rvl = (State.ActiveRival == State.CurrentTarget and State.CurrentTarget ~= nil) and " [RIVAL]" or ""
		pcall(function() StatusPara:SetDesc(string.format("%s | PvP: %s | SafeZone: %s | Combat: %s\nTarget: %s%s%s (%.1fm) | HP: %d | Kills: %d | Ping: %dms",
			State.Status, State.InPvP and "ON" or "OFF", State.InSafeZone and "YES" or "NO", State.InCombat and "YES" or "NO",
			State.TargetName, rvl, frz, State.TargetDist, State.TargetHP, State.Kills, State.PingMs)) end)
		local c = LP and LP.Character; local buso = c and c:FindFirstChild("HasBuso") ~= nil
		local v4 = c and (c:FindFirstChild("RaceTransformed") ~= nil or c:GetAttribute("RaceTransformed") == true)
		pcall(function() HakiPara:SetDesc(string.format("Buso: %s | Ken: %s | V3: %s | V4: %s", buso and "ACTIVE" or "OFF", Config.SmartKenTrick and "SMART" or (Config.AutoInstinct and "ON" or "OFF"), Config.AutoRaceV3 and "AUTO" or "OFF", v4 and "TRANSFORMED" or (Config.AutoRaceV4 and "READY" or "OFF"))) end)
	end
end)
