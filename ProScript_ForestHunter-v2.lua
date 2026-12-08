-- =====================================================================
-- เรื่องโปร Hub | ProScript v14 · PlaceId 88776416366388 (PC & Mobile 100% · Hold-Knife Kill Aura + Continuous Chop)
-- ช่องนี้เรื่องโปร | ดิสคอร์ด: https://discord.gg/vUx3GPDEQ6
-- ฟีเจอร์ครบ: ESP (ผู้เล่น/ผี/สัตว์ร้าย/โจร/ของตก) + Kill Aura เดินมีดาเมจ + วิ่งไว + บิน + ฟาร์ม
-- ไวยากรณ์ Lua 5.1 บริสุทธิ์ 100% พร้อมแปลงโค้ด (Obfuscator Safe)
-- =====================================================================

if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local ProximityPromptService = game:GetService("ProximityPromptService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

-- Pure Lua 5.1 Helpers (Obfuscator Safe)
local _unpack = unpack or (table and table["unpack"])
local function _pack(...)
    return { n = select("#", ...), ... }
end

-- Resolve External/Topmost GUI Container (gethui -> CoreGui -> PlayerGui)
local function GetExternalGuiParent()
    local successHui, hui = pcall(function()
        if type(gethui) == "function" then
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

-- Remove previous UI, Highlights, and Blur instances across all containers
local function CleanupExistingUI()
    pcall(function()
        local env = (getgenv and getgenv()) or _G
        if env.PROSCRIPT_FH_UNLOAD then
            env.PROSCRIPT_FH_UNLOAD()
        end
    end)

    local containers = { PlayerGui }
    pcall(function()
        if type(gethui) == "function" and gethui() then
            table.insert(containers, gethui())
        end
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
local DISCORD_URL = "https://discord.gg/vUx3GPDEQ6"

-- Track connections for clean unload
local ActiveConns = {}
local function TrackConn(c)
    ActiveConns[#ActiveConns + 1] = c
    return c
end

-- Runtime Configuration State
local Config = {
    -- Kill Aura & Combat (PC & Mobile 100% — Hold Knife & Walk Near for Instant Damage)
    KillAura = false,
    KillAuraRange = 42,
    ShowAuraRing = true,
    KillAuraNoSlow = true,
    KillAuraGhosts = true,
    KillAuraBeasts = true,
    KillAuraBandits = true,
    KillAuraAnimals = true,
    KillAuraPlayers = false,
    KillAuraOrbit = false,
    AutoAkomSkill = false,
    AutoBlock = false,
    CameraLock = false,
    CamFOVShow = false,
    CamFOVRadius = 130,
    CamHitPart = "ศีรษะ",
    GunMods = false,

    -- Universal ESP & Customization
    ESPMaster = false,
    ESPPlayers = true,
    ESPTeamCheck = false,
    ESPUseTeamColor = false,
    ESPRainbow = false,
    ESPColor = Color3.fromRGB(62, 235, 130),
    ESPBox = true,
    ESPBoxStyle = "กรอบเต็ม",
    ESPBoxFill = false,
    ESPThickness = 2,
    ESPTracer = false,
    ESPTracerOrigin = "ล่างจอ",
    ESPNameDist = true,
    ESPWeapon = true,
    ESPHealth = true,
    ESPHeadDot = false,
    ESPChams = true,
    ESPGhosts = true,
    ESPBeasts = true,
    ESPBandits = true,
    ESPAnimals = false,
    ESPItems = true,
    ESPTreesStones = false,
    ESPMaxDist = 1500,

    -- Farm & Survival (Continuous Auto Chop & Mine)
    AutoChopWood = false,
    AutoMineStone = false,
    FarmRange = 28,
    AutoCollect = false,
    AutoDig = false,
    AutoRoast = false,
    InstantInteract = false,
    AutoStatUpgrade = false,
    AutoHeal = false,
    AutoHealPct = 65,
    AutoRevive = false,
    FullbrightNoFog = false,

    -- Movement
    SpeedBoost = false,
    WalkSpeed = 45,
    HighJump = false,
    JumpPower = 85,
    InfiniteJump = false,
    FlyMode = false,
    FlySpeed = 60,
    Noclip = false,
    ClickTP = false,

    -- Settings & UI
    AntiBan = true,
    AntiAFK = true,
    FPSBoost = false,
    Disable3D = false,
    UIBlur = false,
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

-- External Topmost ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ProScriptHub"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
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

-- Universal Smooth Dragging Utility for PC and Mobile (Single-fire debounce prevents mobile double-toggle)
local function MakeDraggable(handle, targetFrame, onTapCallback)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    local movedDistance = 0
    local lastTapTime = 0

    TrackConn(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = input
            dragStart = input.Position
            startPos = targetFrame.Position
            movedDistance = 0

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    if dragging then
                        dragging = false
                        dragInput = nil
                        if onTapCallback and movedDistance < 22 then
                            local now = os.clock()
                            if now - lastTapTime >= 0.22 then
                                lastTapTime = now
                                onTapCallback()
                            end
                        end
                    end
                end
            end)
        end
    end))

    TrackConn(handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if not dragging then
                dragInput = input
            end
        end
    end))

    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            movedDistance = delta.Magnitude
            if movedDistance >= 6 then
                targetFrame.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end
    end))
end

-- Cross-Platform PC Click + Mobile Touch Tap (Uses GuiButton.Activated + 0.2s debounce so mobile never double-taps!)
local function BindTap(btn, callback)
    if not (btn and callback) then return end
    local lastFire = 0
    TrackConn(btn.Activated:Connect(function()
        local now = os.clock()
        if now - lastFire < 0.20 then return end
        lastFire = now
        callback()
    end))
end

-- PC & Mobile Safe ProximityPrompt Trigger
local function TriggerPromptSafe(prompt)
    if not (prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled) then return end
    pcall(function()
        prompt.HoldDuration = 0
        if type(fireproximityprompt) == "function" then
            fireproximityprompt(prompt)
        else
            prompt:InputHoldBegin()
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

local OpenLogo, OpenStatusDot
do
    local OpenCorner = Instance.new("UICorner")
    OpenCorner.CornerRadius = UDim.new(1, 0)
    OpenCorner.Parent = OpenButton

    local OpenStroke = Instance.new("UIStroke")
    OpenStroke.Color = Theme.AccentLight
    OpenStroke.Thickness = 2.2
    OpenStroke.Transparency = 0.08
    OpenStroke.Parent = OpenButton

    OpenLogo = Instance.new("ImageLabel")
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

    OpenStatusDot = Instance.new("Frame")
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
end

-- Main Window Frame
local DefaultW, DefaultH = 735, 455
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

TrackConn(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    BaseScale = GetResponsiveBaseScale()
    if MainFrame.Visible then
        MainScale.Scale = BaseScale
    end
end))

do
    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 14)
    MainCorner.Parent = MainFrame

    local MainStroke = Instance.new("UIStroke")
    MainStroke.Color = Theme.Stroke
    MainStroke.Thickness = 1.8
    MainStroke.Transparency = 0.15
    MainStroke.Parent = MainFrame
end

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

-- Top Header Bar + Body + Sidebar
local BodyFrame = Instance.new("Frame")
BodyFrame.Name = "BodyFrame"
BodyFrame.Parent = MainFrame
BodyFrame.BackgroundTransparency = 1
BodyFrame.Position = UDim2.new(0, 0, 0, 56)
BodyFrame.Size = UDim2.new(1, 0, 1, -56)

local ResizeHandle = Instance.new("TextButton")
ResizeHandle.Name = "ResizeHandle"
ResizeHandle.Parent = MainFrame
ResizeHandle.BackgroundTransparency = 1
ResizeHandle.Position = UDim2.new(1, -24, 1, -24)
ResizeHandle.Size = UDim2.new(0, 24, 0, 24)
ResizeHandle.AutoButtonColor = false
ResizeHandle.Text = ""
ResizeHandle.ZIndex = 115

local savedSize = UDim2.new(0, DefaultW, 0, DefaultH)

do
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

    task.spawn(function()
        pcall(function()
            local getAsset = getcustomasset or getsynasset
            if type(getAsset) == "function" and type(writefile) == "function" and type(isfile) == "function" then
                local fileName = "ProScript_Logo_V3.png"
                if not isfile(fileName) then
                    local req = (syn and syn.request) or http_request or request
                    local imgData
                    if type(req) == "function" then
                        local r = req({ Url = LogoUrl, Method = "GET" })
                        if r and r.Body then imgData = r.Body end
                    else
                        imgData = game:HttpGet(LogoUrl)
                    end
                    if imgData and #imgData > 100 then writefile(fileName, imgData) end
                end
                if isfile(fileName) then
                    local customId = getAsset(fileName)
                    if customId then
                        OpenLogo.Image = customId
                        HeaderLogo.Image = customId
                    end
                end
            end
        end)
    end)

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
    CreditButton.Text = "ช่องนี้เรื่องโปร | ดิสคอร์ด: " .. DISCORD_URL
    CreditButton.TextColor3 = Theme.AccentLight
    CreditButton.TextXAlignment = Enum.TextXAlignment.Left
    RegisterText(CreditButton, Typography.SubTitleSize)

    BindTap(CreditButton, function()
        pcall(function()
            local clip = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard)
            if clip then
                clip(DISCORD_URL)
                CreditButton.Text = "คัดลอกลิงก์ดิสคอร์ดเรียบร้อยแล้ว!"
                task.wait(1.5)
                if CreditButton.Parent then
                    CreditButton.Text = "ช่องนี้เรื่องโปร | ดิสคอร์ด: " .. DISCORD_URL
                end
            end
        end)
    end)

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
    MinBarH.Parent = MinimizeButton
    MinBarH.AnchorPoint = Vector2.new(0.5, 0.5)
    MinBarH.BackgroundColor3 = Theme.TextPrimary
    MinBarH.BorderSizePixel = 0
    MinBarH.Position = UDim2.new(0.5, 0, 0.5, 0)
    MinBarH.Size = UDim2.new(0, 14, 0, 2.5)

    local MinBarV = Instance.new("Frame")
    MinBarV.Parent = MinimizeButton
    MinBarV.AnchorPoint = Vector2.new(0.5, 0.5)
    MinBarV.BackgroundColor3 = Theme.TextPrimary
    MinBarV.BorderSizePixel = 0
    MinBarV.Position = UDim2.new(0.5, 0, 0.5, 0)
    MinBarV.Size = UDim2.new(0, 2.5, 0, 0)
    MinBarV.Visible = false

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
    XLine1.Parent = CloseButton
    XLine1.AnchorPoint = Vector2.new(0.5, 0.5)
    XLine1.BackgroundColor3 = Theme.DangerIcon
    XLine1.BorderSizePixel = 0
    XLine1.Position = UDim2.new(0.5, 0, 0.5, 0)
    XLine1.Size = UDim2.new(0, 16, 0, 2.5)
    XLine1.Rotation = 45

    local XLine2 = Instance.new("Frame")
    XLine2.Parent = CloseButton
    XLine2.AnchorPoint = Vector2.new(0.5, 0.5)
    XLine2.BackgroundColor3 = Theme.DangerIcon
    XLine2.BorderSizePixel = 0
    XLine2.Position = UDim2.new(0.5, 0, 0.5, 0)
    XLine2.Size = UDim2.new(0, 16, 0, 2.5)
    XLine2.Rotation = -45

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

    BindTap(MinimizeButton, function()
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

    BindTap(CloseButton, function()
        Tween(CloseButton, FastInfo, {BackgroundColor3 = Theme.DangerHover})
        task.delay(0.15, function()
            Tween(CloseButton, FastInfo, {BackgroundColor3 = Theme.DangerBg})
        end)
        SetWindowVisible(false)
    end)
end

-- Sidebar Navigation
local SidebarScroll = Instance.new("ScrollingFrame")
do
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
end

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

    BindTap(TabButton, function()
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
    BindTap(SwitchBtn, function()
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

    TrackConn(SliderBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isSliding = true
            parentScroll.ScrollingEnabled = false
            UpdateFromInput(input)
        end
    end))

    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if isSliding then
                isSliding = false
                parentScroll.ScrollingEnabled = true
            end
        end
    end))

    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if isSliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            UpdateFromInput(input)
        end
    end))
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

    BindTap(BtnA, function()
        Tween(BtnA, FastInfo, {BackgroundColor3 = Theme.AccentDark, TextColor3 = Theme.Background})
        Tween(BtnB, FastInfo, {BackgroundColor3 = Theme.Sidebar, TextColor3 = Theme.TextSecondary})
        if callback then callback(optionA) end
    end)

    BindTap(BtnB, function()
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

        BindTap(SwatchBtn, function()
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

    BindTap(ActBtn, function()
        Tween(ActBtn, FastInfo, {BackgroundColor3 = Theme.AccentLight})
        task.delay(0.14, function()
            if ActBtn.Parent then
                Tween(ActBtn, FastInfo, {BackgroundColor3 = Theme.AccentDark})
            end
        end)
        if callback then callback(ActBtn) end
    end)
end

-- On-Screen Camlock FOV Circle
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
CamFOVStroke.Color = Theme.AccentLight
CamFOVStroke.Thickness = 1.5
CamFOVStroke.Transparency = 0.2
CamFOVStroke.Parent = CamFOVCircle

-- ==========================================
-- MAP REMOTE & ENTITY HELPERS (PlaceId: 88776416366388)
-- ==========================================
local SystemsFolder = ReplicatedStorage:FindFirstChild("Systems")
local CombatRemotes = SystemsFolder and SystemsFolder:FindFirstChild("Combat") and SystemsFolder.Combat:FindFirstChild("Remotes")
local ItemsFolder = SystemsFolder and SystemsFolder:FindFirstChild("Items")
local PlayerRemotes = SystemsFolder and SystemsFolder:FindFirstChild("Player") and SystemsFolder.Player:FindFirstChild("Remotes")
local CharFolder = SystemsFolder and SystemsFolder:FindFirstChild("Character")
local ShopFolder = SystemsFolder and SystemsFolder:FindFirstChild("Shop")
local CraftRemotes = SystemsFolder and SystemsFolder:FindFirstChild("Crafting") and SystemsFolder.Crafting:FindFirstChild("Remotes")
local SkillsFolder = SystemsFolder and SystemsFolder:FindFirstChild("Skills")

local function GetRemoteByPath(parentFolder, name)
    if parentFolder and parentFolder:FindFirstChild(name) then
        return parentFolder:FindFirstChild(name)
    end
    return ReplicatedStorage:FindFirstChild(name, true)
end

local function FireGameRemote(parentFolder, name, ...)
    local r = GetRemoteByPath(parentFolder, name)
    if not r then return false end
    local ok = pcall(function(...)
        if r:IsA("RemoteEvent") then
            r:FireServer(...)
        elseif r:IsA("RemoteFunction") then
            r:InvokeServer(...)
        end
    end, ...)
    return ok
end

local function GetCharacterRoot(character)
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart")
        or character.PrimaryPart
        or character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("Torso")
        or character:FindFirstChildWhichIsA("BasePart")
end

local function GetModelPosition(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local root = GetCharacterRoot(inst)
        if root then return root.Position end
        local ok, cf = pcall(function() return inst:GetPivot() end)
        if ok then return cf.Position end
    end
    return nil
end

local function GetTargetPart(character, optionText)
    if not character then return nil end
    if optionText == "ศีรษะ" then
        return character:FindFirstChild("Head") or GetCharacterRoot(character)
    else
        return GetCharacterRoot(character)
    end
end

local function IsNonWeaponTool(nameLower)
    return string.find(nameLower, "bandage", 1, true)
        or string.find(nameLower, "lantern", 1, true)
        or string.find(nameLower, "meat", 1, true)
        or string.find(nameLower, "food", 1, true)
        or string.find(nameLower, "compass", 1, true)
end

local function EquipToolByKeywords(keywords)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (char and hum) then return nil end

    local held = char:FindFirstChildOfClass("Tool")
    if held then
        local nl = string.lower(held.Name)
        for _, kw in ipairs(keywords) do
            if string.find(nl, kw, 1, true) then
                return held
            end
        end
    end

    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        for _, kw in ipairs(keywords) do
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") and string.find(string.lower(t.Name), kw, 1, true) then
                    pcall(function() hum:EquipTool(t) end)
                    return t
                end
            end
        end
        if held and not IsNonWeaponTool(string.lower(held.Name)) then
            return held
        end
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and not IsNonWeaponTool(string.lower(t.Name)) then
                pcall(function() hum:EquipTool(t) end)
                return t
            end
        end
    end
    return held
end

local function EquipMeleeWeapon()
    return EquipToolByKeywords({ "machete", "sword", "axe", "knife", "spear", "duo" })
end

local function FindWeaponToolAndHandle(myChar)
    if myChar then
        local held = myChar:FindFirstChildOfClass("Tool")
        if held and not IsNonWeaponTool(string.lower(held.Name)) then
            local h = held:FindFirstChild("Handle") or held:FindFirstChildWhichIsA("BasePart")
            return held, h
        end
    end
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        local machete = bp:FindFirstChild("Machete")
        if machete and machete:IsA("Tool") then
            local h = machete:FindFirstChild("Handle") or machete:FindFirstChildWhichIsA("BasePart")
            return machete, h
        end
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and not IsNonWeaponTool(string.lower(t.Name)) then
                local h = t:FindFirstChild("Handle") or t:FindFirstChildWhichIsA("BasePart")
                return t, h
            end
        end
    end
    return nil, nil
end

local function GatherKillAuraTargets(maxRange)
    local myChar = LocalPlayer.Character
    local myRoot = GetCharacterRoot(myChar)
    if not myRoot then return {} end

    local targets = {}
    local seen = {}

    local function ScanFolder(folderName, enabledFlag, category)
        if not enabledFlag then return end
        local folder = Workspace:FindFirstChild(folderName)
        if not folder then return end
        for _, mob in ipairs(folder:GetChildren()) do
            if mob:IsA("Model") and mob ~= myChar and not seen[mob] then
                local hum = mob:FindFirstChildOfClass("Humanoid")
                local root = GetCharacterRoot(mob)
                local hp = mob:GetAttribute("Health")
                local isAlive = (hum and hum.Health > 0) or (type(hp) == "number" and hp > 0) or (not hum and hp == nil)
                if root and isAlive then
                    local d = (root.Position - myRoot.Position).Magnitude
                    if d <= maxRange then
                        seen[mob] = true
                        targets[#targets + 1] = {
                            Model = mob,
                            Root = root,
                            Humanoid = hum,
                            Dist = d,
                            Category = category
                        }
                    end
                end
            end
        end
    end

    ScanFolder("Ghosts", Config.KillAuraGhosts, "Ghost")
    ScanFolder("Beasts", Config.KillAuraBeasts, "Beast")
    ScanFolder("Bandits", Config.KillAuraBandits, "Bandit")
    ScanFolder("Animals", Config.KillAuraAnimals, "Animal")

    if Config.KillAuraAnimals or Config.KillAuraBeasts then
        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj:IsA("Model") and obj ~= myChar and not seen[obj] and not Players:GetPlayerFromCharacter(obj) then
                local nl = string.lower(obj.Name)
                if not string.find(nl, "merchant", 1, true) and not string.find(nl, "monkoutfit", 1, true) then
                    local hum = obj:FindFirstChildOfClass("Humanoid")
                    local root = GetCharacterRoot(obj)
                    if hum and hum.Health > 0 and root then
                        local d = (root.Position - myRoot.Position).Magnitude
                        if d <= maxRange then
                            seen[obj] = true
                            targets[#targets + 1] = {
                                Model = obj,
                                Root = root,
                                Humanoid = hum,
                                Dist = d,
                                Category = "Mob"
                            }
                        end
                    end
                end
            end
        end
    end

    if Config.KillAuraPlayers then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and not seen[plr.Character] then
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                local root = GetCharacterRoot(plr.Character)
                if root and hum and hum.Health > 0 then
                    local d = (root.Position - myRoot.Position).Magnitude
                    if d <= maxRange then
                        seen[plr.Character] = true
                        targets[#targets + 1] = {
                            Model = plr.Character,
                            Root = root,
                            Humanoid = hum,
                            Dist = d,
                            Category = "Player"
                        }
                    end
                end
            end
        end
    end

    table.sort(targets, function(a, b)
        return a.Dist < b.Dist
    end)
    return targets
end

-- Build All 5 Category Tabs
local TabCombat = CreateCategoryTab("ต่อสู้ (Combat)", 1, "Kill Aura (เดินใกล้มีดาเมจ)", "สกิลอาคม & ล็อคเป้า")
local TabEsp    = CreateCategoryTab("มองทะลุ (ESP)", 2, "ESP ผู้เล่น & กรอบ / เส้น", "ESP ผี / สัตว์ร้าย / โจร / ของ")
local TabFarm   = CreateCategoryTab("ฟาร์ม & เอาตัวรอด", 3, "เก็บของ & ขุดสมบัติ & ย่างเนื้อ", "ออโต้ฮีล & ตะเกียง & สเตตัส")
local TabMove   = CreateCategoryTab("เคลื่อนไหว & วาร์ป", 4, "วิ่งไว / บิน / เดินทะลุ", "วาร์ปสถานที่สำคัญ & ผู้เล่น")
local TabSetting= CreateCategoryTab("ตั้งค่าเมนู", 5, "ปรับแต่ง UI & ประสิทธิภาพ", "เครดิต & จัดการหน้าต่าง")

-- ==========================================
-- TAB 1: ต่อสู้ (KILL AURA & COMBAT)
-- ==========================================
CreateToggle(TabCombat.Left, "เปิด Kill Aura (PC & มือถือ · ถือเฉยๆ ก็มีดาเมจ)", "เดินเข้าใกล้สัตว์หรือศัตรูในวง ดาเมจเข้าทันทีโดยไม่ต้องกดตีเอง", Config.KillAura, function(state)
    Config.KillAura = state
end)
CreateSlider(TabCombat.Left, "ระยะวง Kill Aura (หน่วย)", 10, 120, Config.KillAuraRange, function(val)
    Config.KillAuraRange = val
end)
CreateToggle(TabCombat.Left, "วิ่งไล่สัตว์ได้เต็มสปีด (ไม่ชะงักตอนตี)", "ล็อกความเร็ววิ่งและตัดแอนิเมชันหน่วงออก ทำให้วิ่งตามสัตว์ทัน 100%", Config.KillAuraNoSlow, function(state)
    Config.KillAuraNoSlow = state
end)
CreateToggle(TabCombat.Left, "แสดงวงกลมระยะ Kill Aura บนพื้น", "แสดงขอบเขตวงกลมรอบตัวบนพื้นเพื่อให้เห็นระยะโจมตีชัดเจน", Config.ShowAuraRing, function(state)
    Config.ShowAuraRing = state
end)
CreateToggle(TabCombat.Left, "โจมตีผี & สิ่งลี้ลับ (Ghosts)", "เปิดให้ Kill Aura โจมตีผีเปรตและวิญญาณในป่า", Config.KillAuraGhosts, function(state)
    Config.KillAuraGhosts = state
end)
CreateToggle(TabCombat.Left, "โจมตีสัตว์ร้าย / เสือสมิง (Beasts)", "เปิดให้ Kill Aura โจมตีสัตว์ร้ายและเสือสมิงอัตโนมัติ", Config.KillAuraBeasts, function(state)
    Config.KillAuraBeasts = state
end)
CreateToggle(TabCombat.Left, "โจมตีโจรป่า (Bandits)", "เปิดให้ Kill Aura โจมตีโจรป่าในแมพอัตโนมัติ", Config.KillAuraBandits, function(state)
    Config.KillAuraBandits = state
end)
CreateToggle(TabCombat.Left, "ล่าสัตว์ทั่วไป (Animals)", "เปิดให้ Kill Aura ล่าสัตว์ทั่วไปอัตโนมัติ", Config.KillAuraAnimals, function(state)
    Config.KillAuraAnimals = state
end)
CreateToggle(TabCombat.Left, "โจมตีผู้เล่นอื่น (PvP Players)", "เปิดให้ Kill Aura โจมตีผู้เล่นอื่นในระยะ", Config.KillAuraPlayers, function(state)
    Config.KillAuraPlayers = state
end)
CreateToggle(TabCombat.Left, "วาร์ปวนด้านหลังเป้าหมาย (Orbit)", "วาร์ปเกาะด้านหลังเป้าหมายในระยะเพื่อฟันโดน 100%", Config.KillAuraOrbit, function(state)
    Config.KillAuraOrbit = state
end)

CreateToggle(TabCombat.Right, "สแปมสกิลอาคม & ดาบอัตโนมัติ", "ปล่อยสกิลอาคม (AkomSkill) และสกิลดาบใส่ศัตรูใกล้ตัว", Config.AutoAkomSkill, function(state)
    Config.AutoAkomSkill = state
end)
CreateToggle(TabCombat.Right, "ออโต้บล็อก / ปัดป้อง (Auto Block)", "ตั้งการ์ดปัดป้องการโจมตีอัตโนมัติ", Config.AutoBlock, function(state)
    Config.AutoBlock = state
end)
CreateToggle(TabCombat.Right, "เปิดล็อคเป้ากล้อง (Camlock)", "หันกล้องติดตามเป้าหมายในวงกลมอัตโนมัติ", Config.CameraLock, function(state)
    Config.CameraLock = state
end)
CreateToggle(TabCombat.Right, "แสดงวงกลมล็อคกล้อง", "แสดงวงกลมระยะล็อคเป้ากล้องบนหน้าจอ", Config.CamFOVShow, function(state)
    Config.CamFOVShow = state
    CamFOVCircle.Visible = state
end)
CreateSlider(TabCombat.Right, "รัศมีล็อคกล้อง", 20, 500, Config.CamFOVRadius, function(val)
    Config.CamFOVRadius = val
    CamFOVCircle.Size = UDim2.new(0, val * 2, 0, val * 2)
end)
CreateSelector(TabCombat.Right, "จุดที่ล็อคกล้อง", "ศีรษะ", "ลำตัว", function(opt)
    Config.CamHitPart = opt
end)
CreateToggle(TabCombat.Right, "ปรับแต่งปืน (ลดดีด & รีโหลดไว)", "ลดแรงดีดปืนลูกซอง Double Barrel และรีโหลดไวขึ้น", Config.GunMods, function(state)
    Config.GunMods = state
end)

-- ==========================================
-- TAB 2: มองทะลุ (UNIVERSAL ESP)
-- ==========================================
CreateToggle(TabEsp.Left, "เปิด/ปิด มองทะลุทั้งหมด (ESP)", "สวิตช์หลักสำหรับทำงานระบบ ESP ทั้งหมด", Config.ESPMaster, function(state)
    Config.ESPMaster = state
end)
CreateToggle(TabEsp.Left, "มองทะลุผู้เล่น (Player ESP)", "แสดงกรอบ ชื่อ ระยะ และหลอดเลือดผู้เล่นอื่น", Config.ESPPlayers, function(state)
    Config.ESPPlayers = state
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
CreateToggle(TabEsp.Left, "เส้นชี้ตำแหน่ง (Tracer)", "ลากเส้นชี้ตำแหน่งจากหน้าจอไปยังผู้เล่น", Config.ESPTracer, function(state)
    Config.ESPTracer = state
end)
CreateSelector(TabEsp.Left, "จุดเริ่มต้นเส้น Tracer", "ล่างจอ", "กลางจอ", function(opt)
    Config.ESPTracerOrigin = opt
end)
CreateToggle(TabEsp.Left, "แสดงชื่อและระยะห่าง (เมตร)", "แสดงชื่อผู้เล่นและระยะห่างเหนือศีรษะ", Config.ESPNameDist, function(state)
    Config.ESPNameDist = state
end)
CreateToggle(TabEsp.Left, "แสดงอาวุธที่ถืออยู่", "แสดงชื่ออาวุธหรือไอเทมในมือของเป้าหมาย", Config.ESPWeapon, function(state)
    Config.ESPWeapon = state
end)
CreateToggle(TabEsp.Left, "แสดงหลอดเลือดและตัวเลข", "แสดงแถบพลังชีวิตและเปอร์เซ็นต์เลือดข้างกรอบ", Config.ESPHealth, function(state)
    Config.ESPHealth = state
end)
CreateToggle(TabEsp.Left, "จุดเล็งศีรษะ (Head Dot)", "แสดงจุดวงกลมตำแหน่งศีรษะของเป้าหมาย", Config.ESPHeadDot, function(state)
    Config.ESPHeadDot = state
end)
CreateToggle(TabEsp.Left, "ไฮไลท์ผู้เล่นทะลุกำแพง (Chams)", "เรืองแสงตัวละครผู้เล่นทะลุกำแพงและต้นไม้", Config.ESPChams, function(state)
    Config.ESPChams = state
end)

CreateColorPalette(TabEsp.Right, "เลือกสี ESP ผู้เล่น", ESPColorPresets, function(selectedColor)
    Config.ESPColor = selectedColor
    CamFOVStroke.Color = selectedColor
end)
CreateToggle(TabEsp.Right, "โหมดสีรุ้ง (Rainbow ESP)", "ไล่เฉดสี RGB อัตโนมัติทั้งกรอบ เส้น และไฮไลท์", Config.ESPRainbow, function(state)
    Config.ESPRainbow = state
end)
CreateSlider(TabEsp.Right, "ความหนากรอบและเส้น", 1, 5, Config.ESPThickness, function(val)
    Config.ESPThickness = val
end)
CreateToggle(TabEsp.Right, "มองทะลุผี & สิ่งลี้ลับ (Ghosts ESP)", "ไฮไลท์สีม่วง + ป้ายชื่อและระยะของผีทั้งหมดในป่า", Config.ESPGhosts, function(state)
    Config.ESPGhosts = state
end)
CreateToggle(TabEsp.Right, "มองทะลุสัตว์ร้าย / เสือสมิง (Beasts)", "ไฮไลท์สีแดง + ป้ายชื่อและระยะของสัตว์ร้ายและเสือสมิง", Config.ESPBeasts, function(state)
    Config.ESPBeasts = state
end)
CreateToggle(TabEsp.Right, "มองทะลุโจรป่า (Bandits ESP)", "ไฮไลท์สีส้ม + ป้ายชื่อและระยะของโจรป่า", Config.ESPBandits, function(state)
    Config.ESPBandits = state
end)
CreateToggle(TabEsp.Right, "มองทะลุสัตว์ป่า (Animals ESP)", "ไฮไลท์สีเขียวอ่อน + ป้ายชื่อสัตว์ป่า", Config.ESPAnimals, function(state)
    Config.ESPAnimals = state
end)
CreateToggle(TabEsp.Right, "มองของตก / เนื้อ / จุดขุด / พ่อค้า", "ไฮไลท์สีทอง + ป้ายชื่อจุดขุดสมบัติ เนื้อดรอป และพ่อค้า", Config.ESPItems, function(state)
    Config.ESPItems = state
end)
CreateToggle(TabEsp.Right, "มองทะลุต้นไม้ตัดได้ & ก้อนหิน/แร่", "ไฮไลท์สีเขียวอ่อน/ฟ้า + ป้ายชื่อจุดตัดไม้และจุดขุดหิน", Config.ESPTreesStones, function(state)
    Config.ESPTreesStones = state
end)
CreateSlider(TabEsp.Right, "ระยะมองทะลุสูงสุด (เมตร)", 100, 3000, Config.ESPMaxDist, function(val)
    Config.ESPMaxDist = val
end)

-- ==========================================
-- TAB 3: ฟาร์ม & เอาตัวรอด (FARM & SURVIVAL)
-- ==========================================
CreateToggle(TabFarm.Left, "ออโต้ตัดไม้ต่อเนื่อง (Auto Chop Wood)", "เดินไปตรงจุดไม้แล้วฟันออโต้เรื่อยๆ จนกว่าไม้จะล้ม", Config.AutoChopWood, function(state)
    Config.AutoChopWood = state
end)
CreateToggle(TabFarm.Left, "ออโต้ขุดหิน & แร่ต่อเนื่อง (Auto Mine)", "เดินไปตรงก้อนหินแล้วขุดออโต้เรื่อยๆ จนกว่าหินจะแตก", Config.AutoMineStone, function(state)
    Config.AutoMineStone = state
end)
CreateToggle(TabFarm.Left, "ออโต้ขุดจุดสมบัติ (Auto Dig Sites)", "เดินเข้าใกล้จุดขุดสมบัติใน DigSites แล้วขุดให้อัตโนมัติ", Config.AutoDig, function(state)
    Config.AutoDig = state
end)
CreateSlider(TabFarm.Left, "ระยะเข้าใกล้ต้นไม้ / หิน (หน่วย)", 10, 80, Config.FarmRange, function(val)
    Config.FarmRange = val
end)
CreateToggle(TabFarm.Left, "ออโต้เก็บไม้ / หิน / เนื้อ / ของดรอป", "เก็บไม้ หิน เนื้อ และของดรอปรอบตัวอัตโนมัติ", Config.AutoCollect, function(state)
    Config.AutoCollect = state
end)
CreateToggle(TabFarm.Left, "ออโต้ย่างเนื้ออัตโนมัติ (Auto Roast)", "ย่างเนื้ออัตโนมัติเมื่ออยู่ใกล้จุดย่างเนื้อ (RoastSpots)", Config.AutoRoast, function(state)
    Config.AutoRoast = state
end)
CreateToggle(TabFarm.Left, "กดโต้ตอบทันที (Instant E)", "ไม่ต้องกดปุ่มค้างเวลาเก็บของ ขุด หรือเปิดหีบ", Config.InstantInteract, function(state)
    Config.InstantInteract = state
    if state then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") then
                pcall(function() obj.HoldDuration = 0 end)
            end
        end
    end
end)
CreateToggle(TabFarm.Left, "อัปเกรดสเตตัสอัตโนมัติ", "กดอัปเกรดสเตตัสตัวละครอัตโนมัติเมื่อมีแต้ม", Config.AutoStatUpgrade, function(state)
    Config.AutoStatUpgrade = state
end)
CreateButton(TabFarm.Left, "เก็บเนื้อและของดรอปทั้งหมดทันที", "เก็บทันที", function()
    local myRoot = GetCharacterRoot(LocalPlayer.Character)
    if not myRoot then return end
    local savedCF = myRoot.CFrame
    for _, folderName in ipairs({ "MeatDrops", "BanditDrops" }) do
        local f = Workspace:FindFirstChild(folderName)
        if f then
            for _, item in ipairs(f:GetChildren()) do
                local pos = GetModelPosition(item)
                if pos then
                    myRoot.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
                    task.wait(0.1)
                    for _, d in ipairs(item:GetDescendants()) do
                        if d:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
                            pcall(fireproximityprompt, d)
                        end
                    end
                end
            end
        end
    end
    myRoot.CFrame = savedCF
end)

CreateToggle(TabFarm.Right, "ออโต้พันแผล / ฮีลตัวเอง", "ใช้ผ้าพันแผล (BandageSelfHeal) อัตโนมัติเมื่อเลือดต่ำ", Config.AutoHeal, function(state)
    Config.AutoHeal = state
end)
CreateSlider(TabFarm.Right, "ระดับเลือดที่จะฮีลอัตโนมัติ (%)", 10, 95, Config.AutoHealPct, function(val)
    Config.AutoHealPct = val
end)
CreateToggle(TabFarm.Right, "ออโต้ชุบชีวิต (Auto Revive)", "ส่งคำสั่งชุบชีวิตอัตโนมัติเมื่อตัวละครล้ม", Config.AutoRevive, function(state)
    Config.AutoRevive = state
end)
CreateToggle(TabFarm.Right, "เปิดตะเกียง & มองเห็นในที่มืด", "เปิดตะเกียงอัตโนมัติ + เพิ่มแสงสว่างและลบหมอกในป่า", Config.FullbrightNoFog, function(state)
    Config.FullbrightNoFog = state
    if state then
        FireGameRemote(ShopFolder and ShopFolder:FindFirstChild("Items") and ShopFolder.Items:FindFirstChild("Lantern"), "UseRemote", true)
    else
        Lighting.FogEnd = 1000
        Lighting.Brightness = 2
        Lighting.GlobalShadows = true
    end
end)
CreateToggle(TabFarm.Right, "กันหลุดเกม (Anti-AFK)", "ป้องกันโดนเตะออกจากเซิร์ฟเวอร์เมื่อยืนนิ่ง", Config.AntiAFK, function(state)
    Config.AntiAFK = state
end)

-- ==========================================
-- TAB 4: เคลื่อนไหว & วาร์ป (MOVEMENT & TELEPORT)
-- ==========================================
CreateToggle(TabMove.Left, "วิ่งไวพิเศษ (Speed Boost)", "เพิ่มความเร็วการเดินและวิ่งของตัวละคร", Config.SpeedBoost, function(state)
    Config.SpeedBoost = state
    if not state then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
end)
CreateSlider(TabMove.Left, "ระดับความเร็ววิ่ง", 16, 200, Config.WalkSpeed, function(val)
    Config.WalkSpeed = val
end)
CreateToggle(TabMove.Left, "โหมดบินอิสระ (Fly PC & มือถือ)", "บินกลางอากาศตามทิศทางกล้องทั้งมือถือและคอม", Config.FlyMode, function(state)
    Config.FlyMode = state
end)
CreateSlider(TabMove.Left, "ความเร็วการบิน", 15, 200, Config.FlySpeed, function(val)
    Config.FlySpeed = val
end)
CreateToggle(TabMove.Left, "เดินทะลุกำแพง (Noclip)", "เดินทะลุสิ่งกีดขวาง ต้นไม้ และกำแพงได้ทั้งหมด", Config.Noclip, function(state)
    Config.Noclip = state
end)
CreateToggle(TabMove.Left, "กระโดดสูงพิเศษ", "ปรับความสูงในการกระโดดได้ตามต้องการ", Config.HighJump, function(state)
    Config.HighJump = state
    if not state then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = 50 end
    end
end)
CreateSlider(TabMove.Left, "ระดับความสูงกระโดด", 50, 250, Config.JumpPower, function(val)
    Config.JumpPower = val
end)
CreateToggle(TabMove.Left, "กระโดดไม่จำกัด (Inf Jump)", "กระโดดกลางอากาศได้ต่อเนื่องไม่จำกัดครั้ง", Config.InfiniteJump, function(state)
    Config.InfiniteJump = state
end)
CreateToggle(TabMove.Left, "แตะ/คลิกเพื่อวาร์ป (Click TP)", "คอม: กด Ctrl + คลิก | มือถือ: แตะจุดบนพื้น (ตอนปิดเมนู)", Config.ClickTP, function(state)
    Config.ClickTP = state
end)

local SavedWaypointCF = nil
local function TeleportToTargetObject(objName)
    local myRoot = GetCharacterRoot(LocalPlayer.Character)
    if not myRoot then return end
    local obj = Workspace:FindFirstChild(objName, true)
    local pos = GetModelPosition(obj)
    if not pos and obj then
        for _, d in ipairs(obj:GetDescendants()) do
            pos = GetModelPosition(d)
            if pos then break end
        end
    end
    if pos then
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
    end
end

CreateButton(TabMove.Right, "วาร์ปไปค่ายนักล่า (HunterCamp)", "วาร์ป", function()
    TeleportToTargetObject("HunterCamp")
end)
CreateButton(TabMove.Right, "วาร์ปไปหาพ่อค้าพเนจร (Merchant)", "วาร์ป", function()
    TeleportToTargetObject("WanderingMerchant")
end)
CreateButton(TabMove.Right, "วาร์ปไปโต๊ะคราฟของ (Crafting)", "วาร์ป", function()
    TeleportToTargetObject("CraftingStations")
end)
CreateButton(TabMove.Right, "วาร์ปไปจุดย่างเนื้อ (RoastSpots)", "วาร์ป", function()
    TeleportToTargetObject("RoastSpots")
end)
CreateButton(TabMove.Right, "วาร์ปไปจุดขุดสมบัติ (DigSites)", "วาร์ป", function()
    TeleportToTargetObject("DigSites")
end)
CreateButton(TabMove.Right, "วาร์ปไปจุดนอน / จุดเกิด (SleepSpot)", "วาร์ป", function()
    TeleportToTargetObject("SleepSpot")
end)
CreateButton(TabMove.Right, "บันทึกพิกัดจุดยืนปัจจุบัน", "เซฟพิกัด", function(btn)
    local myRoot = GetCharacterRoot(LocalPlayer.Character)
    if myRoot then
        SavedWaypointCF = myRoot.CFrame
        btn.Text = "บันทึกแล้ว!"
        task.wait(1.2)
        if btn.Parent then btn.Text = "เซฟพิกัด" end
    end
end)
CreateButton(TabMove.Right, "วาร์ปกลับจุดที่บันทึกไว้", "วาร์ปกลับ", function()
    local myRoot = GetCharacterRoot(LocalPlayer.Character)
    if myRoot and SavedWaypointCF then
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.CFrame = SavedWaypointCF
    end
end)
CreateButton(TabMove.Right, "วาร์ปไปหาผู้เล่นอื่นที่ใกล้สุด", "วาร์ปหาคน", function()
    local myRoot = GetCharacterRoot(LocalPlayer.Character)
    if not myRoot then return end
    local bestRoot, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local r = GetCharacterRoot(plr.Character)
            if r then
                local d = (r.Position - myRoot.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestRoot = r
                end
            end
        end
    end
    if bestRoot then
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.CFrame = bestRoot.CFrame * CFrame.new(0, 1, 3.5)
    end
end)

-- ==========================================
-- TAB 5: ตั้งค่าเมนู (SETTINGS)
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
CreateToggle(TabSetting.Left, "บูสต์ FPS & ลดแล็กสูงสุด", "ปิดเงาและปรับวัสดุแมพให้ลื่นขึ้น", Config.FPSBoost, function(state)
    Config.FPSBoost = state
    if state then
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") then
                obj.Enabled = false
            end
        end
    else
        Lighting.GlobalShadows = true
    end
end)
CreateToggle(TabSetting.Left, "ปิดเรนเดอร์ 3D (ประหยัดแบตขณะฟาร์ม)", "ปิดภาพ 3D ชั่วคราวตอนเปิดฟาร์มทิ้งไว้", Config.Disable3D, function(state)
    Config.Disable3D = state
    pcall(function() RunService:Set3dRenderingEnabled(not state) end)
end)

local UnloadAll
CreateButton(TabSetting.Right, "ช่องยูทูป: ช่องนี้เรื่องโปร", "เรื่องโปร Hub", function() end)
CreateButton(TabSetting.Right, "ดิสคอร์ดกลุ่มพูดคุย", "คัดลอกลิงก์", function(btn)
    pcall(function()
        local clip = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard)
        if clip then
            clip(DISCORD_URL)
            btn.Text = "คัดลอกแล้ว!"
            task.wait(1.5)
            if btn.Parent then btn.Text = "คัดลอกลิงก์" end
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
CreateButton(TabSetting.Right, "ปิดสคริปต์ถาวร (Unload)", "ลบเมนู", function()
    if UnloadAll then UnloadAll() end
end)

-- Activate First Tab by Default
AllTabs[1].Page.Visible = true
AllTabs[1].Button.BackgroundColor3 = Theme.AccentDark
AllTabs[1].Label.TextColor3 = Theme.Background
AllTabs[1].Pill.BackgroundColor3 = Theme.Background
AllTabs[1].Pill.Size = UDim2.new(0, 4, 0, 22)

-- Resize Handle Interaction
do
    local isResizing = false
    local resizeInput = nil
    local resizeStart = nil
    local initialSize = nil

    TrackConn(ResizeHandle.InputBegan:Connect(function(input)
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
    end))

    TrackConn(ResizeHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            resizeInput = input
        end
    end))

    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if input == resizeInput and isResizing and not isMinimized then
            local delta = input.Position - resizeStart
            local scaleDiv = MainScale.Scale > 0 and MainScale.Scale or 1
            local newW = math.clamp(initialSize.X.Offset + (delta.X / scaleDiv), MinW, MaxW)
            local newH = math.clamp(initialSize.Y.Offset + (delta.Y / scaleDiv), MinH, MaxH)
            MainFrame.Size = UDim2.new(0, newW, 0, newH)
            savedSize = MainFrame.Size
        end
    end))
end

-- ==========================================
-- CORE RUNTIME SYSTEMS (KILL AURA, ESP, MOVEMENT, FARM)
-- ==========================================

-- Anti-AFK Handler
TrackConn(LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

-- Infinite Jump Handler
TrackConn(UserInputService.JumpRequest:Connect(function()
    if Config.InfiniteJump then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

-- Click / Tap Teleport
TrackConn(UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and Config.ClickTP and not isWindowOpen then
        local triggered = (input.UserInputType == Enum.UserInputType.Touch)
            or (input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl))
        if triggered then
            local myRoot = GetCharacterRoot(LocalPlayer.Character)
            if Camera and myRoot then
                local ray = Camera:ViewportPointToRay(input.Position.X, input.Position.Y)
                local params = RaycastParams.new()
                params.FilterType = Enum.RaycastFilterType.Exclude
                params.FilterDescendantsInstances = { LocalPlayer.Character }
                local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1500, params)
                if hit then
                    myRoot.AssemblyLinearVelocity = Vector3.zero
                    myRoot.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3.5, 0))
                end
            end
        end
    end
end))

-- Instant Interact
TrackConn(ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
    if Config.InstantInteract and prompt then
        pcall(function()
            prompt.HoldDuration = 0
            if type(fireproximityprompt) == "function" then
                fireproximityprompt(prompt)
            end
        end)
    end
end))

-- Find Closest Player in Camlock FOV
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
                        if dist2D <= shortestDist then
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

-- Universal 2D Player ESP Cache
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

TrackConn(Players.PlayerRemoving:Connect(function(plr)
    if PlayerESPCache[plr] then
        if PlayerESPCache[plr].Holder then
            PlayerESPCache[plr].Holder:Destroy()
        end
        PlayerESPCache[plr] = nil
    end
end))

local function GetActiveESPColor(plr)
    if Config.ESPRainbow then
        local hue = (os.clock() * 0.28) % 1
        return Color3.fromHSV(hue, 0.85, 1)
    elseif Config.ESPUseTeamColor and plr and plr.TeamColor then
        return plr.TeamColor.Color
    end
    return Config.ESPColor
end

-- RenderStepped Loop: Movement, Fly, Noclip, Camlock & Player 2D ESP
local FlyBV, FlyBG = nil, nil

TrackConn(RunService.RenderStepped:Connect(function()
    Camera = Workspace.CurrentCamera
    if not Camera then return end

    local myChar = LocalPlayer.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local myHrp = GetCharacterRoot(myChar)

    if Config.ESPRainbow and Config.CamFOVShow then
        CamFOVStroke.Color = GetActiveESPColor(nil)
    end

    -- Camera Lock
    if Config.CameraLock then
        local camTarget = GetClosestPlayerInFOV(Config.CamFOVRadius, Config.CamHitPart)
        if camTarget then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, camTarget.Position), 0.28)
        end
    end

    -- Movement, Noclip, HighJump & Universal Fly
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
        elseif Config.KillAura and Config.KillAuraNoSlow and not myHum.SeatPart then
            if myHum.WalkSpeed < 16 then
                myHum.WalkSpeed = 16
            end
        end

        if Config.HighJump then
            myHum.UseJumpPower = true
            myHum.JumpPower = Config.JumpPower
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

    -- Real-Time 2D Player ESP Render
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

            if Config.ESPMaster and Config.ESPPlayers and not isTeammate and rootPart and isAlive then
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
end))

-- ==========================================
-- AURA RING INDICATOR & AUTO CHOP WOOD / AUTO MINE STONE
-- ==========================================
local AuraRingPart = Instance.new("Part")
AuraRingPart.Name = "ProScriptAuraRing"
AuraRingPart.Anchored = true
AuraRingPart.CanCollide = false
AuraRingPart.CanQuery = false
AuraRingPart.CanTouch = false
AuraRingPart.CastShadow = false
AuraRingPart.Material = Enum.Material.Neon
AuraRingPart.Color = Color3.fromRGB(72, 232, 134)
AuraRingPart.Transparency = 0.65
AuraRingPart.Shape = Enum.PartType.Cylinder
AuraRingPart.Size = Vector3.new(0.18, Config.KillAuraRange * 2, Config.KillAuraRange * 2)
AuraRingPart.Parent = nil

TrackConn(RunService.RenderStepped:Connect(function()
    local myRoot = GetCharacterRoot(LocalPlayer.Character)
    if Config.KillAura and Config.ShowAuraRing and myRoot then
        if AuraRingPart.Parent ~= Workspace then
            AuraRingPart.Parent = Workspace
        end
        local diam = Config.KillAuraRange * 2
        AuraRingPart.Size = Vector3.new(0.18, diam, diam)
        AuraRingPart.CFrame = CFrame.new(myRoot.Position - Vector3.new(0, 2.8, 0)) * CFrame.Angles(0, 0, math.rad(90))
    else
        if AuraRingPart.Parent ~= nil then
            AuraRingPart.Parent = nil
        end
    end
end))

-- ค้นหาส่วนโคนต้นไม้/ก้อนหินที่อยู่ต่ำสุด (ไม่ไปจับยอดใบไม้ที่อยู่สูง)
local function FindBestTrunkOrRockPart(obj)
    if obj:IsA("BasePart") then
        return obj
    end
    if not obj:IsA("Model") then
        return nil
    end
    local bestPart = nil
    local lowestY = math.huge
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("BasePart") then
            local nl = string.lower(d.Name)
            if not string.find(nl, "leaf", 1, true) and not string.find(nl, "leaves", 1, true) and not string.find(nl, "foliage", 1, true) then
                if string.find(nl, "trunk", 1, true) or string.find(nl, "log", 1, true) or string.find(nl, "wood", 1, true) or string.find(nl, "stem", 1, true) then
                    return d
                end
                if d.Position.Y < lowestY then
                    lowestY = d.Position.Y
                    bestPart = d
                end
            end
        end
    end
    return bestPart or obj:FindFirstChildWhichIsA("BasePart", true)
end

local CachedResourceNodes = { trees = {}, stones = {}, lastScan = 0 }

local function RefreshResourceNodesCache(force)
    local now = os.clock()
    if not force and (now - CachedResourceNodes.lastScan < 3) then return end
    CachedResourceNodes.lastScan = now

    local trees, stones = {}, {}
    local seen = {}

    local function inspectNode(obj)
        if seen[obj] then return end
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then return end
        if Players:GetPlayerFromCharacter(obj) then return end
        if LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character) then return end

        local nl = string.lower(obj.Name)
        if string.find(nl, "barrier", 1, true)
            or string.find(nl, "ground", 1, true)
            or string.find(nl, "bush", 1, true)
            or string.find(nl, "leaf", 1, true)
            or string.find(nl, "leaves", 1, true)
            or string.find(nl, "grass", 1, true)
            or string.find(nl, "wind", 1, true) then
            return
        end

        local parentName = obj.Parent and string.lower(obj.Parent.Name) or ""
        local isTree = string.find(nl, "tree", 1, true)
            or string.find(nl, "acacia", 1, true)
            or string.find(nl, "wood", 1, true)
            or string.find(nl, "log", 1, true)
            or string.find(nl, "ต้นไม้", 1, true)
            or string.find(parentName, "tree", 1, true)

        local isStone = string.find(nl, "stone", 1, true)
            or string.find(nl, "rock", 1, true)
            or string.find(nl, "ore", 1, true)
            or string.find(nl, "coal", 1, true)
            or string.find(nl, "iron", 1, true)
            or string.find(nl, "gold", 1, true)
            or string.find(nl, "crystal", 1, true)
            or string.find(nl, "boulder", 1, true)
            or string.find(nl, "หิน", 1, true)
            or string.find(nl, "แร่", 1, true)
            or string.find(parentName, "rock", 1, true)
            or string.find(parentName, "stone", 1, true)
            or string.find(parentName, "ore", 1, true)

        if isTree then
            if obj:IsA("BasePart") and obj.Parent and obj.Parent:IsA("Model") and obj.Parent ~= Workspace then
                local pnl = string.lower(obj.Parent.Name)
                if string.find(pnl, "tree", 1, true) or string.find(pnl, "acacia", 1, true) or string.find(pnl, "wood", 1, true) then
                    return
                end
            end
            local part = FindBestTrunkOrRockPart(obj)
            if part then
                seen[obj] = true
                trees[#trees + 1] = { Inst = obj, Part = part }
            end
        elseif isStone then
            if obj:IsA("BasePart") and obj.Parent and obj.Parent:IsA("Model") and obj.Parent ~= Workspace then
                local pnl = string.lower(obj.Parent.Name)
                if string.find(pnl, "stone", 1, true) or string.find(pnl, "rock", 1, true) or string.find(pnl, "ore", 1, true) then
                    return
                end
            end
            local part = FindBestTrunkOrRockPart(obj)
            if part then
                seen[obj] = true
                stones[#stones + 1] = { Inst = obj, Part = part }
            end
        end
    end

    for _, obj in ipairs(Workspace:GetChildren()) do
        inspectNode(obj)
    end
    local mapForest = Workspace:FindFirstChild("Map_Forest")
    if mapForest then
        for _, desc in ipairs(mapForest:GetDescendants()) do
            inspectNode(desc)
        end
    end

    CachedResourceNodes.trees = trees
    CachedResourceNodes.stones = stones
end

local function HorizontalDist(a, b)
    local dx = a.X - b.X
    local dz = a.Z - b.Z
    return math.sqrt(dx * dx + dz * dz)
end

local IsActivelyHarvesting = false
local chopSwingIdx = 0

local function ChopOrMineTarget(node, tool, myRoot)
    local inst = node.Inst
    local part = node.Part
    if not (inst and inst.Parent and part and part.Parent) then return end
    local hitPos = part.Position

    -- 1) กด ProximityPrompt & ClickDetector ทั้งหมดในต้นไม้/ก้อนหิน
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            TriggerPromptSafe(d)
        elseif d:IsA("ClickDetector") and type(fireclickdetector) == "function" then
            pcall(fireclickdetector, d)
        end
    end
    if inst:IsA("BasePart") then
        local pp = inst:FindFirstChildOfClass("ProximityPrompt")
        if pp then TriggerPromptSafe(pp) end
    end

    -- 2) สั่งฟันต่อเนื่องทุกรอบ (Deactivate -> Activate + VirtualUser Click + SwordSwing 1..4 + SwordHit)
    chopSwingIdx = (chopSwingIdx % 4) + 1
    if tool then
        pcall(function()
            tool:Deactivate()
            tool:Activate()
        end)
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)

    FireGameRemote(CombatRemotes, "SwordSwing")
    FireGameRemote(CombatRemotes, "SwordSwing", chopSwingIdx)
    FireGameRemote(CombatRemotes, "SwordHit", inst, part, hitPos)
    FireGameRemote(CombatRemotes, "SwordHit", inst, hitPos)
    FireGameRemote(CombatRemotes, "SwordHit", part, hitPos)
    FireGameRemote(CombatRemotes, "SwordHit", inst)

    -- 3) สัมผัส Hitbox ของมีด/ขวานกับทุกชิ้นส่วนของต้นไม้/ก้อนหิน
    if type(firetouchinterest) == "function" then
        local handle = tool and (tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart"))
        if handle then
            pcall(function()
                firetouchinterest(handle, part, 0)
                firetouchinterest(handle, part, 1)
            end)
            if inst:IsA("Model") then
                for _, sub in ipairs(inst:GetDescendants()) do
                    if sub:IsA("BasePart") and sub ~= part and sub.Transparency < 0.9 then
                        pcall(function()
                            firetouchinterest(handle, sub, 0)
                            firetouchinterest(handle, sub, 1)
                        end)
                    end
                end
            end
        end
        if myRoot then
            pcall(function()
                firetouchinterest(myRoot, part, 0)
                firetouchinterest(myRoot, part, 1)
            end)
        end
    end
end

-- Continuous Auto Chop Wood & Auto Mine Stone Loop (เดินไปจุดไม้แล้วตีออโต้เรื่อยๆ ทุก 0.38 วินาทีจนไม้ล้ม)
task.spawn(function()
    while ScreenGui.Parent do
        local didWork = false
        if Config.AutoChopWood or Config.AutoMineStone then
            pcall(function()
                local myRoot = GetCharacterRoot(LocalPlayer.Character)
                if not myRoot then return end
                RefreshResourceNodesCache(false)

                if Config.AutoChopWood then
                    local bestTree, bestDist = nil, Config.FarmRange
                    for _, node in ipairs(CachedResourceNodes.trees) do
                        if node.Inst and node.Inst.Parent and node.Part and node.Part.Parent and node.Part.Transparency < 0.9 then
                            local hp = node.Inst:GetAttribute("Health") or node.Inst:GetAttribute("HP")
                            if hp == nil or (type(hp) == "number" and hp > 0) then
                                local d = HorizontalDist(node.Part.Position, myRoot.Position)
                                if d <= bestDist and math.abs(node.Part.Position.Y - myRoot.Position.Y) <= 30 then
                                    bestDist = d
                                    bestTree = node
                                end
                            end
                        end
                    end
                    if bestTree then
                        didWork = true
                        IsActivelyHarvesting = true
                        local axe = EquipToolByKeywords({ "axe", "machete", "saw", "sword", "knife" })
                        ChopOrMineTarget(bestTree, axe, myRoot)
                    end
                end

                if Config.AutoMineStone then
                    local bestStone, bestDist = nil, Config.FarmRange
                    for _, node in ipairs(CachedResourceNodes.stones) do
                        if node.Inst and node.Inst.Parent and node.Part and node.Part.Parent and node.Part.Transparency < 0.9 then
                            local hp = node.Inst:GetAttribute("Health") or node.Inst:GetAttribute("HP")
                            if hp == nil or (type(hp) == "number" and hp > 0) then
                                local d = HorizontalDist(node.Part.Position, myRoot.Position)
                                if d <= bestDist and math.abs(node.Part.Position.Y - myRoot.Position.Y) <= 30 then
                                    bestDist = d
                                    bestStone = node
                                end
                            end
                        end
                    end
                    if bestStone then
                        didWork = true
                        IsActivelyHarvesting = true
                        local pick = EquipToolByKeywords({ "pick", "hammer", "machete", "axe", "shovel" })
                        ChopOrMineTarget(bestStone, pick, myRoot)
                    end
                end
            end)
        end
        if not didWork then
            IsActivelyHarvesting = false
        end
        task.wait(0.38)
    end
end)

-- ==========================================
-- KILL AURA LOOP (PC & มือถือ · ถือมีดเฉยๆ เดินใกล้คือโดนดาเมจทันที 100%)
-- ==========================================
local orbitAngle = 0
local auraSwingIdx = 0
task.spawn(function()
    while ScreenGui.Parent do
        if Config.KillAura then
            pcall(function()
                local myChar = LocalPlayer.Character
                local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
                local myRoot = GetCharacterRoot(myChar)
                if not myRoot then return end

                local targets = GatherKillAuraTargets(Config.KillAuraRange)
                if #targets > 0 then
                    -- 1) ถือมีดไว้ในมือเฉยๆ (ไม่เรียก tool:Activate() เพื่อไม่ให้ตัวละครเล่นท่าฟันจนวิ่งตามสัตว์ไม่ทัน)
                    local tool, handle = FindWeaponToolAndHandle(myChar)
                    if not (myChar and myChar:FindFirstChildOfClass("Tool")) then
                        local eq = EquipMeleeWeapon()
                        if eq then
                            tool = eq
                            handle = eq:FindFirstChild("Handle") or eq:FindFirstChildWhichIsA("BasePart") or handle
                        end
                    end

                    -- 2) ส่งสัญญาณเปิดรอบดาเมจฝั่งเซิร์ฟเวอร์ (สูตรเดียวกับ v3 ที่เดินใกล้แล้วโดนดาเมจจริง)
                    auraSwingIdx = (auraSwingIdx % 4) + 1
                    FireGameRemote(CombatRemotes, "SwordSwing")
                    FireGameRemote(CombatRemotes, "SwordSwing", auraSwingIdx)

                    if Config.KillAuraNoSlow and not IsActivelyHarvesting and myHum then
                        local animator = myHum:FindFirstChildOfClass("Animator")
                        if animator then
                            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                local an = string.lower(tr.Name)
                                if string.find(an, "swing", 1, true) or string.find(an, "slash", 1, true) or string.find(an, "attack", 1, true) or string.find(an, "hit", 1, true) then
                                    pcall(function() tr:Stop(0) end)
                                end
                            end
                        end
                    end

                    if Config.KillAuraOrbit and targets[1] then
                        orbitAngle = (orbitAngle + 0.55) % (math.pi * 2)
                        local tp = targets[1].Root.Position
                        local offset = Vector3.new(math.cos(orbitAngle) * 5.5, 1.5, math.sin(orbitAngle) * 5.5)
                        myRoot.AssemblyLinearVelocity = Vector3.zero
                        myRoot.CFrame = CFrame.new(tp + offset, tp)
                    end

                    if Config.AutoBlock then
                        FireGameRemote(CombatRemotes, "SwordBlock", true)
                    end

                    -- 3) ส่งดาเมจเข้าเป้าหมายในระยะสูงสุด 8 ตัวพร้อมกันทันที
                    local hitLimit = math.min(#targets, 8)
                    for i = 1, hitLimit do
                        local t = targets[i]
                        local hitPos = t.Root.Position
                        local hitPart = t.Model:FindFirstChild("Head") or t.Root

                        FireGameRemote(CombatRemotes, "SwordHit", t.Model, hitPart, hitPos)
                        FireGameRemote(CombatRemotes, "SwordHit", t.Model, hitPos)
                        FireGameRemote(CombatRemotes, "SwordHit", t.Humanoid or t.Model, hitPos)
                        FireGameRemote(CombatRemotes, "SwordHit", hitPart, hitPos)
                        FireGameRemote(CombatRemotes, "SwordHit", t.Model)
                        FireGameRemote(CombatRemotes, "SwordHitEffect", hitPos)
                        FireGameRemote(SkillsFolder, "AkomSkillHit", t.Model, hitPos)

                        if Config.AutoAkomSkill then
                            FireGameRemote(SkillsFolder, "AkomSkillRequest", hitPos, t.Model)
                            FireGameRemote(SkillsFolder, "AkomSkill2Request", hitPos, t.Model)
                            FireGameRemote(CombatRemotes, "SwordSkill", hitPos, t.Model)
                            FireGameRemote(CombatRemotes, "DuoSpin", hitPos)
                            FireGameRemote(CombatRemotes, "DuoV", hitPos)
                        end

                        if type(firetouchinterest) == "function" and t.Root then
                            if handle then
                                pcall(function()
                                    firetouchinterest(handle, t.Root, 0)
                                    firetouchinterest(handle, t.Root, 1)
                                end)
                            end
                            pcall(function()
                                firetouchinterest(myRoot, t.Root, 0)
                                firetouchinterest(myRoot, t.Root, 1)
                            end)
                        end
                    end
                end
            end)
        end
        task.wait(0.14)
    end
end)

-- ==========================================
-- WORLD ESP SCANNER (Ghosts, Beasts, Bandits, Animals, Drops, DigSites)
-- ==========================================
local CreatedWorldHighlights = {}
local CreatedWorldBillboards = {}

local function ApplyWorldESP(targetInst, color, tagText, enabled)
    if not targetInst or not targetInst.Parent then return end
    local hlName = "ProScriptWorldHL"
    local bbName = "ProScriptWorldBB"

    local hl = targetInst:FindFirstChild(hlName)
    local bb = targetInst:FindFirstChild(bbName)

    if enabled then
        local myRoot = GetCharacterRoot(LocalPlayer.Character)
        local pos = GetModelPosition(targetInst)
        local meters = (myRoot and pos) and math.floor((pos - myRoot.Position).Magnitude * 0.28) or 0

        if meters > Config.ESPMaxDist then
            if hl then hl.Enabled = false end
            if bb then bb.Enabled = false end
            return
        end

        if not hl then
            hl = Instance.new("Highlight")
            hl.Name = hlName
            hl.FillTransparency = 0.58
            hl.OutlineTransparency = 0.08
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = targetInst
            CreatedWorldHighlights[#CreatedWorldHighlights + 1] = hl
        end
        hl.FillColor = color
        hl.OutlineColor = color
        hl.Enabled = true

        local adornee = targetInst:IsA("BasePart") and targetInst or GetCharacterRoot(targetInst) or targetInst:FindFirstChildWhichIsA("BasePart", true)
        if adornee then
            if not bb then
                bb = Instance.new("BillboardGui")
                bb.Name = bbName
                bb.Size = UDim2.new(0, 180, 0, 28)
                bb.StudsOffset = Vector3.new(0, 3.5, 0)
                bb.AlwaysOnTop = true
                bb.Parent = targetInst

                local lbl = Instance.new("TextLabel")
                lbl.Name = "Label"
                lbl.Parent = bb
                lbl.BackgroundTransparency = 1
                lbl.Size = UDim2.new(1, 0, 1, 0)
                lbl.Font = Typography.FontBold
                lbl.TextStrokeTransparency = 0.15
                lbl.TextSize = 11
                CreatedWorldBillboards[#CreatedWorldBillboards + 1] = bb
            end
            bb.Adornee = adornee
            bb.Enabled = true
            local lbl = bb:FindFirstChild("Label")
            if lbl then
                lbl.TextColor3 = color
                lbl.Text = string.format("%s [%d ม.]", tagText, meters)
            end
        end
    else
        if hl then hl.Enabled = false end
        if bb then bb.Enabled = false end
    end
end

local function ScanWorldFolderESP(folderName, color, prefixThai, enabledFlag)
    local folder = Workspace:FindFirstChild(folderName)
    if not folder then return end
    for _, obj in ipairs(folder:GetChildren()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local isAlive = (not hum) or (hum.Health > 0)
            local show = Config.ESPMaster and enabledFlag and isAlive
            ApplyWorldESP(obj, color, prefixThai .. ": " .. obj.Name, show)
        end
    end
end

-- Periodic Scanner: World ESP, Auto-Heal, Auto-Collect, Auto-Dig, Auto-Roast, Gun Mods
task.spawn(function()
    while ScreenGui.Parent do
        local myChar = LocalPlayer.Character
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        local myRoot = GetCharacterRoot(myChar)

        -- 1. Player Chams
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local isTeammate = (Config.ESPTeamCheck and plr.Team ~= nil and plr.Team == LocalPlayer.Team)
                local showPlr = Config.ESPMaster and Config.ESPPlayers and Config.ESPChams and not isTeammate
                ApplyWorldESP(plr.Character, GetActiveESPColor(plr), plr.DisplayName or plr.Name, showPlr)
            end
        end

        -- 2. Map Entities & Loot ESP
        ScanWorldFolderESP("Ghosts", Color3.fromRGB(195, 105, 255), "ผี", Config.ESPGhosts)
        ScanWorldFolderESP("Beasts", Color3.fromRGB(255, 70, 80), "สัตว์ร้าย", Config.ESPBeasts)
        ScanWorldFolderESP("Bandits", Color3.fromRGB(255, 145, 50), "โจรป่า", Config.ESPBandits)
        ScanWorldFolderESP("Animals", Color3.fromRGB(95, 235, 145), "สัตว์ป่า", Config.ESPAnimals)
        ScanWorldFolderESP("MeatDrops", Color3.fromRGB(255, 215, 65), "เนื้อ", Config.ESPItems)
        ScanWorldFolderESP("BanditDrops", Color3.fromRGB(255, 215, 65), "ของดรอป", Config.ESPItems)
        ScanWorldFolderESP("DigSites", Color3.fromRGB(85, 200, 255), "จุดขุด", Config.ESPItems)

        local merchant = Workspace:FindFirstChild("WanderingMerchant")
        if merchant then
            ApplyWorldESP(merchant, Color3.fromRGB(255, 215, 65), "พ่อค้าพเนจร", Config.ESPMaster and Config.ESPItems)
        end

        -- 3. Auto Bandage Heal
        if Config.AutoHeal and myHum and myHum.Health > 0 and myHum.MaxHealth > 0 then
            local hpPct = (myHum.Health / myHum.MaxHealth) * 100
            if hpPct <= Config.AutoHealPct then
                FireGameRemote(ItemsFolder, "BandageSelfHeal")
                FireGameRemote(ItemsFolder, "BandageHold", true)
            end
        end

        -- 4. Auto Revive
        if Config.AutoRevive and myHum and myHum.Health <= 0 then
            FireGameRemote(CharFolder, "ReviveCorpse")
            FireGameRemote(CharFolder, "GameOverAction", "Revive")
        end

        -- 5. Fullbright & Remove Forest Fog
        if Config.FullbrightNoFog then
            Lighting.FogEnd = 9e9
            Lighting.Brightness = 3
            Lighting.GlobalShadows = false
            local gloom = Lighting:FindFirstChild("ForestGloom")
            if gloom and gloom:IsA("ColorCorrectionEffect") then
                gloom.Enabled = false
            end
        end

        -- 2b. Trees & Stones ESP
        if Config.ESPMaster and Config.ESPTreesStones then
            RefreshResourceNodesCache(false)
            for _, node in ipairs(CachedResourceNodes.trees) do
                if node.Inst and node.Inst.Parent then
                    ApplyWorldESP(node.Inst, Color3.fromRGB(72, 232, 134), "ต้นไม้", true)
                end
            end
            for _, node in ipairs(CachedResourceNodes.stones) do
                if node.Inst and node.Inst.Parent then
                    ApplyWorldESP(node.Inst, Color3.fromRGB(115, 210, 255), "หิน/แร่", true)
                end
            end
        end

        -- 6. Auto Collect Drops, Auto Dig & Auto Roast
        if myRoot then
            if Config.AutoCollect then
                for _, folderName in ipairs({ "MeatDrops", "BanditDrops" }) do
                    local f = Workspace:FindFirstChild(folderName)
                    if f then
                        for _, item in ipairs(f:GetChildren()) do
                            local pos = GetModelPosition(item)
                            if pos and (pos - myRoot.Position).Magnitude <= Config.FarmRange then
                                for _, d in ipairs(item:GetDescendants()) do
                                    if d:IsA("ProximityPrompt") then
                                        TriggerPromptSafe(d)
                                    elseif d:IsA("ClickDetector") and type(fireclickdetector) == "function" then
                                        pcall(fireclickdetector, d)
                                    end
                                end
                            end
                        end
                    end
                end
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if obj:IsA("Model") or obj:IsA("BasePart") then
                        local nl = string.lower(obj.Name)
                        if string.find(nl, "drop", 1, true) or string.find(nl, "log", 1, true) or string.find(nl, "wood", 1, true) or string.find(nl, "stone", 1, true) or string.find(nl, "ore", 1, true) then
                            local pos = GetModelPosition(obj)
                            if pos and (pos - myRoot.Position).Magnitude <= Config.FarmRange then
                                for _, d in ipairs(obj:GetDescendants()) do
                                    if d:IsA("ProximityPrompt") then
                                        TriggerPromptSafe(d)
                                    elseif d:IsA("ClickDetector") and type(fireclickdetector) == "function" then
                                        pcall(fireclickdetector, d)
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if Config.AutoDig then
                local digFolder = Workspace:FindFirstChild("DigSites")
                if digFolder then
                    for _, site in ipairs(digFolder:GetChildren()) do
                        local pos = GetModelPosition(site)
                        if pos and (pos - myRoot.Position).Magnitude <= Config.FarmRange then
                            for _, d in ipairs(site:GetDescendants()) do
                                if d:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
                                    pcall(fireproximityprompt, d)
                                elseif d:IsA("ClickDetector") and type(fireclickdetector) == "function" then
                                    pcall(fireclickdetector, d)
                                end
                            end
                        end
                    end
                end
            end

            if Config.AutoRoast then
                FireGameRemote(CraftRemotes, "RoastAction", "Roast")
                local roastFolder = Workspace:FindFirstChild("RoastSpots")
                if roastFolder then
                    for _, spot in ipairs(roastFolder:GetChildren()) do
                        local pos = GetModelPosition(spot)
                        if pos and (pos - myRoot.Position).Magnitude <= 25 then
                            for _, d in ipairs(spot:GetDescendants()) do
                                if d:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
                                    pcall(fireproximityprompt, d)
                                end
                            end
                        end
                    end
                end
            end
        end

        -- 7. Auto Stat Upgrade
        if Config.AutoStatUpgrade then
            FireGameRemote(PlayerRemotes, "StatUpgrade", "Health")
            FireGameRemote(PlayerRemotes, "StatUpgrade", "Stamina")
            FireGameRemote(PlayerRemotes, "StatUpgrade", "Damage")
        end

        -- 8. Gun Mods
        if Config.GunMods and myChar then
            local tool = myChar:FindFirstChildOfClass("Tool")
            if tool then
                for _, valObj in ipairs(tool:GetDescendants()) do
                    if valObj:IsA("NumberValue") or valObj:IsA("IntValue") then
                        local nl = string.lower(valObj.Name)
                        if string.find(nl, "recoil") or string.find(nl, "spread") or string.find(nl, "kick") then
                            valObj.Value = 0
                        elseif string.find(nl, "reload") or string.find(nl, "cooldown") then
                            valObj.Value = 0.05
                        end
                    end
                end
            end
        end

        task.wait(0.4)
    end
end)

-- Full Unload Function
UnloadAll = function()
    for k, v in pairs(Config) do
        if type(v) == "boolean" then
            Config[k] = false
        end
    end
    for _, c in ipairs(ActiveConns) do
        pcall(function() c:Disconnect() end)
    end
    for _, hl in ipairs(CreatedWorldHighlights) do
        pcall(function() if hl then hl:Destroy() end end)
    end
    for _, bb in ipairs(CreatedWorldBillboards) do
        pcall(function() if bb then bb:Destroy() end end)
    end
    if AuraRingPart then pcall(function() AuraRingPart:Destroy() end) end
    if FlyBV then pcall(function() FlyBV:Destroy() end) end
    if FlyBG then pcall(function() FlyBG:Destroy() end) end
    pcall(function() RunService:Set3dRenderingEnabled(true) end)
    pcall(function()
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = 16
            hum.JumpPower = 50
            hum.PlatformStand = false
        end
    end)
    if BlurEffect then pcall(function() BlurEffect:Destroy() end) end
    if ScreenGui then pcall(function() ScreenGui:Destroy() end) end
    pcall(function()
        local env = (getgenv and getgenv()) or _G
        env.PROSCRIPT_FH_UNLOAD = nil
    end)
end

pcall(function()
    local env = (getgenv and getgenv()) or _G
    env.PROSCRIPT_FH_UNLOAD = UnloadAll
end)
