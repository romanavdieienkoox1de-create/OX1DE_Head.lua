local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("OX1DE")
local Characters = require(Shared.Players)

local Esp = {}
local entries = {}
local rigLinks = {
	{"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
	{"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
	{"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
	{"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
	{"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
	{"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
	{"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}
local white = Color3.fromRGB(244, 244, 244)
local corners = {-1, 1}

local function frame(parent, color)
	local object = Instance.new("Frame")
	object.BorderSizePixel = 0
	object.BackgroundColor3 = color
	object.Parent = parent
	return object
end

local function label(parent)
	local object = Instance.new("TextLabel")
	object.BackgroundTransparency = 1
	object.Size = UDim2.fromOffset(200, 17)
	object.AnchorPoint = Vector2.new(0.5, 0)
	object.Font = Enum.Font.GothamMedium
	object.TextSize = 13
	object.TextColor3 = white
	object.TextStrokeTransparency = 0.25
	object.Parent = parent
	return object
end

local function create(parent, character)
	local root = frame(parent, white)
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	local box = frame(root, white)
	box.BackgroundTransparency = 1
	local stroke = Instance.new("UIStroke")
	stroke.Color = white
	stroke.Parent = box
	local bar = frame(root, Color3.fromRGB(24, 24, 24))
	local fill = frame(bar, white)
	fill.AnchorPoint = Vector2.new(0, 1)
	fill.Position = UDim2.fromScale(0, 1)
	local outline = Instance.new("Highlight")
	outline.Adornee = character
	outline.FillTransparency = 1
	outline.OutlineColor = white
	outline.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	outline.Parent = root
	local item = frame(root, white)
	item.BackgroundTransparency = 1
	item.AnchorPoint = Vector2.new(0.5, 0)
	item.Size = UDim2.fromOffset(220, 18)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 4)
	layout.Parent = item
	local icon = Instance.new("ImageLabel")
	icon.Size = UDim2.fromOffset(17, 17)
	icon.BackgroundTransparency = 1
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = item
	local itemName = label(item)
	itemName.AutomaticSize = Enum.AutomaticSize.X
	itemName.Size = UDim2.fromOffset(0, 17)
	itemName.LayoutOrder = 1
	item.Visible = false
	return {root = root, character = character, box = box, name = label(root),
		distance = label(root), bar = bar, fill = fill, outline = outline, lines = {}, item = item, icon = icon, itemName = itemName}
end

local function bounds(camera, model)
	local minimum = Vector2.new(math.huge, math.huge)
	local maximum = -minimum
	local found = false
	for _, part in model:GetChildren() do
		if not part:IsA("BasePart") or part.Name == "HumanoidRootPart" then continue end
		local half = part.Size * 0.5
		for _, x in corners do
			for _, y in corners do
				for _, z in corners do
					local point = camera:WorldToViewportPoint(part.CFrame * (Vector3.new(x, y, z) * half))
					if point.Z <= 0.05 then return nil end
					minimum = Vector2.new(math.min(minimum.X, point.X), math.min(minimum.Y, point.Y))
					maximum = Vector2.new(math.max(maximum.X, point.X), math.max(maximum.Y, point.Y))
					found = true
				end
			end
		end
	end
	local viewport = camera.ViewportSize
	if found and maximum.X >= 0 and maximum.Y >= 0 and minimum.X <= viewport.X and minimum.Y <= viewport.Y then
		return minimum, maximum
	end
	return nil
end

local function skeleton(entry, camera, enabled)
	local used = 0
	if enabled then
		for _, link in rigLinks do
			local first = entry.character:FindFirstChild(link[1])
			local second = entry.character:FindFirstChild(link[2])
			if not first or not second or not first:IsA("BasePart") or not second:IsA("BasePart") then continue end
			local a = camera:WorldToViewportPoint(first.Position)
			local b = camera:WorldToViewportPoint(second.Position)
			if a.Z <= 0 or b.Z <= 0 then continue end
			local direction = Vector2.new(b.X - a.X, b.Y - a.Y)
			used += 1
			local line = entry.lines[used]
			if not line then
				line = frame(entry.root, white)
				line.AnchorPoint = Vector2.new(0.5, 0.5)
				entry.lines[used] = line
			end
			line.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
			line.Size = UDim2.fromOffset(direction.Magnitude, 1)
			line.Rotation = math.deg(math.atan2(direction.Y, direction.X))
			line.Visible = true
		end
	end
	for index = used + 1, #entry.lines do entry.lines[index].Visible = false end
end

local function equipped(entry, settings, middle, bottom)
	local character = entry.character
	local tool = settings.Equipped and character:FindFirstChildOfClass("Tool")
	local name, texture
	if settings.Equipped then
		local source = tool or character
		name = source:GetAttribute("OX1DEItemName")
		if type(name) ~= "string" or name == "" then name = tool and tool.Name end
		texture = source:GetAttribute("OX1DEItemIcon")
		if type(texture) ~= "string" or texture == "" then texture = tool and tool.TextureId end
	end
	entry.item.Visible = type(name) == "string" and name ~= ""
	if not entry.item.Visible then return end
	entry.item.Position = UDim2.fromOffset(middle, bottom + (settings.Distance and 20 or 2))
	entry.itemName.Text = name
	entry.icon.Visible = type(texture) == "string" and texture ~= ""
	entry.icon.Image = entry.icon.Visible and texture or ""
end

local function remove(player)
	local entry = entries[player]
	if entry then
		entry.root:Destroy()
		entries[player] = nil
	end
end

function Esp.step(parent, camera, settings)
	local viewer = Players.LocalPlayer
	local ownCharacter = Characters.alive(viewer)
	local ownRoot = ownCharacter and ownCharacter:FindFirstChild("HumanoidRootPart")
	local active = {}

	if settings.Esp then
		for _, player in Players:GetPlayers() do
			if not Characters.opponent(viewer, player) then continue end
			local character, humanoid = Characters.alive(player)
			if not character then continue end
			active[player] = true
			local entry = entries[player]
			if entry and entry.character ~= character then
				remove(player)
				entry = nil
			end
			if not entry then
				entry = create(parent, character)
				entries[player] = entry
			end
			entry.outline.Enabled = settings.Outline
			local minimum, maximum = bounds(camera, character)
			entry.root.Visible = minimum ~= nil
			if not minimum then continue end
			local size = maximum - minimum
			local middle = (minimum.X + maximum.X) / 2
			entry.box.Position = UDim2.fromOffset(minimum.X, minimum.Y)
			entry.box.Size = UDim2.fromOffset(size.X, size.Y)
			entry.box.Visible = settings.Box
			entry.name.Position = UDim2.fromOffset(middle, minimum.Y - 20)
			entry.name.Text = player.Name
			entry.name.Visible = settings.Name
			entry.distance.Position = UDim2.fromOffset(middle, maximum.Y + 2)
			local targetPosition = character:GetPivot().Position
			local reference = ownRoot and ownRoot.Position or camera.CFrame.Position
			entry.distance.Text = string.format("%.0f studs", (reference - targetPosition).Magnitude)
			entry.distance.Visible = settings.Distance
			entry.bar.Position = UDim2.fromOffset(minimum.X - 7, minimum.Y)
			entry.bar.Size = UDim2.fromOffset(4, size.Y)
			entry.fill.Size = UDim2.fromScale(1, math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1))
			entry.bar.Visible = settings.Health
			equipped(entry, settings, middle, maximum.Y)
			skeleton(entry, camera, settings.Skeleton)
		end
	end
	for player in entries do
		if not active[player] then remove(player) end
	end
end

return Esp
