--services
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
--folders
local PlayerIslands = Workspace:WaitForChild("PlayerIslands")
local TankTemplates = ServerStorage:WaitForChild("TankTemplates")
local TankTemplate = TankTemplates:WaitForChild("FishTankLv1")
--player data module
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

--find player's island
local function getPlayerIsland(player)
	for _, island in ipairs(PlayerIslands:GetChildren()) do
		if island:GetAttribute("OwnerUserId") == player.UserId then
			return island
		end
	end
	return nil
end
--spawn the player's tanks
local function spawnPlayerTanks(player, island, data)
	local tankRow = island:WaitForChild("TankRow1", 10)
	if not tankRow then
		warn(`TankRow1 not found for {player.Name}`)
		return
	end
	--check available tank place
	for tankNumber = 1, 3 do
		local tankId = `Tank{tankNumber}`
		local markerName = `TankMarker{tankNumber}`
		--only spawn tanks the player have
		if data.Tanks[tankId] == true then
			local marker = tankRow:FindFirstChild(markerName)
			if not marker then
				warn(`{markerName} not found for {player.Name}`)
				continue
			end
			--prevent duplicate tanks
			if island:FindFirstChild(tankId) then
				continue
			end
			--clone tank template
			local tank = TankTemplate:Clone()
			tank.Name = tankId
			tank:SetAttribute("TankId", tankId)
			tank.Parent = island
			tank:PivotTo(marker.CFrame * CFrame.new(0, 0, -1) * CFrame.Angles(math.rad(90), 0, 0))
			print(`Spawned {tankId} for {player.Name}`)
		end
	end
end

local function setupPlayer(player)
	--wait for player data and island
	while player.Parent == Players do
		local data = PlayerData.GetData(player)
		local island = getPlayerIsland(player)
		if data and island then
			--ensure the tank ownership table exist
			if type(data.Tanks) ~= "table" then
				data.Tanks = {}
			end
			--tank 1 is always free
			if data.Tanks.Tank1 == nil then
				data.Tanks.Tank1 = true
			end
			spawnPlayerTanks(player, island, data)
			return
		end
		task.wait(0.1)
	end
end

Players.PlayerAdded:Connect(function(player)
	task.spawn(setupPlayer, player)
end)

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, player)
end
