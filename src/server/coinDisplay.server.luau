--service
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NumberFormatter = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NumberFormatter"))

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
	--find the coin display
	local coinDisplay = coinCollector:WaitForChild("CoinDisplay", 10)
	if not coinDisplay then
		warn(`CoinDisplay not found for {player.Name}`)
		return
	end
	--find amount label
	local amountLabel = coinDisplay:WaitForChild("AmountLabel3D", 10)
	if not amountLabel then
		warn(`No AmountLabel3D labels found for {player.Name}`)
		return
	end
	--update both displays
	local function updateDisplay()
		local amount = player:GetAttribute("UncollectedCoins") or 0
		amountLabel.Text = NumberFormatter.Format(math.floor(amount))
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
