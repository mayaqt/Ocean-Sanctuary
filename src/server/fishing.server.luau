--listens for requests
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local fishingEvent = ReplicatedStorage:FindFirstChild("FishingEvent")

--OnServerEvent receives req from client
fishingEvent.OnServerEvent:Connect(function(player)
	print(`{player.Name} is fishing!`)
end)
