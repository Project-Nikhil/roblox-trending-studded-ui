local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("TrendingStuddedPackGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "TrendingStuddedPackGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = playerGui

local STUD_IMG = "rbxassetid://6927295847"

-- ===== Reusable Glass-Studded Helpers (Zero CanvasGroup, Zero RenderStepped!) =====
local function addCorner(i, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = i
    return c
end

local function addStroke(i, col, th, isText)
    local s = Instance.new("UIStroke")
    s.Color = col or Color3.new(0, 0, 0)
    s.Thickness = th or 3
    s.ApplyStrokeMode = isText and Enum.ApplyStrokeMode.Contextual or Enum.ApplyStrokeMode.Border
    s.LineJoinMode = Enum.LineJoinMode.Round
    s.Parent = i
    return s
end

local function addStuds(parent, c1, c2, rot, z, imgAlpha, bgAlpha, radius)
    local im = Instance.new("ImageLabel")
    im.Size = UDim2.fromScale(1, 1)
    im.BackgroundColor3 = Color3.new(1, 1, 1)
    im.BackgroundTransparency = bgAlpha or 0
    im.BorderSizePixel = 0
    im.Image = STUD_IMG
    im.ImageTransparency = imgAlpha or 0.62
    im.ScaleType = Enum.ScaleType.Tile
    im.TileSize = UDim2.fromOffset(38, 38)
    im.ZIndex = z
    if radius then addCorner(im, radius) end
    local g = Instance.new("UIGradient")
    g.Rotation = rot or 90
    g.Color = ColorSequence.new(c1, c2)
    g.Parent = im
    im.Parent = parent
    return im
end

local function attachBounce(btn, hoverS, pressS)
    local sc = Instance.new("UIScale", btn)
    local h, p = false, false
    local function upd()
        TweenService:Create(
            sc,
            TweenInfo.new(p and 0.07 or 0.15, p and Enum.EasingStyle.Quad or Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Scale = p and (pressS or 0.91) or (h and (hoverS or 1.06) or 1.0) }
        ):Play()
    end
    btn.MouseEnter:Connect(function() h = true; upd() end)
    btn.MouseLeave:Connect(function() h = false; p = false; upd() end)
    btn.MouseButton1Down:Connect(function() p = true; upd() end)
    btn.MouseButton1Up:Connect(function() p = false; upd() end)
end

local function makeBtn(parent, sz, pos, txt, c1, c2, ts, z, r)
    z = z or 40
    r = r or 8
    local b = Instance.new("TextButton")
    b.Size = sz
    b.Position = pos
    b.BackgroundColor3 = c2
    b.BorderSizePixel = 0
    b.Text = ""
    b.AutoButtonColor = false
    b.ZIndex = z
    addCorner(b, r)
    addStroke(b, Color3.new(0, 0, 0), 2.8, false)
    addStuds(b, c1, c2, 90, z + 1, 0.56, 0, r)

    local sheen = Instance.new("Frame")
    sheen.Size = UDim2.new(1, -6, 0.36, 0)
    sheen.Position = UDim2.fromOffset(3, 3)
    sheen.BackgroundColor3 = Color3.new(1, 1, 1)
    sheen.BackgroundTransparency = 0.72
    sheen.BorderSizePixel = 0
    sheen.ZIndex = z + 2
    addCorner(sheen, math.max(3, r - 2))
    sheen.Parent = b

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -6, 1, 0)
    l.Position = UDim2.fromOffset(3, 0)
    l.BackgroundTransparency = 1
    l.Text = txt
    l.TextColor3 = Color3.new(1, 1, 1)
    l.Font = Enum.Font.GothamBlack
    l.TextSize = ts or 13
    l.ZIndex = z + 3
    addStroke(l, Color3.new(0, 0, 0), 2.4, true)
    l.Parent = b

    attachBounce(b)
    b.Parent = parent
    return b, l
end

-- ===== Panel Registry & Switcher =====
local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.fromRGB(10, 14, 26)
backdrop.BackgroundTransparency = 0.48
backdrop.BorderSizePixel = 0
backdrop.Visible = false
backdrop.ZIndex = 24
backdrop.Parent = gui

local panels = {}
local activePanel = nil

local function closeAll()
    for _, entry in pairs(panels) do
        entry.frame.Visible = false
    end
    activePanel = nil
    backdrop.Visible = false
end

local function openPanel(key)
    if activePanel == key then
        closeAll()
        return
    end
    for k, entry in pairs(panels) do
        entry.frame.Visible = (k == key)
    end
    activePanel = key
    backdrop.Visible = true
    local sc = panels[key].scale
    sc.Scale = 0.68
    TweenService:Create(sc, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
end

local function createGlassWindow(key, sz, titleText, hc1, hc2, badgeText, badgeC1, badgeC2)
    local f = Instance.new("Frame")
    f.Name = "Panel_" .. key
    f.Size = sz
    f.Position = UDim2.new(0.5, -sz.X.Offset / 2, 0.5, -sz.Y.Offset / 2 + 12)
    f.BackgroundColor3 = Color3.fromRGB(224, 240, 255)
    f.BackgroundTransparency = 0.14
    f.BorderSizePixel = 0
    f.Visible = false
    f.ZIndex = 30
    addCorner(f, 14)
    addStroke(f, Color3.new(0, 0, 0), 4, false)
    addStuds(f, Color3.fromRGB(238, 248, 255), Color3.fromRGB(152, 186, 224), 90, 31, 0.52, 0.18, 14)
    local sc = Instance.new("UIScale", f)
    f.Parent = gui

    -- Vibrant Glossy Ribbon Header
    local hdr = Instance.new("Frame")
    hdr.Size = UDim2.new(1, 0, 0, 50)
    hdr.BackgroundColor3 = hc2
    hdr.BorderSizePixel = 0
    hdr.ZIndex = 34
    addCorner(hdr, 14)
    addStroke(hdr, Color3.new(0, 0, 0), 3.5, false)
    addStuds(hdr, hc1, hc2, 18, 35, 0.48, 0, 14)
    hdr.Parent = f

    -- Overlapping Header Badge (e.g. "31", Gear, Gift, etc.)
    local badge = Instance.new("Frame")
    badge.Size = UDim2.fromOffset(50, 50)
    badge.Position = UDim2.fromOffset(-12, -12)
    badge.Rotation = -8
    badge.BackgroundColor3 = badgeC2 or hc2
    badge.BorderSizePixel = 0
    badge.ZIndex = 42
    addCorner(badge, 12)
    addStroke(badge, Color3.new(0, 0, 0), 3.2, false)
    addStuds(badge, badgeC1 or hc1, badgeC2 or hc2, 135, 43, 0.48, 0, 12)
    local bLbl = Instance.new("TextLabel", badge)
    bLbl.Size = UDim2.fromScale(1, 1)
    bLbl.BackgroundTransparency = 1
    bLbl.Text = badgeText
    bLbl.TextColor3 = Color3.new(1, 1, 1)
    bLbl.Font = Enum.Font.GothamBlack
    bLbl.TextSize = 22
    bLbl.ZIndex = 45
    addStroke(bLbl, Color3.new(0, 0, 0), 2.8, true)
    badge.Parent = hdr

    local title = Instance.new("TextLabel", hdr)
    title.Size = UDim2.new(1, -110, 1, 0)
    title.Position = UDim2.fromOffset(48, 0)
    title.BackgroundTransparency = 1
    title.Text = titleText
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 23
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 40
    addStroke(title, Color3.new(0, 0, 0), 3.0, true)

    local closeB = makeBtn(hdr, UDim2.fromOffset(36, 36), UDim2.new(1, -44, 0.5, -18), "X", Color3.fromRGB(255, 112, 132), Color3.fromRGB(218, 32, 62), 18, 40, 9)
    closeB.MouseButton1Click:Connect(closeAll)

    panels[key] = { frame = f, scale = sc }
    return f
end

-- ===== Top-Center Compact Pill Switcher =====
local bar = Instance.new("Frame")
bar.Name = "TrendingPackBar"
bar.Size = UDim2.fromOffset(458, 36)
bar.Position = UDim2.new(0.5, -229, 0, 10)
bar.BackgroundColor3 = Color3.fromRGB(30, 38, 62)
bar.BackgroundTransparency = 0.16
bar.BorderSizePixel = 0
bar.ZIndex = 50
addCorner(bar, 12)
addStroke(bar, Color3.new(0, 0, 0), 3, false)
addStuds(bar, Color3.fromRGB(78, 128, 198), Color3.fromRGB(38, 52, 88), 90, 51, 0.65, 0.2, 12)
bar.Parent = gui

local tabDefs = {
    { "DAILY",    "DAILY",    Color3.fromRGB(108, 224, 255), Color3.fromRGB(36, 128, 228) },
    { "SETTINGS", "SETTINGS", Color3.fromRGB(168, 240, 255), Color3.fromRGB(64, 118, 224) },
    { "GIFT",     "GIFT",     Color3.fromRGB(238, 118, 255), Color3.fromRGB(142, 36, 212) },
    { "CONFIRM",  "CONFIRM",  Color3.fromRGB(255, 228, 86),  Color3.fromRGB(238, 126, 24) },
    { "REBIRTH",  "REBIRTH",  Color3.fromRGB(118, 248, 118), Color3.fromRGB(36, 168, 64) },
}
for i, td in ipairs(tabDefs) do
    local b = makeBtn(bar, UDim2.fromOffset(84, 26), UDim2.fromOffset(6 + (i - 1) * 90, 5), td[2], td[3], td[4], 11, 53, 7)
    b.MouseButton1Click:Connect(function() openPanel(td[1]) end)
end

-- =========================================================
-- 1. DAILY REWARDS (glass-daily.webp)
-- =========================================================
local daily = createGlassWindow(
    "DAILY", UDim2.fromOffset(590, 356), "Daily Rewards",
    Color3.fromRGB(98, 228, 255), Color3.fromRGB(28, 138, 232),
    "31", Color3.fromRGB(255, 118, 118), Color3.fromRGB(218, 36, 56)
)

local dayData = {
    { d = "DAY 1", r = "+100",    s = "CLAIM",  c1 = Color3.fromRGB(112, 232, 255), c2 = Color3.fromRGB(38, 128, 228), ic = "★" },
    { d = "DAY 2", r = "+200",    s = "LOCKED", c1 = Color3.fromRGB(122, 248, 128), c2 = Color3.fromRGB(42, 168, 62),  ic = "$" },
    { d = "DAY 3", r = "+1 SPIN", s = "LOCKED", c1 = Color3.fromRGB(255, 228, 108), c2 = Color3.fromRGB(228, 132, 24), ic = "◎" },
    { d = "DAY 4", r = "+20",     s = "LOCKED", c1 = Color3.fromRGB(212, 148, 255), c2 = Color3.fromRGB(128, 46, 212), ic = "◆" },
    { d = "DAY 5", r = "+500",    s = "LOCKED", c1 = Color3.fromRGB(255, 148, 212), c2 = Color3.fromRGB(218, 48, 142), ic = "◆" },
    { d = "DAY 6", r = "+100",    s = "LOCKED", c1 = Color3.fromRGB(255, 236, 98),  c2 = Color3.fromRGB(238, 152, 24), ic = "★" },
}

for i, dd in ipairs(dayData) do
    local x = 16 + (i - 1) * 94
    local card = Instance.new("Frame", daily)
    card.Size = UDim2.fromOffset(88, 138)
    card.Position = UDim2.fromOffset(x, 66)
    card.BackgroundColor3 = dd.c2
    card.BorderSizePixel = 0
    card.ZIndex = 34
    addCorner(card, 10)
    addStroke(card, Color3.new(0, 0, 0), 3, false)
    addStuds(card, dd.c1, dd.c2, 135, 35, 0.50, 0, 10)

    local dl = Instance.new("TextLabel", card)
    dl.Size = UDim2.new(1, 0, 0, 22)
    dl.Position = UDim2.fromOffset(0, 4)
    dl.BackgroundTransparency = 1
    dl.Text = dd.d
    dl.TextColor3 = Color3.fromRGB(255, 244, 148)
    dl.Font = Enum.Font.GothamBlack
    dl.TextSize = 13
    dl.ZIndex = 38
    addStroke(dl, Color3.new(0, 0, 0), 2.2, true)

    local ic = Instance.new("TextLabel", card)
    ic.Size = UDim2.new(1, 0, 0, 44)
    ic.Position = UDim2.fromOffset(0, 30)
    ic.BackgroundTransparency = 1
    ic.Text = dd.ic
    ic.TextColor3 = Color3.new(1, 1, 1)
    ic.Font = Enum.Font.GothamBlack
    ic.TextSize = 34
    ic.ZIndex = 38
    addStroke(ic, Color3.new(0, 0, 0), 2.8, true)

    local rw = Instance.new("TextLabel", card)
    rw.Size = UDim2.new(1, 0, 0, 20)
    rw.Position = UDim2.fromOffset(0, 76)
    rw.BackgroundTransparency = 1
    rw.Text = dd.r
    rw.TextColor3 = Color3.new(1, 1, 1)
    rw.Font = Enum.Font.GothamBlack
    rw.TextSize = 13
    rw.ZIndex = 38
    addStroke(rw, Color3.new(0, 0, 0), 2.2, true)

    local btn, bl = makeBtn(
        card, UDim2.new(1, -12, 0, 28), UDim2.new(0, 6, 1, -34), dd.s,
        dd.s == "CLAIM" and Color3.fromRGB(118, 252, 92) or Color3.fromRGB(152, 162, 178),
        dd.s == "CLAIM" and Color3.fromRGB(36, 172, 48) or Color3.fromRGB(82, 92, 108),
        11, 39, 7
    )
    if dd.s == "CLAIM" then
        btn.MouseButton1Click:Connect(function()
            bl.Text = "CLAIMED"
        end)
    end
end

-- DAY 7 OP! Wide Hero Card
local d7 = Instance.new("Frame", daily)
d7.Size = UDim2.fromOffset(558, 86)
d7.Position = UDim2.fromOffset(16, 214)
d7.BackgroundColor3 = Color3.fromRGB(48, 178, 72)
d7.BorderSizePixel = 0
d7.ZIndex = 34
addCorner(d7, 12)
addStroke(d7, Color3.new(0, 0, 0), 3.4, false)
addStuds(d7, Color3.fromRGB(128, 252, 118), Color3.fromRGB(28, 148, 118), 18, 35, 0.48, 0, 12)

local d7Title = Instance.new("TextLabel", d7)
d7Title.Size = UDim2.fromOffset(280, 34)
d7Title.Position = UDim2.fromOffset(22, 12)
d7Title.BackgroundTransparency = 1
d7Title.RichText = true
d7Title.Text = 'DAY 7  <font color="#FFE04D">OP! +1000</font>'
d7Title.TextColor3 = Color3.new(1, 1, 1)
d7Title.Font = Enum.Font.GothamBlack
d7Title.TextSize = 26
d7Title.TextXAlignment = Enum.TextXAlignment.Left
d7Title.ZIndex = 38
addStroke(d7Title, Color3.new(0, 0, 0), 3.0, true)

local d7Sub = Instance.new("TextLabel", d7)
d7Sub.Size = UDim2.fromOffset(280, 22)
d7Sub.Position = UDim2.fromOffset(24, 48)
d7Sub.BackgroundTransparency = 1
d7Sub.Text = "LIMITED MYTHIC BUNDLE + GEMS"
d7Sub.TextColor3 = Color3.fromRGB(238, 255, 228)
d7Sub.Font = Enum.Font.GothamBlack
d7Sub.TextSize = 12
d7Sub.TextXAlignment = Enum.TextXAlignment.Left
d7Sub.ZIndex = 38
addStroke(d7Sub, Color3.new(0, 0, 0), 2.0, true)

makeBtn(d7, UDim2.fromOffset(132, 42), UDim2.new(1, -148, 0.5, -21), "LOCKED", Color3.fromRGB(152, 162, 178), Color3.fromRGB(82, 92, 108), 15, 39, 9)

-- Streak Progress Bar
local stTrack = Instance.new("Frame", daily)
stTrack.Size = UDim2.fromOffset(558, 26)
stTrack.Position = UDim2.fromOffset(16, 314)
stTrack.BackgroundColor3 = Color3.fromRGB(36, 48, 72)
stTrack.BorderSizePixel = 0
stTrack.ZIndex = 34
addCorner(stTrack, 13)
addStroke(stTrack, Color3.new(0, 0, 0), 2.8, false)
local stFill = Instance.new("Frame", stTrack)
stFill.Size = UDim2.new(0.18, 0, 1, -4)
stFill.Position = UDim2.fromOffset(2, 2)
stFill.BackgroundColor3 = Color3.fromRGB(255, 212, 48)
stFill.BorderSizePixel = 0
stFill.ZIndex = 35
addCorner(stFill, 11)
local stLbl = Instance.new("TextLabel", stTrack)
stLbl.Size = UDim2.fromScale(1, 1)
stLbl.BackgroundTransparency = 1
stLbl.Text = "1 / 7 DAYS   •   REWARD READY!"
stLbl.TextColor3 = Color3.new(1, 1, 1)
stLbl.Font = Enum.Font.GothamBlack
stLbl.TextSize = 12.5
stLbl.ZIndex = 38
addStroke(stLbl, Color3.new(0, 0, 0), 2.2, true)

-- =========================================================
-- 2. SETTINGS (glass-settings.webp — segmented volume steppers!)
-- =========================================================
local settings = createGlassWindow(
    "SETTINGS", UDim2.fromOffset(510, 294), "Settings",
    Color3.fromRGB(168, 240, 255), Color3.fromRGB(58, 132, 232),
    "⚙", Color3.fromRGB(132, 224, 255), Color3.fromRGB(48, 112, 188)
)

local function makeToggleRow(y, label, c1, c2)
    local row = Instance.new("Frame", settings)
    row.Size = UDim2.fromOffset(474, 42)
    row.Position = UDim2.fromOffset(18, y)
    row.BackgroundColor3 = c2
    row.BorderSizePixel = 0
    row.ZIndex = 34
    addCorner(row, 10)
    addStroke(row, Color3.new(0, 0, 0), 3, false)
    addStuds(row, c1, c2, 90, 35, 0.56, 0, 10)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.fromOffset(220, 42)
    lbl.Position = UDim2.fromOffset(18, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 17
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 38
    addStroke(lbl, Color3.new(0, 0, 0), 2.4, true)

    local on = true
    local btn, bl = makeBtn(row, UDim2.fromOffset(92, 30), UDim2.new(1, -102, 0.5, -15), "ON", Color3.fromRGB(118, 252, 92), Color3.fromRGB(38, 178, 48), 14, 39, 8)
    btn.MouseButton1Click:Connect(function()
        on = not on
        bl.Text = on and "ON" or "OFF"
    end)
end

local function makeStepperRow(y, label, c1, c2, initial)
    local row = Instance.new("Frame", settings)
    row.Size = UDim2.fromOffset(474, 42)
    row.Position = UDim2.fromOffset(18, y)
    row.BackgroundColor3 = c2
    row.BorderSizePixel = 0
    row.ZIndex = 34
    addCorner(row, 10)
    addStroke(row, Color3.new(0, 0, 0), 3, false)
    addStuds(row, c1, c2, 90, 35, 0.56, 0, 10)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.fromOffset(195, 42)
    lbl.Position = UDim2.fromOffset(18, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 16
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 38
    addStroke(lbl, Color3.new(0, 0, 0), 2.4, true)

    local val = initial or 4
    local segs = {}
    local holder = Instance.new("Frame", row)
    holder.Size = UDim2.fromOffset(132, 26)
    holder.Position = UDim2.new(1, -182, 0.5, -13)
    holder.BackgroundColor3 = Color3.fromRGB(22, 28, 44)
    holder.BorderSizePixel = 0
    holder.ZIndex = 37
    addCorner(holder, 7)
    addStroke(holder, Color3.new(0, 0, 0), 2.4, false)

    for i = 1, 6 do
        local s = Instance.new("Frame", holder)
        s.Size = UDim2.fromOffset(18, 18)
        s.Position = UDim2.fromOffset(4 + (i - 1) * 21, 4)
        s.BackgroundColor3 = i <= val and Color3.fromRGB(98, 244, 72) or Color3.fromRGB(58, 66, 86)
        s.BorderSizePixel = 0
        s.ZIndex = 39
        addCorner(s, 4)
        segs[i] = s
    end
    local function refresh()
        for i = 1, 6 do
            segs[i].BackgroundColor3 = i <= val and Color3.fromRGB(98, 244, 72) or Color3.fromRGB(58, 66, 86)
        end
    end

    local minus = makeBtn(row, UDim2.fromOffset(30, 28), UDim2.new(1, -218, 0.5, -14), "-", Color3.fromRGB(255, 118, 132), Color3.fromRGB(218, 36, 58), 16, 39, 7)
    local plus  = makeBtn(row, UDim2.fromOffset(30, 28), UDim2.new(1, -44, 0.5, -14),  "+", Color3.fromRGB(118, 252, 92),  Color3.fromRGB(38, 178, 48), 16, 39, 7)
    minus.MouseButton1Click:Connect(function() val = math.max(0, val - 1); refresh() end)
    plus.MouseButton1Click:Connect(function() val = math.min(6, val + 1); refresh() end)
end

makeToggleRow(68,  "♪  Music",         Color3.fromRGB(255, 148, 198), Color3.fromRGB(192, 62, 132))
makeStepperRow(120, "♫  Music Volume", Color3.fromRGB(255, 224, 112), Color3.fromRGB(212, 128, 34), 4)
makeToggleRow(172, "◉  Sound Effects", Color3.fromRGB(128, 228, 255), Color3.fromRGB(48, 128, 212))
makeStepperRow(224, "◈  SFX Volume",   Color3.fromRGB(198, 148, 255), Color3.fromRGB(112, 58, 204), 5)

-- =========================================================
-- 3. SEND A GIFT (24dm1n.webp / n2Xrlt.webp)
-- =========================================================
local gift = createGlassWindow(
    "GIFT", UDim2.fromOffset(470, 316), "Send a Gift",
    Color3.fromRGB(248, 118, 255), Color3.fromRGB(148, 32, 224),
    "★", Color3.fromRGB(255, 214, 72), Color3.fromRGB(238, 122, 24)
)

local qLbl = Instance.new("TextLabel", gift)
qLbl.Size = UDim2.new(1, -36, 0, 22)
qLbl.Position = UDim2.fromOffset(18, 60)
qLbl.BackgroundTransparency = 1
qLbl.Text = "Who are you sending this gift to?"
qLbl.TextColor3 = Color3.fromRGB(255, 242, 132)
qLbl.Font = Enum.Font.GothamBlack
qLbl.TextSize = 15
qLbl.TextXAlignment = Enum.TextXAlignment.Left
qLbl.ZIndex = 36
addStroke(qLbl, Color3.new(0, 0, 0), 2.4, true)

local sBox = Instance.new("TextBox", gift)
sBox.Size = UDim2.fromOffset(434, 34)
sBox.Position = UDim2.fromOffset(18, 88)
sBox.BackgroundColor3 = Color3.fromRGB(34, 38, 56)
sBox.TextColor3 = Color3.new(1, 1, 1)
sBox.PlaceholderText = "Search players..."
sBox.Text = ""
sBox.Font = Enum.Font.GothamBold
sBox.TextSize = 14
sBox.ClearTextOnFocus = false
sBox.ZIndex = 36
addCorner(sBox, 9)
addStroke(sBox, Color3.new(0, 0, 0), 2.8, false)

local samplePlayers = {
    { n = player.DisplayName, u = "@" .. player.Name, col = Color3.fromRGB(118, 218, 255) },
    { n = "Alba",  u = "@AlbaRBLX",  col = Color3.fromRGB(255, 168, 212) },
    { n = "Bruno", u = "@BrunoRBLX", col = Color3.fromRGB(148, 242, 162) },
}

for i, sp in ipairs(samplePlayers) do
    local row = Instance.new("Frame", gift)
    row.Size = UDim2.fromOffset(434, 52)
    row.Position = UDim2.fromOffset(18, 134 + (i - 1) * 58)
    row.BackgroundColor3 = Color3.fromRGB(48, 54, 78)
    row.BorderSizePixel = 0
    row.ZIndex = 35
    addCorner(row, 10)
    addStroke(row, Color3.new(0, 0, 0), 2.8, false)
    addStuds(row, Color3.fromRGB(76, 86, 118), Color3.fromRGB(44, 50, 74), 90, 36, 0.58, 0, 10)

    local av = Instance.new("Frame", row)
    av.Size = UDim2.fromOffset(38, 38)
    av.Position = UDim2.fromOffset(8, 7)
    av.BackgroundColor3 = sp.col
    av.BorderSizePixel = 0
    av.ZIndex = 38
    addCorner(av, 19)
    addStroke(av, Color3.new(0, 0, 0), 2.2, false)

    local nl = Instance.new("TextLabel", row)
    nl.Size = UDim2.fromOffset(220, 24)
    nl.Position = UDim2.fromOffset(56, 6)
    nl.BackgroundTransparency = 1
    nl.Text = sp.n
    nl.TextColor3 = Color3.new(1, 1, 1)
    nl.Font = Enum.Font.GothamBlack
    nl.TextSize = 15
    nl.TextXAlignment = Enum.TextXAlignment.Left
    nl.ZIndex = 38
    addStroke(nl, Color3.new(0, 0, 0), 2.2, true)

    local ul = Instance.new("TextLabel", row)
    ul.Size = UDim2.fromOffset(220, 18)
    ul.Position = UDim2.fromOffset(56, 28)
    ul.BackgroundTransparency = 1
    ul.Text = sp.u
    ul.TextColor3 = Color3.fromRGB(198, 212, 238)
    ul.Font = Enum.Font.GothamBold
    ul.TextSize = 12
    ul.TextXAlignment = Enum.TextXAlignment.Left
    ul.ZIndex = 38

    local selBtn, selLbl = makeBtn(row, UDim2.fromOffset(102, 32), UDim2.new(1, -112, 0.5, -16), "SELECT", Color3.fromRGB(238, 132, 255), Color3.fromRGB(132, 36, 218), 13, 39, 8)
    selBtn.MouseButton1Click:Connect(function()
        selLbl.Text = "SENT!"
    end)
end

-- =========================================================
-- 4. CONFIRM DIALOG (gallery-1781376822731-403.webp)
-- =========================================================
local confirm = createGlassWindow(
    "CONFIRM", UDim2.fromOffset(440, 216), "Confirm",
    Color3.fromRGB(98, 224, 255), Color3.fromRGB(24, 148, 212),
    "?", Color3.fromRGB(255, 228, 72), Color3.fromRGB(238, 128, 24)
)

local cMsg = Instance.new("TextLabel", confirm)
cMsg.Size = UDim2.new(1, -48, 0, 74)
cMsg.Position = UDim2.fromOffset(24, 62)
cMsg.BackgroundTransparency = 1
cMsg.RichText = true
cMsg.TextWrapped = true
cMsg.Text = 'Would you like to sell your\n<font color="#FFE04D">Galaxy Crown</font> for <font color="#7CFF7C">$1,000,067</font>?'
cMsg.TextColor3 = Color3.new(1, 1, 1)
cMsg.Font = Enum.Font.GothamBlack
cMsg.TextSize = 18
cMsg.ZIndex = 36
addStroke(cMsg, Color3.new(0, 0, 0), 2.8, true)

makeBtn(confirm, UDim2.fromOffset(172, 46), UDim2.fromOffset(36, 148), "CONFIRM", Color3.fromRGB(255, 244, 92), Color3.fromRGB(238, 168, 22), 18, 39, 10).MouseButton1Click:Connect(closeAll)
makeBtn(confirm, UDim2.fromOffset(172, 46), UDim2.fromOffset(232, 148), "CANCEL", Color3.fromRGB(255, 112, 132), Color3.fromRGB(218, 32, 58), 18, 39, 10).MouseButton1Click:Connect(closeAll)

-- =========================================================
-- 5. REBIRTH (gallery-1781376824418-628.webp)
-- =========================================================
local rebirth = createGlassWindow(
    "REBIRTH", UDim2.fromOffset(480, 294), "Rebirth",
    Color3.fromRGB(118, 248, 148), Color3.fromRGB(28, 152, 198),
    "↻", Color3.fromRGB(212, 118, 255), Color3.fromRGB(122, 36, 218)
)

local function makeRebCard(x, titleTxt, multTxt, c1, c2)
    local card = Instance.new("Frame", rebirth)
    card.Size = UDim2.fromOffset(180, 112)
    card.Position = UDim2.fromOffset(x, 66)
    card.BackgroundColor3 = c2
    card.BorderSizePixel = 0
    card.ZIndex = 34
    addCorner(card, 12)
    addStroke(card, Color3.new(0, 0, 0), 3, false)
    addStuds(card, c1, c2, 135, 35, 0.52, 0, 12)
    local t = Instance.new("TextLabel", card)
    t.Size = UDim2.new(1, 0, 0, 26)
    t.Position = UDim2.fromOffset(0, 10)
    t.BackgroundTransparency = 1
    t.Text = titleTxt
    t.TextColor3 = Color3.new(1, 1, 1)
    t.Font = Enum.Font.GothamBlack
    t.TextSize = 15
    t.ZIndex = 38
    addStroke(t, Color3.new(0, 0, 0), 2.4, true)
    local m = Instance.new("TextLabel", card)
    m.Size = UDim2.new(1, 0, 0, 42)
    m.Position = UDim2.fromOffset(0, 46)
    m.BackgroundTransparency = 1
    m.Text = multTxt
    m.TextColor3 = Color3.fromRGB(255, 242, 108)
    m.Font = Enum.Font.GothamBlack
    m.TextSize = 23
    m.ZIndex = 38
    addStroke(m, Color3.new(0, 0, 0), 2.8, true)
end

makeRebCard(22,  "Rebirth 0 (Before)", "1.0x Cash", Color3.fromRGB(168, 198, 224), Color3.fromRGB(78, 102, 134))
makeRebCard(278, "Rebirth 1 (After)",  "1.5x Cash", Color3.fromRGB(118, 252, 148), Color3.fromRGB(36, 168, 92))

local arrow = Instance.new("TextLabel", rebirth)
arrow.Size = UDim2.fromOffset(64, 52)
arrow.Position = UDim2.fromOffset(208, 96)
arrow.BackgroundTransparency = 1
arrow.Text = "➜"
arrow.TextColor3 = Color3.fromRGB(108, 252, 92)
arrow.Font = Enum.Font.GothamBlack
arrow.TextSize = 42
arrow.ZIndex = 40
addStroke(arrow, Color3.new(0, 0, 0), 3.2, true)

-- Cash Requirement Bar
local rbTrack = Instance.new("Frame", rebirth)
rbTrack.Size = UDim2.fromOffset(436, 26)
rbTrack.Position = UDim2.fromOffset(22, 192)
rbTrack.BackgroundColor3 = Color3.fromRGB(26, 32, 48)
rbTrack.BorderSizePixel = 0
rbTrack.ZIndex = 34
addCorner(rbTrack, 13)
addStroke(rbTrack, Color3.new(0, 0, 0), 2.8, false)
local rbFill = Instance.new("Frame", rbTrack)
rbFill.Size = UDim2.new(0.62, 0, 1, -4)
rbFill.Position = UDim2.fromOffset(2, 2)
rbFill.BackgroundColor3 = Color3.fromRGB(255, 208, 42)
rbFill.BorderSizePixel = 0
rbFill.ZIndex = 35
addCorner(rbFill, 11)
local rbLbl = Instance.new("TextLabel", rbTrack)
rbLbl.Size = UDim2.fromScale(1, 1)
rbLbl.BackgroundTransparency = 1
rbLbl.Text = "$62 / $100 Cash"
rbLbl.TextColor3 = Color3.new(1, 1, 1)
rbLbl.Font = Enum.Font.GothamBlack
rbLbl.TextSize = 13
rbLbl.ZIndex = 38
addStroke(rbLbl, Color3.new(0, 0, 0), 2.2, true)

makeBtn(rebirth, UDim2.fromOffset(208, 46), UDim2.fromOffset(22, 230),  "REBIRTH",      Color3.fromRGB(118, 252, 92),  Color3.fromRGB(36, 178, 48),  17, 39, 10)
makeBtn(rebirth, UDim2.fromOffset(208, 46), UDim2.fromOffset(250, 230), "SKIP REBIRTH", Color3.fromRGB(255, 118, 238), Color3.fromRGB(188, 36, 192), 16, 39, 10)

-- Hotkey F6 opens/cycles Daily Rewards
UserInputService.InputBegan:Connect(function(inp, gp)
    if not gp and inp.KeyCode == Enum.KeyCode.F6 then
        if activePanel then closeAll() else openPanel("DAILY") end
    end
end)
