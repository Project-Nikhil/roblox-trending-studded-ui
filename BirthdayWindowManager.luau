-- BirthdayWindowManager.luau
-- Place as a LocalScript inside StarterPlayer -> StarterPlayerScripts
-- Mutual-exclusion window manager: watches ScreenGui.Enabled so opening ANY modal
-- automatically closes ALL other open modals -> ZERO overlapping UI!

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local pg = Players.LocalPlayer:WaitForChild("PlayerGui")

-- Add your own ScreenGui / main Frame names here
local WATCH = {
	{ gui = "MusicPlayerGui", frame = "Frame" },
	{ gui = "SettingsGui",    frame = "MainFrame" },
	{ gui = "HostSetupGui",   frame = "Frame" },
	{ gui = "PartyLockGui",   frame = "MainFrame" },
	{ gui = "SkyLanternGui",  frame = "MainFrame" },
}

local registry = {}
local guard = false

local function closeOthers(activeGui)
	guard = true
	for gui, _ in pairs(registry) do
		if gui ~= activeGui and gui.Enabled then
			gui.Enabled = false
		end
	end
	guard = false
end

local function register(gui, frame)
	if not gui or registry[gui] then return end
	local sc = frame and frame:FindFirstChild("ProModalScale")
	registry[gui] = { frame = frame, targetScale = sc and sc.Scale or 0.84 }
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if guard then return end
		if gui.Enabled then
			closeOthers(gui)
			local f = registry[gui].frame
			if f then
				f.Visible = true
				local psc = f:FindFirstChild("ProModalScale")
				if psc then
					local tgt = registry[gui].targetScale
					psc.Scale = tgt * 0.82
					TweenService:Create(psc, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = tgt }):Play()
				end
			end
		end
	end)
end

local function scan()
	for _, info in ipairs(WATCH) do
		local g = pg:FindFirstChild(info.gui)
		local f = g and g:FindFirstChild(info.frame)
		if g then register(g, f) end
	end
end

task.spawn(function()
	for _ = 1, 10 do
		scan()
		task.wait(0.3)
	end
end)
pg.ChildAdded:Connect(function()
	task.wait(0.1)
	scan()
end)
