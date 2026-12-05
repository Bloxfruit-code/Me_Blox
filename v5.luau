--!strict
-- ============================================================
-- Blox Fruits Full Auto Level Farm XK v2.2
-- ============================================================

if getgenv and getgenv().XK_AUTO_FARM then
    warn("[XK] الأوتو فارم شغال بالفعل!")
    return
end
if getgenv then getgenv().XK_AUTO_FARM = true end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local isFarming = true

-- ============================================================
-- [1] واجهة صغيرة (Mini GUI)
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "XK_AutoFarm_GUI"
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 160, 0, 40)
btn.Position = UDim2.new(0.5, -80, 0, 50)
btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
btn.BorderColor3 = Color3.fromRGB(0, 255, 0)
btn.BorderSizePixel = 2
btn.Text = "Auto Farm: ON"
btn.TextColor3 = Color3.fromRGB(0, 255, 0)
btn.Font = Enum.Font.Code
btn.TextSize = 16
btn.Parent = gui

-- تحريك الزرار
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
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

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
        if LP.Character and LP.Character:FindFirstChild("Humanoid") then
            LP.Character.Humanoid:MoveTo(LP.Character.HumanoidRootPart.Position)
        end
    end
end)

-- ============================================================
-- [2] محرك القتال والحركة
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
    local hum = char.Humanoid
    hum.WalkSpeed = 45 -- السرعة ثابتة عشان ميتطردش

    local mob = getNearestEnemy()
    if not mob then return end

    local hrp = char.HumanoidRootPart
    local mobHrp = mob.HumanoidRootPart
    local dist = (mobHrp.Position - hrp.Position).Magnitude

    -- لو المسافة بعيدة، يتحرك ناحيته
    if dist > 5 then
        hum:MoveTo(mobHrp.Position)
    else
        -- لو قريب، يضرب
        local now = tick()
        if now - lastAttackTime > 0.1 then
            lastAttackTime = now
            
            -- ضرب عادي (M1)
            local screenPos = Workspace.CurrentCamera:WorldToViewportPoint(mobHrp.Position)
            if screenPos.Z > 0 and VirtualUser then
                VirtualUser:ClickButton1(Vector2.new(screenPos.X, screenPos.Y))
            end
            
            -- ضرب سكيلات
            for _, key in ipairs({"Z", "X", "C"}) do
                if VirtualInputManager then
                    VirtualInputManager:SendKeyEvent(true, key, false, game)
                    task.wait(0.05)
                    VirtualInputManager:SendKeyEvent(false, key, false, game)
                end
            end
        end
    end
end)

warn("[XK] Auto Farm v2.2 Loaded — ABSOLUTE KODE")
