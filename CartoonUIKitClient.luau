local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("CartoonUIKitGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CartoonUIKitGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = playerGui

local STUD_IMG = "rbxassetid://6927295847"

-- ===== 6. SFX & Number Formatter Spec =====
local function formatCompact(n)
    if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
    if n >= 1e3 then return string.format("%.1fk", n / 1e3) end
    return tostring(math.floor(n))
end

local sfxEnabled = true
local sfxCache = {}
local function playSFX(kind, id, vol)
    if not sfxEnabled then return end
    local s = sfxCache[kind]
    if not s then
        s = Instance.new("Sound")
        s.Name = "CartoonSFX_" .. kind
        s.SoundId = id
        s.Volume = vol or 0.25
        s.Parent = SoundService
        sfxCache[kind] = s
    end
    pcall(function() s:Play() end)
end

-- ===== Shared Theme Helpers (Zero CanvasGroup, Zero Spin Loops!) =====
local function addStroke(inst, color, thickness, isText)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.new(0, 0, 0)
    s.Thickness = thickness or 3
    s.ApplyStrokeMode = isText and Enum.ApplyStrokeMode.Contextual or Enum.ApplyStrokeMode.Border
    s.LineJoinMode = Enum.LineJoinMode.Round
    s.Parent = inst
    return s
end

local function addCorner(inst, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px or 8)
    c.Parent = inst
    return c
end

local function addStuds(parent, c1, c2, rot, z, alpha, radius)
    local im = Instance.new("ImageLabel")
    im.Size = UDim2.fromScale(1, 1)
    im.BackgroundColor3 = Color3.new(1, 1, 1)
    im.BorderSizePixel = 0
    im.Image = STUD_IMG
    im.ImageTransparency = alpha or 0.62
    im.ScaleType = Enum.ScaleType.Tile
    im.TileSize = UDim2.fromOffset(40, 40)
    im.ZIndex = z
    if radius then addCorner(im, radius) end
    local g = Instance.new("UIGradient")
    g.Rotation = rot or 90
    g.Color = ColorSequence.new(c1, c2)
    g.Parent = im
    im.Parent = parent
    return im
end

local function attachBounce(btn, hoverScale, pressScale)
    local sc = Instance.new("UIScale")
    sc.Parent = btn
    local hovered, pressed = false, false
    local function upd()
        local target = pressed and (pressScale or 0.91) or (hovered and (hoverScale or 1.06) or 1.0)
        TweenService:Create(
            sc,
            TweenInfo.new(pressed and 0.07 or 0.16, pressed and Enum.EasingStyle.Quad or Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Scale = target }
        ):Play()
    end
    btn.MouseEnter:Connect(function() hovered = true; upd() end)
    btn.MouseLeave:Connect(function() hovered = false; pressed = false; upd() end)
    btn.MouseButton1Down:Connect(function() pressed = true; upd() end)
    btn.MouseButton1Up:Connect(function() pressed = false; upd() end)
    return sc
end

local function makeCartoonBtn(parent, sz, pos, txt, c1, c2, txtSize, z, radius)
    local b = Instance.new("TextButton")
    b.Size = sz
    b.Position = pos
    b.BackgroundColor3 = c2
    b.BorderSizePixel = 0
    b.Text = ""
    b.AutoButtonColor = false
    b.ZIndex = z or 10
    addCorner(b, radius or 7)
    addStroke(b, Color3.new(0, 0, 0), 2.8, false)
    addStuds(b, c1, c2, 90, (z or 10) + 1, 0.58, radius or 7)

    local sheen = Instance.new("Frame")
    sheen.Size = UDim2.new(1, -6, 0.36, 0)
    sheen.Position = UDim2.fromOffset(3, 3)
    sheen.BackgroundColor3 = Color3.new(1, 1, 1)
    sheen.BackgroundTransparency = 0.72
    sheen.BorderSizePixel = 0
    sheen.ZIndex = (z or 10) + 2
    addCorner(sheen, math.max(3, (radius or 7) - 2))
    sheen.Parent = b

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -8, 1, 0)
    lbl.Position = UDim2.fromOffset(4, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = txt
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = txtSize or 12
    lbl.ZIndex = (z or 10) + 3
    addStroke(lbl, Color3.new(0, 0, 0), 2.2, true)
    lbl.Parent = b

    attachBounce(b)
    b.Parent = parent
    return b, lbl
end

local function makeSectionLabel(parent, txt, pos, width, z)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.fromOffset(width or 300, 18)
    l.Position = pos
    l.BackgroundTransparency = 1
    l.Text = txt
    l.TextColor3 = Color3.fromRGB(255, 224, 96)
    l.Font = Enum.Font.GothamBlack
    l.TextSize = 11.5
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.ZIndex = z or 14
    addStroke(l, Color3.new(0, 0, 0), 2, true)
    l.Parent = parent
    return l
end

-- ===== Left-side Toggle Button + Corner Timer Pill =====
local openBtn = makeCartoonBtn(
    gui, UDim2.fromOffset(76, 54), UDim2.new(1, -94, 0.5, -104),
    "UI KIT", Color3.fromRGB(255, 228, 92), Color3.fromRGB(238, 118, 32), 14, 15, 10
)
-- Notification "!" badge on UI KIT button
local alertBadge = Instance.new("Frame")
alertBadge.Size = UDim2.fromOffset(22, 22)
alertBadge.Position = UDim2.new(1, -12, 0, -9)
alertBadge.BackgroundColor3 = Color3.fromRGB(255, 214, 52)
alertBadge.BorderSizePixel = 0
alertBadge.ZIndex = 22
addCorner(alertBadge, 6)
addStroke(alertBadge, Color3.new(0, 0, 0), 2.5, false)
local alertTxt = Instance.new("TextLabel")
alertTxt.Size = UDim2.fromScale(1, 1)
alertTxt.BackgroundTransparency = 1
alertTxt.Text = "!"
alertTxt.TextColor3 = Color3.fromRGB(30, 20, 0)
alertTxt.Font = Enum.Font.GothamBlack
alertTxt.TextSize = 14
alertTxt.ZIndex = 23
alertTxt.Parent = alertBadge
alertBadge.Parent = openBtn
local alertScale = Instance.new("UIScale", alertBadge)
task.spawn(function()
    while alertBadge.Parent do
        TweenService:Create(alertScale, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Scale = 1.18 }):Play()
        task.wait(0.65)
        TweenService:Create(alertScale, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Scale = 1.0 }):Play()
        task.wait(0.65)
    end
end)

-- ===== 4. Top Toast Banner + Floating Coin Popup Helper =====
local toast = Instance.new("Frame")
toast.Size = UDim2.fromOffset(390, 50)
toast.Position = UDim2.new(0.5, -195, 0, -70)
toast.BackgroundColor3 = Color3.fromRGB(48, 48, 66)
toast.BorderSizePixel = 0
toast.Visible = false
toast.ZIndex = 60
addCorner(toast, 10)
addStroke(toast, Color3.new(0, 0, 0), 3.5, false)
addStuds(toast, Color3.fromRGB(115, 232, 118), Color3.fromRGB(38, 152, 92), 18, 61, 0.45, 10)
local toastLbl = Instance.new("TextLabel")
toastLbl.Size = UDim2.new(1, -24, 1, 0)
toastLbl.Position = UDim2.fromOffset(12, 0)
toastLbl.BackgroundTransparency = 1
toastLbl.RichText = true
toastLbl.Text = 'LEVEL UP!  <font color="#FFE04D">+250 COINS</font>'
toastLbl.TextColor3 = Color3.new(1, 1, 1)
toastLbl.Font = Enum.Font.GothamBlack
toastLbl.TextSize = 17
toastLbl.ZIndex = 63
addStroke(toastLbl, Color3.new(0, 0, 0), 2.5, true)
toastLbl.Parent = toast
toast.Parent = gui

local toastBusy = false
local function showToast(richMsg)
    toastLbl.Text = richMsg
    toast.Visible = true
    toast.Position = UDim2.new(0.5, -195, 0, -70)
    TweenService:Create(toast, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, -195, 0, 54) }):Play()
    if toastBusy then return end
    toastBusy = true
    task.delay(2.8, function()
        local t = TweenService:Create(toast, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0.5, -195, 0, -70) })
        t:Play()
        t.Completed:Once(function() toast.Visible = false; toastBusy = false end)
    end)
end

local function spawnFloatingPopup(text, color, screenPos)
    local p = Instance.new("TextLabel")
    p.Size = UDim2.fromOffset(120, 32)
    p.Position = screenPos or UDim2.new(0.5, math.random(-90, 30), 0.45, 0)
    p.BackgroundTransparency = 1
    p.Text = text
    p.TextColor3 = color or Color3.fromRGB(255, 224, 68)
    p.Font = Enum.Font.GothamBlack
    p.TextSize = 22
    p.ZIndex = 70
    addStroke(p, Color3.new(0, 0, 0), 2.8, true)
    local sc = Instance.new("UIScale", p)
    sc.Scale = 0.5
    p.Parent = gui
    TweenService:Create(sc, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.15 }):Play()
    local move = TweenService:Create(p, TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = p.Position + UDim2.fromOffset(0, -68),
        TextTransparency = 1,
    })
    move:Play()
    local st = p:FindFirstChildOfClass("UIStroke")
    if st then TweenService:Create(st, TweenInfo.new(1.0), { Transparency = 1 }):Play() end
    move.Completed:Once(function() p:Destroy() end)
end

-- ===== 1. Modal Backdrop & Main Showcase Window =====
local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.fromRGB(8, 10, 18)
backdrop.BackgroundTransparency = 0.45
backdrop.BorderSizePixel = 0
backdrop.Visible = false
backdrop.ZIndex = 20
backdrop.Parent = gui

local modal = Instance.new("Frame")
modal.Size = UDim2.fromOffset(700, 466)
modal.Position = UDim2.new(0.5, -350, 0.5, -233)
modal.BackgroundColor3 = Color3.fromRGB(36, 38, 54)
modal.BorderSizePixel = 0
modal.Visible = false
modal.ZIndex = 25
addCorner(modal, 12)
addStroke(modal, Color3.new(0, 0, 0), 4, false)
addStuds(modal, Color3.fromRGB(58, 60, 84), Color3.fromRGB(34, 34, 52), 90, 26, 0.65, 12)
local modalScale = Instance.new("UIScale", modal)
modal.Parent = gui

-- Ribbon Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(130, 72, 224)
header.BorderSizePixel = 0
header.ZIndex = 28
addCorner(header, 12)
addStroke(header, Color3.new(0, 0, 0), 3.5, false)
addStuds(header, Color3.fromRGB(190, 130, 255), Color3.fromRGB(92, 198, 255), 18, 29, 0.45, 12)
header.Parent = modal

local hTitle = Instance.new("TextLabel")
hTitle.Size = UDim2.new(1, -240, 1, 0)
hTitle.Position = UDim2.fromOffset(18, 0)
hTitle.BackgroundTransparency = 1
hTitle.RichText = true
hTitle.Text = 'CARTOON <font color="#FFE04D">UI KIT</font>  <font size="13" color="#E2E8F0">ALL 7 SYSTEMS</font>'
hTitle.TextColor3 = Color3.new(1, 1, 1)
hTitle.Font = Enum.Font.GothamBlack
hTitle.TextSize = 21
hTitle.TextXAlignment = Enum.TextXAlignment.Left
hTitle.ZIndex = 32
addStroke(hTitle, Color3.new(0, 0, 0), 2.8, true)
hTitle.Parent = header

-- Coin Counter Pill in Header (with green + badge)
local coins = 3250
local coinBar = Instance.new("Frame")
coinBar.Size = UDim2.fromOffset(118, 30)
coinBar.Position = UDim2.new(1, -172, 0.5, -15)
coinBar.BackgroundColor3 = Color3.fromRGB(255, 186, 36)
coinBar.BorderSizePixel = 0
coinBar.ZIndex = 31
addCorner(coinBar, 8)
addStroke(coinBar, Color3.new(0, 0, 0), 2.5, false)
addStuds(coinBar, Color3.fromRGB(255, 242, 86), Color3.fromRGB(255, 148, 24), 90, 32, 0.55, 8)
local coinLbl = Instance.new("TextLabel")
coinLbl.Size = UDim2.new(1, -26, 1, 0)
coinLbl.Position = UDim2.fromOffset(6, 0)
coinLbl.BackgroundTransparency = 1
coinLbl.Text = "$ " .. formatCompact(coins)
coinLbl.TextColor3 = Color3.new(1, 1, 1)
coinLbl.Font = Enum.Font.GothamBlack
coinLbl.TextSize = 14
coinLbl.ZIndex = 34
addStroke(coinLbl, Color3.new(0, 0, 0), 2.2, true)
coinLbl.Parent = coinBar
local plusBtn = makeCartoonBtn(coinBar, UDim2.fromOffset(22, 22), UDim2.new(1, -25, 0.5, -11), "+", Color3.fromRGB(118, 248, 92), Color3.fromRGB(36, 168, 46), 14, 35, 6)
coinBar.Parent = header

local closeBtn = makeCartoonBtn(header, UDim2.fromOffset(34, 34), UDim2.new(1, -44, 0.5, -17), "X", Color3.fromRGB(255, 102, 112), Color3.fromRGB(205, 34, 48), 16, 34, 8)

-- ===== 2. Rarity Item Cards & Inventory Slots =====
makeSectionLabel(modal, "2. RARITY ITEM CARDS & INVENTORY SLOTS", UDim2.fromOffset(18, 60), 360, 30)

local rarities = {
    { name = "WOOD CAP", tier = "COMMON", qty = "x12", state = "EQUIP",    c1 = Color3.fromRGB(202, 212, 224), c2 = Color3.fromRGB(112, 126, 144), bc1 = Color3.fromRGB(168, 178, 192), bc2 = Color3.fromRGB(98, 108, 124) },
    { name = "WAVE BOARD", tier = "RARE", qty = "x4",  state = "EQUIPPED", c1 = Color3.fromRGB(122, 218, 255), c2 = Color3.fromRGB(38, 108, 228),  bc1 = Color3.fromRGB(108, 242, 82),  bc2 = Color3.fromRGB(36, 168, 46) },
    { name = "NEON JET", tier = "EPIC",   qty = "x2",  state = "EQUIP",    c1 = Color3.fromRGB(218, 148, 255), c2 = Color3.fromRGB(118, 46, 208),  bc1 = Color3.fromRGB(192, 132, 255), bc2 = Color3.fromRGB(102, 46, 188) },
    { name = "SOLAR CROWN", tier = "LEGENDARY", qty = "x1", state = "LOCKED", c1 = Color3.fromRGB(255, 236, 104), c2 = Color3.fromRGB(238, 126, 22), bc1 = Color3.fromRGB(112, 114, 132), bc2 = Color3.fromRGB(64, 66, 82) },
}

for i, r in ipairs(rarities) do
    local x = 18 + (i - 1) * 168
    local card = Instance.new("Frame")
    card.Size = UDim2.fromOffset(158, 142)
    card.Position = UDim2.fromOffset(x, 82)
    card.BackgroundColor3 = r.c2
    card.BorderSizePixel = 0
    card.ZIndex = 28
    addCorner(card, 10)
    addStroke(card, Color3.new(0, 0, 0), 3.2, false)
    addStuds(card, r.c1, r.c2, 135, 29, 0.50, 10)

    -- Tier badge
    local tierPill = Instance.new("TextLabel")
    tierPill.Size = UDim2.fromOffset(82, 18)
    tierPill.Position = UDim2.fromOffset(8, 8)
    tierPill.BackgroundColor3 = Color3.fromRGB(18, 20, 32)
    tierPill.BackgroundTransparency = 0.25
    tierPill.Text = r.tier
    tierPill.TextColor3 = r.c1
    tierPill.Font = Enum.Font.GothamBlack
    tierPill.TextSize = 9.5
    tierPill.ZIndex = 32
    addCorner(tierPill, 5)
    tierPill.Parent = card

    -- Qty pill
    local qtyPill = Instance.new("TextLabel")
    qtyPill.Size = UDim2.fromOffset(36, 18)
    qtyPill.Position = UDim2.new(1, -44, 0, 8)
    qtyPill.BackgroundColor3 = Color3.fromRGB(18, 20, 32)
    qtyPill.BackgroundTransparency = 0.2
    qtyPill.Text = r.qty
    qtyPill.TextColor3 = Color3.new(1, 1, 1)
    qtyPill.Font = Enum.Font.GothamBlack
    qtyPill.TextSize = 10
    qtyPill.ZIndex = 32
    addCorner(qtyPill, 5)
    qtyPill.Parent = card

    -- Center icon disc
    local disc = Instance.new("Frame")
    disc.Size = UDim2.fromOffset(48, 48)
    disc.Position = UDim2.new(0.5, -24, 0, 32)
    disc.BackgroundColor3 = Color3.new(1, 1, 1)
    disc.BackgroundTransparency = 0.22
    disc.BorderSizePixel = 0
    disc.ZIndex = 31
    addCorner(disc, 24)
    addStroke(disc, Color3.new(0, 0, 0), 2.2, false)
    local iconTxt = Instance.new("TextLabel")
    iconTxt.Size = UDim2.fromScale(1, 1)
    iconTxt.BackgroundTransparency = 1
    iconTxt.Text = (i == 4 and "★" or (i == 3 and "⚡" or (i == 2 and "◆" or "●")))
    iconTxt.TextColor3 = Color3.fromRGB(255, 244, 152)
    iconTxt.Font = Enum.Font.GothamBlack
    iconTxt.TextSize = 24
    iconTxt.ZIndex = 33
    addStroke(iconTxt, Color3.new(0, 0, 0), 2.2, true)
    iconTxt.Parent = disc
    disc.Parent = card

    local nm = Instance.new("TextLabel")
    nm.Size = UDim2.new(1, -12, 0, 18)
    nm.Position = UDim2.fromOffset(6, 84)
    nm.BackgroundTransparency = 1
    nm.Text = r.name
    nm.TextColor3 = Color3.new(1, 1, 1)
    nm.Font = Enum.Font.GothamBlack
    nm.TextSize = 12
    nm.ZIndex = 32
    addStroke(nm, Color3.new(0, 0, 0), 2.0, true)
    nm.Parent = card

    local actBtn, actLbl = makeCartoonBtn(card, UDim2.new(1, -16, 0, 26), UDim2.new(0, 8, 1, -34), r.state, r.bc1, r.bc2, 11, 33, 6)
    if r.state ~= "LOCKED" then
        actBtn.MouseButton1Click:Connect(function()
            local equipped = (actLbl.Text == "EQUIPPED")
            actLbl.Text = equipped and "EQUIP" or "EQUIPPED"
            spawnFloatingPopup(equipped and "UNEQUIPPED" or "EQUIPPED!", Color3.fromRGB(128, 255, 168))
        end)
    end
    card.Parent = modal
end

-- ===== 3. Chunky Progress Bars (XP / Health / Energy) =====
makeSectionLabel(modal, "3. CHUNKY PROGRESS BARS (XP / HEALTH / ENERGY)", UDim2.fromOffset(18, 236), 360, 30)

local function makeProgressBar(pos, label, pct, c1, c2, badgeTxt)
    local track = Instance.new("Frame")
    track.Size = UDim2.fromOffset(316, 26)
    track.Position = pos
    track.BackgroundColor3 = Color3.fromRGB(22, 24, 36)
    track.BorderSizePixel = 0
    track.ZIndex = 28
    addCorner(track, 13)
    addStroke(track, Color3.new(0, 0, 0), 3, false)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(pct, 0, 1, -4)
    fill.Position = UDim2.fromOffset(2, 2)
    fill.BackgroundColor3 = c2
    fill.BorderSizePixel = 0
    fill.ZIndex = 29
    addCorner(fill, 11)
    addStuds(fill, c1, c2, 90, 30, 0.50, 11)
    fill.Parent = track

    local cap = Instance.new("Frame")
    cap.Size = UDim2.fromOffset(30, 30)
    cap.Position = UDim2.fromOffset(-6, -2)
    cap.BackgroundColor3 = c1
    cap.BorderSizePixel = 0
    cap.ZIndex = 33
    addCorner(cap, 15)
    addStroke(cap, Color3.new(0, 0, 0), 2.5, false)
    local capLbl = Instance.new("TextLabel")
    capLbl.Size = UDim2.fromScale(1, 1)
    capLbl.BackgroundTransparency = 1
    capLbl.Text = badgeTxt
    capLbl.TextColor3 = Color3.new(1, 1, 1)
    capLbl.Font = Enum.Font.GothamBlack
    capLbl.TextSize = 10
    capLbl.ZIndex = 34
    addStroke(capLbl, Color3.new(0, 0, 0), 1.8, true)
    capLbl.Parent = cap
    cap.Parent = track

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -34, 1, 0)
    lbl.Position = UDim2.fromOffset(28, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 11
    lbl.ZIndex = 35
    addStroke(lbl, Color3.new(0, 0, 0), 2.0, true)
    lbl.Parent = track

    track.Parent = modal
    return fill, lbl
end

local xpPct = 0.68
local xpFill, xpLbl = makeProgressBar(UDim2.fromOffset(24, 260), "LVL 12  •  680 / 1,000 XP", xpPct, Color3.fromRGB(115, 212, 255), Color3.fromRGB(42, 118, 224), "XP")
local hpFill = makeProgressBar(UDim2.fromOffset(24, 296), "HEALTH  •  86 / 100", 0.86, Color3.fromRGB(122, 248, 98), Color3.fromRGB(42, 178, 52), "HP")
local enFill = makeProgressBar(UDim2.fromOffset(24, 332), "ENERGY  •  54 / 100", 0.54, Color3.fromRGB(255, 226, 86), Color3.fromRGB(238, 128, 24), "EN")

-- ===== 5. Badges, Toggles, Tabs & Slider =====
makeSectionLabel(modal, "5. TOGGLES, TABS, SLIDER & BADGES", UDim2.fromOffset(368, 236), 310, 30)

local function makeToggle(pos, title, initial, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.fromOffset(146, 30)
    holder.Position = pos
    holder.BackgroundTransparency = 1
    holder.ZIndex = 30
    local tl = Instance.new("TextLabel")
    tl.Size = UDim2.fromOffset(82, 30)
    tl.BackgroundTransparency = 1
    tl.Text = title
    tl.TextColor3 = Color3.new(1, 1, 1)
    tl.Font = Enum.Font.GothamBlack
    tl.TextSize = 11.5
    tl.TextXAlignment = Enum.TextXAlignment.Left
    tl.ZIndex = 32
    addStroke(tl, Color3.new(0, 0, 0), 2.0, true)
    tl.Parent = holder

    local sw = Instance.new("TextButton")
    sw.Size = UDim2.fromOffset(56, 26)
    sw.Position = UDim2.fromOffset(86, 2)
    sw.BackgroundColor3 = initial and Color3.fromRGB(64, 214, 82) or Color3.fromRGB(92, 94, 114)
    sw.BorderSizePixel = 0
    sw.Text = ""
    sw.AutoButtonColor = false
    sw.ZIndex = 32
    addCorner(sw, 13)
    addStroke(sw, Color3.new(0, 0, 0), 2.5, false)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(20, 20)
    knob.Position = initial and UDim2.fromOffset(33, 3) or UDim2.fromOffset(3, 3)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 34
    addCorner(knob, 10)
    addStroke(knob, Color3.new(0, 0, 0), 2, false)
    knob.Parent = sw

    local state = initial
    sw.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(sw, TweenInfo.new(0.16), { BackgroundColor3 = state and Color3.fromRGB(64, 214, 82) or Color3.fromRGB(92, 94, 114) }):Play()
        TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = state and UDim2.fromOffset(33, 3) or UDim2.fromOffset(3, 3) }):Play()
        if callback then callback(state) end
    end)
    sw.Parent = holder
    holder.Parent = modal
end

makeToggle(UDim2.fromOffset(368, 258), "CARTOON SFX", true, function(v) sfxEnabled = v end)
makeToggle(UDim2.fromOffset(528, 258), "3D OUTLINE", true, function(v)
    local hl = workspace:FindFirstChild("CartoonDemoHighlight")
    if hl then hl.Enabled = v end
end)

-- Segmented Tabs
local tabs = { "ALL", "GEAR", "EFFECTS" }
local tabBtns = {}
for i, tName in ipairs(tabs) do
    local tb, _ = makeCartoonBtn(
        modal, UDim2.fromOffset(96, 28), UDim2.fromOffset(368 + (i - 1) * 104, 298), tName,
        i == 1 and Color3.fromRGB(115, 212, 255) or Color3.fromRGB(122, 124, 148),
        i == 1 and Color3.fromRGB(46, 124, 224) or Color3.fromRGB(64, 66, 86), 11, 32, 7
    )
    tabBtns[i] = tb
end

-- Timer Pill + Red Dot Ping Badge
local timerPill = Instance.new("Frame")
timerPill.Size = UDim2.fromOffset(96, 28)
timerPill.Position = UDim2.fromOffset(368, 336)
timerPill.BackgroundColor3 = Color3.fromRGB(42, 44, 64)
timerPill.BorderSizePixel = 0
timerPill.ZIndex = 31
addCorner(timerPill, 8)
addStroke(timerPill, Color3.new(0, 0, 0), 2.5, false)
local tLbl = Instance.new("TextLabel")
tLbl.Size = UDim2.fromScale(1, 1)
tLbl.BackgroundTransparency = 1
tLbl.Text = "⏱ 04:20"
tLbl.TextColor3 = Color3.fromRGB(255, 232, 108)
tLbl.Font = Enum.Font.GothamBlack
tLbl.TextSize = 12
tLbl.ZIndex = 33
addStroke(tLbl, Color3.new(0, 0, 0), 1.8, true)
tLbl.Parent = timerPill
-- Red ping dot
local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(12, 12)
dot.Position = UDim2.new(1, -6, 0, -5)
dot.BackgroundColor3 = Color3.fromRGB(255, 58, 72)
dot.BorderSizePixel = 0
dot.ZIndex = 35
addCorner(dot, 6)
addStroke(dot, Color3.new(0, 0, 0), 1.8, false)
dot.Parent = timerPill
timerPill.Parent = modal

-- Live Volume Slider bar (visual + clickable)
local slTrack = Instance.new("TextButton")
slTrack.Size = UDim2.fromOffset(196, 18)
slTrack.Position = UDim2.fromOffset(478, 341)
slTrack.BackgroundColor3 = Color3.fromRGB(22, 24, 36)
slTrack.BorderSizePixel = 0
slTrack.Text = ""
slTrack.AutoButtonColor = false
slTrack.ZIndex = 31
addCorner(slTrack, 9)
addStroke(slTrack, Color3.new(0, 0, 0), 2.5, false)
local slFill = Instance.new("Frame")
slFill.Size = UDim2.new(0.72, 0, 1, -4)
slFill.Position = UDim2.fromOffset(2, 2)
slFill.BackgroundColor3 = Color3.fromRGB(218, 92, 255)
slFill.BorderSizePixel = 0
slFill.ZIndex = 32
addCorner(slFill, 7)
slFill.Parent = slTrack
local slKnob = Instance.new("Frame")
slKnob.Size = UDim2.fromOffset(24, 24)
slKnob.Position = UDim2.new(0.72, -12, 0.5, -12)
slKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
slKnob.BorderSizePixel = 0
slKnob.ZIndex = 34
addCorner(slKnob, 12)
addStroke(slKnob, Color3.new(0, 0, 0), 2.5, false)
slKnob.Parent = slTrack
slTrack.Parent = modal

slTrack.MouseButton1Click:Connect(function()
    local mPos = UserInputService:GetMouseLocation().X
    local rel = math.clamp((mPos - slTrack.AbsolutePosition.X) / math.max(1, slTrack.AbsoluteSize.X), 0.1, 1)
    TweenService:Create(slFill, TweenInfo.new(0.12), { Size = UDim2.new(rel, 0, 1, -4) }):Play()
    TweenService:Create(slKnob, TweenInfo.new(0.12), { Position = UDim2.new(rel, -12, 0.5, -12) }):Play()
end)

-- ===== Bottom Action Bar (4. Toast / Popup / XP / SFX triggers + 6. Spec summary) =====
makeSectionLabel(modal, "4 & 6. TOASTS, FLOATING POPUPS, SFX & NUMBER FORMAT DEMO", UDim2.fromOffset(18, 376), 500, 30)

local btnToast = makeCartoonBtn(modal, UDim2.fromOffset(156, 36), UDim2.fromOffset(18, 398), "SHOW TOAST", Color3.fromRGB(108, 242, 82), Color3.fromRGB(42, 168, 46), 12, 33, 8)
local btnCoin  = makeCartoonBtn(modal, UDim2.fromOffset(156, 36), UDim2.fromOffset(186, 398), "+100 POPUP", Color3.fromRGB(255, 232, 86), Color3.fromRGB(238, 128, 22), 12, 33, 8)
local btnXP    = makeCartoonBtn(modal, UDim2.fromOffset(156, 36), UDim2.fromOffset(354, 398), "+15% XP BAR", Color3.fromRGB(115, 212, 255), Color3.fromRGB(42, 118, 224), 12, 33, 8)
local btnWorld = makeCartoonBtn(modal, UDim2.fromOffset(160, 36), UDim2.fromOffset(522, 398), "CLOSE KIT", Color3.fromRGB(255, 118, 138), Color3.fromRGB(208, 38, 62), 12, 33, 8)

btnToast.MouseButton1Click:Connect(function()
    showToast('LEVEL UP!  <font color="#FFE04D">+250 COINS</font>  •  NEW BADGE!')
end)
btnCoin.MouseButton1Click:Connect(function()
    coins += 100
    coinLbl.Text = "$ " .. formatCompact(coins)
    spawnFloatingPopup("+100 $", Color3.fromRGB(255, 228, 68))
end)
plusBtn.MouseButton1Click:Connect(function()
    coins += 250
    coinLbl.Text = "$ " .. formatCompact(coins)
    spawnFloatingPopup("+250 $", Color3.fromRGB(122, 255, 122))
end)
btnXP.MouseButton1Click:Connect(function()
    xpPct = xpPct >= 0.99 and 0.25 or math.min(1.0, xpPct + 0.15)
    TweenService:Create(xpFill, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(xpPct, 0, 1, -4) }):Play()
    xpLbl.Text = string.format("LVL 12  •  %d / 1,000 XP", math.floor(xpPct * 1000))
end)

local function setOpen(v)
    if v then
        backdrop.Visible = true
        modal.Visible = true
        modalScale.Scale = 0.65
        TweenService:Create(modalScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
    else
        local t = TweenService:Create(modalScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.65 })
        t:Play()
        t.Completed:Once(function()
            modal.Visible = false
            backdrop.Visible = false
        end)
    end
end

openBtn.MouseButton1Click:Connect(function() setOpen(not modal.Visible) end)
closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)
btnWorld.MouseButton1Click:Connect(function() setOpen(false) end)
UserInputService.InputBegan:Connect(function(inp, gp)
    if not gp and inp.KeyCode == Enum.KeyCode.F4 then
        setOpen(not modal.Visible)
    elseif not gp and (inp.KeyCode == Enum.KeyCode.F5 or inp.KeyCode == Enum.KeyCode.G) then
        showToast('LEVEL UP!  <font color="#FFE04D">+250 COINS</font>  •  NEW BADGE!')
        spawnFloatingPopup("+100 $", Color3.fromRGB(255, 228, 68), UDim2.new(0.5, -60, 0.36, 0))
    end
end)

-- ===== 7. 3D World Matching (Overhead Cartoon BillboardGui + Highlight) =====
local function attachWorldTag(char)
    local head = char:WaitForChild("Head", 5)
    if not head then return end
    local oldTag = head:FindFirstChild("CartoonDemoTag")
    if oldTag then oldTag:Destroy() end
    local bb = Instance.new("BillboardGui")
    bb.Name = "CartoonDemoTag"
    bb.Size = UDim2.fromOffset(170, 48)
    bb.StudsOffset = Vector3.new(0, 2.0, 0)
    bb.AlwaysOnTop = true
    local card = Instance.new("Frame", bb)
    card.Size = UDim2.fromScale(1, 1)
    card.BackgroundColor3 = Color3.fromRGB(130, 72, 224)
    card.BorderSizePixel = 0
    addCorner(card, 10)
    addStroke(card, Color3.new(0, 0, 0), 3, false)
    addStuds(card, Color3.fromRGB(185, 130, 255), Color3.fromRGB(92, 198, 255), 18, 2, 0.5, 10)
    local nameLbl = Instance.new("TextLabel", card)
    nameLbl.Size = UDim2.new(1, -12, 0, 24)
    nameLbl.Position = UDim2.fromOffset(6, 3)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = "★ VIP • LVL 12"
    nameLbl.TextColor3 = Color3.fromRGB(255, 228, 72)
    nameLbl.Font = Enum.Font.GothamBlack
    nameLbl.TextSize = 14
    nameLbl.ZIndex = 4
    addStroke(nameLbl, Color3.new(0, 0, 0), 2.2, true)
    local subLbl = Instance.new("TextLabel", card)
    subLbl.Size = UDim2.new(1, -12, 0, 18)
    subLbl.Position = UDim2.fromOffset(6, 25)
    subLbl.BackgroundTransparency = 1
    subLbl.Text = player.DisplayName
    subLbl.TextColor3 = Color3.new(1, 1, 1)
    subLbl.Font = Enum.Font.GothamBold
    subLbl.TextSize = 12
    subLbl.ZIndex = 4
    addStroke(subLbl, Color3.new(0, 0, 0), 2, true)
    bb.Parent = head

    local oldHL = workspace:FindFirstChild("CartoonDemoHighlight")
    if oldHL then oldHL:Destroy() end
    local hl = Instance.new("Highlight")
    hl.Name = "CartoonDemoHighlight"
    hl.Adornee = char
    hl.FillColor = Color3.fromRGB(255, 224, 96)
    hl.FillTransparency = 0.88
    hl.OutlineColor = Color3.fromRGB(255, 242, 148)
    hl.OutlineTransparency = 0.12
    hl.DepthMode = Enum.HighlightDepthMode.Occluded
    hl.Parent = workspace
end

if player.Character then task.spawn(attachWorldTag, player.Character) end
player.CharacterAdded:Connect(attachWorldTag)
