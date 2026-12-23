-- Made from src/match/fouls.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local aiFK, fkStrike, fkEnd, fkResolve
	-- ----- Fouls, cards and free kicks -----
	Game.cardRows = function()
		local f = (if JS.t(Game.state.fouls) then Game.state.fouls else JS.arr({ [0] = 0, 0 }, 2))
		local y = (if JS.t(Game.state.yel) then Game.state.yel else JS.arr({ [0] = 0, 0 }, 2))
		local r = (if JS.t(Game.state.red) then Game.state.red else JS.arr({ [0] = 0, 0 }, 2))
		local o = (if JS.t(Game.state.offN) then Game.state.offN else JS.arr({ [0] = 0, 0 }, 2))
		local cn = (if JS.t(Game.state.corners) then Game.state.corners else JS.arr({ [0] = 0, 0 }, 2))
		return "<span class=\"l\">" .. JS.s(cn[0]) .. "</span><span class=\"c\">Corners</span><span>" .. JS.s(cn[1]) .. "</span><span class=\"l\">" .. JS.s(f[0]) .. "</span><span class=\"c\">Fouls</span><span>" .. JS.s(f[1]) .. "</span><span class=\"l\">" .. JS.s(o[0]) .. "</span><span class=\"c\">Offsides</span><span>" .. JS.s(o[1]) .. "</span><span class=\"l\">" .. JS.s(y[0]) .. "</span><span class=\"c\">Yellow cards</span><span>" .. JS.s(y[1]) .. "</span><span class=\"l\">" .. JS.s(r[0]) .. "</span><span class=\"c\">Red cards</span><span>" .. JS.s(r[1]) .. "</span>"
	end
	
	Game.sendOff = function(p)
		p.off = true
		p.mesh.visible = false
		p.vel:set(0, 0, 0)
		p.slide = 0
		p.pos:set(0, 0, Game.FW + 6)
		if Game.ball.owner == p then
			Game.ball.owner = nil
		end
		if JS.t(Game.human[JS.key(p.team)]) and Game.ctrls[JS.key(p.team)] == p then
			local n = Game.nearestTo(p.team, Game.ball.pos, true)
			if JS.t(n) then
				Game.setCtrl(n)
			end
		end
		Game.updateBoard()
	end
	
	-- kind: 'behind' (slide from behind), 'slide' (slide that took the man, not the ball), 'tackle' (clumsy standing tackle)
	Game.foul = function(off, vic, kind)
		if Game.state.mode ~= "play" or (Game.state.goalTimer or NaN) > 0 or not JS.t(off) or not JS.t(vic) or off.team == vic.team then
			return
		end
		local r = math.random() * (if off.team == 1 and not JS.t(Game.human[1]) then 1.5 else 1)
		local card = nil
		local second = false
		if off.role == "GK" then
			kind = "none"
		end
		if kind == "none" then
			card = nil
		elseif kind == "behind" then
			card = (if r < 0.1 then "red" else (if r < 0.6 then "yellow" else nil))
		elseif kind == "slide" then
			card = (if r < 0.03 then "red" else (if r < 0.3 then "yellow" else nil))
		else
			card = (if r < 0.12 then "yellow" else nil)
		end
		local tm = vic.team
		local gx = Game.teams[JS.key(tm)].dir * Game.FL
		local x = Game.clamp(vic.pos.x, -Game.FL + 1, Game.FL - 1)
		local z = Game.clamp(vic.pos.z, -Game.FW + 1, Game.FW - 1)
		Game.state.fouls[JS.key(off.team)] += 1
		vic.stun = math.max(vic.stun, 0.9)
		if JS.t(off.st) then
			off.st.fo += 1
		end
		if card == "yellow" then
			Game.state.yel[JS.key(off.team)] += 1
			off.yc = JS.or_(off.yc, 0) + 1
			if (off.yc or NaN) >= 2 then
				card = "red"
				second = true
			end
		end
		if card == "red" then
			Game.state.red[JS.key(off.team)] += 1
			Game.sendOff(off)
		end
		if JS.t(card) then
			Game.evPush(JS.Object.assign({ ty = (if card == "red" then (if JS.t(second) then "2y" else "r") else "y"), t = off.team }, Game.evWho(off)))
			if JS.t(off.st) then
				if card == "red" and not JS.t(second) then
					off.st.r += 1
				else
					off.st.y += 1
				end
				if JS.t(second) then
					off.st.r += 1
				end
			end
		end
		Game.ball.owner = nil
		Game.ball.vel:set(0, 0, 0)
		local inBox = math.abs(x - gx) < 13 and math.abs(z) < 15
		local direct = not inBox and JS.hypot(gx - x, z) < 30 and math.abs(z) < 24
		-- for VAR: a standing tackle from the front, without a card, got the ball; from the side, from behind or sliding into him is a foul
		local front = ((off.pos.x - vic.pos.x) * math.cos(vic.facing) + (off.pos.z - vic.pos.z) * math.sin(vic.facing)) / JS.or_(Game.dxz(off.pos, vic.pos), 1)
		local clean = kind == "tackle" and not JS.t(card) and front > 0.5
		Game.state.lastFoul = {
			clean = clean,
			tm = tm,
			x = x,
			z = z,
			off = JS.m.indexOf(Game.all, off),
			card = card,
			second = second,
			inBox = inBox,
			direct = direct,
			time = Game.state.time,
			done = false,
		}
		if inBox or direct then
			Game.startFK(tm, x, z, inBox)
		else
			Game.restart(tm, x, z, "Free kick")
		end
		local who = JS.s(Game.tagOf(off)) .. " · " .. JS.s(Game.teams[JS.key(off.team)].name)
		local kt = (if inBox then "Penalty" else "Free kick")
		if JS.t(card) then
			Game.banner((if card == "red" then (if JS.t(second) then "Second yellow" else "Red card") else "Yellow card"), (if card == "red" then who .. " is sent off · " .. kt else who .. " · " .. kt), (if card == "red" then "r" else "y"), 2.6)
		else
			Game.banner("Foul", who .. " · " .. kt, "", 1.8)
		end
		Game.sfx.whistle(1)
		Game.commEv("foul", {
			o = JS.m.indexOf(Game.all, off),
			v = JS.m.indexOf(Game.all, vic),
			card = (if JS.t(card) then (if JS.t(second) then "second" else card) else nil),
			pen = (if inBox then 1 else 0),
		})
	end
	
	Game.fkGeom = function(fk, x, z)
		fk.dir = Game.teams[JS.key(fk.tm)].dir
		fk.gx = fk.dir * Game.FL
		fk.O = Game.THREE.Vector3.new(x, Game.BR, z)
		local ax = fk.gx - x
		local az = -z
		local L = JS.or_(JS.hypot(ax, az), 1)
		fk.A = Game.THREE.Vector3.new(ax / L, 0, az / L)
		fk.Lg = L
	end
	
	-- Direct free kick or penalty during the match: the camera sits behind the ball and the taker draws the shot
	Game.startFK = function(tm, x, z, pen)
		local T = Game.teams[JS.key(tm)]
		local Dt = Game.teams[1 - tm]
		Game.state.mode = "fk"
		Game.state.assistFor = nil
		Game.state.passFrom = nil
		Game.state.charge = -1
		Game.S_("#power").hidden = true
		Game.state.lastOn = nil
		Game.state.passOff = Game.state.lastOn
		Game.state.missOff = Game.state.passOff
		Game.state.offs = Game.state.missOff
		Game.clearTricks()
		local fk = {
			tm = tm,
			pen = pen,
			ph = "setup",
			t = 0,
			n = (function()
				Game.state.fkN = JS.or_(Game.state.fkN, 0) + 1
				return Game.state.fkN
			end)(),
			shot = nil,
			dv = nil,
			dvSet = false,
			myDive = nil,
			pending = false,
			out = nil,
			wall = JS.arr({}, 0),
		}
		if JS.t(pen) then
			x = T.dir * Game.SPOT
			z = 0
		end
		Game.fkGeom(fk, x, z)
		local sh = Game.setPieceTaker(T)
		local kp = Dt.players[0]
		fk.sh = JS.m.indexOf(Game.all, sh)
		fk.kp = JS.m.indexOf(Game.all, kp)
		Game.commEv((if JS.t(pen) then "penTake" else "fkDirect"), { p = fk.sh, t = tm })
		for _, p in JS.each(Game.all) do
			p.vel:set(0, 0, 0)
			p.slide = 0
			p.dive = nil
			p.kickAnim = 0
			p.stepAnim = 0
			p.touchAnim = 0
		end
		Game.ball.owner = nil
		Game.ball.vel:set(0, 0, 0)
		Game.ball.pos:copy(fk.O)
		sh.pos:copy(fk.O):addScaledVector(fk.A, -2.2)
		sh.pos.y = 0
		sh.facing = math.atan2(fk.A.z, fk.A.x)
		sh.stun = 0
		kp.pos:set(fk.gx - fk.dir * 0.45, 0, (if JS.t(pen) then 0 else Game.clamp(fk.O.z * 0.12, -1.5, 1.5)))
		kp.facing = (if (fk.dir or NaN) > 0 then math.pi else 0)
		kp.stun = 0
		if not JS.t(pen) then
			local wd = Game.THREE.Vector3.new(fk.gx, Game.BR, math.sign(JS.or_(z, 1)) * Game.GW * 0.45):sub(fk.O)
			wd.y = 0
			wd:normalize()
			local wc = fk.O:clone():addScaledVector(wd, 7.5)
			local px = -fk.A.z
			local pz = fk.A.x
			fk.wallLat = (wc.x - fk.O.x) * px + (wc.z - fk.O.z) * pz
			fk.wallAl = (wc.x - fk.O.x) * fk.A.x + (wc.z - fk.O.z) * fk.A.z
			JS.m.slice(Dt.players:filter(function(p) return p ~= kp and not JS.t(p.off) end):sort(function(a, b) return Game.dxz(a.pos, wc) - Game.dxz(b.pos, wc) end), 0, 4):forEach(function(p, i)
				local o = (i - 1.5) * 0.7
				p.pos:set(wc.x + px * o, 0, wc.z + pz * o)
				p.facing = math.atan2(fk.O.z - p.pos.z, fk.O.x - p.pos.x)
				p.stun = 0
				fk.wall:push(JS.m.indexOf(Game.all, p))
			end)
		end
		local busy = JS.Set.new(JS.cat(JS.arr({ [0] = sh, kp }, 2), fk.wall:map(function(i) return Game.all[JS.key(i)] end)))
		for _, p in JS.each(Game.all) do
			if busy:has(p) or JS.t(p.off) then
				continue
			end
			if JS.t(pen) then
				if math.abs(p.pos.x - fk.gx) < 14.5 and math.abs(p.pos.z) < 16.5 then
					p.pos.x = fk.gx - fk.dir * 15.5
				end
			else
				local d = Game.dxz(p.pos, fk.O)
				if d < 8 then
					if d > 0.01 then
						p.pos.x = fk.O.x + (p.pos.x - fk.O.x) * 8 / d
						p.pos.z = fk.O.z + (p.pos.z - fk.O.z) * 8 / d
					else
						p.pos.x -= fk.dir * 8
					end
				end
			end
			p.pos.x = Game.clamp(p.pos.x, -Game.FL - 2, Game.FL + 2)
			p.pos.z = Game.clamp(p.pos.z, -Game.FW - 2, Game.FW + 2)
		end
		if JS.t(Game.human[JS.key(tm)]) then
			Game.setCtrl(sh)
		end
		-- you can move a player who isn't in the wall
		if JS.t(Game.human[1 - tm]) and JS.m.includes(fk.wall, JS.m.indexOf(Game.all, Game.ctrls[1 - tm])) then
			local n = Dt.players:filter(function(p) return not JS.t(p.off) and p ~= kp and not busy:has(p) end):sort(function(a, b) return Game.dxz(a.pos, fk.O) - Game.dxz(b.pos, fk.O) end)[0]
			if JS.t(n) then
				Game.setCtrl(n)
			end
		end
		busy:delete(sh)
		fk.mv = {
			kind = (if JS.t(pen) then "Penalty" else "Direct"),
			tm = tm,
			tk = sh,
			O = fk.O,
			fixed = busy,
			keeper = kp,
			kz = kp.pos.z,
		}
		Game.state.fk = fk
		Game.fkShowUI(true)
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	Game.fkShowUI = function(on)
		if JS.t(on) then
			Game.show("#touch", false)
		else
			Game.show("#soMsg", false)
			Game.show("#soDive", false)
			if JS.t(Game.touchOn) and Game.state.mode ~= "so" then
				Game.show("#touch", true)
			end
		end
		Game.fkKey = ""
	end
	
	Game.fkRender = function()
		local fk = Game.state.fk
		if not JS.t(fk) or Game.state.mode ~= "fk" then
			return
		end
		local mine = fk.tm == Game.net.me
		local aimPh = fk.ph == "aim" or fk.ph == "setup"
		local key = (JS.arr({ [0] = fk.n, fk.ph, fk.myDive, fk.pending }, 4)):join("|")
		if key == Game.fkKey then
			return
		end
		Game.fkKey = key
		local msg = ""
		if aimPh and mine then
			msg = (if JS.t(fk.pending) then "Shot sent…" else (if JS.t(fk.pen) then "Penalty! Drag a line from the ball to where you want it to go. Draw faster to hit it harder." else "Free kick: drag a line from the ball toward goal. Curve it round the wall, and draw faster to hit it harder."))
		elseif aimPh then
			msg = (if JS.t(fk.pen) then (if fk.myDive == nil or fk.myDive == nil then JS.s(Game.teams[JS.key(fk.tm)].name) .. " penalty. Pick your keeper's dive." else "Dive picked. Wait for the kick…") else JS.s(Game.teams[JS.key(fk.tm)].name) .. " free kick…")
		end
		Game.S_("#soMsg").textContent = msg
		Game.show("#soMsg", not not JS.t(msg))
		Game.show("#soDive", aimPh and not mine and fk.pen)
		JS.document.querySelectorAll("#soDive button"):forEach(function(b) return b.setAttribute("aria-pressed", JS.String(JS.num(b.dataset.s) == fk.myDive)) end)
	end
	
	Game.fkDive = function(sd)
		local fk = Game.state.fk
		if not JS.t(fk) or not JS.t(fk.pen) or not (fk.ph == "aim" or fk.ph == "setup") or 1 - fk.tm ~= Game.net.me then
			return
		end
		fk.myDive = sd
		Game.fkKey = ""
		if JS.t(Game.guest()) then
			Game.sendEv("g", sd)
			return
		end
		fk.dv = sd * fk.dir
		-- left and right as seen on screen: the view is turned round when they attack the other way
		fk.dvSet = true
	end
	
	aiFK = function(fk)
		local acc = (if fk.tm == 1 and not JS.t(Game.net.on) then Game.D.acc else 0.72)
		local side = (if math.random() < 0.5 then -1 else 1)
		if not JS.t(fk.pen) then
			side = -math.sign(JS.or_(fk.O.z, side))
			if math.random() < 0.35 then
				side = -side
			end
		end
		local tz = Game.clamp(side * Game.rand(2.4, 4.3) + (math.random() - 0.5) * (1 - acc) * 5, -Game.GW - 1.5, Game.GW + 1.5)
		local ty = (if JS.t(fk.pen) then (if math.random() < 0.6 then Game.rand(0.25, 1.1) else Game.rand(1.2, 2.3)) else Game.clamp(Game.rand(0.9, 2.3) + (math.random() - 0.5) * (1 - acc) * 2, 0.3, 3.4))
		local E = Game.THREE.Vector3.new(fk.gx, ty, tz)
		local uw = (if JS.t(fk.pen) then 0.5 else Game.clamp(fk.wallAl / fk.Lg, 0.05, 0.95))
		local h = 0.3 * ty
		local bend = (math.random() - 0.5) * 0.8
		if not JS.t(fk.pen) then
			h = (math.max(0, (2.5 - Game.lerp(Game.BR, ty, uw)) / math.sin(math.pi * uw)) + Game.rand(0, 0.3)) * (if math.random() < 0.15 then 0.6 else 1)
			bend = -side * Game.rand(0.6, 1.8)
		end
		local pts = JS.arr({}, 0)
		for k = 0, 23 do
			local u = k / 23
			local P = fk.O:clone():lerp(E, u)
			P.y = math.max(Game.BR, Game.lerp(Game.BR, ty, u) + math.sin(u * math.pi) * h)
			P.z += math.sin(u * math.pi) * bend
			pts:push(P)
		end
		return { pts = pts, v = (if JS.t(fk.pen) then Game.rand(16, 27) else Game.rand(20, 27)) }
	end
	
	Game.fkStep = function(dt)
		local fk = Game.state.fk
		fk.t += dt
		for _, p in JS.each(Game.all) do
			p.kickAnim -= dt
			p.stun -= dt
			if JS.t(p.dive) then
				p.dive.t += dt
			end
		end
		local sh = Game.all[JS.key(fk.sh)]
		local kp = Game.all[JS.key(fk.kp)]
		if JS.t(fk.mv) then
			Game.restartMove(fk.mv, dt, fk.ph == "run", fk.ph == "flight")
		end
		if fk.ph == "setup" then
			if (fk.t or NaN) > 1.5 then
				fk.ph = "aim"
				fk.t = 0
			end
			return
		end
		if fk.ph == "aim" then
			if not JS.t(Game.human[JS.key(fk.tm)]) and (fk.t or NaN) > 1.8 then
				fk.shot = aiFK(fk)
			end
			if JS.t(Game.net.on) and (fk.t or NaN) > 20 and not JS.t(fk.shot) then
				fk.shot = aiFK(fk)
			end
			if JS.t(fk.shot) then
				fk.ph = "run"
				fk.t = 0
			end
			return
		end
		if fk.ph == "run" then
			local u = math.min(1, fk.t / 0.5)
			local m = (if u < 1 then 3.4 else 0)
			sh.pos:copy(fk.O):addScaledVector(fk.A, -Game.lerp(2.2, 0.5, u))
			sh.pos.y = 0
			sh.facing = math.atan2(fk.A.z, fk.A.x)
			sh.vel:set(fk.A.x * m, 0, fk.A.z * m)
			if u >= 1 then
				fkStrike()
			end
			return
		end
		if fk.ph == "flight" then
			local L = fk.len
			local d = math.min(L, fk.t * fk.shot.v)
			local pts = fk.shot.pts
			local acc = 0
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
			if fk.keepZ ~= nil and JS.t(kp.dive) then
				kp.pos.z += (fk.keepZ - kp.pos.z) * math.min(1, dt * 7)
			end
			if d >= (L or NaN) then
				fkResolve()
			end
		end
	end
	
	fkStrike = function()
		local fk = Game.state.fk
		local sh = Game.all[JS.key(fk.sh)]
		local kp = Game.all[JS.key(fk.kp)]
		local pts = fk.shot.pts
		Game.chalExpire()
		sh.kickAnim = 0.28
		sh.vel:set(0, 0, 0)
		Game.sfx.kick(Game.clamp((fk.shot.v - 10) / 24, 0.2, 1))
		-- stretch the drawn path so it ends on the goal line
		local E = pts[JS.len(pts) - 1]
		local ex = E.x - fk.O.x
		local want = fk.gx - fk.O.x
		if math.abs(ex) > 0.5 and math.sign(ex) == math.sign(want) then
			local s = want / ex
			for _, q in JS.each(pts) do
				q.x = fk.O.x + (q.x - fk.O.x) * s
			end
		end
		if not JS.t(fk.pen) then
			local px = -fk.A.z
			local pz = fk.A.x
			for k = 1, JS.len(pts) - 1 do
				local q = pts[k]
				local al = (q.x - fk.O.x) * fk.A.x + (q.z - fk.O.z) * fk.A.z
				if al >= (fk.wallAl or NaN) then
					local lat = (q.x - fk.O.x) * px + (q.z - fk.O.z) * pz
					if math.abs(lat - fk.wallLat) < 1.4 + Game.BR and (q.y or NaN) < 2.15 then
						fk.out = "wall"
						fk.shot.pts = JS.m.slice(pts, 0, k + 1)
						pts = fk.shot.pts
					end
					break
				end
			end
		end
		fk.len = Game.pathLen(pts)
		local T = fk.len / fk.shot.v
		E = pts[JS.len(pts) - 1]
		local az = math.abs(E.z)
		local dv = nil
		if not JS.t(fk.out) then
			local barHit = math.abs(E.y - Game.GH) < Game.BR + 0.12 and az < Game.GW + 0.1
			local postHit = math.abs(az - Game.GW) < Game.BR + 0.12 and (E.y or NaN) < Game.GH + 0.1
			if math.abs(E.x - fk.gx) > 1 then
				fk.out = "miss"
			elseif barHit then
				fk.out = "bar"
			elseif postHit then
				fk.out = "post"
			elseif az > (Game.GW or NaN) or (E.y or NaN) > (Game.GH or NaN) then
				fk.out = "miss"
			elseif JS.t(fk.pen) then
				if not JS.t(fk.dvSet) then
					local read = JS.or_(({ easy = 0.22, normal = 0.34, hard = 0.5 })[JS.key((if kp.team == 1 and not JS.t(Game.net.on) then Game.state.diff else "normal"))], 0.34)
					fk.dv = (if math.random() < (read or NaN) then (if az < 1.1 then 0 else math.sign(E.z)) else (JS.arr({ [0] = -1, 0, 1 }, 3))[JS.bor(math.random() * 3, 0)])
				end
				dv = fk.dv
				local reach = Game.reach2(T)
				local hr = 2.35 - math.max(0, az - 2.5) * 0.25
				fk.out = (if (if dv == 0 then az < 1.15 and (E.y or NaN) < 2.35 else (math.sign(E.z) == dv or az < 0.6) and az < (reach or NaN) and (E.y or NaN) < hr) then "save" else "goal")
			else
				local gap = E.z - kp.pos.z
				local mult = (if kp.team == 1 and not JS.t(Game.net.on) then JS.or_(({ easy = 0.8, normal = 1, hard = 1.2 })[JS.key(Game.state.diff)], 1) else 1)
				local reach = (1 + 2.6 * math.min(T, 1.1)) * mult
				fk.out = (if math.abs(gap) < reach and (E.y or NaN) < 2.45 and math.random() < 0.82 then "save" else "goal")
				dv = (if math.abs(gap) < 0.8 then 0 else math.sign(gap))
			end
		else
			dv = nil
		end
		if dv == nil and fk.out ~= "wall" then
			local g = E.z - kp.pos.z
			dv = (if math.abs(g) < 0.8 then 0 else math.sign(g))
		end
		if dv ~= nil then
			fk.keepZ = (if fk.out == "save" then Game.clamp(E.z, -3.6, 3.6) else kp.pos.z + dv * math.min(2.6, Game.reach2(T)))
			kp.dive = { s = dv * fk.dir, t = 0 }
		end
		fk.ph = "flight"
		fk.t = 0
	end
	
	fkEnd = function()
		local fk = Game.state.fk
		fk.ph = "done"
		Game.state.mode = "play"
		Game.state.freeze = 0
		Game.ball.owner = nil
		Game.ball.gkTried = true
		Game.fkShowUI(false)
		for _, p in JS.each(JS.arr({ [0] = Game.all[JS.key(fk.sh)], Game.all[JS.key(fk.kp)] }, 2)) do
			p.vel:set(0, 0, 0)
		end
		Game.gkLand(Game.all[JS.key(fk.kp)])
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	fkResolve = function()
		local fk = Game.state.fk
		local v = fk.shot.v
		local sh = Game.all[JS.key(fk.sh)]
		local kp = Game.all[JS.key(fk.kp)]
		local dir = fk.dir
		local d = Game.ball.vel:clone()
		local out = fk.out
		local E = Game.ball.pos:clone()
		if (d:lengthSq() or NaN) < 0.000001 then
			d:copy(fk.A)
		end
		d:normalize()
		Game.state.shots[JS.key(fk.tm)] += 1
		Game.state.lastKicker = sh
		Game.state.lastTouch = fk.tm
		fkEnd()
		if out == "goal" then
			Game.ball.vel:copy(d):multiplyScalar(v * 0.55)
			Game.ball.pos.x = fk.gx + dir * 0.3
			Game.ball.netIn = true
			Game.state.goalKind = (if JS.t(fk.pen) then "pen" else "fk")
			Game.goal(fk.tm)
			return
		end
		if out == "save" then
			kp.stun = 0.7
			if (v or NaN) < 21 and math.random() < 0.5 then
				kp.stun = 0
				Game.take(kp)
				Game.gkLandHold(kp)
			else
				Game.ball.vel:set(-dir * v * 0.3, 3 + math.random() * 2, (math.random() - 0.5) * 8)
				Game.state.lastTouch = kp.team
				kp.kickCD = 0.5
			end
			Game.banner("Saved!", JS.s(Game.teams[JS.key(kp.team)].name) .. " keeper", (if kp.team == 0 then "h" else "a"), 1.6)
			Game.sfx.kick(0.5)
			Game.svInc(fk.kp)
			Game.commEv("save", { p = fk.kp, t = kp.team, hold = (if Game.ball.owner == kp then 1 else 0) })
			return
		end
		if out == "post" then
			Game.ball.pos.x = fk.gx - dir * (Game.BR + 0.2)
			Game.ball.vel:set(-dir * v * 0.25, 1.5, -math.sign(JS.or_(E.z, 1)) * 5)
			Game.banner("Off the post!", "", "", 1.4)
			Game.sfx.kick(0.7)
			Game.commEv("wood", { bar = 0 })
			return
		end
		if out == "bar" then
			Game.ball.pos.x = fk.gx - dir * (Game.BR + 0.2)
			Game.ball.pos.y = math.min(Game.ball.pos.y, Game.GH - 0.05)
			Game.ball.vel:set(-dir * v * Game.rand(0.25, 0.4), (if (E.y or NaN) >= (Game.GH or NaN) then Game.rand(3, 5) else -Game.rand(2, 4)), (math.random() - 0.5) * 4)
			Game.banner("Off the bar!", "", "", 1.4)
			Game.sfx.kick(0.8)
			Game.commEv("wood", { bar = 1 })
			return
		end
		if out == "wall" then
			Game.ball.vel:set(-fk.A.x * v * 0.3 + Game.rand(-3, 3), 2.5, -fk.A.z * v * 0.3 + Game.rand(-3, 3))
			Game.state.lastTouch = 1 - fk.tm
			Game.banner("Blocked", "Into the wall", "", 1.4)
			Game.sfx.kick(0.6)
			Game.commEv("wall", {})
			return
		end
		Game.ball.vel:copy(d):multiplyScalar(v)
		Game.banner((if (E.y or NaN) > (Game.GH or NaN) then "Over the bar" else "Wide"), "", "", 1.4)
		Game.commEv("miss", { p = fk.sh, over = (if (E.y or NaN) > (Game.GH or NaN) then 1 else 0) })
	end
	
	-- setters: other modules can read these variables but only this module can assign them
	Game.setFkKey = function(v)
		Game.fkKey = v
		return Game.fkKey
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.fkKey = ""
	end
end
