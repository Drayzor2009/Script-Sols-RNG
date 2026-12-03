--[[
    Dr4yzor Booster
    Script by Dr4yzor
    Chức năng: Fix Lag | Fullbright | Hiện FPS | Giao diện đen nhỏ gọn | Logo ẩn/hiện
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

-- Chọn nơi chứa GUI an toàn
local function getGuiParent()
    local ok, ui = pcall(function()
        return (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if ok and ui then return ui end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Xóa bản cũ nếu chạy lại
local parent = getGuiParent()
if parent:FindFirstChild("Dr4yzorBooster") then
    parent.Dr4yzorBooster:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "Dr4yzorBooster"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = parent

-- ======================= MÀU SẮC =======================
local BLACK = Color3.fromRGB(10, 10, 10)
local DARK = Color3.fromRGB(22, 22, 22)
local GRAY = Color3.fromRGB(45, 45, 45)
local WHITE = Color3.fromRGB(235, 235, 235)
local GREEN = Color3.fromRGB(0, 200, 90)

local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = obj
end

local function stroke(obj, color, thick)
    local s = Instance.new("UIStroke")
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Color = color or GRAY
    s.Thickness = thick or 1
    s.Parent = obj
    return s
end

-- ======================= LED RGB 7 MÀU =======================
local RAINBOW = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),     -- đỏ
    ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255, 127, 0)),   -- cam
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),   -- vàng
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 0)),     -- lục
    ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 170, 255)),   -- lam
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(90, 60, 255)),   -- chàm
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(190, 0, 255)),   -- tím
})

local rgbGradients = {}

-- Viền LED chạy 7 màu
local function rgbStroke(obj, thick)
    local s = stroke(obj, Color3.fromRGB(255, 255, 255), thick or 1.5)
    local g = Instance.new("UIGradient")
    g.Color = RAINBOW
    g.Parent = s
    table.insert(rgbGradients, g)
    return s
end

local RGB_SPEED = 120 -- độ/giây, tăng số này để LED chạy nhanh hơn
RunService.RenderStepped:Connect(function()
    local rot = (os.clock() * RGB_SPEED) % 360
    for _, g in ipairs(rgbGradients) do
        g.Rotation = rot
    end
end)

-- Hàm kéo thả
local function makeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

-- ======================= LOADING =======================
local function showLoading()
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 260, 0, 110)
    Frame.Position = UDim2.new(0.5, -130, 0.5, -55)
    Frame.BackgroundColor3 = BLACK
    Frame.BorderSizePixel = 0
    Frame.Parent = Gui
    corner(Frame, 10)
    stroke(Frame, GRAY, 1)

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 30)
    Title.Position = UDim2.new(0, 0, 0, 10)
    Title.BackgroundTransparency = 1
    Title.Text = "DR4YZOR BOOSTER"
    Title.TextColor3 = WHITE
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 18
    Title.Parent = Frame

    local Status = Instance.new("TextLabel")
    Status.Size = UDim2.new(1, 0, 0, 18)
    Status.Position = UDim2.new(0, 0, 0, 42)
    Status.BackgroundTransparency = 1
    Status.Text = "Đang khởi tạo..."
    Status.TextColor3 = Color3.fromRGB(160, 160, 160)
    Status.Font = Enum.Font.Gotham
    Status.TextSize = 12
    Status.Parent = Frame

    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.new(1, -40, 0, 8)
    BarBg.Position = UDim2.new(0, 20, 0, 68)
    BarBg.BackgroundColor3 = GRAY
    BarBg.BorderSizePixel = 0
    BarBg.Parent = Frame
    corner(BarBg, 4)

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(0, 0, 1, 0)
    Bar.BackgroundColor3 = WHITE
    Bar.BorderSizePixel = 0
    Bar.Parent = BarBg
    corner(Bar, 4)

    local Credit = Instance.new("TextLabel")
    Credit.Size = UDim2.new(1, 0, 0, 16)
    Credit.Position = UDim2.new(0, 0, 1, -20)
    Credit.BackgroundTransparency = 1
    Credit.Text = "Script by Dr4yzor"
    Credit.TextColor3 = Color3.fromRGB(110, 110, 110)
    Credit.Font = Enum.Font.GothamMedium
    Credit.TextSize = 11
    Credit.Parent = Frame

    local steps = {
        { "Đang tải module Fix Lag...", 0.3 },
        { "Đang tải module Fullbright...", 0.6 },
        { "Đang tải giao diện...", 0.85 },
        { "Hoàn tất!", 1 },
    }
    for _, s in ipairs(steps) do
        Status.Text = s[1]
        TweenService:Create(Bar, TweenInfo.new(0.5), { Size = UDim2.new(s[2], 0, 1, 0) }):Play()
        task.wait(0.6)
    end
    task.wait(0.3)
    Frame:Destroy()
end

-- ======================= FIX LAG =======================
local lagOn = false
local origParts = setmetatable({}, { __mode = "k" })
local origEffects = setmetatable({}, { __mode = "k" })
local origLightingLag = {}
local lagConn

local function optimizeInstance(v)
    if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam")
        or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
        if origEffects[v] == nil then origEffects[v] = v.Enabled end
        v.Enabled = false
    elseif v:IsA("PostEffect") then
        if origEffects[v] == nil then origEffects[v] = v.Enabled end
        v.Enabled = false
    elseif v:IsA("BasePart") and not v:IsA("Terrain") then
        if origParts[v] == nil then
            origParts[v] = { Material = v.Material, Reflectance = v.Reflectance, CastShadow = v.CastShadow }
        end
        v.Material = Enum.Material.SmoothPlastic
        v.Reflectance = 0
        v.CastShadow = false
    end
end

local function setLag(state)
    lagOn = state
    if state then
        -- Lưu & giảm ánh sáng
        origLightingLag = {
            GlobalShadows = Lighting.GlobalShadows,
            EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
            EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
        }
        Lighting.GlobalShadows = false
        pcall(function()
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0
        end)

        -- Giảm chất lượng đồ họa
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)

        -- Nước (Terrain)
        pcall(function()
            local t = workspace:FindFirstChildOfClass("Terrain")
            if t then
                t.WaterWaveSize = 0
                t.WaterWaveSpeed = 0
                t.WaterReflectance = 0
                t.WaterTransparency = 1
            end
        end)

        -- Giảm hiệu ứng toàn map (chia nhỏ để không đơ)
        task.spawn(function()
            local count = 0
            for _, v in ipairs(game:GetDescendants()) do
                if not lagOn then break end
                pcall(optimizeInstance, v)
                count += 1
                if count % 300 == 0 then task.wait() end
            end
        end)

        -- Vật thể mới sinh ra cũng được tối ưu
        lagConn = game.DescendantAdded:Connect(function(v)
            if lagOn then pcall(optimizeInstance, v) end
        end)
    else
        if lagConn then lagConn:Disconnect() lagConn = nil end
        -- Khôi phục
        for k, v in pairs(origLightingLag) do
            pcall(function() Lighting[k] = v end)
        end
        for inst, en in pairs(origEffects) do
            pcall(function() if inst.Parent then inst.Enabled = en end end)
        end
        for part, p in pairs(origParts) do
            pcall(function()
                if part.Parent then
                    part.Material = p.Material
                    part.Reflectance = p.Reflectance
                    part.CastShadow = p.CastShadow
                end
            end)
        end
    end
end

-- ======================= FULLBRIGHT =======================
local fbOn = false
local fbConn
local origLightingFB = {}
local origAtmos = setmetatable({}, { __mode = "k" })

local function setFullbright(state)
    fbOn = state
    if state then
        origLightingFB = {
            Brightness = Lighting.Brightness,
            ClockTime = Lighting.ClockTime,
            FogEnd = Lighting.FogEnd,
            FogStart = Lighting.FogStart,
            GlobalShadows = Lighting.GlobalShadows,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
        }
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("Atmosphere") then
                origAtmos[v] = { Density = v.Density, Haze = v.Haze }
            end
        end
        fbConn = RunService.Heartbeat:Connect(function()
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 1e9
            Lighting.FogStart = 1e9
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
            Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("Atmosphere") then
                    v.Density = 0
                    v.Haze = 0
                end
            end
        end)
    else
        if fbConn then fbConn:Disconnect() fbConn = nil end
        for k, v in pairs(origLightingFB) do
            pcall(function() Lighting[k] = v end)
        end
        for a, p in pairs(origAtmos) do
            pcall(function()
                if a.Parent then
                    a.Density = p.Density
                    a.Haze = p.Haze
                end
            end)
        end
    end
end

-- ======================= GIAO DIỆN CHÍNH =======================
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 170, 0, 150)
Main.Position = UDim2.new(0, 60, 0.35, 0)
Main.BackgroundColor3 = BLACK
Main.BorderSizePixel = 0
Main.Visible = false
Main.Parent = Gui
corner(Main, 10)
rgbStroke(Main, 1.5)

local TitleBar = Instance.new("TextLabel")
TitleBar.Size = UDim2.new(1, 0, 0, 26)
TitleBar.BackgroundColor3 = DARK
TitleBar.BorderSizePixel = 0
TitleBar.Text = "Dr4yzor Booster"
TitleBar.TextColor3 = WHITE
TitleBar.Font = Enum.Font.GothamBold
TitleBar.TextSize = 13
TitleBar.Parent = Main
corner(TitleBar, 10)
makeDraggable(TitleBar, Main)

local FpsLabel = Instance.new("TextLabel")
FpsLabel.Size = UDim2.new(1, -16, 0, 18)
FpsLabel.Position = UDim2.new(0, 8, 0, 30)
FpsLabel.BackgroundTransparency = 1
FpsLabel.Text = "FPS: --"
FpsLabel.TextColor3 = GREEN
FpsLabel.Font = Enum.Font.GothamBold
FpsLabel.TextSize = 13
FpsLabel.TextXAlignment = Enum.TextXAlignment.Left
FpsLabel.Parent = Main

local function makeToggle(text, y, callback, default)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 26)
    btn.Position = UDim2.new(0, 8, 0, y)
    btn.BackgroundColor3 = DARK
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 12
    btn.AutoButtonColor = true
    btn.Parent = Main
    corner(btn, 6)
    rgbStroke(btn, 1.2)

    local on = default or false
    local function refresh()
        btn.Text = text .. (on and ": ON" or ": OFF")
        btn.TextColor3 = on and GREEN or Color3.fromRGB(170, 170, 170)
    end
    refresh()

    btn.MouseButton1Click:Connect(function()
        on = not on
        refresh()
        callback(on)
    end)
    return btn
end

makeToggle("Fix Lag", 54, setLag)
makeToggle("Fullbright", 84, setFullbright)
makeToggle("Hiện FPS", 114, function(on)
    FpsLabel.Visible = on
end, true) -- mặc định bật

-- Hiện FPS: đếm frame
local frames, last = 0, os.clock()
RunService.RenderStepped:Connect(function()
    frames += 1
    local now = os.clock()
    if now - last >= 0.5 then
        local fps = math.floor(frames / (now - last))
        FpsLabel.Text = "FPS: " .. fps
        FpsLabel.TextColor3 = fps >= 50 and GREEN
            or (fps >= 30 and Color3.fromRGB(240, 180, 0) or Color3.fromRGB(230, 60, 60))
        frames, last = 0, now
    end
end)

-- ======================= LOGO ẨN / HIỆN =======================
local Logo = Instance.new("TextButton")
Logo.Name = "Logo"
Logo.Size = UDim2.new(0, 38, 0, 38)
Logo.Position = UDim2.new(0, 14, 0.35, 0)
Logo.BackgroundColor3 = BLACK
Logo.BorderSizePixel = 0
Logo.Text = "D"
Logo.TextColor3 = WHITE
Logo.Font = Enum.Font.GothamBlack
Logo.TextSize = 20
Logo.Visible = false
Logo.Parent = Gui
corner(Logo, 19)
rgbStroke(Logo, 2)
makeDraggable(Logo, Logo)

-- Click logo để ẩn/hiện bảng (phân biệt click và kéo)
local downPos
Logo.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        downPos = input.Position
    end
end)
Logo.InputEnded:Connect(function(input)
    if (input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch) and downPos then
        if (input.Position - downPos).Magnitude < 6 then
            Main.Visible = not Main.Visible
        end
    end
end)

-- Phím tắt RightShift để ẩn/hiện logo
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Logo.Visible = not Logo.Visible
        if not Logo.Visible then Main.Visible = false end
    end
end)

-- ======================= CHẠY =======================
showLoading()
Logo.Visible = true
Main.Visible = true
