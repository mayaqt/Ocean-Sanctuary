--services
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NumberFormatter = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NumberFormatter"))
--player
local player = Players.LocalPlayer
--folders
local PlayerIslands = Workspace:WaitForChild("PlayerIslands")
--tank prices
local tankPrices = {
	TankPurchasePad2 = 200,
	TankPurchasePad3 = 500,
}
--track islands already being watched
local watchedIslands = {}
local watchedPads = {}

--update purchase pad appearance
local function updatePurchasePads()
	local coins = player:GetAttribute("Coins") or 0

	for _, island in ipairs(PlayerIslands:GetChildren()) do
		local OwnerUserId = island:GetAttribute("OwnerUserId")
		local isMyIsland = OwnerUserId == player.UserId
		--watch for island ownership being assigned
		if not watchedIslands[island] then
			watchedIslands[island] = true
			island:GetAttributeChangedSignal("OwnerUserId"):Connect(updatePurchasePads)
		end
		for padName, price in pairs(tankPrices) do
			local pad = island:FindFirstChild(padName, true)
			if pad and pad:IsA("BasePart") then
				--watch pad changes
				if not watchedPads[pad] then
					watchedPads[pad] = true
					pad:GetAttributeChangedSignal("Unlocked"):Connect(updatePurchasePads)
					pad:GetAttributeChangedSignal("Purchased"):Connect(updatePurchasePads)
				end
				--hide other players' pad
				if not isMyIsland then
					pad.LocalTransparencyModifier = 1
				else
					local unlocked = pad:GetAttribute("Unlocked") == true
					local purchased = pad:GetAttribute("Purchased") == true
					--hide locked or purchased pads
					local purchaseLabel = pad:FindFirstChild("PurchaseLabel")
					if purchaseLabel then
						local background = purchaseLabel:FindFirstChild("Background")
						if background then
							local priceLabel = background:FindFirstChild("TankPrice")
							if priceLabel then 
								priceLabel.Text = `{NumberFormatter.Format(price)} Coins`
							end
						end
					end
					if not unlocked or purchased then
						pad.LocalTransparencyModifier = 1
						if purchaseLabel then
							purchaseLabel.Enabled = false
						end
					else
						pad.LocalTransparencyModifier = 0
						if purchaseLabel then
							purchaseLabel.Enabled = true
						end
					end
					--update colour based on coins
					if coins >= price then
						pad.Color = Color3.fromRGB(18, 160, 46)
					else
						pad.Color = Color3.fromRGB(170, 21, 21)
					end
				end
			end
		end
	end
end

--update when coins change
player:GetAttributeChangedSignal("Coins"):Connect(updatePurchasePads)
--update when islands are added
PlayerIslands.DescendantAdded:Connect(function()
	task.defer(updatePurchasePads)
end)
--initial update
updatePurchasePads()
