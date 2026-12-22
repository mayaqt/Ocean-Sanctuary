--service
local ReplicatedStorage = game:GetService("ReplicatedStorage")
--replicated storage
local GetInventoryData = ReplicatedStorage:WaitForChild("GetInventoryData")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local FishData = require(Shared:WaitForChild("FishData"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

GetInventoryData.OnServerInvoke = function(player)
	local data = PlayerData.GetData(player)
	--wait for player data to finish loading
	while not data and player.Parent do
		task.wait(0.1)
		data = PlayerData.GetData(player)
	end
	if not data then
		return {}
	end

	local inventory = {}

	for _, record in ipairs(data.Fish) do
		if record.tankId == nil then
			for _, fishInfo in ipairs(FishData) do
				if fishInfo.id == record.speciesId then
					table.insert(inventory, {
						uniqueId = record.uniqueId,
						speciesId = record.speciesId,
						name = fishInfo.name,
						rarity = fishInfo.rarity,
						cps = fishInfo.cps,
						level = record.level or 1,
						exp = record.exp or 0,
					})
					break
				end
			end
		end
	end
	return inventory
end
