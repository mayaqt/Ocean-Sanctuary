--service
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

--ServerStorage
local IslandTemplates = ServerStorage:WaitForChild("IslandTemplates")
local IslandTemplate = IslandTemplates:WaitForChild("IslandTemplate")

--workspace
local PlayerIslands = Workspace:WaitForChild("PlayerIslands")

local islandIndex = 0
local islandSpacingX = 110
local playerIslands = {}

--Players
Players.PlayerAdded:Connect(function(player)
	islandIndex += 1
	local row = ((islandIndex - 1) % 2) + 1
	local column = math.ceil(islandIndex / 2)
	local xPosition = (column - 1) * islandSpacingX
	local zPosition
	local islandAngles
	if row == 1 then
		zPosition = -100
		islandAngles = CFrame.Angles(0, 0, 0)
	else
		zPosition = 100
		islandAngles = CFrame.Angles(0, math.rad(180), 0)
	end
	local islandPosition = Vector3.new(xPosition, 0, zPosition)
	--convert the position to CFrame
	local islandCFrame = CFrame.new(islandPosition)
	local cloneIsland = IslandTemplate:Clone()
	cloneIsland.Parent = PlayerIslands
	cloneIsland.Name = player.Name .. "'s Island"
	--making the player can only interact with their island
	--setting the island's id same as the player's id
	cloneIsland:SetAttribute("OwnerUserId", player.UserId)
	--retrieve all islands under PlayerIslands
	local islands = PlayerIslands:GetChildren()
	local playerIsland = nil
	for _, island in ipairs(islands) do
		--checks all islands for the matching player's id
		if island:GetAttribute("OwnerUserId") == player.UserId then
			print(`Found player's island: {island.Name}`)
			playerIsland = island
			break
		end
		if playerIsland then
			print(`playerIsland: {playerIsland.Name}`)
		end
	end
	--pivot only accepts CFrame
	cloneIsland:PivotTo(islandCFrame * islandAngles)
	playerIslands[player.UserId] = cloneIsland

	local IslandSpawn = cloneIsland:FindFirstChild("IslandSpawn")
	--baru nak add character
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart")
		character:PivotTo(IslandSpawn.CFrame)
	end)
	--character is already added
	if player.Character then
		player.Character:WaitForChild("HumanoidRootPart")
		player.Character:PivotTo(IslandSpawn.CFrame)
	end
end)

--when player leaves the game
Players.PlayerRemoving:Connect(function(player)
	if playerIslands[player.UserId] then
		playerIslands[player.UserId]:Destroy()
		playerIslands[player.UserId] = nil
	end
end)
