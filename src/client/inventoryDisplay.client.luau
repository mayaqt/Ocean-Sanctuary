--service
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
--players
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
--gui ref
local mainHUD = playerGui:WaitForChild("MainHUD")
local inventoryFolder = mainHUD:WaitForChild("Inventory")
local inventoryContainer = inventoryFolder:WaitForChild("InventoryContainer")
local inventoryFrame = inventoryContainer:WaitForChild("InventoryFrame")
local scrollingFrame = inventoryFrame:WaitForChild("ScrollingFrame")
--replicated storage
local GetInventoryData = ReplicatedStorage:WaitForChild("GetInventoryData")
local FishModels = ReplicatedStorage:WaitForChild("Fish Models")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local FishData = require(Shared:WaitForChild("FishData"))

local fishOrder = {}
for index, fish in ipairs(FishData) do 
    fishOrder[fish.id] = index
end

--rarity colours
local rarityColors = {
    Common = Color3.fromRGB(205, 220, 225),
    Uncommon = Color3.fromRGB(160, 210, 160),
    Rare = Color3.fromRGB(120, 175, 235),
    Epic = Color3.fromRGB(185, 140, 225),
    Legendary = Color3.fromRGB(245, 195, 90),
}

--create grid layout
local gridLayout = scrollingFrame :FindFirstChildOfClass("UIGridLayout")
if not gridLayout then
    gridLayout = Instance.new("UIGridLayout")
    gridLayout.Parent = scrollingFrame
end
gridLayout.CellSize = UDim2.fromOffset(150, 170)
gridLayout.CellPadding = UDim2.fromOffset(12, 12)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

--create one card per fish species
local function createFishCard(fish, count, order)
    local card = Instance.new("Frame")
    card.Name = `FishCard_{fish.speciesId}`
    card.Size = UDim2.fromOffset(150, 170)
    card.BackgroundColor3 = rarityColors[fish.rarity] or Color3.fromRGB(200, 200, 200)
    card.BorderSizePixel = 0
    card.LayoutOrder = order
    card:SetAttribute("GeneratedInventoryCard", true)
    card.Parent = scrollingFrame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 0, 0)
    stroke.Thickness = 2
    stroke.Transparency = 0.2
    stroke.Parent = card

    local viewport = Instance.new("ViewportFrame")
    viewport.Name = "FishViewport"
    viewport.Size = UDim2.new(1, -12, 0, 105)
    viewport.Position = UDim2.fromOffset(6, 6)
    viewport.BackgroundTransparency = 1
    viewport.Parent = card

    local fishModel = FishModels:FindFirstChild(fish.speciesId)
    if fishModel then
        local worldModel = Instance.new("WorldModel")
        worldModel.Parent = viewport
        local fishClone = fishModel:Clone()
        fishClone.Parent = worldModel

        for _, part in ipairs(fishClone:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Anchored = true
                part.CanCollide = false
            end
        end
        local tilt = fishClone:GetAttribute("Tilt") or 0
        fishClone:PivotTo(
            CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(tilt), 0, 0)
        )

        local camera = Instance.new("Camera")
        camera.FieldOfView = 35
        camera.Parent = viewport
        viewport.CurrentCamera = camera

        local boxCFrame, boxSize = fishClone:GetBoundingBox()
        local center = boxCFrame.Position
        local largestDimension = math.max(boxSize.X, boxSize.Y, boxSize.Z)
        local distance = largestDimension * 2.5

        camera.CFrame = CFrame.lookAt(
            center + Vector3.new(0, boxSize.Y * 0.1, distance),
            center
        )
    else
        warn(`Fish model not found: {fish.speciesId}`)
    end

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, -12, 0, 25)
    nameLabel.Position = UDim2.fromOffset(6,112)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = fish.name
    nameLabel.TextColor3 = Color3.fromRGB(55, 45, 40)
    nameLabel.TextSize = 16
    nameLabel.Font = Enum.Font.FredokaOne
    nameLabel.TextWrapped = true
    nameLabel.Parent = card

    local rarityLabel = Instance.new("TextLabel")
    rarityLabel.Size = UDim2.new(1, -12, 0, 20)
    rarityLabel.Position = UDim2.fromOffset(6,137)
    rarityLabel.BackgroundTransparency = 1
    rarityLabel.Text = fish.rarity
    rarityLabel.TextColor3 = Color3.fromRGB(75, 65, 60)
    rarityLabel.TextSize = 13
    rarityLabel.Font = Enum.Font.FredokaOne
    rarityLabel.Parent = card

    local countLabel = Instance.new("TextLabel")
    countLabel.Size = UDim2.fromOffset(55, 25)
    countLabel.Position = UDim2.new(1, -61, 1, -27)
    countLabel.BackgroundTransparency = 1
    countLabel.Text = `x{count}`
    countLabel.TextColor3 = Color3.fromRGB(55, 45, 40)
    countLabel.TextSize = 16
    countLabel.Font = Enum.Font.FredokaOne
    countLabel.TextXAlignment = Enum.TextXAlignment.Right
    countLabel.Parent = card
end

--load inventory from server
local function refreshInventory()
    local success, fishList = pcall(function()
        return GetInventoryData:InvokeServer()
    end)
    if not success then 
        warn(`Could not load inventory {fishList}`)
        return
    end
    --remove previously generated cards
    for _, child in ipairs(scrollingFrame:GetChildren()) do 
        if child:GetAttribute("GeneratedInventoryCard") then 
            child:Destroy()
        end
    end
    --group dup fish
    local groupedFish = {}
    for _, fish in ipairs(fishList) do 
        if groupedFish[fish.speciesId] then
            groupedFish[fish.speciesId].count += 1
        else
            groupedFish[fish.speciesId] = {
                fish = fish,
                count = 1,
            }
        end
    end
    --sort fish alphabetically
    local sortedFish = {}
    for _, entry in pairs(groupedFish) do 
        table.insert(sortedFish, entry)
    end
    table.sort(sortedFish, function(a, b)
        return (fishOrder[a.fish.speciesId] or math.huge) < (fishOrder[b.fish.speciesId] or math.huge)
    end)
    --display cards 
    for index, entry in ipairs(sortedFish) do 
        createFishCard(entry.fish, entry.count, index)
    end
end

--refresh whenever inventory opens
inventoryFrame:GetPropertyChangedSignal("Visible"):Connect(function()
    if inventoryFrame.Visible then
        refreshInventory()
    end
end)
if inventoryFrame.Visible then
    refreshInventory()
end