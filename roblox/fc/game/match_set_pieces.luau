-- Made from src/match/set-pieces.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local spKey, faceTo, HEADERMEN, isHeaderman, headermanOf, cornerSetup, throwSetup, spBuildPath, spPickMate, autoSP, aiSP, spSubmit
	local THROW_Y, THROW_X, THROW_T, throwHold, spEnd, spArrive
	-- ----- Set pieces: throw-ins, corners, goal kicks, long free kicks -----
	-- The camera zooms in behind the ball; the taker taps a teammate or draws the pass. Crosses into the box can be headed.
	faceTo = function(p, x, z) p.facing = math.atan2(z - p.pos.z, x - p.pos.x) end
	
	Game.startSP = function(tm, x, z, kind)
		Game.state.lastOn = nil
		Game.state.passOff = Game.state.lastOn
		Game.state.missOff = Game.state.passOff
		Game.state.offs = Game.state.missOff
		Game.clearTricks()
		local T = Game.teams[JS.key(tm)]
		local Dt = Game.teams[1 - tm]
		local dir = T.dir
		local gx = dir * Game.FL
		Game.state.mode = "sp"
		Game.state.assistFor = nil
		Game.state.passFrom = nil
		Game.state.charge = -1
		Game.S_("#power").hidden = true
		for _, p in JS.each(Game.all) do
			p.vel:set(0, 0, 0)
			p.dive = nil
			-- a keeper still down from the last shot gets up for this
			p.slide = 0
			p.kickAnim = 0
			p.stepAnim = 0
			p.touchAnim = 0
			p.celeb = nil
			p.rush = 0
			p.header = 0
			p.thr = 0
		end
		Game.ball.owner = nil
		Game.ball.vel:set(0, 0, 0)
		local sp = {
			kind = kind,
			tm = tm,
			ph = "setup",
			t = 0,
			n = (function()
				Game.state.spN = JS.or_(Game.state.spN, 0) + 1
				return Game.state.spN
			end)(),
			shot = nil,
			pending = false,
		}
		if kind == "Goal kick" then
			Game.placeFormation()
		end
		local O = Game.THREE.Vector3.new(x, Game.BR, z)
		local L
		if kind == "Corner" then
			L = Game.THREE.Vector3.new(gx - dir * 9 - x, 0, -z)
		elseif kind == "Goal kick" then
			L = Game.THREE.Vector3.new(-x, 0, 0)
		elseif kind == "Throw-in" then
			L = Game.THREE.Vector3.new(dir * 0.6, 0, -math.sign(JS.or_(z, 1)))
		else
			L = Game.THREE.Vector3.new(gx - x, 0, -z * 0.5)
		end
		L:normalize()
		sp.L = L
		local taker = (if kind == "Goal kick" then T.players[0] else Game.nearestTo(tm, { x = x, z = z }, true))
		if kind == "Corner" and JS.t(isHeaderman(taker)) then
			local alt = T.players:filter(function(p) return p ~= taker and not JS.t(p.off) and p.role ~= "GK" end):sort(function(a, b) return Game.dxz(a.pos, { x = x, z = z }) - Game.dxz(b.pos, { x = x, z = z }) end)[0]
			if JS.t(alt) then
				taker = alt
			end
		end
		-- he's needed in the box
		sp.tk = JS.m.indexOf(Game.all, taker)
		taker.stun = 0
		if kind == "Throw-in" then
			local sg = math.sign(JS.or_(z, 1))
			O:set(x, THROW_Y, sg * (Game.FW + 0.3))
			taker.pos:set(O.x - L.x * THROW_X, 0, O.z - L.z * THROW_X)
		else
			taker.pos:set(O.x - L.x * 1.6, 0, O.z - L.z * 1.6)
		end
		taker.facing = math.atan2(L.z, L.x)
		sp.O = O
		Game.ball.pos:copy(O)
		if kind == "Throw-in" then
			throwHold(sp, 0)
		end
		if kind == "Corner" then
			cornerSetup(tm, taker, O)
			Game.commEv("corner", { t = tm })
			Game.state.corners = (if JS.t(Game.state.corners) then Game.state.corners else JS.arr({ [0] = 0, 0 }, 2))
			Game.state.corners[JS.key(tm)] += 1
		elseif kind == "Throw-in" then
			throwSetup(tm, taker, O)
		end
		for _, p in JS.each(Dt.players) do
			if JS.t(p.off) or p.role == "GK" then
				continue
			end
			local r = (if kind == "Throw-in" then 2.5 else Game.R10 + 0.2)
			local d = Game.dxz(p.pos, O)
			if d < (r or NaN) then
				if d > 0.01 then
					p.pos.x = O.x + (p.pos.x - O.x) * r / d
					p.pos.z = O.z + (p.pos.z - O.z) * r / d
				else
					p.pos.x += r
				end
			end
			p.pos.x = Game.clamp(p.pos.x, -Game.FL - 2, Game.FL + 2)
			p.pos.z = Game.clamp(p.pos.z, -Game.FW + 0.5, Game.FW - 0.5)
		end
		if JS.t(Game.human[JS.key(tm)]) then
			Game.setCtrl(taker)
		end
		sp.mv = { kind = kind, tm = tm, tk = taker, O = O, fixed = JS.Set.new() }
		Game.state.sp = sp
		Game.spShowUI(true)
		Game.banner("", JS.s(kind) .. " · " .. JS.s(T.name), "", 1.2)
		Game.sfx.whistle(1)
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	-- These players score every header they win from a corner (team: shirt number)
	cornerSetup = function(tm, taker, O)
		local T = Game.teams[JS.key(tm)]
		local Dt = Game.teams[1 - tm]
		local dir = T.dir
		local gx = dir * Game.FL
		local hm = headermanOf(T)
		local spots = JS.arr({ [0] = JS.arr({ [0] = 7.5, 0 }, 2), JS.arr({ [0] = 6, -2.5 }, 2), JS.arr({ [0] = 8, 2.5 }, 2), JS.arr({ [0] = 7, 5.5 }, 2), JS.arr({ [0] = 13, -5.5 }, 2) }, 5)
		local atk = T.players:filter(function(p) return p ~= taker and not JS.t(p.off) and p.role ~= "GK" and p ~= hm end):sort(function(a, b) return b.f.a - a.f.a end)
		atk = JS.m.slice((if JS.t(hm) and hm ~= taker then JS.m.concat(JS.arr({ [0] = hm }, 1), atk) else atk), 0, 5)
		atk:forEach(function(p, i)
			local _t1 = spots[JS.key(i)]
			local a = _t1[0]
			local zz = _t1[1]
			p.pos:set(gx - dir * (a + Game.rand(-0.5, 0.5)), 0, zz + Game.rand(-0.6, 0.6))
			faceTo(p, O.x, O.z)
		end)
		local defs = Dt.players:filter(function(p) return not JS.t(p.off) and p.role ~= "GK" end):sort(function(a, b) return a.f.a - b.f.a end)
		JS.m.slice(defs, 0, JS.len(atk)):forEach(function(p, i)
			local a = atk[JS.key(i)]
			p.pos:set(a.pos.x + dir * 0.9, 0, a.pos.z + Game.rand(-0.5, 0.5))
			faceTo(p, O.x, O.z)
		end)
		JS.m.slice(defs, JS.len(atk), JS.len(atk) + 2):forEach(function(p, i)
			p.pos:set(gx - dir * 1.5, 0, (if JS.t(i) then 3.5 else -3.5))
			faceTo(p, O.x, O.z)
		end)
		local gk = Dt.players[0]
		gk.pos:set(gx - dir * 0.6, 0, 0)
		faceTo(gk, O.x, O.z)
	end
	
	throwSetup = function(tm, taker, O)
		local dir = Game.teams[JS.key(tm)].dir
		local sg = math.sign(JS.or_(O.z, 1))
		local offs = JS.arr({ [0] = JS.arr({ [0] = 7, -6 }, 2), JS.arr({ [0] = 10, 4 }, 2), JS.arr({ [0] = 16, -1 }, 2) }, 3)
		JS.m.slice(Game.teams[JS.key(tm)].players:filter(function(p) return p ~= taker and not JS.t(p.off) and p.role ~= "GK" end):sort(function(a, b) return Game.dxz(a.pos, O) - Game.dxz(b.pos, O) end), 0, 3):forEach(function(p, i)
			local _t2 = offs[JS.key(i)]
			local a = _t2[0]
			local b = _t2[1]
			p.pos:set(Game.clamp(O.x + dir * b, -Game.FL + 2, Game.FL - 2), 0, sg * Game.FW - sg * a)
			faceTo(p, O.x, O.z)
		end)
	end
	
	-- Build the ball's flight from a ground line: thrown from head height, driven low for short passes, lofted for long ones, and arriving at head height for crosses into the box
	spBuildPath = function(sp, g, vHint)
		local thr = sp.kind == "Throw-in"
		local O0 = Game.THREE.Vector3.new(sp.O.x, 0, sp.O.z)
		g = g:map(function(q) return Game.THREE.Vector3.new(q.x, 0, q.z) end)
		JS.put(g, 0, O0)
		local cum = JS.arr({ [0] = 0 }, 1)
		for i = 1, JS.len(g) - 1 do
			cum:push(cum[i - 1] + g[i]:distanceTo(g[i - 1]))
		end
		local d = JS.or_(cum[JS.len(cum) - 1], 1)
		if thr and (d or NaN) > 22 then
			local s = 22 / d
			g = g:map(function(q) return O0:clone():lerp(q, s) end)
			cum = cum:map(function(c) return c * s end)
			d = 22
		end
		local gxA = Game.teams[JS.key(sp.tm)].dir * Game.FL
		local end_ = g[JS.len(g) - 1]
		local header = not thr and math.abs(end_.x - gxA) < 18 and math.abs(end_.z) < 20 and (sp.kind == "Corner" or (d or NaN) > 14)
		local y0 = (if thr then THROW_Y else Game.BR)
		local y1 = (if header then 1.9 else Game.BR)
		local h = (if thr then 0.5 + d * 0.03 else (if header then Game.clamp(d * 0.1, 1.8, 4.5) else (if (d or NaN) > 18 then Game.clamp(d * 0.11, 1.5, 6) else 0.1 + d * 0.015)))
		local pts = JS.arr({}, 0)
		local j = 1
		for k = 0, 23 do
			local u = k / 23
			local at = u * d
			while (j or NaN) < JS.len(g) - 1 and (cum[JS.key(j)] or NaN) < at do
				j += 1
			end
			local a = g[j - 1]
			local b = g[math.min(j, JS.len(g) - 1)]
			local seg = cum[JS.key(j)] - cum[j - 1]
			local f = (if seg > 0 then Game.clamp((at - cum[j - 1]) / seg, 0, 1) else 1)
			local P = a:clone():lerp(b, f)
			P.y = math.max(Game.BR, Game.lerp(y0, y1, u) + h * math.sin(u * math.pi))
			pts:push(P)
		end
		local v = (if JS.t(vHint) then vHint else (if thr then Game.clamp(7 + d * 0.35, 9, 15) else (if header then Game.clamp(14 + d * 0.2, 16, 24) else Game.clamp(9 + d * 0.5, 12, 26))))
		return { pts = pts, v = v }
	end
	
	spPickMate = function(sp, which)
		local iw = (if sp.tm == Game.net.me then Game.inputWorld() else { x = 0, z = 0 })
		local ax = iw.x
		local az = iw.z
		if JS.hypot(ax, az) < 0.2 then
			ax = sp.L.x
			az = sp.L.z
		end
		local m = JS.hypot(ax, az)
		ax /= m
		az /= m
		local ideal = (if which == "far" then 28 else (if sp.kind == "Throw-in" then 9 else 12))
		local best = nil
		local bs = -1000000000
		for _, q in JS.each(Game.teams[JS.key(sp.tm)].players) do
			if JS.t(q.off) or q.role == "GK" or JS.m.indexOf(Game.all, q) == sp.tk then
				continue
			end
			local dx = q.pos.x - sp.O.x
			local dz = q.pos.z - sp.O.z
			local d = JS.or_(JS.hypot(dx, dz), 1)
			local k = (dx * ax + dz * az) / d
			if k < 0.2 then
				continue
			end
			local sc = k * 1.2 - math.abs(d - ideal) / 25
			if sc > (bs or NaN) then
				bs = sc
				best = q
			end
		end
		return best
	end
	
	autoSP = function(sp, which)
		local q = spPickMate(sp, which)
		if JS.t(q) then
			return Game.spPathTo(sp, q.pos.x, q.pos.z)
		end
		return Game.spPathTo(sp, sp.O.x + sp.L.x * 15, sp.O.z + sp.L.z * 15)
	end
	
	aiSP = function(sp)
		if sp.kind == "Corner" then
			local hm = headermanOf(Game.teams[JS.key(sp.tm)])
			local gx = Game.teams[JS.key(sp.tm)].dir * Game.FL
			-- into the space in front of him, so that he can attack it at full speed
			if JS.t(hm) and JS.m.indexOf(Game.all, hm) ~= sp.tk then
				local side = (if math.random() < 0.7 then math.sign(sp.O.z) else -math.sign(sp.O.z))
				local depth = Game.clamp(math.abs(gx - hm.pos.x) - Game.rand(0.5, 3), 5, 12)
				return Game.spPathTo(sp, gx - Game.teams[JS.key(sp.tm)].dir * depth, Game.clamp(hm.pos.z + side * Game.rand(3, 5.5), -8, 8), Game.rand(19, 23))
			end
			local box = Game.teams[JS.key(sp.tm)].players:filter(function(p)
				return not JS.t(p.off) and p.role ~= "GK" and math.abs(p.pos.x - gx) < 16 and math.abs(p.pos.z) < 14
			end)
			if JS.t(JS.len(box)) then
				local q = Game.pick(box)
				return Game.spPathTo(sp, q.pos.x + Game.rand(-0.8, 0.8), q.pos.z + Game.rand(-0.8, 0.8), Game.rand(18, 24))
			end
		end
		return autoSP(sp, (if math.random() < 0.5 then "near" else "far"))
	end
	
	spSubmit = function(shot)
		local sp = Game.state.sp
		if JS.t(Game.guest()) then
			Game.net.shotN = JS.or_(Game.net.shotN, 0) + 1
			Game.net.shot = {
				n = Game.net.shotN,
				p = shot.pts:flatMap(function(q) return JS.arr({ [0] = Game.r2(q.x), Game.r2(q.y), (Game.r2(q.z)) }, 3) end),
				v = Game.r2(shot.v),
			}
			sp.pending = true
			spKey = ""
			Game.netSend(true)
		else
			sp.shot = shot
		end
	end
	
	Game.spKeyAct = function(which)
		if not JS.t(Game.canDrag()) then
			return
		end
		spSubmit(autoSP(Game.state.sp, which))
	end
	
	-- Tap a teammate (or a spot), or drag a line along the ground for the ball to follow
	Game.spStroke = function(st)
		local sp, gp, len, shot
		sp = Game.state.sp
		gp = function(q)
			local v = Game.THREE.Vector3.new(q.x / JS.innerWidth * 2 - 1, -(q.y / JS.innerHeight) * 2 + 1, 0.5):unproject(Game.camera):sub(Game.camera.position):normalize()
			if (v.y or NaN) >= -0.001 then
				return nil
			end
			return Game.camera.position:clone():addScaledVector(v, -Game.camera.position.y / v.y)
		end
		len = 0
		for i = 1, JS.len(st) - 1 do
			len += JS.hypot(st[i].x - st[i - 1].x, st[i].y - st[i - 1].y)
		end
		shot = nil
		if (len or NaN) < 30 or sp.kind == "Throw-in" then
			local P = gp(st[JS.len(st) - 1])
			if not JS.t(P) then
				return
			end
			local tx = P.x
			local tz = P.z
			local bd = 6
			for _, p in JS.each(Game.teams[JS.key(sp.tm)].players) do
				if JS.t(p.off) or JS.m.indexOf(Game.all, p) == sp.tk then
					continue
				end
				local d = JS.hypot(p.pos.x - P.x, p.pos.z - P.z)
				if d < (bd or NaN) then
					bd = d
					tx = p.pos.x
					tz = p.pos.z
				end
			end
			shot = Game.spPathTo(sp, tx, tz)
		else
			local raw = st:map(gp):filter(JS.Boolean)
			if (JS.len(raw) or NaN) < 2 then
				return
			end
			local O0 = Game.THREE.Vector3.new(sp.O.x, 0, sp.O.z)
			local off = O0:clone():sub(raw[0])
			local n = JS.len(raw)
			local g = raw:map(function(P, i) return P:clone():addScaledVector(off, 1 - i / (n - 1)) end)
			local dur = math.max(0.06, (st[JS.len(st) - 1].t - st[0].t) / 1000)
			shot = spBuildPath(sp, g, Game.clamp(7 + len / dur / JS.innerHeight * 13, 10, 30))
		end
		spSubmit(shot)
	end
	
	-- The thrower has the ball in both hands: he picks it up at his chest, takes it back behind his head and lets go in front of it.
	-- p.thr: how firmly his hands follow the ball (0 none, 1 holding it)
	throwHold = function(sp, dt)
		local p = Game.all[JS.key(sp.tk)]
		if sp.ph == "flight" then
			p.thr = math.max(0, JS.or_(p.thr, 0) - dt * 3)
			-- his arms follow through
			return
		end
		p.thr = 1
		local f
		local y
		if sp.ph == "run" then
			local u = Game.clamp(sp.t / THROW_T, 0, 1)
			local back = Game.smooth(0, 0.4, u)
			local fwd = Game.smooth(0.4, 1, u)
			f = Game.lerp(Game.lerp(0.1, -0.24, back), THROW_X, fwd)
			y = Game.lerp(Game.lerp(2, 1.86, back), THROW_Y, fwd) + 0.1 * math.sin(math.pi * fwd)
		else
			local u = (if sp.ph == "setup" then Game.smooth(0.25, 0.7, sp.t) else 1)
			f = Game.lerp(0.36, 0.1, u) + 0.1 * math.sin(math.pi * u)
			y = Game.lerp(1.2, 2, u)
		end
		Game.ball.pos:set(p.pos.x + sp.L.x * f, y, p.pos.z + sp.L.z * f)
	end
	
	Game.spStep = function(dt)
		local sp = Game.state.sp
		sp.t += dt
		for _, p in JS.each(Game.all) do
			p.kickAnim -= dt
			p.header = JS.or_(p.header, 0) - dt
		end
		local tk = Game.all[JS.key(sp.tk)]
		for _, p in JS.each(Game.all) do
			p.stun -= dt
		end
		if JS.t(sp.mv) then
			Game.restartMove(sp.mv, dt, sp.ph == "run" or sp.ph == "flight", sp.ph == "flight")
		end
		if sp.kind == "Throw-in" then
			throwHold(sp, dt)
		end
		if sp.ph == "setup" then
			if (sp.t or NaN) > (if JS.t(Game.human[JS.key(sp.tm)]) then 1 else 0.7) then
				sp.ph = "aim"
				sp.t = 0
			end
			return
		end
		if sp.ph == "aim" then
			if (not JS.t(Game.human[JS.key(sp.tm)]) or JS.t(Game.fp.on)) and (sp.t or NaN) > (if sp.kind == "Corner" then 1.4 else 0.9) then
				sp.shot = aiSP(sp)
			end
			if (sp.t or NaN) > (if JS.t(Game.net.on) then 15 else 25) and not JS.t(sp.shot) then
				sp.shot = autoSP(sp, "near")
			end
			if JS.t(sp.shot) then
				sp.ph = "run"
				sp.t = 0
				Game.moveTarget(sp.mv, sp.shot.pts, (if sp.kind == "Throw-in" then THROW_T else 0.4) + Game.pathLen(sp.shot.pts) / sp.shot.v, (if sp.kind == "Corner" then headermanOf(Game.teams[JS.key(sp.tm)]) else nil))
			end
			return
		end
		if sp.ph == "run" then
			local thr = sp.kind == "Throw-in"
			local T = (if thr then THROW_T else 0.4)
			local u = math.min(1, sp.t / T)
			if not thr then
				local b = Game.lerp(1.6, 0.5, u)
				local m = (if u < 1 then 3 else 0)
				tk.pos:set(sp.O.x - sp.L.x * b, 0, sp.O.z - sp.L.z * b)
				tk.vel:set(sp.L.x * m, 0, sp.L.z * m)
			end
			if u >= 1 then
				if not thr then
					tk.kickAnim = 0.28
					tk.vel:set(0, 0, 0)
				end
				Game.sfx.kick((if thr then 0.15 else 0.5))
				sp.len = Game.pathLen(sp.shot.pts)
				sp.ph = "flight"
				sp.t = 0
				Game.chalExpire()
				if sp.kind == "Free kick" then
					Game.offsideSnap(tk)
				else
					Game.state.offs = nil
				end
			end
			return
		end
		if sp.ph == "flight" then
			local L = sp.len
			local d = math.min(L, sp.t * sp.shot.v)
			local pts = sp.shot.pts
			local acc = 0
			for i = 1, JS.len(pts) - 1 do
				local sl = pts[i]:distanceTo(pts[i - 1])
				if acc + sl >= d or i == JS.len(pts) - 1 then
					local f = (if sl > 0 then Game.clamp((d - acc) / sl, 0, 1) else 1)
					local prev = Game.ball.pos:clone()
					Game.ball.pos:lerpVectors(pts[i - 1], pts[i], f)
					Game.ball.vel:copy(Game.ball.pos):sub(prev):divideScalar(math.max(dt, 0.001))
					break
				end
				acc += sl
			end
			Game.spinBall(dt)
			if math.abs(Game.ball.pos.x) > Game.FL - 0.6 and math.abs(Game.ball.pos.z) < Game.GW + 1 and (Game.ball.pos.y or NaN) < Game.GH + 1.2 then
				Game.state.lastTouch = sp.tm
				Game.state.lastKicker = Game.all[JS.key(sp.tk)]
				spEnd()
				Game.ball.gkTried = false
				if JS.t(Game.net.on) and JS.t(Game.net.host) then
					Game.netSend(true)
				end
				return
			end
			-- the ball crossed a touchline or goal line in flight: stop the set piece there and let normal play give the throw-in, goal kick, corner or goal
			-- (a throw-in starts just outside the touchline, so only the goal line counts for it)
			if sp.kind ~= "Throw-in" and math.abs(Game.ball.pos.z) > Game.FW + Game.BR or math.abs(Game.ball.pos.x) > Game.FL + Game.BR then
				Game.state.lastTouch = sp.tm
				Game.state.lastKicker = Game.all[JS.key(sp.tk)]
				spEnd()
				Game.ball.gkTried = false
				if JS.t(Game.net.on) and JS.t(Game.net.host) then
					Game.netSend(true)
				end
				return
			end
			if d >= (L or NaN) then
				spArrive()
			end
		end
	end
	
	Game.spShowUI = function(on)
		if not JS.t(on) then
			Game.show("#soMsg", false)
			Game.S_("#soMsg").classList.remove("top")
		end
		spKey = ""
	end
	
	spEnd = function()
		Game.state.mode = "play"
		Game.state.freeze = 0
		Game.ball.owner = nil
		Game.spShowUI(false)
		Game.state.sp.ph = "done"
	end
	
	spArrive = function()
		local sp = Game.state.sp
		local pts = sp.shot.pts
		local E = pts[JS.len(pts) - 1]:clone()
		local dirv = E:clone():sub(pts[JS.len(pts) - 2]):normalize()
		local v = sp.shot.v
		spEnd()
		Game.ball.pos:copy(E)
		Game.ball.vel:copy(dirv):multiplyScalar(v * 0.6)
		Game.ball.gkTried = false
		Game.state.lastTouch = sp.tm
		Game.state.lastKicker = Game.all[JS.key(sp.tk)]
		local headed = false
		if (E.y or NaN) > 1.05 then
			local best = nil
			local bd = 2.4
			for _, p in JS.each(Game.all) do
				if JS.t(p.off) or p.role == "GK" then
					continue
				end
				local d = JS.hypot(p.pos.x - E.x, p.pos.z - E.z)
				if d < (bd or NaN) then
					bd = d
					best = p
				end
			end
			-- from a corner, the headerman buries every cross he gets to: he has to run there and win it (restart-moves.js)
			local hm = (if sp.kind == "Corner" then headermanOf(Game.teams[JS.key(sp.tm)]) else nil)
			if JS.t(hm) and JS.m.indexOf(Game.all, hm) ~= sp.tk and JS.hypot(hm.pos.x - E.x, hm.pos.z - E.z) < 1 then
				hm.vel:multiplyScalar(0.5)
				if not ((hm.header or NaN) > 0) then
					hm.header = 0.3
				end
				Game.state.headed = { p = hm, time = Game.state.time }
				hm.kickCD = 0.4
				Game.state.lastTouch = hm.team
				Game.state.lastKicker = hm
				Game.sfx.kick(0.45)
				local gx = Game.teams[JS.key(hm.team)].dir * Game.FL
				local gk = Game.teams[1 - hm.team].players[0]
				local side = (if (gk.pos.z or NaN) > 0 then -1 else 1)
				local T = Game.THREE.Vector3.new(gx + Game.teams[JS.key(hm.team)].dir * 1.2, Game.rand(0.5, 1.9), side * Game.rand(1.6, Game.GW - 0.8))
				local hd = T:sub(E):normalize()
				Game.ball.vel:copy(hd):multiplyScalar(19)
				Game.ball.gkTried = true
				Game.ball.sure = Game.state.time + 2
				Game.state.shots[JS.key(hm.team)] += 1
				Game.banner("", "Header!", "", 0.9)
				if JS.t(Game.net.on) and JS.t(Game.net.host) then
					Game.netSend(true)
				end
				return
			end
			if JS.t(best) and JS.t(Game.offsideHit(best)) then
				return
			end
			if JS.t(best) then
				headed = true
				if not ((best.header or NaN) > 0) then
					best.header = 0.3
				end
				Game.state.headed = { p = best, time = Game.state.time }
				best.kickCD = 0.4
				Game.state.lastTouch = best.team
				Game.state.lastKicker = best
				Game.sfx.kick(0.4)
				local tdir = Game.teams[JS.key(best.team)].dir
				local gx = tdir * Game.FL
				if math.abs(E.x - gx) < 20 and math.abs(E.z) < 22 then
					-- header at goal, away from the keeper
					local gk = Game.teams[1 - best.team].players[0]
					local side = (if math.random() < 0.7 then (if (gk.pos.z or NaN) > 0 then -1 else 1) else (if math.random() < 0.5 then -1 else 1))
					local T = Game.THREE.Vector3.new(gx, Game.rand(0.3, 2.2), side * Game.rand(1, Game.GW - 0.5))
					local hd = T:sub(E):normalize()
					Game.ball.vel:copy(hd):multiplyScalar(Game.rand(14, 19))
					Game.state.shots[JS.key(best.team)] += 1
					if best.team == sp.tm then
						Game.banner("", "Header!", "", 0.9)
					end
				else
					Game.ball.vel:set(tdir * Game.rand(9, 13), Game.rand(5, 8), Game.rand(-6, 6))
				end
			end
		end
		if not JS.t(headed) then
			local recv = nil
			local rd = 1000000000
			for _, q in JS.each(Game.teams[JS.key(sp.tm)].players) do
				if JS.t(q.off) or q.role == "GK" or JS.m.indexOf(Game.all, q) == sp.tk then
					continue
				end
				local d = JS.hypot(q.pos.x - E.x, q.pos.z - E.z)
				if d < (rd or NaN) then
					rd = d
					recv = q
				end
			end
			if JS.t(recv) then
				recv.expect = 2
				if JS.t(Game.human[JS.key(recv.team)]) then
					Game.setCtrl(recv)
				end
			end
		end
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	Game.spRender = function()
		local sp = Game.state.sp
		if not JS.t(sp) or Game.state.mode ~= "sp" then
			return
		end
		local mine = sp.tm == Game.net.me
		local aimPh = sp.ph == "aim" or sp.ph == "setup"
		local key = (JS.arr({ [0] = sp.n, sp.ph, sp.pending }, 3)):join("|")
		if key == spKey then
			return
		end
		spKey = key
		local msg = ""
		if aimPh and mine and not JS.t(Game.fp.on) then
			msg = (if JS.t(sp.pending) then "Pass sent…" else (if sp.kind == "Throw-in" then "Throw-in: tap a teammate to throw it to him, or press J." else (if sp.kind == "Corner" then "Corner: tap a teammate in the box or drag a line to cross it in. Players head it at goal. J short · E long." else JS.s(sp.kind) .. ": tap a teammate or drag a line to pass it. J short pass · E long ball.")))
		elseif aimPh then
			msg = JS.s(Game.teams[JS.key(sp.tm)].name) .. " " .. JS.m.toLowerCase(sp.kind) .. "…"
		end
		Game.S_("#soMsg").classList:add("top")
		Game.S_("#soMsg").textContent = msg
		Game.show("#soMsg", not not JS.t(msg))
	end
	
	-- runs once, after every module has its functions
	return function()
		spKey = ""
		Game.SP_KINDS = JS.arr({ [0] = "Throw-in", "Corner", "Goal kick", "Free kick" }, 4)
		HEADERMEN = JS.ordered({
			POR = 7,
			MUN = 7,
			RMA = 7,
			NAS = 7,
			JUV = 7,
			BAR = 10,
			MIA = 10,
			ARG = 10,
			MCI = 9,
			NOR = 9,
			SWE = 10,
			TEC = 7,
		}, { "POR", "MUN", "RMA", "NAS", "JUV", "BAR", "MIA", "ARG", "MCI", "NOR", "SWE", "TEC" })
		isHeaderman = function(p)
			return not not JS.t(p) and not JS.t(p.off) and p.role ~= "GK" and Game.isStar(p, HEADERMEN)
		end
		headermanOf = function(T) return JS.or_(T.players:find(isHeaderman), nil) end
		Game.spPathTo = function(sp, tx, tz, v)
			return spBuildPath(sp, JS.arr({ [0] = sp.O, Game.THREE.Vector3.new(Game.clamp(tx, -Game.FL - 1, Game.FL + 1), 0, Game.clamp(tz, -Game.FW + 0.5, Game.FW - 0.5)) }, 2), v)
		end
		THROW_Y = 2.04
		THROW_X = 0.3
		THROW_T = 0.42
	end
end
