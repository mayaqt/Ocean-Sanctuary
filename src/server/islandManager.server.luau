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
local playerIslandSlots = {}

--Players
Players.PlayerAdded:Connect(function(player)
	local islandIndex = nil
	--search for empty slot in server
	for i = 1, 6 do
		local slotTaken = false
		for _, assignedSlot in pairs(playerIslandSlots) do
			if assignedSlot == i then
				slotTaken = true
				break
			end
		end
		if not slotTaken then
			islandIndex = i
			break
		end
	end

	if not islandIndex then
		warn("No available island slot")
		return
	end
	playerIslandSlots[player.UserId] = islandIndex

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

	--pivot only accepts CFrame
	cloneIsland:PivotTo(islandCFrame * islandAngles)
	playerIslands[player.UserId] = cloneIsland

	--searches IslandSpawn for 10sec
	local IslandSpawn = cloneIsland:FindFirstChild("IslandSpawn", 10)
	if not IslandSpawn then
		warn(`IslandSpawn missing from {cloneIsland.Name}`)
		return
	end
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
		--so new players can occupy the slot
		playerIslandSlots[player.UserId] = nil
	end
end)
