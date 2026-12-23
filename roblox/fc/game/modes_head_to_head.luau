-- Made from src/modes/head-to-head.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local H2H_KEY, h2h, h2hSave, H2H_DIVS, H2H_T, H2H_STEP, h2hTier, h2hDivStart, h2hOppBase, h2hDiff, myTeamOvr, renderH2H
	local H2H_PREFIX, H2H_SLOTS, H2H_WAIT, h2hFind, h2hSlot, h2hJoin, h2hSaveState, h2hPending, h2hLink, h2hStartAI
	-- ----- Head to Head: ranked 2-minute matches with your own club -----
	-- Amateur III ≈ 86 … FC Champion ≈ 128
	Game.openH2H = function()
		Game.toMenu()
		Game.show("#menu", false)
		Game.show("#h2hOv", true)
		renderH2H()
		Game.S_("#h2hOv").scrollTop = 0
	end
	
	renderH2H = function()
		local el = Game.S_("#h2hBody")
		local t = h2hTier(h2h.pts)
		local T = JS.at(H2H_T, t)
		local nx = JS.at(H2H_T, JS.add(t, 1))
		local into = h2h.pts - t * H2H_STEP
		local pct = (if JS.t(nx) then math.min(100, into / H2H_STEP * 100) else 100)
		local mine = Game.draftInv.myClub
		local rec = JS.m.slice(h2h.recent, 0, 8):map(function(r)
			return "<li><i class=\"h2r " .. JS.s(r.r) .. "\">" .. JS.s(r.r) .. "</i><b>" .. JS.s(r.gf) .. "–" .. JS.s(r.ga) .. "</b><span>" .. JS.s(Game.esc(r.opp)) .. "</span><em>" .. (if (r.d or NaN) >= 0 then "+" else "") .. JS.s(r.d) .. "</em></li>"
		end):join("")
		el.innerHTML = "<div class=\"kick\">Football Centre</div><h2 class=\"wcH\">Head to Head</h2>\n    <div class=\"h2hTop\"><div class=\"h2hBadge\" style=\"--c:" .. JS.s(T.col) .. "\"><small>Division</small><b>" .. JS.s(Game.esc(T.name)) .. "</b></div>\n      <div class=\"h2hProg\"><div class=\"sub\">" .. (if JS.t(nx) then JS.s(into) .. " / " .. JS.s(H2H_STEP) .. " points to <b>" .. JS.s(Game.esc(nx.name)) .. "</b>" else JS.s(h2h.pts - t * H2H_STEP) .. " points above the top") .. "</div><div class=\"h2hBar\"><i style=\"width:" .. JS.m.toFixed(pct, 1) .. "%;background:" .. JS.s(T.col) .. "\"></i></div>\n        <div class=\"h2hStats\"><span><b>" .. JS.s(h2h.w) .. "</b> W</span><span><b>" .. JS.s(h2h.d) .. "</b> D</span><span><b>" .. JS.s(h2h.l) .. "</b> L</span><span>🔥 <b>" .. JS.s(h2h.streak) .. "</b> streak</span>" .. (if JS.t(mine) then "<span>Team OVR <b>" .. JS.s(myTeamOvr()) .. "</b></span>" else "") .. "</div></div></div>\n    " .. (if JS.t(mine) then "<button type=\"button\" class=\"btn h2hFind\" id=\"h2hGo\">Find match</button>\n      <p class=\"sub\" style=\"text-align:center;margin:6px 0 0\">You play with your own club (" .. JS.s(Game.esc(Game.clubOf(mine).name)) .. "). 2-minute matches. Against another player both clubs use their standard squads and ratings, so it's a fair match; against the AI you use your own lineup, draft cards and upgrades. If no other player is found in 5 seconds you play the AI, and AI clubs get stronger as you climb.</p>" else "<p class=\"clubMsg\">Pick your starter club in My Club first: Head to Head is played with your own club.</p><button type=\"button\" class=\"btn\" id=\"h2hClub\">Go to My Club</button>") .. "\n    <div class=\"h2hCols\"><div><h3>Recent matches</h3>" .. (if JS.t(rec) then "<ul class=\"h2hRec\">" .. rec .. "</ul>" else "<p class=\"sub\">No matches yet.</p>") .. "</div>\n      <div><h3>Points</h3><ul class=\"h2hRules\"><li>Win: <b>+30</b>, plus up to +15 on a win streak</li><li>Draw: <b>+10</b></li><li>Loss: <b>−10</b> in Amateur and Semi-Pro (you can't drop out of them), <b>−20</b> from Pro up</li><li>Each tier is " .. JS.s(H2H_STEP) .. " points. First time in a new division: bonus draft tokens</li></ul></div></div>\n    <div class=\"wcBtns\">" .. (if JS.t(mine) then "<button class=\"ibtn\" id=\"h2hClub2\" type=\"button\">My Club</button>" else "") .. "<button class=\"ibtn\" id=\"h2hBack\" type=\"button\">Back to menu</button></div>"
		if JS.t(Game.S_("#h2hGo")) then
			Game.S_("#h2hGo").onclick = h2hFind
		end
		if JS.t(Game.S_("#h2hClub")) then
			Game.S_("#h2hClub").onclick = function()
				Game.show("#h2hOv", false)
				Game.openClub()
			end
		end
		if JS.t(Game.S_("#h2hClub2")) then
			Game.S_("#h2hClub2").onclick = function()
				Game.show("#h2hOv", false)
				Game.openClub()
			end
		end
		Game.S_("#h2hBack").onclick = function()
			Game.show("#h2hOv", false)
			Game.toHome("")
		end
	end
	
	-- --- matchmaking: try to meet another player through the PeerJS broker for 5 seconds, otherwise play the AI ---
	h2hFind = function()
		local S, tick
		if not JS.t(Game.draftInv.myClub) or JS.t(Game.h2hS) or JS.t(Game.net.on) then
			return
		end
		Game.sfx.init()
		Game.show("#h2hOv", false)
		S = (function()
			Game.h2hS = { t0 = JS.performance.now(), peers = JS.arr({}, 0), done = false }
			return Game.h2hS
		end)()
		Game.S_("#searchKick").textContent = "Head to Head"
		Game.S_("#searchMsg").textContent = "Searching for an opponent…"
		Game.S_(".sbar").hidden = false
		Game.show("#copyCode", false)
		Game.show("#searchOv", true)
		tick = function()
			if JS.t(S.done) then
				return
			end
			local e = JS.performance.now() - S.t0
			Game.S_("#searchCount").textContent = math.max(0, math.ceil((H2H_WAIT - e) / 1000))
			Game.S_("#searchBar").style.width = JS.s(math.min(100, e / H2H_WAIT * 100)) .. "%"
			if e >= (H2H_WAIT or NaN) then
				Game.h2hStopSearch()
				Game.S_("#searchMsg").textContent = "No player found. Playing the AI."
				JS.setTimeout(h2hStartAI, 500)
				return
			end
			S.timer = JS.setTimeout(tick, 100)
		end
		tick()
		local ok0, done0, val0 = pcall(function()
			if JS.t(Game.Peer) then
				h2hSlot(0)
			end
		end)
	end
	
	h2hSlot = function(k)
		local S = Game.h2hS
		if not JS.t(S) or JS.t(S.done) or (k or NaN) >= (H2H_SLOTS or NaN) then
			return
		end
		local peer
		local ok1, done1, val1 = pcall(function()
			peer = Game.Peer.new(JS.add(H2H_PREFIX, k), { debug = 0 })
		end)
		if not ok1 then
			local e = { message = done1 }
			return
		end
		S.peers:push(peer)
		peer.on("connection", function(conn)
			if JS.t(S.done) or JS.t(Game.net.on) then
				local ok2, done2, val2 = pcall(function()
					conn.close()
				end)
				return
			end
			conn.on("open", function() return h2hLink(conn, peer, true) end)
		end)
		peer.on("error", function(e)
			if JS.t(S.done) then
				return
			end
			if JS.t(e) and e.type == "unavailable-id" then
				local ok3, done3, val3 = pcall(function()
					peer.destroy()
				end)
				h2hJoin(k)
			end
		end)
	end
	
	h2hJoin = function(k)
		local S, peer, moved, next, tm
		S = Game.h2hS
		if not JS.t(S) or JS.t(S.done) then
			return
		end
		peer = nil
		local ok4, done4, val4 = pcall(function()
			peer = Game.Peer.new({ debug = 0 })
		end)
		if not ok4 then
			local e = { message = done4 }
			return
		end
		S.peers:push(peer)
		moved = false
		next = function()
			if JS.t(moved) or JS.t(S.done) then
				return
			end
			moved = true
			local ok5, done5, val5 = pcall(function()
				peer.destroy()
			end)
			h2hSlot(JS.add(k, 1))
		end
		tm = JS.setTimeout(next, 1500)
		peer.on("error", next)
		peer.on("open", function()
			if JS.t(S.done) or JS.t(moved) then
				return
			end
			local conn = peer.connect(JS.add(H2H_PREFIX, k), { reliable = true, serialization = "json" })
			conn.on("open", function()
				if JS.t(S.done) or JS.t(moved) then
					return
				end
				JS.clearTimeout(tm)
				h2hLink(conn, peer, false)
			end)
			conn.on("error", next)
		end)
	end
	
	Game.h2hStopSearch = function(keep)
		local S = Game.h2hS
		if not JS.t(S) then
			return
		end
		S.done = true
		JS.clearTimeout(S.timer)
		for _, p in JS.each(S.peers) do
			if p ~= keep then
				local ok6, done6, val6 = pcall(function()
					p.destroy()
				end)
			end
		end
		Game.h2hS = nil
		Game.show("#searchOv", false)
	end
	
	h2hSaveState = function()
		return {
			pick = JS.arr({ [0] = JS.at(Game.pickIdx, 0), JS.at(Game.pickIdx, 1) }, 2),
			form = JS.arr({ [0] = JS.at(Game.formIdx, 0), JS.at(Game.formIdx, 1) }, 2),
			diff = Game.state.diff,
			len = Game.state.matchLen,
		}
	end
	
	-- connected to an opponent, but their game hasn't answered yet
	Game.h2hDropLink = function(P)
		if P == nil then P = h2hPending end
		if not JS.t(P) or P ~= h2hPending then
			return false
		end
		h2hPending = nil
		JS.clearTimeout(P.timer)
		P.L.leave()
		Game.h2hRestore(Game.h2hPlaying)
		Game.h2hPlaying = nil
		Game.show("#searchOv", false)
		return true
	end
	
	-- closing or reloading the page during an online match counts as leaving it, the same as quitting
	h2hLink = function(conn, peer, host)
		if not JS.t(Game.h2hS) or JS.t(Game.net.on) then
			local ok7, done7, val7 = pcall(function()
				conn.close()
			end)
			return
		end
		Game.h2hStopSearch(peer)
		Game.h2hPlaying = { online = true, saved = h2hSaveState(), opp = "Online player" }
		JS.put(Game.pickIdx, 0, Game.clubIdx(Game.draftInv.myClub))
		Game.state.matchLen = 120
		local L = Game.makeLink(conn, peer)
		Game.S_("#searchMsg").textContent = "Opponent found. Starting the match…"
		Game.show("#searchOv", true)
		-- the opponent can vanish before the match starts: then play the AI instead of waiting forever
		local P = (function()
			h2hPending = {
				L = L,
				timer = JS.setTimeout(function() return JS.andf(Game.h2hDropLink(Game.P), function() return h2hStartAI() end) end, 4000),
			}
			return h2hPending
		end)()
		L.onHello = function(h)
			if h2hPending ~= P then
				return
			end
			h2hPending = nil
			JS.clearTimeout(P.timer)
			Game.beginRoomMatch(L, host, JS.Object.assign({}, h, { len = 120 }))
		end
		L.presence(Game.helloMsg())
	end
	
	h2hStartAI = function()
		if JS.t(Game.net.on) then
			return
		end
		local t = h2hTier(h2h.pts)
		local mine = Game.draftInv.myClub
		local C = JS.m.slice(Game.CLUBS, 0, Game.CLUB_N):filter(function(c) return c.abbr ~= mine end)
		local oc = JS.at(C, math.floor(math.random() * JS.len(C)))
		Game.setH2hOpp({
			abbr = oc.abbr,
			base = h2hOppBase(t),
			seed = math.floor(math.random() * 1000000),
			name = "Manager" .. JS.s(1000 + math.floor(math.random() * 9000)),
		})
		Game.h2hPlaying = { online = false, saved = h2hSaveState(), opp = Game.h2hOpp.name }
		JS.put(Game.pickIdx, 0, Game.clubIdx(mine))
		JS.put(Game.pickIdx, 1, Game.clubIdx(oc.abbr))
		JS.put(Game.formIdx, 1, math.floor(math.random() * JS.len(Game.FORMATIONS)))
		Game.state.diff = h2hDiff(t)
		Game.state.matchLen = 120
		Game.setMatchup(false)
		Game.applyFormation(0)
		Game.applyFormation(1)
		Game.startMatch(false)
		local o = 0
		for _, p in JS.each(JS.at(Game.teams, 1).players) do
			o = JS.add(o, Game.ovrFor(oc.abbr, p.num))
		end
		o = JS.round(o / JS.len(JS.at(Game.teams, 1).players))
		Game.banner("Head to Head", JS.s(Game.h2hOpp.name) .. " (" .. JS.s(oc.name) .. ") · OVR " .. JS.s(o), "l", 2.8)
	end
	
	Game.h2hApply = function(res, gf, ga, opp, online)
		local t0 = h2hTier(h2h.pts)
		local div = JS.at(H2H_T, t0).div
		local d
		if res == "W" then
			h2h.streak = math.max(0, h2h.streak) + 1
			d = 30 + math.min(15, 5 * (h2h.streak - 1))
			h2h.w += 1
		elseif res == "D" then
			h2h.streak = 0
			d = 10
			h2h.d += 1
		else
			h2h.streak = 0
			d = (if (div or NaN) < 2 then -10 else -20)
			h2h.l += 1
		end
		local pts = math.max(0, JS.add(h2h.pts, d))
		if (div or NaN) < 2 then
			pts = math.max(pts, h2hDivStart(div))
		end
		d = pts - h2h.pts
		h2h.pts = pts
		local t1 = h2hTier(pts)
		local msg = (if (t1 or NaN) > (t0 or NaN) then " Promoted to " .. JS.s(JS.at(H2H_T, t1).name) .. "!" else (if (t1 or NaN) < (t0 or NaN) then " Relegated to " .. JS.s(JS.at(H2H_T, t1).name) .. "." else ""))
		if (t1 or NaN) > (h2h.best or NaN) then
			for t = JS.add(h2h.best, 1), t1 do
				if t == h2hDivStart(JS.at(H2H_T, t).div) / H2H_STEP then
					local b = 10 * JS.add(JS.at(H2H_T, t).div, 1)
					Game.drTokens(b, "division")
					msg ..= " New division bonus: +" .. JS.s(b) .. " draft tokens."
				end
			end
			h2h.best = t1
		end
		if res == "W" then
			Game.drTokens(3, "win")
		end
		h2h.recent:unshift({ r = res, gf = gf, ga = ga, opp = opp, d = d, on = not not JS.t(online) })
		h2h.recent = JS.m.slice(h2h.recent, 0, 20)
		h2hSave()
		return { d = d, msg = msg }
	end
	
	Game.h2hRecord = function()
		local P = Game.h2hPlaying
		if not JS.t(P) or JS.t(P.done) then
			return
		end
		P.done = true
		local me = (if JS.t(Game.net.on) then Game.net.me else 0)
		local s = Game.state.score
		local gf = JS.at(s, me)
		local ga = JS.at(s, 1 - me)
		local res = (if (gf or NaN) > (ga or NaN) then "W" else (if (gf or NaN) < (ga or NaN) then "L" else "D"))
		if JS.t(Game.net.on) then
			local g = (if res == "W" then 5 else (if res == "D" then 3 else 2))
			Game.drTokens(g, "match")
		end
		local _t9 = Game.h2hApply(res, gf, ga, P.opp, P.online)
		local d = _t9.d
		local msg = _t9.msg
		Game.S_("#endLine").textContent ..= " Head to Head: " .. (if (d or NaN) >= 0 then "+" else "") .. JS.s(d) .. " points" .. (if res == "W" then ", +3 bonus tokens" else "") .. "." .. JS.s(msg)
		Game.S_("#againBtn").textContent = "Back to Head to Head"
		Game.S_("#menuBtn").textContent = "Main menu"
	end
	
	Game.h2hRestore = function(P)
		Game.setH2hOpp(nil)
		if JS.t(P) and JS.t(P.saved) then
			local S = P.saved
			JS.put(Game.pickIdx, 0, JS.at(S.pick, 0))
			JS.put(Game.pickIdx, 1, JS.at(S.pick, 1))
			JS.put(Game.formIdx, 0, JS.at(S.form, 0))
			JS.put(Game.formIdx, 1, JS.at(S.form, 1))
			Game.state.diff = S.diff
			Game.state.matchLen = S.len
			Game.setMatchup(false)
			Game.applyFormation(0)
			Game.applyFormation(1)
		end
	end
	
	Game.h2hFinish = function(toMain)
		local P = Game.h2hPlaying
		Game.h2hPlaying = nil
		if JS.t(Game.net.on) then
			Game.netAbort("")
		end
		Game.h2hRestore(P)
		if JS.t(toMain) then
			Game.toHome("")
		else
			Game.openH2H()
		end
	end
	
	Game.h2hQuit = function()
		local P = Game.h2hPlaying
		if JS.t(P) and not JS.t(P.done) then
			P.done = true
			local s = Game.state.score
			local me = (if JS.t(Game.net.on) then Game.net.me else 0)
			Game.h2hApply("L", JS.at(s, me), math.max(JS.at(s, 1 - me), JS.add(JS.at(s, me), 1)), JS.s(P.opp) .. " (you quit)", P.online)
		end
		Game.h2hPlaying = nil
		Game.h2hRestore(P)
	end
	
	-- setters: other modules can read these variables but only this module can assign them
	Game.setH2hPlaying = function(v)
		Game.h2hPlaying = v
		return Game.h2hPlaying
	end
	
	-- runs once, after every module has its functions
	return function()
		H2H_KEY = Game.AK("fcfifa-h2h")
		h2h = JS.ordered({ pts = 0, best = 0, w = 0, d = 0, l = 0, streak = 0, recent = JS.arr({}, 0) }, { "pts", "best", "w", "d", "l", "streak", "recent" })
		local ok9, done9, val9 = pcall(function()
			local v = JS.JSON.parse(JS.or_(JS.localStorage.getItem(H2H_KEY), "null"))
			if JS.t(v) and JS.typeof(v.pts) == "number" then
				h2h = JS.Object.assign(h2h, v)
			end
		end)
		h2hSave = function()
			local ok10, done10, val10 = pcall(function()
				JS.localStorage.setItem(H2H_KEY, JS.JSON.stringify(h2h))
			end)
		end
		H2H_DIVS = JS.arr({ [0] = JS.arr({ [0] = "Amateur", 3, "#8d6e4f" }, 3), JS.arr({ [0] = "Semi-Pro", 3, "#9aa6b2" }, 3), JS.arr({ [0] = "Pro", 3, "#e0b23c" }, 3), JS.arr({ [0] = "World Class", 3, "#3cc6ff" }, 3), JS.arr({ [0] = "Legendary", 3, "#b35cff" }, 3), JS.arr({ [0] = "FC Champion", 1, "#ff4d6d" }, 3) }, 6)
		H2H_T = JS.arr({}, 0)
		H2H_DIVS:forEach(function(_t12, d)
			local n = _t12[0]
			local c = _t12[1]
			local col = _t12[2]
			do
				local i = c
				local _t13 = false
				while true do
					if _t13 then
						i -= 1
					end
					_t13 = true
					if not ((i or NaN) >= 1) then break end
					H2H_T:push({
						name = (if (c or NaN) > 1 then JS.s(n) .. " " .. JS.s(JS.at(JS.arr({ [0] = "", "I", "II", "III" }, 4), i)) else n),
						div = d,
						col = col,
					})
				end
			end
		end)
		H2H_STEP = 100
		h2hTier = function(pts) return math.min(JS.len(H2H_T) - 1, math.floor(pts / H2H_STEP)) end
		h2hDivStart = function(d) return H2H_T:findIndex(function(t) return t.div == d end) * H2H_STEP end
		h2hOppBase = function(t) return JS.round(86 + t * 2.8) end
		h2hDiff = function(t)
			return (if (t or NaN) < 4 then "easy" else (if (t or NaN) < 10 then "normal" else "hard"))
		end
		Game.h2hPlaying = nil
		Game.h2hS = nil
		myTeamOvr = function()
			if not JS.t(Game.draftInv.myClub) then
				return 0
			end
			local T = { abbr = Game.draftInv.myClub }
			local F = JS.at(Game.FORMATIONS, JS.at(Game.formIdx, 0))
			local t = 0
			for _, f in JS.each(F.slots) do
				local n = Game.luNum(T.abbr, Game.slotNum(T, F, f))
				local o = Game.ovrFor(T.abbr, n)
				t = JS.add(t, (if JS.t(Game.posClose(Game.natPos(T.abbr, n), Game.posOf(f), o)) then o else JS.round(o * 0.8)))
			end
			return JS.round(t / JS.len(F.slots))
		end
		H2H_PREFIX = "fcfifa-h2h-v1-"
		H2H_SLOTS = 4
		H2H_WAIT = 5000
		h2hPending = nil
		Game.addEventListener("pagehide", function()
			local P = Game.h2hPlaying
			if not JS.t(P) or not JS.t(P.online) or JS.t(P.done) or not JS.t(Game.net.on) or Game.state.mode == "end" then
				return
			end
			P.done = true
			local gf = JS.at(Game.state.score, Game.net.me)
			Game.h2hApply("L", gf, math.max(JS.at(Game.state.score, 1 - Game.net.me), JS.add(gf, 1)), JS.s(P.opp) .. " (you left)", true)
		end)
	end
end
