--services
local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local cps = Instance.new("IntValue")
	cps.Name = "CPS"
	cps.Value = 0
	cps.Parent = leaderstats
end)
