--services
--access roblox's data storage system
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

--DataStoreService
--keeps CPS values in a sortable format in store
local GlobalCPS = DataStoreService:GetOrderedDataStore("GlobalCPS")

local function savePlayerCPS(player)
	local totalCPS = player:GetAttribute("TotalCPS")
	--prevent saving uninitialized cps value
	if totalCPS == nil then
		return
	end
	--pcall catches errors
	local success, errorMessage = pcall(function()
		--converts UserId into string for data store key & save
		GlobalCPS:SetAsync(tostring(player.UserId), totalCPS)
	end)

	if not success then
		warn(`Failed to save CPS for {player.Name}: {errorMessage}`)
	end
end

--calls function everytime player's cps changes
Players.PlayerAdded:Connect(function()
	player:GetAttributeChangedSignal("TotalCPS"):Connect(function()
		savePlayerCPS(player)
	end)
end)
