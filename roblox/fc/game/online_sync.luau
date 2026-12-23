-- Made from src/online/sync.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local partnerPresence, cleanSummary, applyState
	-- ----- Online: match sync -----
	Game.netSend = function(force)
		local now = JS.performance.now()
		if not JS.t(Game.net.game) or not JS.t(force) and now - Game.net.sendT < 48 then
			return
		end
		Game.net.sendT = now
		if JS.t(Game.net.host) then
			Game.net.frame += 1
			local st = {
				k = Game.net.frame,
				P = Game.all:map(function(p)
					return JS.arr({ [0] = Game.r2(p.pos.x), Game.r2(p.pos.z), Game.r2(p.facing), Game.r2(p.vel.x), Game.r2(p.vel.z), Game.r2(math.max(0, p.kickAnim)), Game.r2(math.max(0, p.stun)), Game.r2(math.max(0, JS.or_(p.touchAnim, 0))), JS.or_(p.touchFoot, 0), Game.r2(math.max(0, JS.or_(p.stepAnim, 0))), (if (p.stepLeg or NaN) < 0 then -1 else 1) * (1 + math.max(0, JS.m.indexOf(Game.SK_KEYS, JS.or_(p.skK, "stepover")))), Game.r2(math.max(0, JS.or_(p.slide, 0))), Game.r2((if JS.t(p.celeb) then p.celeb.t else 0)), Game.r2(math.max(0, JS.or_(p.header, 0))), (if JS.t(p.celeb) then (if JS.t(p.celeb.gk) then -1 else Game.celebCode(p.celeb)) else 0), Game.r2((if JS.t(p.trick) then p.trick.t else 0)), Game.trickCode(p.trick), Game.r2(math.max(0, JS.or_(p.fallT, 0))), (Game.r2(JS.or_(p.thr, 0))) }, 19)
				end),
				gp = Game.teams:map(function(T)
					return (if JS.t(JS.at(T.players, 0).gkP) then JS.at(T.players, 0).gkP:map(Game.r2) else 0)
				end),
				B = JS.arr({ [0] = Game.r2(Game.ball.pos.x), Game.r2(Game.ball.pos.y), Game.r2(Game.ball.pos.z), Game.r2(Game.ball.vel.x), Game.r2(Game.ball.vel.y), (Game.r2(Game.ball.vel.z)) }, 6),
				o = (if JS.t(Game.ball.owner) then JS.m.indexOf(Game.all, Game.ball.owner) else -1),
				c = JS.arr({ [0] = JS.m.indexOf(Game.all, JS.at(Game.ctrls, 0)), (JS.m.indexOf(Game.all, JS.at(Game.ctrls, 1))) }, 2),
				s = JS.arr({ [0] = JS.at(Game.state.score, 0), JS.at(Game.state.score, 1) }, 2),
				t = Game.r2(Game.state.clock),
				g = Game.r2(Game.state.goalTimer),
				kn = Game.state.kickoffNext,
				lk = (if JS.t(Game.state.lastKicker) then JS.m.indexOf(Game.all, Game.state.lastKicker) else -1),
				ml = Game.state.matchLen,
				et = (if JS.t(Game.state.et) then Game.state.et.len else 0),
				m = Game.state.mode,
				ht = Game.r2(JS.or_(Game.state.halfT, 0)),
				pe = Game.state.pens,
				so = (if JS.t(Game.state.so) then {
					k = Game.state.so.k,
					tm = Game.state.so.tm,
					ph = Game.state.so.ph,
					tk = Game.state.so.tk,
					kp = Game.state.so.kp,
					n = Game.state.so.n,
					dv = (if Game.state.so.ph == "flight" or Game.state.so.ph == "result" then Game.state.so.dv else nil),
					dt = Game.r2((if JS.t(JS.at(Game.all, Game.state.so.kp)) and JS.t(JS.at(Game.all, Game.state.so.kp).dive) then JS.at(Game.all, Game.state.so.kp).dive.t else 0)),
					md = (if JS.t(Game.state.so.dvSet) and Game.state.so.tm == 0 then Game.state.so.dv else nil),
				} else nil),
				bn = Game.net.bn,
				kc = Game.net.kc,
				wc = Game.net.wc,
				wn = Game.net.wn,
				rc = Game.net.rc,
				sh = JS.arr({ [0] = JS.at(Game.state.shots, 0), JS.at(Game.state.shots, 1) }, 2),
				po = JS.arr({ [0] = Game.r2(JS.at(Game.state.poss, 0)), (Game.r2(JS.at(Game.state.poss, 1))) }, 2),
				fo = Game.state.fouls,
				ms = (if Game.state.mode == "end" then Game.state.summary else nil),
				bh = JS.or_(Game.state.bench, nil),
				sl = JS.or_(Game.state.subLog, JS.arr({}, 0)),
				ch = (if JS.t(Game.state.chal) then Game.state.chal else JS.arr({ [0] = 1, 1 }, 2)),
				sc = (if JS.t(Game.state.subC) and not JS.t(Game.state.subC.guest) then JS.arr({ [0] = JS.m.indexOf(Game.all, Game.state.subC.p), Game.state.subC.ti, Game.state.subC.q.b.num, Game.state.subC.q.b.look, Game.state.subC.t }, 5) else nil),
				sn = (if JS.t(Game.state.subsLeft) then Game.state.subsLeft else JS.arr({ [0] = 5, 5 }, 2)),
				sm = Game.all:map(function(p) return JS.round((if p.stam ~= nil then p.stam else 1) * 100) end),
				gf = (if JS.t(Game.ball.owner) and JS.t(Game.ball.owner.feet) then 1 else 0),
				cn = (if JS.t(Game.state.corners) then Game.state.corners else JS.arr({ [0] = 0, 0 }, 2)),
				cm = Game.comm.log,
				ofn = (if JS.t(Game.state.offN) then Game.state.offN else JS.arr({ [0] = 0, 0 }, 2)),
				ol = (if (Game.offVis.t or NaN) > 0 then JS.arr({ [0] = Game.r2(Game.offVis.a), Game.r2(Game.offVis.b), (Game.r2(Game.offVis.t)) }, 3) else nil),
				cd = JS.arr({ [0] = Game.state.yel, Game.state.red }, 2),
				off = Game.all:map(function(p, i) return (if JS.t(p.off) then i else -1) end):filter(function(i) return (i or NaN) >= 0 end),
				ko = (if JS.t(Game.state.koLock) then Game.state.koLock.tm else -1),
				sp = (if Game.state.mode == "sp" and JS.t(Game.state.sp) then {
					kind = Game.state.sp.kind,
					tm = Game.state.sp.tm,
					n = Game.state.sp.n,
					ph = Game.state.sp.ph,
					tk = Game.state.sp.tk,
					O = JS.arr({ [0] = Game.r2(Game.state.sp.O.x), Game.r2(Game.state.sp.O.y), (Game.r2(Game.state.sp.O.z)) }, 3),
					L = JS.arr({ [0] = Game.r2(Game.state.sp.L.x), (Game.r2(Game.state.sp.L.z)) }, 2),
				} else nil),
				fk = (if Game.state.mode == "fk" and JS.t(Game.state.fk) then {
					tm = Game.state.fk.tm,
					n = Game.state.fk.n,
					ph = Game.state.fk.ph,
					pen = Game.state.fk.pen,
					O = JS.arr({ [0] = Game.r2(Game.state.fk.O.x), (Game.r2(Game.state.fk.O.z)) }, 2),
					kp = Game.state.fk.kp,
					dv = (if Game.state.fk.ph == "flight" and JS.t(JS.at(Game.all, Game.state.fk.kp).dive) then JS.at(Game.all, Game.state.fk.kp).dive.s else nil),
					dt = Game.r2((if JS.t(JS.at(Game.all, Game.state.fk.kp).dive) then JS.at(Game.all, Game.state.fk.kp).dive.t else 0)),
				} else nil),
			}
			-- which celebration; -1 is the keeper's
			Game.net.game.presence({ st = st }).catch(function() end)
		else
			local iw = Game.inputWorld()
			Game.net.game.presence({
				inp = {
					h = (function()
						Game.net.hb += 1
						return Game.net.hb
					end)(),
					x = Game.r2(iw.x),
					z = Game.r2(iw.z),
					sp = Game.localSprint(),
					ev = Game.net.evs,
					shot = JS.or_(Game.net.shot, nil),
				},
			}).catch(function() end)
		end
	end
	
	Game.sendEv = function(type, a, b)
		Game.net.evSeq += 1
		Game.net.evs:push(JS.arr({ [0] = Game.net.evSeq, type, JS.or_(a, 0), JS.or_(b, 0) }, 4))
		if (JS.len(Game.net.evs) or NaN) > 8 then
			Game.net.evs:shift()
		end
		Game.netSend(true)
	end
	
	Game.netReadInput = function()
		local inp = JS.or_(partnerPresence(), {}).inp
		local now = JS.performance.now()
		if JS.t(inp) and JS.typeof(inp) == "object" then
			local n, sh, so
			if inp.h ~= Game.net.lastHb then
				Game.net.lastHb = inp.h
				Game.net.lastRecv = now
			end
			n = function(v) return Game.clamp(JS.or_(JS.Number(v), 0), -1, 1) end
			Game.net.remoteIn = { x = n(inp.x), z = n(inp.z), sp = inp.sp == true }
			if JS.Array.isArray(inp.ev) then
				for _, e in JS.each(inp.ev) do
					if not JS.Array.isArray(e) then
						continue
					end
					local sq = JS.Number(JS.at(e, 0))
					if not ((sq or NaN) > (Game.net.remoteSeq or NaN)) then
						continue
					end
					Game.net.remoteSeq = sq
					if JS.at(e, 1) == "p" then
						Game.actionPass(1)
					elseif JS.at(e, 1) == "k" then
						Game.doShoot(1, Game.clamp(JS.or_(JS.Number(JS.at(e, 2)), 0), 0, 1), n(JS.at(e, 3)))
					elseif JS.at(e, 1) == "t" then
						if JS.t(Game.ball.owner) and Game.ball.owner.team == 0 then
							Game.tryTackle(JS.at(Game.ctrls, 1))
						end
					elseif JS.at(e, 1) == "s" then
						Game.manualSwitch(1)
					elseif JS.at(e, 1) == "v" then
						Game.doStepover(1)
					elseif JS.at(e, 1) == "b" then
						Game.doTrick(1)
					elseif JS.at(e, 1) == "chal" then
						Game.challenge(1)
					elseif JS.at(e, 1) == "dv" then
						Game.doDive(1)
					elseif JS.at(e, 1) == "sub" then
						Game.chosenSub(1, JS.bor(JS.at(e, 2), 0), JS.bor(JS.at(e, 3), 0))
					elseif JS.at(e, 1) == "r" then
						Game.gkRush(1)
					elseif JS.at(e, 1) == "d" then
						Game.gkAct(1, nil, Game.clamp(JS.or_(JS.Number(JS.at(e, 2)), 0), -Game.FL, Game.FL), Game.clamp(JS.or_(JS.Number(JS.at(e, 3)), 0), -Game.FW, Game.FW))
					elseif JS.at(e, 1) == "e" then
						Game.actionLob(1)
					elseif JS.at(e, 1) == "z" then
						Game.doSlide(1)
					elseif JS.at(e, 1) == "g" and Game.state.mode == "fk" then
						local fk = Game.state.fk
						if JS.t(fk) and JS.t(fk.pen) and fk.tm == 0 and (fk.ph == "aim" or fk.ph == "setup") then
							fk.dv = math.sign(JS.or_(JS.Number(JS.at(e, 2)), 0))
							fk.dvSet = true
						end
					elseif JS.at(e, 1) == "g" then
						local so = Game.state.so
						if Game.state.mode == "so" and JS.t(so) and so.tm == 0 and (so.ph == "aim" or so.ph == "setup") then
							so.dv = math.sign(JS.or_(JS.Number(JS.at(e, 2)), 0))
							so.dvSet = true
						end
					end
				end
			end
			sh = inp.shot
			so = Game.state.so
			if Game.state.mode ~= "subc" and JS.t(sh) and JS.typeof(sh) == "object" and (JS.Number(sh.n) or NaN) > (JS.or_(Game.net.shotN, 0) or NaN) then
				Game.net.shotN = JS.Number(sh.n)
				local spx = Game.state.sp
				if Game.state.mode == "sp" and JS.t(spx) and spx.tm == 1 and spx.ph == "aim" and not JS.t(spx.shot) and JS.Array.isArray(sh.p) and JS.len(sh.p) == 72 then
					local v = sh.p:map(function(x) return JS.Number(x) end)
					if v:every(JS.Number.isFinite) then
						local pts = JS.arr({}, 0)
						for i = 0, 23 do
							pts:push(Game.THREE.Vector3.new(Game.clamp(JS.at(v, i * 3), -Game.FL - 2, JS.add(Game.FL, 2)), Game.clamp(JS.at(v, i * 3 + 1), Game.BR, 12), Game.clamp(JS.at(v, i * 3 + 2), -Game.FW - 1, JS.add(Game.FW, 1))))
						end
						spx.shot = { pts = pts, v = Game.clamp(JS.or_(JS.Number(sh.v), 16), 8, 34) }
					end
				end
				local fk = Game.state.fk
				if Game.state.mode == "fk" and JS.t(fk) and fk.tm == 1 and fk.ph == "aim" and not JS.t(fk.shot) and JS.Array.isArray(sh.p) and JS.len(sh.p) == 72 then
					local v = sh.p:map(function(x) return JS.Number(x) end)
					if v:every(JS.Number.isFinite) then
						local pts = JS.arr({}, 0)
						for i = 0, 23 do
							pts:push(Game.THREE.Vector3.new(Game.clamp(JS.at(v, i * 3), -Game.FL - 2, JS.add(Game.FL, 2)), Game.clamp(JS.at(v, i * 3 + 1), Game.BR, 9), Game.clamp(JS.at(v, i * 3 + 2), -Game.FW, Game.FW)))
						end
						fk.shot = { pts = pts, v = Game.clamp(JS.or_(JS.Number(sh.v), 18), 10, 34) }
					end
				end
				if Game.state.mode == "so" and JS.t(so) and so.tm == 1 and so.ph == "aim" and not JS.t(so.shot) and JS.Array.isArray(sh.p) and JS.len(sh.p) == 72 then
					local v = sh.p:map(function(x) return JS.Number(x) end)
					if v:every(JS.Number.isFinite) then
						local pts = JS.arr({}, 0)
						for i = 0, 23 do
							pts:push(Game.THREE.Vector3.new(Game.clamp(JS.at(v, i * 3), Game.SPOT - 1, JS.add(Game.FL, 1)), Game.clamp(JS.at(v, i * 3 + 1), Game.BR, 9), Game.clamp(JS.at(v, i * 3 + 2), -16, 16)))
						end
						so.shot = { pts = pts, v = Game.clamp(JS.or_(JS.Number(sh.v), 18), 10, 34) }
					end
				end
			end
		end
		if now - Game.net.lastRecv > 8000 then
			Game.netAbort("Lost connection to your opponent.")
		end
	end
	
	Game.netFollow = function(dt)
		local st = JS.or_(partnerPresence(), {}).st
		local now = JS.performance.now()
		if JS.t(st) and JS.typeof(st) == "object" and st ~= Game.net.lastSt then
			Game.net.lastSt = st
			if st.k ~= Game.net.lastHb then
				Game.net.lastHb = st.k
				Game.net.lastRecv = now
			end
			applyState(st)
			if Game.state.mode == "end" or Game.state.mode == "menu" then
				return
			end
		end
		for _, p in JS.each(Game.all) do
			p.kickAnim -= dt
			p.stun -= dt
			p.touchAnim = JS.or_(p.touchAnim, 0) - dt
			p.stepAnim = JS.or_(p.stepAnim, 0) - dt
			p.slide = math.max(0, JS.or_(p.slide, 0) - dt)
			p.header = JS.or_(p.header, 0) - dt
			if JS.t(p.dive) then
				p.dive.t = JS.add(p.dive.t, dt)
				if Game.state.mode == "play" and (p.dive.t or NaN) > 1.3 or Game.state.mode == "sp" then
					p.dive = nil
				end
			end
			if JS.t(p.net) then
				p.net.x += p.vel.x * dt
				p.net.z += p.vel.z * dt
				local k = math.min(1, dt * 12)
				p.pos.x += (p.net.x - p.pos.x) * k
				p.pos.z += (p.net.z - p.pos.z) * k
				p.facing = Game.lerpAngle(p.facing, p.net.f, math.min(1, dt * 12))
			end
		end
		if JS.t(Game.ball.net) then
			Game.ball.net.x += Game.ball.vel.x * dt
			Game.ball.net.z += Game.ball.vel.z * dt
			Game.ball.net.y = math.max(Game.BR, JS.add(Game.ball.net.y, Game.ball.vel.y * dt))
			local k = math.min(1, dt * 14)
			local ox = Game.ball.pos.x
			local oz = Game.ball.pos.z
			Game.ball.pos.x += (Game.ball.net.x - Game.ball.pos.x) * k
			Game.ball.pos.y += (Game.ball.net.y - Game.ball.pos.y) * k
			Game.ball.pos.z += (Game.ball.net.z - Game.ball.pos.z) * k
			local dx = Game.ball.pos.x - ox
			local dz = Game.ball.pos.z - oz
			local d = JS.hypot(dx, dz)
			if d > 0.0001 then
				Game.ballMesh:rotateOnWorldAxis(Game.THREE.Vector3.new(dz / d, 0, -dx / d), d / Game.BR)
			end
		end
		if (Game.state.goalTimer or NaN) > 0 then
			Game.state.goalTimer -= dt
		end
		if (Game.state.charge or NaN) >= 0 then
			Game.state.charge += dt / 1.05
			Game.S_("#powerFill").style.width = JS.s(math.min(100, Game.state.charge * 100)) .. "%"
			if (Game.state.charge or NaN) >= 1.12 then
				Game.releaseCharge()
			end
		end
		Game.netSend(false)
		if now - Game.net.lastRecv > 8000 then
			Game.netAbort("Lost connection to your opponent.")
		end
	end
	
	-- the summary comes from the opponent's computer and is shown as HTML, so keep only the expected fields as plain numbers and text
	cleanSummary = function(ms)
		local o, int, txt, pm
		o = function(v) return (if JS.t(v) and JS.typeof(v) == "object" then v else {}) end
		int = function(v, hi) return Game.clamp(JS.or_(math.floor(JS.Number(v)), 0), 0, hi) end
		txt = function(v, n)
			if n == nil then n = 40 end
			return (if JS.typeof(v) == "string" then JS.m.slice(v, 0, n) else "")
		end
		pm = o(ms.pm)
		return {
			pm = {
				t = (if pm.t == 1 then 1 else 0),
				abbr = txt(pm.abbr, 4),
				n = int(pm.n, 99),
				nm = txt(pm.nm),
				role = txt(pm.role, 3),
				rating = Game.clamp(JS.or_(JS.Number(pm.rating), 0), 0, 10),
				line = txt(pm.line, 160),
			},
			ev = JS.m.slice((if JS.Array.isArray(ms.ev) then ms.ev else JS.arr({}, 0)), 0, 40):map(function(x)
				local e = o(x)
				return {
					t = (if e.t == 1 then 1 else 0),
					ty = txt(e.ty, 4),
					m = int(e.m, 130),
					n = int(e.n, 99),
					nm = txt(e.nm),
					kind = txt(e.kind, 10),
					as = (if JS.t(e.as) and JS.typeof(e.as) == "object" then { n = int(e.as.n, 99), nm = txt(e.as.nm) } else nil),
					hand = not not JS.t(e.hand),
					dive = not not JS.t(e.dive),
					dis = (if e.dis == true then "overturned" else txt(e.dis)),
					on = int(e.on, 99),
					onNm = txt(e.onNm),
					off = int(e.off, 99),
					offNm = txt(e.offNm),
				}
			end),
		}
	end
	
	applyState = function(st)
		local num, P, celebrating, cnt, bn
		num = function(v)
			local n = JS.Number(v)
			return (if JS.Number.isFinite(n) then n else 0)
		end
		if JS.Array.isArray(st.P) and JS.len(st.P) == JS.len(Game.all) then
			st.P:forEach(function(a, i)
				if not JS.Array.isArray(a) or (JS.len(a) or NaN) < 7 then
					return
				end
				local p = JS.at(Game.all, i)
				local v = a:map(num)
				if not JS.t(p.net) or JS.hypot(p.pos.x - JS.at(v, 0), p.pos.z - JS.at(v, 1)) > 4 then
					p.pos.x = JS.at(v, 0)
					p.pos.z = JS.at(v, 1)
					p.facing = JS.at(v, 2)
				end
				p.net = { x = JS.at(v, 0), z = JS.at(v, 1), f = JS.at(v, 2) }
				p.vel.x = JS.at(v, 3)
				p.vel.z = JS.at(v, 4)
				if (JS.at(v, 5) or NaN) > 0 then
					p.kickAnim = JS.at(v, 5)
				end
				if (JS.at(v, 6) or NaN) > 0 then
					p.stun = JS.at(v, 6)
				end
				if (JS.at(v, 7) or NaN) > 0 then
					p.touchAnim = JS.at(v, 7)
					p.touchFoot = (if JS.t(JS.at(v, 8)) then 1 else 0)
				end
				if (JS.at(v, 9) or NaN) > 0 then
					p.stepAnim = JS.at(v, 9)
					p.stepLeg = (if (JS.at(v, 10) or NaN) < 0 then -1 else 1)
					local ki = math.abs(JS.bor(JS.at(v, 10), 0)) - 1
					p.skK = JS.or_(JS.at(Game.SK_KEYS, ki), "stepover")
					p.skDur = JS.at(Game.SK, p.skK).dur
				end
				if (JS.at(v, 11) or NaN) > 0 then
					p.slide = JS.at(v, 11)
				end
				p.celeb = (if (JS.at(v, 12) or NaN) > 0 then JS.Object.assign({}, { t = JS.at(v, 12) }, Game.celebFrom(JS.at(v, 14)), { gk = JS.at(v, 14) == -1 }) else nil)
				if (JS.at(v, 13) or NaN) > 0 then
					p.header = JS.at(v, 13)
				end
				p.trickT = (if (JS.at(v, 15) or NaN) > 0 then math.min(3, JS.at(v, 15)) else 0)
				p.fallT = (if (JS.at(v, 17) or NaN) > 0 then math.min(1.6, JS.at(v, 17)) else 0)
				p.thr = Game.clamp(JS.or_(JS.at(v, 18), 0), 0, 1)
				p.trickB = (if JS.m.includes(JS.arr({ [0] = 0, 1, 2, 3, 4 }, 5), JS.at(v, 16)) then JS.at(v, 16) else 0)
			end)
		end
		if JS.Array.isArray(st.gp) and JS.len(st.gp) == 2 then
			st.gp:forEach(function(a, i)
				local p = JS.at(JS.at(Game.teams, i).players, 0)
				p.gkP = (if JS.Array.isArray(a) and JS.len(a) == 4 then a:map(function(v, k) return Game.clamp(num(v), (if JS.t(k) then 0 else -1.6), (if JS.t(k) then 1 else 1.6)) end) else nil)
				if JS.t(p.gkP) and Game.state.mode == "play" then
					p.dive = nil
				end
			end)
		end
		if JS.Array.isArray(st.B) and JS.len(st.B) == 6 then
			local v = st.B:map(num)
			if not JS.t(Game.ball.net) or JS.hypot(Game.ball.pos.x - JS.at(v, 0), Game.ball.pos.z - JS.at(v, 2)) > 4 then
				Game.ball.pos:set(JS.at(v, 0), JS.at(v, 1), JS.at(v, 2))
			end
			Game.ball.net = { x = JS.at(v, 0), y = JS.at(v, 1), z = JS.at(v, 2) }
			Game.ball.vel:set(JS.at(v, 3), JS.at(v, 4), JS.at(v, 5))
		end
		P = function(i)
			return (if JS.Number.isInteger(i) and (i or NaN) >= 0 and (i or NaN) < (JS.len(Game.all) or NaN) then JS.at(Game.all, i) else nil)
		end
		Game.ball.owner = P(st.o)
		if JS.Array.isArray(st.c) then
			local c0 = P(JS.at(st.c, 0))
			local c1 = P(JS.at(st.c, 1))
			if JS.t(c0) and c0.team == 0 then
				JS.put(Game.ctrls, 0, c0)
			end
			if JS.t(c1) and c1.team == 1 and c1 ~= Game.ctrl then
				JS.put(Game.ctrls, 1, Game.assignCtrl(c1))
				Game.S_("#ctrlNum").textContent = Game.tagOf(c1)
			end
		end
		if JS.Array.isArray(st.s) then
			local a = math.max(0, math.floor(num(JS.at(st.s, 0))))
			local b = math.max(0, math.floor(num(JS.at(st.s, 1))))
			if a ~= JS.at(Game.state.score, 0) or b ~= JS.at(Game.state.score, 1) then
				Game.state.score = JS.arr({ [0] = a, b }, 2)
				Game.updateBoard()
			end
		end
		Game.state.clock = num(st.t)
		celebrating = (Game.state.goalTimer or NaN) > 0
		Game.state.goalTimer = num(st.g)
		Game.state.kickoffNext = (if st.kn == 0 then 0 else 1)
		Game.state.lastKicker = P(st.lk)
		if JS.m.includes(JS.arr({ [0] = 60, 120, 240, 420 }, 4), st.ml) then
			Game.state.matchLen = st.ml
		end
		Game.state.et = (if (num(st.et) or NaN) > 0 then { len = num(st.et) } else nil)
		cnt = (JS.arr({ [0] = "kc", "wc", "rc" }, 3)):map(function(k) return math.floor(num(JS.at(st, k))) end)
		if not JS.t(Game.net.seen) then
			Game.net.seen = { kc = JS.at(cnt, 0), wc = JS.at(cnt, 1), rc = JS.at(cnt, 2), bn = (if JS.t(st.bn) then st.bn.n else st.bn) }
		else
			if (JS.at(cnt, 0) or NaN) > (Game.net.seen.kc or NaN) then
				Game.sfx.kick(0.5)
			end
			if (JS.at(cnt, 1) or NaN) > (Game.net.seen.wc or NaN) then
				Game.sfx.whistle(Game.clamp(JS.or_(math.floor(num(st.wn)), 1), 1, 3))
			end
			if (JS.at(cnt, 2) or NaN) > (Game.net.seen.rc or NaN) then
				Game.sfx.roar()
			end
			Game.net.seen.kc = JS.at(cnt, 0)
			Game.net.seen.wc = JS.at(cnt, 1)
			Game.net.seen.rc = JS.at(cnt, 2)
		end
		bn = st.bn
		if JS.t(bn) and JS.typeof(bn) == "object" and bn.n ~= Game.net.seen.bn then
			Game.net.seen.bn = bn.n
			Game.banner(JS.m.slice(JS.String(JS.or_(bn.b, "")), 0, 40), JS.m.slice(JS.String(JS.or_(bn.s, "")), 0, 80), (if JS.m.includes(JS.arr({ [0] = "h", "a", "l", "y", "r" }, 5), bn.c) then bn.c else ""), Game.clamp(JS.or_(num(bn.d), 1.6), 0.5, 4))
		end
		if JS.Array.isArray(st.sh) then
			Game.state.shots = JS.arr({ [0] = num(JS.at(st.sh, 0)), (num(JS.at(st.sh, 1))) }, 2)
		end
		if JS.Array.isArray(st.po) then
			Game.state.poss = JS.arr({ [0] = num(JS.at(st.po, 0)), (num(JS.at(st.po, 1))) }, 2)
		end
		if JS.Array.isArray(st.pe) and JS.len(st.pe) == 2 then
			Game.state.pens = JS.arr({ [0] = math.floor(num(JS.at(st.pe, 0))), (math.floor(num(JS.at(st.pe, 1)))) }, 2)
		end
		-- half-time and shootout phases follow the host
		for _, _t1 in JS.each(JS.arr({ [0] = JS.arr({ [0] = "fk", Game.fkShowUI }, 2), JS.arr({ [0] = "sp", Game.spShowUI }, 2) }, 2)) do
			local m = _t1[0]
			local ui = _t1[1]
			if Game.state.mode == m and st.m ~= m and st.m ~= "subc" then
				Game.state.mode = "play"
				ui(false)
			end
		end
		if Game.state.mode == "replay" and st.m ~= "replay" and not (JS.t(Game.state.replay) and JS.t(Game.state.replay.review)) then
			Game.endReplay()
		end
		if Game.state.mode == "var" and st.m ~= "var" then
			Game.state.mode = "play"
		end
		if st.m == "var" and Game.state.mode == "play" then
			Game.state.mode = "var"
			if celebrating then
				Game.clipNow()
			end
			-- goal challenged straight away: the host saves its clip now, so keep the lists the same
			Game.state.charge = -1
			Game.S_("#power").hidden = true
		end
		if st.m == "replay" and Game.state.mode == "play" then
			Game.startReplay(true)
		end
		if st.m == "half" and Game.state.mode == "play" then
			Game.state.mode = "half"
			Game.state.halfDone = true
			Game.state.charge = -1
			Game.S_("#power").hidden = true
			Game.showHalf()
		end
		if Game.state.mode == "half" then
			Game.state.halfT = num(st.ht)
			Game.halfMsg()
			if st.m == "play" then
				Game.show("#halfOv", false)
				Game.state.mode = "play"
			end
		end
		if st.m == "so" and Game.state.mode ~= "so" and Game.state.mode ~= "end" then
			Game.state.mode = "so"
			Game.state.so = { k = JS.arr({ [0] = JS.arr({}, 0), JS.arr({}, 0) }, 2), tm = 0, ph = "setup", n = -1 }
			Game.state.charge = -1
			Game.S_("#power").hidden = true
			Game.soShowUI(true)
		end
		if Game.state.mode == "so" and JS.t(st.so) and JS.typeof(st.so) == "object" then
			local so, q, okI
			so = Game.state.so
			q = st.so
			okI = function(i)
				return JS.Number.isInteger(i) and (i or NaN) >= 0 and (i or NaN) < (JS.len(Game.all) or NaN)
			end
			if q.n ~= so.n then
				so.myDive = nil
				so.pending = false
				Game.net.shot = nil
				for _, p in JS.each(Game.all) do
					p.dive = nil
				end
			end
			so.n = q.n
			so.tm = (if q.tm == 1 then 1 else 0)
			so.ph = (if JS.m.includes(JS.arr({ [0] = "setup", "aim", "run", "flight", "result", "done" }, 6), q.ph) then q.ph else "setup")
			if JS.Array.isArray(q.k) and JS.len(q.k) == 2 then
				so.k = q.k:map(function(a)
					return (if JS.Array.isArray(a) then JS.m.slice(a, 0, 40):map(function(x) return (if x == 1 then 1 else 0) end) else JS.arr({}, 0))
				end)
			end
			if JS.t(okI(q.tk)) then
				so.tk = q.tk
			end
			if JS.t(okI(q.kp)) then
				so.kp = q.kp
				local kp = JS.at(Game.all, q.kp)
				if q.dv == -1 or q.dv == 0 or q.dv == 1 then
					if not JS.t(kp.dive) then
						kp.dive = { s = q.dv, t = num(q.dt) }
					end
				else
					kp.dive = nil
				end
			end
		end
		if JS.Array.isArray(st.off) then
			local offs = JS.Set.new(st.off:filter(function(i) return JS.Number.isInteger(i) end))
			local ch = false
			Game.all:forEach(function(p, i)
				local o = offs:has(i)
				if not not JS.t(p.off) ~= o then
					p.off = o
					p.mesh.visible = not o
					ch = true
				end
			end)
			if JS.t(ch) then
				Game.updateBoard()
			end
		end
		Game.state.koLock = (if st.ko == 0 or st.ko == 1 then { tm = st.ko, tk = nil } else nil)
		if JS.Array.isArray(st.fo) and JS.len(st.fo) == 2 then
			Game.state.fouls = st.fo:map(num)
		end
		if JS.Array.isArray(st.cn) and JS.len(st.cn) == 2 then
			Game.state.corners = st.cn:map(num)
		end
		if JS.t(Game.ball.owner) and Game.ball.owner.role == "GK" then
			Game.ball.owner.feet = st.gf == 1
		end
		if JS.Array.isArray(st.bh) and JS.len(st.bh) == 2 then
			Game.state.bench = st.bh:map(function(L)
				return (if JS.Array.isArray(L) then JS.m.slice(L, 0, 5):map(function(x)
					return {
						num = Game.clamp(num((if JS.t(x) then x.num else x)), 12, 16),
						role = (if JS.m.includes(JS.arr({ [0] = "DEF", "MID", "FWD" }, 3), (if JS.t(x) then x.role else x)) then x.role else "MID"),
						used = not not (JS.t(x) and JS.t(x.used)),
					}
				end) else JS.arr({}, 0))
			end)
		end
		if JS.Array.isArray(st.ch) and JS.len(st.ch) == 2 then
			Game.state.chal = st.ch:map(function(v) return Game.clamp(num(v), 0, 9) end)
		end
		if JS.Array.isArray(st.sc) and JS.len(st.sc) == 5 then
			local p = JS.at(Game.all, JS.bor(JS.at(st.sc, 0), 0))
			if JS.t(p) and (not JS.t(Game.state.subC) or Game.state.subC.p ~= p) then
				Game.subCEnd(true)
				Game.guestSubC(p, (if JS.at(st.sc, 1) == 1 then 1 else 0), Game.clamp(JS.bor(JS.at(st.sc, 2), 0), 12, 16), num(JS.at(st.sc, 4)))
			end
		elseif JS.t(Game.state.subC) and JS.t(Game.state.subC.guest) then
			Game.subCEnd(true)
		end
		if JS.Array.isArray(st.sl) then
			Game.subApply(st.sl)
		end
		if JS.Array.isArray(st.sn) and JS.len(st.sn) == 2 then
			Game.state.subsLeft = st.sn:map(function(x) return Game.clamp(num(x), 0, 5) end)
			Game.subLabel()
		end
		if JS.Array.isArray(st.sm) and JS.len(st.sm) == JS.len(Game.all) then
			Game.all:forEach(function(p, i) p.stam = Game.clamp(num(JS.at(st.sm, i)) / 100, 0, 1) end)
		end
		if JS.t(st.ms) and JS.typeof(st.ms) == "object" and JS.t(st.ms.pm) and not JS.t(Game.state.summary) then
			Game.state.summary = cleanSummary(st.ms)
			local ok1, done1, val1 = pcall(function()
				Game.renderSummary(Game.state.summary)
			end)
		end
		if JS.Array.isArray(st.cm) then
			Game.commApply(st.cm)
		end
		if JS.Array.isArray(st.ofn) and JS.len(st.ofn) == 2 then
			Game.state.offN = st.ofn:map(num)
		end
		if JS.Array.isArray(st.ol) and JS.len(st.ol) == 3 then
			if (Game.offVis.t or NaN) <= 0 or math.abs(Game.offVis.a - num(JS.at(st.ol, 0))) > 0.01 then
				Game.showOffLines(Game.clamp(num(JS.at(st.ol, 0)), -Game.FL, Game.FL), Game.clamp(num(JS.at(st.ol, 1)), -Game.FL, Game.FL), Game.clamp(num(JS.at(st.ol, 2)), 0, 4))
			end
		end
		if JS.Array.isArray(st.cd) and JS.len(st.cd) == 2 and st.cd:every(JS.Array.isArray) then
			Game.state.yel = JS.m.slice(JS.at(st.cd, 0), 0, 2):map(num)
			Game.state.red = JS.m.slice(JS.at(st.cd, 1), 0, 2):map(num)
		end
		if st.m == "fk" and JS.t(st.fk) and JS.typeof(st.fk) == "object" and (Game.state.mode == "play" or Game.state.mode == "fk") then
			local q = st.fk
			if Game.state.mode ~= "fk" then
				Game.state.mode = "fk"
				Game.state.charge = -1
				Game.S_("#power").hidden = true
				Game.state.fk = { n = -1 }
				Game.fkShowUI(true)
			end
			local fk = Game.state.fk
			if q.n ~= fk.n then
				fk.myDive = nil
				fk.pending = false
				fk.shot = nil
				Game.net.shot = nil
				for _, p in JS.each(Game.all) do
					p.dive = nil
				end
			end
			fk.n = q.n
			fk.tm = (if q.tm == 1 then 1 else 0)
			fk.pen = not not JS.t(q.pen)
			fk.ph = (if JS.m.includes(JS.arr({ [0] = "setup", "aim", "run", "flight" }, 4), q.ph) then q.ph else "setup")
			if JS.Array.isArray(q.O) then
				Game.fkGeom(fk, num(JS.at(q.O, 0)), num(JS.at(q.O, 1)))
			end
			if JS.Number.isInteger(q.kp) and (q.kp or NaN) >= 0 and (q.kp or NaN) < (JS.len(Game.all) or NaN) then
				fk.kp = q.kp
				local kp = JS.at(Game.all, q.kp)
				if (q.dv == -1 or q.dv == 0 or q.dv == 1) and not JS.t(kp.dive) then
					kp.dive = { s = q.dv, t = num(q.dt) }
				end
			end
		end
		if st.m == "sp" and JS.t(st.sp) and JS.typeof(st.sp) == "object" and (Game.state.mode == "play" or Game.state.mode == "sp") then
			local q = st.sp
			if Game.state.mode ~= "sp" then
				Game.state.mode = "sp"
				Game.state.charge = -1
				Game.S_("#power").hidden = true
				Game.state.sp = { n = -1 }
				Game.spShowUI(true)
			end
			local sp = Game.state.sp
			if q.n ~= sp.n then
				sp.pending = false
				sp.shot = nil
				Game.net.shot = nil
			end
			sp.n = q.n
			sp.tm = (if q.tm == 1 then 1 else 0)
			sp.kind = (if JS.m.includes(Game.SP_KINDS, q.kind) then q.kind else "Free kick")
			sp.ph = (if JS.m.includes(JS.arr({ [0] = "setup", "aim", "run", "flight" }, 4), q.ph) then q.ph else "setup")
			if JS.Array.isArray(q.O) and JS.len(q.O) == 3 then
				sp.O = Game.THREE.Vector3.new(num(JS.at(q.O, 0)), num(JS.at(q.O, 1)), num(JS.at(q.O, 2)))
			end
			if JS.Array.isArray(q.L) and JS.len(q.L) == 2 then
				sp.L = Game.THREE.Vector3.new(num(JS.at(q.L, 0)), 0, num(JS.at(q.L, 1)))
				if (sp.L:lengthSq() or NaN) < 0.000001 then
					sp.L:set(1, 0, 0)
				end
				sp.L:normalize()
			end
			if JS.Number.isInteger(q.tk) and (q.tk or NaN) >= 0 and (q.tk or NaN) < (JS.len(Game.all) or NaN) then
				sp.tk = q.tk
			end
		end
		if st.m == "end" and Game.state.mode ~= "end" then
			Game.endMatch()
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.r2 = function(v) return JS.round(v * 100) / 100 end
		partnerPresence = function()
			local g = Game.net.game
			if not JS.t(g) then
				return nil
			end
			local pr = g.peers():find(function(p) return p.peer == Game.net.partner and not JS.t(p.sameTab) end)
			return (if JS.t(pr) then pr.presence else pr)
		end
	end
end
