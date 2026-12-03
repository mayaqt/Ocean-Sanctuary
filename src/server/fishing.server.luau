--listens for requests
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FishData = Shared:WaitForChild("FishData")

local Workspace = game:GetService("Workspace")
local Island = Workspace:WaitForChild("Island")
local FishingSpot = Island:WaitForChild("FishingSpot")
local ProximityPrompt = FishingSpot:WaitForChild("ProximityPrompt")
local isFishing = {}
local pendingFish = {}
--create inventory for all players
local playerInventories = {}

--loads module script
local sunlightFish = require(FishData)

--detects player interaction
ProximityPrompt.Triggered:Connect(function(player)
	if pendingFish[player.UserId] then
        table.insert(playerInventories[player.UserId], pendingFish[player.UserId])
        pendingFish[player.UserId] = nil
        isFishing[player.UserId] = false
        ProximityPrompt.ActionText = "Start Fishing"
    else
		--checks if player is already fishing
		if isFishing[player.UserId] then
			print(`{player.Name} is fishing`)
			return
		end
		isFishing[player.UserId] = true
		--waits for 10 secs
		task.wait(10)
		local randomSunlight = math.random(1, #sunlightFish)
		local selectedFish = sunlightFish[randomSunlight]
		pendingFish[player.UserId] = selectedFish
        ProximityPrompt.ActionText = "Collect Fish"
	end
end)

--remote event for communications
local fishingEvent = ReplicatedStorage:FindFirstChild("FishingEvent")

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
