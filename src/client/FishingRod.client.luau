local Players = game:GetService("Players")

local player = Players.LocalPlayer
local Backpack = player:WaitForChild("Backpack")

local function connectFishingRod(fishingRod)
	fishingRod.Activated:Connect(function()
		print("Fishing rod activated!")
	end)
end

local fishingRod = Backpack:WaitForChild("FishingRod")
connectFishingRod(fishingRod)
