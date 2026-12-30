-- BirthdayAdminServer.luau
-- Place as a Script inside ServerScriptService
-- Auto-creates ReplicatedStorage.BirthdayAdminRemote
-- Rate-limited, Creator-only in live servers (Studio allowed for testing)
-- Includes timed server-wide 5 AM Blue Hour weather with automatic lighting restore!

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local remote = ReplicatedStorage:FindFirstChild("BirthdayAdminRemote")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "BirthdayAdminRemote"
	remote.Parent = ReplicatedStorage
end

-- Add extra trusted UserIds here
local EXTRA_ADMINS = {
	-- [123456789] = true,
}

-- Customize your teleport coordinates here
local TELEPORTS = {
	TP_STAGE = CFrame.new(0, 18, -28),
	TP_VIP   = CFrame.new(-2, 470, 2986),
	TP_CAKE  = CFrame.new(0, 10, 0),
}

local function isAdmin(player)
	if RunService:IsStudio() then return true end
	if game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId then
		return true
	end
	return EXTRA_ADMINS[player.UserId] == true
end

-- ===== 5 AM Blue Hour Server-Wide Timed Weather =====
local weatherActive = false
local weatherToken = 0
local savedState = nil

local function getOrMake(cls, name)
	local inst = Lighting:FindFirstChild(name) or Lighting:FindFirstChildOfClass(cls)
	if not inst then
		inst = Instance.new(cls)
		inst.Name = name
		inst.Parent = Lighting
	end
	return inst
end

local function snapshotLighting()
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	return {
		ClockTime = Lighting.ClockTime,
		Brightness = Lighting.Brightness,
		ExposureCompensation = Lighting.ExposureCompensation,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		Atmo = atmo and {
			Density = atmo.Density,
			Offset = atmo.Offset,
			Haze = atmo.Haze,
			Color = atmo.Color,
			Decay = atmo.Decay,
		} or nil,
		CC = cc and {
			TintColor = cc.TintColor,
			Saturation = cc.Saturation,
			Contrast = cc.Contrast,
			Brightness = cc.Brightness,
		} or nil,
		BloomEnabled = bloom and bloom.Enabled or nil,
	}
end

local function stopBlueHour(silent)
	weatherToken += 1
	if not weatherActive then return end
	weatherActive = false
	if savedState then
		TweenService:Create(Lighting, TweenInfo.new(2.2, Enum.EasingStyle.Sine), {
			ClockTime = savedState.ClockTime,
			Brightness = savedState.Brightness,
			ExposureCompensation = savedState.ExposureCompensation,
			Ambient = savedState.Ambient,
			OutdoorAmbient = savedState.OutdoorAmbient,
		}):Play()
		local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmo and savedState.Atmo then
			TweenService:Create(atmo, TweenInfo.new(2.2, Enum.EasingStyle.Sine), savedState.Atmo):Play()
		end
		local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
		if cc and savedState.CC then
			TweenService:Create(cc, TweenInfo.new(2.2, Enum.EasingStyle.Sine), savedState.CC):Play()
		end
		local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
		if bloom and savedState.BloomEnabled ~= nil then
			bloom.Enabled = savedState.BloomEnabled
		end
		savedState = nil
	end
	remote:FireAllClients("WEATHER_STATE", false, 0)
	if not silent then
		remote:FireAllClients("ANNOUNCE_SHOW", "WEATHER", "5 AM Blue Hour ended — party lights restored!")
	end
end

local function startBlueHour(durationSec, adminName)
	durationSec = math.clamp(math.floor(durationSec), 15, 1800)
	if not weatherActive then
		savedState = snapshotLighting()
	end
	weatherActive = true
	weatherToken += 1
	local myToken = weatherToken

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom then bloom.Enabled = false end

	TweenService:Create(Lighting, TweenInfo.new(2.8, Enum.EasingStyle.Sine), {
		ClockTime = 5.05,
		Brightness = 0.88,
		ExposureCompensation = 0.06,
		Ambient = Color3.fromRGB(38, 56, 98),
		OutdoorAmbient = Color3.fromRGB(52, 78, 128),
	}):Play()

	local atmo = getOrMake("Atmosphere", "BlueHourAtmosphere")
	TweenService:Create(atmo, TweenInfo.new(2.8, Enum.EasingStyle.Sine), {
		Density = 0.30,
		Offset = 0.18,
		Haze = 1.25,
		Color = Color3.fromRGB(68, 108, 168),
		Decay = Color3.fromRGB(32, 54, 108),
	}):Play()

	local cc = getOrMake("ColorCorrectionEffect", "BlueHourColorCorrection")
	TweenService:Create(cc, TweenInfo.new(2.8, Enum.EasingStyle.Sine), {
		TintColor = Color3.fromRGB(218, 230, 250),
		Saturation = -0.06,
		Contrast = 0.08,
		Brightness = -0.02,
	}):Play()

	local endAt = os.time() + durationSec
	remote:FireAllClients("WEATHER_STATE", true, endAt)
	local mins = math.max(1, math.floor((durationSec + 59) / 60))
	remote:FireAllClients("ANNOUNCE_SHOW", "5 AM BLUE HOUR", string.format("%s triggered 5 AM Blue Hour for %d min!", adminName, mins))

	task.delay(durationSec, function()
		if myToken == weatherToken then
			stopBlueHour(false)
		end
	end)
end

local lastAction = {}
remote.OnServerEvent:Connect(function(player, action, value)
	if not isAdmin(player) then return end
	local now = os.clock()
	if now - (lastAction[player.UserId] or 0) < 0.2 then return end
	lastAction[player.UserId] = now

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if action == "SPEED" and hum and typeof(value) == "number" then
		hum.WalkSpeed = math.clamp(value, 8, 100)
	elseif action == "HEAL" and hum then
		hum.Health = hum.MaxHealth
	elseif action == "RESPAWN" then
		player:LoadCharacter()
	elseif TELEPORTS[action] and hrp then
		hrp.CFrame = TELEPORTS[action]
	elseif action == "ANNOUNCE" and typeof(value) == "string" then
		local clean = string.sub(value, 1, 140)
		if #clean > 0 then
			remote:FireAllClients("ANNOUNCE_SHOW", player.DisplayName, clean)
		end
	elseif action == "WEATHER_BLUE5AM" and typeof(value) == "number" then
		startBlueHour(value, player.DisplayName)
	elseif action == "WEATHER_STOP" then
		stopBlueHour(false)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	lastAction[player.UserId] = nil
end)
print("[BirthdayAdminServer] Ready with 5 AM Blue Hour server-wide weather.")
