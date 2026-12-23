-- Made from src/data/clubs.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local LEGENDS, NK
	-- runs once, after every module has its functions
	return function()
		-- ----- Teams & players -----
		Game.W = 0xf4f4f0
		Game.K = 0x111111
		-- Club colours only: plain, striped or contrast-sleeve shirts. No crests, sponsors or player names.
		Game.CLUBS = JS.arr({ [0] = JS.ordered({
			name = "Real Madrid CF",
			short = "Real Madrid",
			abbr = "RMA",
			home = JS.ordered({ body = Game.W, shorts = Game.W, socks = Game.W, trim = 0x2b3a67, num = "#2b3a67" }, { "body", "shorts", "socks", "trim", "num" }),
			away = JS.ordered({ body = 0x1d2a52, shorts = 0x1d2a52, socks = 0x1d2a52, trim = Game.W, num = "#f4f4f0" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "FC Barcelona",
			short = "Barcelona",
			abbr = "BAR",
			home = JS.ordered({
				body = 0xa50044,
				stripe = 0x004d98,
				shorts = 0x004d98,
				socks = 0x004d98,
				trim = 0xedbb00,
				num = "#edbb00",
				numStroke = "#1a1a2e",
			}, { "body", "stripe", "shorts", "socks", "trim", "num", "numStroke" }),
			away = JS.ordered({ body = 0xedbb00, shorts = 0xedbb00, socks = 0xedbb00, trim = 0xa50044, num = "#a50044" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "Manchester United",
			short = "Man United",
			abbr = "MUN",
			home = JS.ordered({ body = 0xda291c, shorts = Game.W, socks = Game.K, trim = Game.K, num = "#f4f4f0" }, { "body", "shorts", "socks", "trim", "num" }),
			away = JS.ordered({ body = Game.W, shorts = Game.K, socks = Game.W, trim = 0xda291c, num = "#111111" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "Manchester City",
			short = "Man City",
			abbr = "MCI",
			home = JS.ordered({ body = 0x6cabdd, shorts = Game.W, socks = 0x6cabdd, trim = 0x1c2c5b, num = "#1c2c5b" }, { "body", "shorts", "socks", "trim", "num" }),
			away = JS.ordered({ body = 0x1c2c5b, shorts = 0x1c2c5b, socks = 0x1c2c5b, trim = 0x6cabdd, num = "#6cabdd" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "Arsenal",
			short = "Arsenal",
			abbr = "ARS",
			home = JS.ordered({ body = 0xdb0007, sleeve = Game.W, shorts = Game.W, socks = Game.W, trim = Game.W, num = "#f4f4f0" }, { "body", "sleeve", "shorts", "socks", "trim", "num" }),
			away = JS.ordered({ body = 0xf2c94c, shorts = 0x1b2a4a, socks = 0xf2c94c, trim = 0x1b2a4a, num = "#1b2a4a" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "Santos FC",
			short = "Santos",
			abbr = "SAN",
			home = JS.ordered({ body = Game.W, shorts = Game.W, socks = Game.W, trim = Game.K, num = "#111111" }, { "body", "shorts", "socks", "trim", "num" }),
			away = JS.ordered({
				body = Game.K,
				stripe = Game.W,
				shorts = Game.K,
				socks = Game.K,
				trim = Game.W,
				num = "#111111",
				numStroke = "#f4f4f0",
			}, { "body", "stripe", "shorts", "socks", "trim", "num", "numStroke" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "Juventus FC",
			short = "Juventus",
			abbr = "JUV",
			home = JS.ordered({
				body = Game.W,
				stripe = Game.K,
				shorts = Game.W,
				socks = Game.W,
				trim = Game.K,
				num = "#111111",
				numStroke = "#f4f4f0",
			}, { "body", "stripe", "shorts", "socks", "trim", "num", "numStroke" }),
			away = JS.ordered({ body = 0xf2a7c3, shorts = Game.K, socks = 0xf2a7c3, trim = Game.K, num = "#111111" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "Al Nassr",
			short = "Al Nassr",
			abbr = "NAS",
			home = JS.ordered({ body = 0xfcd116, shorts = 0x1e3f99, socks = 0xfcd116, trim = 0x1e3f99, num = "#1e3f99" }, { "body", "shorts", "socks", "trim", "num" }),
			away = JS.ordered({ body = 0x1e3f99, shorts = 0x1e3f99, socks = 0x1e3f99, trim = 0xfcd116, num = "#fcd116" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "Inter Miami CF",
			short = "Inter Miami",
			abbr = "MIA",
			home = JS.ordered({ body = 0xf7b5cd, shorts = 0xf7b5cd, socks = 0xf7b5cd, trim = 0x231f20, num = "#231f20" }, { "body", "shorts", "socks", "trim", "num" }),
			away = JS.ordered({ body = 0x231f20, shorts = 0x231f20, socks = 0x231f20, trim = 0xf7b5cd, num = "#f7b5cd" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "Inter Milan",
			short = "Inter",
			abbr = "INT",
			home = JS.ordered({
				body = 0x0068a8,
				stripe = Game.K,
				shorts = Game.K,
				socks = Game.K,
				trim = 0xc9a227,
				num = "#f4f4f0",
				numStroke = "#111111",
			}, { "body", "stripe", "shorts", "socks", "trim", "num", "numStroke" }),
			away = JS.ordered({ body = Game.W, shorts = Game.W, socks = Game.W, trim = 0x0068a8, num = "#0068a8" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "AC Milan",
			short = "AC Milan",
			abbr = "MIL",
			home = JS.ordered({
				body = 0xd51e2b,
				stripe = Game.K,
				shorts = Game.W,
				socks = Game.K,
				trim = Game.K,
				num = "#f4f4f0",
				numStroke = "#111111",
			}, { "body", "stripe", "shorts", "socks", "trim", "num", "numStroke" }),
			away = JS.ordered({ body = Game.W, shorts = Game.W, socks = Game.W, trim = 0xd51e2b, num = "#d51e2b" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "Atlético Madrid",
			short = "Atlético",
			abbr = "ATM",
			home = JS.ordered({
				body = 0xcb3524,
				stripe = Game.W,
				shorts = 0x272e61,
				socks = 0xcb3524,
				trim = 0x272e61,
				num = "#272e61",
				numStroke = "#f4f4f0",
			}, { "body", "stripe", "shorts", "socks", "trim", "num", "numStroke" }),
			away = JS.ordered({ body = 0x272e61, shorts = 0x272e61, socks = 0x272e61, trim = 0xcb3524, num = "#cb3524" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }), JS.ordered({
			name = "Legends",
			short = "Legend",
			abbr = "TEC",
			home = JS.ordered({ body = 0xe8b923, shorts = 0x111318, socks = 0xe8b923, trim = 0x111318, num = "#111318" }, { "body", "shorts", "socks", "trim", "num" }),
			away = JS.ordered({ body = Game.W, shorts = 0x111318, socks = Game.W, trim = 0xe8b923, num = "#111318" }, { "body", "shorts", "socks", "trim", "num" }),
		}, { "name", "short", "abbr", "home", "away" }) }, 13)
		-- National teams for World Cup mode: colours only (no crests). rating drives simulated results and the seeded draw.
		LEGENDS = Game.CLUBS:pop()
		Game.CLUB_N = JS.len(Game.CLUBS)
		NK = function(body, shorts, socks, trim, num, x)
			return JS.Object.assign({ body = body, shorts = shorts, socks = socks, trim = trim, num = num }, JS.or_(x, {}))
		end
		Game.NATIONS = (JS.arr({ [0] = JS.arr({ [0] = "ESP", "Spain", 88, NK(0xc60b1e, 0x1d2a5b, 0x1d2a5b, 0xf1bf00, "#f1bf00"), (NK(0xf2efe6, 0xf2efe6, 0xf2efe6, 0xc60b1e, "#c60b1e")) }, 5), JS.arr({ [0] = "FRA", "France", 89, NK(0x1f2f6b, Game.W, 0xd0202e, Game.W, "#f4f4f0"), (NK(Game.W, 0x1f2f6b, Game.W, 0x1f2f6b, "#1f2f6b")) }, 5), JS.arr({ [0] = "ENG", "England", 87, NK(Game.W, 0x1b2a4a, Game.W, 0x1b2a4a, "#1b2a4a"), (NK(0xc8102e, 0xc8102e, 0xc8102e, 0x1b2a4a, "#f4f4f0")) }, 5), JS.arr({ [0] = "POR", "Portugal", 86, NK(0xb5121b, 0x0b6b3a, 0xb5121b, 0xd4a634, "#f4f4f0"), (NK(0xf2efe6, 0xf2efe6, 0xf2efe6, 0x0b6b3a, "#0b6b3a")) }, 5), JS.arr({ [0] = "GER", "Germany", 86, NK(Game.W, Game.K, Game.W, Game.K, "#111111"), (NK(0x2b2d42, 0x2b2d42, 0x2b2d42, 0xd4a634, "#f4f4f0")) }, 5), JS.arr({ [0] = "ITA", "Italy", 84, NK(0x1d5fbf, Game.W, 0x1d5fbf, Game.W, "#f4f4f0"), (NK(Game.W, 0x1d5fbf, Game.W, 0x1d5fbf, "#1d5fbf")) }, 5), JS.arr({ [0] = "NED", "Netherlands", 85, NK(0xf36c21, 0xf36c21, 0xf36c21, Game.K, "#111111"), (NK(0x1b2a4a, 0x1b2a4a, 0x1b2a4a, 0xf36c21, "#f36c21")) }, 5), JS.arr({ [0] = "BEL", "Belgium", 83, NK(0xc8102e, 0xc8102e, 0xc8102e, 0xd4a634, "#d4a634"), (NK(Game.W, Game.W, Game.W, 0xc8102e, "#c8102e")) }, 5), JS.arr({ [0] = "CRO", "Croatia", 82, NK(Game.W, Game.W, 0x1d3f8f, 0x1d3f8f, "#1d3f8f", JS.ordered({ stripe = 0xd0202e, numStroke = "#f4f4f0" }, { "stripe", "numStroke" })), (NK(0x1b2a4a, 0x1b2a4a, 0x1b2a4a, 0xd0202e, "#f4f4f0")) }, 5), JS.arr({ [0] = "DEN", "Denmark", 80, NK(0xc8102e, Game.W, 0xc8102e, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xc8102e, "#c8102e")) }, 5), JS.arr({ [0] = "SUI", "Switzerland", 79, NK(0xd52b1e, 0xd52b1e, 0xd52b1e, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xd52b1e, "#d52b1e")) }, 5), JS.arr({ [0] = "AUT", "Austria", 78, NK(0xc8102e, Game.W, 0xc8102e, Game.W, "#f4f4f0"), (NK(Game.W, Game.K, Game.W, 0xc8102e, "#111111")) }, 5), JS.arr({ [0] = "NOR", "Norway", 78, NK(0xba0c2f, Game.W, 0x00205b, 0x00205b, "#f4f4f0"), (NK(Game.W, 0x00205b, Game.W, 0xba0c2f, "#00205b")) }, 5), JS.arr({ [0] = "SWE", "Sweden", 76, NK(0xfecc02, 0x006aa7, 0xfecc02, 0x006aa7, "#006aa7"), (NK(0x006aa7, 0x006aa7, 0x006aa7, 0xfecc02, "#fecc02")) }, 5), JS.arr({ [0] = "POL", "Poland", 76, NK(Game.W, 0xdc143c, Game.W, 0xdc143c, "#dc143c"), (NK(0xdc143c, 0xdc143c, 0xdc143c, Game.W, "#f4f4f0")) }, 5), JS.arr({ [0] = "UKR", "Ukraine", 76, NK(0xffd500, 0xffd500, 0xffd500, 0x005bbb, "#005bbb"), (NK(0x005bbb, 0x005bbb, 0x005bbb, 0xffd500, "#ffd500")) }, 5), JS.arr({ [0] = "TUR", "Turkey", 78, NK(0xe30a17, Game.W, 0xe30a17, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xe30a17, "#e30a17")) }, 5), JS.arr({ [0] = "SRB", "Serbia", 75, NK(0xc6363c, 0x0c4076, Game.W, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xc6363c, "#c6363c")) }, 5), JS.arr({ [0] = "HUN", "Hungary", 75, NK(0xcd2a3e, Game.W, 0x436f4d, 0x436f4d, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xcd2a3e, "#cd2a3e")) }, 5), JS.arr({ [0] = "CZE", "Czech Republic", 75, NK(0xd7141a, Game.W, 0x11457e, 0x11457e, "#f4f4f0"), (NK(Game.W, 0x11457e, Game.W, 0xd7141a, "#11457e")) }, 5), JS.arr({ [0] = "GRE", "Greece", 72, NK(0x0d5eaf, 0x0d5eaf, 0x0d5eaf, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0x0d5eaf, "#0d5eaf")) }, 5), JS.arr({ [0] = "SCO", "Scotland", 74, NK(0x0b1f4b, Game.W, 0x0b1f4b, Game.W, "#f4f4f0"), (NK(0xf2efe6, 0x0b1f4b, Game.W, 0x0b1f4b, "#0b1f4b")) }, 5), JS.arr({ [0] = "WAL", "Wales", 72, NK(0xc8102e, 0xc8102e, 0xc8102e, 0x00b140, "#f4f4f0"), (NK(0x1f6e43, 0x1f6e43, 0x1f6e43, Game.W, "#f4f4f0")) }, 5), JS.arr({ [0] = "ROU", "Romania", 72, NK(0xfcd116, 0x002b7f, 0xce1126, 0x002b7f, "#002b7f"), (NK(0xce1126, 0xce1126, 0xce1126, 0xfcd116, "#fcd116")) }, 5), JS.arr({ [0] = "ARG", "Argentina", 90, NK(Game.W, Game.K, Game.W, Game.K, "#111111", JS.ordered({ stripe = 0x75aadb, numStroke = "#f4f4f0" }, { "stripe", "numStroke" })), (NK(0x2b2a66, 0x2b2a66, 0x2b2a66, 0x75aadb, "#75aadb")) }, 5), JS.arr({ [0] = "BRA", "Brazil", 87, NK(0xf8d700, 0x1a4fa0, Game.W, 0x009b3a, "#1a4fa0"), (NK(0x1a4fa0, Game.W, 0x1a4fa0, 0xf8d700, "#f8d700")) }, 5), JS.arr({ [0] = "URU", "Uruguay", 80, NK(0x5cbfeb, Game.K, Game.K, Game.W, "#111111"), (NK(Game.W, Game.K, Game.W, 0x5cbfeb, "#111111")) }, 5), JS.arr({ [0] = "COL", "Colombia", 80, NK(0xfcd116, 0x003893, 0xce1126, 0x003893, "#003893"), (NK(0x1b2a4a, 0x1b2a4a, 0x1b2a4a, 0xfcd116, "#fcd116")) }, 5), JS.arr({ [0] = "ECU", "Ecuador", 76, NK(0xffd100, 0x034ea2, 0xed1c24, 0x034ea2, "#034ea2"), (NK(0x034ea2, 0x034ea2, 0x034ea2, 0xffd100, "#ffd100")) }, 5), JS.arr({ [0] = "CHI", "Chile", 72, NK(0xd52b1e, 0x0039a6, Game.W, Game.W, "#f4f4f0"), (NK(Game.W, 0x0039a6, Game.W, 0xd52b1e, "#d52b1e")) }, 5), JS.arr({ [0] = "PAR", "Paraguay", 72, NK(Game.W, 0x0038a8, 0x0038a8, 0x0038a8, "#0038a8", JS.ordered({ stripe = 0xd52b1e, numStroke = "#f4f4f0" }, { "stripe", "numStroke" })), (NK(0x0038a8, 0x0038a8, 0x0038a8, 0xd52b1e, "#f4f4f0")) }, 5), JS.arr({ [0] = "PER", "Peru", 71, NK(Game.W, Game.W, Game.W, 0xd91023, "#d91023"), (NK(0xd91023, 0xd91023, 0xd91023, Game.W, "#f4f4f0")) }, 5), JS.arr({ [0] = "MAR", "Morocco", 81, NK(0xc1272d, 0x006233, 0xc1272d, 0x006233, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xc1272d, "#c1272d")) }, 5), JS.arr({ [0] = "SEN", "Senegal", 79, NK(Game.W, Game.W, Game.W, 0x00853f, "#00853f"), (NK(0x00853f, 0x00853f, 0x00853f, 0xfdef42, "#fdef42")) }, 5), JS.arr({ [0] = "EGY", "Egypt", 74, NK(0xce1126, Game.W, Game.K, Game.K, "#f4f4f0"), (NK(Game.W, Game.K, Game.W, 0xce1126, "#ce1126")) }, 5), JS.arr({ [0] = "NGA", "Nigeria", 76, NK(0x008751, Game.W, 0x008751, Game.W, "#f4f4f0"), (NK(Game.W, 0x008751, Game.W, 0x008751, "#008751")) }, 5), JS.arr({ [0] = "CIV", "Ivory Coast", 76, NK(0xf77f00, Game.W, 0x009e60, 0x009e60, "#f4f4f0"), (NK(Game.W, 0xf77f00, Game.W, 0x009e60, "#009e60")) }, 5), JS.arr({ [0] = "CMR", "Cameroon", 74, NK(0x007a5e, 0xce1126, 0xfcd116, 0xfcd116, "#fcd116"), (NK(0xfcd116, 0x007a5e, 0xfcd116, 0x007a5e, "#007a5e")) }, 5), JS.arr({ [0] = "ALG", "Algeria", 74, NK(Game.W, Game.W, Game.W, 0x006233, "#006233"), (NK(0x006233, 0x006233, 0x006233, Game.W, "#f4f4f0")) }, 5), JS.arr({ [0] = "JPN", "Japan", 79, NK(0x1b3a8f, Game.W, 0x1b3a8f, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0x1b3a8f, "#1b3a8f")) }, 5), JS.arr({ [0] = "KOR", "South Korea", 77, NK(0xcd2e3a, Game.K, 0xcd2e3a, Game.K, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xcd2e3a, "#cd2e3a")) }, 5), JS.arr({ [0] = "IRN", "Iran", 73, NK(Game.W, Game.W, Game.W, 0x239f40, "#239f40"), (NK(0xda0000, 0xda0000, 0xda0000, Game.W, "#f4f4f0")) }, 5), JS.arr({ [0] = "AUS", "Australia", 73, NK(0xffcd00, 0x00843d, 0xffcd00, 0x00843d, "#00843d"), (NK(0x1b2a4a, 0x1b2a4a, 0x1b2a4a, 0xffcd00, "#ffcd00")) }, 5), JS.arr({ [0] = "KSA", "Saudi Arabia", 70, NK(Game.W, Game.W, Game.W, 0x006c35, "#006c35"), (NK(0x006c35, 0x006c35, 0x006c35, Game.W, "#f4f4f0")) }, 5), JS.arr({ [0] = "USA", "United States", 78, NK(Game.W, 0x1b2a4a, Game.W, 0xb22234, "#1b2a4a"), (NK(0x1b2a4a, 0x1b2a4a, 0x1b2a4a, 0xb22234, "#f4f4f0")) }, 5), JS.arr({ [0] = "MEX", "Mexico", 77, NK(0x006847, Game.W, 0xce1126, Game.W, "#f4f4f0"), (NK(0xf2efe6, 0x006847, Game.W, 0x006847, "#006847")) }, 5), JS.arr({ [0] = "CAN", "Canada", 75, NK(0xd52b1e, 0xd52b1e, 0xd52b1e, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xd52b1e, "#d52b1e")) }, 5), JS.arr({ [0] = "CRC", "Costa Rica", 70, NK(0xce1126, 0x002b7f, Game.W, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0x002b7f, "#002b7f")) }, 5) }, 48)):map(function(_t1)
			local abbr = _t1[0]
			local name = _t1[1]
			local rating = _t1[2]
			local home = _t1[3]
			local away = _t1[4]
			return { name = name, short = name, abbr = abbr, rating = rating, home = home, away = away, nation = true }
		end)
		Game.CLUBS:push(JS.unpack(Game.NATIONS))
		-- Extra clubs for Champions League mode (colours only, no crests), plus strength ratings for every club used in simulated results
		Game.UCL_EXTRA = (JS.arr({ [0] = JS.arr({ [0] = "LIV", "Liverpool", 88, NK(0xc8102e, 0xc8102e, 0xc8102e, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xc8102e, "#c8102e")) }, 5), JS.arr({ [0] = "CHE", "Chelsea", 83, NK(0x034694, 0x034694, Game.W, Game.W, "#f4f4f0"), (NK(0xf2efe6, 0x034694, Game.W, 0x034694, "#034694")) }, 5), JS.arr({ [0] = "TOT", "Tottenham Hotspur", 81, NK(Game.W, 0x132257, Game.W, 0x132257, "#132257"), (NK(0x132257, 0x132257, 0x132257, Game.W, "#f4f4f0")) }, 5), JS.arr({ [0] = "NEW", "Newcastle United", 81, NK(Game.W, Game.K, Game.K, Game.K, "#111111", JS.ordered({ stripe = Game.K, numStroke = "#f4f4f0" }, { "stripe", "numStroke" })), (NK(0x1b2a4a, 0x1b2a4a, 0x1b2a4a, Game.W, "#f4f4f0")) }, 5), JS.arr({ [0] = "BAY", "Bayern Munich", 88, NK(0xdc052d, 0xdc052d, 0xdc052d, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xdc052d, "#dc052d")) }, 5), JS.arr({ [0] = "BVB", "Borussia Dortmund", 83, NK(0xfde100, Game.K, 0xfde100, Game.K, "#111111"), (NK(Game.K, Game.K, Game.K, 0xfde100, "#fde100")) }, 5), JS.arr({ [0] = "LEV", "Bayer Leverkusen", 84, NK(0xe32221, Game.K, Game.K, Game.K, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xe32221, "#e32221")) }, 5), JS.arr({ [0] = "RBL", "RB Leipzig", 80, NK(Game.W, Game.W, Game.W, 0xdd0741, "#dd0741"), (NK(0x0c2043, 0x0c2043, 0x0c2043, 0xdd0741, "#f4f4f0")) }, 5), JS.arr({ [0] = "SGE", "Eintracht Frankfurt", 78, NK(Game.W, Game.K, Game.K, 0xe1000f, "#111111"), (NK(Game.K, Game.K, Game.K, 0xe1000f, "#f4f4f0")) }, 5), JS.arr({ [0] = "PSG", "Paris Saint-Germain", 87, NK(0x004170, 0x004170, 0x004170, 0xda291c, "#f4f4f0"), (NK(Game.W, 0x004170, Game.W, 0x004170, "#004170")) }, 5), JS.arr({ [0] = "OLM", "Marseille", 78, NK(Game.W, Game.W, Game.W, 0x2faee0, "#2faee0"), (NK(0x2faee0, 0x2faee0, 0x2faee0, Game.W, "#f4f4f0")) }, 5), JS.arr({ [0] = "ASM", "Monaco", 78, NK(0xe51b22, Game.W, 0xe51b22, Game.W, "#f4f4f0", { sleeve = Game.W }), (NK(Game.W, Game.W, Game.W, 0xe51b22, "#e51b22")) }, 5), JS.arr({ [0] = "LYO", "Lyon", 77, NK(Game.W, Game.W, Game.W, 0xda0812, "#1c3f94"), (NK(0x1c3f94, 0x1c3f94, 0x1c3f94, 0xda0812, "#f4f4f0")) }, 5), JS.arr({ [0] = "LIL", "Lille", 78, NK(0xe01e13, 0x24216a, 0xe01e13, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0x24216a, "#24216a")) }, 5), JS.arr({ [0] = "NAP", "Napoli", 82, NK(0x12a0d7, Game.W, 0x12a0d7, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0x12a0d7, "#12a0d7")) }, 5), JS.arr({ [0] = "ROM", "Roma", 79, NK(0x8e1f2f, Game.W, 0x8e1f2f, 0xf0bc42, "#f0bc42"), (NK(Game.W, Game.W, Game.W, 0x8e1f2f, "#8e1f2f")) }, 5), JS.arr({ [0] = "ATA", "Atalanta", 81, NK(0x1e71b8, Game.K, Game.K, Game.K, "#f4f4f0", JS.ordered({ stripe = Game.K, numStroke = "#111111" }, { "stripe", "numStroke" })), (NK(Game.W, Game.W, Game.W, 0x1e71b8, "#1e71b8")) }, 5), JS.arr({ [0] = "LAZ", "Lazio", 78, NK(0x87d8f7, Game.W, 0x87d8f7, 0x14234a, "#14234a"), (NK(0x14234a, 0x14234a, 0x14234a, 0x87d8f7, "#87d8f7")) }, 5), JS.arr({ [0] = "BEN", "Benfica", 80, NK(0xe31b23, Game.W, 0xe31b23, Game.W, "#f4f4f0"), (NK(Game.K, Game.K, Game.K, 0xe31b23, "#f4f4f0")) }, 5), JS.arr({ [0] = "FCP", "Porto", 79, NK(Game.W, 0x0b3d91, 0x0b3d91, 0x0b3d91, "#0b3d91", JS.ordered({ stripe = 0x0b3d91, numStroke = "#f4f4f0" }, { "stripe", "numStroke" })), (NK(0xf7a600, 0xf7a600, 0xf7a600, 0x0b3d91, "#0b3d91")) }, 5), JS.arr({ [0] = "SCP", "Sporting CP", 79, NK(Game.W, Game.K, 0x008057, 0x008057, "#008057", JS.ordered({ stripe = 0x008057, numStroke = "#f4f4f0" }, { "stripe", "numStroke" })), (NK(Game.K, Game.K, Game.K, 0x008057, "#18a058")) }, 5), JS.arr({ [0] = "AJA", "Ajax", 77, NK(0xd2122e, Game.W, Game.W, Game.W, "#f4f4f0", { sleeve = Game.W }), (NK(0x1b2a4a, 0x1b2a4a, 0x1b2a4a, 0xd2122e, "#f4f4f0")) }, 5), JS.arr({ [0] = "PSV", "PSV Eindhoven", 78, NK(0xed1c24, Game.K, 0xed1c24, Game.W, "#111111", JS.ordered({ stripe = Game.W, numStroke = "#f4f4f0" }, { "stripe", "numStroke" })), (NK(Game.K, Game.K, Game.K, 0xed1c24, "#f4f4f0")) }, 5), JS.arr({ [0] = "FEY", "Feyenoord", 77, NK(0xe3000b, Game.K, Game.K, Game.W, "#f4f4f0"), (NK(Game.W, Game.W, Game.W, 0xe3000b, "#e3000b")) }, 5), JS.arr({ [0] = "GAL", "Galatasaray", 77, NK(0xa90432, 0xa90432, 0xa90432, 0xfdb912, "#fdb912", { sleeve = 0xfdb912 }), (NK(Game.W, Game.W, Game.W, 0xa90432, "#a90432")) }, 5), JS.arr({ [0] = "FEN", "Fenerbahçe", 76, NK(0xffed00, 0x002d72, 0x002d72, 0x002d72, "#002d72", JS.ordered({ stripe = 0x002d72, numStroke = "#ffed00" }, { "stripe", "numStroke" })), (NK(Game.W, Game.W, Game.W, 0x002d72, "#002d72")) }, 5), JS.arr({ [0] = "CEL", "Celtic", 76, NK(Game.W, Game.W, Game.W, 0x018749, "#018749", JS.ordered({ stripe = 0x018749, numStroke = "#f4f4f0" }, { "stripe", "numStroke" })), (NK(Game.K, Game.K, Game.K, 0x018749, "#18a058")) }, 5) }, 27)):map(function(_t2)
			local abbr = _t2[0]
			local name = _t2[1]
			local rating = _t2[2]
			local home = _t2[3]
			local away = _t2[4]
			return { name = name, short = name, abbr = abbr, rating = rating, home = home, away = away, ucl = true }
		end)
		Game.CLUBS:push(JS.unpack(JS.cat(Game.UCL_EXTRA, JS.arr({ [0] = LEGENDS }, 1))))
		do
			local R = {
				RMA = 90,
				BAR = 88,
				MUN = 81,
				MCI = 89,
				ARS = 87,
				SAN = 72,
				JUV = 83,
				NAS = 74,
				MIA = 73,
				INT = 86,
				MIL = 82,
				ATM = 84,
				TEC = 93,
			}
			for _, c in JS.each(Game.CLUBS) do
				if JS.t(JS.at(R, c.abbr)) and not JS.t(c.rating) then
					c.rating = JS.at(R, c.abbr)
				end
			end
		end
	end
end
