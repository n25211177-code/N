-- AKENO CLIENT - TRIGGERBOT С АВТОСТРЕЛЬБОЙ БЕЗ КД

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- SETTINGS
local Aimbot = false
local Triggerbot = false
local ESP = false
local Speed = false
local BunnyHop = false

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AkenoUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

-- ПРОВЕРКА ВИДИМОСТИ
local function CanSeeTarget(targetHead, playerHRP)
    if not targetHead or not playerHRP then return false end
    
    local rayOrigin = playerHRP.Position + Vector3.new(0, 3, 0)
    local rayTarget = targetHead.Position
    local rayDirection = (rayTarget - rayOrigin)
    local rayDistance = rayDirection.Magnitude
    
    if rayDistance == 0 then return false end
    
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Blacklist
    rayParams.FilterDescendantsInstances = {player.Character}
    
    local result = Workspace:Raycast(rayOrigin, rayDirection.Unit * rayDistance, rayParams)
    
    if result then
        if result.Instance:IsDescendantOf(targetHead.Parent) then
            return true
        end
        return false
    end
    
    return true
end

-- GET CLOSEST ENEMY
local function GetClosestEnemy()
    local closest = nil
    local closestDist = 500
    
    for _, enemy in pairs(Players:GetPlayers()) do
        if enemy ~= player and enemy.Character then
            local enemyHRP = enemy.Character:FindFirstChild("HumanoidRootPart")
            local enemyHead = enemy.Character:FindFirstChild("Head")
            local humanoid = enemy.Character:FindFirstChild("Humanoid")
            
            if enemyHRP and enemyHead and humanoid and humanoid.Health > 0 then
                if player.Character then
                    local playerHRP = player.Character:FindFirstChild("HumanoidRootPart")
                    if playerHRP then
                        local distance = (playerHRP.Position - enemyHRP.Position).Magnitude
                        
                        if distance < closestDist and CanSeeTarget(enemyHead, playerHRP) then
                            closestDist = distance
                            closest = enemy
                        end
                    end
                end
            end
        end
    end
    
    return closest
end

-- ПРОВЕРКА ЧТО ВРАГ В ПРИЦЕЛЕ
local function IsTargetInCrosshair(targetHead, head)
    if not targetHead or not head then return false end
    
    local screenPos, onScreen = camera:WorldToScreenPoint(targetHead.Position)
    
    if not onScreen then return false end
    
    local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
    
    -- ЕСЛИ ВРАГ В ЦЕНТРЕ ЭКРАНА (РАДИУС 50 ПИКСЕЛЬ)
    return distance < 50
end

-- BUTTONS
local function CreateButton(text, position, callback)
    local btn = Instance.new("TextButton")
    btn.Text = text
    btn.Size = UDim2.new(0, 75, 0, 60)
    btn.Position = position
    btn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 10
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 2
    btn.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn
    
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local btn1 = CreateButton("🎯 AIM\nOFF", UDim2.new(0, 15, 1, -320), function()
    Aimbot = not Aimbot
    btn1.Text = Aimbot and "🎯 AIM\nON" or "🎯 AIM\nOFF"
    btn1.BackgroundColor3 = Aimbot and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
end)

local btn2 = CreateButton("🔫 TRIG\nOFF", UDim2.new(0, 15, 1, -250), function()
    Triggerbot = not Triggerbot
    btn2.Text = Triggerbot and "🔫 TRIG\nON" or "🔫 TRIG\nOFF"
    btn2.BackgroundColor3 = Triggerbot and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
end)

local btn3 = CreateButton("👁 ESP\nOFF", UDim2.new(0, 15, 1, -180), function()
    ESP = not ESP
    btn3.Text = ESP and "👁 ESP\nON" or "👁 ESP\nOFF"
    btn3.BackgroundColor3 = ESP and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
end)

local btn4 = CreateButton("⚡ SPEED\nOFF", UDim2.new(0, 15, 1, -110), function()
    Speed = not Speed
    btn4.Text = Speed and "⚡ SPEED\nON" or "⚡ SPEED\nOFF"
    btn4.BackgroundColor3 = Speed and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
end)

local btn5 = CreateButton("🐰 BHOP\nOFF", UDim2.new(0, 100, 1, -320), function()
    BunnyHop = not BunnyHop
    btn5.Text = BunnyHop and "🐰 BHOP\nON" or "🐰 BHOP\nOFF"
    btn5.BackgroundColor3 = BunnyHop and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
end)

print("✓ AKENO LOADED")

-- MAIN LOOP
RunService.RenderStepped:Connect(function()
    if not player.Character then return end
    
    local char = player.Character
    local humanoid = char:FindFirstChild("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    
    if not humanoid or not hrp or not head then return end
    
    -- SPEED
    if Speed then
        humanoid.WalkSpeed = 100
    else
        humanoid.WalkSpeed = 16
    end
    
    -- BUNNY HOP
    if BunnyHop then
        if humanoid:GetState() == Enum.HumanoidStateType.Landed or humanoid:GetState() == Enum.HumanoidStateType.Running then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
    
    -- AIMBOT
    if Aimbot then
        local target = GetClosestEnemy()
        
        if target and target.Character then
            local targetHead = target.Character:FindFirstChild("Head")
            if targetHead then
                camera.CFrame = CFrame.lookAt(head.Position, targetHead.Position)
                hrp.CFrame = CFrame.lookAt(hrp.Position, targetHead.Position)
            end
        end
    end
    
    -- TRIGGERBOT - АВТОСТРЕЛЯНИЕ БЕЗ КД
    if Triggerbot then
        local target = GetClosestEnemy()
        
        if target and target.Character then
            local targetHead = target.Character:FindFirstChild("Head")
            local targetHRP = target.Character:FindFirstChild("HumanoidRootPart")
            
            if targetHead and targetHRP then
                -- ПРОВЕРЯЕМ ЧТО ВРАГ В ПРИЦЕЛЕ (ЦЕНТР ЭКРАНА)
                if IsTargetInCrosshair(targetHead, head) then
                    -- СТРЕЛЯЕМ БЕЗ КУЛДАУНА - КАЖДЫЙ КАДР
                    local shootEvent = game:GetService("ReplicatedStorage"):FindFirstChild("Shoot")
                    if shootEvent then
                        shootEvent:FireServer(targetHRP, true)
                    end
                end
            end
        end
    end
    
    -- ESP
    if ESP then
        for _, enemy in pairs(Players:GetPlayers()) do
            if enemy ~= player and enemy.Character then
                local head = enemy.Character:FindFirstChild("Head")
                if head then
                    local existing = head:FindFirstChild("ESPLabel")
                    if not existing then
                        local billboard = Instance.new("BillboardGui")
                        billboard.Name = "ESPLabel"
                        billboard.Parent = head
                        billboard.Size = UDim2.new(2, 0, 1, 0)
                        billboard.MaxDistance = 300
                        
                        local label = Instance.new("TextLabel")
                        label.Parent = billboard
                        label.BackgroundTransparency = 1
                        label.TextSize = 14
                        label.Font = Enum.Font.GothamBold
                        label.TextColor3 = Color3.fromRGB(255, 0, 0)
                    end
                    
                    local label = existing:FindFirstChildOfClass("TextLabel")
                    if label then
                        label.Text = enemy.Name
                    end
                end
            end
        end
    end
end)

print("✓ AKENO v11.0 - TRIGGERBOT WITH AUTO FIRE NO COOLDOWN")
