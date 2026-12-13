--services
local DataStoreService = game:GetService("DataStoreService")

--data store
local PlayerDataStore = DataStoreService:GetDataStore("OceanSanctuary_PlayerData_v1")

--stores data during server session
local sessionData = {}
local PlayerData = {}

local function createDefaultData()
    return {
        Coins = 0,
        Fish = {},
        Tanks = {},
        FishIndex = {},
        IslandEarnings = {
            UncollectedCoins = 0
        },
        OfflineInfo = {
            LastLogout = 0,
            LastKnownIslandCPS = 0
        }
    }
end

--loads player data 
function PlayerData.LoadPlayer(player)
    local success, savedData = pcall(function()
        return PlayerDataStore:GetAsync(tostring(player.UserId))
    end)

    if not success then 
        return false, savedData
    end

    if type(savedData) == "table" then
        local data = createDefaultData()
        --restore saved info
        for key, value in pairs(savedData) do 
            data[key] = value
        end
        --make sure required sections exist
        data.Fish = data.Fish or {}
        data.Tanks = data.Tanks or {}
        data.FishIndex = data.FishIndex or {}
        data.IslandEarnings  = data.IslandEarnings or {
            UncollectedCoins = 0
        }
        data.OfflineInfo = data.OfflineInfo or {
            LastLogout = 0,
            LastKnownIslandCPS = 0
        }
        sessionData[player.UserId] = data
    else
        --new player
        sessionData[player.UserId] = createDefaultData()
    end
    return true
end

function PlayerData.GetData(player)
    return sessionData[player.UserId]
end

function PlayerData.SavePlayer(player)
    local data = sessionData[player.UserId]
    if not data then 
        return false
    end

    local success, errorMessage = pcall(function()
        PlayerDataStore:SetAsync(tostring(player.UserId), data)
    end)
    
    if not success then 
        warn(`Failed to save data for {player.Name}: {errorMessage}`)
        return false
    end
    return true
end
--saves data when player leaves
function PlayerData.ReleasePlayer(player)
    local data = sessionData[player.UserId]
    if not data then 
        return
    end

    data.OfflineInfo.LastLogout = os.time()
    data.OfflineInfo.LastKnownIslandCPS = player:GetAttribute("TotalCPS") or 0

    PlayerData.SavePlayer(player)
    sessionData[player.UserId] = nil
end

return PlayerData