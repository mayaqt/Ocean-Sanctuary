--service
local ServerStorage = game:GetService("ServerStorage")

--ServerStorage
local IslandTemplates = ServerStorage:WaitForChild("IslandTemplates")
local Model = IslandTemplates:WaitForChild("Model")
local IslandTemplate = Model:WaitForChild("IslandTemplate")
local cloneIsland = IslandTemplate:Clone()
