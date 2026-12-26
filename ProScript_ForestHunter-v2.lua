-- [EXTERNAL LAYER UPDATE]
-- 1. Parents ScreenGui to gethui() or CoreGui (with PlayerGui fallback) to render outside in-game UI layers.
-- 2. Sets DisplayOrder = 999999999 so in-game Inventory, HUDs, and Menus never cover the Hub or Toggle Button.
-- 3. Separates ZIndex layers (OpenButton > MainFrame > FOV Circles > ESP) and hides ResizeHandle when minimized.

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

-- Resolve External/Topmost GUI Container (gethui -> CoreGui -> PlayerGui)
local function GetExternalGuiParent()
    local successHui, hui = pcall(function()
        if gethui then
            return gethui()
        end
        return nil
    end)
    if successHui and hui then
        return hui
    end

    local successCore, coreRef = pcall(function()
        local test = Instance.new("Folder")
        test.Parent = CoreGui
        test:Destroy()
        return CoreGui
    end)
    if successCore and coreRef then
        return coreRef
    end

    return PlayerGui
end

-- Remove previous UI and Blur instances across all possible containers
local function CleanupExistingUI()
    local containers = {PlayerGui}
    pcall(function()
        if gethui then table.insert(containers, gethui()) end
    end)
    pcall(function()
        table.insert(containers, CoreGui)
    end)

    for _, parentObj in ipairs(containers) do
        pcall(function()
            if parentObj and parentObj:FindFirstChild("ProScriptHub") then
                parentObj.ProScriptHub:Destroy()
            end
        end)
    end

    if Lighting:FindFirstChild("ProScriptBlur") then
        Lighting.ProScriptBlur:Destroy()
    end
end

CleanupExistingUI()

local TargetGuiParent = GetExternalGuiParent()

-- Runtime Configuration State
local Config = {
    -- Aimbot
    SilentAim = false,
    AimFOVShow = false,
    AimFOVRadius = 160,
    AimHitPart = "ศีรษะ",
    AimHitChance = 100,
    CameraLock = false,
    CamFOVShow = false,
    CamFOVRadius = 130,
    CamHitPart = "ศีรษะ",
    AimWallCheck = false,

    -- Universal ESP & Customization
    ESPMaster = false,
    ESPTeamCheck = true,
    ESPUseTeamColor = false,
    ESPRainbow = false,
    ESPColor = Color3.fromRGB(62, 235, 130),
    ESPBox = false,
    ESPBoxStyle = "กรอบเต็ม", -- "กรอบเต็ม" or "กรอบมุม"
    ESPBoxFill = false,
    ESPThickness = 2,
    ESPTracer = false,
    ESPTracerOrigin = "ล่างจอ", -- "ล่างจอ" or "กลางจอ"
    ESPNameDist = false,
    ESPWeapon = false,
    ESPHealth = false,
    ESPHeadDot = false,
    ESPChams = false,
    ESPItems = false,
    ESPZombies = false,
    ESPMaxDist = 1500,

    -- Gun Mods
    NoRecoil = false,
    NoSpread = false,
    NoCooldown = false,
    Wallbang = false,
    FastReload = false,
    AutoFire = false,
    InfiniteAmmo = false,

    -- Movement
    SpeedBoost = false,
    WalkSpeed = 35,
    FastSlide = false,
    SlideSpeed = 65,
    FastCar = false,
    CarSpeed = 120,
    HighJump = false,
    JumpPower = 75,
    InfiniteJump = false,
    FlyMode = false,
    FlySpeed = 45,
    Noclip = false,

    -- Cosmetics & Performance
    UnlockSkins = false,
    NeonWeapon = false,
    CharacterAura = false,
    ReduceEffects = false,
    LowGraphics = false,
    FPSBoost = false,

    -- Settings & UI
    AntiBan = true,
    AntiAFK = true,
    UIBlur = false, -- Disabled by default so in-game 3D world remains clear unless enabled
    UITransparency = 0.04,
    LightSoftTheme = false,
    UIFontScale = 100
}

-- Eye-Friendly Modern Dark-Emerald Theme Palette
local Theme = {
    Background = Color3.fromRGB(13, 18, 15),
    Sidebar = Color3.fromRGB(17, 24, 20),
    ColumnBg = Color3.fromRGB(20, 29, 24),
    CardBg = Color3.fromRGB(26, 38, 31),
    CardHover = Color3.fromRGB(32, 47, 38),
    CardStroke = Color3.fromRGB(40, 64, 49),
    AccentLight = Color3.fromRGB(72, 232, 134),
    AccentDark = Color3.fromRGB(38, 194, 98),
    Stroke = Color3.fromRGB(48, 86, 62),
    TextPrimary = Color3.fromRGB(242, 252, 245),
    TextSecondary = Color3.fromRGB(168, 202, 178),
    DangerBg = Color3.fromRGB(64, 22, 28),
    DangerHover = Color3.fromRGB(220, 48, 60),
    DangerStroke = Color3.fromRGB(235, 75, 85),
    DangerIcon = Color3.fromRGB(255, 105, 115)
}

-- Preset Color Swatches for Universal ESP
local ESPColorPresets = {
    {Name = "เขียว", Color = Color3.fromRGB(62, 235, 130)},
    {Name = "เหลือง", Color = Color3.fromRGB(255, 215, 65)},
    {Name = "แดง", Color = Color3.fromRGB(255, 70, 80)},
    {Name = "ฟ้า", Color = Color3.fromRGB(55, 195, 255)},
    {Name = "ม่วง", Color = Color3.fromRGB(185, 105, 255)},
    {Name = "ชมพู", Color = Color3.fromRGB(255, 105, 195)},
    {Name = "ส้ม", Color = Color3.fromRGB(255, 145, 50)},
    {Name = "ขาว", Color = Color3.fromRGB(255, 255, 255)}
}

-- Typography Configuration
local Typography = {
    FontHeading = Enum.Font.GothamBlack,
    FontBold = Enum.Font.GothamBold,
    FontMedium = Enum.Font.GothamMedium,
    TitleSize = 17,
    SubTitleSize = 12,
    SectionHeader = 15,
    TabText = 14,
    ItemTitle = 14,
    ItemDesc = 12,
    ControlText = 12,
    ProfileTitle = 13,
    ProfileSub = 11
}

-- Tween Helpers
local SmoothInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local FastInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function Tween(instance, info, properties)
    local tween = TweenService:Create(instance, info, properties)
    tween:Play()
    return tween
end

-- Optional Background Blur Effect
local BlurEffect = Instance.new("BlurEffect")
BlurEffect.Name = "ProScriptBlur"
BlurEffect.Size = 12
BlurEffect.Enabled = Config.UIBlur
BlurEffect.Parent = Lighting

-- External Topmost ScreenGui (Renders above all in-game UIs)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ProScriptHub"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999999
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true

pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(ScreenGui)
    end
end)

ScreenGui.Parent = TargetGuiParent

-- Logo Configuration
local DefaultLogo = "rbxassetid://10723414902"
local LogoUrl = "https://i.postimg.cc/BQHJQMyH/loko-kemm-ng-P-re-xng-por-Hub-(1).png"

-- Universal Smooth Dragging Utility for PC and Mobile
local function MakeDraggable(handle, targetFrame, onTapCallback)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    local movedDistance = 0

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
            movedDistance = 0

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    if dragging then
                        dragging = false
                        if onTapCallback and movedDistance < 10 then
                            onTapCallback()
                        end
                    end
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            movedDistance = delta.Magnitude
            Tween(targetFrame, TweenInfo.new(0.06, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            })
        end
    end)
end

-- Dynamic Transparency & Font Scaling Registries
local TransparentFrames = {
    Main = {},
    Sub = {},
    Cards = {}
}

local RegisteredTexts = {}
local function RegisterText(label, baseSize)
    label.TextSize = baseSize
    table.insert(RegisteredTexts, {Instance = label, BaseSize = baseSize})
end

local function ApplyFontScale(scalePercent)
    Config.UIFontScale = scalePercent
    local multiplier = scalePercent / 100
    for _, item in ipairs(RegisteredTexts) do
        if item.Instance and item.Instance.Parent then
            item.Instance.TextSize = math.clamp(math.floor(item.BaseSize * multiplier + 0.5), 10, 26)
        end
    end
end

local function ApplyTransparency(val)
    Config.UITransparency = val
    local subTrans = math.clamp(val * 0.85, 0, 0.88)
    local cardTrans = math.clamp(val * 0.65, 0, 0.82)
    for _, frame in ipairs(TransparentFrames.Main) do
        Tween(frame, FastInfo, {BackgroundTransparency = val})
    end
    for _, frame in ipairs(TransparentFrames.Sub) do
        Tween(frame, FastInfo, {BackgroundTransparency = subTrans})
    end
    for _, frame in ipairs(TransparentFrames.Cards) do
        Tween(frame, FastInfo, {BackgroundTransparency = cardTrans})
    end
end

-- Floating Toggle Button (Upper-Left-Center, Topmost ZIndex = 200)
local DefaultOpenBtnPos = UDim2.new(0.28, 0, 0.08, 0)

local OpenButton = Instance.new("TextButton")
OpenButton.Name = "OpenButton"
OpenButton.Parent = ScreenGui
OpenButton.AnchorPoint = Vector2.new(0.5, 0.5)
OpenButton.BackgroundColor3 = Theme.Background
OpenButton.BackgroundTransparency = 0.04
OpenButton.Position = DefaultOpenBtnPos
OpenButton.Size = UDim2.new(0, 56, 0, 56)
OpenButton.AutoButtonColor = false
OpenButton.Text = ""
OpenButton.ZIndex = 200

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(1, 0)
OpenCorner.Parent = OpenButton

local OpenStroke = Instance.new("UIStroke")
OpenStroke.Color = Theme.AccentLight
OpenStroke.Thickness = 2.2
OpenStroke.Transparency = 0.08
OpenStroke.Parent = OpenButton

local OpenLogo = Instance.new("ImageLabel")
OpenLogo.Parent = OpenButton
OpenLogo.BackgroundTransparency = 1
OpenLogo.Position = UDim2.new(0, 3, 0, 3)
OpenLogo.Size = UDim2.new(1, -6, 1, -6)
OpenLogo.Image = DefaultLogo
OpenLogo.ScaleType = Enum.ScaleType.Fit
OpenLogo.ZIndex = 201

local OpenLogoCorner = Instance.new("UICorner")
OpenLogoCorner.CornerRadius = UDim.new(1, 0)
OpenLogoCorner.Parent = OpenLogo

local OpenStatusDot = Instance.new("Frame")
OpenStatusDot.Parent = OpenButton
OpenStatusDot.BackgroundColor3 = Theme.AccentLight
OpenStatusDot.Position = UDim2.new(1, -14, 1, -14)
OpenStatusDot.Size = UDim2.new(0, 12, 0, 12)
OpenStatusDot.ZIndex = 202

local OpenDotCorner = Instance.new("UICorner")
OpenDotCorner.CornerRadius = UDim.new(1, 0)
OpenDotCorner.Parent = OpenStatusDot

local OpenDotStroke = Instance.new("UIStroke")
OpenDotStroke.Color = Theme.Background
OpenDotStroke.Thickness = 2
OpenDotStroke.Parent = OpenStatusDot

-- Main Window Frame (High ZIndex = 100 so it stays above ESP and game overlays)
local DefaultW, DefaultH = 730, 450
local MinW, MinH = 560, 340
local MaxW, MaxH = 960, 600

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Theme.Background
MainFrame.BackgroundTransparency = Config.UITransparency
MainFrame.BorderSizePixel = 0
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.new(0, DefaultW, 0, DefaultH)
MainFrame.ClipsDescendants = true
MainFrame.Visible = true
MainFrame.Active = true
MainFrame.ZIndex = 100
table.insert(TransparentFrames.Main, MainFrame)

-- Responsive Cross-Platform UIScale
local MainScale = Instance.new("UIScale")
MainScale.Parent = MainFrame

local function GetResponsiveBaseScale()
    local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
    if vp.Y < 430 then
        return math.clamp(vp.Y / 490, 0.76, 1)
    elseif vp.Y < 540 then
        return math.clamp(vp.Y / 515, 0.85, 1)
    end
    return 1
end

local BaseScale = GetResponsiveBaseScale()
MainScale.Scale = BaseScale

Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    BaseScale = GetResponsiveBaseScale()
    if MainFrame.Visible then
        MainScale.Scale = BaseScale
    end
end)

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Stroke
MainStroke.Thickness = 1.8
MainStroke.Transparency = 0.15
MainStroke.Parent = MainFrame

-- Window Visibility Controller
local isWindowOpen = true
local isMinimized = false

local function SetWindowVisible(state)
    isWindowOpen = state
    BaseScale = GetResponsiveBaseScale()
    if state then
        MainFrame.Visible = true
        MainScale.Scale = BaseScale * 0.92
        Tween(MainScale, SmoothInfo, {Scale = BaseScale})
        Tween(OpenButton, FastInfo, {Size = UDim2.new(0, 56, 0, 56)})
        Tween(OpenStatusDot, FastInfo, {BackgroundColor3 = Theme.AccentLight})
        if Config.UIBlur and not isMinimized then
            BlurEffect.Enabled = true
            Tween(BlurEffect, SmoothInfo, {Size = 12})
        end
    else
        Tween(MainScale, FastInfo, {Scale = BaseScale * 0.92})
        Tween(OpenButton, FastInfo, {Size = UDim2.new(0, 50, 0, 50)})
        Tween(OpenStatusDot, FastInfo, {BackgroundColor3 = Theme.DangerHover})
        if Config.UIBlur then
            Tween(BlurEffect, FastInfo, {Size = 0})
            task.delay(0.16, function()
                if not isWindowOpen then
                    BlurEffect.Enabled = false
                end
            end)
        end
        task.delay(0.15, function()
            if not isWindowOpen then
                MainFrame.Visible = false
            end
        end)
    end
end

MakeDraggable(OpenButton, OpenButton, function()
    SetWindowVisible(not isWindowOpen)
end)

-- Top Header Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Parent = MainFrame
TopBar.BackgroundColor3 = Theme.Sidebar
TopBar.BackgroundTransparency = Config.UITransparency * 0.85
TopBar.BorderSizePixel = 0
TopBar.Size = UDim2.new(1, 0, 0, 56)
TopBar.Active = true
table.insert(TransparentFrames.Sub, TopBar)

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 14)
TopCorner.Parent = TopBar

local TopFix = Instance.new("Frame")
TopFix.Parent = TopBar
TopFix.BackgroundColor3 = Theme.Sidebar
TopFix.BackgroundTransparency = Config.UITransparency * 0.85
TopFix.BorderSizePixel = 0
TopFix.Position = UDim2.new(0, 0, 1, -14)
TopFix.Size = UDim2.new(1, 0, 0, 14)
table.insert(TransparentFrames.Sub, TopFix)

local TopDivider = Instance.new("Frame")
TopDivider.Parent = TopBar
TopDivider.BackgroundColor3 = Theme.Stroke
TopDivider.BackgroundTransparency = 0.55
TopDivider.BorderSizePixel = 0
TopDivider.Position = UDim2.new(0, 0, 1, -1)
TopDivider.Size = UDim2.new(1, 0, 0, 1)

MakeDraggable(TopBar, MainFrame)

-- Header Logo
local HeaderLogo = Instance.new("ImageLabel")
HeaderLogo.Parent = TopBar
HeaderLogo.BackgroundColor3 = Theme.CardBg
HeaderLogo.Position = UDim2.new(0, 14, 0.5, -19)
HeaderLogo.Size = UDim2.new(0, 38, 0, 38)
HeaderLogo.Image = DefaultLogo

local HeaderLogoCorner = Instance.new("UICorner")
HeaderLogoCorner.CornerRadius = UDim.new(1, 0)
HeaderLogoCorner.Parent = HeaderLogo

local HeaderLogoStroke = Instance.new("UIStroke")
HeaderLogoStroke.Color = Theme.AccentLight
HeaderLogoStroke.Thickness = 1.5
HeaderLogoStroke.Parent = HeaderLogo

-- Asynchronous Custom Logo Loader
task.spawn(function()
    pcall(function()
        local getAsset = getcustomasset or getsynasset
        if getAsset and writefile and isfile then
            local fileName = "ProScript_Logo_V3.png"
            if not isfile(fileName) then
                writefile(fileName, game:HttpGet(LogoUrl))
            end
            local customId = getAsset(fileName)
            if customId then
                OpenLogo.Image = customId
                HeaderLogo.Image = customId
            end
        end
    end)
end)

-- Header Title & Clickable Credit Subtitle
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Parent = TopBar
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 62, 0, 8)
TitleLabel.Size = UDim2.new(1, -165, 0, 22)
TitleLabel.Font = Typography.FontHeading
TitleLabel.Text = "เรื่องโปร Hub | ProScript"
TitleLabel.TextColor3 = Theme.TextPrimary
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
RegisterText(TitleLabel, Typography.TitleSize)

local CreditButton = Instance.new("TextButton")
CreditButton.Parent = TopBar
CreditButton.BackgroundTransparency = 1
CreditButton.Position = UDim2.new(0, 62, 0, 30)
CreditButton.Size = UDim2.new(1, -165, 0, 18)
CreditButton.Font = Typography.FontMedium
CreditButton.Text = "ช่องนี้เรื่องโปร | ดิสคอร์ด: https://discord.gg/gZpkSgmR8"
CreditButton.TextColor3 = Theme.AccentLight
CreditButton.TextXAlignment = Enum.TextXAlignment.Left
RegisterText(CreditButton, Typography.SubTitleSize)

CreditButton.MouseButton1Click:Connect(function()
    pcall(function()
        if setclipboard then
            setclipboard("https://discord.gg/gZpkSgmR8")
            CreditButton.Text = "คัดลอกลิงก์ดิสคอร์ดเรียบร้อยแล้ว!"
            task.wait(1.5)
            CreditButton.Text = "ช่องนี้เรื่องโปร | ดิสคอร์ด: https://discord.gg/gZpkSgmR8"
        end
    end)
end)

-- Vector Collapse/Minimize Tab Button
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinimizeButton"
MinimizeButton.Parent = TopBar
MinimizeButton.BackgroundColor3 = Theme.CardBg
MinimizeButton.BackgroundTransparency = 0.1
MinimizeButton.Position = UDim2.new(1, -92, 0.5, -17)
MinimizeButton.Size = UDim2.new(0, 34, 0, 34)
MinimizeButton.AutoButtonColor = false
MinimizeButton.Text = ""

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 9)
MinCorner.Parent = MinimizeButton

local MinStroke = Instance.new("UIStroke")
MinStroke.Color = Theme.Stroke
MinStroke.Thickness = 1.2
MinStroke.Transparency = 0.25
MinStroke.Parent = MinimizeButton

local MinBarH = Instance.new("Frame")
MinBarH.Name = "MinBarH"
MinBarH.Parent = MinimizeButton
MinBarH.AnchorPoint = Vector2.new(0.5, 0.5)
MinBarH.BackgroundColor3 = Theme.TextPrimary
MinBarH.BorderSizePixel = 0
MinBarH.Position = UDim2.new(0.5, 0, 0.5, 0)
MinBarH.Size = UDim2.new(0, 14, 0, 2.5)

local MinBarHCorner = Instance.new("UICorner")
MinBarHCorner.CornerRadius = UDim.new(1, 0)
MinBarHCorner.Parent = MinBarH

local MinBarV = Instance.new("Frame")
MinBarV.Name = "MinBarV"
MinBarV.Parent = MinimizeButton
MinBarV.AnchorPoint = Vector2.new(0.5, 0.5)
MinBarV.BackgroundColor3 = Theme.TextPrimary
MinBarV.BorderSizePixel = 0
MinBarV.Position = UDim2.new(0.5, 0, 0.5, 0)
MinBarV.Size = UDim2.new(0, 2.5, 0, 0)
MinBarV.Visible = false

local MinBarVCorner = Instance.new("UICorner")
MinBarVCorner.CornerRadius = UDim.new(1, 0)
MinBarVCorner.Parent = MinBarV

MinimizeButton.MouseEnter:Connect(function()
    Tween(MinimizeButton, FastInfo, {BackgroundColor3 = Theme.AccentDark})
    Tween(MinBarH, FastInfo, {BackgroundColor3 = Theme.Background})
    Tween(MinBarV, FastInfo, {BackgroundColor3 = Theme.Background})
end)
MinimizeButton.MouseLeave:Connect(function()
    Tween(MinimizeButton, FastInfo, {BackgroundColor3 = Theme.CardBg})
    Tween(MinBarH, FastInfo, {BackgroundColor3 = Theme.TextPrimary})
    Tween(MinBarV, FastInfo, {BackgroundColor3 = Theme.TextPrimary})
end)

-- Vector Close Button (Crisp Dual-Line Cross "X" Icon)
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Parent = TopBar
CloseButton.BackgroundColor3 = Theme.DangerBg
CloseButton.BackgroundTransparency = 0.08
CloseButton.Position = UDim2.new(1, -48, 0.5, -17)
CloseButton.Size = UDim2.new(0, 34, 0, 34)
CloseButton.AutoButtonColor = false
CloseButton.Text = ""

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 9)
CloseCorner.Parent = CloseButton

local CloseStroke = Instance.new("UIStroke")
CloseStroke.Color = Theme.DangerStroke
CloseStroke.Thickness = 1.3
CloseStroke.Transparency = 0.15
CloseStroke.Parent = CloseButton

local XLine1 = Instance.new("Frame")
XLine1.Name = "XLine1"
XLine1.Parent = CloseButton
XLine1.AnchorPoint = Vector2.new(0.5, 0.5)
XLine1.BackgroundColor3 = Theme.DangerIcon
XLine1.BorderSizePixel = 0
XLine1.Position = UDim2.new(0.5, 0, 0.5, 0)
XLine1.Size = UDim2.new(0, 16, 0, 2.5)
XLine1.Rotation = 45

local XLine1Corner = Instance.new("UICorner")
XLine1Corner.CornerRadius = UDim.new(1, 0)
XLine1Corner.Parent = XLine1

local XLine2 = Instance.new("Frame")
XLine2.Name = "XLine2"
XLine2.Parent = CloseButton
XLine2.AnchorPoint = Vector2.new(0.5, 0.5)
XLine2.BackgroundColor3 = Theme.DangerIcon
XLine2.BorderSizePixel = 0
XLine2.Position = UDim2.new(0.5, 0, 0.5, 0)
XLine2.Size = UDim2.new(0, 16, 0, 2.5)
XLine2.Rotation = -45

local XLine2Corner = Instance.new("UICorner")
XLine2Corner.CornerRadius = UDim.new(1, 0)
XLine2Corner.Parent = XLine2

CloseButton.MouseEnter:Connect(function()
    Tween(CloseButton, FastInfo, {BackgroundColor3 = Theme.DangerHover})
    Tween(XLine1, FastInfo, {BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
    Tween(XLine2, FastInfo, {BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
end)
CloseButton.MouseLeave:Connect(function()
    Tween(CloseButton, FastInfo, {BackgroundColor3 = Theme.DangerBg})
    Tween(XLine1, FastInfo, {BackgroundColor3 = Theme.DangerIcon})
    Tween(XLine2, FastInfo, {BackgroundColor3 = Theme.DangerIcon})
end)

-- Body Container
local BodyFrame = Instance.new("Frame")
BodyFrame.Name = "BodyFrame"
BodyFrame.Parent = MainFrame
BodyFrame.BackgroundTransparency = 1
BodyFrame.Position = UDim2.new(0, 0, 0, 56)
BodyFrame.Size = UDim2.new(1, 0, 1, -56)

-- Bottom-Right Corner Vector Resize Handle
local ResizeHandle = Instance.new("TextButton")
ResizeHandle.Name = "ResizeHandle"
ResizeHandle.Parent = MainFrame
ResizeHandle.BackgroundTransparency = 1
ResizeHandle.Position = UDim2.new(1, -24, 1, -24)
ResizeHandle.Size = UDim2.new(0, 24, 0, 24)
ResizeHandle.AutoButtonColor = false
ResizeHandle.Text = ""
ResizeHandle.ZIndex = 115

local ResizeGrip1 = Instance.new("Frame")
ResizeGrip1.Parent = ResizeHandle
ResizeGrip1.AnchorPoint = Vector2.new(0.5, 0.5)
ResizeGrip1.BackgroundColor3 = Theme.AccentLight
ResizeGrip1.BorderSizePixel = 0
ResizeGrip1.Position = UDim2.new(0.6, 0, 0.6, 0)
ResizeGrip1.Rotation = -45
ResizeGrip1.Size = UDim2.new(0, 12, 0, 2)

local ResizeGrip2 = Instance.new("Frame")
ResizeGrip2.Parent = ResizeHandle
ResizeGrip2.AnchorPoint = Vector2.new(0.5, 0.5)
ResizeGrip2.BackgroundColor3 = Theme.AccentLight
ResizeGrip2.BorderSizePixel = 0
ResizeGrip2.Position = UDim2.new(0.75, 0, 0.75, 0)
ResizeGrip2.Rotation = -45
ResizeGrip2.Size = UDim2.new(0, 6, 0, 2)

-- Minimize & Close Logic (Hides ResizeHandle & Divider cleanly when collapsed)
local savedSize = UDim2.new(0, DefaultW, 0, DefaultH)

MinimizeButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        savedSize = MainFrame.Size
        BodyFrame.Visible = false
        ResizeHandle.Visible = false
        TopDivider.Visible = false
        TopFix.Visible = false
        MinBarV.Visible = true
        Tween(MinBarV, FastInfo, {Size = UDim2.new(0, 2.5, 0, 14)})
        Tween(MainFrame, SmoothInfo, {Size = UDim2.new(0, savedSize.X.Offset, 0, 56)})
        if Config.UIBlur then
            Tween(BlurEffect, FastInfo, {Size = 0})
        end
    else
        Tween(MinBarV, FastInfo, {Size = UDim2.new(0, 2.5, 0, 0)})
        task.delay(0.12, function()
            if not isMinimized then MinBarV.Visible = false end
        end)
        TopDivider.Visible = true
        TopFix.Visible = true
        Tween(MainFrame, SmoothInfo, {Size = savedSize})
        if Config.UIBlur then
            BlurEffect.Enabled = true
            Tween(BlurEffect, SmoothInfo, {Size = 12})
        end
        task.delay(0.12, function()
            if not isMinimized then
                BodyFrame.Visible = true
                ResizeHandle.Visible = true
            end
        end)
    end
end)

CloseButton.MouseButton1Click:Connect(function()
    Tween(CloseButton, FastInfo, {BackgroundColor3 = Theme.DangerHover})
    task.delay(0.15, function()
        Tween(CloseButton, FastInfo, {BackgroundColor3 = Theme.DangerBg})
    end)
    SetWindowVisible(false)
end)

-- Sidebar Navigation
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Parent = BodyFrame
Sidebar.BackgroundColor3 = Theme.Sidebar
Sidebar.BackgroundTransparency = Config.UITransparency * 0.85
Sidebar.BorderSizePixel = 0
Sidebar.Position = UDim2.new(0, 10, 0, 10)
Sidebar.Size = UDim2.new(0, 176, 1, -20)
table.insert(TransparentFrames.Sub, Sidebar)

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 11)
SidebarCorner.Parent = Sidebar

local SidebarStroke = Instance.new("UIStroke")
SidebarStroke.Color = Theme.Stroke
SidebarStroke.Thickness = 1.1
SidebarStroke.Transparency = 0.3
SidebarStroke.Parent = Sidebar

local SidebarScroll = Instance.new("ScrollingFrame")
SidebarScroll.Parent = Sidebar
SidebarScroll.Active = true
SidebarScroll.BackgroundTransparency = 1
SidebarScroll.BorderSizePixel = 0
SidebarScroll.Position = UDim2.new(0, 8, 0, 8)
SidebarScroll.Size = UDim2.new(1, -16, 1, -68)
SidebarScroll.CanvasSize = UDim2.new(0, 0, 0, 320)
SidebarScroll.ScrollBarThickness = 2
SidebarScroll.ScrollBarImageColor3 = Theme.AccentLight

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Parent = SidebarScroll
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Padding = UDim.new(0, 6)

SidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    SidebarScroll.CanvasSize = UDim2.new(0, 0, 0, SidebarLayout.AbsoluteContentSize.Y + 12)
end)

-- Bottom Player Profile Card
local ProfileFrame = Instance.new("Frame")
ProfileFrame.Parent = Sidebar
ProfileFrame.BackgroundColor3 = Theme.CardBg
ProfileFrame.BackgroundTransparency = Config.UITransparency * 0.65
ProfileFrame.Position = UDim2.new(0, 8, 1, -54)
ProfileFrame.Size = UDim2.new(1, -16, 0, 46)
table.insert(TransparentFrames.Cards, ProfileFrame)

local ProfileCorner = Instance.new("UICorner")
ProfileCorner.CornerRadius = UDim.new(0, 9)
ProfileCorner.Parent = ProfileFrame

local ProfileStroke = Instance.new("UIStroke")
ProfileStroke.Color = Theme.CardStroke
ProfileStroke.Thickness = 1
ProfileStroke.Transparency = 0.35
ProfileStroke.Parent = ProfileFrame

local AvatarIcon = Instance.new("ImageLabel")
AvatarIcon.Parent = ProfileFrame
AvatarIcon.BackgroundColor3 = Theme.Background
AvatarIcon.Position = UDim2.new(0, 7, 0.5, -16)
AvatarIcon.Size = UDim2.new(0, 32, 0, 32)
AvatarIcon.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = AvatarIcon

local ProfileName = Instance.new("TextLabel")
ProfileName.Parent = ProfileFrame
ProfileName.BackgroundTransparency = 1
ProfileName.Position = UDim2.new(0, 46, 0, 6)
ProfileName.Size = UDim2.new(1, -52, 0, 17)
ProfileName.Font = Typography.FontBold
ProfileName.Text = string.sub(LocalPlayer.Name, 1, 5) .. "***"
ProfileName.TextColor3 = Theme.TextPrimary
ProfileName.TextXAlignment = Enum.TextXAlignment.Left
RegisterText(ProfileName, Typography.ProfileTitle)

local ProfileStatus = Instance.new("TextLabel")
ProfileStatus.Parent = ProfileFrame
ProfileStatus.BackgroundTransparency = 1
ProfileStatus.Position = UDim2.new(0, 46, 0, 23)
ProfileStatus.Size = UDim2.new(1, -52, 0, 16)
ProfileStatus.Font = Typography.FontMedium
ProfileStatus.Text = "สถานะ: พร้อมใช้งาน"
ProfileStatus.TextColor3 = Theme.AccentLight
ProfileStatus.TextXAlignment = Enum.TextXAlignment.Left
RegisterText(ProfileStatus, Typography.ProfileSub)

-- Pages Holder (Dual-Column Layout)
local PagesHolder = Instance.new("Frame")
PagesHolder.Name = "PagesHolder"
PagesHolder.Parent = BodyFrame
PagesHolder.BackgroundTransparency = 1
PagesHolder.Position = UDim2.new(0, 196, 0, 10)
PagesHolder.Size = UDim2.new(1, -206, 1, -20)

local AllTabs = {}

local function CreateCategoryTab(tabName, orderIndex, leftHeaderTitle, rightHeaderTitle)
    local TabButton = Instance.new("TextButton")
    TabButton.Name = tabName .. "Tab"
    TabButton.Parent = SidebarScroll
    TabButton.BackgroundColor3 = Theme.CardBg
    TabButton.BackgroundTransparency = Config.UITransparency * 0.65
    TabButton.BorderSizePixel = 0
    TabButton.Size = UDim2.new(1, 0, 0, 40)
    TabButton.AutoButtonColor = false
    TabButton.Text = ""
    TabButton.LayoutOrder = orderIndex
    table.insert(TransparentFrames.Cards, TabButton)

    local TabCorner = Instance.new("UICorner")
    TabCorner.CornerRadius = UDim.new(0, 8)
    TabCorner.Parent = TabButton

    local IndicatorPill = Instance.new("Frame")
    IndicatorPill.Parent = TabButton
    IndicatorPill.AnchorPoint = Vector2.new(0, 0.5)
    IndicatorPill.BackgroundColor3 = Theme.TextSecondary
    IndicatorPill.Position = UDim2.new(0, 10, 0.5, 0)
    IndicatorPill.Size = UDim2.new(0, 4, 0, 14)

    local PillCorner = Instance.new("UICorner")
    PillCorner.CornerRadius = UDim.new(1, 0)
    PillCorner.Parent = IndicatorPill

    local TabLabel = Instance.new("TextLabel")
    TabLabel.Parent = TabButton
    TabLabel.BackgroundTransparency = 1
    TabLabel.Position = UDim2.new(0, 22, 0, 0)
    TabLabel.Size = UDim2.new(1, -28, 1, 0)
    TabLabel.Font = Typography.FontBold
    TabLabel.Text = tabName
    TabLabel.TextColor3 = Theme.TextSecondary
    TabLabel.TextXAlignment = Enum.TextXAlignment.Left
    RegisterText(TabLabel, Typography.TabText)

    local PageFrame = Instance.new("Frame")
    PageFrame.Name = tabName .. "Page"
    PageFrame.Parent = PagesHolder
    PageFrame.BackgroundTransparency = 1
    PageFrame.Size = UDim2.new(1, 0, 1, 0)
    PageFrame.Visible = false

    local function BuildColumn(headerText, posScale, sizeScale)
        local ColBox = Instance.new("Frame")
        ColBox.Parent = PageFrame
        ColBox.BackgroundColor3 = Theme.ColumnBg
        ColBox.BackgroundTransparency = Config.UITransparency * 0.85
        ColBox.Position = posScale
        ColBox.Size = sizeScale
        table.insert(TransparentFrames.Sub, ColBox)

        local ColCorner = Instance.new("UICorner")
        ColCorner.CornerRadius = UDim.new(0, 11)
        ColCorner.Parent = ColBox

        local ColStroke = Instance.new("UIStroke")
        ColStroke.Color = Theme.Stroke
        ColStroke.Thickness = 1.1
        ColStroke.Transparency = 0.3
        ColStroke.Parent = ColBox

        local HeaderLbl = Instance.new("TextLabel")
        HeaderLbl.Parent = ColBox
        HeaderLbl.BackgroundTransparency = 1
        HeaderLbl.Position = UDim2.new(0, 14, 0, 9)
        HeaderLbl.Size = UDim2.new(1, -28, 0, 22)
        HeaderLbl.Font = Typography.FontHeading
        HeaderLbl.Text = headerText
        HeaderLbl.TextColor3 = Theme.AccentLight
        HeaderLbl.TextXAlignment = Enum.TextXAlignment.Left
        RegisterText(HeaderLbl, Typography.SectionHeader)

        local HeaderLine = Instance.new("Frame")
        HeaderLine.Parent = ColBox
        HeaderLine.BackgroundColor3 = Theme.Stroke
        HeaderLine.BackgroundTransparency = 0.55
        HeaderLine.BorderSizePixel = 0
        HeaderLine.Position = UDim2.new(0, 12, 0, 34)
        HeaderLine.Size = UDim2.new(1, -24, 0, 1)

        local Scroll = Instance.new("ScrollingFrame")
        Scroll.Parent = ColBox
        Scroll.Active = true
        Scroll.BackgroundTransparency = 1
        Scroll.BorderSizePixel = 0
        Scroll.Position = UDim2.new(0, 8, 0, 40)
        Scroll.Size = UDim2.new(1, -16, 1, -48)
        Scroll.CanvasSize = UDim2.new(0, 0, 0, 340)
        Scroll.ScrollBarThickness = 2
        Scroll.ScrollBarImageColor3 = Theme.AccentLight

        local List = Instance.new("UIListLayout")
        List.Parent = Scroll
        List.SortOrder = Enum.SortOrder.LayoutOrder
        List.Padding = UDim.new(0, 7)

        List:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            Scroll.CanvasSize = UDim2.new(0, 0, 0, List.AbsoluteContentSize.Y + 14)
        end)

        return Scroll
    end

    local LeftColumn = BuildColumn(leftHeaderTitle, UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -5, 1, 0))
    local RightColumn = BuildColumn(rightHeaderTitle, UDim2.new(0.5, 5, 0, 0), UDim2.new(0.5, -5, 1, 0))

    local tabEntry = {
        Button = TabButton,
        Label = TabLabel,
        Pill = IndicatorPill,
        Page = PageFrame,
        Left = LeftColumn,
        Right = RightColumn
    }
    table.insert(AllTabs, tabEntry)

    TabButton.MouseButton1Click:Connect(function()
        for _, item in ipairs(AllTabs) do
            item.Page.Visible = false
            Tween(item.Button, FastInfo, {BackgroundColor3 = Theme.CardBg})
            Tween(item.Label, FastInfo, {TextColor3 = Theme.TextSecondary})
            Tween(item.Pill, FastInfo, {
                BackgroundColor3 = Theme.TextSecondary,
                Size = UDim2.new(0, 4, 0, 14)
            })
        end
        PageFrame.Visible = true
        PageFrame.Position = UDim2.new(0, 0, 0, 5)
        Tween(PageFrame, SmoothInfo, {Position = UDim2.new(0, 0, 0, 0)})
        Tween(TabButton, FastInfo, {BackgroundColor3 = Theme.AccentDark})
        Tween(TabLabel, FastInfo, {TextColor3 = Theme.Background})
        Tween(IndicatorPill, FastInfo, {
            BackgroundColor3 = Theme.Background,
            Size = UDim2.new(0, 4, 0, 22)
        })
    end)

    return tabEntry
end

-- UI Component: Clean Toggle Card
local function CreateToggle(parentScroll, titleText, descText, defaultState, callback)
    local Card = Instance.new("Frame")
    Card.Parent = parentScroll
    Card.BackgroundColor3 = Theme.CardBg
    Card.BackgroundTransparency = Config.UITransparency * 0.65
    Card.Size = UDim2.new(1, 0, 0, 62)
    table.insert(TransparentFrames.Cards, Card)

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 8)
    CardCorner.Parent = Card

    local CardStroke = Instance.new("UIStroke")
    CardStroke.Color = Theme.CardStroke
    CardStroke.Thickness = 1
    CardStroke.Transparency = 0.4
    CardStroke.Parent = Card

    local Title = Instance.new("TextLabel")
    Title.Parent = Card
    Title.BackgroundTransparency = 1
    Title.Position = UDim2.new(0, 12, 0, 7)
    Title.Size = UDim2.new(1, -66, 0, 20)
    Title.Font = Typography.FontBold
    Title.Text = titleText
    Title.TextColor3 = Theme.TextPrimary
    Title.TextXAlignment = Enum.TextXAlignment.Left
    RegisterText(Title, Typography.ItemTitle)

    local Desc = Instance.new("TextLabel")
    Desc.Parent = Card
    Desc.BackgroundTransparency = 1
    Desc.Position = UDim2.new(0, 12, 0, 28)
    Desc.Size = UDim2.new(1, -66, 0, 28)
    Desc.Font = Typography.FontMedium
    Desc.Text = descText
    Desc.TextColor3 = Theme.TextSecondary
    Desc.TextWrapped = true
    Desc.TextXAlignment = Enum.TextXAlignment.Left
    Desc.TextYAlignment = Enum.TextYAlignment.Top
    RegisterText(Desc, Typography.ItemDesc)

    local SwitchBtn = Instance.new("TextButton")
    SwitchBtn.Parent = Card
    SwitchBtn.BackgroundColor3 = defaultState and Theme.AccentDark or Theme.Sidebar
    SwitchBtn.Position = UDim2.new(1, -50, 0.5, -11)
    SwitchBtn.Size = UDim2.new(0, 40, 0, 22)
    SwitchBtn.AutoButtonColor = false
    SwitchBtn.Text = ""

    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(1, 0)
    SwitchCorner.Parent = SwitchBtn

    local SwitchStroke = Instance.new("UIStroke")
    SwitchStroke.Color = defaultState and Theme.AccentLight or Theme.Stroke
    SwitchStroke.Thickness = 1
    SwitchStroke.Transparency = 0.35
    SwitchStroke.Parent = SwitchBtn

    local Circle = Instance.new("Frame")
    Circle.Parent = SwitchBtn
    Circle.BackgroundColor3 = defaultState and Theme.Background or Theme.TextSecondary
    Circle.Position = defaultState and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
    Circle.Size = UDim2.new(0, 18, 0, 18)

    local CircleCorner = Instance.new("UICorner")
    CircleCorner.CornerRadius = UDim.new(1, 0)
    CircleCorner.Parent = Circle

    local toggled = defaultState or false
    SwitchBtn.MouseButton1Click:Connect(function()
        toggled = not toggled
        local targetPos = toggled and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        local targetBg = toggled and Theme.AccentDark or Theme.Sidebar
        local targetCircle = toggled and Theme.Background or Theme.TextSecondary
        local targetStroke = toggled and Theme.AccentLight or Theme.Stroke

        Tween(SwitchBtn, SmoothInfo, {BackgroundColor3 = targetBg})
        Tween(SwitchStroke, SmoothInfo, {Color = targetStroke})
        Tween(Circle, SmoothInfo, {Position = targetPos, BackgroundColor3 = targetCircle})

        if callback then
            callback(toggled)
        end
    end)
end

-- UI Component: Smooth Slider Card
local function CreateSlider(parentScroll, titleText, minVal, maxVal, defaultVal, callback)
    local Card = Instance.new("Frame")
    Card.Parent = parentScroll
    Card.BackgroundColor3 = Theme.CardBg
    Card.BackgroundTransparency = Config.UITransparency * 0.65
    Card.Size = UDim2.new(1, 0, 0, 58)
    table.insert(TransparentFrames.Cards, Card)

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 8)
    CardCorner.Parent = Card

    local CardStroke = Instance.new("UIStroke")
    CardStroke.Color = Theme.CardStroke
    CardStroke.Thickness = 1
    CardStroke.Transparency = 0.4
    CardStroke.Parent = Card

    local Title = Instance.new("TextLabel")
    Title.Parent = Card
    Title.BackgroundTransparency = 1
    Title.Position = UDim2.new(0, 12, 0, 7)
    Title.Size = UDim2.new(0.68, 0, 0, 20)
    Title.Font = Typography.FontBold
    Title.Text = titleText
    Title.TextColor3 = Theme.TextPrimary
    Title.TextXAlignment = Enum.TextXAlignment.Left
    RegisterText(Title, Typography.ItemTitle)

    local ValueLbl = Instance.new("TextLabel")
    ValueLbl.Parent = Card
    ValueLbl.BackgroundTransparency = 1
    ValueLbl.Position = UDim2.new(0.68, 0, 0, 7)
    ValueLbl.Size = UDim2.new(0.32, -12, 0, 20)
    ValueLbl.Font = Typography.FontHeading
    ValueLbl.Text = tostring(defaultVal)
    ValueLbl.TextColor3 = Theme.AccentLight
    ValueLbl.TextXAlignment = Enum.TextXAlignment.Right
    RegisterText(ValueLbl, Typography.ItemTitle)

    local SliderBtn = Instance.new("TextButton")
    SliderBtn.Parent = Card
    SliderBtn.BackgroundColor3 = Theme.Sidebar
    SliderBtn.Position = UDim2.new(0, 12, 0, 36)
    SliderBtn.Size = UDim2.new(1, -24, 0, 8)
    SliderBtn.AutoButtonColor = false
    SliderBtn.Text = ""

    local BarCorner = Instance.new("UICorner")
    BarCorner.CornerRadius = UDim.new(1, 0)
    BarCorner.Parent = SliderBtn

    local startPercent = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)

    local Fill = Instance.new("Frame")
    Fill.Parent = SliderBtn
    Fill.BackgroundColor3 = Theme.AccentDark
    Fill.Size = UDim2.new(startPercent, 0, 1, 0)

    local FillCorner = Instance.new("UICorner")
    FillCorner.CornerRadius = UDim.new(1, 0)
    FillCorner.Parent = Fill

    local Knob = Instance.new("Frame")
    Knob.Parent = SliderBtn
    Knob.BackgroundColor3 = Theme.AccentLight
    Knob.Position = UDim2.new(startPercent, -7, 0.5, -7)
    Knob.Size = UDim2.new(0, 14, 0, 14)

    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob

    local isSliding = false
    local function UpdateFromInput(input)
        local barPos = SliderBtn.AbsolutePosition.X
        local barSize = SliderBtn.AbsoluteSize.X
        if barSize <= 0 then return end
        local ratio = math.clamp((input.Position.X - barPos) / barSize, 0, 1)
        local currentVal = math.floor(minVal + (maxVal - minVal) * ratio + 0.5)
        ValueLbl.Text = tostring(currentVal)
        Tween(Fill, TweenInfo.new(0.06, Enum.EasingStyle.Sine), {Size = UDim2.new(ratio, 0, 1, 0)})
        Tween(Knob, TweenInfo.new(0.06, Enum.EasingStyle.Sine), {Position = UDim2.new(ratio, -7, 0.5, -7)})
        if callback then
            callback(currentVal)
        end
    end

    SliderBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isSliding = true
            parentScroll.ScrollingEnabled = false
            UpdateFromInput(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if isSliding then
                isSliding = false
                parentScroll.ScrollingEnabled = true
            end
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if isSliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            UpdateFromInput(input)
        end
    end)
end

-- UI Component: Dual Option Selector
local function CreateSelector(parentScroll, titleText, optionA, optionB, callback)
    local Card = Instance.new("Frame")
    Card.Parent = parentScroll
    Card.BackgroundColor3 = Theme.CardBg
    Card.BackgroundTransparency = Config.UITransparency * 0.65
    Card.Size = UDim2.new(1, 0, 0, 64)
    table.insert(TransparentFrames.Cards, Card)

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 8)
    CardCorner.Parent = Card

    local CardStroke = Instance.new("UIStroke")
    CardStroke.Color = Theme.CardStroke
    CardStroke.Thickness = 1
    CardStroke.Transparency = 0.4
    CardStroke.Parent = Card

    local Title = Instance.new("TextLabel")
    Title.Parent = Card
    Title.BackgroundTransparency = 1
    Title.Position = UDim2.new(0, 12, 0, 6)
    Title.Size = UDim2.new(1, -24, 0, 20)
    Title.Font = Typography.FontBold
    Title.Text = titleText
    Title.TextColor3 = Theme.TextPrimary
    Title.TextXAlignment = Enum.TextXAlignment.Left
    RegisterText(Title, Typography.ItemTitle)

    local Holder = Instance.new("Frame")
    Holder.Parent = Card
    Holder.BackgroundColor3 = Theme.Sidebar
    Holder.Position = UDim2.new(0, 12, 0, 30)
    Holder.Size = UDim2.new(1, -24, 0, 26)

    local HolderCorner = Instance.new("UICorner")
    HolderCorner.CornerRadius = UDim.new(0, 6)
    HolderCorner.Parent = Holder

    local BtnA = Instance.new("TextButton")
    BtnA.Parent = Holder
    BtnA.BackgroundColor3 = Theme.AccentDark
    BtnA.Size = UDim2.new(0.5, 0, 1, 0)
    BtnA.AutoButtonColor = false
    BtnA.Font = Typography.FontBold
    BtnA.Text = optionA
    BtnA.TextColor3 = Theme.Background
    RegisterText(BtnA, Typography.ControlText)

    local CornerA = Instance.new("UICorner")
    CornerA.CornerRadius = UDim.new(0, 6)
    CornerA.Parent = BtnA

    local BtnB = Instance.new("TextButton")
    BtnB.Parent = Holder
    BtnB.BackgroundColor3 = Theme.Sidebar
    BtnB.Position = UDim2.new(0.5, 0, 0, 0)
    BtnB.Size = UDim2.new(0.5, 0, 1, 0)
    BtnB.AutoButtonColor = false
    BtnB.Font = Typography.FontBold
    BtnB.Text = optionB
    BtnB.TextColor3 = Theme.TextSecondary
    RegisterText(BtnB, Typography.ControlText)

    local CornerB = Instance.new("UICorner")
    CornerB.CornerRadius = UDim.new(0, 6)
    CornerB.Parent = BtnB

    BtnA.MouseButton1Click:Connect(function()
        Tween(BtnA, FastInfo, {BackgroundColor3 = Theme.AccentDark, TextColor3 = Theme.Background})
        Tween(BtnB, FastInfo, {BackgroundColor3 = Theme.Sidebar, TextColor3 = Theme.TextSecondary})
        if callback then callback(optionA) end
    end)

    BtnB.MouseButton1Click:Connect(function()
        Tween(BtnB, FastInfo, {BackgroundColor3 = Theme.AccentDark, TextColor3 = Theme.Background})
        Tween(BtnA, FastInfo, {BackgroundColor3 = Theme.Sidebar, TextColor3 = Theme.TextSecondary})
        if callback then callback(optionB) end
    end)
end

-- UI Component: Color Swatch Palette Selector
local function CreateColorPalette(parentScroll, titleText, presets, callback)
    local Card = Instance.new("Frame")
    Card.Parent = parentScroll
    Card.BackgroundColor3 = Theme.CardBg
    Card.BackgroundTransparency = Config.UITransparency * 0.65
    Card.Size = UDim2.new(1, 0, 0, 68)
    table.insert(TransparentFrames.Cards, Card)

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 8)
    CardCorner.Parent = Card

    local CardStroke = Instance.new("UIStroke")
    CardStroke.Color = Theme.CardStroke
    CardStroke.Thickness = 1
    CardStroke.Transparency = 0.4
    CardStroke.Parent = Card

    local Title = Instance.new("TextLabel")
    Title.Parent = Card
    Title.BackgroundTransparency = 1
    Title.Position = UDim2.new(0, 12, 0, 6)
    Title.Size = UDim2.new(0.65, 0, 0, 20)
    Title.Font = Typography.FontBold
    Title.Text = titleText
    Title.TextColor3 = Theme.TextPrimary
    Title.TextXAlignment = Enum.TextXAlignment.Left
    RegisterText(Title, Typography.ItemTitle)

    local SelectedLbl = Instance.new("TextLabel")
    SelectedLbl.Parent = Card
    SelectedLbl.BackgroundTransparency = 1
    SelectedLbl.Position = UDim2.new(0.65, 0, 0, 6)
    SelectedLbl.Size = UDim2.new(0.35, -12, 0, 20)
    SelectedLbl.Font = Typography.FontBold
    SelectedLbl.Text = presets[1].Name
    SelectedLbl.TextColor3 = presets[1].Color
    SelectedLbl.TextXAlignment = Enum.TextXAlignment.Right
    RegisterText(SelectedLbl, Typography.ControlText)

    local SwatchRow = Instance.new("Frame")
    SwatchRow.Parent = Card
    SwatchRow.BackgroundTransparency = 1
    SwatchRow.Position = UDim2.new(0, 12, 0, 32)
    SwatchRow.Size = UDim2.new(1, -24, 0, 26)

    local SwatchLayout = Instance.new("UIListLayout")
    SwatchLayout.Parent = SwatchRow
    SwatchLayout.FillDirection = Enum.FillDirection.Horizontal
    SwatchLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    SwatchLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    SwatchLayout.Padding = UDim.new(0, 6)

    local SwatchStrokes = {}

    for idx, preset in ipairs(presets) do
        local SwatchBtn = Instance.new("TextButton")
        SwatchBtn.Parent = SwatchRow
        SwatchBtn.BackgroundColor3 = preset.Color
        SwatchBtn.Size = UDim2.new(0, 22, 0, 22)
        SwatchBtn.AutoButtonColor = false
        SwatchBtn.Text = ""

        local SwatchCorner = Instance.new("UICorner")
        SwatchCorner.CornerRadius = UDim.new(1, 0)
        SwatchCorner.Parent = SwatchBtn

        local SwatchStroke = Instance.new("UIStroke")
        SwatchStroke.Color = Color3.fromRGB(255, 255, 255)
        SwatchStroke.Thickness = (idx == 1) and 2.2 or 0
        SwatchStroke.Parent = SwatchBtn
        table.insert(SwatchStrokes, SwatchStroke)

        SwatchBtn.MouseButton1Click:Connect(function()
            for _, st in ipairs(SwatchStrokes) do
                st.Thickness = 0
            end
            SwatchStroke.Thickness = 2.2
            SelectedLbl.Text = preset.Name
            SelectedLbl.TextColor3 = preset.Color
            if callback then
                callback(preset.Color)
            end
        end)
    end
end

-- UI Component: Action Button Card
local function CreateButton(parentScroll, titleText, btnLabel, callback)
    local Card = Instance.new("Frame")
    Card.Parent = parentScroll
    Card.BackgroundColor3 = Theme.CardBg
    Card.BackgroundTransparency = Config.UITransparency * 0.65
    Card.Size = UDim2.new(1, 0, 0, 48)
    table.insert(TransparentFrames.Cards, Card)

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 8)
    CardCorner.Parent = Card

    local CardStroke = Instance.new("UIStroke")
    CardStroke.Color = Theme.CardStroke
    CardStroke.Thickness = 1
    CardStroke.Transparency = 0.4
    CardStroke.Parent = Card

    local Title = Instance.new("TextLabel")
    Title.Parent = Card
    Title.BackgroundTransparency = 1
    Title.Position = UDim2.new(0, 12, 0, 0)
    Title.Size = UDim2.new(0.56, 0, 1, 0)
    Title.Font = Typography.FontBold
    Title.Text = titleText
    Title.TextColor3 = Theme.TextPrimary
    Title.TextXAlignment = Enum.TextXAlignment.Left
    RegisterText(Title, Typography.ItemTitle)

    local ActBtn = Instance.new("TextButton")
    ActBtn.Parent = Card
    ActBtn.BackgroundColor3 = Theme.AccentDark
    ActBtn.Position = UDim2.new(0.58, 0, 0.5, -14)
    ActBtn.Size = UDim2.new(0.42, -12, 0, 28)
    ActBtn.AutoButtonColor = false
    ActBtn.Font = Typography.FontBold
    ActBtn.Text = btnLabel
    ActBtn.TextColor3 = Theme.Background
    RegisterText(ActBtn, Typography.ControlText)

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = ActBtn

    ActBtn.MouseButton1Click:Connect(function()
        Tween(ActBtn, FastInfo, {BackgroundColor3 = Theme.AccentLight})
        task.delay(0.14, function()
            Tween(ActBtn, FastInfo, {BackgroundColor3 = Theme.AccentDark})
        end)
        if callback then callback(ActBtn) end
    end)
end

-- On-Screen FOV Circles (ZIndex = 10, below MainFrame ZIndex = 100)
local AimFOVCircle = Instance.new("Frame")
AimFOVCircle.Name = "AimFOVCircle"
AimFOVCircle.Parent = ScreenGui
AimFOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
AimFOVCircle.BackgroundTransparency = 1
AimFOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
AimFOVCircle.Size = UDim2.new(0, Config.AimFOVRadius * 2, 0, Config.AimFOVRadius * 2)
AimFOVCircle.Visible = false
AimFOVCircle.ZIndex = 10

local AimFOVCorner = Instance.new("UICorner")
AimFOVCorner.CornerRadius = UDim.new(1, 0)
AimFOVCorner.Parent = AimFOVCircle

local AimFOVStroke = Instance.new("UIStroke")
AimFOVStroke.Color = Theme.AccentLight
AimFOVStroke.Thickness = 1.6
AimFOVStroke.Transparency = 0.2
AimFOVStroke.Parent = AimFOVCircle

local CamFOVCircle = Instance.new("Frame")
CamFOVCircle.Name = "CamFOVCircle"
CamFOVCircle.Parent = ScreenGui
CamFOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
CamFOVCircle.BackgroundTransparency = 1
CamFOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
CamFOVCircle.Size = UDim2.new(0, Config.CamFOVRadius * 2, 0, Config.CamFOVRadius * 2)
CamFOVCircle.Visible = false
CamFOVCircle.ZIndex = 10

local CamFOVCorner = Instance.new("UICorner")
CamFOVCorner.CornerRadius = UDim.new(1, 0)
CamFOVCorner.Parent = CamFOVCircle

local CamFOVStroke = Instance.new("UIStroke")
CamFOVStroke.Color = Color3.fromRGB(255, 255, 255)
CamFOVStroke.Thickness = 1.4
CamFOVStroke.Transparency = 0.25
CamFOVStroke.Parent = CamFOVCircle

-- Build All 6 Category Tabs
local TabAim = CreateCategoryTab("เล็งเป้า (Aim)", 1, "เล็งอัตโนมัติ (Silent Aim)", "ล็อคเป้ากล้อง (Camlock)")
local TabEsp = CreateCategoryTab("มองทะลุ (ESP)", 2, "ระบบกรอบและเส้น ESP", "ปรับแต่งสีและข้อมูล ESP")
local TabGun = CreateCategoryTab("ปรับแต่งปืน", 3, "ประสิทธิภาพปืน", "คูลดาวน์และกระสุน")
local TabMove = CreateCategoryTab("การเคลื่อนไหว", 4, "ความเร็ว สไลด์ และขับรถ", "ระบบกระโดดและโหมดบิน")
local TabSkin = CreateCategoryTab("คอสเมติก", 5, "สกินและเอฟเฟกต์", "ลดแลคและบูสต์ FPS")
local TabSetting = CreateCategoryTab("ตั้งค่าเมนู", 6, "ปรับแต่งธีมและฟอนต์", "จัดการหน้าต่างและเครดิต")

-- ==========================================
-- TAB 1: เล็งเป้า (AIMBOT)
-- ==========================================
CreateToggle(TabAim.Left, "เปิดเล็งอัตโนมัติ", "ขยายฮิตบ็อกซ์และช่วยดึงกระสุนเข้าหาศัตรูในวง", Config.SilentAim, function(state)
    Config.SilentAim = state
end)
CreateToggle(TabAim.Left, "แสดงวงกลมระยะเล็ง", "แสดงขอบเขตวงกลมค้นหาเป้าหมายบนหน้าจอ", Config.AimFOVShow, function(state)
    Config.AimFOVShow = state
    AimFOVCircle.Visible = state
end)
CreateSlider(TabAim.Left, "รัศมีวงกลมเล็ง", 20, 500, Config.AimFOVRadius, function(val)
    Config.AimFOVRadius = val
    AimFOVCircle.Size = UDim2.new(0, val * 2, 0, val * 2)
end)
CreateSelector(TabAim.Left, "จุดที่ยิง", "ศีรษะ", "ลำตัว", function(opt)
    Config.AimHitPart = opt
end)
CreateSlider(TabAim.Left, "โอกาสเข้าเป้า (%)", 1, 100, Config.AimHitChance, function(val)
    Config.AimHitChance = val
end)

CreateToggle(TabAim.Right, "เปิดล็อคเป้ากล้อง", "หันกล้องติดตามเป้าหมายในวงกลมอัตโนมัติ", Config.CameraLock, function(state)
    Config.CameraLock = state
end)
CreateToggle(TabAim.Right, "เช็คสิ่งกีดขวาง (WallCheck)", "ล็อคเฉพาะศัตรูที่ไม่อยู่หลังกำแพงทึบ", Config.AimWallCheck, function(state)
    Config.AimWallCheck = state
end)
CreateToggle(TabAim.Right, "แสดงวงกลมล็อคกล้อง", "แสดงวงกลมระยะล็อคเป้ากล้องบนหน้าจอ", Config.CamFOVShow, function(state)
    Config.CamFOVShow = state
    CamFOVCircle.Visible = state
end)
CreateSlider(TabAim.Right, "รัศมีล็อคกล้อง", 20, 500, Config.CamFOVRadius, function(val)
    Config.CamFOVRadius = val
    CamFOVCircle.Size = UDim2.new(0, val * 2, 0, val * 2)
end)
CreateSelector(TabAim.Right, "จุดที่ล็อคกล้อง", "ศีรษะ", "ลำตัว", function(opt)
    Config.CamHitPart = opt
end)

-- ==========================================
-- TAB 2: มองทะลุ (UNIVERSAL CUSTOMIZABLE ESP)
-- ==========================================
CreateToggle(TabEsp.Left, "เปิด/ปิด มองทะลุทั้งหมด", "สวิตช์หลักสำหรับทำงานระบบ ESP รองรับทุกแมพ", Config.ESPMaster, function(state)
    Config.ESPMaster = state
end)
CreateToggle(TabEsp.Left, "แสดงกรอบผู้เล่น (Box ESP)", "แสดงกรอบสี่เหลี่ยมรอบตัวผู้เล่นแบบเรียลไทม์", Config.ESPBox, function(state)
    Config.ESPBox = state
end)
CreateSelector(TabEsp.Left, "รูปแบบกรอบ ESP", "กรอบเต็ม", "กรอบมุม", function(opt)
    Config.ESPBoxStyle = opt
end)
CreateToggle(TabEsp.Left, "พื้นหลังโปร่งใสในกรอบ", "เติมสีพื้นหลังจางๆ ด้านในกรอบสี่เหลี่ยม", Config.ESPBoxFill, function(state)
    Config.ESPBoxFill = state
end)
CreateToggle(TabEsp.Left, "เส้นชี้ตำแหน่ง (Tracer)", "ลากเส้นชี้ตำแหน่งจากหน้าจอไปยังเป้าหมาย", Config.ESPTracer, function(state)
    Config.ESPTracer = state
end)
CreateSelector(TabEsp.Left, "จุดเริ่มต้นเส้น Tracer", "ล่างจอ", "กลางจอ", function(opt)
    Config.ESPTracerOrigin = opt
end)
CreateToggle(TabEsp.Left, "จุดเล็งศีรษะ (Head Dot)", "แสดงวงกลมชี้ตำแหน่งศีรษะของเป้าหมาย", Config.ESPHeadDot, function(state)
    Config.ESPHeadDot = state
end)
CreateToggle(TabEsp.Left, "ไฮไลท์ทะลุกำแพง (Chams)", "เรืองแสงตัวละครทะลุกำแพงและสิ่งกีดขวาง", Config.ESPChams, function(state)
    Config.ESPChams = state
end)

CreateColorPalette(TabEsp.Right, "เลือกสี ESP (กรอบ/เส้น/ไฮไลท์)", ESPColorPresets, function(selectedColor)
    Config.ESPColor = selectedColor
    AimFOVStroke.Color = selectedColor
end)
CreateToggle(TabEsp.Right, "โหมดสีรุ้ง (Rainbow ESP)", "ไล่เฉดสี RGB อัตโนมัติทั้งกรอบ เส้น และไฮไลท์", Config.ESPRainbow, function(state)
    Config.ESPRainbow = state
end)
CreateSlider(TabEsp.Right, "ความหนากรอบและเส้น", 1, 5, Config.ESPThickness, function(val)
    Config.ESPThickness = val
end)
CreateToggle(TabEsp.Right, "แสดงชื่อและระยะห่าง", "แสดงชื่อผู้เล่นและระยะห่าง (เมตร) เหนือศีรษะ", Config.ESPNameDist, function(state)
    Config.ESPNameDist = state
end)
CreateToggle(TabEsp.Right, "แสดงอาวุธที่ถืออยู่", "แสดงชื่ออาวุธหรือไอเทมในมือของเป้าหมายใต้กรอบ", Config.ESPWeapon, function(state)
    Config.ESPWeapon = state
end)
CreateToggle(TabEsp.Right, "แสดงหลอดเลือดและตัวเลข", "แสดงแถบพลังชีวิตและเปอร์เซ็นต์เลือดข้างกรอบ", Config.ESPHealth, function(state)
    Config.ESPHealth = state
end)
CreateToggle(TabEsp.Right, "ซ่อนเพื่อนร่วมทีม", "ไม่แสดง ESP กับผู้เล่นที่อยู่ทีมเดียวกัน", Config.ESPTeamCheck, function(state)
    Config.ESPTeamCheck = state
end)
CreateToggle(TabEsp.Right, "ใช้สีตามทีมผู้เล่น", "ปรับสีกรอบตามสีทีมของแต่ละผู้เล่นอัตโนมัติ", Config.ESPUseTeamColor, function(state)
    Config.ESPUseTeamColor = state
end)
CreateToggle(TabEsp.Right, "มองบอท/มอนสเตอร์/NPC", "แสดงไฮไลท์และตำแหน่ง NPC หรือมอนสเตอร์ในแมพ", Config.ESPZombies, function(state)
    Config.ESPZombies = state
end)
CreateToggle(TabEsp.Right, "มองไอเทมและของดรอป", "แสดงไฮไลท์สิ่งของ อาวุธ หรือกล่องที่ตกในแมพ", Config.ESPItems, function(state)
    Config.ESPItems = state
end)
CreateSlider(TabEsp.Right, "ระยะมองทะลุสูงสุด (เมตร)", 100, 3000, Config.ESPMaxDist, function(val)
    Config.ESPMaxDist = val
end)

-- ==========================================
-- TAB 3: ปรับแต่งปืน (GUN MODS)
-- ==========================================
CreateToggle(TabGun.Left, "ลดคูลดาวน์การยิง", "ปรับค่า FireRate / Cooldown อาวุธในมือให้ยิงไวขึ้น", Config.NoCooldown, function(state)
    Config.NoCooldown = state
end)
CreateToggle(TabGun.Left, "ยิงทะลุกำแพง (Wallbang)", "ช่วยให้เล็งและเจาะทะลุสิ่งกีดขวางบางส่วนได้", Config.Wallbang, function(state)
    Config.Wallbang = state
end)
CreateToggle(TabGun.Left, "ปืนไม่ดีด (No Recoil)", "ลดค่าแรงดีดปืนในมือให้นิ่งสนิท", Config.NoRecoil, function(state)
    Config.NoRecoil = state
end)
CreateToggle(TabGun.Left, "กระสุนเกาะกลุ่ม (No Spread)", "ลดการกระจายของกระสุนให้พุ่งตรงกลางเป้า", Config.NoSpread, function(state)
    Config.NoSpread = state
end)

CreateToggle(TabGun.Right, "เปลี่ยนกระสุนไว", "ลดเวลาบรรจุกระสุนใหม่ของอาวุธที่ถืออยู่", Config.FastReload, function(state)
    Config.FastReload = state
end)
CreateToggle(TabGun.Right, "ยิงรัวอัตโนมัติ (Auto Fire)", "ช่วยกดยิงอาวุธในมือรัวๆ อัตโนมัติเมื่อกดค้าง", Config.AutoFire, function(state)
    Config.AutoFire = state
end)
CreateToggle(TabGun.Right, "กระสุนไม่จำกัด", "ล็อคค่ากระสุนในอาวุธไม่ให้ลด (เฉพาะบางแมพ)", Config.InfiniteAmmo, function(state)
    Config.InfiniteAmmo = state
end)

-- ==========================================
-- TAB 4: การเคลื่อนไหว (MOVEMENT)
-- ==========================================
CreateToggle(TabMove.Left, "วิ่งไวพิเศษ (Speed Boost)", "เพิ่มความเร็วการเดินและวิ่งของตัวละคร", Config.SpeedBoost, function(state)
    Config.SpeedBoost = state
    if not state then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
end)
CreateSlider(TabMove.Left, "ระดับความเร็ววิ่ง", 16, 180, Config.WalkSpeed, function(val)
    Config.WalkSpeed = val
end)
CreateToggle(TabMove.Left, "สไลด์ไวพิเศษ (Fast Slide)", "เพิ่มความเร็วพุ่งตัวเวลาสไลด์หรือก้มตัวเคลื่อนที่", Config.FastSlide, function(state)
    Config.FastSlide = state
end)
CreateSlider(TabMove.Left, "ความเร็วการสไลด์", 30, 200, Config.SlideSpeed, function(val)
    Config.SlideSpeed = val
end)
CreateToggle(TabMove.Left, "ขับรถไวพิเศษ (Fast Car)", "เร่งความเร็วและแรงบิดเมื่อนั่งขับรถยนต์หรือพาหนะ", Config.FastCar, function(state)
    Config.FastCar = state
end)
CreateSlider(TabMove.Left, "ความเร็วรถสูงสุด", 50, 300, Config.CarSpeed, function(val)
    Config.CarSpeed = val
end)

CreateToggle(TabMove.Right, "เดินทะลุกำแพง (Noclip)", "เดินทะลุสิ่งกีดขวาง กำแพง และประตูได้ทั้งหมด", Config.Noclip, function(state)
    Config.Noclip = state
end)
CreateToggle(TabMove.Right, "โหมดบินอิสระ (Fly)", "บินกลางอากาศตามทิศทางกล้องทั้งมือถือและคอม", Config.FlyMode, function(state)
    Config.FlyMode = state
end)
CreateSlider(TabMove.Right, "ความเร็วการบิน", 15, 180, Config.FlySpeed, function(val)
    Config.FlySpeed = val
end)
CreateToggle(TabMove.Right, "กระโดดสูงพิเศษ", "ปรับความสูงในการกระโดดได้ตามต้องการ", Config.HighJump, function(state)
    Config.HighJump = state
    if not state then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = 50 end
    end
end)
CreateSlider(TabMove.Right, "ระดับความสูงกระโดด", 50, 250, Config.JumpPower, function(val)
    Config.JumpPower = val
end)
CreateToggle(TabMove.Right, "กระโดดไม่จำกัด (Inf Jump)", "กระโดดกลางอากาศได้ต่อเนื่องไม่จำกัดครั้ง", Config.InfiniteJump, function(state)
    Config.InfiniteJump = state
end)

-- ==========================================
-- TAB 5: คอสเมติก & บูสต์ FPS
-- ==========================================
CreateToggle(TabSkin.Left, "ปลดล็อกสกินทั้งหมด", "เปิดค่าสกินอาวุธในข้อมูลผู้เล่น (เฉพาะบางแมพ)", Config.UnlockSkins, function(state)
    Config.UnlockSkins = state
    if state then
        pcall(function()
            for _, v in ipairs(LocalPlayer:GetDescendants()) do
                if v:IsA("BoolValue") and (string.find(string.lower(v.Name), "skin") or string.find(string.lower(v.Name), "unlock")) then
                    v.Value = true
                end
            end
        end)
    end
end)
CreateToggle(TabSkin.Left, "อาวุธเรืองแสงนีออน", "เปลี่ยนวัสดุอาวุธหรือสิ่งของที่ถือเป็นนีออนตามสี ESP", Config.NeonWeapon, function(state)
    Config.NeonWeapon = state
end)
CreateToggle(TabSkin.Left, "ออร่าเรืองแสงรอบตัว", "สร้างวงแสงนีออนและประกายรอบตัวละคร", Config.CharacterAura, function(state)
    Config.CharacterAura = state
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        local existingLight = hrp:FindFirstChild("ProScriptAuraLight")
        local existingSpark = hrp:FindFirstChild("ProScriptAuraSpark")
        if state then
            if not existingLight then
                local light = Instance.new("PointLight")
                light.Name = "ProScriptAuraLight"
                light.Color = Config.ESPColor
                light.Brightness = 3.5
                light.Range = 16
                light.Parent = hrp
            end
            if not existingSpark then
                local spark = Instance.new("Sparkles")
                spark.Name = "ProScriptAuraSpark"
                spark.SparkleColor = Config.ESPColor
                spark.Parent = hrp
            end
        else
            if existingLight then existingLight:Destroy() end
            if existingSpark then existingSpark:Destroy() end
        end
    end
end)

CreateToggle(TabSkin.Right, "ลดเอฟเฟกต์ (ลดแลค)", "ปิดอนุภาค ควัน และเอฟเฟกต์ระเบิดในแมพ", Config.ReduceEffects, function(state)
    Config.ReduceEffects = state
    if state then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if (obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles")) and obj.Name ~= "ProScriptAuraSpark" then
                obj.Enabled = false
            end
        end
    end
end)
CreateToggle(TabSkin.Right, "ลดกราฟิกพื้นผิว", "ปรับวัสดุแมพให้เรียบเนียนและปิดเงาเพื่อลดภาระเครื่อง", Config.LowGraphics, function(state)
    Config.LowGraphics = state
    if state then
        Lighting.GlobalShadows = false
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not (LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character)) then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                obj.Transparency = 1
            end
        end
    else
        Lighting.GlobalShadows = true
    end
end)
CreateToggle(TabSkin.Right, "บูสต์ FPS สูงสุด", "ปรับแต่งสภาพแสงและหมอกเพื่อเพิ่มเฟรมเรตสูงสุด", Config.FPSBoost, function(state)
    Config.FPSBoost = state
    if state then
        Lighting.FogEnd = 9e9
        for _, effect in ipairs(Lighting:GetChildren()) do
            if effect:IsA("PostEffect") and effect.Name ~= "ProScriptBlur" then
                effect.Enabled = false
            end
        end
    end
end)

-- ==========================================
-- TAB 6: ตั้งค่าเมนู (SETTINGS)
-- ==========================================
CreateSlider(TabSetting.Left, "ขนาดตัวอักษร (%)", 90, 125, Config.UIFontScale, function(val)
    ApplyFontScale(val)
end)
CreateSlider(TabSetting.Left, "ความโปร่งใสพื้นหลัง (%)", 0, 80, 4, function(val)
    ApplyTransparency(val / 100)
end)
CreateToggle(TabSetting.Left, "เบลอฉากหลังขณะเปิดเมนู", "เปิดเอฟเฟกต์เบลอภาพพื้นหลังเพื่อความสมูทสบายตา", Config.UIBlur, function(state)
    Config.UIBlur = state
    BlurEffect.Enabled = state and isWindowOpen and not isMinimized
    if BlurEffect.Enabled then
        Tween(BlurEffect, SmoothInfo, {Size = 12})
    end
end)
CreateToggle(TabSetting.Left, "โหมดธีมสีซอฟต์สบายตา", "ปรับสีพื้นหลังเมนูให้สว่างและนุ่มนวลขึ้น", Config.LightSoftTheme, function(state)
    Config.LightSoftTheme = state
    if state then
        Theme.Background = Color3.fromRGB(22, 32, 26)
        Theme.Sidebar = Color3.fromRGB(27, 40, 33)
        Theme.ColumnBg = Color3.fromRGB(31, 46, 37)
        Theme.CardBg = Color3.fromRGB(38, 56, 46)
    else
        Theme.Background = Color3.fromRGB(13, 18, 15)
        Theme.Sidebar = Color3.fromRGB(17, 24, 20)
        Theme.ColumnBg = Color3.fromRGB(20, 29, 24)
        Theme.CardBg = Color3.fromRGB(26, 38, 31)
    end
    Tween(MainFrame, SmoothInfo, {BackgroundColor3 = Theme.Background})
    Tween(OpenButton, SmoothInfo, {BackgroundColor3 = Theme.Background})
    for _, f in ipairs(TransparentFrames.Sub) do
        Tween(f, SmoothInfo, {BackgroundColor3 = Theme.Sidebar})
    end
    for _, c in ipairs(TransparentFrames.Cards) do
        if c ~= AllTabs[1].Button then
            Tween(c, SmoothInfo, {BackgroundColor3 = Theme.CardBg})
        end
    end
end)
CreateToggle(TabSetting.Left, "ระบบกันแบน (Anti-Ban)", "ป้องกันการตรวจจับสคริปต์และระบบเตะอัตโนมัติ", Config.AntiBan, function(state)
    Config.AntiBan = state
end)
CreateToggle(TabSetting.Left, "ป้องกันหลุดเมื่ออยู่นิ่ง (Anti-AFK)", "ขยับสถานะจำลองอัตโนมัติไม่ให้โดนเตะออกจากเซิร์ฟ", Config.AntiAFK, function(state)
    Config.AntiAFK = state
end)

CreateButton(TabSetting.Right, "ช่องยูทูป: ช่องนี้เรื่องโปร", "เรื่องโปร Hub", function() end)
CreateButton(TabSetting.Right, "ดิสคอร์ดกลุ่มพูดคุย", "คัดลอกลิงก์", function(btn)
    pcall(function()
        if setclipboard then
            setclipboard("https://discord.gg/gZpkSgmR8")
            btn.Text = "คัดลอกแล้ว!"
            task.wait(1.5)
            btn.Text = "คัดลอกลิงก์"
        end
    end)
end)
CreateButton(TabSetting.Right, "รีเซ็ตตำแหน่งปุ่มเปิด/ปิด", "ซ้ายบนกลางๆ", function()
    Tween(OpenButton, SmoothInfo, {Position = DefaultOpenBtnPos})
end)
CreateButton(TabSetting.Right, "คืนค่าขนาดหน้าต่าง", "ขนาดมาตรฐาน", function()
    Tween(MainFrame, SmoothInfo, {Size = UDim2.new(0, DefaultW, 0, DefaultH)})
    savedSize = UDim2.new(0, DefaultW, 0, DefaultH)
end)
CreateButton(TabSetting.Right, "ปิดสคริปต์ถาวร", "ลบเมนู", function()
    if BlurEffect then BlurEffect:Destroy() end
    ScreenGui:Destroy()
end)

-- Activate First Tab by Default
AllTabs[1].Page.Visible = true
AllTabs[1].Button.BackgroundColor3 = Theme.AccentDark
AllTabs[1].Label.TextColor3 = Theme.Background
AllTabs[1].Pill.BackgroundColor3 = Theme.Background
AllTabs[1].Pill.Size = UDim2.new(0, 4, 0, 22)

-- Resize Handle Interaction
local isResizing = false
local resizeInput = nil
local resizeStart = nil
local initialSize = nil

ResizeHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isResizing = true
        resizeStart = input.Position
        initialSize = MainFrame.Size

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                isResizing = false
            end
        end)
    end
end)

ResizeHandle.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        resizeInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == resizeInput and isResizing and not isMinimized then
        local delta = input.Position - resizeStart
        local scaleDiv = MainScale.Scale > 0 and MainScale.Scale or 1
        local newW = math.clamp(initialSize.X.Offset + (delta.X / scaleDiv), MinW, MaxW)
        local newH = math.clamp(initialSize.Y.Offset + (delta.Y / scaleDiv), MinH, MaxH)
        MainFrame.Size = UDim2.new(0, newW, 0, newH)
        savedSize = MainFrame.Size
    end
end)

-- ==========================================
-- CORE UNIVERSAL RUNTIME SYSTEMS (PC & MOBILE)
-- ==========================================

-- Anti-AFK Handler
LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

-- Infinite Jump Handler
UserInputService.JumpRequest:Connect(function()
    if Config.InfiniteJump then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- Input State Tracking
local isSlideKeyHeld = false
local isFiringHeld = false

UserInputService.InputBegan:Connect(function(input, gp)
    if input.KeyCode == Enum.KeyCode.C or input.KeyCode == Enum.KeyCode.LeftControl then
        isSlideKeyHeld = true
    end
    if not gp and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        isFiringHeld = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.C or input.KeyCode == Enum.KeyCode.LeftControl then
        isSlideKeyHeld = false
    end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isFiringHeld = false
    end
end)

-- Universal Character Part Resolver (Supports R6, R15, and Custom Rig Maps)
local function GetCharacterRoot(character)
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart")
        or character.PrimaryPart
        or character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("Torso")
        or character:FindFirstChildWhichIsA("BasePart")
end

local function GetTargetPart(character, optionText)
    if not character then return nil end
    if optionText == "ศีรษะ" then
        return character:FindFirstChild("Head") or GetCharacterRoot(character)
    else
        return GetCharacterRoot(character)
    end
end

-- Raycast Line-of-Sight Check for Aimbot
local function IsTargetVisible(targetPart, character)
    if not Config.AimWallCheck then return true end
    local myChar = LocalPlayer.Character
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {myChar, Camera}
    local origin = Camera.CFrame.Position
    local direction = targetPart.Position - origin
    local result = Workspace:Raycast(origin, direction, rayParams)
    if not result or result.Instance:IsDescendantOf(character) then
        return true
    end
    return false
end

-- Find Closest Enemy in Screen FOV
local function GetClosestPlayerInFOV(maxRadius, partOption)
    local closestPart = nil
    local shortestDist = maxRadius
    local viewportCenter = Camera.ViewportSize / 2

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local isTeammate = (Config.ESPTeamCheck and plr.Team ~= nil and plr.Team == LocalPlayer.Team)
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local isAlive = (not hum) or (hum.Health > 0)
            if not isTeammate and isAlive then
                local targetPart = GetTargetPart(plr.Character, partOption)
                if targetPart then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                    if onScreen then
                        local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - viewportCenter).Magnitude
                        if dist2D <= shortestDist and IsTargetVisible(targetPart, plr.Character) then
                            shortestDist = dist2D
                            closestPart = targetPart
                        end
                    end
                end
            end
        end
    end
    return closestPart
end

-- Universal 2D Overlay ESP Container (ZIndex = 1 so Menu and OpenButton are always above ESP)
local ESPContainer = Instance.new("Frame")
ESPContainer.Name = "ProScriptESPContainer"
ESPContainer.Parent = ScreenGui
ESPContainer.BackgroundTransparency = 1
ESPContainer.Size = UDim2.new(1, 0, 1, 0)
ESPContainer.ZIndex = 1

local PlayerESPCache = {}

local function CreatePlayerESPUI(plr)
    local holder = Instance.new("Frame")
    holder.Name = plr.Name .. "_ESP"
    holder.Parent = ESPContainer
    holder.BackgroundTransparency = 1
    holder.Size = UDim2.new(1, 0, 1, 0)
    holder.Visible = false

    -- Main Box Frame
    local box = Instance.new("Frame")
    box.Name = "Box"
    box.Parent = holder
    box.BackgroundColor3 = Config.ESPColor
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false

    local boxStroke = Instance.new("UIStroke")
    boxStroke.Color = Config.ESPColor
    boxStroke.Thickness = Config.ESPThickness
    boxStroke.Parent = box

    -- 8 Corner Lines for "กรอบมุม" (Corner Box Style)
    local corners = {}
    local cornerSpecs = {
        {Anchor = Vector2.new(0, 0), Pos = UDim2.new(0, 0, 0, 0), IsHoriz = true},
        {Anchor = Vector2.new(0, 0), Pos = UDim2.new(0, 0, 0, 0), IsHoriz = false},
        {Anchor = Vector2.new(1, 0), Pos = UDim2.new(1, 0, 0, 0), IsHoriz = true},
        {Anchor = Vector2.new(1, 0), Pos = UDim2.new(1, 0, 0, 0), IsHoriz = false},
        {Anchor = Vector2.new(0, 1), Pos = UDim2.new(0, 0, 1, 0), IsHoriz = true},
        {Anchor = Vector2.new(0, 1), Pos = UDim2.new(0, 0, 1, 0), IsHoriz = false},
        {Anchor = Vector2.new(1, 1), Pos = UDim2.new(1, 0, 1, 0), IsHoriz = true},
        {Anchor = Vector2.new(1, 1), Pos = UDim2.new(1, 0, 1, 0), IsHoriz = false}
    }

    for _, spec in ipairs(cornerSpecs) do
        local line = Instance.new("Frame")
        line.Parent = box
        line.AnchorPoint = spec.Anchor
        line.Position = spec.Pos
        line.BackgroundColor3 = Config.ESPColor
        line.BorderSizePixel = 0
        line.Visible = false
        table.insert(corners, {Frame = line, IsHoriz = spec.IsHoriz})
    end

    -- Health Bar Background & Fill
    local hbBg = Instance.new("Frame")
    hbBg.Name = "HealthBG"
    hbBg.Parent = box
    hbBg.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    hbBg.BorderSizePixel = 0
    hbBg.Position = UDim2.new(0, -7, 0, 0)
    hbBg.Size = UDim2.new(0, 3, 1, 0)
    hbBg.Visible = false

    local hbFill = Instance.new("Frame")
    hbFill.Name = "Fill"
    hbFill.Parent = hbBg
    hbFill.BackgroundColor3 = Theme.AccentLight
    hbFill.BorderSizePixel = 0
    hbFill.AnchorPoint = Vector2.new(0, 1)
    hbFill.Position = UDim2.new(0, 0, 1, 0)
    hbFill.Size = UDim2.new(1, 0, 1, 0)

    local hpText = Instance.new("TextLabel")
    hpText.Name = "HPText"
    hpText.Parent = hbBg
    hpText.BackgroundTransparency = 1
    hpText.Position = UDim2.new(0, -34, 0, -4)
    hpText.Size = UDim2.new(0, 30, 0, 12)
    hpText.Font = Typography.FontBold
    hpText.TextColor3 = Color3.fromRGB(255, 255, 255)
    hpText.TextStrokeTransparency = 0.2
    hpText.TextSize = 10
    hpText.TextXAlignment = Enum.TextXAlignment.Right
    hpText.Text = "100%"

    -- Name & Distance Label
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Name = "NameDist"
    nameLbl.Parent = box
    nameLbl.BackgroundTransparency = 1
    nameLbl.Position = UDim2.new(0.5, -110, 0, -19)
    nameLbl.Size = UDim2.new(0, 220, 0, 16)
    nameLbl.Font = Typography.FontBold
    nameLbl.TextColor3 = Theme.TextPrimary
    nameLbl.TextStrokeTransparency = 0.15
    nameLbl.TextSize = 12
    nameLbl.Visible = false

    -- Equipped Weapon Label
    local wepLbl = Instance.new("TextLabel")
    wepLbl.Name = "WeaponLbl"
    wepLbl.Parent = box
    wepLbl.BackgroundTransparency = 1
    wepLbl.Position = UDim2.new(0.5, -100, 1, 3)
    wepLbl.Size = UDim2.new(0, 200, 0, 15)
    wepLbl.Font = Typography.FontMedium
    wepLbl.TextColor3 = Color3.fromRGB(230, 240, 235)
    wepLbl.TextStrokeTransparency = 0.2
    wepLbl.TextSize = 11
    wepLbl.Visible = false

    -- Head Dot Indicator
    local headDot = Instance.new("Frame")
    headDot.Name = "HeadDot"
    headDot.Parent = holder
    headDot.AnchorPoint = Vector2.new(0.5, 0.5)
    headDot.BackgroundColor3 = Config.ESPColor
    headDot.BackgroundTransparency = 0.2
    headDot.Size = UDim2.new(0, 8, 0, 8)
    headDot.Visible = false

    local headDotCorner = Instance.new("UICorner")
    headDotCorner.CornerRadius = UDim.new(1, 0)
    headDotCorner.Parent = headDot

    local headDotStroke = Instance.new("UIStroke")
    headDotStroke.Color = Color3.fromRGB(255, 255, 255)
    headDotStroke.Thickness = 1
    headDotStroke.Parent = headDot

    -- Tracer Line Frame
    local tracer = Instance.new("Frame")
    tracer.Name = "Tracer"
    tracer.Parent = holder
    tracer.AnchorPoint = Vector2.new(0.5, 0.5)
    tracer.BackgroundColor3 = Config.ESPColor
    tracer.BorderSizePixel = 0
    tracer.Visible = false

    PlayerESPCache[plr] = {
        Holder = holder,
        Box = box,
        BoxStroke = boxStroke,
        Corners = corners,
        HealthBG = hbBg,
        HealthFill = hbFill,
        HPText = hpText,
        NameLbl = nameLbl,
        WeaponLbl = wepLbl,
        HeadDot = headDot,
        Tracer = tracer
    }
end

Players.PlayerRemoving:Connect(function(plr)
    if PlayerESPCache[plr] then
        if PlayerESPCache[plr].Holder then
            PlayerESPCache[plr].Holder:Destroy()
        end
        PlayerESPCache[plr] = nil
    end
end)

-- Dynamic Active ESP Color Resolver
local function GetActiveESPColor(plr)
    if Config.ESPRainbow then
        local hue = (tick() * 0.28) % 1
        return Color3.fromHSV(hue, 0.85, 1)
    elseif Config.ESPUseTeamColor and plr and plr.TeamColor then
        return plr.TeamColor.Color
    end
    return Config.ESPColor
end

-- Main RenderStepped Loop (Aimbot, Movement, Fast Slide, Fast Car, Fly & Universal 2D ESP)
local FlyBV, FlyBG = nil, nil

RunService.RenderStepped:Connect(function()
    Camera = Workspace.CurrentCamera
    if not Camera then return end

    local myChar = LocalPlayer.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local myHrp = GetCharacterRoot(myChar)

    if Config.ESPRainbow and Config.AimFOVShow then
        AimFOVStroke.Color = GetActiveESPColor(nil)
    end

    -- 1. Camera Lock Aimbot
    if Config.CameraLock then
        local camTarget = GetClosestPlayerInFOV(Config.CamFOVRadius, Config.CamHitPart)
        if camTarget then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, camTarget.Position), 0.28)
        end
    end

    -- 2. Silent Aim / Hitbox Expander Assist
    if Config.SilentAim and math.random(1, 100) <= Config.AimHitChance then
        local aimTarget = GetClosestPlayerInFOV(Config.AimFOVRadius, Config.AimHitPart)
        if aimTarget and aimTarget:IsA("BasePart") then
            pcall(function()
                aimTarget.Size = Vector3.new(4.2, 4.2, 4.2)
                aimTarget.Transparency = 0.85
                aimTarget.CanCollide = false
            end)
        end
    end

    -- 3. Movement, Noclip, Fast Slide, Fast Car & Universal Fly
    if myChar and myHum and myHrp then
        if Config.Noclip then
            for _, part in ipairs(myChar:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end

        if Config.SpeedBoost and not myHum.SeatPart then
            myHum.WalkSpeed = Config.WalkSpeed
        end

        if Config.HighJump then
            myHum.UseJumpPower = true
            myHum.JumpPower = Config.JumpPower
        end

        if Config.FastSlide and not myHum.SeatPart and myHum.MoveDirection.Magnitude > 0 then
            local isCrouchingOrSliding = isSlideKeyHeld
                or (myHum.HipHeight < 1.2 and myHum.RigType == Enum.HumanoidRigType.R15)
                or myHrp:FindFirstChildOfClass("BodyVelocity")
                or myHrp:FindFirstChildOfClass("LinearVelocity")
            if isCrouchingOrSliding then
                local slideVec = myHum.MoveDirection * Config.SlideSpeed
                myHrp.AssemblyLinearVelocity = Vector3.new(slideVec.X, myHrp.AssemblyLinearVelocity.Y, slideVec.Z)
            end
        end

        local seat = myHum.SeatPart
        if Config.FastCar and seat and seat:IsA("BasePart") then
            if seat:IsA("VehicleSeat") then
                seat.MaxSpeed = Config.CarSpeed
                seat.Torque = math.max(seat.Torque, 50000)
                if math.abs(seat.ThrottleFloat) > 0.05 then
                    local forwardDir = seat.CFrame.LookVector * seat.ThrottleFloat
                    local currentVel = seat.AssemblyLinearVelocity
                    local targetVel = forwardDir * Config.CarSpeed
                    seat.AssemblyLinearVelocity = currentVel:Lerp(Vector3.new(targetVel.X, currentVel.Y, targetVel.Z), 0.15)
                end
            elseif myHum.MoveDirection.Magnitude > 0 then
                local moveVel = myHum.MoveDirection * Config.CarSpeed
                seat.AssemblyLinearVelocity = seat.AssemblyLinearVelocity:Lerp(Vector3.new(moveVel.X, seat.AssemblyLinearVelocity.Y, moveVel.Z), 0.15)
            end
        end

        if Config.FlyMode then
            if not FlyBV or FlyBV.Parent ~= myHrp then
                FlyBV = Instance.new("BodyVelocity")
                FlyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                FlyBV.Velocity = Vector3.zero
                FlyBV.Parent = myHrp
            end
            if not FlyBG or FlyBG.Parent ~= myHrp then
                FlyBG = Instance.new("BodyGyro")
                FlyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                FlyBG.P = 9e4
                FlyBG.Parent = myHrp
            end
            myHum.PlatformStand = true
            FlyBG.CFrame = Camera.CFrame

            local moveDir = myHum.MoveDirection
            if moveDir.Magnitude > 0 then
                FlyBV.Velocity = (Camera.CFrame.LookVector * (moveDir:Dot(Camera.CFrame.LookVector) >= 0 and 1 or -1) + moveDir).Unit * Config.FlySpeed
            else
                FlyBV.Velocity = Vector3.zero
            end
        else
            if FlyBV then FlyBV:Destroy() FlyBV = nil end
            if FlyBG then FlyBG:Destroy() FlyBG = nil end
            if myHum.PlatformStand then
                myHum.PlatformStand = false
            end
        end
    end

    -- 4. Universal Real-Time 2D Player ESP Render
    local vpSize = Camera.ViewportSize
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if not PlayerESPCache[plr] then
                CreatePlayerESPUI(plr)
            end
            local ui = PlayerESPCache[plr]
            local char = plr.Character
            local rootPart = GetCharacterRoot(char)
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local isAlive = (not hum) or (hum.Health > 0)
            local isTeammate = (Config.ESPTeamCheck and plr.Team ~= nil and plr.Team == LocalPlayer.Team)

            if Config.ESPMaster and not isTeammate and rootPart and isAlive then
                local worldDist = myHrp and (rootPart.Position - myHrp.Position).Magnitude or (rootPart.Position - Camera.CFrame.Position).Magnitude
                local meters = math.floor(worldDist * 0.28)
                local screenPos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)

                if onScreen and meters <= Config.ESPMaxDist then
                    local activeColor = GetActiveESPColor(plr)
                    local thickness = Config.ESPThickness

                    ui.Holder.Visible = true
                    local scaleFactor = 1 / (screenPos.Z * math.tan(math.rad(Camera.FieldOfView * 0.5)) * 2) * 1000
                    local boxH = math.clamp(scaleFactor * 4.8, 18, 360)
                    local boxW = math.clamp(boxH * 0.62, 12, 240)

                    ui.Box.Position = UDim2.new(0, screenPos.X - boxW / 2, 0, screenPos.Y - boxH / 2)
                    ui.Box.Size = UDim2.new(0, boxW, 0, boxH)
                    ui.Box.Visible = Config.ESPBox or Config.ESPHealth or Config.ESPNameDist or Config.ESPWeapon

                    if Config.ESPBox and Config.ESPBoxFill then
                        ui.Box.BackgroundColor3 = activeColor
                        ui.Box.BackgroundTransparency = 0.84
                    else
                        ui.Box.BackgroundTransparency = 1
                    end

                    local isCornerStyle = (Config.ESPBoxStyle == "กรอบมุม")
                    ui.BoxStroke.Enabled = Config.ESPBox and not isCornerStyle
                    ui.BoxStroke.Color = activeColor
                    ui.BoxStroke.Thickness = thickness

                    local cornerLenW = math.clamp(math.floor(boxW * 0.26), 4, 28)
                    local cornerLenH = math.clamp(math.floor(boxH * 0.22), 4, 28)
                    for _, c in ipairs(ui.Corners) do
                        c.Frame.Visible = Config.ESPBox and isCornerStyle
                        if c.Frame.Visible then
                            c.Frame.BackgroundColor3 = activeColor
                            if c.IsHoriz then
                                c.Frame.Size = UDim2.new(0, cornerLenW, 0, thickness)
                            else
                                c.Frame.Size = UDim2.new(0, thickness, 0, cornerLenH)
                            end
                        end
                    end

                    if Config.ESPHealth and hum then
                        ui.HealthBG.Visible = true
                        local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        ui.HealthFill.Size = UDim2.new(1, 0, hpRatio, 0)
                        ui.HealthFill.BackgroundColor3 = Color3.fromRGB(255 * (1 - hpRatio), 255 * hpRatio, 65)
                        ui.HPText.Text = tostring(math.floor(hpRatio * 100)) .. "%"
                    else
                        ui.HealthBG.Visible = false
                    end

                    if Config.ESPNameDist then
                        ui.NameLbl.Visible = true
                        ui.NameLbl.TextColor3 = activeColor
                        ui.NameLbl.Text = string.format("%s [%d ม.]", plr.DisplayName or plr.Name, meters)
                    else
                        ui.NameLbl.Visible = false
                    end

                    if Config.ESPWeapon then
                        local heldTool = char:FindFirstChildOfClass("Tool")
                        if heldTool then
                            ui.WeaponLbl.Visible = true
                            ui.WeaponLbl.Text = "[" .. heldTool.Name .. "]"
                        else
                            ui.WeaponLbl.Visible = false
                        end
                    else
                        ui.WeaponLbl.Visible = false
                    end

                    local headPart = char:FindFirstChild("Head")
                    if Config.ESPHeadDot and headPart then
                        local headPos, headOnScreen = Camera:WorldToViewportPoint(headPart.Position)
                        if headOnScreen then
                            local dotSize = math.clamp(boxW * 0.22, 5, 16)
                            ui.HeadDot.Visible = true
                            ui.HeadDot.BackgroundColor3 = activeColor
                            ui.HeadDot.Size = UDim2.new(0, dotSize, 0, dotSize)
                            ui.HeadDot.Position = UDim2.new(0, headPos.X, 0, headPos.Y)
                        else
                            ui.HeadDot.Visible = false
                        end
                    else
                        ui.HeadDot.Visible = false
                    end

                    if Config.ESPTracer then
                        local startY = (Config.ESPTracerOrigin == "กลางจอ") and (vpSize.Y / 2) or (vpSize.Y - 12)
                        local startPt = Vector2.new(vpSize.X / 2, startY)
                        local endPt = Vector2.new(screenPos.X, screenPos.Y + boxH / 2)
                        local diff = endPt - startPt
                        local dist = diff.Magnitude
                        local center = (startPt + endPt) / 2
                        local angle = math.deg(math.atan2(diff.Y, diff.X))

                        ui.Tracer.Visible = true
                        ui.Tracer.BackgroundColor3 = activeColor
                        ui.Tracer.Position = UDim2.new(0, center.X, 0, center.Y)
                        ui.Tracer.Size = UDim2.new(0, dist, 0, thickness)
                        ui.Tracer.Rotation = angle
                    else
                        ui.Tracer.Visible = false
                    end
                else
                    ui.Holder.Visible = false
                end
            else
                ui.Holder.Visible = false
            end
        end
    end
end)

-- Highlight & Gun Mod Periodic Scanner (Chams, NPCs/Monsters, Dropped Items & Weapon Mods)
local function UpdateHighlight(targetModel, color, enabled)
    if not targetModel then return end
    local hl = targetModel:FindFirstChild("ProScriptHL")
    if enabled then
        if not hl then
            hl = Instance.new("Highlight")
            hl.Name = "ProScriptHL"
            hl.FillTransparency = 0.62
            hl.OutlineTransparency = 0.08
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = targetModel
        end
        hl.FillColor = color
        hl.OutlineColor = color
        hl.Enabled = true
    else
        if hl then
            hl.Enabled = false
        end
    end
end

local function ApplyToolMods(tool)
    if not tool then return end
    if Config.NeonWeapon then
        local activeCol = GetActiveESPColor(nil)
        for _, part in ipairs(tool:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Material = Enum.Material.Neon
                part.Color = activeCol
            end
        end
    end

    for _, valObj in ipairs(tool:GetDescendants()) do
        if valObj:IsA("NumberValue") or valObj:IsA("IntValue") then
            local nameLower = string.lower(valObj.Name)
            if Config.NoRecoil and (string.find(nameLower, "recoil") or string.find(nameLower, "kick") or string.find(nameLower, "shake")) then
                valObj.Value = 0
            elseif Config.NoSpread and (string.find(nameLower, "spread") or string.find(nameLower, "accuracy") or string.find(nameLower, "cone")) then
                valObj.Value = 0
            elseif Config.NoCooldown and (string.find(nameLower, "cooldown") or string.find(nameLower, "firerate") or string.find(nameLower, "delay")) then
                valObj.Value = 0.02
            elseif Config.FastReload and string.find(nameLower, "reload") then
                valObj.Value = 0.05
            elseif Config.InfiniteAmmo and (string.find(nameLower, "ammo") or string.find(nameLower, "clip") or string.find(nameLower, "mag")) then
                valObj.Value = 999
            end
        elseif valObj:IsA("BoolValue") then
            local nameLower = string.lower(valObj.Name)
            if Config.AutoFire and (string.find(nameLower, "auto") or string.find(nameLower, "automatic")) then
                valObj.Value = true
            end
        end
    end
end

-- Auto-Fire Rapid Trigger Loop
task.spawn(function()
    while ScreenGui.Parent do
        if Config.AutoFire and isFiringHeld and not isWindowOpen then
            local char = LocalPlayer.Character
            local tool = char and char:FindFirstChildOfClass("Tool")
            if tool then
                pcall(function()
                    tool:Activate()
                end)
            end
        end
        task.wait(0.06)
    end
end)

-- Universal Periodic Scanner for Chams, NPCs/Zombies & Dropped Loot
task.spawn(function()
    while ScreenGui.Parent do
        local myChar = LocalPlayer.Character
        local myHrp = GetCharacterRoot(myChar)

        if myChar then
            local equippedTool = myChar:FindFirstChildOfClass("Tool")
            if equippedTool then
                pcall(ApplyToolMods, equippedTool)
            end
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local isTeammate = (Config.ESPTeamCheck and plr.Team ~= nil and plr.Team == LocalPlayer.Team)
                local showPlr = Config.ESPMaster and Config.ESPChams and not isTeammate
                UpdateHighlight(plr.Character, GetActiveESPColor(plr), showPlr)
            end
        end

        if myHrp then
            for _, obj in ipairs(Workspace:GetChildren()) do
                if obj:IsA("Model") and obj ~= myChar and not Players:GetPlayerFromCharacter(obj) then
                    local hum = obj:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        UpdateHighlight(obj, Color3.fromRGB(255, 75, 75), Config.ESPMaster and Config.ESPZombies)
                    elseif obj:FindFirstChild("Handle") or string.find(string.lower(obj.Name), "drop") or string.find(string.lower(obj.Name), "item") or string.find(string.lower(obj.Name), "chest") then
                        UpdateHighlight(obj, Color3.fromRGB(255, 215, 0), Config.ESPMaster and Config.ESPItems)
                    end
                elseif obj:IsA("Tool") then
                    UpdateHighlight(obj, Color3.fromRGB(255, 215, 0), Config.ESPMaster and Config.ESPItems)
                end
            end
        end

        task.wait(0.45)
    end
end)
