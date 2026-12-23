-- Made from src/modes/league.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local LG_KEY, lgPick, lgSave, lgCodes, lgNew, lgFix, lgMine, lgScorer, lgAddGoals, lgSim, lgNextMD, lgScorerName
	local renderLG, lgPlay
	-- ----- League: a season of the 13 clubs, home and away (26 matchdays, one club rests each matchday) -----
	lgSave = function()
		local ok0, done0, val0 = pcall(function()
			if JS.t(Game.lg) then
				JS.localStorage.setItem(LG_KEY, JS.JSON.stringify(Game.lg))
			else
				JS.localStorage.setItem(LG_KEY, "null")
			end
		end)
	end
	
	-- saved as empty so the change also reaches other devices
	lgNew = function(me)
		-- round robin (circle method) with a rest slot for the odd club out; second half has home and away swapped
		local T = Game.shuffle(lgCodes())
		if JS.t(math.fmod(JS.len(T), 2)) then
			T:push(nil)
		end
		local n = JS.len(T)
		local R = JS.arr({}, 0)
		local fx = JS.arr({}, 0)
		local arr = JS.m.slice(T)
		for r = 0, n - 1 - 1 do
			local pairs = JS.arr({}, 0)
			for i = 0, n / 2 - 1 do
				local a = JS.at(arr, i)
				local b = JS.at(arr, n - 1 - i)
				if JS.t(a) and JS.t(b) then
					pairs:push((if JS.t(math.fmod(r, 2)) then JS.arr({ [0] = b, a }, 2) else JS.arr({ [0] = a, b }, 2)))
				end
			end
			R:push(pairs)
			arr = JS.m.concat(JS.arr({ [0] = JS.at(arr, 0), JS.at(arr, n - 1) }, 2), JS.m.slice(arr, 1, n - 1))
		end
		R:forEach(function(pairs, r)
			return pairs:forEach(function(_t2)
				local a = _t2[0]
				local b = _t2[1]
				fx:push({ md = JS.add(r, 1), a = a, b = b, res = nil })
				fx:push({ md = JS.add(JS.add(r, 1), n - 1), a = b, b = a, res = nil })
			end)
		end)
		Game.lg = { v = 1, me = me, fixtures = fx, md = 1, mds = 2 * (n - 1), ps = { g = {}, a = {}, cs = {} }, champion = nil }
		lgSave()
	end
	
	Game.lgTable = function()
		local T = {}
		for _, c in JS.each(lgCodes()) do
			JS.put(T, c, { c = c, p = 0, w = 0, d = 0, l = 0, gf = 0, ga = 0, pts = 0, form = JS.arr({}, 0) })
		end
		for _, f in JS.each(JS.m.slice(Game.lg.fixtures):sort(function(x, y) return x.md - y.md end)) do
			if JS.t(f.res) and JS.t(JS.at(T, f.a)) and JS.t(JS.at(T, f.b)) then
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
					A.form:push("W")
					B.form:push("L")
				elseif (r.a or NaN) < (r.b or NaN) then
					B.w += 1
					A.l += 1
					B.pts += 3
					A.form:push("L")
					B.form:push("W")
				else
					A.d += 1
					B.d += 1
					A.pts += 1
					B.pts += 1
					A.form:push("D")
					B.form:push("D")
				end
			end
		end
		return JS.Object.values(T):sort(function(x, y)
			return (if JS.t(y.pts - x.pts) or JS.t(y.gf - y.ga - (x.gf - x.ga)) or JS.t(y.gf - x.gf) then (if JS.t(y.pts - x.pts) or JS.t(y.gf - y.ga - (x.gf - x.ga)) then (if JS.t(y.pts - x.pts) then y.pts - x.pts else y.gf - y.ga - (x.gf - x.ga)) else y.gf - x.gf) else Game.clubOf(y.c).rating - Game.clubOf(x.c).rating)
		end)
	end
	
	-- simulated goals go to a likely scorer (strikers and wingers most, defenders least)
	lgScorer = function(c)
		local W = (if c == "TEC" then Game.LG_W_TEC else Game.LG_W)
		local tot = 0
		for _, k in JS.each(JS.Object.keys(W)) do
			tot = JS.add(tot, JS.at(W, k))
		end
		local r = math.random() * tot
		for _, k in JS.each(JS.Object.keys(W)) do
			r -= JS.at(W, k)
			if (r or NaN) <= 0 then
				return JS.num(k)
			end
		end
		return 9
	end
	
	lgAddGoals = function(c, n)
		for i = 0, n - 1 do
			local key = JS.s(c) .. "#" .. JS.s(lgScorer(c))
			Game.lg.goals[key] = JS.add(JS.or_(Game.lg.goals[key], 0), 1)
		end
	end
	
	lgSim = function(f) f.res = Game.uSim(f.a, f.b, false) end
	
	-- finish the current matchday (everything not played yet is simulated) and move on
	lgNextMD = function()
		for _, f in JS.each(lgFix(Game.lg.md)) do
			if not JS.t(f.res) then
				lgSim(f)
			end
		end
		Game.lg.md += 1
		if (Game.lg.md or NaN) > (Game.lg.mds or NaN) then
			Game.lg.champion = JS.at(Game.lgTable(), 0).c
		end
		lgSave()
	end
	
	renderLG = function()
		local el = Game.S_("#lgBody")
		if not JS.t(Game.lg) then
			el.innerHTML = "<div class=\"kick\">League</div><h2 class=\"wcH\">Pick your club</h2>\n      <p class=\"sub\">A full season against the other " .. JS.s(Game.CLUB_N - 1) .. " clubs, home and away: " .. JS.s(2 * (Game.CLUB_N - 1)) .. " matchdays. 3 points for a win, 1 for a draw, and a draw stays a draw. The top of the table at the end wins the league.</p>\n      <div class=\"wcGrid\" role=\"radiogroup\" aria-label=\"Club\">" .. lgCodes():map(function(c)
				return "<button type=\"button\" role=\"radio\" data-c=\"" .. JS.s(c) .. "\" aria-checked=\"" .. JS.s(c == lgPick) .. "\">" .. JS.s(Game.uName(c)) .. "</button>"
			end):join("") .. "</div>\n      " .. JS.s(Game.wcSettings()) .. "\n      <div class=\"wcBtns\"><button class=\"btn\" id=\"lgStart\" type=\"button\">Start the season with " .. JS.s(Game.esc(Game.clubOf(lgPick).name)) .. "</button><button class=\"ibtn\" id=\"lgBack\" type=\"button\">Back to menu</button></div>"
			el.querySelectorAll(".wcGrid button"):forEach(function(b)
				b.onclick = function()
					lgPick = b.dataset.c
					renderLG()
				end
				return b.onclick
			end)
			Game.S_("#lgStart").onclick = function()
				lgNew(lgPick)
				renderLG()
			end
		else
			local done, f, tab, pos, next, formCell, table, scorers, shown, last, myL, mList
			if JS.t(Game.psSync(Game.lg)) then
				lgSave()
			end
			if Game.lg.champion == Game.lg.me and not JS.t(Game.lg.cel) then
				Game.lg.cel = 1
				lgSave()
				Game.startTrophy("league", Game.lg.me, Game.clubIdx(Game.lg.me), Game.openLG)
				return
			end
			done = not not JS.t(Game.lg.champion)
			f = lgMine()
			tab = Game.lgTable()
			pos = tab:findIndex(function(r) return r.c == Game.lg.me end) + 1
			next = ""
			if done then
				next = "<div class=\"wcNext champ\"><div class=\"kick\">League champions</div><div class=\"wcBig\">" .. JS.s(Game.uName(Game.lg.champion)) .. "</div>\n      <p class=\"sub\">" .. (if Game.lg.champion == Game.lg.me then "You won the league with " .. JS.s(JS.at(tab, 0).pts) .. " points!" else "You finished " .. JS.s(Game.lgOrd(pos)) .. " with " .. JS.s(JS.at(tab, pos - 1).pts) .. " points.") .. "</p>" .. JS.s(Game.psAwards(Game.lg)) .. "</div>"
			elseif JS.t(f) then
				next = "<div class=\"wcNext\"><div class=\"kick\">Matchday " .. JS.s(Game.lg.md) .. " of " .. JS.s(Game.lg.mds) .. " · next match</div><div class=\"wcBig\">" .. JS.s(Game.uName(f.a)) .. " <span class=\"vs\">vs</span> " .. JS.s(Game.uName(f.b)) .. "</div>\n      <p class=\"sub\">You're " .. JS.s(Game.lgOrd(pos)) .. " in the table. " .. (if f.a == Game.lg.me then "Home game." else "Away game.") .. "</p>\n      <div class=\"wcBtns\"><button class=\"btn\" id=\"lgPlay\" type=\"button\">Play match</button><button class=\"ibtn\" id=\"lgSimMine\" type=\"button\">Simulate my match</button></div></div>"
			else
				next = "<div class=\"wcNext\"><div class=\"kick\">Matchday " .. JS.s(Game.lg.md) .. " of " .. JS.s(Game.lg.mds) .. "</div><p class=\"sub\">" .. JS.s(Game.esc(Game.clubOf(Game.lg.me).name)) .. " rest this matchday.</p>\n      <div class=\"wcBtns\"><button class=\"btn\" id=\"lgSimMD\" type=\"button\">Simulate matchday " .. JS.s(Game.lg.md) .. "</button></div></div>"
			end
			formCell = function(r)
				return JS.m.slice(r.form, -5):map(function(x) return "<i class=\"lgF " .. JS.s(x) .. "\">" .. JS.s(x) .. "</i>" end):join("")
			end
			table = "<div class=\"uclTab\"><table class=\"wct\"><caption>League table</caption><thead><tr><th>#</th><th>Club</th><th>P</th><th>W</th><th>D</th><th>L</th><th>GD</th><th>Pts</th><th class=\"fmH\">Form</th></tr></thead><tbody>" .. tab:map(function(r, i)
				return "<tr class=\"" .. (if r.c == Game.lg.me then "me " else "") .. (if i == 0 then "q" else "") .. "\"><td>" .. JS.s(JS.add(i, 1)) .. "</td><td>" .. JS.s(Game.uName(r.c)) .. "</td><td>" .. JS.s(r.p) .. "</td><td>" .. JS.s(r.w) .. "</td><td>" .. JS.s(r.d) .. "</td><td>" .. JS.s(r.l) .. "</td><td>" .. (if r.gf - r.ga > 0 then "+" else "") .. JS.s(r.gf - r.ga) .. "</td><td><b>" .. JS.s(r.pts) .. "</b></td><td class=\"fmC\">" .. JS.s(formCell(r)) .. "</td></tr>"
			end):join("") .. "</tbody></table></div>"
			scorers = ""
			shown = (if done then Game.lg.mds else math.max(1, Game.lg.md - 1))
			last = lgFix(shown):filter(function(x) return x.res end)
			myL = Game.lg.fixtures:filter(function(x) return x.a == Game.lg.me or x.b == Game.lg.me end):sort(function(x, y) return x.md - y.md end)
			mList = function(L)
				return L:map(function(x)
					return "<li class=\"" .. (if x.a == Game.lg.me or x.b == Game.lg.me then "me" else "") .. "\"><span>" .. JS.s(Game.uName(x.a)) .. "</span><b>" .. (if JS.t(x.res) then JS.s(x.res.a) .. " – " .. JS.s(x.res.b) else "<em>MD " .. JS.s(x.md) .. "</em> v") .. "</b><span>" .. JS.s(Game.uName(x.b)) .. "</span></li>"
				end):join("")
			end
			el.innerHTML = "<div class=\"kick\">League · " .. JS.s(Game.uName(Game.lg.me)) .. "</div><h2 class=\"wcH\">" .. (if done then "Season complete" else "Matchday " .. JS.s(Game.lg.md) .. " of " .. JS.s(Game.lg.mds)) .. "</h2>" .. JS.s(next) .. "\n      <div class=\"wcCols\"><div>" .. table .. scorers .. "</div>\n      <div>" .. (if JS.t(JS.len(last)) then "<h3>Matchday " .. JS.s(shown) .. " results</h3><ul class=\"wcFix\">" .. JS.s(mList(last)) .. "</ul>" else "") .. "<h3>Your season</h3><ul class=\"wcFix\">" .. JS.s(mList(myL)) .. "</ul></div></div>\n      " .. JS.s(Game.psBoard(Game.lg)) .. "\n      " .. JS.s((if done then "" else Game.wcSettings())) .. "\n      <div class=\"wcBtns\">" .. (if done then "" else "<button class=\"ibtn\" id=\"lgSimAll\" type=\"button\">Simulate the rest of the season</button>") .. "<button class=\"ibtn\" id=\"lgBack\" type=\"button\">Back to menu</button><button class=\"ibtn\" id=\"lgQuit\" type=\"button\">" .. (if done then "New season" else "Abandon season") .. "</button></div>"
			if JS.t(Game.S_("#lgPlay")) then
				Game.S_("#lgPlay").onclick = lgPlay
			end
			if JS.t(Game.S_("#lgSimMine")) then
				Game.S_("#lgSimMine").onclick = function()
					lgNextMD()
					renderLG()
				end
			end
			if JS.t(Game.S_("#lgSimMD")) then
				Game.S_("#lgSimMD").onclick = function()
					lgNextMD()
					renderLG()
				end
			end
			if JS.t(Game.S_("#lgSimAll")) then
				Game.S_("#lgSimAll").onclick = function()
					local q = Game.S_("#lgSimAll")
					if not JS.t(q.dataset.sure) then
						q.dataset.sure = "1"
						q.textContent = "Tap again to simulate every match left"
						return
					end
					while not JS.t(Game.lg.champion) do
						lgNextMD()
					end
					renderLG()
				end
			end
			Game.S_("#lgQuit").onclick = function()
				local q = Game.S_("#lgQuit")
				if done or JS.t(q.dataset.sure) then
					Game.lg = nil
					lgSave()
					renderLG()
				else
					q.dataset.sure = "1"
					q.textContent = "Tap again to abandon"
				end
			end
		end
		Game.S_("#lgBack").onclick = function()
			Game.show("#lgOv", false)
			Game.toHome("")
		end
		el.querySelectorAll(".wcSet .seg"):forEach(function(seg)
			return seg.querySelectorAll("button"):forEach(function(b)
				b.onclick = function()
					local k = seg.dataset.k
					JS.put(Game.state, k, (if k == "matchLen" then JS.num(b.dataset.v) else b.dataset.v))
					JS.document.querySelectorAll("#" .. (if k == "diff" then "diffSeg" else "lenSeg") .. " button"):forEach(function(o) return o.setAttribute("aria-pressed", JS.String(o.dataset.v == b.dataset.v)) end)
					renderLG()
				end
				return b.onclick
			end)
		end)
	end
	
	Game.openLG = function()
		Game.toMenu()
		Game.show("#menu", false)
		Game.show("#lgOv", true)
		-- the page was closed on the full-time screen: that match is already saved, so move on instead of offering it again
		local f = (if JS.t(Game.lg) and not JS.t(Game.lg.champion) then lgMine() else (if JS.t(Game.lg) then not JS.t(Game.lg.champion) else Game.lg))
		if JS.t(f) and JS.t(f.res) then
			lgNextMD()
		end
		renderLG()
		Game.S_("#lgOv").scrollTop = 0
	end
	
	lgPlay = function()
		local f = lgMine()
		if not JS.t(f) then
			return
		end
		local opp = (if f.a == Game.lg.me then f.b else f.a)
		Game.setWcSavedPick(JS.arr({ [0] = JS.at(Game.pickIdx, 0), JS.at(Game.pickIdx, 1) }, 2))
		JS.put(Game.pickIdx, 0, Game.clubIdx(Game.lg.me))
		JS.put(Game.pickIdx, 1, Game.clubIdx(opp))
		Game.setMatchup(false)
		Game.lgPlaying = { f = f, sc = JS.arr({}, 0) }
		Game.show("#lgOv", false)
		Game.setWcSavedLen((if JS.t(Game.wcSavedLen) then Game.wcSavedLen else Game.state.matchLen))
		Game.state.matchLen = 60
		Game.startMatch(false)
		Game.updateBoard()
		Game.banner("Matchday " .. JS.s(f.md), JS.s(Game.clubOf(Game.lg.me).name) .. " vs " .. JS.s(Game.clubOf(opp).name), "l", 2.4)
	end
	
	Game.lgRecord = function()
		local f = Game.lgPlaying.f
		local s = Game.state.score
		local meA = f.a == Game.lg.me
		f.res = (if meA then { a = JS.at(s, 0), b = JS.at(s, 1) } else { a = JS.at(s, 1), b = JS.at(s, 0) })
		Game.psRecordPlayed(Game.lg, f)
		Game.lgPlaying.done = true
		lgSave()
		Game.S_("#endLine").textContent = "Matchday " .. JS.s(f.md) .. " of " .. JS.s(Game.lg.mds) .. ". The rest of the matchday is played when you go back."
		Game.S_("#againBtn").textContent = "Back to the league"
		Game.S_("#menuBtn").textContent = "Main menu"
	end
	
	Game.lgFinish = function(toMain)
		local p = Game.lgPlaying
		Game.lgPlaying = nil
		if JS.t(p) and JS.t(p.done) and JS.t(Game.lg) and not JS.t(Game.lg.champion) then
			lgNextMD()
		end
		Game.wcRestorePick()
		if JS.t(toMain) then
			Game.toHome("")
		else
			Game.openLG()
		end
	end
	
	Game.lgCancel = function()
		Game.lgPlaying = nil
		Game.wcRestorePick()
	end
	
	-- runs once, after every module has its functions
	return function()
		LG_KEY = Game.AK("fcfifa-league")
		Game.lg = nil
		local ok2, done2, val2 = pcall(function()
			local sv = JS.JSON.parse(JS.or_(JS.localStorage.getItem(LG_KEY), "null"))
			if JS.t(sv) and sv.v == 1 and JS.Array.isArray(sv.fixtures) and not sv.fixtures:some(function(f) return f.a == "TEC" or f.b == "TEC" end) then
				Game.lg = sv
			end
		end)
		lgPick = "RMA"
		Game.lgPlaying = nil
		lgCodes = function() return JS.m.slice(Game.CLUBS, 0, Game.CLUB_N):map(function(c) return c.abbr end) end
		lgFix = function(md) return Game.lg.fixtures:filter(function(f) return f.md == md end) end
		lgMine = function()
			return (if JS.t(Game.lg) and (Game.lg.md or NaN) <= (Game.lg.mds or NaN) then JS.or_(lgFix(Game.lg.md):find(function(f) return f.a == Game.lg.me or f.b == Game.lg.me end), nil) else nil)
		end
		Game.LG_W = JS.ordered({ [9] = 6, [7] = 4, [11] = 4, [10] = 4, [8] = 2, [6] = 1.2, [4] = 0.6, [5] = 0.6, [2] = 0.4, [3] = 0.4 }, { 9, 7, 11, 10, 8, 6, 4, 5, 2, 3 })
		Game.LG_W_TEC = JS.ordered({ [7] = 6, [10] = 4, [9] = 4, [6] = 4, [8] = 2, [4] = 1.2, [5] = 0.6, [3] = 0.6, [2] = 0.4, [11] = 0.4 }, { 7, 10, 9, 6, 8, 4, 5, 3, 2, 11 })
		Game.lgOrd = function(n)
			return JS.add(n, JS.or_(JS.at(JS.arr({ [0] = "th", "st", "nd", "rd" }, 4), (if math.fmod(n, 100) > 10 and math.fmod(n, 100) < 14 then 0 else math.fmod(n, 10))), "th"))
		end
		lgScorerName = function(key)
			local _t4 = JS.m.split(key, "#")
			local c = _t4[0]
			local nm = _t4[1]
			local nmTxt = Game.nmOf(c, nm)
			return JS.s(Game.chip2(c)) .. "<span>" .. (if JS.t(nmTxt) then JS.s(Game.esc(nmTxt)) .. " " else "") .. "<small>#" .. JS.s(nm) .. " " .. JS.s(Game.esc(JS.orf(Game.clubOf(c).short, function() return Game.clubOf(c).name end))) .. "</small></span>"
		end
	end
end
