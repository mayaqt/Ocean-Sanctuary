local Workspace = game:GetService("Workspace")
local Island = Workspace:WaitForChild("Island")
local FishTank = Island:WaitForChild("FishTank")

local rockCount = 5

for i = 1, rockCount do
	local rock = Instance.new("Part")
	local rockSize = math.random(1, 3)
	local rockColor = math.random(80, 160)

	rock.Shape = Enum.PartType.Ball
	rock.Size = Vector3.new(rockSize, rockSize * 0.6, rockSize * 0.8)
	rock.Material = Enum.Material.Rock
	rock.Color = Color3.fromRGB(rockColor, rockColor, rockColor)
	rock.Position = Vector3.new(math.random(-6, 6), 4, math.random(-3, 3))
	rock.Anchored = true
	rock.Parent = FishTank
end

print(`testing rocks`)
