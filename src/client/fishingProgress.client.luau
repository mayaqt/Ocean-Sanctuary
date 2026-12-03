--services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

--ReplicatedStorage
local FishingProgressEvent = ReplicatedStorage:WaitForChild("FishingProgressEvent")

--Players
local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local FishingUI = PlayerGui:WaitForChild("FishingUI")
local ProgressBarBackground = FishingUI:WaitForChild("ProgressBarBackground")
local ProgressFill = ProgressBarBackground:WaitForChild("ProgressFill")
local ProgressText = ProgressBarBackground:WaitForChild("ProgressText")

--listen message from server
FishingProgressEvent.OnClientEvent:Connect(function(message)
	if message == "Start" then
		ProgressBarBackground.Visible = true
		--reset progress bar
		ProgressFill.Size = UDim2.new(0, 0, 1, 0)
		ProgressText.Text = "countdown"
	end
end)
