-- Made from src/match/goalkeeper.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local gkAimTarget
	-- ----- Goalkeeper: hold, throw, dropkick, rush -----
	gkAimTarget = function(gk, ti, far)
		local iw = Game.teamInput(ti)
		local ax = iw.x
		local az = iw.z
		if JS.hypot(ax, az) < 0.2 then
			ax = gk.T.dir
			az = 0
		end
		local m = JS.hypot(ax, az)
		ax /= m
		az /= m
		local ideal = (if JS.t(far) then 34 else 14)
		local best = nil
		local bs = -1000000000
		for _, q in JS.each(Game.teams[JS.key(ti)].players) do
			if q == gk or JS.t(q.off) then
				continue
			end
			local dx = q.pos.x - gk.pos.x
			local dz = q.pos.z - gk.pos.z
			local d = JS.or_(JS.hypot(dx, dz), 1)
			local k = (dx * ax + dz * az) / d
			if k < 0.3 or d < 5 then
				continue
			end
			local sc = k * 1.4 - math.abs(d - ideal) / 30
			if sc > (bs or NaN) then
				bs = sc
				best = q
			end
		end
		return best
	end
	
	-- Throw rolls it along the ground; dropkick drops it from the hands and volleys it high to land on the target
	Game.gkRelease = function(gk, ti, tx, tz, kind)
		tx = Game.clamp(tx, -Game.FL + 1, Game.FL - 1)
		tz = Game.clamp(tz, -Game.FW + 1, Game.FW - 1)
		local recv = nil
		local rd = 1000000000
		for _, q in JS.each(Game.teams[JS.key(ti)].players) do
			if q == gk or JS.t(q.off) or q.role == "GK" then
				continue
			end
			local d = JS.hypot(q.pos.x - tx, q.pos.z - tz)
			if d < (rd or NaN) then
				rd = d
				recv = q
			end
		end
		do
			local e = (1 - Game.trK(gk)) * math.min(6, JS.hypot(tx - gk.pos.x, tz - gk.pos.z) * 0.09)
			tx = Game.clamp(tx + Game.rand(-e, e), -Game.FL + 1, Game.FL - 1)
			tz = Game.clamp(tz + Game.rand(-e, e), -Game.FW + 1, Game.FW - 1)
		end
		gk.facing = math.atan2(tz - gk.pos.z, tx - gk.pos.x)
		Game.ball.pos:set(gk.pos.x + math.cos(gk.facing) * 0.5, (if kind == "kick" then 0.5 else Game.BR), gk.pos.z + math.sin(gk.facing) * 0.5)
		local dx = tx - Game.ball.pos.x
		local dz = tz - Game.ball.pos.z
		local d = math.max(2, JS.hypot(dx, dz))
		if kind == "kick" then
			local tt = Game.clamp(0.7 + d * 0.025, 0.9, 2.2)
			local hs = d / tt
			Game.kick(gk, dx / d * hs, (Game.BR - Game.ball.pos.y + Game.G * tt * tt / 2) / tt, dz / d * hs, 0.7)
		else
			local sp = Game.clamp(5 + d * 0.85, 9, 24)
			Game.kick(gk, dx / d * sp, 0.6, dz / d * sp, 0.25)
		end
		gk.kickCD = 0.8
		Game.ball.gkTried = true
		if JS.t(recv) then
			recv.expect = 2.6
			if JS.t(Game.human[JS.key(recv.team)]) then
				Game.setCtrl(recv)
			end
		end
	end
	
	Game.gkAct = function(ti, kind, tx, tz)
		local gk = Game.gkHolding(ti)
		if not JS.t(gk) or JS.t(gk.save) or (Game.state.freeze or NaN) > 0 or (Game.state.goalTimer or NaN) > 0 then
			return false
		end
		if tx == nil then
			local q = gkAimTarget(gk, ti, kind == "kick")
			if JS.t(q) then
				local lead = q.pos:clone():addScaledVector(q.vel, (if kind == "kick" then 1 else 0.4))
				tx = lead.x
				tz = lead.z
			else
				tx = gk.pos.x + gk.T.dir * (if kind == "kick" then 40 else 15)
				tz = gk.pos.z
			end
		end
		if not JS.t(kind) then
			kind = (if JS.hypot(tx - gk.pos.x, tz - gk.pos.z) > 24 then "kick" else "throw")
		end
		Game.gkRelease(gk, ti, tx, tz, kind)
		return true
	end
	
	-- R: your keeper charges out at the ball carrier to win it
	Game.gkRush = function(ti)
		if ti == nil then ti = Game.net.me end
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.guest()) and ti == Game.net.me then
			Game.sendEv("r")
			return
		end
		local gk = Game.teams[JS.key(ti)].players[0]
		if not JS.t(gk) or JS.t(gk.off) or Game.ball.owner == gk or (gk.rush or NaN) > 0 then
			return
		end
		local o = Game.ball.owner
		if JS.t(o) and o.team == ti then
			if ti == Game.net.me then
				Game.banner("", "Keeper rush is for defending", "", 1)
			end
			return
		end
		gk.rush = 4
		gk.rushAtt = 0
		gk.stun = 0
		Game.banner("", "Keeper rush!", "l", 0.9)
	end
	
	Game.aiGK = function(p, sp, dt)
		if (p.rush or NaN) > 0 then
			local o = Game.ball.owner
			local ownGx = -p.T.dir * Game.FL
			if JS.t(o) and o.team == p.team or math.abs(Game.ball.pos.x - ownGx) > 58 or not JS.t(o) and JS.hypot(Game.ball.vel.x, Game.ball.vel.z) > 12 then
				p.rush = 0
			else
				Game.steer(p, Game.ball.pos.x, Game.ball.pos.z, sp * (1.45 + 0.35 * Game.trK(p)), dt)
				if JS.t(o) and Game.dxz(p.pos, Game.ball.pos) < 2.3 then
					p.rush = 0
					Game.smother(p, true)
				end
				return
			end
		end
		Game.gkThink(p, sp, dt)
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.gkHolding = function(ti)
			local o = Game.ball.owner
			return (if JS.t(Game.inHands(o)) and o.team == ti and JS.t(Game.human[JS.key(ti)]) and not JS.t(Game.fp.on) then o else nil)
		end
	end
end
