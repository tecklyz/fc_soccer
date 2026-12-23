-- Made from src/match/ai.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	Game.accel = function(p, vx, vz, dt)
		local sm = Game.stamMul(p)
		vx *= sm
		vz *= sm
		local k = 1 - math.exp(-8 * dt)
		p.vel.x += (vx - p.vel.x) * k
		p.vel.z += (vz - p.vel.z) * k
	end
	
	Game.chaseBall = function(p, sp, dt)
		local d = Game.dxz(p.pos, Game.ball.pos)
		local t = math.min(0.7, d / math.max(sp, 1))
		Game.steer(p, Game.ball.pos.x + Game.ball.vel.x * t, Game.ball.pos.z + Game.ball.vel.z * t, sp, dt)
	end
	
	Game.aiOwner = function(p, sp, dt)
		local dir = p.T.dir
		p.hold += dt
		if (p.stepAnim or NaN) > ((if JS.t(Game.SK[JS.key(p.skK)]) then Game.SK[JS.key(p.skK)] else Game.SK.stepover).at or NaN) then
			local f = (if p.skK == "ballroll" then 2.2 else 0.25)
			Game.accel(p, math.cos(p.facing) * f, math.sin((if JS.t(f) then p.facing else 0)) * f, dt)
			return
		end
		if JS.t(Game.state.koLock) and Game.state.koLock.tk == p then
			Game.accel(p, 0, 0, dt)
			if (Game.state.freeze or NaN) <= 0 and (p.hold or NaN) > 1.8 then
				Game.koPass(p.team)
			end
			return
		end
		if (Game.state.freeze or NaN) > 0 or (Game.state.goalTimer or NaN) > 0 then
			Game.accel(p, 0, 0, dt)
			return
		end
		if JS.t(Game.inHands(p)) then
			Game.accel(p, 0, 0, dt)
			if JS.t(Game.human[JS.key(p.team)]) and not JS.t(Game.fp.on) then
				if (p.hold or NaN) > 7 then
					Game.gkAct(p.team, "kick")
				end
				return
			end
			if (p.hold or NaN) > 1.6 then
				local r = Game.bestPass(p, true)
				if JS.t(r) and Game.dxz(r.p.pos, p.pos) < 24 then
					Game.doPass(p, r.p)
				else
					local q = (if JS.t(r) then r.p else nil)
					Game.gkRelease(p, p.team, (if JS.t(q) then q.pos.x else p.pos.x + dir * 40), (if JS.t(q) then q.pos.z else Game.rand(-12, 12)), "kick")
				end
			end
			return
		end
		local gx = dir * Game.FL
		local dg = JS.hypot(gx - p.pos.x, p.pos.z)
		local opp = Game.nearestOpp(p)
		local press = (if JS.t(opp) then Game.dxz(opp.pos, p.pos) else 99)
		-- under pressure deep in his own box: put it out for a corner when the game is short of them
		do
			local own = -dir * Game.FL
			if math.abs(own - p.pos.x) < 17 and math.abs(p.pos.z) < 20 and press < 4.5 and (Game.cornersDue() or NaN) > 1 and math.random() < dt * 2.5 then
				local tz = JS.or_(math.sign(p.pos.z), 1) * Game.rand(9, Game.FW - 4)
				local tx = own - dir * 6
				local dx = tx - p.pos.x
				local dz = tz - p.pos.z
				local d = JS.or_(JS.hypot(dx, dz), 1)
				local sp2 = 22
				Game.kick(p, dx / d * sp2, Game.rand(3, 7), dz / d * sp2, 0.8)
				return
			end
		end
		if press < 2.4 and math.random() < dt * 1.2 and JS.t(Game.stepover(p)) then
			return
		end
		p.think -= dt
		if (p.think or NaN) <= 0 then
			p.think = 0.22 + math.random() * 0.22
			if dg < 24 and math.abs(p.pos.z) < 18 and math.random() < (if dg < 14 then 0.8 else 0.35) then
				local acc = (if p.team == 1 then Game.D.acc else 0.7)
				local gk = Game.teams[1 - p.team].players[0]
				local aimZ = (if (gk.pos.z or NaN) > 0 then -1 else 1) * Game.GW * Game.rand(0.5, 0.85)
				Game.shootAt(p, aimZ, Game.clamp(0.55 + dg / 45, 0.6, 0.92), (math.random() - 0.5) * (1 - acc) * 6 + (math.random() - 0.5) * dg * 0.03, (math.random() - 0.4) * (1 - acc) * 2)
				return
			end
			if press < 3.2 and math.random() < 0.55 then
				local r = Game.bestPass(p)
				if JS.t(r) then
					Game.doPass(p, r.p)
					return
				end
			end
			if (p.hold or NaN) > 2 and math.random() < 0.3 then
				local r = Game.bestPass(p)
				if JS.t(r) and (r.s or NaN) > 0.6 then
					Game.doPass(p, r.p)
					return
				end
			end
		end
		local tz = p.pos.z * 0.7
		if JS.t(opp) and press < 7 and (opp.pos.x - p.pos.x) * dir > -1 then
			local oz = opp.pos.z - p.pos.z
			tz = p.pos.z - math.sign((if JS.t(oz) then oz else math.random() - 0.5)) * 9
		end
		Game.steer(p, gx, Game.clamp(tz, -Game.FW + 3, Game.FW - 3), sp * 0.86, dt)
	end
	
	-- runs once, after every module has its functions
	return function()
	end
end
