local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("OX1DE")
local Settings = require(Shared.Settings)
local Aim = require(script.Aim)
local Esp = require(script.Esp)
local Camera = require(script.Camera)
local Menu = require(script.Menu)
local player = Players.LocalPlayer

local remotes = Shared:WaitForChild("Remotes")
local hitbox = remotes:WaitForChild("Hitbox")
local preferences = remotes:WaitForChild("Preferences")
local settings = Settings.clean()
local busy = false
local revision = 0

local gui = Instance.new("ScreenGui")
gui.Name = "OX1DE_HUB"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.None
gui.ClipToDeviceSafeArea = false
gui.DisplayOrder = 20
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local overlay = Instance.new("Frame")
overlay.Name = "Overlays"
overlay.BackgroundTransparency = 1
overlay.Size = UDim2.fromScale(1, 1)
overlay.Parent = gui

local fov = Instance.new("Frame")
fov.Name = "FOV"
fov.BackgroundTransparency = 1
fov.Position = UDim2.fromScale(0.5, 0.5)
fov.AnchorPoint = Vector2.new(0.5, 0.5)
fov.Visible = false
fov.Parent = overlay
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0.5, 0)
corner.Parent = fov
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 48, 48)
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Thickness = 2
stroke.Parent = fov

local menu
local function refresh()
	local diameter = settings.Radius * 2
	fov.Size = UDim2.fromOffset(diameter, diameter)
	menu:refresh()
end

local function replace(data)
	revision += 1
	for name, value in pairs(data) do settings[name] = value end
	hitbox:FireServer(settings.Hitbox)
	refresh()
end

local function change(name, value)
	if settings[name] == value then return end
	settings[name] = value
	revision += 1
	if name == "Hitbox" then hitbox:FireServer(value) end
	refresh()
end

local function request(action)
	if busy then return end
	busy = true
	local requestedRevision = revision
	menu:message(action == "Load" and "Загрузка…" or "Сохранение…")
	local ok, success, result = pcall(function()
		return preferences:InvokeServer(action, action == "Save" and table.clone(settings) or nil)
	end)
	busy = false
	if not ok or not success then
		menu:message(ok and result or "Сервер недоступен")
		return
	end
	if action == "Load" then
		if requestedRevision ~= revision then
			menu:message("Настройки изменились во время загрузки. Повторите загрузку")
			return
		end
		replace(Settings.clean(result))
	end
	menu:message(action == "Load" and "Настройки загружены" or "Настройки сохранены")
end

menu = Menu.new(gui, settings, {change = change})
menu:toggle("Combat", "AIM", "Aim")
menu:choices("Combat", "Target Part", "Target", {"Head", "Body", "Legs"})
menu:slider("Combat", "Hitbox", "Hitbox", Settings.ranges.Hitbox)
menu:toggle("Combat", "FOV", "Fov")
menu:slider("Combat", "Радиус FOV", "Radius", Settings.ranges.Radius)
menu:toggle("ESP", "Player ESP", "Esp")
for _, key in {"Name", "Distance", "Box", "Skeleton", "Outline", "Health"} do
	menu:toggle("ESP", key .. " ESP", key)
end
menu:toggle("ESP", "Предмет в руках", "Equipped")
menu:toggle("Camera", "Free Camera", "Freecam")
menu:slider("Camera", "Скорость камеры", "Speed", Settings.ranges.Speed)
menu:key("AIM", "AimKey")
menu:key("Free Camera", "CameraKey")
menu:key("Меню", "MenuKey")
menu:action("Сохранить настройки", function() request("Save") end)
menu:action("Загрузить настройки", function() request("Load") end)
menu:action("Выключить все функции", function()
	local data = table.clone(settings)
	for name, value in pairs(data) do
		if type(value) == "boolean" then data[name] = false end
	end
	data.Hitbox = 0
	replace(data)
	menu:message("Все функции выключены")
end)
menu:action("Сбросить настройки", function()
	replace(Settings.clean())
	menu:message("Настройки по умолчанию восстановлены")
end)

Input.InputBegan:Connect(function(input, processed)
	if input.UserInputType ~= Enum.UserInputType.Keyboard or Input:GetFocusedTextBox()
		or player:GetAttribute("OX1DEEnabled") ~= true then return end
	local key = input.KeyCode.Name
	if menu.capture then
		if key ~= "Escape" then
			if not Settings.isKey(key) then menu:message("Эта клавиша зарезервирована") return end
			for _, name in Settings.keys do
				if name ~= menu.capture and settings[name] == key then
					menu:message("Клавиша уже назначена")
					return
				end
			end
			change(menu.capture, key)
		end
		menu.capture = nil
		menu:message("")
		menu:refresh()
		return
	end
	if processed then return end
	if key == settings.MenuKey then
		menu:setOpen(not menu.open)
	elseif key == settings.AimKey then
		change("Aim", not settings.Aim)
	elseif key == settings.CameraKey then
		change("Freecam", not settings.Freecam)
		if settings.Freecam and menu.open then menu:setOpen(false) end
	end
end)

player:GetAttributeChangedSignal("OX1DEEnabled"):Connect(function()
	if player:GetAttribute("OX1DEEnabled") ~= true then
		menu:setOpen(false)
		Camera.stop()
	end
end)

refresh()
RunService:BindToRenderStep("OX1DE_Render", Enum.RenderPriority.Camera.Value + 1, function(delta)
	local camera = workspace.CurrentCamera
	local allowed = player:GetAttribute("OX1DEEnabled") == true
	Camera.step(camera, allowed and settings.Freecam, settings.Speed, delta, menu.open)
	fov.Visible = allowed and camera ~= nil and settings.Fov and not settings.Freecam
	if not camera then return end
	if allowed and settings.Aim and not menu.open and not settings.Freecam
		and camera.CameraType ~= Enum.CameraType.Scriptable then
		Aim.step(camera, settings)
	end
	Esp.step(overlay, camera, settings)
end)
