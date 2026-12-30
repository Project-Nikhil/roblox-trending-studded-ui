-- CozyAdminServer.luau
-- Place as a Script inside ServerScriptService
-- Auto-creates ReplicatedStorage.CozyAdminRemote
-- Rate-limited, Creator-only in live servers (Studio allowed for testing)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local remote = ReplicatedStorage:FindFirstChild("CozyAdminRemote")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "CozyAdminRemote"
	remote.Parent = ReplicatedStorage
end

-- Optional: add extra trusted UserIds here
local EXTRA_ADMINS = {
	-- [123456789] = true,
}

local function isAdmin(player)
	if RunService:IsStudio() then return true end
	if game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId then
		return true
	end
	return EXTRA_ADMINS[player.UserId] == true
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
	elseif action == "TP_SPAWN" and hrp then
		local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
		if spawn then
			hrp.CFrame = spawn.CFrame + Vector3.new(0, 4, 0)
		end
	elseif action == "TP_ORIGIN" and hrp then
		hrp.CFrame = CFrame.new(0, 8, 0)
	elseif action == "ANNOUNCE" and typeof(value) == "string" then
		local clean = string.sub(value, 1, 140)
		if #clean > 0 then
			remote:FireAllClients("ANNOUNCE_SHOW", player.DisplayName, clean)
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	lastAction[player.UserId] = nil
end)
