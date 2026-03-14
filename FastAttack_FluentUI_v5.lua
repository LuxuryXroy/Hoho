-- ╔══════════════════════════════════════════════╗
-- ║    ULTRA MAX ATTACK  |  Switch Hub v5       ║
-- ║   Fix Toggle UI • Fix Di Chuyển • Max Speed ║
-- ╚══════════════════════════════════════════════╝

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

-- ══════════════════════════════════════════════
-- Snapshot các GUI CÓ SẴN trước khi load Fluent
-- (TouchGui, BubbleChat, ... của Roblox)
-- → sau khi load, cái mới thêm = Fluent GUI
-- ══════════════════════════════════════════════

local existingGuis = {}
for _, v in ipairs(PlayerGui:GetChildren()) do
    existingGuis[v] = true
end

-- ══════════════════════════════════════════════
--             FLUENT LIBRARY LOAD
-- ══════════════════════════════════════════════

local Fluent = loadstring(game:HttpGet(
    "https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"
))()
local SaveManager = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"
))()
local InterfaceManager = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"
))()

-- ══════════════════════════════════════════════
--                  WINDOW
-- ══════════════════════════════════════════════

Window = Fluent:CreateWindow({
    Title       = "Switch Hub",
    SubTitle    = "Blox Fruits",
    TabWidth    = 155,
    Theme       = "Darker",
    Acrylic     = true,
    Size        = UDim2.fromOffset(555, 320),
    MinimizeKey = Enum.KeyCode.LeftControl,
})

-- ══════════════════════════════════════════════
-- Tìm đúng Fluent GUI (chỉ cái mới được thêm)
-- KHÔNG đụng đến TouchGui, BubbleChat, v.v.
-- ══════════════════════════════════════════════

task.wait(0.3)  -- đợi Fluent tạo xong GUI

local FluentGuis = {}  -- list GUI của Fluent
for _, v in ipairs(PlayerGui:GetChildren()) do
    if not existingGuis[v] and v.Name ~= "ToggleButtonGui" then
        table.insert(FluentGuis, v)
    end
end

-- Nếu không tìm được thì fallback: tìm theo tên thường gặp
if #FluentGuis == 0 then
    for _, v in ipairs(PlayerGui:GetChildren()) do
        local n = v.Name:lower()
        if n:find("fluent") or n:find("switch") or n:find("hub") then
            table.insert(FluentGuis, v)
        end
    end
end

local function setFluentVisible(visible)
    if #FluentGuis > 0 then
        for _, gui in ipairs(FluentGuis) do
            gui.Enabled = visible
        end
    else
        -- Fallback: toggle tất cả TRỪ các GUI hệ thống Roblox
        local protected = {
            TouchGui      = true,
            BubbleChat    = true,
            Chat          = true,
            RobloxGui     = true,
            ToggleButtonGui = true,
        }
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if not protected[gui.Name] then
                gui.Enabled = visible
            end
        end
    end
end

-- ══════════════════════════════════════════════
--                  TABS
-- ══════════════════════════════════════════════

local Tabs = {
    Attack = Window:AddTab({ Title = "Attack",   Icon = "sword"    }),
    Config = Window:AddTab({ Title = "Settings", Icon = "settings" }),
}

-- ══════════════════════════════════════════════
--             GLOBAL FLAGS
-- ══════════════════════════════════════════════

_G.AutoAttack  = false
_G.AttackRange = 60

-- ══════════════════════════════════════════════
--         REMOTE EVENT SCANNER
-- ══════════════════════════════════════════════

local _v1 = next
local _v2 = {
    game.ReplicatedStorage.Util,
    game.ReplicatedStorage.Common,
    game.ReplicatedStorage.Remotes,
    game.ReplicatedStorage.Assets,
    game.ReplicatedStorage.FX,
}
local _v3 = nil
local _u4 = nil
local _u5 = nil

while true do
    local v6
    _v3, v6 = _v1(_v2, _v3)
    if _v3 == nil then break end
    local v7 = next
    local v8, v9 = v6:GetChildren()
    while true do
        local v10
        v9, v10 = v7(v8, v9)
        if v9 == nil then break end
        if v10:IsA("RemoteEvent") and v10:GetAttribute("Id") then
            _u5 = v10:GetAttribute("Id")
            _u4 = v10
        end
    end
    v6.ChildAdded:Connect(function(p11)
        if p11:IsA("RemoteEvent") and p11:GetAttribute("Id") then
            _u5 = p11:GetAttribute("Id")
            _u4 = p11
        end
    end)
end

-- ══════════════════════════════════════════════
--            CORE ATTACK FUNCTION
-- ══════════════════════════════════════════════

local function doAttack()
    local _Char = LocalPlayer.Character
    if not _Char then return end
    local v13 = _Char:FindFirstChild("HumanoidRootPart")
    if not v13 then return end

    local u17 = {}
    for _, container in ipairs({ workspace.Enemies, workspace.Characters }) do
        for _, v22 in ipairs(container:GetChildren()) do
            local _HRP = v22:FindFirstChild("HumanoidRootPart")
            local _Hum = v22:FindFirstChild("Humanoid")
            if v22 ~= _Char and _HRP and _Hum and _Hum.Health > 0
                and (_HRP.Position - v13.Position).Magnitude <= _G.AttackRange
            then
                for _, v28 in ipairs(v22:GetChildren()) do
                    if v28:IsA("BasePart")
                        and (_HRP.Position - v13.Position).Magnitude <= _G.AttackRange
                    then
                        u17[#u17 + 1] = { v22, v28 }
                    end
                end
            end
        end
    end

    local _Tool = _Char:FindFirstChildOfClass("Tool")
    if #u17 == 0 or not _Tool then return end
    if _Tool:GetAttribute("WeaponType") ~= "Melee"
        and _Tool:GetAttribute("WeaponType") ~= "Sword" then return end

    pcall(function()
        require(game.ReplicatedStorage.Modules.Net):RemoteEvent("RegisterHit", true)
        game.ReplicatedStorage.Modules.Net["RE/RegisterAttack"]:FireServer()
        local _Head = u17[1][1]:FindFirstChild("Head")
        if _Head then
            game.ReplicatedStorage.Modules.Net["RE/RegisterHit"]:FireServer(
                _Head, u17, {},
                tostring(LocalPlayer.UserId):sub(2, 4) ..
                tostring(coroutine.running()):sub(11, 15)
            )
            cloneref(_u4):FireServer(
                string.gsub("RE/RegisterHit", ".", function(p31)
                    return string.char(bit32.bxor(
                        string.byte(p31),
                        math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1
                    ))
                end),
                bit32.bxor(
                    _u5 + 909090,
                    game.ReplicatedStorage.Modules.Net.seed:InvokeServer() * 2
                ),
                _Head, u17
            )
        end
    end)
end

-- ══════════════════════════════════════════════
--          SIÊU TỐC  –  MAX SPEED
--   100 task.wait() threads + 50 Heartbeat
-- ══════════════════════════════════════════════

for i = 1, 100 do
    task.spawn(function()
        while true do
            task.wait()
            if _G.AutoAttack then doAttack() end
        end
    end)
end

for i = 1, 50 do
    RunService.Heartbeat:Connect(function()
        if _G.AutoAttack then doAttack() end
    end)
end

-- ══════════════════════════════════════════════
--          FLUENT UI  —  ATTACK TAB
-- ══════════════════════════════════════════════

local AttackSection = Tabs.Attack:AddSection("Fast Attack Config")

AttackSection:AddToggle("AutoAttack", {
    Title    = "⚡  Auto Attack  (SIÊU TỐC)",
    Default  = false,
    Callback = function(val)
        _G.AutoAttack = val
    end,
})

AttackSection:AddSlider("AttackRange", {
    Title    = "Attack Range",
    Default  = 60,
    Min      = 10,
    Max      = 200,
    Rounding = 0,
    Callback = function(val)
        _G.AttackRange = val
    end,
})

Tabs.Attack:AddParagraph({
    Title   = "⚡ Tốc độ",
    Content = "100 threads + 50 Heartbeat = tốc độ tối đa\n[LeftCtrl] hoặc nút tròn = ẩn/hiện UI",
})

-- ══════════════════════════════════════════════
--          FLUENT UI  —  SETTINGS TAB
-- ══════════════════════════════════════════════

SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
InterfaceManager:BuildInterfaceSection(Tabs.Config)
SaveManager:BuildConfigSection(Tabs.Config)
SaveManager:LoadAutoloadConfig()
Window:SelectTab(1)

-- ══════════════════════════════════════════════
--   NÚT TRÒN TOGGLE  –  GÓC TRÁI DƯỚI AVT
-- ══════════════════════════════════════════════

local ToggleGui = Instance.new("ScreenGui")
ToggleGui.Name            = "ToggleButtonGui"
ToggleGui.ResetOnSpawn    = false
ToggleGui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
ToggleGui.DisplayOrder    = 9999
ToggleGui.IgnoreGuiInset  = true
ToggleGui.Parent          = PlayerGui

-- Nút tròn avt
local Btn = Instance.new("ImageButton")
Btn.Name             = "UIToggleBtn"
Btn.Size             = UDim2.new(0, 52, 0, 52)
Btn.Position         = UDim2.new(0, 8, 0, 62)
Btn.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
Btn.BorderSizePixel  = 0
Btn.Image            = "rbxassetid://16060333448"
Btn.ScaleType        = Enum.ScaleType.Crop
Btn.ZIndex           = 10
Btn.Parent           = ToggleGui

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(1, 0)
BtnCorner.Parent = Btn

-- Viền
local BtnStroke = Instance.new("UIStroke")
BtnStroke.Thickness       = 3
BtnStroke.Color           = Color3.fromRGB(80, 200, 120)   -- xanh lá = đang mở
BtnStroke.Transparency    = 0
BtnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
BtnStroke.Parent          = Btn

-- Pulse ring
local Ring = Instance.new("Frame")
Ring.Size                   = UDim2.new(0, 52, 0, 52)
Ring.Position               = UDim2.new(0, 8, 0, 62)
Ring.BackgroundTransparency = 1
Ring.BorderSizePixel        = 0
Ring.ZIndex                 = 9
Ring.Parent                 = ToggleGui
Instance.new("UICorner", Ring).CornerRadius = UDim.new(1, 0)

local RingStroke = Instance.new("UIStroke")
RingStroke.Thickness    = 2.5
RingStroke.Color        = Color3.fromRGB(100, 190, 255)
RingStroke.Transparency = 1
RingStroke.Parent       = Ring

-- Badge trạng thái
local Badge = Instance.new("TextLabel")
Badge.Size               = UDim2.new(0, 52, 0, 16)
Badge.Position           = UDim2.new(0, 8, 0, 118)
Badge.BackgroundTransparency = 1
Badge.Text               = "HIỆN"
Badge.TextColor3         = Color3.fromRGB(80, 220, 130)
Badge.TextSize           = 10
Badge.Font               = Enum.Font.GothamBold
Badge.ZIndex             = 10
Badge.Parent             = ToggleGui

-- ─── Pulse animation ─────────────────────────

local pulseRunning = false
local function startPulse()
    if pulseRunning then return end
    pulseRunning = true
    task.spawn(function()
        while pulseRunning do
            Ring.Size     = UDim2.new(0, 52, 0, 52)
            Ring.Position = UDim2.new(0, 8, 0, 62)
            RingStroke.Transparency = 0.25
            TweenService:Create(Ring,
                TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Size = UDim2.new(0, 78, 0, 78), Position = UDim2.new(0, -5, 0, 49) }
            ):Play()
            TweenService:Create(RingStroke,
                TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Transparency = 1 }
            ):Play()
            task.wait(1.1)
        end
    end)
end

local function stopPulse()
    pulseRunning = false
    RingStroke.Transparency = 1
end

-- ─── Toggle logic ─────────────────────────────

local uiVisible = true

local function applyToggle()
    setFluentVisible(uiVisible)

    if uiVisible then
        TweenService:Create(BtnStroke, TweenInfo.new(0.2),
            { Color = Color3.fromRGB(80, 200, 120), Thickness = 3.5 }
        ):Play()
        Badge.Text       = "HIỆN"
        Badge.TextColor3 = Color3.fromRGB(80, 220, 130)
        startPulse()
    else
        TweenService:Create(BtnStroke, TweenInfo.new(0.2),
            { Color = Color3.fromRGB(255, 255, 255), Thickness = 3 }
        ):Play()
        Badge.Text       = "ẨN"
        Badge.TextColor3 = Color3.fromRGB(160, 170, 200)
        stopPulse()
    end
end

Btn.MouseButton1Click:Connect(function()
    uiVisible = not uiVisible

    -- Bounce
    TweenService:Create(Btn, TweenInfo.new(0.07, Enum.EasingStyle.Back, Enum.EasingDirection.In),
        { Size = UDim2.new(0, 42, 0, 42), Position = UDim2.new(0, 13, 0, 67) }
    ):Play()
    task.delay(0.07, function()
        TweenService:Create(Btn, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Size = UDim2.new(0, 52, 0, 52), Position = UDim2.new(0, 8, 0, 62) }
        ):Play()
    end)

    applyToggle()
end)

-- Hover
Btn.MouseEnter:Connect(function()
    TweenService:Create(Btn, TweenInfo.new(0.12),
        { Size = UDim2.new(0, 56, 0, 56), Position = UDim2.new(0, 6, 0, 60) }
    ):Play()
end)
Btn.MouseLeave:Connect(function()
    TweenService:Create(Btn, TweenInfo.new(0.12),
        { Size = UDim2.new(0, 52, 0, 52), Position = UDim2.new(0, 8, 0, 62) }
    ):Play()
end)

-- LeftCtrl sync
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.LeftControl then
        uiVisible = not uiVisible
        applyToggle()
    end
end)

-- Entry slide-in
Btn.Position = UDim2.new(0, -70, 0, 62)
TweenService:Create(Btn,
    TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    { Position = UDim2.new(0, 8, 0, 62) }
):Play()
task.delay(0.55, startPulse)

-- ══════════════════════════════════════════════
--              NOTIFY ON LOAD
-- ══════════════════════════════════════════════

Fluent:Notify({
    Title    = "Switch Hub ⚡",
    Content  = "Loaded! Nút tròn trái / [Ctrl] = ẩn hiện UI",
    Duration = 5,
})
