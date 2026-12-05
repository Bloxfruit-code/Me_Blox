--!strict
-- ============================================================
-- Blox Fruits Ultimate Auto Farm XK v3.0
-- Fly + Aimbot + Fast Target Switch
-- ============================================================

if getgenv and getgenv().XK_ULTIMATE_FARM then
    warn("[XK] الأوتو فارم الشامل شغال بالفعل!")
    return
end
if getgenv then getgenv().XK_ULTIMATE_FARM = true end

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
        btn.Text = "God Mode Farm: ON"
        btn.TextColor3 = Color3.fromRGB(0, 255, 0)
        btn.BorderColor3 = Color3.fromRGB(0, 255, 0)
    else
        btn.Text = "God Mode Farm: OFF"
        btn.TextColor3 = Color3.fromRGB(255, 0, 0)
        btn.BorderColor3 = Color3.fromRGB(255, 0, 0)
        if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            LP.Character.HumanoidRootPart.Anchored = false
            LP.Character.HumanoidRootPart.CFrame = CFrame.new(LP.Character.HumanoidRootPart.Position)
        end
    end
end)

-- ============================================================
-- [2] محرك القتال (Aimbot + Fly)
-- ============================================================
local lastAttackTime = 0
local targetMob = nil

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

RunService.Heartbeat:Connect(function()
    if not isFarming then return end

    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    local hum = char.Humanoid
    hum.WalkSpeed = 50

    -- إيجاد الهدف
    targetMob = getNearestEnemy()
    if not targetMob then 
        -- لو مفيش بوت قريب، سيب اللاعب يطير في الهوا أو يقف
        hrp.Velocity = Vector3.new(0, 0, 0)
        return 
    end

    local mobHrp = targetMob:FindFirstChild("HumanoidRootPart")
    if not mobHrp then return end

    local targetPos = mobHrp.Position
    local distance = (targetPos - hrp.Position).Magnitude

    -- [Fly] خلي اللاعب يطير فوق البوت بمسافة 15 متر
    local flyPos = targetPos + Vector3.new(0, 15, 0)
    
    -- نقل اللاعب بسلاسة ناحية البوت (Tween-like) 
    -- بنستخدم BodyVelocity عشان ميتعملهوش طرد بسبب Teleport
    local bodyVel = hrp:FindFirstChild("XK_FlyVel")
    if not bodyVel then
        bodyVel = Instance.new("BodyVelocity")
        bodyVel.Name = "XK_FlyVel"
        bodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bodyVel.Parent = hrp
    end
    
    if distance > 20 then
        -- يطير بسرعة 150 ناحية البوت
        bodyVel.Velocity = (flyPos - hrp.Position).Unit * 150
    else
        -- يثبت فوق البوت بالظبط
        bodyVel.Velocity = (flyPos - hrp.Position) * 5
    end

    -- [Aimbot & Attack] يبص على البوت ويضرب
    if distance < 100 then
        local now = tick()
        if now - lastAttackTime > 0.1 then
            lastAttackTime = now
            
            -- يبص على البوت (Camera lock)
            Workspace.CurrentCamera.CFrame = CFrame.new(Workspace.CurrentCamera.CFrame.Position, targetPos)

            -- ضرب عادي (M1)
            local screenPos = Workspace.CurrentCamera:WorldToViewportPoint(targetPos)
            if screenPos.Z > 0 and VirtualUser then
                VirtualUser:ClickButton1(Vector2.new(screenPos.X, screenPos.Y))
            end
            
            -- تفجير كل السكيلات
            for _, key in ipairs({"Z", "X", "C", "V"}) do
                if VirtualInputManager then
                    VirtualInputManager:SendKeyEvent(true, key, false, game)
                    task.wait(0.03)
                    VirtualInputManager:SendKeyEvent(false, key, false, game)
                end
            end
        end
    end
end)

warn("[XK] God Mode Farm Loaded — ABSOLUTE KODE")
