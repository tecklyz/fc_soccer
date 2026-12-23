-- Made from src/match/restart-moves.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local RUN, CLEAR, movePlan, SPRINT, attackBall, moveKeeper, moveOne
	-- ----- Everybody keeps moving while a set piece is taken -----
	-- Attackers make runs, defenders stick with their man, the rest take up their shape, and the side that isn't taking it can
	-- move its own player. m: { kind, tm, tk (taker), O (ball spot), fixed (players who stand still), keeper (in goal at a shot) }
	-- how far opponents stay from the ball
	movePlan = function(m)
		local kind, tm, O, T, dir, gx, free, att, def, plan, runners, left
		kind = m.kind
		tm = m.tm
		O = m.O
		T = Game.teams[JS.key(tm)]
		dir = T.dir
		gx = dir * Game.FL
		free = function(p) return not JS.t(p.off) and p.role ~= "GK" and p ~= m.tk and not m.fixed:has(p) end
		att = T.players:filter(free)
		def = Game.teams[1 - tm].players:filter(free)
		plan = (function()
			m.plan = JS.Map.new()
			return m.plan
		end)()
		runners = nil
		if kind == "Corner" then
			runners = att:filter(function(p) return math.abs(p.pos.x - gx) < 17 and math.abs(p.pos.z) < 14 end)
		elseif kind == "Throw-in" then
			runners = JS.m.slice(JS.m.slice(att):sort(function(a, b) return Game.dxz(a.pos, O) - Game.dxz(b.pos, O) end), 0, 4)
		elseif kind == "Penalty" then
			runners = JS.arr({}, 0)
		else
			runners = JS.m.slice(JS.m.slice(att):sort(function(a, b) return b.f.a - a.f.a end), 0, 4)
		end
		runners:forEach(function(p, i)
			local q = { ["do"] = "run", x = p.pos.x, z = p.pos.z }
			-- at a shot on goal they get between the wall and the far post
			if kind == "Direct" then
				JS.Object.assign(q, { x = gx - dir * (9 + math.fmod(i, 2) * 3), z = -math.sign(JS.or_(O.z, 1)) * (1 + i * 2.6) })
			end
			if kind == "Free kick" or kind == "Goal kick" then
				local s = Game.shapeSpot(p, true)
				q.x = (if kind == "Goal kick" then p.pos.x + dir * (if p.role == "FWD" then 13 else 6) else s.x)
				q.z = s.z
			end
			plan:set(p, q)
		end)
		left = JS.Set.new(def)
		for _, r in JS.each(runners) do
			local best = nil
			local bd = 30
			for _, d in JS.each(left) do
				local x = JS.hypot(d.pos.x - plan:get(r).x, d.pos.z - plan:get(r).z)
				if x < (bd or NaN) then
					bd = x
					best = d
				end
			end
			if not JS.t(best) then
				continue
			end
			left:delete(best)
			plan:set(best, { ["do"] = "mark", who = r })
		end
		for _, p in JS.each(JS.cat(att, def)) do
			if plan:has(p) then
				continue
			end
			-- two defenders stay on the posts at a corner; at a penalty everyone waits outside the box
			local stay = kind == "Penalty" or kind == "Corner" and p.team ~= tm and math.abs(p.pos.x - gx) < 3
			plan:set(p, { ["do"] = (if stay then "stay" else "shape"), x = p.pos.x, z = p.pos.z })
		end
		for _, q in JS.each(plan:values()) do
			JS.Object.assign(q, { ox = 0, oz = 0, t = Game.rand(0, 0.7) })
		end
	end
	
	-- The teammate the ball is meant for runs on to it. pts: the ball's path, left: seconds until it gets there,
	-- star: a great header of the ball, who goes for it whenever he can get there in time
	Game.moveTarget = function(m, pts, left, star)
		local E = pts[JS.len(pts) - 1]
		local a = pts[JS.len(pts) - 2]
		local n = JS.or_(JS.hypot(E.x - a.x, E.z - a.z), 1)
		local high = (E.y or NaN) > 1.05
		-- for a header he meets it with his forehead, facing the ball
		m.E = (if high then { x = E.x + (E.x - a.x) / n * 0.31, z = E.z + (E.z - a.z) / n * 0.31 } else { x = E.x, z = E.z })
		m.high = high
		m.left = left
		local best = nil
		local bd = 14
		for _, p in JS.each(Game.teams[JS.key(m.tm)].players) do
			if JS.t(p.off) or p.role == "GK" or p == m.tk then
				continue
			end
			local d = Game.dxz(p.pos, m.E)
			if d < (bd or NaN) then
				bd = d
				best = p
			end
		end
		if JS.t(star) and star ~= m.tk and not JS.t(star.off) and (star.stun or NaN) <= 0 and Game.dxz(star.pos, m.E) < math.min(11, (left - 0.35) * SPRINT) then
			best = star
		end
		m.recv = best
	end
	
	-- times his run so that he gets to the ball together with it, and jumps
	attackBall = function(p, m, dt)
		local dx = m.E.x - p.pos.x
		local dz = m.E.z - p.pos.z
		local d = JS.hypot(dx, dz)
		local v = (if d < 0.05 then 0 else Game.clamp(d / math.max(m.left - 0.12, 0.08), 0, SPRINT))
		Game.accel(p, dx / JS.or_(d, 1) * v, dz / JS.or_(d, 1) * v, dt)
		if (m.left or NaN) < 0.22 and d < 1.6 and not ((p.header or NaN) > 0) then
			p.header = 0.45
		end
	end
	
	moveKeeper = function(p, m, dt)
		local gx = -p.T.dir * Game.FL
		local dx = Game.ball.pos.x - gx
		local dz = Game.ball.pos.z
		local d = JS.or_(JS.hypot(dx, dz), 1)
		local near = p.team ~= m.tm
		local out = (if near then Game.clamp(d * 0.12, 0.6, 5) else Game.clamp(d * 0.2, 2, 13))
		local x = gx + dx / d * out
		local z = Game.clamp(dz / d * out, -Game.GW + 1, Game.GW - 1)
		if m.kind == "Corner" and near then
			x = gx + p.T.dir * 0.8
			z = math.sign(dz) * 0.5
		end
		Game.steer(p, x, z + math.sin(Game.state.time * 1.9 + p.phase) * 0.7, 3.2, dt)
	end
	
	moveOne = function(p, m, q, dt, live, struck)
		local dir = p.T.dir
		local att = p.team == m.tm
		local sp = p.speed
		if JS.t(Game.human[JS.key(p.team)]) and Game.ctrls[JS.key(p.team)] == p and not att and m.kind ~= "Penalty" then
			local iw = Game.teamInput(p.team)
			local v = (if JS.hypot(iw.x, iw.z) > 0.1 then sp * (if JS.t(Game.teamSprint(p.team)) then 1.32 else 1) else 0)
			Game.accel(p, iw.x * v, iw.z * v, dt)
			return
		end
		-- he waits for the right moment, then sprints
		if JS.t(live) and JS.t(m.high) and p == m.recv and (m.left or NaN) < Game.dxz(p.pos, m.E) / 7 + 0.4 then
			attackBall(p, m, dt)
			return
		end
		if JS.t(live) and JS.t(m.E) and (p == m.recv and not JS.t(m.high) or q["do"] == "mark" and q.who == m.recv and JS.t(struck)) then
			Game.steer(p, m.E.x + (if p == m.recv then 0 else dir * -0.9), m.E.z, sp * (if p == m.recv then 1.15 else 1.05), dt)
			if JS.t(m.high) and (m.left or NaN) < 0.2 and Game.dxz(p.pos, m.E) < 1.5 and not ((p.header or NaN) > 0) then
				p.header = 0.45
			end
			-- his marker jumps with him
			return
		end
		-- after a shot they follow in for the rebound
		if JS.t(struck) and (m.kind == "Direct" or m.kind == "Penalty") and math.abs(p.pos.x - m.O.x) < 25 then
			local gx = Game.teams[JS.key(m.tm)].dir * Game.FL
			Game.steer(p, gx - Game.teams[JS.key(m.tm)].dir * (if att then 7 else 5), p.pos.z * 0.6, sp * 0.85, dt)
			return
		end
		q.t -= dt
		if (q.t or NaN) <= 0 then
			-- a new little run: sometimes a sharp one, sometimes a few steps back
			local r = RUN[JS.key(m.kind)] * (if q["do"] == "run" then Game.rand(0.4, 1) else (if q["do"] == "stay" then 0.8 else 0.5))
			local a = Game.rand(0, math.pi * 2)
			q.ox = math.cos(a) * r
			q.oz = math.sin(a) * r
			q.v = (if q["do"] == "run" then Game.rand(0.6, 1) else Game.rand(0.4, 0.6))
			q.t = (if q["do"] == "run" then Game.rand(0.7, 1.7) else Game.rand(1.2, 2.6))
		end
		local x
		local z
		if q["do"] == "mark" then
			-- goal side of his man, a step behind him
			local w = q.who
			x = w.pos.x - dir * 1 - w.vel.x * 0.1
			z = w.pos.z + (if (w.pos.z or NaN) > 0 then -0.5 else 0.5) - w.vel.z * 0.1
			Game.steer(p, x, z, sp * 0.95, dt)
			return
		end
		if q["do"] == "shape" then
			local s = Game.shapeSpot(p, att)
			x = s.x
			z = s.z
		else
			x = q.x
			z = q.z
		end
		x += q.ox
		z += q.oz
		if att and JS.t(Game.offsideOn) and (m.kind == "Free kick" or m.kind == "Direct") then
			x = dir * math.min(x * dir, math.max(Game.offLineA(p.team), Game.ball.pos.x * dir, 0) - 0.6)
		end
		Game.steer(p, Game.clamp(x, -Game.FL + 1.5, Game.FL - 1.5), Game.clamp(z, -Game.FW + 1.5, Game.FW - 1.5), sp * JS.or_(q.v, 0.6), dt)
	end
	
	-- live: the taker has started his run-up; struck: the ball has been played
	Game.restartMove = function(m, dt, live, struck)
		if JS.t(live) and m.left ~= nil then
			m.left -= dt
		end
		if not JS.t(m.plan) then
			movePlan(m)
		end
		local still = (JS.cat(JS.arr({ [0] = m.tk }, 1), m.fixed)):map(function(p) return JS.arr({ [0] = p, p.pos.x, p.pos.z }, 3) end)
		for _, p in JS.each(Game.all) do
			if JS.t(p.off) or p == m.tk or m.fixed:has(p) then
				continue
			end
			if (p.stun or NaN) > 0 then
				Game.accel(p, 0, 0, dt)
			elseif p.role == "GK" then
				moveKeeper(p, m, dt)
			else
				-- a substitute or a changed side has no job yet
				if not m.plan:has(p) then
					m.plan:set(p, { ["do"] = "shape", ox = 0, oz = 0, t = 0 })
				end
				moveOne(p, m, m.plan:get(p), dt, live, struck)
			end
			p.pos:addScaledVector(p.vel, dt)
		end
		Game.separate()
		for _, _t1 in JS.each(still) do
			local p = _t1[0]
			local x = _t1[1]
			local z = _t1[2]
			p.pos.x = x
			p.pos.z = z
		end
		local gx = Game.teams[JS.key(m.tm)].dir * Game.FL
		local gd = Game.teams[JS.key(m.tm)].dir
		for _, p in JS.each(Game.all) do
			if JS.t(p.off) or p == m.tk or m.fixed:has(p) then
				continue
			end
			local r = (if JS.t(CLEAR[JS.key(m.kind)]) then CLEAR[JS.key(m.kind)] else Game.R10 + 0.2)
			local dx = p.pos.x - m.O.x
			local dz = p.pos.z - m.O.z
			local d = JS.or_(JS.hypot(dx, dz), 0.01)
			if not JS.t(struck) and p.role ~= "GK" and m.kind == "Penalty" then
				-- out of the box by the nearest side
				local inX = 15.2 - (gx - p.pos.x) * gd
				local inZ = 16.8 - math.abs(p.pos.z)
				if inX > 0 and inZ > 0 then
					if inX < inZ then
						p.pos.x -= gd * inX
					else
						p.pos.z += math.sign(JS.or_(p.pos.z, 1)) * inZ
					end
				end
			elseif not JS.t(struck) and p.role ~= "GK" and d < ((if p.team == m.tm then 1.6 else r) or NaN) then
				local k = (if p.team == m.tm then 1.6 else r) / d
				p.pos.x = m.O.x + dx * k
				p.pos.z = m.O.z + dz * k
			end
			p.pos.x = Game.clamp(p.pos.x, -Game.FL - 1, Game.FL + 1)
			p.pos.z = Game.clamp(p.pos.z, -Game.FW + 0.3, Game.FW - 0.3)
			local v = JS.hypot(p.vel.x, p.vel.z)
			local run = v > 1.8 and p.role ~= "GK"
			p.square = p.role == "GK"
			p.facing = Game.lerpAngle(p.facing, (if run then math.atan2(p.vel.z, p.vel.x) else math.atan2(Game.ball.pos.z - p.pos.z, Game.ball.pos.x - p.pos.x)), 1 - math.exp(-8 * dt))
		end
		-- the keeper shuffles on his line until the shot
		if JS.t(m.keeper) and not JS.t(struck) then
			local g = m.keeper
			local z = m.kz + math.sin(Game.state.time * 2.3) * (if m.kind == "Penalty" then 0.45 else 0.3)
			g.vel:set(0, 0, Game.clamp((z - g.pos.z) / math.max(dt, 0.001), -1.2, 1.2))
			g.pos.z += g.vel.z * dt
			g.square = true
		elseif JS.t(m.keeper) then
			m.keeper.vel:set(0, 0, 0)
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		RUN = JS.ordered({ ["Throw-in"] = 4.5, Corner = 2.4, ["Goal kick"] = 5, ["Free kick"] = 4.5, Direct = 2.6, Penalty = 1.8 }, { "Throw-in", "Corner", "Goal kick", "Free kick", "Direct", "Penalty" })
		CLEAR = JS.ordered({ ["Throw-in"] = 2.5, Direct = 8 }, { "Throw-in", "Direct" })
		SPRINT = 9.2
	end
end
