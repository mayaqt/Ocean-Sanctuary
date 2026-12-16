print("Coin Earnings Script is running!")
--service
local Players = game:GetService("Players")

--connect to PlayerData
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

--start earning coins for a player
local function startEarning(player)
	task.spawn(function()
		--wait until player data is loaded
		local data = PlayerData.GetData(player)

		while player.Parent and not data do
			task.wait(0.1)
			data = PlayerData.GetData(player)
		end
		if not data then
			return
		end
		--make sure earning data exists
		if type(data.IslandEarnings) ~= "table" then
			data.IslandEarnings = {
				UncollectedCoins = 0,
			}
		end

		if type(data.IslandEarnings.UncollectedCoins) ~= "number" then
			data.IslandEarnings.UncollectedCoins = 0
		end
		--set initial attributes
		if player:GetAttribute("TotalCPS") == nil then
			player:SetAttribute("TotalCPS", 0)
		end

		player:SetAttribute("UncollectedCoins", data.IslandEarnings.UncollectedCoins)
		print("UncollectedCoins created:", player:GetAttribute("UncollectedCoins"))
		--generate coins every second
		while player.Parent do
			task.wait(1)

			if not player.Parent then
				break
			end

			data = PlayerData.GetData(player)
			if not data then
				break
			end

			local cps = player:GetAttribute("TotalCPS") or 0
			data.IslandEarnings.UncollectedCoins += cps
			player:SetAttribute("UncollectedCoins", data.IslandEarnings.UncollectedCoins)
		end
	end)
end

--start for new players
Players.PlayerAdded:Connect(startEarning)
--handle players in server
for _, player in ipairs(Players:GetPlayers()) do
	startEarning(player)
end
