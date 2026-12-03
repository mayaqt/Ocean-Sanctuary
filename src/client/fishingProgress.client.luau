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

--TweenService
--(duration, constant speed, direction)
local tweenInfo = TweenInfo.new(10, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
local fullBar = {
	Size = UDim2.new(1, 0, 1, 0),
}
--stores progress bar animation by TweenService
local ProgressTween = TweenService:Create(ProgressFill, tweenInfo, fullBar)

--listen message from server
FishingProgressEvent.OnClientEvent:Connect(function(message)
	if message == "Start" then
		ProgressBarBackground.Visible = true
		--reset progress bar
		ProgressFill.Size = UDim2.new(0, 0, 1, 0)
		--start animation
		ProgressTween:Play()
		ProgressText.Text = "Fishing..."
	elseif message == "Ready" then
		ProgressText.Text = "Your fishing rod has captured something! Return to the dock to collect it."
		ProgressTween:Cancel()
		ProgressFill.Size = UDim2.new(1, 0, 1, 0)
	elseif message == "Collected" then
		ProgressBarBackground.Visible = false
	end
end)
