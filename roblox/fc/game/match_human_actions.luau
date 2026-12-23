-- Made from src/match/human-actions.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local nearBall
	-- ----- Human actions -----
	Game.inputWorld = function()
		local sx = (if JS.t(Game.keys.KeyD) or JS.t(Game.keys.ArrowRight) then 1 else 0) - (if JS.t(Game.keys.KeyA) or JS.t(Game.keys.ArrowLeft) then 1 else 0) + Game.joy.x
		local sy = (if JS.t(Game.keys.KeyW) or JS.t(Game.keys.ArrowUp) then 1 else 0) - (if JS.t(Game.keys.KeyS) or JS.t(Game.keys.ArrowDown) then 1 else 0) + Game.joy.y
		local m = JS.hypot(sx, sy)
		if m > 1 then
			sx /= m
			sy /= m
		end
		if JS.t(Game.fp.now) then
			return Game.fpInput(sx, sy)
		end
		-- the other side's set piece: the camera is behind the ball, so up is away from the camera
		local V = (if Game.state.mode == "sp" and (if Game.state.sp ~= nil then Game.state.sp.tm else nil) ~= Game.net.me then (if Game.state.sp ~= nil then Game.state.sp.L else nil) else (if Game.state.mode == "fk" and (if Game.state.fk ~= nil then Game.state.fk.tm else nil) ~= Game.net.me then (if Game.state.fk ~= nil then Game.state.fk.A else nil) else nil))
		if JS.t(V) then
			return { x = V.x * sy - V.z * sx, z = V.z * sy + V.x * sx }
		end
		local fl = (if JS.t(Game.net.on) and not JS.t(Game.net.host) then -1 else 1)
		return (if Game.camMode == "side" then { x = sx * fl, z = -sy * fl } else { x = sy * fl, z = sx * fl })
	end
	
	Game.playing = function() return Game.state.mode == "play" end
	
	nearBall = function(p, r)
		if r == nil then r = 2.2 end
		return Game.dxz(p.pos, Game.ball.pos) < (r or NaN) and (Game.ball.pos.y or NaN) < 1.6
	end
	
	Game.actionPass = function(ti)
		if ti == nil then ti = Game.net.me end
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.guest()) and ti == Game.net.me then
			Game.sendEv("p")
			return
		end
		if JS.t(Game.gkAct(ti, "throw")) then
			return
		end
		if JS.t(Game.koMine(ti)) then
			Game.koPass(ti)
			return
		end
		local c = Game.ctrls[JS.key(ti)]
		if Game.ball.owner == c or not JS.t(Game.ball.owner) and JS.t(nearBall(c)) and (c.kickCD or NaN) <= 0 then
			local iw = Game.fpAim(Game.teamInput(ti))
			local ax = iw.x
			local az = iw.z
			if JS.hypot(ax, az) < 0.2 then
				ax = math.cos(c.facing)
				az = math.sin(c.facing)
			end
			local m = JS.hypot(ax, az)
			ax /= m
			az /= m
			local best = nil
			local bs = -1000000000
			for _, q in JS.each(Game.teams[JS.key(ti)].players) do
				if q == c or JS.t(q.off) then
					continue
				end
				local dx = q.pos.x - c.pos.x
				local dz = q.pos.z - c.pos.z
				local d = JS.or_(JS.hypot(dx, dz), 1)
				local k = (dx * ax + dz * az) / d
				if k < 0.35 then
					continue
				end
				local sc = k * 1.6 - d / 55 - (if q.role == "GK" then 0.6 else 0)
				if sc > (bs or NaN) then
					bs = sc
					best = q
				end
			end
			if not JS.t(best) then
				best = JS.opt(Game.bestPass(c, true), function(_t5)
					return _t5.p
				end)
			end
			if JS.t(best) then
				Game.doPass(c, best)
			else
				Game.kick(c, ax * 16, 0.6, az * 16, 0.3)
			end
		elseif JS.t(Game.ball.owner) and Game.ball.owner.team ~= ti then
			Game.tryTackle(c)
		elseif JS.t(Game.fp.on) then
			Game.fpCall(c)
		end
	end
	
	-- Lob pass: chipped over defenders to a teammate further away in the direction you aim
	Game.actionLob = function(ti)
		if ti == nil then ti = Game.net.me end
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.guest()) and ti == Game.net.me then
			Game.sendEv("e")
			return
		end
		if JS.t(Game.gkAct(ti, "kick")) then
			return
		end
		if JS.t(Game.koMine(ti)) then
			return
		end
		local c = Game.ctrls[JS.key(ti)]
		if not (Game.ball.owner == c or not JS.t(Game.ball.owner) and JS.t(nearBall(c)) and (c.kickCD or NaN) <= 0) then
			return
		end
		local iw = Game.fpAim(Game.teamInput(ti))
		local ax = iw.x
		local az = iw.z
		if JS.hypot(ax, az) < 0.2 then
			ax = math.cos(c.facing)
			az = math.sin(c.facing)
		end
		local m = JS.hypot(ax, az)
		ax /= m
		az /= m
		local best = nil
		local bs = -1000000000
		for _, q in JS.each(Game.teams[JS.key(ti)].players) do
			if q == c or JS.t(q.off) or q.role == "GK" then
				continue
			end
			local dx = q.pos.x - c.pos.x
			local dz = q.pos.z - c.pos.z
			local d = JS.or_(JS.hypot(dx, dz), 1)
			local k = (dx * ax + dz * az) / d
			if k < 0.35 or d < 6 then
				continue
			end
			local sc = k * 1.6 - math.abs(d - 22) / 40
			if sc > (bs or NaN) then
				bs = sc
				best = q
			end
		end
		local tx
		local tz
		if JS.t(best) then
			local lead = best.pos:clone():addScaledVector(best.vel, 0.9)
			tx = lead.x + ax * 1.5
			tz = lead.z + az * 1.5
		else
			tx = c.pos.x + ax * 20
			tz = c.pos.z + az * 20
		end
		tx = Game.clamp(tx, -Game.FL + 1, Game.FL - 1)
		tz = Game.clamp(tz, -Game.FW + 1, Game.FW - 1)
		local dx = tx - Game.ball.pos.x
		local dz = tz - Game.ball.pos.z
		local d = math.max(2, JS.hypot(dx, dz))
		local tt = Game.clamp(0.6 + d * 0.03, 0.75, 1.7)
		local hs = d / tt
		Game.kick(c, dx / d * hs, Game.G * tt / 2, dz / d * hs, 0.45)
		if JS.t(best) then
			best.expect = 2.4
			if JS.t(Game.human[JS.key(best.team)]) then
				Game.setCtrl(best)
			end
		end
	end
	
	-- Kick-off rule: the taker can't run, shoot or dribble; his first touch has to be a pass back to a teammate
	Game.koPass = function(ti)
		local ko = Game.state.koLock
		local c = (if JS.t(ko) then ko.tk else ko)
		if not JS.t(c) or Game.ball.owner ~= c then
			Game.state.koLock = nil
			return
		end
		local dir = Game.teams[JS.key(ti)].dir
		local iw = (if JS.t(Game.human[JS.key(ti)]) then Game.teamInput(ti) else { x = 0, z = 0 })
		local ax = iw.x
		local az = iw.z
		if ax * dir > -0.2 or JS.hypot(ax, az) < 0.2 then
			ax = -dir
			az = 0
		end
		local m = JS.hypot(ax, az)
		ax /= m
		az /= m
		local best = nil
		local bs = -1000000000
		for _, q in JS.each(Game.teams[JS.key(ti)].players) do
			if q == c or JS.t(q.off) or q.role == "GK" then
				continue
			end
			local dx = q.pos.x - c.pos.x
			local dz = q.pos.z - c.pos.z
			if dx * dir > -1 then
				continue
			end
			local d = JS.or_(JS.hypot(dx, dz), 1)
			local k = (dx * ax + dz * az) / d
			local sc = k * 1.2 - math.abs(d - 9) / 20
			if sc > (bs or NaN) then
				bs = sc
				best = q
			end
		end
		Game.state.koLock = nil
		if JS.t(best) then
			Game.doPass(c, best)
		else
			Game.kick(c, -dir * 12, 0.4, 0, 0.3)
		end
	end
	
	Game.tryTackle = function(p)
		if JS.t(Game.state.koLock) then
			return
		end
		if (p.tackleCD or NaN) > 0 then
			return
		end
		p.tackleCD = 0.7
		p.kickAnim = 0.3
		local o = Game.ball.owner
		if not JS.t(o) or o.team == p.team or JS.t(Game.inHands(o)) then
			return
		end
		local near = Game.dxz(p.pos, o.pos) < 2.1
		local win = Game.clamp(0.5 + 0.3 * Game.ovrQ(p) - 0.15 * Game.ovrQ(o) + 0.08 + 0.14 * Game.trK(p) - 0.12 * Game.trK(o) + JS.or_(Game.styOf(p).tkl, 0) - JS.or_(Game.styOf(o).keep, 0), 0.2, 0.92)
		if near and math.random() < win then
			Game.steal(p)
		elseif near and math.random() < 0.3 then
			Game.foul(p, o, "tackle")
		else
			p.stun = 0.35
		end
	end
	
	Game.startCharge = function()
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.gkHolding(Game.net.me)) then
			if JS.t(Game.guest()) then
				Game.sendEv("e")
			else
				Game.gkAct(Game.net.me, "kick")
			end
			return
		end
		if JS.t(Game.koMine(Game.net.me)) then
			return
		end
		local c = Game.ctrls[JS.key(Game.net.me)]
		if Game.ball.owner == c or not JS.t(Game.ball.owner) and JS.t(nearBall(c, 2.4)) then
			Game.state.charge = 0
			Game.S_("#power").hidden = false
		elseif JS.t(Game.ball.owner) and Game.ball.owner.team ~= Game.net.me then
			if JS.t(Game.guest()) then
				Game.sendEv("t")
			else
				Game.tryTackle(c)
			end
		end
	end
	
	Game.releaseCharge = function()
		if (Game.state.charge or NaN) < 0 then
			return
		end
		local power = math.min(Game.state.charge, 1)
		Game.state.charge = -1
		Game.S_("#power").hidden = true
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.fp.now) then
			if not JS.t(Game.koMine(0)) then
				Game.fpShoot(power)
			end
			return
		end
		local iw = Game.inputWorld()
		if JS.t(Game.guest()) then
			Game.sendEv("k", JS.round(power * 100) / 100, JS.round(iw.z * 100) / 100)
			return
		end
		Game.doShoot(Game.net.me, power, iw.z)
	end
	
	Game.doShoot = function(ti, power, iz)
		if JS.t(Game.koMine(ti)) then
			return
		end
		local c = Game.ctrls[JS.key(ti)]
		if Game.ball.owner == c or not JS.t(Game.ball.owner) and JS.t(nearBall(c, 2.4)) and (c.kickCD or NaN) <= 0 then
			local aimZ = (if math.abs(iz) > 0.25 then math.sign(iz) * Game.GW * 0.72 else -math.sign(JS.or_(c.pos.z, 1)) * Game.GW * 0.45)
			local d = JS.hypot(c.T.dir * Game.FL - c.pos.x, c.pos.z)
			Game.shootAt(c, aimZ, math.max(0.15, power), (math.random() - 0.5) * (1.1 + d * 0.07), (if (power or NaN) > 0.88 then (power - 0.88) * 16 else 0))
		end
	end
	
	-- Stepover: the leg circles the ball on one side, defenders lean that way, then he bursts off the other side
	-- setters: other modules can read these variables but only this module can assign them
	Game.setTouchSprint = function(v)
		Game.touchSprint = v
		return Game.touchSprint
	end
	
	Game.setCamMode = function(v)
		Game.camMode = v
		return Game.camMode
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.keys = {}
		Game.joy = JS.ordered({ x = 0, y = 0 }, { "x", "y" })
		Game.touchSprint = false
		Game.camMode = "side"
		Game.localSprint = function()
			return not not (JS.t(Game.keys.ShiftLeft) or JS.t(Game.keys.ShiftRight) or JS.t(Game.touchSprint))
		end
		Game.teamInput = function(ti) return (if ti == Game.net.me then Game.inputWorld() else Game.net.remoteIn) end
		Game.teamSprint = function(ti)
			return (if ti == Game.net.me then Game.localSprint() else not not JS.t(Game.net.remoteIn.sp))
		end
		Game.guest = function() return (if JS.t(Game.net.on) then not JS.t(Game.net.host) else Game.net.on) end
		Game.koMine = function(ti)
			return (if JS.t(Game.state.koLock) then Game.state.koLock.tm == ti else Game.state.koLock)
		end
	end
end
