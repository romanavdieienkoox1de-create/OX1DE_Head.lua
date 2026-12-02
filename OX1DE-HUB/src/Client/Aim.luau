local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("OX1DE")
local Characters = require(Shared.Players)
local Aim = {}

function Aim.step(camera, settings)
	local viewer = Players.LocalPlayer
	local character = Characters.alive(viewer)
	if not character then return end
	local center = camera.ViewportSize / 2
	local origin = camera.CFrame.Position
	local bestDistance = settings.Radius
	local bestPart
	local params = Characters.rayParams(character)

	for _, player in Players:GetPlayers() do
		if not Characters.opponent(viewer, player) then continue end
		local target = Characters.alive(player)
		if not target then continue end
		for _, part in Characters.targetParts(target, settings.Target) do
			local projected, visible = camera:WorldToViewportPoint(part.Position)
			if not visible or projected.Z <= 0 then continue end
			local distance = (Vector2.new(projected.X, projected.Y) - center).Magnitude
			if distance >= bestDistance then continue end
			local hit = workspace:Raycast(origin, part.Position - origin, params)
			if not hit or hit.Instance:IsDescendantOf(target) then
				bestDistance, bestPart = distance, part
			end
		end
	end

	if bestPart and (bestPart.Position - origin).Magnitude > 0.001 then
		camera.CFrame = CFrame.lookAt(origin, bestPart.Position)
	end
end

return Aim
