-- Made from src/render/frame.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local rc, drawRadar
	Game.render = function(dt)
		local celeb = (Game.state.goalTimer or NaN) > 0 and Game.state.mode ~= "menu"
		local scorer = 1 - Game.state.kickoffNext
		local T0 = Game.state.time
		if Game.state.mode == "replay" then
			Game.replayApply(dt)
		else
			Game.recFrame(dt)
		end
		local adt = (if Game.state.mode == "replay" then dt * Game.REPLAY_RATE else dt)
		for _, p in JS.each(Game.all) do
			Game.animatePlayer(p, adt, celeb, scorer, T0)
		end
		Game.refStep(dt)
		Game.animatePlayer(Game.ref, dt, celeb, scorer, T0)
		if JS.t(Game.state.subC) then
			if JS.t(Game.state.subC.guest) then
				Game.subcPose(Game.state.subC, dt, false)
			end
			Game.animatePlayer(Game.state.subC.g, dt, false, scorer, T0)
		end
		if (Game.ref.cardT or NaN) > 0 then
			local a = Game.ref.parts.arms[1]
			a.sh.rotation:set(-2.95, 0, 0.12)
			a.el.rotation.x = -0.08
		end
		Game.ballMesh.position:copy(Game.ball.pos)
		do
			local hgt = math.max(0, Game.ball.pos.y - Game.BR)
			Game.ballBlob.position:set(Game.ball.pos.x, 0.025, Game.ball.pos.z)
			Game.ballBlob.scale:setScalar(1 + hgt * 0.25)
			Game.ballBlob.material.opacity = 0.55 / (1 + hgt * 0.8)
		end
		Game.ring.position:set(Game.ctrl.pos.x, 0.04, Game.ctrl.pos.z)
		Game.cone.position:set(Game.ctrl.pos.x, 2.55 + math.sin(Game.state.time * 5) * 0.08, Game.ctrl.pos.z)
		do
			local sp = Game.state.sp
			local fk = Game.state.fk
			local show = (if Game.state.mode == "sp" and JS.t(sp) and sp.kind ~= "Throw-in" or Game.state.mode == "fk" and JS.t(fk) and not JS.t(fk.pen) then (if Game.state.mode == "sp" and JS.t(sp) and sp.kind ~= "Throw-in" then (if Game.state.mode == "sp" and JS.t(sp) then sp.kind ~= "Throw-in" else Game.state.mode == "sp" and sp) else (if Game.state.mode == "fk" and JS.t(fk) then not JS.t(fk.pen) else Game.state.mode == "fk" and fk)) else Game.state.mode == "play" and not not JS.t(Game.state.koLock))
			Game.yardRing.visible = show
			if JS.t(show) then
				Game.yardRing.position:set(Game.ball.pos.x, 0.035, Game.ball.pos.z)
			end
		end
		local vis = Game.state.mode ~= "menu" and Game.state.mode ~= "trophy"
		Game.cone.visible = vis and Game.state.mode ~= "so" and not (Game.state.mode == "fk" and (not JS.t(Game.state.fk) or JS.t(Game.state.fk.pen) or Game.state.fk.tm == Game.net.me)) and Game.state.mode ~= "replay" and not (Game.state.mode == "sp" and (not JS.t(Game.state.sp) or Game.state.sp.tm == Game.net.me)) and not ((Game.state.goalTimer or NaN) > 0)
		Game.ring.visible = Game.cone.visible
		local a = JS.innerWidth / JS.innerHeight
		Game.setCamMode((if a < 0.95 then "end" else "side"))
		local f = Game.ball.pos
		local k = 1 - math.exp(-3 * dt)
		local fl = (if JS.t(Game.guest()) then -1 else 1)
		local heroCam = (Game.state.goalTimer or NaN) > 0 and (Game.state.goalTimer or NaN) < JS.or_(Game.state.goalT0, Game.GOAL_T) - 0.3 and Game.state.mode == "play" or JS.m.includes(JS.arr({ [0] = "so", "fk", "sp", "replay" }, 4), Game.state.mode)
		if heroCam then
		elseif Game.camMode == "side" then
			local cx = Game.clamp(f.x, -Game.FL + 11, Game.FL - 11)
			Game.camPos:lerp(Game.THREE.Vector3.new(cx, 19, f.z * 0.55 + 29 * fl), k)
			Game.camLook:lerp(Game.THREE.Vector3.new(cx, 0, f.z * 0.55 + 0.5 * fl), k)
			Game.camera.fov = (if a < 1.4 then 50 else 40)
		else
			local cz = Game.clamp(f.z, -Game.FW + 8, Game.FW - 8)
			Game.camPos:lerp(Game.THREE.Vector3.new(f.x - 21 * fl, 19, cz * 0.75), k)
			Game.camLook:lerp(Game.THREE.Vector3.new(f.x + 8 * fl, 0, cz * 0.75), k)
			Game.camera.fov = 60
		end
		if Game.state.mode == "so" then
			local nar = Game.camMode == "end"
			local kk = math.min(1, dt * 4)
			Game.camPos:lerp(Game.THREE.Vector3.new(Game.SPOT - (if nar then 9.5 else 7.2), (if nar then 2.9 else 2.4), 0), kk)
			Game.camLook:lerp(Game.THREE.Vector3.new(Game.FL, 1.05, 0), kk)
			Game.camera.fov = (if nar then 62 else 46)
			Game.soRender()
		end
		if Game.state.mode == "fk" and JS.t(Game.state.fk) and JS.t(Game.state.fk.O) then
			local fk = Game.state.fk
			local nar = Game.camMode == "end"
			local kk = math.min(1, dt * 4)
			local back = (if JS.t(fk.pen) then 7.2 else 8.5) + (if nar then 2.3 else 0)
			Game.camPos:lerp(fk.O:clone():addScaledVector(fk.A, -back):setY((if nar then 2.9 else 2.6)), kk)
			Game.camLook:lerp(fk.O:clone():addScaledVector(fk.A, fk.Lg):setY(1.05), kk)
			Game.camera.fov = (if nar then 62 else 46)
			Game.fkRender()
		end
		if Game.state.mode == "sp" and JS.t(Game.state.sp) and JS.t(Game.state.sp.O) and JS.t(Game.state.sp.L) then
			local sp = Game.state.sp
			local nar = Game.camMode == "end"
			local kk = math.min(1, dt * 3.5)
			local L = sp.L
			local O = sp.O
			local cor = sp.kind == "Corner"
			local back = (if cor then 5 else 9) + (if nar then 2 else 0)
			local ah = (if cor then 24 else 15)
			Game.camPos:lerp(Game.THREE.Vector3.new(O.x - L.x * back, (if cor then 6.5 else 7.5) + (if nar then 1.5 else 0), O.z - L.z * back), kk)
			Game.camLook:lerp(Game.THREE.Vector3.new(O.x + L.x * ah, 0, O.z + L.z * ah), kk)
			Game.camera.fov = (if nar then 62 else (if cor then 44 else 55))
			Game.spRender()
		end
		if Game.state.mode == "replay" and JS.t(Game.state.replay) then
			local r = Game.state.replay
			local sgn = JS.or_(math.sign(Game.ball.pos.x), 1)
			local fl2 = (if JS.t(Game.guest()) then -1 else 1)
			local tp = Game.THREE.Vector3.new(Game.clamp(Game.ball.pos.x - sgn * 11, -Game.FL - 4, Game.FL + 4), 4, Game.ball.pos.z * 0.5 + 11 * fl2)
			local lk = Game.THREE.Vector3.new(Game.ball.pos.x, 0.8, Game.ball.pos.z)
			if JS.t(r.snap) then
				r.snap = false
				Game.camPos:copy(tp)
				Game.camLook:copy(lk)
			else
				local kk = 1 - math.exp(-2.5 * dt)
				Game.camPos:lerp(tp, kk)
				Game.camLook:lerp(lk, kk)
			end
			Game.camera.fov = 40
		end
		if (Game.state.goalTimer or NaN) > 0 and (Game.state.goalTimer or NaN) < JS.or_(Game.state.goalT0, Game.GOAL_T) - 0.3 and Game.state.mode == "play" then
			local sc = 1 - Game.state.kickoffNext
			local lk = Game.state.lastKicker
			local hero = JS.orf(Game.all:find(function(q) return (if JS.t(q.celeb) then not JS.t(q.off) else q.celeb) end), function() return (if JS.t(lk) and lk.team == sc then lk else Game.nearestTo(sc, Game.ball.pos, true)) end)
			if JS.t(hero) then
				local side = (if Game.camMode == "side" then 1 else -1)
				local ang = hero.facing + side * 0.5
				local tp = Game.THREE.Vector3.new(hero.pos.x + math.cos(ang) * 4.2, 1.75, hero.pos.z + math.sin(ang) * 4.2)
				local kk = 1 - math.exp(-5 * dt)
				Game.camPos:lerp(tp, kk)
				Game.camLook:lerp(Game.THREE.Vector3.new(hero.pos.x, (if JS.t(hero.celeb) then 1 else 1.35), hero.pos.z), kk)
				Game.camera.fov = 40
			end
		end
		if JS.t(Game.state.subC) then
			local S = Game.state.subC
			local tp = Game.THREE.Vector3.new(S.x + 4.4, 1.7, Game.FW - 1.2)
			local lk = Game.THREE.Vector3.new(S.x, 1.45, Game.FW)
			if not JS.t(S.cp) then
				S.cp = tp:clone()
				S.cl = lk:clone()
			else
				local kk = 1 - math.exp(-3 * dt)
				S.cp:lerp(tp, kk)
				S.cl:lerp(lk, kk)
			end
			Game.camPos:copy(S.cp)
			Game.camLook:copy(S.cl)
			Game.camera.fov = 44
		end
		if Game.state.mode == "menu" then
			local t = Game.state.time * 0.08
			Game.camPos:set(math.sin(t) * 55, 26, math.cos(t) * 55)
			Game.camLook:set(0, 0, 0)
		end
		if Game.state.mode == "trophy" and JS.t(Game.troph) then
			Game.trophyPlace()
			local t = Game.troph.t
			local a = -0.35 + math.sin(t * 0.22) * 0.55
			local r = Game.lerp(5.2, 8.6, Game.clamp(t / 6, 0, 1))
			local y = Game.lerp(1.9, 3.1, Game.clamp(t / 6, 0, 1))
			Game.camPos:set(math.sin(a) * r, y, math.cos(a) * r + 0.5)
			Game.camLook:set(0, Game.lerp(2.1, 1.6, Game.clamp(t / 6, 0, 1)), -0.6)
			Game.camera.fov = 48
			Game.cone.visible = false
			Game.ring.visible = Game.cone.visible
		end
		Game.fpCam(Game.camPos, Game.camLook)
		if JS.t(Game.fp.now) then
			Game.cone.visible = false
			Game.ring.visible = Game.cone.visible
		end
		Game.camera.position:copy(Game.camPos)
		Game.camera.lookAt(Game.camLook)
		Game.camera.updateProjectionMatrix()
		Game.stadiumTick(dt)
		Game.renderer.render(Game.scene, Game.camera)
		drawRadar()
		Game.keysHudTick()
		local min = (if Game.state.mode == "so" then 90 else Game.matchMinute())
		Game.S_("#clock").textContent = (if Game.state.mode == "so" then "PENS" else JS.s(min) .. "'")
	end
	
	drawRadar = function()
		local w, h, sx, sz, fl, X, Z
		w = 300
		h = 194
		sx = w / (Game.FL * 2 + 4)
		sz = h / (Game.FW * 2 + 4)
		fl = (if JS.t(Game.guest()) then -1 else 1)
		X = function(x) return (fl * x + Game.FL + 2) * sx end
		Z = function(z) return (fl * z + Game.FW + 2) * sz end
		rc.clearRect(0, 0, w, h)
		rc.strokeStyle = "rgba(238,243,234,.35)"
		rc.lineWidth = 2
		rc.strokeRect(X(-Game.FL), Z(-Game.FW), Game.FL * 2 * sx, Game.FW * 2 * sz)
		rc.beginPath()
		rc.moveTo(X(0), Z(-Game.FW))
		rc.lineTo(X(0), Z(Game.FW))
		rc.stroke()
		rc.strokeRect(X(-Game.FL), Z(-15), 13 * sx, 30 * sz)
		rc.strokeRect(X(Game.FL - 13), Z(-15), 13 * sx, 30 * sz)
		for _, p in JS.each(Game.all) do
			if JS.t(p.off) then
				continue
			end
			rc.fillStyle = Game.teams[JS.key(p.team)].css
			rc.beginPath()
			rc.arc(X(p.pos.x), Z(p.pos.z), (if p == Game.ctrl then 6 else 3.8), 0, 7)
			rc:fill()
			if p == Game.ctrl then
				rc.strokeStyle = "#ffe066"
				rc.lineWidth = 2.5
				rc.stroke()
			end
		end
		rc.fillStyle = "#ffe066"
		rc.beginPath()
		rc.arc(X(Game.ball.pos.x), Z(Game.ball.pos.z), 3.5, 0, 7)
		rc:fill()
	end
	
	-- runs once, after every module has its functions
	return function()
		rc = Game.S_("#radar").getContext("2d")
	end
end
