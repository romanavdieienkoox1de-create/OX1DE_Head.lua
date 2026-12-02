local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local Shared = ReplicatedStorage:WaitForChild("OX1DE")
local Settings = require(Shared.Settings)
local Config = require(script.Config)
local Combat = require(script.Combat)

local store = DataStoreService:GetDataStore(Config.DataStore)
local sessions = {}

local function register(player)
	sessions[player] = {hitbox = 0, lastRequest = -math.huge, busy = false}
	if Config.AutoEnroll then
		local allowed = Config.AllowedUserIds == nil or table.find(Config.AllowedUserIds, player.UserId) ~= nil
		player:SetAttribute("OX1DEEnabled", allowed)
	end
end

Players.PlayerAdded:Connect(register)
Players.PlayerRemoving:Connect(function(player)
	sessions[player] = nil
	Combat.clear(player)
end)
for _, player in Players:GetPlayers() do register(player) end

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"

local function remote(class, name)
	local object = Instance.new(class)
	object.Name = name
	object.Parent = remotes
	return object
end

local hitbox = remote("RemoteEvent", "Hitbox")
hitbox.OnServerEvent:Connect(function(player, value)
	local session = sessions[player]
	if session and type(value) == "number" and value == value then
		session.hitbox = math.round(math.clamp(value, 0, 10))
	end
end)

local fire = remote("RemoteEvent", "Fire")
fire.OnServerEvent:Connect(function(player, origin, direction)
	local session = sessions[player]
	if session then Combat.fire(player, session.hitbox, origin, direction) end
end)

local preferences = remote("RemoteFunction", "Preferences")
preferences.OnServerInvoke = function(player, action, raw)
	local session = sessions[player]
	if not session or (action ~= "Load" and action ~= "Save") then
		return false, "Недоступно"
	end
	local now = os.clock()
	if session.busy or now - session.lastRequest < 2 then
		return false, "Повторите через пару секунд"
	end
	session.busy = true
	session.lastRequest = now
	local key = "user_" .. player.UserId
	local ok, result = pcall(function()
		if action == "Load" then
			local saved = store:GetAsync(key)
			return saved and Settings.clean(saved)
		end
		local data = Settings.clean(raw)
		store:UpdateAsync(key, function() return data end)
		return data
	end)
	session.busy = false
	if not ok then return false, "DataStore недоступен" end
	if action == "Load" and not result then return false, "Сохранений пока нет" end
	return true, result
end

remotes.Parent = Shared
