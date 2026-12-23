-- Made from src/players/body.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local irisCache
	Game.irisTex = function(col)
		return (if JS.t(irisCache[JS.key(col)]) then irisCache[JS.key(col)] else (function()
			JS.put(irisCache, col, Game.canvasTex(128, 64, function(g)
				g.fillStyle = "#ece6dc"
				g.fillRect(0, 0, 128, 64)
				local gr = g.createRadialGradient(32, 32, 1, 32, 32, 9.5)
				gr.addColorStop(0, "#030303")
				gr.addColorStop(0.36, "#050404")
				gr.addColorStop(0.42, col)
				gr.addColorStop(0.9, col)
				gr.addColorStop(1, "#140e09")
				g.fillStyle = gr
				g.beginPath()
				g.arc(32, 32, 9.5, 0, 7)
				g:fill()
				g.fillStyle = "rgba(255,255,255,.9)"
				g.beginPath()
				g.arc(28.5, 28.5, 2.4, 0, 7)
				g:fill()
			end))
			return irisCache[JS.key(col)]
		end)())
	end
	
	Game.numberTex = function(n, col, stroke)
		local k = "" .. JS.s(n) .. JS.s(col) .. JS.s(JS.or_(stroke, ""))
		return (if JS.t(Game.numTexCache[k]) then Game.numTexCache[k] else (function()
			Game.numTexCache[k] = Game.canvasTex(128, 128, function(g)
				g.font = "800 116px \"Saira Condensed\", \"Arial Narrow\", Impact, sans-serif"
				g.textAlign = "center"
				g.textBaseline = "middle"
				if JS.t(stroke) then
					g.lineWidth = 10
					g.lineJoin = "round"
					g.strokeStyle = stroke
					g.strokeText(JS.String(n), 64, 70)
				end
				g.fillStyle = col
				g.fillText(JS.String(n), 64, 70)
			end)
			return Game.numTexCache[k]
		end)())
	end
	
	-- runs once, after every module has its functions
	return function()
		irisCache = {}
		Game.GEO = JS.ordered({
			shirt = Game.lathe(JS.arr({ [0] = JS.arr({ [0] = 0, -0.1 }, 2), JS.arr({ [0] = 0.162, -0.1 }, 2), JS.arr({ [0] = 0.165, -0.04 }, 2), JS.arr({ [0] = 0.155, 0.06 }, 2), JS.arr({ [0] = 0.152, 0.16 }, 2), JS.arr({ [0] = 0.172, 0.28 }, 2), JS.arr({ [0] = 0.19, 0.37 }, 2), JS.arr({ [0] = 0.2, 0.44 }, 2), JS.arr({ [0] = 0.198, 0.49 }, 2), JS.arr({ [0] = 0.18, 0.53 }, 2), JS.arr({ [0] = 0.13, 0.565 }, 2), JS.arr({ [0] = 0.08, 0.585 }, 2), JS.arr({ [0] = 0, 0.59 }, 2) }, 13), 30, function(x, y, z)
				if (z or NaN) > 0 then
					z += 0.028 * Game.gb(y - 0.37, 0.055) * Game.gb(math.abs(x) - 0.095, 0.06)
				else
					z -= 0.018 * Game.gb(y - 0.41, 0.07) * Game.gb(math.abs(x) - 0.1, 0.06)
				end
				local sq = Game.smooth(0.44, 0.56, y) * Game.smooth(0.06, 0.16, math.abs(x))
				return JS.arr({ [0] = x * 1.13, y - sq * 0.02, z * 0.6 }, 3)
			end),
			pelvis = Game.lathe(JS.arr({ [0] = JS.arr({ [0] = 0, -0.17 }, 2), JS.arr({ [0] = 0.16, -0.17 }, 2), JS.arr({ [0] = 0.178, -0.11 }, 2), JS.arr({ [0] = 0.182, -0.03 }, 2), JS.arr({ [0] = 0.172, 0.05 }, 2), JS.arr({ [0] = 0.162, 0.1 }, 2), JS.arr({ [0] = 0, 0.11 }, 2) }, 7), 24, function(x, y, z) return JS.arr({ [0] = x, y, z * 0.72 }, 3) end),
			shortLeg = Game.lathe(JS.arr({ [0] = JS.arr({ [0] = 0.106, -0.25 }, 2), JS.arr({ [0] = 0.104, -0.2 }, 2), JS.arr({ [0] = 0.098, -0.1 }, 2), JS.arr({ [0] = 0.094, -0.02 }, 2), JS.arr({ [0] = 0.09, 0.03 }, 2) }, 5), 18),
			thigh = Game.lathe(JS.arr({ [0] = JS.arr({ [0] = 0, -0.465 }, 2), JS.arr({ [0] = 0.056, -0.455 }, 2), JS.arr({ [0] = 0.06, -0.42 }, 2), JS.arr({ [0] = 0.068, -0.36 }, 2), JS.arr({ [0] = 0.078, -0.28 }, 2), JS.arr({ [0] = 0.087, -0.19 }, 2), JS.arr({ [0] = 0.091, -0.1 }, 2), JS.arr({ [0] = 0.09, -0.02 }, 2), JS.arr({ [0] = 0.084, 0.02 }, 2), JS.arr({ [0] = 0, 0.03 }, 2) }, 10), 18, function(x, y, z)
				return JS.arr({ [0] = x * 0.94, y, (if (z or NaN) > 0 then z * (1 + 0.14 * Game.gb(y + 0.24, 0.08)) else z * 0.96) }, 3)
			end),
			kneecap = Game.THREE.SphereGeometry.new(0.036, 12, 8),
			shin = Game.lathe(JS.arr({ [0] = JS.arr({ [0] = 0, -0.45 }, 2), JS.arr({ [0] = 0.038, -0.44 }, 2), JS.arr({ [0] = 0.04, -0.4 }, 2), JS.arr({ [0] = 0.046, -0.3 }, 2), JS.arr({ [0] = 0.054, -0.2 }, 2), JS.arr({ [0] = 0.058, -0.12 }, 2), JS.arr({ [0] = 0.056, -0.05 }, 2), JS.arr({ [0] = 0.054, 0 }, 2), JS.arr({ [0] = 0, 0.02 }, 2) }, 9), 16, function(x, y, z)
				return JS.arr({ [0] = x, y, (if (z or NaN) < 0 then z * (1 + 0.5 * Game.gb(y + 0.13, 0.07)) else z * 0.86) }, 3)
			end),
			sock = Game.lathe(JS.arr({ [0] = JS.arr({ [0] = 0, -0.455 }, 2), JS.arr({ [0] = 0.044, -0.445 }, 2), JS.arr({ [0] = 0.047, -0.4 }, 2), JS.arr({ [0] = 0.053, -0.3 }, 2), JS.arr({ [0] = 0.061, -0.2 }, 2), JS.arr({ [0] = 0.065, -0.13 }, 2), JS.arr({ [0] = 0.066, -0.11 }, 2), JS.arr({ [0] = 0, -0.105 }, 2) }, 8), 16, function(x, y, z)
				return JS.arr({ [0] = x, y, (if (z or NaN) < 0 then z * (1 + 0.42 * Game.gb(y + 0.13, 0.07)) else z * (0.9 + 0.18 * Game.gb(y + 0.25, 0.07))) }, 3)
			end),
			sockHem = Game.THREE.TorusGeometry.new(0.064, 0.006, 6, 20),
			upperArm = Game.lathe(JS.arr({ [0] = JS.arr({ [0] = 0, -0.31 }, 2), JS.arr({ [0] = 0.04, -0.3 }, 2), JS.arr({ [0] = 0.044, -0.27 }, 2), JS.arr({ [0] = 0.05, -0.2 }, 2), JS.arr({ [0] = 0.055, -0.13 }, 2), JS.arr({ [0] = 0.058, -0.07 }, 2), JS.arr({ [0] = 0.06, -0.02 }, 2), JS.arr({ [0] = 0.056, 0.03 }, 2), JS.arr({ [0] = 0, 0.05 }, 2) }, 9), 14, function(x, y, z)
				return JS.arr({ [0] = x * 0.9, y, (if (z or NaN) > 0 then z * (1 + 0.3 * Game.gb(y + 0.15, 0.05)) else z * (1 + 0.18 * Game.gb(y + 0.1, 0.06))) }, 3)
			end),
			sleeve = Game.lathe(JS.arr({ [0] = JS.arr({ [0] = 0.06, -0.16 }, 2), JS.arr({ [0] = 0.061, -0.12 }, 2), JS.arr({ [0] = 0.063, -0.05 }, 2), JS.arr({ [0] = 0.062, 0.01 }, 2), JS.arr({ [0] = 0.05, 0.045 }, 2), JS.arr({ [0] = 0, 0.06 }, 2) }, 6), 18, function(x, y, z) return JS.arr({ [0] = x * 0.95, y, z }, 3) end),
			trap = Game.THREE.SphereGeometry.new(1, 16, 10),
			delt = Game.THREE.SphereGeometry.new(0.064, 16, 12),
			elbow = Game.THREE.SphereGeometry.new(0.043, 10, 8),
			forearm = Game.lathe(JS.arr({ [0] = JS.arr({ [0] = 0, -0.27 }, 2), JS.arr({ [0] = 0.03, -0.26 }, 2), JS.arr({ [0] = 0.032, -0.23 }, 2), JS.arr({ [0] = 0.038, -0.17 }, 2), JS.arr({ [0] = 0.046, -0.09 }, 2), JS.arr({ [0] = 0.05, -0.04 }, 2), JS.arr({ [0] = 0.046, 0 }, 2), JS.arr({ [0] = 0, 0.02 }, 2) }, 8), 14, function(x, y, z) return JS.arr({ [0] = x * 0.95, y, z * 0.85 }, 3) end),
			blob = Game.THREE.SphereGeometry.new(1, 12, 10),
			thumb = Game.THREE.CylinderGeometry.new(0.0085, 0.0072, 0.042, 8),
			neck = Game.lathe(JS.arr({ [0] = JS.arr({ [0] = 0, -0.05 }, 2), JS.arr({ [0] = 0.07, -0.05 }, 2), JS.arr({ [0] = 0.064, 0.02 }, 2), JS.arr({ [0] = 0.058, 0.08 }, 2), JS.arr({ [0] = 0.058, 0.13 }, 2), JS.arr({ [0] = 0, 0.14 }, 2) }, 6), 16, function(x, y, z) return JS.arr({ [0] = x, y, z * 0.95 + y * 0.12 }, 3) end),
			collar = Game.THREE.TorusGeometry.new(0.07, 0.013, 8, 22),
			head = Game.warp(Game.THREE.SphereGeometry.new(1, 64, 48), Game.headShape),
			eye = Game.THREE.SphereGeometry.new(0.0125, 20, 14),
			lid = Game.THREE.SphereGeometry.new(0.0137, 16, 8, 0, math.pi * 2, 0, math.pi * 0.44),
			ear = Game.warp(Game.THREE.SphereGeometry.new(1, 14, 10), function(x, y, z) return JS.arr({ [0] = x * 0.011, y * 0.03, z * 0.02 * (1 + 0.25 * y) }, 3) end),
			bun = Game.THREE.SphereGeometry.new(0.048, 14, 10),
			shoe = Game.warp(Game.THREE.SphereGeometry.new(1, 22, 14), function(x, y, z)
				local f = math.max(0, z)
				return JS.arr({ [0] = x * 0.05 * (1 - 0.25 * f * f) * (if (z or NaN) < 0 then 0.92 else 1), (if (y or NaN) > 0 then y * 0.042 * (1 - 0.5 * f) else y * 0.022) - 0.042, z * 0.135 + 0.05 }, 3)
			end),
			sole = Game.warp(Game.THREE.SphereGeometry.new(1, 18, 8), function(x, y, z)
				return JS.arr({ [0] = x * 0.053 * (1 - 0.2 * math.max(0, z) ^ 2), y * 0.008 - 0.064, z * 0.14 + 0.05 }, 3)
			end),
			number = Game.THREE.PlaneGeometry.new(0.2, 0.2),
			armband = Game.THREE.CylinderGeometry.new(0.069, 0.069, 0.05, 18, 1, true),
			pony = Game.warp(Game.THREE.SphereGeometry.new(1, 12, 10), function(x, y, z)
				return JS.arr({ [0] = x * 0.03 * (1 - 0.35 * math.max(0, -y)), y * 0.1 - 0.075, z * 0.032 }, 3)
			end),
		}, { "shirt", "pelvis", "shortLeg", "thigh", "kneecap", "shin", "sock", "sockHem", "upperArm", "sleeve", "trap", "delt", "elbow", "forearm", "blob", "thumb", "neck", "collar", "head", "eye", "lid", "ear", "bun", "shoe", "sole", "number", "armband", "pony" })
		for _, set in JS.each(JS.cat(Game.KM, Game.GKM)) do
			set.short.side = Game.THREE.DoubleSide
			set.sleeve.side = Game.THREE.DoubleSide
		end
		Game.numTexCache = {}
	end
end
