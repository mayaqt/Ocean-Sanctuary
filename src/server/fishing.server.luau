--services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

--replicatedStorage service
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FishData = Shared:WaitForChild("FishData")
local FishingProgressEvent = ReplicatedStorage:WaitForChild("FishingProgressEvent")
--loads module script
local sunlightFish = require(FishData)

--workspace service
local Island = Workspace:WaitForChild("Island")
local FishingSpot = Island:WaitForChild("FishingSpot")
local ProximityPrompt = FishingSpot:WaitForChild("ProximityPrompt")

--ServerStorage service
local FishingRodTemplate = ServerStorage:WaitForChild("FishingRodTemplate")

--arrays
local isFishing = {}
local pendingFish = {}
--create inventory for all players
local Inventories = {}
local activeRods = {}

Players.PlayerAdded:Connect(function(player)
	--create inventory for each players when they join server
	Inventories[player.UserId] = {}
end)

--detects player interaction
ProximityPrompt.Triggered:Connect(function(player)
	if pendingFish[player.UserId] then
		table.insert(Inventories[player.UserId], pendingFish[player.UserId])
		pendingFish[player.UserId] = nil
		isFishing[player.UserId] = false
		ProximityPrompt.ActionText = "Start Fishing"
        FishingProgressEvent:FireClient(player, "Collected")
		activeRods[player.UserId]:Destroy()
		activeRods[player.UserId] = nil
	else
		--checks if player is already fishing
		if isFishing[player.UserId] then
			print(`{player.Name} is fishing`)
			return
		end
		isFishing[player.UserId] = true
		FishingProgressEvent:FireClient(player, "Start")
		ProximityPrompt.Enabled = false
		activeRods[player.UserId] = FishingRodTemplate:Clone()
		activeRods[player.UserId].Parent = Workspace
		--moves clone to the same position as fishingspot
		activeRods[player.UserId]:PivotTo(FishingSpot.CFrame)
		--waits for 10 secs
		task.wait(10)
		FishingProgressEvent:FireClient(player, "Ready")
		ProximityPrompt.Enabled = true
		local randomSunlight = math.random(1, #sunlightFish)
		local selectedFish = sunlightFish[randomSunlight]
		pendingFish[player.UserId] = selectedFish
		ProximityPrompt.ActionText = "Collect Fish"
	end
end)

--when player leaves the game
Players.PlayerRemoving:Connect(function(player)
	if activeRods[player.UserId] then
		activeRods[player.UserId]:Destroy()
		activeRods[player.UserId] = nil
	end
	isFishing[player.UserId] = nil
	pendingFish[player.UserId] = nil
	Inventories[player.UserId] = nil
end)
