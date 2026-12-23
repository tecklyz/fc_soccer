-- Made from src/modes/draft.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local DR_MIN, POOL_A, POOL_B, DR_RATES, drCost, sellMsg, drPage, drOdds, drView, drPoolCache, posNat, drPull
	local shirtArt, drShirt, PITY_A, PITY_B, pityOf, drPullPool, drDo, RB_SHARDS, RB_ELITE, RB_ITEMS, rbOdds, rbOwed
	local rbButton, robuxHTML, robuxWire, rbList, rbPick, codeList, codeWait, drCode, codePick
	-- ----- Draft: spend draft tokens to pull a random player card (OVR 113–124) -----
	-- Pool A is 121–124, Pool B 118–120, and everyone else is 113–117
	-- chance of each OVR in percent; the lowest takes whatever is left (15.4%)
	-- watch: the three "Ones to watch", always the same: a 124 (the only one in that draft), a 123 and a 122.
	-- Club, shirt number, and position if it's another one here. The others who are 124 in their team are 123 in the draft
	-- one draft costs 10 tokens, everyone in it is 124 with the same chance, and its cards are nowhere else
	posNat = function(a, n)
		local b = Game.bdoOf(a, n)
		if JS.t(b) then
			return b.pos
		end
		if n == 1 then
			return "GK"
		end
		if (n or NaN) >= 12 then
			return JS.or_(JS.at(Game.BENCH_POS, n), "CM")
		end
		local T = { abbr = a }
		local F = JS.at(Game.FORMATIONS, 1)
		local f = F.slots:find(function(f) return Game.slotNum(T, F, f) == n end)
		return (if JS.t(f) then Game.posOf(f) else "CM")
	end
	
	Game.drPool = function(pg)
		local P = JS.at(Game.DR_PAGES, pg)
		if JS.t(JS.at(drPoolCache, P.id)) then
			return JS.at(drPoolCache, P.id)
		end
		if JS.t(P.only) then
			JS.put(drPoolCache, P.id, Game.BDO_PLAYERS:map(function(_t1)
				local n = _t1.n
				local pos = _t1.pos
				return { a = Game.BDO.abbr, n = n, o = Game.fullOvr(Game.BDO.abbr, n), pos = pos }
			end))
			return JS.at(drPoolCache, P.id)
		end
		local codes = (JS.cat(JS.Set.new((if JS.t(P.pool) then P.pool() else Game.CLUBS:map(function(c) return c.abbr end))))):filter(function(a) return (if JS.t(a) then a ~= "TEC" else a) end)
		local L = JS.arr({}, 0)
		for _, a in JS.each(codes) do
			for n = 1, 16 do
				local w = P.watch:findIndex(function(q) return JS.at(q, 0) == a and JS.at(q, 1) == n end)
				local o = (if w >= 0 then Game.BASE_MAX - w else math.min(Game.BASE_MAX - 1, Game.fullOvr(a, n)))
				if o < (DR_MIN or NaN) then
					continue
				end
				local r = Game.roleOfNum(a, n)
				if JS.t(P.role) and w < 0 and not (r == P.role or P.role == "DEF" and r == "GK") then
					continue
				end
				L:push({
					a = a,
					n = n,
					o = o,
					pos = JS.orf((if JS.at(P.watch, w) ~= nil then JS.at(JS.at(P.watch, w), 2) else nil), function() return posNat(a, n) end),
				})
			end
		end
		JS.put(drPoolCache, P.id, L)
		return JS.at(drPoolCache, P.id)
	end
	
	drPull = function(pg)
		local L = Game.drPool(pg)
		local by = {}
		if JS.t(JS.at(Game.DR_PAGES, pg).only) then
			return JS.at(L, math.floor(math.random() * JS.len(L)))
		end
		for _, x in JS.each(L) do
			local _ = (function()
				JS.put(by, x.o, JS.or_(JS.at(by, x.o), JS.arr({}, 0)))
				return JS.at(by, x.o)
			end)():push(x)
		end
		local r = math.random() * 100
		local want = DR_MIN
		for _, _t4 in JS.each(DR_RATES) do
			local o = _t4[0]
			local pc = _t4[1]
			if (r or NaN) < (pc or NaN) then
				want = o
				break
			end
			r -= pc
		end
		local o = want
		while (o or NaN) >= (DR_MIN or NaN) and not JS.t(JS.at(by, o)) do
			o -= 1
		end
		if not JS.t(JS.at(by, o)) then
			o = want
			while (o or NaN) <= (Game.BASE_MAX or NaN) and not JS.t(JS.at(by, o)) do
				o += 1
			end
		end
		local T = JS.or_(JS.at(by, o), L)
		return JS.at(T, math.floor(math.random() * JS.len(T)))
	end
	
	-- every draft gives a new card at his starting OVR, even when you already have him. Returns where it is in your cards (i)
	Game.drAdd = function(x)
		local L, mine, dup, old, i
		L = Game.draftInv.cards
		mine = function(c) return c.a == x.a and c.n == x.n end
		dup = L:some(function(c) return JS.andf(mine(c), function() return not JS.t(c.gone) end) end)
		old = L:findIndex(function(c) return JS.andf(mine(c), function() return c.gone end) end)
		i = (if old >= 0 then old else JS.len(L))
		-- the place of a copy that was sold or used up
		if old >= 0 and JS.t(JS.at(L, old).k) then
			Game.upg[JS.key(Game.cardKey(JS.at(L, old)))] = nil
			Game.upgSave()
		end
		Game.draftInv.copies = JS.add(JS.or_(Game.draftInv.copies, 0), 1)
		JS.put(L, i, { a = x.a, n = x.n, pos = x.pos, cnt = 1, k = Game.draftInv.copies })
		if JS.t(x.o) and x.o ~= Game.fullOvr(x.a, x.n) then
			JS.at(L, i).o = x.o
		end
		return JS.Object.assign({}, x, { dup = dup, i = i })
	end
	
	-- red points for winning a World Cup, Champions League or League. Apart from a secret code, nothing else gives them
	Game.drElite = function()
		Game.draftInv.erp = JS.add(JS.or_(Game.draftInv.erp, 0), Game.ELITE_WIN)
		Game.drSave()
	end
	
	Game.drTokens = function(n, why)
		Game.draftInv.tokens = math.max(0, JS.add(JS.or_(Game.draftInv.tokens, 0), n))
		if JS.t(Game.Bank.on) then
			Game.Bank.claim(why, n)
		end
		Game.drSave()
		return n
	end
	
	-- card art for the draft: the player's club shirt with his number
	drShirt = function(a, n)
		local k = JS.s(a) .. "#" .. JS.s(n)
		if JS.t(shirtArt[k]) then
			return shirtArt[k]
		end
		local cv = JS.document.createElement("canvas")
		cv.width = 240
		cv.height = 220
		local C = Game.clubOf(a)
		local kit = (if n == 1 then {
			body = JS.or_(C.gk, 0x2a2f38),
			shorts = JS.or_(C.gk, 0x2a2f38),
			num = (if a == Game.BDO.abbr then "#e8b93f" else "#14161c"),
		} else C.home)
		local ok4, done4, val4 = pcall(function()
			Game.drawShirt(cv, kit, JS.String(Game.shirtOf(a, n)))
		end)
		shirtArt[k] = cv.toDataURL()
		return shirtArt[k]
	end
	
	-- a card shows his starting OVR; o is for a card of yours that you may have ranked up
	Game.dCardHTML = function(x, cls, o)
		if cls == nil then cls = "" end
		if o == nil then o = (if JS.t(x.o) then x.o else Game.fullOvr(x.a, x.n)) end
		local nm = Game.nmOf(x.a, x.n)
		local C = Game.clubOf(x.a)
		local face = Game.cardFace(x.a, x.n)
		if not JS.t(face) then
			Game.fillFaces()
		end
		return "<div class=\"pc dc t-" .. JS.s(Game.tierOf(o)) .. (if x.a == Game.BDO.abbr then " bdo" else "") .. " " .. JS.s(cls) .. "\"><span class=\"ovr\">" .. JS.s(o) .. "</span><span class=\"pos\">" .. JS.s((if JS.t(x.pos) then x.pos else posNat(x.a, x.n))) .. "</span>" .. JS.s(Game.chip2(x.a)) .. "\n    " .. (if JS.t(face) then "<span class=\"ph\"><img alt=\"\" data-ready=\"" .. JS.s(x.a) .. "#" .. JS.s(x.n) .. "\" src=\"" .. JS.s(face) .. "\"></span>" else "<span class=\"ph shirt\"><img alt=\"\" data-face=\"" .. JS.s(x.a) .. "#" .. JS.s(x.n) .. "\" src=\"" .. JS.s(drShirt(x.a, x.n)) .. "\"></span>") .. "<span class=\"nm" .. (if x.a == Game.BDO.abbr and (JS.len(nm) or NaN) > 9 then " long" else "") .. "\">" .. JS.s(Game.esc((if JS.t(nm) then nm else "Number " .. JS.s(x.n)))) .. "</span><span class=\"no\">" .. JS.s(Game.esc(JS.orf(JS.orf(Game.bdoTag(x.a, x.n), function() return C.short end), function() return C.name end))) .. "</span></div>"
	end
	
	Game.openDraft = function()
		Game.toMenu()
		Game.show("#menu", false)
		Game.show("#draftOv", true)
		drView = "draft"
		Game.renderDraft()
		Game.S_("#draftOv").scrollTop = 0
	end
	
	Game.renderDraft = function()
		local el = Game.S_("#draftBody")
		local P = JS.at(Game.DR_PAGES, drPage)
		local L = Game.drPool(drPage)
		local tk = JS.or_(Game.draftInv.tokens, 0)
		local cost = drCost(drPage)
		local watch = P.watch:map(function(w)
			return L:find(function(x)
				return (if JS.t(P.only) then Game.nmOf(x.a, x.n) == w else x.a == JS.at(w, 0) and x.n == JS.at(w, 1))
			end)
		end)
		Game.S_("#draftOv").classList.toggle("bdo", not not JS.t(P.only) and drView == "draft")
		local side = Game.DR_PAGES:map(function(q, i)
			return "<button type=\"button\" class=\"drTab" .. (if JS.t(q.only) then " bdo" else "") .. (if i == drPage and drView == "draft" then " on" else "") .. "\" data-i=\"" .. JS.s(i) .. "\"><b>" .. JS.s(Game.esc(q.name)) .. "</b><em>" .. JS.s(q.tag) .. "</em></button>"
		end):join("")
		local odds = (if JS.t(P.only) then "<p class=\"sub\" style=\"font-size:13px\">Everyone here is 124 and has the same chance: 1 in " .. JS.s(JS.len(L)) .. ". You can get the same player more than once: each copy is a new card.</p>" else "<table class=\"drOdds\"><thead><tr><th>OVR</th><th>Chance</th></tr></thead><tbody>" .. DR_RATES:map(function(_t6)
			local o = _t6[0]
			local pc = _t6[1]
			return "<tr><td>" .. JS.s(o) .. (if o == Game.BASE_MAX then " · " .. JS.s(Game.esc(Game.nmOf(JS.unpack(JS.at(P.watch, 0))))) else "") .. "</td><td>" .. (if (pc or NaN) >= 1 then JS.s(pc) .. "%" else JS.m.replace(JS.m.toFixed(pc, 6), JS.regex("0+$", ""), "") .. "%") .. "</td></tr>"
		end):join("") .. "<tr><td>" .. JS.s(DR_MIN) .. "</td><td>" .. JS.m.replace(JS.m.toFixed(100 - DR_RATES:reduce(function(s2, r) return JS.add(s2, JS.at(r, 1)) end, 0), 6), JS.regex("0+$", ""), "") .. "%</td></tr></tbody></table>\n    <p class=\"sub\" style=\"font-size:12px\">If nobody in this draft has that OVR, you get the next OVR down. Pool A (121–124) is guaranteed within " .. JS.s(PITY_A) .. " drafts and Pool B or higher (118–124) within " .. JS.s(PITY_B) .. "; each count starts again when you get that pool. You can get the same player more than once: each copy is a new card.</p>")
		local main
		if drView == "cards" then
			local C = Game.draftInv.cards:map(function(c, i) return JS.Object.assign({}, c, { i = i }) end):filter(function(c) return not JS.t(c.gone) end):sort(function(x, y) return Game.cardOvr(JS.add(100, y.i)) - Game.cardOvr(JS.add(100, x.i)) end)
			main = "<div class=\"drTop\"><h2 class=\"drH\">My draft cards</h2><span class=\"sub\">" .. JS.s(JS.len(C)) .. " player" .. (if JS.len(C) == 1 then "" else "s") .. " · put them in your lineup from My Club, or sell them for 30% of their price</span></div>\n      " .. (if JS.t(sellMsg) then "<p class=\"sub\" style=\"color:#ffd84a\">" .. JS.s(Game.esc(sellMsg)) .. "</p>" else "") .. "\n      <div class=\"drGrid\">" .. (if JS.t(JS.len(C)) then C:map(function(c)
				return "<div class=\"drCell\">" .. JS.s(Game.dCardHTML(c, "", Game.cardOvr(JS.add(100, c.i)))) .. (if (c.cnt or NaN) > 1 then "<em class=\"dup\">×" .. JS.s(c.cnt) .. "</em>" else "") .. JS.s(Game.sellBtn(c.i)) .. "</div>"
			end):join("") else "<p class=\"sub\">No cards yet. Go draft some!</p>") .. "</div>"
		elseif drView == "shop" then
			main = Game.shopHTML()
		else
			main = "<div class=\"drTop\"><h2 class=\"drH\">Ones to watch</h2><span class=\"sub\">" .. JS.s(JS.len(L)) .. " players in this draft</span><button type=\"button\" class=\"drInfo\" id=\"drOddsBtn\" aria-label=\"Odds\">i</button></div>\n    " .. (if JS.t(drOdds) then odds else "") .. "\n    <div class=\"drWatch\">" .. watch:map(function(x) return "<div class=\"drW\">" .. JS.s(Game.dCardHTML(x, "big")) .. "</div>" end):join("") .. "</div>\n    <div class=\"drPity\">" .. JS.s((function()
				if JS.t(P.only) then
					return "<span class=\"pA\"><b>Not open yet</b> · everyone in this draft will be 124</span>"
				end
				local pt = pityOf(drPage)
				return "<span class=\"pA\"><b>Pool A</b> 121–124 · guaranteed in " .. JS.s(PITY_A - pt.a) .. " draft" .. (if PITY_A - pt.a == 1 then "" else "s") .. "</span><span class=\"pB\"><b>Pool B</b> 118–120 or higher · guaranteed in " .. JS.s(PITY_B - pt.b) .. " draft" .. (if PITY_B - pt.b == 1 then "" else "s") .. "</span>"
			end)()) .. "</div>\n    <div class=\"drBtns\"><button type=\"button\" class=\"drBuy\" id=\"dr1\"" .. (if JS.t(P.only) or (tk or NaN) < (cost or NaN) then " disabled" else "") .. "><b>1 Draft</b><span>" .. (if JS.t(P.only) then "Not open yet" else "🎟 " .. JS.s(cost)) .. "</span></button><button type=\"button\" class=\"drBuy\" id=\"dr10\"" .. (if JS.t(P.only) or (tk or NaN) < 10 * cost then " disabled" else "") .. "><b>10 Drafts</b><span>" .. (if JS.t(P.only) then "Not open yet" else "🎟 " .. JS.s(10 * cost)) .. "</span></button></div>"
		end
		el.innerHTML = "<div class=\"drHead\"><button type=\"button\" class=\"drBack\" id=\"drBack\" aria-label=\"Back\">‹</button><h1>Draft</h1><div class=\"drTok\" title=\"Star Shards\">💠 <b>" .. JS.s(Game.fmtShards(Game.draftInv.shards)) .. "</b></div><div class=\"drTok\" title=\"Rank-up points\">⭐ <b>" .. JS.s(JS.or_(Game.draftInv.rp, 0)) .. "</b></div><div class=\"drTok elite\" title=\"Elite rank-up points\">" .. JS.s(Game.ELITE_STAR) .. " <b>" .. JS.s(JS.or_(Game.draftInv.erp, 0)) .. "</b></div><div class=\"drTok\" title=\"Draft tokens\">🎟 <b>" .. JS.s(tk) .. "</b></div></div>\n    <div class=\"drCols\"><nav class=\"drSide\">" .. side .. "<button type=\"button\" class=\"drTab shop" .. (if drView == "shop" then " on" else "") .. "\" id=\"drShop\"><b>Star Shard shop</b><em>💠</em></button><button type=\"button\" class=\"drTab my" .. (if drView == "cards" then " on" else "") .. "\" id=\"drMine\"><b>My cards</b><em>" .. JS.s(JS.len(Game.draftInv.cards:filter(function(c) return not JS.t(c.gone) end))) .. "</em></button></nav><div class=\"drMain\">" .. JS.s(main) .. "</div></div>\n    <div class=\"drCode\"><b>Secret code</b><input id=\"drCodeIn\" maxlength=\"32\" placeholder=\"Type a code\" autocomplete=\"off\" spellcheck=\"false\"><button type=\"button\" class=\"ibtn\" id=\"drCodeGo\">Redeem</button><span id=\"drCodeMsg\" aria-live=\"polite\"></span></div>\n    <p class=\"sub drEarn\">Earn tokens by playing: 5 for a win, 3 for a draw, 2 for a loss, 25 for winning a League, World Cup or Champions League (play at least 5 matches yourself for each trophy). Each of those wins also gives " .. JS.s(Game.ELITE_WIN) .. " " .. JS.s(Game.ELITE_STAR) .. " elite rank-up points, the only way to take a player from 129 to 130. Every token you spend also gives " .. JS.s(Game.SHARDS_PER_DRAFT) .. " 💠 Star Shards. Cards you convert give ⭐ rank-up points. Spare draft players are used up to train your players in My Club.</p>"
		el.querySelectorAll(".drTab[data-i]"):forEach(function(b)
			b.onclick = function()
				drPage = JS.num(b.dataset.i)
				drView = "draft"
				Game.renderDraft()
			end
			return b.onclick
		end)
		Game.S_("#drShop").onclick = function()
			drView = "shop"
			Game.renderDraft()
		end
		if drView == "shop" then
			Game.shopWire()
		end
		Game.S_("#drMine").onclick = function()
			drView = "cards"
			sellMsg = ""
			Game.sellReset()
			Game.renderDraft()
		end
		Game.sellWire(el, Game.renderDraft, function(v, nm)
			sellMsg = "Sold " .. JS.s(nm) .. " for 💠 " .. JS.s(Game.fmtShards(v)) .. "."
			Game.renderDraft()
		end)
		Game.S_("#drBack").onclick = function()
			Game.show("#draftOv", false)
			Game.toHome("")
		end
		if JS.t(Game.S_("#drOddsBtn")) then
			Game.S_("#drOddsBtn").onclick = function()
				drOdds = not JS.t(drOdds)
				Game.renderDraft()
			end
		end
		if JS.t(Game.S_("#dr1")) then
			Game.S_("#dr1").onclick = function() return drDo(1) end
		end
		if JS.t(Game.S_("#dr10")) then
			Game.S_("#dr10").onclick = function() return drDo(10) end
		end
		Game.S_("#drCodeIn").addEventListener("keydown", function(e)
			e.stopPropagation()
			if e.key == "Enter" then
				drCode()
			end
		end)
		Game.S_("#drCodeGo").onclick = drCode
	end
	
	-- guarantees: Pool A (121–124) by the 50th draft, Pool B or higher (118–124) by the 20th; each counter restarts when you get that pool
	drPullPool = function(pg, lo, hi)
		local L = Game.drPool(pg)
		local by = {}
		for _, x in JS.each(L) do
			if (x.o or NaN) >= (lo or NaN) and (x.o or NaN) <= (hi or NaN) then
				local _ = (function()
					JS.put(by, x.o, JS.or_(JS.at(by, x.o), JS.arr({}, 0)))
					return JS.at(by, x.o)
				end)():push(x)
			end
		end
		local W = DR_RATES:filter(function(_t7)
			local o = _t7[0]
			return (o or NaN) >= (lo or NaN) and (o or NaN) <= (hi or NaN) and JS.at(by, o)
		end)
		if not JS.t(JS.len(W)) then
			return drPull(pg)
		end
		local tot = W:reduce(function(s2, w) return JS.add(s2, JS.at(w, 1)) end, 0)
		local r = math.random() * tot
		local o = JS.at(JS.at(W, JS.len(W) - 1), 0)
		for _, _t8 in JS.each(W) do
			local oo = _t8[0]
			local pc = _t8[1]
			if (r or NaN) < (pc or NaN) then
				o = oo
				break
			end
			r -= pc
		end
		local T = JS.at(by, o)
		return JS.at(T, math.floor(math.random() * JS.len(T)))
	end
	
	drDo = function(n)
		if JS.t(Game.Bank.on) then
			local got = Game.Bank.draft(drPage, n)
			if JS.t(got) and not JS.t(Game.S_("#draftOv").hidden) then
				Game.drReveal(got)
			end
			return
		end
		local pay = n * drCost(drPage)
		local only = JS.at(Game.DR_PAGES, drPage).only
		if JS.t(only) or (JS.or_(Game.draftInv.tokens, 0) or NaN) < pay then
			return
		end
		Game.draftInv.tokens -= pay
		Game.draftInv.shards = JS.add(JS.or_(Game.draftInv.shards, 0), pay * Game.SHARDS_PER_DRAFT)
		local got = JS.arr({}, 0)
		local pt = (if JS.t(only) then { a = 0, b = 0 } else pityOf(drPage))
		-- no guarantees needed when everyone is 124
		for i = 0, n - 1 do
			pt.a += 1
			pt.b += 1
			local x
			local g = ""
			if JS.t(only) then
				x = drPull(drPage)
			elseif (pt.a or NaN) >= (PITY_A or NaN) then
				x = drPullPool(drPage, POOL_A, Game.BASE_MAX)
				g = "A"
			elseif (pt.b or NaN) >= (PITY_B or NaN) then
				x = drPullPool(drPage, POOL_B, Game.BASE_MAX)
				g = "B"
			else
				x = drPull(drPage)
			end
			if (x.o or NaN) >= (POOL_A or NaN) then
				pt.a = 0
				pt.b = 0
			elseif (x.o or NaN) >= (POOL_B or NaN) then
				pt.b = 0
			end
			local r = Game.drAdd(x)
			r.g = g
			got:push(r)
		end
		Game.drSave()
		return got
	end
	
	-- the reveal: a beam of light in the colour of the best card, then the cards flip over one by one
	Game.drReveal = function(got)
		local ov = Game.S_("#drRevealOv")
		local best = got:reduce(function(b, x) return (if (x.o or NaN) > (b.o or NaN) then x else b) end, JS.at(got, 0))
		local bo = best.o
		local dups = got:filter(function(x) return x.dup end)
		local dupRp = dups:reduce(function(s2, x) return JS.add(s2, JS.or_(JS.at(Game.RP_VAL, x.o), 20)) end, 0)
		local walk = (bo or NaN) >= 124
		ov.className = "ov drRev t-" .. JS.s(Game.tierOf(bo)) .. (if (JS.len(got) or NaN) > 1 then " ten" else "") .. (if best.a == Game.BDO.abbr then " bdo" else "")
		Game.show("#drRevealOv", true)
		ov.innerHTML = "<div class=\"beam\"></div>" .. (if walk then "<div class=\"walk\"><div class=\"wkChip\">" .. JS.s(Game.chip2(best.a)) .. "</div><div class=\"wkPos\">" .. JS.s(best.pos) .. "</div><div class=\"wkTxt\">" .. JS.s(Game.esc(Game.clubOf(best.a).name)) .. "</div></div>" else "") .. "\n    <div class=\"revGrid\">" .. got:map(function(x, i)
			return "<div class=\"revCell\" style=\"--d:" .. JS.s((if walk then 2.6 else 0.9) + i * (if (JS.len(got) or NaN) > 1 then 0.22 else 0)) .. "s\"><div class=\"flip\"><div class=\"back\"></div><div class=\"front\">" .. JS.s(Game.dCardHTML(x, (if (JS.len(got) or NaN) > 1 then "" else "big"))) .. "</div></div>" .. (if JS.t(x.dup) then "<em class=\"dupTag\">Another copy</em>" else "<em class=\"newTag\">New</em>") .. (if x.g == "shop" then "<em class=\"gTag\">Star Shard shop</em>" else (if x.g == "code" then "<em class=\"gTag\">Secret code</em>" else (if JS.t(x.g) then "<em class=\"gTag\">Pool " .. JS.s(x.g) .. " guarantee</em>" else ""))) .. "</div>"
		end):join("") .. "</div>\n    " .. (if JS.t(JS.len(dups)) then "<button type=\"button\" class=\"ibtn revDup\">Turn " .. (if JS.len(dups) == 1 then "the extra copy" else JS.s(JS.len(dups)) .. " extra copies") .. " into ⭐ " .. JS.s(dupRp) .. "</button>" else "") .. "\n    <button type=\"button\" class=\"btn revGo\">Continue</button>"
		local ok8, done8, val8 = pcall(function()
			Game.sfx.init()
			if walk then
				Game.sfx.roar()
			end
		end)
		if JS.t(JS.len(dups)) then
			ov.querySelector(".revDup").onclick = function(e)
				e.target.disabled = true
				local rp = Game.Bank.dups(dups:map(function(x) return x.i end))
				e.target.textContent = "+" .. JS.s(JS.or_(rp, 0)) .. " ⭐ rank-up points"
			end
		end
		ov.querySelector(".revGo").onclick = function()
			Game.show("#drRevealOv", false)
			Game.renderDraft()
		end
	end
	
	-- ----- Robux shop (Roblox only; added to the end of modes/draft.js by build.mjs) -----
	-- what each item gives. Prices and product ids are in fc/shared/Products.luau
	-- a player you paid for but haven't chosen yet stays here until you do
	rbButton = function(id)
		if JS.t(rbOwed(id)) then
			return "<button type=\"button\" class=\"rbBuy pick\" data-pick=\"" .. JS.s(id) .. "\">Choose player" .. (if (rbOwed(id) or NaN) > 1 then " (" .. JS.s(rbOwed(id)) .. ")" else "") .. "</button>"
		end
		local no = Game.Robux.blocked(id)
		return "<button type=\"button\" class=\"rbBuy\" data-buy=\"" .. JS.s(id) .. "\"" .. (if JS.t(no) then " disabled" else "") .. ">" .. JS.s((if JS.t(no) then Game.esc(no) else JS.s(Game.fmtShards(Game.Robux.price(id))) .. " Robux")) .. "</button>"
	end
	
	robuxHTML = function()
		return "<div class=\"drTop\"><h2 class=\"drH\">Robux shop</h2><span class=\"sub\">Ready to use in My Club</span></div>\n    <div class=\"rbList\">" .. RB_ITEMS():map(function(_t10)
			local id = _t10[0]
			local ic = _t10[1]
			local nm = _t10[2]
			local tx = _t10[3]
			return "<div class=\"rbItem\"><span class=\"rbIc\">" .. JS.s(ic) .. "</span><div class=\"rbTx\"><b>" .. JS.s(nm) .. "</b><p>" .. JS.s(tx) .. "</p></div>" .. JS.s(rbButton(id)) .. "</div>"
		end):join("") .. "</div>"
	end
	
	robuxWire = function(el)
		el.querySelectorAll("[data-buy]"):forEach(function(b)
			b.onclick = function() return Game.Robux.buy(b.dataset.buy) end
			return b.onclick
		end)
		el.querySelectorAll("[data-pick]"):forEach(function(b)
			b.onclick = function() return rbPick(b.dataset.pick) end
			return b.onclick
		end)
	end
	
	-- a paid item arrives (called once for each purchase)
	Game.robuxGive = function(id)
		if id == "shards" then
			Game.draftInv.shards = JS.add(JS.or_(Game.draftInv.shards, 0), RB_SHARDS)
		elseif id == "elite" then
			Game.draftInv.erp = JS.add(JS.or_(Game.draftInv.erp, 0), RB_ELITE)
		elseif id == "ticket" then
			Game.draftInv.bdoT = JS.add(JS.or_(Game.draftInv.bdoT, 0), 1)
		elseif id == "p130" then
			Game.draftInv.owe130 = JS.add(JS.or_(Game.draftInv.owe130, 0), 1)
		elseif id == "bdo" then
			Game.draftInv.oweBdo = JS.add(JS.or_(Game.draftInv.oweBdo, 0), 1)
		else
			return
		end
		Game.drSave()
	end
	
	-- your screen after the server added something you bought
	Game.robuxShow = function(id)
		if JS.t(Game.S_("#draftOv").hidden) then
			return
		end
		Game.renderDraft()
		if JS.t(rbOwed(id)) and JS.t(Game.S_("#drRevealOv").hidden) then
			rbPick(id)
		end
	end
	
	-- the server hands over the player you chose
	Game.bankPick = function(k, a, n)
		if k ~= "p130" and k ~= "bdo" or not JS.t(rbOwed(k)) then
			return nil
		end
		local x = rbList(k):find(function(q) return q.a == a and q.n == n end)
		if not JS.t(x) then
			return nil
		end
		if k == "p130" then
			Game.draftInv.owe130 -= 1
		else
			Game.draftInv.oweBdo -= 1
		end
		local r = Game.drAdd(x)
		local c = JS.at(Game.draftInv.cards, r.i)
		c.free = true
		-- players bought with Robux can't be sold for shards
		if k == "p130" then
			JS.put(Game.upg, Game.cardKey(c), { tr = 0, rk = 5, el = 1 })
			-- fully ranked up: 130
			Game.upgSave()
			r.o = 130
		end
		r.g = "robux"
		r.dup = false
		-- never offered to be turned into points
		Game.drSave()
		return r
	end
	
	rbList = function(k)
		local L = JS.arr({}, 0)
		if k == "p130" then
			for n = 1, 16 do
				L:push(JS.arr({ [0] = "TEC", n }, 2))
			end
			L:push(JS.arr({ [0] = "GER", 1 }, 2))
		else
			L:push(JS.unpack(Game.BDO_PLAYERS:map(function(p) return JS.arr({ [0] = Game.BDO.abbr, p.n }, 2) end):reverse()))
		end
		return L:map(function(_t11)
			local a = _t11[0]
			local n = _t11[1]
			return { a = a, n = n, o = Game.fullOvr(a, n), pos = posNat(a, n) }
		end)
	end
	
	rbPick = function(k)
		local L = rbList(k)
		local show130 = (if k == "p130" then 130 else 124)
		local ov = Game.S_("#drRevealOv")
		ov.className = "ov drRev pick"
		Game.show("#drRevealOv", true)
		ov.innerHTML = "<h2 class=\"drH\">Choose your player</h2><div class=\"revGrid\">" .. L:map(function(x, i)
			return "<button type=\"button\" class=\"pickC\" data-i=\"" .. JS.s(i) .. "\">" .. JS.s(Game.dCardHTML(x, "", show130)) .. "</button>"
		end):join("") .. "</div><button type=\"button\" class=\"ibtn revCancel\">Choose later</button>"
		ov.querySelectorAll(".pickC"):forEach(function(b)
			b.onclick = function()
				if not JS.t(rbOwed(k)) then
					return
				end
				local x = JS.at(L, JS.num(b.dataset.i))
				local r = Game.Bank.pick(k, x.a, x.n)
				if JS.t(r) then
					Game.drReveal(JS.arr({ [0] = r }, 1))
				end
			end
			return b.onclick
		end)
		ov.querySelector(".revCancel").onclick = function()
			Game.show("#drRevealOv", false)
			Game.renderDraft()
		end
	end
	
	-- ----- Secret codes (takes the place of drCode in modes/draft.js). They work every time, like on the website.
	-- The server checks the code; the scrambled codes are only in fc/server/Codes, where players can't get at them -----
	-- what a code lets you choose from
	codeList = function(k)
		local L = JS.arr({}, 0)
		if k == "p130" then
			for n = 1, 16 do
				L:push(JS.arr({ [0] = "TEC", n }, 2))
			end
			L:push(JS.arr({ [0] = "GER", 1 }, 2))
		elseif k == "bdo" then
			L:push(JS.unpack(Game.BDO_PLAYERS:map(function(p) return JS.arr({ [0] = Game.BDO.abbr, p.n }, 2) end):reverse()))
		else
			L:push(JS.unpack(JS.cat(JS.Object.entries(Game.OVR_STAR), JS.arr({ [0] = JS.arr({ [0] = "BAY", 1 }, 2) }, 1))))
		end
		local got = L:map(function(_t12)
			local a = _t12[0]
			local n = _t12[1]
			return { a = a, n = n, o = Game.fullOvr(a, n), pos = posNat(a, n) }
		end)
		if k ~= "bdo" then
			got:sort(function(x, y)
				return (if JS.t((if x.pos == "GK" then 1 else 0) - (if y.pos == "GK" then 1 else 0)) then (if x.pos == "GK" then 1 else 0) - (if y.pos == "GK" then 1 else 0) else (if (x.a or NaN) < (y.a or NaN) then -1 else 1))
			end)
		end
		return got
	end
	
	-- on the server: tokens, points and shards
	Game.bankCode = function()
		Game.draftInv.tokens = JS.add(JS.or_(Game.draftInv.tokens, 0), 100)
		Game.draftInv.rp = JS.add(JS.or_(Game.draftInv.rp, 0), 1000)
		Game.draftInv.shards = JS.add(JS.or_(Game.draftInv.shards, 0), 100000)
		Game.draftInv.erp = JS.add(JS.or_(Game.draftInv.erp, 0), 500)
		Game.drSave()
	end
	
	-- on the server: the player you chose with a code
	Game.bankCodePick = function(k, a, n)
		local x = codeList(k):find(function(q) return q.a == a and q.n == n end)
		if not JS.t(x) then
			return nil
		end
		local r = Game.drAdd(x)
		r.g = "code"
		r.dup = false
		-- never offered to be turned into points
		JS.at(Game.draftInv.cards, r.i).free = true
		-- free players can't be sold
		Game.drSave()
		return r
	end
	
	drCode = function()
		local code = JS.m.toLowerCase(JS.m.trim(JS.or_(Game.S_("#drCodeIn").value, "")))
		if not JS.t(code) or JS.t(codeWait) then
			return
		end
		codeWait = true
		local k = Game.Bank.code(code)
		codeWait = false
		if JS.t(Game.S_("#draftOv").hidden) then
			return
		end
		if JS.t(k) and k ~= "no" then
			Game.S_("#drCodeIn").value = ""
			Game.renderDraft()
		end
		local msg = Game.S_("#drCodeMsg")
		if not JS.t(k) or k == "no" then
			msg.textContent = (if JS.t(k) then "That code doesn't work." else "Could not check the code. Try again in a moment.")
			msg.className = "bad"
		elseif k == "cur" then
			msg.textContent = "Code worked: +100,000 💠 Star Shards, +100 🎟 draft tokens, +1,000 ⭐ rank-up points and +500 red elite rank-up points."
			msg.className = "ok"
		else
			codePick(k)
		end
	end
	
	codePick = function(k)
		local L = codeList(k)
		local ov = Game.S_("#drRevealOv")
		ov.className = "ov drRev pick"
		Game.show("#drRevealOv", true)
		ov.innerHTML = "<h2 class=\"drH\">Choose your player</h2><div class=\"revGrid\">" .. L:map(function(x, i)
			return "<button type=\"button\" class=\"pickC\" data-i=\"" .. JS.s(i) .. "\">" .. JS.s(Game.dCardHTML(x)) .. "</button>"
		end):join("") .. "</div><button type=\"button\" class=\"ibtn revCancel\">Cancel</button>"
		ov.querySelectorAll(".pickC"):forEach(function(b)
			b.onclick = function()
				local x = JS.at(L, JS.num(b.dataset.i))
				local r = Game.Bank.codePick(x.a, x.n)
				if JS.t(r) then
					Game.drReveal(JS.arr({ [0] = r }, 1))
				end
			end
			return b.onclick
		end)
		ov.querySelector(".revCancel").onclick = function() return Game.show("#drRevealOv", false) end
	end
	
	-- ----- What the server is asked to do with your cards (added to modes/draft.js). Everything a player sends is checked -----
	Game.bankDraft = function(pg, n)
		if not JS.Number.isInteger(pg) or (pg or NaN) < 0 or (pg or NaN) >= (JS.len(Game.DR_PAGES) or NaN) or n ~= 1 and n ~= 10 then
			return nil
		end
		drPage = pg
		return JS.or_(drDo(n), nil)
	end
	
	Game.bankBuy = function(pg, a, n)
		if not JS.Number.isInteger(pg) or (pg or NaN) < 0 or (pg or NaN) >= (JS.len(Game.DR_PAGES) or NaN) or JS.t(JS.at(Game.DR_PAGES, pg).only) then
			return nil
		end
		local x = Game.drPool(pg):find(function(q) return q.a == a and q.n == n end)
		return JS.or_((if JS.t(x) then Game.shopBuy(x) else x), nil)
	end
	
	-- extra copies from a draft become rank-up points. There must still be another copy of the same player
	Game.dupPoints = function(list)
		local got = 0
		for _, i in JS.each(list) do
			if not JS.t(Game.isCard(i)) or JS.t(Game.isBusy(i)) then
				continue
			end
			local c = JS.at(Game.draftInv.cards, i)
			if JS.t(c.free) or not Game.draftInv.cards:some(function(q, k) return k ~= i and not JS.t(q.gone) and q.a == c.a and q.n == c.n end) then
				continue
			end
			got = JS.add(got, JS.or_(JS.at(Game.RP_VAL, Game.cardBase(c)), 20))
			c.gone = true
		end
		Game.draftInv.rp = JS.add(JS.or_(Game.draftInv.rp, 0), got)
		Game.drSave()
		return got
	end
	
	Game.feedCard = function(n)
		if not JS.t(Game.isCard(n - 100)) or JS.t(Game.isBusy(n - 100)) then
			return 0
		end
		local c = JS.at(Game.draftInv.cards, n - 100)
		local v = JS.or_(JS.at(Game.RP_VAL, Game.cardBase(c)), 20)
		if (JS.or_(c.cnt, 1) or NaN) > 1 then
			c.cnt -= 1
		else
			c.gone = true
		end
		Game.draftInv.rp = JS.add(JS.or_(Game.draftInv.rp, 0), v)
		Game.drSave()
		return v
	end
	
	Game.bankClub = function(a)
		if JS.t(a) and not JS.m.slice(Game.CLUBS, 0, Game.CLUB_N):some(function(c) return c.abbr == a end) then
			return false
		end
		Game.draftInv.myClub = JS.or_(a, nil)
		Game.drSave()
		return true
	end
	
	-- runs once, after every module has its functions
	return function()
		DR_MIN = 113
		POOL_A = 121
		POOL_B = 118
		DR_RATES = JS.arr({ [0] = JS.arr({ [0] = 124, 0.1 }, 2), JS.arr({ [0] = 123, 1 }, 2), JS.arr({ [0] = 122, 2 }, 2), JS.arr({ [0] = 121, 4 }, 2), JS.arr({ [0] = 120, 5 }, 2), JS.arr({ [0] = 119, 8 }, 2), JS.arr({ [0] = 118, 11 }, 2), JS.arr({ [0] = 117, 12 }, 2), JS.arr({ [0] = 116, 13 }, 2), JS.arr({ [0] = 115, 14 }, 2), JS.arr({ [0] = 114, 14.5 }, 2) }, 11)
		Game.DR_PAGES = JS.arr({ [0] = JS.ordered({
			id = "world",
			watch = JS.arr({ [0] = JS.arr({ [0] = "BRA", 9 }, 2), JS.arr({ [0] = "BRA", 11 }, 2), JS.arr({ [0] = "NED", 14 }, 2) }, 3),
			name = "The World's Game",
			tag = "HOT",
			pool = function() return Game.NATIONS:map(function(c) return c.abbr end) end,
		}, { "id", "watch", "name", "tag", "pool" }), JS.ordered({
			id = "ucl",
			watch = JS.arr({ [0] = JS.arr({ [0] = "RMA", 7 }, 2), JS.arr({ [0] = "JUV", 1 }, 2), JS.arr({ [0] = "PSG", 16 }, 2) }, 3),
			name = "Champions League Best XI",
			tag = "NEW",
			pool = function() return Game.UCL_CODES end,
		}, { "id", "watch", "name", "tag", "pool" }), JS.ordered({
			id = "att",
			watch = JS.arr({ [0] = JS.arr({ [0] = "BAR", 10 }, 2), JS.arr({ [0] = "ENG", 10, "CAM" }, 3), JS.arr({ [0] = "MUN", 10, "ST" }, 3) }, 3),
			name = "Attackers",
			tag = "NEW",
			role = "FWD",
		}, { "id", "watch", "name", "tag", "role" }), JS.ordered({
			id = "mid",
			watch = JS.arr({ [0] = JS.arr({ [0] = "ARS", 10, "CAM" }, 3), JS.arr({ [0] = "ARG", 8 }, 2), JS.arr({ [0] = "ENG", 7, "RM" }, 3) }, 3),
			name = "Midfield Maestros",
			tag = "NEW",
			role = "MID",
		}, { "id", "watch", "name", "tag", "role" }), JS.ordered({
			id = "def",
			watch = JS.arr({ [0] = JS.arr({ [0] = "BAY", 1 }, 2), JS.arr({ [0] = "BRA", 3 }, 2), JS.arr({ [0] = "ARG", 1 }, 2) }, 3),
			name = "The Wall",
			tag = "NEW",
			role = "DEF",
		}, { "id", "watch", "name", "tag", "role" }), JS.ordered({
			id = "bdo",
			name = "Ballon d'Or",
			tag = "SOON",
			cost = 10,
			only = true,
			watch = JS.arr({ [0] = "Ronaldo", "Kaká", "Zidane" }, 3),
		}, { "id", "name", "tag", "cost", "only", "watch" }) }, 6)
		drCost = function(pg) return JS.or_(JS.at(Game.DR_PAGES, pg).cost, 1) end
		sellMsg = ""
		drPage = 0
		drOdds = false
		drView = "draft"
		drPoolCache = {}
		Game.ELITE_STAR = "<i class=\"elS\">★</i>"
		shirtArt = {}
		PITY_A = 50
		PITY_B = 20
		pityOf = function(pg)
			local id = JS.at(Game.DR_PAGES, pg).id
			Game.draftInv.pity = JS.or_(Game.draftInv.pity, {})
			JS.put(Game.draftInv.pity, id, (if JS.t(JS.at(Game.draftInv.pity, id)) then JS.at(Game.draftInv.pity, id) else { a = 0, b = 0 }))
			return JS.at(Game.draftInv.pity, id)
		end
		RB_SHARDS = 100000
		RB_ELITE = 50
		RB_ITEMS = function()
			return JS.arr({ [0] = JS.arr({ [0] = "p130", "👑", "130 OVR player", "Choose any of 17 legends. He joins your club at 130, the highest rating." }, 4), JS.arr({ [0] = "bdo", "🏆", "Ballon d'Or player", "Choose the exact one you want out of " .. JS.s(JS.len(Game.BDO_PLAYERS)) .. ". He joins your club at 124." }, 4), JS.arr({ [0] = "ticket", "🎟", "Ballon d'Or draft ticket", "One draft: a random Ballon d'Or player, 124 OVR. " .. JS.s(rbOdds()) }, 4), JS.arr({ [0] = "shards", "💠", "100,000 Star Shards", "Buy exactly the players you want in the Star Shard shop." }, 4), JS.arr({ [0] = "elite", Game.ELITE_STAR, "50 elite rank-up points", "It takes 100 of them to take a player from 129 to 130." }, 4) }, 5)
		end
		rbOdds = function()
			return "Each of the " .. JS.s(JS.len(Game.BDO_PLAYERS)) .. " players has the same chance: " .. JS.m.toFixed(100 / JS.len(Game.BDO_PLAYERS), 1) .. "%."
		end
		rbOwed = function(k)
			return JS.or_((if k == "p130" then Game.draftInv.owe130 else (if k == "bdo" then Game.draftInv.oweBdo else 0)), 0)
		end
		codeWait = false
		Game.isCard = function(i)
			return JS.Number.isInteger(i) and (i or NaN) >= 0 and (i or NaN) < (JS.len(Game.draftInv.cards) or NaN) and not JS.t(JS.at(Game.draftInv.cards, i).gone)
		end
		Game.isBusy = function(i)
			return JS.Object.values(Game.lineups):some(function(L) return JS.m.includes(JS.Object.values(L), JS.add(100, i)) end)
		end
		Game.bankSell = function(i) return (if JS.t(Game.isCard(i)) then Game.sellCard(i) else 0) end
	end
end
