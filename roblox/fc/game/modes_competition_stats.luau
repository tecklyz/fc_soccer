-- Made from src/modes/competition-stats.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local AS_W, AS_W_TEC, psInc, psPick, psOf, psSimSide, psTop, psNm, psName, psTxt
	-- ----- Competition stats: Golden Boot (goals), assists, Golden Glove (clean sheets) -----
	-- Your matches count what really happened; simulated matches hand goals and assists to likely players
	-- (forwards most, better OVR more), and a keeper gets a clean sheet when his team concedes nothing.
	psPick = function(c, W, ex)
		local tot = 0
		local E = JS.arr({}, 0)
		for _, k in JS.each(JS.Object.keys(W)) do
			local n = JS.num(k)
			if n == ex then
				continue
			end
			local w = JS.at(W, k) * math.max(0.1, 1 + (Game.ovrFor(c, n) - 110) / 8)
			-- starter clubs are rated below 110
			E:push(JS.arr({ [0] = n, w }, 2))
			tot += w
		end
		local r = math.random() * tot
		for _, _t1 in JS.each(E) do
			local n = _t1[0]
			local w = _t1[1]
			r -= w
			if (r or NaN) <= 0 then
				return n
			end
		end
		return JS.at(JS.at(E, 0), 0)
	end
	
	psOf = function(C)
		if not JS.t(C.ps) then
			C.ps = { g = {}, a = {}, cs = {} }
			if JS.t(C.goals) and JS.t(JS.len(JS.Object.keys(C.goals))) then
				for _, k in JS.each(JS.Object.keys(C.goals)) do
					JS.put(C.ps.g, k, JS.at(C.goals, k))
				end
				for _, f in JS.each(JS.or_(C.fixtures, JS.arr({}, 0))) do
					if JS.t(f.res) then
						f.ps = 1
					end
				end
			end
		end
		return C.ps
	end
	
	psSimSide = function(C, c, gf, ga)
		local P = psOf(C)
		local W = (if c == "TEC" then Game.LG_W_TEC else Game.LG_W)
		local A = (if c == "TEC" then AS_W_TEC else AS_W)
		for i = 0, gf - 1 do
			local sc = psPick(c, W)
			psInc(P.g, JS.s(c) .. "#" .. JS.s(sc))
			if math.random() < 0.72 then
				psInc(P.a, JS.s(c) .. "#" .. JS.s(psPick(c, A, sc)))
			end
		end
		if ga == 0 then
			psInc(P.cs, JS.s(c) .. "#1")
		end
	end
	
	Game.psSync = function(C)
		if not JS.t(C) or not JS.t(C.fixtures) then
			return
		end
		psOf(C)
		local ch = false
		for _, f in JS.each(C.fixtures) do
			if JS.t(f.res) and not JS.t(f.ps) then
				f.ps = 1
				ch = true
				psSimSide(C, f.a, f.res.a, f.res.b)
				psSimSide(C, f.b, f.res.b, f.res.a)
			end
		end
		return ch
	end
	
	Game.psRecordPlayed = function(C, f)
		local P, add, gkK, sc
		P = psOf(C)
		f.ps = 1
		add = function(abbr, n, st)
			if not JS.t(st) or not JS.t(abbr) then
				return
			end
			local k = JS.s(abbr) .. "#" .. JS.s(n)
			if JS.t(st.g) then
				psInc(P.g, k, st.g)
			end
			if JS.t(st.a) then
				psInc(P.a, k, st.a)
			end
		end
		for _, p in JS.each(Game.all) do
			add(Game.idA(p), Game.idN(p), p.st)
		end
		for _, r in JS.each(JS.or_(Game.state.retired, JS.arr({}, 0))) do
			add(r.abbr, r.n, r.st)
		end
		gkK = function(ti)
			local g = JS.at(Game.teams, ti).players:find(function(q) return q.role == "GK" end)
			return (if JS.t(g) then JS.s(Game.idA(g)) .. "#" .. JS.s(Game.idN(g)) else JS.s(JS.at(Game.teams, ti).abbr) .. "#1")
		end
		sc = Game.state.score
		if JS.at(sc, 1) == 0 then
			psInc(P.cs, gkK(0))
		end
		if JS.at(sc, 0) == 0 then
			psInc(P.cs, gkK(1))
		end
	end
	
	Game.psBoard = function(C)
		local P, col
		P = psOf(C)
		col = function(title, o, n, unit)
			local L = psTop(o, n)
			return "<div class=\"psCol\"><h3>" .. JS.s(title) .. "</h3>" .. (if JS.t(JS.len(L)) then "<ol class=\"lgSc\">" .. L:map(function(_t2)
				local k = _t2[0]
				local v = _t2[1]
				return "<li>" .. JS.s(psName(k)) .. "<b>" .. JS.s(v) .. "</b></li>"
			end):join("") .. "</ol>" else "<p class=\"sub\">None yet.</p>") .. "</div>"
		end
		return "<div class=\"psBoard\"><div class=\"kick\">Stats leaders</div><div class=\"psCols\">" .. JS.s(col("🥇 Golden Boot · goals", P.g, 10)) .. JS.s(col("🅰️ Assists", P.a, 5)) .. JS.s(col("🧤 Golden Glove · clean sheets", P.cs, 5)) .. "</div></div>"
	end
	
	Game.psAwards = function(C)
		local P, g, a, c, it
		P = psOf(C)
		g = JS.at(psTop(P.g, 1), 0)
		a = JS.at(psTop(P.a, 1), 0)
		c = JS.at(psTop(P.cs, 1), 0)
		it = function(t, x, u)
			return (if JS.t(x) then "<div class=\"award\"><small>" .. JS.s(t) .. "</small><b>" .. JS.s(Game.esc(psTxt(JS.at(x, 0)))) .. "</b><em>" .. JS.s(JS.at(x, 1)) .. " " .. JS.s(u) .. (if JS.at(x, 1) == 1 then "" else "s") .. "</em></div>" else "")
		end
		return "<div class=\"awards\">" .. JS.s(it("Golden Boot", g, "goal")) .. JS.s(it("Most assists", a, "assist")) .. JS.s(it("Golden Glove", c, "clean sheet")) .. "</div>"
	end
	
	-- runs once, after every module has its functions
	return function()
		AS_W = JS.ordered({ [10] = 5, [8] = 4, [7] = 4, [11] = 4, [6] = 2.5, [9] = 2, [2] = 1.5, [3] = 1.5, [4] = 0.5, [5] = 0.5 }, { 10, 8, 7, 11, 6, 9, 2, 3, 4, 5 })
		AS_W_TEC = JS.ordered({ [6] = 5, [10] = 5, [9] = 4, [8] = 4, [7] = 3, [4] = 2, [11] = 1.5, [3] = 1, [2] = 1, [5] = 0.5 }, { 6, 10, 9, 8, 7, 4, 11, 3, 2, 5 })
		psInc = function(o, k, n)
			if n == nil then n = 1 end
			JS.put(o, k, JS.add(JS.or_(JS.at(o, k), 0), n))
		end
		psTop = function(o, n)
			return JS.m.slice(JS.Object.entries(JS.or_(o, {})):sort(function(x, y)
				return (if JS.t(JS.at(y, 1) - JS.at(x, 1)) then JS.at(y, 1) - JS.at(x, 1) else Game.ovrFor(JS.unpack(JS.m.split(JS.at(y, 0), "#"):map(function(v, i) return (if JS.t(i) then JS.num(v) else v) end))) - Game.ovrFor(JS.unpack(JS.m.split(JS.at(x, 0), "#"):map(function(v, i) return (if JS.t(i) then JS.num(v) else v) end))))
			end), 0, n)
		end
		psNm = function(key)
			local _t3 = JS.m.split(key, "#")
			local c = _t3[0]
			local n = _t3[1]
			local nm = Game.nmOf(c, JS.num(n))
			return { c = c, n = n, nm = nm, club = JS.orf(Game.clubOf(c).short, function() return Game.clubOf(c).name end) }
		end
		psName = function(key)
			local q = psNm(key)
			return JS.s(Game.chip2(q.c)) .. "<span>" .. (if JS.t(q.nm) then JS.s(Game.esc(q.nm)) .. " " else "") .. "<small>#" .. JS.s(Game.shirtOf(q.c, JS.num(q.n))) .. " " .. JS.s(Game.esc(q.club)) .. "</small></span>"
		end
		psTxt = function(key)
			local q = psNm(key)
			return (if JS.t(q.nm) then JS.s(q.nm) .. " (" .. JS.s(q.club) .. ")" else "#" .. JS.s(Game.shirtOf(q.c, JS.num(q.n))) .. " " .. JS.s(q.club))
		end
	end
end
