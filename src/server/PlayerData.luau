--services
local DataStoreService = game:GetService("DataStoreService")

--create data store
local PlayerDataStore = DataStoreService:GetDataStore("OceanSanctuary_PlayerData_v1")

--stores data during server session
local sessionData = {}
local savingData = {}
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
            data.Tanks = {}
        end
        if type(data.FishIndex) ~= "table" then
            data.FishIndex = {}
        end
        if type(data.IslandEarnings) ~= "table" then
            data.IslandEarnings = {
                UncollectedCoins = 0
            }
        end
        if type(data.OfflineInfo) ~= "table" then
            data.OfflineInfo = {
                LastLogout = 0,
                LastKnownIslandCPS = 0
            }
        end
        --store data in sessionData
        sessionData[player.UserId] = data
    else
        --for new player
        sessionData[player.UserId] = createDefaultData()
    end
    --successful loading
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
    print("Saving PlayerData for", player.Name)
    --saves data & handle errors
    local success, errorMessage = pcall(function()
        PlayerDataStore:SetAsync(tostring(player.UserId), data)
    end)
    --if fail go back to pcall
    if not success then 
        warn(`Failed to save data for {player.Name}: {errorMessage}`)
        return false
    end
    return true
end
--saves data when player leaves
function PlayerData.ReleasePlayer(player)
    --update offline info before remove temp data
    local data = sessionData[player.UserId]
    if not data then 
        return
    end
    --unix timestamp
    data.OfflineInfo.LastLogout = os.time()
    data.OfflineInfo.LastKnownIslandCPS = player:GetAttribute("TotalCPS") or 0

    local saved = PlayerData.SavePlayer(player)
    if saved then
        sessionData[player.UserId] = nil
    end
end

return PlayerData