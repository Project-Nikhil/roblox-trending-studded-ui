-- CozyAdminClient.luau
-- Place as a LocalScript inside StarterPlayer -> StarterPlayerScripts
-- Lag-free, 100% English Studded Glossy Cartoon Admin Panel (F2 or right-side ADMIN button)
-- Pair with CozyAdminServer.luau in ServerScriptService

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local isAllowed = RunService:IsStudio() or (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId)
local remote = ReplicatedStorage:WaitForChild("CozyAdminRemote")

local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("CozyAdminGui")
if oldGui then oldGui:Destroy() end
local gui = Instance.new("ScreenGui", playerGui)
gui.Name = "CozyAdminGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

local STUD_IMG = "rbxassetid://6927295847"

local function addStroke(i, c, th)
	local s = Instance.new("UIStroke", i)
	s.Color = c or Color3.new(0, 0, 0)
	s.Thickness = th or 3
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.LineJoinMode = Enum.LineJoinMode.Miter
end

local function addTxtStroke(i, th)
	local s = Instance.new("UIStroke", i)
	s.Color = Color3.new(0, 0, 0)
	s.Thickness = th or 2.2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
end

local function addStuds(p, c1, c2, rot, z)
	local im = Instance.new("ImageLabel", p)
	im.Size = UDim2.fromScale(1, 1)
	im.BackgroundColor3 = Color3.new(1, 1, 1)
	im.Image = STUD_IMG
	im.ImageTransparency = 0.55
	im.ScaleType = Enum.ScaleType.Tile
	im.TileSize = UDim2.fromOffset(44, 44)
	im.ZIndex = z or (p.ZIndex + 1)
	local g = Instance.new("UIGradient", im)
	g.Rotation = rot or 90
	g.Color = ColorSequence.new(c1, c2)
end

local function attachBounce(b)
	local sc = Instance.new("UIScale", b)
	local h, pr = false, false
	local function upd()
		TweenService:Create(
			sc,
			TweenInfo.new(pr and 0.08 or 0.16, pr and Enum.EasingStyle.Quad or Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = pr and 0.91 or (h and 1.06 or 1.0) }
		):Play()
	end
	b.MouseEnter:Connect(function() h = true; upd() end)
	b.MouseLeave:Connect(function() h = false; pr = false; upd() end)
	b.MouseButton1Down:Connect(function() pr = true; upd() end)
	b.MouseButton1Up:Connect(function() pr = false; upd() end)
end

local function makeBtn(parent, sz, pos, txt, c1, c2, ts, z)
	local bz = z or 5
	local b = Instance.new("TextButton", parent)
	b.Size = sz
	b.Position = pos
	b.BackgroundColor3 = c2
	b.BorderSizePixel = 0
	b.Text = ""
	b.AutoButtonColor = false
	b.ZIndex = bz
	addStroke(b, Color3.new(0, 0, 0), 3)
	addStuds(b, c1, c2, 90, bz + 1)
	local l = Instance.new("TextLabel", b)
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Text = txt
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Font = Enum.Font.GothamBlack
	l.TextSize = ts or 12
	l.ZIndex = bz + 2
	addTxtStroke(l, 2.0)
	attachBounce(b)
	return b
end

-- Announcement Banner (shown to all players!)
local annBanner = Instance.new("Frame", gui)
annBanner.Size = UDim2.fromOffset(420, 56)
annBanner.Position = UDim2.new(0.5, -210, 0, 58)
annBanner.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
annBanner.BorderSizePixel = 0
annBanner.Visible = false
annBanner.ZIndex = 20
addStroke(annBanner, Color3.new(0, 0, 0), 3.5)
addStuds(annBanner, Color3.fromRGB(185, 130, 255), Color3.fromRGB(115, 195, 255), 18, 21)

local annLbl = Instance.new("TextLabel", annBanner)
annLbl.Size = UDim2.new(1, -20, 1, 0)
annLbl.Position = UDim2.fromOffset(10, 0)
annLbl.BackgroundTransparency = 1
annLbl.TextColor3 = Color3.new(1, 1, 1)
annLbl.Font = Enum.Font.GothamBlack
annLbl.TextSize = 15
annLbl.TextWrapped = true
annLbl.ZIndex = 22
addTxtStroke(annLbl, 2.2)

remote.OnClientEvent:Connect(function(kind, sender, msg)
	if kind == "ANNOUNCE_SHOW" then
		annLbl.Text = sender .. ": " .. tostring(msg)
		annBanner.Visible = true
		task.delay(5, function() annBanner.Visible = false end)
	end
end)

if not isAllowed then return end

-- Right-side ADMIN toggle button (Studded Glossy Cartoon UI, proper ZIndex!)
local openBtn = makeBtn(
	gui, UDim2.fromOffset(70, 70), UDim2.new(1, -88, 0.5, -35),
	"ADMIN", Color3.fromRGB(115, 225, 255), Color3.fromRGB(145, 75, 235), 13, 10
)

local panel = Instance.new("Frame", gui)
panel.Size = UDim2.fromOffset(360, 290)
panel.Position = UDim2.new(0.5, -180, 0.5, -145)
panel.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
panel.BorderSizePixel = 0
panel.Visible = false
panel.ZIndex = 2
addStroke(panel, Color3.new(0, 0, 0), 4)
addStuds(panel, Color3.fromRGB(62, 62, 82), Color3.fromRGB(40, 40, 56), 90, 3)
local pScale = Instance.new("UIScale", panel)

local header = Instance.new("Frame", panel)
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = Color3.fromRGB(130, 75, 220)
header.BorderSizePixel = 0
header.ZIndex = 4
addStroke(header, Color3.new(0, 0, 0), 3.5)
addStuds(header, Color3.fromRGB(185, 130, 255), Color3.fromRGB(115, 195, 255), 18, 5)

local hTitle = Instance.new("TextLabel", header)
hTitle.Size = UDim2.new(1, -90, 1, 0)
hTitle.Position = UDim2.fromOffset(14, 0)
hTitle.BackgroundTransparency = 1
hTitle.RichText = true
hTitle.Text = 'ADMIN <font color="#FFD23F">PANEL</font>'
hTitle.TextColor3 = Color3.new(1, 1, 1)
hTitle.TextXAlignment = Enum.TextXAlignment.Left
hTitle.Font = Enum.Font.GothamBlack
hTitle.TextSize = 20
hTitle.ZIndex = 6
addTxtStroke(hTitle, 2.8)

local closeBtn = makeBtn(header, UDim2.fromOffset(32, 32), UDim2.new(1, -40, 0.5, -16), "X", Color3.fromRGB(255, 96, 106), Color3.fromRGB(205, 36, 48), 16, 7)

local function setOpen(v)
	if v then
		panel.Visible = true
		pScale.Scale = 0.6
		TweenService:Create(pScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	else
		local t = TweenService:Create(pScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.6 })
		t:Play()
		t.Completed:Once(function() panel.Visible = false end)
	end
end

openBtn.MouseButton1Click:Connect(function() setOpen(not panel.Visible) end)
closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)
UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and inp.KeyCode == Enum.KeyCode.F2 then setOpen(not panel.Visible) end
end)

-- Action buttons (100% English!)
local flyOn = false
local flyBtn = makeBtn(panel, UDim2.fromOffset(104, 38), UDim2.fromOffset(14, 58),  "FLY: OFF",    Color3.fromRGB(115, 200, 255), Color3.fromRGB(48, 118, 214), 12)
makeBtn(panel, UDim2.fromOffset(104, 38), UDim2.fromOffset(128, 58), "SPEED x2",    Color3.fromRGB(108, 242, 82),  Color3.fromRGB(46, 175, 42),  12).MouseButton1Click:Connect(function() remote:FireServer("SPEED", 36) end)
makeBtn(panel, UDim2.fromOffset(104, 38), UDim2.fromOffset(242, 58), "NORMAL SPD",  Color3.fromRGB(138, 128, 176), Color3.fromRGB(72, 66, 98),   11).MouseButton1Click:Connect(function() remote:FireServer("SPEED", 16) end)

makeBtn(panel, UDim2.fromOffset(104, 38), UDim2.fromOffset(14, 108),  "HEAL",     Color3.fromRGB(255, 168, 206), Color3.fromRGB(214, 92, 148), 12).MouseButton1Click:Connect(function() remote:FireServer("HEAL") end)
makeBtn(panel, UDim2.fromOffset(104, 38), UDim2.fromOffset(128, 108), "RESPAWN",  Color3.fromRGB(255, 212, 92),  Color3.fromRGB(214, 122, 32), 12).MouseButton1Click:Connect(function() remote:FireServer("RESPAWN") end)
makeBtn(panel, UDim2.fromOffset(104, 38), UDim2.fromOffset(242, 108), "TP SPAWN", Color3.fromRGB(190, 118, 255), Color3.fromRGB(118, 56, 204), 11).MouseButton1Click:Connect(function() remote:FireServer("TP_SPAWN") end)

makeBtn(panel, UDim2.fromOffset(332, 34), UDim2.fromOffset(14, 158), "TELEPORT TO ORIGIN", Color3.fromRGB(82, 248, 178), Color3.fromRGB(28, 138, 128), 12).MouseButton1Click:Connect(function() remote:FireServer("TP_ORIGIN") end)

-- Announcement box
local box = Instance.new("TextBox", panel)
box.Size = UDim2.fromOffset(234, 38)
box.Position = UDim2.fromOffset(14, 210)
box.BackgroundColor3 = Color3.fromRGB(30, 30, 44)
box.TextColor3 = Color3.new(1, 1, 1)
box.PlaceholderText = "Server announcement..."
box.Text = ""
box.Font = Enum.Font.GothamBold
box.TextSize = 13
box.ZIndex = 5
addStroke(box, Color3.new(0, 0, 0), 3)

local sendBtn = makeBtn(panel, UDim2.fromOffset(88, 38), UDim2.fromOffset(258, 210), "SEND", Color3.fromRGB(108, 242, 82), Color3.fromRGB(46, 175, 42), 13)
sendBtn.MouseButton1Click:Connect(function()
	if box.Text ~= "" then
		remote:FireServer("ANNOUNCE", box.Text)
		box.Text = ""
	end
end)

-- Lightweight Fly toggle (zero lag!)
local flyBV
flyBtn.MouseButton1Click:Connect(function()
	flyOn = not flyOn
	local l = flyBtn:FindFirstChildOfClass("TextLabel")
	if l then l.Text = flyOn and "FLY: ON" or "FLY: OFF" end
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
