--listens for requests
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FishData = Shared:WaitForChild("FishData")
local sunlightFish = require(FishData)
local fishingEvent = ReplicatedStorage:FindFirstChild("FishingEvent")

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
	end
end)
