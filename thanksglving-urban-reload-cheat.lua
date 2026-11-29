--!nocheck
-- TGK: @ROBLOXHVHRU | Universal Roblox Luau Hub v3 (Optimized + Sleek UI + Drawing ESP + World + TP Binds + StreamSpoof)
-- Features: Ragebot, Aimbot, Wallshot, Spin/Anti-Aim, Keybinds (Mouse+KB), TP Menu w/ Binds, Drawing ESP + Chams, World (Skybox/Saturation), StreamSpoof, Speedhack, Fly, SpeedCar

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================================
-- CONFIGURATION
-- ============================================================================
local Config = {
    Brand = "TGK: @ROBLOXHVHRU",
    Subtitle = "Recode v3",
    ToggleKey = Enum.KeyCode.RightShift,
    CustomLogoFile = "logo_wtf.jpg",

    Aim = {
        Enabled = false,
        HardLock = true,
        IgnoreFOV = false,
        RequireRMB = true,
        TargetPart = "Head", -- "Head" | "Body"
        FOV = 220,
        Smoothness = 1.0,
        Prediction = 0.04,
        WallCheck = true,
        TeamCheck = true,
    },

    SilentAim = {
        Enabled = false,
        AlwaysHead = true,
        FOV = 600,
        IgnoreFOV = true,
        WallCheck = false,
        TeamCheck = true,
        HitChance = 100,
        Prediction = 0.00,
        ShowFOV = true,
    },

    Ragebot = {
        Enabled = false,
        MaxDistance = 1000,
        FireDelay = 0.05,
        Prediction = 0.08,
        WallCheck = false,
        TeamCheck = true,
        AutoEquip = false,
    },

    Triggerbot = {
        Enabled = false,
        Delay = 0.01,
        HeadOnly = false,
        TeamCheck = true,
    },

    Weapon = {
        FastFire = false,
        MultiShot = false,
        BulletsPerShot = 5,
        DamageBoost = false,
        RemoteMultiHit = false,
        DamageMult = 3,
        LogRemotes = false,
    },

    Player = {
        GodMode = false,
        DeleteHumanoid = false,
        Invisible = false,
        InvisibleMode = "Underground", -- "Underground" | "Desync"
        AntiCheatSpoof = true,
    },

    Wallshot = {
        Enabled = false,
        MaxPenetrations = 8,
    },

    AntiAim = {
        Enabled = false,
        Mode = "Spin", -- "Spin" | "Cut Head" | "Spin + Cut"
        SpinSpeed = 1800,
        HeadSpin = true,
    },

    Teleport = {
        MaxPoints = 10,
        Points = {}, -- { { Name = "...", Pos = Vector3, Bind = nil | { Type, Value } } }
    },

    Binds = {
        StreamSpoofEnabled = { Type = "KeyCode", Value = Enum.KeyCode.F10 },
    },

    Visuals = {
        ESP = false,
        Skeleton = true,
        HealthBar = true,
        BoxType = "Off", -- "Off" | "Corner" | "Full"
        ShowName = false,
        ShowDistance = false,
        ShowWeapon = false,
        Tracers = false,
        Chams = false,
        ChamsFillTrans = 0.72,
        MaxDistance = 1200,
        TeamCheck = true,
        Watermark = false,
        ShowFOV = true,
    },

    World = {
        Enabled = false,
        Preset = "Original", -- "Original" | "Midnight" | "Nebula" | "Sunset" | "Crimson" | "Void"
        CustomSkyboxId = "",
        Saturation = 0.25,
        Brightness = 0.0,
        Contrast = 0.08,
        Tint = "None", -- "None" | "Cool Blue" | "Violet" | "Warm Gold" | "Crimson" | "Mint"
        ClockTime = 14,
        OverrideTime = false,
        Fullbright = false,
        NoFog = false,
        BloomEnabled = false,
        BloomIntensity = 0.8,
    },

    StreamSpoof = {
        Enabled = false,
    },

    Menu = {
        Theme = "Obsidian (B&W)",
        Scale = 1.0,
        Opacity = 0.02,
    },

    HUD = {
        DockEnabled = true,
        KeybindsWidget = true,
        Notifications = true,
    },

    Movement = {
        SpeedEnabled = false,
        WalkSpeed = 36,
        FlyEnabled = false,
        FlySpeed = 65,
        SpiderEnabled = false,
        SpiderSpeed = 26,
        SpeedCarEnabled = false,
        CarSpeed = 140,
    },

    Colors = {
        Bg = Color3.fromRGB(9, 9, 11),
        Panel = Color3.fromRGB(14, 14, 17),
        Card = Color3.fromRGB(20, 20, 24),
        CardHover = Color3.fromRGB(28, 28, 34),
        Border = Color3.fromRGB(40, 40, 48),
        Divider = Color3.fromRGB(30, 30, 36),
        TrackOff = Color3.fromRGB(38, 38, 45),
        Accent = Color3.fromRGB(255, 255, 255),
        Accent2 = Color3.fromRGB(190, 190, 200),
        Success = Color3.fromRGB(74, 222, 128),
        Warning = Color3.fromRGB(235, 235, 240),
        White = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(244, 244, 248),
        Muted = Color3.fromRGB(136, 136, 146),
        Enemy = Color3.fromRGB(240, 75, 85),
        Team = Color3.fromRGB(200, 200, 210),
    },
}

-- ============================================================================
-- STATE, CACHES & CLEANUP
-- ============================================================================
local Unloaded = false
local Connections = {}
local ESPObjects = {}
local PlayerCache = {} -- [Player] = { Char, HRP, Hum, Head, IsTeam, TeamTick, ToolName, ToolTick }
local FlyMovers = {}
local SavedSeatStats = {}
local FovCircle = nil
local RootGui = nil
local MainWindow = nil
local MainScale = nil
local WatermarkFrame = nil
local MenuVisible = true
local LastRageShot = 0
local IsBinding = false
local BindRegistry = {}
local WallshotHookActive = false
local HookStatus = { Namecall = false, Index = false, NewIndex = false, RaycastFn = false }
local AntiAimAngle = 0
local HeadSpinAngle = 0
local SavedAutoRotate = nil
local SavedNeck = nil
local SavedNeckC0 = nil
local SavedHeadState = nil
local CurrentLockPos = nil
local CurrentLockPart = nil
local SilentTargetPos = nil
local SilentTargetPart = nil
local LockedPlayer = nil
local LastTriggerShot = 0
local IsSendingMouse = false
local IsMultiplyingRemote = false
local SavedToolStats = {}
local SavedRootJoint = nil
local SavedRootC0 = nil
local SavedPartFlags = {}
local SavedHumanoid = nil
local SavedDesyncCF = nil
local GodDisabledDead = false
local CachedMyChar = nil
local CachedMyHRP = nil
local CachedMyHum = nil
local LastToolRef = nil
local LastToolScan = 0
local LastInvChar = nil
local LastInvScan = 0
local SavedWalkSpeed = nil
local NotifyFn = nil
local ApplyStreamSpoofFn = nil

-- Pre-allocated RaycastParams (avoids per-frame GC allocation)
local LOSParams = RaycastParams.new()
LOSParams.FilterType = Enum.RaycastFilterType.Exclude
LOSParams.RespectCanCollide = true

local MoveParams = RaycastParams.new()
MoveParams.FilterType = Enum.RaycastFilterType.Exclude
MoveParams.RespectCanCollide = true

local SpiderParams = RaycastParams.new()
SpiderParams.FilterType = Enum.RaycastFilterType.Exclude
SpiderParams.RespectCanCollide = true

local TriggerIncludeParams = RaycastParams.new()
TriggerIncludeParams.FilterType = Enum.RaycastFilterType.Include

local TriggerExcludeParams = RaycastParams.new()
TriggerExcludeParams.FilterType = Enum.RaycastFilterType.Exclude
TriggerExcludeParams.RespectCanCollide = false

local WallshotIncludeParams = RaycastParams.new()
WallshotIncludeParams.FilterType = Enum.RaycastFilterType.Include

-- Cached TweenInfos
local TI_Fast = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TI_Smooth = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TI_Spring = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function track(conn)
    table.insert(Connections, conn)
    return conn
end

local function tween(obj, info, props)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local function getUIContainer()
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and typeof(res) == "Instance" then return res end
    end
    local pGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local okCore = pcall(function()
        local test = Instance.new("Folder")
        test.Parent = CoreGui
        test:Destroy()
    end)
    if okCore then return CoreGui end
    return pGui or CoreGui
end

local uiParent = getUIContainer()
local oldGui = uiParent:FindFirstChild("ROBLOXHVHRU_Hub_UI")
if oldGui then oldGui:Destroy() end

local OkMouse, CachedMouse = pcall(function() return LocalPlayer:GetMouse() end)

local OtherPlayers = {}
do
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(OtherPlayers, plr)
        end
    end
end

track(Players.PlayerAdded:Connect(function(plr)
    if plr ~= LocalPlayer and not table.find(OtherPlayers, plr) then
        table.insert(OtherPlayers, plr)
    end
end))

if LocalPlayer then
    track(LocalPlayer:GetPropertyChangedSignal("Team"):Connect(function()
        for _, entry in pairs(PlayerCache) do
            entry.TeamTick = 0
        end
    end))
end

track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
end))

-- ============================================================================
-- HELPERS & PLAYER CACHE
-- ============================================================================
local function computeIsTeammate(player)
    if not player or player == LocalPlayer then return false end
    if LocalPlayer.Team and player.Team then
        return LocalPlayer.Team == player.Team
    end
    if LocalPlayer.TeamColor and player.TeamColor and (not LocalPlayer.Neutral or not player.Neutral) then
        if LocalPlayer.TeamColor == player.TeamColor then return true end
    end
    local myAttr = LocalPlayer:GetAttribute("Team") or LocalPlayer:GetAttribute("TeamName") or LocalPlayer:GetAttribute("TeamId")
    local theirAttr = player:GetAttribute("Team") or player:GetAttribute("TeamName") or player:GetAttribute("TeamId")
    if myAttr ~= nil and theirAttr ~= nil then
        return myAttr == theirAttr
    end
    local myChar, theirChar = LocalPlayer.Character, player.Character
    if myChar and theirChar then
        local mcAttr = myChar:GetAttribute("Team") or myChar:GetAttribute("TeamName") or myChar:GetAttribute("TeamId")
        local tcAttr = theirChar:GetAttribute("Team") or theirChar:GetAttribute("TeamName") or theirChar:GetAttribute("TeamId")
        if mcAttr ~= nil and tcAttr ~= nil then
            return mcAttr == tcAttr
        end
        if myChar.Parent and theirChar.Parent and myChar.Parent == theirChar.Parent and myChar.Parent ~= Workspace then
            local pName = string.lower(myChar.Parent.Name)
            if pName ~= "characters" and pName ~= "players" and pName ~= "entities" then
                return true
            end
        end
    end
    return false
end

local function getPlayerEntry(player, now)
    local entry = PlayerCache[player]
    if not entry then
        entry = { TeamTick = 0, ToolTick = 0, IsTeam = false, ToolName = "" }
        PlayerCache[player] = entry
    end
    local char = player.Character
    if char ~= entry.Char then
        entry.Char = char
        entry.HRP = char and char:FindFirstChild("HumanoidRootPart") or nil
        entry.Hum = char and char:FindFirstChildOfClass("Humanoid") or nil
        entry.Head = char and char:FindFirstChild("Head") or nil
        entry.TeamTick = 0
        entry.ToolTick = 0
    elseif char then
        if not entry.HRP or entry.HRP.Parent ~= char then
            entry.HRP = char:FindFirstChild("HumanoidRootPart")
        end
        if not entry.Hum or entry.Hum.Parent ~= char then
            entry.Hum = char:FindFirstChildOfClass("Humanoid")
        end
        if not entry.Head or entry.Head.Parent ~= char then
            entry.Head = char:FindFirstChild("Head")
        end
    end
    local t = now or os.clock()
    if (t - entry.TeamTick) >= 1.25 then
        entry.TeamTick = t
        entry.IsTeam = computeIsTeammate(player)
    end
    return entry
end

local function isTeammate(player)
    if not player or player == LocalPlayer then return false end
    return getPlayerEntry(player).IsTeam
end

local function getCharParts(player)
    if not player then return nil, nil, nil end
    if player == LocalPlayer then
        local char = CachedMyChar or player.Character
        if not char then return nil, nil, nil end
        if not CachedMyHRP or CachedMyHRP.Parent ~= char then
            CachedMyHRP = char:FindFirstChild("HumanoidRootPart")
        end
        if not CachedMyHum or CachedMyHum.Parent ~= char then
            CachedMyHum = char:FindFirstChildOfClass("Humanoid")
        end
        return char, CachedMyHRP, CachedMyHum
    end
    local e = getPlayerEntry(player)
    return e.Char, e.HRP, e.Hum
end

local function resolveTargetPart(char, forceHead)
    if forceHead or Config.Aim.TargetPart == "Head" then
        return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    else
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    end
end

local function getAimCenter()
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
        return Camera.ViewportSize * 0.5
    end
    return UserInputService:GetMouseLocation()
end

local LOSFilter = { nil, nil }
local function hasLOS(origin, part, wallCheckEnabled)
    if Config.Wallshot.Enabled or not wallCheckEnabled then return true end
    local char = CachedMyChar or LocalPlayer.Character
    if char then
        LOSFilter[1] = char
        LOSFilter[2] = part.Parent
        LOSParams.FilterDescendantsInstances = LOSFilter
    else
        LOSParams.FilterDescendantsInstances = { part.Parent }
    end
    local hit = Workspace:Raycast(origin, part.Position - origin, LOSParams)
    return hit == nil or hit.Instance.Transparency > 0.5
end

-- ============================================================================
-- FEATURE: WORLD (SKYBOX, ATMOSPHERE, SATURATION, BRIGHTNESS, BLOOM, FOG)
-- ============================================================================
local TintPresets = {
    ["None"] = Color3.new(1, 1, 1),
    ["Cool Blue"] = Color3.fromRGB(205, 226, 255),
    ["Violet"] = Color3.fromRGB(232, 205, 255),
    ["Warm Gold"] = Color3.fromRGB(255, 232, 195),
    ["Crimson"] = Color3.fromRGB(255, 195, 205),
    ["Mint"] = Color3.fromRGB(200, 255, 230),
}

local WorldPresets = {
    Midnight = {
        ClockTime = 0,
        Ambient = Color3.fromRGB(35, 45, 75),
        OutdoorAmbient = Color3.fromRGB(45, 58, 95),
        ColorShiftTop = Color3.fromRGB(20, 30, 65),
        FogColor = Color3.fromRGB(16, 20, 36),
        FogEnd = 1200,
        StarCount = 4500,
        Celestial = true,
        AtmoColor = Color3.fromRGB(35, 50, 95),
        AtmoDecay = Color3.fromRGB(14, 18, 35),
        AtmoDensity = 0.28,
        AtmoHaze = 1.2,
    },
    Nebula = {
        ClockTime = 21.5,
        Ambient = Color3.fromRGB(70, 48, 105),
        OutdoorAmbient = Color3.fromRGB(85, 58, 130),
        ColorShiftTop = Color3.fromRGB(140, 80, 210),
        FogColor = Color3.fromRGB(42, 26, 68),
        FogEnd = 1400,
        StarCount = 5000,
        Celestial = true,
        AtmoColor = Color3.fromRGB(125, 75, 200),
        AtmoDecay = Color3.fromRGB(45, 20, 80),
        AtmoDensity = 0.30,
        AtmoHaze = 2.0,
    },
    Sunset = {
        ClockTime = 17.8,
        Ambient = Color3.fromRGB(105, 65, 85),
        OutdoorAmbient = Color3.fromRGB(140, 85, 105),
        ColorShiftTop = Color3.fromRGB(255, 135, 95),
        FogColor = Color3.fromRGB(180, 95, 115),
        FogEnd = 1600,
        StarCount = 1200,
        Celestial = true,
        AtmoColor = Color3.fromRGB(240, 120, 95),
        AtmoDecay = Color3.fromRGB(120, 45, 85),
        AtmoDensity = 0.32,
        AtmoHaze = 2.4,
    },
    Crimson = {
        ClockTime = 23.0,
        Ambient = Color3.fromRGB(85, 25, 35),
        OutdoorAmbient = Color3.fromRGB(105, 30, 42),
        ColorShiftTop = Color3.fromRGB(185, 30, 50),
        FogColor = Color3.fromRGB(55, 14, 22),
        FogEnd = 1100,
        StarCount = 3000,
        Celestial = true,
        AtmoColor = Color3.fromRGB(175, 30, 45),
        AtmoDecay = Color3.fromRGB(65, 10, 18),
        AtmoDensity = 0.34,
        AtmoHaze = 1.8,
    },
    Void = {
        ClockTime = 0,
        Ambient = Color3.fromRGB(28, 30, 40),
        OutdoorAmbient = Color3.fromRGB(34, 38, 52),
        ColorShiftTop = Color3.fromRGB(10, 12, 18),
        FogColor = Color3.fromRGB(8, 9, 13),
        FogEnd = 900,
        StarCount = 0,
        Celestial = false,
        AtmoColor = Color3.fromRGB(12, 14, 20),
        AtmoDecay = Color3.fromRGB(6, 7, 10),
        AtmoDensity = 0.18,
        AtmoHaze = 0.4,
    },
}

local SavedWorldState = nil
local ManagedCC = nil
local ManagedBloom = nil
local ManagedSky = nil
local ManagedAtmo = nil

local function snapshotWorld()
    if SavedWorldState then return end
    SavedWorldState = {
        ClockTime = Lighting.ClockTime,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        ColorShiftTop = Lighting.ColorShift_Top,
        FogColor = Lighting.FogColor,
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart,
        Brightness = Lighting.Brightness,
        GlobalShadows = Lighting.GlobalShadows,
        HiddenSkies = {},
        HiddenAtmos = {},
    }
    for _, child in ipairs(Lighting:GetChildren()) do
        if child:IsA("Sky") and child.Name ~= "HVHRU_Sky" then
            table.insert(SavedWorldState.HiddenSkies, { Inst = child, Parent = child.Parent })
        elseif child:IsA("Atmosphere") and child.Name ~= "HVHRU_Atmo" then
            table.insert(SavedWorldState.HiddenAtmos, { Inst = child, Density = child.Density, Haze = child.Haze, Color = child.Color, Decay = child.Decay })
        end
    end
end

local function restoreWorld()
    if ManagedCC then ManagedCC:Destroy(); ManagedCC = nil end
    if ManagedBloom then ManagedBloom:Destroy(); ManagedBloom = nil end
    if ManagedSky then ManagedSky:Destroy(); ManagedSky = nil end
    if ManagedAtmo then ManagedAtmo:Destroy(); ManagedAtmo = nil end

    if SavedWorldState then
        pcall(function()
            Lighting.ClockTime = SavedWorldState.ClockTime
            Lighting.Ambient = SavedWorldState.Ambient
            Lighting.OutdoorAmbient = SavedWorldState.OutdoorAmbient
            Lighting.ColorShift_Top = SavedWorldState.ColorShiftTop
            Lighting.FogColor = SavedWorldState.FogColor
            Lighting.FogEnd = SavedWorldState.FogEnd
            Lighting.FogStart = SavedWorldState.FogStart
            Lighting.Brightness = SavedWorldState.Brightness
            Lighting.GlobalShadows = SavedWorldState.GlobalShadows
            for _, s in ipairs(SavedWorldState.HiddenSkies) do
                if s.Inst then s.Inst.Parent = Lighting end
            end
            for _, a in ipairs(SavedWorldState.HiddenAtmos) do
                if a.Inst and a.Inst.Parent then
                    a.Inst.Density = a.Density
                    a.Inst.Haze = a.Haze
                    a.Inst.Color = a.Color
                    a.Inst.Decay = a.Decay
                end
            end
        end)
        SavedWorldState = nil
    end
end

local function formatAssetId(raw)
    local trimmed = (raw or ""):match("^%s*(.-)%s*$")
    if trimmed == "" then return nil end
    if trimmed:match("^%d+$") then
        return "rbxassetid://" .. trimmed
    end
    if trimmed:match("^rbxassetid://%d+") then
        return trimmed
    end
    return nil
end

local function applyWorldSettings()
    if not Config.World.Enabled then
        restoreWorld()
        return
    end
    snapshotWorld()

    -- ColorCorrection (Saturation, Brightness, Contrast, Tint)
    if not ManagedCC or ManagedCC.Parent ~= Lighting then
        ManagedCC = Instance.new("ColorCorrectionEffect")
        ManagedCC.Name = "HVHRU_CC"
        ManagedCC.Parent = Lighting
    end
    ManagedCC.Enabled = true
    ManagedCC.Saturation = Config.World.Saturation
    ManagedCC.Brightness = Config.World.Brightness
    ManagedCC.Contrast = Config.World.Contrast
    ManagedCC.TintColor = TintPresets[Config.World.Tint] or Color3.new(1, 1, 1)

    -- Bloom
    if Config.World.BloomEnabled then
        if not ManagedBloom or ManagedBloom.Parent ~= Lighting then
            ManagedBloom = Instance.new("BloomEffect")
            ManagedBloom.Name = "HVHRU_Bloom"
            ManagedBloom.Parent = Lighting
        end
        ManagedBloom.Enabled = true
        ManagedBloom.Intensity = Config.World.BloomIntensity
        ManagedBloom.Size = 24
        ManagedBloom.Threshold = 1.15
    elseif ManagedBloom then
        ManagedBloom:Destroy()
        ManagedBloom = nil
    end

    -- Preset Sky + Atmosphere + Lighting
    local preset = WorldPresets[Config.World.Preset]
    local customAsset = formatAssetId(Config.World.CustomSkyboxId)

    if preset or customAsset then
        if SavedWorldState then
            for _, s in ipairs(SavedWorldState.HiddenSkies) do
                if s.Inst and s.Inst.Parent == Lighting then
                    s.Inst.Parent = nil
                end
            end
        end

        if not ManagedSky or ManagedSky.Parent ~= Lighting then
            ManagedSky = Instance.new("Sky")
            ManagedSky.Name = "HVHRU_Sky"
            ManagedSky.Parent = Lighting
        end

        if customAsset then
            ManagedSky.SkyboxBk = customAsset
            ManagedSky.SkyboxDn = customAsset
            ManagedSky.SkyboxFt = customAsset
            ManagedSky.SkyboxLf = customAsset
            ManagedSky.SkyboxRt = customAsset
            ManagedSky.SkyboxUp = customAsset
        end

        if preset then
            ManagedSky.StarCount = preset.StarCount
            ManagedSky.CelestialBodiesShown = preset.Celestial
            Lighting.Ambient = preset.Ambient
            Lighting.OutdoorAmbient = preset.OutdoorAmbient
            Lighting.ColorShift_Top = preset.ColorShiftTop
            Lighting.FogColor = preset.FogColor
            Lighting.FogEnd = preset.FogEnd
            if not Config.World.OverrideTime then
                Lighting.ClockTime = preset.ClockTime
            end

            local existingAtmo = Lighting:FindFirstChildOfClass("Atmosphere")
            if existingAtmo and existingAtmo.Name ~= "HVHRU_Atmo" then
                existingAtmo.Color = preset.AtmoColor
                existingAtmo.Decay = preset.AtmoDecay
                existingAtmo.Density = Config.World.NoFog and 0 or preset.AtmoDensity
                existingAtmo.Haze = Config.World.NoFog and 0 or preset.AtmoHaze
            else
                if not ManagedAtmo or ManagedAtmo.Parent ~= Lighting then
                    ManagedAtmo = Instance.new("Atmosphere")
                    ManagedAtmo.Name = "HVHRU_Atmo"
                    ManagedAtmo.Parent = Lighting
                end
                ManagedAtmo.Color = preset.AtmoColor
                ManagedAtmo.Decay = preset.AtmoDecay
                ManagedAtmo.Density = Config.World.NoFog and 0 or preset.AtmoDensity
                ManagedAtmo.Haze = Config.World.NoFog and 0 or preset.AtmoHaze
            end
        end
    else
        -- Original preset: restore original sky/lighting base while keeping CC/Bloom/Fullbright/NoFog
        if ManagedSky then ManagedSky:Destroy(); ManagedSky = nil end
        if ManagedAtmo then ManagedAtmo:Destroy(); ManagedAtmo = nil end
        if SavedWorldState then
            for _, s in ipairs(SavedWorldState.HiddenSkies) do
                if s.Inst then s.Inst.Parent = Lighting end
            end
            for _, a in ipairs(SavedWorldState.HiddenAtmos) do
                if a.Inst and a.Inst.Parent then
                    a.Inst.Density = Config.World.NoFog and 0 or a.Density
                    a.Inst.Haze = Config.World.NoFog and 0 or a.Haze
                    a.Inst.Color = a.Color
                    a.Inst.Decay = a.Decay
                end
            end
            Lighting.Ambient = SavedWorldState.Ambient
            Lighting.OutdoorAmbient = SavedWorldState.OutdoorAmbient
            Lighting.ColorShift_Top = SavedWorldState.ColorShiftTop
            Lighting.FogColor = SavedWorldState.FogColor
            Lighting.FogEnd = SavedWorldState.FogEnd
            if not Config.World.OverrideTime then
                Lighting.ClockTime = SavedWorldState.ClockTime
            end
        end
    end

    if Config.World.OverrideTime then
        Lighting.ClockTime = Config.World.ClockTime
    end

    if Config.World.Fullbright then
        Lighting.Ambient = Color3.fromRGB(185, 185, 195)
        Lighting.OutdoorAmbient = Color3.fromRGB(185, 185, 195)
        Lighting.Brightness = 2.0
        Lighting.GlobalShadows = false
    elseif SavedWorldState then
        Lighting.Brightness = SavedWorldState.Brightness
        Lighting.GlobalShadows = SavedWorldState.GlobalShadows
    end

    if Config.World.NoFog then
        Lighting.FogEnd = 100000
        Lighting.FogStart = 100000
    elseif SavedWorldState and not preset then
        Lighting.FogEnd = SavedWorldState.FogEnd
        Lighting.FogStart = SavedWorldState.FogStart
    end
end

-- ============================================================================
-- FEATURE: SKELETON + RIGHT HEALTH BAR ESP (OPTIMIZED DRAWING API)
-- ============================================================================
local HasDrawing = pcall(function()
    local d = Drawing.new("Line")
    d:Remove()
end)

local R15BoneNames = {
    { "Head", "UpperTorso" },
    { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" },
    { "LeftUpperArm", "LeftLowerArm" },
    { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" },
    { "RightUpperArm", "RightLowerArm" },
    { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" },
    { "LeftUpperLeg", "LeftLowerLeg" },
    { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" },
    { "RightUpperLeg", "RightLowerLeg" },
    { "RightLowerLeg", "RightFoot" },
}

local R6BoneNames = {
    { "Head", "Torso" },
    { "Torso", "Left Arm" },
    { "Torso", "Right Arm" },
    { "Torso", "Left Leg" },
    { "Torso", "Right Leg" },
}

local function newDraw(kind, props)
    local obj = Drawing.new(kind)
    for k, v in pairs(props) do
        obj[k] = v
    end
    return obj
end

local function resolveSkeletonPairs(char)
    local pairsOut = {}
    local list = char:FindFirstChild("UpperTorso") and R15BoneNames or R6BoneNames
    for _, pair in ipairs(list) do
        local a = char:FindFirstChild(pair[1])
        local b = char:FindFirstChild(pair[2])
        if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
            table.insert(pairsOut, { a, b })
        end
    end
    return pairsOut
end

local function createESPEntry()
    return {
        Visible = false,
        BoneChar = nil,
        BoneTick = 0,
        BonePairs = {},
        SkelShown = nil,
        SkelActive = false,
        LastSkelCol = nil,
        BoxVis = false,
        LastBoxCol = nil,
        CornerVis = false,
        LastCornerCol = nil,
        HealthVis = false,
        NameVis = false,
        DistVis = false,
        WeaponVis = false,
        TracerVis = false,
        LastTracerCol = nil,
        LastName = nil,
        LastWeapon = nil,
        LastHpInt = -1,
        LastDistInt = -1,
        Highlight = nil,
        LastChamChar = nil,
        LastChamCol = nil,
        LastChamTrans = nil,
        FallbackBB = nil,
        FallbackLbl = nil,
    }
end

local function ensureSkelDraws(entry)
    if entry.SkeletonLines then return end
    entry.SkeletonOutlines = {}
    entry.SkeletonLines = {}
    entry.SkelShown = {}
    for i = 1, 14 do
        entry.SkeletonOutlines[i] = newDraw("Line", { Thickness = 2.6, Color = Color3.new(0, 0, 0), Transparency = 0.65, Visible = false })
        entry.SkeletonLines[i] = newDraw("Line", { Thickness = 1.3, Color = Config.Colors.White, Transparency = 1, Visible = false })
        entry.SkelShown[i] = false
    end
    entry.LastSkelCol = Config.Colors.White
end

local function hideSkelDraws(entry)
    if not entry.SkelActive or not entry.SkeletonLines then return end
    entry.SkelActive = false
    local shown = entry.SkelShown
    for i = 1, 14 do
        if shown[i] then
            entry.SkeletonOutlines[i].Visible = false
            entry.SkeletonLines[i].Visible = false
            shown[i] = false
        end
    end
end

local function ensureBoxDraws(entry)
    if entry.Box then return end
    entry.BoxOutline = newDraw("Square", { Thickness = 3, Filled = false, Color = Color3.new(0, 0, 0), Transparency = 0.75, Visible = false })
    entry.Box = newDraw("Square", { Thickness = 1, Filled = false, Color = Config.Colors.White, Transparency = 1, Visible = false })
    entry.LastBoxCol = Config.Colors.White
end

local function hideBoxDraws(entry)
    if not entry.BoxVis then return end
    entry.BoxVis = false
    if entry.Box then
        entry.BoxOutline.Visible = false
        entry.Box.Visible = false
    end
end

local function ensureCornerDraws(entry)
    if entry.Corners then return end
    entry.CornerOutlines = {}
    entry.Corners = {}
    for i = 1, 8 do
        entry.CornerOutlines[i] = newDraw("Line", { Thickness = 3, Color = Color3.new(0, 0, 0), Transparency = 0.75, Visible = false })
        entry.Corners[i] = newDraw("Line", { Thickness = 1.5, Color = Config.Colors.White, Transparency = 1, Visible = false })
    end
    entry.LastCornerCol = Config.Colors.White
end

local function hideCornerDraws(entry)
    if not entry.CornerVis then return end
    entry.CornerVis = false
    if entry.Corners then
        for i = 1, 8 do
            entry.CornerOutlines[i].Visible = false
            entry.Corners[i].Visible = false
        end
    end
end

local function ensureHealthDraws(entry)
    if entry.HealthFill then return end
    entry.HealthBg = newDraw("Line", { Thickness = 4, Color = Color3.fromRGB(9, 9, 11), Transparency = 0.9, Visible = false })
    entry.HealthFill = newDraw("Line", { Thickness = 2, Transparency = 1, Visible = false })
end

local function hideHealthDraws(entry)
    if not entry.HealthVis then return end
    entry.HealthVis = false
    if entry.HealthFill then
        entry.HealthBg.Visible = false
        entry.HealthFill.Visible = false
    end
end

local function ensureTracerDraws(entry)
    if entry.Tracer then return end
    entry.TracerOutline = newDraw("Line", { Thickness = 3, Color = Color3.new(0, 0, 0), Transparency = 0.5, Visible = false })
    entry.Tracer = newDraw("Line", { Thickness = 1.2, Color = Config.Colors.White, Transparency = 0.9, Visible = false })
    entry.LastTracerCol = Config.Colors.White
end

local function hideTracerDraws(entry)
    if not entry.TracerVis then return end
    entry.TracerVis = false
    if entry.Tracer then
        entry.TracerOutline.Visible = false
        entry.Tracer.Visible = false
    end
end

local function hideESPEntry(entry)
    if entry.Highlight and entry.Highlight.Enabled then
        entry.Highlight.Enabled = false
    end
    if entry.FallbackBB and entry.FallbackBB.Enabled then
        entry.FallbackBB.Enabled = false
    end
    if not entry.Visible then return end
    entry.Visible = false
    if HasDrawing then
        hideSkelDraws(entry)
        hideBoxDraws(entry)
        hideCornerDraws(entry)
        hideHealthDraws(entry)
        if entry.NameVis then
            entry.NameVis = false
            if entry.NameText then entry.NameText.Visible = false end
        end
        if entry.DistVis then
            entry.DistVis = false
            if entry.InfoText then entry.InfoText.Visible = false end
        end
        if entry.WeaponVis then
            entry.WeaponVis = false
            if entry.WeaponText then entry.WeaponText.Visible = false end
        end
        hideTracerDraws(entry)
    end
end

local function clearESP(player)
    local entry = ESPObjects[player]
    if not entry then return end
    if entry.Highlight then entry.Highlight:Destroy() end
    if entry.FallbackBB then entry.FallbackBB:Destroy() end
    if HasDrawing then
        pcall(function()
            if entry.SkeletonLines then
                for i = 1, 14 do
                    entry.SkeletonOutlines[i]:Remove()
                    entry.SkeletonLines[i]:Remove()
                end
            end
            if entry.Box then
                entry.BoxOutline:Remove()
                entry.Box:Remove()
            end
            if entry.Corners then
                for i = 1, 8 do
                    entry.CornerOutlines[i]:Remove()
                    entry.Corners[i]:Remove()
                end
            end
            if entry.HealthFill then
                entry.HealthBg:Remove()
                entry.HealthFill:Remove()
            end
            if entry.NameText then entry.NameText:Remove() end
            if entry.InfoText then entry.InfoText:Remove() end
            if entry.WeaponText then entry.WeaponText:Remove() end
            if entry.Tracer then
                entry.TracerOutline:Remove()
                entry.Tracer:Remove()
            end
        end)
    end
    ESPObjects[player] = nil
end

local function setCornerLine(outLine, mainLine, x1, y1, x2, y2, col, needVis, needCol)
    local p1 = Vector2.new(x1, y1)
    local p2 = Vector2.new(x2, y2)
    outLine.From = p1
    outLine.To = p2
    mainLine.From = p1
    mainLine.To = p2
    if needCol then
        mainLine.Color = col
    end
    if needVis then
        outLine.Visible = true
        mainLine.Visible = true
    end
end

local function healthColor(pct)
    if pct >= 0.5 then
        local t = (pct - 0.5) * 2
        return Color3.fromRGB(math.floor(245 - t * 210), 235, math.floor(55 + t * 40))
    end
    local t = pct * 2
    return Color3.fromRGB(245, math.floor(45 + t * 185), 55)
end

local TOP_HEAD_OFF = Vector3.new(0, 0.85, 0)
local TOP_HRP_OFF = Vector3.new(0, 2.6, 0)
local BOT_HRP_OFF = Vector3.new(0, 3.1, 0)
local PartProjCache = {}
local function updateESP()
    local espActive = Config.Visuals.ESP and not Config.StreamSpoof.Enabled
    if not espActive then
        for _, entry in pairs(ESPObjects) do
            hideESPEntry(entry)
        end
        return
    end
    if not Camera then return end

    local vp = Camera.ViewportSize
    local vpX, vpY = vp.X, vp.Y
    local camPos = Camera.CFrame.Position
    local tracerOrigin = Config.Visuals.Tracers and Vector2.new(vpX * 0.5, vpY - 4) or nil
    local now = os.clock()
    local col = Config.Colors.White
    local maxDist = Config.Visuals.MaxDistance
    local teamCheck = Config.Visuals.TeamCheck
    local useChams = Config.Visuals.Chams
    local chamsTrans = Config.Visuals.ChamsFillTrans
    local useSkel = Config.Visuals.Skeleton
    local boxType = Config.Visuals.BoxType
    local useHealth = Config.Visuals.HealthBar
    local useName = Config.Visuals.ShowName
    local useDist = Config.Visuals.ShowDistance
    local useWeapon = Config.Visuals.ShowWeapon
    local useTracers = Config.Visuals.Tracers

    for _, player in ipairs(OtherPlayers) do
        local pCache = getPlayerEntry(player, now)
        local char, hrp, hum, head = pCache.Char, pCache.HRP, pCache.Hum, pCache.Head
        local skipTeam = teamCheck and pCache.IsTeam

        if not skipTeam and char and hrp and hum and hum.Health > 0 then
            local hrpPos = hrp.Position
            local distFloat = (hrpPos - camPos).Magnitude
            if distFloat <= maxDist then
                local entry = ESPObjects[player]
                if not entry then
                    entry = createESPEntry()
                    ESPObjects[player] = entry
                end

                -- Optional Chams
                if useChams then
                    if not entry.Highlight or entry.Highlight.Parent ~= RootGui then
                        if entry.Highlight then entry.Highlight:Destroy() end
                        local hl = Instance.new("Highlight")
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.OutlineTransparency = 0.15
                        hl.Parent = RootGui
                        entry.Highlight = hl
                        entry.LastChamChar = nil
                        entry.LastChamCol = nil
                        entry.LastChamTrans = nil
                    end
                    local hl = entry.Highlight
                    if entry.LastChamChar ~= char then
                        entry.LastChamChar = char
                        hl.Adornee = char
                    end
                    if entry.LastChamCol ~= col then
                        entry.LastChamCol = col
                        hl.FillColor = col
                        hl.OutlineColor = col
                    end
                    if entry.LastChamTrans ~= chamsTrans then
                        entry.LastChamTrans = chamsTrans
                        hl.FillTransparency = chamsTrans
                    end
                    if not hl.Enabled then hl.Enabled = true end
                elseif entry.Highlight and entry.Highlight.Enabled then
                    entry.Highlight.Enabled = false
                end

                local topWorld = head and (head.Position + TOP_HEAD_OFF) or (hrpPos + TOP_HRP_OFF)
                local botWorld = hrpPos - BOT_HRP_OFF
                local topSP, topVis = Camera:WorldToViewportPoint(topWorld)
                local botSP, botVis = Camera:WorldToViewportPoint(botWorld)

                if (topVis or botVis) and topSP.Z > 0 and botSP.Z > 0 then
                    local boxH = math.clamp(botSP.Y - topSP.Y, 14, vpY * 1.4)
                    local boxW = boxH * 0.56
                    local cx = (topSP.X + botSP.X) * 0.5
                    if (cx + boxW) < -80 or (cx - boxW) > (vpX + 80) or botSP.Y < -80 or topSP.Y > (vpY + 80) then
                        hideESPEntry(entry)
                        continue
                    end

                    local x = math.floor(cx - boxW * 0.5)
                    local y = math.floor(topSP.Y)
                    local w = math.floor(boxW)
                    local h = math.floor(boxH)

                    if HasDrawing then
                        entry.Visible = true
                        local minX, maxX = x, x + w
                        local minY, maxY = y, y + h

                        -- White Skeleton ESP
                        if useSkel then
                            ensureSkelDraws(entry)
                            entry.SkelActive = true
                            if entry.BoneChar ~= char or (#entry.BonePairs < 5 and (now - entry.BoneTick) >= 0.5) then
                                entry.BoneChar = char
                                entry.BoneTick = now
                                entry.BonePairs = resolveSkeletonPairs(char)
                            end
                            local needCol = (entry.LastSkelCol ~= col)
                            if needCol then
                                entry.LastSkelCol = col
                            end
                            table.clear(PartProjCache)
                            local boneMinX, boneMaxX = math.huge, -math.huge
                            local boneCount = 0
                            local shown = entry.SkelShown
                            local outlines = entry.SkeletonOutlines
                            local lines = entry.SkeletonLines
                            local bonePairs = entry.BonePairs
                            local pairCount = #bonePairs
                            for i = 1, pairCount do
                                local pair = bonePairs[i]
                                local a, b = pair[1], pair[2]
                                if a.Parent and b.Parent then
                                    local p1 = PartProjCache[a]
                                    if p1 == nil then
                                        local sp1 = Camera:WorldToViewportPoint(a.Position)
                                        p1 = (sp1.Z > 0) and Vector2.new(sp1.X, sp1.Y) or false
                                        PartProjCache[a] = p1
                                    end
                                    local p2 = PartProjCache[b]
                                    if p2 == nil then
                                        local sp2 = Camera:WorldToViewportPoint(b.Position)
                                        p2 = (sp2.Z > 0) and Vector2.new(sp2.X, sp2.Y) or false
                                        PartProjCache[b] = p2
                                    end
                                    if p1 and p2 then
                                        boneCount += 1
                                        if p1.X < boneMinX then boneMinX = p1.X end
                                        if p2.X < boneMinX then boneMinX = p2.X end
                                        if p1.X > boneMaxX then boneMaxX = p1.X end
                                        if p2.X > boneMaxX then boneMaxX = p2.X end
                                        local ol = outlines[i]
                                        local ln = lines[i]
                                        ol.From = p1
                                        ol.To = p2
                                        ln.From = p1
                                        ln.To = p2
                                        if needCol then ln.Color = col end
                                        if not shown[i] then
                                            ol.Visible = true
                                            ln.Visible = true
                                            shown[i] = true
                                        end
                                    elseif shown[i] then
                                        outlines[i].Visible = false
                                        lines[i].Visible = false
                                        shown[i] = false
                                    end
                                elseif shown[i] then
                                    outlines[i].Visible = false
                                    lines[i].Visible = false
                                    shown[i] = false
                                end
                            end
                            for i = pairCount + 1, 14 do
                                if shown[i] then
                                    outlines[i].Visible = false
                                    lines[i].Visible = false
                                    shown[i] = false
                                end
                            end
                            if boneCount > 0 and boneMaxX > boneMinX then
                                maxX = math.max(maxX, math.floor(boneMaxX))
                                minX = math.min(minX, math.floor(boneMinX))
                            end
                        else
                            hideSkelDraws(entry)
                        end

                        -- Optional Box (Off by default)
                        if boxType == "Full" then
                            ensureBoxDraws(entry)
                            hideCornerDraws(entry)
                            local posV = Vector2.new(x, y)
                            local sizeV = Vector2.new(w, h)
                            entry.BoxOutline.Position = posV
                            entry.BoxOutline.Size = sizeV
                            entry.Box.Position = posV
                            entry.Box.Size = sizeV
                            if entry.LastBoxCol ~= col then
                                entry.LastBoxCol = col
                                entry.Box.Color = col
                            end
                            if not entry.BoxVis then
                                entry.BoxVis = true
                                entry.BoxOutline.Visible = true
                                entry.Box.Visible = true
                            end
                        elseif boxType == "Corner" then
                            ensureCornerDraws(entry)
                            hideBoxDraws(entry)
                            local cl = math.max(4, math.floor(w * 0.28))
                            local cv = math.max(4, math.floor(h * 0.22))
                            local needVis = not entry.CornerVis
                            local needCol = (entry.LastCornerCol ~= col)
                            if needCol then entry.LastCornerCol = col end
                            entry.CornerVis = true
                            local co, cn = entry.CornerOutlines, entry.Corners
                            setCornerLine(co[1], cn[1], x, y, x + cl, y, col, needVis, needCol)
                            setCornerLine(co[2], cn[2], x, y, x, y + cv, col, needVis, needCol)
                            setCornerLine(co[3], cn[3], x + w, y, x + w - cl, y, col, needVis, needCol)
                            setCornerLine(co[4], cn[4], x + w, y, x + w, y + cv, col, needVis, needCol)
                            setCornerLine(co[5], cn[5], x, y + h, x + cl, y + h, col, needVis, needCol)
                            setCornerLine(co[6], cn[6], x, y + h, x, y + h - cv, col, needVis, needCol)
                            setCornerLine(co[7], cn[7], x + w, y + h, x + w - cl, y + h, col, needVis, needCol)
                            setCornerLine(co[8], cn[8], x + w, y + h, x + w, y + h - cv, col, needVis, needCol)
                        else
                            hideBoxDraws(entry)
                            hideCornerDraws(entry)
                        end

                        -- Right-Side Health Bar (Green -> Yellow -> Red)
                        if useHealth then
                            ensureHealthDraws(entry)
                            local maxHp = math.max(hum.MaxHealth, 1)
                            local pct = math.clamp(hum.Health / maxHp, 0, 1)
                            local barX = maxX + 6
                            entry.HealthBg.From = Vector2.new(barX, minY - 1)
                            entry.HealthBg.To = Vector2.new(barX, maxY + 1)
                            entry.HealthFill.From = Vector2.new(barX, maxY)
                            entry.HealthFill.To = Vector2.new(barX, maxY - ((maxY - minY) * pct))
                            entry.HealthFill.Color = healthColor(pct)
                            if not entry.HealthVis then
                                entry.HealthVis = true
                                entry.HealthBg.Visible = true
                                entry.HealthFill.Visible = true
                            end
                        else
                            hideHealthDraws(entry)
                        end

                        -- Name (Off by default)
                        if useName then
                            if not entry.NameText then
                                entry.NameText = newDraw("Text", { Size = 13, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = Config.Colors.White, Font = 2, Visible = false })
                            end
                            if entry.LastName ~= player.Name then
                                entry.LastName = player.Name
                                entry.NameText.Text = player.Name
                            end
                            entry.NameText.Position = Vector2.new(cx, y - 16)
                            if not entry.NameVis then
                                entry.NameVis = true
                                entry.NameText.Visible = true
                            end
                        elseif entry.NameVis then
                            entry.NameVis = false
                            if entry.NameText then entry.NameText.Visible = false end
                        end

                        -- Distance (Off by default)
                        local bottomY = y + h + 2
                        if useDist then
                            if not entry.InfoText then
                                entry.InfoText = newDraw("Text", { Size = 11, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = Config.Colors.Muted, Font = 2, Visible = false })
                            end
                            local distInt = math.floor(distFloat + 0.5)
                            local hpInt = math.floor(hum.Health + 0.5)
                            if distInt ~= entry.LastDistInt or hpInt ~= entry.LastHpInt then
                                entry.LastDistInt = distInt
                                entry.LastHpInt = hpInt
                                entry.InfoText.Text = string.format("%dm  |  %d HP", distInt, hpInt)
                            end
                            entry.InfoText.Position = Vector2.new(cx, bottomY)
                            if not entry.DistVis then
                                entry.DistVis = true
                                entry.InfoText.Visible = true
                            end
                            bottomY += 12
                        elseif entry.DistVis then
                            entry.DistVis = false
                            if entry.InfoText then entry.InfoText.Visible = false end
                        end

                        -- Equipped Weapon (Off by default)
                        if useWeapon then
                            if not entry.WeaponText then
                                entry.WeaponText = newDraw("Text", { Size = 11, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = Config.Colors.White, Font = 2, Visible = false })
                            end
                            if (now - pCache.ToolTick) >= 0.25 then
                                pCache.ToolTick = now
                                local t = char:FindFirstChildOfClass("Tool")
                                pCache.ToolName = t and t.Name or ""
                            end
                            if pCache.ToolName ~= "" then
                                if entry.LastWeapon ~= pCache.ToolName then
                                    entry.LastWeapon = pCache.ToolName
                                    entry.WeaponText.Text = "[" .. pCache.ToolName .. "]"
                                end
                                entry.WeaponText.Position = Vector2.new(cx, bottomY)
                                if not entry.WeaponVis then
                                    entry.WeaponVis = true
                                    entry.WeaponText.Visible = true
                                end
                            elseif entry.WeaponVis then
                                entry.WeaponVis = false
                                entry.WeaponText.Visible = false
                            end
                        elseif entry.WeaponVis then
                            entry.WeaponVis = false
                            if entry.WeaponText then entry.WeaponText.Visible = false end
                        end

                        -- Tracers (Off by default)
                        if useTracers and tracerOrigin then
                            ensureTracerDraws(entry)
                            local footPos = Vector2.new(cx, y + h)
                            entry.TracerOutline.From = tracerOrigin
                            entry.TracerOutline.To = footPos
                            entry.Tracer.From = tracerOrigin
                            entry.Tracer.To = footPos
                            if entry.LastTracerCol ~= col then
                                entry.LastTracerCol = col
                                entry.Tracer.Color = col
                            end
                            if not entry.TracerVis then
                                entry.TracerVis = true
                                entry.TracerOutline.Visible = true
                                entry.Tracer.Visible = true
                            end
                        else
                            hideTracerDraws(entry)
                        end
                    else
                        -- Minimal Billboard fallback if Drawing is unavailable
                        if not entry.FallbackBB or entry.FallbackBB.Parent ~= RootGui then
                            if entry.FallbackBB then entry.FallbackBB:Destroy() end
                            local bb = Instance.new("BillboardGui")
                            bb.Size = UDim2.fromOffset(6, 54)
                            bb.StudsOffset = Vector3.new(2.2, 0, 0)
                            bb.AlwaysOnTop = true
                            bb.Parent = RootGui
                            local bg = Instance.new("Frame", bb)
                            bg.Size = UDim2.fromScale(1, 1)
                            bg.BackgroundColor3 = Config.Colors.Bg
                            bg.BorderSizePixel = 0
                            local fill = Instance.new("Frame", bg)
                            fill.AnchorPoint = Vector2.new(0, 1)
                            fill.Position = UDim2.fromScale(0, 1)
                            fill.Size = UDim2.fromScale(1, 1)
                            fill.BorderSizePixel = 0
                            entry.FallbackBB = bb
                            entry.FallbackLbl = fill
                        end
                        local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        entry.FallbackBB.Adornee = hrp
                        entry.FallbackBB.Enabled = true
                        entry.FallbackLbl.Size = UDim2.fromScale(1, pct)
                        entry.FallbackLbl.BackgroundColor3 = healthColor(pct)
                    end
                else
                    hideESPEntry(entry)
                end
            else
                if ESPObjects[player] then hideESPEntry(ESPObjects[player]) end
            end
        else
            if ESPObjects[player] then hideESPEntry(ESPObjects[player]) end
        end
    end
end

track(Players.PlayerRemoving:Connect(function(player)
    clearESP(player)
    PlayerCache[player] = nil
    local idx = table.find(OtherPlayers, player)
    if idx then
        local last = #OtherPlayers
        OtherPlayers[idx] = OtherPlayers[last]
        OtherPlayers[last] = nil
    end
end))

-- ============================================================================
-- FEATURE: AIMBOT & RAGEBOT
-- ============================================================================
local function initFov()
    local ok, c = pcall(function()
        local circle = Drawing.new("Circle")
        circle.Thickness = 1.5
        circle.NumSides = 64
        circle.Radius = Config.Aim.FOV
        circle.Filled = false
        circle.Color = Config.Colors.Accent
        circle.Visible = false
        return circle
    end)
    if ok and c then FovCircle = c end
end
initFov()

local function isValidAimCandidate(player, center, maxFov, now)
    if not player or player == LocalPlayer then return nil, nil, math.huge end
    local e = getPlayerEntry(player, now)
    if Config.Aim.TeamCheck and e.IsTeam then return nil, nil, math.huge end
    local char, hrp, hum = e.Char, e.HRP, e.Hum
    if not char or not hrp or not hum or hum.Health <= 0 then return nil, nil, math.huge end
    local part = resolveTargetPart(char, false)
    if not part then return nil, nil, math.huge end
    local pred = Config.Aim.Prediction
    local predicted = (pred > 0) and (part.Position + (hrp.AssemblyLinearVelocity * pred)) or part.Position
    local sp, onScreen = Camera:WorldToViewportPoint(predicted)
    if Config.Aim.IgnoreFOV then
        local d
        if sp.Z > 0 then
            local dx, dy = sp.X - center.X, sp.Y - center.Y
            d = math.sqrt(dx * dx + dy * dy)
        else
            d = 100000 + (part.Position - Camera.CFrame.Position).Magnitude
        end
        if d < maxFov and hasLOS(Camera.CFrame.Position, part, Config.Aim.WallCheck) then
            return predicted, part, d
        end
    elseif onScreen and sp.Z > 0 then
        local dx, dy = sp.X - center.X, sp.Y - center.Y
        local d = math.sqrt(dx * dx + dy * dy)
        if d < maxFov and hasLOS(Camera.CFrame.Position, part, Config.Aim.WallCheck) then
            return predicted, part, d
        end
    end
    return nil, nil, math.huge
end

local function getAimTarget()
    local center = getAimCenter()
    local now = os.clock()
    if LockedPlayer and LockedPlayer.Parent == Players then
        local pos, part = isValidAimCandidate(LockedPlayer, center, Config.Aim.FOV * 1.35, now)
        if pos then
            return pos, part
        end
    end
    LockedPlayer = nil

    local bestPos, bestPart, bestDist, bestPlr = nil, nil, Config.Aim.IgnoreFOV and math.huge or Config.Aim.FOV, nil
    for _, player in ipairs(OtherPlayers) do
        local pos, part, d = isValidAimCandidate(player, center, bestDist, now)
        if pos and d < bestDist then
            bestDist = d
            bestPos = pos
            bestPart = part
            bestPlr = player
        end
    end
    LockedPlayer = bestPlr
    return bestPos, bestPart
end

local function getRageTarget()
    local _, myHrp = getCharParts(LocalPlayer)
    local origin = Camera and Camera.CFrame.Position or (myHrp and myHrp.Position)
    if not origin then return nil, nil end

    local now = os.clock()
    local bestPos, bestPart, bestDist = nil, nil, Config.Ragebot.MaxDistance
    for _, player in ipairs(OtherPlayers) do
        local e = getPlayerEntry(player, now)
        if not (Config.Ragebot.TeamCheck and e.IsTeam) then
            local char, hrp, hum = e.Char, e.HRP, e.Hum
            if char and hrp and hum and hum.Health > 0 then
                local head = resolveTargetPart(char, true)
                if head then
                    local dist = (head.Position - origin).Magnitude
                    if dist < bestDist and hasLOS(origin, head, Config.Ragebot.WallCheck) then
                        bestDist = dist
                        bestPart = head
                        bestPos = head.Position + (hrp.AssemblyLinearVelocity * Config.Ragebot.Prediction)
                    end
                end
            end
        end
    end
    return bestPos, bestPart
end

local function getSilentTarget()
    if not Camera then return nil, nil end
    local center = getAimCenter()
    local camPos = Camera.CFrame.Position
    local bestPos, bestPart, bestDist = nil, nil, Config.SilentAim.IgnoreFOV and math.huge or Config.SilentAim.FOV
    local pred = Config.SilentAim.Prediction
    local ignoreFov = Config.SilentAim.IgnoreFOV
    local wallCheck = Config.SilentAim.WallCheck
    local teamCheck = Config.SilentAim.TeamCheck
    local alwaysHead = Config.SilentAim.AlwaysHead
    local now = os.clock()

    for _, player in ipairs(OtherPlayers) do
        local e = getPlayerEntry(player, now)
        if not (teamCheck and e.IsTeam) then
            local char, hrp, hum = e.Char, e.HRP, e.Hum
            if char and hrp and hum and hum.Health > 0 then
                local part = resolveTargetPart(char, alwaysHead)
                if part then
                    local predicted = (pred > 0) and (part.Position + (hrp.AssemblyLinearVelocity * pred)) or part.Position
                    local sp, onScreen = Camera:WorldToViewportPoint(predicted)
                    if ignoreFov then
                        local d
                        if sp.Z > 0 then
                            local dx, dy = sp.X - center.X, sp.Y - center.Y
                            d = math.sqrt(dx * dx + dy * dy)
                        else
                            d = 100000 + (part.Position - camPos).Magnitude
                        end
                        if d < bestDist and hasLOS(camPos, part, wallCheck) then
                            bestDist = d
                            bestPos = predicted
                            bestPart = part
                        end
                    elseif onScreen and sp.Z > 0 then
                        local dx, dy = sp.X - center.X, sp.Y - center.Y
                        local d = math.sqrt(dx * dx + dy * dy)
                        if d < bestDist and hasLOS(camPos, part, wallCheck) then
                            bestDist = d
                            bestPos = predicted
                            bestPart = part
                        end
                    end
                end
            end
        end
    end

    return bestPos, bestPart
end

local function fireWeaponBurst(targetWorldPos, skipMouseEvent)
    if skipMouseEvent and IsSendingMouse then return end
    local char = CachedMyChar or LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool and Config.Ragebot.AutoEquip then
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        local hum = char:FindFirstChildOfClass("Humanoid")
        local firstTool = bp and bp:FindFirstChildOfClass("Tool")
        if firstTool and hum then
            hum:EquipTool(firstTool)
            tool = firstTool
        end
    end

    local shots = Config.Weapon.MultiShot and math.max(1, math.floor(Config.Weapon.BulletsPerShot)) or 1
    local cx, cy = Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5
    if targetWorldPos then
        local sp, onScreen = Camera:WorldToViewportPoint(targetWorldPos)
        if onScreen then
            cx, cy = sp.X, sp.Y
        end
    end

    IsSendingMouse = true
    for i = 1, shots do
        if tool then
            pcall(function() tool:Activate() end)
        end
        if not skipMouseEvent then
            if type(mouse1press) == "function" and type(mouse1release) == "function" then
                pcall(mouse1press)
                if i == shots then
                    task.delay(0.02, function() pcall(mouse1release) end)
                else
                    pcall(mouse1release)
                end
            else
                VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
                if i == shots then
                    task.delay(0.02, function()
                        VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
                    end)
                else
                    VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
                end
            end
        end
    end
    task.defer(function()
        IsSendingMouse = false
    end)
end

local FastFireKeys = {
    FireRate = true, Cooldown = true, Delay = true, ShootDelay = true,
    RateOfFire = true, Debounce = true, WaitTime = true, ReloadTime = true,
}

local DamageKeys = {
    Damage = true, BaseDamage = true, HeadDamage = true, HeadshotMultiplier = true,
    CritMultiplier = true, DMG = true, Power = true, BulletDamage = true,
    MinDamage = true, MaxDamage = true,
}

local function restoreToolStats()
    for _, info in pairs(SavedToolStats) do
        if info.Inst and info.Inst.Parent then
            if info.IsAttr then
                pcall(function() info.Inst:SetAttribute(info.Name, info.Val) end)
            else
                pcall(function() info.Inst.Value = info.Val end)
            end
        end
    end
    table.clear(SavedToolStats)
end

local LastDmgMult = nil

local function updateFastFire()
    if not Config.Weapon.FastFire and not Config.Weapon.DamageBoost then
        if next(SavedToolStats) ~= nil then
            restoreToolStats()
        end
        LastToolRef = nil
        return
    end
    local char = CachedMyChar or LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool then
        LastToolRef = nil
        return
    end

    local now = os.clock()
    if tool == LastToolRef and LastDmgMult == Config.Weapon.DamageMult and (now - LastToolScan) < 0.35 then
        return
    end
    LastToolRef = tool
    LastDmgMult = Config.Weapon.DamageMult
    LastToolScan = now

    if Config.Weapon.FastFire then
        for key in pairs(FastFireKeys) do
            local attr = tool:GetAttribute(key)
            if type(attr) == "number" and attr > 0.01 then
                local cacheKey = tostring(tool) .. "_attr_" .. key
                if not SavedToolStats[cacheKey] then
                    SavedToolStats[cacheKey] = { Inst = tool, IsAttr = true, Name = key, Val = attr }
                end
                pcall(function() tool:SetAttribute(key, 0.01) end)
            end
        end
    end

    if Config.Weapon.DamageBoost then
        for key in pairs(DamageKeys) do
            local attr = tool:GetAttribute(key)
            if type(attr) == "number" and attr > 0 then
                local cacheKey = tostring(tool) .. "_attr_" .. key
                if not SavedToolStats[cacheKey] then
                    SavedToolStats[cacheKey] = { Inst = tool, IsAttr = true, Name = key, Val = attr }
                end
                local orig = SavedToolStats[cacheKey].Val
                pcall(function() tool:SetAttribute(key, orig * Config.Weapon.DamageMult) end)
            end
        end
    end

    for _, desc in ipairs(tool:GetDescendants()) do
        if desc:IsA("NumberValue") or desc:IsA("IntValue") then
            if Config.Weapon.FastFire and FastFireKeys[desc.Name] and desc.Value > 0.01 then
                if not SavedToolStats[desc] then
                    SavedToolStats[desc] = { Inst = desc, IsAttr = false, Val = desc.Value }
                end
                desc.Value = 0.01
            elseif Config.Weapon.DamageBoost and DamageKeys[desc.Name] and desc.Value > 0 then
                if not SavedToolStats[desc] then
                    SavedToolStats[desc] = { Inst = desc, IsAttr = false, Val = desc.Value }
                end
                desc.Value = SavedToolStats[desc].Val * Config.Weapon.DamageMult
            end
        end
    end
end

-- ============================================================================
-- FEATURE: FLY, SPEEDHACK, SPIDER, SPEEDCAR
-- ============================================================================
local function clearFly()
    for _, m in ipairs(FlyMovers) do
        if m and m.Parent then m:Destroy() end
    end
    table.clear(FlyMovers)
    local _, _, hum = getCharParts(LocalPlayer)
    if hum then hum.PlatformStand = false end
end

local function setupFly()
    clearFly()
end

local function updateFly(dt)
    if not Config.Movement.FlyEnabled then return end
    local char, hrp, hum = getCharParts(LocalPlayer)
    if not char or not hrp or not hum or hum.Health <= 0 then return end

    hrp.AssemblyLinearVelocity = Vector3.zero
    local camCF = Camera.CFrame
    local dir = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camCF.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camCF.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camCF.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camCF.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end

    if dir.Magnitude > 0 then
        hrp.CFrame = hrp.CFrame + (dir.Unit * (Config.Movement.FlySpeed * dt))
    end
end

local function updateSpeedCar(dt)
    local _, _, hum = getCharParts(LocalPlayer)
    local seat = hum and hum.SeatPart
    if not seat or not seat:IsA("BasePart") then return end

    if seat:IsA("VehicleSeat") then
        if not SavedSeatStats[seat] then
            SavedSeatStats[seat] = { MaxSpeed = seat.MaxSpeed, Torque = seat.Torque }
        end
        if Config.Movement.SpeedCarEnabled then
            seat.MaxSpeed = Config.Movement.CarSpeed
            seat.Torque = math.max(SavedSeatStats[seat].Torque, 60000)
        else
            seat.MaxSpeed = SavedSeatStats[seat].MaxSpeed
            seat.Torque = SavedSeatStats[seat].Torque
        end
    end

    if not Config.Movement.SpeedCarEnabled then return end
    local throttle = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then throttle += 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then throttle -= 1 end
    if throttle == 0 then return end

    local root = seat.AssemblyRootPart or seat
    local look = seat.CFrame.LookVector
    local flatDir = Vector3.new(look.X, 0, look.Z)
    if flatDir.Magnitude < 0.01 then return end
    flatDir = flatDir.Unit

    local curVel = root.AssemblyLinearVelocity
    local curHoriz = Vector3.new(curVel.X, 0, curVel.Z)
    local goalHoriz = flatDir * (Config.Movement.CarSpeed * throttle)
    local blended = curHoriz:Lerp(goalHoriz, math.clamp(dt * 4.5, 0, 1))
    root.AssemblyLinearVelocity = Vector3.new(blended.X, curVel.Y, blended.Z)
end

local function getWASDMoveDir(hum)
    if hum and hum.MoveDirection.Magnitude >= 0.05 then
        local flat = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z)
        if flat.Magnitude >= 0.01 then return flat.Unit end
    end
    if not Camera or UserInputService:GetFocusedTextBox() then return Vector3.zero end
    local look = Camera.CFrame.LookVector
    local right = Camera.CFrame.RightVector
    local fwd = Vector3.new(look.X, 0, look.Z)
    local rgt = Vector3.new(right.X, 0, right.Z)
    if fwd.Magnitude > 0.001 then fwd = fwd.Unit end
    if rgt.Magnitude > 0.001 then rgt = rgt.Unit end
    local dir = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += fwd end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= fwd end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += rgt end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= rgt end
    if dir.Magnitude >= 0.01 then return dir.Unit end
    return Vector3.zero
end

local MoveFilter = { nil, nil }
local function updateSpeedhack(dt)
    local char, hrp, hum = getCharParts(LocalPlayer)
    if not Config.Movement.SpeedEnabled or Config.Movement.FlyEnabled then
        if SavedWalkSpeed ~= nil and hum then
            hum.WalkSpeed = SavedWalkSpeed
            SavedWalkSpeed = nil
        end
        return
    end
    if not char or not hrp then return end
    if hum and (hum.SeatPart or hum.Health <= 0) then return end

    if hum then
        if SavedWalkSpeed == nil then
            SavedWalkSpeed = hum.WalkSpeed
        end
        if not Config.Player.AntiCheatSpoof then
            hum.WalkSpeed = Config.Movement.WalkSpeed
        end
    end

    local flatDir = getWASDMoveDir(hum)
    if flatDir.Magnitude < 0.01 then return end

    local baseSpeed = hum and 16 or 0
    local extra = (Config.Movement.WalkSpeed - baseSpeed) * dt
    if extra > 0 then
        local step = flatDir * extra
        MoveFilter[1] = char
        MoveFilter[2] = Camera
        MoveParams.FilterDescendantsInstances = MoveFilter
        local hit = Workspace:Raycast(hrp.Position + Vector3.new(0, 0.8, 0), flatDir * (step.Magnitude + 1.5), MoveParams)
        if not hit then
            hrp.CFrame = hrp.CFrame + step
        end
    end
end

local SpiderFilter = { nil }
local function updateSpider(dt)
    if not Config.Movement.SpiderEnabled or Config.Movement.FlyEnabled then return end
    local char, hrp, hum = getCharParts(LocalPlayer)
    if not char or not hrp or not hum or hum.SeatPart or hum.Health <= 0 then return end

    local moveDir = hum.MoveDirection
    if moveDir.Magnitude < 0.05 then return end

    local dir = Vector3.new(moveDir.X, 0, moveDir.Z)
    if dir.Magnitude < 0.01 then return end
    dir = dir.Unit

    SpiderFilter[1] = char
    SpiderParams.FilterDescendantsInstances = SpiderFilter

    local hit = Workspace:Raycast(hrp.Position, dir * 3.0, SpiderParams)
        or Workspace:Raycast(hrp.Position - Vector3.new(0, 1.2, 0), dir * 3.0, SpiderParams)
    if hit and hit.Normal.Y < 0.45 then
        hrp.CFrame = hrp.CFrame + Vector3.new(0, Config.Movement.SpiderSpeed * dt, 0)
        local cv = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(cv.X, 0, cv.Z)
    end
end

-- ============================================================================
-- FEATURE: WALLSHOT (RAYCAST PENETRATION)
-- ============================================================================
local function findCharacterFromPart(inst)
    local cur = inst
    while cur and cur ~= Workspace and cur ~= game do
        if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") then
            return cur
        end
        cur = cur.Parent
    end
    return nil
end

local function isEnemyCharacterPart(inst)
    if not inst or not inst:IsA("BasePart") then return false end
    local model = findCharacterFromPart(inst)
    if not model or model == (CachedMyChar or LocalPlayer.Character) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local plr = Players:GetPlayerFromCharacter(model)
    local useTeamCheck = Config.Ragebot.Enabled and Config.Ragebot.TeamCheck or Config.Aim.TeamCheck
    if plr and useTeamCheck and isTeammate(plr) then
        return false
    end
    return true
end

local EnemyCharList = {}
local function getEnemyCharacters()
    table.clear(EnemyCharList)
    local now = os.clock()
    local useTeamCheck = Config.Ragebot.Enabled and Config.Ragebot.TeamCheck or Config.Aim.TeamCheck
    for _, plr in ipairs(OtherPlayers) do
        local e = getPlayerEntry(plr, now)
        if not (useTeamCheck and e.IsTeam) and e.Char and e.Hum and e.Hum.Health > 0 then
            table.insert(EnemyCharList, e.Char)
        end
    end
    return EnemyCharList
end

local SpoofIndexKeys = {
    Hit = true, Target = true, UnitRay = true,
    WalkSpeed = true, AutoRotate = true, PlatformStand = true,
    C0 = true, LocalTransparencyModifier = true, CanQuery = true, CanTouch = true,
}

local function getLiveSilentPos()
    if SilentTargetPart and SilentTargetPart.Parent then
        local pos = SilentTargetPart.Position
        local pred = Config.SilentAim.Prediction
        if pred > 0 then
            local char = SilentTargetPart.Parent
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local vel = hrp and hrp.AssemblyLinearVelocity or SilentTargetPart.AssemblyLinearVelocity
            pos = pos + (vel * pred)
        end
        return pos
    end
    return SilentTargetPos
end

local function shouldRedirectSilentRay(origin, dir)
    if typeof(origin) ~= "Vector3" or typeof(dir) ~= "Vector3" then return false end
    local mag = dir.Magnitude
    if mag < 2.5 then return false end
    if dir.Unit.Y < -0.82 and mag < 16 then return false end
    if Camera and ((origin + dir) - Camera.CFrame.Position).Magnitude < 1.5 then return false end
    return true
end

local function redirectDirToTarget(origin, dir, targetPos)
    local delta = targetPos - origin
    if delta.Magnitude <= 0.05 then return dir end
    return delta.Unit * dir.Magnitude
end

local function installWallshotHook()
    if WallshotHookActive then return end
    if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" or type(checkcaller) ~= "function" then
        return
    end
    local wrap = (type(newcclosure) == "function") and newcclosure or function(fn) return fn end

    HookStatus.Namecall = pcall(function()
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
            if Unloaded or checkcaller() then return oldNamecall(self, ...) end
            local checkWall = Config.Wallshot.Enabled and self == Workspace
            local checkSilent = Config.SilentAim.Enabled and (SilentTargetPart ~= nil or SilentTargetPos ~= nil)
            local checkRemote = Config.Weapon.RemoteMultiHit or (Config.Weapon.LogRemotes and not Config.StreamSpoof.Enabled)
            if not checkWall and not checkSilent and not checkRemote then
                return oldNamecall(self, ...)
            end

            local method = getnamecallmethod()

            -- Silent Aim: Camera ray creation (ViewportPointToRay / ScreenPointToRay)
            if checkSilent and Camera and self == Camera and (method == "ViewportPointToRay" or method == "ScreenPointToRay") then
                if Config.SilentAim.HitChance >= 100 or math.random(1, 100) <= Config.SilentAim.HitChance then
                    local liveSilentPos = getLiveSilentPos()
                    if liveSilentPos then
                        local origRay = oldNamecall(self, ...)
                        local rayOrigin = (typeof(origRay) == "Ray") and origRay.Origin or Camera.CFrame.Position
                        local delta = liveSilentPos - rayOrigin
                        if delta.Magnitude > 0.05 then
                            return Ray.new(rayOrigin, delta.Unit)
                        end
                        return origRay
                    end
                end
            end

            if (checkWall or checkSilent) and self == Workspace then
                if method == "Raycast" then
                    local origin, dir, params = ...
                    if checkSilent and shouldRedirectSilentRay(origin, dir)
                        and (Config.SilentAim.HitChance >= 100 or math.random(1, 100) <= Config.SilentAim.HitChance) then
                        local liveSilentPos = getLiveSilentPos()
                        if liveSilentPos then
                            dir = redirectDirToTarget(origin, dir, liveSilentPos)
                        end
                    end
                    local firstHit = oldNamecall(self, origin, dir, params)
                    if checkWall and typeof(origin) == "Vector3" and typeof(dir) == "Vector3" and dir.Magnitude > 0.2 then
                        local isDownwardGround = dir.Magnitude < 12 and dir.Unit.Y < -0.85
                        if not isDownwardGround and (not firstHit or not isEnemyCharacterPart(firstHit.Instance)) then
                            local enemies = getEnemyCharacters()
                            if #enemies > 0 then
                                WallshotIncludeParams.FilterDescendantsInstances = enemies
                                if params then
                                    WallshotIncludeParams.IgnoreWater = params.IgnoreWater
                                    WallshotIncludeParams.CollisionGroup = params.CollisionGroup
                                end
                                local enemyHit = oldNamecall(self, origin, dir, WallshotIncludeParams)
                                if enemyHit and isEnemyCharacterPart(enemyHit.Instance) then
                                    return enemyHit
                                end
                            end
                        end
                    end
                    return firstHit
                elseif method == "Spherecast" or method == "Blockcast" then
                    local a1, a2, a3, params = ...
                    if checkSilent and shouldRedirectSilentRay(a1, a3)
                        and (Config.SilentAim.HitChance >= 100 or math.random(1, 100) <= Config.SilentAim.HitChance) then
                        local liveSilentPos = getLiveSilentPos()
                        if liveSilentPos then
                            a3 = redirectDirToTarget(a1, a3, liveSilentPos)
                        end
                    end
                    local firstHit = oldNamecall(self, a1, a2, a3, params)
                    if checkWall and typeof(a3) == "Vector3" and a3.Magnitude > 0.2 and (not firstHit or not isEnemyCharacterPart(firstHit.Instance)) then
                        local enemies = getEnemyCharacters()
                        if #enemies > 0 then
                            WallshotIncludeParams.FilterDescendantsInstances = enemies
                            if params then
                                WallshotIncludeParams.IgnoreWater = params.IgnoreWater
                                WallshotIncludeParams.CollisionGroup = params.CollisionGroup
                            end
                            local enemyHit = oldNamecall(self, a1, a2, a3, WallshotIncludeParams)
                            if enemyHit and isEnemyCharacterPart(enemyHit.Instance) then
                                return enemyHit
                            end
                        end
                    end
                    return firstHit
                elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
                    local args = { ... }
                    local ray = args[1]
                    if checkSilent and typeof(ray) == "Ray" and shouldRedirectSilentRay(ray.Origin, ray.Direction)
                        and (Config.SilentAim.HitChance >= 100 or math.random(1, 100) <= Config.SilentAim.HitChance) then
                        local liveSilentPos = getLiveSilentPos()
                        if liveSilentPos then
                            ray = Ray.new(ray.Origin, redirectDirToTarget(ray.Origin, ray.Direction, liveSilentPos))
                            args[1] = ray
                        end
                    end
                    local part, pos, norm, mat = oldNamecall(self, table.unpack(args))
                    if checkWall and typeof(ray) == "Ray" and ray.Direction.Magnitude > 0.2 and (not part or not isEnemyCharacterPart(part)) then
                        local isDownwardGround = ray.Direction.Magnitude < 10 and ray.Direction.Unit.Y < -0.85
                        if not isDownwardGround then
                            local enemies = getEnemyCharacters()
                            if #enemies > 0 then
                                local p2, pos2, n2, m2 = Workspace:FindPartOnRayWithWhitelist(ray, enemies, args[3], args[4])
                                if p2 and isEnemyCharacterPart(p2) then
                                    return p2, pos2, n2, m2
                                end
                            end
                        end
                    end
                    return part, pos, norm, mat
                end
            end

            if checkRemote and (method == "FireServer" or method == "InvokeServer") then
                if Config.Weapon.LogRemotes and not Config.StreamSpoof.Enabled then
                    local args = { ... }
                    local parts = {}
                    for i = 1, math.min(#args, 5) do
                        table.insert(parts, typeof(args[i]) .. "=" .. tostring(args[i]))
                    end
                    warn(string.format("[HVH RemoteLog] %s:%s(%s)", self:GetFullName(), method, table.concat(parts, ", ")))
                end
                if Config.Weapon.RemoteMultiHit and not IsMultiplyingRemote then
                    local lname = string.lower(self.Name)
                    local isCombat = lname:find("hit") or lname:find("damage") or lname:find("dmg")
                        or lname:find("shoot") or lname:find("fire") or lname:find("bullet")
                        or lname:find("attack") or lname:find("impact") or lname:find("ray")
                    if not isCombat then
                        local args = { ... }
                        for _, a in ipairs(args) do
                            if typeof(a) == "Instance" and (a:IsA("Humanoid") or findCharacterFromPart(a)) then
                                isCombat = true
                                break
                            end
                        end
                    end
                    if isCombat then
                        local extra = math.clamp(math.floor(Config.Weapon.DamageMult) - 1, 0, 9)
                        if extra > 0 then
                            IsMultiplyingRemote = true
                            for _ = 1, extra do
                                oldNamecall(self, ...)
                            end
                            IsMultiplyingRemote = false
                        end
                    end
                end
            end
            return oldNamecall(self, ...)
        end))
    end)

    HookStatus.Index = pcall(function()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", wrap(function(self, key)
            if Unloaded or not SpoofIndexKeys[key] or checkcaller() then
                return oldIndex(self, key)
            end
            if OkMouse and CachedMouse and self == CachedMouse then
                local lockPos = CurrentLockPos or (Config.SilentAim.Enabled and getLiveSilentPos() or nil)
                if lockPos then
                    if key == "Hit" then
                        if Camera and (lockPos - Camera.CFrame.Position).Magnitude > 0.1 then
                            return CFrame.lookAt(lockPos, lockPos + (lockPos - Camera.CFrame.Position).Unit)
                        end
                        return CFrame.new(lockPos)
                    elseif key == "Target" then
                        local lockPart = CurrentLockPart or (Config.SilentAim.Enabled and SilentTargetPart or nil)
                        if lockPart then return lockPart end
                    elseif key == "UnitRay" and Camera then
                        local camPos = Camera.CFrame.Position
                        local delta = lockPos - camPos
                        if delta.Magnitude > 0.05 then
                            return Ray.new(camPos, delta.Unit)
                        end
                    end
                end
                return oldIndex(self, key)
            end
            if not Config.Player.AntiCheatSpoof then
                return oldIndex(self, key)
            end
            if Config.Player.Invisible or Config.Movement.SpeedEnabled or Config.AntiAim.Enabled then
                if CachedMyHum and self == CachedMyHum then
                    if key == "WalkSpeed" then return SavedWalkSpeed or 16 end
                    if key == "AutoRotate" then return true end
                    if key == "PlatformStand" then return false end
                elseif key == "C0" then
                    if self == SavedRootJoint and SavedRootC0 then return SavedRootC0 end
                    if self == SavedNeck and SavedNeckC0 then return SavedNeckC0 end
                elseif (key == "LocalTransparencyModifier" or key == "CanQuery" or key == "CanTouch")
                    and SavedPartFlags[self] then
                    if key == "LocalTransparencyModifier" then return 0 end
                    return true
                end
            end
            return oldIndex(self, key)
        end))
    end)

    HookStatus.NewIndex = pcall(function()
        local oldNewIndex
        oldNewIndex = hookmetamethod(game, "__newindex", wrap(function(self, key, val)
            if not Unloaded and (key == "Health" or key == "WalkSpeed") and CachedMyHum and self == CachedMyHum then
                if (Config.Player.GodMode or (Config.Movement.SpeedEnabled and Config.Player.AntiCheatSpoof)) and not checkcaller() then
                    if Config.Player.GodMode and key == "Health" and type(val) == "number" and val < CachedMyHum.Health then
                        return
                    end
                    if Config.Movement.SpeedEnabled and Config.Player.AntiCheatSpoof and key == "WalkSpeed" then
                        return
                    end
                end
            end
            return oldNewIndex(self, key, val)
        end))
    end)

    if type(hookfunction) == "function" then
        HookStatus.RaycastFn = pcall(function()
            local oldRaycastFn
            oldRaycastFn = hookfunction(Workspace.Raycast, wrap(function(self, origin, dir, params)
                if not Unloaded and self == Workspace and not checkcaller() then
                    if Config.SilentAim.Enabled and (SilentTargetPart ~= nil or SilentTargetPos ~= nil)
                        and shouldRedirectSilentRay(origin, dir)
                        and (Config.SilentAim.HitChance >= 100 or math.random(1, 100) <= Config.SilentAim.HitChance) then
                        local livePos = getLiveSilentPos()
                        if livePos then
                            dir = redirectDirToTarget(origin, dir, livePos)
                        end
                    end
                    local firstHit = oldRaycastFn(self, origin, dir, params)
                    if Config.Wallshot.Enabled and typeof(origin) == "Vector3" and typeof(dir) == "Vector3" and dir.Magnitude > 0.2 then
                        local isDownwardGround = dir.Magnitude < 12 and dir.Unit.Y < -0.85
                        if not isDownwardGround and (not firstHit or not isEnemyCharacterPart(firstHit.Instance)) then
                            local enemies = getEnemyCharacters()
                            if #enemies > 0 then
                                WallshotIncludeParams.FilterDescendantsInstances = enemies
                                local enemyHit = oldRaycastFn(self, origin, dir, WallshotIncludeParams)
                                if enemyHit and isEnemyCharacterPart(enemyHit.Instance) then
                                    return enemyHit
                                end
                            end
                        end
                    end
                    return firstHit
                end
                return oldRaycastFn(self, origin, dir, params)
            end))
        end)
    end

    WallshotHookActive = HookStatus.Namecall or HookStatus.RaycastFn
end
installWallshotHook()

-- ============================================================================
-- FEATURE: SPINNING / ANTI-AIM (SPIN & CUT HEAD)
-- ============================================================================
local function findNeckJoint(char)
    if not char then return nil end
    local head = char:FindFirstChild("Head")
    if head then
        local neck = head:FindFirstChild("Neck")
        if neck and neck:IsA("Motor6D") then return neck end
    end
    local torso = char:FindFirstChild("Torso")
    if torso then
        local neck = torso:FindFirstChild("Neck")
        if neck and neck:IsA("Motor6D") then return neck end
    end
    return nil
end

local function restoreHeadVisuals(char)
    if not SavedHeadState then return end
    local head = char and char:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        head.Transparency = SavedHeadState.Transparency
        head.CanCollide = SavedHeadState.CanCollide
        local face = head:FindFirstChild("face") or head:FindFirstChildOfClass("Decal")
        if face and SavedHeadState.FaceTrans ~= nil then
            face.Transparency = SavedHeadState.FaceTrans
        end
    end
    SavedHeadState = nil
end

local function restoreAntiAim()
    local char, _, hum = getCharParts(LocalPlayer)
    if hum then
        if SavedAutoRotate ~= nil then hum.AutoRotate = SavedAutoRotate end
        hum.RequiresNeck = true
    end
    SavedAutoRotate = nil
    if SavedNeck and SavedNeck.Parent and SavedNeckC0 then
        SavedNeck.C0 = SavedNeckC0
    end
    SavedNeck = nil
    SavedNeckC0 = nil
    restoreHeadVisuals(char)
end

local function updateAntiAim(dt)
    if not Config.AntiAim.Enabled then
        if SavedAutoRotate ~= nil or SavedNeck ~= nil or SavedHeadState ~= nil then
            restoreAntiAim()
        end
        return
    end

    local char, hrp, hum = getCharParts(LocalPlayer)
    if not char or not hrp then return end
    if hum and hum.Health <= 0 then return end

    local mode = Config.AntiAim.Mode
    local doSpin = (mode == "Spin" or mode == "Spin + Cut")
    local doCut = (mode == "Cut Head" or mode == "Spin + Cut")

    if doSpin and not (hum and hum.SeatPart) then
        if hum then
            if SavedAutoRotate == nil then SavedAutoRotate = hum.AutoRotate end
            hum.AutoRotate = false
        end
        AntiAimAngle = (AntiAimAngle + math.rad(Config.AntiAim.SpinSpeed * dt)) % (math.pi * 2)
        hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, AntiAimAngle, 0)
    elseif SavedAutoRotate ~= nil and hum then
        hum.AutoRotate = SavedAutoRotate
        SavedAutoRotate = nil
    end

    local neck = findNeckJoint(char)
    if neck and neck ~= SavedNeck then
        SavedNeck = neck
        SavedNeckC0 = neck.C0
    end

    if doCut then
        if hum then hum.RequiresNeck = false end
        local head = char:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            local face = head:FindFirstChild("face") or head:FindFirstChildOfClass("Decal")
            if not SavedHeadState then
                SavedHeadState = {
                    Transparency = head.Transparency,
                    CanCollide = head.CanCollide,
                    FaceTrans = face and face.Transparency or nil,
                }
            end
            head.Transparency = 1
            head.CanCollide = false
            if face then face.Transparency = 1 end
        end
        if neck and SavedNeckC0 then
            neck.C0 = SavedNeckC0 * CFrame.new(0, -50, 0)
        end
    else
        if hum then hum.RequiresNeck = true end
        restoreHeadVisuals(char)
        if neck and SavedNeckC0 then
            if Config.AntiAim.HeadSpin then
                HeadSpinAngle = (HeadSpinAngle + math.rad(Config.AntiAim.SpinSpeed * 1.5 * dt)) % (math.pi * 2)
                neck.C0 = SavedNeckC0 * CFrame.Angles(math.sin(HeadSpinAngle) * 0.65, HeadSpinAngle, 0)
            else
                neck.C0 = SavedNeckC0
            end
        end
    end
end

-- ============================================================================
-- FEATURE: TELEPORT HELPER
-- ============================================================================
local function teleportToPosition(pos)
    local char, hrp, hum = getCharParts(LocalPlayer)
    if not char or not hrp then
        return false, "Character not ready"
    end
    if hum then
        if hum.Health <= 0 then return false, "Character dead" end
        if hum.SeatPart then hum.Sit = false end
    end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(pos)
    SavedDesyncCF = nil
    return true, "Teleported"
end

-- ============================================================================
-- FEATURE: TRIGGERBOT
-- ============================================================================
local TriggerIgnore = {}
local function updateTriggerbot()
    if not Config.Triggerbot.Enabled or not Camera then return end
    local center = getAimCenter()
    local ray = Camera:ViewportPointToRay(center.X, center.Y)
    local char = CachedMyChar or LocalPlayer.Character
    local hitPart, hitPos = nil, nil

    if Config.Wallshot.Enabled then
        local enemies = getEnemyCharacters()
        if #enemies > 0 then
            TriggerIncludeParams.FilterDescendantsInstances = enemies
            local eHit = Workspace:Raycast(ray.Origin, ray.Direction * 1500, TriggerIncludeParams)
            if eHit then
                hitPart = eHit.Instance
                hitPos = eHit.Position
            end
        end
    else
        table.clear(TriggerIgnore)
        if char then table.insert(TriggerIgnore, char) end
        table.insert(TriggerIgnore, Camera)
        local curOrigin = ray.Origin
        local dirUnit = ray.Direction.Unit
        local remDist = 1500
        for _ = 1, 6 do
            TriggerExcludeParams.FilterDescendantsInstances = TriggerIgnore
            local hit = Workspace:Raycast(curOrigin, dirUnit * remDist, TriggerExcludeParams)
            if not hit or not hit.Instance then break end
            if findCharacterFromPart(hit.Instance) then
                hitPart = hit.Instance
                hitPos = hit.Position
                break
            end
            if hit.Instance.Transparency >= 0.85 or not hit.Instance.CanQuery then
                table.insert(TriggerIgnore, hit.Instance)
                remDist -= (hit.Position - curOrigin).Magnitude
                curOrigin = hit.Position + dirUnit * 0.02
                if remDist <= 1 then break end
            else
                break
            end
        end
    end

    if not hitPart and OkMouse and CachedMouse and CachedMouse.Target then
        hitPart = CachedMouse.Target
        hitPos = CachedMouse.Hit and CachedMouse.Hit.Position or hitPart.Position
    end
    if not hitPart then return end

    local model = findCharacterFromPart(hitPart)
    if not model or model == char then return end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local plr = Players:GetPlayerFromCharacter(model)
    if plr and Config.Triggerbot.TeamCheck and isTeammate(plr) then return end
    if Config.Triggerbot.HeadOnly and hitPart.Name ~= "Head" then return end

    local now = os.clock()
    local delay = Config.Weapon.FastFire and 0.005 or Config.Triggerbot.Delay
    if (now - LastTriggerShot) >= delay then
        LastTriggerShot = now
        fireWeaponBurst(hitPos)
    end
end

-- ============================================================================
-- FEATURE: GOD MODE, DELETE HUMANOID & INVISIBLE
-- ============================================================================
local function restoreGodMode()
    if not GodDisabledDead then return end
    local _, _, hum = getCharParts(LocalPlayer)
    if hum then
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end)
    end
    GodDisabledDead = false
end

local function updateGodMode()
    if not Config.Player.GodMode then
        restoreGodMode()
        return
    end
    local _, _, hum = getCharParts(LocalPlayer)
    if not hum then return end
    if not GodDisabledDead then
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
        GodDisabledDead = true
    end
    if hum.MaxHealth > 0 and hum.Health < hum.MaxHealth then
        hum.Health = hum.MaxHealth
    end
end

local function restoreDeletedHumanoid()
    if not SavedHumanoid then return end
    local char = LocalPlayer.Character
    if char and SavedHumanoid.Parent == nil then
        pcall(function() SavedHumanoid.Parent = char end)
        if Camera then
            Camera.CameraSubject = SavedHumanoid
            Camera.CameraType = Enum.CameraType.Custom
        end
    end
    SavedHumanoid = nil
end

local function updateDeleteHumanoid(dt)
    if not Config.Player.DeleteHumanoid then
        restoreDeletedHumanoid()
        return
    end
    local char, hrp, hum = getCharParts(LocalPlayer)
    if not char or not hrp then return end

    if hum and hum.Parent == char then
        local subj = char:FindFirstChild("Head") or hrp
        if Camera then
            Camera.CameraSubject = subj
            Camera.CameraType = Enum.CameraType.Custom
        end
        SavedHumanoid = hum
        hum.Parent = nil
    end

    if SavedHumanoid and Camera then
        local subj = char:FindFirstChild("Head") or hrp
        if Camera.CameraSubject ~= subj then Camera.CameraSubject = subj end
        if Camera.CameraType ~= Enum.CameraType.Custom then Camera.CameraType = Enum.CameraType.Custom end
    end

    if not Config.Movement.FlyEnabled and not Config.Movement.SpeedEnabled then
        local flatDir = getWASDMoveDir(nil)
        if flatDir.Magnitude >= 0.01 then
            local step = flatDir * (16 * dt)
            MoveFilter[1] = char
            MoveFilter[2] = Camera
            MoveParams.FilterDescendantsInstances = MoveFilter
            if not Workspace:Raycast(hrp.Position + Vector3.new(0, 0.8, 0), flatDir * (step.Magnitude + 1.5), MoveParams) then
                hrp.CFrame = hrp.CFrame + step
            end
        end
    end
    if not Config.Movement.FlyEnabled and UserInputService:IsKeyDown(Enum.KeyCode.Space) and not UserInputService:GetFocusedTextBox() then
        MoveFilter[1] = char
        MoveFilter[2] = Camera
        MoveParams.FilterDescendantsInstances = MoveFilter
        if Workspace:Raycast(hrp.Position, Vector3.new(0, -3.5, 0), MoveParams) then
            local v = hrp.AssemblyLinearVelocity
            hrp.AssemblyLinearVelocity = Vector3.new(v.X, 50, v.Z)
        end
    end
end

local function findRootJoint(char)
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        local rj = hrp:FindFirstChild("RootJoint")
        if rj and rj:IsA("Motor6D") then return rj end
    end
    local lt = char:FindFirstChild("LowerTorso")
    if lt then
        local r = lt:FindFirstChild("Root")
        if r and r:IsA("Motor6D") then return r end
    end
    return nil
end

local function restoreInvisible()
    if SavedDesyncCF then
        local _, hrp = getCharParts(LocalPlayer)
        if hrp then hrp.CFrame = SavedDesyncCF end
        SavedDesyncCF = nil
    end
    if SavedRootJoint and SavedRootJoint.Parent and SavedRootC0 then
        SavedRootJoint.C0 = SavedRootC0
    end
    SavedRootJoint = nil
    SavedRootC0 = nil
    for inst, flags in pairs(SavedPartFlags) do
        if inst and inst.Parent then
            inst.LocalTransparencyModifier = 0
            pcall(function()
                inst.CanQuery = flags.CanQuery
                inst.CanTouch = flags.CanTouch
            end)
        end
    end
    table.clear(SavedPartFlags)
end

local function updateInvisible()
    if not Config.Player.Invisible then
        if SavedRootJoint ~= nil or SavedDesyncCF ~= nil or next(SavedPartFlags) ~= nil then
            restoreInvisible()
        end
        return
    end
    local char, hrp, hum = getCharParts(LocalPlayer)
    if not char or not hrp then return end
    if hum and hum.Health <= 0 then return end

    if Config.Player.InvisibleMode == "Desync" then
        if SavedRootJoint and SavedRootJoint.Parent and SavedRootC0 then
            SavedRootJoint.C0 = SavedRootC0
            SavedRootJoint = nil
            SavedRootC0 = nil
        end
        if not SavedDesyncCF then
            SavedDesyncCF = hrp.CFrame
            hrp.CFrame = SavedDesyncCF * CFrame.new(0, -25, 0)
        end
    else
        if SavedDesyncCF then
            hrp.CFrame = SavedDesyncCF
            SavedDesyncCF = nil
        end
        local rj = findRootJoint(char)
        if rj and rj ~= SavedRootJoint then
            SavedRootJoint = rj
            SavedRootC0 = rj.C0
        end
        if SavedRootJoint and SavedRootC0 then
            SavedRootJoint.C0 = SavedRootC0 * CFrame.new(0, -18, 0)
        end
    end

    local now = os.clock()
    if char ~= LastInvChar or (now - LastInvScan) >= 0.35 then
        LastInvChar = char
        LastInvScan = now
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("BasePart") and inst.Name ~= "HumanoidRootPart" then
                if not SavedPartFlags[inst] then
                    SavedPartFlags[inst] = { CanQuery = inst.CanQuery, CanTouch = inst.CanTouch }
                end
                inst.LocalTransparencyModifier = 0.65
                pcall(function()
                    inst.CanQuery = false
                    inst.CanTouch = false
                end)
            end
        end
    end
end

-- ============================================================================
-- STREAMSPOOF (HIDE ALL CHEAT VISUALS FOR RECORDING / SCREENSHOTS)
-- ============================================================================
ApplyStreamSpoofFn = function(enabled)
    Config.StreamSpoof.Enabled = enabled
    if enabled then
        pcall(function()
            if type(setstreamproof) == "function" then setstreamproof(true) end
            if type(set_stream_proof) == "function" then set_stream_proof(true) end
        end)
        if RootGui then RootGui.Enabled = false end
        if FovCircle then FovCircle.Visible = false end
        for _, entry in pairs(ESPObjects) do
            hideESPEntry(entry)
        end
    else
        pcall(function()
            if type(setstreamproof) == "function" then setstreamproof(false) end
            if type(set_stream_proof) == "function" then set_stream_proof(false) end
        end)
        if RootGui then RootGui.Enabled = true end
        if NotifyFn then
            NotifyFn("StreamSpoof OFF", "Cheat visuals restored", Config.Colors.Accent)
        end
    end
end

-- ============================================================================
-- MAIN LOOPS (Aim + Unified RenderStepped + Heartbeat)
-- ============================================================================
pcall(function() RunService:UnbindFromRenderStep("ROBLOXHVHRU_Aim") end)
RunService:BindToRenderStep("ROBLOXHVHRU_Aim", Enum.RenderPriority.Last.Value, function()
    if Unloaded then return end
    Camera = Workspace.CurrentCamera
    if not Camera then return end

    CurrentLockPos = nil
    CurrentLockPart = nil

    if Config.SilentAim.Enabled then
        SilentTargetPos, SilentTargetPart = getSilentTarget()
    else
        SilentTargetPos = nil
        SilentTargetPart = nil
    end

    if Config.Ragebot.Enabled then
        local ragePos, ragePart = getRageTarget()
        if ragePos then
            CurrentLockPos = ragePos
            CurrentLockPart = ragePart
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, ragePos)
            local now = os.clock()
            local delay = Config.Weapon.FastFire and 0.005 or Config.Ragebot.FireDelay
            if (now - LastRageShot) >= delay then
                LastRageShot = now
                fireWeaponBurst(ragePos)
            end
            return
        end
    end

    if Config.Aim.Enabled then
        local active = (not Config.Aim.RequireRMB) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        if active then
            local targetPos, targetPart = getAimTarget()
            if targetPos then
                CurrentLockPos = targetPos
                CurrentLockPart = targetPart
                local goal = CFrame.lookAt(Camera.CFrame.Position, targetPos)
                if Config.Aim.HardLock or Config.Aim.Smoothness >= 0.99 then
                    Camera.CFrame = goal
                else
                    Camera.CFrame = Camera.CFrame:Lerp(goal, Config.Aim.Smoothness)
                end
            end
        else
            LockedPlayer = nil
        end
    else
        LockedPlayer = nil
    end
end)

track(LocalPlayer.CharacterAdded:Connect(function(char)
    CachedMyChar = char
    CachedMyHRP = nil
    CachedMyHum = nil
    LastToolRef = nil
    LastInvChar = nil
    SavedAutoRotate = nil
    SavedNeck = nil
    SavedNeckC0 = nil
    SavedHeadState = nil
    SavedRootJoint = nil
    SavedRootC0 = nil
    SavedDesyncCF = nil
    SavedHumanoid = nil
    table.clear(SavedPartFlags)
    GodDisabledDead = false
    SavedWalkSpeed = nil
    task.wait(0.3)
    if not Unloaded and Config.Movement.FlyEnabled then
        setupFly()
    end
end))

-- ============================================================================
-- UI BUILDER (v3 Sleek Animated Glass UI + Toast + Custom Controls)
-- ============================================================================
local function tryLoadCustomLogo()
    if type(isfile) == "function" and type(getcustomasset) == "function" then
        for _, f in ipairs({"wtf_logo.png", "logo_wtf.jpg", "logo_wtf.png", "logo.png"}) do
            local okExists, exists = pcall(isfile, f)
            if okExists and exists then
                local okAsset, asset = pcall(getcustomasset, f)
                if okAsset and type(asset) == "string" then return asset end
            end
        end
    end
    return nil
end

local MenuThemes = {
    ["Obsidian (B&W)"] = {
        Bg = Color3.fromRGB(12, 12, 15),
        Panel = Color3.fromRGB(16, 16, 20),
        Card = Color3.fromRGB(19, 19, 24),
        Border = Color3.fromRGB(38, 38, 46),
        Accent = Color3.fromRGB(255, 255, 255),
        Muted = Color3.fromRGB(136, 136, 146),
    },
    ["Carbon Mono"] = {
        Bg = Color3.fromRGB(18, 18, 22),
        Panel = Color3.fromRGB(22, 22, 27),
        Card = Color3.fromRGB(26, 26, 32),
        Border = Color3.fromRGB(48, 48, 58),
        Accent = Color3.fromRGB(245, 245, 250),
        Muted = Color3.fromRGB(150, 150, 162),
    },
    ["Midnight Slate"] = {
        Bg = Color3.fromRGB(11, 14, 20),
        Panel = Color3.fromRGB(15, 19, 27),
        Card = Color3.fromRGB(19, 24, 34),
        Border = Color3.fromRGB(38, 46, 62),
        Accent = Color3.fromRGB(165, 205, 255),
        Muted = Color3.fromRGB(130, 142, 164),
    },
    ["Crimson Dark"] = {
        Bg = Color3.fromRGB(13, 11, 13),
        Panel = Color3.fromRGB(17, 14, 17),
        Card = Color3.fromRGB(22, 18, 22),
        Border = Color3.fromRGB(48, 34, 40),
        Accent = Color3.fromRGB(244, 72, 95),
        Muted = Color3.fromRGB(148, 132, 138),
    },
    ["Emerald Dark"] = {
        Bg = Color3.fromRGB(11, 14, 13),
        Panel = Color3.fromRGB(14, 19, 17),
        Card = Color3.fromRGB(18, 24, 21),
        Border = Color3.fromRGB(34, 48, 42),
        Accent = Color3.fromRGB(74, 222, 140),
        Muted = Color3.fromRGB(130, 148, 140),
    },
}

-- Crisp geometric Lucide-style vector icons (zero external asset IDs)
local function buildVectorIcon(parent, kind, initColor)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.fromOffset(16, 16)
    holder.AnchorPoint = Vector2.new(0.5, 0.5)
    holder.Position = UDim2.fromScale(0.5, 0.5)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local strokes = {}
    local fills = {}
    local col = initColor or Color3.new(1, 1, 1)

    local function addRing(sz, pos, thick, radiusScale)
        local f = Instance.new("Frame")
        f.Size = sz
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = pos or UDim2.fromScale(0.5, 0.5)
        f.BackgroundTransparency = 1
        f.Parent = holder
        Instance.new("UICorner", f).CornerRadius = UDim.new(radiusScale or 1, 0)
        local st = Instance.new("UIStroke", f)
        st.Thickness = thick or 1.4
        st.Color = col
        table.insert(strokes, st)
        return f
    end

    local function addBar(sz, pos, rot, radius)
        local f = Instance.new("Frame")
        f.Size = sz
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = pos or UDim2.fromScale(0.5, 0.5)
        f.Rotation = rot or 0
        f.BackgroundColor3 = col
        f.BorderSizePixel = 0
        f.Parent = holder
        if radius then Instance.new("UICorner", f).CornerRadius = UDim.new(radius, 0) end
        table.insert(fills, f)
        return f
    end

    if kind == "eye" then
        addRing(UDim2.fromOffset(14, 9), UDim2.fromScale(0.5, 0.5), 1.4, 1)
        addRing(UDim2.fromOffset(5, 5), UDim2.fromScale(0.5, 0.5), 1.4, 1)
    elseif kind == "crosshair" then
        addRing(UDim2.fromOffset(12, 12), UDim2.fromScale(0.5, 0.5), 1.35, 1)
        addBar(UDim2.fromOffset(2, 4), UDim2.new(0.5, 0, 0, 2), 0, 1)
        addBar(UDim2.fromOffset(2, 4), UDim2.new(0.5, 0, 1, -2), 0, 1)
        addBar(UDim2.fromOffset(4, 2), UDim2.new(0, 2, 0.5, 0), 0, 1)
        addBar(UDim2.fromOffset(4, 2), UDim2.new(1, -2, 0.5, 0), 0, 1)
        addBar(UDim2.fromOffset(2, 2), UDim2.fromScale(0.5, 0.5), 0, 1)
    elseif kind == "rings" then
        addRing(UDim2.fromOffset(14, 14), UDim2.fromScale(0.5, 0.5), 1.3, 1)
        addRing(UDim2.fromOffset(8, 8), UDim2.fromScale(0.5, 0.5), 1.3, 1)
        addBar(UDim2.fromOffset(3, 3), UDim2.fromScale(0.5, 0.5), 0, 1)
    elseif kind == "bolt" then
        addBar(UDim2.fromOffset(7, 2), UDim2.new(0.5, -1, 0.35, 0), -42, 1)
        addBar(UDim2.fromOffset(7, 2), UDim2.new(0.5, 1, 0.65, 0), -42, 1)
        addBar(UDim2.fromOffset(7, 2), UDim2.fromScale(0.5, 0.5), 0, 1)
    elseif kind == "shield" then
        addRing(UDim2.fromOffset(10, 10), UDim2.fromScale(0.5, 0.5), 1.4, 0.25).Rotation = 45
        addBar(UDim2.fromOffset(2, 6), UDim2.fromScale(0.5, 0.5), 0, 1)
    elseif kind == "pin" then
        addRing(UDim2.fromOffset(8, 8), UDim2.new(0.5, 0, 0.36, 0), 1.4, 1)
        addBar(UDim2.fromOffset(2, 5), UDim2.new(0.5, 0, 0.72, 0), 0, 1)
        addBar(UDim2.fromOffset(7, 2), UDim2.new(0.5, 0, 0.9, 0), 0, 1)
    elseif kind == "sun" then
        addRing(UDim2.fromOffset(7, 7), UDim2.fromScale(0.5, 0.5), 1.4, 1)
        for i = 0, 7 do
            local ang = math.rad(i * 45)
            addBar(UDim2.fromOffset(2, 2), UDim2.new(0.5, math.cos(ang) * 6.2, 0.5, math.sin(ang) * 6.2), 0, 1)
        end
    elseif kind == "motion" then
        addBar(UDim2.fromOffset(10, 2), UDim2.new(0.5, 1, 0.28, 0), 0, 1)
        addBar(UDim2.fromOffset(12, 2), UDim2.new(0.5, -1, 0.5, 0), 0, 1)
        addBar(UDim2.fromOffset(9, 2), UDim2.new(0.5, 2, 0.72, 0), 0, 1)
    elseif kind == "gear" then
        addRing(UDim2.fromOffset(8, 8), UDim2.fromScale(0.5, 0.5), 1.5, 1)
        for i = 0, 5 do
            local ang = math.rad(i * 60)
            addBar(UDim2.fromOffset(2.5, 2.5), UDim2.new(0.5, math.cos(ang) * 5.6, 0.5, math.sin(ang) * 5.6), i * 60, 0.3)
        end
    elseif kind == "keybinds" then
        addBar(UDim2.fromOffset(2, 2), UDim2.new(0.2, 0, 0.28, 0), 0, 1)
        addBar(UDim2.fromOffset(8, 2), UDim2.new(0.62, 0, 0.28, 0), 0, 1)
        addBar(UDim2.fromOffset(2, 2), UDim2.new(0.2, 0, 0.52, 0), 0, 1)
        addBar(UDim2.fromOffset(8, 2), UDim2.new(0.62, 0, 0.52, 0), 0, 1)
        addBar(UDim2.fromOffset(2, 2), UDim2.new(0.2, 0, 0.76, 0), 0, 1)
        addBar(UDim2.fromOffset(8, 2), UDim2.new(0.62, 0, 0.76, 0), 0, 1)
    elseif kind == "palette" then
        addRing(UDim2.fromOffset(13, 13), UDim2.fromScale(0.5, 0.5), 1.35, 1)
        addBar(UDim2.fromOffset(2, 2), UDim2.new(0.38, 0, 0.38, 0), 0, 1)
        addBar(UDim2.fromOffset(2, 2), UDim2.new(0.64, 0, 0.40, 0), 0, 1)
        addBar(UDim2.fromOffset(2, 2), UDim2.new(0.45, 0, 0.66, 0), 0, 1)
    else
        addRing(UDim2.fromOffset(10, 10), UDim2.fromScale(0.5, 0.5), 1.4, 1)
    end

    local function setColor(newCol)
        for _, st in ipairs(strokes) do st.Color = newCol end
        for _, f in ipairs(fills) do f.BackgroundColor3 = newCol end
    end

    return { Holder = holder, SetColor = setColor }
end

local function buildUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "ROBLOXHVHRU_Hub_UI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999999
    pcall(function()
        if type(syn) == "table" and type(syn.protect_gui) == "function" then
            syn.protect_gui(gui)
        elseif type(protect_gui) == "function" then
            protect_gui(gui)
        end
    end)
    gui.Parent = uiParent
    RootGui = gui

    local SessionStart = os.clock()
    local ThemeCallbacks = {}
    local function onThemeChanged(fn)
        table.insert(ThemeCallbacks, fn)
    end

    -- Bottom-Center Compact Status Pills
    local toastHolder = Instance.new("Frame")
    toastHolder.Size = UDim2.fromOffset(260, 140)
    toastHolder.Position = UDim2.new(0.5, 0, 1, -86)
    toastHolder.AnchorPoint = Vector2.new(0.5, 1)
    toastHolder.BackgroundTransparency = 1
    toastHolder.Parent = gui
    local toastLayout = Instance.new("UIListLayout", toastHolder)
    toastLayout.Padding = UDim.new(0, 5)
    toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

    local function notify(titleStr, bodyStr, accentCol)
        if Unloaded or Config.StreamSpoof.Enabled or not Config.HUD.Notifications then return end
        local pill = Instance.new("Frame")
        pill.Size = UDim2.fromOffset(0, 26)
        pill.AutomaticSize = Enum.AutomaticSize.X
        pill.BackgroundColor3 = Config.Colors.Panel
        pill.BackgroundTransparency = 1
        pill.Parent = toastHolder
        Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 7)
        local cStroke = Instance.new("UIStroke", pill)
        cStroke.Color = Config.Colors.Border
        cStroke.Transparency = 1
        cStroke.Thickness = 1

        local pad = Instance.new("UIPadding", pill)
        pad.PaddingLeft = UDim.new(0, 10)
        pad.PaddingRight = UDim.new(0, 12)

        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(7, 7)
        dot.Position = UDim2.new(0, 0, 0.5, -3)
        dot.BackgroundColor3 = accentCol or Config.Colors.Accent
        dot.BackgroundTransparency = 1
        dot.Parent = pill
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromOffset(0, 26)
        lbl.AutomaticSize = Enum.AutomaticSize.X
        lbl.Position = UDim2.fromOffset(13, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextColor3 = Config.Colors.White
        lbl.TextTransparency = 1
        lbl.Text = (bodyStr and bodyStr ~= "") and (titleStr .. ": " .. bodyStr) or titleStr
        lbl.Parent = pill

        local sc = Instance.new("UIScale", pill)
        sc.Scale = 0.9

        tween(sc, TI_Spring, { Scale = 1 })
        tween(pill, TI_Fast, { BackgroundTransparency = 0.06 })
        tween(cStroke, TI_Fast, { Transparency = 0.15 })
        tween(dot, TI_Fast, { BackgroundTransparency = 0 })
        tween(lbl, TI_Fast, { TextTransparency = 0 })

        task.delay(2.0, function()
            if not pill.Parent then return end
            tween(sc, TI_Fast, { Scale = 0.92 })
            tween(pill, TI_Fast, { BackgroundTransparency = 1 })
            tween(cStroke, TI_Fast, { Transparency = 1 })
            tween(dot, TI_Fast, { BackgroundTransparency = 1 })
            local last = tween(lbl, TI_Fast, { TextTransparency = 1 })
            last.Completed:Wait()
            if pill.Parent then pill:Destroy() end
        end)
    end
    NotifyFn = notify

    -- Floating Toggle Pill (Bottom-Left)
    local openBtn = Instance.new("TextButton")
    openBtn.Size = UDim2.fromOffset(128, 28)
    openBtn.Position = UDim2.new(0, 12, 1, -40)
    openBtn.BackgroundColor3 = Config.Colors.Panel
    openBtn.BackgroundTransparency = 0.08
    openBtn.AutoButtonColor = false
    openBtn.TextColor3 = Config.Colors.White
    openBtn.Font = Enum.Font.GothamBold
    openBtn.TextSize = 11
    openBtn.Text = "RECODE  •  " .. Config.ToggleKey.Name
    openBtn.Parent = gui
    Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 8)
    local obStroke = Instance.new("UIStroke", openBtn)
    obStroke.Color = Config.Colors.Border
    obStroke.Thickness = 1
    local obDot = Instance.new("Frame")
    obDot.Size = UDim2.fromOffset(6, 6)
    obDot.Position = UDim2.new(0, 10, 0.5, -3)
    obDot.BackgroundColor3 = Config.Colors.Accent
    obDot.Parent = openBtn
    Instance.new("UICorner", obDot).CornerRadius = UDim.new(1, 0)
    openBtn.TextXAlignment = Enum.TextXAlignment.Right
    local obPad = Instance.new("UIPadding", openBtn)
    obPad.PaddingRight = UDim.new(0, 10)
    onThemeChanged(function()
        openBtn.BackgroundColor3 = Config.Colors.Panel
        obStroke.Color = Config.Colors.Border
        obDot.BackgroundColor3 = Config.Colors.Accent
    end)

    -- Watermark (Top-Center below Dock when enabled)
    local wm = Instance.new("Frame")
    wm.Size = UDim2.fromOffset(360, 24)
    wm.Position = UDim2.new(0.5, 0, 0, Config.HUD.DockEnabled and 58 or 10)
    wm.AnchorPoint = Vector2.new(0.5, 0)
    wm.BackgroundColor3 = Config.Colors.Bg
    wm.BackgroundTransparency = 0.08
    wm.Visible = Config.Visuals.Watermark
    wm.ClipsDescendants = true
    wm.Parent = gui
    WatermarkFrame = wm
    Instance.new("UICorner", wm).CornerRadius = UDim.new(0, 7)
    local wmStroke = Instance.new("UIStroke", wm)
    wmStroke.Color = Config.Colors.Border
    wmStroke.Thickness = 1

    local wmTxt = Instance.new("TextLabel")
    wmTxt.Size = UDim2.fromScale(1, 1)
    wmTxt.BackgroundTransparency = 1
    wmTxt.Font = Enum.Font.GothamBold
    wmTxt.TextSize = 11
    wmTxt.TextColor3 = Config.Colors.White
    wmTxt.Text = Config.Brand .. "  |  60 FPS  |  0 MS"
    wmTxt.Parent = wm
    onThemeChanged(function()
        wm.BackgroundColor3 = Config.Colors.Bg
        wmStroke.Color = Config.Colors.Border
    end)

    -- Top-Center Floating Dock HUD (1-in-1 with Photo 2)
    local dock = Instance.new("Frame")
    dock.Size = UDim2.fromOffset(286, 42)
    dock.Position = UDim2.new(0.5, 0, 0, 10)
    dock.AnchorPoint = Vector2.new(0.5, 0)
    dock.BackgroundColor3 = Config.Colors.Bg
    dock.BackgroundTransparency = 0.04
    dock.Visible = Config.HUD.DockEnabled
    dock.Parent = gui
    Instance.new("UICorner", dock).CornerRadius = UDim.new(0, 12)
    local dockStroke = Instance.new("UIStroke", dock)
    dockStroke.Color = Config.Colors.Border
    dockStroke.Thickness = 1
    local dockLayout = Instance.new("UIListLayout", dock)
    dockLayout.FillDirection = Enum.FillDirection.Horizontal
    dockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    dockLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    dockLayout.Padding = UDim.new(0, 6)
    onThemeChanged(function()
        dock.BackgroundColor3 = Config.Colors.Bg
        dockStroke.Color = Config.Colors.Border
    end)

    -- Top-Left Floating Keybinds HUD Widget
    local kbHud = Instance.new("Frame")
    kbHud.Size = UDim2.fromOffset(204, 0)
    kbHud.AutomaticSize = Enum.AutomaticSize.Y
    kbHud.Position = UDim2.fromOffset(14, 62)
    kbHud.BackgroundColor3 = Config.Colors.Bg
    kbHud.BackgroundTransparency = 0.06
    kbHud.Visible = Config.HUD.KeybindsWidget
    kbHud.Parent = gui
    Instance.new("UICorner", kbHud).CornerRadius = UDim.new(0, 10)
    local kbStroke = Instance.new("UIStroke", kbHud)
    kbStroke.Color = Config.Colors.Border
    kbStroke.Thickness = 1

    local kbWrap = Instance.new("Frame")
    kbWrap.Size = UDim2.new(1, 0, 0, 0)
    kbWrap.AutomaticSize = Enum.AutomaticSize.Y
    kbWrap.BackgroundTransparency = 1
    kbWrap.Parent = kbHud
    local kbPad = Instance.new("UIPadding", kbWrap)
    kbPad.PaddingTop, kbPad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
    kbPad.PaddingLeft, kbPad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
    Instance.new("UIListLayout", kbWrap).Padding = UDim.new(0, 6)

    local kbHdr = Instance.new("Frame")
    kbHdr.Size = UDim2.new(1, 0, 0, 20)
    kbHdr.BackgroundTransparency = 1
    kbHdr.Parent = kbWrap
    local kbIcoSlot = Instance.new("Frame")
    kbIcoSlot.Size = UDim2.fromOffset(16, 16)
    kbIcoSlot.Position = UDim2.fromOffset(0, 2)
    kbIcoSlot.BackgroundTransparency = 1
    kbIcoSlot.Parent = kbHdr
    local kbIco = buildVectorIcon(kbIcoSlot, "keybinds", Config.Colors.Accent)
    local kbTitle = Instance.new("TextLabel")
    kbTitle.Size = UDim2.new(1, -22, 1, 0)
    kbTitle.Position = UDim2.fromOffset(22, 0)
    kbTitle.BackgroundTransparency = 1
    kbTitle.TextXAlignment = Enum.TextXAlignment.Left
    kbTitle.Font = Enum.Font.GothamBold
    kbTitle.TextSize = 11
    kbTitle.TextColor3 = Config.Colors.White
    kbTitle.Text = "Keybinds"
    kbTitle.Parent = kbHdr

    local kbDiv = Instance.new("Frame")
    kbDiv.Size = UDim2.new(1, 0, 0, 1)
    kbDiv.BackgroundColor3 = Config.Colors.Border
    kbDiv.BorderSizePixel = 0
    kbDiv.Parent = kbWrap

    local kbList = Instance.new("Frame")
    kbList.Size = UDim2.new(1, 0, 0, 0)
    kbList.AutomaticSize = Enum.AutomaticSize.Y
    kbList.BackgroundTransparency = 1
    kbList.Parent = kbWrap
    Instance.new("UIListLayout", kbList).Padding = UDim.new(0, 4)
    onThemeChanged(function()
        kbHud.BackgroundColor3 = Config.Colors.Bg
        kbStroke.Color = Config.Colors.Border
        kbDiv.BackgroundColor3 = Config.Colors.Border
        kbIco.SetColor(Config.Colors.Accent)
    end)

    do
        local dragging, dragStart, startPos
        kbHdr.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging, dragStart, startPos = true, i.Position, kbHud.Position
            end
        end)
        track(UserInputService.InputChanged:Connect(function(i)
            if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
                local d = i.Position - dragStart
                kbHud.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        track(UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
        end))
    end

    -- Main Window
    local main = Instance.new("Frame")
    main.Size = UDim2.fromOffset(800, 528)
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.new(0.5, 0, 0.5, 0)
    main.BackgroundColor3 = Config.Colors.Bg
    main.BackgroundTransparency = Config.Menu.Opacity
    main.BorderSizePixel = 0
    main.Visible = true
    main.ClipsDescendants = true
    main.Parent = gui
    MainWindow = main

    local mainScale = Instance.new("UIScale", main)
    mainScale.Scale = Config.Menu.Scale * 0.93
    MainScale = mainScale
    tween(mainScale, TI_Spring, { Scale = Config.Menu.Scale })

    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
    local mStroke = Instance.new("UIStroke", main)
    mStroke.Thickness = 1.1
    mStroke.Color = Config.Colors.Border
    onThemeChanged(function()
        main.BackgroundColor3 = Config.Colors.Bg
        mStroke.Color = Config.Colors.Border
    end)

    local dockLogoBar = nil
    local function toggleMenu(forceState)
        if Config.StreamSpoof.Enabled then return end
        local nextState = (forceState ~= nil) and forceState or (not MenuVisible)
        if nextState == MenuVisible then return end
        MenuVisible = nextState
        if dockLogoBar then dockLogoBar.Visible = MenuVisible end
        if nextState then
            main.Visible = true
            mainScale.Scale = Config.Menu.Scale * 0.93
            main.BackgroundTransparency = 0.45
            tween(mainScale, TI_Spring, { Scale = Config.Menu.Scale })
            tween(main, TI_Fast, { BackgroundTransparency = Config.Menu.Opacity })
        else
            tween(main, TI_Fast, { BackgroundTransparency = 0.45 })
            local t = tween(mainScale, TI_Fast, { Scale = Config.Menu.Scale * 0.93 })
            t.Completed:Connect(function()
                if not MenuVisible and main.Parent then
                    main.Visible = false
                end
            end)
        end
    end

    openBtn.MouseButton1Click:Connect(function()
        toggleMenu()
    end)

    -- Left Sidebar
    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 204, 1, 0)
    sidebar.BackgroundColor3 = Config.Colors.Panel
    sidebar.BorderSizePixel = 0
    sidebar.Parent = main

    local sideDivider = Instance.new("Frame")
    sideDivider.Size = UDim2.new(0, 1, 1, 0)
    sideDivider.Position = UDim2.fromOffset(204, 0)
    sideDivider.BackgroundColor3 = Config.Colors.Border
    sideDivider.BackgroundTransparency = 0.35
    sideDivider.BorderSizePixel = 0
    sideDivider.Parent = main

    -- Sidebar Brand Header (keeps our logo & brand name + pill badge)
    local brandBox = Instance.new("Frame")
    brandBox.Size = UDim2.new(1, 0, 0, 62)
    brandBox.BackgroundTransparency = 1
    brandBox.Parent = sidebar

    local logoAsset = tryLoadCustomLogo()
    if logoAsset then
        local logoImg = Instance.new("ImageLabel")
        logoImg.Size = UDim2.fromOffset(32, 32)
        logoImg.Position = UDim2.fromOffset(14, 15)
        logoImg.BackgroundTransparency = 1
        logoImg.Image = logoAsset
        logoImg.ScaleType = Enum.ScaleType.Fit
        logoImg.Parent = brandBox
        Instance.new("UICorner", logoImg).CornerRadius = UDim.new(0, 7)
    else
        local badge = Instance.new("Frame")
        badge.Size = UDim2.fromOffset(32, 32)
        badge.Position = UDim2.fromOffset(14, 15)
        badge.BackgroundColor3 = Config.Colors.Accent
        badge.Parent = brandBox
        Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 8)
        local bLbl = Instance.new("TextLabel")
        bLbl.Size = UDim2.fromScale(1, 1)
        bLbl.BackgroundTransparency = 1
        bLbl.Font = Enum.Font.GothamBlack
        bLbl.TextSize = 11
        bLbl.TextColor3 = Config.Colors.Bg
        bLbl.Text = "HVH"
        bLbl.Parent = badge
        onThemeChanged(function()
            badge.BackgroundColor3 = Config.Colors.Accent
            bLbl.TextColor3 = Config.Colors.Bg
        end)
    end

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -60, 0, 18)
    title.Position = UDim2.fromOffset(54, 12)
    title.BackgroundTransparency = 1
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 13
    title.TextColor3 = Config.Colors.White
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.Text = Config.Brand
    title.Parent = brandBox

    local extPill = Instance.new("Frame")
    extPill.Size = UDim2.fromOffset(64, 16)
    extPill.Position = UDim2.fromOffset(54, 33)
    extPill.BackgroundColor3 = Config.Colors.Card
    extPill.Parent = brandBox
    Instance.new("UICorner", extPill).CornerRadius = UDim.new(0, 4)
    local extStroke = Instance.new("UIStroke", extPill)
    extStroke.Color = Config.Colors.Border
    extStroke.Thickness = 1
    local extLbl = Instance.new("TextLabel")
    extLbl.Size = UDim2.fromScale(1, 1)
    extLbl.BackgroundTransparency = 1
    extLbl.Font = Enum.Font.GothamBold
    extLbl.TextSize = 8
    extLbl.TextColor3 = Config.Colors.Muted
    extLbl.Text = string.upper(Config.Subtitle)
    extLbl.Parent = extPill

    local brandDiv = Instance.new("Frame")
    brandDiv.Size = UDim2.new(1, -24, 0, 1)
    brandDiv.Position = UDim2.fromOffset(12, 61)
    brandDiv.BackgroundColor3 = Config.Colors.Border
    brandDiv.BackgroundTransparency = 0.35
    brandDiv.BorderSizePixel = 0
    brandDiv.Parent = sidebar

    -- Sidebar Navigation Tabs
    local tabHolder = Instance.new("ScrollingFrame")
    tabHolder.Size = UDim2.new(1, -16, 1, -132)
    tabHolder.Position = UDim2.fromOffset(8, 70)
    tabHolder.BackgroundTransparency = 1
    tabHolder.BorderSizePixel = 0
    tabHolder.ScrollBarThickness = 0
    tabHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tabHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabHolder.Parent = sidebar
    Instance.new("UIListLayout", tabHolder).Padding = UDim.new(0, 4)

    -- Bottom Profile Area
    local profDiv = Instance.new("Frame")
    profDiv.Size = UDim2.new(1, -24, 0, 1)
    profDiv.Position = UDim2.new(0, 12, 1, -58)
    profDiv.BackgroundColor3 = Config.Colors.Border
    profDiv.BackgroundTransparency = 0.35
    profDiv.BorderSizePixel = 0
    profDiv.Parent = sidebar

    local profileCard = Instance.new("Frame")
    profileCard.Size = UDim2.new(1, -20, 0, 46)
    profileCard.Position = UDim2.new(0, 10, 1, -52)
    profileCard.BackgroundTransparency = 1
    profileCard.Parent = sidebar

    local avatarImg = Instance.new("ImageLabel")
    avatarImg.Size = UDim2.fromOffset(30, 30)
    avatarImg.Position = UDim2.fromOffset(6, 8)
    avatarImg.BackgroundColor3 = Config.Colors.Card
    avatarImg.Parent = profileCard
    Instance.new("UICorner", avatarImg).CornerRadius = UDim.new(1, 0)
    task.spawn(function()
        if LocalPlayer then
            local ok, thumb = pcall(function()
                return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
            end)
            if ok and type(thumb) == "string" and avatarImg.Parent then
                avatarImg.Image = thumb
            end
        end
    end)

    local onlineDot = Instance.new("Frame")
    onlineDot.Size = UDim2.fromOffset(8, 8)
    onlineDot.Position = UDim2.fromOffset(29, 30)
    onlineDot.BackgroundColor3 = Config.Colors.Success
    onlineDot.Parent = profileCard
    Instance.new("UICorner", onlineDot).CornerRadius = UDim.new(1, 0)
    local odStroke = Instance.new("UIStroke", onlineDot)
    odStroke.Color = Config.Colors.Panel
    odStroke.Thickness = 1.5

    local profName = Instance.new("TextLabel")
    profName.Size = UDim2.new(1, -46, 0, 15)
    profName.Position = UDim2.fromOffset(42, 8)
    profName.BackgroundTransparency = 1
    profName.TextXAlignment = Enum.TextXAlignment.Left
    profName.Font = Enum.Font.GothamBold
    profName.TextSize = 11
    profName.TextColor3 = Config.Colors.White
    profName.TextTruncate = Enum.TextTruncate.AtEnd
    profName.Text = LocalPlayer and LocalPlayer.DisplayName or "Player"
    profName.Parent = profileCard

    local profTime = Instance.new("TextLabel")
    profTime.Size = UDim2.new(1, -46, 0, 13)
    profTime.Position = UDim2.fromOffset(42, 24)
    profTime.BackgroundTransparency = 1
    profTime.TextXAlignment = Enum.TextXAlignment.Left
    profTime.Font = Enum.Font.GothamBold
    profTime.TextSize = 10
    profTime.TextColor3 = Config.Colors.Muted
    profTime.Text = "In game  •  00:00"
    profTime.Parent = profileCard

    onThemeChanged(function()
        sidebar.BackgroundColor3 = Config.Colors.Panel
        sideDivider.BackgroundColor3 = Config.Colors.Border
        extPill.BackgroundColor3 = Config.Colors.Card
        extStroke.Color = Config.Colors.Border
        brandDiv.BackgroundColor3 = Config.Colors.Border
        profDiv.BackgroundColor3 = Config.Colors.Border
        odStroke.Color = Config.Colors.Panel
    end)

    -- Right Main Pane
    local rightPane = Instance.new("Frame")
    rightPane.Size = UDim2.new(1, -205, 1, 0)
    rightPane.Position = UDim2.fromOffset(205, 0)
    rightPane.BackgroundTransparency = 1
    rightPane.Parent = main

    local pageHeader = Instance.new("Frame")
    pageHeader.Size = UDim2.new(1, 0, 0, 62)
    pageHeader.BackgroundTransparency = 1
    pageHeader.Parent = rightPane

    local pageIconBox = Instance.new("Frame")
    pageIconBox.Size = UDim2.fromOffset(34, 34)
    pageIconBox.Position = UDim2.fromOffset(18, 14)
    pageIconBox.BackgroundColor3 = Config.Colors.Card
    pageIconBox.Parent = pageHeader
    Instance.new("UICorner", pageIconBox).CornerRadius = UDim.new(0, 8)
    local pibStroke = Instance.new("UIStroke", pageIconBox)
    pibStroke.Color = Config.Colors.Border
    pibStroke.Thickness = 1

    local activeHeaderVec = nil
    local function setHeaderIcon(kind)
        if activeHeaderVec then activeHeaderVec.Holder:Destroy() end
        activeHeaderVec = buildVectorIcon(pageIconBox, kind, Config.Colors.Accent)
    end
    setHeaderIcon("crosshair")

    local pageTitleLbl = Instance.new("TextLabel")
    pageTitleLbl.Size = UDim2.new(1, -330, 0, 18)
    pageTitleLbl.Position = UDim2.fromOffset(62, 13)
    pageTitleLbl.BackgroundTransparency = 1
    pageTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    pageTitleLbl.Font = Enum.Font.GothamBlack
    pageTitleLbl.TextSize = 15
    pageTitleLbl.TextColor3 = Config.Colors.White
    pageTitleLbl.Text = "Aimbot"
    pageTitleLbl.Parent = pageHeader

    local pageSubLbl = Instance.new("TextLabel")
    pageSubLbl.Size = UDim2.new(1, -330, 0, 14)
    pageSubLbl.Position = UDim2.fromOffset(62, 32)
    pageSubLbl.BackgroundTransparency = 1
    pageSubLbl.TextXAlignment = Enum.TextXAlignment.Left
    pageSubLbl.Font = Enum.Font.GothamBold
    pageSubLbl.TextSize = 10
    pageSubLbl.TextColor3 = Config.Colors.Muted
    pageSubLbl.Text = "Precision & Legit Targeting"
    pageSubLbl.Parent = pageHeader

    -- Top-Right Search + Unload + Close X
    local searchWrap = Instance.new("Frame")
    searchWrap.Size = UDim2.fromOffset(156, 30)
    searchWrap.Position = UDim2.new(1, -254, 0.5, -15)
    searchWrap.BackgroundColor3 = Config.Colors.Card
    searchWrap.Parent = pageHeader
    Instance.new("UICorner", searchWrap).CornerRadius = UDim.new(0, 7)
    local swStroke = Instance.new("UIStroke", searchWrap)
    swStroke.Color = Config.Colors.Border
    swStroke.Thickness = 1

    local searchBox = Instance.new("TextBox")
    searchBox.Size = UDim2.new(1, -18, 1, 0)
    searchBox.Position = UDim2.fromOffset(10, 0)
    searchBox.BackgroundTransparency = 1
    searchBox.TextXAlignment = Enum.TextXAlignment.Left
    searchBox.Font = Enum.Font.GothamBold
    searchBox.TextSize = 11
    searchBox.TextColor3 = Config.Colors.White
    searchBox.PlaceholderColor3 = Config.Colors.Muted
    searchBox.PlaceholderText = "Search options..."
    searchBox.ClearTextOnFocus = false
    searchBox.Text = ""
    searchBox.Parent = searchWrap
    searchBox.Focused:Connect(function() tween(swStroke, TI_Fast, { Color = Config.Colors.Accent }) end)
    searchBox.FocusLost:Connect(function() tween(swStroke, TI_Fast, { Color = Config.Colors.Border }) end)

    local unloadBtn = Instance.new("TextButton")
    unloadBtn.Size = UDim2.fromOffset(56, 30)
    unloadBtn.Position = UDim2.new(1, -92, 0.5, -15)
    unloadBtn.BackgroundColor3 = Config.Colors.Card
    unloadBtn.AutoButtonColor = false
    unloadBtn.TextColor3 = Config.Colors.Muted
    unloadBtn.Font = Enum.Font.GothamBold
    unloadBtn.TextSize = 10
    unloadBtn.Text = "Unload"
    unloadBtn.Parent = pageHeader
    Instance.new("UICorner", unloadBtn).CornerRadius = UDim.new(0, 7)
    local uStroke = Instance.new("UIStroke", unloadBtn)
    uStroke.Color = Config.Colors.Border
    uStroke.Thickness = 1
    unloadBtn.MouseEnter:Connect(function()
        tween(unloadBtn, TI_Fast, { BackgroundColor3 = Color3.fromRGB(48, 18, 22), TextColor3 = Config.Colors.Enemy })
        tween(uStroke, TI_Fast, { Color = Config.Colors.Enemy })
    end)
    unloadBtn.MouseLeave:Connect(function()
        tween(unloadBtn, TI_Fast, { BackgroundColor3 = Config.Colors.Card, TextColor3 = Config.Colors.Muted })
        tween(uStroke, TI_Fast, { Color = Config.Colors.Border })
    end)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(26, 30)
    closeBtn.Position = UDim2.new(1, -32, 0.5, -15)
    closeBtn.BackgroundTransparency = 1
    closeBtn.AutoButtonColor = false
    closeBtn.TextColor3 = Config.Colors.Muted
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 15
    closeBtn.Text = "×"
    closeBtn.Parent = pageHeader
    closeBtn.MouseEnter:Connect(function() tween(closeBtn, TI_Fast, { TextColor3 = Config.Colors.White }) end)
    closeBtn.MouseLeave:Connect(function() tween(closeBtn, TI_Fast, { TextColor3 = Config.Colors.Muted }) end)
    closeBtn.MouseButton1Click:Connect(function() toggleMenu(false) end)

    local topDivider = Instance.new("Frame")
    topDivider.Size = UDim2.new(1, 0, 0, 1)
    topDivider.Position = UDim2.fromOffset(0, 61)
    topDivider.BackgroundColor3 = Config.Colors.Border
    topDivider.BackgroundTransparency = 0.35
    topDivider.BorderSizePixel = 0
    topDivider.Parent = rightPane

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, 0, 1, -62)
    content.Position = UDim2.fromOffset(0, 62)
    content.BackgroundTransparency = 1
    content.ClipsDescendants = true
    content.Parent = rightPane

    onThemeChanged(function()
        pageIconBox.BackgroundColor3 = Config.Colors.Card
        pibStroke.Color = Config.Colors.Border
        if activeHeaderVec then activeHeaderVec.SetColor(Config.Colors.Accent) end
        searchWrap.BackgroundColor3 = Config.Colors.Card
        swStroke.Color = Config.Colors.Border
        unloadBtn.BackgroundColor3 = Config.Colors.Card
        uStroke.Color = Config.Colors.Border
        topDivider.BackgroundColor3 = Config.Colors.Border
    end)

    -- Dragging
    do
        local dragging, dragStart, startPos
        local function beginDrag(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging, dragStart, startPos = true, input.Position, main.Position
            end
        end
        brandBox.InputBegan:Connect(beginDrag)
        pageHeader.InputBegan:Connect(beginDrag)
        track(UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local d = input.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        track(UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
        end))
    end

    local tabs = {}
    local activeTab = nil
    local SearchEntries = {}
    local AllCards = {}

    local function updateTabBadge(tabObj)
        if not tabObj then return end
        local c = tabObj.ActiveCount
        if c > 0 then
            tabObj.Badge.Visible = true
            tabObj.BadgeLbl.Text = tostring(c)
        else
            tabObj.Badge.Visible = false
        end
    end

    local function selectTab(tabObj)
        if activeTab == tabObj then return end
        activeTab = tabObj
        setHeaderIcon(tabObj.Icon)
        pageTitleLbl.Text = tabObj.Name
        pageSubLbl.Text = tabObj.Sub or ""
        for _, t in ipairs(tabs) do
            t.Page.Visible = false
            tween(t.Btn, TI_Fast, { BackgroundTransparency = 1 })
            tween(t.Stroke, TI_Fast, { Transparency = 1 })
            tween(t.Bar, TI_Fast, { BackgroundTransparency = 1, Size = UDim2.fromOffset(3, 6), Position = UDim2.new(0, 0, 0.5, -3) })
            tween(t.IconBox, TI_Fast, { BackgroundColor3 = Config.Colors.Panel })
            tween(t.IconStroke, TI_Fast, { Color = Config.Colors.Border })
            t.Vec.SetColor(Config.Colors.Muted)
            tween(t.Lbl, TI_Fast, { TextColor3 = Config.Colors.Muted })
        end
        tabObj.Page.Visible = true
        tabObj.Page.Position = UDim2.fromOffset(0, 6)
        tween(tabObj.Page, TI_Smooth, { Position = UDim2.fromOffset(0, 0) })
        tween(tabObj.Btn, TI_Fast, { BackgroundTransparency = 0 })
        tween(tabObj.Stroke, TI_Fast, { Transparency = 0 })
        tween(tabObj.Bar, TI_Spring, { BackgroundTransparency = 0, Size = UDim2.fromOffset(3, 18), Position = UDim2.new(0, 0, 0.5, -9) })
        tween(tabObj.IconBox, TI_Fast, { BackgroundColor3 = Config.Colors.Card })
        tween(tabObj.IconStroke, TI_Fast, { Color = Config.Colors.Accent })
        tabObj.Vec.SetColor(Config.Colors.Accent)
        tween(tabObj.Lbl, TI_Fast, { TextColor3 = Config.Colors.White })
    end

    local function createTab(name, iconKind, subtitleText)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 38)
        btn.BackgroundColor3 = Config.Colors.Card
        btn.BackgroundTransparency = 1
        btn.AutoButtonColor = false
        btn.Text = ""
        btn.Parent = tabHolder
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
        local tStroke = Instance.new("UIStroke", btn)
        tStroke.Color = Config.Colors.Border
        tStroke.Thickness = 1
        tStroke.Transparency = 1

        local bar = Instance.new("Frame")
        bar.Size = UDim2.fromOffset(3, 18)
        bar.Position = UDim2.new(0, 0, 0.5, -9)
        bar.BackgroundColor3 = Config.Colors.Accent
        bar.BackgroundTransparency = 1
        bar.Parent = btn
        Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

        local iconBox = Instance.new("Frame")
        iconBox.Size = UDim2.fromOffset(24, 24)
        iconBox.Position = UDim2.new(0, 10, 0.5, -12)
        iconBox.BackgroundColor3 = Config.Colors.Panel
        iconBox.Parent = btn
        Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 6)
        local iconStroke = Instance.new("UIStroke", iconBox)
        iconStroke.Color = Config.Colors.Border
        iconStroke.Thickness = 1

        local vec = buildVectorIcon(iconBox, iconKind, Config.Colors.Muted)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -70, 1, 0)
        lbl.Position = UDim2.fromOffset(42, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        lbl.TextColor3 = Config.Colors.Muted
        lbl.Text = name
        lbl.Parent = btn

        local badge = Instance.new("Frame")
        badge.Size = UDim2.fromOffset(18, 18)
        badge.Position = UDim2.new(1, -24, 0.5, -9)
        badge.BackgroundColor3 = Config.Colors.Card
        badge.Visible = false
        badge.Parent = btn
        Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
        local bStroke = Instance.new("UIStroke", badge)
        bStroke.Color = Config.Colors.Border
        bStroke.Thickness = 1

        local badgeLbl = Instance.new("TextLabel")
        badgeLbl.Size = UDim2.fromScale(1, 1)
        badgeLbl.BackgroundTransparency = 1
        badgeLbl.Font = Enum.Font.GothamBold
        badgeLbl.TextSize = 9
        badgeLbl.TextColor3 = Config.Colors.White
        badgeLbl.Text = "0"
        badgeLbl.Parent = badge

        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = Config.Colors.Border
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.Visible = false
        page.Parent = content

        local pad = Instance.new("UIPadding", page)
        pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 12), UDim.new(0, 14)
        pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)

        local leftCol = Instance.new("Frame")
        leftCol.Size = UDim2.new(0.5, -6, 0, 0)
        leftCol.AutomaticSize = Enum.AutomaticSize.Y
        leftCol.BackgroundTransparency = 1
        leftCol.Parent = page
        Instance.new("UIListLayout", leftCol).Padding = UDim.new(0, 10)

        local rightCol = Instance.new("Frame")
        rightCol.Size = UDim2.new(0.5, -6, 0, 0)
        rightCol.Position = UDim2.new(0.5, 6, 0, 0)
        rightCol.AutomaticSize = Enum.AutomaticSize.Y
        rightCol.BackgroundTransparency = 1
        rightCol.Parent = page
        Instance.new("UIListLayout", rightCol).Padding = UDim.new(0, 10)

        local tabObj = {
            Name = name,
            Icon = iconKind,
            Sub = subtitleText,
            Btn = btn,
            Stroke = tStroke,
            Bar = bar,
            IconBox = iconBox,
            IconStroke = iconStroke,
            Vec = vec,
            Lbl = lbl,
            Badge = badge,
            BadgeLbl = badgeLbl,
            ActiveCount = 0,
            Page = page,
            Left = leftCol,
            Right = rightCol,
        }

        onThemeChanged(function()
            btn.BackgroundColor3 = Config.Colors.Card
            tStroke.Color = Config.Colors.Border
            bar.BackgroundColor3 = Config.Colors.Accent
            badge.BackgroundColor3 = Config.Colors.Card
            bStroke.Color = Config.Colors.Border
            if activeTab == tabObj then
                iconBox.BackgroundColor3 = Config.Colors.Card
                iconStroke.Color = Config.Colors.Accent
                vec.SetColor(Config.Colors.Accent)
            else
                iconBox.BackgroundColor3 = Config.Colors.Panel
                iconStroke.Color = Config.Colors.Border
                vec.SetColor(Config.Colors.Muted)
            end
        end)

        btn.MouseEnter:Connect(function()
            if activeTab ~= tabObj then
                tween(btn, TI_Fast, { BackgroundTransparency = 0.55 })
                tween(lbl, TI_Fast, { TextColor3 = Config.Colors.Text })
                vec.SetColor(Config.Colors.White)
            end
        end)
        btn.MouseLeave:Connect(function()
            if activeTab ~= tabObj then
                tween(btn, TI_Fast, { BackgroundTransparency = 1 })
                tween(lbl, TI_Fast, { TextColor3 = Config.Colors.Muted })
                vec.SetColor(Config.Colors.Muted)
            end
        end)
        btn.MouseButton1Click:Connect(function()
            selectTab(tabObj)
        end)

        table.insert(tabs, tabObj)
        return tabObj
    end

    local function addCard(tabObj, colSide, cardTitle, cardIconKind)
        local parentCol = (colSide == "Right") and tabObj.Right or tabObj.Left
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 0)
        card.AutomaticSize = Enum.AutomaticSize.Y
        card.BackgroundColor3 = Config.Colors.Card
        card.Parent = parentCol
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
        local cStroke = Instance.new("UIStroke", card)
        cStroke.Color = Config.Colors.Border
        cStroke.Thickness = 1

        local body = Instance.new("Frame")
        body.Size = UDim2.new(1, 0, 0, 0)
        body.AutomaticSize = Enum.AutomaticSize.Y
        body.BackgroundTransparency = 1
        body.Parent = card
        local cPad = Instance.new("UIPadding", body)
        cPad.PaddingTop, cPad.PaddingBottom = UDim.new(0, 10), UDim.new(0, 12)
        cPad.PaddingLeft, cPad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
        Instance.new("UIListLayout", body).Padding = UDim.new(0, 8)

        -- Card Header
        local hdr = Instance.new("Frame")
        hdr.Size = UDim2.new(1, 0, 0, 28)
        hdr.BackgroundTransparency = 1
        hdr.Parent = body

        local icoBox = Instance.new("Frame")
        icoBox.Size = UDim2.fromOffset(22, 22)
        icoBox.Position = UDim2.fromOffset(0, 1)
        icoBox.BackgroundColor3 = Config.Colors.Panel
        icoBox.Parent = hdr
        Instance.new("UICorner", icoBox).CornerRadius = UDim.new(0, 6)
        local icoSt = Instance.new("UIStroke", icoBox)
        icoSt.Color = Config.Colors.Border
        icoSt.Thickness = 1
        local icoVec = buildVectorIcon(icoBox, cardIconKind, Config.Colors.Accent)

        local tLbl = Instance.new("TextLabel")
        tLbl.Size = UDim2.new(1, -30, 0, 22)
        tLbl.Position = UDim2.fromOffset(30, 1)
        tLbl.BackgroundTransparency = 1
        tLbl.TextXAlignment = Enum.TextXAlignment.Left
        tLbl.Font = Enum.Font.GothamBold
        tLbl.TextSize = 13
        tLbl.TextColor3 = Config.Colors.White
        tLbl.Text = cardTitle
        tLbl.Parent = hdr

        local hDiv = Instance.new("Frame")
        hDiv.Size = UDim2.new(1, 0, 0, 1)
        hDiv.Position = UDim2.new(0, 0, 1, -1)
        hDiv.BackgroundColor3 = Config.Colors.Border
        hDiv.BackgroundTransparency = 0.35
        hDiv.BorderSizePixel = 0
        hDiv.Parent = hdr

        onThemeChanged(function()
            card.BackgroundColor3 = Config.Colors.Card
            cStroke.Color = Config.Colors.Border
            icoBox.BackgroundColor3 = Config.Colors.Panel
            icoSt.Color = Config.Colors.Border
            icoVec.SetColor(Config.Colors.Accent)
            hDiv.BackgroundColor3 = Config.Colors.Border
        end)

        local ctx = { Card = card, Body = body, Tab = tabObj }
        table.insert(AllCards, ctx)
        return ctx
    end

    local function registerSearch(cardCtx, obj, labelText)
        table.insert(SearchEntries, { Tab = cardCtx.Tab, Card = cardCtx.Card, Obj = obj, Query = string.lower(labelText or "") })
    end

    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = string.lower((searchBox.Text or ""):match("^%s*(.-)%s*$"))
        if q == "" then
            for _, item in ipairs(SearchEntries) do item.Obj.Visible = true end
            for _, c in ipairs(AllCards) do c.Card.Visible = true end
            return
        end
        local cardHas = {}
        local tabHas = {}
        for _, item in ipairs(SearchEntries) do
            local match = string.find(item.Query, q, 1, true) ~= nil
            item.Obj.Visible = match
            if match then
                cardHas[item.Card] = true
                tabHas[item.Tab] = true
            end
        end
        for _, c in ipairs(AllCards) do
            c.Card.Visible = cardHas[c.Card] == true
        end
        if activeTab and not tabHas[activeTab] then
            for _, t in ipairs(tabs) do
                if tabHas[t] then
                    selectTab(t)
                    break
                end
            end
        end
    end)

    local function formatBind(bind)
        if not bind then return "None" end
        if bind.Type == "MouseButton" then
            if bind.Value == Enum.UserInputType.MouseButton1 then return "MB1" end
            if bind.Value == Enum.UserInputType.MouseButton2 then return "MB2" end
            if bind.Value == Enum.UserInputType.MouseButton3 then return "MB3" end
            return tostring(bind.Value.Name)
        end
        return bind.Value.Name
    end

    local function matchesBind(bind, input)
        if not bind then return false end
        if bind.Type == "MouseButton" then
            return input.UserInputType == bind.Value
        end
        return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == bind.Value
    end

    local function captureBind(bindBtn, onPicked)
        if IsBinding then return end
        IsBinding = true
        bindBtn.Text = "..."
        tween(bindBtn, TI_Fast, { TextColor3 = Config.Colors.Accent })

        local listenConn
        task.defer(function()
            listenConn = UserInputService.InputBegan:Connect(function(input)
                local newBind = nil
                local cleared = false
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                        cleared = true
                    elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                        newBind = { Type = "KeyCode", Value = input.KeyCode }
                    end
                elseif input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.MouseButton2
                    or input.UserInputType == Enum.UserInputType.MouseButton3 then
                    newBind = { Type = "MouseButton", Value = input.UserInputType }
                end

                if cleared or newBind then
                    listenConn:Disconnect()
                    onPicked(cleared and nil or newBind)
                    bindBtn.Text = formatBind(cleared and nil or newBind)
                    tween(bindBtn, TI_Fast, { TextColor3 = cleared and Config.Colors.Muted or Config.Colors.White })
                    task.defer(function() IsBinding = false end)
                end
            end)
            track(listenConn)
        end)
    end

    local function addSection(cardCtx, titleText)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 14)
        lbl.BackgroundTransparency = 1
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Font = Enum.Font.GothamBlack
        lbl.TextSize = 9
        lbl.TextColor3 = Config.Colors.Muted
        lbl.Text = string.upper(titleText)
        lbl.Parent = cardCtx.Body
    end

    local ActiveModuleTrackers = {}
    local function addToggle(cardCtx, label, defaultVal, callback, bindId)
        local state = defaultVal or false
        if state then
            cardCtx.Tab.ActiveCount += 1
            updateTabBadge(cardCtx.Tab)
        end

        local row = Instance.new("TextButton")
        row.Size = UDim2.new(1, 0, 0, 26)
        row.BackgroundTransparency = 1
        row.AutoButtonColor = false
        row.Text = ""
        row.Parent = cardCtx.Body
        registerSearch(cardCtx, row, label)

        local pill = Instance.new("Frame")
        pill.Size = UDim2.fromOffset(34, 18)
        pill.Position = UDim2.new(0, 0, 0.5, -9)
        pill.BackgroundColor3 = state and Config.Colors.Accent or Config.Colors.TrackOff
        pill.Parent = row
        Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(12, 12)
        knob.Position = state and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3)
        knob.BackgroundColor3 = state and Config.Colors.Bg or Config.Colors.White
        knob.Parent = pill
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, bindId and -96 or -44, 1, 0)
        txt.Position = UDim2.fromOffset(42, 0)
        txt.BackgroundTransparency = 1
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 12
        txt.TextTruncate = Enum.TextTruncate.AtEnd
        txt.TextColor3 = state and Config.Colors.White or Config.Colors.Text
        txt.Text = label
        txt.Parent = row

        onThemeChanged(function()
            pill.BackgroundColor3 = state and Config.Colors.Accent or Config.Colors.TrackOff
            knob.BackgroundColor3 = state and Config.Colors.Bg or Config.Colors.White
        end)

        local function setState(newState, silent)
            if state ~= newState then
                cardCtx.Tab.ActiveCount = math.max(0, cardCtx.Tab.ActiveCount + (newState and 1 or -1))
                updateTabBadge(cardCtx.Tab)
            end
            state = newState
            tween(pill, TI_Fast, { BackgroundColor3 = state and Config.Colors.Accent or Config.Colors.TrackOff })
            tween(knob, TI_Spring, {
                Position = state and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3),
                BackgroundColor3 = state and Config.Colors.Bg or Config.Colors.White,
            })
            tween(txt, TI_Fast, { TextColor3 = state and Config.Colors.White or Config.Colors.Text })
            if not silent then callback(state) end
        end

        row.MouseButton1Click:Connect(function()
            setState(not state)
        end)

        if bindId then
            table.insert(ActiveModuleTrackers, {
                Name = label,
                BindId = bindId,
                GetState = function() return state end,
            })

            local bindBtn = Instance.new("TextButton")
            bindBtn.Size = UDim2.fromOffset(48, 20)
            bindBtn.Position = UDim2.new(1, -48, 0.5, -10)
            bindBtn.BackgroundColor3 = Config.Colors.Panel
            bindBtn.AutoButtonColor = false
            bindBtn.TextColor3 = Config.Binds[bindId] and Config.Colors.White or Config.Colors.Muted
            bindBtn.Font = Enum.Font.GothamBold
            bindBtn.TextSize = 10
            bindBtn.Text = formatBind(Config.Binds[bindId])
            bindBtn.Parent = row
            Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 5)
            local bStroke = Instance.new("UIStroke", bindBtn)
            bStroke.Color = Config.Colors.Border
            bStroke.Thickness = 1
            onThemeChanged(function()
                bindBtn.BackgroundColor3 = Config.Colors.Panel
                bStroke.Color = Config.Colors.Border
            end)

            bindBtn.MouseButton1Click:Connect(function()
                captureBind(bindBtn, function(newBind)
                    Config.Binds[bindId] = newBind
                end)
            end)

            table.insert(BindRegistry, {
                Id = bindId,
                ToggleFn = function()
                    setState(not state)
                end,
            })
        end

        return setState
    end

    local function addSlider(cardCtx, label, minVal, maxVal, defaultVal, decimals, callback, suffix)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, 38)
        wrap.BackgroundTransparency = 1
        wrap.Parent = cardCtx.Body
        registerSearch(cardCtx, wrap, label)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -68, 0, 16)
        txt.BackgroundTransparency = 1
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 11
        txt.TextColor3 = Config.Colors.Muted
        txt.Text = label
        txt.Parent = wrap

        local unit = suffix or ""
        local valLbl = Instance.new("TextLabel")
        valLbl.Size = UDim2.fromOffset(64, 16)
        valLbl.Position = UDim2.new(1, -64, 0, 0)
        valLbl.BackgroundTransparency = 1
        valLbl.TextXAlignment = Enum.TextXAlignment.Right
        valLbl.Font = Enum.Font.GothamBold
        valLbl.TextSize = 11
        valLbl.TextColor3 = Config.Colors.White
        valLbl.Text = string.format("%." .. decimals .. "f%s", defaultVal, unit)
        valLbl.Parent = wrap

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, 0, 0, 3)
        bar.Position = UDim2.fromOffset(0, 26)
        bar.BackgroundColor3 = Config.Colors.TrackOff
        bar.Parent = wrap
        Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

        local initAlpha = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
        local fill = Instance.new("Frame")
        fill.Size = UDim2.fromScale(initAlpha, 1)
        fill.BackgroundColor3 = Config.Colors.Accent
        fill.Parent = bar
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(10, 10)
        knob.AnchorPoint = Vector2.new(0.5, 0.5)
        knob.Position = UDim2.new(initAlpha, 0, 0.5, 0)
        knob.BackgroundColor3 = Config.Colors.Accent
        knob.Parent = bar
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

        onThemeChanged(function()
            fill.BackgroundColor3 = Config.Colors.Accent
            knob.BackgroundColor3 = Config.Colors.Accent
        end)

        local sliding = false
        local function updateX(x)
            local alpha = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            local val = minVal + (maxVal - minVal) * alpha
            fill.Size = UDim2.fromScale(alpha, 1)
            knob.Position = UDim2.new(alpha, 0, 0.5, 0)
            valLbl.Text = string.format("%." .. decimals .. "f%s", val, unit)
            callback(val)
        end

        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then
                sliding = true
                tween(knob, TI_Fast, { Size = UDim2.fromOffset(13, 13) })
                updateX(i.Position.X)
            end
        end)
        track(UserInputService.InputChanged:Connect(function(i)
            if sliding and i.UserInputType == Enum.UserInputType.MouseMovement then
                updateX(i.Position.X)
            end
        end))
        track(UserInputService.InputEnded:Connect(function(i)
            if sliding and i.UserInputType == Enum.UserInputType.MouseButton1 then
                sliding = false
                tween(knob, TI_Fast, { Size = UDim2.fromOffset(10, 10) })
            end
        end))
    end

    local function addSelector(cardCtx, label, options, defaultVal, callback)
        local idx = 1
        for i, v in ipairs(options) do
            if v == defaultVal then idx = i; break end
        end

        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, 48)
        wrap.BackgroundTransparency = 1
        wrap.Parent = cardCtx.Body
        registerSearch(cardCtx, wrap, label)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, 0, 0, 15)
        txt.BackgroundTransparency = 1
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 11
        txt.TextColor3 = Config.Colors.Muted
        txt.Text = label
        txt.Parent = wrap

        local box = Instance.new("TextButton")
        box.Size = UDim2.new(1, 0, 0, 28)
        box.Position = UDim2.fromOffset(0, 18)
        box.BackgroundColor3 = Config.Colors.Panel
        box.AutoButtonColor = false
        box.Text = ""
        box.Parent = wrap
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)
        local pStroke = Instance.new("UIStroke", box)
        pStroke.Color = Config.Colors.Border
        pStroke.Thickness = 1

        local valLbl = Instance.new("TextLabel")
        valLbl.Size = UDim2.new(1, -26, 1, 0)
        valLbl.Position = UDim2.fromOffset(10, 0)
        valLbl.BackgroundTransparency = 1
        valLbl.TextXAlignment = Enum.TextXAlignment.Left
        valLbl.Font = Enum.Font.GothamBold
        valLbl.TextSize = 11
        valLbl.TextColor3 = Config.Colors.White
        valLbl.Text = tostring(options[idx])
        valLbl.Parent = box

        local chev = Instance.new("TextLabel")
        chev.Size = UDim2.fromOffset(18, 28)
        chev.Position = UDim2.new(1, -22, 0, 0)
        chev.BackgroundTransparency = 1
        chev.Font = Enum.Font.GothamBold
        chev.TextSize = 11
        chev.TextColor3 = Config.Colors.Muted
        chev.Text = "⌄"
        chev.Parent = box

        onThemeChanged(function()
            box.BackgroundColor3 = Config.Colors.Panel
            pStroke.Color = Config.Colors.Border
        end)

        box.MouseEnter:Connect(function() tween(pStroke, TI_Fast, { Color = Config.Colors.Accent }) end)
        box.MouseLeave:Connect(function() tween(pStroke, TI_Fast, { Color = Config.Colors.Border }) end)
        box.MouseButton1Click:Connect(function()
            idx = (idx % #options) + 1
            local chosen = options[idx]
            valLbl.Text = tostring(chosen)
            callback(chosen)
        end)
    end

    local function addButton(cardCtx, label, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 30)
        btn.BackgroundColor3 = Config.Colors.Panel
        btn.AutoButtonColor = false
        btn.TextColor3 = Config.Colors.White
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.Text = label
        btn.Parent = cardCtx.Body
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
        local bStroke = Instance.new("UIStroke", btn)
        bStroke.Color = Config.Colors.Border
        bStroke.Thickness = 1
        registerSearch(cardCtx, btn, label)

        onThemeChanged(function()
            btn.BackgroundColor3 = Config.Colors.Panel
            bStroke.Color = Config.Colors.Border
        end)

        btn.MouseEnter:Connect(function()
            tween(btn, TI_Fast, { BackgroundColor3 = Config.Colors.CardHover })
            tween(bStroke, TI_Fast, { Color = Config.Colors.Accent })
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, TI_Fast, { BackgroundColor3 = Config.Colors.Panel })
            tween(bStroke, TI_Fast, { Color = Config.Colors.Border })
        end)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    local function applyMenuTheme(themeName)
        local t = MenuThemes[themeName]
        if not t then return end
        Config.Menu.Theme = themeName
        Config.Colors.Bg = t.Bg
        Config.Colors.Panel = t.Panel
        Config.Colors.Card = t.Card
        Config.Colors.Border = t.Border
        Config.Colors.Accent = t.Accent
        Config.Colors.Muted = t.Muted
        if FovCircle then FovCircle.Color = t.Accent end
        for _, fn in ipairs(ThemeCallbacks) do fn() end
    end

    -- Tabs (Photo-1 Vector Icons + Order)
    local espTab = createTab("Visuals", "eye", "Skeleton ESP, HP & StreamSpoof")
    local aimTab = createTab("Aimbot", "crosshair", "Precision & Legit Targeting")
    local silentTab = createTab("Silent Aim", "rings", "Every Shot Redirects to Head")
    local rageTab = createTab("Ragebot", "bolt", "Auto Combat & Weapon Mods")
    local aaTab = createTab("Anti-Aim", "shield", "Desync, Spin & Survivability")
    local tpTab = createTab("TP Menu", "pin", "Waypoints & Teleport Binds")
    local worldTab = createTab("World", "sun", "Skybox, Saturation & Lighting")
    local moveTab = createTab("Movement", "motion", "Speed, Fly, Spider & Vehicle")
    local settingsTab = createTab("Settings", "gear", "Theme, Layout, HUD & Binds")

    -- Populate Top-Center Dock HUD (1-in-1 with Photo 2)
    do
        local function addDockSlot(isLogo, iconKind, onClick, isInitiallyActive)
            local slot = Instance.new("TextButton")
            slot.Size = UDim2.fromOffset(30, 30)
            slot.BackgroundColor3 = isLogo and Config.Colors.Card or Color3.fromRGB(26, 26, 32)
            slot.BackgroundTransparency = isLogo and 0 or 1
            slot.AutoButtonColor = false
            slot.Text = ""
            slot.Parent = dock
            Instance.new("UICorner", slot).CornerRadius = UDim.new(0, 8)

            local bar = Instance.new("Frame")
            bar.Size = UDim2.fromOffset(12, 2)
            bar.Position = UDim2.new(0.5, -6, 1, 2)
            bar.BackgroundColor3 = Config.Colors.Accent
            bar.BorderSizePixel = 0
            bar.Visible = isInitiallyActive == true
            bar.Parent = slot
            Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

            if isLogo then
                if logoAsset then
                    local img = Instance.new("ImageLabel")
                    img.Size = UDim2.fromOffset(20, 20)
                    img.AnchorPoint = Vector2.new(0.5, 0.5)
                    img.Position = UDim2.fromScale(0.5, 0.5)
                    img.BackgroundTransparency = 1
                    img.Image = logoAsset
                    img.ScaleType = Enum.ScaleType.Fit
                    img.Parent = slot
                else
                    local lbl = Instance.new("TextLabel")
                    lbl.Size = UDim2.fromScale(1, 1)
                    lbl.BackgroundTransparency = 1
                    lbl.Font = Enum.Font.GothamBlack
                    lbl.TextSize = 10
                    lbl.TextColor3 = Config.Colors.White
                    lbl.Text = "HVH"
                    lbl.Parent = slot
                end
                dockLogoBar = bar
                onThemeChanged(function()
                    slot.BackgroundColor3 = Config.Colors.Card
                    bar.BackgroundColor3 = Config.Colors.Accent
                end)
            else
                local vec = buildVectorIcon(slot, iconKind, Config.Colors.Muted)
                slot.MouseEnter:Connect(function()
                    tween(slot, TI_Fast, { BackgroundTransparency = 0.25 })
                    vec.SetColor(Config.Colors.White)
                end)
                slot.MouseLeave:Connect(function()
                    tween(slot, TI_Fast, { BackgroundTransparency = 1 })
                    vec.SetColor(bar.Visible and Config.Colors.Accent or Config.Colors.Muted)
                end)
                onThemeChanged(function()
                    bar.BackgroundColor3 = Config.Colors.Accent
                    vec.SetColor(bar.Visible and Config.Colors.Accent or Config.Colors.Muted)
                end)
            end

            slot.MouseButton1Click:Connect(function()
                onClick(bar)
            end)
            return slot, bar
        end

        local function jumpToTab(tabObj)
            if not MenuVisible then toggleMenu(true) end
            selectTab(tabObj)
        end

        addDockSlot(true, nil, function() toggleMenu() end, true)
        addDockSlot(false, "motion", function() jumpToTab(moveTab) end)
        addDockSlot(false, "eye", function() jumpToTab(espTab) end)
        addDockSlot(false, "keybinds", function(bar)
            Config.HUD.KeybindsWidget = not Config.HUD.KeybindsWidget
            kbHud.Visible = Config.HUD.KeybindsWidget and not Config.StreamSpoof.Enabled
            bar.Visible = Config.HUD.KeybindsWidget
        end, Config.HUD.KeybindsWidget)
        addDockSlot(false, "pin", function() jumpToTab(tpTab) end)
        addDockSlot(false, "palette", function() jumpToTab(worldTab) end)
        addDockSlot(false, "gear", function() jumpToTab(settingsTab) end)
    end

    -- Default selected tab = Aimbot
    activeTab = aimTab
    setHeaderIcon(aimTab.Icon)
    pageTitleLbl.Text = aimTab.Name
    pageSubLbl.Text = aimTab.Sub
    aimTab.Page.Visible = true
    aimTab.Btn.BackgroundTransparency = 0
    aimTab.Stroke.Transparency = 0
    aimTab.Bar.BackgroundTransparency = 0
    aimTab.IconBox.BackgroundColor3 = Config.Colors.Card
    aimTab.IconStroke.Color = Config.Colors.Accent
    aimTab.Vec.SetColor(Config.Colors.Accent)
    aimTab.Lbl.TextColor3 = Config.Colors.White

    -- Aimbot Tab (2-Column Cards)
    do
        local aimCard = addCard(aimTab, "Left", "Aimbot", "crosshair")
        addToggle(aimCard, "Enabled", false, function(v)
            Config.Aim.Enabled = v
            notify(v and "Aimbot ON" or "Aimbot OFF", "", v and Config.Colors.Success or Config.Colors.Enemy)
        end, "AimEnabled")
        addSection(aimCard, "Targeting")
        addSelector(aimCard, "Target part", { "Head", "Body" }, Config.Aim.TargetPart, function(v)
            Config.Aim.TargetPart = v
        end)
        addToggle(aimCard, "HVH Hard Lock", true, function(v) Config.Aim.HardLock = v end)
        addToggle(aimCard, "Ignore FOV (360)", false, function(v) Config.Aim.IgnoreFOV = v end)
        addToggle(aimCard, "Hold RMB to Aim", true, function(v) Config.Aim.RequireRMB = v end)
        addToggle(aimCard, "Wall Check", true, function(v) Config.Aim.WallCheck = v end)
        addToggle(aimCard, "Team Check", true, function(v) Config.Aim.TeamCheck = v end)

        local tuneCard = addCard(aimTab, "Right", "Aim Tuning", "crosshair")
        addSlider(tuneCard, "FOV Radius", 40, 600, Config.Aim.FOV, 0, function(v) Config.Aim.FOV = v end, " px")
        addSlider(tuneCard, "Smoothness", 0.05, 1.0, Config.Aim.Smoothness, 2, function(v) Config.Aim.Smoothness = v end)
        addSlider(tuneCard, "Velocity Prediction", 0.00, 0.25, Config.Aim.Prediction, 2, function(v) Config.Aim.Prediction = v end, " s")
    end

    -- Silent Aim Tab (2-Column Cards)
    do
        local silentCard = addCard(silentTab, "Left", "Silent Aim", "rings")
        addToggle(silentCard, "Enabled", Config.SilentAim.Enabled, function(v)
            Config.SilentAim.Enabled = v
            notify(v and "Silent Aim ON" or "Silent Aim OFF", "", v and Config.Colors.Success or Config.Colors.Enemy)
        end, "SilentAimEnabled")
        addSection(silentCard, "Headshot Redirect (Rage)")
        addToggle(silentCard, "Always Head", Config.SilentAim.AlwaysHead, function(v) Config.SilentAim.AlwaysHead = v end)
        addToggle(silentCard, "Ignore FOV (360)", Config.SilentAim.IgnoreFOV, function(v) Config.SilentAim.IgnoreFOV = v end)
        addToggle(silentCard, "Wall Check", Config.SilentAim.WallCheck, function(v) Config.SilentAim.WallCheck = v end)
        addToggle(silentCard, "Team Check", Config.SilentAim.TeamCheck, function(v) Config.SilentAim.TeamCheck = v end)
        addToggle(silentCard, "Show FOV Circle", Config.SilentAim.ShowFOV, function(v) Config.SilentAim.ShowFOV = v end)

        local sTuneCard = addCard(silentTab, "Right", "Silent Tuning", "rings")
        addSlider(sTuneCard, "FOV Radius", 40, 600, Config.SilentAim.FOV, 0, function(v) Config.SilentAim.FOV = v end, " px")
        addSlider(sTuneCard, "Hit Chance", 10, 100, Config.SilentAim.HitChance, 0, function(v) Config.SilentAim.HitChance = math.floor(v + 0.5) end, "%")
        addSlider(sTuneCard, "Velocity Prediction", 0.00, 0.25, Config.SilentAim.Prediction, 2, function(v) Config.SilentAim.Prediction = v end, " s")
    end

    -- Ragebot Tab (2-Column Cards)
    do
        local combatCard = addCard(rageTab, "Left", "Auto Combat", "bolt")
        local hookBanner = Instance.new("TextLabel")
        hookBanner.Size = UDim2.new(1, 0, 0, 18)
        hookBanner.BackgroundTransparency = 1
        hookBanner.TextXAlignment = Enum.TextXAlignment.Left
        hookBanner.Font = Enum.Font.GothamBold
        hookBanner.TextSize = 10
        hookBanner.TextColor3 = WallshotHookActive and Config.Colors.Success or Config.Colors.Enemy
        hookBanner.Text = string.format(
            "HOOKS  •  NC:%s  IDX:%s  NIDX:%s  RC:%s",
            HookStatus.Namecall and "OK" or "NO",
            HookStatus.Index and "OK" or "NO",
            HookStatus.NewIndex and "OK" or "NO",
            HookStatus.RaycastFn and "OK" or "NO"
        )
        hookBanner.Parent = combatCard.Body

        addToggle(combatCard, "Ragebot (Auto-Shoot)", false, function(v)
            Config.Ragebot.Enabled = v
            notify(v and "Ragebot ON" or "Ragebot OFF", "", v and Config.Colors.Success or Config.Colors.Enemy)
        end, "RagebotEnabled")
        addToggle(combatCard, "Wallshot" .. (WallshotHookActive and "" or " [LOS]"), false, function(v)
            Config.Wallshot.Enabled = v
        end, "WallshotEnabled")
        addToggle(combatCard, "Triggerbot", false, function(v) Config.Triggerbot.Enabled = v end, "TriggerbotEnabled")
        addToggle(combatCard, "Triggerbot Head Only", false, function(v) Config.Triggerbot.HeadOnly = v end)
        addSection(combatCard, "Checks")
        addToggle(combatCard, "Rage Wall Check", false, function(v) Config.Ragebot.WallCheck = v end)
        addToggle(combatCard, "Rage Team Check", true, function(v) Config.Ragebot.TeamCheck = v end)
        addToggle(combatCard, "Auto Equip Weapon", false, function(v) Config.Ragebot.AutoEquip = v end)

        local weaponCard = addCard(rageTab, "Right", "Weapon Mods", "bolt")
        addToggle(weaponCard, "Fast Fire", false, function(v)
            Config.Weapon.FastFire = v
            if not v then restoreToolStats() end
        end, "FastFireEnabled")
        addToggle(weaponCard, "Multi-Shot", false, function(v) Config.Weapon.MultiShot = v end, "MultiShotEnabled")
        addSlider(weaponCard, "Bullets Per Shot", 1, 10, Config.Weapon.BulletsPerShot, 0, function(v) Config.Weapon.BulletsPerShot = math.floor(v + 0.5) end)
        addToggle(weaponCard, "Tool Damage Boost", false, function(v)
            Config.Weapon.DamageBoost = v
            if not v then restoreToolStats() end
        end, "DamageBoostEnabled")
        addToggle(weaponCard, "Remote Multi-Hit", false, function(v) Config.Weapon.RemoteMultiHit = v end, "RemoteMultiHitEnabled")
        addSlider(weaponCard, "Damage Multiplier", 1, 10, Config.Weapon.DamageMult, 0, function(v) Config.Weapon.DamageMult = math.floor(v + 0.5) end, "x")
        addToggle(weaponCard, "Log Combat Remotes", false, function(v) Config.Weapon.LogRemotes = v end)

        local timingCard = addCard(rageTab, "Right", "Timings & Range", "crosshair")
        addSlider(timingCard, "Rage Max Distance", 50, 2000, Config.Ragebot.MaxDistance, 0, function(v) Config.Ragebot.MaxDistance = v end, " m")
        addSlider(timingCard, "Rage Fire Delay", 0.00, 0.50, Config.Ragebot.FireDelay, 2, function(v) Config.Ragebot.FireDelay = v end, " s")
        addSlider(timingCard, "Trigger Delay", 0.00, 0.30, Config.Triggerbot.Delay, 2, function(v) Config.Triggerbot.Delay = v end, " s")
        addSlider(timingCard, "Rage Prediction", 0.00, 0.25, Config.Ragebot.Prediction, 2, function(v) Config.Ragebot.Prediction = v end, " s")
    end

    -- Anti-Aim Tab (2-Column Cards)
    do
        local survCard = addCard(aaTab, "Left", "Survivability", "shield")
        addToggle(survCard, "God Mode", false, function(v)
            Config.Player.GodMode = v
            if not v then restoreGodMode() end
        end, "GodModeEnabled")
        addToggle(survCard, "Delete Humanoid", false, function(v)
            Config.Player.DeleteHumanoid = v
            if not v then restoreDeletedHumanoid() end
        end, "DeleteHumanoidEnabled")
        addToggle(survCard, "Invisible", false, function(v)
            Config.Player.Invisible = v
            if not v then restoreInvisible() end
        end, "InvisibleEnabled")
        addSelector(survCard, "Invisible Mode", { "Underground", "Desync" }, Config.Player.InvisibleMode, function(v)
            Config.Player.InvisibleMode = v
        end)
        addToggle(survCard, "AC Property Spoof", true, function(v) Config.Player.AntiCheatSpoof = v end)

        local spinCard = addCard(aaTab, "Right", "Spin & Anti-Aim", "shield")
        addToggle(spinCard, "Spin / Anti-Aim", false, function(v)
            Config.AntiAim.Enabled = v
            if not v then restoreAntiAim() end
        end, "AntiAimEnabled")
        addSelector(spinCard, "Mode", { "Spin", "Cut Head", "Spin + Cut" }, Config.AntiAim.Mode, function(v)
            Config.AntiAim.Mode = v
        end)
        addToggle(spinCard, "Head Spin (Neck)", true, function(v) Config.AntiAim.HeadSpin = v end)
        addSlider(spinCard, "Spin Speed", 180, 3600, Config.AntiAim.SpinSpeed, 0, function(v) Config.AntiAim.SpinSpeed = v end, "°/s")
    end

    -- TP Menu Tab (2-Column Cards, per-point keybinds)
    do
        local createCard = addCard(tpTab, "Left", "Create Waypoint", "pin")
        local statusLbl = Instance.new("TextLabel")
        statusLbl.Size = UDim2.new(1, 0, 0, 16)
        statusLbl.BackgroundTransparency = 1
        statusLbl.TextXAlignment = Enum.TextXAlignment.Left
        statusLbl.Font = Enum.Font.GothamBold
        statusLbl.TextSize = 10
        statusLbl.TextColor3 = Config.Colors.Muted
        statusLbl.Text = string.format("Saved: 0 / %d", Config.Teleport.MaxPoints)
        statusLbl.Parent = createCard.Body

        local function makeInputBox(parent, placeholder, size)
            local box = Instance.new("TextBox")
            box.Size = size
            box.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
            box.TextColor3 = Config.Colors.White
            box.PlaceholderColor3 = Config.Colors.Muted
            box.PlaceholderText = placeholder
            box.ClearTextOnFocus = false
            box.Font = Enum.Font.GothamBold
            box.TextSize = 11
            box.Text = ""
            box.Parent = parent
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            local s = Instance.new("UIStroke", box)
            s.Color = Color3.fromRGB(42, 42, 52)
            s.Thickness = 1
            return box
        end

        local nameBox = makeInputBox(createCard.Body, "Point name (e.g. Base)", UDim2.new(1, 0, 0, 28))

        local xyzRow = Instance.new("Frame")
        xyzRow.Size = UDim2.new(1, 0, 0, 28)
        xyzRow.BackgroundTransparency = 1
        xyzRow.Parent = createCard.Body
        local xBox = makeInputBox(xyzRow, "X", UDim2.new(0.32, 0, 1, 0))
        local yBox = makeInputBox(xyzRow, "Y", UDim2.new(0.32, 0, 1, 0))
        yBox.Position = UDim2.new(0.34, 0, 0, 0)
        local zBox = makeInputBox(xyzRow, "Z", UDim2.new(0.32, 0, 1, 0))
        zBox.Position = UDim2.new(0.68, 0, 0, 0)

        local function makeSmallBtn(parent, text, pos, size, color)
            local b = Instance.new("TextButton")
            b.Position = pos
            b.Size = size
            b.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
            b.AutoButtonColor = false
            b.TextColor3 = color or Config.Colors.White
            b.Font = Enum.Font.GothamBold
            b.TextSize = 10
            b.Text = text
            b.Parent = parent
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            local st = Instance.new("UIStroke", b)
            st.Color = Color3.fromRGB(46, 46, 56)
            st.Thickness = 1
            b.MouseEnter:Connect(function() tween(b, TI_Fast, { BackgroundColor3 = Config.Colors.CardHover }) end)
            b.MouseLeave:Connect(function() tween(b, TI_Fast, { BackgroundColor3 = Color3.fromRGB(24, 24, 30) }) end)
            return b
        end

        local btnRow = Instance.new("Frame")
        btnRow.Size = UDim2.new(1, 0, 0, 28)
        btnRow.BackgroundTransparency = 1
        btnRow.Parent = createCard.Body
        local getPosBtn = makeSmallBtn(btnRow, "Current Pos", UDim2.fromOffset(0, 0), UDim2.new(0.32, 0, 1, 0), Config.Colors.Text)
        local tpNowBtn = makeSmallBtn(btnRow, "TP Coords", UDim2.new(0.34, 0, 0, 0), UDim2.new(0.32, 0, 1, 0), Config.Colors.White)
        local saveBtn = makeSmallBtn(btnRow, "Save Point", UDim2.new(0.68, 0, 0, 0), UDim2.new(0.32, 0, 1, 0), Config.Colors.Success)

        local listCard = addCard(tpTab, "Right", "Saved Points & Binds", "keybinds")
        local listHolder = Instance.new("Frame")
        listHolder.Size = UDim2.new(1, 0, 0, 0)
        listHolder.AutomaticSize = Enum.AutomaticSize.Y
        listHolder.BackgroundTransparency = 1
        listHolder.Parent = listCard.Body
        Instance.new("UIListLayout", listHolder).Padding = UDim.new(0, 6)

        local function setStatus(msg, col)
            statusLbl.Text = string.format("Saved: %d / %d  •  %s", #Config.Teleport.Points, Config.Teleport.MaxPoints, msg)
            statusLbl.TextColor3 = col or Config.Colors.Muted
        end

        local function parseCoords()
            local x, y, z = tonumber(xBox.Text), tonumber(yBox.Text), tonumber(zBox.Text)
            if not x or not y or not z then return nil end
            return Vector3.new(x, y, z)
        end

        local function renderPoints()
            for _, child in ipairs(listHolder:GetChildren()) do
                if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
            end
            if #Config.Teleport.Points == 0 then
                local empty = Instance.new("TextLabel")
                empty.Size = UDim2.new(1, 0, 0, 24)
                empty.BackgroundTransparency = 1
                empty.Font = Enum.Font.GothamBold
                empty.TextSize = 11
                empty.TextColor3 = Config.Colors.Muted
                empty.Text = "No saved points yet"
                empty.Parent = listHolder
                return
            end
            for idx, pt in ipairs(Config.Teleport.Points) do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 38)
                row.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
                row.Parent = listHolder
                Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
                local rStroke = Instance.new("UIStroke", row)
                rStroke.Color = Color3.fromRGB(40, 40, 50)
                rStroke.Thickness = 1

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -124, 1, 0)
                lbl.Position = UDim2.fromOffset(8, 0)
                lbl.BackgroundTransparency = 1
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Font = Enum.Font.GothamBold
                lbl.TextSize = 10
                lbl.TextColor3 = Config.Colors.White
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                lbl.Text = string.format("%d. %s (%.0f,%.0f,%.0f)", idx, pt.Name, pt.Pos.X, pt.Pos.Y, pt.Pos.Z)
                lbl.Parent = row

                local bindBtn = makeSmallBtn(row, formatBind(pt.Bind), UDim2.new(1, -118, 0.5, -11), UDim2.fromOffset(44, 22), pt.Bind and Config.Colors.White or Config.Colors.Muted)
                local tpBtn = makeSmallBtn(row, "TP", UDim2.new(1, -70, 0.5, -11), UDim2.fromOffset(34, 22), Config.Colors.White)
                local delBtn = makeSmallBtn(row, "×", UDim2.new(1, -32, 0.5, -11), UDim2.fromOffset(24, 22), Config.Colors.Enemy)

                bindBtn.MouseButton1Click:Connect(function()
                    captureBind(bindBtn, function(newBind)
                        pt.Bind = newBind
                        setStatus(newBind and ("Bind " .. pt.Name .. " -> " .. formatBind(newBind)) or ("Cleared bind"), Config.Colors.White)
                    end)
                end)

                tpBtn.MouseButton1Click:Connect(function()
                    local ok, msg = teleportToPosition(pt.Pos)
                    setStatus(ok and ("TP -> " .. pt.Name) or msg, ok and Config.Colors.Success or Config.Colors.Enemy)
                    notify(ok and ("TP -> " .. pt.Name) or msg, "", ok and Config.Colors.Success or Config.Colors.Enemy)
                end)

                delBtn.MouseButton1Click:Connect(function()
                    table.remove(Config.Teleport.Points, idx)
                    renderPoints()
                    setStatus("Removed " .. pt.Name, Config.Colors.Muted)
                end)
            end
        end

        getPosBtn.MouseButton1Click:Connect(function()
            local _, hrp = getCharParts(LocalPlayer)
            if not hrp then setStatus("No character", Config.Colors.Enemy); return end
            local p = hrp.Position
            xBox.Text = string.format("%.1f", p.X)
            yBox.Text = string.format("%.1f", p.Y)
            zBox.Text = string.format("%.1f", p.Z)
            setStatus("Filled current pos", Config.Colors.White)
        end)

        tpNowBtn.MouseButton1Click:Connect(function()
            local pos = parseCoords()
            if not pos then setStatus("Invalid X / Y / Z", Config.Colors.Enemy); return end
            local ok, msg = teleportToPosition(pos)
            setStatus(msg, ok and Config.Colors.Success or Config.Colors.Enemy)
        end)

        saveBtn.MouseButton1Click:Connect(function()
            if #Config.Teleport.Points >= Config.Teleport.MaxPoints then
                setStatus("Max " .. Config.Teleport.MaxPoints .. " points", Config.Colors.Enemy); return
            end
            local pos = parseCoords()
            if not pos then setStatus("Enter valid X / Y / Z", Config.Colors.Enemy); return end
            local ptName = nameBox.Text:match("^%s*(.-)%s*$")
            if ptName == "" then ptName = "Point " .. tostring(#Config.Teleport.Points + 1) end
            table.insert(Config.Teleport.Points, { Name = ptName, Pos = pos, Bind = nil })
            nameBox.Text = ""
            renderPoints()
            setStatus("Saved " .. ptName, Config.Colors.Success)
            notify("Saved " .. ptName, "", Config.Colors.Success)
        end)

        renderPoints()
    end

    -- Visuals Tab (2-Column Cards)
    do
        local espCard = addCard(espTab, "Left", "Player ESP", "eye")
        addToggle(espCard, "Enabled", false, function(v)
            Config.Visuals.ESP = v
            notify(v and "ESP ON" or "ESP OFF", "", v and Config.Colors.Success or Config.Colors.Enemy)
        end, "ESPEnabled")
        addSection(espCard, "Display")
        addToggle(espCard, "Skeleton (White)", true, function(v) Config.Visuals.Skeleton = v end)
        addToggle(espCard, "Health Bar (Right)", true, function(v) Config.Visuals.HealthBar = v end)
        addSelector(espCard, "Box Style", { "Off", "Corner", "Full" }, Config.Visuals.BoxType, function(v) Config.Visuals.BoxType = v end)
        addToggle(espCard, "Name Tag", false, function(v) Config.Visuals.ShowName = v end)
        addToggle(espCard, "Distance & HP", false, function(v) Config.Visuals.ShowDistance = v end)
        addToggle(espCard, "Equipped Weapon", false, function(v) Config.Visuals.ShowWeapon = v end)
        addToggle(espCard, "Tracers", false, function(v) Config.Visuals.Tracers = v end)
        addToggle(espCard, "Chams (Highlight)", false, function(v) Config.Visuals.Chams = v end)
        addToggle(espCard, "Team Check", true, function(v) Config.Visuals.TeamCheck = v end)
        addSlider(espCard, "Max Distance", 100, 3000, Config.Visuals.MaxDistance, 0, function(v) Config.Visuals.MaxDistance = v end, " m")

        local hudCard = addCard(espTab, "Right", "Overlay & StreamSpoof", "keybinds")
        addToggle(hudCard, "Show FOV Circle", true, function(v) Config.Visuals.ShowFOV = v end)
        addToggle(hudCard, "Watermark", Config.Visuals.Watermark, function(v)
            Config.Visuals.Watermark = v
            wm.Visible = v and not Config.StreamSpoof.Enabled
        end)
        addSection(hudCard, "Recording Privacy")
        addToggle(hudCard, "StreamSpoof", false, function(v)
            ApplyStreamSpoofFn(v)
        end, "StreamSpoofEnabled")
    end

    -- World Tab (2-Column Cards)
    do
        local skyCard = addCard(worldTab, "Left", "Skybox & Time", "sun")
        addToggle(skyCard, "World Visuals", false, function(v)
            Config.World.Enabled = v
            applyWorldSettings()
        end, "WorldEnabled")
        addSelector(skyCard, "Skybox / Theme", { "Original", "Midnight", "Nebula", "Sunset", "Crimson", "Void" }, Config.World.Preset, function(v)
            Config.World.Preset = v
            if Config.World.Enabled then applyWorldSettings() end
        end)

        local idRow = Instance.new("Frame")
        idRow.Size = UDim2.new(1, 0, 0, 28)
        idRow.BackgroundTransparency = 1
        idRow.Parent = skyCard.Body

        local idBox = Instance.new("TextBox")
        idBox.Size = UDim2.new(1, -74, 1, 0)
        idBox.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
        idBox.TextColor3 = Config.Colors.White
        idBox.PlaceholderColor3 = Config.Colors.Muted
        idBox.PlaceholderText = "Custom Skybox ID"
        idBox.ClearTextOnFocus = false
        idBox.Font = Enum.Font.GothamBold
        idBox.TextSize = 11
        idBox.Text = ""
        idBox.Parent = idRow
        Instance.new("UICorner", idBox).CornerRadius = UDim.new(0, 6)
        local ibStroke = Instance.new("UIStroke", idBox)
        ibStroke.Color = Color3.fromRGB(42, 42, 52)
        ibStroke.Thickness = 1

        local applyBtn = Instance.new("TextButton")
        applyBtn.Size = UDim2.fromOffset(68, 28)
        applyBtn.Position = UDim2.new(1, -68, 0, 0)
        applyBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
        applyBtn.AutoButtonColor = false
        applyBtn.TextColor3 = Config.Colors.White
        applyBtn.Font = Enum.Font.GothamBold
        applyBtn.TextSize = 10
        applyBtn.Text = "Apply ID"
        applyBtn.Parent = idRow
        Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0, 6)
        local abStroke = Instance.new("UIStroke", applyBtn)
        abStroke.Color = Color3.fromRGB(46, 46, 56)
        abStroke.Thickness = 1
        applyBtn.MouseButton1Click:Connect(function()
            Config.World.CustomSkyboxId = idBox.Text
            if Config.World.Enabled then
                applyWorldSettings()
                notify("Skybox ID Applied", "", Config.Colors.Success)
            else
                notify("Enable World Visuals first", "", Config.Colors.Warning)
            end
        end)

        addToggle(skyCard, "Override Time", false, function(v)
            Config.World.OverrideTime = v
            if Config.World.Enabled then applyWorldSettings() end
        end)
        addSlider(skyCard, "Clock Time", 0, 24, Config.World.ClockTime, 1, function(v)
            Config.World.ClockTime = v
            if Config.World.Enabled and Config.World.OverrideTime then applyWorldSettings() end
        end, " h")

        local colorCard = addCard(worldTab, "Right", "Color & Saturation", "palette")
        addSlider(colorCard, "Saturation (Насыщенность)", -1.0, 2.0, Config.World.Saturation, 2, function(v)
            Config.World.Saturation = v
            if Config.World.Enabled then applyWorldSettings() end
        end)
        addSlider(colorCard, "Brightness", -0.5, 1.0, Config.World.Brightness, 2, function(v)
            Config.World.Brightness = v
            if Config.World.Enabled then applyWorldSettings() end
        end)
        addSlider(colorCard, "Contrast", -0.5, 1.5, Config.World.Contrast, 2, function(v)
            Config.World.Contrast = v
            if Config.World.Enabled then applyWorldSettings() end
        end)
        addSelector(colorCard, "Color Tint", { "None", "Cool Blue", "Violet", "Warm Gold", "Crimson", "Mint" }, Config.World.Tint, function(v)
            Config.World.Tint = v
            if Config.World.Enabled then applyWorldSettings() end
        end)
        addSection(colorCard, "Lighting FX")
        addToggle(colorCard, "Fullbright", false, function(v)
            Config.World.Fullbright = v
            if Config.World.Enabled then applyWorldSettings() end
        end)
        addToggle(colorCard, "No Fog", false, function(v)
            Config.World.NoFog = v
            if Config.World.Enabled then applyWorldSettings() end
        end)
        addToggle(colorCard, "Bloom Glow", false, function(v)
            Config.World.BloomEnabled = v
            if Config.World.Enabled then applyWorldSettings() end
        end)
        addSlider(colorCard, "Bloom Intensity", 0.0, 2.5, Config.World.BloomIntensity, 2, function(v)
            Config.World.BloomIntensity = v
            if Config.World.Enabled and Config.World.BloomEnabled then applyWorldSettings() end
        end)
    end

    -- Movement Tab (2-Column Cards)
    do
        local locoCard = addCard(moveTab, "Left", "Locomotion", "motion")
        addToggle(locoCard, "Speedhack", false, function(v) Config.Movement.SpeedEnabled = v end, "SpeedEnabled")
        addSlider(locoCard, "WalkSpeed", 16, 200, Config.Movement.WalkSpeed, 0, function(v) Config.Movement.WalkSpeed = v end)
        addToggle(locoCard, "Fly (WASD + Ctrl)", false, function(v)
            Config.Movement.FlyEnabled = v
            if v then setupFly() else clearFly() end
        end, "FlyEnabled")
        addSlider(locoCard, "Fly Speed", 15, 200, Config.Movement.FlySpeed, 0, function(v) Config.Movement.FlySpeed = v end)
        addToggle(locoCard, "Spider (Wall Climb)", false, function(v) Config.Movement.SpiderEnabled = v end, "SpiderEnabled")
        addSlider(locoCard, "Spider Speed", 15, 120, Config.Movement.SpiderSpeed, 0, function(v) Config.Movement.SpiderSpeed = v end)

        local vehCard = addCard(moveTab, "Right", "Vehicle", "motion")
        addToggle(vehCard, "SpeedCar (W/S)", false, function(v) Config.Movement.SpeedCarEnabled = v end, "SpeedCarEnabled")
        addSlider(vehCard, "Car Speed", 30, 300, Config.Movement.CarSpeed, 0, function(v) Config.Movement.CarSpeed = v end)
    end

    -- Settings Tab (2-Column Cards: Menu Theme, Scale, Opacity, Keybind, HUD, Reset, Unload)
    local doUnloadFn
    do
        local themeCard = addCard(settingsTab, "Left", "Menu & Theme", "palette")
        addSelector(themeCard, "Theme Preset", { "Obsidian (B&W)", "Carbon Mono", "Midnight Slate", "Crimson Dark", "Emerald Dark" }, Config.Menu.Theme, function(v)
            applyMenuTheme(v)
            notify("Theme", v, Config.Colors.Accent)
        end)
        addSlider(themeCard, "UI Scale", 0.80, 1.20, Config.Menu.Scale, 2, function(v)
            Config.Menu.Scale = v
            if MenuVisible then mainScale.Scale = v end
        end, "x")
        addSlider(themeCard, "Window Opacity", 0.00, 0.30, Config.Menu.Opacity, 2, function(v)
            Config.Menu.Opacity = v
            if MenuVisible then main.BackgroundTransparency = v end
        end)

        -- Menu Toggle Key Rebind Row
        local keyRow = Instance.new("Frame")
        keyRow.Size = UDim2.new(1, 0, 0, 28)
        keyRow.BackgroundTransparency = 1
        keyRow.Parent = themeCard.Body
        registerSearch(themeCard, keyRow, "Menu Toggle Key")

        local keyLbl = Instance.new("TextLabel")
        keyLbl.Size = UDim2.new(1, -92, 1, 0)
        keyLbl.BackgroundTransparency = 1
        keyLbl.TextXAlignment = Enum.TextXAlignment.Left
        keyLbl.Font = Enum.Font.GothamBold
        keyLbl.TextSize = 12
        keyLbl.TextColor3 = Config.Colors.Text
        keyLbl.Text = "Menu Toggle Key"
        keyLbl.Parent = keyRow

        local menuKeyBtn = Instance.new("TextButton")
        menuKeyBtn.Size = UDim2.fromOffset(82, 22)
        menuKeyBtn.Position = UDim2.new(1, -82, 0.5, -11)
        menuKeyBtn.BackgroundColor3 = Config.Colors.Panel
        menuKeyBtn.AutoButtonColor = false
        menuKeyBtn.TextColor3 = Config.Colors.White
        menuKeyBtn.Font = Enum.Font.GothamBold
        menuKeyBtn.TextSize = 10
        menuKeyBtn.Text = Config.ToggleKey.Name
        menuKeyBtn.Parent = keyRow
        Instance.new("UICorner", menuKeyBtn).CornerRadius = UDim.new(0, 6)
        local mkStroke = Instance.new("UIStroke", menuKeyBtn)
        mkStroke.Color = Config.Colors.Border
        mkStroke.Thickness = 1
        onThemeChanged(function()
            menuKeyBtn.BackgroundColor3 = Config.Colors.Panel
            mkStroke.Color = Config.Colors.Border
        end)
        menuKeyBtn.MouseButton1Click:Connect(function()
            if IsBinding then return end
            IsBinding = true
            menuKeyBtn.Text = "..."
            local conn
            task.defer(function()
                conn = UserInputService.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode ~= Enum.KeyCode.Unknown then
                        conn:Disconnect()
                        if inp.KeyCode ~= Enum.KeyCode.Escape then
                            Config.ToggleKey = inp.KeyCode
                            openBtn.Text = "RECODE  •  " .. Config.ToggleKey.Name
                        end
                        menuKeyBtn.Text = Config.ToggleKey.Name
                        task.defer(function() IsBinding = false end)
                    end
                end)
                track(conn)
            end)
        end)

        addSection(themeCard, "Privacy")
        addToggle(themeCard, "StreamSpoof", false, function(v)
            ApplyStreamSpoofFn(v)
        end, "StreamSpoofEnabled")

        local hudSetCard = addCard(settingsTab, "Right", "HUD & Layout", "gear")
        addToggle(hudSetCard, "Top Dock HUD", Config.HUD.DockEnabled, function(v)
            Config.HUD.DockEnabled = v
            dock.Visible = v and not Config.StreamSpoof.Enabled
            wm.Position = UDim2.new(0.5, 0, 0, v and 58 or 10)
        end)
        addToggle(hudSetCard, "Keybinds Widget", Config.HUD.KeybindsWidget, function(v)
            Config.HUD.KeybindsWidget = v
            kbHud.Visible = v and not Config.StreamSpoof.Enabled
        end)
        addToggle(hudSetCard, "Status Notifications", Config.HUD.Notifications, function(v)
            Config.HUD.Notifications = v
        end)
        addToggle(hudSetCard, "FPS Watermark Pill", Config.Visuals.Watermark, function(v)
            Config.Visuals.Watermark = v
            wm.Visible = v and not Config.StreamSpoof.Enabled
        end)
        addSection(hudSetCard, "Actions")
        addButton(hudSetCard, "Reset HUD Positions", function()
            main.Position = UDim2.new(0.5, 0, 0.5, 0)
            kbHud.Position = UDim2.fromOffset(14, 62)
            notify("HUD Reset", "Restored positions", Config.Colors.Success)
        end)
        addButton(hudSetCard, "Unload Script", function()
            if doUnloadFn then doUnloadFn() end
        end)
    end

    -- Keybinds HUD Live Refresh Helper (only rebuilds when active signature changes)
    local lastKbSig = ""
    local function refreshKeybindsHud()
        if not Config.HUD.KeybindsWidget or Config.StreamSpoof.Enabled then return end
        local active = {}
        local sigParts = {}
        for _, m in ipairs(ActiveModuleTrackers) do
            if m.GetState() then
                local b = Config.Binds[m.BindId]
                local bText = b and formatBind(b) or "ON"
                table.insert(active, { Name = m.Name, Bind = bText })
                table.insert(sigParts, m.Name .. "=" .. bText)
            end
        end
        local sig = table.concat(sigParts, "|")
        if sig == lastKbSig then return end
        lastKbSig = sig

        for _, child in ipairs(kbList:GetChildren()) do
            if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
        end
        if #active == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, 0, 0, 16)
            empty.BackgroundTransparency = 1
            empty.TextXAlignment = Enum.TextXAlignment.Left
            empty.Font = Enum.Font.GothamBold
            empty.TextSize = 10
            empty.TextColor3 = Config.Colors.Muted
            empty.Text = "No active modules"
            empty.Parent = kbList
            return
        end
        for _, item in ipairs(active) do
            local r = Instance.new("Frame")
            r.Size = UDim2.new(1, 0, 0, 18)
            r.BackgroundTransparency = 1
            r.Parent = kbList

            local n = Instance.new("TextLabel")
            n.Size = UDim2.new(1, -48, 1, 0)
            n.BackgroundTransparency = 1
            n.TextXAlignment = Enum.TextXAlignment.Left
            n.Font = Enum.Font.GothamBold
            n.TextSize = 10
            n.TextTruncate = Enum.TextTruncate.AtEnd
            n.TextColor3 = Config.Colors.White
            n.Text = item.Name
            n.Parent = r

            local k = Instance.new("TextLabel")
            k.Size = UDim2.fromOffset(42, 16)
            k.Position = UDim2.new(1, -42, 0.5, -8)
            k.BackgroundColor3 = Config.Colors.Card
            k.Font = Enum.Font.GothamBold
            k.TextSize = 9
            k.TextColor3 = Config.Colors.Accent
            k.Text = item.Bind
            k.Parent = r
            Instance.new("UICorner", k).CornerRadius = UDim.new(0, 4)
        end
    end

    -- Unified RenderStepped Loop (Features + ESP + Watermark + Keybinds HUD + Session Timer)
    local fpsCount, lastTick = 0, os.clock()
    local lastFovVis, lastFovRadius = false, -1
    track(RunService.RenderStepped:Connect(function(dt)
        if Unloaded then return end
        Camera = Workspace.CurrentCamera
        if SavedDesyncCF then
            local _, hrp = getCharParts(LocalPlayer)
            if hrp then hrp.CFrame = SavedDesyncCF end
            SavedDesyncCF = nil
        end

        if Config.Player.DeleteHumanoid then updateDeleteHumanoid(dt) elseif SavedHumanoid then updateDeleteHumanoid(dt) end
        if Config.Movement.SpeedEnabled or SavedWalkSpeed ~= nil then updateSpeedhack(dt) end
        if Config.Movement.FlyEnabled then updateFly(dt) end

        if CurrentLockPos and Camera then
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, CurrentLockPos)
        end
        if Config.Triggerbot.Enabled then updateTriggerbot() end
        updateESP()

        local spoof = Config.StreamSpoof.Enabled
        if FovCircle then
            local showAimFov = Config.Aim.Enabled and not Config.Aim.IgnoreFOV and Config.Visuals.ShowFOV
            local showSilentFov = Config.SilentAim.Enabled and not Config.SilentAim.IgnoreFOV and Config.SilentAim.ShowFOV
            local vis = (not spoof) and (showAimFov or showSilentFov)
            if vis ~= lastFovVis then
                lastFovVis = vis
                FovCircle.Visible = vis
            end
            if vis then
                local rad = showAimFov and Config.Aim.FOV or Config.SilentAim.FOV
                if rad ~= lastFovRadius then
                    lastFovRadius = rad
                    FovCircle.Radius = rad
                end
                FovCircle.Position = getAimCenter()
            end
        end

        if not spoof then
            fpsCount += 1
            local now = os.clock()
            if now - lastTick >= 0.35 then
                local fps = math.floor(fpsCount / (now - lastTick))
                fpsCount, lastTick = 0, now
                if MenuVisible then
                    local elapsed = math.floor(now - SessionStart)
                    profTime.Text = string.format("In game  •  %02d:%02d", math.floor(elapsed / 60), elapsed % 60)
                end
                if Config.HUD.KeybindsWidget then
                    refreshKeybindsHud()
                end

                if Config.Visuals.Watermark then
                    local ok, ping = pcall(function()
                        return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
                    end)
                    local rageTag = Config.Ragebot.Enabled and "RAGE: ON" or "LEGIT"
                    wmTxt.Text = string.format("%s  |  %s  |  %d FPS  |  %d MS", Config.Brand, rageTag, fps, ok and ping or 0)
                    wm.Size = UDim2.fromOffset(math.max(300, wmTxt.TextBounds.X + 28), 24)
                end
            end
        end
    end))

    -- Heartbeat Loop
    track(RunService.Heartbeat:Connect(function(dt)
        if Unloaded then return end
        local char = LocalPlayer.Character
        CachedMyChar = char
        if char then
            if not CachedMyHRP or CachedMyHRP.Parent ~= char then CachedMyHRP = char:FindFirstChild("HumanoidRootPart") end
            if not CachedMyHum or CachedMyHum.Parent ~= char then CachedMyHum = char:FindFirstChildOfClass("Humanoid") end
        else
            CachedMyHRP = nil
            CachedMyHum = nil
        end
        updateFastFire()
        updateGodMode()
        updateAntiAim(dt)
        updateSpider(dt)
        updateSpeedCar(dt)
        updateInvisible()
    end))

    -- Global Keybind & TP-Bind Listener
    track(UserInputService.InputBegan:Connect(function(input, gp)
        if IsBinding then return end
        if not Config.StreamSpoof.Enabled and input.UserInputType == Enum.UserInputType.Keyboard
            and (input.KeyCode == Config.ToggleKey or input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.RightControl) then
            toggleMenu()
            return
        end
        if UserInputService:GetFocusedTextBox() then return end

        local isMouse = (input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.MouseButton2
            or input.UserInputType == Enum.UserInputType.MouseButton3)
        if gp and isMouse then return end
        if gp and input.UserInputType == Enum.UserInputType.Keyboard then return end

        if not gp and input.UserInputType == Enum.UserInputType.MouseButton1 and Config.Weapon.MultiShot and not IsSendingMouse then
            fireWeaponBurst(CurrentLockPos or SilentTargetPos, true)
        end

        for _, entry in ipairs(BindRegistry) do
            local b = Config.Binds[entry.Id]
            if b and matchesBind(b, input) then
                entry.ToggleFn()
            end
        end

        for _, pt in ipairs(Config.Teleport.Points) do
            if pt.Bind and matchesBind(pt.Bind, input) then
                local ok, msg = teleportToPosition(pt.Pos)
                notify("TP Bind", ok and ("Teleported -> " .. pt.Name) or msg, ok and Config.Colors.Success or Config.Colors.Enemy)
            end
        end
    end))

    -- Clean Unload
    doUnloadFn = function()
        Unloaded = true
        pcall(function() RunService:UnbindFromRenderStep("ROBLOXHVHRU_Aim") end)
        Config.Aim.Enabled = false
        Config.SilentAim.Enabled = false
        Config.Ragebot.Enabled = false
        Config.Triggerbot.Enabled = false
        Config.Wallshot.Enabled = false
        Config.Weapon.FastFire = false
        Config.Weapon.MultiShot = false
        Config.Weapon.DamageBoost = false
        Config.Weapon.RemoteMultiHit = false
        Config.Weapon.LogRemotes = false
        Config.Player.GodMode = false
        Config.Player.DeleteHumanoid = false
        Config.Player.Invisible = false
        Config.AntiAim.Enabled = false
        Config.Visuals.ESP = false
        Config.World.Enabled = false
        if Config.StreamSpoof.Enabled then
            ApplyStreamSpoofFn(false)
        end
        Config.StreamSpoof.Enabled = false
        Config.Movement.SpeedEnabled = false
        Config.Movement.FlyEnabled = false

        if SavedWalkSpeed ~= nil then
            local _, _, hum = getCharParts(LocalPlayer)
            if hum then hum.WalkSpeed = SavedWalkSpeed end
            SavedWalkSpeed = nil
        end
        CurrentLockPos = nil
        CurrentLockPart = nil
        SilentTargetPos = nil
        SilentTargetPart = nil
        CachedMyChar = nil
        CachedMyHRP = nil
        CachedMyHum = nil
        LastToolRef = nil
        LastInvChar = nil
        restoreWorld()
        restoreToolStats()
        restoreDeletedHumanoid()
        restoreGodMode()
        restoreInvisible()
        restoreAntiAim()
        clearFly()
        for p in pairs(ESPObjects) do clearESP(p) end
        table.clear(PlayerCache)
        if FovCircle then FovCircle:Remove() end
        for _, c in ipairs(Connections) do
            if c.Connected then c:Disconnect() end
        end
        gui:Destroy()
    end
    unloadBtn.MouseButton1Click:Connect(doUnloadFn)
end

buildUI()
