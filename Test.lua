-- TEFECİ HUB • SHOGUNS REİGN (WindUI AAA • Precision Parry/Block • Smart Dash+Jump • Subtle Cam • Auto LagOpt)
local ContentProvider = game:GetService("ContentProvider")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer or (Players:GetPropertyChangedSignal("LocalPlayer"):Wait() and Players.LocalPlayer)
local PG = LP and (LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10))
local HUB_TAG = "_TefeciHub_SR_Full_Cleanup"

-- ============================================================================
-- EXECUTOR UYUMLULUK KATMANI
-- ============================================================================
local function safeCall(fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, res = pcall(fn, ...)
	return ok and res or nil
end

local function safeGetEnv()
	if type(getgenv) == "function" then
		local ok, e = pcall(getgenv)
		if ok and type(e) == "table" then return e end
	end
	return _G
end

local env = safeGetEnv()
if type(env[HUB_TAG]) == "function" then
	pcall(env[HUB_TAG])
end

local function ensureFn(name, fallback)
	if type(env[name]) ~= "function" then env[name] = fallback end
end

ensureFn("firesignal", function() end)
ensureFn("fireproximityprompt", function() end)
ensureFn("getconnections", function() return {} end)

local function safeUIParent()
	if type(gethui) == "function" then
		local h = safeCall(gethui)
		if h then return h end
	end
	local okC = pcall(function()
		local f = Instance.new("Folder")
		f.Name = "_TEFECI_UI_Check"
		f.Parent = CoreGui
		f:Destroy()
	end)
	return okC and CoreGui or PG
end

local function fetchUrl(url)
	local okHttp, resHttp = pcall(function() return game:HttpGet(url) end)
	if okHttp and type(resHttp) == "string" and #resHttp > 100 then return resHttp end
	local reqFn = (type(request) == "function" and request)
		or (type(http_request) == "function" and http_request)
		or (type(env.request) == "function" and env.request)
		or (syn and type(syn.request) == "function" and syn.request)
	if reqFn then
		local okR, r = pcall(reqFn, { Url = url, Method = "GET" })
		if okR and type(r) == "table" and type(r.Body) == "string" and #r.Body > 100 then return r.Body end
	end
	return nil
end

-- ============================================================================
-- WINDUI YÜKLEYİCİ (https://github.com/Footagesus/WindUI)
-- ============================================================================
local WINDUI_URLS = {
	"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
	"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
}

local WindUI = nil
for _, url in ipairs(WINDUI_URLS) do
	local src = fetchUrl(url)
	if src then
		local loader = loadstring(src)
		if type(loader) == "function" then
			local okRun, lib = pcall(loader)
			if okRun and type(lib) == "table" then
				WindUI = lib
				break
			end
		end
	end
end

if not WindUI then
	warn("[TEFECI HUB] WindUI yuklenemedi! Internet veya HttpGet erisimini kontrol edin.")
	return
end

-- ============================================================================
-- YAPILANDIRMA VE DURUM TABLOLARI
-- ============================================================================
local TargetConfig = {
	Window = {
		Title = "TEFECİ HUB • SHOGUNS REİGN",
		Author = "Tefeci Hub • Precision AI",
		Folder = "TefeciHub_SR",
		SweepIntervalSeconds = 300,
	},
	Config = {
		Folder = "TefeciHub_SR",
		LastFile = "TefeciHub_SR/_last.txt",
		DefaultProfile = "AutoSave",
	},
	Defaults = {
		DetectionRange = 26,
		MeleeRange = 11.5,
		BlockHoldDuration = 0.42,
		ParryLeadMs = 175,
		ParryCooldown = 0.12,
		DashCooldown = 1.05,
		JumpCooldown = 1.25,
		MinCombatEnergyPct = 25,
		CriticalPostureRatio = 0.78,
		RetreatHealthPercent = 30,
		AimSmoothness = 6,
		SkillInterval = 2.2,
		FishSellLimit = 5,
		EnergyResetPercent = 15,
		SkillMode = "Cycle All",
		ParryMode = "Instant",
		TargetPriority = "SmartCrowd",
		TargetMode = "NPC",
		FacingDotThreshold = 0.22,
		Theme = "Dark",
		MobileSafeMode = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled),
		Keys = { Parry = "F", Heavy = "R", Dash = "Q" },
	},
	SkillModes = { "Cycle All", "Single Selected" },
	ParryModes = { "Instant", "Timed" },
	TargetPriorities = { "SmartCrowd", "LowestHP", "ThreatFirst", "Closest" },
	TargetModes = { "NPC", "Player", "Both" },
	Themes = { "Dark", "Rose", "Emerald", "Amber", "Violet", "Light" },
	Paths = {
		EventsFolder = "Events", CombatCategory = "Combat", AbilityRemote = "Ability", CombatRemote = "CombatRemote",
		ActivitiesCategory = "Activities", FishingRemote = "Fishing", EconomyCategory = "Economy", ShopRemote = "Shop",
		CoreCategory = "Core", BuyRoleRemote = "BuyRole", PlayerCategory = "Player", ProgressionRemote = "ProgressionRemote",
		ShopMerchantName = "Takeshi",
		EntityContainers = { "NPCs", "Enemies", "Mobs", "Live", "Entities", "Characters", "Bandits" },
		WorldFolder = "World",
		WorldSubContainers = { "NPCs", "Enemies", "Mobs", "Spawns", "Bandits" },
		InteractablesFolder = "Interactables",
		FishPromptsFolder = "Fish",
		StatsFolder = "Stats", DataFolder = "Data", TargetTeam = "Townsfolk", TargetSubrole = "Fisher",
		AbilitiesGridPath = { "MainUI", "Settings", "Main", "Pages", "Controls", "Section_Abilities", "Grid" },
		FishingGuiPath = { "MainUI", "Fishing" },
		TouchGuiPath = { "TouchGui", "TouchControlFrame", "ContextActionButtons" },
	},
	Attributes = {
		Currency = "Currency", Energy = "Energy", MaxEnergy = "MaxEnergy", Subrole = "Subrole", Race = "Race",
		FishSpecies = "FishSpecies", Attacking = "Attacking", IsAttacking = "IsAttacking",
		Blocking = "Blocking", GuardBroken = "GuardBroken", Stunned = "Stunned",
	},
	CombatData = {
		HitTimes = {
			["133364227103803"] = 0.42, ["93897740729285"] = 0.37, ["134654042111095"] = 0.37, ["107345643701620"] = 0.62,
			["102031247326893"] = 0.20, ["87946059530474"] = 0.15, ["71453204498802"] = 0.433, ["101491333038425"] = 0.233,
			["16018393101"] = 0.28, ["16018395462"] = 0.28, ["16018398135"] = 0.28, ["16018399547"] = 0.35, ["16228989579"] = 0.45,
			["16269686658"] = 0.24, ["16269731907"] = 0.24, ["16269770760"] = 0.24, ["16275472923"] = 0.30, ["16269977344"] = 0.38,
		},
		FeintIds = { ["133215384098201"] = true, ["15643154148"] = true },
		BlkIds = { ["100959536518947"] = true, ["14552720519"] = true, ["16269903353"] = true },
		EqpIds = { ["113670357915433"] = true, ["16277103308"] = true, ["16277064094"] = true },
		IgnoreAnimIds = {
			["180435571"] = true, ["180435792"] = true, ["180436148"] = true, ["180436334"] = true,
			["125750702"] = true, ["180426354"] = true, ["913402848"] = true, ["913376220"] = true,
		},
		FishIdToName = {
			Iwashi = "Sardine", Funa = "Crucian Carp", Aji = "Horse Mackerel", Ayu = "Sweetfish",
			Saba = "Mackerel", Sanma = "Saury", Tai = "Sea Bream", Fugu = "Pufferfish",
			Katsuo = "Bonito", Unagi = "Eel", Koi = "Koi", Maguro = "Tuna", Fish = "Fish",
		},
		FishPrices = {
			Sardine = 2, ["Crucian Carp"] = 2, ["Horse Mackerel"] = 3, Sweetfish = 3,
			Mackerel = 4, Saury = 5, ["Sea Bream"] = 8, Pufferfish = 7, Bonito = 7, Eel = 12, Koi = 13, Tuna = 30, Fish = 4,
		},
		RodRanks = { ["Best Fishing Rod"] = 3, ["Better Fishing Rod"] = 2, ["Bad Fishing Rod"] = 1 },
		NonWeaponWords = { "fishing", "rod", "fish", "rice", "onigiri", "tea", "potion", "bandage", "scroll", "lantern", "coin", "ryo" },
		NonCombatAnimWords = { "idle", "walk", "run", "jump", "fall", "climb", "swim", "sit", "equip", "unequip", "block", "guard", "parry", "stun", "death", "die" },
		BanditWords = { "bandit", "haydut", "raider", "outlaw", "thug", "rogue", "ronin", "brigand" },
		CivilianWords = { "takeshi", "merchant", "shop", "vendor", "fisher", "townsfolk", "citizen", "villager", "guard_npc", "quest", "trainer", "blacksmith", "doctor" },
		NonSkillRowWords = { "block", "parry", "heavy", "dash", "light", "attack", "sprint", "run", "jump", "crouch", "interact", "shiftlock" },
		NormalSkillWords = { "heal", "buff", "sense", "aura", "dash", "step", "jump", "fish", "craft", "mount", "meditate", "walk", "run", "blink", "travel", "shop" },
	},
}

local function buildDefaultConfig()
	return {
		MobileSafeMode = TargetConfig.Defaults.MobileSafeMode,
		AutoSprint = false,
		SmartCombat = true,
		OnlyBanditOrArmed = true,
		LegitStealthMode = true,
		SilentBlock = true,
		AutoFaceTarget = true,
		OccasionalCamAssist = true,
		AimSmoothness = TargetConfig.Defaults.AimSmoothness,
		AutoRetreat = true,
		AutoSmartJump = true,
		RetreatHealthPercent = TargetConfig.Defaults.RetreatHealthPercent,
		AutoBlock = true,
		AutoParry = true,
		ParryMode = TargetConfig.Defaults.ParryMode,
		ParryLeadMs = TargetConfig.Defaults.ParryLeadMs,
		AutoHeavy = false,
		AutoLight = true,
		AutoEquipWeapon = false,
		AutoSmartDash = true,
		DashOnAttack = false,
		DashCooldown = TargetConfig.Defaults.DashCooldown,
		AutoSkill = false,
		OnlyCombatSkills = true,
		TargetPriority = TargetConfig.Defaults.TargetPriority,
		TargetMode = TargetConfig.Defaults.TargetMode,
		FacingFilter = true,
		AnimAutoLearn = true,
		AntiAFK = true,

		DetectionRange = TargetConfig.Defaults.DetectionRange,
		MeleeRange = TargetConfig.Defaults.MeleeRange,
		BlockHoldDuration = TargetConfig.Defaults.BlockHoldDuration,

		QuickSkillBar = true,
		SkillMode = TargetConfig.Defaults.SkillMode,
		SelectedSkillId = "Cycle All",
		SkillInterval = TargetConfig.Defaults.SkillInterval,
		BanditESP = false,
		LagOptimization = true,
		Disable3DRender = false,

		AutoFishFarm = false,
		AutoHoverFish = true,
		AutoUpgradeRod = true,
		FishSellLimit = TargetConfig.Defaults.FishSellLimit,
		EnergyResetPercent = TargetConfig.Defaults.EnergyResetPercent,

		Theme = TargetConfig.Defaults.Theme,
		AutoSave = true,
		AutoLoadLastConfig = true,
		Keys = {
			Parry = TargetConfig.Defaults.Keys.Parry,
			Heavy = TargetConfig.Defaults.Keys.Heavy,
			Dash = TargetConfig.Defaults.Keys.Dash,
		},
	}
end

local Config = buildDefaultConfig()

local ConfigSystem = {
	Memory = {},
	Presets = {},
	Selected = TargetConfig.Config.DefaultProfile,
	Status = "Ready",
	SaveNameInput = "",
	IsSyncingUI = false,
	AutoSaveToken = 0,
	UIControls = {},
	Dropdowns = {},
}

local State = {
	Running = true,
	IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled,
	InCombat = false,
	Sprinting = false,
	SprintSent = false,
	LastSprintToggle = 0,
	Blocking = false,
	BlockTarget = nil,
	BlkTok = 0,
	BlkUntil = 0,
	LastParry = 0,
	LastHeavy = 0,
	LastLight = 0,
	LastDash = 0,
	LastJump = 0,
	LastSkill = 0,
	LastRetreat = 0,
	RetreatUntil = 0,
	CounterUntil = 0,
	ComboCount = 0,
	NextLightAt = 0,
	NearbyEnemyCount = 0,
	LastCamNudge = 0,
	CamNudgeUntil = 0,
	SkillIdx = 1,
	LastRoleTry = 0,
	PingMs = 0,
	FPS = 60,
	CurrentRace = "Unknown",
	SweepCount = 0,
	NextSweepAt = os.clock() + TargetConfig.Window.SweepIntervalSeconds,
	TargetName = "None",
	TargetDist = 0,
	AIMode = "STANDBY",
	ActiveAimTarget = nil,
	ActiveAimRoot = nil,
	Status = "STANDBY",
	TouchBtns = { Block = nil, Heavy = nil, Dash = nil, Sprint = nil },
	ActiveCombatIds = {},
	SkillCooldowns = {},
	LearnedAnims = {},
	EnemyProfiles = setmetatable({}, { __mode = "k" }),
	ThreatUntil = setmetatable({}, { __mode = "k" }),
	ParriedUntil = setmetatable({}, { __mode = "k" }),
	TrackCooldowns = setmetatable({}, { __mode = "k" }),
	ScheduledHits = setmetatable({}, { __mode = "k" }),
	NPCs = {},
	NPCSet = setmetatable({}, { __mode = "k" }),
	NPCRefs = setmetatable({}, { __mode = "k" }),
	PendingModels = setmetatable({}, { __mode = "k" }),
	WatchedFolders = setmetatable({}, { __mode = "k" }),
	BanditCache = setmetatable({}, { __mode = "k" }),
	HookHums = setmetatable({}, { __mode = "k" }),
	HookChars = setmetatable({}, { __mode = "k" }),
	Conns = {},
	Threads = {},
	Window = nil,
	StatusPara = nil,
	FishPara = nil,
	LogPara = nil,
	LogLines = {},
	ESPObjects = setmetatable({}, { __mode = "k" }),
	QuickBarGui = nil,
	QuickBarFrame = nil,
	QuickBarHeader = nil,
	QuickBarButtons = {},
	QuickBarSignature = "",
	RefreshQuickBar = nil,
	FishCount = 0, BagValue = 0, CurrentRyo = 0, EnergyPct = 100, RoleLabel = "-", FishStatus = "Idle",
	Casting = false, Selling = false, Resetting = false, LastCast = 0, FishHoldBody = nil, SelectedFishPrompt = nil, LastRodBuy = 0,
}

local LagOpt = {
	Active = false,
	Conn = nil,
	DrainConn = nil,
	ScanToken = 0,
	OptimizedCount = 0,
	SavedOrig = false,
	Orig = {},
	Queue = {},
	QueueHead = 1,
	QueuedSet = setmetatable({}, { __mode = "k" }),
	BudgetPerFrame = 80,
}

local KeyMap = {
	R = Enum.KeyCode.R, F = Enum.KeyCode.F, Q = Enum.KeyCode.Q, E = Enum.KeyCode.E,
	Z = Enum.KeyCode.Z, X = Enum.KeyCode.X, C = Enum.KeyCode.C, V = Enum.KeyCode.V,
	["1"] = Enum.KeyCode.One, ["2"] = Enum.KeyCode.Two, ["3"] = Enum.KeyCode.Three, ["4"] = Enum.KeyCode.Four,
}

-- ============================================================================
-- YARDIMCI FONKSİYONLAR & AI PROFİL HAFIZASI
-- ============================================================================
local function getEnemyProfile(char)
	if not char then return nil end
	local prof = State.EnemyProfiles[char]
	if not prof then
		prof = {
			BlockCount = 0,
			FeintCount = 0,
			AttackCount = 0,
			ParriedByUs = 0,
			BlockedStreak = 0,
			LastActionAt = os.clock(),
		}
		State.EnemyProfiles[char] = prof
	end
	return prof
end

local function isMobileMode()
	return Config.MobileSafeMode or State.IsMobile
end

local function addConn(conn)
	if conn and State.Running then
		table.insert(State.Conns, conn)
	elseif conn then
		pcall(function() conn:Disconnect() end)
	end
	return conn
end

local function spawnLoop(fn)
	if not State.Running then return nil end
	local th = task.spawn(function() pcall(fn) end)
	table.insert(State.Threads, th)
	return th
end

local function setParagraphText(para, title, desc)
	if not para then return end
	if title and type(para.SetTitle) == "function" then pcall(para.SetTitle, para, title) end
	if desc then
		if type(para.SetDesc) == "function" then pcall(para.SetDesc, para, desc)
		elseif type(para.SetContent) == "function" then pcall(para.SetContent, para, desc) end
	end
end

local function setElementValue(ctrl, val)
	if not ctrl then return end
	if type(ctrl.Set) == "function" then
		pcall(ctrl.Set, ctrl, val)
	elseif type(ctrl.SetValue) == "function" then
		pcall(ctrl.SetValue, ctrl, val)
	elseif type(ctrl.Select) == "function" then
		pcall(ctrl.Select, ctrl, val)
	end
end

local function pushLog(line)
	if not State.Running then return end
	table.insert(State.LogLines, 1, string.format("[%s] %s", os.date("%H:%M:%S"), tostring(line or "")))
	if #State.LogLines > 7 then
		table.remove(State.LogLines, 8)
	end
	if State.LogPara then
		setParagraphText(State.LogPara, "Activity Log", table.concat(State.LogLines, "\n"))
	end
end

local function notifyUser(title, message, duration, icon)
	if not State.Running then return end
	pcall(function()
		WindUI:Notify({
			Title = tostring(title or "TEFECİ HUB"),
			Content = tostring(message or ""),
			Duration = duration or 2.5,
			Icon = icon or "bell",
		})
	end)
	pushLog(string.format("[%s] %s", tostring(title), tostring(message)))
end

local function resolvePath(root, pathList)
	local cur = root
	for i = 1, #pathList do
		if not cur then return nil end
		cur = cur:FindFirstChild(pathList[i])
	end
	return cur
end

local function extId(s)
	return type(s) == "string" and (string.match(s, "%d+") or "") or ""
end

local function hasAny(s, words)
	if type(s) ~= "string" or s == "" then return false end
	local lower = string.lower(s)
	for i = 1, #words do
		if string.find(lower, words[i], 1, true) then return true end
	end
	return false
end

local function getRemote(cat, nm)
	local ev = ReplicatedStorage:FindFirstChild(TargetConfig.Paths.EventsFolder)
	local fld = ev and ev:FindFirstChild(cat)
	return fld and fld:FindFirstChild(nm) or nil
end

local AbilityRemote = getRemote(TargetConfig.Paths.CombatCategory, TargetConfig.Paths.AbilityRemote)
local CombatRemote = getRemote(TargetConfig.Paths.CombatCategory, TargetConfig.Paths.CombatRemote)
local FishRemote = getRemote(TargetConfig.Paths.ActivitiesCategory, TargetConfig.Paths.FishingRemote)
local ShopRemote = getRemote(TargetConfig.Paths.EconomyCategory, TargetConfig.Paths.ShopRemote)
local BuyRoleRemote = getRemote(TargetConfig.Paths.CoreCategory, TargetConfig.Paths.BuyRoleRemote)
local ProgressionRemote = getRemote(TargetConfig.Paths.PlayerCategory, TargetConfig.Paths.ProgressionRemote)

local cachedPingLead, nextPingSampleAt = 0, 0
local function getPingLead()
	local now = os.clock()
	if now >= nextPingSampleAt then
		local ms = 0
		pcall(function()
			local dp = Stats.Network.ServerStatsItem["Data Ping"]
			if dp then ms = dp:GetValue() end
		end)
		ms = math.clamp(type(ms) == "number" and ms or 0, 0, 600)
		State.PingMs = math.floor(ms + 0.5)
		cachedPingLead = (ms / 1000) * 1.05
		nextPingSampleAt = now + 1.5
	end
	return cachedPingLead
end

-- ============================================================================
-- GERÇEK LAG ÖNLEYİCİ (BÜTÇELİ KUYRUK + TERRAIN + LIGHTING + 3D RENDER)
-- ============================================================================
local function enqueueLagOpt(inst)
	if not inst or LagOpt.QueuedSet[inst] then return end
	LagOpt.QueuedSet[inst] = true
	LagOpt.Queue[#LagOpt.Queue + 1] = inst
end

local function clearLagQueue()
	table.clear(LagOpt.Queue)
	LagOpt.QueueHead = 1
	table.clear(LagOpt.QueuedSet)
end

local function optimizeInstance(inst)
	if not inst or not inst.Parent then return end
	local cls = inst.ClassName
	if cls == "ParticleEmitter" or cls == "Trail" or cls == "Beam" or cls == "Smoke" or cls == "Fire" or cls == "Sparkles" then
		inst.Enabled = false
		if cls == "ParticleEmitter" or cls == "Trail" then
			local clearFn = inst.Clear
			if clearFn then pcall(clearFn, inst) end
		end
		LagOpt.OptimizedCount += 1
	elseif cls == "PointLight" or cls == "SpotLight" or cls == "SurfaceLight" then
		inst.Enabled = false
		LagOpt.OptimizedCount += 1
	elseif cls == "Explosion" then
		inst.Visible = false
	elseif inst:IsA("BasePart") and cls ~= "Terrain" then
		inst.CastShadow = false
		inst.Reflectance = 0
		if inst.Material ~= Enum.Material.SmoothPlastic then
			inst.Material = Enum.Material.SmoothPlastic
		end
		LagOpt.OptimizedCount += 1
	elseif cls == "Decal" or cls == "Texture" then
		inst.Transparency = 1
		LagOpt.OptimizedCount += 1
	elseif cls == "SpecialMesh" then
		inst.TextureId = ""
	end
end

local function startLagQueueDrain()
	if LagOpt.DrainConn then return end
	LagOpt.DrainConn = addConn(RunService.Heartbeat:Connect(function()
		if not State.Running or not LagOpt.Active then return end
		local head = LagOpt.QueueHead
		local tail = #LagOpt.Queue
		if head > tail then
			clearLagQueue()
			return
		end
		local processed = 0
		local budget = LagOpt.BudgetPerFrame
		while head <= tail and processed < budget do
			local inst = LagOpt.Queue[head]
			LagOpt.Queue[head] = nil
			head += 1
			processed += 1
			if inst then
				LagOpt.QueuedSet[inst] = nil
				if inst.Parent then
					pcall(optimizeInstance, inst)
				end
			end
		end
		LagOpt.QueueHead = head
		if head > tail then
			clearLagQueue()
		end
	end))
end

local function applyDeepLagOptimization(enabled)
	LagOpt.ScanToken += 1
	local myToken = LagOpt.ScanToken

	if LagOpt.Conn then
		pcall(function() LagOpt.Conn:Disconnect() end)
		LagOpt.Conn = nil
	end
	if LagOpt.DrainConn then
		pcall(function() LagOpt.DrainConn:Disconnect() end)
		LagOpt.DrainConn = nil
	end
	clearLagQueue()

	LagOpt.Active = enabled == true

	if not LagOpt.SavedOrig then
		LagOpt.SavedOrig = true
		pcall(function()
			LagOpt.Orig.GlobalShadows = Lighting.GlobalShadows
			LagOpt.Orig.FogEnd = Lighting.FogEnd
			LagOpt.Orig.QualityLevel = settings().Rendering.QualityLevel
			local ter = Workspace:FindFirstChildOfClass("Terrain")
			if ter then
				LagOpt.Orig.WaterWaveSize = ter.WaterWaveSize
				LagOpt.Orig.WaterWaveSpeed = ter.WaterWaveSpeed
				LagOpt.Orig.WaterReflectance = ter.WaterReflectance
				LagOpt.Orig.WaterTransparency = ter.WaterTransparency
			end
		end)
	end

	if not enabled then
		pcall(function()
			if LagOpt.Orig.GlobalShadows ~= nil then Lighting.GlobalShadows = LagOpt.Orig.GlobalShadows end
			if LagOpt.Orig.FogEnd ~= nil then Lighting.FogEnd = LagOpt.Orig.FogEnd end
			if LagOpt.Orig.QualityLevel ~= nil then settings().Rendering.QualityLevel = LagOpt.Orig.QualityLevel end
			local ter = Workspace:FindFirstChildOfClass("Terrain")
			if ter then
				ter.WaterWaveSize = LagOpt.Orig.WaterWaveSize or 0.15
				ter.WaterWaveSpeed = LagOpt.Orig.WaterWaveSpeed or 10
				ter.WaterReflectance = LagOpt.Orig.WaterReflectance or 1
				ter.WaterTransparency = LagOpt.Orig.WaterTransparency or 0.3
				if type(sethiddenproperty) == "function" then pcall(sethiddenproperty, ter, "Decoration", true) end
			end
		end)
		pushLog("Lag Önleyici kapatıldı")
		return
	end

	LagOpt.OptimizedCount = 0

	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 9e9
		for _, eff in ipairs(Lighting:GetChildren()) do
			if eff:IsA("PostEffect") or eff:IsA("Atmosphere") or eff:IsA("Clouds") then
				pcall(function() eff.Enabled = false end)
			end
		end
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		local ter = Workspace:FindFirstChildOfClass("Terrain")
		if ter then
			ter.WaterWaveSize = 0
			ter.WaterWaveSpeed = 0
			ter.WaterReflectance = 0
			ter.WaterTransparency = 0
			if type(sethiddenproperty) == "function" then pcall(sethiddenproperty, ter, "Decoration", false) end
		end
	end)

	startLagQueueDrain()

	task.spawn(function()
		local descendants = Workspace:GetDescendants()
		for i = 1, #descendants do
			if not State.Running or not Config.LagOptimization or LagOpt.ScanToken ~= myToken then return end
			enqueueLagOpt(descendants[i])
			if i % 250 == 0 then task.wait() end
		end
		if State.Running and Config.LagOptimization and LagOpt.ScanToken == myToken then
			pushLog(string.format("Lag Önleyici kuyruğu hazır (%d nesne)", #descendants))
		end
	end)

	LagOpt.Conn = addConn(Workspace.DescendantAdded:Connect(function(desc)
		if State.Running and Config.LagOptimization then
			enqueueLagOpt(desc)
		end
	end))
end

-- ============================================================================
-- PRECISION PARRY/BLOCK + SMART DASH & JUMP + OCCASIONAL SUBTLE CAMERA
-- ============================================================================
local function invokeSig(sig)
	if not sig then return false end
	if type(firesignal) == "function" and pcall(function() firesignal(sig) end) then return true end
	if type(getconnections) == "function" then
		local ok, cs = pcall(function() return getconnections(sig) end)
		if ok and type(cs) == "table" then
			for i = 1, #cs do
				local c = cs[i]
				if c and pcall(function()
					if type(c.Fire) == "function" then c:Fire()
					elseif type(c.Function) == "function" then c.Function() end
				end) then return true end
			end
		end
	end
	return false
end

local function refreshTouchButtons()
	local cab = resolvePath(PG, TargetConfig.Paths.TouchGuiPath)
	if cab then
		State.TouchBtns.Block = cab:FindFirstChild("WeaponBlockButton")
		State.TouchBtns.Heavy = cab:FindFirstChild("WeaponHeavyButton")
		State.TouchBtns.Dash = cab:FindFirstChild("WeaponDashButton")
		State.TouchBtns.Sprint = cab:FindFirstChild("SprintButton") or cab:FindFirstChild("RunButton") or cab:FindFirstChild("WeaponSprintButton")
	end
end

local function touchCasButton(btn, isDown, slot)
	if not btn or not btn.Parent then refreshTouchButtons(); return false end
	local triggered = false
	if isDown then
		triggered = invokeSig(btn.Activated) or invokeSig(btn.MouseButton1Down) or invokeSig(btn.MouseButton1Click)
	else
		triggered = invokeSig(btn.MouseButton1Up) or triggered
	end
	if btn.Visible and btn.AbsoluteSize.X > 1 and btn.AbsoluteSize.Y > 1 then
		local inset = GuiService:GetGuiInset()
		local cx = btn.AbsolutePosition.X + (btn.AbsoluteSize.X * 0.5)
		local cy = btn.AbsolutePosition.Y + (btn.AbsoluteSize.Y * 0.5) + inset.Y
		if pcall(function() VIM:SendTouchEvent(slot or 89, isDown and 0 or 2, cx, cy) end) then triggered = true end
	end
	return triggered
end

local function pressKeyCode(kc, holdTime)
	if not kc or not State.Running or isMobileMode() then return false end
	return pcall(function()
		VIM:SendKeyEvent(true, kc, false, game)
		if holdTime and holdTime > 0 then
			task.delay(holdTime, function()
				if State.Running and not isMobileMode() then
					pcall(function() VIM:SendKeyEvent(false, kc, false, game) end)
				end
			end)
		end
	end)
end

local function setSprintState(wantSprint)
	local now = os.clock()
	if wantSprint then
		if State.Sprinting and State.SprintSent then return end
		if (now - State.LastSprintToggle) < 0.85 then return end
		State.Sprinting = true
		State.SprintSent = true
		State.LastSprintToggle = now
		if CombatRemote and CombatRemote.Parent then
			pcall(function() CombatRemote:FireServer("Sprint", true) end)
		end
		if not State.TouchBtns.Sprint then refreshTouchButtons() end
		if State.TouchBtns.Sprint then
			touchCasButton(State.TouchBtns.Sprint, true, 94)
		end
		if not isMobileMode() then
			pcall(function() VIM:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game) end)
		end
	else
		if not State.Sprinting and not State.SprintSent then return end
		State.Sprinting = false
		State.SprintSent = false
		State.LastSprintToggle = now
		if CombatRemote and CombatRemote.Parent then
			pcall(function() CombatRemote:FireServer("Sprint", false) end)
		end
		if State.TouchBtns.Sprint then
			touchCasButton(State.TouchBtns.Sprint, false, 94)
		end
		if not isMobileMode() then
			pcall(function() VIM:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game) end)
		end
	end
end

local function sendRemoteBlock(stateBool)
	if not CombatRemote or not CombatRemote.Parent then
		CombatRemote = getRemote(TargetConfig.Paths.CombatCategory, TargetConfig.Paths.CombatRemote)
	end
	if not CombatRemote then return false end
	local ok = pcall(function()
		if CombatRemote:IsA("RemoteFunction") then
			CombatRemote:InvokeServer("Block", stateBool)
		else
			CombatRemote:FireServer("Block", stateBool)
		end
	end)
	return ok
end

local function releaseBlock(targetChar)
	if not State.Blocking then
		if targetChar == nil or State.BlockTarget == targetChar then State.BlockTarget = nil end
		return
	end
	if targetChar and State.BlockTarget and State.BlockTarget ~= targetChar then return end
	State.BlkTok += 1
	sendRemoteBlock(false)
	if not Config.SilentBlock then
		if not State.TouchBtns.Block then refreshTouchButtons() end
		if State.TouchBtns.Block then touchCasButton(State.TouchBtns.Block, false, 89) end
		if not isMobileMode() then
			local blkKey = KeyMap[string.upper(Config.Keys.Parry or "F")]
			if blkKey then pcall(function() VIM:SendKeyEvent(false, blkKey, false, game) end) end
		end
	end
	State.Blocking = false
	State.BlockTarget = nil
	State.BlkUntil = 0
end

local function hasCharacterWeapon(char)
	if not char or not char.Parent then return nil end
	local children = char:GetChildren()
	for i = 1, #children do
		local ch = children[i]
		if ch:IsA("Tool") and not hasAny(ch.Name, TargetConfig.CombatData.NonWeaponWords) then
			return ch
		end
	end
	for i = 1, #children do
		local ch = children[i]
		if (ch:IsA("Model") or ch:IsA("Accessory")) and not hasAny(ch.Name, TargetConfig.CombatData.NonWeaponWords) then
			local lower = string.lower(ch.Name)
			if string.find(lower, "sword", 1, true) or string.find(lower, "katana", 1, true)
				or string.find(lower, "blade", 1, true) or string.find(lower, "spear", 1, true)
				or string.find(lower, "weapon", 1, true) or string.find(lower, "club", 1, true) then
				return ch
			end
		end
	end
	return nil
end

local function isBanditModel(model)
	if not model or not model:IsA("Model") then return false end
	local refs = State.NPCRefs[model]
	local hum = (refs and refs.Hum) or model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	local cached = State.BanditCache[model]
	if cached ~= nil then return cached end
	if hasAny(model.Name, TargetConfig.CombatData.CivilianWords) or hasAny(hum.DisplayName, TargetConfig.CombatData.CivilianWords) then
		State.BanditCache[model] = false
		return false
	end
	local res = model:GetAttribute("IsBandit") == true
		or model:GetAttribute("NPCType") == "Bandit"
		or model:GetAttribute("Hostile") == true
		or hasAny(model.Name, TargetConfig.CombatData.BanditWords)
		or hasAny(hum.DisplayName, TargetConfig.CombatData.BanditWords)
	State.BanditCache[model] = res
	return res
end

local function isValidCombatTarget(char)
	if not char or char == LP.Character or not char.Parent then return false end
	local isPlr = Players:GetPlayerFromCharacter(char) ~= nil
	local mode = Config.TargetMode
	if mode == "Player" and not isPlr then return false end
	if mode == "NPC" and isPlr then return false end

	if isPlr then
		if Config.OnlyBanditOrArmed and not hasCharacterWeapon(char) then
			return false
		end
		return true
	end

	local refs = State.NPCRefs[char]
	local hum = (refs and refs.Hum) or char:FindFirstChildOfClass("Humanoid")
	if hasAny(char.Name, TargetConfig.CombatData.CivilianWords) or (hum and hasAny(hum.DisplayName, TargetConfig.CombatData.CivilianWords)) then
		return false
	end

	if Config.OnlyBanditOrArmed then
		local bandit = isBanditModel(char)
		local armed = hasCharacterWeapon(char) ~= nil
		if not bandit and not armed then
			return false
		end
	end
	return true
end

local function getHeldWeapon(autoEquip)
	local c = LP.Character
	if not c then return nil end
	local equipped = hasCharacterWeapon(c)
	if equipped then return equipped end
	if autoEquip then
		local bp = LP:FindFirstChildOfClass("Backpack")
		local hum = c:FindFirstChildOfClass("Humanoid")
		if bp and hum then
			for _, ch in ipairs(bp:GetChildren()) do
				if ch:IsA("Tool") and not hasAny(ch.Name, TargetConfig.CombatData.NonWeaponWords) then
					pcall(function() hum:EquipTool(ch) end)
					return ch
				end
			end
		end
	end
	return nil
end

local function isSelfStunned(char)
	if not char then return false end
	if char:GetAttribute(TargetConfig.Attributes.Stunned) == true then return true end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum and hum.PlatformStand or false
end

local function getEnergyPct()
	local st = LP.Character and LP.Character:FindFirstChild(TargetConfig.Paths.StatsFolder)
	if not st then return nil end
	local e, me = st:GetAttribute(TargetConfig.Attributes.Energy), st:GetAttribute(TargetConfig.Attributes.MaxEnergy)
	if type(e) ~= "number" or type(me) ~= "number" or me <= 0 then return nil end
	local p = math.floor(math.clamp((e / me) * 100, 0, 100) + 0.5)
	State.EnergyPct = p
	return p
end

local function getOwnHealthPct(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.MaxHealth <= 0 then return 100 end
	return math.floor(math.clamp((hum.Health / hum.MaxHealth) * 100, 0, 100) + 0.5)
end

local function hasEnoughCombatEnergy(minPct)
	local energy = getEnergyPct()
	if energy == nil then return true end
	return energy >= (minPct or TargetConfig.Defaults.MinCombatEnergyPct)
end

local function stepSmartSprint()
	if not State.Running or not Config.AutoSprint then
		if State.Sprinting or State.SprintSent then setSprintState(false) end
		return
	end
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or State.Blocking or isSelfStunned(char) then
		if State.Sprinting or State.SprintSent then setSprintState(false) end
		return
	end
	if not hasEnoughCombatEnergy(TargetConfig.Defaults.MinCombatEnergyPct) then
		if State.Sprinting or State.SprintSent then setSprintState(false) end
		return
	end
	local moving = hum.MoveDirection.Magnitude > 0.05
	if moving then
		setSprintState(true)
	else
		setSprintState(false)
	end
end

-- Arada yumuşak kamera + gövde hizalama (kilitlenme/titreme yok)
local function stepSubtleAimAndCam(dt)
	if not State.Running or not State.InCombat then return end
	if not Config.AutoFaceTarget and not Config.OccasionalCamAssist then return end
	local enemyChar = State.ActiveAimTarget
	local enemyRoot = State.ActiveAimRoot
	if not enemyChar or not enemyChar.Parent or not enemyRoot or not enemyRoot.Parent then return end
	if not isValidCombatTarget(enemyChar) then return end

	local lc = LP.Character
	if not lc or isSelfStunned(lc) then return end
	local ownRoot = lc:FindFirstChild("HumanoidRootPart") or lc:FindFirstChild("Torso") or lc.PrimaryPart
	local hum = lc:FindFirstChildOfClass("Humanoid")
	if not ownRoot or not hum or hum.Health <= 0 then return end

	local toEnemy = enemyRoot.Position - ownRoot.Position
	local dist = toEnemy.Magnitude
	if dist < 0.8 or dist > Config.DetectionRange then return end

	local shiftLock = (UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter) or (hum.AutoRotate == false)
	local smooth = math.clamp(tonumber(Config.AimSmoothness) or 6, 2, 14)
	local alpha = math.min(1 - math.exp(-smooth * math.clamp(dt, 0.001, 0.05)), 0.15)

	-- 1) Arada yumuşak kamera düzeltmesi (sadece hedef görüş açısından > 22 derece kaydığında)
	if Config.OccasionalCamAssist and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		local cam = Workspace.CurrentCamera
		if cam then
			local now = os.clock()
			local camPos = cam.CFrame.Position
			local flatDelta = Vector3.new(enemyRoot.Position.X - camPos.X, 0, enemyRoot.Position.Z - camPos.Z)
			if flatDelta.Magnitude > 0.25 then
				local desiredYaw = math.atan2(-flatDelta.X, -flatDelta.Z)
				local pitch, curYaw, curRoll = cam.CFrame:ToEulerAnglesYXZ()
				local diff = (desiredYaw - curYaw + math.pi) % (2 * math.pi) - math.pi
				local absDiff = math.abs(diff)

				if absDiff > 0.38 and (now - State.LastCamNudge) >= 0.85 then
					State.LastCamNudge = now
					State.CamNudgeUntil = now + 0.28
				end

				if now < State.CamNudgeUntil and absDiff > 0.06 then
					local nextYaw = curYaw + diff * math.min(alpha * 0.85, 0.16)
					cam.CFrame = CFrame.new(camPos) * CFrame.fromEulerAnglesYXZ(pitch, nextYaw, curRoll)
				end
			end
		end
	end

	-- 2) ShiftLock kapalıyken hafif gövde hizalama
	if Config.AutoFaceTarget and not shiftLock and dist <= (Config.MeleeRange + 2) then
		local flatTarget = Vector3.new(enemyRoot.Position.X, ownRoot.Position.Y, enemyRoot.Position.Z)
		if (flatTarget - ownRoot.Position).Magnitude > 0.25 then
			local goalCF = CFrame.lookAt(ownRoot.Position, flatTarget)
			ownRoot.CFrame = ownRoot.CFrame:Lerp(goalCF, alpha)
		end
	end
end

local function isEnemyBlockingState(char)
	if not char then return false end
	local blk = char:GetAttribute(TargetConfig.Attributes.Blocking)
	if blk == true or (type(blk) == "number" and blk > 0) then return true end
	local refs = State.NPCRefs[char]
	local hum = (refs and refs.Hum) or char:FindFirstChildOfClass("Humanoid")
	if hum then
		for _, trk in ipairs(hum:GetPlayingAnimationTracks()) do
			if trk.IsPlaying and trk.Animation then
				local aid = extId(trk.Animation.AnimationId)
				if TargetConfig.CombatData.BlkIds[aid] then return true end
				local nm = string.lower((trk.Animation.Name or "") .. " " .. (trk.Name or ""))
				if string.find(nm, "block", 1, true) or string.find(nm, "guard", 1, true) then
					return true
				end
			end
		end
	end
	return false
end

local function isEnemyVulnerable(char)
	if not char then return false end
	if char:GetAttribute(TargetConfig.Attributes.GuardBroken) == true then return true end
	if char:GetAttribute(TargetConfig.Attributes.Stunned) == true then return true end
	local refs = State.NPCRefs[char]
	local hum = (refs and refs.Hum) or char:FindFirstChildOfClass("Humanoid")
	if hum and hum.PlatformStand then return true end
	return false
end

local function doSmartJump(reasonTag)
	if not Config.AutoSmartJump or not State.Running then return false end
	local now = os.clock()
	if (now - State.LastJump) < TargetConfig.Defaults.JumpCooldown then return false end
	local lc = LP.Character
	local hum = lc and lc:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or isSelfStunned(lc) then return false end
	local st = hum:GetState()
	if st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping then return false end

	hum.Jump = true
	if not isMobileMode() then
		pressKeyCode(Enum.KeyCode.Space, 0.05)
	end
	State.LastJump = now
	if reasonTag then State.Status = reasonTag end
	return true
end

local function doBlock(dur, targetChar)
	if not State.Running or isSelfStunned(LP.Character) then return false end
	if not hasCharacterWeapon(LP.Character) then
		releaseBlock()
		return false
	end
	if targetChar and not isValidCombatTarget(targetChar) then
		return false
	end

	setSprintState(false)
	local hold = math.clamp(tonumber(dur) or Config.BlockHoldDuration or 0.42, 0.22, 0.90)
	local now = os.clock()
	if State.Blocking then
		if targetChar then State.BlockTarget = targetChar end
		State.BlkUntil = math.max(State.BlkUntil, now + hold)
		sendRemoteBlock(true)
		State.Status = Config.SilentBlock and "SILENT BLOCK" or "BLOCKING"
		return true
	end

	State.Blocking = true
	State.BlockTarget = targetChar
	State.BlkTok += 1
	State.BlkUntil = now + hold
	local tok = State.BlkTok
	State.Status = Config.SilentBlock and "SILENT BLOCK" or "BLOCKING"

	local ok = sendRemoteBlock(true)
	if not Config.SilentBlock then
		if not State.TouchBtns.Block then refreshTouchButtons() end
		if State.TouchBtns.Block and touchCasButton(State.TouchBtns.Block, true, 89) then ok = true end
		if not isMobileMode() then
			local blkKey = KeyMap[string.upper(Config.Keys.Parry or "F")]
			if blkKey and pcall(function() VIM:SendKeyEvent(true, blkKey, false, game) end) then ok = true end
		end
	end

	if not ok then
		State.Blocking = false
		State.BlockTarget = nil
		return false
	end

	task.delay(hold, function()
		if not State.Running or State.BlkTok ~= tok or not State.Blocking then return end
		if os.clock() >= (State.BlkUntil - 0.02) then
			releaseBlock(targetChar)
		end
	end)
	return true
end

local function doParry(targetChar, holdOverride)
	local now = os.clock()
	local cd = Config.LegitStealthMode and 0.16 or TargetConfig.Defaults.ParryCooldown
	if now - State.LastParry < cd then return false end
	if isSelfStunned(LP.Character) then return false end
	if not hasCharacterWeapon(LP.Character) then return false end
	if targetChar and not isValidCombatTarget(targetChar) then return false end
	if targetChar and State.ParriedUntil[targetChar] and now < State.ParriedUntil[targetChar] then return false end

	if State.Blocking and not Config.SilentBlock then
		releaseBlock()
		task.wait(0.015)
		if not State.Running then return false end
	end

	local hold = math.clamp(tonumber(holdOverride) or Config.BlockHoldDuration or 0.34, 0.22, 0.55)
	if doBlock(hold, targetChar) then
		State.LastParry = os.clock()
		State.CounterUntil = State.LastParry + 0.65
		State.ComboCount = 0
		if targetChar then
			State.ParriedUntil[targetChar] = State.LastParry + 0.20
			local prof = getEnemyProfile(targetChar)
			if prof then prof.ParriedByUs += 1 end
		end
		State.Status = Config.SilentBlock and "SILENT PARRY!" or "PARRY!"
		return true
	end
	return false
end

local function doSmartDash(isManual, reasonTag, isEvade)
	local now = os.clock()
	local cd = math.clamp(tonumber(Config.DashCooldown) or 1.05, 0.40, 3.0)
	if not State.Running then return false end

	if not isManual and (now - State.LastDash) < cd then
		-- Dash cooldown'daysa ve acil kaçış gerekiyorsa Smart Jump ile destekle
		if isEvade and Config.AutoSmartJump then
			return doSmartJump("EVADE JUMP")
		end
		return false
	end

	if not isManual then
		if isSelfStunned(LP.Character) then return false end
		if not hasCharacterWeapon(LP.Character) then return false end

		local guardBroken = LP.Character and LP.Character:GetAttribute(TargetConfig.Attributes.GuardBroken) == true
		if not guardBroken and not isEvade and not hasEnoughCombatEnergy(TargetConfig.Defaults.MinCombatEnergyPct) then
			return false
		end
	end

	releaseBlock()
	if not State.TouchBtns.Dash then refreshTouchButtons() end
	local sent = false
	if CombatRemote and pcall(function() CombatRemote:FireServer("Dash") end) then sent = true end
	if State.TouchBtns.Dash and touchCasButton(State.TouchBtns.Dash, true, 93) then
		task.delay(0.05, function() if State.Running and State.TouchBtns.Dash then touchCasButton(State.TouchBtns.Dash, false, 93) end end)
		sent = true
	end
	if not isMobileMode() then
		local dk = KeyMap[string.upper(Config.Keys.Dash or "Q")]
		if dk and pressKeyCode(dk, 0.05) then sent = true end
	end
	if sent then
		State.LastDash = now
		State.Status = reasonTag or "DASH"
		-- Kalabalıkta veya kaçış dash'inde kısa hop/jump ile takip eden vuruşlardan sıyrıl
		if isEvade and Config.AutoSmartJump and State.NearbyEnemyCount >= 2 then
			task.delay(0.06, function()
				if State.Running then doSmartJump("DASH+JUMP") end
			end)
		end
	end
	return sent
end

local function performDashRetreat(reasonTag)
	if not Config.AutoRetreat then return false end
	local now = os.clock()
	if (now - State.LastRetreat) < 1.15 then return false end
	local ok = doSmartDash(false, reasonTag or "DASH EVADE", true)
	if ok then
		State.LastRetreat = now
		State.RetreatUntil = now + 0.42
	end
	return ok
end

local function doHeavy()
	local now = os.clock()
	if not State.Running or State.Blocking or isSelfStunned(LP.Character) or (now - State.LastHeavy) < 0.62 then return false end
	if not hasCharacterWeapon(LP.Character) then return false end
	if not State.TouchBtns.Heavy then refreshTouchButtons() end
	local sent = false
	if CombatRemote and pcall(function() CombatRemote:FireServer("Heavy") end) then sent = true end
	if State.TouchBtns.Heavy and touchCasButton(State.TouchBtns.Heavy, true, 91) then
		task.delay(0.05, function() if State.Running and State.TouchBtns.Heavy then touchCasButton(State.TouchBtns.Heavy, false, 91) end end)
		sent = true
	end
	if not isMobileMode() then
		local hk = KeyMap[string.upper(Config.Keys.Heavy or "R")]
		if hk and pressKeyCode(hk, 0.05) then sent = true end
	end
	if sent then
		State.LastHeavy = now
		State.ComboCount = 0
		State.Status = "CRIT/HEAVY"
	end
	return sent
end

local function doLight()
	local now = os.clock()
	if not State.Running or State.Blocking or isSelfStunned(LP.Character) or now < State.NextLightAt or (now - State.LastLight) < 0.24 then return false end
	if not hasCharacterWeapon(LP.Character) then return false end
	local sent = false
	if CombatRemote and pcall(function() CombatRemote:FireServer("Light") end) then sent = true end
	if not isMobileMode() then
		pcall(function()
			VIM:SendMouseButtonEvent(0, 0, 0, true, game, 1)
			task.delay(0.04, function()
				if State.Running then pcall(function() VIM:SendMouseButtonEvent(0, 0, 0, false, game, 1) end) end
			end)
		end)
		sent = true
	end
	if sent then
		State.LastLight = now
		State.ComboCount += 1
		local humanDelay = Config.LegitStealthMode and (0.24 + ((State.ComboCount * 37) % 8) * 0.01) or 0.21
		State.NextLightAt = now + humanDelay
		State.Status = "M1 x" .. State.ComboCount
	end
	return sent
end

local function getRoot(c)
	local refs = c and State.NPCRefs[c]
	if refs and refs.Root and refs.Root.Parent == c then return refs.Root end
	return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c.PrimaryPart) or nil
end

local function isAlive(c)
	local refs = c and State.NPCRefs[c]
	local h = (refs and refs.Hum and refs.Hum.Parent == c and refs.Hum) or (c and c:FindFirstChildOfClass("Humanoid"))
	return h ~= nil and h.Health > 0
end

local function getGuardRange()
	local melee = tonumber(Config.MeleeRange) or 11.5
	local det = tonumber(Config.DetectionRange) or 26
	return math.min(det, melee + 4.0)
end

local function isWithinRangeFast(ownPos, enemyPos, range)
	if math.abs(enemyPos.X - ownPos.X) > range then return false, 0 end
	if math.abs(enemyPos.Z - ownPos.Z) > range then return false, 0 end
	if math.abs(enemyPos.Y - ownPos.Y) > (range + 8) then return false, 0 end
	local d = (enemyPos - ownPos).Magnitude
	return d <= range, d
end

local function isEnemyFacingMe(ownRoot, enemyRoot, dist)
	if not Config.FacingFilter or not ownRoot or not enemyRoot then return true end
	if dist and dist <= ((tonumber(Config.MeleeRange) or 11.5) + 2.0) then
		return true
	end
	local toMe = ownRoot.Position - enemyRoot.Position
	local flatToMe = Vector3.new(toMe.X, 0, toMe.Z)
	local flatLook = Vector3.new(enemyRoot.CFrame.LookVector.X, 0, enemyRoot.CFrame.LookVector.Z)
	if flatToMe.Magnitude < 0.01 or flatLook.Magnitude < 0.01 then return true end
	local dot = flatLook.Unit:Dot(flatToMe.Unit)
	return dot >= TargetConfig.Defaults.FacingDotThreshold
end

local function isEnemyAttackingState(char)
	if not char then return false end
	local threat = State.ThreatUntil[char]
	if type(threat) == "number" and os.clock() < threat then return true end
	if char:GetAttribute(TargetConfig.Attributes.Attacking) == true or char:GetAttribute(TargetConfig.Attributes.IsAttacking) == true then
		return true
	end
	local refs = State.NPCRefs[char]
	local hum = (refs and refs.Hum) or char:FindFirstChildOfClass("Humanoid")
	if hum then
		for _, trk in ipairs(hum:GetPlayingAnimationTracks()) do
			if trk.IsPlaying and trk.Animation then
				local aid = extId(trk.Animation.AnimationId)
				if not TargetConfig.CombatData.IgnoreAnimIds[aid] and not TargetConfig.CombatData.BlkIds[aid] and not TargetConfig.CombatData.EqpIds[aid] then
					local nm = (trk.Animation.Name or "") .. " " .. (trk.Name or "")
					if not hasAny(nm, TargetConfig.CombatData.NonCombatAnimWords) then
						return true
					end
				end
			end
		end
	end
	return false
end

local function getOwnPostureRatio()
	local c = LP.Character
	if not c then return 0 end
	local g = c:GetAttribute(TargetConfig.Attributes.Blocking)
	return type(g) == "number" and math.clamp(g / 100, 0, 1) or 0
end

local function engageGuardForEnemy(eChar, hitSec)
	if not State.Running or not eChar or not eChar.Parent or not isAlive(eChar) then return false end
	if not isValidCombatTarget(eChar) then return false end
	if isSelfStunned(LP.Character) then return false end

	if not hasCharacterWeapon(LP.Character) then
		releaseBlock()
		return false
	end

	local ownRoot, enemyRoot = getRoot(LP.Character), getRoot(eChar)
	if not ownRoot or not enemyRoot then return false end

	local guardRange = getGuardRange()
	local inGuardRange, dist = isWithinRangeFast(ownRoot.Position, enemyRoot.Position, guardRange)

	if not inGuardRange then
		if State.BlockTarget == eChar then releaseBlock(eChar) end
		local chaseMin = (tonumber(Config.MeleeRange) or 11.5) + 4
		if dist >= chaseMin and dist <= Config.DetectionRange and (Config.AutoSmartDash or Config.DashOnAttack) then
			return doSmartDash(false, "DASH GAP", false)
		end
		return false
	end

	if not isEnemyFacingMe(ownRoot, enemyRoot, dist) then return false end

	State.ThreatUntil[eChar] = os.clock() + 0.55
	local prof = getEnemyProfile(eChar)
	if prof then prof.AttackCount += 1; prof.LastActionAt = os.clock() end

	local posture = getOwnPostureRatio()
	local guardBroken = LP.Character and LP.Character:GetAttribute(TargetConfig.Attributes.GuardBroken) == true
	local lowHp = getOwnHealthPct(LP.Character) <= (tonumber(Config.RetreatHealthPercent) or 30)

	if guardBroken or posture >= TargetConfig.Defaults.CriticalPostureRatio or lowHp then
		State.AIMode = "SURVIVE"
		performDashRetreat("DASH EVADE")
		if Config.AutoSmartDash or Config.DashOnAttack then
			return doSmartDash(false, "DASH EVADE", true)
		end
	end
	if Config.DashOnAttack and not Config.AutoParry and not Config.AutoBlock and not Config.SmartCombat then
		State.AIMode = "EVADE"
		return doSmartDash(false, "DASH DODGE", true)
	end

	State.AIMode = "DEFEND"
	local hold = math.clamp((tonumber(hitSec) or 0.26) * 0.95 + 0.22, 0.28, 0.72)
	if Config.AutoParry or Config.SmartCombat then
		local okP = doParry(eChar, math.min(hold, 0.46))
		if okP then return true end
	end
	if Config.AutoBlock or Config.SmartCombat then
		return doBlock(hold, eChar)
	end
	if Config.AutoSmartDash or Config.DashOnAttack then
		return doSmartDash(false, "DASH DODGE", true)
	end
	return false
end

local function computeImpactDelay(trk, hitSec, isParry, enemyChar)
	local speed = math.max(math.abs(trk.Speed or 1), 0.25)
	local timePos = math.max(tonumber(trk.TimePosition) or 0, 0)
	local leadMs = tonumber(Config.ParryLeadMs) or 175
	local pingLead = getPingLead()
	local lagBoost = State.PingMs >= 160 and 0.08 or 0.03
	-- %100 hassas parry/blok için çok düşük doğal tepki payı (0.015s)
	local humanReaction = Config.LegitStealthMode and 0.015 or 0
	local prof = getEnemyProfile(enemyChar)
	local feintAdapt = (prof and prof.FeintCount >= 2) and -0.03 or 0
	local leadSec = isParry
		and (Config.ParryMode == "Timed" and math.clamp(leadMs / 1000, 0.08, 0.35) or 0.11)
		or 0.10
	local impactAt = math.max(hitSec - leadSec, 0)
	local remaining = (impactAt - timePos) / speed - pingLead - lagBoost - feintAdapt + humanReaction
	return math.max(remaining, 0)
end

local function scheduleEnemy(eChar, trk)
	if not State.Running or not trk or not trk.Animation or not eChar or not eChar.Parent then return end
	if not isValidCombatTarget(eChar) then return end
	if not hasCharacterWeapon(LP.Character) then return end

	local id = extId(trk.Animation.AnimationId)
	local cd = TargetConfig.CombatData
	if cd.IgnoreAnimIds[id] or cd.BlkIds[id] or cd.EqpIds[id] then return end

	local nm = (trk.Animation.Name or "") .. " " .. (trk.Name or "")
	if hasAny(nm, cd.NonCombatAnimWords) then return end

	if cd.FeintIds[id] then
		local prof = getEnemyProfile(eChar)
		if prof then prof.FeintCount += 1; prof.LastActionAt = os.clock() end
		if State.BlockTarget == eChar then releaseBlock(eChar) end
		performDashRetreat("FEINT DASH")
		if Config.AutoSmartDash or Config.DashOnAttack then doSmartDash(false, "FEINT DASH", true) end
		State.AIMode = "COUNTER-FEINT"
		State.Status = "FEINT"
		return
	end

	local lr, er = getRoot(LP.Character), getRoot(eChar)
	if not lr or not er then return end
	local inDet, dist = isWithinRangeFast(lr.Position, er.Position, Config.DetectionRange)
	if not inDet then return end

	local guardRange = getGuardRange()
	if dist > guardRange then
		local chaseMin = (tonumber(Config.MeleeRange) or 11.5) + 4
		if dist >= chaseMin and (Config.DashOnAttack or Config.AutoSmartDash) then
			doSmartDash(false, "DASH GAP", false)
		end
		return
	end

	if not isEnemyFacingMe(lr, er, dist) then return end

	local now = os.clock()
	local lastTrkTime = State.TrackCooldowns[trk]
	if lastTrkTime and (now - lastTrkTime) < 0.14 then return end
	State.TrackCooldowns[trk] = now

	local hitSec = cd.HitTimes[id]
	if not hitSec and Config.AnimAutoLearn and id ~= "" and not State.LearnedAnims[id] then
		State.LearnedAnims[id] = true
		local len = tonumber(trk.Length) or 0.6
		local estHit = math.clamp(len * 0.45, 0.16, 0.65)
		pushLog(string.format("AnimLearn: %s (len=%.2fs, est=%.2fs)", id, len, estHit))
		warn(string.format("[TEFECI AnimLearn] ID=%s Name=%s Length=%.2f EstHit=%.2f", id, tostring(trk.Animation.Name), len, estHit))
	end
	hitSec = hitSec or 0.24

	State.ThreatUntil[eChar] = now + math.clamp(hitSec + 0.35, 0.45, 1.0)

	local guardEnabled = Config.SmartCombat or Config.AutoBlock or Config.AutoParry or Config.AutoSmartDash or Config.DashOnAttack
	if not guardEnabled then return end

	local schedUntil = State.ScheduledHits[trk]
	if schedUntil and now < schedUntil then return end
	State.ScheduledHits[trk] = now + math.max(hitSec * 0.75, 0.16)

	if not trk:GetAttribute("_TefeciStopHooked") then
		trk:SetAttribute("_TefeciStopHooked", true)
		addConn(trk.Stopped:Connect(function()
			State.ScheduledHits[trk] = nil
			State.TrackCooldowns[trk] = nil
			if State.ThreatUntil[eChar] and os.clock() >= (State.ThreatUntil[eChar] - 0.12) then
				State.ThreatUntil[eChar] = nil
				State.CounterUntil = math.max(State.CounterUntil, os.clock() + 0.60)
			end
		end))
	end

	local isParry = (Config.AutoParry or Config.SmartCombat) == true
	local delaySec = computeImpactDelay(trk, hitSec, isParry, eChar)

	if delaySec <= 0.035 then
		engageGuardForEnemy(eChar, hitSec)
	else
		task.delay(delaySec, function()
			if not State.Running or not trk.IsPlaying or not eChar.Parent or not isAlive(eChar) then return end
			if not isValidCombatTarget(eChar) then return end
			if not hasCharacterWeapon(LP.Character) then return end
			local curLr, curEr = getRoot(LP.Character), getRoot(eChar)
			if not curLr or not curEr then return end
			local stillNear, curDist = isWithinRangeFast(curLr.Position, curEr.Position, getGuardRange())
			if not stillNear then return end
			if not isEnemyFacingMe(curLr, curEr, curDist) then return end
			engageGuardForEnemy(eChar, hitSec)
		end)
	end
end

local function attachEnemy(c)
	if not State.Running or not c or c == LP.Character then return end
	local h = c:FindFirstChildOfClass("Humanoid")
	if h and not State.HookHums[h] then
		State.HookHums[h] = true
		addConn(h.AnimationPlayed:Connect(function(t)
			if State.Running then scheduleEnemy(c, t) end
		end))
		addConn(h.Died:Connect(function()
			State.NPCSet[c] = nil
			State.NPCRefs[c] = nil
			State.ThreatUntil[c] = nil
			State.EnemyProfiles[c] = nil
			if State.BlockTarget == c then releaseBlock(c) end
			if State.ActiveAimTarget == c then
				State.ActiveAimTarget = nil
				State.ActiveAimRoot = nil
			end
			local gui = State.ESPObjects[c]
			if gui then pcall(function() gui:Destroy() end) end
			State.ESPObjects[c] = nil
		end))
		for _, playingTrk in ipairs(h:GetPlayingAnimationTracks()) do
			scheduleEnemy(c, playingTrk)
		end
	end
	if not State.HookChars[c] then
		State.HookChars[c] = true
		addConn(c.ChildAdded:Connect(function(ch)
			if State.Running and (ch:IsA("Tool") or ch:IsA("Model")) then
				State.BanditCache[c] = nil
			end
		end))
		addConn(c.AncestryChanged:Connect(function(_, parent)
			if not parent then
				State.NPCSet[c] = nil
				State.NPCRefs[c] = nil
				State.ThreatUntil[c] = nil
				State.EnemyProfiles[c] = nil
				if State.BlockTarget == c then releaseBlock(c) end
				if State.ActiveAimTarget == c then
					State.ActiveAimTarget = nil
					State.ActiveAimRoot = nil
				end
				local gui = State.ESPObjects[c]
				if gui then pcall(function() gui:Destroy() end) end
				State.ESPObjects[c] = nil
			end
		end))
		addConn(c:GetAttributeChangedSignal(TargetConfig.Attributes.Blocking):Connect(function()
			if not State.Running then return end
			local prof = getEnemyProfile(c)
			if not prof then return end
			if isEnemyBlockingState(c) then
				prof.BlockCount += 1
				prof.BlockedStreak += 1
				prof.LastActionAt = os.clock()
			else
				prof.BlockedStreak = 0
			end
		end))
		local function onAttackAttr()
			if not State.Running or not (Config.SmartCombat or Config.AutoBlock or Config.AutoParry or Config.AutoSmartDash or Config.DashOnAttack) then return end
			if not hasCharacterWeapon(LP.Character) or not isValidCombatTarget(c) then return end
			if c:GetAttribute(TargetConfig.Attributes.Attacking) == true or c:GetAttribute(TargetConfig.Attributes.IsAttacking) == true then
				local lr, er = getRoot(LP.Character), getRoot(c)
				if not lr or not er then return end
				local inDet, dist = isWithinRangeFast(lr.Position, er.Position, Config.DetectionRange)
				if not inDet then return end
				if dist > getGuardRange() then
					local chaseMin = (tonumber(Config.MeleeRange) or 11.5) + 4
					if dist >= chaseMin and (Config.AutoSmartDash or Config.DashOnAttack) then
						doSmartDash(false, "DASH GAP", false)
					end
					return
				end
				State.ThreatUntil[c] = os.clock() + 0.65
				local hum = c:FindFirstChildOfClass("Humanoid")
				if hum then
					for _, trk in ipairs(hum:GetPlayingAnimationTracks()) do
						if trk.Animation then
							local aid = extId(trk.Animation.AnimationId)
							if not TargetConfig.CombatData.IgnoreAnimIds[aid] and not TargetConfig.CombatData.BlkIds[aid] then
								scheduleEnemy(c, trk)
							end
						end
					end
				end
				engageGuardForEnemy(c, 0.24)
			else
				if State.ThreatUntil[c] then
					State.ThreatUntil[c] = nil
					State.CounterUntil = math.max(State.CounterUntil, os.clock() + 0.60)
				end
			end
		end
		addConn(c:GetAttributeChangedSignal(TargetConfig.Attributes.Attacking):Connect(onAttackAttr))
		addConn(c:GetAttributeChangedSignal(TargetConfig.Attributes.IsAttacking):Connect(onAttackAttr))
	end
end

local function registerPossibleNPC(m)
	if not State.Running or not m or not m:IsA("Model") or m == LP.Character then return end
	local hum = m:FindFirstChildOfClass("Humanoid")
	local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Torso") or m.PrimaryPart
	if not hum or not root then
		if not State.PendingModels[m] then
			State.PendingModels[m] = true
			addConn(m.ChildAdded:Connect(function(ch)
				if not State.Running or not m.Parent then return end
				if ch:IsA("Humanoid") or ch.Name == "HumanoidRootPart" or ch.Name == "Torso" then
					task.defer(function()
						if State.Running and m.Parent then registerPossibleNPC(m) end
					end)
				end
			end))
		end
		return
	end
	if hum.Health <= 0 then return end
	State.BanditCache[m] = nil
	State.NPCRefs[m] = { Hum = hum, Root = root }
	if not State.NPCSet[m] then
		State.NPCSet[m] = true
		table.insert(State.NPCs, m)
	end
	attachEnemy(m)
end

local function watchEntityContainer(container)
	if not State.Running or not container or State.WatchedFolders[container] then return end
	State.WatchedFolders[container] = true
	for _, desc in ipairs(container:GetDescendants()) do
		if desc:IsA("Model") and desc:FindFirstChildOfClass("Humanoid") then
			registerPossibleNPC(desc)
		end
	end
	addConn(container.DescendantAdded:Connect(function(desc)
		if not State.Running then return end
		if desc:IsA("Model") then
			task.spawn(function()
				local h = desc:FindFirstChildOfClass("Humanoid") or desc:WaitForChild("Humanoid", 6)
				if State.Running and desc.Parent and h then
					desc:WaitForChild("HumanoidRootPart", 4)
					if State.Running and desc.Parent then registerPossibleNPC(desc) end
				end
			end)
		elseif (desc:IsA("Humanoid") or desc.Name == "HumanoidRootPart") and desc.Parent and desc.Parent:IsA("Model") then
			task.defer(function()
				if State.Running and desc.Parent then registerPossibleNPC(desc.Parent) end
			end)
		end
	end))
end

local function refreshNPCs()
	if not State.Running then return end
	local aliveList = {}
	for i = 1, #State.NPCs do
		local m = State.NPCs[i]
		if m and m.Parent and isAlive(m) then
			table.insert(aliveList, m)
		elseif m then
			State.NPCSet[m] = nil
			State.NPCRefs[m] = nil
		end
	end
	State.NPCs = aliveList

	for _, child in ipairs(Workspace:GetChildren()) do
		if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
			registerPossibleNPC(child)
		end
	end
	for _, name in ipairs(TargetConfig.Paths.EntityContainers) do
		local f = Workspace:FindFirstChild(name)
		if f and (f:IsA("Folder") or f:IsA("Model")) then watchEntityContainer(f) end
	end
	local world = Workspace:FindFirstChild(TargetConfig.Paths.WorldFolder)
	if world then
		for _, subName in ipairs(TargetConfig.Paths.WorldSubContainers) do
			local sf = world:FindFirstChild(subName)
			if sf then watchEntityContainer(sf) end
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and plr.Character then
			registerPossibleNPC(plr.Character)
		end
	end
end

-- ============================================================================
-- SADECE COMBAT YETENEKLERİ + SAĞ YUKARIDA KÜÇÜLTÜLMÜŞ QUICK BAR (CANLI CD)
-- ============================================================================
local function detectPlayerRace()
	local race = nil
	local data = LP and LP:FindFirstChild(TargetConfig.Paths.DataFolder)
	if data then
		race = data:GetAttribute(TargetConfig.Attributes.Race) or data:GetAttribute("Clan")
	end
	if (not race or race == "") and LP.Character then
		local st = LP.Character:FindFirstChild(TargetConfig.Paths.StatsFolder)
		race = (st and (st:GetAttribute(TargetConfig.Attributes.Race) or st:GetAttribute("Clan")))
			or LP.Character:GetAttribute(TargetConfig.Attributes.Race)
	end
	State.CurrentRace = (type(race) == "string" and race ~= "") and race or "Active"
	return State.CurrentRace
end

local function isCombatOnlySkill(row, id)
	if not Config.OnlyCombatSkills then return true end
	if not id or id == "" or hasAny(id, TargetConfig.CombatData.NonSkillRowWords) then
		return false
	end
	if hasAny(id, TargetConfig.CombatData.NormalSkillWords) then
		return false
	end
	if row then
		local cat = tostring(row:GetAttribute("Category") or row:GetAttribute("Type") or row:GetAttribute("SkillType") or "")
		if cat ~= "" then
			local lcat = string.lower(cat)
			if string.find(lcat, "combat", 1, true) or string.find(lcat, "attack", 1, true) or string.find(lcat, "weapon", 1, true) then
				return true
			end
			if string.find(lcat, "normal", 1, true) or string.find(lcat, "utility", 1, true) or string.find(lcat, "passive", 1, true) or string.find(lcat, "misc", 1, true) then
				return false
			end
		end
		if row:GetAttribute("IsCombat") == false or row:GetAttribute("CombatSkill") == false then
			return false
		end
	end
	return true
end

local function isRowCurrentRaceSkill(row, id, curRace)
	if not row or not row:IsA("GuiObject") then return false end
	if hasAny(id, TargetConfig.CombatData.NonSkillRowWords) then return false end

	if row.Visible == false then return false end
	if row:GetAttribute("Locked") == true or row:GetAttribute("Unlocked") == false then return false end

	local rowRace = row:GetAttribute("Race") or row:GetAttribute("RequiredRace") or row:GetAttribute("Clan")
	if type(rowRace) == "string" and rowRace ~= "" and curRace ~= "Active" then
		if string.lower(rowRace) ~= string.lower(curRace) then
			return false
		end
	end
	return isCombatOnlySkill(row, id)
end

local function scanCombatButtonsAndSkills()
	if not AbilityRemote or not AbilityRemote.Parent then AbilityRemote = getRemote(TargetConfig.Paths.CombatCategory, TargetConfig.Paths.AbilityRemote) end
	if not CombatRemote or not CombatRemote.Parent then CombatRemote = getRemote(TargetConfig.Paths.CombatCategory, TargetConfig.Paths.CombatRemote) end
	refreshTouchButtons()

	local curRace = detectPlayerRace()
	local grid = resolvePath(PG, TargetConfig.Paths.AbilitiesGridPath)
	local found, seen = {}, {}

	if grid then
		for _, row in ipairs(grid:GetChildren()) do
			if row:IsA("GuiObject") and string.sub(row.Name, 1, 8) == "Keybind_" then
				local id = string.sub(row.Name, 9)
				if id ~= "" and not seen[id] and isRowCurrentRaceSkill(row, id, curRace) then
					seen[id] = true
					local cd = row:GetAttribute("Cooldown") or row:GetAttribute("CooldownTime") or 4
					table.insert(found, { Id = id, Cd = tonumber(cd) or 4, Row = row, Label = id })
				end
			end
		end
	end

	local cab = resolvePath(PG, TargetConfig.Paths.TouchGuiPath)
	if cab then
		for _, btn in ipairs(cab:GetChildren()) do
			if btn:IsA("GuiObject") and btn.Visible then
				local id = string.match(btn.Name, "^Ability_(.+)$")
				if id and id ~= "" and not seen[id] and isCombatOnlySkill(btn, id) then
					seen[id] = true
					table.insert(found, { Id = id, Cd = 4, Row = btn, Label = id })
				end
			end
		end
	end

	table.sort(found, function(a, b) return a.Id < b.Id end)
	State.ActiveCombatIds = found
	State.SkillIdx = math.clamp(State.SkillIdx, 1, math.max(#found, 1))

	if ConfigSystem.Dropdowns.SelectedSkill then
		local list = { "Cycle All" }
		for _, sk in ipairs(found) do table.insert(list, sk.Id) end
		if type(ConfigSystem.Dropdowns.SelectedSkill.Refresh) == "function" then
			pcall(ConfigSystem.Dropdowns.SelectedSkill.Refresh, ConfigSystem.Dropdowns.SelectedSkill, list)
		end
	end

	if State.QuickBarFrame and State.RefreshQuickBar then
		local sig = curRace .. ":" .. tostring(#found)
		for _, sk in ipairs(found) do sig = sig .. "|" .. sk.Id end
		if sig ~= State.QuickBarSignature then
			State.QuickBarSignature = sig
			pcall(State.RefreshQuickBar)
		end
	end
end

local function triggerSkill(sk)
	if not sk or not State.Running then return false end
	if not hasCharacterWeapon(LP.Character) then return false end
	local fired = false
	if AbilityRemote and AbilityRemote.Parent and pcall(function() AbilityRemote:FireServer(sk.Id) end) then fired = true end
	local cab = resolvePath(PG, TargetConfig.Paths.TouchGuiPath)
	if cab then
		local mobBtn = cab:FindFirstChild(sk.Id) or cab:FindFirstChild("Ability_" .. sk.Id)
		if mobBtn and mobBtn:IsA("GuiObject") and touchCasButton(mobBtn, true, 92) then
			task.delay(0.05, function() if State.Running then touchCasButton(mobBtn, false, 92) end end)
			fired = true
		end
	end
	return fired
end

local function buildQuickSkillBar(parentGui)
	local sg = Instance.new("ScreenGui")
	sg.Name = "TefeciQuickBarGui"
	sg.ResetOnSpawn = false
	sg.DisplayOrder = 950
	sg.Parent = parentGui
	State.QuickBarGui = sg

	local qb = Instance.new("Frame")
	qb.Name = "SlimQuickSkillBar"
	qb.Size = UDim2.new(0, 118, 0, 108)
	qb.AnchorPoint = Vector2.new(1, 0)
	qb.Position = UDim2.new(1, -10, 0.22, 0)
	qb.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	qb.BackgroundTransparency = 0.10
	qb.BorderSizePixel = 0
	qb.Visible = Config.QuickSkillBar
	qb.Parent = sg
	State.QuickBarFrame = qb
	Instance.new("UICorner", qb).CornerRadius = UDim.new(0, 7)
	local st = Instance.new("UIStroke", qb)
	st.Color = Color3.fromRGB(80, 170, 255)
	st.Thickness = 1.2

	local hdr = Instance.new("TextLabel")
	hdr.Size = UDim2.new(1, -8, 0, 15)
	hdr.Position = UDim2.new(0, 4, 0, 2)
	hdr.BackgroundTransparency = 1
	hdr.Font = Enum.Font.GothamBold
	hdr.TextSize = 8
	hdr.TextColor3 = Color3.fromRGB(150, 210, 255)
	hdr.Text = "COMBAT SKILLS"
	hdr.Parent = qb
	State.QuickBarHeader = hdr

	local gridHold = Instance.new("ScrollingFrame")
	gridHold.Size = UDim2.new(1, -8, 1, -21)
	gridHold.Position = UDim2.new(0, 4, 0, 18)
	gridHold.BackgroundTransparency = 1
	gridHold.BorderSizePixel = 0
	gridHold.ScrollBarThickness = 2
	gridHold.AutomaticCanvasSize = Enum.AutomaticSize.Y
	gridHold.Parent = qb

	local gl = Instance.new("UIGridLayout")
	gl.CellSize = UDim2.new(0, 52, 0, 21)
	gl.CellPadding = UDim2.new(0, 3, 0, 3)
	gl.Parent = gridHold

	local function render()
		if State.QuickBarHeader then
			State.QuickBarHeader.Text = string.upper(State.CurrentRace) .. " C:" .. #State.ActiveCombatIds
		end
		table.clear(State.QuickBarButtons)
		for _, child in ipairs(gridHold:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		for _, sk in ipairs(State.ActiveCombatIds) do
			local b = Instance.new("TextButton")
			b.Text = sk.Label or sk.Id
			b.Font = Enum.Font.GothamBold
			b.TextSize = 8
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.TextColor3 = Color3.new(1, 1, 1)
			b.BackgroundColor3 = Color3.fromRGB(36, 44, 64)
			b.BorderSizePixel = 0
			b.Parent = gridHold
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
			State.QuickBarButtons[sk.Id] = { Button = b, Label = sk.Label or sk.Id }
			addConn(b.MouseButton1Click:Connect(function()
				if State.Running then
					if triggerSkill(sk) then
						State.SkillCooldowns[sk.Id] = os.clock() + (sk.Cd or 4)
					end
				end
			end))
		end
	end
	State.RefreshQuickBar = render
	render()

	local qbDragging, qbDragStart, qbStartPos = false, nil, nil
	addConn(qb.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			qbDragging = true; qbDragStart = inp.Position; qbStartPos = qb.Position
		end
	end))
	addConn(UserInputService.InputChanged:Connect(function(inp)
		if qbDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local delta = inp.Position - qbDragStart
			qb.Position = UDim2.new(qbStartPos.X.Scale, qbStartPos.X.Offset + delta.X, qbStartPos.Y.Scale, qbStartPos.Y.Offset + delta.Y)
		end
	end))
	addConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			qbDragging = false
		end
	end))
end

local function updateQuickBarCooldowns()
	if not State.QuickBarFrame or not Config.QuickSkillBar then return end
	local now = os.clock()
	for id, entry in pairs(State.QuickBarButtons) do
		local b = entry.Button
		if b and b.Parent then
			local cdUntil = State.SkillCooldowns[id] or 0
			local rem = cdUntil - now
			if rem > 0.05 then
				b.Text = string.format("%.1fs", rem)
				b.BackgroundColor3 = Color3.fromRGB(24, 27, 36)
				b.TextColor3 = Color3.fromRGB(165, 175, 195)
			else
				b.Text = entry.Label
				b.BackgroundColor3 = Color3.fromRGB(36, 44, 64)
				b.TextColor3 = Color3.new(1, 1, 1)
			end
		end
	end
end

-- ============================================================================
-- SLIM BANDIT ESP
-- ============================================================================
local function removeBanditMarker(model)
	local gui = State.ESPObjects[model]
	if gui then pcall(function() gui:Destroy() end) end
	State.ESPObjects[model] = nil
end

local function createSlimBanditMarker(model, root)
	local gui = Instance.new("BillboardGui")
	gui.Name = "TefeciSlimESP"
	gui.Size = UDim2.fromOffset(120, 22)
	gui.StudsOffset = Vector3.new(0, 2.8, 0)
	gui.MaxDistance = 600
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Adornee = root
	gui.Parent = safeUIParent()

	local label = Instance.new("TextLabel")
	label.Name = "DistanceLabel"
	label.Size = UDim2.new(1, 0, 0, 14)
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Font = Enum.Font.GothamBold
	label.TextSize = 10
	label.TextStrokeTransparency = 0.65
	label.TextColor3 = Color3.fromRGB(240, 244, 250)
	label.Text = "Bandit"
	label.Parent = gui

	local barBack = Instance.new("Frame")
	barBack.Name = "HealthBack"
	barBack.Position = UDim2.new(0.2, 0, 0, 16)
	barBack.Size = UDim2.new(0.6, 0, 0, 3)
	barBack.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	barBack.BackgroundTransparency = 0.25
	barBack.BorderSizePixel = 0
	barBack.Parent = gui

	local fill = Instance.new("Frame")
	fill.Name = "HealthFill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(80, 220, 120)
	fill.BorderSizePixel = 0
	fill.Parent = barBack

	State.ESPObjects[model] = gui
	return gui
end

local function updateBanditESP()
	if not State.Running or not Config.BanditESP then
		for model in pairs(State.ESPObjects) do removeBanditMarker(model) end
		return
	end
	local ownRoot = getRoot(LP.Character)
	if not ownRoot then return end
	local candidates = {}
	for i = 1, #State.NPCs do
		local model = State.NPCs[i]
		if model and model.Parent and isAlive(model) and isBanditModel(model) then
			local root = getRoot(model)
			if root then
				local dist = (root.Position - ownRoot.Position).Magnitude
				if dist <= 600 then table.insert(candidates, { model = model, root = root, dist = dist }) end
			end
		end
	end
	table.sort(candidates, function(a, b) return a.dist < b.dist end)
	local seen = {}
	for i = 1, math.min(#candidates, 8) do
		local item = candidates[i]
		local model, root, dist = item.model, item.root, item.dist
		seen[model] = true
		local gui = State.ESPObjects[model]
		if not gui or not gui.Parent then gui = createSlimBanditMarker(model, root) end
		gui.Adornee = root
		local refs = State.NPCRefs[model]
		local hum = (refs and refs.Hum) or model:FindFirstChildOfClass("Humanoid")
		local label = gui:FindFirstChild("DistanceLabel")
		local fill = gui:FindFirstChild("HealthBack") and gui.HealthBack:FindFirstChild("HealthFill")
		if hum and label then
			local hp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
			label.Text = string.format("%s • %.0fm", model.Name, dist)
			if fill then
				fill.Size = UDim2.fromScale(hp, 1)
				fill.BackgroundColor3 = hp <= 0.3 and Color3.fromRGB(235, 80, 80) or Color3.fromRGB(80, 220, 120)
			end
		end
	end
	for model in pairs(State.ESPObjects) do
		if not seen[model] or not model.Parent or not isAlive(model) then removeBanditMarker(model) end
	end
end

-- ============================================================================
-- FISHING SİSTEMİ + AUTO UPGRADE ROD
-- ============================================================================
if FishRemote and FishRemote:IsA("RemoteEvent") then
	addConn(FishRemote.OnClientEvent:Connect(function(act, payload)
		if not State.Running then return end
		if act == "Bite" and type(payload) == "table" and payload.token and Config.AutoFishFarm then
			State.FishStatus = "Catching " .. tostring(payload.name or "Fish")
			task.delay(0.18, function()
				if State.Running and Config.AutoFishFarm then
					if pcall(function() FishRemote:FireServer("Result", true, payload.token) end) then
						pcall(function() local ui = resolvePath(PG, TargetConfig.Paths.FishingGuiPath); if ui then ui.Visible = false end end)
					end
					task.wait(0.35)
					State.Casting = false
				end
			end)
		elseif act == "CastEnded" then
			task.delay(0.2, function() if State.Running then State.Casting = false end end)
		end
	end))
end

local function countFish()
	local cnts, tot, val = {}, 0, 0
	local idMap, prices = TargetConfig.CombatData.FishIdToName, TargetConfig.CombatData.FishPrices
	local function scan(cont)
		if not cont then return end
		for _, t in ipairs(cont:GetChildren()) do
			if t:IsA("Tool") then
				local sp = t:GetAttribute(TargetConfig.Attributes.FishSpecies)
				local sk = type(sp) == "string" and (idMap[sp] or (prices[sp] and sp)) or (idMap[t.Name] or (prices[t.Name] and t.Name))
				if t.Name == "Fish" then sk = type(sp) == "string" and (idMap[sp] or sp) or "Fish" end
				if sk then cnts[sk] = (cnts[sk] or 0) + 1; tot = tot + 1; val = val + (prices[sk] or 4) end
			end
		end
	end
	scan(LP:FindFirstChildOfClass("Backpack"))
	scan(LP.Character)
	State.FishCount, State.BagValue = tot, val
	local data = LP:FindFirstChild(TargetConfig.Paths.DataFolder)
	State.CurrentRyo = (data and data:GetAttribute(TargetConfig.Attributes.Currency)) or 0
	return cnts, tot
end

local cachedTakeshiRoot = nil
local function findTakeshi()
	if cachedTakeshiRoot and cachedTakeshiRoot.Parent then return cachedTakeshiRoot end
	local name = TargetConfig.Paths.ShopMerchantName
	for _, cont in ipairs({ Workspace, Workspace:FindFirstChild("NPCs"), Workspace:FindFirstChild("Live"), Workspace:FindFirstChild(TargetConfig.Paths.WorldFolder) }) do
		if cont then
			local found = cont:FindFirstChild(name)
			if found then
				if found:IsA("BasePart") then cachedTakeshiRoot = found; return found end
				if found:IsA("Model") then
					local r = found:FindFirstChild("HumanoidRootPart") or found.PrimaryPart
					if r then cachedTakeshiRoot = r; return r end
				end
			end
		end
	end
	return nil
end

local function callShop(action, itemData)
	if not ShopRemote then return false end
	return pcall(function()
		if ShopRemote:IsA("RemoteFunction") then
			return ShopRemote:InvokeServer(action, TargetConfig.Paths.ShopMerchantName, itemData)
		elseif ShopRemote:IsA("RemoteEvent") then
			ShopRemote:FireServer(action, TargetConfig.Paths.ShopMerchantName, itemData)
			return true
		end
	end)
end

local function clearFishHold()
	if State.FishHoldBody then pcall(function() State.FishHoldBody:Destroy() end) end
	State.FishHoldBody = nil
end

local function sellAllFishNow()
	if not State.Running or State.Selling or not ShopRemote then return false end
	local _, amount = countFish()
	if amount <= 0 then return false end
	local char = LP.Character
	local root = char and getRoot(char)
	local takeshi = findTakeshi()
	if not root or not takeshi then return false end
	local retCF = root.CFrame
	State.Selling = true; State.Casting = false; clearFishHold()
	State.FishStatus = "Selling " .. amount .. " fish..."
	pcall(function()
		char:PivotTo(CFrame.new(takeshi.Position + (takeshi.CFrame.LookVector * -4) + Vector3.new(0, 2, 0), takeshi.Position))
		task.wait(0.6)
		local inv, rem = countFish()
		if rem > 0 then callShop("Sell", inv); task.wait(0.8) end
	end)
	if State.Running and LP.Character == char and getRoot(char) then pcall(function() char:PivotTo(retCF) end) end
	State.Selling = false
	local _, left = countFish()
	State.FishStatus = left == 0 and "Sold all fish" or ("Remaining: " .. left)
	return left < amount
end

local function getRod()
	local pri, best, br = TargetConfig.CombatData.RodRanks, nil, 0
	local function chk(cont)
		if not cont then return end
		for _, t in ipairs(cont:GetChildren()) do
			if t:IsA("Tool") and t:GetAttribute("Broken") ~= true then
				local r = pri[t.Name] or (string.find(string.lower(t.Name), "fishing rod", 1, true) and 1 or 0)
				if r > br then br, best = r, t end
			end
		end
	end
	chk(LP.Character); chk(LP:FindFirstChildOfClass("Backpack"))
	return best, br
end

local function tryUpgradeRod(char, curRank)
	if not Config.AutoUpgradeRod or not ShopRemote or State.Casting or State.Selling then return false end
	if os.clock() - State.LastRodBuy < 3 then return false end
	local wantName, wantRank = nil, curRank
	if curRank < 3 and State.CurrentRyo >= 5 then
		wantName, wantRank = "Best Fishing Rod", 3
	elseif curRank < 2 and State.CurrentRyo >= 3 then
		wantName, wantRank = "Better Fishing Rod", 2
	elseif curRank < 1 then
		wantName, wantRank = "Bad Fishing Rod", 1
	end
	if not wantName or wantRank <= curRank then return false end
	State.LastRodBuy = os.clock()
	if callShop("Buy", { [wantName] = 1 }) then
		task.delay(0.35, function()
			if not State.Running then return end
			local bp = LP:FindFirstChildOfClass("Backpack")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local newRod = (char and char:FindFirstChild(wantName)) or (bp and bp:FindFirstChild(wantName))
			if newRod and hum then pcall(function() hum:EquipTool(newRod) end) end
		end)
		pushLog("Rod Upgrade: " .. wantName)
		return true
	end
	return false
end

local function ensureFisher(force)
	if not State.Running then return false end
	local st = LP.Character and LP.Character:FindFirstChild(TargetConfig.Paths.StatsFolder)
	local tn, sn = LP.Team and LP.Team.Name or "", st and st:GetAttribute(TargetConfig.Attributes.Subrole) or ""
	State.RoleLabel = (tn ~= "" and tn or "?") .. "/" .. (sn ~= "" and sn or "None")
	if tn == TargetConfig.Paths.TargetTeam and sn == TargetConfig.Paths.TargetSubrole then return true end
	if not force and os.clock() - State.LastRoleTry < 5 then return false end
	State.LastRoleTry = os.clock()
	if BuyRoleRemote and tn ~= TargetConfig.Paths.TargetTeam then pcall(function() BuyRoleRemote:InvokeServer(TargetConfig.Paths.TargetTeam) end) end
	if ProgressionRemote then pcall(function() ProgressionRemote:FireServer("ChangeRole", TargetConfig.Paths.TargetTeam, TargetConfig.Paths.TargetSubrole, nil) end) end
	return false
end

local function findFishPrompt()
	local world = Workspace:FindFirstChild(TargetConfig.Paths.WorldFolder)
	local inter = world and world:FindFirstChild(TargetConfig.Paths.InteractablesFolder)
	local ff = inter and inter:FindFirstChild(TargetConfig.Paths.FishPromptsFolder)
	if not ff then return nil end
	if State.SelectedFishPrompt then
		if not State.SelectedFishPrompt.Parent or not State.SelectedFishPrompt.Enabled then
			State.SelectedFishPrompt = nil
		else
			return State.SelectedFishPrompt
		end
	end
	local root = getRoot(LP.Character)
	local bestPrompt, bestDist = nil, math.huge
	for _, child in ipairs(ff:GetChildren()) do
		local prompt = child:IsA("ProximityPrompt") and child or child:FindFirstChildOfClass("ProximityPrompt")
		if prompt and prompt.Enabled and prompt.Parent and prompt.Parent:IsA("BasePart") then
			local d = root and (prompt.Parent.Position - root.Position).Magnitude or 0
			if d < bestDist then bestDist = d; bestPrompt = prompt end
		end
	end
	State.SelectedFishPrompt = bestPrompt
	return bestPrompt
end

local function runFishingLoop()
	while State.Running do
		if not Config.AutoFishFarm then
			if State.FishHoldBody then clearFishHold() end
			State.Casting = false; State.FishStatus = "Idle"; task.wait(0.8)
		else
			task.wait(0.45)
			local char = LP.Character
			if not char or not isAlive(char) then
				clearFishHold(); State.Casting = false
			else
				local energy = getEnergyPct()
				local _, total = countFish()
				local rod, rodRank = getRod()
				ensureFisher(false)
				if energy and energy <= Config.EnergyResetPercent and not State.Resetting then
					State.Resetting = true; sellAllFishNow()
					local hum = char:FindFirstChildOfClass("Humanoid")
					if hum then pcall(function() hum.Health = 0 end) end
					task.wait(4); State.Resetting = false
				elseif total >= Config.FishSellLimit and total > 0 and not State.Casting then
					sellAllFishNow()
				else
					tryUpgradeRod(char, rodRank or 0)
					rod = getRod()
					if not rod then
						if os.clock() - State.LastRodBuy >= 2 then
							State.LastRodBuy = os.clock()
							local want = State.CurrentRyo >= 5 and "Best Fishing Rod" or (State.CurrentRyo >= 3 and "Better Fishing Rod" or "Bad Fishing Rod")
							callShop("Buy", { [want] = 1 })
						end
					else
						if rod.Parent ~= char then
							local hum = char:FindFirstChildOfClass("Humanoid")
							if hum then pcall(function() hum:EquipTool(rod) end) end
						end
						local prompt = findFishPrompt()
						if prompt and prompt.Parent then
							if Config.AutoHoverFish then
								local root = getRoot(char)
								if root then
									local target = prompt.Parent.Position + Vector3.new(0, 2.35, 0)
									if not State.FishHoldBody or State.FishHoldBody.Parent ~= root then
										clearFishHold()
										local bp = Instance.new("BodyPosition")
										bp.MaxForce = Vector3.new(1e6, 1e6, 1e6); bp.P = 20000; bp.D = 1500; bp.Position = target; bp.Parent = root
										State.FishHoldBody = bp
									else
										State.FishHoldBody.Position = target
									end
								end
							end
							if not State.Casting and os.clock() - State.LastCast >= 1.5 then
								State.Casting = true; State.LastCast = os.clock(); State.FishStatus = "Fishing..."
								if type(fireproximityprompt) == "function" then
									pcall(function() fireproximityprompt(prompt, 0.1) end)
								else
									pcall(function() prompt:InputHoldBegin(); task.wait(0.1); prompt:InputHoldEnd() end)
								end
								task.delay(14, function() if State.Running and State.Casting then State.Casting = false end end)
							end
						end
					end
				end
			end
		end
	end
end

-- ============================================================================
-- SWEEP & PRECISION COMBAT STEP
-- ============================================================================
local function runFiveMinuteSweep(reason)
	if not State.Running then return end
	State.SweepCount += 1
	State.NextSweepAt = os.clock() + TargetConfig.Window.SweepIntervalSeconds
	refreshNPCs()
	scanCombatButtonsAndSkills()
	countFish()
	getEnergyPct()
	if Config.BanditESP then pcall(updateBanditESP) end
	pushLog(string.format("Sweep (%s) #%d -> Targets: %d | Combat Skills: %d", tostring(reason or "Auto"), State.SweepCount, #State.NPCs, #State.ActiveCombatIds))
end

local function stepCombat()
	stepSmartSprint()

	local anyCombat = Config.SmartCombat or Config.AutoBlock or Config.AutoParry or Config.AutoHeavy or Config.AutoLight or Config.AutoSmartDash or Config.DashOnAttack or Config.AutoSkill or Config.AutoRetreat
	if not anyCombat then
		if State.Blocking then releaseBlock() end
		State.InCombat = false
		State.ActiveAimTarget = nil
		State.ActiveAimRoot = nil
		State.NearbyEnemyCount = 0
		State.AIMode = "IDLE"
		State.TargetName, State.TargetDist = "None", 0
		State.Status = Config.AutoFishFarm and "FISHING" or (State.Sprinting and "SPRINTING" or "STANDBY")
		return
	end

	local lc = LP.Character
	local lr = getRoot(lc)
	if not lc or not lr or not isAlive(lc) then
		if State.Blocking then releaseBlock() end
		State.InCombat = false
		State.ActiveAimTarget = nil
		State.ActiveAimRoot = nil
		State.NearbyEnemyCount = 0
		State.AIMode = "DEAD"
		State.Status = "RESPAWNING"
		return
	end

	if isSelfStunned(lc) then
		if State.Blocking then releaseBlock() end
		State.InCombat = false
		State.ActiveAimTarget = nil
		State.ActiveAimRoot = nil
		State.AIMode = "RECOVER"
		State.Status = "STUNNED"
		return
	end

	local heldWeapon = getHeldWeapon(Config.AutoEquipWeapon)
	if heldWeapon == nil then
		if State.Blocking then releaseBlock() end
		State.InCombat = false
		State.ActiveAimTarget = nil
		State.ActiveAimRoot = nil
		State.NearbyEnemyCount = 0
		State.TargetName, State.TargetDist = "None", 0
		State.AIMode = "UNARMED"
		State.Status = State.Sprinting and "SPRINTING (NO SWORD)" or "NO SWORD"
		return
	end

	if lc:GetAttribute(TargetConfig.Attributes.GuardBroken) == true and Config.AutoSmartDash then
		doSmartDash(false, "GUARD DASH", true)
	end

	getPingLead()

	local now = os.clock()
	local ownPos = lr.Position
	local detRange = Config.DetectionRange
	local meleeRange = Config.MeleeRange
	local guardRange = getGuardRange()
	local chaseMin = meleeRange + 4
	local bestC, bestD, bestRoot = nil, detRange, nil
	local bestScore = -math.huge
	local bestHp = math.huge
	local prio = Config.TargetPriority
	local anyThreatActive = false
	local nearbyCount = 0
	local wantGuard = Config.SmartCombat or Config.AutoBlock or Config.AutoParry or Config.AutoSmartDash or Config.DashOnAttack

	for i = 1, #State.NPCs do
		local c = State.NPCs[i]
		if c and c.Parent and c ~= lc and isValidCombatTarget(c) and isAlive(c) then
			local er = getRoot(c)
			if er then
				local inRange, d = isWithinRangeFast(ownPos, er.Position, detRange)
				if inRange then
					nearbyCount += 1
					local refs = State.NPCRefs[c]
					local hum = refs and refs.Hum
					-- Aktif saldırı animasyonlarını her zaman yakala (yüksek hassasiyetli parry/blok)
					if wantGuard and hum and d <= guardRange then
						for _, trk in ipairs(hum:GetPlayingAnimationTracks()) do
							if trk.IsPlaying and trk.Animation then
								local aid = extId(trk.Animation.AnimationId)
								if not TargetConfig.CombatData.IgnoreAnimIds[aid] and not TargetConfig.CombatData.BlkIds[aid] then
									scheduleEnemy(c, trk)
								end
							end
						end
					end

					local atk = isEnemyAttackingState(c)

					if wantGuard then
						if d <= guardRange then
							if atk and isEnemyFacingMe(lr, er, d) then
								anyThreatActive = true
								engageGuardForEnemy(c, 0.28)
							elseif State.BlockTarget == c then
								releaseBlock(c)
							end
						else
							if State.BlockTarget == c then
								releaseBlock(c)
							end
							if atk and (Config.AutoSmartDash or Config.DashOnAttack) and d >= chaseMin then
								doSmartDash(false, "DASH GAP", false)
							end
						end
					end

					local hpRatio = (hum and hum.MaxHealth > 0) and (hum.Health / hum.MaxHealth) or 1
					local isBetter = false
					if prio == "LowestHP" then
						local hp = hum and hum.Health or math.huge
						if hp < bestHp then
							bestHp = hp
							isBetter = true
						end
					elseif prio == "SmartCrowd" then
						local score = (detRange - d) * 1.15
						if hpRatio <= 0.35 then
							score += 65
						elseif hpRatio <= 0.60 then
							score += 32
						else
							score += (1 - hpRatio) * 20
						end
						if isEnemyVulnerable(c) then score += 25 end
						if atk then score += 20 end
						if score > bestScore then
							bestScore = score
							isBetter = true
						end
					elseif prio == "ThreatFirst" then
						local score = (detRange - d)
						if atk then score += 35 end
						if isEnemyVulnerable(c) then score += 20 end
						if score > bestScore then
							bestScore = score
							isBetter = true
						end
					elseif d < bestD then
						isBetter = true
					end
					if isBetter then
						bestD = d
						bestC = c
						bestRoot = er
					end
				end
			end
		end
	end

	State.NearbyEnemyCount = nearbyCount

	if State.Blocking and State.BlockTarget then
		local bt = State.BlockTarget
		local bRoot = getRoot(bt)
		local bInGuardRange = bRoot and isWithinRangeFast(ownPos, bRoot.Position, guardRange) or false
		if not bt.Parent or not isAlive(bt) or not bInGuardRange or not isValidCombatTarget(bt)
			or (not isEnemyAttackingState(bt) and now >= State.BlkUntil)
			or not (Config.SmartCombat or Config.AutoBlock or Config.AutoParry) then
			releaseBlock(bt)
		end
	end

	local enemyVulnerable = false
	local enemyBlocking = false
	local inCounter = now < State.CounterUntil

	State.InCombat = (bestC ~= nil) or anyThreatActive or inCounter or State.Blocking

	if bestC and bestRoot then
		State.TargetName = bestC.Name
		State.TargetDist = math.floor(bestD * 10 + 0.5) / 10
		State.ActiveAimTarget = bestC
		State.ActiveAimRoot = bestRoot
		local enemyAtk = isEnemyAttackingState(bestC)
		enemyBlocking = isEnemyBlockingState(bestC)
		enemyVulnerable = isEnemyVulnerable(bestC)
		local prof = getEnemyProfile(bestC)
		local ownHpPct = getOwnHealthPct(lc)
		local lowHp = ownHpPct <= (tonumber(Config.RetreatHealthPercent) or 30)
		local bestRefs = State.NPCRefs[bestC]
		local bestHum = bestRefs and bestRefs.Hum
		local targetLowHp = bestHum and bestHum.MaxHealth > 0 and (bestHum.Health / bestHum.MaxHealth) <= 0.35

		if Config.AutoRetreat and lowHp and bestD <= (meleeRange + 2) then
			State.AIMode = "SURVIVE"
			performDashRetreat("LOW HP DASH")
		end

		if bestD <= meleeRange and now >= State.RetreatUntil then
			if not enemyAtk or inCounter or enemyVulnerable then
				local turtleEnemy = prof and (prof.BlockCount >= 2 or prof.BlockedStreak >= 2)
				local wantHeavy = Config.AutoHeavy
					or (Config.SmartCombat and (inCounter or enemyVulnerable or enemyBlocking or turtleEnemy or State.ComboCount >= 3))

				if wantHeavy then
					State.AIMode = targetLowHp and "FINISHER" or ((enemyBlocking or turtleEnemy) and "GUARD-BREAK" or "PUNISH")
					if doHeavy() then
						if Config.AutoRetreat and Config.SmartCombat and not lowHp and not targetLowHp and nearbyCount >= 3 then
							performDashRetreat("CROWD EVADE")
						end
					elseif Config.AutoLight then
						State.AIMode = nearbyCount >= 2 and "CROWD" or "PRESSURE"
						doLight()
					end
				elseif Config.AutoLight then
					State.AIMode = targetLowHp and "FINISHER" or (nearbyCount >= 2 and "CROWD" or "PRESSURE")
					doLight()
					if nearbyCount >= 3 and State.ComboCount >= 2 and not targetLowHp then
						if Config.AutoRetreat then
							performDashRetreat("ATTRITION DASH")
						elseif Config.AutoSmartJump then
							doSmartJump("CROWD JUMP")
						end
					end
				end
			end
		elseif bestD > meleeRange then
			State.ComboCount = 0
			if not State.Blocking then
				State.AIMode = "APPROACH"
			end
		end
	else
		State.TargetName, State.TargetDist = "None", 0
		State.ActiveAimTarget = nil
		State.ActiveAimRoot = nil
		State.ComboCount = 0
		if not State.Blocking and not anyThreatActive then
			State.AIMode = "STANDBY"
			State.Status = State.Sprinting and "SPRINTING" or "STANDBY"
		end
	end

	if Config.AutoSkill and not State.Blocking and bestC ~= nil and bestD <= detRange and #State.ActiveCombatIds > 0 then
		local goodWindow = (not enemyBlocking) or inCounter or enemyVulnerable or (State.ComboCount >= 2)
		if goodWindow and (now - State.LastSkill) >= Config.SkillInterval then
			local chosen = nil
			if Config.SkillMode == "Single Selected" and Config.SelectedSkillId ~= "Cycle All" then
				for _, sk in ipairs(State.ActiveCombatIds) do
					if sk.Id == Config.SelectedSkillId and (State.SkillCooldowns[sk.Id] or 0) <= now then chosen = sk; break end
				end
			else
				for offset = 0, #State.ActiveCombatIds - 1 do
					local idx = ((State.SkillIdx + offset - 1) % #State.ActiveCombatIds) + 1
					local sk = State.ActiveCombatIds[idx]
					if sk and (State.SkillCooldowns[sk.Id] or 0) <= now then
						State.SkillIdx = (idx % #State.ActiveCombatIds) + 1
						chosen = sk
						break
					end
				end
			end
			if chosen then
				if triggerSkill(chosen) then
					State.SkillCooldowns[chosen.Id] = now + (chosen.Cd or 4)
					State.LastSkill = now
					State.AIMode = "SKILL-CHAIN"
					State.Status = "SKILL:" .. string.upper(chosen.Id)
				end
			end
		end
	end
end

-- ============================================================================
-- AUTO SAVE / AUTO LOAD CONFIG SİSTEMİ (KASMADAN)
-- ============================================================================
local function sanitizeCfgName(raw)
	if type(raw) ~= "string" then return "" end
	return string.gsub(string.gsub(string.match(raw, "^%s*(.-)%s*$") or "", "[^%w_%-%s]", ""), "%s+", "_")
end

local function hasFS()
	return type(writefile) == "function" and type(readfile) == "function"
end

local function ensureCfgFolder()
	if type(makefolder) == "function" then
		pcall(function()
			if type(isfolder) ~= "function" or not isfolder(TargetConfig.Config.Folder) then
				makefolder(TargetConfig.Config.Folder)
			end
		end)
	end
end

local function scanConfigs()
	ensureCfgFolder()
	local list, seen = {}, {}
	if type(listfiles) == "function" then
		local ok, files = pcall(function() return listfiles(TargetConfig.Config.Folder) end)
		if ok and type(files) == "table" then
			for _, p in ipairs(files) do
				local fn = string.match(tostring(p), "([^/\\]+)%.json$")
				if fn and not seen[fn] then seen[fn] = true; table.insert(list, fn) end
			end
		end
	end
	for n in pairs(ConfigSystem.Memory) do
		if not seen[n] then seen[n] = true; table.insert(list, n) end
	end
	if #list == 0 then table.insert(list, TargetConfig.Config.DefaultProfile) end
	table.sort(list)
	ConfigSystem.Presets = list
	if not table.find(list, ConfigSystem.Selected) then ConfigSystem.Selected = list[1] end
	if ConfigSystem.Dropdowns.SavedConfig and type(ConfigSystem.Dropdowns.SavedConfig.Refresh) == "function" then
		pcall(ConfigSystem.Dropdowns.SavedConfig.Refresh, ConfigSystem.Dropdowns.SavedConfig, list)
	end
end

local function syncAllUIControls()
	ConfigSystem.IsSyncingUI = true
	for key, ctrl in pairs(ConfigSystem.UIControls) do
		if Config[key] ~= nil then setElementValue(ctrl, Config[key]) end
	end
	if ConfigSystem.UIControls.KeyParry then setElementValue(ConfigSystem.UIControls.KeyParry, Config.Keys.Parry) end
	if ConfigSystem.UIControls.KeyHeavy then setElementValue(ConfigSystem.UIControls.KeyHeavy, Config.Keys.Heavy) end
	if ConfigSystem.UIControls.KeyDash then setElementValue(ConfigSystem.UIControls.KeyDash, Config.Keys.Dash) end
	ConfigSystem.IsSyncingUI = false
end

local function saveConfigPreset(rawName, silent)
	local name = sanitizeCfgName(rawName)
	if name == "" then name = sanitizeCfgName(ConfigSystem.Selected) end
	if name == "" then name = TargetConfig.Config.DefaultProfile end
	ensureCfgFolder()

	local isNewProfile = not table.find(ConfigSystem.Presets, name)
	local payload = { Values = {}, Keys = Config.Keys }
	for k, v in pairs(Config) do
		if type(v) == "boolean" or type(v) == "number" or type(v) == "string" then
			payload.Values[k] = v
		end
	end
	local jsonText = HttpService:JSONEncode(payload)
	ConfigSystem.Memory[name] = jsonText
	if hasFS() then
		pcall(function()
			writefile(TargetConfig.Config.Folder .. "/" .. name .. ".json", jsonText)
			writefile(TargetConfig.Config.LastFile, name)
		end)
	end
	ConfigSystem.Selected = name
	ConfigSystem.Status = "Saved: " .. name
	if not silent or isNewProfile then
		scanConfigs()
		setElementValue(ConfigSystem.Dropdowns.SavedConfig, name)
	end
	if not silent then pushLog("Config kaydedildi: " .. name) end
	return true, ConfigSystem.Status
end

local function scheduleAutoSave()
	if ConfigSystem.IsSyncingUI or not Config.AutoSave or not State.Running then return end
	ConfigSystem.AutoSaveToken += 1
	local tok = ConfigSystem.AutoSaveToken
	task.delay(0.5, function()
		if State.Running and Config.AutoSave and ConfigSystem.AutoSaveToken == tok then
			saveConfigPreset(ConfigSystem.Selected, true)
		end
	end)
end

local function loadConfigPreset(rawName)
	local name = sanitizeCfgName(rawName ~= nil and rawName or ConfigSystem.Selected)
	if name == "" then return false, "Config seçilmedi" end
	local jsonText = ConfigSystem.Memory[name]
	if not jsonText and hasFS() then
		local ok, content = pcall(function() return readfile(TargetConfig.Config.Folder .. "/" .. name .. ".json") end)
		if ok and type(content) == "string" then jsonText = content end
	end
	if not jsonText then return false, "Bulunamadı: " .. name end

	local ok, decoded = pcall(function() return HttpService:JSONDecode(jsonText) end)
	if not ok or type(decoded) ~= "table" then return false, "Geçersiz JSON" end

	local vals = type(decoded.Values) == "table" and decoded.Values or decoded
	for k, v in pairs(vals) do
		if Config[k] ~= nil and type(Config[k]) == type(v) and type(v) ~= "table" then Config[k] = v end
	end
	if type(decoded.Keys) == "table" then
		for k, v in pairs(decoded.Keys) do
			if Config.Keys[k] ~= nil and type(v) == "string" then Config.Keys[k] = string.upper(v) end
		end
	end

	syncAllUIControls()
	if State.QuickBarFrame then State.QuickBarFrame.Visible = Config.QuickSkillBar end
	if type(WindUI.SetTheme) == "function" then pcall(WindUI.SetTheme, WindUI, Config.Theme) end
	applyDeepLagOptimization(Config.LagOptimization)
	pcall(function() RunService:Set3dRenderingEnabled(not Config.Disable3DRender) end)
	updateBanditESP()
	scanCombatButtonsAndSkills()

	if hasFS() then pcall(function() writefile(TargetConfig.Config.LastFile, name) end) end
	ConfigSystem.Selected = name
	ConfigSystem.Status = "Loaded: " .. name
	setElementValue(ConfigSystem.Dropdowns.SavedConfig, name)
	pushLog("Config yüklendi: " .. name)
	return true, ConfigSystem.Status
end

local function deleteConfigPreset(rawName)
	local name = sanitizeCfgName(rawName ~= nil and rawName or ConfigSystem.Selected)
	if name == "" then return false, "Config seçilmedi" end
	ConfigSystem.Memory[name] = nil
	if type(delfile) == "function" and type(isfile) == "function" then
		local path = TargetConfig.Config.Folder .. "/" .. name .. ".json"
		pcall(function() if isfile(path) then delfile(path) end end)
	end
	scanConfigs()
	return true, "Silindi: " .. name
end

local function resetConfigDefaults()
	local defs = buildDefaultConfig()
	for k, v in pairs(defs) do Config[k] = v end
	syncAllUIControls()
	if State.QuickBarFrame then State.QuickBarFrame.Visible = Config.QuickSkillBar end
	if type(WindUI.SetTheme) == "function" then pcall(WindUI.SetTheme, WindUI, Config.Theme) end
	applyDeepLagOptimization(Config.LagOptimization)
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	updateBanditESP()
	scanCombatButtonsAndSkills()
	scheduleAutoSave()
	notifyUser("System", "Varsayılan ayarlara sıfırlandı", 2.5, "rotate-ccw")
end

-- ============================================================================
-- UNLOAD
-- ============================================================================
local function unloadHub()
	if Config.AutoSave then pcall(saveConfigPreset, ConfigSystem.Selected, true) end
	State.Running = false
	State.InCombat = false
	State.ActiveAimTarget = nil
	State.ActiveAimRoot = nil
	LagOpt.Active = false
	clearLagQueue()
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	applyDeepLagOptimization(false)
	setSprintState(false)
	releaseBlock()
	clearFishHold()
	for i = 1, #State.Conns do
		if State.Conns[i] then pcall(function() State.Conns[i]:Disconnect() end) end
	end
	State.Conns = {}
	for i = 1, #State.Threads do
		local th = State.Threads[i]
		if th and coroutine.status(th) ~= "dead" then pcall(task.cancel, th) end
	end
	State.Threads = {}
	for model in pairs(State.ESPObjects) do removeBanditMarker(model) end
	if State.QuickBarGui then pcall(function() State.QuickBarGui:Destroy() end) end
	if State.Window and type(State.Window.Destroy) == "function" then pcall(State.Window.Destroy, State.Window) end
	if env[HUB_TAG] == unloadHub then env[HUB_TAG] = nil end
end
env[HUB_TAG] = unloadHub

-- ============================================================================
-- WINDUI PENCERE (Transparent = false ile Sıfır Buton/UI Kasması)
-- ============================================================================
local Window = WindUI:CreateWindow({
	Title = TargetConfig.Window.Title,
	Icon = "swords",
	Author = TargetConfig.Window.Author,
	Folder = TargetConfig.Window.Folder,
	Size = UDim2.fromOffset(600, 440),
	Transparent = false,
	Theme = Config.Theme,
	SideBarWidth = 170,
})
State.Window = Window

local tCombat = Window:Tab({ Title = "Combat", Icon = "sword" })
local tSkills = Window:Tab({ Title = "Skills & ESP", Icon = "sparkles" })
local tFish   = Window:Tab({ Title = "Fishing", Icon = "anchor" })
local tCfg    = Window:Tab({ Title = "Config & Sys", Icon = "settings" })

State.StatusPara = tCombat:Paragraph({ Title = "Combat Status", Desc = "STANDBY • Target: None" })
State.FishPara = tFish:Paragraph({ Title = "Fishing Status", Desc = "Idle • Ryo: 0 • Bag: 0" })
State.LogPara = tCfg:Paragraph({ Title = "Activity Log", Desc = "Sistem hazır..." })

local function bindToggle(tab, key, title, desc, cb)
	local el = tab:Toggle({
		Title = title,
		Desc = desc,
		Value = Config[key],
		Callback = function(v)
			Config[key] = v
			if cb then pcall(cb, v) end
			scheduleAutoSave()
		end,
	})
	ConfigSystem.UIControls[key] = el
	return el
end

local function bindSlider(tab, key, title, desc, minV, maxV, step, cb)
	local el = tab:Slider({
		Title = title,
		Desc = desc,
		Step = step or 1,
		Value = { Min = minV, Max = maxV, Default = Config[key] },
		Callback = function(v)
			local num = tonumber(v)
			if num then
				Config[key] = num
				if cb then pcall(cb, num) end
				scheduleAutoSave()
			end
		end,
	})
	ConfigSystem.UIControls[key] = el
	return el
end

local function bindDropdown(tab, key, title, values, cb)
	local el = tab:Dropdown({
		Title = title,
		Values = values,
		Value = Config[key],
		Callback = function(v)
			Config[key] = tostring(v)
			if cb then pcall(cb, Config[key]) end
			scheduleAutoSave()
		end,
	})
	ConfigSystem.UIControls[key] = el
	return el
end

-- COMBAT TAB
bindToggle(tCombat, "OnlyBanditOrArmed", "Only Bandit / Armed Targets", "Sivil NPC'leri ve silahsız hedefleri kesinlikle es geçer")
bindToggle(tCombat, "LegitStealthMode", "Legit Stealth Mode", "Doğal vuruş ritmiyle belli etmeden hassas savunma yapar")
bindToggle(tCombat, "SmartCombat", "Auto-Combat AI (Yıprat + Bitir)", "Savaşta olmayı oto algılar; çoklu düşmanda canı az olanı bitirir")
bindDropdown(tCombat, "TargetPriority", "Target Priority", TargetConfig.TargetPriorities)
bindToggle(tCombat, "OccasionalCamAssist", "Subtle Occasional Camera", "Hedef görüş açısından kayınca arada hafifçe kadraja alır (kilitlemez)")
bindToggle(tCombat, "AutoFaceTarget", "Subtle Body Align", "ShiftLock kapalıyken savaşta karakter gövdesini yumuşak hizalar")
bindSlider(tCombat, "AimSmoothness", "Turn Smoothness", "Düşük = daha yumuşak ve doğal dönüş", 2, 14, 1)
bindToggle(tCombat, "AutoSmartJump", "Smart Jump (Zıplama Desteği)", "Kalabalıkta, kaçışta veya dash cooldown'dayken akıllı zıplar")
bindToggle(tCombat, "AutoLight", "Auto M1 (İnsan Ritimli Kombo)", "Bandit/silahlı hedeflere doğal vuruş ritmiyle M1 kombo zinciri uygular")
bindToggle(tCombat, "AutoHeavy", "Auto Heavy (Kritik / Guard Break)", "Counter penceresinde veya blok kıran durumda ağır saldırı atar", refreshTouchButtons)
bindToggle(tCombat, "SilentBlock", "Silent Block (Butonsuz)", "Tuş/buton basmadan CombatRemote üzerinden sessiz blok yapar", function()
	if not Config.SilentBlock then releaseBlock() end
end)
bindToggle(tCombat, "AutoRetreat", "Dash Retreat (Akıllı Kaçış)", "Kalabalıkta yıpratma sonrası, düşük canda veya guard kırılınca Dash+Jump atar")
bindSlider(tCombat, "RetreatHealthPercent", "Retreat HP %", "Can bu yüzdede iken Dash kaçışı devreye girer", 10, 65, 5)
bindToggle(tCombat, "AutoSprint", "Auto Sprint (Tek Seferlik)", "Hareket başlayınca tek sefer Sprint açar; her döngüde tıklayıp durdurmaz", function(v)
	if not v then setSprintState(false) end
end)
bindToggle(tCombat, "AutoParry", "Auto Parry (Hassas)", "Bandit veya silahlı düşman saldırırken anında parry atar", function()
	refreshTouchButtons()
	if not Config.AutoParry and not Config.AutoBlock and not Config.SmartCombat then releaseBlock() end
end)
bindDropdown(tCombat, "ParryMode", "Parry Timing Mode", TargetConfig.ParryModes)
bindSlider(tCombat, "ParryLeadMs", "Timed Parry Lead (ms)", "Timed modunda vuruştan önce blok/parry payı", 80, 350, 10)
bindToggle(tCombat, "AutoBlock", "Auto Block (Hassas)", "Bandit veya silahlı düşman saldırısında blok tutar", function()
	refreshTouchButtons()
	if not Config.AutoBlock and not Config.AutoParry and not Config.SmartCombat then releaseBlock() end
end)
bindDropdown(tCombat, "TargetMode", "Target Mode (PvP/NPC)", TargetConfig.TargetModes, refreshNPCs)
bindToggle(tCombat, "FacingFilter", "Facing Dot Filter", "Sadece sana dönük saldırılarda blok/parry atar")
bindToggle(tCombat, "AnimAutoLearn", "Anim ID Auto-Learner", "Yeni saldırı animasyonlarını Log ve Console'a yazar")
bindToggle(tCombat, "AutoSmartDash", "Auto Smart Dash (Mesafe/Kaçış)", "Takip menzilinde enerji >= %25 ise mesafe kapatır; posture >= %78 veya Feint'te kaçar", refreshTouchButtons)
bindToggle(tCombat, "DashOnAttack", "Dash Dodge (Saldırı/Feint Kaçış)", "Posture kritikse veya Feint gelirse kaçış Dash'i kullanır", refreshTouchButtons)
bindSlider(tCombat, "DashCooldown", "Dash Cooldown (s)", "Otomatik Dash bekleme süresi", 0.40, 3.0, 0.05)
bindToggle(tCombat, "AutoEquipWeapon", "Auto Equip Weapon", "Silah elinde değilse otomatik kuşanır")
bindToggle(tCombat, "AutoSkill", "Auto Skill (Akıllı Pencere)", "Elinde kılıç varken ve düşman açık verdiğinde combat skillerini kullanır", scanCombatButtonsAndSkills)
bindToggle(tCombat, "MobileSafeMode", "Mobile Safe Mode", "PC tuş simülasyonunu kapatır", releaseBlock)
bindSlider(tCombat, "DetectionRange", "Detection Range (studs)", "Düşman algılama ve takip Dash mesafesi", 8, 45, 0.5)
bindSlider(tCombat, "MeleeRange", "Melee Range (studs)", "Yakın saldırı ve blok/parry mesafesi", 4, 18, 0.5)
bindSlider(tCombat, "BlockHoldDuration", "Block Hold Duration (s)", "Blok tutma süresi", 0.22, 1.0, 0.05)

tCombat:Button({
	Title = "Dash Now",
	Desc = "Manuel olarak anında Dash atar",
	Callback = function() doSmartDash(true, "DASH", false) end,
})

tCombat:Button({
	Title = "Unstick / Release Block",
	Desc = "Takılı kalan bloğu anında bırakır",
	Callback = function()
		releaseBlock()
		notifyUser("Combat", "Blok bırakıldı", 2, "shield-off")
	end,
})

-- SKILLS & ESP TAB
bindToggle(tSkills, "OnlyCombatSkills", "Only Combat Skills", "Normal/utility yetenekleri eleyip sadece combat skillerini kullanır", scanCombatButtonsAndSkills)
bindToggle(tSkills, "BanditESP", "Slim Bandit ESP", "Yeni doğanlar dahil haydutların mesafe ve canını gösterir", function(v)
	if v then refreshNPCs() end
	updateBanditESP()
end)
bindToggle(tSkills, "QuickSkillBar", "Right Race Skill Bar", "Sağ üstte sadece combat skillerini gösterir", function(v)
	if v then scanCombatButtonsAndSkills() end
	if State.QuickBarFrame then State.QuickBarFrame.Visible = v end
end)
bindDropdown(tSkills, "SkillMode", "Skill Rotation Mode", TargetConfig.SkillModes)

local initSkills = { "Cycle All" }
scanCombatButtonsAndSkills()
for _, sk in ipairs(State.ActiveCombatIds) do table.insert(initSkills, sk.Id) end
ConfigSystem.Dropdowns.SelectedSkill = bindDropdown(tSkills, "SelectedSkillId", "Selected Skill", initSkills)
bindSlider(tSkills, "SkillInterval", "Skill Interval (s)", "Skiller arası bekleme süresi", 0.5, 12, 0.5)

tSkills:Button({
	Title = "Refresh Combat Skills & NPCs",
	Desc = "Combat skillerini ve yeni doğan NPC'leri hemen tarar",
	Callback = function()
		runFiveMinuteSweep("Manual")
		notifyUser("Skills", "Combat skilleri yenilendi (" .. #State.ActiveCombatIds .. ")", 2, "sparkles")
	end,
})

-- FISHING TAB
bindToggle(tFish, "AutoFishFarm", "AUTO FARM FISH", "Otomatik olta atar, tutar ve satar")
bindToggle(tFish, "AutoUpgradeRod", "Auto Upgrade Rod", "Ryo yettikçe Takeshi'den üst oltayı alır ve kuşanır")
bindToggle(tFish, "AutoHoverFish", "Hover At FishPrompt", "Balık noktasının üstünde sabit durur", function(v)
	if not v then clearFishHold() end
end)
bindSlider(tFish, "FishSellLimit", "Auto Sell Limit", "Bu sayıya ulaşınca Takeshi'ye satar", 1, 20, 1)
bindSlider(tFish, "EnergyResetPercent", "Energy Reset %", "Enerji bu yüzdede iken satıp sıfırlar", 5, 50, 1)

tFish:Button({
	Title = "Sell All Fish Now",
	Desc = "Envanterdeki tüm balıkları hemen satar",
	Callback = function() spawnLoop(sellAllFishNow) end,
})

-- CONFIG & SYSTEM TAB
bindToggle(tCfg, "AntiAFK", "Anti-AFK Protection", "20 dakikalık hareketsizlik atmasını engeller")
bindToggle(tCfg, "LagOptimization", "Auto Lag Optimizer (FPS Boost)", "Açılışta otomatik başlar; çimen, gölge ve efektleri temizler", function(v)
	applyDeepLagOptimization(v)
	notifyUser("Lag Optimizer", v and "Aktif edildi! (FPS Boost)" or "Kapatıldı", 2, "zap")
end)
bindToggle(tCfg, "Disable3DRender", "Disable 3D Render (AFK Max FPS)", "AFK farm yaparken ekranı kapatıp GPU kullanımını sıfırlar", function(v)
	pcall(function() RunService:Set3dRenderingEnabled(not v) end)
end)
bindToggle(tCfg, "AutoSave", "Auto Save Config", "Her değişiklikte ayarları otomatik kaydeder")
bindToggle(tCfg, "AutoLoadLastConfig", "Auto Load Last Config", "Açılışta son kullanılan profili otomatik yükler")
bindDropdown(tCfg, "Theme", "UI Theme", TargetConfig.Themes, function(themeName)
	if type(WindUI.SetTheme) == "function" then pcall(WindUI.SetTheme, WindUI, themeName) end
end)

ConfigSystem.UIControls.KeyParry = tCfg:Dropdown({
	Title = "Parry / Block Key",
	Values = { "F", "R", "Q", "E", "Z", "X", "C", "V" },
	Value = Config.Keys.Parry,
	Callback = function(v) Config.Keys.Parry = tostring(v); scheduleAutoSave() end,
})
ConfigSystem.UIControls.KeyHeavy = tCfg:Dropdown({
	Title = "Heavy Attack Key",
	Values = { "R", "F", "Q", "E", "Z", "X", "C", "V" },
	Value = Config.Keys.Heavy,
	Callback = function(v) Config.Keys.Heavy = tostring(v); scheduleAutoSave() end,
})
ConfigSystem.UIControls.KeyDash = tCfg:Dropdown({
	Title = "Dash Key",
	Values = { "Q", "R", "F", "E", "Z", "X", "C", "V" },
	Value = Config.Keys.Dash,
	Callback = function(v) Config.Keys.Dash = tostring(v); scheduleAutoSave() end,
})

scanConfigs()
ConfigSystem.Dropdowns.SavedConfig = tCfg:Dropdown({
	Title = "Saved Config Profile",
	Values = ConfigSystem.Presets,
	Value = ConfigSystem.Selected,
	Callback = function(p) ConfigSystem.Selected = tostring(p) end,
})

tCfg:Input({
	Title = "New Profile Name",
	Placeholder = "Örn: PvP_Main",
	Value = "",
	Callback = function(t) ConfigSystem.SaveNameInput = tostring(t or "") end,
})

tCfg:Button({
	Title = "Save Config",
	Desc = "Aktif ayarları seçili veya girilen profile kaydeder",
	Callback = function()
		local _, msg = saveConfigPreset(ConfigSystem.SaveNameInput ~= "" and ConfigSystem.SaveNameInput or ConfigSystem.Selected, false)
		notifyUser("Config", msg, 2, "save")
	end,
})

tCfg:Button({
	Title = "Load Selected Config",
	Desc = "Seçili profili yükler ve UI'yı günceller",
	Callback = function()
		local okL, msg = loadConfigPreset(ConfigSystem.Selected)
		notifyUser("Config", msg, 2, okL and "check" or "alert-triangle")
	end,
})

tCfg:Button({
	Title = "Delete Selected Config",
	Desc = "Seçili profili siler",
	Callback = function()
		local okD, msg = deleteConfigPreset(ConfigSystem.Selected)
		notifyUser("Config", msg, 2, okD and "trash" or "alert-triangle")
	end,
})

tCfg:Button({
	Title = "Reset Defaults",
	Desc = "Tüm ayarları varsayılana döndürür",
	Callback = resetConfigDefaults,
})

tCfg:Button({
	Title = "Unload Hub",
	Desc = "Hub'ı temizleyip kapatır",
	Callback = unloadHub,
})

-- ============================================================================
-- BAŞLATMA VE ANA DÖNGÜLER
-- ============================================================================
if LP then
	addConn(LP.Idled:Connect(function()
		if not State.Running or not Config.AntiAFK then return end
		pcall(function()
			local cam = Workspace.CurrentCamera
			if cam then
				cam.CFrame = cam.CFrame * CFrame.Angles(0, 0.0015, 0)
				task.delay(0.08, function()
					if State.Running and Workspace.CurrentCamera then
						pcall(function()
							Workspace.CurrentCamera.CFrame = Workspace.CurrentCamera.CFrame * CFrame.Angles(0, -0.0015, 0)
						end)
					end
				end)
			end
		end)
	end))
end

local function hookCharWeapons(char)
	if not char then return end
	refreshTouchButtons()
	task.delay(0.6, scanCombatButtonsAndSkills)
	addConn(char.ChildAdded:Connect(function(ch)
		if State.Running and ch:IsA("Tool") then task.delay(0.15, refreshTouchButtons) end
	end))
	addConn(char.ChildRemoved:Connect(function(ch)
		if State.Running and ch:IsA("Tool") and not hasCharacterWeapon(char) then
			releaseBlock()
		end
	end))
end

if LP.Character then hookCharWeapons(LP.Character) end
addConn(LP.CharacterAdded:Connect(function(c)
	if State.Running then
		State.Casting = false; State.Selling = false; setSprintState(false); clearFishHold(); hookCharWeapons(c)
	end
end))

local dataFld = LP:FindFirstChild(TargetConfig.Paths.DataFolder)
if dataFld then
	addConn(dataFld:GetAttributeChangedSignal(TargetConfig.Attributes.Race):Connect(function()
		if State.Running then task.delay(0.4, scanCombatButtonsAndSkills) end
	end))
end

addConn(Players.PlayerRemoving:Connect(function(plr)
	if plr == LP and Config.AutoSave then
		pcall(saveConfigPreset, ConfigSystem.Selected, true)
	end
end))

addConn(Workspace.DescendantAdded:Connect(function(desc)
	if not State.Running then return end
	if desc:IsA("Model") then
		task.defer(function()
			if State.Running and desc.Parent then registerPossibleNPC(desc) end
		end)
	elseif (desc:IsA("Humanoid") or desc.Name == "HumanoidRootPart") and desc.Parent and desc.Parent:IsA("Model") then
		task.defer(function()
			if State.Running and desc.Parent then registerPossibleNPC(desc.Parent) end
		end)
	end
end))

refreshNPCs()
buildQuickSkillBar(safeUIParent())

local configLoaded = false
if hasFS() and Config.AutoLoadLastConfig then
	local okL, last = pcall(function() return readfile(TargetConfig.Config.LastFile) end)
	local targetProf = (okL and type(last) == "string" and last ~= "") and last or TargetConfig.Config.DefaultProfile
	local loaded, msg = loadConfigPreset(targetProf)
	if loaded then
		configLoaded = true
		notifyUser("Auto Load", msg, 2.5, "check-circle")
	end
end

if Config.LagOptimization and not LagOpt.Active then
	applyDeepLagOptimization(true)
	if not configLoaded then
		notifyUser("Auto Lag Optimizer", "FPS Boost otomatik başlatıldı!", 2.5, "zap")
	end
end

addConn(RunService.RenderStepped:Connect(function(dt)
	if not State.Running then return end
	pcall(stepSubtleAimAndCam, dt)
end))

local fpsFrames, fpsLast = 0, os.clock()
addConn(RunService.Heartbeat:Connect(function(dt)
	if not State.Running then return end
	fpsFrames += 1
	local now = os.clock()
	local elapsed = now - fpsLast
	if elapsed >= 1.0 then
		State.FPS = math.floor(fpsFrames / elapsed + 0.5)
		fpsFrames = 0
		fpsLast = now
	end
end))

spawnLoop(function()
	while State.Running do
		stepCombat()
		task.wait(0.025)
	end
end)

spawnLoop(runFishingLoop)

spawnLoop(function()
	while State.Running do
		task.wait(2.5)
		if State.Running then
			refreshNPCs()
			if Config.QuickSkillBar then scanCombatButtonsAndSkills() end
		end
	end
end)

spawnLoop(function()
	while State.Running do
		task.wait(math.max(1, State.NextSweepAt - os.clock()))
		if State.Running and os.clock() >= State.NextSweepAt then runFiveMinuteSweep("Auto 5m") end
	end
end)

spawnLoop(function()
	while State.Running do
		if Config.BanditESP then pcall(updateBanditESP) end
		pcall(updateQuickBarCooldowns)
		task.wait(0.25)
	end
end)

spawnLoop(function()
	while State.Running do
		task.wait(0.9)
		if not State.Running then break end
		local remSweep = math.max(0, math.ceil(State.NextSweepAt - os.clock()))
		local combatTxt = string.format("AI:%s (%d foe) | %s (%s %.1fm)\nRace:%s (%d sk) | FPS:%d | Ping:%dms | Sweep:%ds",
			State.AIMode, State.NearbyEnemyCount, State.Status, State.TargetName, State.TargetDist, State.CurrentRace, #State.ActiveCombatIds, State.FPS, State.PingMs, remSweep)
		setParagraphText(State.StatusPara, "Combat Status", combatTxt)

		local fishTxt = string.format("%s | Role: %s\nFish: %d (Val: %d) | Ryo: %d | Energy: %d%%",
			State.FishStatus, State.RoleLabel, State.FishCount, State.BagValue, State.CurrentRyo, State.EnergyPct)
		setParagraphText(State.FishPara, "Fishing Status", fishTxt)
	end
end)
