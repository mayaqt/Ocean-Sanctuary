--service
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

--ServerStorage
local IslandTemplates = ServerStorage:WaitForChild("IslandTemplates")
local IslandTemplate = IslandTemplates:WaitForChild("IslandTemplate")

--workspace
local PlayerIslands = Workspace:WaitForChild("PlayerIslands")

local islandIndex = 0
local islandSpacingX = 110

--Players
Players.PlayerAdded:Connect(function(player)
	islandIndex += 1
	local cloneIsland = IslandTemplate:Clone()
	cloneIsland.Parent = PlayerIslands
	cloneIsland.Name = player.Name .. "'s Island"
	cloneIsland:PivotTo(IslandTemplate.CFrame)
end)
