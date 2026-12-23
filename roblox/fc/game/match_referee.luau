-- Made from src/match/referee.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local SKIN, TALL, pocketTex
	-- ----- Referee -----
	-- his height against the 3D model's
	-- a small picture for his shirt: a pocket with a yellow edge, and on his left one the badge
	pocketTex = function(badge)
		local c = JS.document.createElement("canvas")
		c.height = 128
		c.width = c.height
		local g = c.getContext("2d")
		g.fillStyle = "#1d2027"
		g.fillRect(6, 6, 116, 116)
		g.strokeStyle = "#3a3f4a"
		g.lineWidth = 2
		g.strokeRect(9, 9, 110, 110)
		g.fillStyle = "#d8f34a"
		g.fillRect(6, 6, 116, 7)
		if JS.t(badge) then
			g.beginPath()
			g.arc(64, 70, 37, 0, 7)
			g.fillStyle = "#f4f4f0"
			g:fill()
			g.beginPath()
			g.arc(64, 70, 31, 0, 7)
			g.fillStyle = "#1f4fa8"
			g:fill()
			g.fillStyle = "#f4f4f0"
			g.font = "bold 27px Helvetica, Arial, sans-serif"
			g.textAlign = "center"
			g.textBaseline = "middle"
			g.fillText("REF", 64, 72)
		end
		local t = Game.THREE.CanvasTexture.new(c)
		t.encoding = Game.THREE.sRGBEncoding
		t.anisotropy = 4
		return t
	end
	
	-- Built like a player, then taken off both teams and dressed in black with fluorescent trim. He follows play from the far side and shows cards.
	-- not `dark`: soles are stiff, and a material shared with the bending shorts and socks stops those from moving
	-- black boots
	-- shirt pockets and a watch
	-- his face, sculpted from photos of a famous referee like the top players' faces (data/star-sculpts.js)
	Game.refShowCard = function(col)
		Game.ref.card.material.color.setHex((if col == "r" then 0xe5322d else 0xffd400)).convertSRGBToLinear()
		Game.ref.cardT = 2.4
	end
	
	Game.refStep = function(dt)
		local m = Game.state.mode
		Game.ref.mesh.visible = m ~= "replay" and m ~= "trophy"
		local tx
		local tz
		if m == "so" then
			tx = Game.SPOT - 3
			tz = -6
		elseif m == "menu" then
			tx = 0
			tz = -9
		else
			tx = Game.clamp(Game.ball.pos.x * 0.85, -Game.FL + 8, Game.FL - 8)
			tz = Game.clamp(Game.ball.pos.z - 10, -Game.FW + 1.5, Game.FW - 6)
		end
		local dx = tx - Game.ref.pos.x
		local dz = tz - Game.ref.pos.z
		local d = JS.hypot(dx, dz)
		local sp = (if d > 1.2 then math.min(Game.ref.speed, d * 1.6) else 0)
		local k = 1 - math.exp(-5 * dt)
		Game.ref.vel.x += ((if d > 0 then dx / d * sp else 0) - Game.ref.vel.x) * k
		Game.ref.vel.z += ((if d > 0 then dz / d * sp else 0) - Game.ref.vel.z) * k
		Game.ref.pos.x += Game.ref.vel.x * dt
		Game.ref.pos.z += Game.ref.vel.z * dt
		local s = JS.hypot(Game.ref.vel.x, Game.ref.vel.z)
		local want = (if s > 1.5 then math.atan2(Game.ref.vel.z, Game.ref.vel.x) else math.atan2(Game.ball.pos.z - Game.ref.pos.z, Game.ball.pos.x - Game.ref.pos.x))
		Game.ref.facing = Game.lerpAngle(Game.ref.facing, want, 1 - math.exp(-6 * dt))
		Game.ref.cardT = JS.or_(Game.ref.cardT, 0) - dt
		Game.ref.card.visible = (Game.ref.cardT or NaN) > 0
	end
	
	-- runs once, after every module has its functions
	return function()
		SKIN = 0xc48d6b
		TALL = 1.88 / 1.81
		Game.ref = (function()
			local p = Game.makePlayer(0, { role = "MID", a = 0, z = 0, num = 0 })
			Game.teams[0].players:pop()
			Game.all:pop()
			JS.Object.assign(p, { isRef = true, team = -1, role = "REF", T = { dir = 1, players = JS.arr({}, 0) }, speed = 7.2 })
			local shirt = Game.stdM(0x15171c, 0.72)
			local trimY = Game.stdM(0xd8f34a, 0.6)
			local dark = Game.stdM(0x101114, 0.8)
			dark.side = Game.THREE.DoubleSide
			shirt.side = dark.side
			local swap = JS.Map.new(JS.arr({ [0] = JS.arr({ [0] = Game.KM[0].chest, shirt }, 2), JS.arr({ [0] = Game.KM[0].sleeve, shirt }, 2), JS.arr({ [0] = Game.KM[0].trim, trimY }, 2), JS.arr({ [0] = Game.KM[0].short, dark }, 2), JS.arr({ [0] = Game.KM[0].sock, dark }, 2), JS.arr({ [0] = Game.KM[0].sole, (Game.stdM(0x101114, 0.8)) }, 2) }, 6))
			p.mesh.traverse(function(o)
				if not JS.t(o.isMesh) then
					return
				end
				if o.material == p.numM then
					o.visible = false
				elseif swap:has(o.material) then
					o.material = swap:get(o.material)
				end
			end)
			for _, l in JS.each(p.parts.legs) do
				l.an.children[0].material.color.setHex(0x15171c)
			end
			for _, x in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
				local o = Game.THREE.Mesh.new(Game.THREE.PlaneGeometry.new(0.066, 0.072), Game.THREE.MeshStandardMaterial.new({ map = pocketTex((x or NaN) > 0), roughness = 0.75 }))
				o.position:set(x * 0.078, 0.315, 0.156)
				o.rotation.y = x * 0.2
				p.parts.torso:add(o)
			end
			local watch = Game.THREE.Mesh.new(Game.THREE.CylinderGeometry.new(0.031, 0.031, 0.02, 18), Game.stdM(0x0c0d10, 0.4))
			watch.position:set(0, -0.225, 0.004)
			p.parts.arms[0].el:add(watch)
			p.mesh.scale:setScalar(TALL)
			Game.whenReal(function()
				p.lk.skinM.color.setHex(SKIN).convertSRGBToLinear()
				p.lk.skinM.userData.lin = true
				local V = { named = "referee", tone = 2, skin = SKIN, hair = 0x6b5140, hairKey = "k", st = "0", beard = 0, blue = true }
				Game.wearHead(p.lk, V, "Collina")
			end)
			local card = Game.THREE.Mesh.new(Game.THREE.PlaneGeometry.new(0.075, 0.105), Game.THREE.MeshBasicMaterial.new({ color = 0xffd400, side = Game.THREE.DoubleSide }))
			card.position:set(0, -0.34, 0.03)
			card.visible = false
			card.material.userData.lin = true
			p.parts.arms[1].el:add(card)
			p.card = card
			p.pos:set(0, 0, -9)
			return p
		end)()
		Game.ring = Game.THREE.Mesh.new(Game.THREE.RingGeometry.new(0.55, 0.78, 32), Game.THREE.MeshBasicMaterial.new(JS.ordered({ color = 0xffe066, transparent = true, opacity = 0.9, side = Game.THREE.DoubleSide }, { "color", "transparent", "opacity", "side" })))
		Game.ring.rotation.x = -math.pi / 2
		Game.scene:add(Game.ring)
		Game.cone = Game.THREE.Mesh.new(Game.THREE.ConeGeometry.new(0.22, 0.4, 10), Game.THREE.MeshBasicMaterial.new({ color = 0xffe066 }))
		Game.cone.rotation.x = math.pi
		Game.scene:add(Game.cone)
		-- 10 yards (the centre-circle radius on this pitch): opponents keep this far from a dead ball; a faint ring shows it
		Game.R10 = 7.5
		Game.yardRing = Game.THREE.Mesh.new(Game.THREE.RingGeometry.new(Game.R10 - 0.09, Game.R10 + 0.09, 72), Game.THREE.MeshBasicMaterial.new(JS.ordered({ color = 0xffffff, transparent = true, opacity = 0.4, side = Game.THREE.DoubleSide, depthWrite = false }, { "color", "transparent", "opacity", "side", "depthWrite" })))
		Game.yardRing.rotation.x = -math.pi / 2
		Game.yardRing.visible = false
		Game.scene:add(Game.yardRing)
	end
end
