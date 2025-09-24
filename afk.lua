-- AutoFarmMenu.lua
-- Place this LocalScript in StarterPlayerScripts or StarterGui

local Players     = game:GetService("Players")
local RunService  = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- AFK platform settings
local PLATFORM_NAME  = "AFKPlatform"
local PLATFORM_SIZE  = Vector3.new(50, 1, 50)
local PLATFORM_POS   = Vector3.new(0, 9000, 0)
local CLICK_INTERVAL = 0.1

-- Create AFK platform if missing
if not workspace:FindFirstChild(PLATFORM_NAME) then
    local p = Instance.new("Part")
    p.Name           = PLATFORM_NAME
    p.Size           = PLATFORM_SIZE
    p.Position       = PLATFORM_POS
    p.Anchored       = true
    p.CanCollide     = true
    p.TopSurface     = Enum.SurfaceType.Smooth
    p.BottomSurface  = Enum.SurfaceType.Smooth
    p.Parent         = workspace
end

-- Auto-farm state
local autoFarmEnabled = false
local clickConn

local function teleportToPlatform()
    local char = player.Character or player.CharacterAdded:Wait()
    local hrp  = char:WaitForChild("HumanoidRootPart")
    hrp.CFrame = CFrame.new(PLATFORM_POS + Vector3.new(0, 3, 0))
end

local function startAutoFarm()
    teleportToPlatform()
    if clickConn then clickConn:Disconnect() end
    clickConn = RunService.RenderStepped:Connect(function()
        if autoFarmEnabled then
            VirtualUser:CaptureController()
            VirtualUser:Button1Down(Vector2.new(0,0))
            VirtualUser:Button1Up(Vector2.new(0,0))
            wait(CLICK_INTERVAL)
        end
    end)
end

local function stopAutoFarm()
    if clickConn then
        clickConn:Disconnect()
        clickConn = nil
    end
end

-- Re-teleport on respawn
player.CharacterAdded:Connect(function()
    if autoFarmEnabled then
        RunService.Heartbeat:Wait()
        teleportToPlatform()
    end
end)

-- Colors & layout
local DARK_BG    = Color3.fromRGB(25,25,25)
local PANEL_BG   = Color3.fromRGB(35,35,35)
local NEON_BLUE  = Color3.fromRGB(0,204,255)
local WHITE      = Color3.fromRGB(255,255,255)
local WIN_SIZE   = UDim2.new(0, 360, 0, 240)
local LEFT_W     = 100

-- ========== Menu GUI ==========

local menuGui = Instance.new("ScreenGui")
menuGui.Name        = "AutoFarmMenu"
menuGui.ResetOnSpawn= false
menuGui.Parent      = playerGui

-- Main window
local window = Instance.new("Frame")
window.Name            = "Window"
window.Size            = WIN_SIZE
window.Position        = UDim2.new(0.5, -WIN_SIZE.X.Offset/2, 0.5, -WIN_SIZE.Y.Offset/2)
window.BackgroundColor3= DARK_BG
window.BorderColor3    = NEON_BLUE
window.BorderSizePixel = 3
window.Parent          = menuGui
Instance.new("UICorner", window).CornerRadius = UDim.new(0,6)

-- Left panel (sections)
local leftPanel = Instance.new("Frame")
leftPanel.Name             = "LeftPanel"
leftPanel.Size             = UDim2.new(0, LEFT_W, 1, 0)
leftPanel.Position         = UDim2.new(0, 0, 0, 0)
leftPanel.BackgroundColor3 = PANEL_BG
leftPanel.Parent           = window
Instance.new("UICorner", leftPanel).CornerRadius = UDim.new(0,6)

local leftLayout = Instance.new("UIListLayout", leftPanel)
leftLayout.Padding   = UDim.new(0,4)
leftLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Content area
local contentArea = Instance.new("Frame")
contentArea.Name             = "Content"
contentArea.Size             = UDim2.new(1, -LEFT_W, 1, 0)
contentArea.Position         = UDim2.new(0, LEFT_W, 0, 0)
contentArea.BackgroundColor3 = DARK_BG
contentArea.Parent           = window
Instance.new("UICorner", contentArea).CornerRadius = UDim.new(0,6)

-- Section registry
local sections = {}
local function selectSection(name)
    for secName,info in pairs(sections) do
        info.button.BackgroundColor3 = (secName == name) and NEON_BLUE or PANEL_BG
        info.content.Visible         = (secName == name)
    end
end

local function newSection(name)
    -- button
    local btn = Instance.new("TextButton")
    btn.Name             = name.."Btn"
    btn.Size             = UDim2.new(1, 0, 0, 28)
    btn.BackgroundColor3 = PANEL_BG
    btn.BorderSizePixel  = 0
    btn.Font             = Enum.Font.Gotham
    btn.TextSize         = 18
    btn.TextColor3       = WHITE
    btn.Text             = name
    btn.Parent           = leftPanel
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,4)

    -- content
    local cont = Instance.new("Frame")
    cont.Name               = name.."Content"
    cont.Size               = UDim2.new(1, -10, 1, -10)
    cont.Position           = UDim2.new(0, 5, 0, 5)
    cont.BackgroundTransparency = 1
    cont.Visible            = false
    cont.Parent             = contentArea

    sections[name] = { button = btn, content = cont }
    btn.MouseButton1Click:Connect(function() selectSection(name) end)
    return cont
end

-- Build "Auto Farm" section
local autoCont = newSection("Auto Farm")

-- Title
local title = Instance.new("TextLabel")
title.Size               = UDim2.new(1, 0, 0, 24)
title.Position           = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text               = "AFK Farm"
title.Font               = Enum.Font.GothamBold
title.TextSize           = 20
title.TextColor3         = WHITE
title.TextXAlignment     = Enum.TextXAlignment.Left
title.Parent             = autoCont

-- Toggle row
local row = Instance.new("Frame")
row.Name                 = "ToggleRow"
row.Size                 = UDim2.new(1, 0, 0, 36)
row.Position             = UDim2.new(0, 0, 0, 36)
row.BackgroundTransparency = 1
row.Parent               = autoCont

local lbl = Instance.new("TextLabel")
lbl.Size                 = UDim2.new(0.65, 0, 1, 0)
lbl.BackgroundTransparency = 1
lbl.Text                 = "Enable AFK Farm"
lbl.Font                 = Enum.Font.Gotham
lbl.TextSize             = 18
lbl.TextColor3           = WHITE
lbl.TextXAlignment       = Enum.TextXAlignment.Left
lbl.Parent               = row

local toggle = Instance.new("TextButton")
toggle.Size              = UDim2.new(0.3, 0, 0.6, 0)
toggle.Position          = UDim2.new(0.7, 0, 0.2, 0)
toggle.BackgroundColor3  = PANEL_BG
toggle.BorderColor3      = WHITE
toggle.BorderSizePixel   = 2
toggle.Text              = "OFF"
toggle.Font              = Enum.Font.Gotham
toggle.TextSize          = 18
toggle.TextColor3        = WHITE
toggle.Parent            = row
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0,4)
Instance.new("UIStroke", toggle).Color = NEON_BLUE

toggle.MouseButton1Click:Connect(function()
    autoFarmEnabled = not autoFarmEnabled
    if autoFarmEnabled then
        toggle.TextColor3 = NEON_BLUE
        toggle.Text      = "ON"
        startAutoFarm()
    else
        toggle.TextColor3 = WHITE
        toggle.Text      = "OFF"
        stopAutoFarm()
    end
end)

-- Show the Auto Farm tab by default
selectSection("Auto Farm")


-- ========== GUI TOGGLE BOX ==========

local toggleGui = Instance.new("ScreenGui")
toggleGui.Name        = "MenuToggleGui"
toggleGui.ResetOnSpawn= false
toggleGui.Parent      = playerGui

local box = Instance.new("TextButton")
box.Name             = "ToggleMenuBox"
box.Size             = UDim2.new(0, 40, 0, 40)
box.Position         = UDim2.new(0, 10, 0.5, -20)
box.AnchorPoint      = Vector2.new(0, 0.5)
box.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
box.BorderSizePixel  = 0
box.AutoButtonColor  = false
box.Active           = true
box.Draggable        = true
box.Text             = ""
box.Parent           = toggleGui

Instance.new("UICorner", box).CornerRadius = UDim.new(0,6)
do
    local stroke = Instance.new("UIStroke")
    stroke.Color     = NEON_BLUE
    stroke.Thickness = 2
    stroke.Parent    = box
end

box.MouseButton1Click:Connect(function()
    menuGui.Enabled = not menuGui.Enabled
end)