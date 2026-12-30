local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("CartoonIconButtonsGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CartoonIconButtonsGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = playerGui

local ICONS = {
    coin      = "rbxassetid://111081875098635",
    shop      = "rbxassetid://131585394889145",
    inventory = "rbxassetid://111425547981425",
    weapons   = "rbxassetid://79705289333343",
    tasks     = "rbxassetid://94723286387666",
    settings  = "rbxassetid://86595996583837",
    special   = "rbxassetid://112638109966958",
}

local function addCorner(i, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = i
end

local function addStroke(i, col, th, isText)
    local s = Instance.new("UIStroke")
    s.Color = col or Color3.new(0, 0, 0)
    s.Thickness = th or 3
    s.ApplyStrokeMode = isText and Enum.ApplyStrokeMode.Contextual or Enum.ApplyStrokeMode.Border
    s.LineJoinMode = Enum.LineJoinMode.Round
    s.Parent = i
end

local function formatCompact(n)
    if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
    if n >= 1e3 then return string.format("%.1fk", n / 1e3):gsub("%.0k", "k") end
    return tostring(math.floor(n))
end

-- Floating pop feedback
local function popNotice(txt, col, pos)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.fromOffset(180, 32)
    l.Position = pos or UDim2.fromOffset(220, 140)
    l.BackgroundTransparency = 1
    l.Text = txt
    l.TextColor3 = col or Color3.fromRGB(255, 232, 86)
    l.Font = Enum.Font.GothamBlack
    l.TextSize = 20
    l.ZIndex = 90
    addStroke(l, Color3.new(0, 0, 0), 2.8, true)
    local sc = Instance.new("UIScale", l)
    sc.Scale = 0.5
    l.Parent = gui
    TweenService:Create(sc, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.12 }):Play()
    local tw = TweenService:Create(l, TweenInfo.new(0.95, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = l.Position + UDim2.fromOffset(0, -56),
        TextTransparency = 1,
    })
    tw:Play()
    local st = l:FindFirstChildOfClass("UIStroke")
    if st then TweenService:Create(st, TweenInfo.new(0.95), { Transparency = 1 }):Play() end
    tw.Completed:Once(function() l:Destroy() end)
end

-- Main cluster container (top-left, cleanly below Roblox top bar, compact & crisp!)
local root = Instance.new("Frame")
root.Name = "IconButtonsCluster"
root.Size = UDim2.fromOffset(214, 344)
root.Position = UDim2.new(0, 96, 0, 56)
root.BackgroundTransparency = 1
root.ZIndex = 10
root.Parent = gui

local function attachJuice(btn, iconImg, hoverTilt)
    local sc = Instance.new("UIScale", btn)
    local hovered, pressed = false, false
    local baseIconPos = iconImg and iconImg.Position or UDim2.new()
    local function upd()
        local targetS = pressed and 0.90 or (hovered and 1.07 or 1.0)
        local targetR = pressed and 0 or (hovered and (hoverTilt or 2.5) or 0)
        TweenService:Create(
            sc,
            TweenInfo.new(pressed and 0.07 or 0.16, pressed and Enum.EasingStyle.Quad or Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Scale = targetS }
        ):Play()
        TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = targetR }):Play()
        if iconImg then
            TweenService:Create(
                iconImg,
                TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { Position = hovered and (baseIconPos + UDim2.fromOffset(0, -5)) or baseIconPos }
            ):Play()
        end
    end
    btn.MouseEnter:Connect(function() hovered = true; upd() end)
    btn.MouseLeave:Connect(function() hovered = false; pressed = false; upd() end)
    btn.MouseButton1Down:Connect(function() pressed = true; upd() end)
    btn.MouseButton1Up:Connect(function() pressed = false; upd() end)
end

local function addGlossSheen(parent, z, sweep)
    local clip = Instance.new("Frame")
    clip.Size = UDim2.fromScale(1, 1)
    clip.BackgroundTransparency = 1
    clip.ClipsDescendants = true
    clip.ZIndex = z
    addCorner(clip, 10)
    clip.Parent = parent

    -- Static top candy highlight
    local topGloss = Instance.new("Frame")
    topGloss.Size = UDim2.new(1, -8, 0.34, 0)
    topGloss.Position = UDim2.fromOffset(4, 4)
    topGloss.BackgroundColor3 = Color3.new(1, 1, 1)
    topGloss.BackgroundTransparency = 0.72
    topGloss.BorderSizePixel = 0
    topGloss.ZIndex = z
    addCorner(topGloss, 7)
    topGloss.Parent = clip

    if sweep then
        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0.28, 0, 1.8, 0)
        bar.Position = UDim2.new(-0.45, 0, -0.4, 0)
        bar.Rotation = 18
        bar.BackgroundColor3 = Color3.new(1, 1, 1)
        bar.BackgroundTransparency = 0.60
        bar.BorderSizePixel = 0
        bar.ZIndex = z
        bar.Parent = clip
        task.spawn(function()
            while bar.Parent do
                bar.Position = UDim2.new(-0.45, 0, -0.4, 0)
                local t = TweenService:Create(bar, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    Position = UDim2.new(1.25, 0, -0.4, 0)
                })
                t:Play()
                t.Completed:Wait()
                task.wait(2.4)
            end
        end)
    end
end

-- ===== 1. Currency Bar: Coin Icon + Green "+" Badge + Yellow/Orange "3k" Pill =====
local coins = 3000
local coinIconFrame = Instance.new("Frame")
coinIconFrame.Size = UDim2.fromOffset(44, 44)
coinIconFrame.Position = UDim2.fromOffset(4, 0)
coinIconFrame.BackgroundColor3 = Color3.fromRGB(255, 214, 58)
coinIconFrame.BorderSizePixel = 0
coinIconFrame.ZIndex = 12
addCorner(coinIconFrame, 10)
addStroke(coinIconFrame, Color3.new(0, 0, 0), 3, false)
local cg = Instance.new("UIGradient", coinIconFrame)
cg.Rotation = 135
cg.Color = ColorSequence.new(Color3.fromRGB(255, 248, 128), Color3.fromRGB(255, 168, 28))
coinIconFrame.Parent = root

local coinImg = Instance.new("ImageLabel")
coinImg.Size = UDim2.fromOffset(38, 38)
coinImg.Position = UDim2.fromOffset(3, 3)
coinImg.BackgroundTransparency = 1
coinImg.Image = ICONS.coin
coinImg.ScaleType = Enum.ScaleType.Fit
coinImg.ZIndex = 14
coinImg.Parent = coinIconFrame

-- Gentle coin idle rock
task.spawn(function()
    while coinImg.Parent do
        TweenService:Create(coinImg, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Rotation = 10 }):Play()
        task.wait(0.9)
        TweenService:Create(coinImg, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Rotation = -10 }):Play()
        task.wait(0.9)
    end
end)

local coinPlus = Instance.new("TextButton")
coinPlus.Size = UDim2.fromOffset(18, 18)
coinPlus.Position = UDim2.new(1, -10, 0, -6)
coinPlus.BackgroundColor3 = Color3.fromRGB(82, 238, 72)
coinPlus.Text = "+"
coinPlus.TextColor3 = Color3.new(1, 1, 1)
coinPlus.Font = Enum.Font.GothamBlack
coinPlus.TextSize = 14
coinPlus.AutoButtonColor = false
coinPlus.ZIndex = 18
addCorner(coinPlus, 5)
addStroke(coinPlus, Color3.new(0, 0, 0), 2.2, false)
coinPlus.Parent = coinIconFrame

local coinPill = Instance.new("Frame")
coinPill.Size = UDim2.fromOffset(150, 38)
coinPill.Position = UDim2.fromOffset(56, 3)
coinPill.BackgroundColor3 = Color3.fromRGB(255, 192, 42)
coinPill.BorderSizePixel = 0
coinPill.ZIndex = 11
addCorner(coinPill, 10)
addStroke(coinPill, Color3.new(0, 0, 0), 3, false)
local cpg = Instance.new("UIGradient", coinPill)
cpg.Rotation = 90
cpg.Color = ColorSequence.new(Color3.fromRGB(255, 244, 92), Color3.fromRGB(255, 142, 20))
addGlossSheen(coinPill, 12, false)
local coinTxt = Instance.new("TextLabel")
coinTxt.Size = UDim2.fromScale(1, 1)
coinTxt.BackgroundTransparency = 1
coinTxt.Text = formatCompact(coins)
coinTxt.TextColor3 = Color3.new(1, 1, 1)
coinTxt.Font = Enum.Font.GothamBlack
coinTxt.TextSize = 24
coinTxt.ZIndex = 15
addStroke(coinTxt, Color3.new(0, 0, 0), 2.8, true)
coinTxt.Parent = coinPill
coinPill.Parent = root

coinPlus.MouseButton1Click:Connect(function()
    coins += 250
    coinTxt.Text = formatCompact(coins)
    popNotice("+250 COINS!", Color3.fromRGB(118, 255, 118), UDim2.fromOffset(92, 46))
end)

-- ===== 2. Wide "Shop" Banner Button with pulsing "!" Badge & Sheen Sweep =====
local shopBtn = Instance.new("TextButton")
shopBtn.Size = UDim2.fromOffset(204, 56)
shopBtn.Position = UDim2.fromOffset(4, 52)
shopBtn.BackgroundColor3 = Color3.fromRGB(230, 25, 59)
shopBtn.Text = ""
shopBtn.AutoButtonColor = false
shopBtn.ZIndex = 12
addCorner(shopBtn, 12)
addStroke(shopBtn, Color3.new(0, 0, 0), 3.4, false)
local sg = Instance.new("UIGradient", shopBtn)
sg.Rotation = 90
sg.Color = ColorSequence.new(Color3.fromRGB(255, 154, 168), Color3.fromRGB(230, 25, 59))
addGlossSheen(shopBtn, 13, true)
shopBtn.Parent = root

local shopIcon = Instance.new("ImageLabel")
shopIcon.Size = UDim2.fromOffset(58, 58)
shopIcon.Position = UDim2.fromOffset(6, -6)
shopIcon.BackgroundTransparency = 1
shopIcon.Image = ICONS.shop
shopIcon.ScaleType = Enum.ScaleType.Fit
shopIcon.ZIndex = 16
shopIcon.Parent = shopBtn

local shopLbl = Instance.new("TextLabel")
shopLbl.Size = UDim2.new(1, -68, 1, 0)
shopLbl.Position = UDim2.fromOffset(64, 0)
shopLbl.BackgroundTransparency = 1
shopLbl.Text = "Shop"
shopLbl.TextColor3 = Color3.new(1, 1, 1)
shopLbl.Font = Enum.Font.GothamBlack
shopLbl.TextSize = 29
shopLbl.ZIndex = 17
addStroke(shopLbl, Color3.new(0, 0, 0), 3.2, true)
shopLbl.Parent = shopBtn

-- Pulsing yellow "!" notification badge
local shopBadge = Instance.new("Frame")
shopBadge.Size = UDim2.fromOffset(26, 26)
shopBadge.Position = UDim2.new(1, -14, 0, -10)
shopBadge.BackgroundColor3 = Color3.fromRGB(255, 222, 58)
shopBadge.BorderSizePixel = 0
shopBadge.ZIndex = 20
addCorner(shopBadge, 7)
addStroke(shopBadge, Color3.new(0, 0, 0), 2.5, false)
local sbLbl = Instance.new("TextLabel")
sbLbl.Size = UDim2.fromScale(1, 1)
sbLbl.BackgroundTransparency = 1
sbLbl.Text = "!"
sbLbl.TextColor3 = Color3.fromRGB(36, 22, 0)
sbLbl.Font = Enum.Font.GothamBlack
sbLbl.TextSize = 18
sbLbl.ZIndex = 21
sbLbl.Parent = shopBadge
shopBadge.Parent = shopBtn
local sbScale = Instance.new("UIScale", shopBadge)
task.spawn(function()
    while shopBadge.Parent do
        TweenService:Create(sbScale, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Scale = 1.22 }):Play()
        task.wait(0.6)
        TweenService:Create(sbScale, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Scale = 1.0 }):Play()
        task.wait(0.6)
    end
end)

attachJuice(shopBtn, shopIcon, -2)
shopBtn.MouseButton1Click:Connect(function()
    popNotice("OPENED SHOP!", Color3.fromRGB(255, 142, 162), UDim2.fromOffset(180, 118))
end)

-- ===== 3. Helper for Square Glossy Cartoon Icon Cards =====
local function makeIconCard(pos, label, iconId, c1, c2, tilt, spinIcon, floatIcon, fontSize)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(96, 86)
    b.Position = pos
    b.BackgroundColor3 = c2
    b.Text = ""
    b.AutoButtonColor = false
    b.ZIndex = 12
    addCorner(b, 12)
    addStroke(b, Color3.new(0, 0, 0), 3.2, false)
    local g = Instance.new("UIGradient", b)
    g.Rotation = 135
    g.Color = ColorSequence.new(c1, c2)
    addGlossSheen(b, 13, false)
    b.Parent = root

    local img = Instance.new("ImageLabel")
    img.Size = UDim2.fromOffset(62, 62)
    img.Position = UDim2.new(0.5, -31, 0, -2)
    img.BackgroundTransparency = 1
    img.Image = iconId
    img.ScaleType = Enum.ScaleType.Fit
    img.ZIndex = 16
    img.Parent = b

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -6, 0, 24)
    lbl.Position = UDim2.new(0, 3, 1, -26)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = fontSize or 15
    lbl.ZIndex = 17
    addStroke(lbl, Color3.new(0, 0, 0), 2.8, true)
    lbl.Parent = b

    if spinIcon then
        task.spawn(function()
            while img.Parent do
                local tw = TweenService:Create(img, TweenInfo.new(5.5, Enum.EasingStyle.Linear), { Rotation = img.Rotation + 360 })
                tw:Play()
                tw.Completed:Wait()
            end
        end)
    elseif floatIcon then
        local baseY = img.Position
        task.spawn(function()
            while img.Parent do
                TweenService:Create(img, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = baseY + UDim2.fromOffset(0, -4) }):Play()
                task.wait(1.1)
                TweenService:Create(img, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = baseY }):Play()
                task.wait(1.1)
            end
        end)
    end

    attachJuice(b, img, tilt)
    b.MouseButton1Click:Connect(function()
        popNotice(string.upper(label) .. "!", c1, UDim2.fromOffset(180, 175 + pos.Y.Offset * 0.4))
    end)
    return b
end

makeIconCard(UDim2.fromOffset(4, 118),   "Inventory",     ICONS.inventory, Color3.fromRGB(255, 244, 214), Color3.fromRGB(245, 163, 82), -3, false, false, 14)
makeIconCard(UDim2.fromOffset(112, 118), "Weapons",       ICONS.weapons,   Color3.fromRGB(255, 226, 226), Color3.fromRGB(232, 65, 82),   3, false, false, 14)
makeIconCard(UDim2.fromOffset(4, 214),   "Tasks",         ICONS.tasks,     Color3.fromRGB(255, 214, 236), Color3.fromRGB(232, 85, 201), -3, false, false, 15)
makeIconCard(UDim2.fromOffset(112, 214), "Settings",      ICONS.settings,  Color3.fromRGB(168, 240, 255), Color3.fromRGB(76, 123, 255),  3, true,  false, 14)
makeIconCard(UDim2.fromOffset(58, 310),  "Special Moves", ICONS.special,   Color3.fromRGB(255, 246, 209), Color3.fromRGB(217, 242, 126), 2.5, false, true, 12)

-- Toggle visibility cleanly with H key anytime
UserInputService.InputBegan:Connect(function(inp, gp)
    if not gp and inp.KeyCode == Enum.KeyCode.H then
        root.Visible = not root.Visible
    end
end)
