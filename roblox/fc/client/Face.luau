-- Draws a player's head and shoulders for his card, from what data/player-looks.js says about him: skin, hair, beard and extras.
local Face = {}
local ready, kept = {}, 0 -- faces drawn before, to copy: much quicker than drawing one again

local function hex(n) return Color3.fromRGB(n // 65536 % 256, n // 256 % 256, n % 256) end
local BLACK, WHITE = Color3.new(), Color3.new(1, 1, 1)
local HEAD = { 0.5, 0.33, 0.33, 0.43, 0.48 } -- x, y (middle), width, height, roundness

-- fade: { from, to, start, stop }: see-through from "from" to "to", between start and stop (0 top, 1 bottom)
local function pen(parent)
	local n = 0
	return function(x, y, w, h, color, round, fade, side)
		n += 1
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position, f.Size = UDim2.fromScale(x, y), UDim2.fromScale(w, h)
		f.BackgroundColor3 = color
		f.ZIndex = n
		if round then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(round, 0)
			c.Parent = f
		end
		if type(fade) == "number" then f.BackgroundTransparency = fade
		elseif fade then
			local g, a, b = Instance.new("UIGradient"), fade[3], fade[4]
			local keys = {}
			if a > 0 then table.insert(keys, NumberSequenceKeypoint.new(0, fade[1])) end
			table.insert(keys, NumberSequenceKeypoint.new(a, fade[1]))
			table.insert(keys, NumberSequenceKeypoint.new(b, fade[2]))
			if b < 1 then table.insert(keys, NumberSequenceKeypoint.new(1, fade[2])) end
			g.Transparency = NumberSequence.new(keys)
			g.Rotation = if side then 0 else 90
			g.Parent = f
		end
		f.Parent = parent
		return f
	end
end

local function draw(area, kit, look)
	local put = pen(area)
	local skin = hex(look.skin or 0xc48d6b)
	local hair = hex(look.hair or 0x2a1c12)
	local style = look.st or "s"
	local dark = skin:Lerp(BLACK, 0.16)
	local hx, hy, hw, hh, hr = unpack(HEAD)
	local top = hy - hh / 2
	-- the head's own shape, a little bigger if grow is set, only down to "level" (0 top of the head, 1 chin)
	local function cap(color, level, grow, see)
		put(hx, hy - grow / 2, hw + grow, hh + grow, color, hr, { see or 0, 1, math.max(level - 0.02, 0.01), level })
	end

	-- ---------- behind the head ----------
	if style == "m" then
		put(hx, 0.4, 0.44, 0.5, hair:Lerp(BLACK, 0.15), 0.35)
	elseif style == "a" then
		put(hx, 0.235, 0.52, 0.42, hair, 0.5)
	elseif style == "p" then
		put(hx + 0.17, 0.37, 0.12, 0.36, hair:Lerp(BLACK, 0.15), 0.5)
	elseif style == "n" then
		put(hx, top - 0.025, 0.15, 0.13, hair:Lerp(BLACK, 0.1), 0.5)
	elseif style == "t" then
		put(hx, 0.34, 0.42, 0.4, hair:Lerp(BLACK, 0.25), 0.3)
	end

	-- ---------- shirt: shoulders fade out at the bottom of the picture ----------
	local body = hex(kit.body)
	local sleeve = if kit.sleeve then hex(kit.sleeve) else body
	local trim = if kit.trim then hex(kit.trim) else body:Lerp(BLACK, 0.35)
	local function cloth(x, y, w, color, round)
		local h = 0.5
		put(x, y + h / 2, w, h, color, round, { 0, 1, (0.86 - y) / h, (1 - y) / h })
	end
	cloth(0.5, 0.685, 0.92, sleeve, 0.36)
	cloth(0.5, 0.66, 0.5, body, 0.14)
	if kit.stripe then
		for i = 1, 5, 2 do cloth(0.25 + 0.5 * (i + 0.5) / 7, 0.672, 0.5 / 7, hex(kit.stripe)) end
	end
	put(0.5, 0.665, 0.25, 0.1, trim, 0.5)
	put(0.5, 0.585, 0.175, 0.2, dark, 0.3)

	-- ---------- head ----------
	for _, s in { -1, 1 } do put(hx + s * hw * 0.51, hy + 0.025, 0.055, 0.095, dark, 0.5) end
	put(hx, hy, hw, hh, skin, hr)

	-- ---------- hair on top ----------
	local line = 0.27 -- how far down the forehead starts
	local function forehead(level, wide, round) put(hx, top + hh * level + 0.12, wide or hw * 0.84, 0.24, skin, round or 0.35) end
	if style == "z" then
		cap(hair, 0.3, 0.004, 0.5)
		forehead(0.2)
	elseif style == "u" then
		cap(hair, 0.4, 0.008, 0.12)
		forehead(0.21)
	elseif style == "s" then
		cap(hair, 0.42, 0.024)
		put(hx, top + 0.035, hw * 0.96, 0.12, hair, 0.5)
		forehead(0.2)
	elseif style == "f" then
		cap(hair, 0.5, 0.045)
		put(hx, top + 0.035, hw * 1.04, 0.15, hair, 0.5)
		forehead(0.25)
		put(hx - 0.06, top + 0.1, hw * 0.55, 0.055, hair, 0.5)
	elseif style == "q" then
		cap(hair:Lerp(BLACK, 0.15), 0.42, 0.012)
		forehead(0.2)
		put(hx, top + 0.022, hw * 0.98, 0.15, hair, 0.45)
		put(hx + 0.012, top + 0.003, hw * 0.86, 0.1, hair:Lerp(WHITE, 0.06), 0.5)
	elseif style == "c" then
		cap(hair, 0.45, 0.03)
		forehead(0.24)
		for i = -2, 2 do
			put(hx + i * 0.066, top + 0.012 + math.abs(i) * 0.02, 0.1, 0.1, hair:Lerp(WHITE, if i % 2 == 0 then 0.08 else 0), 0.5)
			if math.abs(i) < 2 then put(hx + i * 0.075, top + 0.07, 0.085, 0.075, hair:Lerp(WHITE, if i % 2 == 0 then 0 else 0.06), 0.5) end
		end
	elseif style == "a" then
		cap(hair, 0.45, 0.03)
		forehead(0.22)
	elseif style == "n" or style == "p" then
		cap(hair, 0.42, 0.018)
		forehead(0.19)
		put(hx, top + 0.03, 0.008, 0.07, hair:Lerp(BLACK, 0.4), 0.5, 0.4)
	elseif style == "m" then
		cap(hair, 0.55, 0.04)
		forehead(0.2)
		for _, s in { -1, 1 } do put(hx + s * 0.175, 0.39, 0.062, 0.4, hair, 0.5) end
		put(hx, top + 0.035, 0.008, 0.08, hair:Lerp(BLACK, 0.4), 0.5, 0.4)
	elseif style == "t" then
		cap(hair, 0.45, 0.04)
		forehead(0.22)
		for i = -2, 2 do put(hx + i * 0.066, top + 0.035, 0.05, 0.13, hair:Lerp(WHITE, if i % 2 == 0 then 0.1 else 0.02), 0.5) end
		for _, s in { -1, 1 } do
			put(hx + s * 0.172, 0.35, 0.045, 0.36, hair:Lerp(WHITE, 0.08), 0.5)
			put(hx + s * 0.21, 0.35, 0.04, 0.3, hair, 0.5)
		end
	elseif style == "w" then
		cap(hair, 0.42, 0.012)
		forehead(0.19)
		for i = -2, 2 do put(hx + i * 0.052, top + 0.045, 0.008, 0.085 - math.abs(i) * 0.012, skin, 0.5, 0.25) end
	elseif style == "h" then
		cap(hair, 0.36, 0.004, 0.5)
		forehead(0.2)
		put(hx, top + 0.005, hw * 0.4, 0.17, hair, 0.4)
	elseif style == "v" then
		cap(hair, 0.42, 0.012)
		forehead(0.13)
		put(hx, top + 0.045, hw * 0.34, 0.07, hair, 0.5)
	elseif style == "o" then
		cap(hair, 0.46, 0.012)
		put(hx, top + 0.105, hw * 0.86, 0.23, skin, 0.5)
		forehead(0.2)
	elseif style == "i" then
		cap(hair, 0.3, 0.004, 0.55)
		forehead(0.2)
		put(hx, top + 0.055, hw * 0.46, 0.085, hair, 0.4)
	end
	if look.band then put(hx, top + 0.115, hw + 0.012, 0.032, WHITE, 0.2) end

	-- ---------- beard ----------
	local ink = hair:Lerp(BLACK, 0.2)
	local thick = look.beard or 0
	if thick > 0 then
		local see = if thick >= 1 then 0 elseif thick > 0.5 then 0.2 else 0.68
		put(hx, hy + 0.003, hw + 0.004, hh + 0.012, ink, hr, { 1, see, 0.6, 0.68 })
		put(hx, hy + 0.055, hw * 0.66, 0.13, skin, 0.4) -- cheeks
		put(hx, hy + 0.107, 0.135, 0.026, ink, 0.5, see) -- moustache
	elseif look.goat then
		put(hx, hy + 0.107, 0.13, 0.024, ink, 0.5, 0.1)
		put(hx, hy + 0.175, 0.1, 0.075, ink, 0.4, 0.1)
	elseif look.mou then
		put(hx, hy + 0.105, 0.14, 0.032, ink, 0.5)
	end

	-- ---------- face ----------
	local brow = if style == "0" or look.hairKey == "g" then hex(0x3a2c22) else hair:Lerp(BLACK, 0.3)
	for _, s in { -1, 1 } do
		put(hx + s * 0.074, hy - 0.047, 0.082, 0.018, brow, 0.5, 0.1)
		put(hx + s * 0.074, hy - 0.008, 0.06, 0.029, Color3.fromRGB(236, 233, 226), 0.5)
		put(hx + s * 0.071, hy - 0.008, 0.03, 0.029, if look.blue then Color3.fromRGB(62, 116, 160) else Color3.fromRGB(58, 36, 24), 0.5)
		put(hx + s * 0.071, hy - 0.008, 0.014, 0.015, BLACK, 0.5)
	end
	for _, s in { -1, 1 } do put(hx + s * 0.074, hy - 0.024, 0.066, 0.008, skin:Lerp(BLACK, 0.5), 0.5) end
	put(hx, hy + 0.045, 0.034, 0.075, dark, 0.5, { 1, 0.1, 0, 1 })
	put(hx, hy + 0.078, 0.058, 0.02, dark, 0.5)
	put(hx, hy + 0.135, 0.092, 0.024, skin:Lerp(Color3.fromRGB(150, 52, 52), 0.42), 0.5)
	put(hx, hy + 0.133, 0.088, 0.006, skin:Lerp(BLACK, 0.55), 0.5)
	put(hx, hy, hw, hh, BLACK, hr, { 1, 0.8, 0.45, 1 }, true) -- soft shadow on one side

	-- ---------- extras ----------
	if look.goggles then
		put(hx, hy - 0.01, hw + 0.02, 0.018, Color3.fromRGB(25, 25, 28), 0.2)
		for _, s in { -1, 1 } do put(hx + s * 0.074, hy - 0.008, 0.115, 0.08, Color3.fromRGB(35, 35, 40), 0.4, 0.35) end
	end
	if look.mask then put(hx, hy + 0.0, hw * 0.94, 0.15, Color3.fromRGB(20, 20, 22), 0.4, 0.25) end
	if look.guard then put(hx, top + 0.075, hw + 0.03, 0.12, Color3.fromRGB(22, 22, 26), 0.4) end
end

-- id: the same for the same player in the same shirt
function Face.show(parent, id, kit, look)
	if not ready[id] then
		if kept >= 300 then
			for _, old in ready do old:Destroy() end
			ready, kept = {}, 0
		end
		local area = Instance.new("Frame")
		area.Name = "Shirt"
		area.BackgroundTransparency = 1
		area.AnchorPoint, area.Position, area.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
		local square = Instance.new("UIAspectRatioConstraint")
		square.Parent = area
		draw(area, kit, look)
		ready[id] = area
		kept += 1
	end
	ready[id]:Clone().Parent = parent
end

return Face
