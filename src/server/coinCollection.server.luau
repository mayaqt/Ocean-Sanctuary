--service
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
--connect to PlayerData
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
--workspace
local PlayerIslands = Workspace:WaitForChild("PlayerIslands")
--replicated storage
local CoinBurstEvent = ReplicatedStorage:WaitForChild("CoinBurstEvent")
--debounce
local collecting = {}

local function animateCollector(coinCollector, originalCFrame, pressed)
	local pressedCFrame = originalCFrame + Vector3.new(0, -0.3, 0)
	local targetCFrame
	if pressed then
		targetCFrame = pressedCFrame
	else
		targetCFrame = originalCFrame
	end
	local pressTween = TweenService:Create(
		coinCollector,
		TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CFrame = targetCFrame }
	)
	pressTween:Play()
	pressTween.Completed:Wait()
end

local function collectCoins(player, island, coinCollector)
	--check island ownership
	if island:GetAttribute("OwnerUserId") ~= player.UserId then
		return
	end
	--prevent repeated collection
	if collecting[player.UserId] then
		return
	end
	collecting[player.UserId] = true
	--wait until player data is loaded
	local data = PlayerData.GetData(player)

	while player.Parent and not data do
		task.wait(0.1)
		data = PlayerData.GetData(player)
	end

	if not player.Parent or not data then
		collecting[player.UserId] = nil
		return
	end
	--get uncollected coins
	local uncollectedCoins = data.IslandEarnings.UncollectedCoins
	--only collect if there are coins available
	if uncollectedCoins > 0 then
		--play the sound for 1 sec
		local collectionSound = coinCollector:FindFirstChild("CollectionSound")
		if collectionSound then
			collectionSound:Play()
			task.delay(1, function()
				collectionSound:Stop()
				collectionSound.TimePosition = 0
			end)
		end
		--transfer coins
		data.Coins += uncollectedCoins
		--reset uncollected coins
		data.IslandEarnings.UncollectedCoins = 0
		--update player attributes
		player:SetAttribute("Coins", data.Coins)
		player:SetAttribute("UncollectedCoins", 0)
        --show coin burst effect
		CoinBurstEvent:FireClient(player, coinCollector)
		print(`{player.Name} collected {uncollectedCoins} coins!`)
	end
	--release debounce
	task.wait(1)
	collecting[player.UserId] = nil
end

local function setupCollector(player)
	--find player's island
	local island = PlayerIslands:WaitForChild(`{player.Name}'s Island`, 30)
	if not island then
		warn(`Island not found for {player.Name}`)
		return
	end
	--find coin collector
	local coinCollector = island:WaitForChild("CoinCollector", 10)
	if not coinCollector then
		warn(`CoinCollector not found for {player.Name}`)
		return
	end
	--store original poeition of coin collector
	local originalCFrame = coinCollector.CFrame
	--find collection trigger
	local collectionTrigger = island:WaitForChild("CollectionTrigger", 10)
	if not collectionTrigger then
		warn(`CollectionTrigger not found for {player.Name}`)
		return
	end
	--update the touch detection
	local touchingParts = {}
	--detect when the player steps onto the collector
	collectionTrigger.Touched:Connect(function(hit)
		local character = hit:FindFirstAncestorOfClass("Model")
		if not character then
			return
		end

		local playerTouching = Players:GetPlayerFromCharacter(character)
		if playerTouching ~= player then
			return
		end
		--remember the body part touching the collector
		if touchingParts[hit] then
			return
		end
		local wasEmpty = next(touchingParts) == nil
		touchingParts[hit] = true
		--press the collector
		if wasEmpty then
			animateCollector(coinCollector, originalCFrame, true)
		end
		--collect coins
		collectCoins(player, island, coinCollector)
	end)
	--detect when the player leaves the collector
	collectionTrigger.TouchEnded:Connect(function(hit)
		if not touchingParts[hit] then
			return
		end
		touchingParts[hit] = nil
		--release only when no body parts are touching
		if next(touchingParts) == nil then
			animateCollector(coinCollector, originalCFrame, false)
		end
	end)
end
--setup for new players
Players.PlayerAdded:Connect(setupCollector)
--handle players in server
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(setupCollector, player)
end
