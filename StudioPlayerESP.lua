-- Roblox Studio LocalScript: StarterPlayer > StarterPlayerScripts
-- Player indicators for your own experience; visible only without wall occlusion.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local localPlayer = Players.LocalPlayer
local entries = {}

local function clear(player)
    local e = entries[player]
    if e then
        e.gui:Destroy()
        e.outline:Destroy()
        entries[player] = nil
    end
end

local function attach(player, character)
    if player == localPlayer then return end
    local head = character:WaitForChild("Head", 10)
    local root = character:WaitForChild("HumanoidRootPart", 10)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not head or not root or not humanoid or player.Character ~= character then return end
    clear(player)
    local gui = Instance.new("BillboardGui")
    gui.Name = "PlayerIndicator"
    gui.Adornee = head
    gui.Size = UDim2.fromOffset(220, 54)
    gui.StudsOffset = Vector3.new(0, 2.8, 0)
    gui.AlwaysOnTop = false
    gui.MaxDistance = 200
    gui.Parent = localPlayer:WaitForChild("PlayerGui")
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextStrokeTransparency = 0.25
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Parent = gui
    local outline = Instance.new("Highlight")
    outline.Adornee = character
    outline.DepthMode = Enum.HighlightDepthMode.Occluded
    outline.FillTransparency = 1
    outline.OutlineColor = Color3.new(1, 1, 1)
    outline.Parent = gui
    -- Highlight must be in the 3D scene.
    outline.Parent = character
    entries[player] = {gui = gui, outline = outline, label = label, root = root, humanoid = humanoid}
end

local function watch(player)
    if player == localPlayer then return end
    player.CharacterAdded:Connect(function(character) attach(player, character) end)
    player.CharacterRemoving:Connect(function() clear(player) end)
    if player.Character then task.spawn(attach, player, player.Character) end
end

Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(clear)
for _, player in Players:GetPlayers() do watch(player) end

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed < 0.1 then return end
    elapsed = 0
    local character = localPlayer.Character
    local origin = character and character:FindFirstChild("HumanoidRootPart")
    for player, e in pairs(entries) do
        local distance = origin and (origin.Position - e.root.Position).Magnitude
        local visible = distance ~= nil and distance <= 200 and e.humanoid.Health > 0
        e.gui.Enabled = visible
        e.outline.Enabled = visible
        if visible then
            e.label.Text = string.format("%s\n%d studs | HP %d/%d", player.Name, math.floor(distance), math.ceil(e.humanoid.Health), math.ceil(e.humanoid.MaxHealth))
        end
    end
end)
