--!nocheck
-- TGK: @ROBLOXHVHRU | Universal Roblox Luau Hub v2
-- Features: Ragebot, Aimbot, Wallshot, Spin/Anti-Aim, Keybinds (Mouse+KB), TP Menu, ESP, Speedhack, Fly, SpeedCar, Watermark

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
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
        SpinSpeed = 1800, -- deg/sec
        HeadSpin = true,
    },

    Teleport = {
        MaxPoints = 5,
        Points = {}, -- { { Name = "...", Pos = Vector3 } }
    },

    Binds = {},

    Visuals = {
        ESP = false,
        TeamCheck = true,
        Watermark = true,
        ShowFOV = true,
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
        Bg = Color3.fromRGB(8, 8, 11),
        Panel = Color3.fromRGB(13, 13, 18),
        Card = Color3.fromRGB(18, 19, 25),
        CardHover = Color3.fromRGB(26, 28, 37),
        Border = Color3.fromRGB(42, 44, 56),
        TrackOff = Color3.fromRGB(34, 36, 46),
        Accent = Color3.fromRGB(120, 175, 255),
        Accent2 = Color3.fromRGB(185, 130, 255),
        White = Color3.fromRGB(242, 244, 250),
        Text = Color3.fromRGB(232, 235, 244),
        Muted = Color3.fromRGB(130, 136, 155),
        Enemy = Color3.fromRGB(240, 75, 85),
        Team = Color3.fromRGB(75, 185, 245),
    },
}

-- ============================================================================
-- STATE & CLEANUP
-- ============================================================================
local Unloaded = false
local Connections = {}
local ESPObjects = {}
local FlyMovers = {}
local SavedSeatStats = {}
local FovCircle = nil
local RootGui = nil
local LastRageShot = 0
local IsBinding = false
local BindRegistry = {} -- { { Id = string, ToggleFn = function } }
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
local CachedMyHum = nil
local LastToolRef = nil
local LastToolScan = 0
local LastInvChar = nil
local LastInvScan = 0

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

-- ============================================================================
-- HELPERS
-- ============================================================================
local function getCharParts(player)
    local char = player and player.Character
    if not char then return nil, nil, nil end
    return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

local function isTeammate(player)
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

local function resolveTargetPart(char, forceHead)
    if forceHead or Config.Aim.TargetPart == "Head" then
        return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    else
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    end
end

local function getAimCenter()
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
        return Camera.ViewportSize / 2
    end
    return UserInputService:GetMouseLocation()
end

local function hasLOS(origin, part, wallCheckEnabled)
    if Config.Wallshot.Enabled or not wallCheckEnabled then return true end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.RespectCanCollide = true
    local char = LocalPlayer.Character
    params.FilterDescendantsInstances = char and { char, part.Parent } or { part.Parent }
    local hit = Workspace:Raycast(origin, part.Position - origin, params)
    return hit == nil or hit.Instance.Transparency > 0.5
end

-- ============================================================================
-- FEATURE: ESP
-- ============================================================================
local function clearESP(player)
    local entry = ESPObjects[player]
    if entry then
        if entry.Highlight then entry.Highlight:Destroy() end
        if entry.Billboard then entry.Billboard:Destroy() end
        ESPObjects[player] = nil
    end
end

local function updateESP()
    if not Config.Visuals.ESP and next(ESPObjects) == nil then return end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char, hrp, hum = getCharParts(player)
            local skipTeam = Config.Visuals.TeamCheck and isTeammate(player)
            if Config.Visuals.ESP and not skipTeam and char and hrp and hum and hum.Health > 0 then
                local col = isTeammate(player) and Config.Colors.Team or Config.Colors.Enemy
                local entry = ESPObjects[player]
                if not entry then
                    entry = {}
                    ESPObjects[player] = entry
                end

                if not entry.Highlight or entry.Highlight.Parent ~= RootGui then
                    if entry.Highlight then entry.Highlight:Destroy() end
                    local hl = Instance.new("Highlight")
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.FillTransparency = 0.65
                    hl.OutlineTransparency = 0
                    hl.Parent = RootGui
                    entry.Highlight = hl
                end
                entry.Highlight.Adornee = char
                entry.Highlight.FillColor = col
                entry.Highlight.OutlineColor = col

                if not entry.Billboard or entry.Billboard.Parent ~= RootGui then
                    if entry.Billboard then entry.Billboard:Destroy() end
                    local bb = Instance.new("BillboardGui")
                    bb.Size = UDim2.fromOffset(170, 38)
                    bb.StudsOffset = Vector3.new(0, 3.2, 0)
                    bb.AlwaysOnTop = true
                    bb.Parent = RootGui

                    local lbl = Instance.new("TextLabel")
                    lbl.Size = UDim2.fromScale(1, 1)
                    lbl.BackgroundTransparency = 1
                    lbl.Font = Enum.Font.GothamBold
                    lbl.TextSize = 12
                    lbl.TextStrokeTransparency = 0.25
                    lbl.Parent = bb
                    entry.Billboard = bb
                    entry.Label = lbl
                end

                local _, myHrp = getCharParts(LocalPlayer)
                local dist = myHrp and math.floor((myHrp.Position - hrp.Position).Magnitude) or 0
                entry.Billboard.Adornee = hrp
                entry.Label.TextColor3 = col
                entry.Label.Text = string.format("%s [%d HP]\n%dm", player.Name, math.floor(hum.Health), dist)
            else
                clearESP(player)
            end
        end
    end
end

track(Players.PlayerRemoving:Connect(clearESP))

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

local function isValidAimCandidate(player, center, maxFov)
    if not player or player == LocalPlayer then return nil, nil, math.huge end
    if Config.Aim.TeamCheck and isTeammate(player) then return nil, nil, math.huge end
    local char, hrp, hum = getCharParts(player)
    if not char or not hrp or not hum or hum.Health <= 0 then return nil, nil, math.huge end
    local part = resolveTargetPart(char, false)
    if not part then return nil, nil, math.huge end
    local predicted = part.Position + (hrp.AssemblyLinearVelocity * Config.Aim.Prediction)
    if not hasLOS(Camera.CFrame.Position, part, Config.Aim.WallCheck) then
        return nil, nil, math.huge
    end
    local sp, onScreen = Camera:WorldToViewportPoint(predicted)
    if Config.Aim.IgnoreFOV then
        local d = (sp.Z > 0) and (Vector2.new(sp.X, sp.Y) - center).Magnitude or (part.Position - Camera.CFrame.Position).Magnitude
        return predicted, part, d
    end
    if onScreen and sp.Z > 0 then
        local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
        if d < maxFov then
            return predicted, part, d
        end
    end
    return nil, nil, math.huge
end

local function getAimTarget()
    local center = getAimCenter()
    if LockedPlayer and LockedPlayer.Parent == Players then
        local pos, part = isValidAimCandidate(LockedPlayer, center, Config.Aim.FOV * 1.35)
        if pos then
            return pos, part
        end
    end
    LockedPlayer = nil

    local bestPos, bestPart, bestDist, bestPlr = nil, nil, Config.Aim.IgnoreFOV and math.huge or Config.Aim.FOV, nil
    for _, player in ipairs(Players:GetPlayers()) do
        local pos, part, d = isValidAimCandidate(player, center, bestDist)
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

    local bestPos, bestPart, bestDist = nil, nil, Config.Ragebot.MaxDistance
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and not (Config.Ragebot.TeamCheck and isTeammate(player)) then
            local char, hrp, hum = getCharParts(player)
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

local function fireWeaponBurst(targetWorldPos, skipMouseEvent)
    if skipMouseEvent and IsSendingMouse then return end
    local char = LocalPlayer.Character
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
    local cx, cy = Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2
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
-- FEATURE: FLY, SPEEDHACK, SPEEDCAR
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
        dir = dir.Unit
        hrp.CFrame = hrp.CFrame + (dir * (Config.Movement.FlySpeed * dt))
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

local SavedWalkSpeed = nil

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
        local p = RaycastParams.new()
        p.FilterType = Enum.RaycastFilterType.Exclude
        p.RespectCanCollide = true
        p.FilterDescendantsInstances = Camera and { char, Camera } or { char }
        local hit = Workspace:Raycast(hrp.Position + Vector3.new(0, 0.8, 0), flatDir * (step.Magnitude + 1.5), p)
        if not hit then
            hrp.CFrame = hrp.CFrame + step
        end
    end
end

local function updateSpider(dt)
    if not Config.Movement.SpiderEnabled or Config.Movement.FlyEnabled then return end
    local char, hrp, hum = getCharParts(LocalPlayer)
    if not char or not hrp or not hum or hum.SeatPart or hum.Health <= 0 then return end

    local moveDir = hum.MoveDirection
    if moveDir.Magnitude < 0.05 then return end

    local dir = Vector3.new(moveDir.X, 0, moveDir.Z)
    if dir.Magnitude < 0.01 then return end
    dir = dir.Unit

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.RespectCanCollide = true
    params.FilterDescendantsInstances = { char }

    local hit = Workspace:Raycast(hrp.Position, dir * 3.0, params)
        or Workspace:Raycast(hrp.Position - Vector3.new(0, 1.2, 0), dir * 3.0, params)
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
    if not model or model == LocalPlayer.Character then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local plr = Players:GetPlayerFromCharacter(model)
    local useTeamCheck = Config.Ragebot.Enabled and Config.Ragebot.TeamCheck or Config.Aim.TeamCheck
    if plr and useTeamCheck and isTeammate(plr) then
        return false
    end
    return true
end

local function getEnemyCharacters()
    local chars = {}
    local useTeamCheck = Config.Ragebot.Enabled and Config.Ragebot.TeamCheck or Config.Aim.TeamCheck
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and not (useTeamCheck and isTeammate(plr)) then
            local char, _, hum = getCharParts(plr)
            if char and hum and hum.Health > 0 then
                table.insert(chars, char)
            end
        end
    end
    return chars
end

local SpoofIndexKeys = {
    Hit = true, Target = true, UnitRay = true,
    WalkSpeed = true, AutoRotate = true, PlatformStand = true,
    C0 = true, LocalTransparencyModifier = true, CanQuery = true, CanTouch = true,
}

local function installWallshotHook()
    if WallshotHookActive then return end
    if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" or type(checkcaller) ~= "function" then
        return
    end
    local wrap = (type(newcclosure) == "function") and newcclosure or function(fn) return fn end

    HookStatus.Namecall = pcall(function()
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
            if Unloaded then return oldNamecall(self, ...) end
            local checkWall = Config.Wallshot.Enabled and self == Workspace
            local checkRemote = Config.Weapon.RemoteMultiHit or Config.Weapon.LogRemotes
            if not checkWall and not checkRemote then
                return oldNamecall(self, ...)
            end
            if not checkcaller() then
                local method = getnamecallmethod()
                if checkWall then
                    if method == "Raycast" then
                        local origin, dir, params = ...
                        local firstHit = oldNamecall(self, origin, dir, params)
                        if typeof(origin) == "Vector3" and typeof(dir) == "Vector3" and dir.Magnitude > 0.2 then
                            local isDownwardGround = dir.Magnitude < 12 and dir.Unit.Y < -0.85
                            if not isDownwardGround and (not firstHit or not isEnemyCharacterPart(firstHit.Instance)) then
                                local enemies = getEnemyCharacters()
                                if #enemies > 0 then
                                    local ep = RaycastParams.new()
                                    ep.FilterType = Enum.RaycastFilterType.Include
                                    ep.FilterDescendantsInstances = enemies
                                    if params then
                                        ep.IgnoreWater = params.IgnoreWater
                                        ep.CollisionGroup = params.CollisionGroup
                                    end
                                    local enemyHit = oldNamecall(self, origin, dir, ep)
                                    if enemyHit and isEnemyCharacterPart(enemyHit.Instance) then
                                        return enemyHit
                                    end
                                end
                            end
                        end
                        return firstHit
                    elseif method == "Spherecast" or method == "Blockcast" then
                        local a1, a2, a3, params = ...
                        local firstHit = oldNamecall(self, ...)
                        if typeof(a3) == "Vector3" and a3.Magnitude > 0.2 and (not firstHit or not isEnemyCharacterPart(firstHit.Instance)) then
                            local enemies = getEnemyCharacters()
                            if #enemies > 0 then
                                local ep = RaycastParams.new()
                                ep.FilterType = Enum.RaycastFilterType.Include
                                ep.FilterDescendantsInstances = enemies
                                if params then
                                    ep.IgnoreWater = params.IgnoreWater
                                    ep.CollisionGroup = params.CollisionGroup
                                end
                                local enemyHit = oldNamecall(self, a1, a2, a3, ep)
                                if enemyHit and isEnemyCharacterPart(enemyHit.Instance) then
                                    return enemyHit
                                end
                            end
                        end
                        return firstHit
                    elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
                        local args = { ... }
                        local ray = args[1]
                        local part, pos, norm, mat = oldNamecall(self, ...)
                        if typeof(ray) == "Ray" and ray.Direction.Magnitude > 0.2 and (not part or not isEnemyCharacterPart(part)) then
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
                    if Config.Weapon.LogRemotes then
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
            end
            return oldNamecall(self, ...)
        end))
    end)

    HookStatus.Index = pcall(function()
        local okMouse, playerMouse = pcall(function() return LocalPlayer:GetMouse() end)
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", wrap(function(self, key)
            if Unloaded or not SpoofIndexKeys[key] then
                return oldIndex(self, key)
            end
            if okMouse and playerMouse and self == playerMouse and CurrentLockPos then
                if not checkcaller() then
                    if key == "Hit" then
                        return CFrame.new(CurrentLockPos)
                    elseif key == "Target" and CurrentLockPart then
                        return CurrentLockPart
                    elseif key == "UnitRay" and Camera then
                        local camPos = Camera.CFrame.Position
                        return Ray.new(camPos, (CurrentLockPos - camPos).Unit)
                    end
                end
                return oldIndex(self, key)
            end
            if Config.Player.AntiCheatSpoof and (Config.Player.Invisible or Config.Movement.SpeedEnabled or Config.AntiAim.Enabled) then
                if CachedMyHum and self == CachedMyHum then
                    if not checkcaller() then
                        if key == "WalkSpeed" then return SavedWalkSpeed or 16 end
                        if key == "AutoRotate" then return true end
                        if key == "PlatformStand" then return false end
                    end
                elseif key == "C0" then
                    if self == SavedRootJoint and SavedRootC0 and not checkcaller() then return SavedRootC0 end
                    if self == SavedNeck and SavedNeckC0 and not checkcaller() then return SavedNeckC0 end
                elseif (key == "LocalTransparencyModifier" or key == "CanQuery" or key == "CanTouch")
                    and SavedPartFlags[self] and not checkcaller() then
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
                local firstHit = oldRaycastFn(self, origin, dir, params)
                if not Unloaded and Config.Wallshot.Enabled and self == Workspace and not checkcaller() then
                    if typeof(origin) == "Vector3" and typeof(dir) == "Vector3" and dir.Magnitude > 0.2 then
                        local isDownwardGround = dir.Magnitude < 12 and dir.Unit.Y < -0.85
                        if not isDownwardGround and (not firstHit or not isEnemyCharacterPart(firstHit.Instance)) then
                            local enemies = getEnemyCharacters()
                            if #enemies > 0 then
                                local ep = RaycastParams.new()
                                ep.FilterType = Enum.RaycastFilterType.Include
                                ep.FilterDescendantsInstances = enemies
                                local enemyHit = oldRaycastFn(self, origin, dir, ep)
                                if enemyHit and isEnemyCharacterPart(enemyHit.Instance) then
                                    return enemyHit
                                end
                            end
                        end
                    end
                end
                return firstHit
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
        if SavedAutoRotate ~= nil then
            hum.AutoRotate = SavedAutoRotate
        end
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
            if SavedAutoRotate == nil then
                SavedAutoRotate = hum.AutoRotate
            end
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
local function updateTriggerbot()
    if not Config.Triggerbot.Enabled or not Camera then return end
    local center = getAimCenter()
    local ray = Camera:ViewportPointToRay(center.X, center.Y)
    local char = LocalPlayer.Character
    local hitPart, hitPos = nil, nil

    if Config.Wallshot.Enabled then
        local enemies = getEnemyCharacters()
        if #enemies > 0 then
            local ep = RaycastParams.new()
            ep.FilterType = Enum.RaycastFilterType.Include
            ep.FilterDescendantsInstances = enemies
            local eHit = Workspace:Raycast(ray.Origin, ray.Direction * 1500, ep)
            if eHit then
                hitPart = eHit.Instance
                hitPos = eHit.Position
            end
        end
    else
        local ignore = {}
        if char then table.insert(ignore, char) end
        table.insert(ignore, Camera)
        local curOrigin = ray.Origin
        local dirUnit = ray.Direction.Unit
        local remDist = 1500
        for _ = 1, 6 do
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.RespectCanCollide = false
            params.FilterDescendantsInstances = ignore
            local hit = Workspace:Raycast(curOrigin, dirUnit * remDist, params)
            if not hit or not hit.Instance then break end
            if findCharacterFromPart(hit.Instance) then
                hitPart = hit.Instance
                hitPos = hit.Position
                break
            end
            if hit.Instance.Transparency >= 0.85 or not hit.Instance.CanQuery then
                table.insert(ignore, hit.Instance)
                remDist -= (hit.Position - curOrigin).Magnitude
                curOrigin = hit.Position + dirUnit * 0.02
                if remDist <= 1 then break end
            else
                break
            end
        end
    end

    if not hitPart then
        local okM, m = pcall(function() return LocalPlayer:GetMouse() end)
        if okM and m and m.Target then
            hitPart = m.Target
            hitPos = m.Hit and m.Hit.Position or hitPart.Position
        end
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
        pcall(function()
            SavedHumanoid.Parent = char
        end)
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
        if Camera.CameraSubject ~= subj then
            Camera.CameraSubject = subj
        end
        if Camera.CameraType ~= Enum.CameraType.Custom then
            Camera.CameraType = Enum.CameraType.Custom
        end
    end

    if not Config.Movement.FlyEnabled and not Config.Movement.SpeedEnabled then
        local flatDir = getWASDMoveDir(nil)
        if flatDir.Magnitude >= 0.01 then
            local step = flatDir * (16 * dt)
            local p = RaycastParams.new()
            p.FilterType = Enum.RaycastFilterType.Exclude
            p.RespectCanCollide = true
            p.FilterDescendantsInstances = Camera and { char, Camera } or { char }
            if not Workspace:Raycast(hrp.Position + Vector3.new(0, 0.8, 0), flatDir * (step.Magnitude + 1.5), p) then
                hrp.CFrame = hrp.CFrame + step
            end
        end
    end
    if not Config.Movement.FlyEnabled and UserInputService:IsKeyDown(Enum.KeyCode.Space) and not UserInputService:GetFocusedTextBox() then
        local p = RaycastParams.new()
        p.FilterType = Enum.RaycastFilterType.Exclude
        p.RespectCanCollide = true
        p.FilterDescendantsInstances = Camera and { char, Camera } or { char }
        if Workspace:Raycast(hrp.Position, Vector3.new(0, -3.5, 0), p) then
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
-- MAIN LOOPS (Aim + Ragebot run after CameraController)
-- ============================================================================
pcall(function() RunService:UnbindFromRenderStep("ROBLOXHVHRU_Aim") end)
RunService:BindToRenderStep("ROBLOXHVHRU_Aim", Enum.RenderPriority.Last.Value, function()
    if Unloaded then return end
    Camera = Workspace.CurrentCamera
    if not Camera then return end

    CurrentLockPos = nil
    CurrentLockPart = nil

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

track(RunService.RenderStepped:Connect(function(dt)
    if Unloaded then return end
    Camera = Workspace.CurrentCamera
    if SavedDesyncCF then
        local _, hrp = getCharParts(LocalPlayer)
        if hrp then hrp.CFrame = SavedDesyncCF end
        SavedDesyncCF = nil
    end

    updateDeleteHumanoid(dt)
    updateSpeedhack(dt)
    updateFly(dt)

    if CurrentLockPos and Camera then
        Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, CurrentLockPos)
    end
    updateTriggerbot()
    updateESP()

    if FovCircle then
        FovCircle.Visible = Config.Aim.Enabled and not Config.Aim.IgnoreFOV and Config.Visuals.ShowFOV
        FovCircle.Radius = Config.Aim.FOV
        FovCircle.Position = getAimCenter()
    end
end))

track(RunService.Heartbeat:Connect(function(dt)
    if Unloaded then return end
    local char = LocalPlayer.Character
    CachedMyChar = char
    CachedMyHum = char and char:FindFirstChildOfClass("Humanoid") or nil
    updateFastFire()
    updateGodMode()
    updateAntiAim(dt)
    updateSpider(dt)
    updateSpeedCar(dt)
    updateInvisible()
end))

track(LocalPlayer.CharacterAdded:Connect(function()
    CachedMyChar = nil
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
-- UI BUILDER (v2 Two-Column Sleek Dark UI)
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

local function buildUI()
    local main
    local gui = Instance.new("ScreenGui")
    gui.Name = "ROBLOXHVHRU_Hub_UI"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = uiParent
    RootGui = gui
    -- Quick Open/Close Floating Pill (bottom-left)
    local openBtn = Instance.new("TextButton")
    openBtn.Size = UDim2.fromOffset(110, 26)
    openBtn.Position = UDim2.new(0, 10, 1, -36)
    openBtn.BackgroundColor3 = Config.Colors.Card
    openBtn.BackgroundTransparency = 0.2
    openBtn.TextColor3 = Config.Colors.Accent
    openBtn.Font = Enum.Font.GothamBold
    openBtn.TextSize = 11
    openBtn.Text = "HVH [RShift]"
    openBtn.Parent = gui
    Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 6)
    local obStroke = Instance.new("UIStroke", openBtn)
    obStroke.Color = Config.Colors.Border
    obStroke.Thickness = 1
    openBtn.MouseButton1Click:Connect(function()
        main.Visible = not main.Visible
    end)

    local anim = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    -- Watermark (Top-Center)
    local wm = Instance.new("Frame")
    wm.Size = UDim2.fromOffset(360, 28)
    wm.Position = UDim2.new(0.5, 0, 0, 8)
    wm.AnchorPoint = Vector2.new(0.5, 0)
    wm.BackgroundColor3 = Config.Colors.Bg
    wm.BackgroundTransparency = 0.1
    wm.Parent = gui
    Instance.new("UICorner", wm).CornerRadius = UDim.new(0, 7)
    local wmStroke = Instance.new("UIStroke", wm)
    wmStroke.Color = Config.Colors.Border
    wmStroke.Thickness = 1

    local wmTxt = Instance.new("TextLabel")
    wmTxt.Size = UDim2.fromScale(1, 1)
    wmTxt.BackgroundTransparency = 1
    wmTxt.Font = Enum.Font.Code
    wmTxt.TextSize = 12
    wmTxt.TextColor3 = Config.Colors.Text
    wmTxt.Text = Config.Brand .. "  |  60 FPS  |  0 MS"
    wmTxt.Parent = wm

    -- Main Window
    main = Instance.new("Frame")
    main.Size = UDim2.fromOffset(680, 440)
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.new(0.5, 0, 0.5, 0)
    main.BackgroundColor3 = Config.Colors.Bg
    main.BackgroundTransparency = 0.06
    main.BorderSizePixel = 0
    main.Visible = true
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
    local mStroke = Instance.new("UIStroke", main)
    mStroke.Thickness = 1.2
    mStroke.Color = Color3.new(1, 1, 1)
    local strokeGrad = Instance.new("UIGradient", mStroke)
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Config.Colors.Accent),
        ColorSequenceKeypoint.new(0.5, Config.Colors.Border),
        ColorSequenceKeypoint.new(1, Config.Colors.Accent2),
    })

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, -16, 0, 48)
    header.Position = UDim2.fromOffset(8, 8)
    header.BackgroundColor3 = Config.Colors.Panel
    header.BackgroundTransparency = 0.2
    header.Parent = main
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 9)

    local logoAsset = tryLoadCustomLogo()

    if logoAsset then
        local logoImg = Instance.new("ImageLabel")
        logoImg.Size = UDim2.fromOffset(34, 34)
        logoImg.Position = UDim2.fromOffset(10, 7)
        logoImg.BackgroundTransparency = 1
        logoImg.Image = logoAsset
        logoImg.ScaleType = Enum.ScaleType.Fit
        logoImg.Parent = header
        Instance.new("UICorner", logoImg).CornerRadius = UDim.new(0, 6)
    else
        local badge = Instance.new("Frame")
        badge.Size = UDim2.fromOffset(36, 26)
        badge.Position = UDim2.fromOffset(10, 11)
        badge.BackgroundColor3 = Color3.new(1, 1, 1)
        badge.Parent = header
        Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)
        local bGrad = Instance.new("UIGradient", badge)
        bGrad.Color = ColorSequence.new(Config.Colors.Accent, Config.Colors.Accent2)
        bGrad.Rotation = 35
        local bLbl = Instance.new("TextLabel")
        bLbl.Size = UDim2.fromScale(1, 1)
        bLbl.BackgroundTransparency = 1
        bLbl.Font = Enum.Font.GothamBlack
        bLbl.TextSize = 11
        bLbl.TextColor3 = Config.Colors.Bg
        bLbl.Text = "HVH"
        bLbl.Parent = badge
    end

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -180, 1, 0)
    title.Position = UDim2.fromOffset(56, 0)
    title.BackgroundTransparency = 1
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextColor3 = Config.Colors.Text
    title.Text = Config.Brand
    title.Parent = header

    local unloadBtn = Instance.new("TextButton")
    unloadBtn.Size = UDim2.fromOffset(72, 26)
    unloadBtn.Position = UDim2.new(1, -82, 0.5, -13)
    unloadBtn.BackgroundColor3 = Config.Colors.Card
    unloadBtn.TextColor3 = Config.Colors.Enemy
    unloadBtn.Font = Enum.Font.GothamBold
    unloadBtn.TextSize = 11
    unloadBtn.Text = "Unload"
    unloadBtn.Parent = header
    Instance.new("UICorner", unloadBtn).CornerRadius = UDim.new(0, 6)

    -- Drag
    do
        local dragging, dragStart, startPos
        header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging, dragStart, startPos = true, input.Position, main.Position
            end
        end)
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

    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 146, 1, -72)
    sidebar.Position = UDim2.fromOffset(8, 64)
    sidebar.BackgroundColor3 = Config.Colors.Panel
    sidebar.BackgroundTransparency = 0.2
    sidebar.Parent = main
    Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 9)
    Instance.new("UIListLayout", sidebar).Padding = UDim.new(0, 5)
    local sp = Instance.new("UIPadding", sidebar)
    sp.PaddingTop, sp.PaddingLeft, sp.PaddingRight = UDim.new(0, 10), UDim.new(0, 8), UDim.new(0, 8)

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -170, 1, -72)
    content.Position = UDim2.fromOffset(162, 64)
    content.BackgroundColor3 = Config.Colors.Panel
    content.BackgroundTransparency = 0.2
    content.Parent = main
    Instance.new("UICorner", content).CornerRadius = UDim.new(0, 9)

    local tabs = {}
    local function createTab(name)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 34)
        btn.BackgroundColor3 = Config.Colors.Card
        btn.BackgroundTransparency = 1
        btn.AutoButtonColor = false
        btn.Text = ""
        btn.Parent = sidebar
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

        local bar = Instance.new("Frame")
        bar.Size = UDim2.fromOffset(3, 18)
        bar.Position = UDim2.fromOffset(4, 8)
        bar.BackgroundColor3 = Config.Colors.Accent
        bar.BackgroundTransparency = 1
        bar.Parent = btn
        Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -18, 1, 0)
        lbl.Position = UDim2.fromOffset(14, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = 12
        lbl.TextColor3 = Config.Colors.Muted
        lbl.Text = name
        lbl.Parent = btn

        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 2
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.Visible = false
        page.Parent = content

        local pad = Instance.new("UIPadding", page)
        pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
        pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
        Instance.new("UIListLayout", page).Padding = UDim.new(0, 7)

        btn.MouseButton1Click:Connect(function()
            for _, t in ipairs(tabs) do
                t.Page.Visible = false
                tween(t.Btn, anim, { BackgroundTransparency = 1 })
                tween(t.Bar, anim, { BackgroundTransparency = 1 })
                t.Lbl.TextColor3 = Config.Colors.Muted
            end
            page.Visible = true
            tween(btn, anim, { BackgroundTransparency = 0.1 })
            tween(bar, anim, { BackgroundTransparency = 0 })
            lbl.TextColor3 = Config.Colors.White
        end)

        table.insert(tabs, { Btn = btn, Bar = bar, Lbl = lbl, Page = page })
        return page, btn, bar, lbl
    end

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

    local function addToggle(page, label, defaultVal, callback, bindId)
        local state = defaultVal or false
        local row = Instance.new("TextButton")
        row.Size = UDim2.new(1, -4, 0, 36)
        row.BackgroundColor3 = Config.Colors.Card
        row.BackgroundTransparency = 0.1
        row.AutoButtonColor = false
        row.Text = ""
        row.Parent = page
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, bindId and -124 or -60, 1, 0)
        txt.Position = UDim2.fromOffset(12, 0)
        txt.BackgroundTransparency = 1
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.Font = Enum.Font.Gotham
        txt.TextSize = 12
        txt.TextColor3 = Config.Colors.Text
        txt.Text = label
        txt.Parent = row

        local pill = Instance.new("Frame")
        pill.Size = UDim2.fromOffset(36, 18)
        pill.Position = UDim2.new(1, -46, 0.5, -9)
        pill.BackgroundColor3 = state and Config.Colors.Accent or Config.Colors.TrackOff
        pill.Parent = row
        Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(12, 12)
        knob.Position = state and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
        knob.BackgroundColor3 = state and Config.Colors.Bg or Config.Colors.White
        knob.Parent = pill
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

        local function setState(newState)
            state = newState
            tween(pill, anim, { BackgroundColor3 = state and Config.Colors.Accent or Config.Colors.TrackOff })
            tween(knob, anim, {
                Position = state and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
                BackgroundColor3 = state and Config.Colors.Bg or Config.Colors.White,
            })
            callback(state)
        end

        row.MouseButton1Click:Connect(function()
            setState(not state)
        end)

        if bindId then
            local bindBtn = Instance.new("TextButton")
            bindBtn.Size = UDim2.fromOffset(62, 20)
            bindBtn.Position = UDim2.new(1, -114, 0.5, -10)
            bindBtn.BackgroundColor3 = Config.Colors.Panel
            bindBtn.TextColor3 = Config.Colors.Muted
            bindBtn.Font = Enum.Font.Code
            bindBtn.TextSize = 10
            bindBtn.Text = "[" .. formatBind(Config.Binds[bindId]) .. "]"
            bindBtn.Parent = row
            Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 5)
            local bStroke = Instance.new("UIStroke", bindBtn)
            bStroke.Color = Config.Colors.Border
            bStroke.Thickness = 1

            bindBtn.MouseButton1Click:Connect(function()
                if IsBinding then return end
                IsBinding = true
                bindBtn.Text = "[...]"
                bindBtn.TextColor3 = Config.Colors.Accent

                local listenConn
                task.defer(function()
                    listenConn = UserInputService.InputBegan:Connect(function(input)
                        local newBind = nil
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                                Config.Binds[bindId] = nil
                                bindBtn.Text = "[None]"
                                bindBtn.TextColor3 = Config.Colors.Muted
                                listenConn:Disconnect()
                                task.defer(function() IsBinding = false end)
                                return
                            elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                                newBind = { Type = "KeyCode", Value = input.KeyCode }
                            end
                        elseif input.UserInputType == Enum.UserInputType.MouseButton1
                            or input.UserInputType == Enum.UserInputType.MouseButton2
                            or input.UserInputType == Enum.UserInputType.MouseButton3 then
                            newBind = { Type = "MouseButton", Value = input.UserInputType }
                        end

                        if newBind then
                            Config.Binds[bindId] = newBind
                            bindBtn.Text = "[" .. formatBind(newBind) .. "]"
                            bindBtn.TextColor3 = Config.Colors.White
                            listenConn:Disconnect()
                            task.defer(function() IsBinding = false end)
                        end
                    end)
                    track(listenConn)
                end)
            end)

            table.insert(BindRegistry, {
                Id = bindId,
                ToggleFn = function()
                    setState(not state)
                end,
            })
        end
    end

    local function addSlider(page, label, minVal, maxVal, defaultVal, decimals, callback)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -4, 0, 46)
        card.BackgroundColor3 = Config.Colors.Card
        card.BackgroundTransparency = 0.1
        card.Parent = page
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -24, 0, 18)
        txt.Position = UDim2.fromOffset(12, 4)
        txt.BackgroundTransparency = 1
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.Font = Enum.Font.Gotham
        txt.TextSize = 12
        txt.TextColor3 = Config.Colors.Text
        txt.Text = string.format("%s: %." .. decimals .. "f", label, defaultVal)
        txt.Parent = card

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, -24, 0, 5)
        bar.Position = UDim2.fromOffset(12, 31)
        bar.BackgroundColor3 = Config.Colors.TrackOff
        bar.Parent = card
        Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.fromScale(math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1), 1)
        fill.BackgroundColor3 = Config.Colors.Accent
        fill.Parent = bar
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

        local sliding = false
        local function updateX(x)
            local alpha = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local val = minVal + (maxVal - minVal) * alpha
            fill.Size = UDim2.fromScale(alpha, 1)
            txt.Text = string.format("%s: %." .. decimals .. "f", label, val)
            callback(val)
        end
        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = true; updateX(i.Position.X) end
        end)
        track(UserInputService.InputChanged:Connect(function(i)
            if sliding and i.UserInputType == Enum.UserInputType.MouseMovement then updateX(i.Position.X) end
        end))
        track(UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
        end))
    end

    local function addButton(page, label, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -4, 0, 34)
        btn.BackgroundColor3 = Config.Colors.Card
        btn.BackgroundTransparency = 0.1
        btn.TextColor3 = Config.Colors.Accent
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 12
        btn.Text = label
        btn.Parent = page
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    -- Tabs
    local aimPage, aimBtn, aimBar, aimLbl = createTab("Aimbot")
    local ragePage = createTab("Ragebot")
    local aaPage = createTab("Anti-Aim")
    local tpPage = createTab("TP Menu")
    local espPage = createTab("Visuals")
    local movePage = createTab("Movement")

    aimPage.Visible = true
    aimBtn.BackgroundTransparency = 0.1
    aimBar.BackgroundTransparency = 0
    aimLbl.TextColor3 = Config.Colors.White

    -- Aimbot Tab
    addToggle(aimPage, "Aim Enabled", false, function(v) Config.Aim.Enabled = v end, "AimEnabled")
    addToggle(aimPage, "HVH Hard Lock (Instant)", true, function(v) Config.Aim.HardLock = v end)
    addToggle(aimPage, "Ignore FOV (360 Lock)", false, function(v) Config.Aim.IgnoreFOV = v end)
    addToggle(aimPage, "Hold RMB to Aim", true, function(v) Config.Aim.RequireRMB = v end)
    local partBtn
    partBtn = addButton(aimPage, "Aim Target: Head (click to switch Head / Body)", function()
        Config.Aim.TargetPart = (Config.Aim.TargetPart == "Head") and "Body" or "Head"
        partBtn.Text = "Aim Target: " .. Config.Aim.TargetPart .. " (click to switch Head / Body)"
    end)
    addToggle(aimPage, "Wall Check", true, function(v) Config.Aim.WallCheck = v end)
    addToggle(aimPage, "Team Check", true, function(v) Config.Aim.TeamCheck = v end)
    addSlider(aimPage, "Aim FOV", 40, 600, Config.Aim.FOV, 0, function(v) Config.Aim.FOV = v end)
    addSlider(aimPage, "Aim Smoothness", 0.05, 1.0, Config.Aim.Smoothness, 2, function(v) Config.Aim.Smoothness = v end)
    addSlider(aimPage, "Velocity Prediction", 0.00, 0.25, Config.Aim.Prediction, 2, function(v) Config.Aim.Prediction = v end)

    -- Ragebot Tab
    do
        local hookBanner = Instance.new("TextLabel")
        hookBanner.Size = UDim2.new(1, -4, 0, 20)
        hookBanner.BackgroundTransparency = 1
        hookBanner.TextXAlignment = Enum.TextXAlignment.Left
        hookBanner.Font = Enum.Font.Code
        hookBanner.TextSize = 11
        hookBanner.TextColor3 = WallshotHookActive and Config.Colors.Accent or Config.Colors.Enemy
        hookBanner.Text = string.format(
            "Hooks | NC:%s  IDX:%s  NIDX:%s  RC:%s",
            HookStatus.Namecall and "OK" or "NO",
            HookStatus.Index and "OK" or "NO",
            HookStatus.NewIndex and "OK" or "NO",
            HookStatus.RaycastFn and "OK" or "NO"
        )
        hookBanner.Parent = ragePage
    end
    addToggle(ragePage, "Ragebot (HVH Auto-Shoot)", false, function(v) Config.Ragebot.Enabled = v end, "RagebotEnabled")
    addToggle(ragePage, "Wallshot (Through Walls)" .. (WallshotHookActive and "" or " [LOS Only]"), false, function(v)
        Config.Wallshot.Enabled = v
    end, "WallshotEnabled")
    addToggle(ragePage, "Triggerbot (Auto-Fire Crosshair)", false, function(v) Config.Triggerbot.Enabled = v end, "TriggerbotEnabled")
    addToggle(ragePage, "Triggerbot Head Only", false, function(v) Config.Triggerbot.HeadOnly = v end)
    addToggle(ragePage, "Fast Fire (No Cooldown)", false, function(v)
        Config.Weapon.FastFire = v
        if not v then restoreToolStats() end
    end, "FastFireEnabled")
    addToggle(ragePage, "Multi-Shot (5 Bullets / Shot)", false, function(v) Config.Weapon.MultiShot = v end, "MultiShotEnabled")
    addSlider(ragePage, "Bullets Per Shot", 1, 10, Config.Weapon.BulletsPerShot, 0, function(v) Config.Weapon.BulletsPerShot = math.floor(v + 0.5) end)
    addToggle(ragePage, "Tool Damage Boost", false, function(v)
        Config.Weapon.DamageBoost = v
        if not v then restoreToolStats() end
    end, "DamageBoostEnabled")
    addToggle(ragePage, "Remote Multi-Hit (Extra FireServer)", false, function(v)
        Config.Weapon.RemoteMultiHit = v
    end, "RemoteMultiHitEnabled")
    addSlider(ragePage, "Damage Multiplier", 1, 10, Config.Weapon.DamageMult, 0, function(v) Config.Weapon.DamageMult = math.floor(v + 0.5) end)
    addToggle(ragePage, "Log Combat Remotes (F9 Console)", false, function(v) Config.Weapon.LogRemotes = v end)
    addToggle(ragePage, "Rage Wall Check", false, function(v) Config.Ragebot.WallCheck = v end)
    addToggle(ragePage, "Rage Team Check", true, function(v) Config.Ragebot.TeamCheck = v end)
    addToggle(ragePage, "Auto Equip Weapon", false, function(v) Config.Ragebot.AutoEquip = v end)
    addSlider(ragePage, "Rage Max Distance", 50, 2000, Config.Ragebot.MaxDistance, 0, function(v) Config.Ragebot.MaxDistance = v end)
    addSlider(ragePage, "Rage Fire Delay (sec)", 0.00, 0.50, Config.Ragebot.FireDelay, 2, function(v) Config.Ragebot.FireDelay = v end)
    addSlider(ragePage, "Trigger Delay (sec)", 0.00, 0.30, Config.Triggerbot.Delay, 2, function(v) Config.Triggerbot.Delay = v end)
    addSlider(ragePage, "Rage Prediction", 0.00, 0.25, Config.Ragebot.Prediction, 2, function(v) Config.Ragebot.Prediction = v end)

    -- Anti-Aim Tab
    addToggle(aaPage, "God Mode (Anti-Damage)", false, function(v)
        Config.Player.GodMode = v
        if not v then restoreGodMode() end
    end, "GodModeEnabled")
    addToggle(aaPage, "Delete Humanoid (No Cam Break)", false, function(v)
        Config.Player.DeleteHumanoid = v
        if not v then restoreDeletedHumanoid() end
    end, "DeleteHumanoidEnabled")
    addToggle(aaPage, "Invisible (Hide + AC Spoof)", false, function(v)
        Config.Player.Invisible = v
        if not v then restoreInvisible() end
    end, "InvisibleEnabled")
    local invModeBtn
    invModeBtn = addButton(aaPage, "Invisible Mode: Underground (click to switch)", function()
        Config.Player.InvisibleMode = (Config.Player.InvisibleMode == "Underground") and "Desync" or "Underground"
        invModeBtn.Text = "Invisible Mode: " .. Config.Player.InvisibleMode .. " (click to switch)"
    end)
    addToggle(aaPage, "Anti-Cheat Property Spoof", true, function(v) Config.Player.AntiCheatSpoof = v end)
    addToggle(aaPage, "Spin / Anti-Aim", false, function(v)
        Config.AntiAim.Enabled = v
        if not v then restoreAntiAim() end
    end, "AntiAimEnabled")
    local aaModes = { "Spin", "Cut Head", "Spin + Cut" }
    local aaModeIdx = 1
    local aaModeBtn
    aaModeBtn = addButton(aaPage, "Mode: Spin (click to switch)", function()
        aaModeIdx = (aaModeIdx % #aaModes) + 1
        Config.AntiAim.Mode = aaModes[aaModeIdx]
        aaModeBtn.Text = "Mode: " .. Config.AntiAim.Mode .. " (click to switch)"
    end)
    addToggle(aaPage, "Head Spin (Neck)", true, function(v) Config.AntiAim.HeadSpin = v end)
    addSlider(aaPage, "Spin Speed (deg/s)", 180, 3600, Config.AntiAim.SpinSpeed, 0, function(v) Config.AntiAim.SpinSpeed = v end)

    -- TP Menu Tab (max 5 named points)
    do
        local statusLbl = Instance.new("TextLabel")
        statusLbl.Size = UDim2.new(1, -4, 0, 22)
        statusLbl.BackgroundTransparency = 1
        statusLbl.TextXAlignment = Enum.TextXAlignment.Left
        statusLbl.Font = Enum.Font.GothamSemibold
        statusLbl.TextSize = 11
        statusLbl.TextColor3 = Config.Colors.Muted
        statusLbl.Text = "Saved points: 0 / 5"
        statusLbl.Parent = tpPage

        local function makeInputBox(parent, placeholder, size)
            local box = Instance.new("TextBox")
            box.Size = size
            box.BackgroundColor3 = Config.Colors.Panel
            box.TextColor3 = Config.Colors.White
            box.PlaceholderColor3 = Config.Colors.Muted
            box.PlaceholderText = placeholder
            box.ClearTextOnFocus = false
            box.Font = Enum.Font.Code
            box.TextSize = 12
            box.Text = ""
            box.Parent = parent
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            local s = Instance.new("UIStroke", box)
            s.Color = Config.Colors.Border
            s.Thickness = 1
            return box
        end

        local formCard = Instance.new("Frame")
        formCard.Size = UDim2.new(1, -4, 0, 108)
        formCard.BackgroundColor3 = Config.Colors.Card
        formCard.BackgroundTransparency = 0.1
        formCard.Parent = tpPage
        Instance.new("UICorner", formCard).CornerRadius = UDim.new(0, 8)

        local nameBox = makeInputBox(formCard, "Point name (e.g. Base)", UDim2.new(1, -16, 0, 28))
        nameBox.Position = UDim2.fromOffset(8, 8)

        local xBox = makeInputBox(formCard, "X", UDim2.new(0.33, -8, 0, 28))
        xBox.Position = UDim2.fromOffset(8, 42)
        local yBox = makeInputBox(formCard, "Y", UDim2.new(0.33, -8, 0, 28))
        yBox.Position = UDim2.new(0.33, 4, 0, 42)
        local zBox = makeInputBox(formCard, "Z", UDim2.new(0.34, -8, 0, 28))
        zBox.Position = UDim2.new(0.66, 4, 0, 42)

        local function makeSmallBtn(parent, text, pos, size, color)
            local b = Instance.new("TextButton")
            b.Position = pos
            b.Size = size
            b.BackgroundColor3 = Config.Colors.Panel
            b.TextColor3 = color or Config.Colors.Accent
            b.Font = Enum.Font.GothamSemibold
            b.TextSize = 11
            b.Text = text
            b.Parent = parent
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            return b
        end

        local getPosBtn = makeSmallBtn(formCard, "Current Pos", UDim2.fromOffset(8, 76), UDim2.new(0.32, -6, 0, 24), Config.Colors.Text)
        local tpNowBtn = makeSmallBtn(formCard, "TP Coords", UDim2.new(0.34, 2, 0, 76), UDim2.new(0.32, -6, 0, 24), Config.Colors.Accent2)
        local saveBtn = makeSmallBtn(formCard, "Save Point", UDim2.new(0.68, 0, 0, 76), UDim2.new(0.32, -8, 0, 24), Config.Colors.Accent)

        local listHolder = Instance.new("Frame")
        listHolder.Size = UDim2.new(1, -4, 0, 0)
        listHolder.AutomaticSize = Enum.AutomaticSize.Y
        listHolder.BackgroundTransparency = 1
        listHolder.Parent = tpPage
        Instance.new("UIListLayout", listHolder).Padding = UDim.new(0, 6)

        local function setStatus(msg, col)
            statusLbl.Text = string.format("Saved points: %d / %d  |  %s", #Config.Teleport.Points, Config.Teleport.MaxPoints, msg)
            statusLbl.TextColor3 = col or Config.Colors.Muted
        end

        local function parseCoords()
            local x, y, z = tonumber(xBox.Text), tonumber(yBox.Text), tonumber(zBox.Text)
            if not x or not y or not z then return nil end
            return Vector3.new(x, y, z)
        end

        local function renderPoints()
            for _, child in ipairs(listHolder:GetChildren()) do
                if child:IsA("Frame") then child:Destroy() end
            end
            for idx, pt in ipairs(Config.Teleport.Points) do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 38)
                row.BackgroundColor3 = Config.Colors.Card
                row.BackgroundTransparency = 0.1
                row.Parent = listHolder
                Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -118, 1, 0)
                lbl.Position = UDim2.fromOffset(10, 0)
                lbl.BackgroundTransparency = 1
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Font = Enum.Font.Gotham
                lbl.TextSize = 11
                lbl.TextColor3 = Config.Colors.Text
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                lbl.Text = string.format("%d. %s (%.0f, %.0f, %.0f)", idx, pt.Name, pt.Pos.X, pt.Pos.Y, pt.Pos.Z)
                lbl.Parent = row

                local tpBtn = makeSmallBtn(row, "TP", UDim2.new(1, -104, 0.5, -12), UDim2.fromOffset(54, 24), Config.Colors.Accent)
                local delBtn = makeSmallBtn(row, "Del", UDim2.new(1, -44, 0.5, -12), UDim2.fromOffset(36, 24), Config.Colors.Enemy)

                tpBtn.MouseButton1Click:Connect(function()
                    local ok, msg = teleportToPosition(pt.Pos)
                    setStatus(ok and ("TP -> " .. pt.Name) or msg, ok and Config.Colors.Accent or Config.Colors.Enemy)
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
            if not hrp then
                setStatus("No character", Config.Colors.Enemy)
                return
            end
            local p = hrp.Position
            xBox.Text = string.format("%.1f", p.X)
            yBox.Text = string.format("%.1f", p.Y)
            zBox.Text = string.format("%.1f", p.Z)
            setStatus("Filled current coords", Config.Colors.Accent)
        end)

        tpNowBtn.MouseButton1Click:Connect(function()
            local pos = parseCoords()
            if not pos then
                setStatus("Invalid X / Y / Z", Config.Colors.Enemy)
                return
            end
            local ok, msg = teleportToPosition(pos)
            setStatus(msg, ok and Config.Colors.Accent or Config.Colors.Enemy)
        end)

        saveBtn.MouseButton1Click:Connect(function()
            if #Config.Teleport.Points >= Config.Teleport.MaxPoints then
                setStatus("Max 5 points reached", Config.Colors.Enemy)
                return
            end
            local pos = parseCoords()
            if not pos then
                setStatus("Enter valid X / Y / Z", Config.Colors.Enemy)
                return
            end
            local ptName = nameBox.Text:match("^%s*(.-)%s*$")
            if ptName == "" then
                ptName = "Point " .. tostring(#Config.Teleport.Points + 1)
            end
            table.insert(Config.Teleport.Points, { Name = ptName, Pos = pos })
            nameBox.Text = ""
            renderPoints()
            setStatus("Saved " .. ptName, Config.Colors.Accent)
        end)

        renderPoints()
    end

    -- Visuals Tab
    addToggle(espPage, "ESP (Highlight + HP + Dist)", false, function(v) Config.Visuals.ESP = v end, "ESPEnabled")
    addToggle(espPage, "ESP Team Check", true, function(v) Config.Visuals.TeamCheck = v end)
    addToggle(espPage, "Show FOV Circle", true, function(v) Config.Visuals.ShowFOV = v end)
    addToggle(espPage, "Watermark (TGK: @ROBLOXHVHRU)", true, function(v)
        Config.Visuals.Watermark = v
        wm.Visible = v
    end)

    -- Movement Tab
    addToggle(movePage, "Speedhack (Anti-Rubberband)", false, function(v) Config.Movement.SpeedEnabled = v end, "SpeedEnabled")
    addSlider(movePage, "WalkSpeed", 16, 200, Config.Movement.WalkSpeed, 0, function(v) Config.Movement.WalkSpeed = v end)
    addToggle(movePage, "Fly (WASD + Space/Ctrl)", false, function(v)
        Config.Movement.FlyEnabled = v
        if v then setupFly() else clearFly() end
    end, "FlyEnabled")
    addSlider(movePage, "Fly Speed", 15, 200, Config.Movement.FlySpeed, 0, function(v) Config.Movement.FlySpeed = v end)
    addToggle(movePage, "Spider (Wall Climb)", false, function(v) Config.Movement.SpiderEnabled = v end, "SpiderEnabled")
    addSlider(movePage, "Spider Speed", 15, 120, Config.Movement.SpiderSpeed, 0, function(v) Config.Movement.SpiderSpeed = v end)
    addToggle(movePage, "SpeedCar (W/S while seated)", false, function(v) Config.Movement.SpeedCarEnabled = v end, "SpeedCarEnabled")
    addSlider(movePage, "Car Speed", 30, 300, Config.Movement.CarSpeed, 0, function(v) Config.Movement.CarSpeed = v end)

    -- Watermark FPS / Ping loop
    local fpsCount, lastTick = 0, os.clock()
    track(RunService.RenderStepped:Connect(function(dt)
        fpsCount += 1
        local now = os.clock()
        if now - lastTick >= 0.5 then
            local fps = math.floor(fpsCount / (now - lastTick))
            fpsCount, lastTick = 0, now
            local ok, ping = pcall(function()
                return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            local rageTag = Config.Ragebot.Enabled and "RAGE: ON" or "RAGE: OFF"
            wmTxt.Text = string.format("%s  |  %s  |  %d FPS  |  %d MS", Config.Brand, rageTag, fps, ok and ping or 0)
            wm.Size = UDim2.fromOffset(math.max(300, wmTxt.TextBounds.X + 24), 28)
        end
    end))

    track(UserInputService.InputBegan:Connect(function(input, gp)
        if IsBinding then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and (input.KeyCode == Config.ToggleKey or input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.RightControl) then
            main.Visible = not main.Visible
            return
        end
        if UserInputService:GetFocusedTextBox() then return end
        local isMouse = (input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.MouseButton2
            or input.UserInputType == Enum.UserInputType.MouseButton3)
        if gp and isMouse then return end
        if gp and input.UserInputType == Enum.UserInputType.Keyboard then return end

        if not gp and input.UserInputType == Enum.UserInputType.MouseButton1 and Config.Weapon.MultiShot and not IsSendingMouse then
            fireWeaponBurst(CurrentLockPos, true)
        end

        for _, entry in ipairs(BindRegistry) do
            local b = Config.Binds[entry.Id]
            if b and matchesBind(b, input) then
                entry.ToggleFn()
            end
        end
    end))

    unloadBtn.MouseButton1Click:Connect(function()
        Unloaded = true
        pcall(function() RunService:UnbindFromRenderStep("ROBLOXHVHRU_Aim") end)
        Config.Aim.Enabled = false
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
        Config.Movement.SpeedEnabled = false
        Config.Movement.FlyEnabled = false
        if SavedWalkSpeed ~= nil then
            local _, _, hum = getCharParts(LocalPlayer)
            if hum then hum.WalkSpeed = SavedWalkSpeed end
            SavedWalkSpeed = nil
        end
        CurrentLockPos = nil
        CurrentLockPart = nil
        CachedMyChar = nil
        CachedMyHum = nil
        LastToolRef = nil
        LastInvChar = nil
        restoreToolStats()
        restoreDeletedHumanoid()
        restoreGodMode()
        restoreInvisible()
        restoreAntiAim()
        clearFly()
        for p in pairs(ESPObjects) do clearESP(p) end
        if FovCircle then FovCircle:Remove() end
        for _, c in ipairs(Connections) do
            if c.Connected then c:Disconnect() end
        end
        gui:Destroy()
    end)
end

buildUI()
