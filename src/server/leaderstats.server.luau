--services
local Players = game:GetService("Players")

--connect to PlayerData
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

Players.PlayerAdded:Connect(function(player)
	--wait until player data is loaded
	local data = PlayerData.GetData(player)

	while not data do
		task.wait()
		data = PlayerData.GetData(player)
	end

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	--cps
	local cps = Instance.new("IntValue")
	cps.Name = "CPS"
	cps.Value = player:GetAttribute("TotalCPS") or 0
	cps.Parent = leaderstats

	player:GetAttributeChangedSignal("TotalCPS"):Connect(function()
		cps.Value = player:GetAttribute("TotalCPS") or 0
	end)
end)
