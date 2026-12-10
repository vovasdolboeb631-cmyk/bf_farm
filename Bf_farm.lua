--============================================================
-- Delta Blox Fruits Multi-Farm Script (Educational)
-- Loader: Delta Executor
--============================================================

if not game:IsLoaded() then game.Loaded:Wait() end
local plr = game.Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local VIM = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")
local WS = game:GetService("Workspace")

--========== НАСТРОЙКИ ==========
local Settings = {
    AutoFarmLevada = false,
    AutoFarmRaids = false,
    AutoMirage = false,
    AutoSister = false,
    AutoFindFruits = false,
    AutoFarmLente = false,      -- лента у Игоря
    AutoAim = false,
    AutoV4 = false,
    AutoV4RaceTrials = false,
    AimPart = "Head",
    FruitDisplayOnScreen = true,
    AutoAttack = true,
    AttackDelay = 0.15,
}

--========== UI ==========
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "DeltaFarmUI"
local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 260, 0, 420)
Main.Position = UDim2.new(0, 20, 0.3, 0)
Main.BackgroundColor3 = Color3.fromRGB(25,25,30)
Main.BorderSizePixel = 0
Instance.new("UICorner", Main).CornerRadius = UDim.new(0,10)

local function makeToggle(name, y, getter, setter)
    local b = Instance.new("TextButton", Main)
    b.Size = UDim2.new(0, 230, 0, 30)
    b.Position = UDim2.new(0, 15, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(45,45,55)
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.Gotham
    b.TextSize = 14
    b.Text = name .. ": OFF"
    b.BorderSizePixel = 0
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
    b.MouseButton1Click:Connect(function()
        setter(not getter())
        b.Text = name .. ": " .. (getter() and "ON" or "OFF")
        b.BackgroundColor3 = getter() and Color3.fromRGB(0,140,70) or Color3.fromRGB(45,45,55)
    end)
end

makeToggle("Auto Farm Levada", 10, function() return Settings.AutoFarmLevada end, function(v) Settings.AutoFarmLevada = v end)
makeToggle("Auto Farm Raids", 45, function() return Settings.AutoFarmRaids end, function(v) Settings.AutoFarmRaids = v end)
makeToggle("Auto Mirage", 80, function() return Settings.AutoMirage end, function(v) Settings.AutoMirage = v end)
makeToggle("Auto Sister", 115, function() return Settings.AutoSister end, function(v) Settings.AutoSister = v end)
makeToggle("Auto Find Fruits", 150, function() return Settings.AutoFindFruits end, function(v) Settings.AutoFindFruits = v end)
makeToggle("Auto Farm Lente (Igor)", 185, function() return Settings.AutoFarmLente end, function(v) Settings.AutoFarmLente = v end)
makeToggle("PVP Aim", 220, function() return Settings.AutoAim end, function(v) Settings.AutoAim = v end)
makeToggle("Auto V4", 255, function() return Settings.AutoV4 end, function(v) Settings.AutoV4 = v end)
makeToggle("Auto V4 Race Trials", 290, function() return Settings.AutoV4RaceTrials end, function(v) Settings.AutoV4RaceTrials = v end)

--========== УТИЛИТЫ ==========
local function getChar()
    return plr.Character or plr.CharacterAdded:Wait()
end
local function getHRP()
    local c = getChar()
    return c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

local function teleport(cf)
    local hrp = getHRP()
    if hrp then hrp.CFrame = cf end
end

local function attack() -- Универсальная атака через инструменты
    local c = getChar()
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then
            t:Activate()
        end
    end
    -- Атака оружием в руке
    local tool = c:FindFirstChildOfClass("Tool")
    if tool then tool:Activate() end
end

local function getEnemies(maxDist)
    local list = {}
    local hrp = getHRP()
    if not hrp then return list end
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChildOfClass("Humanoid") then
            local h = v:FindFirstChildOfClass("Humanoid")
            local root = v:FindFirstChild("HumanoidRootPart")
            if h and root and h.Health > 0 and v ~= plr.Character then
                local dist = (root.Position - hrp.Position).Magnitude
                if dist <= (maxDist or 500) then
                    table.insert(list, {m=v, r=root, h=h, d=dist})
                end
            end
        end
    end
    table.sort(list, function(a,b) return a.d < b.d end)
    return list
end

--========== АВТО-АТАКА ==========
task.spawn(function()
    while task.wait(Settings.AttackDelay) do
        if Settings.AutoAttack then
            pcall(attack)
        end
    end
end)

--========== AUTO FARM LEVADA (пример: телепорт к ближайшему мобу) ==========
task.spawn(function()
    while task.wait(0.5) do
        if Settings.AutoFarmLevada then
            local e = getEnemies(300)[1]
            if e and e.r then
                pcall(function() teleport(CFrame.new(e.r.Position + Vector3.new(0,3,0))) end)
            end
        end
    end
end)

--========== AUTO RAIDS (используем стандартный ремоут активации) ==========
local function triggerRaid()
    -- В реальной игре оффсеты меняются; здесь концептуально
    local remote = RS:FindFirstChild("Raids", true) or RS:FindFirstChild("CommF_", true)
    if remote and remote:IsA("RemoteFunction") then
        pcall(function() remote:InvokeServer("Raids", "Start") end)
    end
end

task.spawn(function()
    while task.wait(2) do
        if Settings.AutoFarmRaids then
            pcall(triggerRaid)
            local e = getEnemies(600)[1]
            if e and e.r then
                pcall(function() teleport(CFrame.new(e.r.Position + Vector3.new(0,3,0))) end)
            end
        end
    end
end)

--========== AUTO MIRAGE ISLAND ==========
local MIRAGE_POS = Vector3.new(0, 0, 0) -- надо задать актуальные координаты
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoMirage then
            pcall(function() teleport(CFrame.new(MIRAGE_POS)) end)
            task.wait(0.5)
            pcall(attack)
        end
    end
end)

--========== AUTO SISTER (Sister's Quest) ==========
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoSister then
            -- Пример: найти NPC сестру и выполнить квест через Dialogue
            for _, npc in ipairs(WS:GetDescendants()) do
                if npc:IsA("Model") and npc.Name:lower():find("sister") then
                    local root = npc:FindFirstChild("HumanoidRootPart")
                    if root then
                        pcall(function() teleport(CFrame.new(root.Position + Vector3.new(0,3,0))) end)
                        -- Активация диалога
                        VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                        task.wait(0.1)
                        VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                        break
                    end
                end
            end
        end
    end
end)

--========== AUTO FIND FRUITS + ESP ==========
local FruitGui = Instance.new("Folder", ScreenGui)
FruitGui.Name = "FruitESP"

local function createESP(model, label)
    local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if not hrp then return end
    local billboard = Instance.new("BillboardGui", FruitGui)
    billboard.Adornee = hrp
    billboard.Size = UDim2.new(0,200,0,50)
    billboard.AlwaysOnTop = true
    billboard.StudsOffset = Vector3.new(0,3,0)
    local txt = Instance.new("TextLabel", billboard)
    txt.Size = UDim2.new(1,0,1,0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Color3.fromRGB(255,220,0)
    txt.TextStrokeTransparency = 0
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 16
    txt.Text = label
    return billboard
end

local trackedFruits = {}
task.spawn(function()
    while task.wait(1) do
        -- очистка, если выключено
        if not Settings.AutoFindFruits and Settings.FruitDisplayOnScreen then
            for _, b in ipairs(FruitGui:GetChildren()) do b:Destroy() end
            trackedFruits = {}
        end
        if Settings.AutoFindFruits then
            for _, v in ipairs(WS:GetDescendants()) do
                if v:IsA("Tool") and v:FindFirstChild("Handle") and not trackedFruits[v] then
                    local handle = v.Handle
                    local name = v.Name
                    -- фильтр фруктов (примерный)
                    if name:lower():find("fruit") or name:lower():find("bomb") 
                       or name:lower():find("flame") or name:lower():find("ice")
                       or name:lower():find("light") or name:lower():find("dark")
                       or name:lower():find("dough") or name:lower():find("dragon")
                       or name:lower():find("leopard") or name:lower():find("kitsune") then
                        local bb = createESP(v, name)
                        trackedFruits[v] = bb
                    end
                end
            end
        end
    end
end)

--========== AUTO FARM LENTE (Лента у Игоря) ==========
task.spawn(function()
    while task.wait(0.5) do
        if Settings.AutoFarmLente then
            -- Ищем Игоря и жмём E
            for _, npc in ipairs(WS:GetDescendants()) do
                if npc:IsA("Model") and npc.Name:lower():find("igor") then
                    local root = npc:FindFirstChild("HumanoidRootPart")
                    if root then
                        pcall(function() teleport(CFrame.new(root.Position + Vector3.new(0,3,0))) end)
                        task.wait(0.2)
                        VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                        task.wait(0.05)
                        VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                        task.wait(1)
                        -- Атака по мобам
                        local e = getEnemies(150)[1]
                        if e and e.r then
                            pcall(function() teleport(CFrame.new(e.r.Position + Vector3.new(0,3,0))) end)
                        end
                        break
                    end
                end
            end
        end
    end
end)

--========== PVP AIM ==========
local Camera = WS.CurrentCamera
local mouse = plr:GetMouse()

RunService.RenderStepped:Connect(function()
    if not Settings.AutoAim then return end
    local target = nil
    local closest = math.huge
    local hrp = getHRP()
    if not hrp then return end
    for _, p in ipairs(game.Players:GetPlayers()) do
        if p ~= plr and p.Character then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if root and hum and hum.Health > 0 then
                local part = p.Character:FindFirstChild(Settings.AimPart) or root
                local dist = (part.Position - hrp.Position).Magnitude
                if dist < closest and dist < 500 then
                    closest = dist
                    target = part
                end
            end
        end
    end
    if target then
        pcall(function()
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end)
        -- Авто-атака по цели
        pcall(attack)
    end
end)

--========== AUTO V4 ==========
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoV4 then
            -- Активация V4 через ремоут (название меняется)
            local v4remote = RS:FindFirstChild("ActivateV4", true) 
                          or RS:FindFirstChild("RaceV4", true)
            if v4remote and v4remote:IsA("RemoteEvent") then
                pcall(function() v4remote:FireServer() end)
            end
        end
    end
end)

--========== AUTO V4 RACE TRIALS ==========
task.spawn(function()
    while task.wait(2) do
        if Settings.AutoV4RaceTrials then
            -- Логика прохождения испытаний расы V4
            -- Требует нахождения контрольных точек/зоны
            for _, v in ipairs(WS:GetDescendants()) do
                if v:IsA("BasePart") and (v.Name:lower():find("trial") or v.Name:lower():find("race")) then
                    pcall(function() teleport(v.CFrame + Vector3.new(0,3,0)) end)
                    task.wait(0.3)
                    pcall(attack)
                end
            end
            -- Попытка активировать V4 при накоплении энергии
            local v4remote = RS:FindFirstChild("ActivateV4", true)
            if v4remote and v4remote:IsA("RemoteEvent") then
                pcall(function() v4remote:FireServer() end)
            end
        end
    end
end)

print("[DeltaFarm] Загружено. Использование нарушает ToS Roblox!")
