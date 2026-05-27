--// HPG 8.5 V1 / EARLY 9.0
--// SINGLE FILE BUILD
--// MOBILE FOCUSED + CHAOTIC SURVIVAL ENGINE

repeat task.wait() until game:IsLoaded()

--// SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer

--// UI LIB
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "HPG 8.5 V1 / EARLY 9.0",
    LoadingTitle = "HPG SYSTEM",
    LoadingSubtitle = "Initializing Core...",
    ConfigurationSaving = {
        Enabled = false
    },
    KeySystem = false
})

--// CONFIG
getgenv().HPG = {
    AutoEat = false,
    AutoDrink = false,
    AutoSupply = false,
    AutoBunker = false,
    AutoRareHouse = false,

    WalkSpeed = 16,
    JumpPower = 50,
    Fly = false,
    FlySpeed = 65,
    Noclip = false,
    InfiniteJump = false,

    ESPFood = false,
    ESPMonsters = false,
    ESPFurniture = false,
    ESPCrafting = false,

    ThreatMode = "Both",
    SmartAI = false,

    HUD = true,
    MobileMode = true,

    State = "Safe"
}

--// PLAYER HELPERS
local function Char()
    return LP.Character or LP.CharacterAdded:Wait()
end

local function HRP()
    return Char():WaitForChild("HumanoidRootPart")
end

local function Hum()
    return Char():WaitForChild("Humanoid")
end

local function Notify(a,b)
    Rayfield:Notify({
        Title = a,
        Content = b,
        Duration = 4
    })
end

--// HUD
if CoreGui:FindFirstChild("HPG_HUD") then
    CoreGui.HPG_HUD:Destroy()
end

local HUD = Instance.new("ScreenGui")
HUD.Name = "HPG_HUD"
HUD.Parent = CoreGui
HUD.ResetOnSpawn = false

local MainHUD = Instance.new("Frame")
MainHUD.Parent = HUD
MainHUD.Size = UDim2.new(0,260,0,180)
MainHUD.Position = UDim2.new(0,15,0.55,0)
MainHUD.BackgroundColor3 = Color3.fromRGB(20,20,20)
MainHUD.Active = true
MainHUD.Draggable = true
MainHUD.BorderSizePixel = 0

Instance.new("UICorner",MainHUD).CornerRadius = UDim.new(0,12)

local Title = Instance.new("TextLabel")
Title.Parent = MainHUD
Title.Size = UDim2.new(1,0,0,28)
Title.BackgroundTransparency = 1
Title.Text = "HPG 8.5 V1"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextColor3 = Color3.new(1,1,1)

local Minimize = Instance.new("TextButton")
Minimize.Parent = MainHUD
Minimize.Size = UDim2.new(0,25,0,25)
Minimize.Position = UDim2.new(1,-30,0,2)
Minimize.Text = "-"
Minimize.BackgroundColor3 = Color3.fromRGB(40,40,40)
Minimize.TextColor3 = Color3.new(1,1,1)

local Info = Instance.new("TextLabel")
Info.Parent = MainHUD
Info.Position = UDim2.new(0,10,0,35)
Info.Size = UDim2.new(1,-20,1,-40)
Info.BackgroundTransparency = 1
Info.TextXAlignment = Enum.TextXAlignment.Left
Info.TextYAlignment = Enum.TextYAlignment.Top
Info.Font = Enum.Font.Code
Info.TextSize = 15
Info.TextColor3 = Color3.new(1,1,1)

local Minimized = false

Minimize.MouseButton1Click:Connect(function()
    Minimized = not Minimized

    if Minimized then
        MainHUD.Size = UDim2.new(0,260,0,30)
        Info.Visible = false
    else
        MainHUD.Size = UDim2.new(0,260,0,180)
        Info.Visible = true
    end
end)

UIS.InputBegan:Connect(function(i,gp)
    if gp then return end

    if i.KeyCode == Enum.KeyCode.RightControl then
        getgenv().HPG.HUD = not getgenv().HPG.HUD
        HUD.Enabled = getgenv().HPG.HUD
    end
end)

--// TABS
local Main = Window:CreateTab("Main",4483362458)
local PlayerTab = Window:CreateTab("Player",4483362458)
local Threats = Window:CreateTab("Threats",4483362458)
local ESP = Window:CreateTab("ESP",4483362458)
local TP = Window:CreateTab("Teleport",4483362458)
local Bring = Window:CreateTab("Bring",4483362458)
local Manage = Window:CreateTab("Management",4483362458)

--// MAIN
Main:CreateToggle({
    Name = "Auto Eat",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.AutoEat = v
    end
})

Main:CreateToggle({
    Name = "Auto Drink",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.AutoDrink = v
    end
})

Main:CreateToggle({
    Name = "Auto Supply Loot",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.AutoSupply = v
    end
})

Main:CreateToggle({
    Name = "Auto Bunker At Night",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.AutoBunker = v
    end
})

Main:CreateButton({
    Name = "Show/Hide HUD",
    Callback = function()
        HUD.Enabled = not HUD.Enabled
    end
})

--// PLAYER
PlayerTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16,150},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(v)
        getgenv().HPG.WalkSpeed = v
    end
})

PlayerTab:CreateSlider({
    Name = "JumpPower",
    Range = {50,200},
    Increment = 5,
    CurrentValue = 50,
    Callback = function(v)
        getgenv().HPG.JumpPower = v
    end
})

PlayerTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.Fly = v
    end
})

PlayerTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.Noclip = v
    end
})

PlayerTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.InfiniteJump = v
    end
})

--// THREATS
Threats:CreateToggle({
    Name = "Smart AI Avoidance",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.SmartAI = v
    end
})

Threats:CreateDropdown({
    Name = "Threat Mode",
    Options = {"Run","Jump","Both","Safe TP"},
    CurrentOption = "Both",
    MultipleOptions = false,
    Callback = function(v)
        getgenv().HPG.ThreatMode = v[1] or v
    end
})

--// ESP
ESP:CreateToggle({
    Name = "Food ESP",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.ESPFood = v
    end
})

ESP:CreateToggle({
    Name = "Monster ESP",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.ESPMonsters = v
    end
})

ESP:CreateToggle({
    Name = "Furniture ESP",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.ESPFurniture = v
    end
})

ESP:CreateToggle({
    Name = "Crafting ESP",
    CurrentValue = false,
    Callback = function(v)
        getgenv().HPG.ESPCrafting = v
    end
})

--// TELEPORT
local Waypoints = {}
local SelectedWaypoint = nil

TP:CreateInput({
    Name = "Waypoint Name",
    PlaceholderText = "Base",
    RemoveTextAfterFocusLost = false,
    Callback = function(txt)
        SelectedWaypoint = txt
    end
})

TP:CreateButton({
    Name = "Save Waypoint",
    Callback = function()
        if SelectedWaypoint then
            Waypoints[SelectedWaypoint] = HRP().CFrame
            Notify("Waypoint", "Saved "..SelectedWaypoint)
        end
    end
})

TP:CreateButton({
    Name = "Teleport To Waypoint",
    Callback = function()
        if SelectedWaypoint and Waypoints[SelectedWaypoint] then
            HRP().CFrame = Waypoints[SelectedWaypoint]
        end
    end
})

TP:CreateButton({
    Name = "Teleport Up",
    Callback = function()
        HRP().CFrame += Vector3.new(0,50,0)
    end
})

TP:CreateButton({
    Name = "Click TP Tool",
    Callback = function()
        local Tool = Instance.new("Tool")
        Tool.RequiresHandle = false
        Tool.Name = "Click TP"
        Tool.Parent = LP.Backpack

        Tool.Activated:Connect(function()
            local Mouse = LP:GetMouse()
            if Mouse.Hit then
                HRP().CFrame = Mouse.Hit + Vector3.new(0,5,0)
            end
        end)
    end
})

--// BRING
local Scanned = {}

Bring:CreateButton({
    Name = "Scan Objects",
    Callback = function()
        table.clear(Scanned)

        for _,v in pairs(Workspace:GetDescendants()) do
            if v:IsA("Tool") or v:IsA("Model") then
                table.insert(Scanned,v)
            end
        end

        Notify("Scanner", "Found "..#Scanned.." objects")
    end
})

Bring:CreateButton({
    Name = "Bring Food",
    Callback = function()
        for _,v in pairs(Scanned) do
            if v.Name:lower():find("pizza") or v.Name:lower():find("burger") then
                local p = v:FindFirstChild("Handle") or v:FindFirstChildWhichIsA("BasePart")
                if p then
                    p.CFrame = HRP().CFrame + Vector3.new(0,0,-5)
                end
            end
        end
    end
})

--// MANAGEMENT
Manage:CreateButton({
    Name = "Rejoin",
    Callback = function()
        TeleportService:Teleport(game.PlaceId,LP)
    end
})

Manage:CreateButton({
    Name = "Server Hop",
    Callback = function()
        Notify("HPG","Server hop placeholder")
    end
})

Manage:CreateButton({
    Name = "Destroy Script",
    Callback = function()
        HUD:Destroy()
        Rayfield:Destroy()
    end
})

--// FLY
local BV

RunService.RenderStepped:Connect(function()
    pcall(function()
        Hum().WalkSpeed = getgenv().HPG.WalkSpeed
        Hum().JumpPower = getgenv().HPG.JumpPower
    end)

    if getgenv().HPG.Noclip then
        for _,v in pairs(Char():GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = false
            end
        end
    end

    if getgenv().HPG.Fly then
        if not BV then
            BV = Instance.new("BodyVelocity")
            BV.MaxForce = Vector3.new(9e9,9e9,9e9)
            BV.Parent = HRP()
        end

        local cam = Workspace.CurrentCamera
        local move = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            move += cam.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.S) then
            move -= cam.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.A) then
            move -= cam.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.D) then
            move += cam.CFrame.RightVector
        end

        BV.Velocity = move * getgenv().HPG.FlySpeed
    else
        if BV then
            BV:Destroy()
            BV = nil
        end
    end
end)

--// INFINITE JUMP
UIS.JumpRequest:Connect(function()
    if getgenv().HPG.InfiniteJump then
        Hum():ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

--// AUTO SYSTEMS
spawn(function()
    while task.wait(1) do
        pcall(function()

            -- AUTO EAT/DRINK
            for _,tool in pairs(LP.Backpack:GetChildren()) do
                local n = tool.Name:lower()

                if getgenv().HPG.AutoEat then
                    if n:find("pizza") or n:find("burger") or n:find("donut") then
                        Hum():EquipTool(tool)
                        tool:Activate()
                    end
                end

                if getgenv().HPG.AutoDrink then
                    if n:find("cola") or n:find("water") then
                        Hum():EquipTool(tool)
                        tool:Activate()
                    end
                end
            end

            -- FULLBRIGHT NIGHT
            local Night = Lighting.ClockTime >= 18 or Lighting.ClockTime <= 6

            if Night then
                Lighting.Brightness = 3
                Lighting.GlobalShadows = false
            end

        end)
    end
end)

--// SMART AI
spawn(function()
    while task.wait(0.2) do
        if getgenv().HPG.SmartAI then
            for _,v in pairs(Workspace:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") then

                    local Name = v.Name:lower()
                    local Dist = (HRP().Position - v.HumanoidRootPart.Position).Magnitude

                    if Dist < 30 then
                        getgenv().HPG.State = "Escaping"

                        -- CATCHERS
                        if Name:find("catch") then
                            HRP().CFrame += Vector3.new(0,80,0)
                        end

                        -- POCONG
                        if Name:find("pocong") then
                            Hum().WalkSpeed = 120
                        end

                        -- SAMARA
                        if Name:find("samara") then
                            HRP().CFrame += (HRP().CFrame.LookVector * -40)
                        end

                    else
                        getgenv().HPG.State = "Safe"
                    end
                end
            end
        end
    end
end)

--// HUD LOOP
spawn(function()
    while task.wait(0.2) do

        local Food = LP:GetAttribute("Food") or 100
        local Water = LP:GetAttribute("Water") or 100

        local Phase = "Day"

        if Lighting.ClockTime >= 18 or Lighting.ClockTime <= 6 then
            Phase = "Night"
        end

        Info.Text =
            "Phase : "..Phase..
            "\nFood : "..Food..
            "\nWater : "..Water..
            "\nState : "..getgenv().HPG.State..
            "\nThreat Mode : "..getgenv().HPG.ThreatMode..
            "\nWalkSpeed : "..getgenv().HPG.WalkSpeed
    end
end)

Notify("HPG 8.5 V1","Loaded Successfully")
