--[[
    xf5 Hub para Roblox
    - Toggle Desync (ativar/desativar)
    - ESP customizável (cor e range)
    - Super Pulo e Pulo Infinito
    - Encontrar jogadores com Brainrots > 10M
--]]

-- Serviços
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

-- Variáveis de controle
local desyncEnabled = false
local espEnabled = false
local superJumpEnabled = false
local infJumpEnabled = false
local connections = {}

-- Configs customizáveis
local espColor = Color3.fromRGB(0, 190, 255) -- Cor customizável do ESP
local espRange = 400 -- Range do ESP em studs (customizável)
local superJumpPower = 120 -- Super pulo
local normalJumpPower = 50 -- Valor padrão

-- Função de desync (simulação)
local function toggleDesync(state)
    if state then
        connections["desync"] = RunService.RenderStepped:Connect(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = LocalPlayer.Character.HumanoidRootPart
                hrp.CFrame = hrp.CFrame * CFrame.new(math.random(-5,5),0,math.random(-5,5))
            end
        end)
    else
        if connections["desync"] then
            connections["desync"]:Disconnect()
            connections["desync"] = nil
        end
    end
end

-- Função de ESP
local espObjects = {}

local function createESP(player)
    if player == LocalPlayer then return end
    if not player.Character or not player.Character:FindFirstChild("Head") then return end
    if player.Character.Head:FindFirstChild("ESP") then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP"
    billboard.Size = UDim2.new(0,100,0,40)
    billboard.Adornee = player.Character.Head
    billboard.AlwaysOnTop = true
    billboard.Parent = player.Character.Head

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,0,1,0)
    label.BackgroundTransparency = 1
    label.Text = player.Name
    label.TextColor3 = espColor
    label.TextStrokeTransparency = 0.5
    label.Parent = billboard

    espObjects[player] = {billboard, label}
end

local function removeESP(player)
    if espObjects[player] then
        local b = espObjects[player][1]
        if b then b:Destroy() end
        espObjects[player] = nil
    end
end

local function updateESP()
    for player, obj in pairs(espObjects) do
        if player.Character and player.Character:FindFirstChild("Head") then
            local dist = (player.Character.Head.Position - LocalPlayer.Character.Head.Position).Magnitude
            obj[1].Enabled = dist <= espRange
        end
    end
end

local function toggleESP(state)
    espEnabled = state
    if state then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                createESP(player)
            end
        end
        connections["espAdd"] = Players.PlayerAdded:Connect(function(player)
            player.CharacterAdded:Connect(function()
                wait(1)
                if espEnabled then
                    createESP(player)
                end
            end)
        end)
        connections["espRemove"] = Players.PlayerRemoving:Connect(function(player)
            removeESP(player)
        end)
        connections["espUpdate"] = RunService.RenderStepped:Connect(function()
            updateESP()
        end)
    else
        for player, _ in pairs(espObjects) do
            removeESP(player)
        end
        if connections["espAdd"] then connections["espAdd"]:Disconnect() end
        if connections["espRemove"] then connections["espRemove"]:Disconnect() end
        if connections["espUpdate"] then connections["espUpdate"]:Disconnect() end
    end
end

-- Super Jump & Infinite Jump
local function toggleSuperJump(state)
    superJumpEnabled = state
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character.Humanoid.JumpPower = state and superJumpPower or normalJumpPower
    end
    -- Atualiza ao respawnar
    if connections["superJump"] then connections["superJump"]:Disconnect() end
    connections["superJump"] = LocalPlayer.CharacterAdded:Connect(function(char)
        wait(1)
        if char:FindFirstChildOfClass("Humanoid") then
            char.Humanoid.JumpPower = superJumpEnabled and superJumpPower or normalJumpPower
        end
    end)
end

local function toggleInfJump(state)
    infJumpEnabled = state
    if state then
        connections["infJump"] = UserInputService.JumpRequest:Connect(function()
            if infJumpEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    else
        if connections["infJump"] then
            connections["infJump"]:Disconnect()
            connections["infJump"] = nil
        end
    end
end

-- Brainrots Finder
local function findBrainrots(minValue)
    local found = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player:FindFirstChild("leaderstats") then
            local brainrots = player.leaderstats:FindFirstChild("Brainrots") or player.leaderstats:FindFirstChild("brainrots")
            if brainrots and tonumber(brainrots.Value) and tonumber(brainrots.Value) >= minValue then
                table.insert(found, player.Name .. " ("..brainrots.Value..")")
            end
        end
    end
    return found
end

-- GUI Simples
local ScreenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
ScreenGui.Name = "xf5Hub"

local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0, 250, 0, 230)
Frame.Position = UDim2.new(0, 20, 0, 100)
Frame.BackgroundColor3 = Color3.fromRGB(25,25,50)
Frame.Active = true
Frame.Draggable = true

local title = Instance.new("TextLabel", Frame)
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = "xf5 Hub"
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(0,255,255)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 26

local desyncBtn = Instance.new("TextButton", Frame)
desyncBtn.Size = UDim2.new(1, -20, 0, 30)
desyncBtn.Position = UDim2.new(0,10,0,40)
desyncBtn.Text = "Desync: OFF"
desyncBtn.BackgroundColor3 = Color3.fromRGB(50,50,70)
desyncBtn.TextColor3 = Color3.fromRGB(255,255,255)

desyncBtn.MouseButton1Click:Connect(function()
    desyncEnabled = not desyncEnabled
    desyncBtn.Text = "Desync: " .. (desyncEnabled and "ON" or "OFF")
    toggleDesync(desyncEnabled)
end)

local espBtn = Instance.new("TextButton", Frame)
espBtn.Size = UDim2.new(1, -20, 0, 30)
espBtn.Position = UDim2.new(0,10,0,75)
espBtn.Text = "ESP: OFF"
espBtn.BackgroundColor3 = Color3.fromRGB(50,50,70)
espBtn.TextColor3 = Color3.fromRGB(255,255,255)

espBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espBtn.Text = "ESP: " .. (espEnabled and "ON" or "OFF")
    toggleESP(espEnabled)
end)

local superJumpBtn = Instance.new("TextButton", Frame)
superJumpBtn.Size = UDim2.new(1, -20, 0, 30)
superJumpBtn.Position = UDim2.new(0,10,0,110)
superJumpBtn.Text = "Super Pulo: OFF"
superJumpBtn.BackgroundColor3 = Color3.fromRGB(50,70,100)
superJumpBtn.TextColor3 = Color3.fromRGB(255,255,0)

superJumpBtn.MouseButton1Click:Connect(function()
    superJumpEnabled = not superJumpEnabled
    superJumpBtn.Text = "Super Pulo: " .. (superJumpEnabled and "ON" or "OFF")
    toggleSuperJump(superJumpEnabled)
end)

local infJumpBtn = Instance.new("TextButton", Frame)
infJumpBtn.Size = UDim2.new(1, -20, 0, 30)
infJumpBtn.Position = UDim2.new(0,10,0,145)
infJumpBtn.Text = "Pulo Infinito: OFF"
infJumpBtn.BackgroundColor3 = Color3.fromRGB(70,70,100)
infJumpBtn.TextColor3 = Color3.fromRGB(0,255,100)

infJumpBtn.MouseButton1Click:Connect(function()
    infJumpEnabled = not infJumpEnabled
    infJumpBtn.Text = "Pulo Infinito: " .. (infJumpEnabled and "ON" or "OFF")
    toggleInfJump(infJumpEnabled)
end)

local brainrotsBtn = Instance.new("TextButton", Frame)
brainrotsBtn.Size = UDim2.new(1, -20, 0, 30)
brainrotsBtn.Position = UDim2.new(0,10,0,180)
brainrotsBtn.Text = "Encontrar Brainrots 10M+"
brainrotsBtn.BackgroundColor3 = Color3.fromRGB(100,50,70)
brainrotsBtn.TextColor3 = Color3.fromRGB(255,160,0)

brainrotsBtn.MouseButton1Click:Connect(function()
    local found = findBrainrots(10000000)
    if #found > 0 then
        StarterGui:SetCore("ChatMakeSystemMessage", {Text = "[xf5 Hub] Brainrots 10M+: " .. table.concat(found, ", "); Color = Color3.fromRGB(255,160,0)})
    else
        StarterGui:SetCore("ChatMakeSystemMessage", {Text = "[xf5 Hub] Nenhum brainrot acima de 10M encontrado."; Color = Color3.fromRGB(255,160,0)})
    end
end)

-- Limpeza ao sair
LocalPlayer.OnTeleport:Connect(function()
    ScreenGui:Destroy()
    for _, c in pairs(connections) do if typeof(c) == "RBXScriptConnection" then c:Disconnect() end end
end)

print("xf5 Hub carregado!")
