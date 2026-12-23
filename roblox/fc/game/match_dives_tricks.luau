-- Made from src/match/dives-tricks.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local startTrick, handballCall, trickShot
	-- ----- Dive (hidden key): 50% the referee buys it (penalty in the box, free kick outside);
	-- otherwise a yellow card for simulation in the box, or play on outside it -----
	Game.doDive = function(ti)
		if ti == nil then ti = Game.net.me end
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.guest()) and ti == Game.net.me then
			Game.sendEv("dv")
			return
		end
		if JS.t(Game.koMine(ti)) or (Game.state.goalTimer or NaN) > 0 then
			return
		end
		local p = Game.ctrls[JS.key(ti)]
		if not JS.t(p) or JS.t(p.off) or p.role == "GK" or Game.ball.owner ~= p or JS.t(p.trick) or (p.fallT or NaN) > 0 then
			return
		end
		local o = nil
		local od = 4.5
		for _, q in JS.each(Game.all) do
			if q.team ~= p.team and not JS.t(q.off) then
				local d = Game.dxz(q.pos, p.pos)
				if d < (od or NaN) then
					od = d
					o = q
				end
			end
		end
		if not JS.t(o) then
			o = Game.nearestTo(1 - p.team, p.pos, true)
			if not JS.t(o) then
				return
			end
		end
		p.fallT = 1.6
		p.stun = 1.6
		p.vel:multiplyScalar(0.3)
		p.kickCD = 1
		local gx = p.T.dir * Game.FL
		local inBox = math.abs(p.pos.x - gx) < 13 and math.abs(p.pos.z) < 15
		if math.random() < 0.5 then
			Game.foul(o, p, "trip")
			return
		end
		Game.ball.owner = nil
		Game.ball.vel:set(p.vel.x * 0.6, 0, p.vel.z * 0.6)
		if inBox then
			local x = Game.clamp(p.pos.x, -Game.FL + 1, Game.FL - 1)
			local z = Game.clamp(p.pos.z, -Game.FW + 1, Game.FW - 1)
			local card = "yellow"
			local second = false
			Game.state.fouls[JS.key(p.team)] += 1
			if JS.t(p.st) then
				p.st.fo += 1
			end
			Game.state.yel[JS.key(p.team)] += 1
			p.yc = JS.or_(p.yc, 0) + 1
			if (p.yc or NaN) >= 2 then
				card = "red"
				second = true
				Game.state.red[JS.key(p.team)] += 1
			end
			Game.evPush(JS.Object.assign({ ty = (if card == "red" then "2y" else "y"), t = p.team, dive = 1 }, Game.evWho(p)))
			if JS.t(p.st) then
				p.st.y += 1
				if JS.t(second) then
					p.st.r += 1
				end
			end
			if card == "red" then
				Game.sendOff(p)
			end
			Game.restart(1 - p.team, x, z, "Free kick")
			Game.updateBoard()
			Game.sfx.whistle(1)
			Game.banner((if JS.t(second) then "Second yellow" else "Yellow card"), JS.s(Game.tagOf(p)) .. " · " .. JS.s(Game.teams[JS.key(p.team)].name) .. " · simulation" .. (if JS.t(second) then " · sent off" else ""), (if JS.t(second) then "r" else "y"), 2.6)
			Game.commEv("foul", {
				o = JS.m.indexOf(Game.all, p),
				v = JS.m.indexOf(Game.all, o),
				card = (if JS.t(second) then "second" else "yellow"),
				pen = 0,
			})
		else
			Game.banner("Play on", "No foul · the referee waves it away", "", 1.5)
		end
	end
	
	Game.doTrick = function(ti)
		if ti == nil then ti = Game.net.me end
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.guest()) and ti == Game.net.me then
			Game.sendEv("b")
			return
		end
		if JS.t(Game.koMine(ti)) then
			return
		end
		local g = Game.gkHolding(ti)
		if JS.t(g) and JS.t(Game.isTricker(g)) then
			g.feet = true
			startTrick(g)
			return
		end
		local p = Game.ctrls[JS.key(ti)]
		if JS.t(Game.canTrick(p)) then
			startTrick(p)
		end
	end
	
	startTrick = function(p)
		local gx = p.T.dir * Game.FL
		local f = math.atan2(-p.pos.z * 0.6, gx - p.pos.x)
		local fx = math.cos(f)
		local fz = math.sin(f)
		local dg = JS.hypot(gx - p.pos.x, p.pos.z)
		local ahead = (gx - p.pos.x) * p.T.dir > 0
		local inBox = math.abs(p.pos.x - gx) < 13 and math.abs(p.pos.z) < 15
		local want = Game.trickKind(p)
		local kind = (if (want == "bike" or want == "volley") and dg < 38 and ahead then want else (if want == "hand" and inBox then "hand" else "flick"))
		local T1 = (if kind == "bike" then 0.95 else (if kind == "hand" then 0.9 else (if kind == "volley" then 0.85 else 0.78)))
		local S = Game.THREE.Vector3.new(p.pos.x - fx * 0.35, 0.25, p.pos.z - fz * 0.35)
		local E = (if kind == "bike" then Game.THREE.Vector3.new(p.pos.x + fx * 1.15, 1.55, p.pos.z + fz * 1.15) else (if kind == "volley" then Game.THREE.Vector3.new(p.pos.x + fx * 1.25, 0.75, p.pos.z + fz * 1.25) else (if kind == "hand" then Game.THREE.Vector3.new(p.pos.x + fx * 1.25, 2.45, p.pos.z + fz * 1.25) else Game.THREE.Vector3.new(p.pos.x + fx * 3.4, Game.BR, p.pos.z + fz * 3.4))))
		local r = math.random()
		local g = Game.trickOdds(p, kind)
		local out = (if kind == "hand" then (if r < (g or NaN) then "goal" else (if r < 0.6 then "miss" else "card")) else (if r < (g or NaN) then "goal" else "miss"))
		-- hand: 40% always seen by the referee
		p.trick = {
			t = 0,
			f = f,
			fx = fx,
			fz = fz,
			kind = kind,
			bike = kind == "bike",
			T1 = T1,
			S = S,
			E = E,
			out = out,
			goal = out == "goal",
			hit = false,
		}
		p.facing = f
		p.vel:set(0, 0, 0)
		Game.ball.owner = nil
		Game.ball.scripted = true
		Game.ball.vel:set(0, 0, 0)
		Game.state.lastTouch = p.team
		Game.state.lastKicker = p
		for _, q in JS.each(Game.all) do
			q.expect = 0
		end
		Game.sfx.kick(0.25)
		Game.commEv("trick", {
			p = JS.m.indexOf(Game.all, p),
			bike = (if kind == "bike" then 1 else 0),
			hand = (if kind == "hand" then 1 else 0),
			volley = (if kind == "volley" then 1 else 0),
		})
	end
	
	Game.clearTricks = function()
		for _, p in JS.each(Game.all) do
			p.trick = nil
			p.trickT = 0
		end
		Game.ball.scripted = false
	end
	
	Game.trickStep = function(p, dt)
		local k = p.trick
		k.t += dt
		local t = k.t
		if not JS.t(k.hit) then
			local u = Game.clamp(t / k.T1, 0, 1)
			local ap = (if k.kind == "bike" then 3.5 else (if k.kind == "hand" then 3.4 else (if k.kind == "volley" then 2.9 else 2.6)))
			local y0 = k.S.y
			local y1 = k.E.y
			Game.ball.pos:set(Game.lerp(k.S.x, k.E.x, u), Game.lerp(y0, y1, u) + 4 * (ap - math.max(y0, y1)) * u * (1 - u), Game.lerp(k.S.z, k.E.z, u))
			Game.ball.vel:set(0, 0, 0)
		end
		if k.kind == "flick" then
			-- rainbow flick only: run on to it and keep going
			p.facing = k.f
			local go = (if (t or NaN) > 0.2 then 5 else 0)
			p.vel:set(k.fx * go, 0, k.fz * go)
			if (t or NaN) >= (k.T1 or NaN) then
				Game.ball.scripted = false
				Game.ball.pos:copy(k.E)
				p.trick = nil
				Game.take(p)
				if p.role == "GK" then
					p.feet = true
					Game.setCtrl(p)
				end
			end
			return
		end
		if k.kind == "volley" then
			-- let it drop and hit it on the volley
			p.facing = k.f
			local mv = (if (t or NaN) > 0.25 and (t or NaN) < 0.65 then 1.5 else 0)
			p.vel:set(k.fx * mv, 0, k.fz * mv)
			if not JS.t(k.hit) and (t or NaN) >= (k.T1 or NaN) then
				k.hit = true
				Game.ball.scripted = false
				Game.ball.pos:copy(k.E)
				trickShot(p, k, 28)
				p.kickAnim = 0.35
			end
			if (t or NaN) >= 1.15 then
				p.trick = nil
				p.vel:set(0, 0, 0)
			end
			return
		end
		if k.kind == "hand" then
			-- run under it, leap, and punch it in
			p.facing = k.f
			local mv = (if (t or NaN) > 0.25 and (t or NaN) < 0.7 then 1.6 else 0)
			p.vel:set(k.fx * mv, 0, k.fz * mv)
			if not JS.t(k.hit) and (t or NaN) >= (k.T1 or NaN) then
				k.hit = true
				Game.ball.scripted = false
				Game.ball.pos:copy(k.E)
				if k.out == "card" then
					handballCall(p)
					return
				end
				trickShot(p, k, 22)
			end
			if (t or NaN) >= 1.5 then
				p.trick = nil
				p.vel:set(0, 0, 0)
			end
			return
		end
		-- bicycle: turn your back to goal under the dropping ball, then leap and hit it over your head
		local turn = Game.smooth(0.3, 0.72, t)
		p.facing = k.f + math.pi * turn
		local mv = (if (t or NaN) > 0.3 and (t or NaN) < 0.75 then 1.3 else 0)
		p.vel:set(k.fx * mv, 0, k.fz * mv)
		if not JS.t(k.hit) and (t or NaN) >= (k.T1 or NaN) then
			k.hit = true
			Game.ball.scripted = false
			Game.ball.pos:copy(k.E)
			trickShot(p, k, 30)
		end
		if (t or NaN) >= 2.1 then
			p.trick = nil
			p.vel:set(0, 0, 0)
			p.stun = 0
		end
	end
	
	-- the referee sees the hand: yellow card (a second one is a red), free kick to the defending team
	handballCall = function(p)
		local tm = 1 - p.team
		local x = Game.clamp(p.pos.x, -Game.FL + 1, Game.FL - 1)
		local z = Game.clamp(p.pos.z, -Game.FW + 1, Game.FW - 1)
		p.trick = nil
		p.trickT = 0
		Game.ball.scripted = false
		Game.ball.owner = nil
		Game.ball.vel:set(0, 0, 0)
		Game.ball.pos:set(x, Game.BR, z)
		Game.state.fouls[JS.key(p.team)] += 1
		Game.state.yel[JS.key(p.team)] += 1
		p.yc = JS.or_(p.yc, 0) + 1
		local second = false
		if (p.yc or NaN) >= 2 then
			second = true
			Game.state.red[JS.key(p.team)] += 1
			Game.sendOff(p)
		end
		Game.evPush(JS.Object.assign({ ty = (if JS.t(second) then "2y" else "y"), t = p.team, hand = 1 }, Game.evWho(p)))
		if JS.t(p.st) then
			p.st.y += 1
			p.st.fo += 1
			if JS.t(second) then
				p.st.r += 1
			end
		end
		Game.restart(tm, x, z, "Free kick")
		local who = JS.s(Game.tagOf(p)) .. " · " .. JS.s(Game.teams[JS.key(p.team)].name)
		Game.banner((if JS.t(second) then "Second yellow" else "Handball!"), (if JS.t(second) then who .. " is sent off · free kick to " .. JS.s(Game.teams[tm].name) else "Yellow card · " .. who), (if JS.t(second) then "r" else "y"), 2.6)
		Game.sfx.whistle(1)
		Game.commEv("foul", {
			o = JS.m.indexOf(Game.all, p),
			v = -1,
			card = (if JS.t(second) then "second" else "yellow"),
			pen = 0,
			hand = 1,
		})
	end
	
	trickShot = function(p, k, sp)
		local gx = p.T.dir * Game.FL
		local sg = (if math.random() < 0.5 then -1 else 1)
		local tz
		local ty
		if JS.t(k.goal) then
			tz = sg * Game.rand(1.4, Game.GW - 0.75)
			ty = (if k.kind == "hand" then Game.rand(0.4, 1.6) else Game.rand(0.8, 2.05))
		elseif math.random() < 0.6 then
			tz = sg * Game.rand(0, Game.GW)
			ty = Game.GH + Game.rand(1.2, 3)
		else
			tz = sg * (Game.GW + Game.rand(1.2, 3.5))
			ty = Game.rand(0.6, 1.8)
		end
		local tx = gx + p.T.dir * (if JS.t(k.goal) then 1.5 else 8)
		local dx = tx - Game.ball.pos.x
		local dz = tz - Game.ball.pos.z
		local d = JS.hypot(dx, dz)
		local tt = d / sp
		local vy = (ty - Game.ball.pos.y + Game.G / 2 * tt * tt) / tt
		-- misses land well behind the goal, not in the net
		Game.kick(p, dx / d * sp, vy, dz / d * sp, (if k.kind == "hand" then 0.6 else 1))
		p.kickAnim = 0
		Game.state.shots[JS.key(p.team)] += 1
		Game.state.lastShotT = Game.state.time
		if JS.t(k.goal) then
			Game.ball.gkTried = true
			Game.ball.sure = Game.state.time + tt + 0.4
		end
	end
	
	Game.manualSwitch = function(ti)
		if ti == nil then ti = Game.net.me end
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.guest()) and ti == Game.net.me then
			Game.sendEv("s")
			return
		end
		local c = Game.ctrls[JS.key(ti)]
		if JS.t(Game.fp.on) then
			Game.fpCall(c)
			return
		end
		if Game.ball.owner == c then
			return
		end
		local n = Game.nearestTo(ti, Game.ball.pos, true, c)
		if JS.t(n) then
			Game.setCtrl(n)
			JS.put(Game.swCD, ti, 1)
		end
	end
	
	-- Slide tackle: a lunge along the ground that pokes the ball away; a miss leaves the slider on the floor for a moment
	-- Corners: about ten a match. When fewer than that pace, shots and crosses that go behind take a deflection,
	-- and defenders under pressure in their own box clear it out of play.
	Game.cornersDue = function()
		if not JS.t(Game.state.matchLen) or JS.t(Game.state.pensOnly) then
			return 0
		end
		local c = (if JS.t(Game.state.corners) then Game.state.corners else JS.arr({ [0] = 0, 0 }, 2))
		return 11 * Game.clamp(Game.state.clock / Game.matchEnd(), 0, 1) - (c[0] + c[1])
	end
	
	-- Keeps the AI's fouls (about 16) on pace through the match.
	Game.paceEvents = function(dt)
		local o = Game.ball.owner
		if not JS.t(o) or JS.t(Game.inHands(o)) or JS.t(o.trick) or Game.state.mode ~= "play" or JS.t(Game.state.koLock) or (Game.state.goalTimer or NaN) > 0 then
			return
		end
		local D = Game.teams[1 - o.team]
		local d = nil
		local dd = 99
		for _, q in JS.each(D.players) do
			if JS.t(q.off) or q.role == "GK" or (q.stun or NaN) > 0 then
				continue
			end
			local x = Game.dxz(q.pos, o.pos)
			if x < (dd or NaN) then
				dd = x
				d = q
			end
		end
		if not JS.t(d) then
			return
		end
		-- the AI opponent (not a human) catches your man
		if d.team == 1 and not JS.t(Game.human[1]) and not JS.t(Game.isCtrl(d)) and (dd or NaN) < 1.7 and JS.t(Game.state.matchLen) then
			local due = 16 * Game.clamp(Game.state.clock / Game.state.matchLen, 0, 1) - JS.or_((if JS.t(Game.state.fouls) then Game.state.fouls[1] else Game.state.fouls), 0)
			if due > 0.7 and math.random() < dt * 1.3 * math.min(3, due) then
				Game.foul(d, o, (if math.random() < 0.15 then "behind" else "tackle"))
			end
		end
	end
	
	-- The AI opponent aims for about sixteen fouls a match: each challenge's foul chance drifts up when it is behind that pace and down when ahead
	Game.aiFoulChance = function(p, base)
		if p.team ~= 1 or JS.t(Game.human[1]) or not JS.t(Game.state.matchLen) then
			return base
		end
		local due = 16 * Game.clamp(Game.state.clock / Game.state.matchLen, 0, 1) - JS.or_((if JS.t(Game.state.fouls) then Game.state.fouls[1] else Game.state.fouls), 0)
		return Game.clamp(base * 1.5 + due * 0.18, 0.05, 0.92)
	end
	
	Game.slideTackle = function(p, iw)
		if JS.t(Game.state.koLock) then
			return false
		end
		if not JS.t(p) or p.role == "GK" or (p.slide or NaN) > 0 or (JS.or_(p.slideCD, 0) or NaN) > 0 or (p.stun or NaN) > 0 or Game.ball.owner == p or (Game.state.freeze or NaN) > 0 or (Game.state.goalTimer or NaN) > 0 then
			return false
		end
		local dx = (if JS.t(iw) then iw.x else 0)
		local dz = (if JS.t(iw) then iw.z else 0)
		if JS.hypot(dx, dz) < 0.2 then
			dx = math.cos(p.facing)
			dz = math.sin(p.facing)
		end
		local m = JS.hypot(dx, dz)
		dx /= m
		dz /= m
		local sp = math.max(JS.hypot(p.vel.x, p.vel.z), 6.5) + 3.8
		p.vel.x = dx * sp
		p.vel.z = dz * sp
		p.facing = math.atan2(dz, dx)
		p.slideDir = { x = dx, z = dz }
		p.slide = Game.SL
		p.slideCD = 1.4
		p.slideHit = false
		p.kickAnim = 0
		return true
	end
	
	Game.slideTick = function(p, dt)
		p.slide -= dt
		local k = math.exp(-2.6 * dt)
		p.vel.x *= k
		p.vel.z *= k
		local sd = (if JS.t(p.slideDir) then p.slideDir else { x = math.cos(p.facing), z = math.sin(p.facing) })
		if not JS.t(p.slideHit) then
			local fx = p.pos.x + sd.x * 0.6
			local fz = p.pos.z + sd.z * 0.6
			local o = Game.ball.owner
			if JS.hypot(Game.ball.pos.x - fx, Game.ball.pos.z - fz) < 1.05 and (Game.ball.pos.y or NaN) < 0.9 and not (JS.t(o) and o.team == p.team) then
				local behind = (if JS.t(o) then sd.x * math.cos(o.facing) + sd.z * math.sin(o.facing) > 0.5 else o)
				if JS.t(behind) and math.random() < (Game.aiFoulChance(p, 0.7) or NaN) then
					p.slideHit = "foul"
					Game.foul(p, o, "behind")
					return
				end
				if JS.t(o) and math.random() < (Game.aiFoulChance(p, 0.15) or NaN) then
					p.slideHit = "foul"
					Game.foul(p, o, "slide")
					return
				else
					p.slideHit = true
					if JS.t(o) then
						o.stun = math.max(o.stun, 0.8)
						o.kickCD = 0.7
					end
					Game.ball.owner = nil
					Game.ball.gkTried = false
					local bs = 6 + JS.hypot(p.vel.x, p.vel.z) * 0.4
					Game.ball.vel:set(sd.x * bs + Game.rand(-1, 1), 0.8, sd.z * bs + Game.rand(-1, 1))
					p.kickCD = 0.25
					Game.state.lastTouch = p.team
					Game.state.lastKicker = p
					for _, q in JS.each(Game.all) do
						q.expect = 0
					end
					Game.sfx.kick(0.45)
				end
			end
		end
		if not JS.t(p.slideHit) then
			local o = Game.ball.owner
			if JS.t(o) and o.team ~= p.team and Game.dxz(p.pos, o.pos) < 0.75 then
				if math.random() < (Game.aiFoulChance(p, 1) or NaN) then
					p.slideHit = "foul"
					Game.foul(p, o, "slide")
					return
				end
				p.slideHit = "miss"
			end
		end
		if (p.slide or NaN) <= 0 then
			p.slide = 0
			if p.slideHit ~= true then
				p.stun = math.max(p.stun, 0.5)
			end
		end
	end
	
	Game.doSlide = function(ti)
		if ti == nil then ti = Game.net.me end
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.guest()) and ti == Game.net.me then
			Game.sendEv("z")
			return
		end
		Game.slideTackle(Game.ctrls[JS.key(ti)], Game.teamInput(ti))
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.trickCode = function(k)
			return (if not JS.t(k) then 0 else (if k.kind == "bike" then 1 else (if k.kind == "hand" then 2 else (if k.kind == "volley" then 4 else 3))))
		end
		Game.SL = 0.55
	end
end
