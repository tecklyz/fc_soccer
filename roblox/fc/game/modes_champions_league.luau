-- Made from src/modes/champions-league.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local UCL_KEY, ucl, uclPick, U_STAGES, U_NAME, uclSave, simRes, poisG, penSim, TWO, legOf, aggOf
	local tieWin, pushTie, simFix, uclNew, uFix, uMine, uTable, uclLeagueStep, uclAdvance, uScore, uList, uStatus
	local renderUCL, uclPlay
	-- ----- Champions League mode -----
	-- League phase: 36 clubs, 8 matches each (two opponents from each of the four pots). Top 8 go straight to the round of 16,
	-- 9th–24th play a knockout play-off, 25th–36th are out. Then round of 16, quarter-finals, semi-finals and final (all one match; a draw goes to penalties).
	uclSave = function()
		local ok0, done0, val0 = pcall(function()
			if JS.t(ucl) then
				JS.localStorage.setItem(UCL_KEY, JS.JSON.stringify(ucl))
			else
				JS.localStorage.setItem(UCL_KEY, "null")
			end
		end)
	end
	
	-- saved as empty so the change also reaches other devices
	-- Two-legged knockouts: the higher-ranked club is at home in the second leg; no away goals, level on aggregate = extra time then penalties
	tieWin = function(st, i)
		if not TWO:has(st) then
			return Game.winOf(ucl.fixtures:find(function(f) return f.st == st and f.i == i end))
		end
		local l2 = legOf(st, i, 2)
		local _t2 = aggOf(l2)
		local x = _t2[0]
		local y = _t2[1]
		return (if (x or NaN) > (y or NaN) then l2.a else (if (y or NaN) > (x or NaN) then l2.b else (if (l2.res.pa or NaN) > (l2.res.pb or NaN) then l2.a else l2.b)))
	end
	
	pushTie = function(st, i, home2, away2)
		ucl.fixtures:push({ st = st, i = i, leg = 1, a = away2, b = home2, res = nil }, { st = st, i = i, leg = 2, a = home2, b = away2, res = nil })
	end
	
	simFix = function(f)
		if f.leg ~= 2 then
			return Game.uSim(f.a, f.b, f.st == "F")
		end
		local l1 = legOf(f.st, f.i, 1)
		local d = (Game.clubOf(f.a).rating - Game.clubOf(f.b).rating) / 10
		local r = Game.uSim(f.a, f.b, false)
		if JS.add(r.a, l1.res.b) == JS.add(r.b, l1.res.a) then
			r.et = true
			r.a = JS.add(r.a, poisG(0.3 * math.exp(d * 0.3)))
			r.b = JS.add(r.b, poisG(0.3 * math.exp(-d * 0.3)))
			if JS.add(r.a, l1.res.b) == JS.add(r.b, l1.res.a) then
				JS.Object.assign(r, penSim(d))
			end
		end
		return r
	end
	
	uclNew = function(me)
		local sorted, pots, fx, add, mine
		-- four pots of nine by strength; each club meets two from every pot (a ring inside its own pot, two offset pairings with each other pot)
		sorted = JS.m.slice(Game.UCL_CODES):sort(function(a, b) return Game.clubOf(b).rating - Game.clubOf(a).rating end)
		pots = (JS.arr({ [0] = 0, 1, 2, 3 }, 4)):map(function(k) return Game.shuffle(JS.m.slice(sorted, k * 9, k * 9 + 9)) end)
		fx = JS.arr({}, 0)
		add = function(a, b)
			return fx:push((if math.random() < 0.5 then { st = "L", a = a, b = b, res = nil } else { st = "L", a = b, b = a, res = nil }))
		end
		for i = 0, 3 do
			local P = JS.at(pots, i)
			for k = 0, 8 do
				add(JS.at(P, k), JS.at(P, math.fmod(k + 1, 9)))
			end
			for j = i + 1, 3 do
				local Q = JS.at(pots, j)
				local r1 = 1 + JS.bor(math.random() * 8, 0)
				local r2 = 1 + JS.bor(math.random() * 8, 0)
				if r2 == r1 then
					r2 = math.fmod(r1, 8) + 1
				end
				for k = 0, 8 do
					add(JS.at(P, k), JS.at(Q, math.fmod(k + r1, 9)))
					add(JS.at(P, k), JS.at(Q, math.fmod(JS.add(k, r2), 9)))
				end
			end
		end
		mine = Game.shuffle(fx:filter(function(f) return f.a == me or f.b == me end))
		mine:forEach(function(f, i)
			f.md = JS.add(i, 1)
			return f.md
		end)
		ucl = { v = 2, me = me, pots = pots, fixtures = fx, stage = "L", champion = nil }
		uclSave()
	end
	
	uTable = function()
		local T = {}
		for _, c in JS.each(Game.UCL_CODES) do
			JS.put(T, c, { c = c, p = 0, w = 0, d = 0, l = 0, gf = 0, ga = 0, pts = 0 })
		end
		for _, f in JS.each(uFix("L")) do
			if JS.t(f.res) then
				local A = JS.at(T, f.a)
				local B = JS.at(T, f.b)
				local r = f.res
				A.p += 1
				B.p += 1
				A.gf = JS.add(A.gf, r.a)
				A.ga = JS.add(A.ga, r.b)
				B.gf = JS.add(B.gf, r.b)
				B.ga = JS.add(B.ga, r.a)
				if (r.a or NaN) > (r.b or NaN) then
					A.w += 1
					B.l += 1
					A.pts += 3
				elseif (r.a or NaN) < (r.b or NaN) then
					B.w += 1
					A.l += 1
					B.pts += 3
				else
					A.d += 1
					B.d += 1
					A.pts += 1
					B.pts += 1
				end
			end
		end
		return JS.Object.values(T):sort(function(x, y)
			return (if JS.t(y.pts - x.pts) or JS.t(y.gf - y.ga - (x.gf - x.ga)) or JS.t(y.gf - x.gf) then (if JS.t(y.pts - x.pts) or JS.t(y.gf - y.ga - (x.gf - x.ga)) then (if JS.t(y.pts - x.pts) then y.pts - x.pts else y.gf - y.ga - (x.gf - x.ga)) else y.gf - x.gf) else Game.clubOf(y.c).rating - Game.clubOf(x.c).rating)
		end)
	end
	
	-- after each of your league matches, a share of the other league games is played so the table moves along with you
	uclLeagueStep = function()
		local left = uFix("L"):filter(function(f) return not JS.t(f.res) and f.a ~= ucl.me and f.b ~= ucl.me end)
		local mineLeft = JS.len(uFix("L"):filter(function(f) return not JS.t(f.res) and (f.a == ucl.me or f.b == ucl.me) end))
		-- one "matchday": each club plays at most once, clubs that are behind on games go first
		local played = {}
		for _, f in JS.each(uFix("L")) do
			if JS.t(f.res) then
				JS.put(played, f.a, JS.add(JS.or_(JS.at(played, f.a), 0), 1))
				JS.put(played, f.b, JS.add(JS.or_(JS.at(played, f.b), 0), 1))
			end
		end
		local myOpp = uFix("L"):filter(function(f) return (if JS.t(f.res) then f.a == ucl.me or f.b == ucl.me else f.res) end):sort(function(x, y) return x.md - y.md end):map(function(f) return (if f.a == ucl.me then f.b else f.a) end):pop()
		local used = JS.Set.new(JS.arr({ [0] = ucl.me, myOpp }, 2))
		local order = Game.shuffle(left):sort(function(x, y)
			return JS.add(JS.or_(JS.at(played, x.a), 0), JS.or_(JS.at(played, x.b), 0)) - JS.add(JS.or_(JS.at(played, y.a), 0), JS.or_(JS.at(played, y.b), 0))
		end)
		if JS.t(mineLeft) then
			for _, f in JS.each(order) do
				if not used:has(f.a) and not used:has(f.b) then
					used:add(f.a)
					used:add(f.b)
					f.res = Game.uSim(f.a, f.b, false)
				end
			end
		else
			for _, f in JS.each(left) do
				f.res = Game.uSim(f.a, f.b, false)
			end
		end
		if not JS.t(mineLeft) and not uFix("L"):some(function(f) return not JS.t(f.res) end) then
			uclAdvance()
		else
			uclSave()
		end
	end
	
	uclAdvance = function()
		local st = ucl.stage
		if st == "L" then
			for _, f in JS.each(uFix("L")) do
				if not JS.t(f.res) then
					f.res = Game.uSim(f.a, f.b, false)
				end
			end
		else
			for _, f in JS.each(uFix(st)) do
				if not JS.t(f.res) and (not TWO:has(st) or f.leg == ucl.leg) then
					f.res = simFix(f)
				end
			end
		end
		if TWO:has(st) and ucl.leg == 1 then
			ucl.leg = 2
			uclSave()
			return
		end
		-- first legs done: on to the second legs
		local next = JS.at(U_STAGES, JS.m.indexOf(U_STAGES, st) + 1)
		if next == "PO" then
			local t = uTable():map(function(r) return r.c end)
			ucl.top8 = JS.m.slice(t, 0, 8)
			ucl.final = t
			for k = 0, 7 do
				pushTie("PO", k, JS.at(t, 8 + k), JS.at(t, 23 - k))
			end
		elseif next == "R16" then
			for i = 0, 7 do
				pushTie("R16", i, JS.at(ucl.top8, i), tieWin("PO", 7 - i))
			end
		elseif next == "QF" or next == "SF" then
			local n = JS.len(uFix(st):filter(function(f) return f.leg == 2 end))
			do
				local i = 0
				local _t3 = false
				while true do
					if _t3 then
						i += 2
					end
					_t3 = true
					if not (JS.add(i, 1) < (n or NaN)) then break end
					local rank
					rank = function(c) return JS.m.indexOf(ucl.final, c) end
					-- the higher-ranked club is at home in the second leg
					pushTie(next, i / 2, JS.unpack((JS.arr({ [0] = tieWin(st, i), (tieWin(st, JS.add(i, 1))) }, 2)):sort(function(x, y) return rank(x) - rank(y) end)))
				end
			end
		elseif next == "F" then
			ucl.fixtures:push({ st = "F", i = 0, a = tieWin("SF", 0), b = tieWin("SF", 1), res = nil })
		elseif next == "done" then
			ucl.champion = Game.winOf(JS.at(uFix("F"), 0))
		end
		ucl.stage = next
		ucl.leg = (if TWO:has(next) then 1 else nil)
		uclSave()
	end
	
	uStatus = function()
		if not JS.t(ucl) then
			return ""
		end
		if ucl.champion == ucl.me then
			return JS.s(Game.clubOf(ucl.me).name) .. " are champions of Europe!"
		end
		for _, st in JS.each(JS.arr({ [0] = "PO", "R16", "QF", "SF" }, 4)) do
			for _, l2 in JS.each(uFix(st):filter(function(f)
				return (if f.leg == 2 and JS.t(f.res) then f.a == ucl.me or f.b == ucl.me else f.leg == 2 and f.res)
			end)) do
				if tieWin(st, l2.i) ~= ucl.me then
					return "Knocked out in the " .. JS.m.toLowerCase(JS.at(U_NAME, st)) .. "."
				end
			end
		end
		local F = JS.at(uFix("F"), 0)
		if JS.t(F) and JS.t(F.res) and (F.a == ucl.me or F.b == ucl.me) and Game.winOf(F) ~= ucl.me then
			return "You lost the final. Runners-up!"
		end
		if JS.t(ucl.final) and JS.m.indexOf(ucl.final, ucl.me) >= 24 then
			return "Out in the league phase (finished " .. JS.s(Game.lgOrd(JS.m.indexOf(ucl.final, ucl.me) + 1)) .. ")."
		end
		return ""
	end
	
	renderUCL = function()
		local el = Game.S_("#uclBody")
		if not JS.t(ucl) then
			el.innerHTML = "<div class=\"kick\">Champions League</div><h2 class=\"wcH\">Pick your club</h2>\n      <p class=\"sub\">36 clubs in one league table, eight matches each against two opponents from every pot. The top 8 go straight to the round of 16, 9th to 24th play a knockout play-off, and 25th to 36th go out. The play-off, round of 16, quarter-finals and semi-finals are two legs with an aggregate score; the final is one match. Level after the second leg (or the final) means extra time, then penalties.</p>\n      <div class=\"wcGrid\" role=\"radiogroup\" aria-label=\"Club\">" .. Game.UCL_CODES:map(function(c)
				return "<button type=\"button\" role=\"radio\" data-c=\"" .. JS.s(c) .. "\" aria-checked=\"" .. JS.s(c == uclPick) .. "\">" .. JS.s(Game.uName(c)) .. "</button>"
			end):join("") .. "</div>\n      " .. JS.s(Game.wcSettings()) .. "\n      <div class=\"wcBtns\"><button class=\"btn\" id=\"uclStart\" type=\"button\">Start with " .. JS.s(Game.esc(Game.clubOf(uclPick).name)) .. "</button><button class=\"ibtn\" id=\"uclBack\" type=\"button\">Back to menu</button></div>"
			el.querySelectorAll(".wcGrid button"):forEach(function(b)
				b.onclick = function()
					uclPick = b.dataset.c
					renderUCL()
				end
				return b.onclick
			end)
			Game.S_("#uclStart").onclick = function()
				uclNew(uclPick)
				renderUCL()
			end
		else
			local f, st, done, tab, pos, played, head, next, zone, table, myL, ko
			if JS.t(Game.psSync(ucl)) then
				uclSave()
			end
			if ucl.champion == ucl.me and not JS.t(ucl.cel) then
				ucl.cel = 1
				uclSave()
				Game.startTrophy("ucl", ucl.me, Game.clubIdx(ucl.me), Game.openUCL)
				return
			end
			f = uMine()
			st = uStatus()
			done = ucl.stage == "done"
			tab = uTable()
			pos = tab:findIndex(function(r) return r.c == ucl.me end) + 1
			played = JS.len(uFix("L"):filter(function(x) return (if JS.t(x.res) then x.a == ucl.me or x.b == ucl.me else x.res) end))
			head = (if ucl.stage == "L" then "League phase · Matchday " .. JS.s(math.min(8, JS.add(played, 1))) .. " of 8" else JS.s(JS.at(U_NAME, ucl.stage)) .. (if TWO:has(ucl.stage) then " · " .. (if ucl.leg == 1 then "first" else "second") .. " legs" else ""))
			next = ""
			if done then
				next = "<div class=\"wcNext champ\"><div class=\"kick\">Champions of Europe</div><div class=\"wcBig\">" .. JS.s(Game.uName(ucl.champion)) .. "</div><p class=\"sub\">" .. JS.s(Game.esc(st)) .. "</p>" .. JS.s(Game.psAwards(ucl)) .. "</div>"
			elseif JS.t(f) then
				next = "<div class=\"wcNext\"><div class=\"kick\">" .. (if f.st == "L" then "League phase · matchday " .. JS.s(f.md) else JS.s(Game.esc(JS.at(U_NAME, f.st))) .. (if JS.t(f.leg) then " · " .. (if f.leg == 1 then "first" else "second") .. " leg" else "")) .. " · next match</div><div class=\"wcBig\">" .. JS.s(Game.uName(f.a)) .. " <span class=\"vs\">vs</span> " .. JS.s(Game.uName(f.b)) .. "</div>\n      <p class=\"sub\">" .. JS.s((if f.st == "L" then "You're " .. JS.s(pos) .. JS.s(JS.or_(JS.at(JS.arr({ [0] = "th", "st", "nd", "rd" }, 4), (if math.fmod(pos, 100) > 10 and math.fmod(pos, 100) < 14 then 0 else math.fmod(math.min(math.fmod(pos, 10), 4), 4))), "th")) .. " in the table. A draw stays a draw." else (if f.leg == 1 then "First leg: a draw is fine, it all adds up over the two legs." else (if f.leg == 2 then (function()
					local l1 = legOf(f.st, f.i, 1)
					local me = (if l1.a == ucl.me then l1.res.a else l1.res.b)
					local op = (if l1.a == ucl.me then l1.res.b else l1.res.a)
					return "Second leg. First leg finished " .. JS.s(me) .. "–" .. JS.s(op) .. " to " .. (if (me or NaN) > (op or NaN) then "you" else (if (me or NaN) < (op or NaN) then "them" else "nobody")) .. ". Level on aggregate goes to extra time, then penalties."
				end)() else "One match. Level at full time goes to extra time, then penalties.")))) .. "</p>\n      <div class=\"wcBtns\"><button class=\"btn\" id=\"uclPlay\" type=\"button\">Play match</button><button class=\"ibtn\" id=\"uclSimMine\" type=\"button\">Simulate my match</button></div></div>"
			else
				next = "<div class=\"wcNext\"><div class=\"kick\">" .. JS.s(Game.esc(JS.at(U_NAME, ucl.stage))) .. "</div><p class=\"sub\">" .. JS.s(Game.esc(JS.or_(st, "Waiting for the other matches."))) .. "</p><div class=\"wcBtns\"><button class=\"btn\" id=\"uclSim\" type=\"button\">Simulate " .. JS.s(Game.esc(JS.m.toLowerCase(JS.at(U_NAME, ucl.stage)))) .. "</button><button class=\"ibtn\" id=\"uclSimAll\" type=\"button\">Simulate to the end</button></div></div>"
			end
			zone = function(i) return (if (i or NaN) < 8 then "q" else (if (i or NaN) < 24 then "q3" else "")) end
			table = "<div class=\"uclTab\"><table class=\"wct\"><caption>League table</caption><thead><tr><th>#</th><th>Club</th><th>P</th><th>W</th><th>D</th><th>L</th><th>GD</th><th>Pts</th></tr></thead><tbody>" .. tab:map(function(r, i)
				return "<tr class=\"" .. (if r.c == ucl.me then "me " else "") .. JS.s(zone(i)) .. "\"><td>" .. JS.s(JS.add(i, 1)) .. "</td><td>" .. JS.s(Game.uName(r.c)) .. "</td><td>" .. JS.s(r.p) .. "</td><td>" .. JS.s(r.w) .. "</td><td>" .. JS.s(r.d) .. "</td><td>" .. JS.s(r.l) .. "</td><td>" .. (if r.gf - r.ga > 0 then "+" else "") .. JS.s(r.gf - r.ga) .. "</td><td><b>" .. JS.s(r.pts) .. "</b></td></tr>"
			end):join("") .. "</tbody></table></div>"
			myL = uFix("L"):filter(function(x) return x.a == ucl.me or x.b == ucl.me end):sort(function(x, y) return x.md - y.md end)
			ko = (JS.arr({ [0] = "PO", "R16", "QF", "SF", "F" }, 5)):filter(function(s) return JS.len(uFix(s)) end):map(function(s)
				return "<h3>" .. JS.s(Game.esc(JS.at(U_NAME, s))) .. "</h3><ul class=\"wcFix\">" .. JS.s(uList(uFix(s):sort(function(x, y) return (if JS.t(x.i - y.i) then x.i - y.i else JS.or_(x.leg, 0) - JS.or_(y.leg, 0)) end))) .. "</ul>"
			end):join("")
			el.innerHTML = "<div class=\"kick\">Champions League · " .. JS.s(Game.uName(ucl.me)) .. "</div><h2 class=\"wcH\">" .. JS.s(Game.esc(head)) .. "</h2>" .. JS.s(next) .. "\n      <div class=\"wcCols\"><div>" .. table .. "<p class=\"sub\" style=\"font-size:12px;margin-top:6px\">Green: straight to the round of 16 · Yellow: knockout play-off · Rest: out</p></div>\n      <div><h3>Your league matches</h3><ul class=\"wcFix\">" .. JS.s(uList(myL)) .. "</ul>" .. ko .. "</div></div>\n      " .. JS.s(Game.psBoard(ucl)) .. "\n      " .. JS.s(Game.wcSettings()) .. "\n      <div class=\"wcBtns\"><button class=\"ibtn\" id=\"uclBack\" type=\"button\">Back to menu</button><button class=\"ibtn\" id=\"uclQuit\" type=\"button\">" .. (if done then "New Champions League" else "Abandon Champions League") .. "</button></div>"
			if JS.t(Game.S_("#uclPlay")) then
				Game.S_("#uclPlay").onclick = uclPlay
			end
			if JS.t(Game.S_("#uclSimMine")) then
				Game.S_("#uclSimMine").onclick = function()
					local m = uMine()
					if not JS.t(m) then
						return
					end
					m.res = (if m.st == "L" then Game.uSim(m.a, m.b, false) else simFix(m))
					if m.st == "L" then
						uclLeagueStep()
					else
						uclAdvance()
					end
					renderUCL()
				end
			end
			if JS.t(Game.S_("#uclSim")) then
				Game.S_("#uclSim").onclick = function()
					uclAdvance()
					renderUCL()
				end
			end
			if JS.t(Game.S_("#uclSimAll")) then
				Game.S_("#uclSimAll").onclick = function()
					while ucl.stage ~= "done" and not JS.t(uMine()) do
						uclAdvance()
					end
					renderUCL()
				end
			end
			Game.S_("#uclQuit").onclick = function()
				local q = Game.S_("#uclQuit")
				if done or JS.t(q.dataset.sure) then
					ucl = nil
					uclSave()
					renderUCL()
				else
					q.dataset.sure = "1"
					q.textContent = "Tap again to abandon"
				end
			end
		end
		Game.S_("#uclBack").onclick = function()
			Game.show("#uclOv", false)
			Game.toHome("")
		end
		el.querySelectorAll(".wcSet .seg"):forEach(function(seg)
			return seg.querySelectorAll("button"):forEach(function(b)
				b.onclick = function()
					local k = seg.dataset.k
					JS.put(Game.state, k, (if k == "matchLen" then JS.num(b.dataset.v) else b.dataset.v))
					JS.document.querySelectorAll("#" .. (if k == "diff" then "diffSeg" else "lenSeg") .. " button"):forEach(function(o) return o.setAttribute("aria-pressed", JS.String(o.dataset.v == b.dataset.v)) end)
					renderUCL()
				end
				return b.onclick
			end)
		end)
	end
	
	Game.openUCL = function()
		Game.toMenu()
		Game.show("#menu", false)
		Game.show("#uclOv", true)
		renderUCL()
		Game.S_("#uclOv").scrollTop = 0
	end
	
	uclPlay = function()
		local f = uMine()
		if not JS.t(f) then
			return
		end
		local opp = (if f.a == ucl.me then f.b else f.a)
		Game.setWcSavedPick(JS.arr({ [0] = JS.at(Game.pickIdx, 0), JS.at(Game.pickIdx, 1) }, 2))
		JS.put(Game.pickIdx, 0, Game.clubIdx(ucl.me))
		JS.put(Game.pickIdx, 1, Game.clubIdx(opp))
		Game.setMatchup(false)
		local agg = nil
		if f.leg == 2 then
			local l1 = legOf(f.st, f.i, 1)
			agg = { me = (if l1.a == ucl.me then l1.res.a else l1.res.b), opp = (if l1.a == ucl.me then l1.res.b else l1.res.a) }
		end
		Game.uclPlaying = { f = f, ko = f.st == "F" or f.leg == 2, agg = agg }
		Game.show("#uclOv", false)
		Game.setWcSavedLen((if JS.t(Game.wcSavedLen) then Game.wcSavedLen else Game.state.matchLen))
		Game.state.matchLen = 60
		Game.startMatch(false)
		Game.updateBoard()
		Game.banner((if f.st == "L" then "Matchday " .. JS.s(f.md) else JS.s(JS.at(U_NAME, f.st)) .. (if JS.t(f.leg) then " · " .. (if f.leg == 1 then "first" else "second") .. " leg" else "")), JS.s(Game.clubOf(ucl.me).name) .. " vs " .. JS.s(Game.clubOf(opp).name) .. (if JS.t(agg) then " · first leg " .. JS.s(agg.me) .. "–" .. JS.s(agg.opp) else ""), "l", 2.4)
	end
	
	Game.uclRecord = function()
		local f = Game.uclPlaying.f
		local s = Game.state.score
		local pe = Game.state.pens
		local meA = f.a == ucl.me
		f.res = (if meA then { a = JS.at(s, 0), b = JS.at(s, 1) } else { a = JS.at(s, 1), b = JS.at(s, 0) })
		if JS.t(pe) then
			f.res.pa = (if meA then JS.at(pe, 0) else JS.at(pe, 1))
			f.res.pb = (if meA then JS.at(pe, 1) else JS.at(pe, 0))
		end
		if JS.t(Game.state.et) then
			f.res.et = true
		end
		Game.psRecordPlayed(ucl, f)
		local g = Game.uclPlaying.agg
		local opp = (if meA then f.b else f.a)
		if JS.t(g) then
			local x = JS.add(JS.at(s, 0), g.me)
			local y = JS.add(JS.at(s, 1), g.opp)
			local through = (if x > y then ucl.me else (if y > x then opp else (if JS.t(pe) and (JS.at(pe, 0) or NaN) > (JS.at(pe, 1) or NaN) then ucl.me else opp)))
			Game.S_("#endLine").textContent = JS.s(Game.clubOf(through).name) .. " go through, " .. JS.s(x) .. "–" .. JS.s(y) .. " on aggregate" .. (if JS.t(pe) then ", " .. JS.s(JS.at(pe, 0)) .. "–" .. JS.s(JS.at(pe, 1)) .. " on penalties." else (if JS.t(Game.state.et) then " after extra time." else "."))
		elseif f.leg == 1 then
			Game.S_("#endLine").textContent = "First leg finished " .. JS.s(JS.at(s, 0)) .. "–" .. JS.s(JS.at(s, 1)) .. ". The second leg decides it."
		end
		Game.uclPlaying.done = true
		uclSave()
		Game.S_("#againBtn").textContent = "Back to Champions League"
		Game.S_("#menuBtn").textContent = "Main menu"
	end
	
	Game.uclFinish = function(toMain)
		local p = Game.uclPlaying
		Game.uclPlaying = nil
		if JS.t(p) and JS.t(p.done) and JS.t(ucl) and ucl.stage ~= "done" then
			if p.f.st == "L" then
				uclLeagueStep()
			else
				uclAdvance()
			end
		end
		Game.wcRestorePick()
		if JS.t(toMain) then
			Game.toHome("")
		else
			Game.openUCL()
		end
	end
	
	Game.uclCancel = function()
		Game.uclPlaying = nil
		Game.wcRestorePick()
	end
	
	-- runs once, after every module has its functions
	return function()
		UCL_KEY = Game.AK("fcfifa-ucl")
		Game.UCL_CODES = JS.arr({ [0] = "RMA", "BAR", "ATM", "MCI", "MUN", "LIV", "ARS", "CHE", "TOT", "NEW", "BAY", "BVB", "LEV", "RBL", "SGE", "PSG", "OLM", "ASM", "LYO", "LIL", "INT", "MIL", "JUV", "NAP", "ROM", "ATA", "LAZ", "BEN", "FCP", "SCP", "AJA", "PSV", "FEY", "GAL", "FEN", "CEL" }, 36)
		ucl = nil
		local ok3, done3, val3 = pcall(function()
			local sv = JS.JSON.parse(JS.or_(JS.localStorage.getItem(UCL_KEY), "null"))
			if JS.t(sv) and sv.v == 2 and JS.Array.isArray(sv.fixtures) then
				ucl = sv
			end
		end)
		uclPick = "RMA"
		Game.uclPlaying = nil
		U_STAGES = JS.arr({ [0] = "L", "PO", "R16", "QF", "SF", "F", "done" }, 7)
		U_NAME = JS.ordered({
			L = "League phase",
			PO = "Knockout play-offs",
			R16 = "Round of 16",
			QF = "Quarter-finals",
			SF = "Semi-finals",
			F = "Final",
			done = "Tournament complete",
		}, { "L", "PO", "R16", "QF", "SF", "F", "done" })
		simRes = function(ra, rb, ko)
			local d, pois, r
			d = (ra - rb) / 10
			pois = function(l)
				local L = math.exp(-l)
				local k = 0
				local p = 1
				repeat
					k += 1
					p *= math.random()
				until not ((p or NaN) > L)
				return k - 1
			end
			r = { a = pois(math.max(0.2, 1.3 * math.exp(d * 0.6))), b = pois(math.max(0.2, 1.3 * math.exp(-d * 0.6))) }
			if JS.t(ko) and r.a == r.b then
				r.et = true
				r.a = JS.add(r.a, pois(0.3 * math.exp(d * 0.3)))
				r.b = JS.add(r.b, pois(0.3 * math.exp(-d * 0.3)))
			end
			if JS.t(ko) and r.a == r.b then
				JS.Object.assign(r, penSim(d))
			end
			return r
		end
		poisG = function(l)
			local L = math.exp(-l)
			local k = 0
			local p = 1
			repeat
				k += 1
				p *= math.random()
			until not ((p or NaN) > L)
			return k - 1
		end
		penSim = function(d)
			local aWins = math.random() < 0.5 + d * 0.06
			local w = 3 + JS.bor(math.random() * 3, 0)
			local l = math.max(0, w - 1 - JS.bor(math.random() * 2, 0))
			return { pa = (if aWins then w else l), pb = (if aWins then l else w) }
		end
		TWO = JS.Set.new(JS.arr({ [0] = "PO", "R16", "QF", "SF" }, 4))
		legOf = function(st, i, leg) return ucl.fixtures:find(function(f) return f.st == st and f.i == i and f.leg == leg end) end
		aggOf = function(l2)
			local l1 = legOf(l2.st, l2.i, 1)
			return JS.arr({ [0] = JS.add((if JS.t(l2.res) then l2.res.a else 0), l1.res.b), JS.add((if JS.t(l2.res) then l2.res.b else 0), l1.res.a) }, 2)
		end
		Game.uSim = function(a, b, ko) return simRes(Game.clubOf(a).rating, Game.clubOf(b).rating, ko) end
		uFix = function(st) return ucl.fixtures:filter(function(f) return f.st == st end) end
		uMine = function()
			if not JS.t(ucl) then
				return nil
			end
			local L = uFix(ucl.stage):filter(function(f)
				return not JS.t(f.res) and (f.a == ucl.me or f.b == ucl.me) and (not TWO:has(ucl.stage) or f.leg == ucl.leg)
			end)
			return JS.or_(JS.at(L:sort(function(x, y) return JS.or_(x.md, 0) - JS.or_(y.md, 0) end), 0), nil)
		end
		Game.uName = function(c) return JS.s(Game.chip2(c)) .. JS.s(Game.esc(Game.clubOf(c).name)) end
		Game.chip2 = function(c)
			local k = Game.clubOf(c).home
			return "<i class=\"wcChip\" style=\"background:linear-gradient(135deg," .. JS.s(Game.hexCss(k.body)) .. " 50%," .. JS.s(Game.hexCss((if (if k.stripe ~= nil then k.stripe else k.sleeve) ~= nil then (if k.stripe ~= nil then k.stripe else k.sleeve) else k.shorts))) .. " 50%)\"></i>"
		end
		uScore = function(f)
			local r = f.res
			local leg = (if JS.t(f.leg) then "<em>" .. (if f.leg == 1 then "1st" else "2nd") .. " leg</em>" else "")
			if not JS.t(r) then
				return leg .. "v"
			end
			local agg = (if f.leg == 2 then (function()
				local _t5 = aggOf(f)
				local x = _t5[0]
				local y = _t5[1]
				return " <small>(agg " .. JS.s(x) .. "–" .. JS.s(y) .. ")</small>"
			end)() else "")
			return leg .. JS.s(r.a) .. " – " .. JS.s(r.b) .. (if JS.t(r.et) then " <small>aet</small>" else "") .. JS.s(agg) .. (if r.pa ~= nil then " <small>(" .. JS.s(r.pa) .. "–" .. JS.s(r.pb) .. " pens)</small>" else "")
		end
		uList = function(L)
			return L:map(function(f)
				return "<li class=\"" .. (if f.a == ucl.me or f.b == ucl.me then "me" else "") .. "\"><span>" .. JS.s(Game.uName(f.a)) .. "</span><b>" .. JS.s(uScore(f)) .. "</b><span>" .. JS.s(Game.uName(f.b)) .. "</span></li>"
			end):join("")
		end
	end
end
