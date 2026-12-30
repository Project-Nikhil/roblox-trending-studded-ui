-- MainHUDJuiceClient.luau
-- Place as a LocalScript inside StarterPlayer -> StarterPlayerScripts
-- Adds snappy UIScale bounce, subtle hover tilt, continuous Settings gear spin,
-- and pulsing VIP badge to any dock of GuiButtons inside MainHUD.ActionDock.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
local hud = pg:WaitForChild("MainHUD", 10)
if not hud then return end
local dock = hud:FindFirstChild("ActionDock")
if not dock then return end

local function addBounce(btn, tilt)
	if btn:FindFirstChild("JuiceScale") then return end
	local sc = Instance.new("UIScale")
	sc.Name = "JuiceScale"
	sc.Parent = btn
	local h, pr = false, false
	local function upd()
		TweenService:Create(
			sc,
			TweenInfo.new(pr and 0.07 or 0.16, pr and Enum.EasingStyle.Quad or Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = pr and 0.90 or (h and 1.07 or 1.0) }
		):Play()
		TweenService:Create(
			btn,
			TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Rotation = pr and 0 or (h and (tilt or 2.5) or 0) }
		):Play()
	end
	btn.MouseEnter:Connect(function() h = true; upd() end)
	btn.MouseLeave:Connect(function() h = false; pr = false; upd() end)
	btn.MouseButton1Down:Connect(function() pr = true; upd() end)
	btn.MouseButton1Up:Connect(function() pr = false; upd() end)
end

local i = 0
for _, ch in ipairs(dock:GetChildren()) do
	if ch:IsA("GuiButton") then
		i += 1
		addBounce(ch, (i % 2 == 0) and 2.5 or -2.5)
	end
end

local shaderBtn = hud:FindFirstChild("ShaderPillBtn")
if shaderBtn and shaderBtn:IsA("GuiButton") then
	addBounce(shaderBtn, 1.5)
end

-- Smooth Settings gear spin (expects ImageLabel named SettingsGearImg inside SettingsBtn)
local sBtn = dock:FindFirstChild("SettingsBtn")
local gear = sBtn and sBtn:FindFirstChild("SettingsGearImg")
if gear then
	task.spawn(function()
		while gear.Parent do
			local tw = TweenService:Create(gear, TweenInfo.new(5.5, Enum.EasingStyle.Linear), { Rotation = gear.Rotation + 360 })
			tw:Play()
			tw.Completed:Wait()
		end
	end)
end

-- Pulsing VIP badge (expects Frame named Badge inside LockBtn)
local lBtn = dock:FindFirstChild("LockBtn")
local badge = lBtn and lBtn:FindFirstChild("Badge")
if badge then
	local bs = badge:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", badge)
	task.spawn(function()
		while badge.Parent do
			TweenService:Create(bs, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Scale = 1.18 }):Play()
			task.wait(0.6)
			TweenService:Create(bs, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Scale = 1.0 }):Play()
			task.wait(0.6)
		end
	end)
end
