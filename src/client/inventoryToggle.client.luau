--service
local Players = game:GetService("Players")
--players
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local mainHUD = playerGui:WaitForChild("MainHUD")
local inventoryFolder = mainHUD:WaitForChild("Inventory")
local inventoryContainer = inventoryFolder:WaitForChild("InventoryContainer")
local inventoryButton = inventoryContainer:WaitForChild("InventoryButton")
local inventoryFrame = inventoryContainer:WaitForChild("InventoryFrame")

inventoryButton.Activated:Connect(function()
	inventoryFrame.Visible = not inventoryFrame.Visible
end)
