-- Made from src/teams/squad.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local LU_KEY, DR_KEY, UPG_KEY, trLvl
	-- My Club lineups: a swap map from the default shirt number of a slot (1–11, bench 12–16) to the player who fills it.
	-- Everything about a player (OVR, look, name, skill move, tricks) belongs to his number, so it all moves with him. Not used online.
	-- only your own club (My Club) uses a saved lineup; every other team plays its normal squad
	-- Draft cards: players pulled in the Draft. In a lineup a card is number 100+its index; everything about it
	-- (OVR, look, name, skill move, tricks, headers, height, celebration, shirt number) comes from the real player behind it.
	-- Rank up (rk, 0–5): +1 OVR each, up to 129. The elite rank (el) is the only way to 130. Training (tr) doesn't change OVR.
	-- Kept per player (club + number).
	-- Online, both clubs use their standard ratings: the host simulates the match, so its own save must not change either team
	-- Every copy of a drafted player has its own ranks and training: c.k tells the copies apart (cards from older saves have none)
	-- the red elite rank-up points: earned by winning a World Cup, Champions League or League (or with a secret code)
	-- a rating with the player's ranks added
	-- Head to Head vs AI: the opponent club's players are rated around a level set by your division
	Game.h2hOppOvr = function(abbr, num)
		if not JS.t(Game.h2hOpp) or abbr ~= Game.h2hOpp.abbr or (num or NaN) < 1 or (num or NaN) > 16 then
			return 0
		end
		local h = 2166136261
		for _, ch in JS.each("h2h#" .. JS.s(Game.h2hOpp.seed) .. "#" .. JS.s(num)) do
			h = JS.imul(JS.bxor(h, JS.m.charCodeAt(ch, 0)), 16777619)
		end
		h = JS.bxor(h, JS.ushr(h, 15))
		return math.max(80, math.min(130, JS.add(Game.h2hOpp.base, math.fmod(JS.ushr(h, 0), 7)) - 3 - (if (num or NaN) >= 12 then 2 else 0)))
	end
	
	-- Training: level 0–30, separate from OVR. Each level costs spare draft cards: 1, then the Fibonacci sequence (1, 1, 2, 3, 5, 8, …).
	-- setters: other modules can read these variables but only this module can assign them
	Game.setH2hOpp = function(v)
		Game.h2hOpp = v
		return Game.h2hOpp
	end
	
	-- runs once, after every module has its functions
	return function()
		LU_KEY = Game.AK("fcfifa-lineup")
		Game.lineups = {}
		local ok0, done0, val0 = pcall(function()
			local v = JS.JSON.parse(JS.or_(JS.localStorage.getItem(LU_KEY), "{}"))
			if JS.t(v) and JS.typeof(v) == "object" then
				Game.lineups = v
			end
		end)
		Game.luSave = function()
			local ok1, done1, val1 = pcall(function()
				JS.localStorage.setItem(LU_KEY, JS.JSON.stringify(Game.lineups))
			end)
		end
		Game.luMap = function(abbr)
			local on = false
			local mine = nil
			local ok2, done2, val2 = pcall(function()
				on = not not JS.t(Game.net.on)
				mine = Game.draftInv.myClub
			end)
			return JS.or_((if not JS.t(on) and JS.t(abbr) and abbr == mine then JS.at(Game.lineups, abbr) else (if not JS.t(on) and JS.t(abbr) then abbr == mine else not JS.t(on) and abbr)), nil)
		end
		Game.luNum = function(abbr, d)
			local L = Game.luMap(abbr)
			local v = (if JS.t(L) then JS.at(L, d) else L)
			return (if JS.Number.isInteger(v) then v else d)
		end
		DR_KEY = Game.AK("fcfifa-draft")
		Game.draftInv = JS.ordered({ v = 1, tokens = 30, cards = JS.arr({}, 0) }, { "v", "tokens", "cards" })
		local ok3, done3, val3 = pcall(function()
			local v = JS.JSON.parse(JS.or_(JS.localStorage.getItem(DR_KEY), "null"))
			if JS.t(v) and v.v == 1 and JS.Array.isArray(v.cards) then
				Game.draftInv = v
			end
		end)
		if Game.draftInv.myClub == "TEC" then
			Game.draftInv.myClub = nil
		end
		Game.drSave = function()
			if JS.t(Game.Bank.on) then
				return
			end
			local ok4, done4, val4 = pcall(function()
				JS.localStorage.setItem(DR_KEY, JS.JSON.stringify(Game.draftInv))
			end)
		end
		UPG_KEY = Game.AK("fcfifa-upg")
		Game.upg = {}
		local ok5, done5, val5 = pcall(function()
			local v = JS.JSON.parse(JS.or_(JS.localStorage.getItem(UPG_KEY), "{}"))
			if JS.t(v) and JS.typeof(v) == "object" then
				Game.upg = v
			end
		end)
		Game.upgSave = function()
			if JS.t(Game.Bank.on) then
				return
			end
			local ok6, done6, val6 = pcall(function()
				JS.localStorage.setItem(UPG_KEY, JS.JSON.stringify(Game.upg))
			end)
		end
		Game.saveRatings = function()
			local ok7, done7, val7 = pcall(function()
				return true, not JS.t(Game.net.on)
			end)
			if not ok7 then
				local e = { message = done7 }
				return true
			end
			if ok7 and done7 then return val7 end
		end
		Game.cardKey = function(c) return JS.s(c.a) .. "#" .. JS.s(c.n) .. (if JS.t(c.k) then "#" .. JS.s(c.k) else "") end
		Game.upgKey = function(abbr, num)
			local c = Game.cardOf(num)
			return (if JS.t(c) then Game.cardKey(c) else JS.s(abbr) .. "#" .. JS.s(num))
		end
		Game.upgOf = function(abbr, num)
			return JS.orf(JS.at(Game.upg, Game.upgKey(abbr, num)), function() return { tr = 0, rk = 0 } end)
		end
		Game.RANK_COST = JS.arr({ [0] = 140, 280, 420, 560, 700 }, 5)
		Game.ELITE_COST = 100
		Game.ELITE_WIN = 100
		Game.rankedOvr = function(base, u)
			local o = math.min(129, JS.add(base, JS.or_((if JS.t(u) then u.rk else u), 0)))
			return (if o == 129 and JS.t(u) and JS.t(u.el) then 130 else o)
		end
		Game.h2hOpp = nil
		Game.TRAIN_MAX = 30
		Game.TRAIN_FIB = (function()
			local f = JS.arr({ [0] = 1, 1 }, 2)
			while (JS.len(f) or NaN) < (Game.TRAIN_MAX or NaN) do
				f:push(JS.add(JS.at(f, JS.len(f) - 1), JS.at(f, JS.len(f) - 2)))
			end
			return f
		end)()
		trLvl = function(p)
			if not JS.t(p) or not JS.t(p.T) or not JS.t(Game.saveRatings()) then
				return 0
			end
			local u = JS.at(Game.upg, Game.upgKey(p.T.abbr, p.num))
			return (if JS.t(u) then math.min(Game.TRAIN_MAX, JS.or_(u.tr, 0)) else 0)
		end
		Game.trK = function(p) return trLvl(p) / Game.TRAIN_MAX end
		Game.RP_VAL = JS.ordered({
			[113] = 5,
			[114] = 7,
			[115] = 10,
			[116] = 13,
			[117] = 16,
			[118] = 20,
			[119] = 25,
			[120] = 30,
			[121] = 40,
			[122] = 55,
			[123] = 75,
			[124] = 110,
		}, { 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124 })
		Game.cardOf = function(num)
			return (if (num or NaN) >= 100 then JS.or_(JS.at(Game.draftInv.cards, num - 100), nil) else nil)
		end
		Game.srcA = function(abbr, num)
			local c = Game.cardOf(num)
			return (if JS.t(c) then c.a else abbr)
		end
		Game.srcN = function(num)
			local c = Game.cardOf(num)
			return (if JS.t(c) then c.n else num)
		end
		Game.idA = function(p) return Game.srcA(p.T.abbr, p.num) end
		Game.idN = function(p) return Game.srcN(p.num) end
		Game.shirtN = function(num)
			local c = Game.cardOf(num)
			return (if JS.t(c) then Game.shirtOf(c.a, c.n) else num)
		end
	end
end
