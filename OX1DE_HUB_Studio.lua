--[[
OX1DE HUB - Roblox Studio / owner-test build
Place this LocalScript in StarterPlayer > StarterPlayerScripts.
This build intentionally runs only in Roblox Studio or in a user-owned experience
where the local player's UserId matches game.CreatorId.

Features:
- ESP: real player names, distance, HP bar, distance/occlusion fading, outline
- AIM toggle with Head / Body / Legs target selection
- Fly
- Noclip
- FreeCam
- Rebindable AIM/Fly/Noclip/FreeCam keys
- Top status bar: FPS, ping, clock
- Equipment strip: weapon + Helmet/Armor/Pants/Boots/Backpack icons when available
- RightShift toggles the menu

All gameplay-affecting features start OFF.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Safety boundary: Studio, or a live experience owned by this user.
local allowed = RunService:IsStudio()
if not allowed and game.CreatorType == Enum.CreatorType.User then
    allowed = (game.CreatorId == LP.UserId)
end

if not allowed then
    warn("[OX1DE HUB] This Studio/owner-test build only runs in Studio or your own user-owned experience.")
    return
end

local CONFIG = {
    MenuKey = Enum.KeyCode.RightShift,
    AimKey = Enum.KeyCode.F,
    FlyKey = Enum.KeyCode.X,
    NoclipKey = Enum.KeyCode.Z,
    FreeCamKey = Enum.KeyCode.C,

    AimFOV = 180,
    AimSmoothness = 0.18,
    FlySpeed = 60,
    MaxESPDistanceStuds = 1200,
    StudToMeter = 0.28,

    Accent = Color3.fromRGB(225, 45, 45),
    Bg = Color3.fromRGB(16, 17, 20),
    Panel = Color3.fromRGB(24, 25, 30),
    Panel2 = Color3.fromRGB(31, 32, 38),
    Text = Color3.fromRGB(245, 245, 245),
    Muted = Color3.fromRGB(145, 149, 160),
    Green = Color3.fromRGB(80, 220, 120),
}

local state = {
    esp = false,
    aim = false,
    fly = false,
    noclip = false,
    freecam = false,
    targetMode = "Head",
    menuOpen = true,
    rebinding = nil,
}

local gui = Instance.new("ScreenGui")
gui.Name = "OX1DE_HUB"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LP:WaitForChild("PlayerGui")

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = obj
    return c
end

local function stroke(obj, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(55, 57, 66)
    s.Transparency = transparency or 0
    s.Thickness = thickness or 1
    s.Parent = obj
    return s
end

local function textLabel(parent, text, size, color, bold)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text or ""
    l.TextColor3 = color or CONFIG.Text
    l.TextSize = size or 14
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function button(parent, text)
    local b = Instance.new("TextButton")
    b.AutoButtonColor = false
    b.BackgroundColor3 = CONFIG.Panel2
    b.Text = text
    b.TextColor3 = CONFIG.Text
    b.TextSize = 13
    b.Font = Enum.Font.GothamMedium
    b.Parent = parent
    corner(b, 6)
    stroke(b, Color3.fromRGB(58, 60, 70), 0.25, 1)
    b.MouseEnter:Connect(function()
        b.BackgroundColor3 = Color3.fromRGB(40, 41, 49)
    end)
    b.MouseLeave:Connect(function()
        b.BackgroundColor3 = CONFIG.Panel2
    end)
    return b
end

-- Top watermark/status bar
local top = Instance.new("Frame")
top.Name = "TopStatus"
top.AnchorPoint = Vector2.new(0.5, 0)
top.Position = UDim2.new(0.5, 0, 0, 12)
top.Size = UDim2.fromOffset(510, 32)
top.BackgroundColor3 = CONFIG.Bg
top.BackgroundTransparency = 0.06
top.Parent = gui
corner(top, 8)
stroke(top, Color3.fromRGB(56, 58, 68), 0.1, 1)

local logo = textLabel(top, "OX1DE", 14, CONFIG.Text, true)
logo.Position = UDim2.fromOffset(12, 0)
logo.Size = UDim2.fromOffset(80, 32)

local logoHub = textLabel(top, "HUB", 14, CONFIG.Accent, true)
logoHub.Position = UDim2.fromOffset(63, 0)
logoHub.Size = UDim2.fromOffset(45, 32)

local topInfo = textLabel(top, "", 12, CONFIG.Muted, false)
topInfo.Position = UDim2.fromOffset(112, 0)
topInfo.Size = UDim2.new(1, -124, 1, 0)
topInfo.TextXAlignment = Enum.TextXAlignment.Right

-- Menu
local menu = Instance.new("Frame")
menu.Name = "Menu"
menu.AnchorPoint = Vector2.new(0.5, 0.5)
menu.Position = UDim2.fromScale(0.5, 0.53)
menu.Size = UDim2.fromOffset(570, 390)
menu.BackgroundColor3 = CONFIG.Bg
menu.Parent = gui
corner(menu, 12)
stroke(menu, Color3.fromRGB(62, 64, 75), 0.05, 1)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 54)
header.BackgroundTransparency = 1
header.Parent = menu

local title = textLabel(header, "OX1DE HUB", 20, CONFIG.Text, true)
title.Position = UDim2.fromOffset(18, 7)
title.Size = UDim2.fromOffset(220, 26)

local subtitle = textLabel(header, "Owner test build • RightShift to hide", 11, CONFIG.Muted, false)
subtitle.Position = UDim2.fromOffset(18, 31)
subtitle.Size = UDim2.fromOffset(300, 18)

local closeHint = textLabel(header, "LIVE", 11, CONFIG.Accent, true)
closeHint.Position = UDim2.new(1, -64, 0, 17)
closeHint.Size = UDim2.fromOffset(46, 20)
closeHint.TextXAlignment = Enum.TextXAlignment.Center

local separator = Instance.new("Frame")
separator.Position = UDim2.fromOffset(14, 53)
separator.Size = UDim2.new(1, -28, 0, 1)
separator.BackgroundColor3 = Color3.fromRGB(50, 52, 61)
separator.BorderSizePixel = 0
separator.Parent = menu

local left = Instance.new("Frame")
left.Position = UDim2.fromOffset(14, 68)
left.Size = UDim2.fromOffset(264, 304)
left.BackgroundTransparency = 1
left.Parent = menu

local right = Instance.new("Frame")
right.Position = UDim2.fromOffset(292, 68)
right.Size = UDim2.fromOffset(264, 304)
right.BackgroundTransparency = 1
right.Parent = menu

local function section(parent, y, name)
    local f = Instance.new("Frame")
    f.Position = UDim2.fromOffset(0, y)
    f.Size = UDim2.new(1, 0, 0, 136)
    f.BackgroundColor3 = CONFIG.Panel
    f.Parent = parent
    corner(f, 9)
    stroke(f, Color3.fromRGB(55, 57, 67), 0.18, 1)

    local h = textLabel(f, name, 13, CONFIG.Text, true)
    h.Position = UDim2.fromOffset(12, 8)
    h.Size = UDim2.new(1, -24, 0, 22)

    return f
end

local visualSection = section(left, 0, "VISUAL")
local movementSection = section(left, 150, "MOVEMENT")
local combatSection = section(right, 0, "COMBAT")
local settingsSection = section(right, 150, "SETTINGS")

local toggles = {}

local function toggleRow(parent, y, labelText, keyName, bindable)
    local row = Instance.new("Frame")
    row.Position = UDim2.fromOffset(10, y)
    row.Size = UDim2.new(1, -20, 0, 32)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local lbl = textLabel(row, labelText, 13, CONFIG.Text, false)
    lbl.Size = UDim2.new(1, bindable and -92 or -52, 1, 0)

    local bindButton
    if bindable then
        bindButton = button(row, tostring(CONFIG[keyName].Name))
        bindButton.AnchorPoint = Vector2.new(1, 0.5)
        bindButton.Position = UDim2.new(1, -42, 0.5, 0)
        bindButton.Size = UDim2.fromOffset(48, 24)
        bindButton.TextSize = 11
        bindButton.MouseButton1Click:Connect(function()
            state.rebinding = keyName
            bindButton.Text = "..."
        end)
    end

    local sw = Instance.new("TextButton")
    sw.AutoButtonColor = false
    sw.AnchorPoint = Vector2.new(1, 0.5)
    sw.Position = UDim2.new(1, 0, 0.5, 0)
    sw.Size = UDim2.fromOffset(32, 18)
    sw.BackgroundColor3 = Color3.fromRGB(55, 57, 65)
    sw.Text = ""
    sw.Parent = row
    corner(sw, 20)

    local dot = Instance.new("Frame")
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.fromOffset(9, 9)
    dot.Size = UDim2.fromOffset(12, 12)
    dot.BackgroundColor3 = Color3.fromRGB(180, 182, 190)
    dot.Parent = sw
    corner(dot, 20)

    local function paint(on)
        sw.BackgroundColor3 = on and CONFIG.Accent or Color3.fromRGB(55, 57, 65)
        dot.BackgroundColor3 = on and Color3.new(1,1,1) or Color3.fromRGB(180, 182, 190)
        dot.Position = on and UDim2.fromOffset(23, 9) or UDim2.fromOffset(9, 9)
    end

    toggles[keyName or labelText] = {paint = paint, switch = sw, bind = bindButton}
    return sw, paint
end

local espSwitch, paintESP = toggleRow(visualSection, 38, "Player ESP", "ESP", false)
local outlineSwitch, paintOutline = toggleRow(visualSection, 72, "Outline + HP", "OUTLINE", false)
local distanceSwitch, paintDistance = toggleRow(visualSection, 106, "Distance fading", "DISTANCE", false)

-- These three visual switches feed the same ESP system.
local espSub = {outline = true, distanceFade = true}
paintESP(false)
paintOutline(true)
paintDistance(true)

local flySwitch, paintFly = toggleRow(movementSection, 38, "Fly", "FlyKey", true)
local noclipSwitch, paintNoclip = toggleRow(movementSection, 72, "Noclip", "NoclipKey", true)
local freecamSwitch, paintFreecam = toggleRow(movementSection, 106, "Free camera", "FreeCamKey", true)

local aimSwitch, paintAim = toggleRow(combatSection, 38, "AIM", "AimKey", true)

local targetLabel = textLabel(combatSection, "Target", 12, CONFIG.Muted, false)
targetLabel.Position = UDim2.fromOffset(10, 76)
targetLabel.Size = UDim2.fromOffset(80, 24)

local targetButton = button(combatSection, "Head")
targetButton.Position = UDim2.fromOffset(88, 76)
targetButton.Size = UDim2.fromOffset(160, 24)

local fovLabel = textLabel(combatSection, "FOV  " .. tostring(CONFIG.AimFOV), 12, CONFIG.Muted, false)
fovLabel.Position = UDim2.fromOffset(10, 106)
fovLabel.Size = UDim2.fromOffset(238, 20)

local ownerInfo = textLabel(settingsSection, "All active features start OFF.", 12, CONFIG.Muted, false)
ownerInfo.Position = UDim2.fromOffset(10, 38)
ownerInfo.Size = UDim2.new(1, -20, 0, 22)

local ownerInfo2 = textLabel(settingsSection, "ESP uses live player data.", 12, CONFIG.Muted, false)
ownerInfo2.Position = UDim2.fromOffset(10, 66)
ownerInfo2.Size = UDim2.new(1, -20, 0, 22)

local ownerInfo3 = textLabel(settingsSection, "Click a key box to rebind.", 12, CONFIG.Muted, false)
ownerInfo3.Position = UDim2.fromOffset(10, 94)
ownerInfo3.Size = UDim2.new(1, -20, 0, 22)

-- FOV circle
local fovCircle = Instance.new("Frame")
fovCircle.Name = "FOVCircle"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.Size = UDim2.fromOffset(CONFIG.AimFOV * 2, CONFIG.AimFOV * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = gui
corner(fovCircle, 999)
stroke(fovCircle, CONFIG.Accent, 0.2, 1)

-- Equipment strip
local equipment = Instance.new("Frame")
equipment.Name = "Equipment"
equipment.AnchorPoint = Vector2.new(0.5, 1)
equipment.Position = UDim2.new(0.5, 0, 1, -18)
equipment.Size = UDim2.fromOffset(370, 58)
equipment.BackgroundColor3 = CONFIG.Bg
equipment.BackgroundTransparency = 0.08
equipment.Parent = gui
corner(equipment, 9)
stroke(equipment, Color3.fromRGB(56, 58, 68), 0.1, 1)

local eqLayout = Instance.new("UIListLayout")
eqLayout.FillDirection = Enum.FillDirection.Horizontal
eqLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
eqLayout.VerticalAlignment = Enum.VerticalAlignment.Center
eqLayout.Padding = UDim.new(0, 6)
eqLayout.Parent = equipment

local equipmentSlots = {}
local slotNames = {"Weapon", "Helmet", "Armor", "Pants", "Boots", "Backpack"}

for _, slotName in ipairs(slotNames) do
    local slot = Instance.new("Frame")
    slot.Name = slotName
    slot.Size = UDim2.fromOffset(52, 46)
    slot.BackgroundColor3 = CONFIG.Panel2
    slot.Parent = equipment
    corner(slot, 6)
    stroke(slot, Color3.fromRGB(62, 64, 73), 0.25, 1)

    local img = Instance.new("ImageLabel")
    img.Name = "Icon"
    img.BackgroundTransparency = 1
    img.Position = UDim2.fromOffset(8, 4)
    img.Size = UDim2.fromOffset(36, 28)
    img.ScaleType = Enum.ScaleType.Fit
    img.Image = ""
    img.Parent = slot

    local lab = textLabel(slot, slotName, 8, CONFIG.Muted, false)
    lab.Position = UDim2.fromOffset(2, 33)
    lab.Size = UDim2.new(1, -4, 0, 10)
    lab.TextXAlignment = Enum.TextXAlignment.Center

    equipmentSlots[slotName] = img
end

local function normalizeImage(value)
    if value == nil then return "" end
    if typeof(value) == "number" then
        if value <= 0 then return "" end
        return "rbxassetid://" .. tostring(math.floor(value))
    end
    local s = tostring(value)
    if s == "" then return "" end
    if string.find(s, "rbxasset") or string.find(s, "http") then return s end
    local n = tonumber(s)
    if n then return "rbxassetid://" .. tostring(math.floor(n)) end
    return ""
end

local function accessoryTexture(accessory)
    if not accessory then return "" end
    local handle = accessory:FindFirstChild("Handle")
    if not handle then return "" end

    if handle:IsA("MeshPart") and handle.TextureID ~= "" then
        return handle.TextureID
    end

    local mesh = handle:FindFirstChildOfClass("SpecialMesh")
    if mesh and mesh.TextureId ~= "" then
        return mesh.TextureId
    end
    return ""
end

local function findAccessoryByWord(character, word)
    word = string.lower(word)
    for _, obj in ipairs(character:GetChildren()) do
        if obj:IsA("Accessory") and string.find(string.lower(obj.Name), word, 1, true) then
            return obj
        end
    end
end

local function updateEquipment()
    local char = LP.Character
    if not char then
        for _, img in pairs(equipmentSlots) do img.Image = "" end
        return
    end

    local weapon = char:FindFirstChildOfClass("Tool")
    if not weapon then
        local backpack = LP:FindFirstChildOfClass("Backpack")
        weapon = backpack and backpack:FindFirstChildOfClass("Tool")
    end
    equipmentSlots.Weapon.Image = weapon and normalizeImage(weapon.TextureId) or ""

    local helmetIcon = char:GetAttribute("HelmetIcon") or LP:GetAttribute("HelmetIcon")
    if helmetIcon then
        equipmentSlots.Helmet.Image = normalizeImage(helmetIcon)
    else
        equipmentSlots.Helmet.Image = accessoryTexture(findAccessoryByWord(char, "helmet") or findAccessoryByWord(char, "hat"))
    end

    local armorIcon = char:GetAttribute("ArmorIcon") or LP:GetAttribute("ArmorIcon")
    if armorIcon then
        equipmentSlots.Armor.Image = normalizeImage(armorIcon)
    else
        local shirt = char:FindFirstChildOfClass("Shirt")
        equipmentSlots.Armor.Image = shirt and normalizeImage(shirt.ShirtTemplate) or ""
    end

    local pantsIcon = char:GetAttribute("PantsIcon") or LP:GetAttribute("PantsIcon")
    if pantsIcon then
        equipmentSlots.Pants.Image = normalizeImage(pantsIcon)
    else
        local pants = char:FindFirstChildOfClass("Pants")
        equipmentSlots.Pants.Image = pants and normalizeImage(pants.PantsTemplate) or ""
    end

    local bootsIcon = char:GetAttribute("BootsIcon") or LP:GetAttribute("BootsIcon")
    equipmentSlots.Boots.Image = normalizeImage(bootsIcon)

    local backpackIcon = char:GetAttribute("BackpackIcon") or LP:GetAttribute("BackpackIcon")
    if backpackIcon then
        equipmentSlots.Backpack.Image = normalizeImage(backpackIcon)
    else
        equipmentSlots.Backpack.Image = accessoryTexture(findAccessoryByWord(char, "backpack") or findAccessoryByWord(char, "bag"))
    end
end

-- ESP
local espObjects = {}

local function destroyESP(player)
    local e = espObjects[player]
    if not e then return end
    for _, obj in pairs(e) do
        if typeof(obj) == "Instance" then
            pcall(function() obj:Destroy() end)
        end
    end
    espObjects[player] = nil
end

local function makeESP(player, character)
    if player == LP then return end
    destroyESP(player)

    local head = character:WaitForChild("Head", 8)
    local humanoid = character:WaitForChild("Humanoid", 8)
    local root = character:WaitForChild("HumanoidRootPart", 8)
    if not head or not humanoid or not root or player.Character ~= character then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "OX1DE_PlayerInfo"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(210, 52)
    billboard.StudsOffset = Vector3.new(0, 3.05, 0)
    billboard.AlwaysOnTop = true
    billboard.ResetOnSpawn = false
    billboard.Parent = gui

    local name = textLabel(billboard, player.DisplayName, 13, CONFIG.Text, true)
    name.Size = UDim2.new(1, 0, 0, 18)
    name.TextXAlignment = Enum.TextXAlignment.Center

    local info = textLabel(billboard, "", 11, CONFIG.Muted, false)
    info.Position = UDim2.fromOffset(0, 18)
    info.Size = UDim2.new(1, 0, 0, 15)
    info.TextXAlignment = Enum.TextXAlignment.Center

    local hpBg = Instance.new("Frame")
    hpBg.Position = UDim2.new(0.15, 0, 0, 38)
    hpBg.Size = UDim2.new(0.7, 0, 0, 5)
    hpBg.BackgroundColor3 = Color3.fromRGB(50, 52, 59)
    hpBg.BorderSizePixel = 0
    hpBg.Parent = billboard
    corner(hpBg, 10)

    local hp = Instance.new("Frame")
    hp.Size = UDim2.fromScale(1, 1)
    hp.BackgroundColor3 = CONFIG.Green
    hp.BorderSizePixel = 0
    hp.Parent = hpBg
    corner(hp, 10)

    local highlight = Instance.new("Highlight")
    highlight.Name = "OX1DE_Outline"
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = CONFIG.Accent
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.92
    highlight.OutlineTransparency = 0.2
    highlight.Enabled = false
    highlight.Parent = character

    espObjects[player] = {
        billboard = billboard,
        name = name,
        info = info,
        hpBg = hpBg,
        hp = hp,
        highlight = highlight,
        humanoid = humanoid,
        root = root,
        head = head,
        character = character,
    }
end

local function watchPlayer(player)
    if player == LP then return end
    player.CharacterAdded:Connect(function(char)
        task.spawn(makeESP, player, char)
    end)
    player.CharacterRemoving:Connect(function()
        destroyESP(player)
    end)
    if player.Character then
        task.spawn(makeESP, player, player.Character)
    end
end

Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(destroyESP)
for _, p in ipairs(Players:GetPlayers()) do
    watchPlayer(p)
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function isVisible(character, targetPart)
    local origin = Camera.CFrame.Position
    local direction = targetPart.Position - origin
    local ignore = {}
    if LP.Character then table.insert(ignore, LP.Character) end
    rayParams.FilterDescendantsInstances = ignore
    local hit = workspace:Raycast(origin, direction, rayParams)
    return (not hit) or hit.Instance:IsDescendantOf(character)
end

local function updateESP()
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")

    for player, e in pairs(espObjects) do
        local valid = player.Parent == Players and e.character.Parent and e.humanoid.Health > 0 and myRoot
        if not valid then
            e.billboard.Enabled = false
            e.highlight.Enabled = false
            continue
        end

        local studs = (myRoot.Position - e.root.Position).Magnitude
        local inRange = studs <= CONFIG.MaxESPDistanceStuds
        local enabled = state.esp and inRange

        e.billboard.Enabled = enabled
        e.highlight.Enabled = enabled and espSub.outline

        if enabled then
            local meters = studs * CONFIG.StudToMeter
            e.name.Text = player.DisplayName .. (player.DisplayName ~= player.Name and ("  @" .. player.Name) or "")
            e.info.Text = string.format("%.0f m   •   %d / %d HP", meters, math.ceil(e.humanoid.Health), math.ceil(e.humanoid.MaxHealth))

            local ratio = math.clamp(e.humanoid.Health / math.max(e.humanoid.MaxHealth, 1), 0, 1)
            e.hp.Size = UDim2.fromScale(ratio, 1)

            local visible = isVisible(e.character, e.head)
            local distanceAlpha = espSub.distanceFade and math.clamp((studs - 35) / 700, 0, 0.72) or 0
            local occlusionPenalty = visible and 0 or 0.18
            local alpha = math.clamp(distanceAlpha + occlusionPenalty, 0, 0.9)

            e.name.TextTransparency = alpha * 0.55
            e.info.TextTransparency = alpha * 0.65
            e.hpBg.BackgroundTransparency = alpha * 0.45
            e.hp.BackgroundTransparency = alpha * 0.45

            if e.highlight.Enabled then
                e.highlight.OutlineTransparency = math.clamp(0.12 + alpha * 0.78, 0.12, 0.9)
                e.highlight.FillTransparency = math.clamp(0.9 + alpha * 0.09, 0.9, 0.99)
            end
        end
    end
end

-- AIM
local targetPartNames = {
    Head = {"Head"},
    Body = {"UpperTorso", "Torso", "HumanoidRootPart"},
    Legs = {"LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg", "HumanoidRootPart"},
}

local function getAimPart(character)
    for _, name in ipairs(targetPartNames[state.targetMode]) do
        local p = character:FindFirstChild(name)
        if p and p:IsA("BasePart") then return p end
    end
end

local function getAimTarget()
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local best, bestDist

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and player.Character then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            local part = getAimPart(player.Character)
            if hum and hum.Health > 0 and part then
                local v, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen and v.Z > 0 then
                    local screenDist = (Vector2.new(v.X, v.Y) - center).Magnitude
                    if screenDist <= CONFIG.AimFOV and (not bestDist or screenDist < bestDist) then
                        best = part
                        bestDist = screenDist
                    end
                end
            end
        end
    end
    return best
end

-- Fly
local moveKeys = {
    [Enum.KeyCode.W] = false,
    [Enum.KeyCode.A] = false,
    [Enum.KeyCode.S] = false,
    [Enum.KeyCode.D] = false,
    [Enum.KeyCode.Space] = false,
    [Enum.KeyCode.LeftControl] = false,
}

local function setFly(on)
    state.fly = on
    paintFly(on)
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum and not on then hum.PlatformStand = false end
end

local noclipOriginal = {}

local function setNoclip(on)
    state.noclip = on
    paintNoclip(on)

    if not on then
        for part, original in pairs(noclipOriginal) do
            if part and part.Parent then
                part.CanCollide = original
            end
        end
        table.clear(noclipOriginal)
    end
end

-- FreeCam
local freecam = {
    oldType = nil,
    oldSubject = nil,
    oldMouse = nil,
    position = nil,
    yaw = 0,
    pitch = 0,
    keys = {W=false,A=false,S=false,D=false,Q=false,E=false},
}

local function setFreecam(on)
    if state.freecam == on then return end
    state.freecam = on
    paintFreecam(on)

    if on then
        freecam.oldType = Camera.CameraType
        freecam.oldSubject = Camera.CameraSubject
        freecam.oldMouse = UserInputService.MouseBehavior
        freecam.position = Camera.CFrame.Position

        local x, y, _ = Camera.CFrame:ToOrientation()
        freecam.pitch = x
        freecam.yaw = y

        Camera.CameraType = Enum.CameraType.Scriptable
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
    else
        Camera.CameraType = freecam.oldType or Enum.CameraType.Custom
        if freecam.oldSubject then Camera.CameraSubject = freecam.oldSubject end
        UserInputService.MouseBehavior = freecam.oldMouse or Enum.MouseBehavior.Default
    end
end

local function setAim(on)
    state.aim = on
    paintAim(on)
    fovCircle.Visible = on
end

local function setESP(on)
    state.esp = on
    paintESP(on)
    if not on then
        for _, e in pairs(espObjects) do
            e.billboard.Enabled = false
            e.highlight.Enabled = false
        end
    end
end

espSwitch.MouseButton1Click:Connect(function() setESP(not state.esp) end)
outlineSwitch.MouseButton1Click:Connect(function()
    espSub.outline = not espSub.outline
    paintOutline(espSub.outline)
end)
distanceSwitch.MouseButton1Click:Connect(function()
    espSub.distanceFade = not espSub.distanceFade
    paintDistance(espSub.distanceFade)
end)
flySwitch.MouseButton1Click:Connect(function() setFly(not state.fly) end)
noclipSwitch.MouseButton1Click:Connect(function() setNoclip(not state.noclip) end)
freecamSwitch.MouseButton1Click:Connect(function() setFreecam(not state.freecam) end)
aimSwitch.MouseButton1Click:Connect(function() setAim(not state.aim) end)

targetButton.MouseButton1Click:Connect(function()
    if state.targetMode == "Head" then
        state.targetMode = "Body"
    elseif state.targetMode == "Body" then
        state.targetMode = "Legs"
    else
        state.targetMode = "Head"
    end
    targetButton.Text = state.targetMode
end)

local function updateBindLabels()
    local map = {
        AimKey = CONFIG.AimKey,
        FlyKey = CONFIG.FlyKey,
        NoclipKey = CONFIG.NoclipKey,
        FreeCamKey = CONFIG.FreeCamKey,
    }
    for k, v in pairs(map) do
        local t = toggles[k]
        if t and t.bind then t.bind.Text = v.Name end
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

    if state.rebinding then
        if input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode ~= CONFIG.MenuKey then
            CONFIG[state.rebinding] = input.KeyCode
        end
        state.rebinding = nil
        updateBindLabels()
        return
    end

    if input.KeyCode == CONFIG.MenuKey then
        state.menuOpen = not state.menuOpen
        menu.Visible = state.menuOpen
        return
    end

    if gameProcessed and not state.freecam then return end

    if input.KeyCode == CONFIG.AimKey then setAim(not state.aim) end
    if input.KeyCode == CONFIG.FlyKey then setFly(not state.fly) end
    if input.KeyCode == CONFIG.NoclipKey then setNoclip(not state.noclip) end
    if input.KeyCode == CONFIG.FreeCamKey then setFreecam(not state.freecam) end

    if moveKeys[input.KeyCode] ~= nil then
        moveKeys[input.KeyCode] = true
    end

    if state.freecam then
        if input.KeyCode == Enum.KeyCode.W then freecam.keys.W = true end
        if input.KeyCode == Enum.KeyCode.A then freecam.keys.A = true end
        if input.KeyCode == Enum.KeyCode.S then freecam.keys.S = true end
        if input.KeyCode == Enum.KeyCode.D then freecam.keys.D = true end
        if input.KeyCode == Enum.KeyCode.Q then freecam.keys.Q = true end
        if input.KeyCode == Enum.KeyCode.E then freecam.keys.E = true end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if moveKeys[input.KeyCode] ~= nil then
        moveKeys[input.KeyCode] = false
    end
    if input.KeyCode == Enum.KeyCode.W then freecam.keys.W = false end
    if input.KeyCode == Enum.KeyCode.A then freecam.keys.A = false end
    if input.KeyCode == Enum.KeyCode.S then freecam.keys.S = false end
    if input.KeyCode == Enum.KeyCode.D then freecam.keys.D = false end
    if input.KeyCode == Enum.KeyCode.Q then freecam.keys.Q = false end
    if input.KeyCode == Enum.KeyCode.E then freecam.keys.E = false end
end)

UserInputService.InputChanged:Connect(function(input)
    if state.freecam and input.UserInputType == Enum.UserInputType.MouseMovement then
        freecam.yaw -= input.Delta.X * 0.0025
        freecam.pitch = math.clamp(freecam.pitch - input.Delta.Y * 0.0025, math.rad(-88), math.rad(88))
    end
end)

RunService.Stepped:Connect(function()
    if state.noclip and LP.Character then
        for _, obj in ipairs(LP.Character:GetDescendants()) do
            if obj:IsA("BasePart") then
                if noclipOriginal[obj] == nil then
                    noclipOriginal[obj] = obj.CanCollide
                end
                obj.CanCollide = false
            end
        end
    end
end)

local fpsFrames = 0
local fpsClock = os.clock()
local fpsValue = 0
local equipmentClock = 0

RunService.RenderStepped:Connect(function(dt)
    fpsFrames += 1
    if os.clock() - fpsClock >= 0.5 then
        fpsValue = math.floor(fpsFrames / (os.clock() - fpsClock))
        fpsFrames = 0
        fpsClock = os.clock()
    end

    local ping = "?"
    pcall(function()
        local item = Stats.Network.ServerStatsItem["Data Ping"]
        if item then
            ping = tostring(math.floor(item:GetValue()))
        end
    end)
    topInfo.Text = string.format("%s   •   %d FPS   •   %s ms", os.date("%H:%M:%S"), fpsValue, ping)

    equipmentClock += dt
    if equipmentClock >= 0.35 then
        equipmentClock = 0
        updateEquipment()
        updateESP()
    end

    if state.fly then
        local char = LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if root and hum then
            hum.PlatformStand = true
            local cf = Camera.CFrame
            local dir = Vector3.zero
            if moveKeys[Enum.KeyCode.W] then dir += cf.LookVector end
            if moveKeys[Enum.KeyCode.S] then dir -= cf.LookVector end
            if moveKeys[Enum.KeyCode.D] then dir += cf.RightVector end
            if moveKeys[Enum.KeyCode.A] then dir -= cf.RightVector end
            if moveKeys[Enum.KeyCode.Space] then dir += Vector3.yAxis end
            if moveKeys[Enum.KeyCode.LeftControl] then dir -= Vector3.yAxis end

            if dir.Magnitude > 0 then dir = dir.Unit end
            root.AssemblyLinearVelocity = dir * CONFIG.FlySpeed
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end

    if state.freecam and freecam.position then
        local rot = CFrame.fromOrientation(freecam.pitch, freecam.yaw, 0)
        local velocity = Vector3.zero
        if freecam.keys.W then velocity += rot.LookVector end
        if freecam.keys.S then velocity -= rot.LookVector end
        if freecam.keys.D then velocity += rot.RightVector end
        if freecam.keys.A then velocity -= rot.RightVector end
        if freecam.keys.E then velocity += Vector3.yAxis end
        if freecam.keys.Q then velocity -= Vector3.yAxis end
        if velocity.Magnitude > 0 then velocity = velocity.Unit end

        freecam.position += velocity * 55 * dt
        Camera.CFrame = CFrame.new(freecam.position) * rot
    elseif state.aim then
        local target = getAimTarget()
        if target then
            local desired = CFrame.lookAt(Camera.CFrame.Position, target.Position)
            Camera.CFrame = Camera.CFrame:Lerp(desired, math.clamp(CONFIG.AimSmoothness, 0.01, 1))
        end
    end
end)

LP.CharacterAdded:Connect(function()
    task.wait(0.4)
    if state.fly then setFly(false) end
    if state.noclip then setNoclip(false) end
    updateEquipment()
end)

updateBindLabels()
updateEquipment()

print("[OX1DE HUB] Loaded. RightShift = menu.")
