-- Made from src/render/player-animation.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local HAND, UPPER, tgt, dirV, handV, armQ, savePose, handsToBall, trickPose
	-- ----- Rendering -----
	Game.animatePlayer = function(p, dt, celeb, scorer, t)
		local m = p.mesh
		local P = p.parts
		local L = P.legs
		local Ar = P.arms
		for _, a in JS.each(Ar) do
			if JS.t(a.fing) and JS.t(a.fing.visible) then
				a.fing.visible = false
			end
		end
		Game.pointHands(p, 0)
		if JS.t(p.lk) and JS.t(p.lk.ponyMesh) and JS.t(p.lk.ponyMesh.visible) then
			local sp = JS.hypot(p.vel.x, p.vel.z)
			p.lk.ponyMesh.rotation.x = (if JS.t(p.lk.ponyMesh.userData.mullet) then -0.06 + math.min(0.18, sp * 0.02) + math.sin(p.phase * 2) * 0.03 * math.min(1, sp / 6) else 0.35 + math.min(0.8, sp * 0.08) + math.sin(p.phase * 2) * 0.12 * math.min(1, sp / 6))
		end
		m.position:set(p.pos.x, 0, p.pos.z)
		m.rotation.order = "YXZ"
		m.rotation.x = 0
		m.rotation.y = math.pi / 2 - p.facing
		local s = JS.hypot(p.vel.x, p.vel.z)
		local idt = 1 / math.max(dt, 0.001)
		-- turning and acceleration drive body lean
		local df = p.facing - (if p.prevF ~= nil then p.prevF else p.facing)
		df = math.atan2(math.sin(df), math.cos(df))
		p.prevF = p.facing
		p.turn = JS.or_(p.turn, 0) + (df * idt - JS.or_(p.turn, 0)) * math.min(1, dt * 6)
		p.acc = JS.or_(p.acc, 0) + ((s - (if p.prevS ~= nil then p.prevS else s)) * idt - JS.or_(p.acc, 0)) * math.min(1, dt * 5)
		p.prevS = s
		p.amp += (math.min(1, s / 8.6) - p.amp) * math.min(1, dt * 7)
		local A = p.amp
		local k = math.min(1, A * 1.8)
		local idle = 1 - math.min(1, A * 2.5)
		if s > 0.2 then
			p.phase += dt * (3.6 + s * 0.92)
		end
		local ph = p.phase
		local sn = math.sin(ph)
		local cs = math.cos(ph)
		local br = math.sin(t * 1.7 + p.num * 1.3)
		local ws = math.sin(t * 0.55 + p.num) * idle
		-- legs: stride, knee drive, planted feet
		for _, l in JS.each(L) do
			local q = (if (l.s or NaN) < 0 then 0 else math.pi)
			local a = math.sin(ph + q)
			local c = math.cos(ph + q)
			local thigh = -a * (0.5 + 0.42 * A) * k - 0.07 * A - (0.12 + 0.05 * ws * l.s) * idle
			local knee = k * (0.18 + (0.85 + 0.55 * A) * math.max(0, c)) + (0.24 + 0.08 * ws * l.s) * idle + 0.04
			local stance = Game.clamp(Game.smooth(-0.1, 0.5, -c) * math.min(1, A * 3) + idle, 0, 1)
			l.hp.rotation:set(thigh, 0, 0)
			l.kn.rotation.x = knee
			l.an.rotation.x = Game.lerp(0.15 * A + math.max(0, -a) * 0.55 * A, -(thigh + knee), stance)
			l.a = a
		end
		P.hips.position:set(math.sin(t * 0.55 + p.num) * 0.015 * idle, 0.97 - 0.045 * A + math.abs(sn) * 0.05 * A - 0.035 * idle + br * 0.002, 0)
		P.hips.rotation:set(0, sn * 0.14 * A, cs * 0.045 * A)
		local lean = Game.clamp(0.08 * A + 0.12 * A * A + Game.clamp(p.acc * 0.025, -0.18, 0.16), -0.2, 0.35)
		P.torso.rotation:set(lean + 0.03 * idle + br * 0.01 * idle, -sn * 0.26 * A, -cs * 0.035 * A)
		m.rotation.z = Game.clamp(p.turn * s * 0.013, -0.3, 0.3)
		-- arms swing against the legs, elbows bend as the arm comes forward
		for _, a in JS.each(Ar) do
			local same = L[(if (a.s or NaN) < 0 then 0 else 1)].a
			a.sh.rotation:set(same * (0.45 + 0.5 * A) * k + 0.06 + 0.04 * idle, -a.s * 0.12 * A, a.s * (0.09 + 0.08 * A + 0.04 * idle))
			a.el.rotation.x = -(0.3 + 1.05 * A) - math.max(0, -same) * 0.35 * A - 0.1 * idle
		end
		-- head tracks the ball and stays level
		local rel = math.atan2(Game.ball.pos.z - p.pos.z, Game.ball.pos.x - p.pos.x) - p.facing
		rel = math.atan2(math.sin(rel), math.cos(rel))
		p.look = JS.or_(p.look, 0) + (Game.clamp(-rel, -1.25, 1.25) * 0.75 - JS.or_(p.look, 0)) * math.min(1, dt * 5)
		P.torso.rotation.y += p.look * 0.25 * idle
		P.head.rotation:set(Game.clamp(0.3 - Game.dxz(p.pos, Game.ball.pos) * 0.03, 0, 0.3) + (if Game.ball.owner == p then 0.22 else 0) - lean * 0.85, p.look - P.torso.rotation.y - P.hips.rotation.y, -m.rotation.z * 0.5)
		-- blink
		p.blink = (if p.blink ~= nil then p.blink else Game.rand(1, 4)) - dt
		if (p.blink or NaN) < 0 then
			p.blink = Game.rand(2, 5)
		end
		for _, lid in JS.each(P.lids) do
			lid.rotation.x = (if (p.blink or NaN) < 0.12 then 0.6 else 0)
		end
		-- goalkeeper set position
		if p.role == "GK" and (A or NaN) < 0.45 and (not JS.t(Game.ball.owner) or Game.ball.owner.team ~= p.team) then
			local g = 1 - A / 0.45
			P.hips.position.y -= 0.08 * g
			for _, l in JS.each(L) do
				l.hp.rotation.x -= 0.3 * g
				l.hp.rotation.z = l.s * 0.12 * g
				l.kn.rotation.x += 0.5 * g
				l.an.rotation.x = -(l.hp.rotation.x + l.kn.rotation.x)
			end
			P.torso.rotation.x += 0.28 * g
			P.head.rotation.x -= 0.25 * g
			for _, a in JS.each(Ar) do
				a.sh.rotation.x -= 0.7 * g
				a.sh.rotation.z += a.s * 0.45 * g
				a.el.rotation.x -= 0.3 * g
			end
		end
		-- keeper going sideways: quick side steps instead of a run
		if p.role == "GK" and not JS.t(p.isRef) and s > 0.5 then
			local lat = (p.vel.x * math.sin(p.facing) - p.vel.z * math.cos(p.facing)) / s
			local w = Game.smooth(0.45, 0.8, math.abs(lat)) * math.min(1, s / 1.5)
			if w > 0 then
				local u = math.sin(ph * 1.25)
				local open = 0.2 + 0.2 * u
				for _, l in JS.each(L) do
					local lead = l.s == math.sign(lat)
					l.hp.rotation.x = Game.lerp(l.hp.rotation.x, -0.42, w)
					l.hp.rotation.z = Game.lerp(l.hp.rotation.z, l.s * open, w)
					l.kn.rotation.x = Game.lerp(l.kn.rotation.x, 0.72 + 0.3 * math.max(0, (if lead then u else -u)), w)
					l.an.rotation.x = -(l.hp.rotation.x + l.kn.rotation.x)
				end
				P.hips.position.y = Game.lerp(P.hips.position.y, 0.87 + 0.025 * u, w)
				P.hips.rotation.y *= 1 - w
				P.torso.rotation.y *= 1 - w
				m.rotation.z = Game.lerp(m.rotation.z, -lat * 0.07, w)
				for _, a in JS.each(Ar) do
					a.sh.rotation.x = Game.lerp(a.sh.rotation.x, -0.7, w)
					a.sh.rotation.z = Game.lerp(a.sh.rotation.z, a.s * 0.5, w)
					a.el.rotation.x = Game.lerp(a.el.rotation.x, -0.95, w)
				end
			end
		end
		-- keeper holds the ball at his chest
		if JS.t(Game.inHands(p)) and Game.ball.owner == p and (p.kickAnim or NaN) <= 0 and not JS.t(p.gkP) and p.role == "GK" then
			handsToBall(p, P, Ar, 1, 0)
		end
		-- high five on the touchline (substitution)
		if (p.hi5 or NaN) > 0 then
			local h = p.hi5
			for _, a in JS.each(Ar) do
				if (a.s or NaN) < 0 then
					a.sh.rotation:set(-2.3 * h, 0, 0.12 * h)
					a.el.rotation.x = -0.12 * h
				end
			end
		end
		-- dribble touch: a short forward flick of the swinging foot
		if (p.touchAnim or NaN) > 0 and (p.kickAnim or NaN) <= 0 then
			local u = 1 - p.touchAnim / 0.22
			local w = math.sin(u * math.pi)
			local Lg = L[JS.key(JS.or_(p.touchFoot, 0))]
			Lg.hp.rotation.x = Game.lerp(Lg.hp.rotation.x, -0.55 - 0.25 * A, w)
			Lg.kn.rotation.x = Game.lerp(Lg.kn.rotation.x, 0.25, w)
			Lg.an.rotation.x = Game.lerp(Lg.an.rotation.x, 0.3, w)
			P.torso.rotation.y += (if JS.t(p.touchFoot) then -1 else 1) * 0.08 * w
		end
		-- stepover: the foot circles round the front of the ball while the body dips to that side
		for _, l in JS.each(L) do
			l.an.rotation.z = 0
		end
		if (p.stepAnim or NaN) > 0 and (p.kickAnim or NaN) <= 0 then
			local K, u, s, Lg, St, A, B, leg, crouch
			K = JS.or_(p.skK, "stepover")
			u = Game.clamp(1 - p.stepAnim / JS.or_(p.skDur, 0.7), 0, 1)
			s = (if (p.stepLeg or NaN) < 0 then -1 else 1)
			Lg = L[(if s < 0 then 0 else 1)]
			St = L[(if s < 0 then 1 else 0)]
			A = (if Ar[0].s == s then Ar[0] else Ar[1])
			B = (if A == Ar[0] then Ar[1] else Ar[0])
			-- Lg: the foot doing the trick (on side s); St: the standing leg. Hip x: - forward / + back; hip z: s*+ = outward for Lg; knee x: bend
			leg = function(l, hx, hz, kn, an, anz)
				l.hp.rotation.x = hx
				l.hp.rotation.z = hz
				l.kn.rotation.x = kn
				l.an.rotation.x = an
				l.an.rotation.z = JS.or_(anz, 0)
			end
			crouch = function(v)
				P.hips.position.y -= v
				St.kn.rotation.x = math.max(St.kn.rotation.x, v * 5)
				St.hp.rotation.x = math.min(St.hp.rotation.x, -v * 2.5)
			end
			if K == "elastico" then
				leg(Lg, Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, -0.1 }, 2), JS.arr({ [0] = 0.2, -0.38 }, 2), JS.arr({ [0] = 0.55, -0.42 }, 2), JS.arr({ [0] = 0.62, -0.5 }, 2), JS.arr({ [0] = 0.8, -0.45 }, 2), JS.arr({ [0] = 1, -0.1 }, 2) }, 6)), s * Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0.05 }, 2), JS.arr({ [0] = 0.2, 0.12 }, 2), JS.arr({ [0] = 0.55, 0.55 }, 2), JS.arr({ [0] = 0.62, 0.62 }, 2), JS.arr({ [0] = 0.8, -0.38 }, 2), JS.arr({ [0] = 1, -0.05 }, 2) }, 6)), Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0.2 }, 2), JS.arr({ [0] = 0.2, 0.5 }, 2), JS.arr({ [0] = 0.55, 0.38 }, 2), JS.arr({ [0] = 0.62, 0.72 }, 2), JS.arr({ [0] = 0.8, 0.42 }, 2), JS.arr({ [0] = 1, 0.2 }, 2) }, 6)), Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.2, -0.2 }, 2), JS.arr({ [0] = 0.8, -0.25 }, 2), JS.arr({ [0] = 1, 0 }, 2) }, 4)), s * Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.2, 0.35 }, 2), JS.arr({ [0] = 0.55, 0.4 }, 2), JS.arr({ [0] = 0.62, 0.1 }, 2), JS.arr({ [0] = 0.8, -0.35 }, 2), JS.arr({ [0] = 1, 0 }, 2) }, 6)))
				crouch(0.08)
				local lean = Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.55, 1 }, 2), JS.arr({ [0] = 0.62, 1 }, 2), JS.arr({ [0] = 0.8, -1.1 }, 2), JS.arr({ [0] = 1, -0.4 }, 2) }, 5))
				P.torso.rotation.z = -s * 0.24 * lean
				P.torso.rotation.y = s * 0.15 * lean
				P.torso.rotation.x = 0.14
				P.head.rotation.x = 0.32
				P.head.rotation.y = -s * 0.1 * lean
				A.sh.rotation:set(-0.15, 0, s * (0.55 + 0.35 * math.max(0, lean)))
				B.sh.rotation:set(-0.45, 0, -s * (0.65 + 0.3 * math.max(0, -lean)))
				A.el.rotation.x = -0.35
				B.el.rotation.x = -0.5
			elseif K == "ballroll" then
				leg(Lg, Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, -0.15 }, 2), JS.arr({ [0] = 0.2, -0.6 }, 2), JS.arr({ [0] = 0.45, -0.72 }, 2), JS.arr({ [0] = 0.6, -0.55 }, 2), JS.arr({ [0] = 1, -0.1 }, 2) }, 5)), s * 0.08, Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0.2 }, 2), JS.arr({ [0] = 0.2, 0.75 }, 2), JS.arr({ [0] = 0.45, 0.35 }, 2), JS.arr({ [0] = 0.6, 0.25 }, 2), JS.arr({ [0] = 1, 0.2 }, 2) }, 5)), Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.2, -0.55 }, 2), JS.arr({ [0] = 0.6, -0.45 }, 2), JS.arr({ [0] = 1, 0 }, 2) }, 4)))
				crouch(0.05)
				P.torso.rotation.x = 0.18
				P.head.rotation.x = 0.3
				for _, a in JS.each(Ar) do
					a.sh.rotation:set(-0.15 * a.s * s, 0, a.s * 0.45)
					a.el.rotation.x = -0.4
				end
			elseif K == "heel" then
				leg(Lg, Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, -0.2 }, 2), JS.arr({ [0] = 0.15, -0.45 }, 2), JS.arr({ [0] = 0.3, -0.05 }, 2), JS.arr({ [0] = 0.38, 0.4 }, 2), JS.arr({ [0] = 0.45, 0.3 }, 2), JS.arr({ [0] = 0.6, 0.05 }, 2), JS.arr({ [0] = 1, 0 }, 2) }, 7)), s * 0.05, Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0.25 }, 2), JS.arr({ [0] = 0.15, 0.55 }, 2), JS.arr({ [0] = 0.3, 0.35 }, 2), JS.arr({ [0] = 0.38, 1.35 }, 2), JS.arr({ [0] = 0.45, 1.1 }, 2), JS.arr({ [0] = 0.6, 0.35 }, 2), JS.arr({ [0] = 1, 0.2 }, 2) }, 7)), Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.15, -0.5 }, 2), JS.arr({ [0] = 0.3, -0.3 }, 2), JS.arr({ [0] = 0.4, 0.35 }, 2), JS.arr({ [0] = 1, 0 }, 2) }, 5)))
				leg(St, Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.45, -0.1 }, 2), JS.arr({ [0] = 0.55, 0.45 }, 2), JS.arr({ [0] = 0.62, 0.55 }, 2), JS.arr({ [0] = 0.72, 0.05 }, 2), JS.arr({ [0] = 1, 0 }, 2) }, 6)), -s * 0.05, Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0.2 }, 2), JS.arr({ [0] = 0.45, 0.3 }, 2), JS.arr({ [0] = 0.55, 1.3 }, 2), JS.arr({ [0] = 0.62, 1.45 }, 2), JS.arr({ [0] = 0.72, 0.35 }, 2), JS.arr({ [0] = 1, 0.2 }, 2) }, 6)), Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.55, 0.3 }, 2), JS.arr({ [0] = 0.72, 0 }, 2) }, 3)))
				P.hips.position.y += 0.05 * math.sin(Game.clamp((u - 0.45) / 0.3, 0, 1) * math.pi)
				P.torso.rotation.x = 0.2
				P.head.rotation.x = 0.4
				for _, a in JS.each(Ar) do
					a.sh.rotation:set(-0.2, 0, a.s * 0.5)
					a.el.rotation.x = -0.45
				end
			elseif K == "fake" then
				local wind = Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.42, 1 }, 2), JS.arr({ [0] = 0.5, 1 }, 2), JS.arr({ [0] = 0.58, -0.25 }, 2), JS.arr({ [0] = 0.62, -0.3 }, 2), JS.arr({ [0] = 0.8, 0 }, 2), JS.arr({ [0] = 1, 0 }, 2) }, 7))
				leg(Lg, (if (wind or NaN) > 0 then 0.95 * wind else -1.6 * -wind), s * Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.6, 0.05 }, 2), JS.arr({ [0] = 0.62, 0.3 }, 2), JS.arr({ [0] = 0.8, -0.32 }, 2), JS.arr({ [0] = 1, 0 }, 2) }, 5)), (if (wind or NaN) > 0 then 1.45 * wind else Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0.58, 0.25 }, 2), JS.arr({ [0] = 0.62, 0.3 }, 2), JS.arr({ [0] = 0.8, 0.4 }, 2), JS.arr({ [0] = 1, 0.2 }, 2) }, 4))), (if (wind or NaN) > 0 then 0.5 * wind else -0.15), s * Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.62, 0 }, 2), JS.arr({ [0] = 0.8, -0.3 }, 2), JS.arr({ [0] = 1, 0 }, 2) }, 4)))
				crouch(0.04 + 0.05 * math.max(0, wind))
				P.torso.rotation.x = -0.18 * math.max(0, wind) + 0.12 * math.max(0, -wind) * 3
				P.torso.rotation.y = s * 0.32 * math.max(0, wind) - s * 0.25 * Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.62, 0 }, 2), JS.arr({ [0] = 0.8, 1 }, 2), JS.arr({ [0] = 1, 0.3 }, 2) }, 4))
				P.head.rotation.x = 0.25
				A.sh.rotation:set(-0.25, 0, s * (0.35 + 0.5 * math.max(0, wind)))
				B.sh.rotation:set(-1.25 * math.max(0, wind) - 0.2, 0, -s * 0.45)
				A.el.rotation.x = -0.3
				B.el.rotation.x = -0.6
			elseif K == "roulette" then
				m.rotation.y += -s * math.pi * 2 * Game.smooth(0.08, 0.85, u)
				local first = u < 0.42
				local sw = Game.kf(u, JS.arr({ [0] = JS.arr({ [0] = 0, 0 }, 2), JS.arr({ [0] = 0.08, 1 }, 2), JS.arr({ [0] = 0.4, 1 }, 2), JS.arr({ [0] = 0.48, 0 }, 2), JS.arr({ [0] = 0.52, 0 }, 2), JS.arr({ [0] = 0.6, 1 }, 2), JS.arr({ [0] = 0.8, 1 }, 2), JS.arr({ [0] = 0.88, 0 }, 2), JS.arr({ [0] = 1, 0 }, 2) }, 9))
				local Ft = (if first then Lg else St)
				local Ot = (if first then St else Lg)
				leg(Ft, -0.4 * sw, (if first then s else -s) * 0.06, 0.15 + 0.5 * sw, -0.5 * sw)
				Ot.kn.rotation.x = math.max(Ot.kn.rotation.x, 0.32)
				Ot.hp.rotation.x = math.min(Ot.hp.rotation.x, -0.12)
				P.hips.position.y -= 0.07
				P.torso.rotation.x = 0.16
				P.head.rotation.x = 0.35
				for _, a in JS.each(Ar) do
					a.sh.rotation:set(-0.25, 0, a.s * (0.75 + 0.25 * math.sin(u * math.pi)))
					a.el.rotation.x = -0.35
				end
			else
				-- stepover: the foot circles over the ball from inside to outside
				local w = math.sin(u * math.pi)
				leg(Lg, -0.55 * w, s * (0.85 * u - 0.25) * w, 0.25 + 0.6 * w, 0.2)
				St.kn.rotation.x = math.max(St.kn.rotation.x, 0.35 * w)
				P.hips.position.y -= 0.07 * w
				P.torso.rotation.z = -s * 0.3 * w
				P.torso.rotation.y += s * 0.22 * w
				P.head.rotation.x = 0.25
				for _, a in JS.each(Ar) do
					a.sh.rotation.z = a.s * (0.35 + 0.4 * w)
				end
			end
		end
		-- kick / tackle: wind-up, strike, follow-through with the plant foot flat
		if (p.kickAnim or NaN) > 0 then
			local u = 1 - p.kickAnim / 0.28
			local K = L[1]
			local o = L[0]
			local back = u < 0.35
			local w = (if back then u / 0.35 else (u - 0.35) / 0.65)
			K.hp.rotation.x = (if back then 0.65 * w else 0.65 - 1.95 * math.sin(w * math.pi / 2))
			K.kn.rotation.x = (if back then 1.4 * w else 1.4 * (1 - w) + 0.08)
			K.an.rotation.x = 0.45
			o.hp.rotation.x = -0.15
			o.kn.rotation.x = 0.4
			o.an.rotation.x = -0.25
			P.hips.position.y -= 0.05
			m.rotation.z = 0.12
			P.torso.rotation.x = (if back then 0.12 else 0.12 - 0.3 * w)
			P.torso.rotation.y = (if back then -0.25 else -0.25 + 0.45 * w)
			for _, a in JS.each(Ar) do
				a.sh.rotation.z = a.s * 0.75
				a.sh.rotation.x = (if (a.s or NaN) > 0 then -0.6 else 0.5)
				a.el.rotation.x = -0.45
			end
		end
		-- stumble after a tackle
		if (p.stun or NaN) > 0 then
			P.torso.rotation.z = math.sin(t * 14) * 0.1
			P.torso.rotation.x += 0.2
			for _, a in JS.each(Ar) do
				a.sh.rotation.z = a.s * (0.9 + math.sin(t * 12 + a.s) * 0.3)
				a.sh.rotation.x = -0.6
			end
		end
		-- slide tackle: hips drop and lean back, lead leg out straight along the ground, the other tucked under
		if (p.slide or NaN) > 0 then
			local w = math.min(1, (Game.SL - p.slide) / 0.1, p.slide / 0.14)
			local lead = L[1]
			local tuck = L[0]
			P.hips.position.y = Game.lerp(P.hips.position.y, 0.3, w)
			P.hips.rotation.x = Game.lerp(P.hips.rotation.x, -0.95, w)
			P.hips.rotation.y *= 1 - w
			P.hips.rotation.z *= 1 - w
			lead.hp.rotation.x = Game.lerp(lead.hp.rotation.x, -0.55, w)
			lead.hp.rotation.z *= 1 - w
			lead.kn.rotation.x = Game.lerp(lead.kn.rotation.x, 0.05, w)
			lead.an.rotation.x = Game.lerp(lead.an.rotation.x, 0.2, w)
			tuck.hp.rotation.x = Game.lerp(tuck.hp.rotation.x, 0.25, w)
			tuck.kn.rotation.x = Game.lerp(tuck.kn.rotation.x, 1.6, w)
			tuck.an.rotation.x = Game.lerp(tuck.an.rotation.x, 0.3, w)
			P.torso.rotation.x = Game.lerp(P.torso.rotation.x, 0.35, w)
			P.torso.rotation.y *= 1 - w
			P.torso.rotation.z *= 1 - w
			P.head.rotation.x = Game.lerp(P.head.rotation.x, 0.55, w)
			for _, a in JS.each(Ar) do
				a.sh.rotation.x = Game.lerp(a.sh.rotation.x, (if (a.s or NaN) < 0 then 0.9 else -0.3), w)
				a.sh.rotation.z = Game.lerp(a.sh.rotation.z, a.s * 0.6, w)
				a.el.rotation.x = Game.lerp(a.el.rotation.x, -0.2, w)
			end
			m.rotation.z *= 1 - w
		end
		-- goal reactions
		m.position.y = 0
		local brDance = (if JS.t(celeb) and not JS.t(p.isRef) and p.role ~= "GK" and p.team == scorer and Game.teams[JS.key(p.team)].abbr == "BRA" and not JS.t(p.celeb) then JS.hypot(p.vel.x, p.vel.z) < 1.5 else (if JS.t(celeb) and not JS.t(p.isRef) and p.role ~= "GK" and p.team == scorer and Game.teams[JS.key(p.team)].abbr == "BRA" then not JS.t(p.celeb) else (if JS.t(celeb) and not JS.t(p.isRef) and p.role ~= "GK" and p.team == scorer then Game.teams[JS.key(p.team)].abbr == "BRA" else (if JS.t(celeb) and not JS.t(p.isRef) and p.role ~= "GK" then p.team == scorer else (if JS.t(celeb) and not JS.t(p.isRef) then p.role ~= "GK" else (if JS.t(celeb) then not JS.t(p.isRef) else celeb))))))
		if JS.t(brDance) then
			local b = math.sin(t * 9 + p.num)
			local up = math.abs(b)
			-- samba: hips sway side to side, knees pump in turn, arms roll up and down out of time with each other
			m.position.y = 0
			m.rotation.z = 0
			P.hips.position:set(0.06 * b, 0.95 - 0.04 * up, 0)
			P.hips.rotation:set(0, 0.25 * b, 0.15 * b)
			L[0].hp.rotation:set(-0.12, 0, 0)
			L[1].hp.rotation:set(-0.12, 0, 0)
			L[0].kn.rotation.x = 0.3 + 0.35 * math.max(0, b)
			L[1].kn.rotation.x = 0.3 + 0.35 * math.max(0, -b)
			for _, l in JS.each(L) do
				l.an.rotation.x = -(l.hp.rotation.x + l.kn.rotation.x) * 0.6
			end
			for _, a in JS.each(Ar) do
				a.sh.rotation:set(-1.25 + 0.9 * math.sin(t * 9 + (if (a.s or NaN) > 0 then math.pi else 0)), 0, a.s * 0.6)
				a.el.rotation.x = -1.05
			end
			P.torso.rotation:set(-0.05, -0.2 * b, -0.12 * b)
			P.head.rotation:set(-0.1, 0.2 * b, 0.1 * b)
		elseif JS.t(celeb) and not JS.t(p.celeb) and not JS.t(p.isRef) and p.role == "GK" and p.team == scorer then
			local j = math.abs(math.sin(t * 5.2))
			local land = 1 - j
			-- his team scored: faces up the pitch and jumps on the spot punching the air
			m.rotation.y = math.pi / 2 - (if (p.T.dir or NaN) > 0 then 0 else math.pi)
			m.rotation.z = 0
			m.position.y = 0.42 * j
			P.hips.rotation:set(0, 0, 0)
			for _, l in JS.each(L) do
				l.hp.rotation:set(-0.25 * land, 0, l.s * 0.08)
				l.kn.rotation.x = 0.15 + 0.75 * land
				l.an.rotation.x = 0.25 * land
			end
			for _, a in JS.each(Ar) do
				local ph = math.sin(t * 10.4 + (if (a.s or NaN) > 0 then 0 else math.pi))
				a.sh.rotation:set(-2.55 + 0.45 * ph, 0, a.s * 0.22)
				a.el.rotation.x = -0.55 - 0.35 * math.max(0, ph)
			end
			P.torso.rotation:set(-0.1, 0, 0)
			P.head.rotation:set(-0.35, 0, 0)
		elseif JS.t(celeb) and JS.t(p.celeb) and JS.t(p.celeb.gk) then
			local ct = p.celeb.t
			if (ct or NaN) < 1.7 then
				local w = Game.clamp(ct / 0.25, 0, 1)
				m.rotation.z = math.sin(ct * 3.2 + 1.2) * 0.25 * w
				-- aeroplane: arms straight out, banking into the turns
				for _, a in JS.each(Ar) do
					a.sh.rotation:set(Game.lerp(a.sh.rotation.x, 0, w), 0, Game.lerp(a.sh.rotation.z, a.s * 1.5, w))
					a.el.rotation.x = Game.lerp(a.el.rotation.x, -0.05, w)
				end
			else
				local w = Game.clamp((ct - 1.7) / 0.25, 0, 1)
				local pump = math.sin((ct - 1.7) * 9) * 0.18
				m.rotation.z = 0
				m.position.y = 0
				P.hips.position.y = Game.lerp(P.hips.position.y, 0.52, w)
				P.hips.rotation:set(-0.2 * w, 0, 0)
				for _, l in JS.each(L) do
					l.hp.rotation:set(Game.lerp(l.hp.rotation.x, 0.3, w), 0, l.s * 0.14 * w)
					l.kn.rotation.x = Game.lerp(l.kn.rotation.x, 1.95, w)
					l.an.rotation.x = Game.lerp(l.an.rotation.x, 0.45, w)
				end
				P.torso.rotation:set(-0.3 * w, 0, 0)
				P.head.rotation:set(-0.55 * w, 0, 0)
				for _, a in JS.each(Ar) do
					a.sh.rotation:set(Game.lerp(a.sh.rotation.x, -2.85 + pump * a.s, w), 0, Game.lerp(a.sh.rotation.z, a.s * 0.25, w))
					a.el.rotation.x = Game.lerp(a.el.rotation.x, -0.3, w)
				end
			end
		elseif JS.t(celeb) and JS.t(p.celeb) and JS.t(Game.isSiu(p.celeb)) then
			local ct = p.celeb.t
			-- run, leap with a half turn, then land feet apart with both arms thrust down and out
			if (ct or NaN) > 1.1 then
				m.rotation.z = 0
				if (ct or NaN) < 1.55 then
					local u = (ct - 1.1) / 0.45
					local j = math.sin(u * math.pi)
					m.position.y = 0.75 * j
					for _, a in JS.each(Ar) do
						a.sh.rotation:set(-2.7, 0, a.s * 0.35)
						a.el.rotation.x = -0.2
					end
					for _, l in JS.each(L) do
						l.kn.rotation.x = 0.5 * j
						l.hp.rotation.x = -0.3 * j
					end
				else
					local w = Game.clamp((ct - 1.55) / 0.12, 0, 1)
					m.position.y = 0
					P.hips.position.y = Game.lerp(P.hips.position.y, 0.86, w)
					P.hips.rotation:set(0, 0, 0)
					for _, l in JS.each(L) do
						l.hp.rotation:set(Game.lerp(l.hp.rotation.x, -0.15, w), 0, l.s * 0.38 * w)
						l.kn.rotation.x = Game.lerp(l.kn.rotation.x, 0.4, w)
						l.an.rotation.x = Game.lerp(l.an.rotation.x, -0.25, w)
					end
					P.torso.rotation:set(-0.12 * w, 0, 0)
					P.head.rotation:set(-0.25 * w, 0, 0)
					for _, a in JS.each(Ar) do
						a.sh.rotation:set(0.35 * w, 0, a.s * 0.85 * w)
						a.el.rotation.x = -0.1
					end
				end
			end
		elseif JS.t(celeb) and JS.t(p.celeb) then
			Game.celebPose(p)
		elseif not JS.t(p.isRef) and not (JS.t(celeb) and p.team == scorer and Game.teams[JS.key(p.team)].abbr == "BRA" and p.role ~= "GK") and (JS.t(celeb) and p.role ~= "GK" or JS.t(celeb) and p.team ~= scorer) then
			if p.team == scorer then
				local j = math.max(0, math.sin(t * 7 + p.num))
				m.position.y = j * 0.28
				for _, l in JS.each(L) do
					l.kn.rotation.x += 0.5 * (1 - j)
					l.hp.rotation.x -= 0.25 * (1 - j)
				end
				for _, a in JS.each(Ar) do
					a.sh.rotation.x = -2.75 + math.sin(t * 9 + p.num + a.s) * 0.15
					a.sh.rotation.z = a.s * 0.35
					a.el.rotation.x = -0.15
				end
				P.head.rotation.x = -0.35
			else
				P.torso.rotation.x = 0.38
				P.head.rotation.x = 0.55
				for _, a in JS.each(Ar) do
					a.sh.rotation:set(0.1, 0, a.s * 0.06)
					a.el.rotation.x = -0.12
				end
			end
		end
		-- header: jump and nod it on
		if (p.header or NaN) > 0 then
			local u = 1 - p.header / 0.45
			local j = math.sin(u * math.pi)
			m.position.y = 0.38 * j
			for _, a in JS.each(Ar) do
				a.sh.rotation:set(-0.9, 0, a.s * 0.5)
				a.el.rotation.x = -0.6
			end
			P.torso.rotation.x = 0.25 * j
			P.head.rotation.x = -0.35 + 0.7 * u
			for _, l in JS.each(L) do
				l.kn.rotation.x = 0.6 * j + 0.2
			end
		end
		-- throw-in: both hands on the ball, his back arches as it goes behind his head and he bends into the throw
		if (p.thr or NaN) > 0 then
			local f = (Game.ball.pos.x - p.pos.x) * math.cos(p.facing) + (Game.ball.pos.z - p.pos.z) * math.sin(p.facing)
			local up = Game.smooth(1.3, 1.9, Game.ball.pos.y)
			P.torso.rotation:set(p.thr * (if (p.thr or NaN) < 1 then 0.3 else Game.clamp((f - 0.12) * 1.3, -0.28, 0.24) * up), 0, 0)
			P.head.rotation.x = -0.05
			handsToBall(p, P, Ar, p.thr, 0, true)
		end
		if JS.t(p.gkP) then
			savePose(p, m, P, L, Ar)
		end
		-- goalkeeper dive at penalties and free kicks; in open play he gets up again
		if JS.t(p.dive) then
			local k = Game.clamp(p.dive.t / 0.3, 0, 1) * (if Game.state.mode == "play" then 1 - Game.smooth(0.75, 1.25, p.dive.t) else 1)
			local s = p.dive.s
			for _, a in JS.each(Ar) do
				a.sh.rotation:set(-2.7, 0, a.s * 0.25)
				a.el.rotation.x = -0.1
			end
			for _, l in JS.each(L) do
				l.hp.rotation:set(-0.15, 0, l.s * 0.15 * k)
				l.kn.rotation.x = 0.15
				l.an.rotation.x = 0
			end
			P.torso.rotation:set(0, 0, 0)
			P.head.rotation:set(0, 0, 0)
			if JS.t(s) then
				m.rotation.z = -s * 1.3 * k
				m.position.y = 0.32 * math.sin(math.min(1, p.dive.t / 0.45) * math.pi * 0.9)
			else
				m.rotation.z = 0
				m.position.y = 0.45 * math.sin(math.min(1, p.dive.t / 0.5) * math.pi)
			end
		end
		if (p.trickT or NaN) > 0 then
			trickPose(p, m, P, L, Ar)
		end
		-- trophy celebration
		if (p.lift or NaN) > 0 or Game.state.mode == "trophy" and p == (if JS.t(Game.troph) then Game.troph.cap else Game.troph) then
			local e = JS.or_(p.lift, 0)
			for _, a in JS.each(Ar) do
				a.sh.rotation:set(-0.9 - 2.2 * e, 0, -a.s * (0.32 - 0.22 * e))
				a.el.rotation.x = -1.1 * (1 - e) - 0.15 * e
			end
			P.head.rotation.x = -0.25 * e
		end
		if (p.cheer or NaN) > 0 then
			local e = p.cheer
			local w = math.sin(JS.or_(p.cheerT, 0) * 7 + JS.or_(p.cheerPh, 0))
			local j = math.max(0, w)
			m.position.y = 0.28 * j * e
			for _, a in JS.each(Ar) do
				a.sh.rotation:set(-2.9 * e + 0.25 * w * e, 0, -a.s * 0.35 * e)
				a.el.rotation.x = -0.2 * e
			end
			for _, l in JS.each(L) do
				l.kn.rotation.x = 0.35 * (1 - j) * e
				l.hp.rotation.x = -0.15 * (1 - j) * e
				l.an.rotation.x = 0.2 * (1 - j) * e
			end
		end
		-- a dive: throws himself forward, lies there, then gets up
		if (p.fallT or NaN) > 0 then
			p.fallT -= dt
			local u = Game.clamp(1 - p.fallT / 1.6, 0, 1)
			local k = (if u < 0.22 then u / 0.22 else (if u > 0.78 then 1 - (u - 0.78) / 0.22 else 1))
			local e = k * k * (3 - 2 * k)
			m.rotation.x = 1.42 * e
			m.position.y = 0.13 * e
			P.hips.rotation.x *= 1 - e
			P.torso.rotation.x *= 1 - e
			for _, a in JS.each(Ar) do
				a.sh.rotation:set(-2.7 * e, 0, -a.s * 0.35 * e)
				a.el.rotation.x = -0.25 * e
			end
			for _, l in JS.each(L) do
				l.hp.rotation.x = -0.12 * e + l.hp.rotation.x * (1 - e)
				l.kn.rotation.x = 0.55 * e + l.kn.rotation.x * (1 - e)
				l.an.rotation.x = 0.5 * e
			end
			if u < 0.3 then
				P.head.rotation.x = -0.5 * e
			end
		end
	end
	
	-- A save in open play (match/keeper.js): his body tips over beside his hips, his hands go to the ball.
	-- gkP = [tilt, feet height, kneel, how much the arms follow the ball]
	-- elbow to palm
	savePose = function(p, m, P, L, Ar)
		local _t1 = p.gkP
		local th = _t1[0]
		local y = _t1[1]
		local kn = _t1[2]
		local ar = _t1[3]
		local side = Game.sideOf(p.facing)
		local s = JS.or_(math.sign(th), 1)
		local w = math.min(1, math.abs(th) / 0.9)
		local off = 0.93 * math.sin(th)
		m.position:set(p.pos.x - side.x * off, y, p.pos.z - side.z * off)
		m.rotation.z = -th
		P.hips.rotation:set(0, 0, 0)
		P.hips.position.x *= 1 - w
		P.hips.position.y = Game.lerp(Game.lerp(P.hips.position.y, 0.95, w), 0.5, kn)
		P.torso.rotation:set(Game.lerp(0.12, 0.05, w) + 0.45 * kn, 0, -s * 0.12 * w * (1 - kn))
		-- the leg underneath stays long, the one on top bends at the knee
		for _, l in JS.each(L) do
			local under = l.s == s
			local push = math.max(w, (if (y or NaN) > 0.05 then math.min(1, y * 3) else 0))
			l.hp.rotation:set(Game.lerp(l.hp.rotation.x, (if under then 0.08 else -0.55), push), 0, l.s * Game.lerp(0.1, (if under then 0.04 else 0.22), w))
			l.kn.rotation.x = Game.lerp(l.kn.rotation.x, (if under then 0.2 else 0.95), push)
			l.an.rotation.x = Game.lerp(l.an.rotation.x, 0.45, push)
			if (kn or NaN) > 0 then
				local front = (l.s or NaN) < 0
				l.hp.rotation.x = Game.lerp(l.hp.rotation.x, (if front then -1.4 else 0.12), kn)
				l.kn.rotation.x = Game.lerp(l.kn.rotation.x, (if front then 1.45 else 1.75), kn)
				l.an.rotation.x = Game.lerp(l.an.rotation.x, (if front then -0.05 else 0.6), kn)
			end
		end
		P.head.rotation.x = -0.1
		P.head.rotation.z = s * 0.35 * w
		handsToBall(p, P, Ar, ar, w)
	end
	
	-- bends both arms so the palms are on the sides of the ball. ar: how much, w: how far he's stretched out in a dive
	handsToBall = function(p, P, Ar, ar, w, hold)
		P.torso.updateWorldMatrix(true, false)
		tgt:copy(Game.ball.pos)
		P.torso.worldToLocal(tgt)
		local held = (if JS.t(hold) then hold else Game.ball.owner == p)
		for _, a in JS.each(Ar) do
			-- stretched out along the dive until the ball is near, then hands to the ball
			if (w or NaN) > 0 then
				a.sh.rotation:set(Game.lerp(a.sh.rotation.x, -2.85, w * math.min(1, ar + 0.25)), 0, Game.lerp(a.sh.rotation.z, a.s * 0.16, w))
				a.el.rotation.x = Game.lerp(a.el.rotation.x, -0.2, w)
			end
			dirV:copy(tgt):sub(a.sh.position)
			dirV.x += a.s * (Game.BR + 0.015)
			if not JS.t(held) then
				dirV.z -= 0.1
			end
			local d = dirV:length()
			local k = ar * (if JS.t(held) then 1 else 1 - Game.smooth(1.1, 2.6, d))
			if k <= 0 or (d or NaN) < 0.01 then
				continue
			end
			local r = Game.clamp(d - 0.02, 0.2, UPPER + HAND - 0.01)
			local bend = math.acos(Game.clamp((r * r - UPPER * UPPER - HAND * HAND) / (2 * UPPER * HAND), -1, 1))
			handV:set(0, -(UPPER + HAND * math.cos(bend)), HAND * math.sin(bend)):normalize()
			armQ:setFromUnitVectors(handV, dirV:normalize())
			a.sh.quaternion:slerp(armQ, k)
			a.el.rotation.x = Game.lerp(a.el.rotation.x, -bend, k)
		end
	end
	
	-- rainbow flick: the heel rolls the ball up the back of the leg and over the head; bicycle: leap, fall back, legs scissor over the head
	trickPose = function(p, m, P, L, Ar)
		local t = p.trickT
		if (t or NaN) < 0.34 then
			local w = math.sin(t / 0.34 * math.pi)
			local K = L[1]
			local o = L[0]
			K.hp.rotation:set(0.85 * w, 0, 0)
			K.kn.rotation.x = 2.1 * w
			K.an.rotation.x = 0.5 * w
			o.kn.rotation.x = math.max(o.kn.rotation.x, 0.3 * w)
			m.position.y += 0.14 * w
			P.torso.rotation.x = 0.3 * w
			for _, a in JS.each(Ar) do
				a.sh.rotation.z = a.s * 0.7 * w
				a.sh.rotation.x = -0.2 * w
			end
		end
		if p.trickB == 2 then
			-- hand: leap with the right arm stretched up, then punch it forward
			if (t or NaN) < 0.55 then
				return
			end
			local j = math.sin(Game.clamp((t - 0.6) / 0.55, 0, 1) * math.pi)
			local up = Game.smooth(0.55, 0.75, t) * (1 - Game.smooth(1.15, 1.4, t))
			local hit = Game.smooth(0.88, 1, t)
			m.position.y += 0.55 * j
			for _, l in JS.each(L) do
				l.kn.rotation.x = math.max(l.kn.rotation.x, 0.7 * j)
				l.hp.rotation.x = Game.lerp(l.hp.rotation.x, -0.35 * j, j)
			end
			local A = Ar[0]
			local B = Ar[1]
			A.sh.rotation:set(Game.lerp(A.sh.rotation.x, -2.95 + 0.75 * hit, up), 0, Game.lerp(A.sh.rotation.z, A.s * 0.12, up))
			A.el.rotation.x = Game.lerp(A.el.rotation.x, -0.1, up)
			B.sh.rotation:set(-0.4 * up, 0, B.s * 0.5 * up)
			B.el.rotation.x = -0.6 * up
			P.torso.rotation.x = -0.12 * up + 0.15 * hit * up
			P.head.rotation.x = -0.4 * up
			return
		end
		if p.trickB ~= 1 or (t or NaN) < 0.78 then
			return
		end
		local th
		local H
		if (t or NaN) < 1.05 then
			local u = Game.smooth(0.78, 1.05, t)
			th = -2.5 * u
			H = 1 + 0.95 * math.sin(u * math.pi * 0.85)
		elseif (t or NaN) < 1.3 then
			local u = Game.smooth(1.05, 1.3, t)
			th = Game.lerp(-2.5, -1.57, u)
			H = Game.lerp(1 + 0.95 * math.sin(math.pi * 0.85), 0.32, u)
		elseif (t or NaN) < 1.65 then
			th = -1.57
			H = 0.32
		else
			local u = Game.smooth(1.65, 2.1, t)
			th = Game.lerp(-1.57, 0, u)
			H = Game.lerp(0.32, 1, u)
		end
		local fx = math.cos(p.facing)
		local fz = math.sin(p.facing)
		local sn = math.sin(th)
		local cs = math.cos(th)
		m.rotation.x = th
		m.rotation.z = 0
		m.position:set(p.pos.x - fx * sn, H - cs, p.pos.z - fz * sn)
		local kickT = Game.smooth(0.82, 1, t) * (1 - Game.smooth(1.15, 1.4, t))
		local K = L[1]
		local o = L[0]
		K.hp.rotation:set(Game.lerp(0.35, -2.1, kickT), 0, 0)
		K.kn.rotation.x = Game.lerp(0.9, 0.1, kickT)
		K.an.rotation.x = 0.3
		o.hp.rotation:set(Game.lerp(-1.3, 0.2, kickT), 0, 0)
		o.kn.rotation.x = Game.lerp(0.25, 1.1, kickT)
		o.an.rotation.x = 0.2
		P.hips.rotation:set(0, 0, 0)
		P.torso.rotation:set(-0.15, 0, 0)
		P.head.rotation:set(0.35, 0, 0)
		for _, a in JS.each(Ar) do
			a.sh.rotation:set(-0.3, 0, a.s * (if (t or NaN) < 1.3 then 1.35 else 0.9))
			a.el.rotation.x = -0.25
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		HAND = 0.35
		UPPER = 0.29
		tgt = Game.THREE.Vector3.new()
		dirV = Game.THREE.Vector3.new()
		handV = Game.THREE.Vector3.new()
		armQ = Game.THREE.Quaternion.new()
		Game.camPos = Game.THREE.Vector3.new(0, 30, 46)
		Game.camLook = Game.THREE.Vector3.new()
	end
end
