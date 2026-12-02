local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("OX1DE")
local Characters = require(Shared.Players)
local Config = require(script.Parent.Config)

local Combat = {}
local lastShot = {}

local function finiteVector(value)
	return typeof(value) == "Vector3" and value.Magnitude < math.huge
end

-- Slab intersection in each body part's local coordinate system.
local function boxEntry(part, origin, direction, expansion, limit)
	local start = part.CFrame:PointToObjectSpace(origin)
	local delta = part.CFrame:VectorToObjectSpace(direction)
	local half = (part.Size + Vector3.one * expansion) / 2
	local entry, exit = 0, limit
	for _, axis in {"X", "Y", "Z"} do
		local position, velocity, bound = start[axis], delta[axis], half[axis]
		if math.abs(velocity) < 1e-7 then
			if math.abs(position) > bound then return nil end
		else
			local first, second = (-bound - position) / velocity, (bound - position) / velocity
			entry = math.max(entry, math.min(first, second))
			exit = math.min(exit, math.max(first, second))
			if exit < entry then return nil end
		end
	end
	return entry
end

function Combat.clear(player)
	lastShot[player] = nil
end

function Combat.fire(player, expansion, origin, direction)
	if not finiteVector(origin) or not finiteVector(direction) or direction.Magnitude < 0.99
		or direction.Magnitude > 1.01 or player:GetAttribute("OX1DEEnabled") ~= true then return end
	local character = Characters.alive(player)
	if not character then return end
	local tool, head = character:FindFirstChild("OX1DE Trainer"), character:FindFirstChild("Head")
	if not tool or not tool:IsA("Tool") or not head or not head:IsA("BasePart") then return end
	local offset = origin - head.Position
	if offset.Magnitude > Config.MaxCameraOriginDistance then return end
	local now = os.clock()
	if now - (lastShot[player] or -math.huge) < Config.FireInterval then return end
	lastShot[player] = now

	direction = direction.Unit
	local params = Characters.rayParams(character)
	if offset.Magnitude > 0.05 and workspace:Raycast(head.Position, offset, params) then return end
	local hit = workspace:Raycast(origin, direction * Config.Range, params)
	local closest = hit and hit.Distance or Config.Range
	local hitCharacter = hit and hit.Instance:FindFirstAncestorOfClass("Model")
	local hitPlayer = hitCharacter and Players:GetPlayerFromCharacter(hitCharacter)
	local victim
	if hitPlayer and Characters.opponent(player, hitPlayer) then
		local _, humanoid = Characters.alive(hitPlayer)
		victim = humanoid
	end
	if expansion > 0 then
		for _, target in Players:GetPlayers() do
			if not Characters.opponent(player, target) then continue end
			local model, humanoid = Characters.alive(target)
			if not model then continue end
			for _, part in model:GetChildren() do
				if not part:IsA("BasePart") or part.Name == "HumanoidRootPart" then continue end
				local entry = boxEntry(part, origin, direction, expansion, closest)
				if entry and entry < closest then
					local obstruction = workspace:Raycast(head.Position, part.Position - head.Position, params)
					if not obstruction or obstruction.Instance:IsDescendantOf(model) then
						closest, victim = entry, humanoid
					end
				end
			end
		end
	end
	if victim then victim:TakeDamage(Config.Damage) end
end

return Combat
