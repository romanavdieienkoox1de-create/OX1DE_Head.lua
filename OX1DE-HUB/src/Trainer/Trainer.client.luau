local ReplicatedStorage = game:GetService("ReplicatedStorage")
local fire = ReplicatedStorage:WaitForChild("OX1DE"):WaitForChild("Remotes"):WaitForChild("Fire")

script.Parent.Activated:Connect(function()
	local camera = workspace.CurrentCamera
	if not camera or camera.CameraType == Enum.CameraType.Scriptable then return end
	local center = camera.ViewportSize / 2
	local ray = camera:ViewportPointToRay(center.X, center.Y)
	fire:FireServer(camera.CFrame.Position, ray.Direction)
end)
