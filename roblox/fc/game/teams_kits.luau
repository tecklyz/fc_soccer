-- Made from src/teams/kits.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local kitCols, GK_COLS, kitCanvas, kitTex
	Game.clashScore = function(a, b)
		local m = 1000000000
		for _, x in JS.each(kitCols(a)) do
			for _, y in JS.each(kitCols(b)) do
				m = math.min(m, Game.cdist(x, y))
			end
		end
		return 0.6 * Game.cdist(a.body, b.body) + 0.4 * m
	end
	
	Game.pickGK = function(kits, avoid)
		local best = JS.at(GK_COLS, 0)
		local bs = -1
		for _, c in JS.each(GK_COLS) do
			if c == avoid then
				continue
			end
			local m = 1000000000
			for _, k in JS.each(kits) do
				for _, x in JS.each(JS.cat(kitCols(k), JS.arr({ [0] = k.shorts }, 1))) do
					m = math.min(m, Game.cdist(c, x))
				end
			end
			if (m or NaN) > (bs or NaN) then
				bs = m
				best = c
			end
		end
		return best
	end
	
	-- shared kit materials per side (outfield + keeper)
	Game.drawKit = function(ti, k)
		local c = JS.at(kitCanvas, ti)
		local g = c.getContext("2d")
		g.fillStyle = Game.hexCss(k.body)
		g.fillRect(0, 0, c.width, c.height)
		if k.stripe ~= nil then
			local n = 10
			local w = c.width / n
			g.fillStyle = Game.hexCss(k.stripe)
			do
				local i = 1
				local _t1 = false
				while true do
					if _t1 then
						i += 2
					end
					_t1 = true
					if not ((i or NaN) < n) then break end
					g.fillRect(i * w, 0, w, c.height)
				end
			end
		end
		JS.at(kitTex, ti).needsUpdate = true
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.clubIdx = function(code) return Game.CLUBS:findIndex(function(c) return c.abbr == code end) end
		Game.clubOf = function(code)
			return JS.orf((if code == Game.BDO.abbr then Game.BDO else JS.at(Game.CLUBS, Game.clubIdx(code))), function() return { name = code, rating = 75, home = { body = Game.W, shorts = Game.W } } end)
		end
		Game.teams = JS.arr({ [0] = JS.ordered({ dir = 1, players = JS.arr({}, 0) }, { "dir", "players" }), JS.ordered({ dir = -1, players = JS.arr({}, 0) }, { "dir", "players" }) }, 2)
		Game.hexCss = function(h) return "#" .. JS.m.padStart(JS.m.toString(h, 16), 6, "0") end
		Game.cdist = function(a, b)
			return JS.hypot(JS.shr(a, 16) - JS.shr(b, 16), JS.band(JS.shr(a, 8), 255) - JS.band(JS.shr(b, 8), 255), JS.band(a, 255) - JS.band(b, 255))
		end
		kitCols = function(k)
			return (JS.arr({ [0] = k.body, k.stripe, k.sleeve }, 3)):filter(function(c) return c ~= nil end)
		end
		GK_COLS = JS.arr({ [0] = 0xd8f34a, 0x9b6cff, 0x33d1ff, 0x3a3f4b, 0xff9f1c, 0x2ecc71, 0xe0e0e0 }, 7)
		Game.stdM = function(c, r)
			if r == nil then r = 0.8 end
			return Game.THREE.MeshStandardMaterial.new({ color = c, roughness = r, metalness = 0 })
		end
		kitCanvas = (JS.arr({ [0] = 0, 1 }, 2)):map(function()
			local c = JS.document.createElement("canvas")
			c.width = 256
			c.height = 32
			return c
		end)
		kitTex = kitCanvas:map(function(c)
			local t = Game.THREE.CanvasTexture.new(c)
			t.encoding = Game.THREE.sRGBEncoding
			return t
		end)
		Game.KM = (JS.arr({ [0] = 0, 1 }, 2)):map(function(i)
			return {
				chest = Game.THREE.MeshStandardMaterial.new({ color = 0xffffff, map = JS.at(kitTex, i), roughness = 0.72 }),
				sleeve = Game.stdM(Game.W, 0.72),
				trim = Game.stdM(Game.K, 0.7),
				short = Game.stdM(Game.W, 0.8),
				sock = Game.stdM(Game.W, 0.85),
				sole = Game.stdM(Game.K, 0.6),
			}
		end)
		Game.GKM = (JS.arr({ [0] = 0, 1 }, 2)):map(function()
			local k = Game.stdM(0xd8f34a, 0.72)
			return {
				chest = k,
				sleeve = k,
				trim = Game.stdM(0x22252e, 0.7),
				short = Game.stdM(0x22252e, 0.8),
				sock = Game.stdM(0xd8f34a, 0.85),
				sole = Game.stdM(0x22252e, 0.6),
			}
		end)
	end
end
