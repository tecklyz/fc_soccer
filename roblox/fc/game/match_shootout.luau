-- Made from src/match/shootout.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local setupKick, soScore, soDecided, aiShot, soStrike, moveKeeper, soResolve, soBall, finishShootout
	-- ----- Penalty shootout -----
	Game.startShootout = function()
		Game.state.mode = "so"
		Game.state.charge = -1
		Game.S_("#power").hidden = true
		Game.state.so = {
			k = JS.arr({ [0] = JS.arr({}, 0), JS.arr({}, 0) }, 2),
			tm = 0,
			idx = JS.arr({ [0] = 0, 0 }, 2),
			ph = "setup",
			t = 0,
			n = 0,
			tk = 0,
			kp = 0,
			shot = nil,
			dv = nil,
			dvSet = false,
			out = nil,
		}
		Game.sfx.whistle(2)
		Game.banner("Penalties", (if JS.t(Game.state.pensOnly) then JS.s(Game.teams[0].name) .. " vs " .. JS.s(Game.teams[1].name) .. " · best of five" else (if JS.t(Game.state.et) then (if JS.t(Game.uclPlaying) and JS.t(Game.uclPlaying.agg) then "Level on aggregate after extra time" else "Level after extra time") else "Level after 90 minutes")), "l", 2.2)
		Game.soShowUI(true)
		Game.commEv("so", {})
		setupKick(0)
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	Game.soShowUI = function(on)
		Game.show("#soPanel", on)
		Game.S_("#radar").style.visibility = (if JS.t(on) then "hidden" else (if Game.state.mode == "menu" then "hidden" else "visible"))
		if JS.t(on) then
			Game.show("#touch", false)
		else
			Game.show("#soMsg", false)
			Game.show("#soDive", false)
			if JS.t(Game.touchOn) then
				Game.show("#touch", true)
			end
		end
		Game.cone.visible = not JS.t(on)
		Game.ring.visible = Game.cone.visible
		Game.soKey = ""
	end
	
	setupKick = function(tm)
		local so = Game.state.so
		so.tm = tm
		so.ph = "setup"
		so.t = 0
		so.n += 1
		so.shot = nil
		so.dv = nil
		so.dvSet = false
		so.out = nil
		so.myDive = nil
		so.pending = false
		local T = Game.teams[JS.key(tm)]
		local d0 = Game.setPieceTaker(T)
		local order = JS.cat(JS.arr({ [0] = d0 }, 1), Game.fwdOrder(T):filter(function(p) return p ~= d0 end))
		local taker = order[math.fmod((function()
			local v = so.idx[JS.key(tm)]
			so.idx[JS.key(tm)] += 1
			return v
		end)(), JS.len(order))]
		local keeper = Game.teams[1 - tm].players[0]
		so.tk = JS.m.indexOf(Game.all, taker)
		so.kp = JS.m.indexOf(Game.all, keeper)
		local i = 0
		for _, p in JS.each(Game.all) do
			p.vel:set(0, 0, 0)
			p.dive = nil
			p.stun = 0
			p.kickAnim = 0
			p.slide = 0
			if p == taker then
				p.pos:set(Game.SPOT - 2.2, 0, 0)
				p.facing = 0
			elseif p == keeper then
				p.pos:set(Game.FL - 0.45, 0, 0)
				p.facing = math.pi
			else
				p.pos:set(-1 + math.fmod(i, 2) * 1.2, 0, -8 + math.floor(i / 2) * 1.6)
				p.facing = 0
				i += 1
			end
		end
		Game.ball.owner = nil
		Game.ball.pos:set(Game.SPOT, Game.BR, 0)
		Game.ball.vel:set(0, 0, 0)
		if JS.t(Game.human[JS.key(tm)]) then
			Game.setCtrl(taker)
		end
	end
	
	soScore = function(tm) return Game.state.so.k[JS.key(tm)]:reduce(function(a, b) return a + b end, 0) end
	
	soDecided = function()
		local so = Game.state.so
		local a = soScore(0)
		local b = soScore(1)
		local na = JS.len(so.k[0])
		local nb = JS.len(so.k[1])
		if (na or NaN) <= 5 and (nb or NaN) <= 5 then
			if a + (5 - na) < (b or NaN) then
				return 1
			end
			if b + (5 - nb) < (a or NaN) then
				return 0
			end
			if na == 5 and nb == 5 and a ~= b then
				return (if (a or NaN) > (b or NaN) then 0 else 1)
			end
			return -1
		end
		if na == nb and a ~= b then
			return (if (a or NaN) > (b or NaN) then 0 else 1)
		end
		return -1
	end
	
	aiShot = function()
		local side = (if math.random() < 0.5 then -1 else 1)
		local z = side * Game.rand(1.4, 4.3)
		local y = (if math.random() < 0.6 then Game.rand(0.25, 1.1) else Game.rand(1.2, 2.3))
		local v = Game.rand(16, 27)
		local bend = (math.random() - 0.5) * 0.8
		local pts = JS.arr({}, 0)
		for k = 0, 23 do
			local u = k / 23
			pts:push(Game.THREE.Vector3.new(Game.lerp(Game.SPOT, Game.FL, u), math.max(Game.BR, Game.lerp(Game.BR, y, u) + math.sin(u * math.pi) * 0.3 * y), Game.lerp(0, z, u) + math.sin(u * math.pi) * bend))
		end
		return { pts = pts, v = v }
	end
	
	Game.pathLen = function(pts)
		local L = 0
		for i = 1, JS.len(pts) - 1 do
			L += pts[i]:distanceTo(pts[i - 1])
		end
		return L
	end
	
	Game.soStep = function(dt)
		local so = Game.state.so
		so.t += dt
		for _, p in JS.each(Game.all) do
			p.kickAnim -= dt
			if JS.t(p.dive) then
				p.dive.t += dt
			end
		end
		local taker = Game.all[JS.key(so.tk)]
		local keeper = Game.all[JS.key(so.kp)]
		if so.ph == "setup" then
			if (so.t or NaN) > 1.1 then
				so.ph = "aim"
				so.t = 0
			end
			return
		end
		if so.ph == "aim" then
			if not JS.t(Game.human[JS.key(so.tm)]) and (so.t or NaN) > 2.4 then
				so.shot = aiShot()
			end
			if JS.t(Game.net.on) and (so.t or NaN) > 15 and not JS.t(so.shot) then
				so.shot = aiShot()
			end
			if JS.t(so.shot) then
				so.ph = "run"
				so.t = 0
			end
			return
		end
		if so.ph == "run" then
			local u = math.min(1, so.t / 0.5)
			taker.pos.x = Game.lerp(Game.SPOT - 2.2, Game.SPOT - 0.5, u)
			taker.vel.x = (if u < 1 then 3.4 else 0)
			if u >= 1 then
				soStrike()
			end
			return
		end
		if so.ph == "flight" then
			local L = so.len
			local d = math.min(L, so.t * so.shot.v)
			local acc = 0
			local pts = so.shot.pts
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
			moveKeeper(keeper, dt)
			if d >= (L or NaN) then
				soResolve()
			end
			return
		end
		if so.ph == "result" then
			soBall(dt)
			moveKeeper(keeper, dt)
			if (so.t or NaN) > 2 then
				so.k[JS.key(so.tm)]:push((if so.out == "goal" then 1 else 0))
				local w = soDecided()
				if (w or NaN) >= 0 then
					finishShootout()
				else
					local na = JS.len(so.k[0])
					local nb = JS.len(so.k[1])
					setupKick((if (na or NaN) <= (nb or NaN) then 0 else 1))
				end
			end
		end
	end
	
	soStrike = function()
		local so = Game.state.so
		local taker = Game.all[JS.key(so.tk)]
		local keeper = Game.all[JS.key(so.kp)]
		taker.kickAnim = 0.28
		taker.vel.x = 0
		Game.sfx.kick(Game.clamp((so.shot.v - 10) / 24, 0.2, 1))
		so.len = Game.pathLen(so.shot.pts)
		local T = so.len / so.shot.v
		local E = so.shot.pts[JS.len(so.shot.pts) - 1]
		-- keeper picks a side: the human choice, or the AI's read of the shot
		if not JS.t(so.dvSet) then
			local read = JS.or_(({ easy = 0.22, normal = 0.34, hard = 0.5 })[JS.key((if JS.t(Game.net.on) then "normal" else Game.state.diff))], 0.34)
			so.dv = (if math.random() < (read or NaN) then (if math.abs(E.z) < 1.1 then 0 else math.sign(E.z)) else (JS.arr({ [0] = -1, 0, 1 }, 3))[JS.bor(math.random() * 3, 0)])
		end
		local az = math.abs(E.z)
		if math.abs(E.y - Game.GH) < Game.BR + 0.12 and az < Game.GW + 0.1 then
			so.out = "bar"
		elseif math.abs(az - Game.GW) < Game.BR + 0.12 and (E.y or NaN) < Game.GH + 0.1 then
			so.out = "post"
		elseif az > (Game.GW or NaN) or (E.y or NaN) > (Game.GH or NaN) then
			so.out = "miss"
		else
			local reach = Game.clamp(1.7 + 4.2 * T, 1.7, 4.6)
			local hr = 2.35 - math.max(0, az - 2.5) * 0.25
			local saves = (if so.dv == 0 then az < 1.15 and (E.y or NaN) < 2.35 else (math.sign(E.z) == so.dv or az < 0.6) and az < reach and (E.y or NaN) < hr)
			so.out = (if saves then "save" else "goal")
		end
		so.keepZ = (if so.out == "save" then Game.clamp(E.z, -3.6, 3.6) else so.dv * math.min(2.6, Game.reach2(T)))
		keeper.dive = { s = so.dv, t = 0 }
		so.ph = "flight"
		so.t = 0
	end
	
	moveKeeper = function(k, dt)
		local so = Game.state.so
		if so.keepZ == nil or not JS.t(k.dive) then
			return
		end
		k.pos.z += (so.keepZ - k.pos.z) * math.min(1, dt * 7)
		k.pos.x = math.min(Game.FL - 0.3, k.pos.x + dt * 0.6)
	end
	
	soResolve = function()
		local so = Game.state.so
		local v = so.shot.v
		local T = Game.teams[JS.key(so.tm)]
		local dir = Game.ball.vel:clone():normalize()
		if so.out == "goal" then
			Game.ball.vel:copy(dir):multiplyScalar(v * 0.55)
			Game.sfx.roar()
			Game.banner("Goal!", JS.s(T.name) .. " score", (if so.tm == 0 then "h" else "a"), 1.8)
		elseif so.out == "save" then
			Game.ball.vel:set(-v * 0.32, 3 + math.random() * 2, (math.random() - 0.5) * 7)
			Game.sfx.kick(0.5)
			Game.banner("Saved!", JS.s(Game.teams[1 - so.tm].name) .. " keeper", (if so.tm == 0 then "a" else "h"), 1.8)
		elseif so.out == "post" then
			Game.ball.vel:set(-v * 0.25, 1.5, -math.sign(JS.or_(Game.ball.pos.z, 1)) * 5)
			Game.sfx.kick(0.7)
			Game.banner("Off the post!", JS.s(T.name) .. " miss", "", 1.8)
		elseif so.out == "bar" then
			Game.ball.pos.x = Game.FL - (Game.BR + 0.2)
			Game.ball.vel:set(-v * 0.32, (if (Game.ball.pos.y or NaN) >= (Game.GH or NaN) then 4 else -3), (math.random() - 0.5) * 4)
			Game.sfx.kick(0.8)
			Game.banner("Off the bar!", JS.s(T.name) .. " miss", "", 1.8)
		else
			Game.ball.vel:copy(dir):multiplyScalar(v)
			Game.banner("Missed!", JS.s(T.name) .. " miss", "", 1.8)
		end
		so.ph = "result"
		so.t = 0
		Game.commEv("soKick", { p = so.tk, out = so.out, t = so.tm })
	end
	
	soBall = function(dt)
		local so = Game.state.so
		Game.ball.vel.y -= Game.G * dt
		Game.ball.pos:addScaledVector(Game.ball.vel, dt)
		if (Game.ball.pos.y or NaN) < (Game.BR or NaN) then
			Game.ball.pos.y = Game.BR
			Game.ball.vel.y = (if (Game.ball.vel.y or NaN) < -1.5 then -Game.ball.vel.y * 0.5 else 0)
			Game.ball.vel.x *= 0.92
			Game.ball.vel.z *= 0.92
		end
		Game.ballBarrier()
		if so.out == "goal" then
			if (Game.ball.pos.x or NaN) > Game.FL + 1.8 then
				Game.ball.pos.x = Game.FL + 1.8
				Game.ball.vel.x *= -0.15
				Game.ball.vel.z *= 0.4
			end
			if math.abs(Game.ball.pos.z) > Game.GW - 0.2 then
				Game.ball.pos.z = math.sign(Game.ball.pos.z) * (Game.GW - 0.2)
				Game.ball.vel.z *= -0.2
			end
			if (Game.ball.pos.y or NaN) > Game.GH - 0.2 then
				Game.ball.pos.y = Game.GH - 0.2
				Game.ball.vel.y = math.min(0, Game.ball.vel.y)
			end
		end
		Game.spinBall(dt)
	end
	
	Game.spinBall = function(dt)
		local sv = JS.hypot(Game.ball.vel.x, Game.ball.vel.z)
		if sv > 0.05 then
			Game.ballMesh:rotateOnWorldAxis(Game.THREE.Vector3.new(Game.ball.vel.z / sv, 0, -Game.ball.vel.x / sv), sv * dt / Game.BR)
		end
	end
	
	finishShootout = function()
		Game.state.pens = JS.arr({ [0] = soScore(0), (soScore(1)) }, 2)
		Game.soShowUI(false)
		Game.state.so.ph = "done"
		Game.endMatch()
	end
	
	Game.chooseDive = function(sd)
		if Game.state.mode == "fk" then
			Game.fkDive(sd)
			return
		end
		local so = Game.state.so
		if Game.state.mode ~= "so" or not JS.t(so) or so.ph == "flight" or so.ph == "result" or so.ph == "run" then
			return
		end
		if 1 - so.tm ~= Game.net.me then
			return
		end
		if JS.t(Game.guest()) then
			Game.sendEv("g", sd)
			so.myDive = sd
			Game.soKey = ""
			return
		end
		so.dv = sd
		so.dvSet = true
		so.myDive = sd
		Game.soKey = ""
	end
	
	-- keep the shootout board, prompt and dive buttons in step with the kick
	Game.soRender = function()
		local so = Game.state.so
		if not JS.t(so) or Game.state.mode ~= "so" then
			return
		end
		local mine = so.tm == Game.net.me
		local keeping = 1 - so.tm == Game.net.me
		local aimPh = so.ph == "aim" or so.ph == "setup"
		local key = (JS.arr({ [0] = so.n, so.ph, so.k[0]:join(""), so.k[1]:join(""), so.myDive, so.pending }, 6)):join("|")
		if key == Game.soKey then
			return
		end
		Game.soKey = key
		Game.S_("#soA0").textContent = Game.teams[0].abbr
		Game.S_("#soA1").textContent = Game.teams[1].abbr
		for _, tm in JS.each(JS.arr({ [0] = 0, 1 }, 2)) do
			local n = math.max(5, JS.len(so.k[0]), JS.len(so.k[1]))
			local el = Game.S_("#soD" .. JS.s(tm))
			el.textContent = ""
			for i = 0, n - 1 do
				local d = JS.document.createElement("i")
				local r = so.k[JS.key(tm)][i]
				if r == 1 then
					d.className = "g"
				elseif r == 0 then
					d.className = "m"
				end
				el.append(d)
			end
		end
		local msg = ""
		if aimPh and mine then
			msg = (if JS.t(so.pending) then "Shot sent…" else "Your kick: drag a line from the ball to where you want it to go. Draw faster to hit it harder.")
		elseif aimPh and keeping then
			msg = (if so.myDive == nil or so.myDive == nil then JS.s(Game.teams[JS.key(so.tm)].name) .. " to shoot. Pick your keeper's dive before the kick." else "Dive picked. Wait for the kick…")
		end
		Game.S_("#soMsg").textContent = msg
		Game.show("#soMsg", not not JS.t(msg))
		Game.show("#soDive", aimPh and keeping)
		JS.document.querySelectorAll("#soDive button"):forEach(function(b) return b.setAttribute("aria-pressed", JS.String(JS.num(b.dataset.s) == so.myDive)) end)
	end
	
	-- setters: other modules can read these variables but only this module can assign them
	Game.setSoKey = function(v)
		Game.soKey = v
		return Game.soKey
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.SPOT = Game.FL - 9
		Game.reach2 = function(T) return Game.clamp(1.7 + 4.2 * T, 1.7, 4.6) end
		Game.soKey = ""
	end
end
