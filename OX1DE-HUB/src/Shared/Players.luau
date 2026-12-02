local Characters = {}

function Characters.alive(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 and character:IsDescendantOf(workspace) then
		return character, humanoid
	end
	return nil, nil
end

function Characters.opponent(viewer, target)
	return viewer ~= target and viewer:GetAttribute("OX1DEEnabled") == true
		and target:GetAttribute("OX1DEEnabled") == true
		and (viewer.Neutral or target.Neutral or viewer.Team == nil or viewer.Team ~= target.Team)
end

local parts = {
	Head = {"Head"},
	Body = {"UpperTorso", "Torso", "HumanoidRootPart"},
	Legs = {"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg"},
}

function Characters.targetParts(character, region)
	local result = {}
	for _, name in parts[region] do
		local part = character:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			table.insert(result, part)
		end
	end
	return result
end

function Characters.rayParams(character)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	params.IgnoreWater = true
	return params
end

return Characters
