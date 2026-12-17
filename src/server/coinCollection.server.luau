--service
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
--connect to PlayerData
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
--workspace
local PlayerIslands = Workspace:WaitForChild("PlayerIslands")
--debounce
local collecting = {}

local function animateCollector(coinCollector, pressed)
	local originalCFrame = coinCollector.CFrame
	if not originalCFrame then
		originalCFrame = coinCollector.CFrame
		coinCollector:SetAttribute("OriginalCFrame", originalCFrame)
	end
	local pressedCFrame = originalCFrame + Vector3.new(0, -0.1, 0)
	local targetCFrame
	if pressed then
		targetCFrame = pressedCFrame
	else
		targetCFrame = originalCFrame
	end
	local pressTween = TweenService:Create(
		coinCollector,
		TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CFrame = targetCFrame }
	)
	local releaseTween = TweenService:Create(
		coinCollector,
		TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CFrame = originalCFrame }
	)
	pressTween:Play()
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
		animateCollector(coinCollector)
		--transfer coins
		data.Coins += uncollectedCoins
		--reset uncollected coins
		data.IslandEarnings.UncollectedCoins = 0
		--update player attributes
		player:SetAttribute("Coins", data.Coins)
		player:SetAttribute("UncollectedCoins", 0)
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
	--update the touch detection
	local touchingParts = {}
	--detect when the player steps onto the collector
	coinCollector.Touched:Connect(function(hit)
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
		touchingParts[hit] = true
		--press the collector
		animateCollector(coinCollector, true)
		--collect coins
		collectCoins(player, island, coinCollector)
	end)
	--detect when the player leaves the collector
	coinCollector.TouchEnded:Connect(function(hit)
		if not touchingParts[hit] then
			return
		end
		touchingParts[hit] = nil
		--release only when no body parts are touching
		releaseTween:Play()
	end)
end
--setup for new players
Players.PlayerAdded:Connect(setupCollector)
--handle players in server
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(setupCollector, player)
end
