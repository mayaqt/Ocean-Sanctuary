--services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
--player
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
--remote event
local CoinBurstEvent = ReplicatedStorage:WaitForChild("CoinBurstEvent")
--settings
local coinCount = 8
local burstDuration = 0.85

--create coin burst
local function createCoinBurst(coinCollector)
	--find coin icon
	local coinDisplay = coinCollector:FindFirstChild("CoinDisplay")
	if not coinDisplay then
		warn(`CoinDisplay not found!`)
		return
	end

	local originalCoinIcon = coinDisplay:FindFirstChild("CoinIcon")
	if not originalCoinIcon then
		warn(`CoinIcon not found!`)
		return
	end
	--create a temp billboard
	local burstGui = Instance.new("BillboardGui")
	burstGui.Name = "CoinBurstEffect"
	burstGui.Adornee = coinCollector
	burstGui.Size = UDim2.fromOffset(180, 160)
	burstGui.StudsOffset = Vector3.new(0, 7, 0)
	burstGui.AlwaysOnTop = true
	burstGui.LightInfluence = 0
	burstGui.Parent = playerGui
	--create temp coin images
	for i = 1, coinCount do
		local coin = originalCoinIcon:Clone()
		coin.Name = "BurstCoin"
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		coin.Position = UDim2.fromOffset(90, 115)
		coin.Size = UDim2.fromOffset(25, 25)
		coin.BackgroundTransparency = 1
		coin.ImageTransparency = 0
		coin.Visible = true
		coin.Parent = burstGui
		--choose random direction
		local offsetX = math.random(-75, 75)
		local offsetY = math.random(-100, -45)
		local rotation = math.random(-45, 45)
		local delayTime = math.random(0, 15) / 100
		--animate the coin
		local coinTween =
			TweenService:Create(coin, TweenInfo.new(burstDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(90 + offsetX, 115 + offsetY),
				Size = UDim2.fromOffset(18, 18),
				ImageTransparency = 1,
				Rotation = rotation,
			})

		task.delay(delayTime, function()
			if coin.Parent then
				coinTween:Play()
			end
		end)
	end
	--remove the temp effect
	task.delay(burstDuration + 0.1, function()
		burstGui:Destroy()
	end)
end
--listen for coin collection
CoinBurstEvent.OnClientEvent:Connect(createCoinBurst)
