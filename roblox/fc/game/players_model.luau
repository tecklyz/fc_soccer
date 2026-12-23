-- Made from src/players/model.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	Game.makePlayer = function(ti, f)
		local T, gk, M, kitM, sleeveM, trimM, shortM, sockM, soleM, skin, hairCol, style, beard, armband, skinM, faceM, hairM, hairSolid, eyeM, bootM, gloveM, cuffM, mk, piv, build, musc, g, body, part, hips, torso, chest, numM, back, col, head, simple, lids, hairMesh, bb, bunMesh, pq, ponyMesh, look, slv, shr, sck, arms, legs, p, mats
		T = Game.teams[JS.key(ti)]
		gk = f.role == "GK"
		M = (if gk then Game.GKM[JS.key(ti)] else Game.KM[JS.key(ti)])
		kitM = M.chest
		sleeveM = M.sleeve
		trimM = M.trim
		shortM = M.short
		sockM = M.sock
		soleM = M.sole
		skin = Game.pick(Game.skinTones)
		hairCol = Game.pick(Game.hairCols)
		style = Game.pick(Game.HAIR)
		beard = 0
		armband = nil
		skinM = Game.THREE.MeshStandardMaterial.new({ color = skin, roughness = 0.52 })
		faceM = Game.THREE.MeshStandardMaterial.new({ map = Game.faceTexture(skin, hairCol, beard, style), roughness = 0.5 })
		hairM = (if JS.t(style.dens) then nil else Game.THREE.MeshStandardMaterial.new({ map = Game.hairTexture(style, hairCol), alphaTest = 0.5, roughness = 0.8 }))
		hairSolid = Game.stdM(hairCol, 0.85)
		eyeM = Game.THREE.MeshStandardMaterial.new({ map = Game.irisTex(Game.pick(Game.eyeCols)), roughness = 0.12 })
		bootM = Game.stdM(Game.pick(JS.arr({ [0] = 0xf2f2ee, 0x15171c, 0x1d4fd8, 0xff4f2e, 0x2bd96b, 0xffd23f }, 6)), 0.38)
		gloveM = Game.stdM(0xf4f4f4, 0.7)
		cuffM = Game.stdM(0x1b1d22, 0.6)
		mk = function(geo, m, parent, x, y, z, sx, sy, sz, shadow)
			if x == nil then x = 0 end
			if y == nil then y = 0 end
			if z == nil then z = 0 end
			if shadow == nil then shadow = true end
			local o = Game.THREE.Mesh.new(geo, m)
			o.position:set(x, y, z)
			if sx ~= nil then
				o.scale:set(sx, sy, sz)
			end
			o.castShadow = shadow
			parent:add(o)
			return o
		end
		piv = function(parent, x, y, z)
			if x == nil then x = 0 end
			if y == nil then y = 0 end
			if z == nil then z = 0 end
			local o = Game.THREE.Group.new()
			o.position:set(x, y, z)
			parent:add(o)
			return o
		end
		build = Game.rand(0.93, 1.08)
		musc = Game.rand(0.94, 1.1)
		g = Game.THREE.Group.new()
		g.scale:setScalar(Game.rand(0.95, 1.04))
		body = JS.arr({}, 0)
		part = function(...)
			local a = JS.pack(...)
			-- the simple body's meshes, hidden while the player has a real body
			local o = mk(JS.unpack(a))
			body:push(o)
			return o
		end
		hips = piv(g, 0, 0.97, 0)
		part(Game.GEO.pelvis, shortM, hips, 0, 0, 0, build, 1, 1)
		torso = piv(hips, 0, 0.07, 0)
		chest = part(Game.GEO.shirt, kitM, torso, 0, 0, 0, build, 1, 1)
		numM = Game.THREE.MeshStandardMaterial.new({ map = Game.numberTex(f.num, "#14161c"), transparent = true, roughness = 0.8, depthWrite = false })
		back = part(Game.GEO.number, numM, torso, 0, 0.3, -0.136, 1, 1, 1, false)
		back.rotation.y = math.pi
		part(Game.GEO.number, numM, torso, 0.065, 0.41, 0.158, 0.34, 0.34, 0.34, false)
		part(Game.GEO.neck, skinM, torso, 0, 0.565, 0)
		col = part(Game.GEO.collar, trimM, torso, 0, 0.565, 0, 1, 0.75, 1, false)
		col.rotation.x = math.pi / 2
		-- head
		head = piv(torso, 0, 0.7, 0.006)
		head.scale:set(Game.rand(0.95, 1.04), Game.rand(0.97, 1.03), 1)
		simple = JS.arr({ [0] = mk(Game.GEO.head, faceM, head) }, 1)
		-- hidden while the player wears a real head
		lids = JS.arr({}, 0)
		for _, s in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
			local e = Game.headShape(s * 0.33, 0.07, 0.94)
			simple:push(mk(Game.GEO.eye, eyeM, head, e[0], e[1], e[2] - 0.0095, 1, 1, 1, false))
			local lid = mk(Game.GEO.lid, skinM, head, e[0], e[1] + 0.0004, e[2] - 0.0095, 1, 1, 1, false)
			lid.rotation.x = 0
			lids:push(lid)
			simple:push(lid)
			local er = Game.headShape(s, 0, -0.08)
			local ear = mk(Game.GEO.ear, skinM, head, er[0] + s * 0.003, er[1] - 0.004, er[2], 1, 1, 1, false)
			ear.rotation.y = s * 0.35
			simple:push(ear)
		end
		hairMesh = mk(style.geo, (if JS.t(hairM) then hairM else Game.THREE.MeshStandardMaterial.new({ color = 0xffffff, alphaTest = 0.5, roughness = 0.8 })), head, 0, 0, 0, 1, 1, 1, false)
		hairMesh.visible = not not JS.t(hairM)
		bb = Game.headShape(0, 0.5, -0.86)
		bunMesh = mk(Game.GEO.bun, hairSolid, head, bb[0], bb[1] * 1.08, bb[2] * 1.1, 1, 1, 1, false)
		bunMesh.visible = not not JS.t(style.bun)
		pq = Game.headShape(0, 0.12, -1)
		ponyMesh = mk(Game.GEO.pony, hairSolid, head, pq[0], pq[1], pq[2] - 0.012, 1, 1, 1, false)
		ponyMesh.rotation.x = 0.35
		ponyMesh.visible = false
		simple:push(hairMesh, bunMesh, ponyMesh)
		look = {
			head = head,
			simple = simple,
			skin = skin,
			skinM = skinM,
			faceM = faceM,
			hairMesh = hairMesh,
			bunMesh = bunMesh,
			ponyMesh = ponyMesh,
			hairSolid = hairSolid,
			eyeM = eyeM,
			orig = { hairCol = hairCol, style = style, beard = beard },
			key = "orig",
		}
		-- arms
		slv = nil
		shr = nil
		sck = nil
		arms = JS.arr({}, 0)
		for _, s in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
			local sh = piv(torso, s * 0.226 * build, 0.47, 0)
			if (s or NaN) < 0 then
				armband = mk(Game.GEO.armband, Game.CAPM:clone(), sh, 0, -0.12, 0, musc, 1, musc, false)
				armband.visible = false
			end
			part(Game.GEO.delt, sleeveM, sh, 0, -0.01, 0, 0.95 * musc, 0.9, 0.92 * musc)
			slv = part(Game.GEO.sleeve, sleeveM, sh, 0, 0, 0, musc, 1, musc)
			part(Game.GEO.upperArm, (if gk then sleeveM else skinM), sh, 0, 0, 0, musc, 1, musc)
			local el = piv(sh, 0, -0.29, 0)
			part(Game.GEO.elbow, (if gk then sleeveM else skinM), el, 0, 0, 0, musc, 1, musc, false)
			part(Game.GEO.forearm, (if gk then sleeveM else skinM), el, 0, 0, 0, musc, 1, musc)
			local hand = piv(el, 0, -0.265, 0)
			if gk then
				part(Game.GEO.blob, gloveM, hand, 0, -0.05, 0.006, 0.033, 0.072, 0.052)
				part(Game.GEO.blob, cuffM, hand, 0, -0.008, 0.004, 0.031, 0.02, 0.033, false)
			else
				part(Game.GEO.blob, skinM, hand, 0, -0.03, 0.004, 0.016, 0.04, 0.033, false)
				part(Game.GEO.blob, skinM, hand, 0, -0.07, 0.009, 0.014, 0.033, 0.03, false)
				local th = part(Game.GEO.thumb, skinM, hand, -s * 0.003, -0.036, 0.032, 1, 1, 1, false)
				th.rotation.x = 0.5
			end
			local fing = (if gk then nil else mk(Game.GEO.thumb, skinM, hand, 0, -0.105, 0.012, 1, 1.3, 1, false))
			if JS.t(fing) then
				fing.visible = false
			end
			arms:push({ sh = sh, el = el, s = s, fing = fing })
		end
		-- legs
		legs = JS.arr({}, 0)
		for _, s in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
			local hp = piv(hips, s * 0.095 * build, -0.02, 0)
			shr = part(Game.GEO.shortLeg, shortM, hp, 0, 0, 0, build, 1, 1)
			part(Game.GEO.thigh, skinM, hp, 0, 0, 0, musc, 1, musc)
			part(Game.GEO.kneecap, skinM, hp, 0, -0.44, 0.04, 1, 1.15, 0.7, false)
			local kn = piv(hp, 0, -0.44, 0)
			part(Game.GEO.shin, skinM, kn, 0, 0, 0, musc, 1, musc)
			sck = part(Game.GEO.sock, sockM, kn, 0, 0, 0, musc, 1, musc)
			local hem = part(Game.GEO.sockHem, sockM, kn, 0, -0.11, 0, musc, musc, 1, false)
			hem.rotation.x = math.pi / 2
			local an = piv(kn, 0, -0.43, 0)
			mk(Game.GEO.shoe, bootM, an)
			mk(Game.GEO.sole, soleM, an, 0, 0, 0, 1, 1, 1, false)
			legs:push({ hp = hp, kn = kn, an = an, s = s })
		end
		Game.scene:add(g)
		p = {
			team = ti,
			T = T,
			role = f.role,
			num = f.num,
			f = f,
			mesh = g,
			numM = numM,
			lk = look,
			armband = armband,
			parts = { hips = hips, torso = torso, head = head, arms = arms, legs = legs, lids = lids },
			amp = 0,
			pos = Game.THREE.Vector3.new(),
			vel = Game.THREE.Vector3.new(),
			facing = (if (T.dir or NaN) > 0 then 0 else math.pi),
			kickCD = 0,
			stun = 0,
			think = 0,
			expect = 0,
			tackleCD = 0,
			hold = 0,
			phase = math.random() * 6,
			kickAnim = 0,
			speed = (if gk then 6.8 else 7.4) + Game.rand(-0.2, 0.3),
		}
		-- the materials are read from the simple meshes, because the referee and card pictures change them
		mats = function()
			return {
				chest = chest.material,
				sleeve = slv.material,
				trim = col.material,
				short = shr.material,
				sock = sck.material,
				skin = skinM,
				glove = gloveM,
				num = numM,
				numOn = back.visible,
			}
		end
		Game.wearBody(p, body, mats, gk)
		T.players:push(p)
		Game.all:push(p)
		return p
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.teams:forEach(function(T, ti) return Game.FORMATIONS[0].slots:forEach(function(f) return Game.makePlayer(ti, f) end) end)
		Game.applyFormation(0)
		Game.applyFormation(1)
	end
end
