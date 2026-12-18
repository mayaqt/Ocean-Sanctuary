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
--tank prices
local tankPrices = {
	Tank2 = 200,
	Tank3 = 500,
}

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

	for tankNumber = 1, 3 do
		local tankId = `Tank{tankNumber}`
		local markerName = `TankMarker{tankNumber}`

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

--setup tank purchase pads
local function setupTankPurchasePads(player, island, data)
	local tankRow = island:WaitForChild("TankRow1", 10)
	if not tankRow then
		return
	end

	for tankId, price in pairs(tankPrices) do
		local padName = `TankPurchasePad{string.sub(tankId, 5)}`
		local pad = tankRow:FindFirstChild(padName)
		if not pad or not pad:IsA("BasePart") then
			warn(`{padName} not found for {player.Name}`)
			continue
		end

		local purchased = data.Tanks[tankId] == true
		--tank 3 requires tank 2
		local unlocked = tankId ~= "Tank3" or data.Tanks.Tank2 == true

		pad:SetAttribute("Purchased", purchased)
		pad:SetAttribute("Unlocked", unlocked)

		if purchased then
			pad.Transparency = 1
			pad.CanTouch = false
			continue
		end
		pad.Transparency = 0
		pad.CanTouch = unlocked

		local busy = false

		pad.Touched:Connect(function(hit)
			--find the player touching the pad
			local character = hit:FindFirstAncestorOfClass("Model")
			if not character then
				return
			end

			local touchingPlayer = Players:GetPlayerFromCharacter(character)
			--only the island owner can purchase
			if touchingPlayer ~= player then
				return
			end
			--check island ownership
			if island:GetAttribute("OwnerUserId") ~= player.UserId then
				return
			end
			--check if already purchased or locked
			if busy or data.Tanks[tankId] == true or pad:GetAttribute("Unlocked") ~= true then
				return
			end
			busy = true
			--check player's coins
			if data.Coins < price then
				busy = false
				return
			end
			--deduct coins
			data.Coins -= price
			player:SetAttribute("Coins", data.Coins)
			--save tank ownership
			data.Tanks[tankId] = true
			--hide purchased pad
			pad:SetAttribute("Purchased", true)
			pad.Transparency = 1
			pad.CanTouch = false
			--unlock tank 3 after buying tank 2
			if tankId == "Tank2" then
				local tank3Pad = tankRow:FindFirstChild("TankPurchasePad3")

				if tank3Pad then
					tank3Pad:SetAttribute("Unlocked", true)
					tank3Pad.CanTouch = true
				end
			end
			--spawn the new tank
			spawnPlayerTanks(player, island, data)
			print(`{player.Name} purchased {tankId} for {price} coins`)
			busy = false
		end)
	end
end

local function setupPlayer(player)
	while player.Parent == Players do
		local data = PlayerData.GetData(player)
		local island = getPlayerIsland(player)
		if data and island then
			--ensure tank ownership table exists
			if type(data.Tanks) ~= "table" then
				data.Tanks = {}
			end
			--tank 1 is always free
			if data.Tanks.Tank1 == nil then
				data.Tanks.Tank1 = true
			end
			spawnPlayerTanks(player, island, data)
			setupTankPurchasePads(player, island, data)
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
