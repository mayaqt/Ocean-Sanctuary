--service
local Players = game:GetService("Players")

--player
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local mainHUD = playerGui:WaitForChild("MainHUD")

--find coins text label
local coinsLabel
for _, object in ipairs(mainHUD:GetDescendants()) do
	if object:IsA("TextLabel") and object.Text == "12, 450" then
		coinsLabel = object
		break
	end
end

if not coinsLabel then
	warn(`Coins TextLabel not founc!`)
	return
end

--format coins with commas
local function formatNumber(number)
	local formatted = tostring(math.floor(number))

	while true do
		local newFormatted, count = formatted:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
		formatted = newFormatted
		if count == 0 then
			break
		end
	end
	return formatted
end

--update coins display
local function updateCoins()
	local coins = player:GetAttribute("Coins")
	if coins ~= nil then
		coinsLabel.Text = formatNumber(coins)
	end
end

updateCoins()
player:GetAttributeChangedSignal("Coins"):Connect(updateCoins)
