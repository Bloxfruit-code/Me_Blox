--!strict
-- ============================================================
-- Blox Fruits Full Auto Level Farm XK v2.1
-- Mini GUI: Auto Farm ON/OFF
-- ============================================================

if getgenv and getgenv().XK_AUTO_FARM then
    warn("[XK] الأوتو فارم شغال بالفعل!")
    return
end
if getgenv then getgenv().XK_AUTO_FARM = true end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local LP = Players.LocalPlayer

local isFarming = true -- يشتغل أوتوماتيك أول ما يفتح

-- ============================================================
-- [1] واجهة صغيرة (Mini GUI)
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "XK_AutoFarm_GUI"
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 160, 0, 40)
btn.Position = UDim2.new(0.5, -80, 0, 50) -- في نص الشاشة فوق
btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
btn.BorderColor3 = Color3.fromRGB(0, 255, 0)
btn.BorderSizePixel = 2
btn.Text = "Auto Farm: ON"
btn.TextColor3 = Color3.fromRGB(0, 255, 0)
btn.Font = Enum.Font.Code
btn.TextSize = 16
btn.Parent = gui

-- كود تحريك الزرار (عشان متبقاش ثابتة في وشك)
local dragging, dragInput, dragStart, startPos
btn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = btn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
btn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- لما تدوس على الزرار
btn.MouseButton1Click:Connect(function()
    isFarming = not isFarming
    if isFarming then
        btn.Text = "Auto Farm: ON"
        btn.TextColor3 = Color3.fromRGB(0, 255, 0)
        btn.BorderColor3 = Color3.fromRGB(0, 255, 0)
    else
        btn.Text = "Auto Farm: OFF"
        btn.TextColor3 = Color3.fromRGB(255, 0, 0)
        btn.BorderColor3 = Color3.fromRGB(255, 0, 0)
        -- نوقف حركة اللاعب
        if LP.Character and LP.Character:FindFirstChild("Humanoid") then
            LP.Character.Humanoid:MoveTo(LP.Character.HumanoidRootPart.Position)
        end
    end
end)

-- ============================================================
-- [2] إعدادات الحركة (عشان ميتطردش)
-- ============================================================
RunService.Heartbeat:Connect(function()
    if not isFarming then return end
    local char = LP.Character
    if char and char:FindFirstChild("Humanoid") then
        if char.Humanoid.WalkSpeed < 20 then
            char.Humanoid.WalkSpeed = 45 + math.random() * 5
        end
    end
end)

-- ============================================================
-- [3] محرك القتال التلقائي
-- ============================================================
local lastAttackTime = 0

local function getNearestEnemy()
    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local myPos = char.HumanoidRootPart.Position
    local closestDist = 150
    local bestMob = nil

    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") then
            local hum = v.Humanoid
            if hum.Health > 0 and v ~= char and not Players:GetPlayerFromCharacter(v) then
                local dist = (v.HumanoidRootPart.Position - myPos).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    bestMob = v
                end
            end
        end
    end
    return bestMob
end

RunService.Heartbeat:Connect(function()
    if not isFarming then return end

    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end

    local mob = getNearestEnemy()
    if not mob then return end

    local hrp = char.HumanoidRootPart
    local mobHrp = mob.HumanoidRootPart
    local dist = (mobHrp.Position - hrp.Position).Magnitude

    if dist > 15 then
        if char.Humanoid.MoveDirection.Magnitude == 0 then
            char.Humanoid:MoveTo(mobHrp.Position)
        end
    end

    if dist <= 50 then
        local now = tick()
        if now - lastAttackTime > 0.15 then
            lastAttackTime = now
            
            local screenPos = Workspace.CurrentCamera:WorldToViewportPoint(mobHrp.Position)
            if screenPos.Z > 0 and VirtualUser then
                VirtualUser:ClickButton1(Vector2.new(screenPos.X, screenPos.Y))
            end
            
            local skills = { "Z", "X", "C", "V" }
            local key = skills[math.random(#skills)]
            if VirtualInputManager then
                VirtualInputManager:SendKeyEvent(true, key, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, key, false, game)
            end
        end
    end
end)

-- ============================================================
-- [4] قبول الكويستات التلقائي
-- ============================================================
task.spawn(function()
    while task.wait(2) do
        if not isFarming then continue end
        local remote = ReplicatedStorage:FindFirstChild("QuestEvent", true)
        if remote and remote:IsA("RemoteEvent") then
            if firetouchinterest then
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if v:IsA("Model") and v.Name:lower():find("quest") then
                        local part = v:FindFirstChildWhichIsA("BasePart")
                        local char = LP.Character
                        if part and char and char:FindFirstChild("HumanoidRootPart") then
                            if (char.HumanoidRootPart.Position - part.Position).Magnitude < 15 then
                                firetouchinterest(char.HumanoidRootPart, part, 0)
                                task.wait(0.05)
                                firetouchinterest(char.HumanoidRootPart, part, 1)
                            end
                        end
                    end
                end
            end
        end
    end
end)

warn("[XK] Auto Farm GUI Loaded — ABSOLUTE KODE")
