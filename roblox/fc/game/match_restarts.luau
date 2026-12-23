-- Made from src/match/restarts.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- ----- Restarts -----
	Game.placeFormation = function(kickTeam)
		Game.teams:forEach(function(T, ti)
			local dir = T.dir
			for _, p in JS.each(T.players) do
				if JS.t(p.off) then
					p.pos:set(0, 0, Game.FW + 6)
					p.vel:set(0, 0, 0)
					continue
				end
				local a = math.min(p.f.a, -0.8)
				local z = Game.slotZ(p.f, dir)
				-- the side not kicking off stays outside the centre circle
				if kickTeam ~= nil and ti ~= kickTeam and p.role ~= "GK" then
					local r = JS.hypot(a, z)
					if r < 7.8 then
						a *= 7.8 / r
						z *= 7.8 / r
					end
				end
				p.pos:set(a * dir, 0, z)
				p.vel:set(0, 0, 0)
				p.facing = (if (dir or NaN) > 0 then 0 else math.pi)
				p.stun = 0
				p.kickCD = 0
				p.expect = 0
				p.slide = 0
				p.celeb = nil
			end
		end)
	end
	
	Game.kickoff = function(ti)
		JS.setLen(Game.REC, 0)
		Game.state.lastOn = nil
		Game.state.passOff = Game.state.lastOn
		Game.state.missOff = Game.state.passOff
		Game.state.offs = Game.state.missOff
		Game.clearTricks()
		Game.placeFormation(ti)
		local T = Game.teams[JS.key(ti)]
		local fo = Game.fwdOrder(T)
		local taker = fo[0]
		local mate = fo[1]
		taker.pos:set(-T.dir * 0.7, 0, 0)
		mate.pos:set(-T.dir * 2, 0, 5)
		Game.ball.pos:set(0, Game.BR, 0)
		Game.ball.vel:set(0, 0, 0)
		Game.ball.owner = nil
		Game.take(taker)
		Game.state.koLock = { tm = ti, tk = taker }
		for _, h in JS.each(JS.arr({ [0] = 0, 1 }, 2)) do
			if JS.t(Game.human[JS.key(h)]) and h ~= ti then
				Game.setCtrl(Game.striker(Game.teams[JS.key(h)]))
			end
		end
		Game.state.freeze = 1.1
		Game.sfx.whistle(1)
	end
	
	Game.restart = function(ti, x, z, kind)
		-- every throw-in, corner, goal kick and long free kick is a set piece: the taker must pass it, nobody dribbles off
		if Game.state.mode == "play" then
			Game.startSP(ti, x, z, kind)
			return
		end
		local T = Game.teams[JS.key(ti)]
		local taker = (if kind == "Goal kick" then T.players[0] else Game.nearestTo(ti, { x = x, z = z }, true))
		Game.ball.pos:set(x, Game.BR, z)
		Game.ball.vel:set(0, 0, 0)
		Game.ball.owner = nil
		local ax
		local az
		if kind == "Corner" then
			ax = T.dir * (Game.FL - 8) - x
			az = -z
		elseif kind == "Goal kick" then
			ax = -x
			az = -z * 0.3
		else
			ax = T.dir * 12
			az = -z * 0.6
		end
		local m = JS.or_(JS.hypot(ax, az), 1)
		taker.facing = math.atan2(az / m, ax / m)
		taker.pos:set(x - ax / m * 0.75, 0, z - az / m * 0.75)
		taker.vel:set(0, 0, 0)
		Game.take(taker)
		for _, o in JS.each(Game.teams[1 - ti].players) do
			local d = Game.dxz(o.pos, Game.ball.pos)
			if d < 6 then
				local k = (6 - d) / JS.or_(d, 1)
				o.pos.x += (o.pos.x - x) * k
				o.pos.z += (o.pos.z - z) * k
			end
		end
		Game.state.freeze = 1.3
		Game.sfx.whistle(1)
		Game.banner("", JS.s(kind) .. " · " .. JS.s(T.name), "", 1.2)
	end
	
	Game.goal = function(scorerTeam)
		Game.ball.owner = nil
		if not JS.t(Game.state.halfDone) and (Game.state.clock or NaN) >= Game.state.matchLen / 2 - 0.01 then
			Game.state.halfDone = true
			Game.state.halfDue = true
		end
		local handGoal = Game.all:some(function(q)
			return (if JS.t(q.trick) and q.trick.kind == "hand" then q.team == scorerTeam else (if JS.t(q.trick) then q.trick.kind == "hand" else q.trick))
		end)
		Game.ball.sure = 0
		for _, q in JS.each(Game.all) do
			q.trick = nil
			q.trickT = 0
		end
		Game.ball.scripted = false
		Game.state.score[JS.key(scorerTeam)] += 1
		Game.state.goalTimer = Game.GOAL_T
		Game.state.kickoffNext = 1 - scorerTeam
		local k = Game.state.lastKicker
		local T = Game.teams[JS.key(scorerTeam)]
		local hero = (if JS.t(k) and k.team == scorerTeam and not JS.t(k.off) then k else Game.nearestTo(scorerTeam, Game.ball.pos, true))
		if JS.t(hero) then
			local gd = T.dir
			local sz = JS.or_(math.sign(hero.pos.z), 1)
			local dx = -gd * 0.55
			local dz = sz * (if math.abs(hero.pos.z) > Game.FW - 8 then -0.4 else 1)
			local m = JS.hypot(dx, dz)
			-- his own celebration; a keeper who scores does the aeroplane, then drops to his knees with both gloves in the air
			local c = Game.celebFor(Game.idA(hero), Game.idN(hero))
			local gk = hero.role == "GK"
			local siu = not gk and Game.isSiu(c)
			-- runners circle towards the middle of the pitch
			hero.celeb = JS.Object.assign({}, { t = 0, dx = dx / m, dz = dz / m, turn = JS.or_(-math.sign(dx * dz), 1) }, c, { gk = gk })
			Game.state.siuGoal = siu
			hero.slide = 0
			hero.stun = 0
			Game.state.goalTimer = Game.GOAL_T + (if JS.t(siu) then 0.9 else 0.6)
		end
		Game.state.goalT0 = Game.state.goalTimer
		local who = (if JS.t(k) and k.team == scorerTeam then JS.s(Game.tagOf(k)) .. " · " .. JS.s(T.name) else "Own goal · " .. JS.s(T.name))
		Game.banner("Goal", who, (if scorerTeam == 0 then "h" else "a"), 3)
		Game.sfx.whistle(1)
		Game.sfx.roar()
		Game.updateBoard()
		local siuY = not not JS.t(Game.state.siuGoal)
		Game.state.siuGoal = false
		if siuY then
			Game.sfx.siuCrowd(0.5)
		end
		local own = not (JS.t(k) and k.team == scorerTeam)
		local ki = (if own then -1 else JS.m.indexOf(Game.all, k))
		local ok0, done0, val0 = pcall(function()
			if JS.t(Game.lgPlaying) and not own and JS.t(k) then
				Game.lgPlaying.sc:push(JS.s(Game.teams[JS.key(k.team)].abbr) .. "#" .. JS.s(k.num))
			end
		end)
		Game.state.gls = JS.or_(Game.state.gls, {})
		if ki >= 0 then
			JS.put(Game.state.gls, ki, JS.or_(Game.state.gls[ki], 0) + 1)
		end
		local gKind = (if JS.t(Game.state.goalKind) then Game.state.goalKind else (if JS.t(k) and (if Game.state.headed ~= nil then Game.state.headed.p else nil) == k and Game.state.time - Game.state.headed.time < 1.5 then "header" else "open"))
		Game.commEv("goal", {
			p = ki,
			t = scorerTeam,
			own = own,
			siu = (if siuY then 1 else 0),
			g = (if ki >= 0 then Game.state.gls[ki] else 0),
			kind = gKind,
		})
		Game.state.goalKind = nil
		local evI = -1
		local ok2, done2, val2 = pcall(function()
			if own then
				evI = Game.evPush({ ty = "og", t = scorerTeam })
			elseif JS.t(k) then
				local af = Game.state.assistFor
				local as = (if JS.t(af) and af.to == k and Game.state.time - af.t < 12 and af.by ~= k and af.by.team == k.team then af.by else nil)
				if JS.t(k.st) then
					k.st.g += 1
				end
				if JS.t(as) and JS.t(as.st) then
					as.st.a += 1
				end
				evI = Game.evPush(JS.Object.assign({
					ty = "g",
					t = scorerTeam,
					kind = gKind,
					as = (if JS.t(as) then Game.evWho(as) else nil),
					asI = (if JS.t(as) then JS.m.indexOf(Game.all, as) else -1),
					pI = ki,
				}, Game.evWho(k)))
			end
			Game.state.assistFor = nil
			Game.state.passFrom = nil
		end)
		-- what really happened, in case it's challenged: a missed offside or a handball. seen: where the scorer was when it was played to him
		local mo = Game.state.missOff
		local seen = (if own or not JS.t(k) then nil else (if (if Game.state.lastOn ~= nil then Game.state.lastOn.p else nil) == k then Game.state.lastOn else JS.or_((if Game.state.passOff ~= nil then Game.state.passOff.at:get(k) else nil), nil)))
		Game.state.lastGoal = {
			t = scorerTeam,
			p = ki,
			hand = handGoal,
			ev = evI,
			off = (if JS.t(mo) and mo.p.team == scorerTeam and not own and Game.state.time - mo.time < 20 then mo else nil),
			seen = seen,
			done = false,
		}
		Game.state.missOff = nil
	end
	
	-- runs once, after every module has its functions
	return function()
	end
end
