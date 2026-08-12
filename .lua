-- Elie's Scripts: Autowalk Pro + Auto Equip Tool + Stealth Anti-AFK (Delta Optimized)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local HttpService = game:GetService("HttpService")

local FILE_NAME = "elies_scripts_config.json"

-- Interfaz Base
local EliesScripts = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local AddPointBtn = Instance.new("TextButton")
local ClearPointsBtn = Instance.new("TextButton")
local ToggleVisualsBtn = Instance.new("TextButton")
local ToggleResetBtn = Instance.new("TextButton")
local SpeedInput = Instance.new("TextBox")
local DelayInput = Instance.new("TextBox")
local SaveBtn = Instance.new("TextButton")
local ToggleWalkBtn = Instance.new("TextButton")
local EquipBtn = Instance.new("TextButton")
local ToggleAutoEquipBtn = Instance.new("TextButton")
local ToggleAntiAfkBtn = Instance.new("TextButton")
local StatusLabel = Instance.new("TextLabel")
local MinimizeBtn = Instance.new("TextButton")

EliesScripts.Name = "EliesScripts"
EliesScripts.ResetOnSpawn = false

-- Inserción directa en PlayerGui para evitar bloqueos en Delta
local playerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
if playerGui then
    EliesScripts.Parent = playerGui
else
    EliesScripts.Parent = game:GetService("CoreGui")
end

-- Configuración del Frame Principal
MainFrame.Size = UDim2.new(0, 220, 0, 520)
MainFrame.Position = UDim2.new(0.05, 0, 0.2, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = EliesScripts

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = MainFrame

-- Título
Title.Size = UDim2.new(1, -35, 0, 35)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
Title.Text = "ELIE'S SCRIPTS PRO"
Title.TextColor3 = Color3.fromRGB(255, 85, 85)
Title.TextSize = 14
Title.Font = Enum.Font.SourceSansBold
Title.Parent = MainFrame

-- Botón Minimizar
MinimizeBtn.Size = UDim2.new(0, 35, 0, 35)
MinimizeBtn.Position = UDim2.new(1, -35, 0, 0)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.Font = Enum.Font.SourceSansBold
MinimizeBtn.TextSize = 18
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.Parent = MainFrame

local MCorner = Instance.new("UICorner")
MCorner.CornerRadius = UDim.new(0, 8)
MCorner.Parent = MinimizeBtn

local function styleButton(btn, text, pos, color)
    btn.Size = UDim2.new(0, 190, 0, 30)
    btn.Position = pos
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 14
    btn.BorderSizePixel = 0
    btn.Parent = MainFrame
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 5)
    bc.Parent = btn
end

local function styleInput(input, placeholder, pos)
    input.Size = UDim2.new(0, 90, 0, 30)
    input.Position = pos
    input.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    input.PlaceholderText = placeholder
    input.Text = ""
    input.TextColor3 = Color3.fromRGB(255, 255, 255)
    input.Font = Enum.Font.SourceSans
    input.TextSize = 13
    input.BorderSizePixel = 0
    input.Parent = MainFrame
    local ic = Instance.new("UICorner")
    ic.CornerRadius = UDim.new(0, 5)
    ic.Parent = input
end

styleButton(AddPointBtn, "Agregar Punto", UDim2.new(0, 15, 0, 50), Color3.fromRGB(50, 120, 50))
styleButton(ClearPointsBtn, "Limpiar Puntos", UDim2.new(0, 15, 0, 90), Color3.fromRGB(120, 50, 50))
styleButton(ToggleVisualsBtn, "Ocultar Puntos: NO", UDim2.new(0, 15, 0, 130), Color3.fromRGB(140, 90, 20))
styleButton(ToggleResetBtn, "Auto Reset: OFF", UDim2.new(0, 15, 0, 170), Color3.fromRGB(80, 40, 120))
styleInput(SpeedInput, "Velocidad (16)", UDim2.new(0, 15, 0, 210))
styleInput(DelayInput, "Delay segs (0)", UDim2.new(0, 115, 0, 210))
styleButton(EquipBtn, "Equipar Ítem", UDim2.new(0, 15, 0, 250), Color3.fromRGB(60, 120, 240))
styleButton(ToggleAutoEquipBtn, "Auto Equip al Morir: OFF", UDim2.new(0, 15, 0, 290), Color3.fromRGB(100, 60, 150))
styleButton(ToggleAntiAfkBtn, "Anti-AFK: OFF", UDim2.new(0, 15, 0, 330), Color3.fromRGB(180, 40, 40))
styleButton(SaveBtn, "Guardar Configuración", UDim2.new(0, 15, 0, 370), Color3.fromRGB(50, 80, 120))
styleButton(ToggleWalkBtn, "Iniciar Recorrido: OFF", UDim2.new(0, 15, 0, 410), Color3.fromRGB(70, 70, 70))

StatusLabel.Size = UDim2.new(0, 190, 0, 50)
StatusLabel.Position = UDim2.new(0, 15, 0, 450)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Puntos: 0\nEstado: Esperando"
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusLabel.TextSize = 13
StatusLabel.Font = Enum.Font.SourceSans
StatusLabel.Parent = MainFrame

-- Lógica Interna
local points = {}
local visualMarkers = {}
local isWalking = false
local showVisuals = true
local autoReset = false
local autoEquipOnSpawn = false
local antiAfkActive = false
local isMinimized = false

-- Método Anti-AFK por salto (Seguro frente al anti-cheat)
local function preventAfkStealth()
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health > 0 then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end

-- Bucle de respaldo Anti-AFK cada 60 segundos
task.spawn(function()
    while true do
        task.wait(60)
        if antiAfkActive then
            preventAfkStealth()
        end
    end
end)

-- Función para equipar la herramienta
local function equipTool()
    local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid", 5)
    local backpack = LocalPlayer:FindFirstChild("Backpack")

    if not humanoid then return end

    local toolInChar = character:FindFirstChild("Waverider") or character:FindFirstChildOfClass("Tool")
    if toolInChar then return end

    if backpack then
        local tool = backpack:FindFirstChild("Waverider") or backpack:FindFirstChildOfClass("Tool")
        if tool then
            humanoid:EquipTool(tool)
        end
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    if autoEquipOnSpawn then
        task.wait(1)
        equipTool()
    end
end)

MinimizeBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        MainFrame:TweenSize(UDim2.new(0, 220, 0, 35), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.25, true)
        MinimizeBtn.Text = "+"
    else
        MainFrame:TweenSize(UDim2.new(0, 220, 0, 520), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.25, true)
        MinimizeBtn.Text = "-"
    end
end)

local function clearVisuals()
    for _, item in ipairs(visualMarkers) do
        if item and typeof(item) == "Instance" then
            item:Destroy()
        end
    end
    visualMarkers = {}
end

local function refreshVisualPoints()
    clearVisuals()
    if not showVisuals then return end

    local terrain = workspace:FindFirstChildOfClass("Terrain") or workspace
    for i, pos in ipairs(points) do
        local sphere = Instance.new("SphereHandleAdornment")
        sphere.Radius = 1.2
        sphere.Color3 = Color3.fromRGB(255, 85, 85)
        sphere.AlwaysOnTop = true
        sphere.Adornee = terrain
        sphere.CFrame = CFrame.new(pos)
        sphere.Parent = EliesScripts
        table.insert(visualMarkers, sphere)

        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(0, 50, 0, 20)
        billboard.AlwaysOnTop = true
        billboard.ExtentsOffset = Vector3.new(0, 2, 0)
        
        local attachment = Instance.new("Attachment")
        attachment.Position = pos
        attachment.Parent = terrain
        billboard.Adornee = attachment
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = tostring(i)
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.TextStrokeTransparency = 0
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.Font = Enum.Font.SourceSansBold
        label.TextSize = 16
        label.Parent = billboard
        
        billboard.Parent = EliesScripts
        
        table.insert(visualMarkers, billboard)
        table.insert(visualMarkers, attachment)
    end
end

local function updateStatus(msg)
    StatusLabel.Text = "Puntos guardados: " .. #points .. "\n" .. msg
end

local function saveConfig()
    pcall(function()
        if writefile then
            local data = {
                speed = tonumber(SpeedInput.Text) or 16,
                delay = tonumber(DelayInput.Text) or 0,
                autoReset = autoReset,
                autoEquipOnSpawn = autoEquipOnSpawn,
                antiAfkActive = antiAfkActive,
                rawPoints = {}
            }
            for _, v in ipairs(points) do
                table.insert(data.rawPoints, {v.X, v.Y, v.Z})
            end
            writefile(FILE_NAME, HttpService:JSONEncode(data))
            updateStatus("¡Configuración guardada!")
        else
            updateStatus("Error: Ejecutor sin writefile.")
        end
    end)
end

local function loadConfig()
    pcall(function()
        if readfile and isfile and isfile(FILE_NAME) then
            local raw = readfile(FILE_NAME)
            local data = HttpService:JSONDecode(raw)
            if data then
                SpeedInput.Text = tostring(data.speed or 16)
                DelayInput.Text = tostring(data.delay or 0)
                
                autoReset = data.autoReset or false
                if autoReset then
                    ToggleResetBtn.Text = "Auto Reset: ON"
                    ToggleResetBtn.BackgroundColor3 = Color3.fromRGB(120, 50, 180)
                else
                    ToggleResetBtn.Text = "Auto Reset: OFF"
                    ToggleResetBtn.BackgroundColor3 = Color3.fromRGB(80, 40, 120)
                end

                autoEquipOnSpawn = data.autoEquipOnSpawn or false
                if autoEquipOnSpawn then
                    ToggleAutoEquipBtn.Text = "Auto Equip al Morir: ON"
                    ToggleAutoEquipBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 100)
                else
                    ToggleAutoEquipBtn.Text = "Auto Equip al Morir: OFF"
                    ToggleAutoEquipBtn.BackgroundColor3 = Color3.fromRGB(100, 60, 150)
                end

                antiAfkActive = data.antiAfkActive or false
                if antiAfkActive then
                    ToggleAntiAfkBtn.Text = "Anti-AFK: ON"
                    ToggleAntiAfkBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
                else
                    ToggleAntiAfkBtn.Text = "Anti-AFK: OFF"
                    ToggleAntiAfkBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
                end

                points = {}
                if data.rawPoints then
                    for _, p in ipairs(data.rawPoints) do
                        table.insert(points, Vector3.new(p[1], p[2], p[3]))
                    end
                end
                refreshVisualPoints()
                updateStatus("Configuración cargada.")
            end
        end
    end)
end

EquipBtn.MouseButton1Click:Connect(function()
    equipTool()
    updateStatus("Ítem equipado.")
end)

ToggleAutoEquipBtn.MouseButton1Click:Connect(function()
    autoEquipOnSpawn = not autoEquipOnSpawn
    if autoEquipOnSpawn then
        ToggleAutoEquipBtn.Text = "Auto Equip al Morir: ON"
        ToggleAutoEquipBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 100)
        updateStatus("Auto Equip activado.")
    else
        ToggleAutoEquipBtn.Text = "Auto Equip al Morir: OFF"
        ToggleAutoEquipBtn.BackgroundColor3 = Color3.fromRGB(100, 60, 150)
        updateStatus("Auto Equip desactivado.")
    end
end)

ToggleAntiAfkBtn.MouseButton1Click:Connect(function()
    antiAfkActive = not antiAfkActive
    if antiAfkActive then
        ToggleAntiAfkBtn.Text = "Anti-AFK: ON"
        ToggleAntiAfkBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
        updateStatus("Anti-AFK activado.")
    else
        ToggleAntiAfkBtn.Text = "Anti-AFK: OFF"
        ToggleAntiAfkBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
        updateStatus("Anti-AFK desactivado.")
    end
end)

AddPointBtn.MouseButton1Click:Connect(function()
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root then
        table.insert(points, root.Position)
        refreshVisualPoints()
        updateStatus("Punto añadido.")
    end
end)

ClearPointsBtn.MouseButton1Click:Connect(function()
    points = {}
    clearVisuals()
    if isWalking then
        isWalking = false
        ToggleWalkBtn.Text = "Iniciar Recorrido: OFF"
        ToggleWalkBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    end
    updateStatus("Puntos limpiados.")
end)

ToggleVisualsBtn.MouseButton1Click:Connect(function()
    showVisuals = not showVisuals
    if showVisuals then
        ToggleVisualsBtn.Text = "Ocultar Puntos: NO"
        ToggleVisualsBtn.BackgroundColor3 = Color3.fromRGB(140, 90, 20)
    else
        ToggleVisualsBtn.Text = "Ocultar Puntos: SÍ"
        ToggleVisualsBtn.BackgroundColor3 = Color3.fromRGB(90, 40, 40)
    end
    refreshVisualPoints()
end)

ToggleResetBtn.MouseButton1Click:Connect(function()
    autoReset = not autoReset
    if autoReset then
        ToggleResetBtn.Text = "Auto Reset: ON"
        ToggleResetBtn.BackgroundColor3 = Color3.fromRGB(120, 50, 180)
    else
        ToggleResetBtn.Text = "Auto Reset: OFF"
        ToggleResetBtn.BackgroundColor3 = Color3.fromRGB(80, 40, 120)
    end
end)

SaveBtn.MouseButton1Click:Connect(saveConfig)

local function walkTo(target, speed)
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not root then return end
    
    humanoid.WalkSpeed = speed
    humanoid:MoveTo(target)
    
    local reached = false
    local connection
    
    connection = humanoid.MoveToFinished:Connect(function()
        reached = true
        if connection then connection:Disconnect() end
    end)
    
    while not reached and isWalking do
        task.wait(0.05)
        local currentCharacter = LocalPlayer.Character
        if not currentCharacter or not currentCharacter:FindFirstChild("HumanoidRootPart") or not currentCharacter:FindFirstChildOfClass("Humanoid") then
            break
        end
    end
    
    if connection then connection:Disconnect() end
end

task.spawn(function()
    while true do
        task.wait(0.1)
        if isWalking and #points > 0 then
            for index, point in ipairs(points) do
                if not isWalking then break end
                updateStatus("Caminando al punto " .. index)
                local speed = tonumber(SpeedInput.Text) or 16
                walkTo(point, speed)
            end
            
            if isWalking then
                if autoReset then
                    updateStatus("Aplicando Auto Reset...")
                    local character = LocalPlayer.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        humanoid.Health = 0
                    end
                    LocalPlayer.CharacterAdded:Wait()
                    task.wait(0.5)
                end
                
                local del = tonumber(DelayInput.Text) or 0
                updateStatus("Delay activo...")
                task.wait(del)
            end
        end
    end
end)

ToggleWalkBtn.MouseButton1Click:Connect(function()
    if #points == 0 then return end
    isWalking = not isWalking
    if isWalking then
        ToggleWalkBtn.Text = "Iniciar Recorrido: ON"
        ToggleWalkBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    else
        ToggleWalkBtn.Text = "Iniciar Recorrido: OFF"
        ToggleWalkBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
        
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid:MoveTo(root.Position) end
        end
        updateStatus("Pausado.")
    end
end)

loadConfig()

