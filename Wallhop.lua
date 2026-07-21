-- Wallhop Pro - работает на ПК и телефоне
-- Автоматический wallhop при движении вперёд у стены

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local wallhopEnabled = false
local isMovingForward = false
local touchStartPos = nil

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "WallhopGUI"
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 180, 0, 50)
frame.Position = UDim2.new(0.5, -90, 0.8, 0)
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 30)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 3
frame.BorderColor3 = Color3.fromRGB(0, 180, 255)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 16)
title.Position = UDim2.new(0, 0, 0, 2)
title.BackgroundTransparency = 1
title.Text = "🏃 Wallhop Pro"
title.TextColor3 = Color3.fromRGB(200, 200, 255)
title.TextSize = 11
title.Font = Enum.Font.SourceSansBold
title.Parent = frame

local button = Instance.new("TextButton")
button.Size = UDim2.new(1, -10, 1, -20)
button.Position = UDim2.new(0, 5, 0, 18)
button.BackgroundColor3 = Color3.fromRGB(40, 40, 70)
button.BorderSizePixel = 2
button.BorderColor3 = Color3.fromRGB(0, 180, 255)
button.Text = "🔘 ВЫКЛ"
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 16
button.Font = Enum.Font.SourceSansBold
button.Parent = frame

-- Статус
local status = Instance.new("TextLabel")
status.Size = UDim2.new(0, 30, 0, 14)
status.Position = UDim2.new(1, -35, 0, 2)
status.BackgroundTransparency = 1
status.Text = "⚪"
status.TextColor3 = Color3.fromRGB(100, 100, 100)
status.TextSize = 14
status.Parent = frame

-- Функция wallhop
local function doWallhop()
    if not wallhopEnabled or not character or not humanoid or not rootPart then return end
    if humanoid.FloorMaterial == Enum.Material.Air then return end
    
    -- Проверка движения вперёд
    if not isMovingForward then return end
    
    -- Проверка стены перед персонажем
    local rayOrigin = rootPart.Position + Vector3.new(0, 1, 0)
    local rayDirection = rootPart.CFrame.LookVector * 3.5
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Blacklist
    rayParams.FilterDescendantsInstances = {character}
    
    local hit = workspace:Raycast(rayOrigin, rayDirection, rayParams)
    
    if hit then
        -- Визуальный эффект при стене
        local dist = (hit.Position - rayOrigin).Magnitude
        if dist < 3 then
            -- Дёргаем в сторону + прыжок
            local side = rootPart.CFrame.RightVector
            rootPart.CFrame = rootPart.CFrame + side * 0.3
            
            humanoid.Jump = true
            task.wait(0.06)
            humanoid.Jump = false
            
            -- Добавляем скорость в сторону стены
            local vel = Instance.new("BodyVelocity")
            vel.MaxForce = Vector3.new(1000, 0, 1000)
            vel.Velocity = rootPart.CFrame.LookVector * 25 + Vector3.new(0, 5, 0)
            vel.Parent = rootPart
            task.wait(0.15)
            vel:Destroy()
        end
    end
end

-- Функция для мобильного управления
local function handleMobileTouch(input, isBeginning)
    if not wallhopEnabled then return end
    if isBeginning then
        touchStartPos = input.Position
    else
        if touchStartPos then
            local delta = input.Position - touchStartPos
            -- Если палец движется вверх (вперёд на телефоне)
            if delta.Y < -20 then
                isMovingForward = true
            else
                isMovingForward = false
            end
        end
    end
end

-- Переключение
button.MouseButton1Click:Connect(function()
    wallhopEnabled = not wallhopEnabled
    button.Text = wallhopEnabled and "🔘 ВКЛ" or "🔘 ВЫКЛ"
    button.BackgroundColor3 = wallhopEnabled and Color3.fromRGB(0, 120, 60) or Color3.fromRGB(40, 40, 70)
    status.Text = wallhopEnabled and "🟢" or "⚪"
    status.TextColor3 = wallhopEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(100, 100, 100)
    frame.BorderColor3 = wallhopEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(0, 180, 255)
end)

-- ПК управление (W + Shift)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.W then
        isMovingForward = true
    end
    if input.KeyCode == Enum.KeyCode.LeftShift and wallhopEnabled then
        -- ShiftLock эффект: поворачиваем камеру для wallhop
        local camera = workspace.CurrentCamera
        if camera and humanoid.FloorMaterial == Enum.Material.Air then
            local newCF = camera.CFrame * CFrame.Angles(0, math.rad(25), 0)
            TweenService:Create(camera, TweenInfo.new(0.1), {CFrame = newCF}):Play()
        end
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.W then
        isMovingForward = false
    end
end)

-- Мобильное управление
UserInputService.TouchEnabled = true
UserInputService.TouchStarted:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    handleMobileTouch(input, true)
end)

UserInputService.TouchMoved:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    handleMobileTouch(input, false)
end)

UserInputService.TouchEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    isMovingForward = false
    touchStartPos = nil
end)

-- Основной цикл (wallhop выполняется только при движении вперёд)
RunService.Heartbeat:Connect(function()
    if wallhopEnabled then
        doWallhop()
    end
end)

-- Обновление персонажа
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
end)

-- Очистка
player.PlayerRemoving:Connect(function()
    screenGui:Destroy()
end)
