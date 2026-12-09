--service
local ProximityPromptService = game:GetService("ProximityPromptService")

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if prompt.Parent.Name ~= "FishingSpot" and prompt.Name ~= "ManageTankPrompt" then
		return
	end

	local fishTank = prompt:FindFirstAncestorWhichIsA("Model")
	local island = fishTank.Parent
	if not island then
		return
	end

	if island:GetAttribute("OwnerUserId") ~= player.UserId then
		return
	end

	print(`This fish tank is in {island.Name}.`)
end)
