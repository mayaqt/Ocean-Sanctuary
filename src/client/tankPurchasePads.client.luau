--services
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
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
				--hide other players' pad locally
				if not isMyIsland then
					pad.LocalTransparencyModifier = 1
				else
					pad.LocalTransparencyModifier = 0
					--update colour based on coins
					if pad:GetAttribute("Purchased") then
						pad.LocalTransparencyModifier = 1
					elseif coins >= price then
						pad.Color = Color3.fromRGB(70, 220, 100)
					else
						pad.Color = Color3.fromRGB(230, 65, 65)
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
