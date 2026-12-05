--!strict
-- ============================================================
-- Blox Fruits Full Script XK v1.0
-- ملف واحد: Combat + Farm + Bones + Level Sync + GUI
-- Lua 5.1 / Luau — Roblox Executor (Fluxus, Hydrogen, Wave)
-- ============================================================

-- منع التشغيل المزدوج
if getgenv and getgenv().XK_LOADED then
    warn("[XK] السكربت شغال بالفعل — تم التخطي")
    return
end
if getgenv then getgenv().XK_LOADED = true end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local LP = Players.LocalPlayer

-- ============================================================
-- [1] الحماية — pcall لكل حاجة
-- ============================================================
local Guard = {}
Guard.warned = false

function Guard.safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok and not Guard.warned then
        Guard.warned = true
        warn("[XK] خطأ: " .. tostring(err))
    end
    return ok
end

-- حماية من الطرد
local oldKick
oldKick = hookfunction(LP.Kick, function(self, msg)
    if self == LP then
        warn("[XK] تم منع الطرد: " .. tostring(msg))
        return
    end
    return oldKick(self, msg)
end)

-- ============================================================
-- [2] Humanizer — توقيت عشوائي، حركة طبيعية
-- ============================================================
local Human = {}

function Human.delay(min_s, max_s)
    task.wait(min_s + math.random() * (max_s - min_s))
end

function Human.safeWalkSpeed(ws)
    -- Blox Fruits بيطرد لو السرعة فوق 60
    local capped = math.min(ws, 55) + math.random() * 3
    if LP.Character and LP.Character:FindFirstChild("Humanoid") then
        LP.Character.Humanoid.WalkSpeed = capped
    end
end

-- ============================================================
-- [3] Combat — هجوم أوتوماتيك
-- ============================================================
local Combat = {}
Combat.enabled = false
Combat.skills = { "Z", "X", "C", "V" }
Combat.lastFire = 0

local function nearestMob(maxRange)
    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local root = char.HumanoidRootPart
    local best, bestDist = nil, maxRange

    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local hum = v.Humanoid
            if hum.Health > 0 and v ~= char then
                local hrp = v:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d < bestDist then
                        best, bestDist = v, d
                    end
                end
            end
        end
    end
    return best
end

function Combat.tick()
    if not Combat.enabled then return end
    local now = tick()
    if now - Combat.lastFire < 0.12 + math.random() * 0.08 then return end
    Combat.lastFire = now

    local mob = nearestMob(50)
    if not mob then return end
    local hrp = mob:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local key = Combat.skills[math.random(#Combat.skills)]
    if VirtualInputManager then
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        task.wait(0.03)
        VirtualInputManager:SendKeyEvent(false, key, false, game)
    end

    local screenPos = Workspace.CurrentCamera:WorldToViewportPoint(hrp.Position)
    if screenPos.Z > 0 and VirtualUser then
        VirtualUser:ClickButton1(Vector2.new(screenPos.X, screenPos.Y))
    end
end

RunService.Heartbeat:Connect(function()
    Guard.safe(Combat.tick)
end)

-- ============================================================
-- [4] Farm — Bones + Level sync
-- ============================================================
local Farm = {}
Farm.enabled = false

-- جدول البوتات حسب اللفل — Haunted Castle
local BAND = {
    { min = 1975, max = 1999, mob = "Reborn Skeleton", questNpc = "Haunted Castle Quest NPC 1" },
    { min = 2000, max = 2024, mob = "Living Zombie",   questNpc = "Haunted Castle Quest NPC 1" },
    { min = 2025, max = 2049, mob = "Demonic Soul",    questNpc = "Haunted Castle Quest NPC 2" },
    { min = 2050, max = 2074, mob = "Possessed Mummy", questNpc = "Haunted Castle Quest NPC 2" },
}

local function getPlayerLevel()
    local ok, lvl = pcall(function()
        return LP:FindFirstChild("Data") and LP.Data:FindFirstChild("Level") and LP.Data.Level.Value or 0
    end)
    return ok and lvl or 0
end

local function getCurrentBand()
    local lvl = getPlayerLevel()
    for _, b in ipairs(BAND) do
        if lvl >= b.min and lvl <= b.max then
            return b
        end
    end
    -- فوق 2074: ارجع لآخر باند
    if lvl > 2074 then return BAND[4] end
    return nil
end

-- جمع الـ Bones من الأرض
local function collectBones()
    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart

    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and (v.Name:lower():find("bones") or v.Name:lower():find("bone")) then
            local part = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
            if part and (hrp.Position - part.Position).Magnitude < 30 then
                if firetouchinterest then
                    firetouchinterest(hrp, part, 0)
                    task.wait(0.03)
                    firetouchinterest(hrp, part, 1)
                end
            end
        end
    end
end

-- قبول الكويست
local function acceptQuest()
    local band = getCurrentBand()
    if not band then return end
    local remote = ReplicatedStorage:FindFirstChild("QuestEvent", true)
    if remote and remote:IsA("RemoteEvent") then
        remote:FireServer(band.questNpc)
    end
end

task.spawn(function()
    while task.wait(1) do
        if not Farm.enabled then continue end
        Guard.safe(acceptQuest)
        Guard.safe(collectBones)
        Human.delay(2, 3.5)
    end
end)

-- ============================================================
-- [5] الواجهة — GUI
-- ============================================================
local function buildGui()
    local gui = Instance.new("ScreenGui")
    gui.Name = "XK_FF"
    gui.ResetOnSpawn = false
    gui.Parent = LP:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 220, 0, 180)
    frame.Position = UDim2.new(0, 20, 0, 100)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    title.Text = "XK Script"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.Code
    title.TextSize = 16
    title.Parent = frame

    local function makeToggle(label, getSet, y)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -20, 0, 30)
        btn.Position = UDim2.new(0, 10, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.Font = Enum.Font.Code
        btn.TextSize = 14
        btn.Text = label .. ": OFF"
        btn.Parent = frame
        btn.MouseButton1Click:Connect(function()
            local new = not getSet()
            getSet(new)
            btn.Text = label .. (new and ": ON" or ": OFF")
        end)
    end

    makeToggle("Combat", function(v)
        if v ~= nil then Combat.enabled = v end
        return Combat.enabled
    end, 40)

    makeToggle("Farm", function(v)
        if v ~= nil then Farm.enabled = v end
        return Farm.enabled
    end, 80)

    makeToggle("Speed", function(v)
        if v ~= nil then
            if v then Human.safeWalkSpeed(50) else Human.safeWalkSpeed(16) end
        end
        return LP.Character and LP.Character.Humanoid.WalkSpeed > 20
    end, 120)
end

Guard.safe(buildGui)

LP.CharacterAdded:Connect(function()
    Human.delay(1, 2)
    Guard.safe(buildGui)
end)

warn("[XK] Blox Fruits Script Loaded — ABSOLUTE KODE")
