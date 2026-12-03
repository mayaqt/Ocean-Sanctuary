--sends requests
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local fishingEvent = ReplicatedStorage:FindFirstChild("FishingEvent")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

local fishingRod = character:FindFirstChild("FishingRod")

if fishingRod then
	fishingRod.Activated:Connect(function()
		--sends message from client to server thru remote event (fishing event)
		fishingEvent:FireServer()
	end)
end

--ChildAdded fires whenever new object is added directly under another object
character.ChildAdded:Connect(function(child)
	--assigns fishingRod as a child of character
	if child.Name == "FishingRod" then
		fishingRod = child
		fishingRod.Activated:Connect(function()
			fishingEvent:FireServer()
		end)
	end
end)
