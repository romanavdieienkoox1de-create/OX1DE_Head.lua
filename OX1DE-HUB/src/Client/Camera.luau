local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Camera = {}
local action = "OX1DE_FreecamMovement"
local held = {}
local original, activeCamera, position, yaw, pitch
local rotating = false

function Camera.stop()
	if not activeCamera then return end
	activeCamera.CFrame = original.cframe
	activeCamera.Focus = original.focus
	local subject = original.subject
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if original.localHumanoid and humanoid then subject = humanoid end
	if subject and subject.Parent then activeCamera.CameraSubject = subject end
	activeCamera.CameraType = original.type
	UserInputService.MouseBehavior = original.mouse
	ContextActionService:UnbindAction(action)
	table.clear(held)
	rotating = false
	activeCamera, original = nil, nil
end

local function start(camera)
	local subject = camera.CameraSubject
	local character = Players.LocalPlayer.Character
	original = {type = camera.CameraType, cframe = camera.CFrame, focus = camera.Focus,
		subject = subject, mouse = UserInputService.MouseBehavior,
		localHumanoid = subject and character and subject:IsDescendantOf(character)}
	activeCamera = camera
	position = camera.CFrame.Position
	pitch, yaw = camera.CFrame:ToOrientation()
	camera.CameraType = Enum.CameraType.Scriptable
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	ContextActionService:BindActionAtPriority(action, function(_, state, input)
		held[input.KeyCode] = state == Enum.UserInputState.Begin or state == Enum.UserInputState.Change
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D)
end

UserInputService.WindowFocusReleased:Connect(function()
	table.clear(held)
	if rotating then UserInputService.MouseBehavior = Enum.MouseBehavior.Default end
	rotating = false
end)

function Camera.step(camera, enabled, speed, delta, menuOpen)
	if activeCamera and (activeCamera ~= camera or not enabled) then Camera.stop() end
	if not enabled or not camera then return end
	if not activeCamera then start(camera) end

	local rotate = not menuOpen and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	if rotate ~= rotating then
		UserInputService.MouseBehavior = rotate and Enum.MouseBehavior.LockCurrentPosition or Enum.MouseBehavior.Default
		rotating = rotate
	end
	if rotate then
		local mouse = UserInputService:GetMouseDelta()
		yaw -= mouse.X * 0.003
		pitch = math.clamp(pitch - mouse.Y * 0.003, -1.55, 1.55)
	end
	local rotation = CFrame.fromOrientation(pitch, yaw, 0)
	if not menuOpen and not UserInputService:GetFocusedTextBox() then
		local x = (held[Enum.KeyCode.D] and 1 or 0) - (held[Enum.KeyCode.A] and 1 or 0)
		local z = (held[Enum.KeyCode.S] and 1 or 0) - (held[Enum.KeyCode.W] and 1 or 0)
		local motion = Vector3.new(x, 0, z)
		if motion.Magnitude > 0 then
			position += rotation:VectorToWorldSpace(motion.Unit) * speed * math.min(delta, 0.1)
		end
	end
	camera.CFrame = CFrame.new(position) * rotation
	camera.Focus = camera.CFrame * CFrame.new(0, 0, -12)
end

return Camera
