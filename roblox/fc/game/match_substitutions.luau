-- Made from src/match/substitutions.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local swapIn, doSub, performSub, SUBC_T, deadBallNow, subRefund, startSubC, subSel, renderSubs, skillLabel
	-- ----- Stamina and substitutions -----
	-- Players tire as they run (sprinting most), and below about half stamina they slow down. Tecklyz tire the slowest.
	-- Each team has five on the bench (12 to 16) and five changes: you press Sub (B) for your most tired player, the AI makes its own.
	Game.stamTick = function(dt)
		if not JS.t(Game.state.matchLen) or JS.t(Game.state.pensOnly) then
			return
		end
		local len = Game.state.matchLen
		for _, p in JS.each(Game.all) do
			if JS.t(p.off) or p.role == "GK" then
				continue
			end
			if p.stam == nil then
				p.stam = 1
			end
			local fr = math.min(1, JS.hypot(p.vel.x, p.vel.z) / 9.5)
			local mult = (if p.T.abbr == "TEC" then 0.45 else 1) * (1 - 0.45 * Game.trK(p)) * JS.or_(Game.styOf(p).tire, 1)
			p.stam = math.max(0.05, p.stam - (0.4 + 1.45 * fr * fr) * mult * dt / len)
		end
		-- the AI's own changes, from the second half on
		Game.state.subT = JS.or_(Game.state.subT, 0) - dt
		if (Game.state.subT or NaN) > 0 then
			return
		end
		Game.state.subT = 1
		for _, ti in JS.each(JS.arr({ [0] = 0, 1 }, 2)) do
			if JS.t(Game.human[JS.key(ti)]) or not JS.t(Game.state.subsLeft) or (Game.state.subsLeft[JS.key(ti)] or NaN) <= 0 then
				continue
			end
			if (Game.state.clock or NaN) < len * 0.5 and not JS.t(Game.state.et) then
				continue
			end
			if Game.state.clock - (if Game.state.lastSub[JS.key(ti)] ~= nil then Game.state.lastSub[JS.key(ti)] else -99) < len * 0.07 then
				continue
			end
			local c = Game.teams[JS.key(ti)].players:filter(function(q)
				return not JS.t(q.off) and q.role ~= "GK" and (q.stam or NaN) < 0.6 and Game.ball.owner ~= q and not JS.t(q.trick)
			end):sort(function(a, b) return a.stam - b.stam end)[0]
			if JS.t(c) and math.random() < 0.5 then
				doSub(ti, c)
			end
		end
	end
	
	Game.makeBench = function(ti)
		local T = Game.teams[JS.key(JS.or_(ti, 0))]
		return (JS.arr({ [0] = 12, 13, 14, 15, 16 }, 5)):map(function(d)
			local num = Game.luNum(T.abbr, d)
			local r0 = Game.roleOfNum(T.abbr, num)
			local role = (if r0 == "GK" then "MID" else r0)
			return { num = num, role = role, used = false, look = Game.lookFor(T, { num = num, role = role, T = T }) }
		end)
	end
	
	Game.restoreSquads = function()
		for _, ti in JS.each(JS.arr({ [0] = 0, 1 }, 2)) do
			local T = Game.teams[JS.key(ti)]
			if not JS.t(T.kitDef) then
				continue
			end
			Game.fixNums(ti)
			for _, p in JS.each(T.players) do
				p.stam = 1
				p.numM.map = (if p.role == "GK" then Game.numberTex(Game.shirtN(p.num), "#14161c") else Game.numberTex(Game.shirtN(p.num), T.kitDef.num, T.kitDef.numStroke))
			end
		end
		Game.updateCaptains()
	end
	
	Game.subLabel = function()
		local b = Game.S_("#subBtn")
		if not JS.t(b) then
			return
		end
		local n = (if JS.t(Game.state.subsLeft) then Game.state.subsLeft[JS.key(Game.net.me)] else 5)
		b.textContent = "Sub (B) · " .. JS.s(n)
		b.disabled = (n or NaN) <= 0
		b.hidden = not not JS.t(Game.state.pensOnly)
	end
	
	swapIn = function(p, num, look)
		local T = p.T
		p.num = num
		p.stam = 1
		p.yc = 0
		p.feet = false
		p.trick = nil
		p.trickT = 0
		p.numM.map = Game.numberTex(Game.shirtN(num), T.kitDef.num, T.kitDef.numStroke)
		Game.setLook(p, look)
		if Game.ctrls[JS.key(p.team)] == p and p.team == Game.net.me then
			Game.S_("#ctrlNum").textContent = Game.tagOf(p)
		end
	end
	
	doSub = function(ti, out, pickK, now)
		local B = (if JS.t(Game.state.bench) then Game.state.bench[JS.key(ti)] else Game.state.bench)
		if not JS.t(B) or not JS.t(out) or JS.t(out.off) or out.role == "GK" or out.team ~= ti or (Game.state.subsLeft[JS.key(ti)] or NaN) <= 0 then
			return false
		end
		if JS.or_(Game.state.subQ, JS.arr({}, 0)):some(function(q) return q.out == out end) or JS.t(Game.state.subC) and Game.state.subC.p == out then
			return false
		end
		local k = (if JS.Number.isInteger(pickK) and JS.t(B[JS.key(pickK)]) and not JS.t(B[JS.key(pickK)].used) then pickK else B:findIndex(function(b) return not JS.t(b.used) and b.role == out.role end))
		if (k or NaN) < 0 then
			k = B:findIndex(function(b) return not JS.t(b.used) end)
		end
		if (k or NaN) < 0 then
			return false
		end
		local b = B[JS.key(k)]
		b.used = true
		Game.state.subsLeft[JS.key(ti)] -= 1
		JS.put(Game.state.lastSub, ti, Game.state.clock)
		if JS.t(now) or Game.state.mode == "half" or Game.state.mode == "end" then
			performSub(ti, out, b)
			return true
		end
		Game.state.subQ = JS.or_(Game.state.subQ, JS.arr({}, 0))
		Game.state.subQ:push({ ti = ti, out = out, b = b })
		Game.banner("Substitution ready", JS.s(Game.teams[JS.key(ti)].name) .. ": #" .. JS.s(Game.shirtN(out.num)) .. " off · #" .. JS.s(Game.shirtN(b.num)) .. " on at the next stoppage", (if ti == 0 then "h" else "a"), 2)
		Game.subLabel()
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
		return true
	end
	
	performSub = function(ti, out, b, quiet)
		local offNum = Game.shirtN(out.num)
		local offName = Game.pname(out)
		local ok0, done0, val0 = pcall(function()
			Game.state.retired:push({
				t = ti,
				abbr = Game.idA(out),
				n = Game.idN(out),
				nm = offName,
				role = out.role,
				st = JS.Object.assign({}, out.st),
			})
		end)
		swapIn(out, b.num, b.look)
		Game.state.subLog:push(JS.arr({ [0] = JS.m.indexOf(Game.all, out), b.num, b.look }, 3))
		out.st = { g = 0, a = 0, sh = 0, tk = 0, sv = 0, sk = 0, fo = 0, y = 0, r = 0 }
		Game.evPush({ ty = "sub", t = ti, off = offNum, offNm = offName, on = Game.shirtN(b.num), onNm = Game.pname(out) })
		if not JS.t(quiet) then
			Game.banner("Substitution", JS.s(Game.teams[JS.key(ti)].name) .. ": #" .. JS.s(offNum) .. (if JS.t(offName) then " " .. JS.s(offName) else "") .. " off · " .. JS.s(Game.tagOf(out)) .. " on", (if ti == 0 then "h" else "a"), 2.2)
		end
		Game.commEv("sub", { t = ti, off = offNum, offName = offName, p = JS.m.indexOf(Game.all, out) })
		Game.subLabel()
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
		return true
	end
	
	-- The change happens at the next dead ball (set piece, free kick, penalty or kick-off):
	-- play stops, the player coming off walks to the touchline, the two share a high five and swap.
	deadBallNow = function()
		local m = Game.state.mode
		if m == "sp" then
			return not not JS.t(Game.state.sp) and (Game.state.sp.ph == "setup" or Game.state.sp.ph == "aim")
		end
		if m == "fk" then
			return not not JS.t(Game.state.fk) and (Game.state.fk.ph == "setup" or Game.state.fk.ph == "aim")
		end
		return m == "play" and (Game.state.goalTimer or NaN) <= 0 and not not JS.t(Game.state.koLock) and JS.hypot(Game.ball.pos.x, Game.ball.pos.z) < 1.5 and (Game.ball.vel:lengthSq() or NaN) < 0.5
	end
	
	subRefund = function(q)
		if JS.t(q) and JS.t(q.b) then
			q.b.used = false
			Game.state.subsLeft[JS.key(q.ti)] += 1
			Game.subLabel()
		end
	end
	
	Game.flushSubs = function()
		for _, q in JS.each(JS.or_(Game.state.subQ, JS.arr({}, 0))) do
			if JS.t(q.out) and not JS.t(q.out.off) then
				performSub(q.ti, q.out, q.b)
			else
				subRefund(q)
			end
		end
		Game.state.subQ = JS.arr({}, 0)
	end
	
	Game.subQTick = function()
		if JS.t(Game.guest()) or JS.t(Game.state.subC) or not JS.t(Game.state.subQ) or not JS.t(JS.len(Game.state.subQ)) or not JS.t(deadBallNow()) then
			return
		end
		local q = Game.state.subQ:shift()
		if not JS.t(q.out) or JS.t(q.out.off) then
			subRefund(q)
			return
		end
		startSubC(q)
	end
	
	Game.makeGhost = function(ti, role, num, look)
		local T = Game.teams[JS.key(ti)]
		local g = Game.makePlayer(ti, { role = role, a = 0, z = 0, num = num })
		T.players:pop()
		Game.all:pop()
		g.numM.map = Game.numberTex(Game.shirtN(num), T.kitDef.num, T.kitDef.numStroke)
		Game.setLook(g, look)
		return g
	end
	
	startSubC = function(q)
		local p = q.out
		local x = 0
		local g = Game.makeGhost(q.ti, p.role, q.b.num, q.b.look)
		Game.state.subC = {
			q = q,
			p = p,
			g = g,
			t = 0,
			prev = Game.state.mode,
			x = x,
			ti = q.ti,
			home = p.pos:clone(),
			homeF = p.facing,
			slap = false,
		}
		Game.state.mode = "subc"
		Game.state.charge = -1
		Game.S_("#power").hidden = true
		for _, o in JS.each(Game.all) do
			o.vel:set(0, 0, 0)
		end
		Game.ball.vel:set(0, 0, 0)
		Game.subcPose(Game.state.subC, 0, true)
		Game.banner("Substitution", JS.s(Game.teams[JS.key(q.ti)].name) .. ": #" .. JS.s(Game.shirtN(p.num)) .. " off · #" .. JS.s(Game.shirtN(q.b.num)) .. " on", (if q.ti == 0 then "h" else "a"), 1)
		Game.commEv("sub", { t = q.ti, off = Game.shirtN(p.num), offName = Game.pname(p), p = JS.m.indexOf(Game.all, p) })
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	Game.subcPose = function(S, dt, host)
		local t, p, g, x, ease, pz, gz, mv, h
		S.t += dt
		t = S.t
		p = S.p
		g = S.g
		x = S.x
		ease = function(u) return u * u * (3 - 2 * u) end
		pz = nil
		gz = nil
		mv = nil
		if (t or NaN) < 1.1 then
			local u = ease(Game.clamp(t / 1.1, 0, 1))
			pz = Game.lerp(Game.FW - 4.2, Game.FW - 0.42, u)
			gz = Game.lerp(Game.FW + 2.8, Game.FW + 0.42, u)
			mv = 3.2 * (1 - u * 0.6)
		elseif (t or NaN) < 1.9 then
			pz = Game.FW - 0.42
			gz = Game.FW + 0.42
			mv = 0
		else
			local u = Game.clamp((t - 1.9) / 1.4, 0, 1)
			pz = Game.lerp(Game.FW - 0.42, Game.FW + 3.6, u)
			gz = Game.lerp(Game.FW + 0.42, Game.FW - 3.6, u)
			mv = 2.9
		end
		h = (if (t or NaN) < 1.12 then 0 else (if (t or NaN) < 1.38 then (t - 1.12) / 0.26 else (if (t or NaN) < 1.66 then 1 else (if (t or NaN) < 1.9 then 1 - (t - 1.66) / 0.24 else 0))))
		p.hi5 = h
		g.hi5 = h
		if not JS.t(S.slap) and (t or NaN) >= 1.42 then
			S.slap = true
			local ok1, done1, val1 = pcall(function()
				Game.sfx.kick(0.45)
			end)
		end
		if JS.t(host) then
			p.pos:set(x + 0.3, 0, pz)
			p.facing = math.pi / 2
			p.vel:set(0, 0, mv)
		end
		g.pos:set(x - 0.3, 0, gz)
		g.facing = -math.pi / 2
		g.vel:set(0, 0, -mv)
	end
	
	Game.subcStep = function(dt)
		local S = Game.state.subC
		if not JS.t(S) then
			Game.state.mode = "play"
			return
		end
		Game.subcPose(S, dt, true)
		if (S.t or NaN) >= (SUBC_T or NaN) then
			Game.subCEnd(false)
		end
	end
	
	Game.subCEnd = function(abort)
		local S = Game.state.subC
		if not JS.t(S) then
			return
		end
		Game.state.subC = nil
		Game.scene.remove(S.g.mesh)
		S.p.hi5 = 0
		if JS.t(abort) or JS.t(Game.guest()) then
			return
		end
		performSub(S.ti, S.p, S.q.b, true)
		S.p.pos:copy(S.home)
		S.p.vel:set(0, 0, 0)
		S.p.facing = S.homeF
		Game.state.mode = S.prev
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	Game.guestSubC = function(p, ti, num, t)
		local g = Game.makeGhost(ti, p.role, num, Game.lookFor(Game.teams[JS.key(ti)], { num = num, role = p.role, T = Game.teams[JS.key(ti)] }))
		Game.state.subC = { p = p, g = g, t = t, x = 0, ti = ti, slap = (t or NaN) > 1.42, guest = true }
	end
	
	-- a change chosen on the Substitutions screen (the guest's goes to the host)
	Game.chosenSub = function(ti, outIdx, k)
		if JS.t(Game.state.pensOnly) then
			return false
		end
		if JS.t(Game.guest()) and ti == Game.net.me then
			Game.sendEv("sub", outIdx, k)
			return true
		end
		local out = Game.all[JS.key(outIdx)]
		return doSub(ti, out, k)
	end
	
	-- Substitutions screen: pick who comes off and who comes on. Pauses the game when playing on your own.
	Game.openSubs = function()
		if JS.t(Game.state.pensOnly) or not JS.m.includes(JS.arr({ [0] = "play", "sp", "fk", "half" }, 4), Game.state.mode) or not JS.t(Game.state.bench) then
			return
		end
		if not JS.t(Game.net.on) and Game.state.mode ~= "half" then
			Game.state.subPrev = Game.state.mode
			Game.state.mode = "pause"
			Game.state.charge = -1
			Game.S_("#power").hidden = true
			Game.comm.stop()
		end
		local ti = Game.net.me
		local mine = Game.teams[JS.key(ti)].players:filter(function(q) return not JS.t(q.off) and q.role ~= "GK" end):sort(function(a, b) return a.stam - b.stam end)
		subSel.out = (if JS.t(mine[0]) then JS.m.indexOf(Game.all, mine[0]) else -1)
		subSel.k = -1
		Game.S_("#subMsg").textContent = ""
		renderSubs()
		Game.show("#subOv", true)
	end
	
	Game.closeSubs = function()
		Game.show("#subOv", false)
		if Game.state.mode == "pause" and JS.t(Game.state.subPrev) then
			Game.state.mode = Game.state.subPrev
		end
		Game.state.subPrev = nil
	end
	
	renderSubs = function()
		local ti, T, B, left, out, col, pitch, bench, ok
		ti = Game.net.me
		T = Game.teams[JS.key(ti)]
		B = JS.or_((if JS.t(Game.state.bench) then Game.state.bench[JS.key(ti)] else Game.state.bench), JS.arr({}, 0))
		left = (if JS.t(Game.state.subsLeft) then Game.state.subsLeft[JS.key(ti)] else 0)
		Game.S_("#subLeft").textContent = JS.s(left) .. " left"
		out = Game.all[JS.key(subSel.out)]
		if (subSel.k or NaN) < 0 or not JS.t(B[JS.key(subSel.k)]) or JS.t(B[JS.key(subSel.k)].used) then
			subSel.k = (if JS.t(out) then B:findIndex(function(b) return not JS.t(b.used) and b.role == out.role end) else -1)
			if (subSel.k or NaN) < 0 then
				subSel.k = B:findIndex(function(b) return not JS.t(b.used) end)
			end
		end
		col = function(v)
			return (if (v or NaN) < 0.35 then "#ff6b5b" else (if (v or NaN) < 0.6 then "#ffd36b" else "#3ddc84"))
		end
		pitch = Game.S_("#subPitch")
		pitch.textContent = ""
		for _, q in JS.each(T.players:filter(function(q) return q.role ~= "GK" end):sort(function(a, b) return a.num - b.num end)) do
			local b = JS.document.createElement("button")
			local i = JS.m.indexOf(Game.all, q)
			local v = Game.clamp((if q.stam ~= nil then q.stam else 1), 0, 1)
			local n = Game.pname(q)
			local qd = JS.or_(Game.state.subQ, JS.arr({}, 0)):some(function(z) return z.out == q end)
			b.type = "button"
			b.setAttribute("role", "radio")
			b.setAttribute("aria-checked", JS.String(i == subSel.out))
			b.disabled = not not JS.t(q.off) or (left or NaN) <= 0 or qd
			b.innerHTML = "<b>#" .. JS.s(Game.shirtN(q.num)) .. "</b><span>" .. (if JS.t(n) then JS.s(Game.esc(n)) .. " " else "") .. "<small>" .. (if q.role == "DEF" then "Defender" else (if q.role == "MID" then "Midfielder" else "Forward")) .. " · " .. JS.s(Game.ovrP(q)) .. (if JS.t(q.off) then " · sent off" else (if qd then " · coming off at the next stoppage" else "")) .. "</small></span><span class=\"sb\" title=\"Stamina " .. JS.s(JS.round(v * 100)) .. "%\"><i style=\"width:" .. JS.s(JS.round(v * 100)) .. "%;background:" .. JS.s(col(v)) .. "\"></i></span>"
			b.onclick = function()
				subSel.out = i
				renderSubs()
			end
			pitch.append(b)
		end
		bench = Game.S_("#subBench")
		bench.textContent = ""
		B:forEach(function(x, k)
			local b = JS.document.createElement("button")
			local n = Game.nmOf(Game.srcA(T.abbr, x.num), Game.srcN(x.num))
			b.type = "button"
			b.setAttribute("role", "radio")
			b.setAttribute("aria-checked", JS.String(k == subSel.k))
			b.disabled = (if JS.t(x.used) then x.used else (left or NaN) <= 0)
			b.innerHTML = "<b>#" .. JS.s(Game.shirtN(x.num)) .. "</b><span>" .. (if JS.t(n) then JS.s(Game.esc(n)) .. " " else "") .. "<small>" .. (if x.role == "DEF" then "Defender" else (if x.role == "MID" then "Midfielder" else "Forward")) .. " · " .. JS.s(Game.ovrFor(T.abbr, x.num, x.role)) .. (if JS.or_(Game.state.subQ, JS.arr({}, 0)):some(function(z) return z.b == x end) then " · warming up" else (if JS.t(x.used) then " · already on" else "")) .. "</small></span><small>" .. (if JS.t(x.used) then "" else "Fresh") .. "</small>"
			b.onclick = function()
				subSel.k = k
				renderSubs()
			end
			bench.append(b)
		end)
		ok = (if (left or NaN) > 0 and JS.t(out) and not JS.t(out.off) and (subSel.k or NaN) >= 0 and JS.t(B[JS.key(subSel.k)]) then not JS.t(B[JS.key(subSel.k)].used) else (if (left or NaN) > 0 and JS.t(out) and not JS.t(out.off) and (subSel.k or NaN) >= 0 then B[JS.key(subSel.k)] else (if (left or NaN) > 0 and JS.t(out) and not JS.t(out.off) then (subSel.k or NaN) >= 0 else (if (left or NaN) > 0 and JS.t(out) then not JS.t(out.off) else (left or NaN) > 0 and out))))
		Game.S_("#subGo").disabled = not JS.t(ok)
		Game.S_("#subGo").textContent = (if JS.t(ok) then "#" .. JS.s(Game.shirtN(out.num)) .. " off, #" .. JS.s(Game.shirtN(B[JS.key(subSel.k)].num)) .. " on" else "Make the change")
		if (left or NaN) <= 0 then
			Game.S_("#subMsg").textContent = "All five substitutions used."
		end
	end
	
	-- online: the guest copies the host's changes
	Game.subApply = function(list)
		Game.state.subApplied = JS.or_(Game.state.subApplied, 0)
		if (JS.len(list) or NaN) < (Game.state.subApplied or NaN) then
			Game.state.subApplied = 0
		end
		for i = Game.state.subApplied, JS.len(list) - 1 do
			local e = list[i]
			if not JS.Array.isArray(e) then
				continue
			end
			local p = Game.all[JS.key(e[0])]
			local n = JS.num(e[1])
			if not JS.t(p) or not (n >= 12 and n <= 16) or p.role == "GK" then
				continue
			end
			swapIn(p, n, Game.lookFor(p.T, { num = n, role = p.role, T = p.T }))
		end
		Game.state.subApplied = JS.len(list)
	end
	
	skillLabel = function()
		local c = Game.ctrls[JS.key(Game.net.me)]
		local b = Game.S_("#skillBtn")
		if not JS.t(b) or not JS.t(c) then
			return
		end
		local n = Game.SK[JS.key(Game.sigMove(c))].name
		local bb = b.querySelector("b")
		if bb.textContent ~= n then
			bb.textContent = n
		end
	end
	
	Game.stamHud = function()
		local ok2, done2, val2 = pcall(function()
			Game.varLabel()
		end)
		local ok3, done3, val3 = pcall(function()
			skillLabel()
			local c = Game.ctrls[JS.key(Game.net.me)]
			local o = Game.S_("#ctrlOvr")
			local v = (if JS.t(c) then JS.String(Game.ovrP(c)) else "")
			if o.textContent ~= v then
				o.textContent = v
			end
		end)
		local c = Game.ctrls[JS.key(Game.net.me)]
		local el = Game.S_("#stam")
		if not JS.t(el) or not JS.t(c) then
			return
		end
		local v = (if c.role == "GK" then 1 else Game.clamp((if c.stam ~= nil then c.stam else 1), 0, 1))
		local i = el.firstChild
		local w = JS.s(JS.round(v * 100)) .. "%"
		if i.style.width ~= w then
			i.style.width = w
			i.style.background = (if v < 0.35 then "#ff6b5b" else (if v < 0.6 then "#ffd36b" else "#3ddc84"))
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.stamMul = function(p)
			return (if JS.t(p.isRef) then 1 else (0.93 + 0.11 * Game.ovrQ(p)) * (1 + 0.07 * Game.trK(p)) * JS.or_(Game.styOf(p).run, 1)) * (if p.role == "GK" or p.stam == nil then 1 else 0.78 + 0.22 * Game.clamp(p.stam / 0.55, 0, 1))
		end
		SUBC_T = 3.4
		subSel = JS.ordered({ out = -1, k = -1 }, { "out", "k" })
		Game.S_("#subGo").onclick = function()
			local ti = Game.net.me
			local out = Game.all[JS.key(subSel.out)]
			local B = Game.state.bench[JS.key(ti)]
			local x = B[JS.key(subSel.k)]
			if not JS.t(out) or not JS.t(x) then
				return
			end
			local offNum = Game.shirtN(out.num)
			local onNum = Game.shirtN(x.num)
			if JS.t(Game.guest()) then
				Game.chosenSub(ti, subSel.out, subSel.k)
				x.used = true
				JS.put(Game.state.subsLeft, ti, math.max(0, Game.state.subsLeft[JS.key(ti)] - 1))
			elseif not JS.t(doSub(ti, out, subSel.k)) then
				return
			end
			Game.S_("#subMsg").textContent = (if Game.state.mode == "half" or Game.state.subPrev == nil and Game.state.mode == "half" then "Done: #" .. JS.s(offNum) .. " off, #" .. JS.s(onNum) .. " on." else "#" .. JS.s(onNum) .. " is ready. #" .. JS.s(offNum) .. " comes off at the next stoppage.")
			local mine = Game.teams[JS.key(ti)].players:filter(function(q) return not JS.t(q.off) and q.role ~= "GK" and (q.num or NaN) < 12 end):sort(function(a, b) return a.stam - b.stam end)
			subSel.out = (if JS.t(mine[0]) then JS.m.indexOf(Game.all, mine[0]) else -1)
			subSel.k = -1
			renderSubs()
			Game.subLabel()
		end
		Game.S_("#subDone").onclick = Game.closeSubs
		Game.S_("#halfSubBtn").onclick = function() return Game.openSubs() end
	end
end
