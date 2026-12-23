-- Made from src/match/keeper.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local HIP, SHOULDER, ARM, LIE, skillOf, flight, readShot, startSave, shoulders, bodyGap, parry, countSave
	local contact, smotherEnd, grabLoose, gkMove, gkClaim, clearRun
	-- ----- Goalkeeper brain and saves in open play -----
	-- He reads the flight of the ball, needs a moment to react, shuffles across and then dives, jumps or drops on it. A save only
	-- happens when his hands or body really reach the ball, so what you see is what counts.
	-- p.save: the save he is making. p.gkP: his pose for the animation, [tilt (+ is his local x side), feet height, kneel, arms to the ball]
	-- heights on a standing player
	-- tilt when he lies on his side
	-- his sideways direction (local x) when he faces f
	-- the ball's path: calls f(t, x, y, z) every 1/60 s until it returns true
	flight = function(max, f)
		local h = 1 / 60
		local _t1 = Game.ball.pos
		local x = _t1.x
		local y = _t1.y
		local z = _t1.z
		local vx = Game.ball.vel.x
		local vy = Game.ball.vel.y
		local vz = Game.ball.vel.z
		do
			local t = h
			local _t2 = false
			while true do
				if _t2 then
					t += h
				end
				_t2 = true
				if not ((t or NaN) < (max or NaN)) then break end
				vy -= Game.G * h
				x += vx * h
				y += vy * h
				z += vz * h
				if (y or NaN) < (Game.BR or NaN) then
					y = Game.BR
					vy = (if (vy or NaN) < -1.5 then -vy * 0.55 else 0)
				end
				local k = math.exp(-(if (y or NaN) <= Game.BR + 0.02 then 0.85 else 0.06) * h)
				vx *= k
				vz *= k
				if JS.t(f(t, x, y, z)) then
					return true
				end
			end
		end
		return false
	end
	
	-- where a ball coming at goal can be met: g = how far to his side, a = how far forward, y = height, t = when, on = on target
	readShot = function(p)
		local dir = p.T.dir
		local v = JS.hypot(Game.ball.vel.x, Game.ball.vel.z)
		if v < 7 or Game.ball.vel.x * dir > -2 then
			return nil
		end
		local nx = -Game.ball.vel.x / v
		local nz = -Game.ball.vel.z / v
		local f = math.atan2(nz, nx)
		local L = Game.sideOf(f)
		local hit = nil
		local on = false
		flight(1.7, function(t, x, y, z)
			local line = -x * dir >= Game.FL - 0.25
			-- a lob over his head is met further back, where it has come down far enough
			if not JS.t(hit) and ((x - p.pos.x) * nx + (z - p.pos.z) * nz <= 0.3 and (y or NaN) < 2.35 or line) then
				hit = { t = t, x = x, y = y, z = z }
			end
			if -x * dir >= (Game.FL or NaN) then
				on = math.abs(z) < Game.GW + 0.35 and (y or NaN) < Game.GH + 0.3
				return true
			end
			return false
		end)
		if not JS.t(hit) then
			return nil
		end
		local dx = hit.x - p.pos.x
		local dz = hit.z - p.pos.z
		return { t = hit.t, y = hit.y, g = dx * L.x + dz * L.z, a = dx * nx + dz * nz - 0.3, f = f, on = on, v = v }
	end
	
	-- starts a save. g, a, y: where the ball will be; T: seconds until then
	startSave = function(p, f, g, a, y, T, kind)
		if kind == nil then kind = "dive" end
		local s = (if (g or NaN) < 0 then -1 else 1)
		local d = math.abs(g)
		local low = (y or NaN) < 0.9
		local th = (if d < 0.5 then 0 else Game.clamp((d - 0.35) * (if low then 1.25 else 0.85), 0.2, (if (y or NaN) > 1.8 then 1.05 else LIE)))
		if kind == "jump" or kind == "scoop" then
			th = 0
		end
		if kind == "smother" then
			th = LIE * 0.95
		end
		local kn = (if (th or NaN) < 0.3 and low then 1 else 0)
		-- a ball straight at his feet: down on one knee
		T = math.max(T, 0.05)
		-- he can't tip over faster than a real body
		local reachT = math.max(T, th / 1.45 * 0.3, kn * 0.16)
		local q = skillOf(p)
		local lat = math.max(-0.35, d - 0.42 - 0.52 * math.sin(th))
		local top = 5.4 + 1.9 * q
		local vl = Game.clamp(lat / T, -top, top) * s
		local va = Game.clamp(a / T, -3, 3)
		if d < 0.35 or JS.t(kn) then
			vl = Game.clamp(g * 0.8 / T, -2.5, 2.5)
		end
		local L = Game.sideOf(f)
		p.save = {
			kind = kind,
			s = s,
			th = th * s,
			f = f,
			y = Game.clamp(y - 0.1 - SHOULDER * math.cos(th), 0.1 * math.sin(th), 0.8),
			kn = kn,
			T = reachT,
			T0 = T,
			t = 0,
			vx = L.x * vl + math.cos(f) * va,
			vz = L.z * vl + math.sin(f) * va,
			g = d,
			hit = 0,
			held = false,
			px = p.pos.x,
			pz = p.pos.z,
		}
		p.gkP = JS.arr({ [0] = 0, 0, 0, 0.3 }, 4)
	end
	
	-- his shoulders right now, from the pose
	shoulders = function(p)
		local _t3 = (if JS.t(p.gkP) then p.gkP else JS.arr({ [0] = 0, 0, 0 }, 3))
		local th = _t3[0]
		local y = _t3[1]
		local kn = _t3[2]
		local L = Game.sideOf(p.facing)
		local o = (SHOULDER - HIP) * math.sin(th)
		local fw = 0.12 + 0.32 * kn
		return {
			x = p.pos.x + L.x * o + math.cos(p.facing) * fw,
			y = y + SHOULDER * math.cos(th) - 0.55 * kn,
			z = p.pos.z + L.z * o + math.sin(p.facing) * fw,
		}
	end
	
	-- distance from a point to his body, feet to head
	bodyGap = function(p, c)
		local _t4 = (if JS.t(p.gkP) then p.gkP else JS.arr({ [0] = 0, 0, 0 }, 3))
		local th = _t4[0]
		local y = _t4[1]
		local kn = _t4[2]
		local L = Game.sideOf(p.facing)
		local sn = math.sin(th)
		local cs = math.cos(th)
		local top = 1.75 - 0.5 * kn
		local ax = p.pos.x - L.x * HIP * sn
		local az = p.pos.z - L.z * HIP * sn
		local ux = L.x * sn
		local uz = L.z * sn
		local k = Game.clamp((c.x - ax) * ux + (c.y - y) * cs + (c.z - az) * uz, 0, top)
		return JS.hypot(c.x - ax - ux * k, c.y - y - cs * k, c.z - az - uz * k)
	end
	
	-- push the ball away: round the post or over the bar if it's close, otherwise out to the side
	parry = function(p, c, tip)
		local dir = p.T.dir
		local w = JS.or_(JS.orf(math.sign(c.z), function() return (if p.save ~= nil then p.save.s else nil) end), 1)
		local vx = math.max(4, math.abs(Game.ball.vel.x) * 0.4)
		local tl = math.max(0.02, (Game.FL - math.abs(c.x)) / vx)
		local vz = Game.rand(8, 11)
		Game.ball.pos:set(c.x, math.max(Game.BR, c.y), c.z)
		local behind = math.random() < (if JS.t(tip) then 0.3 else 0.06)
		-- most saves stay in play, a few go for a corner
		if behind and (c.y or NaN) > 1.7 and c.y + 8.5 * tl - Game.G / 2 * tl * tl > Game.GH + 0.4 then
			Game.ball.vel:set(-dir * vx, 8.5, w * 2)
		elseif behind and math.abs(c.z) + vz * tl > Game.GW + 0.5 then
			Game.ball.vel:set(-dir * vx, Game.rand(1, 2.5), w * vz)
		else
			Game.ball.vel:set(dir * Game.rand(3, 7), Game.rand(2, 4), w * Game.rand(6, 11))
		end
		Game.ball.owner = nil
		Game.ball.gkTried = true
		p.kickCD = 0.35
		Game.state.lastTouch = p.team
		Game.sfx.kick(0.5)
		Game.sfx.ooh()
	end
	
	countSave = function(p, v, hold)
		if (v or NaN) < 9 or (if Game.state.lastKicker ~= nil then Game.state.lastKicker.team else nil) == p.team then
			return
		end
		Game.svInc(JS.m.indexOf(Game.all, p))
		Game.commEv("save", JS.Object.assign({}, { p = JS.m.indexOf(Game.all, p), t = p.team }, (if JS.t(hold) then { hold = 1 } else {})))
	end
	
	-- the ball reaches him: caught, pushed away or past him
	contact = function(p, c, v)
		local S = p.save
		local h = shoulders(p)
		local gap = JS.hypot(c.x - h.x, c.y - h.y, c.z - h.z) - ARM
		local q = skillOf(p)
		local body = (bodyGap(p, c) or NaN) < 0.42
		if JS.t(Game.ball.sure) and (Game.state.time or NaN) < (Game.ball.sure or NaN) or gap > 0.36 + 0.14 * q and not body then
			S.hit = -1
			return
		end
		S.hit = 1
		local clean = Game.clamp(1.02 - math.max(0, v - 15) * 0.034 - S.g * 0.13 + (q - 0.5) * 0.25, 0.04, 0.98)
		if gap < 0.2 and JS.t(Game.gkInBox(p)) and math.random() < clean then
			local kicker = Game.state.lastKicker
			Game.ball.pos:set(c.x, math.max(Game.BR, c.y), c.z)
			S.from = Game.ball.pos:clone()
			if (v or NaN) > 9 and (if kicker ~= nil then kicker.team else nil) ~= p.team then
				Game.sfx.ooh()
			end
			countSave(p, v, true)
			Game.take(p)
			if Game.ball.owner ~= p then
				return
			end
			-- offside was given
			S.held = not JS.t(p.feet)
			S.tc = S.t
			return
		end
		countSave(p, v, false)
		parry(p, c, gap > 0.15)
	end
	
	-- a sprawl at an attacker's feet
	smotherEnd = function(p)
		local S = p.save
		local o = Game.ball.owner
		local h = shoulders(p)
		S.hit = -1
		if JS.hypot(Game.ball.pos.x - h.x, Game.ball.pos.y - h.y, Game.ball.pos.z - h.z) - ARM > 0.55 then
			return
		end
		if JS.t(o) and o.team ~= p.team then
			local r = math.random()
			if r > 0.52 + 0.3 * skillOf(p) + (if JS.t(S.rush) then 0.1 else 0) then
				if math.random() < 0.12 then
					Game.foul(p, o, "tackle")
				end
				return
			end
			o.stun = 0.6
			o.kickCD = 0.6
		elseif JS.t(o) then
			return
		end
		S.hit = 1
		S.from = Game.ball.pos:clone()
		Game.take(p)
		if Game.ball.owner ~= p then
			return
		end
		S.held = not JS.t(p.feet)
		S.tc = S.t
		Game.sfx.kick(0.3)
		Game.banner("", "Keeper claims it", "", 1)
	end
	
	-- a rebound that stops beside him while he's on the ground: he reaches out and pulls it in
	grabLoose = function(p)
		local S = p.save
		if JS.t(Game.ball.owner) or JS.t(S.held) or (p.kickCD or NaN) > 0 or (Game.state.goalTimer or NaN) > 0 or not JS.t(Game.gkInBox(p)) or JS.t(Game.ball.scripted) then
			return
		end
		if JS.t(Game.ball.sure) and (Game.state.time or NaN) < (Game.ball.sure or NaN) or (Game.ball.vel:length() or NaN) > 9 or (if Game.state.lastKicker ~= nil then Game.state.lastKicker.team else nil) == p.team then
			return
		end
		local h = shoulders(p)
		if math.abs(Game.ball.pos.x) > (Game.FL or NaN) or JS.hypot(Game.ball.pos.x - h.x, Game.ball.pos.y - h.y, Game.ball.pos.z - h.z) - ARM > 0.45 then
			return
		end
		local from = Game.ball.pos:clone()
		Game.take(p)
		if Game.ball.owner ~= p or JS.t(p.feet) then
			return
		end
		JS.Object.assign(S, { hit = 1, held = true, from = from, tc = S.t })
	end
	
	Game.saveStep = function(p, dt)
		local S = p.save
		if JS.hypot(p.pos.x - S.px, p.pos.z - S.pz) > 1.5 then
			-- he was put somewhere else (kick-off, set piece)
			p.gkP = nil
			p.save = p.gkP
			return
		end
		S.t += dt
		p.square = true
		p.facing = Game.lerpAngle(p.facing, S.f, 1 - math.exp(-16 * dt))
		local k = Game.clamp(S.t / S.T, 0, 1)
		local e = k * (1.6 - 0.6 * k)
		local flat = math.abs(S.th) > 0.5
		local fall = (if (S.y or NaN) > 0.15 then 0.16 + math.sqrt(S.y / 9) * 0.8 else 0.12)
		local tf = S.t - S.T
		local lie = (if flat then (if JS.t(S.held) then 0.5 else (if (S.hit or NaN) > 0 and not JS.t(Game.ball.owner) then 0.12 else 0.3)) else (if JS.t(S.kn) then 0.25 else 0))
		local loose = not JS.t(Game.ball.owner) and (Game.state.goalTimer or NaN) <= 0 and Game.dxz(p.pos, Game.ball.pos) < 14
		local up = (if flat then (if JS.t(S.quick) then 0.45 else 0.75) else (if JS.t(S.kn) then 0.4 else 0.12))
		-- he scrambles up when there's a rebound
		if tf <= fall + lie then
			S.quick = loose
		end
		-- decided before he starts to get up
		local th
		local y
		local kn
		local ar
		if tf <= 0 then
			th = S.th * e
			y = S.y * e
			kn = S.kn * e
			ar = math.min(1, S.t / 0.09)
			p.vel.x = S.vx
			p.vel.z = S.vz
		else
			local d = Game.clamp(tf / fall, 0, 1)
			local r = Game.clamp((tf - fall - lie) / up, 0, 1)
			local down = (if flat then S.s * Game.lerp(math.abs(S.th), LIE, d) else S.th * (1 - d))
			th = down * (1 - Game.smooth(0, 0.62, r))
			y = Game.lerp(S.y, (if flat then 0.12 else 0), d * d) * (1 - Game.smooth(0, 0.5, r))
			kn = (if flat then math.sin(math.pi * Game.smooth(0.1, 1, r)) else S.kn * (1 - Game.smooth(0, 1, r)))
			ar = (if JS.t(S.held) then 1 else 1 - d)
			local sl = math.exp(-(if flat then 5 else 9) * dt)
			p.vel.x *= sl
			p.vel.z *= sl
			if tf > fall + lie + up then
				p.gkP = nil
				p.save = p.gkP
				return
			end
		end
		p.gkP = JS.arr({ [0] = th, y, kn, ar }, 4)
		S.px = p.pos.x + p.vel.x * dt
		S.pz = p.pos.z + p.vel.z * dt
		if JS.t(S.hit) and tf > 0 then
			grabLoose(p)
		end
		if JS.t(S.hit) or (Game.state.goalTimer or NaN) > 0 then
			return
		end
		if S.kind == "smother" then
			-- a shot while he's coming out: he can still block it with his body
			if not JS.t(Game.ball.owner) and (S.t or NaN) > 0.06 then
				local h = shoulders(p)
				local near = JS.hypot(Game.ball.pos.x - h.x, Game.ball.pos.y - h.y, Game.ball.pos.z - h.z) - ARM
				if near < 0.2 or (bodyGap(p, Game.ball.pos) or NaN) < 0.5 then
					contact(p, Game.ball.pos:clone(), Game.ball.vel:length())
					return
				end
			end
			if (S.t or NaN) >= (S.T or NaN) and JS.t(Game.ball.owner) then
				smotherEnd(p)
			elseif (S.t or NaN) > S.T + 0.35 then
				S.hit = -1
			end
			return
		end
		-- has the ball reached him in this frame?
		if JS.t(Game.ball.owner) then
			S.hit = -1
			return
		end
		local nx = math.cos(S.f)
		local nz = math.sin(S.f)
		local vn = -(Game.ball.vel.x * nx + Game.ball.vel.z * nz)
		local da = (Game.ball.pos.x - p.pos.x) * nx + (Game.ball.pos.z - p.pos.z) * nz - 0.3
		local v = Game.ball.vel:length()
		if da <= math.max(0, vn) * dt then
			local tau = (if vn > 1 then Game.clamp(da / vn, -0.03, dt) else 0)
			contact(p, {
				x = Game.ball.pos.x + Game.ball.vel.x * tau,
				y = math.max(Game.BR, Game.ball.pos.y + Game.ball.vel.y * tau),
				z = Game.ball.pos.z + Game.ball.vel.z * tau,
			}, v)
		end
	end
	
	-- where the ball is while he has it in his hands: from the catch to his chest, then along with him as he gets up
	Game.gkHoldBall = function(p)
		local S = p.save
		local _t9 = (if JS.t(p.gkP) then p.gkP else JS.arr({ [0] = 0, 0, 0 }, 3))
		local th = _t9[0]
		local y = _t9[1]
		local kn = _t9[2]
		local L = Game.sideOf(p.facing)
		local o = (1.2 - HIP) * math.sin(th)
		local x = p.pos.x + L.x * o + math.cos(p.facing) * 0.31
		local by = math.max(Game.BR + 0.04, y + 1.2 * math.cos(th) - 0.42 * kn)
		local z = p.pos.z + L.z * o + math.sin(p.facing) * 0.31
		if not JS.t(S) or not JS.t(S.from) then
			Game.ball.pos:set(x, by, z)
			return
		end
		local w = Game.smooth(0, 0.3, S.t - S.tc)
		Game.ball.pos:set(Game.lerp(S.from.x, x, w), Game.lerp(S.from.y, by, w), Game.lerp(S.from.z, z, w))
	end
	
	-- a slow ball he walks onto is scooped up from the grass
	Game.gkScoop = function(p)
		if JS.t(p.save) or JS.t(p.feet) then
			return
		end
		local from = Game.ball.pos:clone()
		startSave(p, p.facing, 0, 0, from.y, 0.12, "scoop")
		JS.Object.assign(p.save, { hit = 1, held = true, from = from, tc = 0, vx = p.vel.x * 0.4, vz = p.vel.z * 0.4 })
	end
	
	-- moves to a place: small steps facing the ball when it's near, a run when it's far
	gkMove = function(p, x, z, sp, dt, run)
		local d = JS.hypot(x - p.pos.x, z - p.pos.z)
		local far = (if JS.t(run) then run else d > 4)
		Game.steer(p, x, z, (if JS.t(far) then sp else math.min(sp, 3.4 + d * 0.9)), dt)
		p.square = not JS.t(far)
		if not JS.t(far) then
			local f = math.atan2(Game.ball.pos.z - p.pos.z, Game.ball.pos.x - p.pos.x)
			p.facing = Game.lerpAngle(p.facing, f, 1 - math.exp(-9 * dt))
		end
	end
	
	-- can he get to a loose ball before anybody else? Finds the first place where he can
	gkClaim = function(p, sp)
		local dir = p.T.dir
		local mine = nil
		local first = nil
		local others = Game.all:filter(function(q) return q ~= p and not JS.t(q.off) and (q.stun or NaN) <= 0.2 end)
		local i = 0
		flight(2.2, function(t, x, y, z)
			if JS.t(math.fmod((function()
				local v = i
				i += 1
				return v
			end)(), 4)) then
				return false
			end
			if math.abs(x) > (Game.FL or NaN) then
				return true
			end
			local out = x * dir + Game.FL
			local box = out < 12.5 and math.abs(z) < 14.5
			-- distance from his own goal line
			if (y or NaN) < (if box then 2.55 else 0.9) and out < 24 and JS.hypot(x - p.pos.x, z - p.pos.z) / (sp * 1.2) + 0.12 < (t or NaN) then
				mine = { t = t, x = x, y = y, z = z }
			end
			if (y or NaN) < 1.9 then
				for _, q in JS.each(others) do
					if math.max(0, JS.hypot(x - q.pos.x, z - q.pos.z) - 0.9) / (q.speed * 0.95) < (t or NaN) then
						first = q
						break
					end
				end
			end
			return not not (JS.t(mine) or JS.t(first))
		end)
		return (if JS.t(mine) and (not JS.t(first) or first.team ~= p.team and (mine.y or NaN) > 1.6) then mine else nil)
	end
	
	-- is an attacker alone in front of him?
	clearRun = function(p, o)
		local gx = -p.T.dir * Game.FL
		local m = JS.or_(JS.hypot(o.pos.x - gx, o.pos.z), 1)
		return not p.T.players:some(function(q)
			if q == p or JS.t(q.off) or (q.stun or NaN) > 0 then
				return false
			end
			local k = ((q.pos.x - gx) * (o.pos.x - gx) + q.pos.z * o.pos.z) / (m * m)
			return k > 0.05 and k < 1 and JS.hypot(gx + (o.pos.x - gx) * k - q.pos.x, o.pos.z * k - q.pos.z) < 3.5
		end)
	end
	
	Game.smother = function(p, rush)
		local o = Game.ball.owner
		local T = 0.24
		local x = Game.ball.pos.x + (if JS.t(o) then o.vel.x else Game.ball.vel.x) * T * 0.8
		local z = Game.ball.pos.z + (if JS.t(o) then o.vel.z else Game.ball.vel.z) * T * 0.8
		local f = math.atan2(z - p.pos.z, x - p.pos.x)
		local s = (if math.random() < 0.5 then -1 else 1)
		local d = JS.hypot(x - p.pos.x, z - p.pos.z)
		-- he spreads himself across the path, so his hands end in front of the attacker's feet
		startSave(p, f, s * 0.9, d - 0.45, 0.25, T, "smother")
		p.save.rush = not not JS.t(rush)
		local L = Game.sideOf(f)
		local va = Game.clamp((d - 0.35) / T, 0, 7.5)
		local vl = -s * 1.6
		p.save.vx = math.cos(f) * va + L.x * vl
		p.save.vz = math.sin(f) * va + L.z * vl
	end
	
	Game.gkThink = function(p, sp, dt)
		local dir = p.T.dir
		local gx = -dir * Game.FL
		local q = skillOf(p)
		local o = Game.ball.owner
		p.gkP = nil
		if (Game.state.goalTimer or NaN) > 0 then
			Game.accel(p, 0, 0, dt)
			return
		end
		if not JS.t(o) then
			-- a new flight (kick, header, deflection): he needs a moment to see it
			local l = p.seen
			if not JS.t(l) or JS.hypot(Game.ball.vel.x - l.x, Game.ball.vel.z - l.z) > 4 then
				p.react = Game.state.time + Game.clamp(0.21 - 0.11 * q, 0.07, 0.3) + Game.rand(-0.02, 0.03)
			end
			p.seen = { x = Game.ball.vel.x, z = Game.ball.vel.z }
			local R = readShot(p)
			if JS.t(R) and (JS.t(R.on) or math.abs(R.g) < 1 and (R.y or NaN) < 2.3) and (R.t or NaN) < 1.6 then
				if (Game.state.time or NaN) < (p.react or NaN) then
					Game.accel(p, p.vel.x * 0.6, p.vel.z * 0.6, dt)
					return
				end
				local d = math.abs(R.g)
				local need = (if d < 0.5 then (if (R.y or NaN) < 0.9 then 0.2 else 0.14) else Game.clamp(0.16 + (d - 0.5) / (6 + 1.6 * q), 0.18, 0.5))
				if (R.t or NaN) <= need + dt then
					-- a shot that is certain to go in beats him by a little; hard shots are read a little wrong
					local sure = (if JS.t(Game.ball.sure) then (Game.state.time or NaN) < (Game.ball.sure or NaN) else Game.ball.sure)
					local er = (1.1 - 0.6 * Game.clamp(q, 0, 1.2)) * Game.clamp((R.v - 14) / 16, 0, 1) * 0.45
					local g = (if JS.t(sure) then R.g - math.sign(JS.or_(R.g, 1)) * 0.8 else R.g + Game.rand(-er, er))
					startSave(p, R.f, g, R.a, R.y, R.t)
					return
				end
				local L = Game.sideOf(R.f)
				local tl = math.max(0.12, R.t - 0.1)
				local v = Game.clamp(R.g / tl, -5 - 1.2 * q, 5 + 1.2 * q)
				local b = (if (R.a or NaN) < -0.4 then Game.clamp(R.a / tl, -5.5, 0) else 0)
				-- back towards his line
				Game.accel(p, L.x * v + math.cos(R.f) * b, L.z * v + math.sin(R.f) * b, dt)
				p.square = true
				p.facing = Game.lerpAngle(p.facing, R.f, 1 - math.exp(-12 * dt))
				return
			end
			p.claimT = JS.or_(p.claimT, 0) - dt
			if (p.claimT or NaN) <= 0 then
				p.claimT = 0.08
				p.claim = gkClaim(p, sp)
				if JS.t(p.claim) then
					p.claim.at = Game.state.time + p.claim.t
				end
			end
			local C = p.claim
			if JS.t(C) and (Game.state.time or NaN) < C.at + 0.3 then
				local left = C.at - Game.state.time
				if (C.y or NaN) > 1.3 and left < 0.3 and JS.hypot(C.x - p.pos.x, C.z - p.pos.z) < 1.6 then
					-- up for the cross
					local f = math.atan2(Game.ball.pos.z - p.pos.z, Game.ball.pos.x - p.pos.x)
					local L = Game.sideOf(f)
					local dx = C.x - p.pos.x
					local dz = C.z - p.pos.z
					startSave(p, f, dx * L.x + dz * L.z, dx * math.cos(f) + dz * math.sin(f) - 0.3, C.y, math.max(0.1, left), "jump")
					p.claim = nil
					return
				end
				gkMove(p, C.x, C.z, sp * 1.2, dt, JS.hypot(C.x - p.pos.x, C.z - p.pos.z) > 1.5)
				return
			end
		else
			p.claim = nil
			p.seen = p.claim
			p.claimT = 0
		end
		-- stand on the line from the ball to the middle of the goal, further out as the angle needs it
		local vx = Game.ball.pos.x - gx
		local vz = Game.ball.pos.z
		local m = JS.or_(JS.hypot(vx, vz), 1)
		local theirs = (if JS.t(o) then o.team ~= p.team else o)
		local out = Game.clamp(m * 0.24, 1.2, 5.5)
		if JS.t(theirs) and m < 21 and math.abs(vz) < 15 and JS.t(clearRun(p, o)) then
			out = Game.clamp(m * 0.5, 1.6, 8)
			local d = Game.dxz(p.pos, Game.ball.pos)
			if d < 2.5 and JS.t(Game.gkInBox(p)) and math.random() < dt * (4 + 4 * q) then
				Game.smother(p)
				return
			end
		end
		gkMove(p, gx + dir * math.max(0.8, vx * dir * out / m), Game.clamp(vz / m * out, -Game.GW + 0.7, Game.GW - 0.7), (if JS.t(theirs) and m < 24 then sp * 0.95 else sp * 0.8), dt)
	end
	
	-- after a penalty or free kick his dive carries on in open play: he lands, gets up or grabs the rebound
	Game.gkLand = function(p)
		local d = p.dive
		p.dive = nil
		if not JS.t(d) or not JS.t(d.s) then
			return
		end
		local s = d.s
		local k = Game.clamp(d.t / 0.3, 0.2, 1)
		local th = 1.3 * k
		local L = Game.sideOf(p.facing)
		-- that dive turns about his feet, this one about his hips
		p.pos.x += L.x * s * HIP * math.sin(th)
		p.pos.z += L.z * s * HIP * math.sin(th)
		p.vel:set(0, 0, 0)
		local y = math.max(0.12, 0.32 * math.sin(math.min(1, d.t / 0.45) * math.pi * 0.9))
		p.save = {
			kind = "dive",
			s = s,
			th = th * s,
			f = p.facing,
			y = y,
			kn = 0,
			T = 0.05,
			T0 = 0.05,
			t = 0.05,
			vx = 0,
			vz = 0,
			g = 2,
			hit = 1,
			held = false,
			px = p.pos.x,
			pz = p.pos.z,
		}
		p.gkP = JS.arr({ [0] = th * s, y, 0, 1 }, 4)
	end
	
	-- he held on to it in that dive
	Game.gkLandHold = function(p)
		local S = p.save
		if JS.t(S) and Game.ball.owner == p and not JS.t(p.feet) then
			JS.Object.assign(S, { held = true, from = Game.ball.pos:clone(), tc = S.t })
		end
	end
	
	-- no save carries over into set pieces, half-time and so on
	Game.gkReset = function()
		for _, T in JS.each(Game.teams) do
			local p = T.players[0]
			if JS.t(p) then
				p.seen = nil
				p.claim = p.seen
				p.gkP = p.claim
				p.save = p.gkP
			end
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		HIP = 0.93
		SHOULDER = 1.45
		ARM = 0.64
		LIE = 1.45
		Game.sideOf = function(f) return { x = math.sin(f), z = -math.cos(f) } end
		skillOf = function(p)
			return Game.clamp(Game.ovrQ(p) + 0.35 * Game.trK(p) + JS.or_(Game.styOf(p).save, 0) * 4 + (if p.team == 1 then Game.D.save * 2.6 else 0), -0.4, 1.35)
		end
	end
end
