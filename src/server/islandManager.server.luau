--service
local ServerStorage = game:GetService("ServerStorage")

--ServerStorage
local IslandTemplates = ServerStorage:WaitForChild("IslandTemplates")
local IslandTemplate = IslandTemplates:WaitForChild("IslandTemplate")
local cloneIsland = IslandTemplate:Clone()
