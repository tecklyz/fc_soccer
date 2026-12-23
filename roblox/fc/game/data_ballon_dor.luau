-- Made from src/data/ballon-dor.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local BDO_LIST, BDO_SAME
	-- Every men's Ballon d'Or winner up to 2026, plus Lamine Yamal and Mbappé. They are cards of a team of their own, which only the
	-- Ballon d'Or draft uses: nobody can pick it for a match, and its cards aren't in the other drafts or the shop.
	-- One player per line, and his line is his card number, so only add new players at the end:
	-- name | position | shirt number | years he won it | look code and playstyle, if he isn't in another team
	-- the number on the back of a player's shirt
	-- what his card says: the year he won it, or how many times
	Game.bdoTag = function(a, n)
		local p = Game.bdoOf(a, n)
		if not JS.t(p) then
			return ""
		end
		local y = p.years
		return (if not JS.t(JS.len(y)) then "Future star" else (if (JS.len(y) or NaN) > 1 then "Winner ×" .. JS.s(JS.len(y)) else "Winner " .. JS.s(JS.at(y, 0))))
	end
	
	-- runs once, after every module has its functions
	return function()
		BDO_LIST = "\nYashin | GK | 1 | 1963 | 2ks0 189 g\nMatthews | RW | 7 | 1956 | 2bv0 175 d\nDi Stéfano | ST | 9 | 1957 1959 | 2lv0 178 e\nKopa | RW | 8 | 1958 | 2ds0 168 d\nLuisito Suárez | CM | 10 | 1960 | 2kq0 175 p\nSívori | ST | 10 | 1961 | 3kf0 163 d\nMasopust | CM | 6 | 1962\nDenis Law | ST | 10 | 1964\nEusébio | ST | 10 | 1965\nBobby Charlton | CAM | 9 | 1966 | 1lv0 173 l\nFlórián Albert | ST | 9 | 1967 | 2dq0 181 d\nGeorge Best | RW | 7 | 1968 | 2kf0 175 d\nRivera | CAM | 10 | 1969 | 2kf0 175 p\nGerd Müller | ST | 9 | 1970\nCruyff | ST | 14 | 1971 1973 1974\nBeckenbauer | CB | 5 | 1972 1976\nBlokhin | LW | 11 | 1975 | 2df0 180 s\nSimonsen | RW | 7 | 1977 | 1yf0 165 d\nKeegan | ST | 7 | 1978 1979 | 2ka0 173 e\nRummenigge | ST | 11 | 1980 1981 | 1yf0 182 f\nPaolo Rossi | ST | 20 | 1982\nPlatini | CAM | 10 | 1983 1984 1985 | 2dc0 178 k\nBelanov | ST | 10 | 1986 | 2df0 174 s\nGullit | CAM | 10 | 1987 | 6ktM 191 e\nVan Basten | ST | 9 | 1988 1989 1992\nMatthäus | CM | 10 | 1990\nPapin | ST | 9 | 1991\nBaggio | CAM | 10 | 1993\nStoichkov | LW | 8 | 1994 | 3ks1 178 l\nWeah | ST | 9 | 1995 | 7ku0 184 s\nSammer | CB | 6 | 1996 | 1rs0 181 b\nRonaldo | ST | 9 | 1997 2002\nZidane | CAM | 10 | 1998\nRivaldo | LW | 10 | 1999 | 5ks0 186 l\nFigo | RW | 7 | 2000\nMichael Owen | ST | 10 | 2001 | 2bs0 173 s\nNedvěd | LM | 11 | 2003\nShevchenko | ST | 7 | 2004\nRonaldinho | LW | 10 | 2005\nCannavaro | CB | 5 | 2006\nKaká | CAM | 22 | 2007\nC. Ronaldo | LW | 7 | 2008 2013 2014 2016 2017\nMessi | RW | 10 | 2009 2010 2011 2012 2015 2019 2021 2023\nModrić | CM | 10 | 2018\nBenzema | ST | 9 | 2022\nRodri | CDM | 16 | 2024\nOusmane Dembélé | RW | 10 | 2025 | 6ku1 178 d\nHarry Kane | ST | 9 | 2026\nLamine Yamal | RW | 10 | | 5kc0 180 d\nMbappé | ST | 10 |\n"
		Game.BDO = JS.ordered({
			name = "Ballon d'Or",
			short = "Ballon d'Or",
			abbr = "BDO",
			rating = 95,
			gk = 0x17140c,
			home = JS.ordered({ body = 0xd9a520, shorts = 0x17140c, socks = 0xd9a520, trim = 0x17140c, num = "#17140c" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "rating", "gk", "home" })
		Game.BDO_PLAYERS = JS.m.split(JS.m.trim(BDO_LIST), "\n"):map(function(l, i)
			local _t1 = JS.m.split(l, "|"):map(function(v) return JS.m.trim(v) end)
			local name = _t1[0]
			local pos = _t1[1]
			local shirt = _t1[2]
			local years = _t1[3]
			local look = _t1[4]
			return {
				n = JS.add(i, 1),
				name = name,
				pos = pos,
				shirt = JS.num(shirt),
				years = (if JS.t(years) then JS.m.split(years, " ") else JS.arr({}, 0)),
				look = (if JS.t(look) then JS.m.slice(look, 0, -2) else ""),
				play = (if JS.t(look) then JS.m.slice(look, -1) else ""),
			}
		end)
		JS.put(Game.DEFAULT_NAMES, Game.BDO.abbr, JS.Object.fromEntries(Game.BDO_PLAYERS:map(function(p) return JS.arr({ [0] = p.n, p.name }, 2) end)))
		Game.bdoOf = function(a, n) return JS.or_(a == Game.BDO.abbr and JS.at(Game.BDO_PLAYERS, n - 1), nil) end
		Game.shirtOf = function(a, n)
			return JS.nn(JS.opt(Game.bdoOf(a, n), function(_t2)
				return _t2.shirt
			end), function() return n end)
		end
		-- The stars keep their own celebrations and tricks, which belong to their number in another team
		BDO_SAME = JS.ordered({
			["C. Ronaldo"] = JS.arr({ [0] = "RMA", 7 }, 2),
			Messi = JS.arr({ [0] = "BAR", 10 }, 2),
			Ronaldo = JS.arr({ [0] = "BRA", 9 }, 2),
			Ronaldinho = JS.arr({ [0] = "BRA", 10 }, 2),
			Rivaldo = JS.arr({ [0] = "BRA", 8 }, 2),
			["Kaká"] = JS.arr({ [0] = "BRA", 8 }, 2),
		}, { "C. Ronaldo", "Messi", "Ronaldo", "Ronaldinho", "Rivaldo", "Kaká" })
		Game.starOf = function(a, n)
			return JS.orf(JS.at(BDO_SAME, JS.opt(Game.bdoOf(a, n), function(_t3)
				return _t3.name
			end)), function() return JS.arr({ [0] = a, n }, 2) end)
		end
		-- face shapes for the players who aren't in another team, written the same way as in player-faces.js
		Game.BDO_FACES = "\nYashin: long.3 cheek+.3 cheekV-.3 noseL+.3 jaw+.2\nMatthews: long.3 thin.4 noseL+.3 old.2 forehead+.2 cheekV-.3\nDi Stéfano: round.2 forehead+.3 noseL+.3 old.1 jaw+.2\nKopa: square.3 jaw+.2 noseL+.2 browF.2\nLuisito Suárez: oval.3 noseL+.3 jaw+.2 thin.1\nSívori: round.3 browF.3 noseW+.2 cheek+.2\nBobby Charlton: long.2 noseL+.2 forehead+.3 cheek+.2\nFlórián Albert: oval.4 jaw+.2 noseL+.2\nGeorge Best: oval.3 jaw+.2 chinW+.1 browF.2 cheek+.2\nRivera: oval.4 thin.2 noseL+.2 young.2\nBlokhin: long.2 cheek+.3 jaw+.2 thin.2\nSimonsen: round.3 young.3 cheek+.2 chinW-.2\nKeegan: square.2 jaw+.2 noseW+.1 cheek+.3\nRummenigge: rect.3 jaw+.3 cheekV+.2 noseW+.1\nPlatini: oval.3 noseL+.3 lips+.1 eyeDown.2\nBelanov: rect.2 cheek+.3 noseL+.2 thin.2\nGullit: rect.3 jaw+.3 cheek+.3 lips+.2 noseW+.2\nStoichkov: square.3 jaw+.3 browF.4 noseL+.2\nWeah: oval.3 cheek+.3 lips+.3 noseW+.3\nSammer: long.3 thin.3 noseL+.2 cheekV-.3 forehead+.2\nRivaldo: long.4 thin.4 cheek+.4 cheekV-.4 lips+.2\nMichael Owen: round.3 young.3 chinW-.1 lips-.1 noseW+.1\nOusmane Dembélé: long.3 thin.4 lips+.3 noseW+.2 cheek+.2 young.1\nLamine Yamal: oval.3 young.5 lips+.3 noseW+.2 thin.1\n"
		JS.Object.assign(Game.STAR_LOOKS, JS.ordered({
			["Lamine Yamal"] = JS.ordered({ auto = true, skin = 0x8d5f46 }, { "auto", "skin" }),
			Keegan = JS.ordered({
				auto = true,
				cut = { fluff = JS.ordered({ h = 0.026, layers = 11, round = 0.6, rep = 2.6 }, { "h", "layers", "round", "rep" }) },
			}, { "auto", "cut" }),
		}, { "Lamine Yamal", "Keegan" }))
	end
end
