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
Players.PlayerAdded:Connect(function(player)
	player:GetAttributeChangedSignal("TotalCPS"):Connect(function()
		savePlayerCPS(player)
	end)
end)
--saves cps when player leaves server
Players.PlayerRemoving:Connect(function(player)
	savePlayerCPS(player)
end)

--retrieve global top10
local function getTopPlayers()
	local success, pages = pcall(function()
		--retrieve 10 highes cps descending order
		return GlobalCPS:GetSortedAsync(false, 10)
	end)

	if not success then
		warn(`Failed to retrieve global leaderboard`)
		return {}
	end
	--get current top 10 results
	local topPlayers = pages:GetCurrentPage()
	local leaderboardData = {}

	for rank, data in ipairs(topPlayers) do
		local userId = tonumber(data.key)
		local playerName = "Unknown Player"
		local nameSuccess, name = pcall(function()
			--convert userId to roblox username
			return Players:GetNameFromUserIdAsync(userId)
		end)

		if nameSuccess then
			playerName = name
		end

		table.insert(leaderboardData, {
			rank = rank,
			name = playerName,
			cps = data.value,
		})
	end
	return leaderboardData
end

--find leaderboard Gui
local leaderboardBackboard = workspace:FindFirstChild("Leaderboard_Backboard", true)
local leaderboardGui = leaderboardBackboard:WaitForChild("LeaderboardGui")
--player names container
local playerNamesFrame = Instance.new("Frame")
playerNamesFrame.Name = "PlayerNames"
playerNamesFrame.Size = UDim2.new(1, 0, 1, 0)
playerNamesFrame.Position = UDim2.new(0, 0, 0, 0)
playerNamesFrame.BackgroundTransparency = 1
playerNamesFrame.ZIndex = 2
playerNamesFrame.Parent = leaderboardGui
--cps values container
local cpsValuesFrame = Instance.new("Frame")
cpsValuesFrame.Name = "CPSValues"
cpsValuesFrame.Size = UDim2.new(1, 0, 1, 0)
cpsValuesFrame.Position = UDim2.new(0, 0, 0, 0)
cpsValuesFrame.BackgroundTransparency = 1
cpsValuesFrame.ZIndex = 2
cpsValuesFrame.Parent = leaderboardGui

local playerNameLabels = {}
local cpsValueLabels = {}

--create player name labels
for i = 1, 10 do
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = `PlayerName{i}`
	nameLabel.Size = UDim2.new(0.42, 0, 0.048, 0)
	nameLabel.Position = UDim2.new(0.25, 0, 0.331 + (i - 1) * 0.0556, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = `Player {i}`
	nameLabel.TextColor3 = Color3.fromRGB(64, 51, 49)
	nameLabel.TextScaled = true
	nameLabel.Font = Enum.Font.Gotham
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.ZIndex = 3
	nameLabel.Parent = playerNamesFrame
	playerNameLabels[i] = nameLabel
	--create cps labels
	local cpsLabel = Instance.new("TextLabel")
	cpsLabel.Name = `CPSValue{i}`
	cpsLabel.Size = UDim2.new(0.16, 0, 0.048, 0)
	cpsLabel.Position = UDim2.new(0.68, 0, 0.331 + (i - 1) * 0.0556, 0)
	cpsLabel.BackgroundTransparency = 1
	cpsLabel.Text = `0`
	cpsLabel.TextColor3 = Color3.fromRGB(64, 51, 49)
	cpsLabel.TextScaled = true
	cpsLabel.Font = Enum.Font.Gotham
	cpsLabel.TextXAlignment = Enum.TextXAlignment.Right
	cpsLabel.ZIndex = 3
	cpsLabel.Parent = cpsValuesFrame
	cpsValueLabels[i] = cpsLabel
end

local function formatCPS(value)
	if value >= 1e12 then
		return string.format("%.2fT", value / 1e12)
	elseif value >= 1e9 then
		return string.format("%.2fB", value / 1e9)
	elseif value >= 1e6 then
		return string.format("%.2fM", value / 1e6)
	elseif value >= 1e3 then
		return string.format("%.2fK", value / 1e3)
	else
		return tostring(value)
	end
end

local function updateLeaderboard()
	local leaderboardData = getTopPlayers()

	for i = 1, 10 do
		local playerData = leaderboardData[i]

		if playerData then
			playerNameLabels[i].Text = playerData.name
			cpsValueLabels[i].Text = formatCPS(playerData.cps)
		else
			playerNameLabels[i].Text = "-"
			cpsValueLabels[i].Text = "-"
		end
	end
end

--auto refresh every 60secs
updateLeaderboard()
while true do
	task.wait(60)
	updateLeaderboard()
end
