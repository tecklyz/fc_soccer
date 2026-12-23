-- Made from src/players/hair.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- styles only used by the players' own looks (see data/player-looks.js)
	-- curls: a bumpy surface instead of a smooth one
	Game.hairRule = function(st, x, y, z)
		local hl = (if (z or NaN) >= 0 then Game.lerp(st.side, st.lineF + 0.1 * math.abs(x), Game.smooth(0.3, 0.85, z)) else Game.lerp(st.side, st.back, Game.smooth(0, 0.6, -z)))
		hl += (math.random() - 0.5) * 0.035
		if (y or NaN) <= (hl or NaN) or not JS.t(st.ears) and (Game.gb(JS.hypot(math.abs(x) - 1, y + 0.02, z + 0.05), 0.2) or NaN) > 0.5 then
			return 0
		end
		if JS.t(st.rows) then
			return (if math.sin(x * 46) > -0.35 then 1 else 0)
		end
		if JS.t(st.hawk) then
			return (if math.abs(x) < 0.24 then 2 else 1)
		end
		if JS.t(st.patch) then
			return (if (z or NaN) > 0.5 and math.abs(x) < 0.4 and (y or NaN) < 0.8 then 2 else 1)
		end
		if JS.t(st.horse) and (y or NaN) > 0.45 and (z or NaN) > -0.6 then
			return 0
		end
		if JS.t(st.dens) then
			return 1
		end
		if JS.t(st.fade) and (math.abs(x) > 0.5 or (z or NaN) < -0.25) and (y or NaN) < 0.34 then
			return 1
		end
		return 2
	end
	
	Game.hairTexture = function(st, col)
		local W = 2
		local H = 1
		local c = JS.document.createElement("canvas")
		c.width = W
		c.height = H
		local g = c.getContext("2d")
		local img = g.createImageData(W, H)
		local d = img.data
		local b = Game.THREE.Color.new(col)
		local r0 = b.r * 255
		local g0 = b.g * 255
		local b0 = b.b * 255
		local cn = (JS.cat(JS.Array(W))):map(function() return math.random() end)
		for j = 0, H - 1 do
			local th = (j + 0.5) / H * math.pi
			local y = math.cos(th)
			local sn = math.sin(th)
			for i = 0, W - 1 do
				local ph = (i + 0.5) / W * math.pi * 2
				local x = -math.cos(ph) * sn
				local z = math.sin(ph) * sn
				local on = Game.hairRule(st, x, y, z) == 2
				local edge = (if on then Game.smooth(0, 0.12, y - 0.3) else 0)
				local k = (j * W + i) * 4
				if on then
					local v = (if JS.t(st.strand) then (if math.fmod(i, 9) < 3 then 0.3 else 0.95) + 0.15 * math.random() else (if JS.t(st.curly) then 0.6 + 0.6 * math.random() else 0.68 + 0.4 * cn[i] + (math.random() - 0.5) * 0.2)) * (0.82 + 0.25 * edge)
					JS.put(d, k, Game.clamp(r0 * v, 0, 255))
					JS.put(d, k + 1, Game.clamp(g0 * v, 0, 255))
					JS.put(d, k + 2, Game.clamp(b0 * v, 0, 255))
					JS.put(d, k + 3, 255)
				else
					JS.put(d, k + 3, 0)
				end
			end
		end
		g.putImageData(img, 0, 0)
		local t = Game.THREE.CanvasTexture.new(c)
		t.encoding = Game.THREE.sRGBEncoding
		t.generateMipmaps = false
		t.minFilter = Game.THREE.LinearFilter
		return t
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.HAIR = JS.arr({ [0] = JS.ordered({ base = 1.03, top = 0.03, lineF = 0.4, side = 0.02, back = -0.5 }, { "base", "top", "lineF", "side", "back" }), JS.ordered({ base = 1.026, top = 0.05, front = 0.04, lineF = 0.42, side = 0.02, back = -0.45, fade = true }, { "base", "top", "front", "lineF", "side", "back", "fade" }), JS.ordered({ base = 1.012, top = 0, lineF = 0.38, side = 0, back = -0.5, dens = 0.45 }, { "base", "top", "lineF", "side", "back", "dens" }), JS.ordered({ base = 1.03, top = 0.1, front = 0.13, lineF = 0.42, side = 0.05, back = -0.45, fade = true }, { "base", "top", "front", "lineF", "side", "back", "fade" }), JS.ordered({ base = 1.1, top = 0.2, lineF = 0.36, side = -0.06, back = -0.62, curly = true }, { "base", "top", "lineF", "side", "back", "curly" }), JS.ordered({ base = 1.03, top = 0.02, lineF = 0.4, side = -0.05, back = -0.6, bun = true }, { "base", "top", "lineF", "side", "back", "bun" }), JS.ordered({ base = 1.008, top = 0, lineF = 0.36, side = 0, back = -0.5, dens = 0.16 }, { "base", "top", "lineF", "side", "back", "dens" }) }, 7)
		Game.HAIR_X = JS.ordered({
			afro = JS.ordered({ base = 1.2, top = 0.26, lineF = 0.36, side = -0.1, back = -0.55, curly = true }, { "base", "top", "lineF", "side", "back", "curly" }),
			long = JS.ordered({ base = 1.07, top = 0.03, lineF = 0.42, side = -0.42, back = -0.8, ears = true }, { "base", "top", "lineF", "side", "back", "ears" }),
			dreads = JS.ordered({ base = 1.07, top = 0.04, lineF = 0.42, side = -0.3, back = -0.75, ears = true, strand = true }, { "base", "top", "lineF", "side", "back", "ears", "strand" }),
			rows = JS.ordered({ base = 1.01, top = 0, lineF = 0.38, side = 0, back = -0.5, dens = 0.97, rows = true }, { "base", "top", "lineF", "side", "back", "dens", "rows" }),
			hawk = JS.ordered({ base = 1.03, top = 0.2, lineF = 0.4, side = 0, back = -0.5, hawk = true, thin = 0.35 }, { "base", "top", "lineF", "side", "back", "hawk", "thin" }),
			recede = JS.ordered({ base = 1.02, top = 0.02, lineF = 0.68, side = 0.02, back = -0.5 }, { "base", "top", "lineF", "side", "back" }),
			horse = JS.ordered({ base = 1.01, top = 0, lineF = 0.9, side = 0, back = -0.5, dens = 0.6, horse = true }, { "base", "top", "lineF", "side", "back", "dens", "horse" }),
			patch = JS.ordered({ base = 1.03, top = 0.05, lineF = 0.4, side = 0, back = -0.5, patch = true, thin = 0.14 }, { "base", "top", "lineF", "side", "back", "patch", "thin" }),
		}, { "afro", "long", "dreads", "rows", "hawk", "recede", "horse", "patch" })
		local _ = (JS.cat(Game.HAIR, JS.Object.values(Game.HAIR_X))):forEach(function(h)
			h.geo = Game.warp(Game.THREE.SphereGeometry.new(1, 48, 32), function(x, y, z)
				local p = Game.headShape(x, y, z)
				local l = JS.hypot(x, y, z)
				local xx = x / l
				local yy = y / l
				local zz = z / l
				local hl = (if zz >= 0 then Game.lerp(h.side, h.lineF + 0.1 * math.abs(xx), Game.smooth(0.3, 0.85, zz)) else Game.lerp(h.side, h.back, Game.smooth(0, 0.6, -zz)))
				local ramp = 0.15 + 0.85 * Game.smooth(hl, hl + 0.22, yy)
				local s = 1.004 + (h.base - 1 + h.top * math.max(0, yy) + JS.or_(h.front, 0) * math.max(0, yy) * math.max(0, zz)) * ramp
				local s2 = (if JS.t(h.curly) then s * (1 + 0.045 * ramp * math.sin(xx * 19) * math.sin(yy * 17) * math.sin(zz * 18 + 1)) else s)
				return JS.arr({ [0] = p[0] * s2, p[1] * s2, p[2] * s2 }, 3)
			end)
			return h.geo
		end)
	end
end
