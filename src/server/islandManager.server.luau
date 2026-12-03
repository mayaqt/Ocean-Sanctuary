--service
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

--ServerStorage
local IslandTemplates = ServerStorage:WaitForChild("IslandTemplates")
local IslandTemplate = IslandTemplates:WaitForChild("IslandTemplate")
local cloneIsland = IslandTemplate:Clone()

--workspace
local PlayerIslands = Workspace:WaitForChild("PlayerIslands")
cloneIsland.Parent = PlayerIslands

--Players
Players.PlayerAdded:Connect(function() end)
