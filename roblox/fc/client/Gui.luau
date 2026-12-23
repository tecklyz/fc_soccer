-- Shows the game's own menus and match display with Roblox GUI objects, and sends clicks back to the game.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local Gui = {}
local DOM, Layout, JS, Game
local screen, root
local recs = {} -- page element -> its Roblox objects
local list, top, kids = {}, nil, {}
local pass, shownVersion, lastLayout = 0, -1, 0
local moving, canvases, scrollers = {}, {}, {}

-- ---------- text ----------
local function fontOf(kind, weight)
	if kind == "display" then return Enum.Font.Oswald end
	if kind == "mono" then return Enum.Font.RobotoMono end
	if weight >= 800 then return Enum.Font.GothamBlack end
	if weight >= 700 then return Enum.Font.GothamBold end
	if weight >= 500 then return Enum.Font.GothamMedium end
	return Enum.Font.Gotham
end
local GROW = { [Enum.Font.Oswald] = 1.22, [Enum.Font.RobotoMono] = 1.15 } -- Roblox text sizes include the line's own spacing
local function sizeOf(font, size) return math.clamp(math.round(size * (GROW[font] or 1.2)), 1, 100) end
local widths = {}
function Gui.measure(s, size, kind, weight)
	local font = fontOf(kind, weight)
	local known = widths[font]
	if not known then
		known = {}
		widths[font] = known
	end
	local w = known[s]
	if not w then
		w = TextService:GetTextSize(s, 50, font, Vector2.new(100000, 1000)).X / 50
		known[s] = w
	end
	return w * sizeOf(font, size) + (if #s > 1 then 1 else 0)
end

local function rgb(c) return Color3.new(math.clamp(c[1], 0, 1), math.clamp(c[2], 0, 1), math.clamp(c[3], 0, 1)) end
local function hex(n) return Color3.fromRGB(n // 65536 % 256, n // 256 % 256, n % 256) end
local function css(v) return Layout.color(tostring(v)) or { 1, 1, 1, 1 } end

-- only touches Roblox when a value really changed
local function set(rec, object, name, value)
	local seen = rec.values[object]
	if not seen then
		seen = {}
		rec.values[object] = seen
	end
	if seen[name] ~= value then
		seen[name] = value
		object[name] = value
	end
end
local function helper(rec, class, wanted)
	local h = rec.extra[class]
	if wanted and not h then
		h = Instance.new(class)
		h.Parent = rec.object
		rec.extra[class] = h
	elseif not wanted and h then
		h:Destroy()
		rec.extra[class] = nil
		rec.values[h] = nil
		return nil
	end
	return h
end

local function gradientKeys(g, under, alpha)
	local stops = {}
	for _, s in g.stops do
		local at, c = math.clamp(s[1], 0, 1), s[2]
		if under then -- a see-through colour over the box's own background
			local a = c[4]
			c = { c[1] * a + under[1] * (1 - a), c[2] * a + under[2] * (1 - a), c[3] * a + under[3] * (1 - a), a + under[4] * (1 - a) }
		end
		local last = stops[#stops]
		if last and at <= last[1] then at = last[1] + 0.001 end
		if at <= 1 and #stops < 18 then table.insert(stops, { at, c }) end
	end
	if #stops == 0 then stops = { { 0, g.stops[#g.stops][2] } } end
	if stops[1][1] > 0 then table.insert(stops, 1, { 0, stops[1][2] }) end
	if stops[#stops][1] < 1 then table.insert(stops, { 1, stops[#stops][2] }) end
	local colors, clear, id = {}, {}, tostring(alpha)
	for _, s in stops do
		local c = s[2]
		table.insert(colors, ColorSequenceKeypoint.new(s[1], rgb(c)))
		table.insert(clear, NumberSequenceKeypoint.new(s[1], math.clamp(1 - c[4] * alpha, 0, 1)))
		id ..= string.format("|%.3f %.2f %.2f %.2f %.2f", s[1], c[1], c[2], c[3], c[4])
	end
	return colors, clear, id
end
local function paint(object, g, under, alpha, old)
	local colors, clear, id = gradientKeys(g, under, alpha)
	id ..= g.angle
	if old and old:GetAttribute("Id") == id then return old end
	if old then old:Destroy() end
	local u = Instance.new("UIGradient")
	u.Color, u.Transparency = ColorSequence.new(colors), NumberSequence.new(clear)
	u.Rotation = g.angle - 90
	u:SetAttribute("Id", id)
	u.Parent = object
	return u
end

-- ---------- shirts and players on cards ----------
local function box(parent, x, y, w, h, color, round, turn)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position, f.Size = UDim2.fromScale(x, y), UDim2.fromScale(w, h)
	f.BackgroundColor3 = color
	f.Rotation = turn or 0
	if round then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(round, 0)
		c.Parent = f
	end
	f.Parent = parent
	return f
end
local function drawShirt(parent, kit, num, look)
	local area = Instance.new("Frame")
	area.Name = "Shirt"
	area.BackgroundTransparency = 1
	area.AnchorPoint, area.Position, area.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1.05
	ratio.Parent = area
	area.Parent = parent
	local body = hex(kit.body)
	local sleeve = if kit.sleeve then hex(kit.sleeve) elseif kit.stripe then hex(kit.stripe) else body
	local top, tall = 0.06, 0.88
	if look then
		top, tall = 0.42, 0.66
		local skin = hex(look.skin or 0xc48d6b)
		box(area, 0.5, 0.39, 0.13, 0.16, skin:Lerp(Color3.new(), 0.12), 0.2) -- neck
		if look.st ~= "0" then box(area, 0.5, 0.17, 0.33, 0.3, hex(look.hair or 0x2a1c12), 0.45) end
		box(area, 0.5, 0.225, 0.28, 0.31, skin, 0.45)
		if look.st ~= "0" then box(area, 0.5, 0.09, 0.27, 0.1, hex(look.hair or 0x2a1c12), 0.5) end
		for _, x in { 0.445, 0.555 } do box(area, x, 0.225, 0.03, 0.035, Color3.fromRGB(25, 20, 20), 0.5) end
		box(area, 0.5, 0.315, 0.08, 0.014, Color3.fromRGB(110, 50, 45), 0.5)
	end
	box(area, 0.2, top + tall * 0.27, 0.2, tall * 0.44, sleeve, 0.15, 33)
	box(area, 0.8, top + tall * 0.27, 0.2, tall * 0.44, sleeve, 0.15, -33)
	box(area, 0.5, top + tall / 2, 0.54, tall, body, 0.08)
	if kit.stripe then
		for i = 1, 5, 2 do box(area, 0.23 + 0.54 * (i + 0.5) / 7, top + tall / 2, 0.54 / 7, tall, hex(kit.stripe)) end
	end
	box(area, 0.5, top + tall * 0.03, 0.2, tall * 0.06, hex(kit.trim or kit.body), 0.4)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint, label.Position, label.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, top + tall * 0.55), UDim2.fromScale(0.46, tall * 0.5)
	label.Font, label.TextScaled = Enum.Font.Oswald, true
	label.Text = tostring(num or "")
	label.TextColor3 = rgb(css(kit.num or "#ffffff"))
	if kit.numStroke then
		label.TextStrokeColor3, label.TextStrokeTransparency = rgb(css(kit.numStroke)), 0
	end
	label.Parent = area
end
local function art(rec, item)
	local d = DOM.data[item.node]
	local id, kit, num, look = nil, nil, nil, nil
	if item.tag == "canvas" then
		kit, num = d.props.kit, d.props.num
		id = kit and `{kit.body}|{kit.stripe}|{kit.sleeve}|{num}`
	else
		local source = d.props.src or d.attrs.src or ""
		local shirt = DOM.shirts[tonumber(source:match("^shirt:(%d+)$")) or 0]
		if shirt then
			kit, num, id = shirt.kit, shirt.num, source
			local a, n = (d.dataset.face or d.dataset.ready or ""):match("^(.-)#(%d+)$")
			if a then
				local ok, found = pcall(Game.namedLook, a, tonumber(n))
				look = if ok and found and found ~= JS.null then found else {}
			end
		end
	end
	if rec.art == id then return end
	rec.art = id
	local old = rec.object:FindFirstChild("Shirt")
	if old then old:Destroy() end
	if kit then drawShirt(rec.object, kit, num, look) end
end

-- ---------- canvases: radar, formation preview, the line you draw for a free kick ----------
local function drawCanvas(rec)
	local item, pen = rec.item, DOM.data[rec.item.node].pen
	if not pen or rec.penVersion == pen.version then return end
	rec.penVersion = pen.version
	rec.shapes = rec.shapes or {}
	local node = item.node
	local sx, sy = item.w / node.width, item.h / node.height
	if node.id == "drawCv" then sx, sy = 1, 1 end
	for i, op in pen.ops do
		local kind = op[1]
		local class = if kind == "text" then "TextLabel" else "Frame"
		local s = rec.shapes[i]
		if s and s.class ~= class then
			s.object:Destroy()
			s = nil
		end
		if not s then
			s = { class = class, object = Instance.new(class), values = {}, extra = {} }
			s.object.BorderSizePixel = 0
			s.object.AnchorPoint = Vector2.new(0.5, 0.5)
			s.object.ZIndex = i
			s.object.Parent = rec.object
			rec.shapes[i] = s
		end
		local o = s.object
		set(s, o, "Visible", true)
		local x, y, w, h, color, turn, line, round = op[2] * sx, op[3] * sy, 0, 0, nil, 0, nil, false
		if kind == "rect" or kind == "frame" then
			w, h, color = op[4] * sx, op[5] * sy, op[6]
			x += w / 2
			y += h / 2
			if kind == "frame" then line = op[7] * sx end
		elseif kind == "disc" or kind == "ring" then
			w = op[4] * 2 * sx
			h, color, round = w, op[5], true
			if kind == "ring" then line = op[6] * sx end
		elseif kind == "line" then
			local x2, y2 = op[4] * sx, op[5] * sy
			w, h = math.sqrt((x2 - x) ^ 2 + (y2 - y) ^ 2) + 1, math.max(1, op[7] * sx)
			turn = math.deg(math.atan2(y2 - y, x2 - x))
			x, y, color = (x + x2) / 2, (y + y2) / 2, op[6]
		else
			local size = tonumber((op[6] or ""):match("([%d%.]+)px")) or 14
			w, h, color = 200, size * 1.4 * sx, op[5]
			set(s, o, "BackgroundTransparency", 1)
			set(s, o, "Font", Enum.Font.Oswald)
			set(s, o, "TextSize", math.max(6, math.round(size * sx * 1.15)))
			set(s, o, "Text", op[4])
			set(s, o, "TextColor3", rgb(css(color)))
		end
		set(s, o, "Position", UDim2.fromOffset(x, y))
		set(s, o, "Size", UDim2.fromOffset(w, h))
		set(s, o, "Rotation", turn)
		if kind ~= "text" then
			local c = css(color)
			local corner = helper(s, "UICorner", round)
			if corner then set(s, corner, "CornerRadius", UDim.new(0.5, 0)) end
			local stroke = helper(s, "UIStroke", line ~= nil)
			set(s, o, "BackgroundTransparency", if line then 1 else 1 - c[4])
			if stroke then
				set(s, stroke, "Color", rgb(c))
				set(s, stroke, "Thickness", math.max(1, line))
				set(s, stroke, "Transparency", 1 - c[4])
			else
				set(s, o, "BackgroundColor3", rgb(c))
			end
		end
	end
	for i = #pen.ops + 1, #rec.shapes do
		set(rec.shapes[i], rec.shapes[i].object, "Visible", false)
	end
end

-- ---------- boxes ----------
local function seconds(text, st)
	if not text then return nil end
	if text:find("var(", 1, true) then
		text = text:gsub("var%((%-%-[%w%-]+)%)", function(n) return st.vars[n] or "0s" end)
	end
	local total = 0
	for n, unit in text:gmatch("([%d%.]+)(m?s)") do total += tonumber(n) * (if unit == "ms" then 0.001 else 1) end
	return total
end
local function animate(rec, item)
	local words = Layout.split(item.animation, " ")
	local times = {}
	for i = 2, #words do
		if words[i]:find("%d") or words[i]:find("var(", 1, true) then table.insert(times, words[i]) end
	end
	rec.motion = { name = words[1], length = seconds(times[1], item.st) or 0.3, wait = seconds(item.delay, item.st) or seconds(times[2], item.st) or 0, from = os.clock() }
	moving[rec] = true
end

local function changed(node, value)
	DOM.data[node].props.value = value
	DOM.fire(node, "input")
end
local function newRec(item, class)
	local o = Instance.new(class)
	local rec = { class = class, object = o, values = {}, extra = {}, item = item }
	o.BorderSizePixel = 0
	if class == "TextBox" then
		o.ClearTextOnFocus = false
		o:GetPropertyChangedSignal("Text"):Connect(function()
			if rec.busy then return end
			changed(rec.item.node, o.Text)
		end)
		o.FocusLost:Connect(function(enter)
			DOM.fire(rec.item.node, "change")
			if enter then DOM.fire(rec.item.node, "keydown", { key = "Enter", code = "Enter" }) end
		end)
	elseif class == "ScrollingFrame" then
		o.ScrollBarThickness = 5
		o.ScrollBarImageTransparency = 0.5
		o.ScrollingDirection = Enum.ScrollingDirection.Y
		scrollers[rec] = true
	end
	return rec
end
local function drop(rec)
	rec.object:Destroy()
	moving[rec], canvases[rec], scrollers[rec] = nil, nil, nil
end

local function show(item, order)
	local group = item.group
	local parent = if group == top then root else group.rec and group.rec.object
	if not parent then return end -- its box is scrolled out of sight
	if group.scroll and group.rec then
		local y = group.rec.object.CanvasPosition.Y
		if item.y > y + group.h + 250 or item.y + item.h < y - 250 then
			item.rec = nil
			return
		end
	end
	local class = if item.text then "TextLabel" elseif item.input and not item.control then "TextBox" elseif item.scroll then "ScrollingFrame" else "Frame"
	local mine = recs[item.node]
	if not mine then
		mine = { parts = {}, pass = 0, count = 0 }
		recs[item.node] = mine
	end
	if mine.pass ~= pass then mine.pass, mine.count = pass, 0 end
	mine.count += 1
	local key = item.part .. (if item.text then mine.count else "")
	local rec = mine.parts[key]
	if rec and rec.class ~= class then
		-- keep what's inside: it moves into the new box
		for _, child in rec.object:GetChildren() do
			if child.ClassName:sub(1, 2) ~= "UI" then child.Parent = nil end
		end
		drop(rec)
		rec = nil
	end
	local fresh = rec == nil
	if not rec then
		rec = newRec(item, class)
		mine.parts[key] = rec
	end
	rec.pass, rec.item, item.rec = pass, item, rec
	local o, alpha = rec.object, item.alpha
	set(rec, o, "ZIndex", item.z * 5000 + order)
	set(rec, o, "Rotation", item.spin or 0)
	if item.text or class == "TextBox" then
		local font = fontOf(item.st.font, item.st.weight)
		set(rec, o, "Font", font)
		set(rec, o, "TextSize", sizeOf(font, item.st.size))
		set(rec, o, "TextColor3", rgb(item.st.ink))
		set(rec, o, "TextTransparency", math.clamp(1 - alpha, 0, 1))
	end
	if item.text then
		set(rec, o, "Text", item.text)
		set(rec, o, "BackgroundTransparency", 1)
		local w = item.w
		if item.cut and w > item.cut then
			w = item.cut
			set(rec, o, "TextTruncate", Enum.TextTruncate.AtEnd)
			set(rec, o, "Position", UDim2.fromOffset(0, item.y))
		else
			set(rec, o, "Position", UDim2.fromOffset(item.x, item.y))
		end
		set(rec, o, "Size", UDim2.fromOffset(w, item.h))
	else
		local look = item.look
		set(rec, o, "AnchorPoint", Vector2.new(0.5, 0.5))
		set(rec, o, "Position", UDim2.fromOffset(item.x + item.w / 2, item.y + item.h / 2))
		set(rec, o, "Size", UDim2.fromOffset(item.w, item.h))
		if item.clip then set(rec, o, "ClipsDescendants", true) end
		if item.scroll then set(rec, o, "CanvasSize", UDim2.fromOffset(0, item.scroll)) end
		if look.gradient then
			set(rec, o, "BackgroundColor3", Color3.new(1, 1, 1))
			set(rec, o, "BackgroundTransparency", 0)
			rec.gradient = paint(o, look.gradient, look.bg, alpha, rec.gradient)
		else
			if rec.gradient then
				rec.gradient:Destroy()
				rec.gradient = nil
			end
			set(rec, o, "BackgroundTransparency", if look.bg then math.clamp(1 - look.bg[4] * alpha, 0, 1) else 1)
			if look.bg then set(rec, o, "BackgroundColor3", rgb(look.bg)) end
		end
		local radius = if item.shape or look.lineGradient then 8 else item.radius
		local corner = helper(rec, "UICorner", radius > 0)
		if corner then set(rec, corner, "CornerRadius", UDim.new(0, math.min(radius, item.w / 2, item.h / 2))) end
		local stroke = helper(rec, "UIStroke", look.line > 0 and look.lineColor ~= nil and look.lineColor[4] > 0)
		if stroke then
			set(rec, stroke, "ApplyStrokeMode", Enum.ApplyStrokeMode.Border)
			set(rec, stroke, "Color", rgb(look.lineColor))
			set(rec, stroke, "Thickness", look.line)
			set(rec, stroke, "Transparency", math.clamp(1 - look.lineColor[4] * alpha, 0, 1))
			if look.lineGradient then rec.lineGradient = paint(stroke, look.lineGradient, nil, alpha, rec.lineGradient) end
		end
		-- lines along one side only
		local n = 0
		for _, s in look.sides or {} do
			n += 1
			rec.sides = rec.sides or {}
			local f = rec.sides[n]
			if not f then
				f = Instance.new("Frame")
				f.BorderSizePixel = 0
				f.Parent = o
				rec.sides[n] = f
			end
			set(rec, f, "BackgroundColor3", rgb(s[3]))
			set(rec, f, "BackgroundTransparency", 1 - s[3][4] * alpha)
			local across = s[1] == "top" or s[1] == "bottom"
			set(rec, f, "Size", if across then UDim2.new(1, 0, 0, s[2]) else UDim2.new(0, s[2], 1, 0))
			set(rec, f, "Position", if s[1] == "bottom" then UDim2.new(0, 0, 1, -s[2]) elseif s[1] == "right" then UDim2.new(1, -s[2], 0, 0) else UDim2.new())
		end
		for i = n + 1, rec.sides and #rec.sides or 0 do
			local f = table.remove(rec.sides)
			rec.values[f] = nil
			f:Destroy()
		end
		if look.trophy and item.tag ~= "main" and not rec.trophy then
			rec.trophy = box(o, 0.62, 0.34, 0.6, 0.6 * item.w / math.max(item.h, 1), Color3.fromRGB(214, 160, 40), 0.5)
			rec.trophy.BackgroundTransparency = 0.35
		end
		if item.tag == "img" or (item.tag == "canvas" and DOM.data[item.node].props.kit) then art(rec, item) end
		if item.tag == "canvas" and DOM.data[item.node].pen then
			canvases[rec] = true
			if fresh or rec.wide ~= item.w then rec.penVersion = nil end
			rec.wide = item.w
		end
		if class == "TextBox" then
			local d = DOM.data[item.node]
			local value = tostring(d.props.value or "")
			set(rec, o, "PlaceholderText", d.attrs.placeholder or "")
			if o.Text ~= value then
				rec.busy = true
				o.Text = value
				rec.busy = false
			end
		elseif item.control == "range" then
			local d = DOM.data[item.node]
			local low, high = tonumber(d.attrs.min) or 0, tonumber(d.attrs.max) or 100
			local at = math.clamp(((tonumber(d.props.value) or low) - low) / math.max(high - low, 0.001), 0, 1)
			rec.track = rec.track or box(o, 0.5, 0.5, 1, 0.15, Color3.fromRGB(90, 100, 120), 0.5)
			rec.knob = rec.knob or box(o, 0.5, 0.5, 0.05, 0.6, Color3.fromRGB(255, 224, 102), 0.5)
			set(rec, rec.knob, "Position", UDim2.fromScale(at, 0.5))
		elseif item.control == "checkbox" then
			rec.tick = rec.tick or box(o, 0.5, 0.5, 0.6, 0.6, Color3.fromRGB(255, 224, 102), 0.2)
			set(rec, rec.tick, "Visible", DOM.data[item.node].props.checked == true)
		end
	end
	if fresh and item.animation then animate(rec, item) end
	set(rec, o, "Parent", parent)
end

local function paintAll()
	pass += 1
	for i, item in list do show(item, i) end
	for node, mine in recs do
		local any = false
		for key, rec in mine.parts do
			if rec.pass ~= pass then
				drop(rec)
				mine.parts[key] = nil
			else
				any = true
			end
		end
		if not any then recs[node] = nil end
	end
	for rec in scrollers do rec.painted = rec.object.CanvasPosition.Y end
end

local function relayout()
	local size = workspace.CurrentCamera.ViewportSize
	local inset = GuiService:GetGuiInset()
	Layout.safe["safe-area-inset-top"] = inset.Y
	if JS.innerWidth ~= size.X or JS.innerHeight ~= size.Y then
		JS.innerWidth, JS.innerHeight = size.X, size.Y
		Game.camera.aspect = size.X / math.max(size.Y, 1)
		for _, f in Game.heard.resize or {} do f({}) end
	end
	shownVersion = DOM.version
	list, top = Layout.run(size.X, size.Y)
	kids = {}
	for i, item in list do
		kids[item.group] = kids[item.group] or {}
		table.insert(kids[item.group], item)
		item.order = item.z * 5000 + i
	end
	for _, l in kids do table.sort(l, function(a, b) return a.order < b.order end) end
	paintAll()
	lastLayout = os.clock()
end

-- what is under this point of the screen, front to back
local function hit(group, x, y)
	local l = kids[group]
	if not l then return nil end
	for i = #l, 1, -1 do
		local item = l[i]
		local inside = x >= item.x and y >= item.y and x < item.x + item.w and y < item.y + item.h
		if kids[item] and (inside or not item.clip) then
			local down = if item.scroll and item.rec then item.rec.object.CanvasPosition.Y else 0
			local found = hit(item, x - item.x, y - item.y + down)
			if found then return found end
		end
		if inside and not item.quiet and item.node ~= DOM.body and item.node ~= DOM.page then return item end
	end
	return nil
end

-- ---------- choosing from a list ----------
local popup
local function closePopup()
	if popup then
		popup:Destroy()
		popup = nil
	end
end
local function openList(node)
	closePopup()
	local options = {}
	local function find(n)
		for _, c in DOM.data[n].children do
			local d = DOM.data[c]
			if d.tag == "option" then table.insert(options, { d.attrs.value or c.textContent, c.textContent }) elseif d.tag == "optgroup" then find(c) end
		end
	end
	find(node)
	popup = Instance.new("TextButton")
	popup.Text, popup.AutoButtonColor = "", false
	popup.Size, popup.BackgroundColor3, popup.BackgroundTransparency, popup.ZIndex = UDim2.fromScale(1, 1), Color3.new(), 0.5, 2000000
	popup.Activated:Connect(closePopup)
	local rows = Instance.new("ScrollingFrame")
	rows.AnchorPoint, rows.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	rows.Size = UDim2.new(0, 340, 0, math.min(#options * 40 + 8, JS.innerHeight * 0.75))
	rows.CanvasSize = UDim2.fromOffset(0, #options * 40 + 8)
	rows.BackgroundColor3, rows.BorderSizePixel, rows.ScrollBarThickness = Color3.fromRGB(17, 22, 29), 0, 6
	rows.Parent = popup
	for i, option in options do
		local b = Instance.new("TextButton")
		b.Position, b.Size = UDim2.fromOffset(6, i * 40 - 36), UDim2.new(1, -18, 0, 36)
		b.BackgroundColor3, b.BorderSizePixel = Color3.fromRGB(34, 42, 56), 0
		b.Font, b.TextSize, b.TextColor3 = Enum.Font.GothamMedium, 18, Color3.fromRGB(238, 243, 234)
		b.Text = option[2]
		b.Activated:Connect(function()
			closePopup()
			changed(node, option[1])
			DOM.fire(node, "change")
		end)
		b.Parent = rows
	end
	popup.Parent = screen
end

-- ---------- mouse and touch ----------
local pointers = {}
local function slide(item, x)
	local d = DOM.data[item.node]
	local low, high, step = tonumber(d.attrs.min) or 0, tonumber(d.attrs.max) or 100, tonumber(d.attrs.step) or 1
	local o = item.rec and item.rec.object
	if not o then return end
	local f = math.clamp((x - o.AbsolutePosition.X) / math.max(o.AbsoluteSize.X, 1), 0, 1)
	changed(item.node, tostring(low + math.round(f * (high - low) / step) * step))
end
local function place(input)
	local inset = GuiService:GetGuiInset()
	return input.Position.X, input.Position.Y + (if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType.Name:find("Mouse") then inset.Y else 0)
end
local function event(x, y, id) return { clientX = x, clientY = y, pointerId = id } end
function Gui.press(key, x, y)
	if popup then return end
	local item = hit(top, x, y)
	if not item then return end
	local p = { item = item, node = item.node, x = x, y = y, id = if key == "mouse" then 1 else 2 }
	pointers[key] = p
	DOM.fire(p.node, "pointerdown", event(x, y, p.id))
	if item.control == "range" then slide(item, x) end
end
-- is this finger on the pitch, and not on a button or the stick?
function Gui.free(key)
	local p = pointers[key]
	return p == nil or p.node.id == "game" or p.node.id == "drawCv"
end
function Gui.drag(key, x, y)
	local p = pointers[key]
	if not p then return end
	DOM.fire(p.node, "pointermove", event(x, y, p.id))
	if p.item.control == "range" then slide(p.item, x) end
end
function Gui.release(key, x, y)
	local p = pointers[key]
	if not p then return end
	pointers[key] = nil
	DOM.fire(p.node, "pointerup", event(x, y, p.id))
	if p.item.control == "range" then
		DOM.fire(p.node, "change")
		return
	end
	if math.abs(x - p.x) > 12 or math.abs(y - p.y) > 12 or not p.node then return end
	local tag = DOM.data[p.node].tag
	if tag == "select" then
		openList(p.node)
		return
	elseif p.item.control == "checkbox" then
		p.node.checked = not p.node.checked
		DOM.fire(p.node, "change")
	end
	local summary = p.node.closest("summary")
	if summary then
		local holder = summary.parentElement
		if holder.hasAttribute("open") then holder.removeAttribute("open") else holder.setAttribute("open", "") end
	end
	DOM.fire(p.node, "click", event(x, y, p.id))
end

-- ---------- every frame ----------
function Gui.update()
	local now = os.clock()
	local size = workspace.CurrentCamera.ViewportSize
	local playing = Game.state.mode == "play"
	if (DOM.version ~= shownVersion and now - lastLayout > (if playing then 0.1 else 0.03)) or size.X ~= JS.innerWidth or size.Y ~= JS.innerHeight then
		relayout()
	else
		for rec in scrollers do
			if math.abs(rec.object.CanvasPosition.Y - (rec.painted or 0)) > 120 then
				paintAll()
				break
			end
		end
	end
	-- the power bar has to follow the key exactly, without waiting for the next layout
	for rec in canvases do drawCanvas(rec) end
	for rec in moving do
		local m = rec.motion
		local t = (now - m.from - m.wait) / math.max(m.length, 0.01)
		local scale = rec.extra.UIScale or helper(rec, "UIScale", true)
		if t < 0 then
			set(rec, rec.object, "Visible", m.name == "walkF")
		elseif m.name == "walkF" or m.name == "beam" then
			if t >= 1 then
				set(rec, rec.object, "Visible", m.name == "beam")
				moving[rec] = nil
			else
				set(rec, rec.object, "Visible", true)
			end
		else
			set(rec, rec.object, "Visible", true)
			local f = 1 - (1 - math.min(t, 1)) ^ 3
			set(rec, scale, "Scale", 0.4 + 0.6 * f)
			if t >= 1 then moving[rec] = nil end
		end
	end
end

function Gui.start(engine)
	DOM, Layout, JS, Game = engine.DOM, engine.Layout, engine.JS, engine.Game
	screen = Instance.new("ScreenGui")
	screen.Name = "FCFifaScreen"
	screen.IgnoreGuiInset, screen.ResetOnSpawn = true, false
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	root = Instance.new("Frame")
	root.Name = "Page"
	root.Size, root.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	root.Parent = screen
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	-- the page's own background would hide the pitch
	DOM.body.style.background = "transparent"

	local function keyOf(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then return "mouse" end
		if input.UserInputType == Enum.UserInputType.Touch then return input end
		return nil
	end
	UserInputService.InputBegan:Connect(function(input)
		local key = keyOf(input)
		if key == "mouse" and Gui.busy and Gui.busy() then return end -- First Person is using the mouse
		if key and not GuiService.MenuIsOpen then Gui.press(key, place(input)) end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then Gui.drag("mouse", place(input)) elseif input.UserInputType == Enum.UserInputType.Touch then Gui.drag(input, place(input)) end
	end)
	UserInputService.InputEnded:Connect(function(input)
		local key = keyOf(input)
		if key then Gui.release(key, place(input)) end
	end)
end

return Gui
