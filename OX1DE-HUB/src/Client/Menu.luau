local TweenService = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local Menu = {}
Menu.__index = Menu

local palette = {
	panel = Color3.fromRGB(17, 17, 17), surface = Color3.fromRGB(29, 29, 29),
	border = Color3.fromRGB(62, 62, 62), white = Color3.fromRGB(245, 245, 245),
	gray = Color3.fromRGB(174, 174, 174), black = Color3.fromRGB(17, 17, 17),
}

local function make(class, parent, properties)
	local instance = Instance.new(class)
	for key, value in properties do instance[key] = value end
	instance.Parent = parent
	return instance
end

local function round(parent, radius)
	make("UICorner", parent, {CornerRadius = UDim.new(0, radius)})
end

local function animate(object, properties)
	return TweenService:Create(object, TweenInfo.new(0.16, Enum.EasingStyle.Quad), properties)
end

local function label(parent, text, size, position, textSize)
	return make("TextLabel", parent, {Text = text, Size = size, Position = position,
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = textSize or 14,
		TextColor3 = palette.white, TextXAlignment = Enum.TextXAlignment.Left})
end

local function button(parent, caption, size, position)
	local item = make("TextButton", parent, {Text = caption, Size = size, Position = position,
		BackgroundColor3 = palette.surface, BorderSizePixel = 0, TextColor3 = palette.white,
		Font = Enum.Font.GothamMedium, TextSize = 13})
	round(item, 7)
	return item
end

local function pointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function moved(input, started)
	return input == started or (started.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement)
end

function Menu.new(gui, settings, callbacks)
	local self = setmetatable({settings = settings, callbacks = callbacks,
		renderers = {}, pages = {}, tabs = {}, open = false}, Menu)
	local window = make("CanvasGroup", gui, {Name = "Menu", AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(470, 450),
		BackgroundColor3 = palette.panel, GroupTransparency = 1, Visible = false, ZIndex = 5})
	self.window = window
	round(window, 16)
	make("UIStroke", window, {Color = palette.border, Thickness = 1})
	local scale = make("UIScale", window, {})
	local function fit()
		local size = gui.AbsoluteSize
		scale.Scale = math.clamp(math.min((size.X - 18) / 470, (size.Y - 18) / 450), 0.35, 1)
		window.Position = UDim2.fromScale(0.5, 0.5)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()

	local header = make("Frame", window, {Active = true, Size = UDim2.new(1, 0, 0, 60),
		BackgroundTransparency = 1})
	local title = label(header, "OX1DE HUB", UDim2.fromOffset(140, 28), UDim2.fromOffset(17, 14), 22)
	title.Font = Enum.Font.GothamBold
	self.summary = label(header, "", UDim2.fromOffset(248, 28), UDim2.fromOffset(164, 14), 12)
	self.summary.TextColor3 = palette.gray
	self.summary.TextXAlignment = Enum.TextXAlignment.Right
	button(header, "×", UDim2.fromOffset(32, 30), UDim2.fromOffset(423, 13)).Activated:Connect(function()
		self:setOpen(false)
	end)

	local dragging, start, initial
	header.InputBegan:Connect(function(input)
		if pointer(input) then dragging, start, initial = input, input.Position, window.AbsolutePosition end
	end)
	Input.InputChanged:Connect(function(input)
		if not dragging or not moved(input, dragging) then return end
		local delta = input.Position - start
		local half = window.AbsoluteSize / 2
		local size = gui.AbsoluteSize
		local center = initial + half + Vector2.new(delta.X, delta.Y)
		window.Position = UDim2.fromOffset(
			math.clamp(center.X, half.X, math.max(half.X, size.X - half.X)),
			math.clamp(center.Y, half.Y, math.max(half.Y, size.Y - half.Y)))
	end)
	Input.InputEnded:Connect(function(input)
		if input == dragging then dragging = nil end
	end)

	for index, name in {"Combat", "ESP", "Camera", "Settings"} do
		local tab = button(window, name, UDim2.fromOffset(103, 33), UDim2.fromOffset(17 + (index - 1) * 111, 60))
		self.tabs[name] = tab
		tab.Activated:Connect(function() self:select(name) end)
		local page = make("ScrollingFrame", window, {Size = UDim2.fromOffset(436, 286),
			Position = UDim2.fromOffset(17, 105), Visible = false, BackgroundTransparency = 1,
			BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3, ScrollBarImageColor3 = palette.gray})
		make("UIListLayout", page, {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
		self.pages[name] = page
	end
	self.status = label(window, "", UDim2.fromOffset(435, 22), UDim2.fromOffset(17, 410), 12)
	self.status.TextColor3 = palette.gray
	self:select("Combat")
	return self
end

function Menu:select(name)
	for pageName, page in self.pages do
		local selected = pageName == name
		page.Visible = selected
		local tab = self.tabs[pageName]
		tab.TextColor3 = selected and palette.black or palette.white
		animate(tab, {BackgroundColor3 = selected and palette.white or palette.surface}):Play()
	end
end

function Menu:setOpen(open)
	self.open = open
	self.capture = nil
	if self.animation then self.animation:Cancel() end
	if open then self.window.Visible = true end
	local animation = animate(self.window, {GroupTransparency = open and 0 or 1})
	self.animation = animation
	animation.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed and not self.open then self.window.Visible = false end
	end)
	animation:Play()
	self:refresh()
end

function Menu:message(value)
	self.status.Text = value
end

function Menu:refresh()
	for _, render in self.renderers do render() end
	local active = {}
	for _, name in {"Aim", "Esp", "Freecam", "Fov"} do
		if self.settings[name] then
			table.insert(active, ({Aim = "AIM", Esp = "ESP", Freecam = "Free Camera", Fov = "FOV"})[name])
		end
	end
	if self.settings.Hitbox > 0 then table.insert(active, "Hitbox " .. self.settings.Hitbox) end
	self.summary.Text = #active > 0 and table.concat(active, " · ") or "Всё выключено"
end

function Menu:row(page, title, height)
	local parent = self.pages[page]
	local row = make("Frame", parent, {Size = UDim2.new(1, -8, 0, height or 35),
		BackgroundColor3 = palette.surface, BorderSizePixel = 0, LayoutOrder = #parent:GetChildren()})
	round(row, 8)
	if title then label(row, title, UDim2.new(0.52, -12, 1, 0), UDim2.fromOffset(11, 0)) end
	return row
end

function Menu:toggle(page, title, key)
	local row = self:row(page, title)
	local control = button(row, "", UDim2.fromOffset(43, 22), UDim2.new(1, -53, 0.5, -11))
	round(control, 99)
	local knob = make("Frame", control, {Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(3, 3), BackgroundColor3 = palette.white, BorderSizePixel = 0})
	round(knob, 99)
	local last
	table.insert(self.renderers, function()
		local enabled = self.settings[key]
		if enabled == last then return end
		last = enabled
		animate(control, {BackgroundColor3 = enabled and palette.white or palette.border}):Play()
		animate(knob, {Position = UDim2.fromOffset(enabled and 24 or 3, 3),
			BackgroundColor3 = enabled and palette.black or palette.white}):Play()
	end)
	control.Activated:Connect(function() self.callbacks.change(key, not self.settings[key]) end)
end

function Menu:choices(page, title, key, values)
	local row = self:row(page, title)
	for index, value in values do
		local item = button(row, value, UDim2.fromOffset(56, 25),
			UDim2.new(1, -10 - (#values - index + 1) * 58, 0.5, -12))
		item.Activated:Connect(function() self.callbacks.change(key, value) end)
		table.insert(self.renderers, function()
			local selected = value == self.settings[key]
			item.BackgroundColor3 = selected and palette.white or palette.border
			item.TextColor3 = selected and palette.black or palette.white
		end)
	end
end

function Menu:slider(page, title, key, limits)
	local row = self:row(page, title)
	local value = label(row, "", UDim2.fromOffset(43, 35), UDim2.new(1, -51, 0, 0), 13)
	value.TextXAlignment = Enum.TextXAlignment.Right
	local track = make("TextButton", row, {Text = "", AutoButtonColor = false,
		Size = UDim2.fromOffset(138, 24), Position = UDim2.new(1, -198, 0.5, -12), BackgroundTransparency = 1})
	local rail = make("Frame", track, {Size = UDim2.new(1, 0, 0, 4),
		Position = UDim2.new(0, 0, 0.5, -2), BackgroundColor3 = palette.border, BorderSizePixel = 0})
	round(rail, 99)
	local fill = make("Frame", rail, {BackgroundColor3 = palette.white, BorderSizePixel = 0})
	round(fill, 99)
	local knob = make("Frame", rail, {Size = UDim2.fromOffset(12, 12), BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = palette.white})
	round(knob, 99)
	local min, max = limits[1], limits[2]
	table.insert(self.renderers, function()
		local current = self.settings[key]
		local fraction = (current - min) / (max - min)
		value.Text = tostring(current)
		fill.Size = UDim2.fromScale(fraction, 1)
		knob.Position = UDim2.fromScale(fraction, 0.5)
	end)

	local held
	local function update(input)
		local fraction = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		self.callbacks.change(key, math.round(min + fraction * (max - min)))
	end
	track.InputBegan:Connect(function(input)
		if pointer(input) then held = input update(input) end
	end)
	Input.InputChanged:Connect(function(input)
		if held and self.open and moved(input, held) then update(input) end
	end)
	Input.InputEnded:Connect(function(input)
		if held == input then held = nil end
	end)
end

function Menu:key(title, key)
	local row = self:row("Settings", title)
	local item = button(row, "", UDim2.fromOffset(107, 27), UDim2.new(1, -115, 0.5, -13))
	item.Activated:Connect(function()
		self.capture = key
		self:message("Нажмите новую клавишу или Esc для отмены")
		self:refresh()
	end)
	table.insert(self.renderers, function()
		item.Text = self.capture == key and "Ожидание…" or self.settings[key]
	end)
end

function Menu:action(title, callback)
	local row = self:row("Settings")
	button(row, title, UDim2.fromScale(1, 1), UDim2.new()).Activated:Connect(callback)
end

return Menu
