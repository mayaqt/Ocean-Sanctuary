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
local Inventories = {}
--loads module script
local sunlightFish = require(FishData)

local ServerStorage = game:GetService("ServerStorage")
local FishingRodTemplate = ServerStorage:WaitForChild("FishingRodTemplate")
local fishingRod = FishingRodTemplate:Clone()

--detects player interaction
ProximityPrompt.Triggered:Connect(function(player)
	if pendingFish[player.UserId] then
		table.insert(Inventories[player.UserId], pendingFish[player.UserId])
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
		fishingRod.Parent = Workspace
		--moves clone to the same position as fishingspot
		fishingRod:PivotTo(FishingSpot.CFrame)
		--waits for 10 secs
		task.wait(10)
		local randomSunlight = math.random(1, #sunlightFish)
		local selectedFish = sunlightFish[randomSunlight]
		pendingFish[player.UserId] = selectedFish
		ProximityPrompt.ActionText = "Collect Fish"
	end
end)

local Players = game:GetService("Players")
Players.PlayerAdded:Connect(function(player)
	--create inventory for each players when they join server
	Inventories[player.UserId] = {}
end)