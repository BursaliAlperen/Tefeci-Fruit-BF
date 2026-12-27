--!native
-- TH_BF_Combat_Smart_v3.lua | Smart Anti-Stun + Auto Dash/M1 + Intelligent Evade
-- Original Logic Preserved | New Mechanics Added | UI Enhanced

local P = game:GetService("Players")
local R = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local U = game:GetService("UserInputService")
local W = game:GetService("Workspace")
local TS = game:GetService("TweenService")
local HS = game:GetService("HttpService")
local VU = game:GetService("VirtualUser")
local L = game:GetService("Lighting")
local SS = game:GetService("SoundService")
local LP = P.LocalPlayer
local Cam = W.CurrentCamera

-- Environment Capability Detection
local VIM = nil; pcall(function() VIM = game:GetService("VirtualInputManager") end)
local hasKP = typeof(keypress) == "function" and typeof(keyrelease) == "function"
local hasM1 = typeof(mouse1click) == "function"
local hasHM = typeof(hookmetamethod) == "function"
local hasWF = typeof(writefile) == "function"
local hasRF = typeof(readfile) == "function"
local hasCC = typeof(newcclosure) == "function"

-- Color Palette
local C = {
    sh = Color3.fromRGB(6, 4, 3), ink = Color3.fromRGB(14, 10, 7),
    dp = Color3.fromRGB(22, 16, 11), dk = Color3.fromRGB(34, 25, 17),
    md = Color3.fromRGB(48, 36, 25), lt = Color3.fromRGB(66, 50, 35),
    hz = Color3.fromRGB(28, 22, 17), tx = Color3.fromRGB(248, 238, 218),
    td = Color3.fromRGB(190, 175, 150), br = Color3.fromRGB(150, 108, 68),
    bh = Color3.fromRGB(200, 130, 74), pp = Color3.fromRGB(232, 148, 72),
    ph = Color3.fromRGB(248, 168, 88), wh = Color3.fromRGB(255, 255, 255),
    rd = Color3.fromRGB(235, 85, 85), gr = Color3.fromRGB(120, 215, 140),
    yl = Color3.fromRGB(245, 215, 90),
}

-- Configuration State (Extended)
local Cf = {
    AutoPvP = false, SilentAim = false, Aimbot = false, PerfectAim = true,
    AimMode = "FOV", FOVCircle = true, FOVSize = 320, FOVMode = "Middle", AimRange = 250,
    AutoSkills = false, AutoDodge = false, AutoDash = false, SmartEvade = false, SmartJump = true,
    TargetMode = "Any", HumanEngine = true, ReactionMin = 120, ReactionMax = 280,
    AimJitter = true, HumanErrors = 5,
    AutoV4 = false, RaceV3 = false, RaceV4 = false, V4A = "Extremely Vulcan", V4B = "Flash Step",
    AutoBuso = false, AutoKen = false, Fullbody = false,
    WalkOnWater = false, InfJump = false, AntiAFK = true,
    ESP = false, ESPHL = true, ESPBox = true, ESPName = true, ESPHP = true, ESPMax = 300,
    GuiKey = Enum.KeyCode.RightShift, PanicKey = Enum.KeyCode.End,
    EscapeHP = 20, EvadeAgg = 60, Hitbox = "Head",
    AutoLagReduce = true, LowGraphics = false, HideVFX = false,
    AutoStart = false, ChristmasMode = true, ChristmasMusic = false,
    -- NEW: Smart Mechanics
    AntiStun = true,       -- Auto recover from ragdoll/freeze
    AutoM1 = true,         -- Continuous M1 spam when in range
    SmartDashChase = true, -- Dash towards target if far
    SmartRetreat = true,   -- Run away if HP low or outnumbered
}

local CfgPath = "TefeciHub_Combat_Smart_v3.json"

-- Runtime State
local St = {
    safe = false, tgt = nil, es = {}, threat = 0, lastT = 0, status = "Idle", run = true,
    rem = {}, mode = "IDLE", evVec = Vector3.zero, evExp = 0, lastD = 0, lastJ = 0,
    combo = false, allies = {}, lastEq = 0, fps = 60, ping = 0, npcs = {},
    remoteReady = false,
    stunTimer = 0, -- Track stun duration
    lastPos = Vector3.zero, -- For freeze detection
}

-- Math & Utility Helpers
local function now() return tick() end
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
local function gauss(m, s)
    local u1, u2 = math.random(), math.random()
    if u1 < 1e-10 then u1 = 1e-10 end
    return m + s * math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2)
end

-- Remote Binding (Verified)
local function bindKnownRemotes()
    St.rem = {}
    local remotes = RS:FindFirstChild("Remotes")
    if not remotes then St.remoteReady = false; return 0 end
    local commF = remotes:FindFirstChild("CommF_")
    if commF and commF:IsA("RemoteFunction") then St.rem.CommF_ = commF end
    St.remoteReady = St.rem.CommF_ ~= nil
    return St.remoteReady and 1 or 0
end

local function getRem(pat)
    if not St.remoteReady then return nil end
    for n, r in pairs(St.rem) do if n:match(pat) then return r end end
end

-- Spatial & Entity Helpers
local ov = OverlapParams.new()
pcall(function() ov.FilterType = Enum.RaycastFilterType.Blacklist end)
ov.MaxParts = 180

local function nearParts(rad)
    local ch = LP.Character
    local rt = ch and ch:FindFirstChild("HumanoidRootPart")
    if not rt then return {} end
    ov.FilterDescendantsInstances = {ch}
    local ok, ps = pcall(function() return W:GetPartBoundsInRadius(rt.Position, rad, ov) end)
    return ok and ps or {}
end

local function inSafe()
    local ch = LP.Character
    if not ch then return false end
    if ch.GetAttribute and ch:GetAttribute("InSafeZone") == true then return true end
    if ch:FindFirstChildOfClass("ForceField") then return true end
    return false
end

local wlCache = {}
local function isWhite(plr)
    if plr == LP then return true end
    if St.allies[plr.UserId] then return true end
    if wlCache[plr.UserId] ~= nil then return wlCache[plr.UserId] end
    local w = false
    local okA, a = pcall(function() return plr:GetAttribute("Ally") or plr:GetAttribute("Teammate") end)
    if okA and a == true then w = true end
    if not w then
        local okF, res = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
        if okF and res then w = true end
    end
    if not w and plr.Team and LP.Team and plr.Team == LP.Team then w = true end
    wlCache[plr.UserId] = w
    return w
end

local function getMP(rt)
    local hum = rt:FindFirstChildOfClass("Humanoid")
    local root = rt:FindFirstChild("HumanoidRootPart")
    if not hum or hum.Health <= 0 or not root then return nil end
    return {hum = hum, root = root, head = rt:FindFirstChild("Head"), torso = rt:FindFirstChild("UpperTorso") or rt:FindFirstChild("Torso"), model = rt}
end

local function w2s(pos)
    local rel = Cam.CFrame:PointToObjectSpace(pos)
    if rel.Z >= 0 then return nil end
    local vp = Cam.ViewportSize
    local sc = vp.Y / (2 * math.tan(math.rad(Cam.FieldOfView) / 2))
    return Vector2.new(vp.X / 2 + (rel.X / -rel.Z) * sc, vp.Y / 2 - (rel.Y / -rel.Z) * sc)
end

-- ESP System (Preserved)
local ED = {}
local EP = nil
local function getEP()
    if EP and EP.Parent then return EP end
    local sg = Instance.new("ScreenGui")
    sg.Name = "TefeciESP_V3"; sg.ResetOnSpawn = false; sg.DisplayOrder = 10
    local ok = pcall(function() sg.Parent = game:GetService("CoreGui") end)
    if not ok or not sg.Parent then pcall(function() sg.Parent = LP:WaitForChild("PlayerGui") end) end
    EP = sg
    return sg
end

local function delESP(key)
    local d = ED[key]
    if not d then return end
    for _, v in pairs(d) do pcall(function() v:Destroy() end) end
    ED[key] = nil
end

local function makeESP(key)
    local d = ED[key]
    if d then return d end
    d = {}
    local par = getEP()
    if Cf.ESPHL then
        local h = Instance.new("Highlight")
        h.FillColor = C.rd; h.OutlineColor = C.wh
        h.FillTransparency = 0.7; h.OutlineTransparency = 0
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = par; d.hl = h
    end
    if Cf.ESPBox then
        local b = Instance.new("BoxHandleAdornment")
        b.Size = Vector3.new(4, 5, 4); b.AlwaysOnTop = true
        b.Transparency = 0.4; b.Color3 = C.rd; b.ZIndex = 5
        b.Parent = par; d.box = b
    end
    if Cf.ESPName or Cf.ESPHP then
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 150, 0, 46); bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true; bb.MaxDistance = Cf.ESPMax + 50
        bb.Parent = par; d.bb = bb
        if Cf.ESPName then
            local n = Instance.new("TextLabel", bb)
            n.Size = UDim2.new(1, 0, 0, 18); n.BackgroundTransparency = 1
            n.TextColor3 = C.wh; n.TextStrokeTransparency = 0
            n.TextStrokeColor3 = C.ink; n.Font = Enum.Font.GothamBold; n.TextSize = 13
            d.nm = n
        end
        if Cf.ESPHP then
            local bg = Instance.new("Frame", bb)
            bg.Size = UDim2.new(1, -20, 0, 8); bg.Position = UDim2.new(0, 10, 0, 20)
            bg.BackgroundColor3 = C.dk; bg.BorderSizePixel = 0
            Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)
            local fl = Instance.new("Frame", bg)
            fl.Size = UDim2.new(1, 0, 1, 0); fl.BackgroundColor3 = C.gr; fl.BorderSizePixel = 0
            Instance.new("UICorner", fl).CornerRadius = UDim.new(1, 0)
            d.hp = fl
            local dl = Instance.new("TextLabel", bb)
            dl.Size = UDim2.new(1, 0, 0, 14); dl.Position = UDim2.new(0, 0, 0, 30)
            dl.BackgroundTransparency = 1; dl.TextColor3 = C.yl
            dl.TextStrokeTransparency = 0; dl.TextStrokeColor3 = C.ink
            dl.Font = Enum.Font.GothamBold; dl.TextSize = 10
            d.ds = dl
        end
    end
    ED[key] = d
    return d
end

local function hideD(d)
    if d.hl then d.hl.Enabled = false end
    if d.box then d.box.Adornee = nil; d.box.Visible = false end
    if d.bb then d.bb.Enabled = false end
end

local function updESP()
    if not Cf.ESP then
        for _, d in pairs(ED) do hideD(d) end
        return
    end
    local ch0 = LP.Character
    local mp = ch0 and getMP(ch0)
    local myPos = mp and mp.root.Position or Vector3.zero
    local tg = St.tgt
    local seen = {}
    for _, plr in ipairs(P:GetPlayers()) do
        if plr == LP or isWhite(plr) then
            if ED[plr] then delESP(plr) end
        else
            local ch = plr.Character
            local pt = ch and getMP(ch)
            local d = ED[plr]
            if not pt then
                if d then hideD(d) end
            else
                local dist = (pt.root.Position - myPos).Magnitude
                if dist <= Cf.ESPMax then
                    seen[plr] = true
                    d = makeESP(plr)
                    local isT = tg and tg.plr == plr
                    local col = isT and C.yl or C.rd
                    if d.hl then pcall(function() d.hl.Adornee = pt.model; d.hl.Enabled = true; d.hl.FillColor = col end) end
                    if d.box then pcall(function() d.box.Adornee = pt.root; d.box.Color3 = col; d.box.Visible = true end) end
                    if d.bb then pcall(function() d.bb.Adornee = pt.head or pt.root; d.bb.Enabled = true end) end
                    if d.nm then
                        d.nm.Text = plr.Name .. " [" .. math.floor(pt.hum.Health) .. "]"
                        d.nm.TextColor3 = isT and C.yl or C.wh
                    end
                    if d.hp then
                        local hr = clamp(pt.hum.Health / pt.hum.MaxHealth, 0, 1)
                        d.hp.Size = UDim2.new(hr, 0, 1, 0)
                        d.hp.BackgroundColor3 = hr > 0.5 and C.gr or (hr > 0.25 and C.yl or C.rd)
                    end
                    if d.ds then d.ds.Text = string.format("%.0fm", dist) end
                elseif d then
                    hideD(d)
                end
            end
        end
    end
    for _, pt in ipairs(St.npcs) do
        local key = "npc_" .. tostring(pt.model:GetDebugId())
        local d = ED[key]
        local dist = (pt.root.Position - myPos).Magnitude
        if dist <= Cf.ESPMax then
            seen[key] = true
            d = makeESP(key)
            local isT = tg and tg.model == pt.model
            local col = isT and C.yl or C.gr
            if d.hl then pcall(function() d.hl.Adornee = pt.model; d.hl.Enabled = true; d.hl.FillColor = col end) end
            if d.box then pcall(function() d.box.Adornee = pt.root; d.box.Color3 = col; d.box.Visible = true end) end
            if d.bb then pcall(function() d.bb.Adornee = pt.head or pt.root; d.bb.Enabled = true end) end
            if d.nm then
                d.nm.Text = pt.model.Name .. " [" .. math.floor(pt.hum.Health) .. "]"
                d.nm.TextColor3 = isT and C.yl or C.wh
            end
            if d.hp then
                local hr = clamp(pt.hum.Health / pt.hum.MaxHealth, 0, 1)
                d.hp.Size = UDim2.new(hr, 0, 1, 0)
                d.hp.BackgroundColor3 = hr > 0.5 and C.gr or (hr > 0.25 and C.yl or C.rd)
            end
            if d.ds then d.ds.Text = string.format("%.0fm", dist) end
        elseif d then
            hideD(d)
        end
    end
    for k, d in pairs(ED) do
        if not seen[k] and typeof(k) ~= "Instance" then hideD(d) end
    end
end
P.PlayerRemoving:Connect(function(plr) delESP(plr) end)

-- FOV Circle
local fovF, fovSG = nil, nil
local function updFOV()
    if not Cf.FOVCircle then
        if fovF then fovF.Visible = false end
        return
    end
    if not fovSG or not fovSG.Parent then
        local sg = Instance.new("ScreenGui")
        sg.Name = "TefeciFOV_V3"; sg.ResetOnSpawn = false; sg.DisplayOrder = 11
        local ok = pcall(function() sg.Parent = game:GetService("CoreGui") end)
        if not ok or not sg.Parent then pcall(function() sg.Parent = LP:WaitForChild("PlayerGui") end) end
        fovSG = sg
    end
    if not fovF or not fovF.Parent then
        fovF = Instance.new("Frame")
        fovF.BackgroundTransparency = 1; fovF.BorderSizePixel = 0
        fovF.AnchorPoint = Vector2.new(0.5, 0.5); fovF.ZIndex = 1
        fovF.Parent = fovSG
        Instance.new("UICorner", fovF).CornerRadius = UDim.new(1, 0)
        local st = Instance.new("UIStroke", fovF)
        st.Color = C.yl; st.Thickness = 2; st.Transparency = 0.35
    end
    fovF.Visible = true
    fovF.Size = UDim2.new(0, Cf.FOVSize, 0, Cf.FOVSize)
    if Cf.FOVMode == "Mouse" then
        local m = U:GetMouseLocation()
        fovF.Position = UDim2.new(0, m.X, 0, m.Y)
    else
        local vp = Cam.ViewportSize
        fovF.Position = UDim2.new(0, vp.X / 2, 0, vp.Y / 2)
    end
end

local function inFOV(pos)
    if not Cf.SilentAim and not Cf.Aimbot then return true end
    if Cf.AimMode == "360" then return true end
    local sc = w2s(pos)
    if not sc then return false end
    local ctr
    if Cf.FOVMode == "Mouse" then
        local m = U:GetMouseLocation(); ctr = Vector2.new(m.X, m.Y)
    else
        local vp = Cam.ViewportSize; ctr = Vector2.new(vp.X / 2, vp.Y / 2)
    end
    return (sc - ctr).Magnitude <= Cf.FOVSize * 0.5
end

-- Targeting & Threat Assessment
local function getES(plr)
    local s = St.es[plr]
    if not s then
        s = {vel = Vector3.zero, pos = Vector3.zero, th = 0, dash = 0, hpg = 0, large = false, air = false, hasT = false}
        St.es[plr] = s
    end
    return s
end

local function updES(plr, pt)
    local s = getES(plr)
    local ch0 = LP.Character
    local mp = ch0 and getMP(ch0)
    if not mp then return end
    local vel = pt.root.AssemblyLinearVelocity or Vector3.zero
    local toMe = mp.root.Position - pt.root.Position
    local dist = toMe.Magnitude
    s.air = (pt.root.Position.Y - mp.root.Position.Y) > 3
    local tl = pt.model:FindFirstChildOfClass("Tool")
    s.hasT = tl ~= nil
    if tl then
        local tn = tl.Name:lower()
        if tn:find("dragon") or tn:find("kitsune") or tn:find("trex") or tn:find("t-rex") or tn:find("mammoth") or tn:find("buddha") or tn:find("gas") then
            s.large = true
        end
    end
    local look = pt.root.CFrame.LookVector
    local fac = (dist > 0.1) and toMe.Unit:Dot(look) or 0
    if (vel - s.vel).Magnitude > 40 and vel.Magnitude > 30 and dist > 0.5 and vel.Unit:Dot(toMe.Unit) > 0.4 then s.dash = now() end
    s.hpg = pt.hum.Health
    local th = 0
    if s.hasT and dist < 15 and fac > 0.6 then th = th + 0.45 end
    if s.hasT and dist < 30 and fac > 0.75 then th = th + 0.25 end
    if now() - s.dash < 0.4 then th = th + 0.5 end
    s.th = clamp(th, 0, 1)
    s.vel = vel; s.pos = pt.root.Position
end

local function findP()
    local ch0 = LP.Character
    local mp = ch0 and getMP(ch0)
    if not mp then return nil end
    local best, bs = nil, 0
    for _, plr in ipairs(P:GetPlayers()) do
        if plr ~= LP and not isWhite(plr) then
            local ch = plr.Character
            local pt = ch and getMP(ch)
            if pt then
                local d = (pt.root.Position - mp.root.Position).Magnitude
                if d <= Cf.AimRange and d < 150 and ((not (Cf.SilentAim or Cf.Aimbot)) or inFOV(pt.root.Position)) then
                    local sc = 100 - d
                    local hr = pt.hum.Health / pt.hum.MaxHealth
                    if hr < 0.4 then sc = sc + 40 end
                    local es = St.es[plr]
                    if es and es.th > 0.3 then sc = sc + 30 end
                    if sc > bs then
                        bs = sc
                        best = {plr = plr, hum = pt.hum, root = pt.root, head = pt.head, torso = pt.torso, model = pt.model, isP = true}
                    end
                end
            end
        end
    end
    return best
end

local function findT()
    local ch0 = LP.Character
    local mp = ch0 and getMP(ch0)
    if not mp then return nil end
    local best, bt = nil, 0
    for _, plr in ipairs(P:GetPlayers()) do
        if plr ~= LP and not isWhite(plr) then
            local ch = plr.Character
            local pt = ch and getMP(ch)
            if pt then
                local es = St.es[plr]
                if es and es.th > bt and es.th > 0.35 then
                    local d = (pt.root.Position - mp.root.Position).Magnitude
                    if d < 60 and ((not (Cf.SilentAim or Cf.Aimbot)) or inFOV(pt.root.Position)) then
                        bt = es.th
                        best = {plr = plr, hum = pt.hum, root = pt.root, head = pt.head, torso = pt.torso, model = pt.model, isP = true}
                    end
                end
            end
        end
    end
    return best
end

local function findN()
    local ch0 = LP.Character
    local mp = ch0 and getMP(ch0)
    if not mp then return nil end
    local seen = {}
    local best, bd = nil, math.min(80, Cf.AimRange)
    local list = {}
    for _, pt in ipairs(nearParts(bd)) do
        local m = pt.Parent
        if m and not seen[m] and m:IsA("Model") and not P:GetPlayerFromCharacter(m) then
            seen[m] = true
            local p = getMP(m)
            if p then
                table.insert(list, p)
                local d = (p.root.Position - mp.root.Position).Magnitude
                if d < bd then
                    bd = d
                    best = {hum = p.hum, root = p.root, head = p.head, torso = p.torso, model = p.model, isP = false}
                end
            end
        end
    end
    St.npcs = list
    return best
end

local function selT()
    local th = findT()
    if th then St.lastT = now() return th end
    if Cf.TargetMode == "Threat" then return nil end
    local pl = findP()
    if pl then return pl end
    if Cf.TargetMode == "Any" then return findN() end
    return nil
end

-- Aim Mechanics
local function pickHB(t)
    if Cf.Hitbox == "Head" and t.head and t.head.Parent then return t.head end
    if t.torso and t.torso.Parent then return t.torso end
    if t.head and t.head.Parent then return t.head end
    return t.root
end

local function aimAt(t, ovT)
    if not t then return nil end
    local hb = pickHB(t)
    if not hb or not hb.Parent then return nil end
    local ch0 = LP.Character
    local mp = ch0 and getMP(ch0)
    if not mp then return nil end
    local ok, pos, vel = pcall(function() return hb.Position, hb.AssemblyLinearVelocity or Vector3.zero end)
    if not ok then return nil end
    local d = (pos - mp.root.Position).Magnitude
    local tr = ovT or clamp(d / 200, 0.05, 0.45)
    pos = pos + vel * tr
    if Cf.PerfectAim and d > 30 then pos = pos + Vector3.new(0, 0.5, 0) end
    if Cf.AimJitter and not Cf.PerfectAim and Cf.HumanEngine then
        local j = 0.015; pos = pos + Vector3.new(gauss(0, j), gauss(0, j), gauss(0, j))
    end
    return pos
end

local function aimCF(o, tp)
    local d = tp - o
    if d.Magnitude < 0.01 then return CFrame.new(o) end
    local r = d:Cross(Vector3.new(0, 1, 0))
    if r.Magnitude < 0.01 then r = Vector3.new(1, 0, 0) end
    r = r.Unit
    local u = r:Cross(d.Unit).Unit
    return CFrame.fromMatrix(o, r, u, -d.Unit)
end

local oldNC
local function instSA()
    if not hasHM then return end
    local cc = hasCC and newcclosure or function(f) return f end
    pcall(function()
        oldNC = hookmetamethod(game, "__namecall", cc(function(self, ...)
            local m = getnamecallmethod()
            if (m == "FireServer" or m == "InvokeServer") and Cf.SilentAim and not St.safe then
                local t = St.tgt
                if t and t.hum and t.hum.Health > 0 then
                    local ap = aimAt(t)
                    if ap then
                        local rt = LP.Character and LP.Character.HumanoidRootPart
                        local lc = aimCF(rt and rt.Position or Vector3.zero, ap)
                        local args = table.pack(...)
                        local found = false
                        for i = 1, args.n do
                            local v = args[i]; local tv = typeof(v)
                            if tv == "Vector3" then args[i] = ap; found = true
                            elseif tv == "CFrame" then args[i] = lc; found = true
                            elseif tv == "table" then
                                for k, sv in pairs(v) do
                                    local stv = typeof(sv)
                                    if stv == "Vector3" then v[k] = ap; found = true
                                    elseif stv == "CFrame" then v[k] = lc; found = true end
                                end
                            end
                        end
                        if found then return oldNC(self, table.unpack(args, 1, args.n)) end
                    end
                end
            end
            return oldNC(self, ...)
        end))
    end)
end

local function updAimbot()
    if not Cf.Aimbot then return end
    local t = St.tgt
    if not t or not t.root then return end
    local ap = aimAt(t)
    if not ap then return end
    local cur = Cam.CFrame
    local des = CFrame.new(cur.Position, ap)
    local a = Cf.HumanEngine and (0.15 + math.random() * 0.10) or 0.20
    Cam.CFrame = cur:Lerp(des, a)
end

local function faceT(t)
    if not t then return end
    local ap = aimAt(t)
    if not ap then return end
    pcall(function()
        Cam.CFrame = CFrame.new(Cam.CFrame.Position, ap)
        local ch = LP.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.AutoRotate = true
            local rt = ch:FindFirstChild("HumanoidRootPart")
            if rt then
                local d = ap - rt.Position
                if d.Magnitude > 0.1 then
                    local fl = Vector3.new(d.X, 0, d.Z)
                    if fl.Magnitude > 0.01 then rt.CFrame = CFrame.new(rt.Position, rt.Position + fl.Unit) end
                end
            end
        end
    end)
end

-- Input Simulation
local function pKey(kn)
    local kc = Enum.KeyCode[kn]
    if not kc then return false end
    if VIM then
        if pcall(function() VIM:SendKeyEvent(true, kc, false, game) end) then
            task.wait(0.04 + math.random() * 0.03)
            pcall(function() VIM:SendKeyEvent(false, kc, false, game) end)
            return true
        end
    end
    if hasKP then
        if pcall(keypress, kc) then
            task.wait(0.04)
            pcall(keyrelease, kc)
            return true
        end
    end
    return false
end

local function m1Hit()
    if hasM1 and pcall(mouse1click) then return true end
    if VU then
        if pcall(function() VU:CaptureController(); VU:ClickButton1(Vector2.new(0, 0)) end) then return true end
        if pcall(function() VU:Button1Down(Vector2.new(0, 0), Cam.CFrame); VU:Button1Up(Vector2.new(0, 0), Cam.CFrame) end) then return true end
    end
    local ch = LP.Character
    local tl = ch and ch:FindFirstChildOfClass("Tool")
    if tl and pcall(function() tl:Activate() end) then return true end
    return false
end

local function equipT()
    local ch = LP.Character
    if not ch then return false end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    if ch:FindFirstChildOfClass("Tool") then return true end
    if now() - St.lastEq < 0.8 then return false end
    St.lastEq = now()
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return false end
    local ft, at = nil, nil
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            if not at then at = t end
            if t.Name:lower():find("fruit") or t:FindFirstChild("Fruit") then ft = t break end
        end
    end
    local eq = ft or at
    if not eq then return false end
    pcall(function() hum:EquipTool(eq) end)
    task.wait(0.25)
    return ch:FindFirstChildOfClass("Tool") ~= nil
end

local COMBO = {"Z", "X", "C", "V", "B"}
local function runCombo(t)
    if not t or not t.hum then return end
    if St.mode == "EVADE" or St.mode == "ESCAPE" then return end
    equipT()
    
    -- SMART ANTI-STUN CHECK: If we are stunned, don't waste combo, try to recover
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if hum and (hum:GetState() == Enum.HumanoidStateType.Ragdoll or hum:GetState() == Enum.HumanoidStateType.FallingDown) then
        return -- Abort combo, let AntiStun handle it
    end

    for i = 1, 4 do
        if not St.run or t.hum.Health <= 0 or St.mode == "EVADE" then return end
        faceT(t); m1Hit(); task.wait(0.30 + math.random() * 0.10)
    end
    for _, k in ipairs(COMBO) do
        if not St.run or t.hum.Health <= 0 or St.mode == "EVADE" then return end
        faceT(t); pKey(k); task.wait(0.30 + math.random() * 0.15)
    end
end

local function safeCombo(t)
    if St.combo then return end
    St.combo = true
    task.spawn(function()
        pcall(function() runCombo(t) end)
        St.combo = false
    end)
end

-- Evasion & Movement
local function evadeVec()
    local ch0 = LP.Character
    local mp = ch0 and getMP(ch0)
    if not mp then return Vector3.zero end
    local mpPos = mp.root.Position
    local tot = Vector3.zero
    for _, es in pairs(St.es) do
        if now() - es.dash < 0.5 and es.vel.Magnitude > 20 then
            local p = Vector3.new(-es.vel.Z, 0, es.vel.X)
            if p.Magnitude > 0.1 then
                p = p.Unit
                local side = p:Dot(mpPos - es.pos) > 0 and 1 or -1
                tot = tot + p * side * 12
            end
        end
    end
    if tot.Magnitude < 0.1 then return Vector3.zero end
    return tot.Unit
end

local DASH_CD = 0.5
local JUMP_CD = 0.6

local function smartDash()
    if now() - St.lastD < DASH_CD then return end
    local ch = LP.Character
    if not ch then return end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    
    -- SMART DASH CHASE: If target is far, dash TO them
    local t = St.tgt
    if Cf.SmartDashChase and t and t.root then
        local dist = (t.root.Position - ch.HumanoidRootPart.Position).Magnitude
        if dist > 25 and dist < 100 then
            local dir = (t.root.Position - ch.HumanoidRootPart.Position).Unit
            if hasKP then pcall(function() keypress(Enum.KeyCode.LeftShift) end) end
            task.wait(0.02)
            hum:Move(dir, true)
            if hasKP then pcall(function() keyrelease(Enum.KeyCode.LeftShift) end) end
            St.lastD = now()
            return
        end
    end

    -- SMART EVADE: If threat is high, dash AWAY
    local bt = 0
    for _, es in pairs(St.es) do if es.th > bt then bt = es.th end end
    if bt < 0.7 then return end
    local dir = evadeVec()
    if dir.Magnitude < 0.1 then return end
    if hasKP then pcall(function() keypress(Enum.KeyCode.LeftShift) end) end
    task.wait(0.02)
    hum:Move(dir, true)
    if hasKP then pcall(function() keyrelease(Enum.KeyCode.LeftShift) end) end
    St.lastD = now(); St.evVec = dir; St.evExp = now() + 0.3; St.mode = "EVADE"
end

local function smartJump()
    if not Cf.SmartJump then return end
    local t = St.tgt
    if not t or not t.root then return end
    local ch0 = LP.Character
    local mp = ch0 and getMP(ch0)
    if not mp then return end
    local hum = mp.hum
    local tp = t.root.Position
    local dy = tp.Y - mp.root.Position.Y
    local d = (tp - mp.root.Position).Magnitude
    local es = t.plr and St.es[t.plr] or nil
    local lg = (es and (es.large or es.air)) or (dy > 3)
    if dy > 3 and now() - St.lastJ > JUMP_CD then
        if hasKP then pcall(function() keypress(Enum.KeyCode.Space) end) end
        task.wait(0.03)
        if hasKP then pcall(function() keyrelease(Enum.KeyCode.Space) end) end
        St.lastJ = now()
    end
    if lg and d > 12 and d < 80 and now() - St.lastD > DASH_CD then
        local dir = tp - mp.root.Position
        if dir.Magnitude > 1 then dir = dir.Unit end
        if dy > 3 then dir = (dir + Vector3.new(0, 0.25, 0)).Unit end
        if hasKP then pcall(function() keypress(Enum.KeyCode.LeftShift) end) end
        task.wait(0.02)
        hum:Move(dir, true)
        if hasKP then pcall(function() keyrelease(Enum.KeyCode.LeftShift) end) end
        St.lastD = now()
    end
end

-- Haki & Abilities
local HNAMES = {
    buso = {"buso haki", "aura haki", "buso", "dark aura", "haki"},
    ken = {"observation haki", "ken haki", "ken", "observation", "instinct"},
    full = {"fullbody haki", "full body haki", "fullbody"},
}

local function findHaki(kind)
    local ns = HNAMES[kind]
    if not ns then return nil end
    for _, cont in ipairs({LP:FindFirstChild("Backpack"), LP.Character}) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if t:IsA("Tool") then
                    local n = t.Name:lower()
                    for _, s in ipairs(ns) do if n:find(s, 1, true) then return t end end
                end
            end
        end
    end
    return nil
end

local function hakiOn(kind)
    local ch = LP.Character
    if not ch then return false end
    if kind == "buso" then return ch:FindFirstChild("Buso") ~= nil or ch:FindFirstChild("Aura") ~= nil or ch:FindFirstChild("Haki") ~= nil end
    if kind == "ken" then return ch:FindFirstChild("Ken") ~= nil or ch:FindFirstChild("Observation") ~= nil end
    if kind == "full" then return ch:FindFirstChild("Fullbody") ~= nil end
    return false
end

local lastH = {buso = 0, ken = 0, full = 0, v3 = 0, v4 = 0, av4 = 0}

local function actHaki(kind)
    if now() - (lastH[kind] or 0) < 1.5 then return end
    lastH[kind] = now()
    if hakiOn(kind) then return end
    local ch = LP.Character
    if not ch then return end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local tl = findHaki(kind)
    if tl then
        local inCh = tl.Parent == ch
        if not inCh then pcall(function() hum:EquipTool(tl) end); task.wait(0.12) end
        pcall(function() tl:Activate() end)
        task.wait(0.05)
        if not inCh then pcall(function() hum:UnequipTools() end) end
    else
        if kind == "buso" or kind == "ken" then pKey("J")
        elseif kind == "full" then pKey("K") end
    end
end

local function killKenDark()
    pcall(function()
        for _, d in ipairs(L:GetDescendants()) do
            if d:IsA("ColorCorrectionEffect") or d:IsA("BlurEffect") or d:IsA("SunRaysEffect") then
                if d.Enabled then d.Enabled = false end
            end
        end
        if L.Brightness < 1.5 then L.Brightness = 2 end
    end)
    pcall(function()
        for _, d in ipairs(Cam:GetDescendants()) do
            if d:IsA("ColorCorrectionEffect") or d:IsA("BlurEffect") then
                if d.Enabled then d.Enabled = false end
            end
        end
    end)
end

local function updHaki()
    if not LP.Character then return end
    if Cf.AutoBuso then actHaki("buso") end
    if Cf.AutoKen then actHaki("ken"); killKenDark() end
    if Cf.Fullbody then actHaki("full") end
    if Cf.RaceV3 and now() - lastH.v3 > 2 then
        lastH.v3 = now()
        local r = getRem("RaceV3") or getRem("AwakenRace")
        if r then pcall(function() r:FireServer() end) else pKey("Y") end
    end
    if Cf.RaceV4 and now() - lastH.v4 > 2 then
        lastH.v4 = now()
        local r = getRem("RaceV4")
        if r then pcall(function() r:FireServer() end) else pKey("T") end
    end
end

local function toggleV4()
    if not Cf.AutoV4 then return end
    local myHum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    local t = St.tgt
    local low = (myHum and myHum.Health / myHum.MaxHealth < 0.30) or (t and t.hum and t.hum.Health / t.hum.MaxHealth < 0.40)
    if low and now() - lastH.av4 > 3 then lastH.av4 = now(); pKey("T") end
end

local function updMove()
    local ch = LP.Character
    if not ch then return end
    local rt = ch:FindFirstChild("HumanoidRootPart")
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not rt or not hum then return end
    
    -- SMART ANTI-STUN LOGIC
    if Cf.AntiStun then
        local state = hum:GetState()
        local isStunned = (state == Enum.HumanoidStateType.Ragdoll or 
                          state == Enum.HumanoidStateType.FallingDown or 
                          state == Enum.HumanoidStateType.Physics)
        
        -- Freeze detection (position not changing but not idle)
        local moved = (rt.Position - St.lastPos).Magnitude
        if moved < 0.1 and state ~= Enum.HumanoidStateType.Idle and state ~= Enum.HumanoidStateType.Running then
            St.stunTimer = St.stunTimer + 1
        else
            St.stunTimer = 0
        end
        St.lastPos = rt.Position
        
        if isStunned or St.stunTimer > 10 then
            -- Recovery Actions
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
            -- Spam jump/space to break some stuns
            if hasKP then pcall(function() keypress(Enum.KeyCode.Space) end); task.wait(0.1); pcall(function() keyrelease(Enum.KeyCode.Space) end) end
            -- Try to re-equip tool to reset animation lock
            if now() - St.lastEq > 1 then
                local tl = ch:FindFirstChildOfClass("Tool")
                if tl then pcall(function() hum:UnequipTools() end); task.wait(0.1); pcall(function() hum:EquipTool(tl) end) end
                St.lastEq = now()
            end
        end
    end

    if Cf.WalkOnWater then
        local pos = rt.Position
        if pos.Y <= 3 and pos.Y > -30 then
            local ok, hit = pcall(function()
                local rp = RaycastParams.new()
                rp.FilterDescendantsInstances = {ch}
                rp.FilterType = Enum.RaycastFilterType.Exclude
                return W:Raycast(Vector3.new(pos.X, pos.Y + 5, pos.Z), Vector3.new(0, -15, 0), rp)
            end)
            if not ok or not hit then
                local bv = rt:FindFirstChild("TefeciWV")
                if not bv then
                    bv = Instance.new("BodyVelocity")
                    bv.Name = "TefeciWV"; bv.MaxForce = Vector3.new(0, 20000, 0); bv.Parent = rt
                end
                bv.Velocity = Vector3.new(rt.AssemblyLinearVelocity.X, 3.5, rt.AssemblyLinearVelocity.Z)
            end
        else
            local bv = rt:FindFirstChild("TefeciWV")
            if bv then bv:Destroy() end
        end
    else
        local bv = rt:FindFirstChild("TefeciWV")
        if bv then bv:Destroy() end
    end
    
    if Cf.InfJump and hum:GetState() == Enum.HumanoidStateType.Freefall then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end

-- Main Combat Loop
local last = {en = 0, tg = 0, md = 0, ac = 0, hk = 0, v4 = 0, es = 0, fv = 0, mv = 0, ken = 0, wl = 0}

local function updAllE()
    for _, plr in ipairs(P:GetPlayers()) do
        if plr ~= LP and not isWhite(plr) then
            local ch = plr.Character
            local pt = ch and getMP(ch)
            if pt then updES(plr, pt) end
        end
    end
end

local function updMode()
    local ch0 = LP.Character
    local mp = ch0 and getMP(ch0)
    if not mp then St.mode = "IDLE" return end
    local hp = (mp.hum.Health / mp.hum.MaxHealth) * 100
    
    -- SMART RETREAT: If HP low, force ESCAPE mode
    if Cf.SmartRetreat and hp <= Cf.EscapeHP then 
        St.mode = "ESCAPE"
        -- Run away from nearest enemy
        local t = St.tgt
        if t and t.root then
            local dir = (mp.root.Position - t.root.Position).Unit
            mp.hum:Move(dir, true)
        end
        return 
    end
    
    if now() < St.evExp then St.mode = "EVADE" return end
    local mt = 0
    for _, es in pairs(St.es) do if es.th > mt then mt = es.th end end
    St.threat = mt
    local thr = 1 - (Cf.EvadeAgg / 100) * 0.5
    if mt > thr and Cf.SmartEvade then St.mode = "EVADE" else St.mode = "ENGAGE" end
end

local function runAct(t)
    if not t then return end
    
    -- AUTO M1 SPAM: If close enough, just spam M1 even without full combo
    if Cf.AutoM1 and not St.combo then
        local rt = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if rt then
            local d = (t.root.Position - rt.Position).Magnitude
            if d < 15 then
                faceT(t)
                m1Hit()
            end
        end
    end

    if Cf.AutoDash and t.root and not St.combo then
        local rt = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if rt then
            local d = (t.root.Position - rt.Position).Magnitude
            if d > 20 and now() - St.lastD > DASH_CD then
                local hum = LP.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    local dir = (t.root.Position - rt.Position).Unit
                    if hasKP then pcall(function() keypress(Enum.KeyCode.LeftShift) end) end
                    task.wait(0.02)
                    hum:Move(dir, true)
                    if hasKP then pcall(function() keyrelease(Enum.KeyCode.LeftShift) end) end
                    St.lastD = now()
                end
            end
        end
    end
    if Cf.SmartJump and not St.combo then pcall(smartJump) end
    if Cf.AutoDodge and t.root and not St.combo then
        local rt = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if rt then
            local d = t.root.Position - rt.Position
            if d.Magnitude > 0.1 then
                d = d.Unit
                local mv = Vector3.new(-d.Z, 0, d.X).Unit
                local hum = LP.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum:Move(mv, false) end
            end
        end
    end
    if Cf.AutoSkills or Cf.AutoPvP then safeCombo(t) end
end

local function tickCombat()
    local t = now()
    if t - last.wl > 15 then last.wl = t; wlCache = {} end
    if t - last.es > 0.1 then last.es = t; updESP() end
    if t - last.fv > 0.05 then last.fv = t; updFOV() end
    if t - last.mv > 0.15 then last.mv = t; updMove() end
    if Cf.AutoKen and t - last.ken > 0.15 then last.ken = t; killKenDark() end
    
    local sf = inSafe()
    if sf ~= St.safe then
        St.safe = sf
        if sf then
            St.status = "SAFE ZONE - paused"; St.mode = "IDLE"; St.tgt = nil; St.combo = false
            return
        else St.status = "Idle" end
    end
    if St.safe then return end
    
    if t - last.en > 0.15 then last.en = t; updAllE() end
    if t - last.md > 0.15 then last.md = t; updMode() end
    if t - last.tg > 0.2 then
        last.tg = t
        local tg = selT()
        if tg then St.tgt = tg end
    end
    
    local tg = St.tgt
    if not tg or not tg.hum or tg.hum.Health <= 0 then
        St.status = "No target"; St.mode = "IDLE"; St.tgt = nil
        return
    end
    
    local nm = tg.isP and tg.plr.Name or tg.model.Name
    St.status = string.format("Target: %s %.0f%% [%s]", nm, (tg.hum.Health / tg.hum.MaxHealth) * 100, St.mode)
    
    if St.mode == "EVADE" or St.mode == "ESCAPE" then
        if t - last.ac > 0.15 then
            last.ac = t; smartDash()
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if hum and St.evVec.Magnitude > 0.1 then hum:Move(St.evVec, false) end
        end
        return
    end
    
    if not Cf.AutoPvP and not Cf.AutoSkills then return end
    if t - last.ac > 0.15 then last.ac = t; runAct(tg) end
    if t - last.hk > 0.5 then last.hk = t; updHaki() end
    if t - last.v4 > 0.5 then last.v4 = t; toggleV4() end
end

-- Persistence & Panic
local function saveCfg()
    if not hasWF then return end
    local d = {}
    for k, v in pairs(Cf) do
        if typeof(v) == "EnumItem" then d[k] = {__enum = v.Name}
        elseif type(v) ~= "function" and type(v) ~= "userdata" then d[k] = v end
    end
    pcall(function() writefile(CfgPath, HS:JSONEncode(d)) end)
end

local function loadCfg()
    if not hasRF then return end
    local ok, c = pcall(readfile, CfgPath)
    if not ok or not c then return end
    local ok2, d = pcall(function() return HS:JSONDecode(c) end)
    if not ok2 or type(d) ~= "table" then return end
    for k, v in pairs(d) do
        if Cf[k] ~= nil then
            if type(v) == "table" and v.__enum then
                local e = Enum.KeyCode[v.__enum]; if e then Cf[k] = e end
            else Cf[k] = v end
        end
    end
end

local GR = {_rf = {}}

-- Performance Engine (Preserved)
local Perf = { saved = setmetatable({}, {__mode = "k"}), active = false, connections = {} }
local function isVisualEffect(obj)
    return obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
    or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles")
    or obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight")
    or obj:IsA("BloomEffect") or obj:IsA("BlurEffect") or obj:IsA("SunRaysEffect")
    or obj:IsA("ColorCorrectionEffect") or obj:IsA("DepthOfFieldEffect")
end
local function setVisualSuppressed(obj, suppressed)
    if not isVisualEffect(obj) then return end
    if suppressed then
        if Perf.saved[obj] == nil then
            local ok, value = pcall(function() return obj.Enabled end)
            if ok then Perf.saved[obj] = value end
        end
        pcall(function() obj.Enabled = false end)
    else
        local old = Perf.saved[obj]
        if old ~= nil then pcall(function() obj.Enabled = old end); Perf.saved[obj] = nil end
    end
end
local function applyVisualPerformance()
    local shouldSuppress = Cf.HideVFX or Cf.LowGraphics or Perf.active
    if shouldSuppress then
        for _, obj in ipairs(L:GetDescendants()) do setVisualSuppressed(obj, true) end
        for _, obj in ipairs(W:GetDescendants()) do setVisualSuppressed(obj, true) end
    else
        for obj, old in pairs(Perf.saved) do
            if obj and obj.Parent then pcall(function() obj.Enabled = old end) end
            Perf.saved[obj] = nil
        end
    end
end
local function setChristmasMusic(enabled)
    local sound = SS:FindFirstChild("TefeciChristmasMusic")
    if enabled then
        if not sound then
            sound = Instance.new("Sound")
            sound.Name = "TefeciChristmasMusic"
            sound.SoundId = "rbxassetid://9038469957"
            sound.Volume = 0.22
            sound.Looped = true
            sound.Parent = SS
        end
        pcall(function() sound:Play() end)
    elseif sound then
        pcall(function() sound:Stop() end)
    end
end
local function applyChristmasTheme()
    local holiday = Cf.ChristmasMode
    if GR.mainGradient then
        GR.mainGradient.Color = holiday
        and ColorSequence.new(Color3.fromRGB(35, 48, 35), Color3.fromRGB(20, 24, 22))
        or ColorSequence.new(C.md, C.dp)
    end
    if GR.headerGradient then
        GR.headerGradient.Color = holiday
        and ColorSequence.new(Color3.fromRGB(190, 45, 55), Color3.fromRGB(35, 125, 75))
        or ColorSequence.new(C.bh, C.br)
    end
    if GR.title then GR.title.Text = holiday and "TEFECI HUB | SMART COMBAT" or "TEFECI HUB | BF COMBAT V3" end
    if GR.subtitle then GR.subtitle.Text = holiday and "ANTI-STUN • AUTO DASH • SMART AI" or "ENHANCED ESP / HAKI / AIM - OPTIMIZED BUILD" end
    for _, flake in ipairs(GR.snowflakes or {}) do flake.Visible = holiday end
end
local function startPerformanceWatcher()
    if Perf.connections.added then return end
    Perf.connections.added = W.DescendantAdded:Connect(function(obj)
        if Cf.HideVFX or Cf.LowGraphics or Perf.active then setVisualSuppressed(obj, true) end
    end)
    Perf.connections.lighting = L.DescendantAdded:Connect(function(obj)
        if Cf.HideVFX or Cf.LowGraphics or Perf.active then setVisualSuppressed(obj, true) end
    end)
    task.spawn(function()
        while St.run do
            task.wait(2)
            if Cf.AutoLagReduce then
                if St.fps > 0 and St.fps < 32 then Perf.active = true
                elseif St.fps >= 48 then Perf.active = false end
            else Perf.active = false end
            applyVisualPerformance()
        end
    end)
end

local function panic()
    Cf.AutoPvP = false; Cf.SilentAim = false; Cf.Aimbot = false
    Cf.AutoSkills = false; Cf.AutoDodge = false; Cf.AutoDash = false
    Cf.SmartEvade = false; Cf.SmartJump = false
    Cf.AutoV4 = false; Cf.RaceV3 = false; Cf.RaceV4 = false
    Cf.AutoBuso = false; Cf.AutoKen = false; Cf.Fullbody = false
    Cf.WalkOnWater = false; Cf.InfJump = false
    St.mode = "IDLE"; St.status = "PANIC"; St.combo = false
    if GR.refresh then GR.refresh() end
end

local function autoPvP()
    Cf.AutoPvP = true; Cf.SilentAim = true; Cf.Aimbot = true; Cf.PerfectAim = true
    Cf.AutoSkills = true; Cf.AutoDodge = true; Cf.AutoDash = true
    Cf.SmartEvade = false; Cf.SmartJump = true
    Cf.AutoBuso = true; Cf.AutoKen = true; Cf.Fullbody = true
    Cf.HumanEngine = true; Cf.AimJitter = false; Cf.HumanErrors = 2
    Cf.TargetMode = "Any"; Cf.ESP = true
    -- Enable Smart Features
    Cf.AntiStun = true; Cf.AutoM1 = true; Cf.SmartDashChase = true; Cf.SmartRetreat = true
    St.status = "SMART PVP ON"
    if GR.refresh then GR.refresh() end
    saveCfg()
end

-- Enhanced UI Framework (Preserved + New Toggles)
local function ink(o, t, c)
    local s = Instance.new("UIStroke", o)
    s.Color = c or C.ink; s.Thickness = t or 2.2
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.LineJoinMode = Enum.LineJoinMode.Round
    return s
end

local function shad(p, r, off)
    local s = Instance.new("Frame", p)
    s.Size = UDim2.new(1, 0, 1, 0)
    s.Position = UDim2.new(0, off or 4, 0, off or 4)
    s.BackgroundColor3 = C.sh; s.BackgroundTransparency = 0.15
    s.BorderSizePixel = 0; s.ZIndex = (p.ZIndex or 1) - 1
    Instance.new("UICorner", s).CornerRadius = UDim.new(0, r or 10)
    return s
end

local function card(p, size, r)
    local w = Instance.new("Frame", p)
    w.Size = size; w.Position = UDim2.new(0, 4, 0, 0)
    w.BackgroundTransparency = 1; w.BorderSizePixel = 0; w.ZIndex = 5
    shad(w, r or 12, 4)
    local b = Instance.new("Frame", w)
    b.Size = UDim2.new(1, 0, 1, 0); b.BackgroundColor3 = Color3.fromRGB(23, 29, 43); b.BorderSizePixel = 0; b.ZIndex = 6
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, r or 12)
    ink(b, 2, C.ink)
    local g = Instance.new("UIGradient", b)
    g.Color = ColorSequence.new(Color3.fromRGB(31, 39, 56), Color3.fromRGB(18, 23, 36)); g.Rotation = 90
    return b, w
end

local function ico(p, k, sz, col)
    local r = Instance.new("Frame", p)
    r.Size = UDim2.new(0, sz, 0, sz); r.BackgroundTransparency = 1; r.BorderSizePixel = 0; r.ZIndex = 6
    local function bar(sx, sy, px, py, rt)
        local b = Instance.new("Frame", r)
        b.Size = UDim2.new(sx, 0, sy, 0); b.Position = UDim2.new(px, 0, py, 0)
        b.AnchorPoint = Vector2.new(0.5, 0.5); b.Rotation = rt or 0
        b.BackgroundColor3 = col; b.BorderSizePixel = 0; b.ZIndex = 7
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 1)
    end
    if k == "diamond" then
        local d = Instance.new("Frame", r)
        d.Size = UDim2.new(0.7, 0, 0.7, 0); d.Position = UDim2.new(0.5, 0, 0.5, 0)
        d.AnchorPoint = Vector2.new(0.5, 0.5); d.Rotation = 45
        d.BackgroundColor3 = col; d.BorderSizePixel = 0
        Instance.new("UICorner", d).CornerRadius = UDim.new(0, 2)
    elseif k == "circle" then
        local c = Instance.new("Frame", r)
        c.Size = UDim2.new(0.75, 0, 0.75, 0); c.Position = UDim2.new(0.5, 0, 0.5, 0)
        c.AnchorPoint = Vector2.new(0.5, 0.5); c.BackgroundColor3 = col; c.BorderSizePixel = 0
        Instance.new("UICorner", c).CornerRadius = UDim.new(1, 0)
    elseif k == "x" then
        bar(0.7, 0.14, 0.5, 0.5, 45); bar(0.7, 0.14, 0.5, 0.5, -45)
    elseif k == "cross" then
        bar(0.7, 0.16, 0.5, 0.5, 45); bar(0.7, 0.16, 0.5, 0.5, -45)
    elseif k == "shield" then
        local s = Instance.new("Frame", r)
        s.Size = UDim2.new(0.7, 0, 0.78, 0); s.Position = UDim2.new(0.5, 0, 0.5, 0)
        s.AnchorPoint = Vector2.new(0.5, 0.5); s.BackgroundColor3 = col; s.BorderSizePixel = 0
        Instance.new("UICorner", s).CornerRadius = UDim.new(0.3, 0)
    elseif k == "bolt" then
        bar(0.18, 0.3, 0.48, 0.32, 30); bar(0.18, 0.3, 0.52, 0.55, -30); bar(0.18, 0.3, 0.48, 0.78, 30)
    elseif k == "square" then
        local s = Instance.new("Frame", r)
        s.Size = UDim2.new(0.66, 0, 0.66, 0); s.Position = UDim2.new(0.5, 0, 0.5, 0)
        s.AnchorPoint = Vector2.new(0.5, 0.5); s.BackgroundColor3 = col; s.BorderSizePixel = 0
        Instance.new("UICorner", s).CornerRadius = UDim.new(0, 3)
    end
    return r
end

local function sec(p, txt)
    local r = Instance.new("Frame", p)
    r.Size = UDim2.new(1, -8, 0, 26); r.BackgroundTransparency = 1; r.ZIndex = 5
    local pl = Instance.new("Frame", r)
    pl.Size = UDim2.new(0, 0, 0, 18); pl.AutomaticSize = Enum.AutomaticSize.X
    pl.BackgroundColor3 = Color3.fromRGB(48, 67, 98); pl.BorderSizePixel = 0; pl.ZIndex = 6
    Instance.new("UICorner", pl).CornerRadius = UDim.new(0, 9)
    ink(pl, 1.8, C.ink)
    local pd = Instance.new("UIPadding", pl)
    pd.PaddingLeft = UDim.new(0, 8); pd.PaddingRight = UDim.new(0, 8)
    local lb = Instance.new("TextLabel", pl)
    lb.Size = UDim2.new(0, 0, 1, 0); lb.AutomaticSize = Enum.AutomaticSize.X
    lb.BackgroundTransparency = 1; lb.Text = txt; lb.ZIndex = 7
    lb.TextColor3 = C.ink; lb.Font = Enum.Font.GothamBlack; lb.TextSize = 10
end

local function tgl(p, ttl, dsc, get, set)
    local r = card(p, UDim2.new(1, -8, 0, 40), 12)
    local t1 = Instance.new("TextLabel", r)
    t1.Size = UDim2.new(1, -70, 0, 17); t1.Position = UDim2.new(0, 12, 0, 4)
    t1.BackgroundTransparency = 1; t1.Text = ttl
    t1.TextColor3 = C.wh; t1.Font = Enum.Font.GothamBlack; t1.TextSize = 11
    t1.TextXAlignment = Enum.TextXAlignment.Left; t1.ZIndex = 5
    local t2 = Instance.new("TextLabel", r)
    t2.Size = UDim2.new(1, -70, 0, 12); t2.Position = UDim2.new(0, 12, 0, 21)
    t2.BackgroundTransparency = 1; t2.Text = dsc or ""
    t2.TextColor3 = C.yl; t2.Font = Enum.Font.Gotham; t2.TextSize = 9
    t2.TextXAlignment = Enum.TextXAlignment.Left; t2.ZIndex = 5
    local b = Instance.new("TextButton", r)
    b.Size = UDim2.new(0, 42, 0, 20); b.Position = UDim2.new(1, -50, 0.5, -10)
    b.BackgroundColor3 = C.dk; b.Text = ""; b.BorderSizePixel = 0; b.ZIndex = 6; b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    ink(b, 1.8, C.ink)
    local k = Instance.new("Frame", b)
    k.Size = UDim2.new(0, 12, 0, 12); k.Position = UDim2.new(0, 3, 0.5, -6)
    k.BackgroundColor3 = C.wh; k.BorderSizePixel = 0; k.ZIndex = 7
    Instance.new("UICorner", k).CornerRadius = UDim.new(1, 0)
    local function rf()
        local v = get()
        b.BackgroundColor3 = v and C.gr or C.rd
        TS:Create(k, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = v and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
        }):Play()
    end
    rf()
    table.insert(GR._rf, rf)
    b.MouseButton1Click:Connect(function() set(not get()); rf(); saveCfg() end)
end

local function sld(p, lbl, get, set, mn, mx)
    local r = card(p, UDim2.new(1, -8, 0, 44), 12)
    local l = Instance.new("TextLabel", r)
    l.Size = UDim2.new(1, 0, 0, 16); l.Position = UDim2.new(0, 12, 0, 4)
    l.BackgroundTransparency = 1; l.Text = lbl
    l.TextColor3 = C.wh; l.Font = Enum.Font.GothamBlack; l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left; l.ZIndex = 5
    local bar = Instance.new("Frame", r)
    bar.Size = UDim2.new(1, -84, 0, 7); bar.Position = UDim2.new(0, 12, 0, 27)
    bar.BackgroundColor3 = C.dk; bar.BorderSizePixel = 0; bar.ZIndex = 5
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    ink(bar, 1.4, C.ink)
    local fl = Instance.new("Frame", bar)
    fl.BackgroundColor3 = C.gr; fl.BorderSizePixel = 0; fl.Size = UDim2.new(0, 0, 1, 0); fl.ZIndex = 6
    Instance.new("UICorner", fl).CornerRadius = UDim.new(1, 0)
    local th = Instance.new("Frame", bar)
    th.Size = UDim2.new(0, 12, 0, 16); th.AnchorPoint = Vector2.new(0.5, 0.5)
    th.Position = UDim2.new(0, 0, 0.5, 0); th.BackgroundColor3 = C.yl; th.BorderSizePixel = 0; th.ZIndex = 7
    Instance.new("UICorner", th).CornerRadius = UDim.new(0, 4)
    ink(th, 1.4, C.ink)
    local vl = Instance.new("TextLabel", r)
    vl.Size = UDim2.new(0, 60, 0, 18); vl.Position = UDim2.new(1, -70, 0, 23)
    vl.BackgroundTransparency = 1; vl.TextColor3 = C.yl
    vl.Font = Enum.Font.GothamBlack; vl.TextSize = 12
    vl.TextXAlignment = Enum.TextXAlignment.Right; vl.ZIndex = 5
    local function rf()
        local v = get(); local t = (v - mn) / (mx - mn)
        fl.Size = UDim2.new(t, 0, 1, 0); th.Position = UDim2.new(t, 0, 0.5, 0); vl.Text = tostring(v)
    end
    rf()
    table.insert(GR._rf, rf)
    local dr = false
    local dragInput = nil
    local function updateSlider(x)
        local ax = bar.AbsolutePosition.X
        local w = math.max(bar.AbsoluteSize.X, 1)
        local t = clamp((x - ax) / w, 0, 1)
        set(math.floor(mn + t * (mx - mn) + 0.5))
        rf()
    end
    bar.InputBegan:Connect(function(ip)
        if ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch then
            dr = true
            dragInput = ip
            updateSlider(ip.Position.X)
        end
    end)
    U.InputChanged:Connect(function(ip)
        if not dr then return end
        if ip.UserInputType == Enum.UserInputType.MouseMovement then
            updateSlider(U:GetMouseLocation().X)
        elseif ip.UserInputType == Enum.UserInputType.Touch and dragInput == ip then
            updateSlider(ip.Position.X)
        end
    end)
    U.InputEnded:Connect(function(ip)
        if dr and (ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch) then
            dr = false
            dragInput = nil
            saveCfg()
        end
    end)
end

local function drp(p, lbl, opts, get, set)
    local r = card(p, UDim2.new(1, -8, 0, 38), 12)
    local l = Instance.new("TextLabel", r)
    l.Size = UDim2.new(0, 150, 1, 0); l.Position = UDim2.new(0, 12, 0, 0)
    l.BackgroundTransparency = 1; l.Text = lbl
    l.TextColor3 = C.wh; l.Font = Enum.Font.GothamBlack; l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left; l.ZIndex = 5
    local b = Instance.new("TextButton", r)
    b.Size = UDim2.new(0, 110, 0, 22); b.Position = UDim2.new(1, -122, 0.5, -11)
    b.BackgroundColor3 = C.br; b.Text = tostring(get())
    b.TextColor3 = C.yl; b.Font = Enum.Font.GothamBlack; b.TextSize = 10
    b.BorderSizePixel = 0; b.ZIndex = 6; b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    ink(b, 1.8, C.ink)
    table.insert(GR._rf, function() b.Text = tostring(get()) end)
    b.MouseButton1Click:Connect(function()
        local idx = 1
        for i, o in ipairs(opts) do if o == get() then idx = i break end end
        idx = idx % #opts + 1; set(opts[idx]); b.Text = tostring(opts[idx]); saveCfg()
    end)
end

local function mkGUI()
    if GR.gui then return end
    local pg = LP:WaitForChild("PlayerGui", 10)
    if not pg then warn("[TefeciHub] PlayerGui unavailable; UI not created"); return end
    local sg = Instance.new("ScreenGui")
    sg.Name = "TefeciHub_Combat_V3"; sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.Enabled = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder = 1000
    sg.Parent = pg
    local uiScale = Instance.new("UIScale")
    uiScale.Name = "ResponsiveScale"
    uiScale.Parent = sg
    local function updateScale()
        local camera = W.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
        uiScale.Scale = math.clamp(math.min(viewport.X / 640, viewport.Y / 540), 0.55, 1)
    end
    updateScale()
    local cameraConnection
    local function bindCameraViewport()
        if cameraConnection then cameraConnection:Disconnect(); cameraConnection = nil end
        local camera = W.CurrentCamera
        if camera then
            cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
        end
        updateScale()
    end
    W:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport)
    bindCameraViewport()
    GR.gui = sg
    
    -- Floating Action Button
    local fSh = Instance.new("Frame", sg)
    fSh.Size = UDim2.new(0, 58, 0, 58)
    fSh.AnchorPoint = Vector2.new(0, 0.5)
    fSh.Position = UDim2.new(0, 16, 0.5, 0)
    fSh.BackgroundColor3 = C.sh; fSh.BackgroundTransparency = 0.2
    fSh.BorderSizePixel = 0; fSh.ZIndex = 19
    Instance.new("UICorner", fSh).CornerRadius = UDim.new(1, 0)
    local fb = Instance.new("TextButton", sg)
    fb.Size = UDim2.new(0, 58, 0, 58)
    fb.AnchorPoint = Vector2.new(0, 0.5)
    fb.Position = UDim2.new(0, 12, 0.5, -4)
    fb.BackgroundColor3 = C.br
    fb.Text = "TEFECI"
    fb.TextColor3 = C.yl
    fb.Font = Enum.Font.GothamBlack
    fb.TextSize = 10
    fb.BorderSizePixel = 0
    fb.AutoButtonColor = false
    fb.ZIndex = 20
    Instance.new("UICorner", fb).CornerRadius = UDim.new(1, 0)
    ink(fb, 2.5, C.ink)
    local ring = Instance.new("UIStroke", fb)
    ring.Color = C.rd; ring.Thickness = 1.5; ring.Transparency = 0.3
    fb.MouseEnter:Connect(function() fb.BackgroundColor3 = C.rd; fb.TextColor3 = C.wh end)
    fb.MouseLeave:Connect(function() fb.BackgroundColor3 = C.br; fb.TextColor3 = C.yl end)
    fb.MouseButton1Click:Connect(function()
        if not GR.wrap then return end
        if GR.wrap.Visible then
            TS:Create(introScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.94}):Play()
            task.delay(0.16, function()
                if GR.wrap and introScale and introScale.Parent then
                    GR.wrap.Visible = false
                end
            end)
        else
            GR.wrap.Visible = true
            introScale.Scale = 0.94
            TS:Create(introScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
        end
    end)
    GR.fab = fb
    
    -- Main Window Container
    local wrap = Instance.new("Frame", sg)
    wrap.Size = UDim2.new(0, 620, 0, 520)
    wrap.Position = UDim2.new(0.5, -310, 0.5, -260)
    wrap.BackgroundTransparency = 1; wrap.BorderSizePixel = 0; wrap.ZIndex = 2
    shad(wrap, 18, 7)
    local Main = Instance.new("Frame", wrap)
    Main.Size = UDim2.new(1, 0, 1, 0); Main.BackgroundColor3 = Color3.fromRGB(13, 18, 29)
    Main.BorderSizePixel = 0; Main.Parent = wrap
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 18)
    ink(Main, 3, C.ink)
    local mg = Instance.new("UIGradient", Main)
    mg.Color = Cf.ChristmasMode
    and ColorSequence.new(Color3.fromRGB(35, 48, 35), Color3.fromRGB(20, 24, 22))
    or ColorSequence.new(Color3.fromRGB(26, 39, 61), Color3.fromRGB(12, 17, 28))
    mg.Rotation = 90
    GR.mainGradient = mg
    GR.wrap = wrap
    local introScale = Instance.new("UIScale", wrap)
    introScale.Scale = 0.94
    TS:Create(introScale, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1}):Play()
    
    -- Inner Glass Layer
    local gl = Instance.new("Frame", Main)
    gl.Size = UDim2.new(1, -10, 1, -10); gl.Position = UDim2.new(0, 5, 0, 5)
    gl.BackgroundColor3 = Color3.fromRGB(255, 230, 190); gl.BackgroundTransparency = 0.94
    gl.BorderSizePixel = 0; gl.ZIndex = 2
    Instance.new("UICorner", gl).CornerRadius = UDim.new(0, 14)
    
    -- Header
    local hdr = Instance.new("Frame", Main)
    hdr.Size = UDim2.new(1, -20, 0, 52); hdr.Position = UDim2.new(0, 10, 0, 10)
    hdr.BackgroundColor3 = Color3.fromRGB(24, 34, 53); hdr.BorderSizePixel = 0; hdr.ZIndex = 4
    Instance.new("UICorner", hdr).CornerRadius = UDim.new(0, 12)
    ink(hdr, 2.4, C.ink)
    local hg = Instance.new("UIGradient", hdr)
    hg.Color = Cf.ChristmasMode
    and ColorSequence.new(Color3.fromRGB(190, 45, 55), Color3.fromRGB(35, 125, 75))
    or ColorSequence.new(Color3.fromRGB(37, 91, 151), Color3.fromRGB(23, 39, 66))
    hg.Rotation = 0
    GR.headerGradient = hg
    GR.snowflakes = {}
    
    -- Premium animated header sheen
    hg.Offset = Vector2.new(-1, 0)
    task.spawn(function()
        while hdr.Parent and sg.Parent do
            local sweep = TS:Create(hg, TweenInfo.new(3.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Offset = Vector2.new(1, 0)})
            sweep:Play()
            sweep.Completed:Wait()
            if not hdr.Parent then break end
            hg.Offset = Vector2.new(-1, 0)
            task.wait(0.15)
        end
    end)
    
    local hb = Instance.new("Frame", hdr)
    hb.Size = UDim2.new(0, 32, 0, 32); hb.Position = UDim2.new(0, 8, 0.5, -16)
    hb.BackgroundColor3 = C.yl; hb.BorderSizePixel = 0; hb.ZIndex = 5
    Instance.new("UICorner", hb).CornerRadius = UDim.new(0, 9)
    ink(hb, 2, C.ink)
    local hi = ico(hb, "diamond", 16, C.ink); hi.Position = UDim2.new(0.5, -8, 0.5, -8)
    
    if Cf.ChristmasMode then
        for i = 1, 9 do
            local flake = Instance.new("TextLabel", hdr)
            flake.BackgroundTransparency = 1
            flake.Text = "❄"
            flake.TextColor3 = Color3.fromRGB(245, 250, 255)
            flake.TextTransparency = 0.18
            flake.Font = Enum.Font.GothamBold
            flake.TextSize = 9 + (i % 3) * 3
            flake.Size = UDim2.fromOffset(16, 16)
            flake.Position = UDim2.new(0, 310 + i * 25, 0, (i % 2) * 23)
            flake.ZIndex = 6
            flake.Visible = Cf.ChristmasMode
            table.insert(GR.snowflakes, flake)
            TS:Create(flake, TweenInfo.new(1.8 + i * 0.12, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextTransparency = 0.72, Rotation = 35}):Play()
        end
    end
    
    local ttl = Instance.new("TextLabel", hdr)
    ttl.Size = UDim2.new(1, -50, 0, 20); ttl.Position = UDim2.new(0, 48, 0, 5)
    ttl.BackgroundTransparency = 1; ttl.Text = "TF HUB | SMART COMBAT V.3"
    ttl.TextColor3 = C.wh; ttl.Font = Enum.Font.GothamBlack; ttl.TextSize = 15
    ttl.TextXAlignment = Enum.TextXAlignment.Left; ttl.ZIndex = 5
    GR.title = ttl
    
    local sub = Instance.new("TextLabel", hdr)
    sub.Size = UDim2.new(1, -50, 0, 14); sub.Position = UDim2.new(0, 48, 0, 28)
    sub.BackgroundTransparency = 1; sub.Text = Cf.ChristmasMode and "ANTI-STUN • AUTO DASH • SMART AI" or "ENHANCED ESP / HAKI / AIM - OPTIMIZED BUILD"
    sub.TextColor3 = C.yl; sub.Font = Enum.Font.GothamBold; sub.TextSize = 9
    sub.TextXAlignment = Enum.TextXAlignment.Left; sub.ZIndex = 5
    GR.subtitle = sub
    
    -- Drag Logic
    local ds, do0 = nil, nil
    hdr.InputBegan:Connect(function(ip)
        local isMouse = ip.UserInputType == Enum.UserInputType.MouseButton1
        local isTouch = ip.UserInputType == Enum.UserInputType.Touch
        if isMouse or isTouch then
            ds = ip.Position
            do0 = wrap.Position
            ip.Changed:Connect(function()
                if ip.UserInputState == Enum.UserInputState.End then
                    ds = nil
                    do0 = nil
                end
            end)
        end
    end)
    U.InputChanged:Connect(function(ip)
        local isPointerMove = ip.UserInputType == Enum.UserInputType.MouseMovement
        or ip.UserInputType == Enum.UserInputType.Touch
        if ds and do0 and isPointerMove then
            local dl = ip.Position - ds
            wrap.Position = UDim2.new(do0.X.Scale, do0.X.Offset + dl.X, do0.Y.Scale, do0.Y.Offset + dl.Y)
        end
    end)
    
    -- Close Button
    local X = Instance.new("TextButton", Main)
    X.Size = UDim2.new(0, 34, 0, 34); X.AnchorPoint = Vector2.new(1, 1)
    X.Position = UDim2.new(1, -12, 1, -12)
    X.BackgroundColor3 = C.rd; X.Text = ""; X.BorderSizePixel = 0
    X.AutoButtonColor = false; X.ZIndex = 10; X.Parent = Main
    Instance.new("UICorner", X).CornerRadius = UDim.new(0, 9)
    ink(X, 2.2, C.ink)
    local xi = ico(X, "x", 14, C.wh); xi.Position = UDim2.new(0.5, -7, 0.5, -7)
    X.MouseEnter:Connect(function() X.BackgroundColor3 = C.yl end)
    X.MouseLeave:Connect(function() X.BackgroundColor3 = C.rd end)
    X.MouseButton1Click:Connect(function() wrap.Visible = false end)
    
    -- Tab Bar
    local tb = Instance.new("Frame", Main)
    tb.Position = UDim2.new(0, 10, 0, 72); tb.Size = UDim2.new(0, 124, 1, -132)
    tb.BackgroundColor3 = Color3.fromRGB(17, 24, 38); tb.BorderSizePixel = 0; tb.ZIndex = 4
    Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 10)
    ink(tb, 2, C.ink)
    local tl = Instance.new("UIListLayout", tb)
    tl.FillDirection = Enum.FillDirection.Vertical; tl.Padding = UDim.new(0, 8)
    tl.HorizontalAlignment = Enum.HorizontalAlignment.Center
    tl.VerticalAlignment = Enum.VerticalAlignment.Top
    local tp = Instance.new("UIPadding", tb); tp.PaddingTop = UDim.new(0, 10)
    
    -- Content Area
    local cnt = Instance.new("Frame", Main)
    cnt.Position = UDim2.new(0, 144, 0, 72); cnt.Size = UDim2.new(1, -154, 1, -132)
    cnt.BackgroundColor3 = Color3.fromRGB(17, 24, 38); cnt.BorderSizePixel = 0; cnt.ZIndex = 3
    Instance.new("UICorner", cnt).CornerRadius = UDim.new(0, 10)
    ink(cnt, 2, C.ink)
    
    -- Footer Status Bar
    local ftr = Instance.new("Frame", Main)
    ftr.Position = UDim2.new(0, 144, 1, -44); ftr.Size = UDim2.new(1, -154, 0, 28)
    ftr.BackgroundColor3 = Color3.fromRGB(17, 24, 38); ftr.BorderSizePixel = 0; ftr.ZIndex = 4
    Instance.new("UICorner", ftr).CornerRadius = UDim.new(0, 9)
    ink(ftr, 2, C.ink)
    local flb = Instance.new("TextLabel", ftr)
    flb.Size = UDim2.new(1, -14, 1, 0); flb.Position = UDim2.new(0, 8, 0, 0)
    flb.BackgroundTransparency = 1; flb.Text = "FPS -- | PING -- | MODE --"
    flb.TextColor3 = C.yl; flb.Font = Enum.Font.GothamBlack; flb.TextSize = 10
    flb.TextXAlignment = Enum.TextXAlignment.Left; flb.ZIndex = 5
    GR.ftr = flb
    
    -- Tab System Initialization
    local TabBtns, TabLbls, TCont = {}, {}, {}
    local defs = {
        {"COMBAT", "cross"}, {"AIMBOT", "circle"}, {"HAKI", "shield"}, {"ESP", "square"}, {"CONFIG", "bolt"},
    }
    for i, d in ipairs(defs) do
        local b = Instance.new("TextButton", tb)
        b.Size = UDim2.new(1, -12, 0, 42)
        b.BackgroundColor3 = (i == 1) and Color3.fromRGB(42, 105, 180) or Color3.fromRGB(27, 36, 53)
        b.Text = ""; b.BorderSizePixel = 0; b.AutoButtonColor = false; b.ZIndex = 5
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        ink(b, 1.2, Color3.fromRGB(67, 91, 126))
        local ic = ico(b, d[2], 15, (i == 1) and C.wh or Color3.fromRGB(133, 166, 211))
        ic.Position = UDim2.new(0, 12, 0.5, -7.5)
        local lb = Instance.new("TextLabel", b)
        lb.Size = UDim2.new(1, -42, 1, 0); lb.Position = UDim2.new(0, 36, 0, 0)
        lb.BackgroundTransparency = 1; lb.Text = d[1]
        lb.TextColor3 = (i == 1) and C.wh or C.wh
        lb.Font = Enum.Font.GothamBold; lb.TextSize = 10
        lb.TextXAlignment = Enum.TextXAlignment.Left; lb.ZIndex = 6
        TabBtns[i] = b
        TabLbls[i] = lb
        local fr = Instance.new("ScrollingFrame", cnt)
        fr.Size = UDim2.new(1, -12, 1, -12); fr.Position = UDim2.new(0, 6, 0, 6)
        fr.BackgroundTransparency = 1; fr.BorderSizePixel = 0; fr.ZIndex = 4
        fr.ScrollBarThickness = 3; fr.ScrollBarImageColor3 = C.br
        fr.CanvasSize = UDim2.new(0, 0, 0, 0); fr.AutomaticCanvasSize = Enum.AutomaticSize.Y
        fr.Visible = (i == 1); fr.ZIndex = 3
        local ly = Instance.new("UIListLayout", fr)
        ly.Padding = UDim2.new(0, 5); ly.SortOrder = Enum.SortOrder.LayoutOrder
        TCont[i] = fr
    end
    
    local activeRail = Instance.new("Frame", tb)
    activeRail.Name = "ActiveTabRail"
    activeRail.Size = UDim2.new(0, 3, 0, 42)
    activeRail.Position = UDim2.new(0, 3, 0, 10)
    activeRail.BackgroundColor3 = Color3.fromRGB(112, 190, 255)
    activeRail.BorderSizePixel = 0
    activeRail.ZIndex = 8
    Instance.new("UICorner", activeRail).CornerRadius = UDim.new(1, 0)
    
    local function sw(idx)
        local target = TabBtns[idx]
        if target then
            TS:Create(activeRail, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 3, 0, target.Position.Y.Offset)
            }):Play()
        end
        for i = 1, #TabBtns do
            local on = (i == idx)
            TS:Create(TabBtns[i], TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                BackgroundColor3 = on and Color3.fromRGB(42, 105, 180) or Color3.fromRGB(27, 36, 53)
            }):Play()
            TabLbls[i].TextColor3 = on and C.wh or Color3.fromRGB(151, 169, 194)
            if on then
                TCont[i].Visible = true
                TCont[i].Position = UDim2.new(0, 14, 0, 6)
                TS:Create(TCont[i], TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Position = UDim2.new(0, 6, 0, 6)
                }):Play()
            else
                TCont[i].Visible = false
                TCont[i].Position = UDim2.new(0, 6, 0, 6)
            end
        end
    end
    
    for i, b in ipairs(TabBtns) do
        b.MouseEnter:Connect(function()
            if TCont[i].Visible then return end
            TS:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(36, 49, 71)}):Play()
        end)
        b.MouseLeave:Connect(function()
            if not TCont[i].Visible then
                TS:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(27, 36, 53)}):Play()
            end
        end)
        b.MouseButton1Click:Connect(function() sw(i) end)
    end
    
    -- TAB 1: COMBAT (Updated with Smart Toggles)
    local t1 = TCont[1]
    local ab = Instance.new("TextButton", t1)
    ab.Size = UDim2.new(1, -8, 0, 46); ab.BackgroundColor3 = C.rd
    ab.Text = ""; ab.BorderSizePixel = 0; ab.AutoButtonColor = false
    Instance.new("UICorner", ab).CornerRadius = UDim.new(0, 12)
    ink(ab, 2.5, C.ink)
    local abl = Instance.new("TextLabel", ab)
    abl.Size = UDim2.new(1, 0, 0, 22); abl.Position = UDim2.new(0, 0, 0, 3)
    abl.BackgroundTransparency = 1; abl.Text = "SMART PVP (ANTI-STUN)"
    abl.TextColor3 = C.yl; abl.Font = Enum.Font.GothamBlack; abl.TextSize = 16
    local abs = Instance.new("TextLabel", ab)
    abs.Size = UDim2.new(1, 0, 0, 14); abs.Position = UDim2.new(0, 0, 0, 26)
    abs.BackgroundTransparency = 1; abs.Text = "AUTO RECOVER + CHASE + M1 SPAM"
    abs.TextColor3 = C.wh; abs.Font = Enum.Font.GothamBold; abs.TextSize = 9
    ab.MouseButton1Click:Connect(function()
        autoPvP(); abs.Text = "ACTIVE - SMART AI LOADED"
        task.delay(1.5, function() if abs and abs.Parent then abs.Text = "AUTO RECOVER + CHASE + M1 SPAM" end end)
    end)
    
    sec(t1, "SMART COMBAT CORE")
    tgl(t1, "Auto PvP", "Master combat loop", function() return Cf.AutoPvP end, function(v) Cf.AutoPvP = v end)
    tgl(t1, "Anti-Stun", "Auto recover ragdoll/freeze", function() return Cf.AntiStun end, function(v) Cf.AntiStun = v end)
    tgl(t1, "Auto M1", "Spam M1 when close", function() return Cf.AutoM1 end, function(v) Cf.AutoM1 = v end)
    tgl(t1, "Smart Dash Chase", "Dash to target if far", function() return Cf.SmartDashChase end, function(v) Cf.SmartDashChase = v end)
    tgl(t1, "Smart Retreat", "Run if HP low", function() return Cf.SmartRetreat end, function(v) Cf.SmartRetreat = v end)
    tgl(t1, "Auto Skills", "M1 x4 + Z X C V B", function() return Cf.AutoSkills end, function(v) Cf.AutoSkills = v end)
    tgl(t1, "Auto Dodge", "Perpendicular dodge", function() return Cf.AutoDodge end, function(v) Cf.AutoDodge = v end)
    tgl(t1, "Auto Dash", "Chase dash", function() return Cf.AutoDash end, function(v) Cf.AutoDash = v end)
    tgl(t1, "Smart Evade", "Threat evade", function() return Cf.SmartEvade end, function(v) Cf.SmartEvade = v end)
    tgl(t1, "Smart Jump", "Jump / chase large", function() return Cf.SmartJump end, function(v) Cf.SmartJump = v end)
    drp(t1, "Target Mode", {"Player", "Threat", "Any"}, function() return Cf.TargetMode end, function(v) Cf.TargetMode = v end)
    sld(t1, "Evade Agg %", function() return Cf.EvadeAgg end, function(v) Cf.EvadeAgg = v end, 0, 100)
    sld(t1, "Escape HP %", function() return Cf.EscapeHP end, function(v) Cf.EscapeHP = v end, 5, 50)
    
    local sr = card(t1, UDim2.new(1, -8, 0, 30), 10)
    local si = ico(sr, "circle", 10, C.gr); si.Position = UDim2.new(0, 10, 0.5, -5)
    local sl = Instance.new("TextLabel", sr)
    sl.Size = UDim2.new(1, -32, 1, 0); sl.Position = UDim2.new(0, 26, 0, 0)
    sl.BackgroundTransparency = 1; sl.Text = "Live: Idle"
    sl.TextColor3 = C.gr; sl.Font = Enum.Font.GothamBlack; sl.TextSize = 10
    sl.TextXAlignment = Enum.TextXAlignment.Left; sl.ZIndex = 5
    GR.stLbl = sl; GR.stIco = si
    
    -- TAB 2: AIMBOT
    local t2 = TCont[2]
    sec(t2, "AIMBOT")
    tgl(t2, "Aimbot", "Stick camera at target", function() return Cf.Aimbot end, function(v) Cf.Aimbot = v end)
    tgl(t2, "Silent Aim", "Silent aim remotes", function() return Cf.SilentAim end, function(v) Cf.SilentAim = v end)
    tgl(t2, "Perfect Aim", "100% hit predict", function() return Cf.PerfectAim end, function(v) Cf.PerfectAim = v end)
    drp(t2, "Aim Mode", {"FOV", "360"}, function() return Cf.AimMode end, function(v) Cf.AimMode = v end)
    tgl(t2, "FOV Circle", "Show FOV circle", function() return Cf.FOVCircle end, function(v) Cf.FOVCircle = v end)
    sld(t2, "FOV Size", function() return Cf.FOVSize end, function(v) Cf.FOVSize = v end, 60, 750)
    drp(t2, "FOV Mode", {"Middle", "Mouse"}, function() return Cf.FOVMode end, function(v) Cf.FOVMode = v end)
    sld(t2, "Aim Range", function() return Cf.AimRange end, function(v) Cf.AimRange = v end, 50, 600)
    drp(t2, "Hitbox", {"Head", "Torso"}, function() return Cf.Hitbox end, function(v) Cf.Hitbox = v end)
    
    -- TAB 3: HAKI
    local t3 = TCont[3]
    sec(t3, "MOVEMENT")
    tgl(t3, "Inf Jump", "Jump in freefall", function() return Cf.InfJump end, function(v) Cf.InfJump = v end)
    tgl(t3, "Walk On Water", "Hover over water", function() return Cf.WalkOnWater end, function(v) Cf.WalkOnWater = v end)
    tgl(t3, "Anti AFK", "Prevent idle kick", function() return Cf.AntiAFK end, function(v) Cf.AntiAFK = v end)
    sec(t3, "REAL HAKI")
    tgl(t3, "Buso Haki", "Toggle Buso with J", function() return Cf.AutoBuso end, function(v) Cf.AutoBuso = v end)
    tgl(t3, "Ken Haki", "Toggle Observation / Ken", function() return Cf.AutoKen end, function(v) Cf.AutoKen = v end)
    tgl(t3, "Fullbody", "Toggle Fullbody with K", function() return Cf.Fullbody end, function(v) Cf.Fullbody = v end)
    sec(t3, "RACE")
    tgl(t3, "Race V3", "Auto V3", function() return Cf.RaceV3 end, function(v) Cf.RaceV3 = v end)
    tgl(t3, "Race V4", "Auto V4", function() return Cf.RaceV4 end, function(v) Cf.RaceV4 = v end)
    tgl(t3, "Auto V4 Tactical", "Low HP trigger", function() return Cf.AutoV4 end, function(v) Cf.AutoV4 = v end)
    drp(t3, "V4 A", {"Extremely Vulcan", "Bison", "Rabbit", "Cyborg", "Portal"}, function() return Cf.V4A end, function(v) Cf.V4A = v end)
    drp(t3, "V4 B", {"Flash Step", "Lightning", "Nuke", "Fury", "Boiling"}, function() return Cf.V4B end, function(v) Cf.V4B = v end)
    
    -- TAB 4: ESP
    local t4 = TCont[4]
    sec(t4, "ESP (REAL)")
    tgl(t4, "ESP", "Master switch", function() return Cf.ESP end, function(v) Cf.ESP = v end)
    tgl(t4, "Highlight", "Model highlight", function() return Cf.ESPHL end, function(v) Cf.ESPHL = v end)
    tgl(t4, "Box", "3D box adornment", function() return Cf.ESPBox end, function(v) Cf.ESPBox = v end)
    tgl(t4, "Name + Dist", "Billboard label", function() return Cf.ESPName end, function(v) Cf.ESPName = v end)
    tgl(t4, "HP Bar", "Health bar", function() return Cf.ESPHP end, function(v) Cf.ESPHP = v end)
    sld(t4, "Max Dist", function() return Cf.ESPMax end, function(v) Cf.ESPMax = v end, 50, 800)
    
    -- TAB 5: CONFIG
    local t5 = TCont[5]
    sec(t5, "PERFORMANCE")
    tgl(t5, "Auto Lag Reduce", "Adaptive local visual optimization", function() return Cf.AutoLagReduce end, function(v) Cf.AutoLagReduce = v; applyVisualPerformance() end)
    tgl(t5, "Low Graphics", "Hide heavy local visual effects", function() return Cf.LowGraphics end, function(v) Cf.LowGraphics = v; applyVisualPerformance() end)
    tgl(t5, "Hide VFX", "Disable particles, beams and post effects", function() return Cf.HideVFX end, function(v) Cf.HideVFX = v; applyVisualPerformance() end)
    sec(t5, "CHRISTMAS THEME")
    tgl(t5, "Christmas Background", "Winter colors and animated sparkle", function() return Cf.ChristmasMode end, function(v) Cf.ChristmasMode = v; applyChristmasTheme() end)
    tgl(t5, "Christmas Music", "Merry Holidays audio", function() return Cf.ChristmasMusic end, function(v) Cf.ChristmasMusic = v; setChristmasMusic(v) end)
    tgl(t5, "Auto Start", "Restore saved local settings at launch", function() return Cf.AutoStart end, function(v) Cf.AutoStart = v end)
    sec(t5, "HUMAN ENGINE")
    tgl(t5, "Human Engine", "Gaussian delays", function() return Cf.HumanEngine end, function(v) Cf.HumanEngine = v end)
    sld(t5, "React Min ms", function() return Cf.ReactionMin end, function(v) Cf.ReactionMin = v end, 80, 400)
    sld(t5, "React Max ms", function() return Cf.ReactionMax end, function(v) Cf.ReactionMax = v end, 100, 500)
    tgl(t5, "Aim Jitter", "Micro jitter", function() return Cf.AimJitter end, function(v) Cf.AimJitter = v end)
    sld(t5, "Errors %", function() return Cf.HumanErrors end, function(v) Cf.HumanErrors = v end, 0, 20)
    
    local sv = Instance.new("TextButton", t5)
    sv.Size = UDim2.new(0, 160, 0, 30); sv.BackgroundColor3 = C.gr
    sv.Text = "SAVE CONFIG"; sv.TextColor3 = C.ink
    sv.Font = Enum.Font.GothamBlack; sv.TextSize = 12
    sv.BorderSizePixel = 0; sv.AutoButtonColor = false
    Instance.new("UICorner", sv).CornerRadius = UDim.new(0, 9)
    ink(sv, 2, C.ink)
    sv.MouseButton1Click:Connect(function()
        local ok = saveCfg()
        sv.Text = ok and "CONFIG SAVED" or "SAVE UNAVAILABLE"
        task.delay(1.4, function() if sv and sv.Parent then sv.Text = "SAVE CONFIG" end end)
    end)
    
    local ld = Instance.new("TextButton", t5)
    ld.Size = UDim2.new(0, 160, 0, 30); ld.BackgroundColor3 = C.yl
    ld.Text = "LOAD CONFIG"; ld.TextColor3 = C.ink
    ld.Font = Enum.Font.GothamBlack; ld.TextSize = 12
    ld.BorderSizePixel = 0; ld.AutoButtonColor = false
    Instance.new("UICorner", ld).CornerRadius = UDim.new(0, 9)
    ink(ld, 2, C.ink)
    ld.MouseButton1Click:Connect(function()
        local ok = loadCfg()
        if ok then
            if GR.refresh then GR.refresh() end
            applyVisualPerformance()
            setChristmasMusic(Cf.ChristmasMusic)
        end
        ld.Text = ok and "CONFIG LOADED" or "LOAD UNAVAILABLE"
        task.delay(1.4, function() if ld and ld.Parent then ld.Text = "LOAD CONFIG" end end)
    end)
    
    function GR.refresh()
        for _, f in ipairs(GR._rf) do pcall(f) end
        applyChristmasTheme()
    end
end

-- Status Update Loop
local lastGui = 0
local function updStatus()
    if GR.stLbl then GR.stLbl.Text = "Live: " .. St.status end
    if GR.ftr then
        GR.ftr.Text = string.format("FPS %d | PING %d | MODE %s | RANGE %d",
            St.fps, St.ping, St.mode, Cf.AimRange)
    end
    if GR.stIco then
        local col = C.gr
        if St.mode == "EVADE" then col = C.yl
        elseif St.mode == "ESCAPE" then col = C.rd
        elseif St.mode == "ENGAGE" then col = C.yl
        elseif St.mode == "IDLE" then col = C.wh end
        GR.stIco.BackgroundColor3 = col
    end
    if GR.stLbl then
        local c = C.gr
        if St.mode == "ESCAPE" or St.status == "PANIC" then c = C.rd
        elseif St.mode == "EVADE" or St.mode == "ENGAGE" then c = C.yl
        elseif St.mode == "IDLE" then c = C.wh end
        GR.stLbl.TextColor3 = c
    end
end

-- Keybind Handler
local function bindKeys()
    U.InputBegan:Connect(function(ip, gp)
        if gp then return end
        if ip.KeyCode == Cf.PanicKey then panic()
        elseif ip.KeyCode == Cf.GuiKey then
            if GR.wrap then GR.wrap.Visible = not GR.wrap.Visible end
        end
    end)
end

-- Boot Sequence
local function boot()
    loadCfg()
    mkGUI()
    if Cf.AutoStart then
        Cf.AutoLagReduce = true
        applyVisualPerformance()
    end
    startPerformanceWatcher()
    setChristmasMusic(Cf.ChristmasMusic)
    bindKeys()
    instSA()
    task.spawn(bindKnownRemotes)
    pcall(function() VU:CaptureController() end)
    St.status = "Idle"
    updStatus()
    
    local fa, ff = 0, 0
    R.Heartbeat:Connect(function(dt)
        if not St.run then return end
        fa = fa + dt; ff = ff + 1
        if fa >= 1 then
            St.fps = math.floor(ff / fa + 0.5); fa = 0; ff = 0
            local ok, pg = pcall(function() return LP:GetNetworkPing() * 1000 end)
            if ok and pg then St.ping = math.floor(pg) end
        end
        pcall(tickCombat)
        pcall(updAimbot)
        local t = now()
        if t - lastGui > 0.25 then lastGui = t; pcall(updStatus) end
    end)
    
    -- Anti-AFK Loop
    task.spawn(function()
        while St.run do
            task.wait(3)
            pcall(function() VU:CaptureController() end)
            if Cf.AntiAFK then
                pcall(function()
                    VU:Button1Down(Vector2.new(0, 0), Cam.CFrame)
                    VU:Button1Up(Vector2.new(0, 0), Cam.CFrame)
                end)
            end
        end
    end)
    
    -- Auto-Save Loop
    task.spawn(function()
        while St.run do task.wait(30); saveCfg() end
    end)
end

boot()
