local Settings = {}

Settings.defaults = table.freeze({
	Aim = false, Target = "Head", Hitbox = 0, Fov = true, Radius = 140,
	Esp = false, Name = true, Distance = true, Box = true,
	Skeleton = false, Outline = false, Health = true, Equipped = true,
	Freecam = false, Speed = 36, AimKey = "E", CameraKey = "X", MenuKey = "RightShift",
})

Settings.ranges = {
	Hitbox = {0, 10},
	Radius = {30, 450},
	Speed = {8, 160},
}

Settings.keys = {"AimKey", "CameraKey", "MenuKey"}
local reserved = {W = true, A = true, S = true, D = true, Escape = true, Unknown = true,
	LeftShift = true, Slash = true, Tab = true, Return = true, Space = true,
	LeftControl = true, RightControl = true, Up = true, Down = true, Left = true, Right = true}
local validKey = {}
for _, item in Enum.KeyCode:GetEnumItems() do
	if not reserved[item.Name] and item.Value < Enum.KeyCode.ButtonX.Value and #item.Name > 0 and item.Value ~= 0 then
		validKey[item.Name] = true
	end
end

function Settings.isKey(value)
	return type(value) == "string" and validKey[value] == true
end

function Settings.clean(raw)
	local result = table.clone(Settings.defaults)
	if type(raw) ~= "table" then return result end
	for name, default in pairs(Settings.defaults) do
		local value = raw[name]
		local range = Settings.ranges[name]
		if range and type(value) == "number" and value == value then
			result[name] = math.round(math.clamp(value, range[1], range[2]))
		elseif type(default) == "boolean" and type(value) == "boolean" then
			result[name] = value
		end
	end
	if raw.Target == "Head" or raw.Target == "Body" or raw.Target == "Legs" then
		result.Target = raw.Target
	end
	local used = {}
	for _, name in Settings.keys do
		local key = raw[name] or result[name]
		if not Settings.isKey(key) or used[key] then return result end
		used[key] = true
	end
	for _, name in Settings.keys do
		result[name] = raw[name] or result[name]
	end
	return result
end

return Settings
