--listens for requests
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FishData = Shared:WaitForChild("FishData")

--loads module script
local sunlightFish = require(FishData)

--remote event for communications
local fishingEvent = ReplicatedStorage:FindFirstChild("FishingEvent")

--create inventory for all players
local playerInventories = {}
local Players = game:GetService("Players")
Players.PlayerAdded:Connect(function(player)
    --create inventory for each players when they join server
	playerInventories[player.UserId] = {}
end)

--OnServerEvent receives req from client
fishingEvent.OnServerEvent:Connect(function(player)
	--get the player's character
	local character = player.Character or player.CharacterAdded:Wait()
	--check if character has equip fishingrod
	local equipFishingRod = character:FindFirstChild("FishingRod")
	if equipFishingRod then
		print(`{player.Name} is fishing!`)
		local randomSunlight = math.random(1, #sunlightFish)
		local selectedFish = sunlightFish[randomSunlight]
		print(`captured {selectedFish.name}!`)

		--passes the selectedFish from server to client
		fishingEvent:FireClient(player, selectedFish)

		table.insert(playerInventories[player.UserId], selectedFish)
		local count = #playerInventories[player.UserId]
		print(`inventory: {count}`)
	end
end)
