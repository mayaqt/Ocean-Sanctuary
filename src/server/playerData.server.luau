--services
local Players = game:GetService("Players")

--connect to module script
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local function loadPlayer(player)
	--call loading function
	local success, errorMessage = PlayerData.LoadPlayer(player)

	if not success then
		warn(`Failed to load data for {player.Name}: {errorMessage}`)
		--prevent player with unsaved default data
		player:Kick(`Your data could not be loaded. Please rejoin.`)
	else
		local data = PlayerData.GetData(player)
		player:SetAttribute("Coins", data.Coins)
		print(`Success loadPlayer for {player.Name}`)
	end
end

Players.PlayerAdded:Connect(loadPlayer)

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(loadPlayer, player)
end
--saves data when players leave
Players.PlayerRemoving:Connect(function(player)
	PlayerData.ReleasePlayer(player)
end)
--auto save data every 120secs
task.spawn(function()
	while true do
		task.wait(120)
		for _, player in ipairs(Players:GetPlayers()) do
			print("Autosaving data for", player.Name)
			PlayerData.SavePlayer(player)
		end
	end
end)
--save progress when server closes
game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		print("Saving during shutdown:", player.Name)
		PlayerData.ReleasePlayer(player)
	end
end)
