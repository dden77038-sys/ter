-- Китайская шляпа Visual + Хаб (полностью рабочий)
-- Для Roblox Executor

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local head = character:WaitForChild("Head")

local hatEnabled = false
local hatPart = nil
local colorLoop = nil
local starLoop = nil

-- ==================== ФУНКЦИИ ВИЗУАЛА ====================

local function createHat()
    if hatPart then hatPart:Destroy() end
    
    hatPart = Instance.new("Part")
    hatPart.Name = "ChineseHat"
    hatPart.Size = Vector3.new(3.2, 0.7, 3.2)
    hatPart.Shape = Enum.PartType.Cylinder
    hatPart.Material = Enum.Material.Neon
    hatPart.Transparency = 0.35          -- полупрозрачная
    hatPart.CanCollide = false
    hatPart.Anchored = false
    hatPart.Parent = character
    
    -- Позиция шляпы над головой
    hatPart.CFrame = head.CFrame * CFrame.new(0, 1.35, 0)
    
    -- Прикрепляем к голове
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = head
    weld.Part1 = hatPart
    weld.Parent = hatPart
end

local function startRainbow()
    if colorLoop then task.cancel(colorLoop) end
    
    colorLoop = task.spawn(function()
        local hue = 0
        while hatEnabled and hatPart and hatPart.Parent do
            hue = (hue + 0.007) % 1
            hatPart.Color = Color3.fromHSV(hue, 0.95, 1)  -- ровный перелив
            task.wait(0.025)
        end
    end)
end

local function spawnStar()
    if not head or not head.Parent then return end
    
    local star = Instance.new("Part")
    star.Name = "Star"
    star.Size = Vector3.new(0.18, 0.18, 0.18)
    star.Shape = Enum.PartType.Ball
    star.Material = Enum.Material.Neon
    star.Color = Color3.fromHSV(math.random(), 0.7, 1)
    star.Transparency = 0.2
    star.CanCollide = false
    star.Anchored = true
    
    -- Случайная позиция вокруг головы (смещение вверх)
    local radius = 3.8
    local theta = math.random() * math.pi * 2
    local phi = math.random() * math.pi * 0.65
    local x = radius * math.sin(phi) * math.cos(theta)
    local z = radius * math.sin(phi) * math.sin(theta)
    local y = radius * math.cos(phi) + 1.5
    
    star.Position = head.Position + Vector3.new(x, y, z)
    star.Parent = workspace
    
    -- Свечение звёздочки
    local light = Instance.new("PointLight")
    light.Color = star.Color
    light.Brightness = 2
    light.Range = 5
    light.Parent = star
    
    -- Полёт вверх + исчезновение
    local flyHeight = 7 + math.random(0, 5)
    local tweenInfo = TweenInfo.new(1.6 + math.random() * 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local goal = {
        Position = star.Position + Vector3.new(math.random(-1,1) * 0.8, flyHeight, math.random(-1,1) * 0.8),
        Transparency = 1
    }
    
    local tween = TweenService:Create(star, tweenInfo, goal)
    tween:Play()
    
    tween.Completed:Connect(function()
        if star and star.Parent then star:Destroy() end
    end)
end

local function startStars()
    if starLoop then task.cancel(starLoop) end
    
    starLoop = task.spawn(function()
        while hatEnabled do
            spawnStar()
            if math.random() > 0.65 then
                task.wait(0.03)
                spawnStar()
            end
            task.wait(0.07)
        end
    end)
end

local function toggleVisual()
    hatEnabled = not hatEnabled
    
    if hatEnabled then
        createHat()
        startRainbow()
        startStars()
    else
        if hatPart then
            hatPart:Destroy()
            hatPart = nil
        end
        if colorLoop then task.cancel(colorLoop) colorLoop = nil end
        if starLoop then task.cancel(starLoop) starLoop = nil end
    end
end

-- ==================== ХАБ (GUI) ====================

local playerGui = LocalPlayer:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ChineseHatHub"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Кнопка открытия/закрытия хаба (всегда видна)
local toggleHubBtn = Instance.new("TextButton")
toggleHubBtn.Size = UDim2.new(0, 90, 0, 42)
toggleHubBtn.Position = UDim2.new(0, 12, 0, 12)
toggleHubBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 55)
toggleHubBtn.TextColor3 = Color3.fromRGB(255, 215, 0)
toggleHubBtn.Text = "☯ ХАБ"
toggleHubBtn.Font = Enum.Font.GothamBold
toggleHubBtn.TextSize = 20
toggleHubBtn.Parent = screenGui

local cornerHub = Instance.new("UICorner")
cornerHub.CornerRadius = UDim.new(0, 10)
cornerHub.Parent = toggleHubBtn

-- Главное окно хаба
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 320, 0, 220)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -110)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 38)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.Parent = screenGui

local cornerMain = Instance.new("UICorner")
cornerMain.CornerRadius = UDim.new(0, 14)
cornerMain.Parent = mainFrame

-- Заголовок
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 55)
titleLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 75)
titleLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
titleLabel.Text = "🌟 Китайская Шляпа Visual"
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 22
titleLabel.Parent = mainFrame

local cornerTitle = Instance.new("UICorner")
cornerTitle.CornerRadius = UDim.new(0, 14)
cornerTitle.Parent = titleLabel

-- Статус
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 32)
statusLabel.Position = UDim2.new(0, 10, 0, 65)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
statusLabel.Text = "Статус: Выключено"
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 17
statusLabel.Parent = mainFrame

-- Кнопка Вкл/Выкл визуал
local visualBtn = Instance.new("TextButton")
visualBtn.Size = UDim2.new(0.82, 0, 0, 52)
visualBtn.Position = UDim2.new(0.09, 0, 0, 105)
visualBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 80)
visualBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
visualBtn.Text = "ВКЛЮЧИТЬ ВИЗУАЛ"
visualBtn.Font = Enum.Font.GothamBold
visualBtn.TextSize = 19
visualBtn.Parent = mainFrame

local cornerVisual = Instance.new("UICorner")
cornerVisual.CornerRadius = UDim.new(0, 10)
cornerVisual.Parent = visualBtn

-- Кнопка прикрыть хаб
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0.82, 0, 0, 42)
closeBtn.Position = UDim2.new(0.09, 0, 0, 165)
closeBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Text = "ПРИКРЫТЬ ХАБ"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 17
closeBtn.Parent = mainFrame

local cornerClose = Instance.new("UICorner")
cornerClose.CornerRadius = UDim.new(0, 10)
cornerClose.Parent = closeBtn

-- Функция перетаскивания хаба
local function makeDraggable(frame)
    local dragging = false
    local dragStart, startPos
    
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    
    frame.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    frame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

makeDraggable(mainFrame)

-- Логика кнопок
toggleHubBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = not mainFrame.Visible
end)

visualBtn.MouseButton1Click:Connect(function()
    toggleVisual()
    
    if hatEnabled then
        visualBtn.Text = "ВЫКЛЮЧИТЬ ВИЗУАЛ"
        visualBtn.BackgroundColor3 = Color3.fromRGB(170, 40, 40)
        statusLabel.Text = "Статус: Включено ✨"
        statusLabel.TextColor3 = Color3.fromRGB(100, 255, 120)
    else
        visualBtn.Text = "ВКЛЮЧИТЬ ВИЗУАЛ"
        visualBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 80)
        statusLabel.Text = "Статус: Выключено"
        statusLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
end)

-- Восстановление после смерти персонажа
LocalPlayer.CharacterAdded:Connect(function(newChar)
    character = newChar
    head = character:WaitForChild("Head")
    
    if hatEnabled then
        task.wait(0.8)
        createHat()
        startRainbow()
        startStars()
    end
end)

print("✅ Китайская шляпа Visual загружена! Нажми кнопку ☯ ХАБ")
