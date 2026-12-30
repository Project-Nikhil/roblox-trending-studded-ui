-- BirthdayAdminClient.luau
-- Place as a LocalScript inside StarterPlayer -> StarterPlayerScripts
-- Pair with BirthdayAdminServer.luau inside ServerScriptService
-- Side-Menu Studded Glossy Cartoon Admin Panel (F2 or right-side ADMIN button)
-- Tabs: MAIN | WEATHER (timed 5 AM Blue Hour) | ANNOUNCE

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local isAllowed = RunService:IsStudio() or (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId)
local remote = ReplicatedStorage:WaitForChild("BirthdayAdminRemote")

local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("BirthdayAdminGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BirthdayAdminGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = playerGui

local STUD_IMG = "rbxassetid://6927295847"

local function addCorner(i, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = i
end

local function addStroke(i, c, th, isText)
	local s = Instance.new("UIStroke")
	s.Color = c or Color3.new(0, 0, 0)
	s.Thickness = th or 3
	s.ApplyStrokeMode = isText and Enum.ApplyStrokeMode.Contextual or Enum.ApplyStrokeMode.Border
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = i
end

local function addStuds(p, c1, c2, rot, z, r)
	local im = Instance.new("ImageLabel")
	im.Size = UDim2.fromScale(1, 1)
	im.BackgroundColor3 = Color3.new(1, 1, 1)
	im.BorderSizePixel = 0
	im.Image = STUD_IMG
	im.ImageTransparency = 0.56
	im.ScaleType = Enum.ScaleType.Tile
	im.TileSize = UDim2.fromOffset(38, 38)
	im.ZIndex = z
	if r then addCorner(im, r) end
	local g = Instance.new("UIGradient")
	g.Rotation = rot or 90
	g.Color = ColorSequence.new(c1, c2)
	g.Parent = im
	im.Parent = p
	return im
end

local function attachBounce(b)
	local sc = Instance.new("UIScale", b)
	local h, pr = false, false
	local function upd()
		TweenService:Create(
			sc,
			TweenInfo.new(pr and 0.07 or 0.16, pr and Enum.EasingStyle.Quad or Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = pr and 0.90 or (h and 1.06 or 1.0) }
		):Play()
	end
	b.MouseEnter:Connect(function() h = true; upd() end)
	b.MouseLeave:Connect(function() h = false; pr = false; upd() end)
	b.MouseButton1Down:Connect(function() pr = true; upd() end)
	b.MouseButton1Up:Connect(function() pr = false; upd() end)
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
	addStroke(b, Color3.new(0, 0, 0), 3, false)
	local studs = addStuds(b, c1, c2, 90, z + 1, r)

	local sheen = Instance.new("Frame")
	sheen.Size = UDim2.new(1, -6, 0.35, 0)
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
	l.TextSize = ts or 12
	l.ZIndex = z + 3
	addStroke(l, Color3.new(0, 0, 0), 2.2, true)
	l.Parent = b

	attachBounce(b)
	b.Parent = parent
	return b, l, studs
end

-- ===== Broadcast Announcement Banner (visible to ALL players!) =====
local annBanner = Instance.new("Frame", gui)
annBanner.Size = UDim2.fromOffset(440, 56)
annBanner.Position = UDim2.new(0.5, -220, 0, -76)
annBanner.BackgroundColor3 = Color3.fromRGB(50, 50, 72)
annBanner.BorderSizePixel = 0
annBanner.Visible = false
annBanner.ZIndex = 70
addCorner(annBanner, 12)
addStroke(annBanner, Color3.new(0, 0, 0), 3.5, false)
addStuds(annBanner, Color3.fromRGB(198, 128, 255), Color3.fromRGB(88, 198, 255), 0, 71, 12)
local annLbl = Instance.new("TextLabel", annBanner)
annLbl.Size = UDim2.new(1, -24, 1, 0)
annLbl.Position = UDim2.fromOffset(12, 0)
annLbl.BackgroundTransparency = 1
annLbl.TextColor3 = Color3.new(1, 1, 1)
annLbl.Font = Enum.Font.GothamBlack
annLbl.TextSize = 15
annLbl.TextWrapped = true
annLbl.ZIndex = 73
addStroke(annLbl, Color3.new(0, 0, 0), 2.4, true)

local weatherEndAt = 0
local weatherOn = false

remote.OnClientEvent:Connect(function(kind, a, b)
	if kind == "ANNOUNCE_SHOW" then
		annLbl.Text = tostring(a) .. ": " .. tostring(b)
		annBanner.Visible = true
		annBanner.Position = UDim2.new(0.5, -220, 0, -76)
		TweenService:Create(annBanner, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, -220, 0, 54) }):Play()
		task.delay(4.8, function()
			local t = TweenService:Create(annBanner, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0.5, -220, 0, -76) })
			t:Play()
			t.Completed:Once(function() annBanner.Visible = false end)
		end)
	elseif kind == "WEATHER_STATE" then
		weatherOn = (a == true)
		weatherEndAt = tonumber(b) or 0
	end
end)

if not isAllowed then return end

local openBtn = makeBtn(
	gui, UDim2.fromOffset(74, 70), UDim2.new(1, -90, 0.5, -35),
	"ADMIN", Color3.fromRGB(115, 225, 255), Color3.fromRGB(145, 75, 235), 14, 25, 12
)

local panel = Instance.new("Frame", gui)
panel.Size = UDim2.fromOffset(506, 336)
panel.Position = UDim2.new(0.5, -253, 0.5, -168)
panel.BackgroundColor3 = Color3.fromRGB(36, 40, 58)
panel.BorderSizePixel = 0
panel.Visible = false
panel.ZIndex = 30
addCorner(panel, 14)
addStroke(panel, Color3.new(0, 0, 0), 4, false)
addStuds(panel, Color3.fromRGB(58, 62, 88), Color3.fromRGB(30, 32, 48), 90, 31, 14)
local pScale = Instance.new("UIScale", panel)

local header = Instance.new("Frame", panel)
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(130, 72, 224)
header.BorderSizePixel = 0
header.ZIndex = 34
addCorner(header, 14)
addStroke(header, Color3.new(0, 0, 0), 3.5, false)
addStuds(header, Color3.fromRGB(192, 128, 255), Color3.fromRGB(92, 198, 255), 0, 35, 14)
local hTitle = Instance.new("TextLabel", header)
hTitle.Size = UDim2.new(1, -100, 1, 0)
hTitle.Position = UDim2.fromOffset(16, 0)
hTitle.BackgroundTransparency = 1
hTitle.RichText = true
hTitle.Text = 'ADMIN <font color="#FFE04D">PANEL</font>'
hTitle.TextColor3 = Color3.new(1, 1, 1)
hTitle.TextXAlignment = Enum.TextXAlignment.Left
hTitle.Font = Enum.Font.GothamBlack
hTitle.TextSize = 20
hTitle.ZIndex = 38
addStroke(hTitle, Color3.new(0, 0, 0), 2.8, true)

local closeBtn = makeBtn(header, UDim2.fromOffset(34, 34), UDim2.new(1, -42, 0.5, -17), "X", Color3.fromRGB(255, 102, 118), Color3.fromRGB(208, 32, 48), 16, 39, 9)

-- ===== LEFT VERTICAL SIDE MENU =====
local sidebar = Instance.new("Frame", panel)
sidebar.Size = UDim2.fromOffset(118, 266)
sidebar.Position = UDim2.fromOffset(12, 58)
sidebar.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 34
addCorner(sidebar, 10)
addStroke(sidebar, Color3.new(0, 0, 0), 3, false)

local contentArea = Instance.new("Frame", panel)
contentArea.Size = UDim2.fromOffset(354, 266)
contentArea.Position = UDim2.fromOffset(140, 58)
contentArea.BackgroundTransparency = 1
contentArea.ZIndex = 34

local pages = {}
local tabBtns = {}

local function switchTab(key)
	for k, pg in pairs(pages) do
		pg.Visible = (k == key)
	end
	for k, tb in pairs(tabBtns) do
		local g = tb.studs:FindFirstChildOfClass("UIGradient")
		if g then
			if k == key then
				g.Color = ColorSequence.new(tb.ac1, tb.ac2)
			else
				g.Color = ColorSequence.new(Color3.fromRGB(92, 98, 128), Color3.fromRGB(52, 56, 78))
			end
		end
	end
end

local tabDefs = {
	{ key = "MAIN",     label = "MAIN",     c1 = Color3.fromRGB(115, 212, 255), c2 = Color3.fromRGB(42, 118, 224) },
	{ key = "WEATHER",  label = "WEATHER",  c1 = Color3.fromRGB(98, 178, 255),  c2 = Color3.fromRGB(38, 76, 198)  },
	{ key = "ANNOUNCE", label = "ANNOUNCE", c1 = Color3.fromRGB(238, 128, 255), c2 = Color3.fromRGB(132, 42, 218) },
}

for i, td in ipairs(tabDefs) do
	local b, _, st = makeBtn(
		sidebar, UDim2.fromOffset(98, 42), UDim2.fromOffset(10, 12 + (i - 1) * 52),
		td.label, td.c1, td.c2, 12, 36, 9
	)
	tabBtns[td.key] = { btn = b, studs = st, ac1 = td.c1, ac2 = td.c2 }
	b.MouseButton1Click:Connect(function() switchTab(td.key) end)

	local p = Instance.new("Frame", contentArea)
	p.Size = UDim2.fromScale(1, 1)
	p.BackgroundTransparency = 1
	p.Visible = false
	p.ZIndex = 35
	pages[td.key] = p
end

local sideHint = Instance.new("TextLabel", sidebar)
sideHint.Size = UDim2.new(1, -12, 0, 34)
sideHint.Position = UDim2.fromOffset(6, 224)
sideHint.BackgroundTransparency = 1
sideHint.Text = "F2 to Toggle\nOwner Only"
sideHint.TextColor3 = Color3.fromRGB(148, 162, 192)
sideHint.Font = Enum.Font.GothamBold
sideHint.TextSize = 10.5
sideHint.ZIndex = 36

-- ===== TAB 1: MAIN =====
local mPage = pages.MAIN
local flyOn = false
local flyBtn, flyLbl = makeBtn(mPage, UDim2.fromOffset(110, 42), UDim2.fromOffset(0, 6),   "FLY: OFF",   Color3.fromRGB(115, 204, 255), Color3.fromRGB(42, 118, 218), 12, 38, 8)
makeBtn(mPage, UDim2.fromOffset(110, 42), UDim2.fromOffset(122, 6),  "SPEED x2",   Color3.fromRGB(108, 248, 88),  Color3.fromRGB(42, 175, 46),  12, 38, 8).MouseButton1Click:Connect(function() remote:FireServer("SPEED", 36) end)
makeBtn(mPage, UDim2.fromOffset(110, 42), UDim2.fromOffset(244, 6),  "NORMAL SPD", Color3.fromRGB(148, 138, 186), Color3.fromRGB(74, 68, 102),  11, 38, 8).MouseButton1Click:Connect(function() remote:FireServer("SPEED", 16) end)

makeBtn(mPage, UDim2.fromOffset(110, 42), UDim2.fromOffset(0, 62),   "HEAL",       Color3.fromRGB(255, 168, 212), Color3.fromRGB(218, 88, 152), 12, 38, 8).MouseButton1Click:Connect(function() remote:FireServer("HEAL") end)
makeBtn(mPage, UDim2.fromOffset(110, 42), UDim2.fromOffset(122, 62), "RESPAWN",    Color3.fromRGB(255, 218, 92),  Color3.fromRGB(218, 126, 28), 12, 38, 8).MouseButton1Click:Connect(function() remote:FireServer("RESPAWN") end)
makeBtn(mPage, UDim2.fromOffset(110, 42), UDim2.fromOffset(244, 62), "TP STAGE",   Color3.fromRGB(192, 124, 255), Color3.fromRGB(118, 52, 208), 12, 38, 8).MouseButton1Click:Connect(function() remote:FireServer("TP_STAGE") end)

makeBtn(mPage, UDim2.fromOffset(171, 44), UDim2.fromOffset(0, 122),  "VIP SKY LOUNGE", Color3.fromRGB(255, 236, 98), Color3.fromRGB(238, 148, 24), 12, 38, 8).MouseButton1Click:Connect(function() remote:FireServer("TP_VIP") end)
makeBtn(mPage, UDim2.fromOffset(171, 44), UDim2.fromOffset(183, 122), "CAKE PLAZA",     Color3.fromRGB(88, 248, 188), Color3.fromRGB(28, 148, 132), 12, 38, 8).MouseButton1Click:Connect(function() remote:FireServer("TP_CAKE") end)

-- ===== TAB 2: WEATHER (ADMIN-ONLY 5 AM BLUE HOUR) =====
local wPage = pages.WEATHER
local wStatusCard = Instance.new("Frame", wPage)
wStatusCard.Size = UDim2.fromOffset(354, 62)
wStatusCard.Position = UDim2.fromOffset(0, 6)
wStatusCard.BackgroundColor3 = Color3.fromRGB(22, 34, 62)
wStatusCard.BorderSizePixel = 0
wStatusCard.ZIndex = 36
addCorner(wStatusCard, 10)
addStroke(wStatusCard, Color3.new(0, 0, 0), 3, false)
addStuds(wStatusCard, Color3.fromRGB(56, 92, 168), Color3.fromRGB(26, 42, 82), 90, 37, 10)

local wTitle = Instance.new("TextLabel", wStatusCard)
wTitle.Size = UDim2.new(1, -20, 0, 26)
wTitle.Position = UDim2.fromOffset(10, 6)
wTitle.BackgroundTransparency = 1
wTitle.Text = "5 AM BLUE HOUR (SERVER-WIDE)"
wTitle.TextColor3 = Color3.fromRGB(142, 212, 255)
wTitle.Font = Enum.Font.GothamBlack
wTitle.TextSize = 14
wTitle.ZIndex = 39
addStroke(wTitle, Color3.new(0, 0, 0), 2.2, true)

local wTimer = Instance.new("TextLabel", wStatusCard)
wTimer.Size = UDim2.new(1, -20, 0, 24)
wTimer.Position = UDim2.fromOffset(10, 32)
wTimer.BackgroundTransparency = 1
wTimer.Text = "Status: Normal Party Lighting"
wTimer.TextColor3 = Color3.new(1, 1, 1)
wTimer.Font = Enum.Font.GothamBold
wTimer.TextSize = 12
wTimer.ZIndex = 39
addStroke(wTimer, Color3.new(0, 0, 0), 1.8, true)

local selectedDur = 180
local durChoices = {
	{ label = "1 MIN",  sec = 60 },
	{ label = "3 MIN",  sec = 180 },
	{ label = "5 MIN",  sec = 300 },
	{ label = "10 MIN", sec = 600 },
}
local durStuds = {}
for i, dc in ipairs(durChoices) do
	local b, _, st = makeBtn(
		wPage, UDim2.fromOffset(82, 38), UDim2.fromOffset((i - 1) * 90, 106),
		dc.label,
		dc.sec == selectedDur and Color3.fromRGB(115, 212, 255) or Color3.fromRGB(122, 128, 158),
		dc.sec == selectedDur and Color3.fromRGB(42, 108, 224) or Color3.fromRGB(62, 66, 88),
		12, 38, 8
	)
	durStuds[dc.sec] = st
	b.MouseButton1Click:Connect(function()
		selectedDur = dc.sec
		for sec, sImg in pairs(durStuds) do
			local g = sImg:FindFirstChildOfClass("UIGradient")
			if g then
				g.Color = sec == selectedDur
					and ColorSequence.new(Color3.fromRGB(115, 212, 255), Color3.fromRGB(42, 108, 224))
					or ColorSequence.new(Color3.fromRGB(122, 128, 158), Color3.fromRGB(62, 66, 88))
			end
		end
	end)
end

makeBtn(wPage, UDim2.fromOffset(354, 48), UDim2.fromOffset(0, 162), "TRIGGER 5 AM BLUE HOUR", Color3.fromRGB(98, 186, 255), Color3.fromRGB(32, 68, 188), 15, 38, 10).MouseButton1Click:Connect(function()
	remote:FireServer("WEATHER_BLUE5AM", selectedDur)
end)
makeBtn(wPage, UDim2.fromOffset(354, 38), UDim2.fromOffset(0, 220), "END WEATHER & RESTORE LIGHTS", Color3.fromRGB(255, 118, 134), Color3.fromRGB(198, 32, 52), 12, 38, 9).MouseButton1Click:Connect(function()
	remote:FireServer("WEATHER_STOP")
end)

task.spawn(function()
	while wTimer.Parent do
		if weatherOn and weatherEndAt > os.time() then
			local rem = weatherEndAt - os.time()
			wTimer.Text = string.format("ACTIVE  •  %02d:%02d remaining", math.floor(rem / 60), rem % 60)
			wTimer.TextColor3 = Color3.fromRGB(132, 255, 168)
		else
			wTimer.Text = "Status: Normal Party Lighting"
			wTimer.TextColor3 = Color3.new(1, 1, 1)
		end
		task.wait(0.5)
	end
end)

-- ===== TAB 3: ANNOUNCE =====
local aPage = pages.ANNOUNCE
local box = Instance.new("TextBox", aPage)
box.Size = UDim2.fromOffset(354, 52)
box.Position = UDim2.fromOffset(0, 12)
box.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
box.TextColor3 = Color3.new(1, 1, 1)
box.PlaceholderText = "Type party announcement for all players..."
box.Text = ""
box.Font = Enum.Font.GothamBold
box.TextSize = 14
box.TextWrapped = true
box.ZIndex = 38
addCorner(box, 10)
addStroke(box, Color3.new(0, 0, 0), 3, false)

makeBtn(aPage, UDim2.fromOffset(354, 44), UDim2.fromOffset(0, 76), "SEND TO ALL PLAYERS", Color3.fromRGB(108, 248, 88), Color3.fromRGB(42, 175, 46), 14, 38, 9).MouseButton1Click:Connect(function()
	if box.Text ~= "" then
		remote:FireServer("ANNOUNCE", box.Text)
		box.Text = ""
	end
end)

local presets = {
	{ "PARTY TIME!",        Color3.fromRGB(255, 224, 92),  Color3.fromRGB(238, 132, 24) },
	{ "CAKE CUTTING NOW!",  Color3.fromRGB(255, 168, 212), Color3.fromRGB(218, 72, 148) },
	{ "FIREWORKS IN 10s!",  Color3.fromRGB(115, 212, 255), Color3.fromRGB(42, 118, 224) },
}
for i, pr in ipairs(presets) do
	makeBtn(aPage, UDim2.fromOffset(354, 32), UDim2.fromOffset(0, 144 + (i - 1) * 38), pr[1], pr[2], pr[3], 12, 38, 8).MouseButton1Click:Connect(function()
		remote:FireServer("ANNOUNCE", pr[1])
	end)
end

local function setOpen(v)
	if v then
		panel.Visible = true
		pScale.Scale = 0.65
		TweenService:Create(pScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	else
		local t = TweenService:Create(pScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.65 })
		t:Play()
		t.Completed:Once(function() panel.Visible = false end)
	end
end
openBtn.MouseButton1Click:Connect(function() setOpen(not panel.Visible) end)
closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)
UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and inp.KeyCode == Enum.KeyCode.F2 then setOpen(not panel.Visible) end
end)

local flyBV
flyBtn.MouseButton1Click:Connect(function()
	flyOn = not flyOn
	flyLbl.Text = flyOn and "FLY: ON" or "FLY: OFF"
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	if flyOn then
		flyBV = Instance.new("BodyVelocity", hrp)
		flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		flyBV.Velocity = Vector3.zero
		task.spawn(function()
			while flyOn and flyBV.Parent do
				local cam = workspace.CurrentCamera
				local dir = Vector3.zero
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.yAxis end
				flyBV.Velocity = dir.Magnitude > 0 and (dir.Unit * 48) or Vector3.zero
				task.wait(0.03)
			end
		end)
	else
		if flyBV then flyBV:Destroy(); flyBV = nil end
	end
end)

switchTab("MAIN")
