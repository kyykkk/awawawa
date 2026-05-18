GUI - Kick a Lucky Block (Bloco da Sorte)
  Versão: 1.1
  Estilo: Neon Escuro Premium
]]

-- Serviços
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- Variáveis de configuração
local CONFIG = {
    AutoFarm = false,
    AutoCollect = true,
    PerfectKick = true,
    AutoReturn = true,
    FarmDelay = 1.5
}

-- Referências do jogo (busca dinâmica, não trava)
local LuckyBlock = workspace:FindFirstChild("LuckyBlock") or workspace:FindFirstChild("Block")
local SpawnPoint = workspace:FindFirstChild("SpawnPoint") or workspace:FindFirstChild("Spawn")
if not LuckyBlock then warn("LuckyBlock não encontrado – ajuste o nome no script") end
if not SpawnPoint then warn("SpawnPoint não encontrado – ajuste o nome no script") end

-- Criação da GUI principal (executa mesmo sem as referências)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KickLuckyBlockGUI"
ScreenGui.Parent = player:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

-- Frame principal (draggable)
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 400, 0, 500)
MainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
MainFrame.BackgroundTransparency = 0.1
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

-- Sombra e glow
local Shadow = Instance.new("ImageLabel")
Shadow.Size = UDim2.new(1, 20, 1, 20)
Shadow.Position = UDim2.new(0, -10, 0, -10)
Shadow.BackgroundTransparency = 1
Shadow.Image = "rbxassetid://6014261993"
Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
Shadow.ImageTransparency = 0.6
Shadow.Parent = MainFrame

local Glow = Instance.new("ImageLabel")
Glow.Size = UDim2.new(1, 40, 1, 40)
Glow.Position = UDim2.new(0, -20, 0, -20)
Glow.BackgroundTransparency = 1
Glow.Image = "rbxassetid://6014261993"
Glow.ImageColor3 = Color3.fromRGB(0, 150, 255)
Glow.ImageTransparency = 0.8
Glow.Parent = MainFrame

-- Arredondamento das bordas
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

-- Título
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.Position = UDim2.new(0, 0, 0, 10)
Title.BackgroundTransparency = 1
Title.Text = "⚡ KICK LUCKY BLOCK"
Title.TextColor3 = Color3.fromRGB(0, 200, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- Sistema de abas
local TabContainer = Instance.new("Frame")
TabContainer.Size = UDim2.new(1, -20, 0, 40)
TabContainer.Position = UDim2.new(0, 10, 0, 60)
TabContainer.BackgroundTransparency = 1
TabContainer.Parent = MainFrame

local tabs = {"Auto Farm", "Config", "Stats"}
local activeTab = 1
local tabButtons = {}

-- Criar botões de abas
for i, tabName in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 120, 0, 35)
    btn.Position = UDim2.new(0, (i-1) * 125, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    btn.Text = tabName
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextScaled = true
    btn.Parent = TabContainer
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = btn
    
    tabButtons[i] = btn
    
    btn.MouseButton1Click:Connect(function()
        activeTab = i
        updateTabs()
        updateContent()
    end)
end

-- Container de conteúdo
local ContentFrame = Instance.new("ScrollingFrame")
ContentFrame.Size = UDim2.new(1, -20, 1, -120)
ContentFrame.Position = UDim2.new(0, 10, 0, 110)
ContentFrame.BackgroundTransparency = 1
ContentFrame.ScrollBarThickness = 4
ContentFrame.ScrollBarImageColor3 = Color3.fromRGB(0, 150, 255)
ContentFrame.Parent = MainFrame

-- Função para atualizar abas
function updateTabs()
    for i, btn in ipairs(tabButtons) do
        if i == activeTab then
            btn.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            btn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
            btn.TextColor3 = Color3.fromRGB(200, 200, 200)
        end
    end
end

-- Função para criar botão ON/OFF estilizado
function createToggle(parent, name, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -20, 0, 45)
    container.Position = UDim2.new(0, 10, 0, 0)
    container.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
    container.BackgroundTransparency = 0.3
    container.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = container
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, -10, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextScaled = true
    label.Parent = container
    
    local toggleBtn = Instance.new("ImageButton")
    toggleBtn.Size = UDim2.new(0, 50, 0, 25)
    toggleBtn.Position = UDim2.new(1, -60, 0.5, -12.5)
    toggleBtn.BackgroundTransparency = 1
    toggleBtn.Image = "rbxassetid://3570695787"
    toggleBtn.ImageColor3 = default and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(100, 100, 100)
    toggleBtn.Parent = container
    
    local state = default
    
    toggleBtn.MouseButton1Click:Connect(function()
        state = not state
        toggleBtn.ImageColor3 = state and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(100, 100, 100)
        if callback then
            callback(state)
        end
    end)
    
    return container, toggleBtn
end

-- Função para atualizar conteúdo das abas
function updateContent()
    ContentFrame:ClearAllChildren()
    
    if activeTab == 1 then
        -- Aba Auto Farm
        createToggle(ContentFrame, "Auto Farm", CONFIG.AutoFarm, function(state)
            CONFIG.AutoFarm = state
            if state then
                startAutoFarm()
            else
                stopAutoFarm()
            end
        end)
        
        createToggle(ContentFrame, "Perfect Kick", CONFIG.PerfectKick, function(state)
            CONFIG.PerfectKick = state
        end)
        
        createToggle(ContentFrame, "Auto Collect", CONFIG.AutoCollect, function(state)
            CONFIG.AutoCollect = state
        end)
        
        createToggle(ContentFrame, "Auto Return", CONFIG.AutoReturn, function(state)
            CONFIG.AutoReturn = state
        end)
        
    elseif activeTab == 2 then
        -- Aba Configurações
        createToggle(ContentFrame, "Auto Rejoin", false, function(state)
            -- Implementar se necessário
        end)
        
        createToggle(ContentFrame, "Anti AFK", true, function(state)
            -- Implementar anti-afk
        end)
        
    elseif activeTab == 3 then
        -- Aba Estatísticas
        local statsLabel = Instance.new("TextLabel")
        statsLabel.Size = UDim2.new(1, -20, 0, 30)
        statsLabel.Position = UDim2.new(0, 10, 0, 10)
        statsLabel.BackgroundTransparency = 1
        statsLabel.Text = "Kicks: 0\nBrainrots: 0"  -- aspas corrigidas
        statsLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        statsLabel.Font = Enum.Font.Gotham
        statsLabel.TextScaled = true
        statsLabel.TextXAlignment = Enum.TextXAlignment.Left
        statsLabel.Parent = ContentFrame
    end
end

-- Sistema de arrastar (draggable)
local dragging = false
local dragInput
local dragStart
local startPos

MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

MainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Funções do Auto Farm
local farmRunning = false
local farmConnection

function startAutoFarm()
    if farmRunning then return end
    farmRunning = true
    
    farmConnection = RunService.Heartbeat:Connect(function()
        if not CONFIG.AutoFarm then
            stopAutoFarm()
            return
        end
        
        -- Verificar se character e humanoidRootPart existem
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then return end
        
        -- Verificar se LuckyBlock existe
        if not LuckyBlock then
            warn("LuckyBlock não encontrado, AutoFarm desativado")
            stopAutoFarm()
            return
        end
        
        -- Ir até o bloco da sorte
        local targetPos = LuckyBlock.Position + Vector3.new(0, 3, 0)
        local distance = (humanoidRootPart.Position - targetPos).Magnitude
        
        if distance > 5 then
            -- Movimento para o bloco
            local direction = (targetPos - humanoidRootPart.Position).Unit
            humanoidRootPart.CFrame = humanoidRootPart.CFrame + direction * 50 * 0.1
        else
            -- Executar chute
            if CONFIG.PerfectKick then
                -- Simular Perfect Kick (ajuste conforme necessário)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.1)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end
            
            task.wait(CONFIG.FarmDelay)
            
            -- Coletar recompensa
            if CONFIG.AutoCollect then
                -- Lógica de coleta automática
                for _, obj in pairs(workspace:GetChildren()) do
                    if obj:IsA("Part") and obj.Name:find("Brainrot") then
                        -- Simular coleta
                        firetouchinterest(character.HumanoidRootPart, obj, 0)
                        task.wait(0.1)
                        firetouchinterest(character.HumanoidRootPart, obj, 1)
                    end
                end
            end
            
            -- Retornar à posição inicial
            if CONFIG.AutoReturn and SpawnPoint then
                local returnPos = SpawnPoint.Position
                humanoidRootPart.CFrame = CFrame.new(returnPos)
            end
        end
    end)
end

function stopAutoFarm()
    farmRunning = false
    if farmConnection then
        farmConnection:Disconnect()
        farmConnection = nil
    end
end

-- Inicialização
updateTabs()
updateContent()

-- Anti-AFK básico
local afkConnection = RunService.Heartbeat:Connect(function()
    if CONFIG.AutoFarm then
        -- Manter personagem ativo
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid:Move(Vector3.new(0, 0, 0), false)
        end
    end
end)

-- Limpeza ao remover
ScreenGui.Destroying:Connect(function()
    stopAutoFarm()
    if afkConnection then
        afkConnection:Disconnect()
    end
end)

print("✅ GUI Kick a Lucky Block carregada com sucesso!")
