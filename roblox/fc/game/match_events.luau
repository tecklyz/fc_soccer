-- Made from src/match/events.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local evMin, potmPick
	-- ----- Match events and Player of the Match -----
	Game.statsReset = function()
		for _, p in JS.each(Game.all) do
			p.st = { g = 0, a = 0, sh = 0, tk = 0, sv = 0, sk = 0, fo = 0, y = 0, r = 0 }
		end
		Game.state.events = JS.arr({}, 0)
		JS.setLen(Game.CLIPS, 0)
		Game.state.retired = JS.arr({}, 0)
		Game.state.passFrom = nil
		Game.state.assistFor = nil
		Game.state.summary = nil
	end
	
	Game.evPush = function(e)
		if not JS.t(Game.state.events) then
			Game.state.events = JS.arr({}, 0)
		end
		e.m = evMin()
		Game.state.events:push(e)
		return JS.len(Game.state.events) - 1
	end
	
	-- a pass from a teammate that the scorer then finishes counts as an assist
	Game.passNote = function(p)
		local f = Game.state.passFrom
		Game.state.assistFor = (if JS.t(f) and f ~= p and f.team == p.team and Game.state.time - JS.or_(Game.state.passT, 0) < 6 then { by = f, to = p, t = Game.state.time } else (if JS.t(f) and f.team ~= p.team then nil else Game.state.assistFor))
		if JS.t(f) and f.team ~= p.team then
			Game.state.passFrom = nil
		end
	end
	
	-- intercepted
	Game.svInc = function(i)
		local q = Game.all[JS.key(i)]
		if JS.t(q) and JS.t(q.st) then
			q.st.sv += 1
		end
	end
	
	potmPick = function()
		local a, b, pe, won, conc, C, best, s, bits, pl
		local _t1 = Game.state.score
		a = _t1[0]
		b = _t1[1]
		pe = Game.state.pens
		won = (if JS.t(pe) then (if (pe[0] or NaN) > (pe[1] or NaN) then 0 else 1) else (if (a or NaN) > (b or NaN) then 0 else (if (a or NaN) < (b or NaN) then 1 else -1)))
		conc = JS.arr({ [0] = b, a }, 2)
		C = JS.arr({}, 0)
		for _, p in JS.each(Game.all) do
			C:push({ t = p.team, abbr = Game.idA(p), n = Game.idN(p), nm = Game.pname(p), role = p.role, st = JS.or_(p.st, {}) })
		end
		for _, r in JS.each(JS.or_(Game.state.retired, JS.arr({}, 0))) do
			C:push(r)
		end
		best = nil
		for _, c in JS.each(C) do
			local s = c.st
			local r = 6 + JS.or_(s.g, 0) * 1.3 + JS.or_(s.a, 0) * 0.8 + JS.or_(s.sh, 0) * 0.15 + JS.or_(s.tk, 0) * 0.18 + JS.or_(s.sv, 0) * 0.45 + JS.or_(s.sk, 0) * 0.06 - JS.or_(s.fo, 0) * 0.12 - JS.or_(s.y, 0) * 0.5 - JS.or_(s.r, 0) * 2
			r += (if won == c.t then 0.5 else (if won < 0 then 0.15 else 0))
			if conc[JS.key(c.t)] == 0 then
				r += (if c.role == "GK" then 0.9 else (if c.role == "DEF" then 0.4 else 0))
			end
			r += math.random() * 0.25
			c.rating = JS.round(Game.clamp(r, 4.5, 10) * 10) / 10
			if not JS.t(best) or (c.rating or NaN) > (best.rating or NaN) then
				best = c
			end
		end
		s = best.st
		bits = JS.arr({}, 0)
		pl = function(n, w)
			return (if (n or NaN) > 0 then JS.s(n) .. " " .. JS.s(w) .. (if (n or NaN) > 1 then (if JS.m.endsWith(w, "s") then "es" else "s") else "") else nil)
		end
		for _, x in JS.each(JS.arr({ [0] = pl(s.g, "goal"), pl(s.a, "assist"), (if best.role == "GK" then pl(s.sv, "save") else nil), pl(s.sh, "shot"), pl(s.tk, "tackle"), (pl(s.sk, "skill move")) }, 6)) do
			if JS.t(x) then
				bits:push(x)
			end
		end
		if best.role == "GK" and conc[JS.key(best.t)] == 0 then
			bits:unshift("Clean sheet")
		end
		best.line = JS.or_(JS.m.slice(bits, 0, 4):join(" · "), "A solid all-round game")
		return best
	end
	
	Game.buildSummary = function()
		if JS.t(Game.state.pensOnly) then
			return nil
		end
		local pm = potmPick()
		return {
			pm = { t = pm.t, abbr = pm.abbr, n = pm.n, nm = pm.nm, role = pm.role, rating = pm.rating, line = pm.line },
			ev = JS.m.slice(JS.or_(Game.state.events, JS.arr({}, 0)), 0, 40),
		}
	end
	
	Game.renderSummary = function(S)
		local box, ul, pm, T, k, rl, nm, who, gi, rows
		box = Game.S_("#potm")
		ul = Game.S_("#endEvents")
		if not JS.t(S) then
			box.hidden = true
			ul.hidden = true
			return
		end
		pm = S.pm
		T = (if JS.t(Game.teams[JS.key(pm.t)]) then Game.teams[JS.key(pm.t)] else Game.teams[0])
		k = (if JS.t(T.kitDef) then T.kitDef else { body = 0x333333, num = "#fff" })
		rl = JS.or_(({ GK = "Goalkeeper", DEF = "Defender", MID = "Midfielder", FWD = "Forward" })[JS.key(pm.role)], "")
		nm = JS.or_(JS.orf(Game.nmOf(pm.abbr, pm.n), function() return pm.nm end), "")
		box.innerHTML = "<div class=\"kick\">Player of the Match</div><div class=\"pm\"><i class=\"shirt\" style=\"background:" .. JS.s(Game.hexCss(k.body)) .. ";color:" .. JS.s(JS.or_(k.num, "#fff")) .. "\">" .. JS.s(pm.n) .. "</i><div><b>" .. JS.s((if JS.t(nm) then Game.esc(nm) else "Number " .. JS.s(pm.n))) .. "</b><span>" .. JS.s(Game.esc((if JS.t(T.full) then T.full else T.name))) .. " · " .. JS.s(rl) .. "</span></div><em>" .. JS.m.toFixed(pm.rating, 1) .. "</em></div><p>" .. JS.s(Game.esc(pm.line)) .. "</p>"
		box.hidden = false
		who = function(e, n, nm)
			local ab = (if JS.t(Game.teams[JS.key(e.t)]) then Game.teams[JS.key(e.t)].abbr else Game.teams[JS.key(e.t)])
			local x = JS.or_((if JS.t(nm) then nm else Game.nmOf(ab, n)), "")
			return "#" .. JS.s(n) .. (if JS.t(x) then " " .. JS.s(Game.esc(x)) else "")
		end
		gi = -1
		rows = JS.or_(S.ev, JS.arr({}, 0)):map(function(e)
			local side = (if e.t == 0 then "h" else "a")
			local mn = JS.s(e.m) .. "'"
			local ic = ""
			local tx = ""
			local wb = ""
			if e.ty == "g" or e.ty == "og" then
				gi += 1
				if JS.t(Game.CLIPS[JS.key(gi)]) then
					wb = "<button class=\"watch\" type=\"button\" data-gi=\"" .. JS.s(gi) .. "\">▶ Watch</button>"
				end
			end
			if e.ty == "g" then
				ic = "⚽"
				tx = JS.s(who(e, e.n, e.nm)) .. (if e.kind == "pen" then " <small>(pen)</small>" else (if e.kind == "fk" then " <small>(free kick)</small>" else (if e.kind == "header" then " <small>(header)</small>" else ""))) .. (if JS.t(e.as) then "<br><small>assist " .. JS.s(who(e, e.as.n, e.as.nm)) .. "</small>" else "")
			elseif e.ty == "og" then
				ic = "⚽"
				tx = "Own goal <small>(" .. JS.s(Game.esc(JS.or_(JS.or_(Game.teams[1 - e.t], {}).name, ""))) .. ")</small>"
			elseif e.ty == "y" then
				ic = "<i class=\"yc\"></i>"
				tx = JS.s(who(e, e.n, e.nm)) .. (if JS.t(e.hand) then " <small>(handball)</small>" else (if JS.t(e.dive) then " <small>(dive)</small>" else ""))
			elseif e.ty == "2y" then
				ic = "<i class=\"yc y2\"></i>"
				tx = JS.s(who(e, e.n, e.nm)) .. " <small>(second yellow)</small>"
			elseif e.ty == "r" then
				ic = "<i class=\"rc\"></i>"
				tx = who(e, e.n, e.nm)
			elseif e.ty == "sub" then
				ic = "⇅"
				tx = JS.s(who(e, e.on, e.onNm)) .. " on<br><small>" .. JS.s(who(e, e.off, e.offNm)) .. " off</small>"
			else
				return ""
			end
			return "<li class=\"" .. side .. (if JS.t(e.dis) then " dis" else "") .. "\"><span class=\"mn\">" .. mn .. "</span><span class=\"ic\">" .. JS.s(ic) .. "</span><span class=\"tx\">" .. JS.s(tx) .. (if JS.t(e.dis) then "<span class=\"why\">VAR: " .. JS.s(Game.esc(e.dis)) .. "</span>" else "") .. JS.s(wb) .. "</span></li>"
		end):join("")
		ul.innerHTML = JS.or_(rows, "<li class=\"h\"><span class=\"mn\"></span><span class=\"ic\"></span><span class=\"tx\"><small>No goals or cards</small></span></li>")
		ul.hidden = false
	end
	
	-- runs once, after every module has its functions
	return function()
		evMin = function()
			local ok1, done1, val1 = pcall(function()
				return true, Game.matchMinute()
			end)
			if not ok1 then
				local e = { message = done1 }
				return 0
			end
			if ok1 and done1 then return val1 end
		end
		Game.evWho = function(p) return { n = Game.shirtN(p.num), nm = Game.pname(p) } end
		Game.S_("#endEvents").addEventListener("click", function(e)
			local b = e.target.closest(".watch")
			if JS.t(b) then
				Game.watchGoal(JS.num(b.dataset.gi))
			end
		end)
	end
end
