-- Made from src/modes/world-cup.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local WC_KEY, wcPick, natIdx, nat, STAGES, STAGE_NAME, RND_NAME, wcSave, wcNew, stageFix, myFix, loseOf
	local simScore, table, rankRows, buildR32, buildNext, wcAdvance, roundOf, scoreTxt, wcStatus, chip, tname, groupTable
	local fixList, renderWC, confirmQuit, wcPlay
	-- ----- World Cup mode -----
	-- 48 nations, 12 groups of 4. Top two in each group plus the 8 best third-placed teams reach the round of 32.
	-- You play your own nation's matches; every other match is simulated from the teams' ratings. Progress is saved in this browser.
	wcSave = function()
		local ok0, done0, val0 = pcall(function()
			if JS.t(Game.wc) then
				JS.localStorage.setItem(WC_KEY, JS.JSON.stringify(Game.wc))
			else
				JS.localStorage.setItem(WC_KEY, "null")
			end
		end)
	end
	
	-- saved as empty so the change also reaches other devices
	Game.shuffle = function(a)
		do
			local i = JS.len(a) - 1
			local _t2 = false
			while true do
				if _t2 then
					i -= 1
				end
				_t2 = true
				if not ((i or NaN) > 0) then break end
				local j = JS.bor(math.random() * JS.add(i, 1), 0)
				local _t3 = JS.arr({ [0] = JS.at(a, j), JS.at(a, i) }, 2)
				JS.put(a, i, _t3[0])
				JS.put(a, j, _t3[1])
			end
		end
		return a
	end
	
	wcNew = function(me)
		-- seeded draw: four pots of twelve by strength, one team from each pot in every group
		local codes = Game.NATIONS:map(function(c) return c.abbr end):sort(function(a, b) return nat(b).rating - nat(a).rating end)
		local pots = (JS.arr({ [0] = 0, 1, 2, 3 }, 4)):map(function(k) return Game.shuffle(JS.m.slice(codes, k * 12, k * 12 + 12)) end)
		local groups = (JS.cat("ABCDEFGHIJKL")):map(function(name, g) return { name = name, teams = pots:map(function(p) return JS.at(p, g) end) } end)
		local MD = JS.arr({ [0] = JS.arr({ [0] = JS.arr({ [0] = 0, 1 }, 2), JS.arr({ [0] = 2, 3 }, 2) }, 2), JS.arr({ [0] = JS.arr({ [0] = 0, 2 }, 2), JS.arr({ [0] = 1, 3 }, 2) }, 2), JS.arr({ [0] = JS.arr({ [0] = 0, 3 }, 2), JS.arr({ [0] = 1, 2 }, 2) }, 2) }, 3)
		local fixtures = JS.arr({}, 0)
		groups:forEach(function(G, g)
			return MD:forEach(function(ms, md)
				return ms:forEach(function(_t4)
					local x = _t4[0]
					local y = _t4[1]
					return fixtures:push({ st = "G" .. JS.s(JS.add(md, 1)), grp = g, a = JS.at(G.teams, x), b = JS.at(G.teams, y), res = nil })
				end)
			end)
		end)
		Game.wc = { v = 1, me = me, groups = groups, fixtures = fixtures, stage = "G1", champion = nil, third = nil }
		wcSave()
	end
	
	simScore = function(a, b, ko)
		local d, pois, r
		d = (nat(a).rating - nat(b).rating) / 10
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
		r = { a = pois(math.max(0.2, 1.25 * math.exp(d * 0.6))), b = pois(math.max(0.2, 1.25 * math.exp(-d * 0.6))) }
		if JS.t(ko) and r.a == r.b then
			r.et = true
			r.a = JS.add(r.a, pois(0.3 * math.exp(d * 0.3)))
			r.b = JS.add(r.b, pois(0.3 * math.exp(-d * 0.3)))
		end
		if JS.t(ko) and r.a == r.b then
			local aWins = math.random() < 0.5 + d * 0.06
			local w = 3 + JS.bor(math.random() * 3, 0)
			local l = math.max(0, w - 1 - JS.bor(math.random() * 2, 0))
			r.pa = (if aWins then w else l)
			r.pb = (if aWins then l else w)
		end
		return r
	end
	
	table = function(g)
		local T = {}
		for _, c in JS.each(JS.at(Game.wc.groups, g).teams) do
			JS.put(T, c, { c = c, p = 0, w = 0, d = 0, l = 0, gf = 0, ga = 0, pts = 0 })
		end
		for _, f in JS.each(Game.wc.fixtures) do
			if f.grp == g and JS.t(f.res) then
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
			return (if JS.t(y.pts - x.pts) or JS.t(y.gf - y.ga - (x.gf - x.ga)) or JS.t(y.gf - x.gf) then (if JS.t(y.pts - x.pts) or JS.t(y.gf - y.ga - (x.gf - x.ga)) then (if JS.t(y.pts - x.pts) then y.pts - x.pts else y.gf - y.ga - (x.gf - x.ga)) else y.gf - x.gf) else nat(y.c).rating - nat(x.c).rating)
		end)
	end
	
	buildR32 = function()
		local tabs = Game.wc.groups:map(function(_, g) return table(g) end)
		local win = tabs:map(function(t, g) return JS.Object.assign({}, JS.at(t, 0), { g = g }) end)
		local run = rankRows(tabs:map(function(t, g) return JS.Object.assign({}, JS.at(t, 1), { g = g }) end))
		local thr = JS.m.slice(rankRows(tabs:map(function(t, g) return JS.Object.assign({}, JS.at(t, 2), { g = g }) end)), 0, 8)
		Game.wc.thirdsIn = thr:map(function(t) return t.c end)
		-- group winners and the best four runners-up are seeded against the other qualifiers, never from their own group
		local seeds = Game.shuffle(JS.cat(win, JS.m.slice(run, 0, 4)))
		local rest = Game.shuffle(JS.cat(JS.m.slice(run, 4), thr))
		-- drawing one by one can leave only a team from the same group at the end: then draw again
		local pairs
		repeat
			local left = Game.shuffle(JS.m.slice(rest))
			pairs = seeds:map(function(s)
				local k = left:findIndex(function(o) return o.g ~= s.g end)
				return JS.arr({ [0] = s, JS.at(left:splice(math.max(0, k), 1), 0) }, 2)
			end)
		until not pairs:some(function(_t5)
			local s = _t5[0]
			local o = _t5[1]
			return s.g == o.g
		end)
		pairs:forEach(function(_t6, i)
			local s = _t6[0]
			local o = _t6[1]
			return Game.wc.fixtures:push({ st = "R32", i = i, a = s.c, b = o.c, res = nil })
		end)
	end
	
	buildNext = function(from, to)
		local prev = stageFix(from):sort(function(x, y) return x.i - y.i end)
		do
			local i = 0
			local _t7 = false
			while true do
				if _t7 then
					i += 2
				end
				_t7 = true
				if not (JS.add(i, 1) < (JS.len(prev) or NaN)) then break end
				Game.wc.fixtures:push({ st = to, i = i / 2, a = Game.winOf(JS.at(prev, i)), b = Game.winOf(JS.at(prev, JS.add(i, 1))), res = nil })
			end
		end
	end
	
	wcAdvance = function()
		local ko = JS.at(Game.wc.stage, 0) ~= "G"
		for _, f in JS.each(stageFix(Game.wc.stage)) do
			if not JS.t(f.res) then
				f.res = simScore(f.a, f.b, ko)
			end
		end
		local next = JS.at(STAGES, JS.m.indexOf(STAGES, Game.wc.stage) + 1)
		if next == "R32" then
			buildR32()
		elseif next == "R16" then
			buildNext("R32", "R16")
		elseif next == "QF" then
			buildNext("R16", "QF")
		elseif next == "SF" then
			buildNext("QF", "SF")
		elseif next == "F" then
			local sf = stageFix("SF"):sort(function(x, y) return x.i - y.i end)
			Game.wc.fixtures:push({ st = "F", kind = "third", i = 0, a = loseOf(JS.at(sf, 0)), b = loseOf(JS.at(sf, 1)), res = nil }, { st = "F", kind = "final", i = 1, a = Game.winOf(JS.at(sf, 0)), b = Game.winOf(JS.at(sf, 1)), res = nil })
		elseif next == "done" then
			Game.wc.champion = Game.winOf(Game.wc.fixtures:find(function(f) return f.kind == "final" end))
			Game.wc.third = Game.winOf(Game.wc.fixtures:find(function(f) return f.kind == "third" end))
		end
		Game.wc.stage = next
		wcSave()
	end
	
	roundOf = function(f)
		return (if JS.at(f.st, 0) == "G" then "Group " .. JS.s(JS.at(Game.wc.groups, f.grp).name) else (if JS.t(f.kind) then JS.at(RND_NAME, f.kind) else JS.at(RND_NAME, f.st)))
	end
	
	scoreTxt = function(f)
		local r = f.res
		if not JS.t(r) then
			return "v"
		end
		return JS.s(r.a) .. " – " .. JS.s(r.b) .. (if JS.t(r.et) then " <small>aet</small>" else "") .. (if r.pa ~= nil then " <small>(" .. JS.s(r.pa) .. "–" .. JS.s(r.pb) .. " pens)</small>" else "")
	end
	
	wcStatus = function()
		-- where your nation finished, once they're out
		if not JS.t(Game.wc) then
			return ""
		end
		if Game.wc.champion == Game.wc.me then
			return JS.s(nat(Game.wc.me).name) .. " are world champions!"
		end
		local mine = Game.wc.fixtures:filter(function(f)
			return (if JS.at(f.st, 0) ~= "G" and JS.t(f.res) then f.a == Game.wc.me or f.b == Game.wc.me else JS.at(f.st, 0) ~= "G" and f.res)
		end)
		local third = Game.wc.fixtures:find(function(f)
			return (if f.kind == "third" and JS.t(f.res) then f.a == Game.wc.me or f.b == Game.wc.me else f.kind == "third" and f.res)
		end)
		if JS.t(third) then
			return (if Game.winOf(third) == Game.wc.me then "You finished third." else "You finished fourth.")
		end
		local lost = mine:find(function(f) return Game.winOf(f) ~= Game.wc.me and f.kind ~= "third" end)
		if JS.t(lost) then
			return (if lost.kind == "final" then "You lost the final. Runners-up!" else "Knocked out in the " .. JS.m.toLowerCase(roundOf(lost)) .. ".")
		end
		if JS.m.indexOf(STAGES, Game.wc.stage) >= 3 and not Game.wc.fixtures:some(function(f) return f.st == "R32" and (f.a == Game.wc.me or f.b == Game.wc.me) end) then
			return "Knocked out in the group stage."
		end
		return ""
	end
	
	groupTable = function(g)
		local t = table(g)
		local thirds = JS.or_(Game.wc.thirdsIn, JS.arr({}, 0))
		return "<table class=\"wct\"><caption>Group " .. JS.s(JS.at(Game.wc.groups, g).name) .. "</caption><thead><tr><th>Team</th><th>P</th><th>W</th><th>D</th><th>L</th><th>GD</th><th>Pts</th></tr></thead><tbody>" .. t:map(function(r, i)
			return "<tr class=\"" .. (if r.c == Game.wc.me then "me " else "") .. (if (i or NaN) < 2 then "q" else (if i == 2 and JS.m.includes(thirds, r.c) then "q3" else "")) .. "\"><td>" .. JS.s(tname(r.c)) .. "</td><td>" .. JS.s(r.p) .. "</td><td>" .. JS.s(r.w) .. "</td><td>" .. JS.s(r.d) .. "</td><td>" .. JS.s(r.l) .. "</td><td>" .. (if r.gf - r.ga > 0 then "+" else "") .. JS.s(r.gf - r.ga) .. "</td><td><b>" .. JS.s(r.pts) .. "</b></td></tr>"
		end):join("") .. "</tbody></table>"
	end
	
	fixList = function(list)
		return list:map(function(f)
			return "<li class=\"" .. (if f.a == Game.wc.me or f.b == Game.wc.me then "me" else "") .. "\"><span>" .. JS.s(tname(f.a)) .. "</span><b>" .. JS.s(scoreTxt(f)) .. "</b><span>" .. JS.s(tname(f.b)) .. "</span></li>"
		end):join("")
	end
	
	renderWC = function()
		local el = Game.S_("#wcBody")
		if not JS.t(Game.wc) then
			el.innerHTML = "<div class=\"kick\">World Cup</div><h2 class=\"wcH\">Pick your nation</h2>\n      <p class=\"sub\">48 nations, 12 groups of four. The top two in every group and the eight best third-placed teams go through to the round of 32, then it's knockout all the way to the final. You play your nation's matches; the rest are simulated.</p>\n      <div class=\"wcGrid\" role=\"radiogroup\" aria-label=\"Nation\">" .. Game.NATIONS:map(function(n)
				return "<button type=\"button\" role=\"radio\" data-c=\"" .. JS.s(n.abbr) .. "\" aria-checked=\"" .. JS.s(n.abbr == wcPick) .. "\">" .. JS.s(chip(n.abbr)) .. JS.s(Game.esc(n.name)) .. "</button>"
			end):join("") .. "</div>\n      " .. JS.s(Game.wcSettings()) .. "\n      <div class=\"wcBtns\"><button class=\"btn\" id=\"wcStart\" type=\"button\">Start World Cup with " .. JS.s(Game.esc(nat(wcPick).name)) .. "</button><button class=\"ibtn\" id=\"wcBack\" type=\"button\">Back to menu</button></div>"
			el.querySelectorAll(".wcGrid button"):forEach(function(b)
				b.onclick = function()
					wcPick = b.dataset.c
					renderWC()
				end
				return b.onclick
			end)
			Game.S_("#wcStart").onclick = function()
				wcNew(wcPick)
				renderWC()
			end
		else
			if JS.t(Game.psSync(Game.wc)) then
				wcSave()
			end
			if Game.wc.champion == Game.wc.me and not JS.t(Game.wc.cel) then
				Game.wc.cel = 1
				wcSave()
				Game.startTrophy("wc", Game.wc.me, natIdx(Game.wc.me), Game.openWC)
				return
			end
			local f = myFix()
			local g = Game.wc.groups:findIndex(function(G) return JS.m.includes(G.teams, Game.wc.me) end)
			local st = wcStatus()
			local done = Game.wc.stage == "done"
			local next = ""
			if done then
				next = "<div class=\"wcNext champ\"><div class=\"kick\">Champions</div><div class=\"wcBig\">" .. JS.s(tname(Game.wc.champion)) .. "</div><p class=\"sub\">" .. JS.s(Game.esc(st)) .. " Third place: " .. JS.s(Game.esc(nat(Game.wc.third).name)) .. ".</p>" .. JS.s(Game.psAwards(Game.wc)) .. "</div>"
			elseif JS.t(f) then
				next = "<div class=\"wcNext\"><div class=\"kick\">" .. JS.s(Game.esc(roundOf(f))) .. " · next match</div><div class=\"wcBig\">" .. JS.s(tname(f.a)) .. " <span class=\"vs\">vs</span> " .. JS.s(tname(f.b)) .. "</div>\n      " .. (if JS.at(Game.wc.stage, 0) == "G" then "<p class=\"sub\">Group match: a draw stays a draw.</p>" else "<p class=\"sub\">Knockout: level at full time goes to penalties.</p>") .. "\n      <div class=\"wcBtns\"><button class=\"btn\" id=\"wcPlay\" type=\"button\">Play match</button><button class=\"ibtn\" id=\"wcSimMine\" type=\"button\">Simulate my match</button></div></div>"
			else
				next = "<div class=\"wcNext\"><div class=\"kick\">" .. JS.s(Game.esc(JS.at(STAGE_NAME, Game.wc.stage))) .. "</div><p class=\"sub\">" .. JS.s(Game.esc(JS.or_(st, "Waiting for the other matches."))) .. "</p><div class=\"wcBtns\"><button class=\"btn\" id=\"wcSim\" type=\"button\">Simulate " .. JS.s(Game.esc(JS.m.toLowerCase(JS.at(STAGE_NAME, Game.wc.stage)))) .. "</button><button class=\"ibtn\" id=\"wcSimAll\" type=\"button\">Simulate to the end</button></div></div>"
			end
			local ko = (JS.arr({ [0] = "R32", "R16", "QF", "SF", "F" }, 5)):filter(function(s) return JS.len(stageFix(s)) end):map(function(s)
				return "<h3>" .. JS.s((if s == "F" then "Final weekend" else Game.esc(JS.at(RND_NAME, s)))) .. "</h3><ul class=\"wcFix\">" .. JS.s(fixList(stageFix(s):sort(function(x, y) return x.i - y.i end))) .. "</ul>"
			end):join("")
			local recent = (if JS.at(Game.wc.stage, 0) == "G" or Game.wc.stage == "R32" then (JS.arr({ [0] = "G1", "G2", "G3" }, 3)):filter(function(s) return stageFix(s):some(function(x) return x.res end) end):map(function(s)
				return "<h3>" .. JS.s(Game.esc(JS.m.replace(JS.at(STAGE_NAME, s), "Group stage · ", ""))) .. "</h3><ul class=\"wcFix\">" .. JS.s(fixList(stageFix(s):filter(function(x) return x.grp == g end))) .. "</ul>"
			end):join("") else "")
			el.innerHTML = "<div class=\"kick\">World Cup · " .. JS.s(tname(Game.wc.me)) .. "</div><h2 class=\"wcH\">" .. JS.s(Game.esc(JS.at(STAGE_NAME, Game.wc.stage))) .. "</h2>\n      " .. (if JS.t(st) and not done and not JS.t(f) then "" else "") .. JS.s(next) .. "\n      <div class=\"wcCols\"><div>" .. JS.s(groupTable(g)) .. recent .. "</div><div>" .. JS.or_(ko, "<p class=\"sub\">The knockout bracket appears here after the group stage.</p>") .. "</div></div>\n      " .. JS.s(Game.psBoard(Game.wc)) .. "\n      <details class=\"wcAll\"><summary>All groups</summary><div class=\"wcGroups\">" .. Game.wc.groups:map(function(_, i) return groupTable(i) end):join("") .. "</div></details>\n      " .. JS.s(Game.wcSettings()) .. "\n      <div class=\"wcBtns\"><button class=\"ibtn\" id=\"wcBack\" type=\"button\">Back to menu</button><button class=\"ibtn\" id=\"wcQuit\" type=\"button\">" .. (if done then "New World Cup" else "Abandon World Cup") .. "</button></div>"
			if JS.t(Game.S_("#wcPlay")) then
				Game.S_("#wcPlay").onclick = wcPlay
			end
			if JS.t(Game.S_("#wcSimMine")) then
				Game.S_("#wcSimMine").onclick = function()
					local m = myFix()
					if JS.t(m) then
						m.res = simScore(m.a, m.b, JS.at(Game.wc.stage, 0) ~= "G")
						wcAdvance()
						renderWC()
					end
				end
			end
			if JS.t(Game.S_("#wcSim")) then
				Game.S_("#wcSim").onclick = function()
					wcAdvance()
					renderWC()
				end
			end
			if JS.t(Game.S_("#wcSimAll")) then
				Game.S_("#wcSimAll").onclick = function()
					while Game.wc.stage ~= "done" and not JS.t(myFix()) do
						wcAdvance()
					end
					renderWC()
				end
			end
			Game.S_("#wcQuit").onclick = function()
				if done or JS.t(confirmQuit()) then
					Game.wc = nil
					wcSave()
					renderWC()
				end
			end
		end
		Game.S_("#wcBack").onclick = function()
			Game.show("#wcOv", false)
			Game.toHome("")
		end
		el.querySelectorAll(".wcSet .seg"):forEach(function(seg)
			return seg.querySelectorAll("button"):forEach(function(b)
				b.onclick = function()
					local k = seg.dataset.k
					JS.put(Game.state, k, (if k == "matchLen" then JS.num(b.dataset.v) else b.dataset.v))
					JS.document.querySelectorAll("#" .. (if k == "diff" then "diffSeg" else "lenSeg") .. " button"):forEach(function(o) return o.setAttribute("aria-pressed", JS.String(o.dataset.v == b.dataset.v)) end)
					renderWC()
				end
				return b.onclick
			end)
		end)
	end
	
	confirmQuit = function()
		local q = Game.S_("#wcQuit")
		if JS.t(q.dataset.sure) then
			return true
		end
		q.dataset.sure = "1"
		q.textContent = "Tap again to abandon"
		return false
	end
	
	Game.wcSettings = function()
		local seg
		seg = function(k, opts)
			return "<div class=\"seg\" data-k=\"" .. JS.s(k) .. "\">" .. opts:map(function(_t8)
				local v = _t8[0]
				local t = _t8[1]
				return "<button type=\"button\" data-v=\"" .. JS.s(v) .. "\" aria-pressed=\"" .. JS.s(JS.String(JS.at(Game.state, k)) == JS.String(v)) .. "\">" .. JS.s(t) .. "</button>"
			end):join("") .. "</div>"
		end
		return "<div class=\"wcSet\"><div class=\"row\"><span class=\"lbl\">Difficulty</span>" .. JS.s(seg("diff", JS.arr({ [0] = JS.arr({ [0] = "easy", "Sunday league" }, 2), JS.arr({ [0] = "normal", "Semi-pro" }, 2), JS.arr({ [0] = "hard", "Champions" }, 2) }, 3))) .. "</div>\n    <p class=\"sub\" style=\"margin:0\">Tournament matches last 1 minute, with extra time when a knockout is level. <span>Your formation, mentality and stadium come from the normal match setup.</span></p></div>"
	end
	
	Game.openWC = function()
		Game.toMenu()
		Game.show("#menu", false)
		Game.show("#wcOv", true)
		renderWC()
		Game.S_("#wcOv").scrollTop = 0
	end
	
	wcPlay = function()
		local f = myFix()
		if not JS.t(f) then
			return
		end
		local opp = (if f.a == Game.wc.me then f.b else f.a)
		Game.wcSavedPick = JS.arr({ [0] = JS.at(Game.pickIdx, 0), JS.at(Game.pickIdx, 1) }, 2)
		JS.put(Game.pickIdx, 0, natIdx(Game.wc.me))
		JS.put(Game.pickIdx, 1, natIdx(opp))
		Game.setMatchup(false)
		Game.wcPlaying = { f = f, ko = JS.at(Game.wc.stage, 0) ~= "G" }
		Game.show("#wcOv", false)
		Game.wcSavedLen = (if JS.t(Game.wcSavedLen) then Game.wcSavedLen else Game.state.matchLen)
		Game.state.matchLen = 60
		Game.startMatch(false)
		Game.banner(roundOf(f), JS.s(nat(Game.wc.me).name) .. " vs " .. JS.s(nat(opp).name), "l", 2)
	end
	
	Game.wcRestorePick = function()
		if JS.t(Game.wcSavedLen) then
			Game.state.matchLen = Game.wcSavedLen
			Game.wcSavedLen = nil
		end
		local ok8, done8, val8 = pcall(function()
			Game.S_("#aggTag").hidden = true
		end)
		if JS.t(Game.wcSavedPick) then
			JS.put(Game.pickIdx, 0, JS.at(Game.wcSavedPick, 0))
			JS.put(Game.pickIdx, 1, JS.at(Game.wcSavedPick, 1))
			Game.wcSavedPick = nil
			Game.setMatchup(false)
		end
	end
	
	-- called from endMatch: store your result in the tournament
	Game.wcRecord = function()
		local f = Game.wcPlaying.f
		local s = Game.state.score
		local pe = Game.state.pens
		local meA = f.a == Game.wc.me
		f.res = (if meA then { a = JS.at(s, 0), b = JS.at(s, 1) } else { a = JS.at(s, 1), b = JS.at(s, 0) })
		if JS.t(pe) then
			f.res.pa = (if meA then JS.at(pe, 0) else JS.at(pe, 1))
			f.res.pb = (if meA then JS.at(pe, 1) else JS.at(pe, 0))
		end
		if JS.t(Game.state.et) then
			f.res.et = true
		end
		Game.psRecordPlayed(Game.wc, f)
		Game.wcPlaying.done = true
		wcSave()
		Game.S_("#againBtn").textContent = "Back to World Cup"
		Game.S_("#menuBtn").textContent = "Main menu"
	end
	
	Game.wcFinish = function(toMain)
		local p = Game.wcPlaying
		Game.wcPlaying = nil
		if JS.t(p) and JS.t(p.done) and JS.t(Game.wc) and Game.wc.stage ~= "done" then
			wcAdvance()
		end
		Game.wcRestorePick()
		if JS.t(toMain) then
			Game.toHome("")
		else
			Game.openWC()
		end
	end
	
	Game.wcCancel = function()
		Game.wcPlaying = nil
		Game.wcRestorePick()
	end
	
	-- setters: other modules can read these variables but only this module can assign them
	Game.setWcSavedPick = function(v)
		Game.wcSavedPick = v
		return Game.wcSavedPick
	end
	
	Game.setWcSavedLen = function(v)
		Game.wcSavedLen = v
		return Game.wcSavedLen
	end
	
	-- runs once, after every module has its functions
	return function()
		WC_KEY = Game.AK("fcfifa-wc")
		Game.wc = nil
		local ok9, done9, val9 = pcall(function()
			local sv = JS.JSON.parse(JS.or_(JS.localStorage.getItem(WC_KEY), "null"))
			if JS.t(sv) and sv.v == 1 and JS.Array.isArray(sv.fixtures) then
				Game.wc = sv
			end
		end)
		wcPick = "ESP"
		Game.wcPlaying = nil
		Game.wcSavedPick = nil
		Game.wcSavedLen = nil
		natIdx = function(code)
			return Game.CLUBS:findIndex(function(c, i) return (i or NaN) >= (Game.CLUB_N or NaN) and c.abbr == code end)
		end
		nat = function(code)
			return JS.orf(JS.at(Game.CLUBS, natIdx(code)), function() return { name = code, rating = 70, home = { body = Game.W, shorts = Game.W } } end)
		end
		STAGES = JS.arr({ [0] = "G1", "G2", "G3", "R32", "R16", "QF", "SF", "F", "done" }, 9)
		STAGE_NAME = JS.ordered({
			G1 = "Group stage · Matchday 1",
			G2 = "Group stage · Matchday 2",
			G3 = "Group stage · Matchday 3",
			R32 = "Round of 32",
			R16 = "Round of 16",
			QF = "Quarter-finals",
			SF = "Semi-finals",
			F = "Final and third-place play-off",
			done = "Tournament complete",
		}, { "G1", "G2", "G3", "R32", "R16", "QF", "SF", "F", "done" })
		RND_NAME = JS.ordered({
			R32 = "Round of 32",
			R16 = "Round of 16",
			QF = "Quarter-final",
			SF = "Semi-final",
			third = "Third-place play-off",
			final = "Final",
		}, { "R32", "R16", "QF", "SF", "third", "final" })
		Game.esc = function(s)
			return JS.m.replace(JS.String(s), JS.regex("[&<>\"']", "g"), function(c)
				return JS.at({ ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ["\""] = "&quot;", ["'"] = "&#39;" }, c)
			end)
		end
		stageFix = function(st) return Game.wc.fixtures:filter(function(f) return f.st == st end) end
		myFix = function()
			return (if JS.t(Game.wc) then stageFix(Game.wc.stage):find(function(f) return not JS.t(f.res) and (f.a == Game.wc.me or f.b == Game.wc.me) end) else Game.wc)
		end
		Game.winOf = function(f)
			local r = f.res
			return (if (r.a or NaN) > (r.b or NaN) then f.a else (if (r.b or NaN) > (r.a or NaN) then f.b else (if (r.pa or NaN) > (r.pb or NaN) then f.a else f.b)))
		end
		loseOf = function(f) return (if Game.winOf(f) == f.a then f.b else f.a) end
		rankRows = function(a)
			return a:sort(function(x, y)
				return (if JS.t(y.pts - x.pts) or JS.t(y.gf - y.ga - (x.gf - x.ga)) then (if JS.t(y.pts - x.pts) then y.pts - x.pts else y.gf - y.ga - (x.gf - x.ga)) else y.gf - x.gf)
			end)
		end
		chip = function(c)
			local k = nat(c).home
			return "<i class=\"wcChip\" style=\"background:linear-gradient(135deg," .. JS.s(Game.hexCss(k.body)) .. " 50%," .. JS.s(Game.hexCss((if k.stripe ~= nil then k.stripe else k.shorts))) .. " 50%)\"></i>"
		end
		tname = function(c) return JS.s(chip(c)) .. JS.s(Game.esc(nat(c).name)) end
	end
end
