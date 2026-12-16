--service
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

--workspace
local PlayerIslands = Workspace:WaitForChild("PlayerIslands")

local function setupCoinDisplay(player)
	--find the player's island
	local island = PlayerIslands:WaitForChild(`{player.Name}'s Island`, 30)
	if not island then
		warn(`Island not found for {player.Name}`)
		return
	end
	--find the coin collector
	local coinCollector = island:WaitForChild("CoinCollector", 10)
	if not coinCollector then
		warn(`CoinCollector not found for {player.Name}`)
		return
	end
	--find both surface gui
	local displayBase = coinCollector:WaitForChild("DisplayBase", 10)
	if not displayBase then
		warn(`DisplayBase not found for {player.Name}`)
		return
	end

	local labels = {}
	for _, descendant in ipairs(displayBase:GetDescendants()) do
		if descendant:IsA("TextLabel") and descendant.Name == "AmountLabel3D" then
			table.insert(labels, descendant)
		end
	end

	if #labels == 0 then
		warn(`No AmountLabel3D labels found for {player.Name}`)
		return
	end
	--update both displays
	local function updateDisplay()
		local amount = player:GetAttribute("UncollectedCoins") or 0
		for _, label in ipairs(labels) do
			label.Text = tostring(math.floor(amount))
		end
	end
	--set initial amount
	updateDisplay()
	--update every time amount changes
	player:GetAttributeChangedSignal("UncollectedCoins"):Connect(updateDisplay)
end

Players.PlayerAdded:Connect(setupCoinDisplay)
--handle players in server
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(setupCoinDisplay, player)
end
