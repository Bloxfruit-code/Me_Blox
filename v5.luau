--!strict
-- ============================================================
-- Blox Fruits God Mode Farm XK v3.4 (Hyper M1)
-- ============================================================

if getgenv and getgenv().XK_ULTIMATE_FARM then
    warn("[XK] الأوتو فارم الشامل شغال بالفعل!")
    return
end
if getgenv then getgenv().XK_ULTIMATE_FARM = true end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local isFarming = true
local flyVelocity = nil
local targetMob = nil

-- ============================================================
-- [1] واجهة صغيرة (Mini GUI)
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "XK_UltimateFarm_GUI"
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 180, 0, 40)
btn.Position = UDim2.new(0.5, -90, 0, 50)
btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
btn.BorderColor3 = Color3.fromRGB(0, 255, 0)
btn.BorderSizePixel = 2
btn.Text = "God Mode Farm: ON"
btn.TextColor3 = Color3.fromRGB(0, 255, 0)
btn.Font = Enum.Font.Code
btn.TextSize = 16
btn.Parent = gui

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
        btn.Text = "God Mode Farm: ON"
        btn.TextColor3 = Color3.fromRGB(0, 255, 0)
        btn.BorderColor3 = Color3.fromRGB(0, 255, 0)
    else
        btn.Text = "God Mode Farm: OFF"
        btn.TextColor3 = Color3.fromRGB(255, 0, 0)
        btn.BorderColor3 = Color3.fromRGB(255, 0, 0)
        
        local char = LP.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart
            if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
            hrp.Velocity = Vector3.new(0, 0, 0)
            hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        end
    end
end)

-- ============================================================
-- [2] محرك القتال (Hyper M1)
-- ============================================================
local function getNearestEnemy()
    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local myPos = char.HumanoidRootPart.Position
    local closestDist = 200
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

-- استخدام RenderStepped عشان يضرب في كل فريم (60 FPS)
RunService.RenderStepped:Connect(function()
    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    local hrp = char.HumanoidRootPart
    local hum = char.Humanoid

    if not isFarming then
        if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
        return 
    end

    hum.WalkSpeed = 50

    targetMob = getNearestEnemy()
    if not targetMob then 
        if flyVelocity then flyVelocity.Velocity = Vector3.new(0,0,0) end
        return 
    end

    local mobHrp = targetMob:FindFirstChild("HumanoidRootPart")
    if not mobHrp then return end

    local targetPos = mobHrp.Position
    local distance = (targetPos - hrp.Position).Magnitude

    -- Fly Setup
    if not flyVelocity or flyVelocity.Parent ~= hrp then
        if flyVelocity then flyVelocity:Destroy() end
        flyVelocity = Instance.new("BodyVelocity")
        flyVelocity.Name = "XK_FlyVel"
        flyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        flyVelocity.Parent = hrp
    end

    local flyPos = targetPos + Vector3.new(0, 10, 0)
    if distance > 15 then
        flyVelocity.Velocity = (flyPos - hrp.Position).Unit * 200
    else
        flyVelocity.Velocity = (flyPos - hrp.Position) * 10
    end

    -- [الضرب الصاروخي] 
    if distance < 60 then
        -- الكاميرا بتقفل على البوت عشان الضربة تيجي في وشه
        Workspace.CurrentCamera.CFrame = CFrame.new(Workspace.CurrentCamera.CFrame.Position, targetPos)
        
        -- ضربة ماوس حقيقية في نص الشاشة (بدون أي تأخير)
        if VirtualInputManager then
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
        elseif VirtualUser then
            local screenPos = Workspace.CurrentCamera:WorldToViewportPoint(targetPos)
            VirtualUser:ClickButton1(Vector2.new(screenPos.X, screenPos.Y))
        end
    end
end)

warn("[XK] God Mode Farm v3.4 Loaded — Hyper M1 Active")
