-- Made from src/match/ratings.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local ovrCache, POS_GRP, MAX_OVR, POS_LINE, LINE_NAME, lineOf, oopP
	-- ----- AI -----
	Game.steer = function(p, tx, tz, spd, dt)
		local dx = tx - p.pos.x
		local dz = tz - p.pos.z
		local d = JS.hypot(dx, dz)
		local vx = 0
		local vz = 0
		if d > 0.25 then
			local s = spd * math.min(1, d / 2.5)
			vx = dx / d * s
			vz = dz / d * s
		end
		Game.accel(p, vx, vz, dt)
	end
	
	-- ----- OVR: every player starts with a rating from 110 to 124; ranking up takes him to 129, the elite rank to 130 -----
	-- Tecklyz and the star 7s, 10s and 9s are 124. Real Madrid 119–124; everyone else 110–124 depending on the club.
	-- a card keeps the player's full rating, even when he's from your own starter club (whose own squad is rated 92–100)
	-- what a card is rated before ranking up: c.o when the draft gave him another rating than he has in his team
	Game.cardOvr = function(num)
		local c = Game.cardOf(num)
		return Game.rankedOvr(Game.cardBase(c), JS.andf(Game.saveRatings(), function() return Game.upg[JS.key(Game.cardKey(c))] end))
	end
	
	Game.ovrFor = function(abbr, num)
		local c = Game.cardOf(num)
		if JS.t(c) then
			return Game.cardOvr(num)
		end
		do
			local o = Game.h2hOppOvr(abbr, num)
			if JS.t(o) then
				return o
			end
		end
		local b = Game.ovrBase(abbr, num)
		local u = JS.andf(Game.saveRatings(), function() return Game.upg[JS.s(abbr) .. "#" .. JS.s(num)] end)
		return Game.rankedOvr(b, u)
	end
	
	-- your starter club's own players (My Club) are rated 92–100: draft better ones to improve the team
	Game.starterOvr = function(a, n)
		local h = 2166136261
		for _, ch in JS.each("st#" .. JS.s(a) .. "#" .. JS.s(n)) do
			h = JS.imul(JS.bxor(h, JS.m.charCodeAt(ch, 0)), 16777619)
		end
		h = JS.bxor(h, JS.ushr(h, 15))
		return 92 + math.fmod(JS.ushr(h, 0), 9)
	end
	
	Game.ovrBase = function(abbr, num)
		do
			local c = Game.cardOf(num)
			if JS.t(c) then
				return Game.cardBase(c)
			end
		end
		do
			local mine = nil
			local ok0, done0, val0 = pcall(function()
				mine = Game.draftInv.myClub
			end)
			if JS.t(mine) and JS.t(Game.saveRatings()) and abbr == mine and (num or NaN) >= 1 and (num or NaN) <= 16 then
				return Game.starterOvr(abbr, num)
			end
		end
		return Game.fullOvr(abbr, num)
	end
	
	Game.fullOvr = function(abbr, num)
		local key = JS.s(abbr) .. "#" .. JS.s(num)
		local c0 = ovrCache:get(key)
		if JS.t(c0) then
			return c0
		end
		local v
		local role = Game.roleOfNum(abbr, num)
		if abbr == "TEC" or abbr == Game.BDO.abbr or Game.OVR_STAR[JS.key(abbr)] == num or (abbr == "BAY" or abbr == "GER") and num == 1 then
			v = Game.BASE_MAX
		else
			local h = 11
			for _, ch in JS.each(key) do
				h = JS.ushr(h * 131 + JS.m.charCodeAt(ch, 0), 0)
			end
			local noise = math.fmod(h, 9) - 4
			local r = JS.or_(JS.or_(Game.clubOf(abbr), {}).rating, 75)
			local lo = (if abbr == "RMA" then 119 else 110)
			local hi = Game.BASE_MAX
			local centre = (if abbr == "RMA" then 124 else Game.clamp(110 + (r - 62) * (15 / 30), 112, 125))
			v = JS.round(Game.clamp(centre + noise + (if role == "FWD" then 1 else (if role == "DEF" then -1 else 0)) - (if (num or NaN) >= 12 then 2 else 0), lo, hi))
		end
		ovrCache:set(key, v)
		return v
	end
	
	-- a player out of his position (e.g. a striker at centre-back) plays at 80% of his OVR.
	-- Close positions don't count: CDM/CM/CAM, any full-back/wing-back, any winger/wide midfielder.
	-- A player with the full OVR (130) can play every position in his part of the team: attack, midfield or defence.
	-- 'attacking', 'midfield' or 'defending' for a full-OVR player, otherwise ''
	oopP = function(p)
		local ok1, done1, val1 = pcall(function()
			if not JS.t(p) or not JS.t(p.f) or not JS.t(p.T) or not JS.t(Game.luMap(p.T.abbr)) then
				return true, false
			end
			return true, not JS.t(Game.posClose(Game.natPos(p.T.abbr, p.num, Game.formIdx[JS.key(p.team)]), Game.posOf(p.f), Game.ovrFor(p.T.abbr, p.num)))
		end)
		if not ok1 then
			local e = { message = done1 }
			return false
		end
		if ok1 and done1 then return val1 end
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.BASE_MAX = 124
		Game.OVR_STAR = JS.ordered({ MUN = 7, RMA = 7, NAS = 7, JUV = 7, POR = 7, BAR = 10, MIA = 10, ARG = 10, MCI = 9, NOR = 9 }, { "MUN", "RMA", "NAS", "JUV", "POR", "BAR", "MIA", "ARG", "MCI", "NOR" })
		ovrCache = JS.Map.new()
		Game.cardBase = function(c) return (if JS.t(c.o) then c.o else Game.fullOvr(c.a, c.n)) end
		POS_GRP = JS.ordered({
			GK = "GK",
			CB = "CB",
			LB = "FB",
			RB = "FB",
			LWB = "FB",
			RWB = "FB",
			CDM = "MID",
			CM = "MID",
			CAM = "MID",
			LM = "WIDE",
			RM = "WIDE",
			LW = "WIDE",
			RW = "WIDE",
			ST = "ST",
		}, { "GK", "CB", "LB", "RB", "LWB", "RWB", "CDM", "CM", "CAM", "LM", "RM", "LW", "RW", "ST" })
		MAX_OVR = 130
		POS_LINE = JS.ordered({
			ATT = JS.arr({ [0] = "ST", "LW", "RW" }, 3),
			MID = JS.arr({ [0] = "CDM", "CM", "CAM", "LM", "RM" }, 5),
			DEF = JS.arr({ [0] = "CB", "LB", "RB", "LWB", "RWB" }, 5),
		}, { "ATT", "MID", "DEF" })
		LINE_NAME = JS.ordered({ ATT = "attacking", MID = "midfield", DEF = "defending" }, { "ATT", "MID", "DEF" })
		lineOf = function(pos)
			return JS.Object.keys(POS_LINE):find(function(k) return JS.m.includes(POS_LINE[JS.key(k)], pos) end)
		end
		Game.posClose = function(a, b, ovr)
			if ovr == nil then ovr = 0 end
			return not JS.t(a) or not JS.t(b) or JS.or_(POS_GRP[JS.key(a)], a) == JS.or_(POS_GRP[JS.key(b)], b) or (ovr or NaN) >= MAX_OVR and not not JS.t(lineOf(a)) and lineOf(a) == lineOf(b)
		end
		Game.allRound = function(pos, ovr) return JS.or_((ovr or NaN) >= MAX_OVR and LINE_NAME[JS.key(lineOf(pos))], "") end
		Game.ovrP = function(p)
			if not JS.t(p) or not JS.t(p.T) or not JS.t(p.T.abbr) then
				return 120
			end
			local o = Game.ovrFor(p.T.abbr, p.num)
			return (if JS.t(oopP(p)) then JS.round(o * 0.8) else o)
		end
		Game.ovrQ = function(p)
			local o = Game.ovrP(p)
			return (if (o or NaN) >= 110 then Game.clamp((o - 110) / 20, 0, 1) else math.max(-0.5, (o - 110) / 40))
		end
	end
end
