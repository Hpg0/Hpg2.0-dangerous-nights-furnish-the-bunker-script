--// =========================================================
--// HPG 8.2 V2 HYBRID ENGINE
--// DANGEROUS NIGHT HYBRID RUNTIME
--// FEATURES + DIAGNOSTICS + RECONCILIATION
--// =========================================================

assert(game, "Execution environment failed.")

--// =========================================================
--// SERVICES
--// =========================================================

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

--// =========================================================
--// ENGINE CORE
--// =========================================================

local HPG = {

    Version = "8.2 V2",

    Running = true,

    Config = {

        WalkSpeed = 16,
        FlySpeed = 55,

        Fly = false,
        TweenFly = false,
        Noclip = false,
        Fullbright = false,

        AutoSnatcher = true,
        AutoVitals = false,
        AutoClockSync = true,
        AutoAntiAFK = true,

        MonsterESP = false,
        FoodESP = false,
        MaterialESP = false,
        LandmarkESP = false,

        InfiniteJump = true,

        ThreatRun = true,
        PanicWarp = false,

        ThreatDistance = 35,
        PanicDistance = 8,

        ScanDelay = 1,

        HudVisible = true
    },

    State = {

        IsNight = false,
        ThreatDetected = false,
        LastError = "None",
        LastModule = "None",

        ClosestMonster = nil,

        RuntimeSeconds = 0,

        Food = 100,
        Water = 100,

        Bunker = "Unknown"
    },

    Cache = {

        Connections = {},
        Threads = {},
        ESP = {},
        Logs = {},
        Waypoints = {},
        Furniture = {},

        Consumables = {
            "Pizza",
            "Burger",
            "Cola",
            "BloxyCola",
            "WaterBottle",
            "Donut"
        }
    }
}

--// =========================================================
--// DIAGNOSTICS CORE
--// =========================================================

local Diagnostics = {}

function Diagnostics:Log(Module, Text)

    local Final = "[HPG]["..Module.."] "..Text

    print(Final)

    table.insert(HPG.Cache.Logs, 1, Final)

    if #HPG.Cache.Logs > 40 then
        table.remove(HPG.Cache.Logs, #HPG.Cache.Logs)
    end
end

function Diagnostics:Error(Module, ErrorText)

    warn("[HPG FAILURE]["..Module.."] "..tostring(ErrorText))

    HPG.State.LastModule = Module
    HPG.State.LastError = tostring(ErrorText)

    self:Log(Module, "FAILURE DETECTED")
end

function Diagnostics:Protect(Module, Callback)

    local Success, ErrorText = pcall(Callback)

    if not Success then
        self:Error(Module, ErrorText)
    end
end

function Diagnostics:Heartbeat(Module)

    self:Log(Module, "HEARTBEAT ACTIVE")
end

--// =========================================================
--// UTILITIES
--// =========================================================

local Utility = {}

function Utility:GetCharacter()
    return LocalPlayer.Character
end

function Utility:GetRoot()

    local Character = self:GetCharacter()

    if Character then
        return Character:FindFirstChild("HumanoidRootPart")
    end
end

function Utility:GetHumanoid()

    local Character = self:GetCharacter()

    if Character then
        return Character:FindFirstChildOfClass("Humanoid")
    end
end

function Utility:Teleport(CF)

    local Root = self:GetRoot()

    if Root then
        Root.CFrame = CF
    end
end

function Utility:Notify(Title, Content)

    if Rayfield then

        Rayfield:Notify({
            Title = Title,
            Content = Content,
            Duration = 4
        })
    end
end

--// =========================================================
--// LOADER
--// =========================================================

local Loader = Instance.new("ScreenGui")
Loader.Name = "HPG82V2Loader"
Loader.Parent = CoreGui
Loader.ResetOnSpawn = false

local Main = Instance.new("Frame")
Main.Parent = Loader
Main.Size = UDim2.new(0,340,0,190)
Main.Position = UDim2.new(.5,-170,.5,-95)
Main.BackgroundColor3 = Color3.fromRGB(15,15,15)

Instance.new("UICorner", Main)

local Title = Instance.new("TextLabel")
Title.Parent = Main
Title.Size = UDim2.new(1,0,0,60)
Title.BackgroundTransparency = 1
Title.Text = "HPG 8.2 V2"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 30
Title.TextColor3 = Color3.new(1,1,1)

local Loading = Instance.new("TextLabel")
Loading.Parent = Main
Loading.Size = UDim2.new(1,0,0,40)
Loading.Position = UDim2.new(0,0,0,90)
Loading.BackgroundTransparency = 1
Loading.Font = Enum.Font.Code
Loading.TextSize = 22
Loading.TextColor3 = Color3.fromRGB(0,255,127)

for i = 1,100 do

    Loading.Text = "[~"..i.."%]"
    task.wait(.01)
end

task.wait(.5)

Loader:Destroy()

--// =========================================================
--// RAYFIELD
--// =========================================================

local Success, Rayfield = pcall(function()

    return loadstring(game:HttpGet(
        "https://sirius.menu/rayfield"
    ))()
end)

if not Success then
    warn("Rayfield failed.")
    return
end

--// =========================================================
--// WINDOW
--// =========================================================

local Window = Rayfield:CreateWindow({

    Name = "HPG 8.2 V2 HYBRID",

    LoadingTitle = "HPG Runtime",

    LoadingSubtitle = "Diagnostics + Production",

    ConfigurationSaving = {
        Enabled = false
    },

    KeySystem = false
})

--// =========================================================
--// TABS
--// =========================================================

local MainTab = Window:CreateTab("Main", 4483362458)
local MovementTab = Window:CreateTab("Movement", 4483362458)
local ESPTab = Window:CreateTab("ESP", 4483362458)
local ThreatTab = Window:CreateTab("Threat", 4483362458)
local AssetsTab = Window:CreateTab("Assets", 4483362458)
local UtilityTab = Window:CreateTab("Utility", 4483362458)
local DebugTab = Window:CreateTab("Diagnostics", 4483362458)

--// =========================================================
--// HUD
--// =========================================================

local HUD = Instance.new("ScreenGui")
HUD.Name = "HPG82V2HUD"
HUD.Parent = CoreGui

local Panel = Instance.new("Frame")
Panel.Parent = HUD
Panel.Size = UDim2.new(0,240,0,145)
Panel.Position = UDim2.new(0,15,1,-165)
Panel.BackgroundColor3 = Color3.fromRGB(12,12,12)

Instance.new("UICorner", Panel)

local function CreateLabel(Text, Y)

    local Label = Instance.new("TextLabel")

    Label.Parent = Panel
    Label.Size = UDim2.new(1,-10,0,18)
    Label.Position = UDim2.new(0,5,0,Y)

    Label.BackgroundTransparency = 1

    Label.TextColor3 = Color3.new(1,1,1)
    Label.Font = Enum.Font.Code
    Label.TextSize = 14

    Label.TextXAlignment = Enum.TextXAlignment.Left

    Label.Text = Text

    return Label
end

local RuntimeLabel = CreateLabel("Runtime: 0s", 5)
local ThreatLabel = CreateLabel("Threat: SAFE", 25)
local FoodLabel = CreateLabel("Food: 100%", 45)
local WaterLabel = CreateLabel("Water: 100%", 65)
local BunkerLabel = CreateLabel("Bunker: Unknown", 85)
local FailureLabel = CreateLabel("Last Failure: None", 105)

--// =========================================================
--// RUNTIME CLOCK
--// =========================================================

table.insert(HPG.Cache.Threads, task.spawn(function()

    while HPG.Running do

        task.wait(1)

        HPG.State.RuntimeSeconds += 1

        RuntimeLabel.Text =
            "Runtime: "..HPG.State.RuntimeSeconds.."s"
    end
end))

--// =========================================================
--// NIGHT DETECTOR
--// =========================================================

table.insert(HPG.Cache.Threads, task.spawn(function()

    while HPG.Running do

        task.wait(1)

        Diagnostics:Protect("ClockSync", function()

            local IsNight =
                Lighting.ClockTime >= 18
                or Lighting.ClockTime <= 6

            HPG.State.IsNight = IsNight

            if HPG.Config.AutoClockSync then
                HPG.Config.Fullbright = IsNight
            end
        end)
    end
end))

--// =========================================================
--// AUTO VITALS
--// =========================================================

table.insert(HPG.Cache.Threads, task.spawn(function()

    while HPG.Running do

        task.wait(.5)

        Diagnostics:Protect("Vitals", function()

            local Food =
                LocalPlayer:GetAttribute("Food")
                or LocalPlayer:GetAttribute("Hunger")
                or 100

            local Water =
                LocalPlayer:GetAttribute("Water")
                or LocalPlayer:GetAttribute("Thirst")
                or 100

            HPG.State.Food = Food
            HPG.State.Water = Water

            FoodLabel.Text = "Food: "..Food.."%"
            WaterLabel.Text = "Water: "..Water.."%"

            local Bunker =
                LocalPlayer:GetAttribute("AssignedBunkerName")
                or "Unknown"

            BunkerLabel.Text =
                "Bunker: "..Bunker

            if HPG.Config.AutoVitals then

                local Backpack =
                    LocalPlayer:FindFirstChild("Backpack")

                local Humanoid =
                    Utility:GetHumanoid()

                if Backpack and Humanoid then

                    if Food < 35 or Water < 35 then

                        for _, Tool in pairs(
                            Backpack:GetChildren()
                        ) do

                            if table.find(
                                HPG.Cache.Consumables,
                                Tool.Name
                            ) then

                                Humanoid:EquipTool(Tool)

                                task.wait(.1)

                                Tool:Activate()

                                break
                            end
                        end
                    end
                end
            end
        end)
    end
end))

--// =========================================================
--// AUTO ANTI AFK
--// =========================================================

table.insert(HPG.Cache.Threads, task.spawn(function()

    while HPG.Running do

        task.wait(15)

        Diagnostics:Protect("AntiAFK", function()

            if HPG.Config.AutoAntiAFK then

                VirtualUser:CaptureController()

                VirtualUser:ClickButton2(
                    Vector2.new()
                )
            end
        end)
    end
end))

--// =========================================================
--// AUTO SNATCHER
--// =========================================================

table.insert(HPG.Cache.Threads, task.spawn(function()

    while HPG.Running do

        task.wait(.7)

        Diagnostics:Protect("AutoSnatcher", function()

            if not HPG.Config.AutoSnatcher then
                return
            end

            local Root = Utility:GetRoot()

            if not Root then
                return
            end

            for _, Item in pairs(
                Workspace:GetChildren()
            ) do

                local Lower =
                    string.lower(Item.Name)

                if string.find(Lower, "pizza")
                or string.find(Lower, "burger")
                or string.find(Lower, "cola")
                or string.find(Lower, "drop") then

                    local Part =
                        Item:IsA("BasePart")
                        and Item
                        or Item:FindFirstChildOfClass(
                            "BasePart"
                        )

                    if Part then

                        local Old = Root.CFrame

                        Root.CFrame =
                            Part.CFrame
                            + Vector3.new(0,3,0)

                        task.wait(.15)

                        local Prompt =
                            Item:FindFirstChildOfClass(
                                "ProximityPrompt"
                            )

                        if Prompt then
                            fireproximityprompt(Prompt)
                        end

                        task.wait(.1)

                        Root.CFrame = Old

                        break
                    end
                end
            end
        end)
    end
end))

--// =========================================================
--// THREAT SYSTEM
--// =========================================================

table.insert(HPG.Cache.Threads, task.spawn(function()

    while HPG.Running do

        task.wait(.4)

        Diagnostics:Protect("ThreatSystem", function()

            local Root = Utility:GetRoot()

            if not Root then
                return
            end

            HPG.State.ThreatDetected = false

            local Closest = math.huge

            for _, Folder in pairs(
                Workspace:GetChildren()
            ) do

                if Folder:IsA("Folder")
                and string.find(Folder.Name, "Night") then

                    for _, Monster in pairs(
                        Folder:GetChildren()
                    ) do

                        local MRoot =
                            Monster:FindFirstChild(
                                "HumanoidRootPart"
                            )

                        if MRoot then

                            local Distance =
                                (
                                    Root.Position
                                    - MRoot.Position
                                ).Magnitude

                            if Distance < Closest then
                                Closest = Distance
                            end

                            if Distance <=
                                HPG.Config.ThreatDistance then

                                HPG.State.ThreatDetected = true

                                ThreatLabel.Text =
                                    "Threat: "..math.floor(
                                        Distance
                                    ).." studs"

                                local Humanoid =
                                    Utility:GetHumanoid()

                                if Humanoid
                                and HPG.Config.ThreatRun then

                                    Humanoid.WalkSpeed = 60
                                end

                                if HPG.Config.PanicWarp
                                and Distance <=
                                    HPG.Config.PanicDistance then

                                    local Bunker =
                                        LocalPlayer:GetAttribute(
                                            "AssignedBunkerName"
                                        )

                                    if Bunker
                                    and Workspace:FindFirstChild(
                                        "Bunkers"
                                    ) then

                                        local Folder2 =
                                            Workspace.Bunkers:
                                            FindFirstChild(
                                                Bunker
                                            )

                                        if Folder2 then

                                            local Spawn =
                                                Folder2:
                                                FindFirstChild(
                                                    "SpawnLocation"
                                                )

                                            if Spawn then

                                                Root.CFrame =
                                                    Spawn.CFrame
                                                    + Vector3.new(
                                                        0,
                                                        3,
                                                        0
                                                    )
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if not HPG.State.ThreatDetected then

                ThreatLabel.Text = "Threat: SAFE"

                local Humanoid =
                    Utility:GetHumanoid()

                if Humanoid then
                    Humanoid.WalkSpeed =
                        HPG.Config.WalkSpeed
                end
            end
        end)
    end
end))

--// =========================================================
--// ESP ENGINE
--// =========================================================

local function ApplyESP(Object, Text, Color)

    if not Object then
        return
    end

    if Object:FindFirstChild("HPGESP") then
        return
    end

    local Part =
        Object:IsA("BasePart")
        and Object
        or Object:FindFirstChildOfClass("BasePart")

    if not Part then
        return
    end

    local Billboard =
        Instance.new("BillboardGui")

    Billboard.Name = "HPGESP"
    Billboard.Parent = Part

    Billboard.Size = UDim2.new(0,100,0,25)
    Billboard.AlwaysOnTop = true

    local Label =
        Instance.new("TextLabel")

    Label.Parent = Billboard
    Label.Size = UDim2.new(1,0,1,0)

    Label.BackgroundTransparency = 1

    Label.Text = Text
    Label.TextColor3 = Color
    Label.Font = Enum.Font.Code
    Label.TextSize = 14

    local Highlight =
        Instance.new("Highlight")

    Highlight.Parent = Object
    Highlight.FillColor = Color
    Highlight.FillTransparency = .5
end

table.insert(HPG.Cache.Threads, task.spawn(function()

    while HPG.Running do

        task.wait(1)

        Diagnostics:Protect("ESP", function()

            for _, Object in pairs(
                Workspace:GetChildren()
            ) do

                if HPG.Config.FoodESP then

                    if string.find(
                        string.lower(Object.Name),
                        "pizza"
                    ) then

                        ApplyESP(
                            Object,
                            "FOOD",
                            Color3.fromRGB(
                                255,
                                170,
                                0
                            )
                        )
                    end
                end

                if HPG.Config.MaterialESP then

                    if string.find(
                        string.lower(Object.Name),
                        "stick"
                    ) then

                        ApplyESP(
                            Object,
                            "RESOURCE",
                            Color3.fromRGB(
                                0,
                                255,
                                120
                            )
                        )
                    end
                end

                if HPG.Config.LandmarkESP then

                    if string.find(
                        string.lower(Object.Name),
                        "spawn"
                    ) then

                        ApplyESP(
                            Object,
                            "LANDMARK",
                            Color3.fromRGB(
                                255,
                                0,
                                255
                            )
                        )
                    end
                end
            end
        end)
    end
end))

--// =========================================================
--// FURNITURE SCANNER
--// =========================================================

local function ScanFurniture()

    table.clear(HPG.Cache.Furniture)

    for _, Object in pairs(
        Workspace:GetDescendants()
    ) do

        if Object:IsA("Model") then

            local Lower =
                string.lower(Object.Name)

            if string.find(Lower, "chair")
            or string.find(Lower, "table")
            or string.find(Lower, "sofa") then

                table.insert(
                    HPG.Cache.Furniture,
                    Object
                )
            end
        end
    end

    Diagnostics:Log(
        "FurnitureScanner",
        "Detected "..#HPG.Cache.Furniture
    )
end

--// =========================================================
--// RENDER SYSTEM
--// =========================================================

table.insert(
    HPG.Cache.Connections,

    RunService.RenderStepped:Connect(function()

        Diagnostics:Protect("RenderLoop", function()

            local Character =
                Utility:GetCharacter()

            local Root =
                Utility:GetRoot()

            local Humanoid =
                Utility:GetHumanoid()

            if not Character
            or not Root
            or not Humanoid then
                return
            end

            if HPG.Config.Noclip then

                for _, Part in pairs(
                    Character:GetDescendants()
                ) do

                    if Part:IsA("BasePart") then
                        Part.CanCollide = false
                    end
                end
            end

            if HPG.Config.Fullbright then

                Lighting.Ambient =
                    Color3.new(1,1,1)

                Lighting.OutdoorAmbient =
                    Color3.new(1,1,1)

                Lighting.Brightness = 2
            end

            if HPG.Config.Fly then

                local Camera =
                    Workspace.CurrentCamera

                local Direction =
                    Vector3.zero

                if UserInputService:IsKeyDown(
                    Enum.KeyCode.W
                ) then
                    Direction +=
                        Camera.CFrame.LookVector
                end

                if UserInputService:IsKeyDown(
                    Enum.KeyCode.S
                ) then
                    Direction -=
                        Camera.CFrame.LookVector
                end

                if UserInputService:IsKeyDown(
                    Enum.KeyCode.A
                ) then
                    Direction -=
                        Camera.CFrame.RightVector
                end

                if UserInputService:IsKeyDown(
                    Enum.KeyCode.D
                ) then
                    Direction +=
                        Camera.CFrame.RightVector
                end

                Root.Velocity =
                    Direction
                    * HPG.Config.FlySpeed
            end
        end)
    end)
)

--// =========================================================
--// INFINITE JUMP
--// =========================================================

table.insert(
    HPG.Cache.Connections,

    UserInputService.JumpRequest:Connect(function()

        Diagnostics:Protect("InfiniteJump", function()

            if HPG.Config.InfiniteJump
            and HPG.State.ThreatDetected then

                local Humanoid =
                    Utility:GetHumanoid()

                if Humanoid then

                    Humanoid:ChangeState(
                        Enum.HumanoidStateType.Jumping
                    )
                end
            end
        end)
    end)
)

--// =========================================================
--// MAIN TAB
--// =========================================================

MainTab:CreateInput({

    Name = "WalkSpeed",

    PlaceholderText = "16",

    Callback = function(Value)

        local Number =
            tonumber(Value)

        if Number then
            HPG.Config.WalkSpeed =
                Number
        end
    end
})

MainTab:CreateToggle({

    Name = "Fullbright",

    CurrentValue = false,

    Callback = function(Value)

        HPG.Config.Fullbright =
            Value
    end
})

MainTab:CreateToggle({

    Name = "Auto Snatcher",

    CurrentValue = true,

    Callback = function(Value)

        HPG.Config.AutoSnatcher =
            Value
    end
})

MainTab:CreateToggle({

    Name = "Auto Consume",

    CurrentValue = false,

    Callback = function(Value)

        HPG.Config.AutoVitals =
            Value
    end
})

--// =========================================================
--// MOVEMENT TAB
--// =========================================================

MovementTab:CreateToggle({

    Name = "Fly",

    CurrentValue = false,

    Callback = function(Value)

        HPG.Config.Fly =
            Value
    end
})

MovementTab:CreateToggle({

    Name = "Noclip",

    CurrentValue = false,

    Callback = function(Value)

        HPG.Config.Noclip =
            Value
    end
})

MovementTab:CreateButton({

    Name = "Click Teleport Tool",

    Callback = function()

        local Backpack =
            LocalPlayer:FindFirstChild(
                "Backpack"
            )

        if Backpack then

            local Tool =
                Instance.new("Tool")

            Tool.Name =
                "HPG Warp Tool"

            Tool.RequiresHandle = false

            Tool.Parent = Backpack

            Tool.Activated:Connect(function()

                local Mouse =
                    LocalPlayer:GetMouse()

                local Root =
                    Utility:GetRoot()

                if Root and Mouse.Hit then

                    Root.CFrame =
                        CFrame.new(
                            Mouse.Hit.Position
                            + Vector3.new(0,3,0)
                        )
                end
            end)
        end
    end
})

--// =========================================================
--// ESP TAB
--// =========================================================

ESPTab:CreateToggle({

    Name = "Food ESP",

    CurrentValue = false,

    Callback = function(Value)

        HPG.Config.FoodESP =
            Value
    end
})

ESPTab:CreateToggle({

    Name = "Material ESP",

    CurrentValue = false,

    Callback = function(Value)

        HPG.Config.MaterialESP =
            Value
    end
})

ESPTab:CreateToggle({

    Name = "Landmark ESP",

    CurrentValue = false,

    Callback = function(Value)

        HPG.Config.LandmarkESP =
            Value
    end
})

--// =========================================================
--// THREAT TAB
--// =========================================================

ThreatTab:CreateToggle({

    Name = "Threat Run",

    CurrentValue = true,

    Callback = function(Value)

        HPG.Config.ThreatRun =
            Value
    end
})

ThreatTab:CreateToggle({

    Name = "Panic Warp",

    CurrentValue = false,

    Callback = function(Value)

        HPG.Config.PanicWarp =
            Value
    end
})

ThreatTab:CreateToggle({

    Name = "Infinite Jump",

    CurrentValue = true,

    Callback = function(Value)

        HPG.Config.InfiniteJump =
            Value
    end
})

--// =========================================================
--// ASSETS TAB
--// =========================================================

AssetsTab:CreateButton({

    Name = "Scan Furniture",

    Callback = function()

        ScanFurniture()

        Utility:Notify(
            "Furniture",
            "Scan Complete"
        )
    end
})

AssetsTab:CreateButton({

    Name = "Bring Furniture",

    Callback = function()

        local Root =
            Utility:GetRoot()

        if Root then

            for _, Furniture in pairs(
                HPG.Cache.Furniture
            ) do

                local Part =
                    Furniture:
                    FindFirstChildOfClass(
                        "BasePart"
                    )

                if Part then

                    Part.CFrame =
                        Root.CFrame
                        * CFrame.new(0,0,-5)
                end
            end
        end
    end
})

--// =========================================================
--// UTILITY TAB
--// =========================================================

UtilityTab:CreateButton({

    Name = "Rejoin Server",

    Callback = function()

        TeleportService:Teleport(
            game.PlaceId,
            LocalPlayer
        )
    end
})

UtilityTab:CreateButton({

    Name = "Destroy Interface",

    Callback = function()

        HPG.Running = false

        HUD:Destroy()

        for _, Connection in pairs(
            HPG.Cache.Connections
        ) do

            pcall(function()
                Connection:Disconnect()
            end)
        end

        for _, Thread in pairs(
            HPG.Cache.Threads
        ) do

            pcall(function()
                task.cancel(Thread)
            end)
        end

        Rayfield:Destroy()
    end
})

--// =========================================================
--//
