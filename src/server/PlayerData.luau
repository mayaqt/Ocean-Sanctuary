--services
local DataStoreService = game:GetService("DataStoreService")

--create data store
local PlayerDataStore = DataStoreService:GetDataStore("OceanSanctuary_Test_v1")

--stores data during server session
local sessionData = {}
local savingData = {}
local releasingData = {}
local PlayerData = {}

local function createDefaultData()
	return {
		Coins = 0,
		Fish = {},
		Tanks = {
			Tank1 = true,
		},
		FishIndex = {},
		IslandEarnings = {
			UncollectedCoins = 0,
		},
		OfflineInfo = {
			LastLogout = 0,
			LastKnownIslandCPS = 0,
		},
	}
end

--loads player data
function PlayerData.LoadPlayer(player)
	--retrieve saved data & handle errors
	local success, savedData = pcall(function()
		return PlayerDataStore:GetAsync(tostring(player.UserId))
	end)
	--go back to pcall if error
	if not success then
		return false, savedData
	end

	if type(savedData) == "table" then
		local data = createDefaultData()
		--restore saved info
		for key, value in pairs(savedData) do
			data[key] = value
		end
		--make sure important sections exist
		if type(data.Fish) ~= "table" then
			data.Fish = {}
		end
		if type(data.Tanks) ~= "table" then
			data.Tanks = {
				Tank1 = true,
			}
		end
		if data.Tanks.Tank1 == nil then
			data.Tanks.Tank1 = true
		end
		if type(data.FishIndex) ~= "table" then
			data.FishIndex = {}
		end
		if type(data.IslandEarnings) ~= "table" then
			data.IslandEarnings = {
				UncollectedCoins = 0,
			}
		end
		if type(data.OfflineInfo) ~= "table" then
			data.OfflineInfo = {
				LastLogout = 0,
				LastKnownIslandCPS = 0,
			}
		end
		--store data in sessionData
		sessionData[player.UserId] = data
	else
		--for new player
		sessionData[player.UserId] = createDefaultData()
	end
	local loadedData = sessionData[player.UserId]

	print("DATA LOADED:", player.Name)
	print("TOTAL FISH RECORDS:", #loadedData.Fish)

	for _, record in ipairs(loadedData.Fish) do
		print("LOADED FISH:", record.speciesId, "TANK:", record.tankId)
	end
	--successful loading
	return true
end

function PlayerData.GetData(player)
	return sessionData[player.UserId]
end

function PlayerData.SavePlayer(player)
	local userId = player.UserId
	local data = sessionData[userId]

	if not data then
		return false
	end
	--prevent save multiple data
	if savingData[userId] then
		return false
	end
	savingData[userId] = true
	print(`Saving PlayerData for {player.Name}`)
	--sync & save data & handle errors
	local success, errorMessage = pcall(function()
		PlayerDataStore:SetAsync(tostring(userId), data)
	end)
	savingData[userId] = nil
	--if error happens
	if not success then
		warn(`Failed to save daata for {player.Name}: {errorMessage}`)
		return false
	end

	return true
end
--saves data when player leaves
function PlayerData.ReleasePlayer(player)
	local userId = player.UserId
	--prevent duplicate release calls
	if releasingData[userId] then
		return
	end
	releasingData[userId] = true
	--wait for any active save to finish
	while savingData[userId] do
		task.wait()
	end
	--retrieve player data
	local data = sessionData[userId]
	if not data then
		releasingData[userId] = nil
		return
	end
	--update offline info
	data.OfflineInfo.LastLogout = os.time()
	data.OfflineInfo.LastKnownIslandCPS = player:GetAttribute("TotalCPS") or 0
	--save player data then clear
	local saved = PlayerData.SavePlayer(player)
	if saved then
		sessionData[userId] = nil
	end
	--release the release lock
	releasingData[userId] = nil
end

return PlayerData
