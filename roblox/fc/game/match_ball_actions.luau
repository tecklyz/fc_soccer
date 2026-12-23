-- Made from src/match/ball-actions.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- ----- Ball actions -----
	Game.take = function(p)
		if JS.t(Game.offsideHit(p)) then
			return
		end
		if p ~= Game.state.passFrom then
			Game.passNote(p)
		end
		-- the other side has won it: older offsides don't matter any more
		if JS.t(Game.state.missOff) and Game.state.missOff.p.team ~= p.team then
			Game.state.missOff = nil
		end
		if JS.t(Game.state.passOff) and Game.state.passOff.ti ~= p.team then
			Game.state.lastOn = nil
			Game.state.passOff = Game.state.lastOn
		end
		if JS.t(Game.state.offs) then
			Game.state.offs = nil
		end
		-- keeper: no hands from a teammate's pass (back-pass) or outside his own box; he plays it with his feet
		if p.role == "GK" then
			local lk = Game.state.lastKicker
			p.feet = not not (JS.t(lk) and lk ~= p and lk.team == p.team and Game.state.lastTouch == p.team) or not JS.t(Game.gkInBox(p))
		end
		Game.ball.owner = p
		Game.ball.vel:set(0, 0, 0)
		p.hold = 0
		if p.role == "GK" then
			p.rush = 0
		end
		p.think = 0.25 + math.random() * 0.25
		Game.state.lastTouch = p.team
		Game.state.lastKicker = p
		for _, q in JS.each(Game.all) do
			q.expect = 0
		end
		if JS.t(Game.human[JS.key(p.team)]) then
			Game.setCtrl(p)
		end
	end
	
	Game.kick = function(p, vx, vy, vz, power)
		if power == nil then power = 0.5 end
		Game.state.koLock = nil
		Game.ball.owner = nil
		Game.ball.vel:set(vx, vy, vz)
		Game.ball.pos.y = math.max(Game.ball.pos.y, Game.BR)
		Game.ball.gkTried = false
		Game.passNote(p)
		Game.state.passFrom = p
		Game.state.passT = Game.state.time
		p.kickCD = 0.32
		p.kickAnim = 0.28
		Game.state.lastTouch = p.team
		Game.state.lastKicker = p
		for _, q in JS.each(Game.all) do
			q.expect = 0
		end
		Game.sfx.kick(power)
		Game.offsideSnap(p)
	end
	
	Game.doPass = function(p, t)
		local lead = t.pos:clone():addScaledVector(t.vel, 0.45)
		local pe = (1 - Game.ovrQ(p)) * 1.3 * JS.or_(Game.styOf(p).pass, 1)
		lead.x += Game.rand(-pe, pe)
		lead.z += Game.rand(-pe, pe)
		local dx = lead.x - Game.ball.pos.x
		local dz = lead.z - Game.ball.pos.z
		local d = math.max(0.1, JS.hypot(dx, dz))
		local sp = Game.clamp(5 + d * 0.85, 9, 28)
		local lob = d > 26
		Game.kick(p, dx / d * (if lob then sp * 0.82 else sp), (if lob then math.min(9, d * 0.28) else 0.6), dz / d * (if lob then sp * 0.82 else sp), 0.3)
		t.expect = 1.6
		if JS.t(Game.human[JS.key(t.team)]) then
			Game.setCtrl(t)
		end
	end
	
	Game.shootAt = function(p, aimZ, power, errZ, errH)
		local q = Game.ovrQ(p)
		local em = (1.35 - 0.7 * q) * (1 - 0.3 * Game.trK(p)) * JS.or_(Game.styOf(p).aim, 1)
		errZ *= em
		errH *= em
		local gx = p.T.dir * Game.FL
		local dx = gx - Game.ball.pos.x
		local dz = aimZ + errZ - Game.ball.pos.z
		local d = math.max(1, JS.hypot(dx, dz))
		local sp = 17 + 15 * power + 2 * q + 1.5 * Game.trK(p) + JS.or_(Game.styOf(p).pow, 0)
		local tt = d / sp
		local h = math.max(0.25, 0.25 + power * 1.5 + errH)
		local vy = (h - Game.ball.pos.y + Game.G / 2 * tt * tt) / tt
		Game.kick(p, dx / d * sp, math.min(vy, 15), dz / d * sp, power)
		Game.state.shots[JS.key(p.team)] += 1
		if JS.t(p.st) then
			p.st.sh += 1
		end
		Game.state.lastShotT = Game.state.time
		Game.commEv("shot", { p = JS.m.indexOf(Game.all, p) })
	end
	
	Game.bestPass = function(p, long)
		local best = nil
		local bs = -1000000000
		local dir = p.T.dir
		local offA = (if JS.t(Game.offsideOn) and (not JS.t(Game.human[JS.key(p.team)]) or JS.t(Game.fp.on)) then math.max(Game.offLineA(p.team), p.pos.x * dir, 0) + (if math.random() < 0.55 then 3 else 0.35) else 1000000000)
		-- sometimes he doesn't see that a teammate is just off
		for _, q in JS.each(p.T.players) do
			if q == p or q.role == "GK" or JS.t(q.off) or q.pos.x * dir > offA then
				continue
			end
			local dx = q.pos.x - p.pos.x
			local dz = q.pos.z - p.pos.z
			local d = JS.hypot(dx, dz)
			if d < 5 or not JS.t(long) and d > 34 then
				continue
			end
			local open = 99
			local lane = 0
			for _, o in JS.each(Game.teams[1 - p.team].players) do
				open = math.min(open, Game.dxz(o.pos, q.pos))
				local t = Game.clamp(((o.pos.x - p.pos.x) * dx + (o.pos.z - p.pos.z) * dz) / (d * d), 0, 1)
				local ld = JS.hypot(p.pos.x + dx * t - o.pos.x, p.pos.z + dz * t - o.pos.z)
				if ld < 1.8 and t > 0.1 and t < 0.95 then
					lane += 1
				end
			end
			local s = dx * dir * 0.06 + math.min(open, 8) * 0.25 - d * 0.012 - lane * 1.6
			if s > (bs or NaN) then
				bs = s
				best = q
			end
		end
		return (if JS.t(best) then { p = best, s = bs } else nil)
	end
	
	Game.steal = function(p)
		local o = Game.ball.owner
		if not JS.t(o) then
			return
		end
		do
			local gx = -p.T.dir * Game.FL
			if math.abs(o.pos.x - gx) < 13 and math.abs(o.pos.z) < 15 then
				Game.state.lastBoxLoss = {
					tm = o.team,
					time = Game.state.time,
					done = false,
					foul = ((p.pos.x - o.pos.x) * math.cos(o.facing) + (p.pos.z - o.pos.z) * math.sin(o.facing)) / JS.or_(Game.dxz(p.pos, o.pos), 1) < -0.35,
				}
			end
		end
		-- through the back of him: that's a penalty if it's challenged
		if JS.t(p.st) then
			p.st.tk += 1
		end
		o.kickCD = 0.6
		o.stun = 0.45
		Game.take(p)
		Game.sfx.kick(0.2)
		if math.random() < 0.35 then
			Game.commEv("tackle", { p = JS.m.indexOf(Game.all, p) })
		end
	end
	
	-- runs once, after every module has its functions
	return function()
	end
end
