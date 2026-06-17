-- Загрузка стабильной мобильной библиотеки интерфейса
local KavoLibrary = loadstring(game:HttpGet("https://githubusercontent.com"))()
local Window = KavoLibrary.CreateLib("MOBILE HUB", "DarkTheme")

-- Создание вкладки меню
local MainTab = Window:NewTab("Main")
local MainSection = MainTab:NewSection("Aimbot & ESP")

-- Сервисы Roblox
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")

-- Настройки функций
local espEnabled = false
local aimbotEnabled = false
local fovRadius = 100

-- Простая UI-окружность для FOV (без крашащих функций)
local FOVCircle = Instance.new("Frame")
FOVCircle.Name = "SafeFOVCircle"
FOVCircle.Parent = LocalPlayer:WaitForChild("PlayerGui")
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FOVCircle.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
FOVCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FOVCircle.BackgroundTransparency = 0.95
FOVCircle.Visible = false

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVCircle

-- Функция проверки стен (Raycast)
local function isVisible(targetPart)
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Head") then return false end
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin)
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent}
    raycastParams.IgnoreWater = true
    
    local raycastResult = workspace:Raycast(origin, direction, raycastParams)
    return raycastResult == nil
end

-- Поиск ближайшего видимого игрока
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local head = player.Character.Head
            local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
            
            if onScreen then
                local distanceToMouse = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
                if distanceToMouse < shortestDistance and distanceToMouse <= fovRadius then
                    if isVisible(head) then -- Проверка на стены
                        shortestDistance = distanceToMouse
                        closestPlayer = player
                    end
                end
            end
        end
    end
    return closestPlayer
end

-- Цикл Аимбота
RunService.RenderStepped:Connect(function()
    if aimbotEnabled then
        local target = getClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
        end
    end
end)

-- Функция создания ESP
local function createESP(player)
    if player == LocalPlayer then return end
    
    local function applyESP(character)
        if not character then return end
        if character:FindFirstChild("ESPHighlight") then character.ESPHighlight:Destroy() end
        if character:FindFirstChild("ESPTag") then character.ESPTag:Destroy() end
        
        local highlight = Instance.new("Highlight")
        highlight.Name = "ESPHighlight"
        highlight.Parent = character
        highlight.FillColor = Color3.fromRGB(255, 0, 0)
        highlight.FillTransparency = 0.5
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Enabled = espEnabled
        
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESPTag"
        billboard.Size = UDim2.new(0, 100, 0, 30)
        billboard.AlwaysOnTop = true
        billboard.Adornee = character:WaitForChild("Head", 5) or character.PrimaryPart
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.Enabled = espEnabled
        billboard.Parent = character
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.Font = Enum.Font.SourceSansBold
        label.TextSize = 14
        label.Parent = billboard
        
        local connection
        connection = RunService.RenderStepped:Connect(function()
            if not character or not character:Parent() or not billboard or not billboard.Parent then
                connection:Disconnect()
                return
            end
            if espEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and character:FindFirstChild("HumanoidRootPart") then
                local dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - character.HumanoidRootPart.Position).Magnitude)
                label.Text = player.Name .. " [" .. dist .. "m]"
            end
        end)
    end
    
    if player.Character then applyESP(player.Character) end
    player.CharacterAdded:Connect(applyESP)
end

-- КНОПКИ В МЕНЮ
MainSection:NewToggle("Включить ESP (Стены + Дистанция)", "Подсвечивает игроков", function(state)
    espEnabled = state
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            if p.Character:FindFirstChild("ESPHighlight") then p.Character.ESPHighlight.Enabled = state end
            if p.Character:FindFirstChild("ESPTag") then p.Character.ESPTag.Enabled = state end
        end
    end
end)

MainSection:NewToggle("Включить Аимбот", "Целится только в тех, кто не за стеной", function(state)
    aimbotEnabled = state
    FOVCircle.Visible = state
end)

MainSection:NewSlider("Размер круга FOV", "Настройка радиуса захвата аима", 250, 40, function(v)
    fovRadius = v
    FOVCircle.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
end)

-- Авто-настройка для заходящих игроков
for _, player in ipairs(Players:GetPlayers()) do createESP(player) end
Players.PlayerAdded:Connect(create
