--services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

--ReplicatedStorage
local FishingProgressEvent = ReplicatedStorage:WaitForChild("FishingProgressEvent")

--Players
local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local FishingUi = PlayerGui:WaitForChild("FishingUi")
local ProgressBarBackground = FishingUi:WaitForChild("ProgressBarBackground")
local ProgressFill = ProgressBarBackground:WaitForChild("ProgressFill")
local ProgressText = ProgressBarBackground:WaitForChild("ProgressText")

--listen message from server
FishingProgressEvent.OnClientEvent:Connect(function(message)
	if message == "Start" then
		ProgressBarBackground.Visible = true
		ProgressFill.Reset = true
		ProgressText.Text = "countdown"
	end
end)
