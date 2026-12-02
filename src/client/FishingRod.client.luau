local Players = game:GetService("Players")
local player = Players.LocalPlayer
local Backpack = player.WaitForChild("Backpack")
local FishingRod = Backpack:WaitForChild("FishingRod")
FishingRod.Activated:Connect(function()
	print("Fishing rod activated!")
end)
