-- Made from src/scene/ball.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local ballMaps
	-- runs once, after every module has its functions
	return function()
		-- ----- Ball -----
		-- Stitched 32-panel ball: 12 pentagons and 20 hexagons, with recessed seams
		ballMaps = (function()
			local lerp, smooth, t, V, F, C, W, H, col, bmp, gc, gb2, ci, bi, cd, bd, map, bump
			lerp = function(x, y, t) return x + (y - x) * t end
			smooth = function(e0, e1, x)
				local t = Game.clamp((x - e0) / (e1 - e0), 0, 1)
				return t * t * (3 - 2 * t)
			end
			t = (1 + math.sqrt(5)) / 2
			V = (JS.arr({ [0] = JS.arr({ [0] = -1, t, 0 }, 3), JS.arr({ [0] = 1, t, 0 }, 3), JS.arr({ [0] = -1, -t, 0 }, 3), JS.arr({ [0] = 1, -t, 0 }, 3), JS.arr({ [0] = 0, -1, t }, 3), JS.arr({ [0] = 0, 1, t }, 3), JS.arr({ [0] = 0, -1, -t }, 3), JS.arr({ [0] = 0, 1, -t }, 3), JS.arr({ [0] = t, 0, -1 }, 3), JS.arr({ [0] = t, 0, 1 }, 3), JS.arr({ [0] = -t, 0, -1 }, 3), JS.arr({ [0] = -t, 0, 1 }, 3) }, 12)):map(function(v)
				local l = JS.hypot(JS.unpack(v))
				return v:map(function(c) return c / l end)
			end)
			F = (JS.arr({ [0] = JS.arr({ [0] = 0, 11, 5 }, 3), JS.arr({ [0] = 0, 5, 1 }, 3), JS.arr({ [0] = 0, 1, 7 }, 3), JS.arr({ [0] = 0, 7, 10 }, 3), JS.arr({ [0] = 0, 10, 11 }, 3), JS.arr({ [0] = 1, 5, 9 }, 3), JS.arr({ [0] = 5, 11, 4 }, 3), JS.arr({ [0] = 11, 10, 2 }, 3), JS.arr({ [0] = 10, 7, 6 }, 3), JS.arr({ [0] = 7, 1, 8 }, 3), JS.arr({ [0] = 3, 9, 4 }, 3), JS.arr({ [0] = 3, 4, 2 }, 3), JS.arr({ [0] = 3, 2, 6 }, 3), JS.arr({ [0] = 3, 6, 8 }, 3), JS.arr({ [0] = 3, 8, 9 }, 3), JS.arr({ [0] = 4, 9, 5 }, 3), JS.arr({ [0] = 2, 4, 11 }, 3), JS.arr({ [0] = 6, 2, 10 }, 3), JS.arr({ [0] = 8, 6, 7 }, 3), JS.arr({ [0] = 9, 8, 1 }, 3) }, 20)):map(function(f)
				local c = (JS.arr({ [0] = 0, 1, 2 }, 3)):map(function(k) return f:reduce(function(s, i) return s + V[JS.key(i)][JS.key(k)] end, 0) end)
				local l = JS.hypot(JS.unpack(c))
				return c:map(function(x) return x / l end)
			end)
			C = JS.cat(V:map(function(v) return JS.arr({ [0] = v, 1.08, 1 }, 3) end), F:map(function(v) return JS.arr({ [0] = v, 1, 0 }, 3) end))
			W = 2
			H = 1
			col = JS.document.createElement("canvas")
			bmp = JS.document.createElement("canvas")
			bmp.width = W
			col.width = bmp.width
			bmp.height = H
			col.height = bmp.height
			gc = col.getContext("2d")
			gb2 = bmp.getContext("2d")
			ci = gc.createImageData(W, H)
			bi = gb2.createImageData(W, H)
			cd = ci.data
			bd = bi.data
			for j = 0, H - 1 do
				local th = (j + 0.5) / H * math.pi
				local y = math.cos(th)
				local sn = math.sin(th)
				for i = 0, W - 1 do
					local ph = (i + 0.5) / W * math.pi * 2
					local x = -math.cos(ph) * sn
					local z = math.sin(ph) * sn
					local d1 = 9
					local d2 = 9
					local pent = 0
					for _, _t1 in JS.each(C) do
						local c = _t1[0]
						local w = _t1[1]
						local isP = _t1[2]
						local d = math.acos(Game.clamp(x * c[0] + y * c[1] + z * c[2], -1, 1)) * w
						if d < (d1 or NaN) then
							d2 = d1
							d1 = d
							pent = isP
						elseif d < (d2 or NaN) then
							d2 = d
						end
					end
					local edge = d2 - d1
					local seam = 1 - smooth(0.008, 0.036, edge)
					local k = (j * W + i) * 4
					local n = (math.random() - 0.5) * 10
					local r
					local g
					local b
					if JS.t(pent) then
						b = 14
						g = b
						r = g
					else
						b = 252
						g = b
						r = g
					end
					r = lerp(r, 90, seam * 0.85) + n
					g = lerp(g, 92, seam * 0.85) + n
					b = lerp(b, 96, seam * 0.85) + n
					JS.put(cd, k, r)
					JS.put(cd, k + 1, g)
					JS.put(cd, k + 2, b)
					JS.put(cd, k + 3, 255)
					local h = 255 * (1 - seam * 0.9) * (0.82 + 0.18 * smooth(0.03, 0.12, edge))
					JS.put(bd, k + 2, h)
					JS.put(bd, k + 1, bd[k + 2])
					JS.put(bd, k, bd[k + 1])
					JS.put(bd, k + 3, 255)
				end
			end
			gc.putImageData(ci, 0, 0)
			gb2.putImageData(bi, 0, 0)
			map = Game.THREE.CanvasTexture.new(col)
			map.encoding = Game.THREE.sRGBEncoding
			map.anisotropy = Game.renderer.capabilities.getMaxAnisotropy()
			bump = Game.THREE.CanvasTexture.new(bmp)
			return { map = map, bump = bump }
		end)()
		Game.ballMesh = Game.THREE.Mesh.new(Game.THREE.SphereGeometry.new(Game.BR, 48, 32), Game.THREE.MeshPhysicalMaterial.new(JS.ordered({
			map = ballMaps.map,
			bumpMap = ballMaps.bump,
			bumpScale = 0.45,
			emissive = 0xffffff,
			emissiveMap = ballMaps.map,
			emissiveIntensity = 0.16,
			roughness = 0.42,
			clearcoat = 0.55,
			clearcoatRoughness = 0.35,
		}, { "map", "bumpMap", "bumpScale", "emissive", "emissiveMap", "emissiveIntensity", "roughness", "clearcoat", "clearcoatRoughness" })))
		-- a little light of its own keeps the white panels white in the shade
		Game.ballMesh.castShadow = true
		Game.scene:add(Game.ballMesh)
		Game.ballBlob = Game.THREE.Mesh.new(Game.THREE.CircleGeometry.new(Game.BR * 1.45, 24), Game.THREE.MeshBasicMaterial.new(JS.ordered({ color = 0x000000, transparent = true, opacity = 0.55, depthWrite = false }, { "color", "transparent", "opacity", "depthWrite" })))
		Game.ballBlob.rotation.x = -math.pi / 2
		Game.scene:add(Game.ballBlob)
		Game.ball = JS.ordered({ pos = Game.THREE.Vector3.new(0, Game.BR, 0), vel = Game.THREE.Vector3.new(), owner = nil }, { "pos", "vel", "owner" })
	end
end
