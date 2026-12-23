-- Made from src/match/skill-moves.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local NO_PLAY, knownMove, SK_POOL, kfI, kfv, SK_BALL, TRICKERS, HANDERS, TEC_TRICK, TEC_ODDS
	-- ----- Skill moves (Q): every player has a signature move -----
	-- dur: length; at: when the ball is pushed away; fwd/side: direction of the burst; spd: burst speed; fool: how well it beats defenders; rad: who it fools
	Game.saveSkills = function(stamp)
		if not JS.t(Game.isAdmin()) then
			return
		end
		local ok0, done0, val0 = pcall(function()
			JS.localStorage.setItem("fcfifa-skills", JS.JSON.stringify(Game.pskills))
			JS.localStorage.setItem("fcfifa-names-t", JS.String((if JS.t(stamp) then stamp else JS.Date.now())))
		end)
		if not JS.t(stamp) and JS.typeof(Game.ghQueue) == "function" then
			Game.ghQueue()
		end
	end
	
	-- Playstyles, by the letters in data/player-styles.js. card: added to PAC SHO PAS DRI DEF PHY (keepers: DIV HAN KIC REF SPD POS).
	-- In a match: run = speed, aim = how far shots miss, pow = shot speed, pass = how far passes miss, tkl = winning the ball,
	-- keep = holding on to it, tire = how fast he tires, save = saving shots. moves: skill moves that fit him
	Game.playOf = function(abbr, num)
		local L = Game.namedLook(abbr, num)
		return JS.or_((if JS.t(L) then Game.PLAY[JS.key(L.play)] else L), NO_PLAY)
	end
	
	Game.autoSkill = function(abbr, num, role)
		local L = Game.namedLook(abbr, num)
		if JS.t(L) and JS.t(knownMove[JS.key(L.id)]) then
			return knownMove[JS.key(L.id)]
		end
		local pool = JS.orf(JS.orf(Game.playOf(abbr, num).moves, function() return SK_POOL[JS.key(role)] end), function() return SK_POOL.MID end)
		local h = 7
		for _, ch in JS.each((if JS.t(L) then L.id else abbr + num)) do
			h = JS.ushr(h * 31 + JS.m.charCodeAt(ch, 0), 0)
		end
		return pool[math.fmod(h, JS.len(pool))]
	end
	
	Game.roleOfNum = function(abbr, num)
		do
			local c = Game.cardOf(num)
			if JS.t(c) then
				return (if c.pos == "GK" then "GK" else Game.roleOfNum(c.a, c.n))
			end
		end
		local b = Game.bdoOf(abbr, num)
		if JS.t(b) then
			return (if JS.m.includes(JS.arr({ [0] = "ST", "LW", "RW" }, 3), b.pos) then "FWD" else (if b.pos == "GK" then "GK" else (if b.pos == "CB" then "DEF" else "MID")))
		end
		if num == 1 then
			return "GK"
		end
		if (num or NaN) >= 12 then
			return JS.or_((JS.arr({ [0] = "DEF", "DEF", "MID", "MID", "FWD" }, 5))[num - 12], "MID")
		end
		local ok1, done1, val1 = pcall(function()
			local T = { abbr = abbr }
			local F = Game.FORMATIONS[0]
			local f = F.slots:find(function(f) return Game.slotNum(T, F, f) == num end)
			if JS.t(f) then
				return true, f.role
			end
		end)
		if ok1 and done1 then return val1 end
		return "MID"
	end
	
	Game.sigMove = function(p)
		if not JS.t(p) or not JS.t(p.T) then
			return "stepover"
		end
		local _t3 = Game.starOf(Game.idA(p), Game.idN(p))
		local a = _t3[0]
		local n = _t3[1]
		local m = Game.pskills[JS.key(a)]
		local k = (if JS.t(m) then m[JS.key(n)] else m)
		return (if JS.t(Game.SK[JS.key(k)]) then k else Game.autoSkill(a, n, p.role))
	end
	
	Game.stepover = function(p)
		if not JS.t(p) or Game.ball.owner ~= p or (JS.or_(p.stepCD, 0) or NaN) > 0 or (p.stun or NaN) > 0 or (Game.state.freeze or NaN) > 0 or (Game.state.goalTimer or NaN) > 0 then
			return false
		end
		local kind = Game.sigMove(p)
		local S = Game.SK[JS.key(kind)]
		p.skK = kind
		p.skDur = S.dur
		if JS.t(p.st) then
			p.st.sk += 1
		end
		p.stepCD = math.max(0.8, S.dur + 0.3)
		p.stepAnim = S.dur
		p.stepDone = false
		p.stepLeg = -(if JS.t(p.stepLeg) then p.stepLeg else -1)
		if math.random() < 0.45 then
			Game.commEv("skill", { p = JS.m.indexOf(Game.all, p), k = JS.m.indexOf(Game.SK_KEYS, kind) })
		end
		local f = p.facing
		local s = p.stepLeg
		local fx = s * math.sin(f)
		local fz = -s * math.cos(f)
		local fool = math.min(0.95, (if p.team == 0 and not JS.t(Game.net.on) then JS.or_(({ easy = 0.85, normal = 0.7, hard = 0.5 })[JS.key(Game.state.diff)], 0.7) else 0.6) * S.fool * (0.8 + 0.4 * Game.ovrQ(p)))
		for _, o in JS.each(Game.teams[1 - p.team].players) do
			if o.role == "GK" then
				continue
			end
			if Game.dxz(o.pos, p.pos) < (S.rad or NaN) and math.random() < fool then
				o.stun = math.max(o.stun, 0.4 + math.random() * 0.25)
				o.vel.x += fx * 3.2
				o.vel.z += fz * 3.2
				o.tackleCD = math.max(o.tackleCD, 0.6)
			end
		end
		Game.sfx.kick(0.1)
		return true
	end
	
	-- pushed outside with the outside of the foot, then the foot wraps round and snaps it back across to the inside
	-- sole on top, rolled forward
	-- sole drags it back under the body, kicking heel knocks it behind the standing foot, standing heel pops it forward
	-- the ball waits while he winds up and swings through, then the inside of the foot drags it across
	-- sole drags it back as he turns his back, the other sole takes it on round the spin
	Game.skillBall = function(p)
		local K = SK_BALL[JS.key(p.skK)]
		if not JS.t(K) or not ((p.stepAnim or NaN) > 0) or JS.t(p.stepDone) then
			return false
		end
		local u = Game.clamp(1 - p.stepAnim / JS.or_(p.skDur, 1), 0, 1)
		local _t4 = kfv(u, K)
		local x = _t4[0]
		local z = _t4[1]
		local y = _t4[2]
		local s = (if (p.stepLeg or NaN) < 0 then -1 else 1)
		local f = p.facing
		local fx = math.cos(f)
		local fz = math.sin(f)
		local lx = math.sin(f)
		local lz = -math.cos(f)
		Game.ball.pos:set(p.pos.x + fx * z + lx * x * s, Game.BR + y, p.pos.z + fz * z + lz * x * s)
		Game.ball.vel:set(0, 0, 0)
		return true
	end
	
	Game.stepBurst = function(p)
		p.stepDone = true
		if Game.ball.owner ~= p then
			return
		end
		local S = (if JS.t(Game.SK[JS.key(p.skK)]) then Game.SK[JS.key(p.skK)] else Game.SK.stepover)
		local f = p.facing
		local s = p.stepLeg
		local Lx = -math.sin(f)
		local Lz = math.cos(f)
		local dx = math.cos(f) * S.fwd + s * Lx * S.side
		local dz = math.sin(f) * S.fwd + s * Lz * S.side
		local m = JS.or_(JS.hypot(dx, dz), 1)
		dx /= m
		dz /= m
		if p.skK == "fake" or p.skK == "ballroll" or p.skK == "elastico" then
			p.facing = math.atan2(dz, dx)
		end
		local v = p.speed * S.spd
		p.vel.x = dx * v
		p.vel.z = dz * v
		Game.ball.vel:set(dx * (v + 1.6), 0, dz * (v + 1.6))
		p.touchAnim = 0.22
		p.touchFoot = (if (s or NaN) < 0 then 1 else 0)
		p.touchCD = 0.3
		Game.state.lastTouch = p.team
	end
	
	Game.doStepover = function(ti)
		if ti == nil then ti = Game.net.me end
		if not JS.t(Game.playing()) then
			return
		end
		if JS.t(Game.guest()) and ti == Game.net.me then
			Game.sendEv("v")
			return
		end
		if JS.t(Game.koMine(ti)) then
			return
		end
		Game.stepover(Game.ctrls[JS.key(ti)])
	end
	
	-- Key 1 tricks. Bicycle players: rainbow flick, then a bicycle kick within about 38 m of goal.
	-- Hand players: rainbow flick, then a leap and a punch into the net when inside the penalty box.
	-- Both go in four times in five; out of range it's just the rainbow flick.
	-- is he the player with the number this list gives for his team?
	-- chance the finish goes in: Tecklyz 7 80%, 9 10%, 8 5%, 10 (hand) 5%, everyone else's volley 80%; elsewhere bicycle 80%, hand 50%
	-- setters: other modules can read these variables but only this module can assign them
	Game.setPskills = function(v)
		Game.pskills = v
		return Game.pskills
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.SK = JS.ordered({
			stepover = JS.ordered({ name = "Stepover", dur = 0.7, ub = 0.7, fwd = 0.55, side = 0.85, spd = 1.15, fool = 1, rad = 4 }, { "name", "dur", "ub", "fwd", "side", "spd", "fool", "rad" }),
			roulette = JS.ordered({ name = "Roulette", dur = 1.1, ub = 0.82, fwd = 0.7, side = 0.7, spd = 1.1, fool = 1.15, rad = 3.6 }, { "name", "dur", "ub", "fwd", "side", "spd", "fool", "rad" }),
			elastico = JS.ordered({ name = "Elastico", dur = 1.1, ub = 0.8, fwd = 0.45, side = 0.9, spd = 1.32, fool = 1.2, rad = 4 }, { "name", "dur", "ub", "fwd", "side", "spd", "fool", "rad" }),
			ballroll = JS.ordered({ name = "Ball roll", dur = 0.75, ub = 0.6, fwd = 1, side = 0, spd = 1.05, fool = 0, rad = 0 }, { "name", "dur", "ub", "fwd", "side", "spd", "fool", "rad" }),
			heel = JS.ordered({ name = "Heel to heel", dur = 1, ub = 0.72, fwd = 1, side = 0, spd = 1.25, fool = 0.9, rad = 3.6 }, { "name", "dur", "ub", "fwd", "side", "spd", "fool", "rad" }),
			fake = JS.ordered({ name = "Fake shot", dur = 1.1, ub = 0.8, fwd = 0.2, side = 1, spd = 1.12, fool = 1.3, rad = 5 }, { "name", "dur", "ub", "fwd", "side", "spd", "fool", "rad" }),
		}, { "stepover", "roulette", "elastico", "ballroll", "heel", "fake" })
		for _, k in JS.each(JS.Object.keys(Game.SK)) do
			Game.SK[JS.key(k)].at = Game.SK[JS.key(k)].dur * (1 - Game.SK[JS.key(k)].ub)
		end
		Game.SK_KEYS = JS.Object.keys(Game.SK)
		Game.pskills = {}
		local ok4, done4, val4 = pcall(function()
			local v = JS.JSON.parse(JS.or_(JS.localStorage.getItem("fcfifa-skills"), "{}"))
			if JS.t(v) and JS.typeof(v) == "object" then
				Game.pskills = v
			end
		end)
		Game.PLAY = JS.ordered({
			g = JS.ordered({ name = "Shot stopper", card = JS.arr({ [0] = 3, 2, -2, 3, -3, 0 }, 6), save = 0.02 }, { "name", "card", "save" }),
			z = JS.ordered({ name = "Sweeper keeper", card = JS.arr({ [0] = 0, 0, 6, 0, 5, 1 }, 6), pass = 0.6 }, { "name", "card", "pass" }),
			s = JS.ordered({
				name = "Speedster",
				card = JS.arr({ [0] = 6, 0, -2, 2, -1, -3 }, 6),
				run = 1.035,
				moves = JS.arr({ [0] = "stepover", "heel" }, 2),
			}, { "name", "card", "run", "moves" }),
			f = JS.ordered({
				name = "Finisher",
				card = JS.arr({ [0] = 1, 6, -2, 1, -4, 0 }, 6),
				aim = 0.8,
				moves = JS.arr({ [0] = "fake", "stepover" }, 2),
			}, { "name", "card", "aim", "moves" }),
			l = JS.ordered({
				name = "Long shots",
				card = JS.arr({ [0] = -1, 6, 2, 0, 0, 1 }, 6),
				aim = 0.92,
				pow = 1.6,
				moves = JS.arr({ [0] = "fake", "ballroll" }, 2),
			}, { "name", "card", "aim", "pow", "moves" }),
			t = JS.ordered({
				name = "Target man",
				card = JS.arr({ [0] = -3, 4, -1, -3, 0, 7 }, 6),
				run = 0.985,
				aim = 0.88,
				keep = 0.05,
				moves = JS.arr({ [0] = "ballroll", "fake" }, 2),
			}, { "name", "card", "run", "aim", "keep", "moves" }),
			p = JS.ordered({
				name = "Playmaker",
				card = JS.arr({ [0] = -3, 0, 7, 3, -2, -3 }, 6),
				run = 0.99,
				pass = 0.55,
				moves = JS.arr({ [0] = "roulette", "ballroll" }, 2),
			}, { "name", "card", "run", "pass", "moves" }),
			d = JS.ordered({
				name = "Dribbler",
				card = JS.arr({ [0] = 3, 1, 1, 7, -4, -4 }, 6),
				run = 1.01,
				keep = 0.08,
				moves = JS.arr({ [0] = "elastico", "roulette", "stepover", "heel" }, 4),
			}, { "name", "card", "run", "keep", "moves" }),
			x = JS.ordered({
				name = "Crosser",
				card = JS.arr({ [0] = 2, -1, 5, 1, 0, -2 }, 6),
				run = 1.01,
				pass = 0.75,
				moves = JS.arr({ [0] = "stepover", "fake" }, 2),
			}, { "name", "card", "run", "pass", "moves" }),
			k = JS.ordered({
				name = "Set-piece specialist",
				card = JS.arr({ [0] = -2, 4, 5, 1, -1, -2 }, 6),
				aim = 0.85,
				pass = 0.75,
				moves = JS.arr({ [0] = "fake", "ballroll" }, 2),
			}, { "name", "card", "aim", "pass", "moves" }),
			w = JS.ordered({
				name = "Ball winner",
				card = JS.arr({ [0] = 0, -4, -1, -3, 6, 4 }, 6),
				tkl = 0.08,
				moves = JS.arr({ [0] = "ballroll" }, 1),
			}, { "name", "card", "tkl", "moves" }),
			a = JS.ordered({
				name = "Aerial wall",
				card = JS.arr({ [0] = -3, -1, -2, -4, 5, 6 }, 6),
				run = 0.985,
				tkl = 0.05,
				moves = JS.arr({ [0] = "ballroll", "fake" }, 2),
			}, { "name", "card", "run", "tkl", "moves" }),
			b = JS.ordered({
				name = "Ball-playing defender",
				card = JS.arr({ [0] = -1, 0, 6, 2, 2, -2 }, 6),
				pass = 0.65,
				tkl = 0.03,
				moves = JS.arr({ [0] = "ballroll", "heel" }, 2),
			}, { "name", "card", "pass", "tkl", "moves" }),
			e = JS.ordered({
				name = "Engine",
				card = JS.arr({ [0] = 1, 0, 1, 0, 2, 5 }, 6),
				tire = 0.7,
				tkl = 0.03,
				moves = JS.arr({ [0] = "stepover", "ballroll", "heel" }, 3),
			}, { "name", "card", "tire", "tkl", "moves" }),
		}, { "g", "z", "s", "f", "l", "t", "p", "d", "x", "k", "w", "a", "b", "e" })
		NO_PLAY = JS.ordered({ name = "", card = JS.arr({ [0] = 0, 0, 0, 0, 0, 0 }, 6) }, { "name", "card" })
		knownMove = {}
		for _, k in JS.each(JS.Object.keys(Game.MOVE_LIST)) do
			for _, nm in JS.each(JS.m.split(Game.MOVE_LIST[JS.key(k)], ", ")) do
				JS.put(knownMove, nm, k)
			end
		end
		Game.styOf = function(p)
			return (if JS.t(p) and JS.t(p.T) and not JS.t(p.isRef) then Game.playOf(Game.idA(p), Game.idN(p)) else NO_PLAY)
		end
		SK_POOL = JS.ordered({
			FWD = JS.arr({ [0] = "elastico", "roulette", "stepover", "heel", "fake" }, 5),
			MID = JS.arr({ [0] = "roulette", "ballroll", "stepover", "heel", "elastico" }, 5),
			DEF = JS.arr({ [0] = "ballroll", "stepover", "fake", "heel" }, 4),
		}, { "FWD", "MID", "DEF" })
		kfI = function(u, K)
			if (u or NaN) <= (K[0][0] or NaN) then
				return 0
			end
			for i = 1, JS.len(K) - 1 do
				if (u or NaN) <= (K[i][0] or NaN) then
					local a = K[i - 1][0]
					local b = K[i][0]
					local t = (u - a) / JS.or_(b - a, 1)
					return JS.arr({ [0] = i - 1, t * t * (3 - 2 * t) }, 2)
				end
			end
			return JS.arr({ [0] = JS.len(K) - 2, 1 }, 2)
		end
		Game.kf = function(u, K)
			local r = kfI(u, K)
			if r == 0 then
				return K[0][1]
			end
			local i = r[0]
			local t = r[1]
			return K[JS.key(i)][1] + (K[JS.key(i + 1)][1] - K[JS.key(i)][1]) * t
		end
		kfv = function(u, K)
			local r = kfI(u, K)
			if r == 0 then
				return JS.m.slice(K[0], 1)
			end
			local i = r[0]
			local t = r[1]
			return (JS.arr({ [0] = 1, 2, 3 }, 3)):map(function(j)
				return K[JS.key(i)][JS.key(j)] + (K[JS.key(i + 1)][JS.key(j)] - K[JS.key(i)][JS.key(j)]) * t
			end)
		end
		SK_BALL = JS.ordered({
			stepover = JS.arr({ [0] = JS.arr({ [0] = 0, 0.05, 0.42, 0 }, 4), JS.arr({ [0] = 1, 0.05, 0.45, 0 }, 4) }, 2),
			elastico = JS.arr({ [0] = JS.arr({ [0] = 0, 0.05, 0.42, 0 }, 4), JS.arr({ [0] = 0.2, 0.13, 0.45, 0 }, 4), JS.arr({ [0] = 0.55, 0.42, 0.48, 0 }, 4), JS.arr({ [0] = 0.62, 0.45, 0.5, 0 }, 4), JS.arr({ [0] = 0.8, -0.35, 0.55, 0 }, 4), JS.arr({ [0] = 1, -0.4, 0.6, 0 }, 4) }, 6),
			ballroll = JS.arr({ [0] = JS.arr({ [0] = 0, 0.08, 0.38, 0 }, 4), JS.arr({ [0] = 0.2, 0.08, 0.4, 0 }, 4), JS.arr({ [0] = 0.6, 0.08, 0.95, 0 }, 4), JS.arr({ [0] = 1, 0.08, 1.1, 0 }, 4) }, 4),
			heel = JS.arr({ [0] = JS.arr({ [0] = 0, 0, 0.4, 0 }, 4), JS.arr({ [0] = 0.3, 0.04, 0.05, 0 }, 4), JS.arr({ [0] = 0.45, -0.07, -0.22, 0.04 }, 4), JS.arr({ [0] = 0.58, -0.04, -0.12, 0.08 }, 4), JS.arr({ [0] = 0.72, 0, 0.55, 0.14 }, 4), JS.arr({ [0] = 1, 0, 0.7, 0.05 }, 4) }, 6),
			fake = JS.arr({ [0] = JS.arr({ [0] = 0, 0.05, 0.45, 0 }, 4), JS.arr({ [0] = 0.62, 0.05, 0.45, 0 }, 4), JS.arr({ [0] = 0.8, -0.4, 0.55, 0 }, 4), JS.arr({ [0] = 1, -0.45, 0.6, 0 }, 4) }, 4),
			roulette = JS.arr({ [0] = JS.arr({ [0] = 0, 0.06, 0.42, 0 }, 4), JS.arr({ [0] = 0.4, 0.1, 0.12, 0 }, 4), JS.arr({ [0] = 0.75, -0.35, 0.15, 0 }, 4), JS.arr({ [0] = 0.82, -0.45, 0.3, 0 }, 4), JS.arr({ [0] = 1, -0.5, 0.4, 0 }, 4) }, 5),
		}, { "stepover", "elastico", "ballroll", "heel", "fake", "roulette" })
		TRICKERS = JS.ordered({ MUN = 7, RMA = 7, NAS = 7, JUV = 7, POR = 7, SWE = 10 }, { "MUN", "RMA", "NAS", "JUV", "POR", "SWE" })
		HANDERS = JS.ordered({ BAR = 10, MIA = 10 }, { "BAR", "MIA" })
		TEC_TRICK = JS.ordered({ [7] = "bike", [9] = "bike", [8] = "bike", [10] = "hand" }, { 7, 9, 8, 10 })
		Game.isStar = function(p, L)
			local _t6 = Game.starOf(Game.idA(p), Game.idN(p))
			local a = _t6[0]
			local n = _t6[1]
			return L[JS.key(a)] == n
		end
		Game.trickKind = function(p)
			return (if not JS.t(p) or not JS.t(p.T) then nil else (if p.role == "GK" then (if Game.idA(p) == "TEC" then "bike" else "volley") else (if Game.idA(p) == "TEC" then JS.or_(TEC_TRICK[JS.key(Game.idN(p))], "volley") else (if JS.t(Game.isStar(p, TRICKERS)) then "bike" else (if JS.t(Game.isStar(p, HANDERS)) or Game.idA(p) == "ARG" then "hand" else nil)))))
		end
		TEC_ODDS = JS.ordered({ [7] = 0.8, [9] = 0.1, [8] = 0.05, [10] = 0.05 }, { 7, 9, 8, 10 })
		Game.trickOdds = function(p, kind)
			return (if Game.idA(p) == "TEC" then JS.nn(TEC_ODDS[JS.key(Game.idN(p))], function() return 0.8 end) else (if kind == "hand" then 0.5 else 0.8))
		end
		Game.isTricker = function(p) return not not JS.t(Game.trickKind(p)) end
		Game.canTrick = function(p)
			return JS.andf(JS.andf(JS.andf(Game.isTricker(p), function() return not JS.t(p.off) end), function() return Game.ball.owner == p end), function() return not JS.t(p.trick) end)
		end
	end
end
