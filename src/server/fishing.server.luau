--services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

--replicatedStorage service
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FishData = Shared:WaitForChild("FishData")
local FishingProgressEvent = ReplicatedStorage:WaitForChild("FishingProgressEvent")
local FishModels = ReplicatedStorage:WaitForChild("Fish Models")
--loads module script
local sunlightFish = require(FishData)
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

--arrays
local isFishing = {}
local pendingFish = {}
--create inventory for all players
local Inventories = {}
local activeRods = {}
local carriedFish = {}
local carriedFishModels = {}
local carriedFishTracks = {}
local rodOffsets = {}

Players.PlayerAdded:Connect(function(player)
	--create inventory for each players when they join server
	Inventories[player.UserId] = {}
end)

local function getPlayerData(player)
	local data = PlayerData.GetData(player)
	while not data do
		task.wait()
		data = PlayerData.GetData(player)
	end
	return data
end

--when player leaves the game
Players.PlayerRemoving:Connect(function(player)
	if activeRods[player.UserId] then
		activeRods[player.UserId]:Destroy()
		activeRods[player.UserId] = nil
	end
	if carriedFishModels[player.UserId] then
		carriedFishModels[player.UserId]:Destroy()
	end
	isFishing[player.UserId] = nil
	pendingFish[player.UserId] = nil
	Inventories[player.UserId] = nil
	carriedFish[player.UserId] = nil
	rodOffsets[player.UserId] = nil
end)

local function updateTotalCPS(player)
	--find the player's island
	local playerIsland = nil
	for _, island in ipairs(Workspace.PlayerIslands:GetChildren()) do
		if island:GetAttribute("OwnerUserId") == player.UserId then
			playerIsland = island
			break
		end
	end

	if not playerIsland then
		return
	end

	local totalCPS = 0
	for _, descendant in ipairs(playerIsland:GetDescendants()) do
		--search all the placedfish
		if descendant.Name == "PlacedFish" then
			--total the cps for every fish
			for _, fish in ipairs(descendant:GetChildren()) do
				totalCPS += fish:GetAttribute("CPS") or 0
			end
		end
	end
	player:SetAttribute("TotalCPS", totalCPS)
end

--shows an individual fish's cps popup
local function showCPSPopup(fish, side)
	--find fish's island
	local current = fish.Parent
	local island
	while current and current ~= Workspace do
		if current:GetAttribute("OwnerUserId") then
			island = current
			break
		end
		current = current.Parent
	end
	if not island then
		return
	end
	--find original coin image
	local coinCollector = island:FindFirstChild("CoinCollector")
	if not coinCollector then
		return
	end

	local coinDisplay = coinCollector:FindFirstChild("CoinDisplay")
	if not coinDisplay then
		return
	end

	local originalCoinIcon = coinDisplay:FindFirstChild("CoinIcon")
	if not originalCoinIcon then
		warn(`CoinIcon not found!`)
		return
	end
	--get the fish's cps and primary part
	local cps = fish:GetAttribute("CPS")
	local primaryPart = fish.PrimaryPart
	if not cps or not primaryPart then
		return
	end
	--attachment follows the fish as it swims
	local attachment = Instance.new("Attachment")
	attachment.Name = "CPSPopupAttachment"
	--positive X points towards the fish's head & Y alternates both sides
	attachment.Position = Vector3.new(1, side * 0.6, 0)
	attachment.Parent = primaryPart
	--create popup billboard
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "CPSPopup"
	billboard.Adornee = attachment
	billboard.Size = UDim2.fromOffset(105, 36)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.Parent = attachment
	--create the cps amount
	local label = Instance.new("TextLabel")
	label.Name = "CPSAmount"
	label.Size = UDim2.new(1, -18, 1, 0)
	label.Position = UDim2.fromOffset(18, 0)
	label.BackgroundTransparency = 1
	label.Text = `{tostring(cps)}`
	label.TextColor3 = Color3.fromRGB(254, 200, 41)
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0.3
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = false
	label.TextSize = 18
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Parent = billboard
	--clone the coin image
	local coinIcon = originalCoinIcon:Clone()
	coinIcon.Name = "CPSCoinIcon"
	coinIcon.AnchorPoint = Vector2.new(0, 0.5)
	coinIcon.Position = UDim2.fromOffset(0, 18)
	coinIcon.Size = UDim2.fromOffset(18, 18)
	coinIcon.BackgroundTransparency = 1
	coinIcon.ImageTransparency = 0
	coinIcon.Visible = true
	coinIcon.Parent = billboard
	--animate the popup upwards and fade out
	local animationInfo = TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local floatTween = TweenService:Create(billboard, animationInfo, { StudsOffset = Vector3.new(0, 1, 0) })
	local fadeTween = TweenService:Create(label, animationInfo, {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	local coinFadeTween = TweenService:Create(coinIcon, animationInfo, { ImageTransparency = 1 })
	floatTween:Play()
	fadeTween:Play()
	coinFadeTween:Play()
	--remove temp objects
	task.delay(0.7, function()
		billboard:Destroy()
		attachment:Destroy()
	end)
end
--starts the individual fish cps popups
local function startCPSPopups(fish)
	task.spawn(function()
		local side = 1
		while fish.Parent do
			showCPSPopup(fish, side)
			--switch sides for next popup
			side = -side
			task.wait(1)
		end
	end)
end

local random = Random.new()
--secs for fish to turn around
local turnTime = 0.6
local function swimFish(fish, water)
	while fish.Parent and water.Parent do
		local waterSize = water.Size
		local waterPosition = water.Position
		local currentPosition = fish:GetPivot().Position
		--smaller Y range keeps fish swim fairly
		local randomPosition = Vector3.new(
			waterPosition.X + random:NextNumber(-waterSize.X / 2.5, waterSize.X / 2.5),
			waterPosition.Y + random:NextNumber(-waterSize.Y / 6, waterSize.Y / 6),
			waterPosition.Z + random:NextNumber(-waterSize.Z / 2.5, waterSize.Z / 2.5)
		)
		-- local direction = (randomPosition - currentPosition).Unit
		local distance = (randomPosition - currentPosition).Magnitude
		local speed = 3
		local travelTime = distance / speed
		local startCFrame = fish:GetPivot().Rotation
		local tilt = fish:GetAttribute("Tilt") or 0
		local faceFix = CFrame.Angles(0, math.rad(-90), 0) * CFrame.Angles(math.rad(tilt), 0, 0)
		local endCFrame = (CFrame.lookAt(currentPosition, randomPosition) * faceFix).Rotation
		local elapsedTime = 0

		while elapsedTime < travelTime and fish.Parent and water.Parent do
			--waits for each frame
			elapsedTime += RunService.Heartbeat:Wait()
			--calc movement progress
			local move = math.min(elapsedTime / travelTime, 1)
			local turn = math.min(elapsedTime / turnTime, 1)

			--smoothly interpolates between start and end
			local position = currentPosition:Lerp(randomPosition, move)
			local rotation = startCFrame:Lerp(endCFrame, turn)
			--moves entire fish model
			fish:PivotTo(CFrame.new(position) * rotation)
		end
		task.wait(0.5)
	end
end

--restore fish in tanks when player rejoins
local function restorePlayerFish(player)
	--wait for player's saved data
	local data = getPlayerData(player)
	print("RESTORE STARTED:", player.Name)
	--wait for player's island to load
	local island
	while player.Parent and not island do
		for _, currentIsland in ipairs(Workspace.PlayerIslands:GetChildren()) do
			if currentIsland:GetAttribute("OwnerUserId") == player.UserId then
				island = currentIsland
				break
			end
		end
		if not island then
			task.wait(0.1)
		end
	end
	if not island then
		return
	end
	print("ISLAND FOUND:", island.Name)
	--get all tanks owned by this player
	local tankSlots = {}
	if type(data.Tanks) ~= "table" then
		data.Tanks = { Tank1 = true }
	end
	data.Tanks.Tank1 = true

	for tankNumber = 1, 3 do 
		local tankId = 'Tank{tankNumber}'

		if data.Tanks[tankId] == true then
			local fishTank = island:FindFirstChild(tankId)
			--wait for owned tanks to spawn
			while player.Parent and not fishTank do 
				task.wait(0.1)
				fishTank = island:FindFirstChild(tankId)
			end	
			if fishTank then
				local folder = fishTank:FindFirstChild("PlacedFish")
				local water = fishTank:FindFirstChild("Water_Inside")
				local capacity = fishTank:GetAttribute("Capacity")

				if folder and water and typeof(capacity) == "number" then
					table.insert(tankSlots, {
						tank = fishTank,
						folder = folder,
						water = water, 
						capacity = capacity,
						count = #folder:GetChildren(),
					})
				else
					warn(`Tank setup or Capacity missing for {tankId}`)
				end
			end
		end
	end
	local dataChanged = false
	--restore saved fish without exceeding tank capacity
	for _, record in ipairs(data.Fish) do
		if record.tankId then
			local preferredTankId = record.tankId
			if preferredTankId == "FishTankLv1" then
				preferredTankId = "Tank1"
			end
			--prevent dup restoration
			local alreadyRestored = false
			for _, slots in ipairs(tankSlots) do 
				for _, existingFish in ipairs(slot.folder:GetChildren()) do 
					if existingFish:GetAttribute("UniqueId") == record.uniqueId then
						alreadyRestored = true
						break
					end
				end
				
				if alreadyRestored then
					break
				end
			end
			
			if alreadyRestored then
				continue
			end

			--find the fish's info
			local fishInfo
			for _, info in ipairs(sunlightFish) do
				if info.id == record.speciesId then
					fishInfo = info
					break
				end
			end
			if not fishInfo then
				warn(`Fish data not found for {record.speciesId}`)
				continue
			end
			--find the original fish model
			local fishModel = FishModels:FindFirstChild(record.speciesId)
			if not fishModel then
				warn(`Fish Model not found for {record.speciesId}`)
				continue
			end
			--try the perviously assigned tank first
			local selectedSlot 
			for _, slot in ipairs(tankSlots) do
				if slot.tank.Name == preferredTankId and slot.count < slo.capacity then
					selectedSlot = slot
					break
			end
			end
			--if the tank is full or unavailable, find another
			if not selectedSlot then 
				for _, slot in ipairs(tankSlots) do 
					if slot.count < slot.capacity then 
						selectedSlot = slot
						break
					end
				end
			end
			--keep the fish in inventory if no tank has space
			if not selectedSlot then 
				if record.tankId ~= nil then
					record.tankId = nil
					dataChanged = true
				end
				print(`No tank space for {record.speciesId}. Kept in inventory.`)
				continue
			end
			--update the saved tank assignment
			if record.tankId ~= selectedSlot.tank.Name then
				record.tankId = selectedSlot.tank.Name
				dataChanged = true
			end
			--create fish inside the saved tank
			local placedFish = fishModel:Clone()
			placedFish.Parent = selectedSlot.folder
			placedFish:SetAttribute("CPS", fishInfo.cps)
			placedFish:SetAttribute("UniqueId", record.uniqueId)
			--prevent fish from falling or colliding
			for _, part in ipairs(placedFish:GetDescendants()) do
				if part:IsA("BasePart") then
					part.Anchored = true
					part.CanCollide = false
				end
			end
			--position the fish inside the water
			placedFish:PivotTo(selectedSlot.water.CFrame * CFrame.Angles(math.rad(90), 0, 0))
			--restart fish behaviour
			task.spawn(swimFish, placedFish, selectedSlot.water)
			startCPSPopups(placedFish)
			selectedSlot.count += 1
			print(`Restored {fishInfo.name} in {tankId}`)
		end
	end
	--update tank fish counts
	for _, slot in ipairs(tankSlots) do 
		slot.tank:SetAttribute("FishCount", slot.count)
	end
	--save migrated tank assignments
	if dataChanged then 
		local saved = PlayerData.SavePlayer(player)
		if saved then
			print(`Updated fish tank assignments for {player.Name}`)
		else
			warn(`Could not save updated fish tank assignments for {player.Name}`)
		end
	end
	--recalculate the player's total cps
	updateTotalCPS(player)
	print(`Finished restoring fish for {player.Name}`)
end
--restore fish when players join
Players.PlayerAdded:Connect(function(player)
	task.spawn(restorePlayerFish, player)
end)
--handle players in server
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(restorePlayerFish, player)
end

--player interaction in their own island
ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if prompt.Parent.Name ~= "FishingSpot" and prompt.Name ~= "ManageTankPrompt" then
		return
	end
	if prompt.Name == "ManageTankPrompt" then
		local fishTank = prompt:FindFirstAncestorWhichIsA("Model")
		if not fishTank then
			return
		end

		local island = fishTank.Parent
		if not island then
			return
		end

		local tankId = fishTank:GetAttribute("TankId")
		if not tankId then
			tankId = fishTank.Name
			fishTank:SetAttribute("TankId", tankId)
		end

		if island:GetAttribute("OwnerUserId") ~= player.UserId then
			return
		end
		--checks if player is carrying fish
		if not carriedFish[player.UserId] then
			print(`You are not carrying a fish.`)
			return
		end

		local capacity = fishTank:GetAttribute("Capacity")
		local fishCount = fishTank:GetAttribute("FishCount")
		if fishCount >= capacity then
			print(`Your fish tank is full!`)
			return
		end
		--gets the fish the player is carrying
		local fish = carriedFish[player.UserId]

		local data = getPlayerData(player)
		local fishRecord

		for _, record in ipairs(data.Fish) do
			if record.uniqueId == fish.uniqueId then
				fishRecord = record
				break
			end
		end

		if not fishRecord then
			warn(`Fish record not found!`)
			return
		end

		if fishRecord.tankId ~= nil then
			warn(`This fish is already placed in a tank!`)
			return
		end

		--finds original fish model
		local fishModel = FishModels:FindFirstChild(fish.id)
		if not fishModel then
			warn(`Fish model not found for (fish.name)`)
			return
		end
		--gets tank's fish folder and water part
		local placedFishFolder = fishTank:FindFirstChild("PlacedFish")
		local water = fishTank:FindFirstChild("Water_Inside")
		if not placedFishFolder or not water then
			warn(`Missing PlacedFish folder or Water_inside part!`)
			return
		end
		--creates a copy of fish inside the tank
		local placedFish = fishModel:Clone()
		placedFish.Parent = placedFishFolder
		--store each fish's cps
		placedFish:SetAttribute("CPS", fish.cps)
		placedFish:SetAttribute("UniqueId", fish.uniqueId)
		--updates everytime player adds fish in tank
		updateTotalCPS(player)
		--prevents fish from falling
		for _, part in ipairs(placedFish:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanCollide = false
			end
		end
		--positions the fish in the middle of the water
		placedFish:PivotTo(water.CFrame * CFrame.Angles(math.rad(90), 0, 0))
		--update tank id after successful placement
		fishRecord.tankId = tankId

		local saved = PlayerData.SavePlayer(player)
		if saved then
			print(`Saved {fish.name} in {tankId}`)
		else
			warn(`Failed to save {fish.name} in {tankId}`)
		end
		--lets fish swim independently w/out stopping
		task.spawn(swimFish, placedFish, water)
		--starts fish cps popups
		startCPSPopups(placedFish)
		--update the tank's fish count
		fishTank:SetAttribute("FishCount", fishCount + 1)

		--removes the fish from the player's head
		if carriedFishModels[player.UserId] then
			carriedFishModels[player.UserId]:Destroy()
			carriedFishModels[player.UserId] = nil
		end
		--stops the carrying animation
		if carriedFishTracks[player.UserId] then
			carriedFishTracks[player.UserId]:Stop()
			carriedFishTracks[player.UserId] = nil
		end
		--clears carried fish record
		carriedFish[player.UserId] = nil
		print(`{fish.name} is in the tank`)
		print(`This fish tank is in {island.Name}.`)
		return
	end

	local island = prompt:FindFirstAncestorWhichIsA("Model")
	if not island then
		return
	end

	if island:GetAttribute("OwnerUserId") ~= player.UserId then
		return
	end
	local FishingAssets = island:WaitForChild("FishingAssets")
	--fishingAssets
	local fishingRod = FishingAssets:WaitForChild("fishingRodLv1")
	local displayStand = FishingAssets:WaitForChild("displayStandLv1")
	local emptyDisplayStand = FishingAssets:WaitForChild("emptyDisplayStandLv1")
	local frontStand = FishingAssets:WaitForChild("frontStandLv1")
	local emptyFrontStand = FishingAssets:WaitForChild("emptyFrontStandLv1")
	--stores rod's position to the display stand
	if not rodOffsets[player.UserId] then
		rodOffsets[player.UserId] = displayStand:GetPivot():ToObjectSpace(fishingRod:GetPivot())
	end
	--rod moves when fishing starts
	local frontRodCFrame = frontStand:GetPivot() * rodOffsets[player.UserId]
	--rod returns after collecting the fish
	local displayRodCFrame = displayStand:GetPivot() * rodOffsets[player.UserId]

	local function setModelVisible(model, visible)
		for _, object in ipairs(model:GetDescendants()) do
			if object:IsA("BasePart") then
				object.Transparency = visible and 0 or 1
			end
		end
	end

	local function moveRod(targetCFrame)
		local rodPosition = Instance.new("CFrameValue")
		rodPosition.Value = fishingRod:GetPivot()

		local tween = TweenService:Create(
			rodPosition,
			TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ Value = targetCFrame }
		)

		local connection = rodPosition:GetPropertyChangedSignal("Value"):Connect(function()
			fishingRod:PivotTo(rodPosition.Value)
		end)

		tween:Play()
		tween.Completed:Wait()
		connection:Disconnect()
		rodPosition:Destroy()
	end

	print(`{island.Name} owns this island`)
	local FishingSpot = prompt.Parent
	--checks player's inventories exist or not
	if not Inventories[player.UserId] then
		return
	end
	if pendingFish[player.UserId] then
		--stores caught fish in var
		local fish = pendingFish[player.UserId]
		--check character before collecting fish
		local character = player.Character
		if not character then
			return
		end

		local humanoid = character:FindFirstChild("Humanoid")
		if not humanoid then
			return
		end

		local animator = humanoid:FindFirstChild("Animator")
		if not animator then
			return
		end
		local data = getPlayerData(player)
		--mark fish as discovered
		data.FishIndex[fish.id] = true

		local fishRecord = {
			uniqueId = HttpService:GenerateGUID(false),
			speciesId = fish.id,
			level = 1,
			exp = 0,
			tankId = nil,
		}
		table.insert(data.Fish, fishRecord)
		carriedFish[player.UserId] = {
			id = fish.id,
			name = fish.name,
			rarity = fish.rarity,
			cps = fish.cps,
			uniqueId = fishRecord.uniqueId,
		}

		--create animation instance with the animation id
		local fishCarryAnimation = Instance.new("Animation")
		fishCarryAnimation.AnimationId = "rbxassetid://116174091171903"
		--loads and plays animation
		local fishCarryTrack = animator:LoadAnimation(fishCarryAnimation)
		--saves animation track to player
		carriedFishTracks[player.UserId] = fishCarryTrack
		fishCarryTrack:Play()

		local fishModel = FishModels:FindFirstChild(fish.id)
		--making the character toh hold the fish
		if character and fishModel then
			carriedFishModels[player.UserId] = fishModel:Clone()
			carriedFishModels[player.UserId].Parent = character
			local primaryPart = carriedFishModels[player.UserId].PrimaryPart
			--making the fish move
			for _, part in ipairs(carriedFishModels[player.UserId]:GetChildren()) do
				--unanchor every fish part
				if part:IsA("BasePart") then
					part.Anchored = false

					if part ~= primaryPart then
						--connect all fish part to the primary part
						local weld = Instance.new("WeldConstraint")
						weld.Part0 = primaryPart
						weld.Part1 = part
						weld.Parent = primaryPart
					end
					--prevent fish from bumping into object/player
					part.CanCollide = false
					--prevent fish from adding weight
					part.Massless = true
				end
			end
			--weld the fish to the player's head (will move following the character)
			local head = character:FindFirstChild("Head")
			if head then
				local tilt = carriedFishModels[player.UserId]:GetAttribute("Tilt") or 0
				carriedFishModels[player.UserId]:PivotTo(
					head.CFrame * CFrame.new(0, 2.5, 0) * CFrame.Angles(math.rad(tilt), 0, 0)
				)
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = head
				weld.Part1 = primaryPart
				weld.Parent = head
			end
		else
			warn(`Fish model not found for {fish.name}`)
		end

		pendingFish[player.UserId] = nil

		--player cant start fishing while carrying fish
		-- if carriedFish[player.UserId] then
		-- 	return
		-- end

		isFishing[player.UserId] = false
		prompt.ActionText = "Start Fishing"
		FishingProgressEvent:FireClient(player, "Collected")
		--returning fishing rod to display stand
		setModelVisible(frontStand, false)
		setModelVisible(emptyFrontStand, true)

		setModelVisible(displayStand, false)
		setModelVisible(emptyDisplayStand, true)

		setModelVisible(fishingRod, true)
		moveRod(displayRodCFrame)

		setModelVisible(fishingRod, false)

		setModelVisible(emptyDisplayStand, false)
		setModelVisible(displayStand, true)
	else
		--prevents player from fishing while carrying a fish
		if carriedFish[player.UserId] then
			print(`Place your fish in a tank before fishing again.`)
			return
		end

		--checks if player is already fishing
		if isFishing[player.UserId] then
			print(`{player.Name} is fishing`)
			return
		end
		isFishing[player.UserId] = true
		prompt.Enabled = false
		FishingProgressEvent:FireClient(player, "Start")
		--display becomes empty
		setModelVisible(displayStand, false)
		setModelVisible(emptyDisplayStand, true)
		--front stand displays fishing rod
		setModelVisible(emptyFrontStand, true)
		setModelVisible(frontStand, false)
		--fishing rod moves to the front
		setModelVisible(fishingRod, true)
		moveRod(frontRodCFrame)

		setModelVisible(fishingRod, false)
		setModelVisible(emptyFrontStand, false)
		setModelVisible(frontStand, true)
		--waits for 10 secs
		task.wait(10)
		FishingProgressEvent:FireClient(player, "Ready")
		local randomSunlight = math.random(1, #sunlightFish)
		local selectedFish = sunlightFish[randomSunlight]
		pendingFish[player.UserId] = selectedFish
		prompt.ActionText = "Collect Fish"
		prompt.Enabled = true
	end
end)
