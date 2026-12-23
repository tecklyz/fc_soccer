-- Made from src/players/helpers.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local V2
	Game.warp = function(geo, mod)
		local a = geo.attributes.position
		for i = 0, a.count - 1 do
			local v = mod(a.getX(i), a.getY(i), a.getZ(i))
			a.setXYZ(i, v[0], v[1], v[2])
		end
		geo.computeVertexNormals()
		return geo
	end
	
	Game.lathe = function(pts, segs, mod)
		local g = Game.THREE.LatheGeometry.new(pts:map(function(_t1)
			local r = _t1[0]
			local y = _t1[1]
			return V2(r, y)
		end), segs)
		g.rotateY(math.pi)
		return (if JS.t(mod) then Game.warp(g, mod) else (function()
			g.computeVertexNormals()
			return g
		end)())
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.all = JS.arr({}, 0)
		Game.skinTones = JS.arr({ [0] = 0xeec3a0, 0xe6b896, 0xd29f7a, 0xb07a55, 0x8a5a3c, 0x6a4128, 0x4a2c1a }, 7)
		Game.hairCols = JS.arr({ [0] = 0x1a120c, 0x2b1b10, 0x0c0b0a, 0x5a3a1f, 0x8b6a3e, 0xc8a368, 0x3a2618 }, 7)
		Game.eyeCols = JS.arr({ [0] = "#3b2a1c", "#4a3423", "#2a1c12", "#3e5a6e", "#4f6b3a", "#5a4630" }, 6)
		Game.pick = function(a) return a[JS.bor(math.random() * JS.len(a), 0)] end
		Game.lerp = function(a, b, t) return a + (b - a) * t end
		V2 = function(x, y) return Game.THREE.Vector2.new(x, y) end
		Game.gb = function(d, s) return math.exp(-d * d / (2 * s * s)) end
		Game.smooth = function(a, b, x)
			local t = Game.clamp((x - a) / (b - a), 0, 1)
			return t * t * (3 - 2 * t)
		end
	end
end
