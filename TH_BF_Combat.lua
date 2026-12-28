-- TEFECİ HUB • BLOX FRUITS (ALLY SKIP • TARGET HIGHLIGHT • FLASH STEP • FIXED SAVE/LOAD • FREE CAM)
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local VIM = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer or (Players:GetPropertyChangedSignal("LocalPlayer"):Wait() and Players.LocalPlayer)
local PG = LP and (LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10))
local HUB_TAG = "_TefeciHub_BF_PvP_Cleanup"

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

local Config = {
	AutoEnablePvP = false, AutoAttack = false, KillAura = false, WeaponType = "Melee", TargetType = "Both", TargetPriority = "Closest", AttackRange = 85,
	AutoPunishFrozen = true, AutoCombo = false, AutoFlashStepBehind = false, FlashStepDist = 4.5,
	AutoSmartDash = false, DashHealthThreshold = 45, HitboxExpander = false, HitboxSize = 12,
	SilentAim = false, SilentAimPrediction = 0.14, ShowFOV = false, FOVRadius = 150,
	AutoSkill = false, SkillMode = "Cycle All", SelectedSkillKey = "Z", SkillInterval = 0.50,
	AutoBusoHaki = false, AutoInstinct = false, SmartKenTrick = false, AutoRaceV3 = false, AutoRaceV4 = false, HakiCheckInterval = 1.5,
	SkipAllies = true, SkipFriends = false, SkipSafeZoneTargets = true, AntiStun = false, NoCamShake = false,
	TargetHighlight = true, PlayerESP = false, EnemyESP = false,
	AutoLagOptimizer = true, LagOptimization = false, AutoSaveConfig = true, AutoLoadConfig = true,
}

local SkillKeys = { "Z", "X", "C", "V", "F" }
local ComboTools, ComboKeys = { "Blox Fruit", "Melee" }, { "V", "C", "X", "Z" }
local SkillKeyCodes = { Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C, V = Enum.KeyCode.V, F = Enum.KeyCode.F, Q = Enum.KeyCode.Q, R = Enum.KeyCode.R, Y = Enum.KeyCode.Y }

local State = {
	Running = true, IsLoading = false, Status = "STANDBY", TargetName = "None", TargetDist = 0, TargetHP = 0, TargetFrozen = false,
	InPvP = false, InSafeZone = false, Kills = 0, LastTargetModel = nil, LastDamageTime = 0, KenUntil = 0, CurrentTarget = nil,
	PingMs = 0, LowFpsStreak = 0, LastAttack = 0, LastDash = 0, LastFlashStep = 0, FlashOverrideUntil = 0, FlashOverrideCF = nil,
	LastSkill = 0, SkillIdx = 1, ComboToolIdx = 1, ComboKeyIdx = 1, LastHakiCheck = 0, LastBusoTry = 0, LastPvPTry = 0, LastV3 = 0, LastV4 = 0,
	LastHealth = nil, MouseHooked = false, HighlightObj = nil, FOVCircle = nil,
	FriendCache = {}, ESPObjects = setmetatable({}, { __mode = "k" }), OrigHitboxes = setmetatable({}, { __mode = "k" }),
	Conns = {}, Threads = {}, LagDescConn = nil, OriginalLighting = nil, AutoSaveToken = 0,
	CfgFolder = "TefeciHub_BF_Configs", CfgLastFile = "TefeciHub_BF_Last.txt", SelectedCfg = "", InputCfgName = "", CfgList = {}, CfgMemory = {},
}
local Controls = {}

local function addConn(c) if c and State.Running then table.insert(State.Conns, c) elseif c then pcall(function() c:Disconnect() end) end; return c end
local function spawnLoop(fn) if not State.Running then return end; local th = task.spawn(function() pcall(fn) end); table.insert(State.Threads, th); return th end
local function getRoot(c) return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c.PrimaryPart) or nil end
local function getHum(c) return c and c:FindFirstChildOfClass("Humanoid") or nil end
local function isAlive(c) local h = getHum(c); return h ~= nil and h.Health > 0 end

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
	return pcall(function() VIM:SendKeyEvent(true, kc, false, game); task.delay(hold or 0.06, function() if State.Running then pcall(function() VIM:SendKeyEvent(false, kc, false, game) end) end end) end)
end

-- ALLY / TEAMMATE / FRIEND + SAFE ZONE + PVP DETECT
local function isAllyOrTeammate(plr)
	if not plr or plr == LP then return true end
	if Config.SkipAllies then
		if LP.Team and plr.Team and LP.Team == plr.Team and LP.Team.Name ~= "Pirates" then return true end
		local myCrew = LP:GetAttribute("Crew") or (LP:FindFirstChild("Data") and LP.Data:GetAttribute("Crew"))
		local hisCrew = plr:GetAttribute("Crew") or (plr:FindFirstChild("Data") and plr.Data:GetAttribute("Crew"))
		if myCrew and myCrew ~= "" and myCrew == hisCrew then return true end
		local m = PG and PG:FindFirstChild("Main"); local allies = m and m:FindFirstChild("Allies")
		if allies and (allies:FindFirstChild(plr.Name, true) or allies:FindFirstChild(plr.DisplayName, true)) then return true end
	end
	if Config.SkipFriends then
		if State.FriendCache[plr.UserId] == nil then
			local ok, isF = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
			State.FriendCache[plr.UserId] = ok and isF == true or false
		end
		if State.FriendCache[plr.UserId] then return true end
	end
	return false
end

local function getSafeZoneParts()
	local parts = {}; local wo = Workspace:FindFirstChild("_WorldOrigin")
	local sz = (wo and wo:FindFirstChild("SafeZones")) or Workspace:FindFirstChild("SafeZones")
	if sz then for _, item in ipairs(sz:GetDescendants()) do if item:IsA("BasePart") then table.insert(parts, item) end end end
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
	local m = PG and PG:FindFirstChild("Main"); local sz = m and m:FindFirstChild("SafeZone")
	if sz and sz:IsA("GuiObject") and sz.Visible then return true end
	local r = getRoot(LP and LP.Character); return r and isPositionInSafeZone(r.Position) or false
end

local function detectPvPState()
	local m = PG and PG:FindFirstChild("Main")
	if m then
		local p = m:FindFirstChild("PvpDisabled"); if p and p:IsA("GuiObject") then return not p.Visible end
		local c = m:FindFirstChild("InCombat"); if c and c:IsA("GuiObject") and c.Visible then return true end
	end
	if LP and (LP:GetAttribute("PvP") == true or LP:GetAttribute("InCombat") == true) then return true end
	local ch = LP and LP.Character; if ch and (ch:GetAttribute("PvP") == true or ch:GetAttribute("InCombat") == true) then return true end
	return (tick() - State.LastDamageTime < 15)
end

-- REMOTES & LAG OPTIMIZER
local function getCommF() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommF_") or nil end
local function getCommE() local r = ReplicatedStorage:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommE") or nil end
local function getNetRemote(n) local m = ReplicatedStorage:FindFirstChild("Modules"); local net = m and m:FindFirstChild("Net"); return net and net:FindFirstChild(n) or nil end

local function optimizeInstance(inst)
	if not inst or not inst.Parent then return end
	if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") or inst:IsA("Explosion") then pcall(function() inst.Enabled = false end)
	elseif inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then pcall(function() inst.Enabled = false end)
	elseif inst:IsA("BasePart") then pcall(function() inst.CastShadow = false; inst.Reflectance = 0; if inst.Material ~= Enum.Material.SmoothPlastic and not inst:IsA("Terrain") then inst.Material = Enum.Material.SmoothPlastic end end)
	elseif inst:IsA("Decal") or inst:IsA("Texture") then pcall(function() inst.Transparency = 1 end) end
end

local function applyAdvancedLagOptimizer(enabled)
	if State.LagDescConn then pcall(function() State.LagDescConn:Disconnect() end); State.LagDescConn = nil end
	if not enabled then if State.OriginalLighting then pcall(function() Lighting.GlobalShadows = State.OriginalLighting.GlobalShadows; Lighting.FogEnd = State.OriginalLighting.FogEnd end) end; return end
	if not State.OriginalLighting then pcall(function() State.OriginalLighting = { GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd } end) end
	pcall(function()
		Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9
		for _, eff in ipairs(Lighting:GetChildren()) do if eff:IsA("PostEffect") or eff:IsA("Atmosphere") or eff:IsA("Clouds") then pcall(function() eff.Enabled = false end) end end
		local terr = Workspace:FindFirstChildOfClass("Terrain"); if terr then terr.WaterWaveSize = 0; terr.WaterWaveSpeed = 0; terr.WaterReflectance = 0; terr.WaterTransparency = 0 end
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	task.spawn(function() local desc = Workspace:GetDescendants(); for i = 1, #desc do if not State.Running or not Config.LagOptimization then break end; optimizeInstance(desc[i]); if i % 300 == 0 then task.wait() end end end)
	State.LagDescConn = addConn(Workspace.DescendantAdded:Connect(function(d) if State.Running and Config.LagOptimization then optimizeInstance(d) end end))
end

-- FREEZE, SILENT AIM, FLASH STEP BEHIND & HITBOX EXPANDER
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
			if State.Running and not env.checkcaller() and self == mouse then
				if tick() < State.FlashOverrideUntil and State.FlashOverrideCF then
					if key == "Hit" then return State.FlashOverrideCF end
				elseif Config.SilentAim then
					local target = State.CurrentTarget
					if target and target.Parent and isAlive(target) then
						local tr = getRoot(target)
						if tr then if key == "Hit" then return getPredictedTargetCF(target) or tr.CFrame elseif key == "Target" then return tr end end
					end
				end
			end
			return oldIndex(self, key)
		end))
	end)
	if hooked then State.MouseHooked = true end
end

local function doFlashStepBehind(targetChar)
	local now = tick(); if not State.Running or (now - State.LastFlashStep) < 1.5 then return end
	local tr = getRoot(targetChar); local lr = getRoot(LP and LP.Character); if not tr or not lr then return end
	local dist = (tr.Position - lr.Position).Magnitude; if dist < 5 or dist > 95 then return end
	State.LastFlashStep = now; State.FlashOverrideCF = tr.CFrame * CFrame.new(0, 1, Config.FlashStepDist); State.FlashOverrideUntil = now + 0.25; State.Status = "FLASH STEP BEHIND!"
	pressKey(SkillKeyCodes.R, 0.06)
	local tg = PG and PG:FindFirstChild("TouchGui")
	if tg then for _, btn in ipairs(tg:GetDescendants()) do if btn:IsA("GuiButton") and (string.find(string.lower(btn.Name), "flash") or string.find(string.lower(btn.Name), "soru")) then fireGuiSignal(btn.Activated); fireGuiSignal(btn.MouseButton1Click) end end end
end

local function restoreHitboxes()
	for root, orig in pairs(State.OrigHitboxes) do if root and root.Parent then pcall(function() root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end) end end
	table.clear(State.OrigHitboxes)
end

local function applyHitboxExpander(targets)
	if not Config.HitboxExpander then restoreHitboxes(); return end
	local active = {}
	for _, t in ipairs(targets) do
		local r = t.root
		if r and r.Parent then
			active[r] = true; if not State.OrigHitboxes[r] then State.OrigHitboxes[r] = { Size = r.Size, Transparency = r.Transparency, CanCollide = r.CanCollide } end
			local sz = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
			if r.Size ~= sz then pcall(function() r.Size = sz; r.Transparency = 0.75; r.CanCollide = false end) end
		end
	end
	for root, orig in pairs(State.OrigHitboxes) do
		if not active[root] or not root.Parent then
			if root and root.Parent then pcall(function() root.Size = orig.Size; root.Transparency = orig.Transparency; root.CanCollide = orig.CanCollide end) end
			State.OrigHitboxes[root] = nil
		end
	end
end

-- WEAPON (FRUIT + MELEE ONLY), COOLDOWN, HAKI, DASH
local function matchWeaponTool(tool, forceType)
	if not tool or not tool:IsA("Tool") then return false end
	local wt = forceType or Config.WeaponType; if wt == "All" then return true end
	local tip = tostring(tool.ToolTip or ""); local nm = string.lower(tool.Name)
	if wt == "Melee" then return tip == "Melee" or string.find(nm, "combat") or string.find(nm, "step") or string.find(nm, "karate") or string.find(nm, "claw") or string.find(nm, "superhuman") or string.find(nm, "godhuman") or string.find(nm, "sanguine")
	elseif wt == "Blox Fruit" then return tip == "Blox Fruit" or string.find(nm, "fruit") end
	return false
end

local function equipSelectedWeapon(forceType)
	local char = LP and LP.Character; local hum = getHum(char); if not char or not hum or hum.Health <= 0 then return nil end
	for _, ch in ipairs(char:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then return ch end end
	local bp = LP:FindFirstChildOfClass("Backpack")
	if bp then for _, ch in ipairs(bp:GetChildren()) do if ch:IsA("Tool") and matchWeaponTool(ch, forceType) then pcall(function() hum:EquipTool(ch) end); return ch end end end
	return char:FindFirstChildOfClass("Tool")
end

local function isSkillReady(keyStr)
	local m = PG and PG:FindFirstChild("Main"); local sk = m and m:FindFirstChild("Skills"); if not sk then return true end
	for _, d in ipairs(sk:GetDescendants()) do
		if d.Name == keyStr or string.find(d.Name, "^" .. keyStr) then
			local cd = d:FindFirstChild("Cooldown", true); if cd and cd:IsA("GuiObject") and cd.Visible and cd.Size.Y.Scale > 0.02 then return false end
		end
	end
	return true
end

local function performFastAttack(targetChar, allTargets)
	local now = tick(); if now - State.LastAttack < 0.12 then return end; State.LastAttack = now
	local tool = equipSelectedWeapon(); if tool then pcall(function() tool:Activate() end) end
	local regAtk = getNetRemote("RE/RegisterAttack"); local regHit = getNetRemote("RE/RegisterHit"); local tRoot = getRoot(targetChar); local lr = getRoot(LP and LP.Character)
	if not tRoot or not lr or (tRoot.Position - lr.Position).Magnitude > 65 then return end
	if regAtk and regAtk:IsA("RemoteEvent") then pcall(function() regAtk:FireServer(0) end) end
	if regHit and regHit:IsA("RemoteEvent") then
		local bladeHits = { { targetChar, tRoot } }
		if type(allTargets) == "table" then for _, m in ipairs(allTargets) do if m ~= targetChar then local r = getRoot(m); if r and (r.Position - lr.Position).Magnitude <= 65 then table.insert(bladeHits, { m, r }) end end end end
		pcall(function() regHit:FireServer(tRoot, bladeHits) end)
	end
end

local function stepHakiRaceAndPvP()
	local now = tick(); if now - State.LastHakiCheck < Config.HakiCheckInterval then return end; State.LastHakiCheck = now
	local char = LP and LP.Character; if not char or not isAlive(char) then return end
	local commF, commE = getCommF(), getCommE()
	if Config.AutoEnablePvP and not State.InPvP and (now - State.LastPvPTry >= 3.0) then State.LastPvPTry = now; if commF then pcall(function() commF:InvokeServer("EnablePvp") end) end end
	if Config.AutoBusoHaki and not char:FindFirstChild("HasBuso") and (now - State.LastBusoTry >= 3.0) then State.LastBusoTry = now; if commF then pcall(function() commF:InvokeServer("Buso") end) end end
	local obs = PG and PG:FindFirstChild("Main"); local kenActive = char:GetAttribute("Observation") == true or (obs and obs:FindFirstChild("ObservationActive") ~= nil)
	if Config.SmartKenTrick then
		local wantKen = now < State.KenUntil
		if wantKen and not kenActive and commE then pcall(function() commE:FireServer("Ken", true) end) elseif not wantKen and kenActive and commE then pcall(function() commE:FireServer("Ken", false) end) end
	elseif Config.AutoInstinct and not kenActive and commE then pcall(function() commE:FireServer("Ken", true) end) end
	if Config.AutoRaceV3 and (now - State.LastV3 >= 3.0) then State.LastV3 = now; if commE then pcall(function() commE:FireServer("ActivateAbility") end) end end
	if Config.AutoRaceV4 and (now - State.LastV4 >= 2.5) then
		local transformed = char:FindFirstChild("RaceTransformed") ~= nil or char:GetAttribute("RaceTransformed") == true
		if not transformed then local awk = char:FindFirstChild("RaceEnergy"); if awk and awk:IsA("NumberValue") and awk.Value >= 1 then State.LastV4 = now; pressKey(SkillKeyCodes.Y, 0.08) end end
	end
end

local function getNearbyTargets()
	local lc = LP and LP.Character; local lr = getRoot(lc); if not lc or not lr or not isAlive(lc) then return {} end
	local list = {}
	local function consider(model, plr)
		if not model or model == lc or not model:IsA("Model") or not isAlive(model) then return end
		if plr and isAllyOrTeammate(plr) then return end
		local r = getRoot(model); local h = getHum(model); if not r or not h then return end
		if plr and Config.SkipSafeZoneTargets and isPositionInSafeZone(r.Position) then return end
		local d = (r.Position - lr.Position).Magnitude
		if d <= Config.AttackRange then table.insert(list, { model = model, root = r, hum = h, dist = d, frozen = isTargetStunnedOrFrozen(model) }) end
	end
	if Config.TargetType == "Players" or Config.TargetType == "Both" then for _, plr in ipairs(Players:GetPlayers()) do if plr ~= LP and plr.Character then consider(plr.Character, plr) end end end
	if Config.TargetType == "NPCs" or Config.TargetType == "Both" then local enemies = Workspace:FindFirstChild("Enemies"); if enemies then for _, npc in ipairs(enemies:GetChildren()) do consider(npc, nil) end end end
	table.sort(list, function(a, b)
		if Config.AutoPunishFrozen and a.frozen ~= b.frozen then return a.frozen end
		if Config.TargetPriority == "LowestHP" then return a.hum.Health < b.hum.Health end; return a.dist < b.dist
	end)
	return list
end

local function doGameDash()
	local now = tick(); if not State.Running or (now - State.LastDash) < 0.85 then return end; State.LastDash = now; State.Status = "GAME DASH"
	pressKey(SkillKeyCodes.Q, 0.06)
	local tg = PG and PG:FindFirstChild("TouchGui"); local db = tg and tg:FindFirstChild("Dash", true)
	if db and db:IsA("GuiButton") then fireGuiSignal(db.Activated); fireGuiSignal(db.MouseButton1Click) end
end

local function triggerBloxSkill(keyName, forceToolType)
	if not State.Running then return false end
	local keyStr = string.upper(tostring(keyName or "Z")); local kc = SkillKeyCodes[keyStr]; if not kc then return false end
	equipSelectedWeapon(forceToolType); pressKey(kc, 0.08)
	local m = PG and PG:FindFirstChild("Main"); local sk = m and m:FindFirstChild("Skills")
	if sk then for _, d in ipairs(sk:GetDescendants()) do if (d:IsA("TextButton") or d:IsA("ImageButton")) and (d.Name == keyStr or string.find(d.Name, "^" .. keyStr)) then fireGuiSignal(d.MouseButton1Down); fireGuiSignal(d.Activated); task.delay(0.06, function() fireGuiSignal(d.MouseButton1Up) end) end end end
	return true
end

-- TARGET HIGHLIGHT + ESP + FOV
local function updateTargetHighlight(targetModel)
	if not Config.TargetHighlight or not targetModel or not targetModel.Parent then
		if State.HighlightObj then pcall(function() State.HighlightObj:Destroy() end); State.HighlightObj = nil end; return
	end
	if not State.HighlightObj or not State.HighlightObj.Parent then
		local hl = Instance.new("Highlight"); hl.Name = "TefeciTargetHL"; hl.FillColor = Color3.fromRGB(255, 65, 85); hl.FillTransparency = 0.72
		hl.OutlineColor = Color3.fromRGB(255, 220, 90); hl.OutlineTransparency = 0; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = (type(gethui) == "function" and gethui()) or CoreGui; State.HighlightObj = hl
	end
	State.HighlightObj.Adornee = targetModel
end

local function removeESP(model) local gui = State.ESPObjects[model]; if gui then pcall(function() gui:Destroy() end) end; State.ESPObjects[model] = nil end
local function createESP(model, root, isPlayer)
	local gui = Instance.new("BillboardGui"); gui.Name = "TefeciBF_ESP"; gui.Size = UDim2.fromOffset(135, 24); gui.StudsOffset = Vector3.new(0, 3.2, 0)
	gui.MaxDistance = 1200; gui.AlwaysOnTop = true; gui.LightInfluence = 0; gui.Adornee = root; gui.Parent = (type(gethui) == "function" and gethui()) or CoreGui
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
			if plr ~= LP and plr.Character and isAlive(plr.Character) and not isAllyOrTeammate(plr) then
				local r = getRoot(plr.Character); local h = getHum(plr.Character)
				if r and h and (r.Position - lr.Position).Magnitude <= 1200 then
					seen[plr.Character] = true; local gui = State.ESPObjects[plr.Character]; if not gui or not gui.Parent then gui = createESP(plr.Character, r, true) end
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

-- FIXED SAVE / LOAD + OTO CONFIG İSİMLENDİRME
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
	ensureCfgFolder()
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
local Window = WindUI:CreateWindow({ Title = "TEFECİ HUB • SMART PVP", Icon = "sword", Author = "Ally Skip • Soru • Free Cam", Folder = "TefeciHub_BF", Size = UDim2.fromOffset(520, 360), Theme = "Dark" })
local TabCombat = Window:Tab({ Title = "Combat", Icon = "swords" })
local TabSkills = Window:Tab({ Title = "Aim & Skills", Icon = "crosshair" })
local TabHaki   = Window:Tab({ Title = "Haki & V3/V4", Icon = "shield" })
local TabSafe   = Window:Tab({ Title = "Safe & Ally", Icon = "zap" })
local TabSystem = Window:Tab({ Title = "System", Icon = "settings" })

local StatusPara = TabCombat:Paragraph({ Title = "Combat Status", Desc = "STANDBY • PvP: OFF • Kills: 0" })
local HakiPara   = TabHaki:Paragraph({ Title = "Haki & Race Status", Desc = "Buso: OFF | V4: OFF" })

Controls.AutoEnablePvP = TabCombat:Toggle({ Title = "Auto Enable PvP", Value = Config.AutoEnablePvP, Callback = function(v) Config.AutoEnablePvP = v; scheduleAutoSave() end })
Controls.AutoAttack = TabCombat:Toggle({ Title = "Auto Attack (Fast M1)", Value = Config.AutoAttack, Callback = function(v) Config.AutoAttack = v; scheduleAutoSave() end })
Controls.KillAura = TabCombat:Toggle({ Title = "Kill Aura (NPC & Player)", Value = Config.KillAura, Callback = function(v) Config.KillAura = v; scheduleAutoSave() end })
Controls.AutoFlashStepBehind = TabCombat:Toggle({ Title = "Auto Flash Step Behind (R / Soru)", Value = Config.AutoFlashStepBehind, Callback = function(v) Config.AutoFlashStepBehind = v; scheduleAutoSave() end })
Controls.FlashStepDist = TabCombat:Slider({ Title = "Flash Step Distance", Value = { Min = 2, Max = 10, Default = Config.FlashStepDist }, Step = 0.5, Callback = function(v) Config.FlashStepDist = v; scheduleAutoSave() end })
Controls.AutoPunishFrozen = TabCombat:Toggle({ Title = "Auto Punish Frozen (Ice -> Soru + M1)", Value = Config.AutoPunishFrozen, Callback = function(v) Config.AutoPunishFrozen = v; scheduleAutoSave() end })
Controls.AutoCombo = TabCombat:Toggle({ Title = "Auto Combo (Fruit -> Melee)", Value = Config.AutoCombo, Callback = function(v) Config.AutoCombo = v; scheduleAutoSave() end })
Controls.WeaponType = TabCombat:Dropdown({ Title = "Weapon Type", Values = { "Melee", "Blox Fruit", "All" }, Value = Config.WeaponType, Callback = function(v) Config.WeaponType = unpackDropVal(v); scheduleAutoSave() end })
Controls.TargetType = TabCombat:Dropdown({ Title = "Target Type", Values = { "Players", "NPCs", "Both" }, Value = Config.TargetType, Callback = function(v) Config.TargetType = unpackDropVal(v); scheduleAutoSave() end })
Controls.TargetPriority = TabCombat:Dropdown({ Title = "Target Priority", Values = { "Closest", "LowestHP" }, Value = Config.TargetPriority, Callback = function(v) Config.TargetPriority = unpackDropVal(v); scheduleAutoSave() end })
Controls.AttackRange = TabCombat:Slider({ Title = "Target Range", Value = { Min = 15, Max = 140, Default = Config.AttackRange }, Step = 5, Callback = function(v) Config.AttackRange = v; scheduleAutoSave() end })
Controls.AutoSmartDash = TabCombat:Toggle({ Title = "Auto Game Dash (Q / Mobile)", Value = Config.AutoSmartDash, Callback = function(v) Config.AutoSmartDash = v; scheduleAutoSave() end })
Controls.DashHealthThreshold = TabCombat:Slider({ Title = "Dash HP Threshold %", Value = { Min = 15, Max = 85, Default = Config.DashHealthThreshold }, Step = 5, Callback = function(v) Config.DashHealthThreshold = v; scheduleAutoSave() end })

Controls.SilentAim = TabSkills:Toggle({ Title = "Silent Aim (%100 Hit • Free Cam)", Value = Config.SilentAim, Callback = function(v) Config.SilentAim = v; if v then setupSilentAimHook() end; scheduleAutoSave() end })
Controls.SilentAimPrediction = TabSkills:Slider({ Title = "Silent Aim Prediction", Value = { Min = 0, Max = 0.35, Default = Config.SilentAimPrediction }, Step = 0.01, Callback = function(v) Config.SilentAimPrediction = v; scheduleAutoSave() end })
Controls.ShowFOV = TabSkills:Toggle({ Title = "Show Silent Aim FOV Circle", Value = Config.ShowFOV, Callback = function(v) Config.ShowFOV = v; scheduleAutoSave() end })
Controls.FOVRadius = TabSkills:Slider({ Title = "FOV Circle Radius", Value = { Min = 50, Max = 400, Default = Config.FOVRadius }, Step = 10, Callback = function(v) Config.FOVRadius = v; scheduleAutoSave() end })
Controls.HitboxExpander = TabSkills:Toggle({ Title = "Hitbox Expander (M1/Skill)", Value = Config.HitboxExpander, Callback = function(v) Config.HitboxExpander = v; if not v then restoreHitboxes() end; scheduleAutoSave() end })
Controls.HitboxSize = TabSkills:Slider({ Title = "Hitbox Size", Value = { Min = 4, Max = 35, Default = Config.HitboxSize }, Step = 1, Callback = function(v) Config.HitboxSize = v; scheduleAutoSave() end })
Controls.AutoSkill = TabSkills:Toggle({ Title = "Auto Skill (Smart Cooldown)", Value = Config.AutoSkill, Callback = function(v) Config.AutoSkill = v; scheduleAutoSave() end })
Controls.SkillMode = TabSkills:Dropdown({ Title = "Skill Mode", Values = { "Cycle All", "Single Key" }, Value = Config.SkillMode, Callback = function(v) Config.SkillMode = unpackDropVal(v); scheduleAutoSave() end })
Controls.SelectedSkillKey = TabSkills:Dropdown({ Title = "Single Skill Key", Values = SkillKeys, Value = Config.SelectedSkillKey, Callback = function(v) Config.SelectedSkillKey = unpackDropVal(v); scheduleAutoSave() end })
Controls.SkillInterval = TabSkills:Slider({ Title = "Skill Interval (s)", Value = { Min = 0.2, Max = 3.0, Default = Config.SkillInterval }, Step = 0.05, Callback = function(v) Config.SkillInterval = v; scheduleAutoSave() end })
Controls.TargetHighlight = TabSkills:Toggle({ Title = "Target Highlight (Glow)", Value = Config.TargetHighlight, Callback = function(v) Config.TargetHighlight = v; if not v then updateTargetHighlight(nil) end; scheduleAutoSave() end })
Controls.PlayerESP = TabSkills:Toggle({ Title = "Player ESP (Frozen Tag)", Value = Config.PlayerESP, Callback = function(v) Config.PlayerESP = v; updateESP(); scheduleAutoSave() end })
Controls.EnemyESP = TabSkills:Toggle({ Title = "Enemy / Boss ESP", Value = Config.EnemyESP, Callback = function(v) Config.EnemyESP = v; updateESP(); scheduleAutoSave() end })

Controls.AutoBusoHaki = TabHaki:Toggle({ Title = "Auto Buso Haki (Aura)", Value = Config.AutoBusoHaki, Callback = function(v) Config.AutoBusoHaki = v; scheduleAutoSave() end })
Controls.AutoInstinct = TabHaki:Toggle({ Title = "Auto Instinct (Ken Always On)", Value = Config.AutoInstinct, Callback = function(v) Config.AutoInstinct = v; scheduleAutoSave() end })
Controls.SmartKenTrick = TabHaki:Toggle({ Title = "Smart Ken Trick (Save Dodges)", Value = Config.SmartKenTrick, Callback = function(v) Config.SmartKenTrick = v; scheduleAutoSave() end })
Controls.AutoRaceV3 = TabHaki:Toggle({ Title = "Auto Race V3", Value = Config.AutoRaceV3, Callback = function(v) Config.AutoRaceV3 = v; scheduleAutoSave() end })
Controls.AutoRaceV4 = TabHaki:Toggle({ Title = "Auto Race V4 (Awakening)", Value = Config.AutoRaceV4, Callback = function(v) Config.AutoRaceV4 = v; scheduleAutoSave() end })
Controls.HakiCheckInterval = TabHaki:Slider({ Title = "Haki/Race Check (s)", Value = { Min = 0.4, Max = 5.0, Default = Config.HakiCheckInterval }, Step = 0.1, Callback = function(v) Config.HakiCheckInterval = v; scheduleAutoSave() end })

Controls.SkipAllies = TabSafe:Toggle({ Title = "Skip Allies / Crew / Marines", Value = Config.SkipAllies, Callback = function(v) Config.SkipAllies = v; scheduleAutoSave() end })
Controls.SkipFriends = TabSafe:Toggle({ Title = "Skip Roblox Friends", Value = Config.SkipFriends, Callback = function(v) Config.SkipFriends = v; scheduleAutoSave() end })
Controls.SkipSafeZoneTargets = TabSafe:Toggle({ Title = "Skip SafeZone Targets", Value = Config.SkipSafeZoneTargets, Callback = function(v) Config.SkipSafeZoneTargets = v; scheduleAutoSave() end })
Controls.AntiStun = TabSafe:Toggle({ Title = "Anti-Stun & Anti-Knockback", Value = Config.AntiStun, Callback = function(v) Config.AntiStun = v; scheduleAutoSave() end })
Controls.NoCamShake = TabSafe:Toggle({ Title = "No Camera Shake (PvP)", Value = Config.NoCamShake, Callback = function(v) Config.NoCamShake = v; scheduleAutoSave() end })

Controls.LagOptimization = TabSystem:Toggle({ Title = "Gelişmiş Lag Önleyici", Value = Config.LagOptimization, Callback = function(v) Config.LagOptimization = v; applyAdvancedLagOptimizer(v); scheduleAutoSave() end })
Controls.AutoLagOptimizer = TabSystem:Toggle({ Title = "Auto Lag Optimizer (FPS < 28)", Value = Config.AutoLagOptimizer, Callback = function(v) Config.AutoLagOptimizer = v; scheduleAutoSave() end })
Controls.AutoSaveConfig = TabSystem:Toggle({ Title = "Auto Save Config", Value = Config.AutoSaveConfig, Callback = function(v) Config.AutoSaveConfig = v; if v then scheduleAutoSave() end end })
Controls.AutoLoadConfig = TabSystem:Toggle({ Title = "Auto Load Config", Value = Config.AutoLoadConfig, Callback = function(v) Config.AutoLoadConfig = v; scheduleAutoSave() end })

scanConfigs()
Controls.SavedConfig = TabSystem:Dropdown({ Title = "Saved Configs", Values = #State.CfgList > 0 and State.CfgList or { "None" }, Value = State.CfgList[1] or "None", Callback = function(v) local s = sanitizeName(v); if s ~= "" and s ~= "None" then State.SelectedCfg = s end end })
TabSystem:Input({ Title = "Config Name (Boş = Oto İsim)", Placeholder = "ör: Fruit_PvP", Callback = function(t) State.InputCfgName = tostring(t or "") end })
TabSystem:Button({ Title = "Create / Save Config", Callback = function() local nm = saveConfigNamed(State.InputCfgName); if nm then WindUI:Notify({ Title = "Config", Content = "Kaydedildi: " .. nm, Duration = 2 }) end end })
TabSystem:Button({ Title = "Load Selected Config", Callback = function() local nm = loadConfigNamed(State.SelectedCfg); WindUI:Notify({ Title = "Config", Content = nm and ("Yüklendi: " .. nm) or "Config bulunamadı!", Duration = 2 }) end })
TabSystem:Button({ Title = "Delete Selected Config", Callback = function() if deleteConfigNamed(State.SelectedCfg) then WindUI:Notify({ Title = "Config", Content = "Silindi!", Duration = 2 }) end end })

local function unloadHub()
	if Config.AutoSaveConfig then saveConfigNamed(State.SelectedCfg) end
	State.Running = false; restoreHitboxes(); updateTargetHighlight(nil)
	if State.FOVCircle then pcall(function() State.FOVCircle:Remove() end); State.FOVCircle = nil end
	for _, c in ipairs(State.Conns) do pcall(function() c:Disconnect() end) end; State.Conns = {}
	for _, th in ipairs(State.Threads) do if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end end; State.Threads = {}
	for m in pairs(State.ESPObjects) do removeESP(m) end
	pcall(function() Window:Destroy() end); if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub
TabSystem:Button({ Title = "Unload Hub", Callback = unloadHub })

-- HOOKS & LOOPS
if type(Drawing) == "table" and type(Drawing.new) == "function" then
	pcall(function()
		local c = Drawing.new("Circle"); c.Thickness = 1.5; c.NumSides = 48; c.Filled = false; c.Color = Color3.fromRGB(56, 189, 248); c.Visible = false
		State.FOVCircle = c
	end)
end

local function hookDamageDash(char)
	local hum = getHum(char); if not hum then return end; State.LastHealth = hum.Health
	addConn(hum.HealthChanged:Connect(function(newHp)
		if not State.Running then return end
		if State.LastHealth and newHp < State.LastHealth then State.LastDamageTime = tick(); State.KenUntil = tick() + 1.8; if Config.AutoSmartDash then doGameDash() end end
		State.LastHealth = newHp
	end))
end
if LP and LP.Character then hookDamageDash(LP.Character) end
if LP then addConn(LP.CharacterAdded:Connect(function(c) if State.Running then task.wait(0.2); hookDamageDash(c) end end)) end

setupSilentAimHook()
if Config.AutoLoadConfig and type(readfile) == "function" and type(isfile) == "function" and isfile(State.CfgLastFile) then
	local okL, last = pcall(readfile, State.CfgLastFile); if okL and type(last) == "string" then loadConfigNamed(last) end
end

local frames, lastTick = 0, os.clock()
addConn(RunService.RenderStepped:Connect(function()
	if not State.Running then return end
	if State.FOVCircle then
		local cam = Workspace.CurrentCamera
		if Config.ShowFOV and cam then
			State.FOVCircle.Visible = true; State.FOVCircle.Radius = Config.FOVRadius; State.FOVCircle.Position = cam.ViewportSize * 0.5
		else State.FOVCircle.Visible = false end
	end
	if Config.NoCamShake then
		local cam = Workspace.CurrentCamera
		if cam and cam.FieldOfView ~= 70 then cam.FieldOfView = 70 end
	end
	frames = frames + 1; local now = os.clock()
	if now - lastTick >= 1 then
		local fps = math.floor(frames / (now - lastTick) + 0.5); frames = 0; lastTick = now
		pcall(function() local dp = Stats.Network.ServerStatsItem["Data Ping"]; if dp then State.PingMs = math.floor(dp:GetValue() + 0.5) end end)
		if Config.AutoLagOptimizer and not Config.LagOptimization and fps > 0 and fps < 28 then
			State.LowFpsStreak = State.LowFpsStreak + 1
			if State.LowFpsStreak >= 3 then State.LowFpsStreak = 0; Config.LagOptimization = true; pcall(function() Controls.LagOptimization:Set(true) end); applyAdvancedLagOptimizer(true); WindUI:Notify({ Title = "Auto Lag", Content = "Düşük FPS (" .. fps .. ")! Lag Önleyici açıldı.", Duration = 3 }) end
		else State.LowFpsStreak = 0 end
	end
end))

addConn(RunService.Heartbeat:Connect(function()
	if not State.Running then return end
	local lc = LP and LP.Character; local hum = getHum(lc); if not lc or not hum or hum.Health <= 0 then return end
	if Config.AntiStun then
		pcall(function()
			if hum.PlatformStand then hum.PlatformStand = false end; if hum.Sit then hum.Sit = false end
			for _, o in ipairs(lc:GetDescendants()) do if o:IsA("BodyVelocity") or o:IsA("BodyAngularVelocity") or o:IsA("LinearVelocity") then o:Destroy() end end
			if hum.WalkSpeed < 16 then hum.WalkSpeed = 20 end
		end)
	end
	State.InSafeZone = isLocalPlayerInSafeZone(); State.InPvP = detectPvPState()
end))

spawnLoop(function()
	while State.Running do
		local lc = LP and LP.Character; local hum = getHum(lc)
		if lc and hum and hum.Health > 0 then
			if State.LastTargetModel and State.LastTargetModel.Parent and not isAlive(State.LastTargetModel) then
				State.Kills = State.Kills + 1; State.LastTargetModel = nil
				WindUI:Notify({ Title = "Kill!", Content = "Hedef elendi! Toplam: " .. State.Kills, Duration = 2 })
			end
			local targets = getNearbyTargets(); applyHitboxExpander(targets); local top = targets[1]
			if top then
				local target = top.model; State.CurrentTarget = target; State.LastTargetModel = target; State.TargetName = target.Name
				State.TargetDist = math.floor(top.dist * 10 + 0.5) / 10; State.TargetHP = math.floor(top.hum.Health + 0.5); State.TargetFrozen = top.frozen
				updateTargetHighlight(target)
				if Config.AutoFlashStepBehind or (Config.AutoPunishFrozen and top.frozen) then doFlashStepBehind(target) end
				if Config.AutoSmartDash and ((hum.Health / math.max(hum.MaxHealth, 1)) * 100 <= Config.DashHealthThreshold) then doGameDash() end
				if Config.AutoAttack or Config.KillAura then
					State.Status = (Config.AutoPunishFrozen and top.frozen) and "PUNISHING FROZEN!" or (Config.KillAura and "KILL AURA" or "ATTACKING")
					local multi = {}; if Config.KillAura then for i = 1, math.min(#targets, 6) do table.insert(multi, targets[i].model) end end; performFastAttack(target, multi)
				end
				if Config.AutoCombo and (tick() - State.LastSkill >= 0.35) then
					local tType = ComboTools[State.ComboToolIdx]; local kStr = ComboKeys[State.ComboKeyIdx]
					State.ComboKeyIdx = (State.ComboKeyIdx % #ComboKeys) + 1; if State.ComboKeyIdx == 1 then State.ComboToolIdx = (State.ComboToolIdx % #ComboTools) + 1 end
					if isSkillReady(kStr) and triggerBloxSkill(kStr, tType) then State.LastSkill = tick(); State.Status = "COMBO [" .. tType .. " " .. kStr .. "]" end
				elseif Config.AutoSkill and (tick() - State.LastSkill >= Config.SkillInterval) then
					local k = Config.SelectedSkillKey
					if Config.SkillMode == "Cycle All" then for _ = 1, #SkillKeys do local cand = SkillKeys[State.SkillIdx]; State.SkillIdx = (State.SkillIdx % #SkillKeys) + 1; if isSkillReady(cand) then k = cand; break end end end
					if isSkillReady(k) and triggerBloxSkill(k) then State.LastSkill = tick(); State.Status = "SKILL [" .. tostring(k) .. "]" end
				end
			else updateTargetHighlight(nil); State.CurrentTarget = nil; State.TargetName = "None"; State.TargetDist = 0; State.TargetHP = 0; State.TargetFrozen = false; State.Status = State.InSafeZone and "IN SAFE ZONE" or "STANDBY" end
		else applyHitboxExpander({}); updateTargetHighlight(nil); State.CurrentTarget = nil end
		task.wait(0.08)
	end
end)

spawnLoop(function() while State.Running do stepHakiRaceAndPvP(); task.wait(0.35) end end)
spawnLoop(function() while State.Running do if Config.PlayerESP or Config.EnemyESP then pcall(updateESP) end; task.wait(0.55) end end)
spawnLoop(function()
	while State.Running do
		task.wait(0.8); if not State.Running then break end
		local frz = State.TargetFrozen and " [FROZEN!]" or ""
		pcall(function() StatusPara:SetDesc(string.format("%s | PvP: %s | Kills: %d\nTarget: %s%s (%.1fm) | HP: %d | Ping: %dms", State.Status, State.InPvP and "ON" or "OFF", State.Kills, State.TargetName, frz, State.TargetDist, State.TargetHP, State.PingMs)) end)
		local c = LP and LP.Character; local buso = c and c:FindFirstChild("HasBuso") ~= nil
		local v4 = c and (c:FindFirstChild("RaceTransformed") ~= nil or c:GetAttribute("RaceTransformed") == true)
		pcall(function() HakiPara:SetDesc(string.format("Buso: %s | Ken: %s | V3: %s | V4: %s", buso and "ACTIVE" or "OFF", Config.SmartKenTrick and "SMART" or (Config.AutoInstinct and "ON" or "OFF"), Config.AutoRaceV3 and "AUTO" or "OFF", v4 and "TRANSFORMED" or (Config.AutoRaceV4 and "READY" or "OFF"))) end)
	end
end)
