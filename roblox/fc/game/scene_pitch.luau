-- Made from src/scene/pitch.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local PW, PH, S, pitchTex, apron, white, netMat
	-- runs once, after every module has its functions
	return function()
		-- Pitch
		PW = Game.FL * 2 + 14
		PH = Game.FW * 2 + 12
		S = 14
		pitchTex = Game.canvasTex(PW * S, PH * S, function(g, w, h)
			local n, sw, P, rect, arc, dot
			g.fillStyle = "#2c7433"
			g.fillRect(0, 0, w, h)
			n = 14
			sw = 2 * Game.FL / n
			do
				local i = 0
				local _t1 = false
				while true do
					if _t1 then
						i += 2
					end
					_t1 = true
					if not ((i or NaN) < n) then break end
					g.fillStyle = "#348540"
					g.fillRect((-Game.FL + i * sw + PW / 2) * S, 0, sw * S, h)
				end
			end
			for i = 0, -1 do
				g.fillStyle = (if math.random() < 0.5 then "rgba(0,30,0,.06)" else "rgba(255,255,200,.03)")
				g.fillRect(math.random() * w, math.random() * h, 2, 2)
			end
			P = function(x, z) return JS.arr({ [0] = (x + PW / 2) * S, (z + PH / 2) * S }, 2) end
			g.strokeStyle = "rgba(255,255,255,.9)"
			g.fillStyle = "rgba(255,255,255,.9)"
			g.lineWidth = 0.16 * S
			rect = function(x0, z0, x1, z1)
				local a = P(math.min(x0, x1), math.min(z0, z1))
				local b = P(math.max(x0, x1), math.max(z0, z1))
				g.strokeRect(a[0], a[1], b[0] - a[0], b[1] - a[1])
			end
			arc = function(x, z, r, a0, a1)
				local c = P(x, z)
				g.beginPath()
				g.arc(c[0], c[1], r * S, a0, a1)
				g.stroke()
			end
			dot = function(x, z)
				local c = P(x, z)
				g.beginPath()
				g.arc(c[0], c[1], 0.25 * S, 0, 7)
				g:fill()
			end
			rect(-Game.FL, -Game.FW, Game.FL, Game.FW)
			g.beginPath()
			g.moveTo(JS.unpack(P(0, -Game.FW)))
			g.lineTo(JS.unpack(P(0, Game.FW)))
			g.stroke()
			arc(0, 0, 7, 0, 7)
			dot(0, 0)
			for _, s in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
				rect(s * Game.FL, -15, s * (Game.FL - 13), 15)
				rect(s * Game.FL, -7, s * (Game.FL - 5), 7)
				dot(s * (Game.FL - 9), 0)
				local h0 = math.acos(4 / 7)
				if (s or NaN) > 0 then
					arc(Game.FL - 9, 0, 7, math.pi - h0, math.pi + h0)
				else
					arc(-Game.FL + 9, 0, 7, -h0, h0)
				end
				for _, t in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
					local a1 = math.atan2(0, -s)
					local a2 = math.atan2(-t, 0)
					local d = a2 - a1
					d = math.fmod(math.fmod(d + math.pi, 2 * math.pi) + 2 * math.pi, 2 * math.pi) - math.pi
					local c = P(s * Game.FL, t * Game.FW)
					g.beginPath()
					g.arc(c[0], c[1], S, a1, a1 + d, (d or NaN) < 0)
					g.stroke()
				end
			end
		end)
		Game.pitch = Game.THREE.Mesh.new(Game.THREE.PlaneGeometry.new(PW, PH), Game.THREE.MeshLambertMaterial.new({ map = pitchTex }))
		Game.pitch.rotation.x = -math.pi / 2
		Game.pitch.receiveShadow = true
		Game.scene:add(Game.pitch)
		apron = Game.THREE.Mesh.new(Game.THREE.PlaneGeometry.new(PW + 40, PH + 40), Game.THREE.MeshLambertMaterial.new({ color = 0x1d4a22 }))
		apron.rotation.x = -math.pi / 2
		apron.position.y = -0.02
		Game.scene:add(apron)
		-- Goals
		white = Game.THREE.MeshLambertMaterial.new({ color = 0xffffff })
		netMat = Game.THREE.MeshBasicMaterial.new(JS.ordered({ color = 0xe8eef5, wireframe = true, transparent = true, opacity = 0.45 }, { "color", "wireframe", "transparent", "opacity" }))
		for _, s in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
			local gp = Game.THREE.Group.new()
			for _, z in JS.each(JS.arr({ [0] = -Game.GW, Game.GW }, 2)) do
				local post = Game.THREE.Mesh.new(Game.THREE.CylinderGeometry.new(0.1, 0.1, Game.GH, 10), white)
				post.position:set(s * Game.FL, Game.GH / 2, z)
				post.castShadow = true
				gp:add(post)
			end
			local bar = Game.THREE.Mesh.new(Game.THREE.CylinderGeometry.new(0.1, 0.1, Game.GW * 2 + 0.2, 10), white)
			bar.rotation.x = math.pi / 2
			bar.position:set(s * Game.FL, Game.GH, 0)
			bar.castShadow = true
			gp:add(bar)
			local back = Game.THREE.Mesh.new(Game.THREE.PlaneGeometry.new(Game.GW * 2, Game.GH, 24, 7), netMat)
			back.rotation.y = math.pi / 2
			back.position:set(s * (Game.FL + 2), Game.GH / 2, 0)
			gp:add(back)
			local top = Game.THREE.Mesh.new(Game.THREE.PlaneGeometry.new(2, Game.GW * 2, 5, 24), netMat)
			top.rotation.x = math.pi / 2
			top.position:set(s * (Game.FL + 1), Game.GH, 0)
			gp:add(top)
			for _, z in JS.each(JS.arr({ [0] = -Game.GW, Game.GW }, 2)) do
				local side = Game.THREE.Mesh.new(Game.THREE.PlaneGeometry.new(2, Game.GH, 5, 7), netMat)
				side.position:set(s * (Game.FL + 1), Game.GH / 2, z)
				gp:add(side)
			end
			Game.scene:add(gp)
		end
	end
end
