-- Создаем основу интерфейса (ScreenGui)
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local LeftPanel = Instance.new("Frame")
local RightPanel = Instance.new("Frame")
local UIListLayout = Instance.new("UIListLayout")

ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Главное окно
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.2, 0, 0.2, 0)
MainFrame.Size = UDim2.new(0, 520, 0, 380)
MainFrame.Active = true
MainFrame.Draggable = true

-- КРЕСТИК ДЛЯ СВЕРТЫВАНИЯ
local CloseIcon = Instance.new("TextButton")
CloseIcon.Name = "MinimizeButton"
CloseIcon.Parent = MainFrame
CloseIcon.BackgroundTransparency = 1
CloseIcon.Position = UDim2.new(1, -30, 0, 5)
CloseIcon.Size = UDim2.new(0, 25, 0, 25)
CloseIcon.Font = Enum.Font.SourceSansBold
CloseIcon.Text = "X"
CloseIcon.TextColor3 = Color3.fromRGB(200, 60, 60)
CloseIcon.TextSize = 20
CloseIcon.ZIndex = 10

-- КНОПКА-КРУГ ДЛЯ РАЗВЕРТЫВАНИЯ
local OpenCircle = Instance.new("TextButton")
OpenCircle.Name = "OpenCircle"
OpenCircle.Parent = ScreenGui
OpenCircle.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
OpenCircle.BackgroundTransparency = 0.4
OpenCircle.Position = UDim2.new(0.05, 0, 0.1, 0)
OpenCircle.Size = UDim2.new(0, 50, 0, 50)
OpenCircle.Text = "⭐"
OpenCircle.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenCircle.TextSize = 24
OpenCircle.Visible = false
OpenCircle.Active = true
OpenCircle.Draggable = true

local UICornerCircle = Instance.new("UICorner")
UICornerCircle.CornerRadius = UDim.new(1, 0)
UICornerCircle.Parent = OpenCircle

CloseIcon.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    OpenCircle.Visible = true
end)

OpenCircle.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    OpenCircle.Visible = false
end)

-- Левая панель
LeftPanel.Name = "LeftPanel"
LeftPanel.Parent = MainFrame
LeftPanel.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
LeftPanel.BorderSizePixel = 0
LeftPanel.Size = UDim2.new(0, 140, 1, 0)

UIListLayout.Parent = LeftPanel
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

-- Правая панель
RightPanel.Name = "RightPanel"
RightPanel.Parent = MainFrame
RightPanel.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
RightPanel.BorderSizePixel = 0
RightPanel.Position = UDim2.new(0, 140, 0, 0)
RightPanel.Size = UDim2.new(1, -140, 1, 0)

-- Глобальные настройки
local Options = {
    EspColor = Color3.fromRGB(255, 0, 0),
    EspBoxEnabled = false,
    EspNamesEnabled = false,
    EspInfiniteRange = false,
    FovCircleEnabled = false,
    FovRadius = 120,
    AimbotEnabled = false,
    AimSmoothness = 0.15,
    Mm2EspEnabled = false,
    Mm2Autofarm = false,
    Mm2GunEsp = false,
    Mm2AutoPickup = false,
    FlingMurderer = false,
    FlingSheriff = false,
    NoclipEnabled = false,
    BoatNoclipEnabled = false,
    AntiKickEnabled = true,
    BabftFarm = false,
    CustomSpeed = 16, 
    CustomJump = 50,
    StreamerMode = false
}

shared.SavedPlotsBase = shared.SavedPlotsBase or {}

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Pages = {}

local function CreatePage(name)
    local Page = Instance.new("ScrollingFrame")
    Page.Name = name .. "Page"
    Page.Parent = RightPanel
    Page.BackgroundTransparency = 1
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.Visible = false
    Page.CanvasSize = UDim2.new(0, 0, 0, 0)
    Page.ScrollBarThickness = 4
    
    local PageList = Instance.new("UIListLayout")
    PageList.Parent = Page
    PageList.SortOrder = Enum.SortOrder.LayoutOrder
    PageList.Padding = UDim.new(0, 6)
    
    local Padding = Instance.new("UIPadding")
    Padding.Parent = Page
    Padding.PaddingTop = UDim.new(0, 10)
    Padding.PaddingLeft = UDim.new(0, 15)
    
    PageList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Page.CanvasSize = UDim2.new(0, 0, 0, PageList.AbsoluteContentSize.Y + 20)
    end)
    
    Pages[name] = Page
    return Page
end

local function CreateTab(name, displayName, order)
    local TabButton = Instance.new("TextButton")
    TabButton.Name = name .. "Tab"
    TabButton.Parent = LeftPanel
    TabButton.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    TabButton.BorderSizePixel = 0
    TabButton.Size = UDim2.new(1, 0, 0, 40)
    TabButton.Font = Enum.Font.SourceSansBold
    TabButton.Text = displayName
    TabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    TabButton.TextSize = 13
    TabButton.LayoutOrder = order

    TabButton.MouseButton1Click:Connect(function()
        for _, page in pairs(Pages) do page.Visible = false end
        for _, btn in pairs(LeftPanel:GetChildren()) do
            if btn:IsA("TextButton") then
                btn.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
                btn.TextColor3 = Color3.fromRGB(200, 200, 200)
            end
        end
        Pages[name].Visible = true
        TabButton.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
        TabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    end)
end

local function CreateToggle(parent, text, default, callback)
    local Button = Instance.new("TextButton")
    Button.Parent = parent
    Button.Size = UDim2.new(0, 220, 0, 32)
    Button.Font = Enum.Font.SourceSans
    Button.TextSize = 15
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    
    local state = default
    local function updateVisual()
        if state then
            Button.Text = text .. " [ВКЛ]"
            Button.BackgroundColor3 = Color3.fromRGB(46, 117, 89)
        else
            Button.Text = text .. " [ВЫКЛ]"
            Button.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
        end
    end
    
    Button.MouseButton1Click:Connect(function()
        state = not state
        updateVisual()
        callback(state)
    end)
    
    updateVisual()
    return Button
end

local function CreateInput(parent, placeholder, callback)
    local Input = Instance.new("TextBox")
    Input.Parent = parent
    Input.Size = UDim2.new(0, 220, 0, 32)
    Input.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    Input.PlaceholderText = placeholder
    Input.Text = ""
    Input.TextColor3 = Color3.fromRGB(255, 255, 255)
    Input.Font = Enum.Font.SourceSans
    Input.TextSize = 14
    
    Input.FocusLost:Connect(function(enterPressed)
        local value = tonumber(Input.Text)
        if value then callback(value) end
    end)
end

-- Создание страниц
local HumanPage = CreatePage("Human")
local RunPage = CreatePage("Run")
local MM2Page = CreatePage("MM2")
local BABFTPage = CreatePage("BABFT")
local AimbotPage = CreatePage("Aimbot")
local SettingsPage = CreatePage("Settings")

CreateTab("Human", "👤 Человек", 1)
CreateTab("Run", "⌨️ Бег по клавишам", 2)
CreateTab("MM2", "🔪 Мардер Мистери", 3)
CreateTab("BABFT", "⛵ Построй Корабль", 4)
CreateTab("Aimbot", "🎯 Аимбот", 5)
CreateTab("Settings", "⚙️ Настройки", 6)

Pages["Human"].Visible = true

------------------------------------------------------------------------
-- ЛОГИКА ХОДЬБЫ, ПРЫЖКОВ И NOCLIP
------------------------------------------------------------------------
game:GetService("RunService").Stepped:Connect(function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if Options.CustomSpeed and Options.CustomSpeed > 16 then hum.WalkSpeed = Options.CustomSpeed end
        if Options.CustomJump and Options.CustomJump > 50 then hum.JumpPower = Options.CustomJump; hum.UseJumpPower = true end
    end
    if Options.NoclipEnabled and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
    end
    if Options.BoatNoclipEnabled then
        local myPlotName = LocalPlayer.Team and LocalPlayer.Team.Name
        local myPlot = myPlotName and workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild(myPlotName)
        if myPlot then
            for _, block in pairs(myPlot:GetChildren()) do
                if block:IsA("BasePart") and block.Name ~= "OriginPoint" and block.Name ~= "Frame" then block.CanCollide = false end
            end
        end
    end
end)

------------------------------------------------------------------------
-- НАСТРОЙКИ ВКЛАДКИ «ЧЕЛО Vek» И «БЕГ»
------------------------------------------------------------------------
CreateToggle(HumanPage, "ESP Боксы", false, function(state) Options.EspBoxEnabled = state end)
CreateToggle(HumanPage, "ESP Ники", false, function(state) Options.EspNamesEnabled = state end)
CreateToggle(HumanPage, "ESP По всей карте", false, function(state) Options.EspInfiniteRange = state end)

CreateInput(RunPage, "Скорость Бега (Дефолт: 16)", function(value) Options.CustomSpeed = value end)
CreateInput(RunPage, "Высота Прыжка (Дефолт: 50)", function(value) Options.CustomJump = value end)
CreateToggle(RunPage, "Включить Ноклип игрока", false, function(state) Options.NoclipEnabled = state end)

------------------------------------------------------------------------
-- ВКЛАДКА МАРДЕР МИСТЕРИ
------------------------------------------------------------------------
CreateToggle(MM2Page, "ESP Ролей (Мардер/Шериф)", false, function(state) Options.Mm2EspEnabled = state end)
CreateToggle(MM2Page, "ESP Упавшего пистолета", false, function(state) Options.Mm2GunEsp = state end)
CreateToggle(MM2Page, "Автоподбор пистолета (ТП)", false, function(state) Options.Mm2AutoPickup = state end)

local FlingMBtn = Instance.new("TextButton")
FlingMBtn.Parent = MM2Page
FlingMBtn.Size = UDim2.new(0, 220, 0, 32)
FlingMBtn.BackgroundColor3 = Color3.fromRGB(120, 50, 50)
FlingMBtn.Text = "💥 Флинг Убийцы"
FlingMBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FlingMBtn.Font = Enum.Font.SourceSansBold
FlingMBtn.MouseButton1Click:Connect(function() Options.FlingMurderer = true end)

local FlingSBtn = Instance.new("TextButton")
FlingSBtn.Parent = MM2Page
FlingSBtn.Size = UDim2.new(0, 220, 0, 32)
FlingSBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 120)
FlingSBtn.Text = "💥 Флинг Шерифа"
FlingSBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FlingSBtn.Font = Enum.Font.SourceSansBold
FlingSBtn.MouseButton1Click:Connect(function() Options.FlingSheriff = true end)

------------------------------------------------------------------------
-- ОБНОВЛЕННАЯ СИСТЕМА КОПИРОВАНИЯ И СОХРАНЕНИЙ В BABFT
------------------------------------------------------------------------
local currentTargetPlot = nil
local plotNames = {"BlackPlot", "WhitePlot", "RoyalPlot", "YellowPlot", "RedPlot", "GreenPlot", "MagentaPlot"}

local CopySelectBtn = Instance.new("TextButton")
CopySelectBtn.Parent = BABFTPage
CopySelectBtn.Size = UDim2.new(0, 220, 0, 32)
CopySelectBtn.BackgroundColor3 = Color3.fromRGB(55, 75, 110)
CopySelectBtn.Font = Enum.Font.SourceSansBold
CopySelectBtn.Text = "Выбрать чужой плот: [Нажми]"
CopySelectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CopySelectBtn.TextSize = 13

local currentPlotIndex = 0
CopySelectBtn.MouseButton1Click:Connect(function()
    local myPlotName = LocalPlayer.Team and LocalPlayer.Team.Name
    local validPlots = {}
    for _, pName in pairs(plotNames) do
        local pFolder = workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild(pName)
        if pFolder and pName ~= myPlotName then table.insert(validPlots, pFolder) end
    end
    if #validPlots == 0 then return end
    currentPlotIndex = currentPlotIndex + 1
    if currentPlotIndex > #validPlots then currentPlotIndex = 1 end
    currentTargetPlot = validPlots[currentPlotIndex]
    CopySelectBtn.Text = "Выбран: " .. string.gsub(currentTargetPlot.Name, "Plot", "") .. " плот"
end)

local SharePlotBtn = Instance.new("TextButton")
SharePlotBtn.Parent = BABFTPage
SharePlotBtn.Size = UDim2.new(0, 220, 0, 32)
SharePlotBtn.BackgroundColor3 = Color3.fromRGB(110, 80, 45)
SharePlotBtn.Font = Enum.Font.SourceSansBold
SharePlotBtn.Text = "💾 Сохранить свой плот в скрипт"
SharePlotBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

SharePlotBtn.MouseButton1Click:Connect(function()
    local myPlotName = LocalPlayer.Team and LocalPlayer.Team.Name
    if myPlotName then
        local exists = false
        for _, data in pairs(shared.SavedPlotsBase) do
            if data.PlayerName == LocalPlayer.Name then exists = true; break end
        end
        if not exists then
            table.insert(shared.SavedPlotsBase, {PlayerName = LocalPlayer.Name, PlotName = myPlotName})
        end
        SharePlotBtn.Text = "Успешно сохранено!"
        task.wait(1.5)
        SharePlotBtn.Text = "💾 Сохранить свой плот в скрипт"
    end
end)

local ShowSavedBtn = Instance.new("TextButton")
ShowSavedBtn.Parent = BABFTPage
ShowSavedBtn.Size = UDim2.new(0, 220, 0, 32)
ShowSavedBtn.BackgroundColor3 = Color3.fromRGB(85, 55, 110)
ShowSavedBtn.Font = Enum.Font.SourceSansBold
ShowSavedBtn.Text = "📋 Сохраненные в скрипте: [Пусто]"
ShowSavedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

local dbListIndex = 0
local selectedFromDb = nil

local function UpdateDbButtonVisual()
    if #shared.SavedPlotsBase == 0 then
        ShowSavedBtn.Text = "📋 Сохраненные в скрипте: [Пусто]"
        selectedFromDb = nil
    else
        if dbListIndex > #shared.SavedPlotsBase then dbListIndex = 1 end
        if dbListIndex == 0 then dbListIndex = 1 end
        local currentData = shared.SavedPlotsBase[dbListIndex]
        selectedFromDb = currentData
        ShowSavedBtn.Text = "👤 " .. currentData.PlayerName .. " (" .. string.gsub(currentData.PlotName, "Plot", "") .. ")"
    end
end

ShowSavedBtn.MouseButton1Click:Connect(function()
    if #shared.SavedPlotsBase > 0 then
        dbListIndex = dbListIndex + 1
        UpdateDbButtonVisual()
    else
        ShowSavedBtn.Text = "Никто еще не сохранял плоты!"
        task.wait(1.5)
        UpdateDbButtonVisual()
    end
end)

task.spawn(function()
    while true do
        if #shared.SavedPlotsBase > 0 and dbListIndex == 0 then
            dbListIndex = 1
            UpdateDbButtonVisual()
        elseif #shared.SavedPlotsBase == 0 then
            ShowSavedBtn.Text = "📋 Сохраненные в скрипте: [Пусто]"
        end
        task.wait(2)
    end
end)

local LoadSelectedFromDbBtn = Instance.new("TextButton")
LoadSelectedFromDbBtn.Parent = BABFTPage
LoadSelectedFromDbBtn.Size = UDim2.new(0, 220, 0, 32)
LoadSelectedFromDbBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 95)
LoadSelectedFromDbBtn.Font = Enum.Font.SourceSansBold
LoadSelectedFromDbBtn.Text = "🎯 Выбрать этот плот из списка"
LoadSelectedFromDbBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

LoadSelectedFromDbBtn.MouseButton1Click:Connect(function()
    if selectedFromDb then
        local targetFolder = workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild(selectedFromDb.PlotName)
        if targetFolder then
            currentTargetPlot = targetFolder
            CopySelectBtn.Text = "Выбран из базы: " .. selectedFromDb.PlayerName
        end
    end
end)

local CopyExecuteBtn = Instance.new("TextButton")
CopyExecuteBtn.Parent = BABFTPage
CopyExecuteBtn.Size = UDim2.new(0, 220, 0, 32)
CopyExecuteBtn.BackgroundColor3 = Color3.fromRGB(46, 117, 89)
CopyExecuteBtn.Font = Enum.Font.SourceSansBold
CopyExecuteBtn.Text = "✅ Скопировать постройку на свой плот"
CopyExecuteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

CopyExecuteBtn.MouseButton1Click:Connect(function()
    local myPlotName = LocalPlayer.Team and LocalPlayer.Team.Name
    local myPlot = myPlotName and workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild(myPlotName)
    if currentTargetPlot and myPlot then
        local offset = myPlot.OriginPoint.Position - currentTargetPlot.OriginPoint.Position
        for _, block in pairs(currentTargetPlot:GetChildren()) do
            if block:IsA("BasePart") and block.Name ~= "OriginPoint" and block.Name ~= "Frame" then
                local targetCFrame = block.CFrame + offset
                pcall(function() workspace.ItemSpawn:InvokeServer(block.Name, targetCFrame, 0, nil, false) end)
                task.wait(0.015)
            end
        end
    end
end)

CreateToggle(BABFTPage, "Автофарм 105 Золота", false, function(state) Options.BabftFarm = state end)
CreateToggle(BABFTPage, "Ноклип ПОСТРОЙКИ", false, function(state) Options.BoatNoclipEnabled = state end)

------------------------------------------------------------------------
-- АВТОФАРМ БАБФТ
------------------------------------------------------------------------
task.spawn(function()
    while true do
        if Options.BabftFarm and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = LocalPlayer.Character.HumanoidRootPart
            Options.NoclipEnabled = true
            for i = 1, 10 do
                if not Options.BabftFarm then break end
                local stage = workspace:FindFirstChild("BoatStages") and workspace.BoatStages:FindFirstChild("NormalStages") and workspace.BoatStages.NormalStages:FindFirstChild("CaveStage" .. i)
                if stage and stage:FindFirstChild("DarknessPart") then
                    local targetPos = stage.DarknessPart.Position + Vector3.new(0, 80, 0)
                    while (hrp.Position - targetPos).Magnitude > 25 and Options.BabftFarm do
                        hrp.Velocity = (targetPos - hrp.Position).Unit * 210
                        hrp.CFrame = CFrame.new(hrp.Position, targetPos)
                        task.wait()
                    end
                end
            end
            local theEnd = workspace:FindFirstChild("BoatStages") and workspace.BoatStages:FindFirstChild("NormalStages") and workspace.BoatStages.NormalStages:FindFirstChild("TheEnd")
            local chest = theEnd and theEnd:FindFirstChild("GoldenChest") and theEnd.GoldenChest:FindFirstChild("ToTouch")
            if chest and Options.BabftFarm then
                while (hrp.Position - chest.Position).Magnitude > 5 and Options.BabftFarm do
                    hrp.Velocity = (chest.Position - hrp.Position).Unit * 150
                    hrp.CFrame = CFrame.new(hrp.Position, chest.Position)
                    task.wait()
                end
                task.wait(5)
            end
        end
        task.wait(1)
    end
end)

------------------------------------------------------------------------
-- ИСПРАВЛЕННЫЙ И СТАБИЛЬНЫЙ АИМБОТ С FOV
------------------------------------------------------------------------
local Camera = workspace.CurrentCamera
local FovCircle = Drawing.new("Circle")
FovCircle.Color = Color3.fromRGB(255, 255, 255)
FovCircle.Thickness = 1
FovCircle.NumSides = 64
FovCircle.Radius = Options.FovRadius
FovCircle.Filled = false
FovCircle.Visible = false

local function IsVisible(targetPart)
    if not LocalPlayer.Character then return false end
    local origin = Camera.CFrame.Position
    local destination = targetPart.Position
    local direction = destination - origin
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent}
    local result = workspace:Raycast(origin, direction, raycastParams)
    return result == nil
end

local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = Options.FovRadius
    local screenCenter = Camera.ViewportSize / 2

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 and player.Character:FindFirstChild("Head") then
            local head = player.Character.Head
            if IsVisible(head) then
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                    if distance < shortestDistance then
                        closestPlayer = player
                        shortestDistance = distance
                    end
                end
            end
        end
    end
    return closestPlayer
end

-- Основной цикл Аимбота и FOV круга на RenderStepped
game:GetService("RunService").RenderStepped:Connect(function()
    FovCircle.Position = Camera.ViewportSize / 2
    FovCircle.Radius = Options.FovRadius
    FovCircle.Visible = (Options.FovCircleEnabled and not Options.StreamerMode)

    if Options.AimbotEnabled then
        local target = GetClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            local targetCFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Options.AimSmoothness)
        end
    end
end)

CreateToggle(AimbotPage, "Авто-Аимбот", false, function(state) Options.AimbotEnabled = state end)
CreateToggle(AimbotPage, "Показать Круг FOV", false, function(state) Options.FovCircleEnabled = state end)
CreateInput(AimbotPage, "Радиус круга FOV (Дефолт: 120)", function(value) Options.FovRadius = value end)
CreateInput(AimbotPage, "Скорость наводки (0.05 - 1.0)", function(value) Options.AimSmoothness = math.clamp(value, 0.01, 1) end)

------------------------------------------------------------------------
-- ПОТОКИ ДЛЯ ESP И ПОДБОРОВ (MM2)
------------------------------------------------------------------------
local function GetMM2Role(player)
    if not player then return nil end
    local backpack = player:FindFirstChild("Backpack")
    local char = player.Character
    if (backpack and backpack:FindFirstChild("Knife")) or (char and char:FindFirstChild("Knife")) then return "Murderer"
    elseif (backpack and backpack:FindFirstChild("Gun")) or (char and char:FindFirstChild("Gun")) then return "Sheriff" end
    return "Innocent"
end

task.spawn(function()
    while true do
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = player.Character.HumanoidRootPart
                local distance = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) and (LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude or 0
                local inRange = Options.EspInfiniteRange or (distance < 500)
                
                local currentBoxColor = Options.EspColor
                if Options.Mm2EspEnabled then
                    local role = GetMM2Role(player)
                    if role == "Murderer" then currentBoxColor = Color3.fromRGB(255, 0, 0)
                    elseif role == "Sheriff" then currentBoxColor = Color3.fromRGB(0, 0, 255)
                    else currentBoxColor = Color3.fromRGB(0, 255, 0) end
                end

                if (Options.EspBoxEnabled or Options.Mm2EspEnabled) and inRange and not Options.StreamerMode then
                    local box = hrp:FindFirstChild("EspBox")
                    if not box then
                        box = Instance.new("BoxHandleAdornment")
                        box.Name = "EspBox"
                        box.Size = Vector3.new(4, 6, 0.5)
                        box.AlwaysOnTop = true
                        box.ZIndex = 5
                        box.Transparency = 0.6
                        box.Parent = hrp
                    end
                    box.Adornee = hrp
                    box.Color3 = currentBoxColor
                else
                    local box = hrp:FindFirstChild("EspBox")
                    if box then box:Destroy() end
                end
                
                if Options.EspNamesEnabled and inRange and not Options.StreamerMode then
                    local bill = hrp:FindFirstChild("EspName")
                    if not bill then
                        bill = Instance.new("BillboardGui")
                        bill.Name = "EspName"
                        bill.Size = UDim2.new(0, 200, 0, 50)
                        bill.StudsOffset = Vector3.new(0, 4, 0)
                        bill.AlwaysOnTop = true
                        local lbl = Instance.new("TextLabel")
                        lbl.Parent = bill
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.Font = Enum.Font.SourceSansBold
                        lbl.TextSize = 14
                        lbl.TextStrokeTransparency = 0
                        bill.Parent = hrp
                    end
                    if Options.Mm2EspEnabled then
                        local role = GetMM2Role(player)
                        if role == "Murderer" then bill.TextLabel.Text = "[МАРДЕР] " .. player.Name; bill.TextLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
                        elseif role == "Sheriff" then bill.TextLabel.Text = "[ШЕРИФ] " .. player.Name; bill.TextLabel.TextColor3 = Color3.fromRGB(0, 0, 255)
                        else bill.TextLabel.Text = player.Name; bill.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255) end
                    else
                        bill.TextLabel.Text = player.Name; bill.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                    end
                else
                    local bill = hrp:FindFirstChild("EspName")
                    if bill then bill:Destroy() end
                end
            end
        end
        task.wait(0.4)
    end
end)

task.spawn(function()
    while true do
        local gun = workspace:FindFirstChild("GunDrop") or workspace:FindFirstChild("Gun")
        if gun and gun:IsA("Model") and gun:FindFirstChild("MainPart") then
            local mainPart = gun.MainPart
            if Options.Mm2GunEsp and not mainPart:FindFirstChild("GunHighlight") and not Options.StreamerMode then
                local box = Instance.new("BoxHandleAdornment")
                box.Name = "GunHighlight"
                box.Size = Vector3.new(3, 3, 3)
                box.AlwaysOnTop = true
                box.Color3 = Color3.fromRGB(0, 255, 255)
                box.Transparency = 0.4
                box.Adornee = mainPart
                box.Parent = mainPart
            elseif Options.StreamerMode and mainPart:FindFirstChild("GunHighlight") then
                mainPart.GunHighlight:Destroy()
            end
            if Options.Mm2AutoPickup and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = LocalPlayer.Character.HumanoidRootPart
                local oldCFrame = hrp.CFrame
                Options.NoclipEnabled = true
                hrp.CFrame = mainPart.CFrame + Vector3.new(0, 2, 0)
                task.wait(0.2)
                hrp.CFrame = oldCFrame
                Options.NoclipEnabled = false
                task.wait(2.5)
            end
        end
        task.wait(0.5)
    end
end)

task.spawn(function()
    while true do
        if (Options.FlingMurderer or Options.FlingSheriff) and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = LocalPlayer.Character.HumanoidRootPart
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    local role = GetMM2Role(player)
                    local targetHrp = player.Character.HumanoidRootPart
                    if (Options.FlingMurderer and role == "Murderer") or (Options.FlingSheriff and role == "Sheriff") then
                        local oldCFrame = hrp.CFrame
                        local oldNoclip = Options.NoclipEnabled
                        Options.NoclipEnabled = true
                        hrp.CFrame = targetHrp.CFrame + Vector3.new(0, 0.2, 0)
                        task.wait(0.04)
                        Options.NoclipEnabled = false
                        for i = 1, 15 do
                            if targetHrp and hrp then
                                hrp.AssemblyLinearVelocity = Vector3.new(99999, 99999, 99999)
                                hrp.CFrame = targetHrp.CFrame * CFrame.new(0, 0, 0.1)
                                task.wait(0.01)
                            end
                        end
                        if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0); hrp.CFrame = oldCFrame end
                        Options.NoclipEnabled = oldNoclip
                        Options.FlingMurderer = false; Options.FlingSheriff = false
                        break
                    end
                end
            end
        end
        task.wait(0.2)
    end
end)

------------------------------------------------------------------------
-- НАСТРОЙКИ
------------------------------------------------------------------------
local function ToggleStreamerMode(state)
    Options.StreamerMode = state
    ScreenGui.Enabled = not state
end

CreateToggle(SettingsPage, "Режим Стримера (Скрыть для видео) [P]", false, function(state) ToggleStreamerMode(state) end)
CreateToggle(SettingsPage, "Анти-Кик защита (Обход)", true, function(state) Options.AntiKickEnabled = state end)

local function CreateColorBtn(color, name)
    local btn = Instance.new("TextButton")
    btn.Parent = SettingsPage
    btn.Size = UDim2.new(0, 220, 0, 30)
    btn.BackgroundColor3 = color
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.MouseButton1Click:Connect(function() Options.EspColor = color end)
end

CreateColorBtn(Color3.fromRGB(255, 0, 0), "Красный ESP")
CreateColorBtn(Color3.fromRGB(0, 255, 0), "Зеленый ESP")
CreateColorBtn(Color3.fromRGB(0, 160, 255), "Синий ESP")

local CloseButton = Instance.new("TextButton")
CloseButton.Parent = SettingsPage
CloseButton.Size = UDim2.new(0, 220, 0, 35)
CloseButton.BackgroundColor3 = Color3.fromRGB(120, 40, 40)
CloseButton.Text = "Удалить чит полностью"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.SourceSansBold
CloseButton.MouseButton1Click:Connect(function() FovCircle:Destroy(); ScreenGui:Destroy() end)

game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.P then
        ToggleStreamerMode(not Options.StreamerMode)
    end
end)
