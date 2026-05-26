--// HPG 8.0 OMNI PRODUCTION ENGINE — UNROLLED MAXIMALIST SPECIFICATION (PATCHED MULTI-TAB)
--// AUTHOR: HPG SYSTEMS DEV TEAM
--// COMPATIBILITY: HIGH-TIER MOBILE/PC EXECUTION ENVIRONMENT
--// PROTOCOL: ZERO COMPRESSION / ALL FEATURES EXPLICITLY SEPARATED / SYNTAX PATCHED

assert(game, "Execution environment uninitialized.")

--// SYSTEM SERVICE REGISTRY
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local Debris = game:GetService("Debris")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")

--// GLOBAL CONFIGURATION MATRIX
local HPG_Engine = {
    _VERSION = "8.0.0-Maxima.Pro-Exploded-Patched",
    _IS_RUNNING = true,
    
    Config = {
        WalkSpeed = 16,
        FlySpeed = 50,
        FlyEnabled = false,
        TweenFlyActive = false,
        Noclip = false,
        MonsterAvoidance = true,
        Fullbright = false,
        AutoClockSync = true,
        AutoSupplySnatcher = true,
        EspFood = false,
        EspMaterials = false,
        EspLandmarks = false,
        HudVisible = true,
        HudWidth = 220,
        HudHeight = 115,
        AutoConsumeVitals = false,
        SelectedTargetFurniture = "None",
        EvasionMethod = "Both",
        EmergencyWarp = false,
        SafeDistanceThreshold = 25,
        CriticalPanicThreshold = 8,
        ActiveDomain = "None",
        DomainRadius = 60,
        ActiveThemePalette = "DefaultDark",
        AntiAfkProtection = true
    },
    
    State = {
        Vitals = { Food = 100, Water = 100 },
        Monsters = {},
        IsNightTime = false,
        Checkpoints = {},
        SelectedWaypoint = nil,
        WaypointNameInput = "Spot_1",
        ActiveEspObjects = {},
        DetectedFurnitures = {},
        IsEvading = false,
        SpeedOverdriveActive = false
    },
    
    Cache = {
        OriginalLighting = {
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            Brightness = Lighting.Brightness,
            ClockTime = Lighting.ClockTime,
            GlobalShadows = Lighting.GlobalShadows
        },
        Connections = {},
        Threads = {},
        Consumables = {"Pizza", "Cola", "Burger", "Donut", "BloxyCola", "WaterBottle", "BirthdayCake"}
    }
}

getgenv().HPG_Config = HPG_Engine.Config

--// MATHEMATICAL ENGINE LAYER
local RAD = math.rad
local SIN = math.sin
local COS = math.cos
local FLOOR = math.floor
local RANDOM = math.random
local CF_NEW = CFrame.new
local CF_ANGLES = CFrame.Angles
local V3_ZERO = Vector3.zero
local V3_NEW = Vector3.new

--// SYSTEM CORE UTILITIES
local function SafelyExecute(Closure, ErrorContext)
    local success, exception = pcall(Closure)
    if not success then
        warn("[HPG EXCEPTION] " .. tostring(ErrorContext) .. " -> " .. tostring(exception))
    end
    return success
end

local function GetLocalCharacter()
    return Players.LocalPlayer and Players.LocalPlayer.Character
end

local function GetRootPart()
    local char = GetLocalCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function GetHumanoid()
    local char = GetLocalCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function SystemNotify(Title, Content)
    if getgenv().Rayfield then
        getgenv().Rayfield:Notify({ Title = Title, Content = Content, Duration = 3 })
    end
end

--// UI SETUP FRAMEWORK
local FrameworkSuccess, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)
if not FrameworkSuccess or not Rayfield then error("UI Framework Pipeline Failed.") end
getgenv().Rayfield = Rayfield

local Window = Rayfield:CreateWindow({
    Name = "HPG 8.0 Maxima Exploded Pro",
    LoadingTitle = "HPG MASTER LOGIC SYSTEM",
    LoadingSubtitle = "Compiling Patched Feature Tree...",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false
})

local Tabs = {
    Controls = Window:CreateTab("Main Controls", 4483362458),
    Movement = Window:CreateTab("Movement & Morph", 4483362458),
    Teleport = Window:CreateTab("Threats & Warps", 4483362458),
    Assets   = Window:CreateTab("Radar & Assets", 4483362458)
}

--// NATIVE HUD FRAMEWORK
if CoreGui:FindFirstChild("HPG_StatusHUD_Mobile") then CoreGui.HPG_StatusHUD_Mobile:Destroy() end
local HudGui = Instance.new("ScreenGui", CoreGui)
HudGui.Name = "HPG_StatusHUD_Mobile"
local HudPanel = Instance.new("Frame", HudGui)
HudPanel.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
HudPanel.Size = UDim2.new(0, 220, 0, 115)
HudPanel.Position = UDim2.new(0, 15, 1, -145)
Instance.new("UICorner", HudPanel).CornerRadius = UDim.new(0, 8)
local HudStroke = Instance.new("UIStroke", HudPanel)
HudStroke.Color = Color3.fromRGB(40, 40, 45)

local function CreateHudLabel(Text, PosY)
    local label = Instance.new("TextLabel", HudPanel)
    label.Size = UDim2.new(1, -20, 0, 18)
    label.Position = UDim2.new(0, 10, 0, PosY)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(240, 240, 245)
    label.Font = Enum.Font.SourceSansBold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = Text
    return label
end

local PhaseLabel = CreateHudLabel("⏳ Cycle: Syncing...", 8)
local FoodLabel = CreateHudLabel("🍖 Food Matrix: Waiting...", 28)
local WaterLabel = CreateHudLabel("💧 Fluid Matrix: Waiting...", 48)
local TargetBunkerLabel = CreateHudLabel("🏠 Base Anchor: Unlinked", 68)
local AlarmLabel = CreateHudLabel("🚨 Threat Evaluator: ONLINE", 88)
AlarmLabel.TextColor3 = Color3.fromRGB(0, 220, 110)

--========================================================================================
-- FEATURE BLOCK 1: DEDICATED DOMAIN EXPANSION LAYER (UNLIMITED VOID / MALEVOLENT SHRINE)
--========================================================================================
table.insert(HPG_Engine.Cache.Threads, task.spawn(function()
    while HPG_Engine._IS_RUNNING do
        task.wait(0.2)
        local root = GetRootPart()
        if root and HPG_Engine.Config.ActiveDomain ~= "None" then
            local targets = {}
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= Players.LocalPlayer and player.Character then
                    local pRoot = player.Character:FindFirstChild("HumanoidRootPart")
                    if pRoot and (root.Position - pRoot.Position).Magnitude <= HPG_Engine.Config.DomainRadius then
                        table.insert(targets, pRoot)
                    end
                end
            end
            
            if #targets > 0 then
                if HPG_Engine.Config.ActiveDomain == "Unlimited Void" then
                    local bunkers = Workspace:FindFirstChild("Bunkers")
                    for _, tRoot in ipairs(targets) do
                        if not bunkers or not tRoot:IsDescendantOf(bunkers) then
                            local degreeOffset = 0
                            for _, furniture in pairs(HPG_Engine.State.DetectedFurnitures) do
                                if furniture and furniture.Parent then
                                    local fPart = furniture:IsA("BasePart") and furniture or furniture:FindFirstChildOfClass("BasePart")
                                    if fPart then
                                        degreeOffset = degreeOffset + 45
                                        fPart.CFrame = tRoot.CFrame * CF_NEW(SIN(RAD(degreeOffset)) * 5, 0, COS(RAD(degreeOffset)) * 5)
                                        fPart.Velocity = V3_ZERO
                                    end
                                end
                            end
                        end
                    end
                elseif HPG_Engine.Config.ActiveDomain == "Malevolent Shrine" and #HPG_Engine.State.Monsters > 0 then
                    for _, monster in ipairs(HPG_Engine.State.Monsters) do
                        local mRoot = monster:FindFirstChild("HumanoidRootPart")
                        local randomTarget = targets[RANDOM(1, #targets)]
                        if mRoot and randomTarget then
                            mRoot.CFrame = randomTarget.CFrame * CF_NEW(0, 1, -3)
                        end
                    end
                end
            end
        end
    end
end))

--========================================================================================
-- FEATURE BLOCK 2: DEDICATED RESOURCE & SUPPLY SNATCHER AUTOMATION
--========================================================================================
table.insert(HPG_Engine.Cache.Threads, task.spawn(function()
    while HPG_Engine._IS_RUNNING do
        task.wait(0.5)
        if HPG_Engine.Config.AutoSupplySnatcher and not HPG_Engine.State.IsNightTime then
            local root = GetRootPart()
            local bunkers = Workspace:FindFirstChild("Bunkers")
            if root then
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if not string.find(obj.Name, "Bunker") and (not bunkers or not obj:IsDescendantOf(bunkers)) then
                        if table.find(HPG_Engine.Cache.Consumables, obj.Name) or string.find(string.lower(obj.Name), "drop") then
                            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildOfClass("BasePart") or obj:FindFirstChild("Handle")
                            if part then
                                local currentCF = root.CFrame
                                root.CFrame = part.CFrame * CF_NEW(0, 3, 0)
                                task.wait(0.15)
                                local prompt = obj:FindFirstChildOfClass("ProximityPrompt") or part:FindFirstChildOfClass("ProximityPrompt")
                                if prompt and prompt.Enabled then
                                    fireproximityprompt(prompt, prompt.MaxActivationDistance)
                                end
                                task.wait(0.1)
                                root.CFrame = currentCF
                                break
                            end
                        end
                    end
                end
            end
        end
    end
end))

--========================================================================================
-- FEATURE BLOCK 3: DEDICATED THREAT DETECTION AND MONSTER SCANNER ENGINE
--========================================================================================
table.insert(HPG_Engine.Cache.Threads, task.spawn(function()
    while HPG_Engine._IS_RUNNING do
        task.wait(0.2)
        table.clear(HPG_Engine.State.Monsters)
        local root = GetRootPart()
        local minDistance = 9999
        local coreThreat = nil
        
        for _, folder in ipairs(Workspace:GetChildren()) do
            if folder:IsA("Folder") and string.find(folder.Name, "Night") then
                for _, monster in ipairs(folder:GetChildren()) do
                    if monster:IsA("Model") and monster:FindFirstChild("HumanoidRootPart") then
                        table.insert(HPG_Engine.State.Monsters, monster)
                        if root then
                            local dist = (root.Position - monster.HumanoidRootPart.Position).Magnitude
                            if dist < minDistance then
                                minDistance = dist
                                coreThreat = monster.HumanoidRootPart
                            end
                        end
                    end
                end
            end
        end
        
        if coreThreat and minDistance < HPG_Engine.Config.SafeDistanceThreshold then
            AlarmLabel.Text = "🚨 THREAT IMMINENT: " .. FLOOR(minDistance) .. " STUDS"
            AlarmLabel.TextColor3 = Color3.fromRGB(255, 35, 35)
            HPG_Engine.State.IsEvading = true
            
            if (HPG_Engine.Config.EvasionMethod == "Reactive Run" or HPG_Engine.Config.EvasionMethod == "Both") then
                local humanoid = GetHumanoid()
                if humanoid then humanoid.WalkSpeed = 65 end
                HPG_Engine.State.SpeedOverdriveActive = true
            end
            
            if HPG_Engine.Config.EmergencyWarp and minDistance <= HPG_Engine.Config.CriticalPanicThreshold then
                local bName = Players.LocalPlayer:GetAttribute("AssignedBunkerName")
                if bName and Workspace:FindFirstChild("Bunkers") and Workspace.Bunkers:FindFirstChild(bName) then
                    local spawn = Workspace.Bunkers[bName]:FindFirstChild("SpawnLocation")
                    if spawn and root then
                        root.CFrame = spawn.CFrame + V3_NEW(0, 3, 0)
                    end
                end
            end
        else
            AlarmLabel.Text = "🚨 Threat Metrics: SECURE"
            AlarmLabel.TextColor3 = Color3.fromRGB(0, 220, 110)
            HPG_Engine.State.IsEvading = false
            if HPG_Engine.State.SpeedOverdriveActive then
                local humanoid = GetHumanoid()
                if humanoid then humanoid.WalkSpeed = HPG_Engine.Config.WalkSpeed end
                HPG_Engine.State.SpeedOverdriveActive = false
            end
        end
    end
end))

--========================================================================================
-- FEATURE BLOCK 4: AUTOMATED VITALS METRICS AND EATING ENGINE (PATCHED)
--========================================================================================
table.insert(HPG_Engine.Cache.Threads, task.spawn(function()
    while HPG_Engine._IS_RUNNING do
        task.wait(0.5)
        local lp = Players.LocalPlayer
        local food = lp:GetAttribute("Food") or lp:GetAttribute("Hunger") or 100
        local water = lp:GetAttribute("Water") or lp:GetAttribute("Thirst") or 100
        local bunker = lp:GetAttribute("AssignedBunkerName") or "None"
        
        FoodLabel.Text = "🍖 Food Cache: " .. tostring(food) .. "%"
        WaterLabel.Text = "💧 Hydration: " .. tostring(water) .. "%"
        TargetBunkerLabel.Text = "🏠 Shelter Asset: " .. tostring(bunker)
        
        if HPG_Engine.Config.AutoConsumeVitals and (food < 35 or water < 35) then
            local backpack = lp:FindFirstChild("Backpack")
            local humanoid = GetHumanoid()
            if backpack and humanoid then
                for _, tool in ipairs(backpack:GetChildren()) do
                    if table.find(HPG_Engine.Cache.Consumables, tool.Name) then
                        humanoid:EquipTool(tool)
                        task.wait(0.05)
                        tool:Activate()
                        task.wait(0.3)
                        tool:Deactivate()
                        break
                    end
                end
            end
        end
    end
end))

--========================================================================================
-- FEATURE BLOCK 5: AUTOMATIC SERVER CLOCK RE-SYNCHRONIZATION LAYER
--========================================================================================
table.insert(HPG_Engine.Cache.Threads, task.spawn(function()
    while HPG_Engine._IS_RUNNING do
        task.wait(1.0)
        local isNight = (Lighting.ClockTime >= 18 or Lighting.ClockTime <= 6)
        PhaseLabel.Text = isNight and "⏳ Cycle: Night Phase" or "⏳ Cycle: Day Phase"
        
        if HPG_Engine.Config.AutoClockSync then
            HPG_Engine.State.IsNightTime = isNight
            if isNight then
                HPG_Engine.Config.Fullbright = true
            else
                HPG_Engine.Config.Fullbright = false
            end
        end
    end
end))

--========================================================================================
-- FEATURE BLOCK 6: DEDICATED ANTI-AFK DISCONNECT IMMUNITY ANCHOR
--========================================================================================
table.insert(HPG_Engine.Cache.Threads, task.spawn(function()
    while HPG_Engine._IS_RUNNING do
        task.wait(15)
        if HPG_Engine.Config.AntiAfkProtection then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0,0))
            end)
        end
    end
end))

--========================================================================================
-- FEATURE BLOCK 7: ENVIRONMENTAL WORLD ESP AND HIGHLIGHT SYSTEM
--========================================================================================
local function ApplyEsp(Object, Text, Color)
    if not Object or Object:FindFirstChild("HPG_ObjectiveESP") then return end
    local p = Object:IsA("BasePart") and Object or Object:FindFirstChildOfClass("BasePart") or Object:FindFirstChild("Handle")
    if not p then return end
    
    local gui = Instance.new("BillboardGui", p)
    gui.Name = "HPG_ObjectiveESP"
    gui.AlwaysOnTop = true
    gui.Size = UDim2.new(0, 100, 0, 25)
    
    local lbl = Instance.new("TextLabel", gui)
    lbl.Size = UDim2.new(1,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = Text
    lbl.TextColor3 = Color
    lbl.Font = Enum.Font.SourceSansBold
    lbl.TextSize = 13
    
    local hl = Instance.new("Highlight", Object)
    hl.Name = "HPG_ObjectiveHighlight"
    hl.FillColor = Color
    hl.FillTransparency = 0.7
    
    table.insert(HPG_Engine.State.ActiveEspObjects, {Object = Object, Gui = gui, High = hl})
end

local function ClearEsp()
    for _, item in ipairs(HPG_Engine.State.ActiveEspObjects) do
        if item.Gui then item.Gui:Destroy() end
        if item.High then item.High:Destroy() end
    end
    table.clear(HPG_Engine.State.ActiveEspObjects)
end

table.insert(HPG_Engine.Cache.Threads, task.spawn(function()
    while HPG_Engine._IS_RUNNING do
        task.wait(1.0)
        if not HPG_Engine.Config.EspFood and not HPG_Engine.Config.EspMaterials and not HPG_Engine.Config.EspLandmarks then
            ClearEsp()
        else
            for _, item in ipairs(Workspace:GetChildren()) do
                if HPG_Engine.Config.EspFood then
                    if table.find({"Pizza", "Burger", "Donut"}, item.Name) then
                        ApplyEsp(item, "🍔 " .. item.Name, Color3.fromRGB(255, 160, 10))
                    elseif table.find({"Cola", "BloxyCola", "WaterBottle"}, item.Name) then
                        ApplyEsp(item, "💧 " .. item.Name, Color3.fromRGB(10, 170, 255))
                    end
                end
                if HPG_Engine.Config.EspMaterials and item:IsA("Model") and table.find({"Stick", "Stone", "Bush"}, item.Name) then
                    ApplyEsp(item, "🌿 Node: " .. item.Name, Color3.fromRGB(10, 240, 130))
                end
                if HPG_Engine.Config.EspLandmarks and item:IsA("BasePart") and string.find(string.lower(item.Name), "spawn") then
                    ApplyEsp(item, "🚩 Location Target", Color3.fromRGB(220, 80, 255))
                end
            end
        end
    end
end))

--========================================================================================
-- FEATURE BLOCK 8: NATIVE RENDER STEPPED SYSTEMS RUNNER (NOCLIP / FULLBRIGHT / FLIGHT)
--========================================================================================
table.insert(HPG_Engine.Cache.Connections, RunService.RenderStepped:Connect(function()
    local root = GetRootPart()
    local humanoid = GetHumanoid()
    if not root or not humanoid then return end
    
    if HPG_Engine.Config.Noclip then
        for _, part in ipairs(Players.LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
    
    if HPG_Engine.Config.Fullbright then
        Lighting.Ambient = Color3.fromRGB(255,255,255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
    end
    
    if not HPG_Engine.Config.FlyEnabled and not HPG_Engine.State.SpeedOverdriveActive then
        humanoid.WalkSpeed = HPG_Engine.Config.WalkSpeed
    end
    
    if HPG_Engine.Config.FlyEnabled and not HPG_Engine.Config.TweenFlyActive then
        local cam = Workspace.CurrentCamera
        if cam then
            local dir = V3_ZERO
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
            root.Velocity = dir * HPG_Engine.Config.FlySpeed
        end
    end
end))

--========================================================================================
-- FEATURE BLOCK 9: INFINITE YIELD BACKEND INTERCEPT CHAT PARSER PROXY
--========================================================================================
table.insert(HPG_Engine.Cache.Connections, Players.LocalPlayer.Chatted:Connect(function(msg)
    local args = string.split(string.lower(msg), " ")
    if args[1] == "/w" and args[2] then
        local cmd = args[2]
        if cmd == "speed" and args[3] then
            HPG_Engine.Config.WalkSpeed = tonumber(args[3]) or 16
        elseif cmd == "fly" then
            HPG_Engine.Config.FlyEnabled = not HPG_Engine.Config.FlyEnabled
        elseif cmd == "noclip" then
            HPG_Engine.Config.Noclip = not HPG_Engine.Config.Noclip
        elseif cmd == "emergency" then
            local bName = Players.LocalPlayer:GetAttribute("AssignedBunkerName")
            local r = GetRootPart()
            if r and bName and Workspace:FindFirstChild("Bunkers") and Workspace.Bunkers:FindFirstChild(bName) then
                local spawn = Workspace.Bunkers[bName]:FindFirstChild("SpawnLocation")
                if spawn then r.CFrame = spawn.CFrame + V3_NEW(0,3,0) end
            end
        end
    end
end))

--========================================================================================
-- FEATURE BLOCK 10: USER INPUT HANDLERS (INFINITE JUMP INTERCEPTOR)
--========================================================================================
table.insert(HPG_Engine.Cache.Connections, UserInputService.JumpRequest:Connect(function()
    if (HPG_Engine.Config.EvasionMethod == "Infinite Jump" or HPG_Engine.Config.EvasionMethod == "Both") and HPG_Engine.State.IsEvading then
        local hum = GetHumanoid()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

--========================================================================================
-- FEATURE BLOCK 11: CORE INTERFACE REGISTER & USER INTERFACE CALLBACK COMPILING
--========================================================================================

-- Tab 1: Controls Initialization
SafelyExecute(function()
    Tabs.Controls:CreateDropdown({Name = "Active Domain Matrix Engine", Options = {"None", "Unlimited Void", "Malevolent Shrine"}, CurrentOption = "None", MultipleOptions = false, Callback = function(s) HPG_Engine.Config.ActiveDomain = s[1] or s end})
    Tabs.Controls:CreateSlider({Name = "Domain Target Vector Radius", Min = 20, Max = 150, CurrentValue = 60, Increment = 5, Callback = function(v) HPG_Engine.Config.DomainRadius = v end})
    Tabs.Controls:CreateToggle({Name = "Auto Match Time/Clock Engine", CurrentValue = true, Callback = function(v) HPG_Engine.Config.AutoClockSync = v end})
    Tabs.Controls:CreateToggle({Name = "Auto Ground Supply Magnet", CurrentValue = true, Callback = function(v) HPG_Engine.Config.AutoSupplySnatcher = v end})
    Tabs.Controls:CreateToggle({Name = "Auto Consumption Vitals Engine", CurrentValue = false, Callback = function(v) HPG_Engine.Config.AutoConsumeVitals = v end})
    Tabs.Controls:CreateToggle({Name = "Persistent Anti-AFK Protection", CurrentValue = true, Callback = function(v) HPG_Engine.Config.AntiAfkProtection = v end})
    Tabs.Controls:CreateButton({Name = "Complete System Core Shutdown", Callback = function()
        HPG_Engine._IS_RUNNING = false
        if HudGui then HudGui:Destroy() end
        for _, c in ipairs(HPG_Engine.Cache.Connections) do pcall(c.Disconnect, c) end
        for _, t in ipairs(HPG_Engine.Cache.Threads) do pcall(task.cancel, t) end
        ClearEsp()
        if getgenv().Rayfield then getgenv().Rayfield:Destroy() end
    end})
end, "Tabs.Controls Registration")

-- Tab 2: Movement Initialization
SafelyExecute(function()
    Tabs.Movement:CreateInput({Name = "Target Vector Walkspeed", PlaceholderText = "16", RemoveTextAfterFocusLost = false, Callback = function(t) HPG_Engine.Config.WalkSpeed = tonumber(t) or 16 end})
    Tabs.Movement:CreateToggle({Name = "Linear Physics Flight Mechanism", CurrentValue = false, Callback = function(v) HPG_Engine.Config.FlyEnabled = v HPG_Engine.Config.TweenFlyActive = false end})
    Tabs.Movement:CreateToggle({Name = "Anti-Cheat Bypass Flight Layer", CurrentValue = false, Callback = function(v) HPG_Engine.Config.FlyEnabled = v HPG_Engine.Config.TweenFlyActive = v end})
    Tabs.Movement:CreateToggle({Name = "Noclip Part-Collision Bypass", CurrentValue = false, Callback = function(v) HPG_Engine.Config.Noclip = v end})
    Tabs.Movement:CreateButton({Name = "Get Click-to-Teleport Tool Asset", Callback = function()
        local bp = Players.LocalPlayer:FindFirstChild("Backpack")
        if bp then
            local t = Instance.new("Tool", bp)
            t.Name = "HPG Click Warp"
            t.RequiresHandle = false
            t.Activated:Connect(function()
                local root = GetRootPart()
                local mouse = Players.LocalPlayer:GetMouse()
                if root and mouse.Hit then root.CFrame = CF_NEW(mouse.Hit.Position + V3_NEW(0,3,0)) end
            end)
        end
    end})
    Tabs.Movement:CreateButton({Name = "Re-Render Structural Camouflage Morph", Callback = function()
        local char = GetLocalCharacter()
        if char then
            for _, part in ipairs(char:GetChildren()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.Color = Color3.fromRGB(30, 30, 35)
                    part.Material = Enum.Material.CorrodedMetal
                end
            end
        end
    end})
end, "Tabs.Movement Registration")

-- Tab 3: Teleport & Threats Initialization
SafelyExecute(function()
    Tabs.Teleport:CreateDropdown({Name = "Evasion Avoidance Selection", Options = {"Infinite Jump", "Reactive Run", "Both"}, CurrentOption = "Both", MultipleOptions = false, Callback = function(s) HPG_Engine.Config.EvasionMethod = s[1] or s end})
    Tabs.Teleport:CreateToggle({Name = "Panic Critical Base Teleport", CurrentValue = false, Callback = function(v) HPG_Engine.Config.EmergencyWarp = v end})
    Tabs.Teleport:CreateButton({Name = "Force Teleport to Home Base", Callback = function()
        local bName = Players.LocalPlayer:GetAttribute("AssignedBunkerName")
        local r = GetRootPart()
        if r and bName and Workspace:FindFirstChild("Bunkers") and Workspace.Bunkers:FindFirstChild(bName) then
            local spawn = Workspace.Bunkers[bName]:FindFirstChild("SpawnLocation")
            if spawn then r.CFrame = spawn.CFrame + V3_NEW(0,3,0) end
        end
    end})
    Tabs.Teleport:CreateButton({Name = "Warp to Safe Trading Output Sector", Callback = function()
        local r = GetRootPart()
        if r then r.CFrame = CF_NEW(143, 5, -118) end
    end})
    Tabs.Teleport:CreateButton({Name = "Trigger Instant Clean Server Hop", Callback = function()
        if #Players:GetPlayers() > 1 then TeleportService:Teleport(game.PlaceId, Players.LocalPlayer) end
    end})

    -- Waypoint Registration Sub-Block
    Tabs.Teleport:CreateInput({Name = "Waypoint Registry Key Label", PlaceholderText = "Spot_1", RemoveTextAfterFocusLost = false, Callback = function(t) if t ~= "" then HPG_Engine.State.WaypointNameInput = t end end})
    Tabs.Teleport:CreateButton({Name = "Write Current Vector Coordinates (+)", Callback = function()
        local r = GetRootPart()
        if r then HPG_Engine.State.Checkpoints[HPG_Engine.State.WaypointNameInput] = r.CFrame end
    end})
    Tabs.Teleport:CreateButton({Name = "Execute Warp to Saved Target Coordinates", Callback = function()
        local r = GetRootPart()
        local savedCF = HPG_Engine.State.Checkpoints[HPG_Engine.State.WaypointNameInput]
        if r and savedCF then r.CFrame = savedCF end
    end})
end, "Tabs.Teleport Registration")

-- Tab 4: Assets & Radar Highlights Initialization
SafelyExecute(function()
    Tabs.Assets:CreateToggle({Name = "Draw Food Proximity ESP Visualizers", CurrentValue = false, Callback = function(v) HPG_Engine.Config.EspFood = v end})
    Tabs.Assets:CreateToggle({Name = "Draw Resource Nodes ESP Visualizers", CurrentValue = false, Callback = function(v) HPG_Engine.Config.EspMaterials = v end})
    Tabs.Assets:CreateToggle({Name = "Draw Map Landmark Navigation Highlights", CurrentValue = false, Callback = function(v) HPG_Engine.Config.EspLandmarks = v end})

    Tabs.Assets:CreateButton({Name = "Execute Sector Grid Scan for Furnitures", Callback = function()
        table.clear(HPG_Engine.State.DetectedFurnitures)
        for _, item in ipairs(Workspace:GetDescendants()) do
            if item:IsA("Model") and (item:FindFirstChild("Furniture") or string.find(string.lower(item.Name), "chair") or string.find(string.lower(item.Name), "table")) then
                HPG_Engine.State.DetectedFurnitures[item.Name] = item
            end
        end
    end})
    Tabs.Assets:CreateButton({Name = "Bring All Detected Sector Objects to Player", Callback = function()
        local r = GetRootPart()
        if r then
            for _, f in pairs(HPG_Engine.State.DetectedFurnitures) do
                if f and f.Parent then
                    local p = f:IsA("BasePart") and f or f:FindFirstChildOfClass("BasePart")
                    if p then p.CFrame = r.CFrame * CF_NEW(0, 0, -5) end
                end
            end
        end
    end})
end, "Tabs.Assets Registration")

SystemNotify("Exploded Engine Operational", "All systems explicitly separated and compiled successfully.")
