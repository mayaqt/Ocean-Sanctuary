--service
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NumberFormatter = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NumberFormatter"))

--player
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local mainHUD = playerGui:WaitForChild("MainHUD")

--find coins text label
local coinsLabel
local cpsLabel

for _, object in ipairs(mainHUD:GetDescendants()) do
	if object:IsA("TextLabel") then
		if object.Text == "0" then
			coinsLabel = object
        elseif object.Text == "+0/s" then
            cpsLabel = object
		end
	end
end

if not coinsLabel then
	warn(`Coins TextLabel not founc!`)
	return
end

--update coins display
local function updateCoins()
	local coins = player:GetAttribute("Coins")
	if coins ~= nil and coinsLabel then
		coinsLabel.Text = NumberFormatter.Format(coins)
	end
end
--update cps display
local function updateCPS()
    local cps = player:GetAttribute("TotalCPS") or 0
    if cpsLabel then
        cpsLabel.Text = `+{NumberFormatter.Format(cps)}/s`
    end
end

updateCoins()
updateCPS()
player:GetAttributeChangedSignal("Coins"):Connect(updateCoins)
player:GetAttributeChangedSignal("TotalCPS"):Connect(updateCPS)