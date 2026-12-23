-- Made from src/match/simulation.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local stepBall, dribble, pickup
	-- ----- Simulation -----
	Game.step = function(dt)
		Game.state.time += dt
		if not JS.t(Game.guest()) then
			Game.subQTick()
		end
		if Game.state.mode ~= "play" and Game.state.mode ~= "replay" then
			Game.gkReset()
		end
		if (Game.state.bannerT or NaN) > 0 then
			Game.state.bannerT -= dt
			if (Game.state.bannerT or NaN) <= 0 then
				Game.S_("#banner").classList.remove("on")
			end
		end
		if Game.state.mode == "trophy" then
			Game.trophyStep(dt)
			return
		end
		if Game.state.mode == "so" or Game.state.mode == "half" or Game.state.mode == "fk" or Game.state.mode == "replay" or Game.state.mode == "sp" or Game.state.mode == "var" or Game.state.mode == "subc" then
			if Game.state.mode == "replay" and JS.t(Game.state.replay) and JS.t(Game.state.replay.review) then
				Game.replayStep()
				return
			end
			if JS.t(Game.guest()) then
				Game.netFollow(dt)
				return
			end
			if JS.t(Game.net.on) then
				Game.netReadInput()
			end
			if Game.state.mode == "so" then
				Game.soStep(dt)
			elseif Game.state.mode == "fk" then
				Game.fkStep(dt)
			elseif Game.state.mode == "replay" then
				Game.replayStep()
			elseif Game.state.mode == "sp" then
				Game.spStep(dt)
			elseif Game.state.mode == "var" then
				Game.varStep(dt)
			elseif Game.state.mode == "subc" then
				Game.subcStep(dt)
			else
				Game.halfStep(dt)
			end
			if JS.t(Game.net.on) then
				Game.netSend(false)
			end
			return
		end
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.guest()) then
			Game.netFollow(dt)
			return
		end
		if JS.t(Game.net.on) then
			Game.netReadInput()
		end
		for _, p in JS.each(Game.all) do
			p.kickCD -= dt
			p.stun -= dt
			p.expect -= dt
			p.tackleCD -= dt
			p.kickAnim -= dt
			p.touchAnim = JS.or_(p.touchAnim, 0) - dt
			p.stepCD = JS.or_(p.stepCD, 0) - dt
			if (p.stepAnim or NaN) > 0 then
				p.stepAnim -= dt
				if not JS.t(p.stepDone) and (p.stepAnim or NaN) < ((if JS.t(Game.SK[JS.key(p.skK)]) then Game.SK[JS.key(p.skK)] else Game.SK.stepover).at or NaN) then
					Game.stepBurst(p)
				end
			end
			p.slideCD = JS.or_(p.slideCD, 0) - dt
			p.rush = JS.or_(p.rush, 0) - dt
			p.header = JS.or_(p.header, 0) - dt
			if (p.thr or NaN) > 0 then
				p.thr = math.max(0, p.thr - dt * 3)
			end
			p.rushCD = JS.or_(p.rushCD, 0) - dt
			if (p.slide or NaN) > 0 then
				Game.slideTick(p, dt)
			end
			if JS.t(p.celeb) then
				Game.celebStep(p, dt)
			end
			if JS.t(p.dive) then
				p.dive.t += dt
				if (p.dive.t or NaN) > 1.3 then
					p.dive = nil
				end
			end
		end
		if Game.state.mode ~= "play" then
			return
		end
		if JS.t(Game.state.koLock) and Game.ball.owner ~= Game.state.koLock.tk then
			Game.state.koLock = nil
		end
		Game.swCD[0] -= dt
		Game.swCD[1] -= dt
		Game.state.freeze -= dt
		if (Game.state.goalTimer or NaN) > 0 then
			Game.state.goalTimer -= dt
			if (Game.state.goalTimer or NaN) <= 0 then
				Game.startReplay(false)
				return
			end
		else
			Game.state.clock += dt
			if JS.t(Game.ball.owner) then
				Game.state.poss[JS.key(Game.ball.owner.team)] += dt
			end
			if not JS.t(Game.state.halfDone) and (Game.state.clock or NaN) >= Game.state.matchLen / 2 then
				Game.state.clock = Game.state.matchLen / 2
				Game.halftime()
				return
			end
			if (Game.state.clock or NaN) >= (Game.matchEnd() or NaN) then
				Game.state.clock = Game.matchEnd()
				Game.fullTime()
				return
			end
		end
		for _, ti in JS.each(JS.arr({ [0] = 0, 1 }, 2)) do
			JS.put(Game.ranks, ti, Game.teams[JS.key(ti)].players:filter(function(p) return p.role ~= "GK" and not JS.t(p.off) end):sort(function(a, b) return Game.dxz(a.pos, Game.ball.pos) - Game.dxz(b.pos, Game.ball.pos) end))
		end
		-- human-controlled players (you, plus your online opponent when hosting)
		for _, ti in JS.each(JS.arr({ [0] = 0, 1 }, 2)) do
			if not JS.t(Game.human[JS.key(ti)]) then
				continue
			end
			local c = Game.ctrls[JS.key(ti)]
			if (c.slide or NaN) > 0 or JS.t(c.celeb) then
				continue
			end
			if JS.t(Game.state.koLock) and Game.state.koLock.tk == c then
				Game.accel(c, 0, 0, dt)
				continue
			end
			if (not JS.t(Game.ball.owner) or Game.ball.owner.team ~= ti) and (Game.swCD[JS.key(ti)] or NaN) <= 0 and (c.expect or NaN) <= 0 then
				local r = Game.ranks[JS.key(ti)][0]
				if r ~= c and Game.dxz(c.pos, Game.ball.pos) > Game.dxz(r.pos, Game.ball.pos) + 3.5 then
					Game.setCtrl(r)
					JS.put(Game.swCD, ti, 0.8)
					c = Game.ctrls[JS.key(ti)]
				end
			end
			local iw = Game.teamInput(ti)
			local im = JS.hypot(iw.x, iw.z)
			local sprint = Game.teamSprint(ti)
			local sp = c.speed * (if JS.t(sprint) then 1.32 else 1) * (if Game.ball.owner == c then 0.93 else 1)
			if (c.stun or NaN) > 0 then
				sp *= 0.3
			end
			if (c.stepAnim or NaN) > ((if JS.t(Game.SK[JS.key(c.skK)]) then Game.SK[JS.key(c.skK)] else Game.SK.stepover).at or NaN) then
				sp *= (if c.skK == "ballroll" then 0.5 else 0.12)
			end
			if im > 0.1 then
				Game.accel(c, iw.x * sp, iw.z * sp, dt)
			elseif (c.expect or NaN) > 0 and not JS.t(Game.ball.owner) then
				Game.chaseBall(c, sp, dt)
			else
				Game.accel(c, 0, 0, dt)
			end
		end
		if (Game.state.charge or NaN) >= 0 then
			Game.state.charge += dt / 1.05
			Game.S_("#powerFill").style.width = JS.s(math.min(100, Game.state.charge * 100)) .. "%"
			if (Game.state.charge or NaN) >= 1.12 then
				Game.releaseCharge()
			end
		end
		if JS.t(Game.state.offs) then
			Game.offsideWatch()
			if Game.state.mode ~= "play" then
				return
			end
		end
		for _, p in JS.each(Game.all) do
			if not JS.t(Game.isCtrl(p)) and not JS.t(p.trick) then
				Game.aiPlayer(p, dt)
			elseif p.role == "GK" then
				p.gkP = nil
				p.save = p.gkP
				p.square = p.save
			end
		end
		-- he plays it with his feet
		Game.paceEvents(dt)
		Game.stamTick(dt)
		for _, ti in JS.each(JS.arr({ [0] = 0, 1 }, 2)) do
			local c = Game.ctrls[JS.key(ti)]
			if JS.t(c) and c.role == "GK" and JS.t(Game.human[JS.key(ti)]) and Game.ball.owner ~= c then
				local n = Game.nearestTo(ti, Game.ball.pos, true)
				if JS.t(n) then
					JS.put(Game.ctrls, ti, n)
					if ti == Game.net.me then
						Game.assignCtrl(n)
						Game.S_("#ctrlNum").textContent = Game.tagOf(n)
					end
				end
			end
		end
		for _, p in JS.each(Game.all) do
			if JS.t(p.trick) then
				Game.trickStep(p, dt)
				p.trickT = (if JS.t(p.trick) then p.trick.t else 0)
				p.trickB = Game.trickCode(p.trick)
			else
				p.trickT = 0
			end
		end
		-- AI tackles
		local o = Game.ball.owner
		if JS.t(o) and o.role ~= "GK" and (Game.state.freeze or NaN) <= 0 and (Game.state.goalTimer or NaN) <= 0 and not JS.t(Game.state.koLock) then
			for _, p in JS.each(Game.teams[1 - o.team].players) do
				if JS.t(Game.isCtrl(p)) or (p.stun or NaN) > 0 or p.role == "GK" or JS.t(p.off) or (p.slide or NaN) > 0 then
					continue
				end
				if Game.dxz(p.pos, o.pos) < 1.25 then
					local rate = (if p.team == 1 and not JS.t(Game.net.on) then Game.D.tackle else 1) * (if JS.t(Game.isCtrl(o)) and JS.t(Game.teamSprint(o.team)) then 1.3 else 1)
					if math.random() < rate * dt then
						if math.random() < (Game.aiFoulChance(p, 0.1) or NaN) then
							Game.foul(p, o, "tackle")
						else
							Game.steal(p)
						end
						break
					end
				end
			end
		end
		if Game.state.mode ~= "play" then
			return
		end
		-- integrate players
		for _, p in JS.each(Game.all) do
			if JS.t(p.off) then
				continue
			end
			p.pos:addScaledVector(p.vel, dt)
			p.pos.x = Game.clamp(p.pos.x, -Game.FL - 3, Game.FL + 3)
			p.pos.z = Game.clamp(p.pos.z, -Game.FW - 2.5, Game.FW + 2.5)
			local s = JS.hypot(p.vel.x, p.vel.z)
			if JS.t(Game.fp.now) and p == Game.fp.me and not JS.t(p.trick) and not ((p.slide or NaN) > 0) and not ((p.stepAnim or NaN) > 0) then
				p.facing = Game.lerpAngle(p.facing, Game.fp.yaw, 1 - math.exp(-18 * dt))
			elseif s > 0.6 and not JS.t(p.square) then
				p.facing = Game.lerpAngle(p.facing, math.atan2(p.vel.z, p.vel.x), 1 - math.exp(-(if JS.t(Game.isCtrl(p)) then 14 else 9) * dt))
			end
		end
		Game.separate()
		-- kick-off: the other team stays 10 yards back until the ball is played
		if JS.t(Game.state.koLock) then
			for _, p in JS.each(Game.teams[1 - Game.state.koLock.tm].players) do
				if JS.t(p.off) then
					continue
				end
				local dx = p.pos.x - Game.ball.pos.x
				local dz = p.pos.z - Game.ball.pos.z
				local d = JS.hypot(dx, dz)
				if d < (Game.R10 or NaN) then
					if d > 0.01 then
						p.pos.x = Game.ball.pos.x + dx / d * Game.R10
						p.pos.z = Game.ball.pos.z + dz / d * Game.R10
					else
						p.pos.x = Game.ball.pos.x - p.T.dir * Game.R10
					end
				end
			end
		end
		stepBall(dt)
		if JS.t(Game.net.on) then
			Game.netSend(false)
		end
	end
	
	-- players can't stand inside each other
	Game.separate = function()
		for i = 0, JS.len(Game.all) - 1 do
			for j = i + 1, JS.len(Game.all) - 1 do
				local a = Game.all[i]
				local b = Game.all[j]
				local dx = b.pos.x - a.pos.x
				local dz = b.pos.z - a.pos.z
				local d = JS.hypot(dx, dz)
				if d < 0.85 and d > 0 and not JS.t(a.off) and not JS.t(b.off) then
					local k = (0.85 - d) / 2 / d
					a.pos.x -= dx * k
					a.pos.z -= dz * k
					b.pos.x += dx * k
					b.pos.z += dz * k
				end
			end
		end
	end
	
	-- a ball nobody will fetch (after a goal or a missed penalty) stops at the boards instead of rolling away for ever
	Game.ballBarrier = function()
		local X = Game.FL + 8
		local Z = Game.FW + 6
		if math.abs(Game.ball.pos.x) > X then
			Game.ball.pos.x = Game.clamp(Game.ball.pos.x, -X, X)
			Game.ball.vel.x *= -0.2
		end
		if math.abs(Game.ball.pos.z) > Z then
			Game.ball.pos.z = Game.clamp(Game.ball.pos.z, -Z, Z)
			Game.ball.vel.z *= -0.2
		end
	end
	
	stepBall = function(dt)
		local prev = Game.ball.pos:clone()
		if JS.t(Game.ball.scripted) then
			return
		end
		if JS.t(Game.inHands(Game.ball.owner)) then
			Game.gkHoldBall(Game.ball.owner)
			Game.ball.vel:set(0, 0, 0)
			return
		end
		if JS.t(Game.ball.owner) and JS.t(Game.skillBall(Game.ball.owner)) then
			return
		end
		if JS.t(Game.ball.owner) then
			dribble(Game.ball.owner, dt)
		end
		-- fast shots move in small steps so they can't skip through a post or the crossbar between frames
		do
			local ns = math.max(1, math.min(12, math.ceil(Game.ball.vel:length() * dt / 0.1)))
			local h = dt / ns
			local si = 0
			local _t1 = false
			while true do
				if _t1 then
					si += 1
				end
				_t1 = true
				if not ((si or NaN) < (ns or NaN)) then break end
				Game.ball.vel.y -= Game.G * h
				Game.ball.pos:addScaledVector(Game.ball.vel, h)
				if (Game.ball.pos.y or NaN) < (Game.BR or NaN) then
					Game.ball.pos.y = Game.BR
					Game.ball.vel.y = (if (Game.ball.vel.y or NaN) < -1.5 then -Game.ball.vel.y * 0.55 else 0)
				end
				local ground = (Game.ball.pos.y or NaN) <= Game.BR + 0.02
				local f = math.exp(-(if ground then (if JS.t(Game.ball.owner) then 1.9 else 0.85) else 0.06) * h)
				Game.ball.vel.x *= f
				Game.ball.vel.z *= f
				if ground and JS.hypot(Game.ball.vel.x, Game.ball.vel.z) < 0.15 then
					Game.ball.vel.x = 0
					Game.ball.vel.z = 0
				end
				-- posts & bar
				for _, s in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
					if (Game.ball.pos.y or NaN) < (Game.GH or NaN) then
						for _, zp in JS.each(JS.arr({ [0] = -Game.GW, Game.GW }, 2)) do
							local dx = Game.ball.pos.x - s * Game.FL
							local dz = Game.ball.pos.z - zp
							local d = JS.hypot(dx, dz)
							if d < Game.BR + 0.1 and d > 0 then
								local nx = dx / d
								local nz = dz / d
								local vn = Game.ball.vel.x * nx + Game.ball.vel.z * nz
								if vn < 0 then
									Game.ball.vel.x -= 1.8 * vn * nx
									Game.ball.vel.z -= 1.8 * vn * nz
									Game.sfx.kick(0.6)
								end
								Game.ball.pos.x = s * Game.FL + nx * (Game.BR + 0.1)
								Game.ball.pos.z = zp + nz * (Game.BR + 0.1)
							end
						end
					end
					if math.abs(Game.ball.pos.z) < (Game.GW or NaN) then
						local dx = Game.ball.pos.x - s * Game.FL
						local dy = Game.ball.pos.y - Game.GH
						local d = JS.hypot(dx, dy)
						if d < Game.BR + 0.1 and d > 0 then
							local nx = dx / d
							local ny = dy / d
							local vn = Game.ball.vel.x * nx + Game.ball.vel.y * ny
							if vn < 0 then
								Game.ball.vel.x -= 1.8 * vn * nx
								Game.ball.vel.y -= 1.8 * vn * ny
								Game.sfx.kick(0.8)
								if vn < -6 and (Game.state.goalTimer or NaN) <= 0 then
									Game.banner("Off the bar!", "", "", 1.2)
									Game.commEv("wood", { bar = 1 })
								end
							end
							Game.ball.pos.x = s * Game.FL + nx * (Game.BR + 0.1)
							Game.ball.pos.y = Game.GH + ny * (Game.BR + 0.1)
						end
					end
				end
			end
		end
		-- spin
		local sv = JS.hypot(Game.ball.vel.x, Game.ball.vel.z)
		if sv > 0.05 then
			Game.ballMesh:rotateOnWorldAxis(Game.THREE.Vector3.new(Game.ball.vel.z / sv, 0, -Game.ball.vel.x / sv), sv * dt / Game.BR)
		end
		-- inside the net
		-- only a ball that crossed the line under the bar and between the posts is in the net (not one that flew over)
		if math.abs(Game.ball.pos.x) <= (Game.FL or NaN) then
			Game.ball.netIn = false
		end
		local inNet = math.abs(Game.ball.pos.x) > (Game.FL or NaN) and math.abs(Game.ball.pos.z) < Game.GW + 0.2 and math.abs(prev.x) <= Game.FL + 2.2 and (if JS.t(Game.ball.netIn) then Game.ball.netIn else math.abs(prev.x) <= (Game.FL or NaN) and math.abs(prev.z) < (Game.GW or NaN) and (prev.y or NaN) < (Game.GH or NaN))
		if JS.t(inNet) then
			Game.ball.netIn = true
			local s = math.sign(Game.ball.pos.x)
			if math.abs(Game.ball.pos.x) > Game.FL + 1.9 then
				Game.ball.pos.x = s * (Game.FL + 1.9)
				Game.ball.vel.x *= -0.15
				Game.ball.vel.z *= 0.5
			end
			if math.abs(Game.ball.pos.z) > Game.GW - 0.15 then
				Game.ball.pos.z = math.sign(Game.ball.pos.z) * (Game.GW - 0.15)
				Game.ball.vel.z *= -0.2
			end
			if (Game.ball.pos.y or NaN) > Game.GH - 0.2 then
				Game.ball.pos.y = Game.GH - 0.2
				Game.ball.vel.y = math.min(0, Game.ball.vel.y)
			end
			if (Game.state.goalTimer or NaN) <= 0 and math.abs(Game.ball.pos.x) > Game.FL + Game.BR then
				Game.goal((if s > 0 then 0 else 1))
			end
			return
		end
		if (Game.state.goalTimer or NaN) > 0 then
			Game.ballBarrier()
		end
		if (Game.state.goalTimer or NaN) > 0 or JS.t(Game.ball.scripted) then
			return
		end
		if JS.t(Game.ball.owner) and math.abs(Game.ball.pos.z) < Game.FW + Game.BR and math.abs(Game.ball.pos.x) < Game.FL + Game.BR then
			return
		end
		-- out of play
		if math.abs(Game.ball.pos.z) > Game.FW + Game.BR then
			local ti = 1 - Game.state.lastTouch
			Game.restart(ti, Game.clamp(Game.ball.pos.x, -Game.FL + 1, Game.FL - 1), math.sign(Game.ball.pos.z) * (Game.FW - 0.3), "Throw-in")
			return
		end
		if math.abs(Game.ball.pos.x) > Game.FL + Game.BR then
			local s = math.sign(Game.ball.pos.x)
			local def = (if s > 0 then 1 else 0)
			if Game.state.lastTouch ~= def and Game.state.time - (if Game.state.lastShotT ~= nil then Game.state.lastShotT else -99) < 3.5 and JS.t(Game.state.lastKicker) then
				Game.commEv("miss", {
					p = JS.m.indexOf(Game.all, Game.state.lastKicker),
					over = (if (Game.ball.pos.y or NaN) > (Game.GH or NaN) then 1 else 0),
				})
			end
			local defl = false
			if Game.state.lastTouch ~= def and (Game.cornersDue() or NaN) > 0.4 and math.abs(Game.ball.pos.z) < Game.FW * 0.85 and math.random() < 0.85 then
				defl = true
				Game.banner("Deflected", "Off a defender and behind", "", 1.2)
			end
			if Game.state.lastTouch ~= def and not JS.t(defl) then
				Game.restart(def, s * (Game.FL - 5), 0, "Goal kick")
			else
				Game.restart(1 - def, s * (Game.FL - 0.6), math.sign(JS.or_(Game.ball.pos.z, 1)) * (Game.FW - 0.6), "Corner")
			end
			return
		end
		pickup()
	end
	
	-- The player on the ball knocks it a little ahead with the foot that is swinging forward, runs onto it and touches it again.
	dribble = function(p, dt)
		p.touchCD = JS.or_(p.touchCD, 0) - dt
		local fx = math.cos(p.facing)
		local fz = math.sin(p.facing)
		local spd = JS.hypot(p.vel.x, p.vel.z)
		local me = Game.isCtrl(p)
		local rx = Game.ball.pos.x - p.pos.x
		local rz = Game.ball.pos.z - p.pos.z
		local dist = JS.or_(JS.hypot(rx, rz), 0.001)
		if dist > 4 or (Game.ball.pos.y or NaN) > 1.4 then
			Game.ball.owner = nil
			return
		end
		if spd < 1.4 then
			-- shielding or standing: roll it under the sole and keep it at the feet
			local tx = p.pos.x + fx * 0.5
			local tz = p.pos.z + fz * 0.5
			local k = math.min(1, dt * 6)
			Game.ball.vel.x += ((tx - Game.ball.pos.x) * 4 - Game.ball.vel.x) * k
			Game.ball.vel.z += ((tz - Game.ball.pos.z) * 4 - Game.ball.vel.z) * k
			if dist > 0.9 and (p.touchCD or NaN) <= 0 then
				p.touchCD = 0.35
				p.touchAnim = 0.22
				p.touchFoot = (if math.cos(p.phase) > 0 then 0 else 1)
			end
			return
		end
		local sprint = (if JS.t(me) then Game.teamSprint(p.team) else me)
		local dx = p.vel.x / spd
		local dz = p.vel.z / spd
		local lead = rx * dx + rz * dz
		local cosA = lead / dist
		-- close control: the ball is steered back into the runner's path between touches (harder pull when it drifts or he turns)
		local tx = p.pos.x + dx * (0.6 + 0.04 * spd)
		local tz = p.pos.z + dz * (0.6 + 0.04 * spd)
		local want = { x = p.vel.x + (tx - Game.ball.pos.x) * 3, z = p.vel.z + (tz - Game.ball.pos.z) * 3 }
		local pull = (if JS.t(me) then 2.4 else 1.8) + (if dist > 1.1 then 5 else 0) + (if cosA < 0.7 then 4 else 0)
		local k = math.min(1, dt * pull)
		Game.ball.vel.x += (want.x - Game.ball.vel.x) * k
		Game.ball.vel.z += (want.z - Game.ball.vel.z) * k
		-- touches: when he catches up with it, or straight away when he cuts in a new direction
		local turning = cosA < 0.75 and dist < 1.8 and (p.touchCD or NaN) < 0.2
		if (p.touchCD or NaN) <= 0 and dist < 1.3 and lead < 0.55 + 0.04 * spd or turning then
			local push = spd + (if JS.t(sprint) then 1.9 else 1.3) + math.random() * 0.3
			local side = (math.random() - 0.5) * 0.2
			Game.ball.vel.x = dx * push - dz * side
			Game.ball.vel.z = dz * push + dx * side
			Game.ball.vel.y = 0
			if lead < 0.25 or turning then
				Game.ball.pos.x = p.pos.x + dx * 0.45
				Game.ball.pos.z = p.pos.z + dz * 0.45
			end
			p.touchCD = (if JS.t(sprint) then 0.34 else 0.3)
			p.touchAnim = 0.22
			p.touchFoot = (if math.cos(p.phase) > 0 then 0 else 1)
			Game.state.lastTouch = p.team
		end
	end
	
	pickup = function()
		if JS.t(Game.ball.sure) and (Game.state.time or NaN) < (Game.ball.sure or NaN) then
			return
		end
		if JS.t(Game.ball.owner) then
			return
		end
		local bs = Game.ball.vel:length()
		local best = nil
		local bd = 1000000000
		for _, p in JS.each(Game.all) do
			if (p.kickCD or NaN) > 0 or (p.stun or NaN) > 0 or (p.slide or NaN) > 0 or JS.t(p.off) then
				continue
			end
			if JS.t(p.save) then
				continue
			end
			-- his hands decide (match/keeper.js)
			-- a keeper walks onto slow balls; quick ones have to be saved
			local box = p.role == "GK" and Game.gkInBox(p)
			if JS.t(box) and (bs or NaN) > 11 then
				continue
			end
			local reach = (if JS.t(box) then 0.95 else 1.05)
			local hmax = (if JS.t(box) then 1.9 else 1.15)
			local d = Game.dxz(p.pos, Game.ball.pos)
			if d < reach and (Game.ball.pos.y or NaN) < hmax and d < (bd or NaN) then
				bd = d
				best = p
			end
		end
		if not JS.t(best) then
			return
		end
		Game.take(best)
		if JS.t(Game.inHands(best)) and Game.ball.owner == best then
			Game.gkScoop(best)
		end
	end
	
	-- runs once, after every module has its functions
	return function()
	end
end
