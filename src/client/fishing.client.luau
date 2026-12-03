--sends requests
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local fishingEvent = ReplicatedStorage:FindFirstChild("FishingEvent")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

local fishingRod = character:FindFirstChild("FishingRod")

local connectedFishingRod = nil

local function connectFishingRod(fishingRod)
	--checks whether it has connected or not
	if connectedFishingRod == fishingRod then
		--stops function when already connected
		return
	end
	--remembers the fishing rod (assign to new variable)
	connectedFishingRod = fishingRod
	fishingRod.Activated:Connect(function()
		--sends message from client to server thru remote event (fishing event)
		fishingEvent:FireServer()
	end)
end

if fishingRod then
	connectFishingRod(fishingRod)
end

--ChildAdded fires whenever new object is added directly under another object
character.ChildAdded:Connect(function(child)
	--assigns fishingRod as a child of character
	if child.Name == "FishingRod" then
		fishingRod = child
		connectFishingRod(fishingRod)
	end
end)

--client receives selectedFish from server
fishingEvent.OnClientEvent:Connect(function(selectedFish)
	print(`You caught {selectedFish.name}!`)
end)
