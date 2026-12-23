-- Made from src/match/celebrations.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local sin, abs, PI, min, max, beat, hop, UP, OUT, HIP, DOWN, FIST
	local FLIP, RUNS, STAR_LIST, KEYS, STARS, FOR_ALL, moveOf, taken, pickCeleb, autoCeleb, SPLIT, goOf
	local startOf, full, mixA, moveNow, UPPER, HAND, dir, hand, q1, q2, reach, mixR
	-- ----- Goal celebrations: every player has his own, and the stars do their real ones -----
	-- A celebration is one or two moves from MOVES. Each move says where the body is t seconds after it starts:
	-- R, L   where the hands go: out to that side, up and forward from the bottom of the ribs, in metres
	-- (shoulders: 0.2, 0.47, 0; mouth: 0, 0.62, 0.12), then how far the elbow turns out
	-- bend   how much the knees bend (0–1)      legs   [hip forward, hip out, knee] for the right and the left leg
	-- hip, torso, head   how they turn          y      height of a jump       turn   turning on the spot
	-- flip   turning over forwards (+) or backwards (−)   low   height of the hips when he isn't standing
	-- kneel, sit, eyes (shut), fr/fl (finger out on the right/left hand)
	-- go: 'run' keeps running, 'slide' slides on his knees, 'dive' slides on his belly. Otherwise he stops first.
	-- star: only for the players in STARS
	-- from here on: for everyone
	-- a flip takes 0.75 s, then he lands with his arms out
	FLIP = function(t, dir)
		local u = Game.clamp((t - 0.15) / 0.7, 0, 1)
		local j = sin(u * PI)
		return {
			flip = (if u < 1 then dir * 2 * PI * u else 0),
			low = 0.95 + 0.75 * j,
			bend = max(0.9 * j, 0.5 * (1 - Game.smooth(0.85, 1.1, t))) * (if (t or NaN) > 0.05 then 1 else 0),
			R = (if (j or NaN) > 0.2 then JS.arr({ [0] = 0.2, 0.05, 0.35 }, 3) else JS.arr({ [0] = 0.5, 0.75, 0.05 }, 3)),
			L = (if (j or NaN) > 0.2 then JS.arr({ [0] = 0.2, 0.05, 0.35 }, 3) else JS.arr({ [0] = 0.5, 0.75, 0.05 }, 3)),
		}
	end
	
	-- what his arms do while he runs to the crowd
	-- the stars' own celebrations: move: players
	-- online play sends the place in this list
	-- a celebration as one number: first move, second move, run, side (which hand), on his knees or standing
	Game.celebFrom = function(n)
		n = (if JS.Number.isFinite(n) then max(0, math.floor(n)) else 0)
		local a = math.fmod(n, 100)
		local b = math.fmod(math.floor(n / 100), 100)
		local x = math.floor(n / 100000)
		return {
			a = (if a < (JS.len(KEYS) or NaN) then a else 0),
			b = (if b < (JS.len(KEYS) or NaN) then b else 0),
			r = min(JS.len(RUNS) - 1, math.fmod(math.floor(n / 10000), 10)),
			s = (if JS.t(JS.band(x, 1)) then -1 else 1),
			low = not not JS.t(JS.band(x, 2)),
		}
	end
	
	-- everyone who isn't in the list gets two moves from his name. Nobody with a built-in name has the same as someone else
	pickCeleb = function(id)
		local h = 2166136261
		for _, ch in JS.each("goal#" .. JS.s(id)) do
			h = JS.imul(JS.bxor(h, JS.m.charCodeAt(ch, 0)), 16777619)
		end
		do
			local i = 0
			local _t1 = false
			while true do
				if _t1 then
					i += 1
				end
				_t1 = true
				h = JS.bxor(JS.imul(JS.bxor(h, JS.ushr(h, 15)), 2246822507), i)
				local v = JS.ushr(h, 0)
				local a = FOR_ALL[math.fmod(v, JS.len(FOR_ALL))]
				local b = FOR_ALL[math.fmod(JS.ushr(v, 7), JS.len(FOR_ALL))]
				if a == b then
					continue
				end
				return {
					a = a,
					b = b,
					r = math.fmod(JS.ushr(v, 13), JS.len(RUNS)),
					s = (if JS.t(math.fmod(JS.ushr(v, 17), 4)) then 1 else -1),
					low = math.fmod(JS.ushr(v, 20), 5) == 0,
				}
			end
		end
	end
	
	autoCeleb = function(id)
		if not JS.t(taken) then
			taken = JS.Map.new()
			local used = JS.Set.new()
			for _, a in JS.each(JS.Object.keys(Game.DEFAULT_NAMES)) do
				for _, nm in JS.each(JS.Object.values(Game.DEFAULT_NAMES[JS.key(a)])) do
					if taken:has(nm) or STARS[nm] ~= nil then
						continue
					end
					local c
					local i = 0
					repeat
						c = pickCeleb(JS.s(nm) .. (if JS.t(i) then "+" .. JS.s(i) else ""))
					until not (used:has(Game.celebCode(c)) and ((function()
						i += 1
						return i
					end)() or NaN) < 50)
					used:add(Game.celebCode(c))
					taken:set(nm, c)
				end
			end
		end
		if not taken:has(id) then
			taken:set(id, pickCeleb(id))
		end
		return taken:get(id)
	end
	
	Game.celebFor = function(a, n)
		local id = JS.orf(JS.orf(JS.opt(Game.namedLook(a, n), function(_t2)
			return _t2.id
		end), function() return Game.nmOf(a, n) end), function() return JS.s(a) .. "#" .. JS.s(n) end)
		if not JS.t(JS.Object.hasOwn(STARS, id)) then
			return JS.Object.assign({}, autoCeleb(id))
		end
		local k = STARS[JS.key(id)]
		return { a = k, b = k, r = 0, s = 1, low = false }
	end
	
	-- how long the first of two moves lasts
	-- the scorer runs to the crowd and stops, slides or keeps running
	Game.celebStep = function(p, dt)
		local c, go, ang, move
		c = p.celeb
		go = (if JS.t(c.gk) then "" else goOf(c))
		ang = math.atan2(c.dz, c.dx)
		c.t += dt
		move = function(v, a)
			if a == nil then a = ang end
			p.vel.x = math.cos(a) * v
			p.vel.z = sin(a) * v
		end
		if JS.t(c.gk) then
			local a = ang + sin(c.t * 3.2) * 0.45 * (if (c.t or NaN) < 1.45 then 1 else 0)
			move((if (c.t or NaN) < 1.45 then 7 else (if (c.t or NaN) < 1.7 then 7 * (1 - (c.t - 1.45) / 0.25) else 0)), a)
			if (c.t or NaN) < 1.7 then
				p.facing = a
			end
			return
		end
		if go == "run" then
			-- round in a wide circle, so he stays on the pitch
			local a = ang + JS.or_(c.turn, 1) * 1.15 * max(0, c.t - 0.7)
			move(6.4, a)
			p.facing = a
			return
		end
		if go == "slide" or go == "dive" then
			move((if (c.t or NaN) < 0.85 then 7.6 else 7.6 * max(0, 1 - (c.t - 0.85) / 1.15)))
			p.facing = ang
			return
		end
		move((if (c.t or NaN) < 0.9 then 7.2 else (if (c.t or NaN) < 1.1 then 7.2 * (1 - (c.t - 0.9) / 0.2) else 0)))
		if (c.t or NaN) < 1.1 then
			p.facing = ang
		elseif go == "siu" then
			if c.f0 == nil then
				c.f0 = p.facing
			end
			p.facing = c.f0 + PI * Game.smooth(1.1, 1.55, c.t)
			if not JS.t(c.said) and (c.t or NaN) >= 1.55 then
				c.said = true
				Game.sfx.roar()
				Game.banner("SIUUU!", "#" .. JS.s(Game.shirtN(p.num)) .. " " .. JS.s(Game.teams[JS.key(p.team)].name), (if p.team == 0 then "h" else "a"), 2.2)
			end
		end
	end
	
	-- ----- drawing it -----
	full = function(o)
		local v
		v = function(a)
			return JS.arr({ [0] = JS.or_((if a ~= nil then a[0] else nil), 0), JS.or_((if a ~= nil then a[1] else nil), 0), JS.or_((if a ~= nil then a[2] else nil), 0) }, 3)
		end
		return JS.Object.assign({}, o, {
			hip = v(o.hip),
			torso = v(o.torso),
			head = v(o.head),
			bend = JS.or_(o.bend, 0),
			y = JS.or_(o.y, 0),
			turn = JS.or_(o.turn, 0),
			roll = JS.or_(o.roll, 0),
		})
	end
	
	-- the move he's doing; while he goes from the first to the second, a bit of both
	moveNow = function(c, t)
		if c.a == c.b or (t or NaN) < (SPLIT or NaN) then
			return full(moveOf(c.a).f(t))
		end
		local B = full(moveOf(c.b).f(t - SPLIT))
		local w = Game.smooth(0, 0.22, t - SPLIT)
		if w >= 1 then
			return B
		end
		local A = full(moveOf(c.a).f(t))
		local M = JS.Object.assign({}, B)
		for _, k in JS.each(JS.arr({ [0] = "hip", "torso", "head" }, 3)) do
			JS.put(M, k, mixA(A[JS.key(k)], B[JS.key(k)], w))
		end
		for _, k in JS.each(JS.arr({ [0] = "bend", "y", "roll" }, 3)) do
			JS.put(M, k, Game.lerp(A[JS.key(k)], B[JS.key(k)], w))
		end
		-- a full spin ends where it began
		M.turn = Game.lerp(math.atan2(sin(A.turn), math.cos(A.turn)), B.turn, w)
		for _, k in JS.each(JS.arr({ [0] = "R", "L" }, 2)) do
			if JS.t(A[JS.key(k)]) and JS.t(B[JS.key(k)]) then
				JS.put(M, k, mixA(JS.m.slice(JS.cat(A[JS.key(k)], JS.arr({ [0] = 0 }, 1)), 0, 4), JS.m.slice(JS.cat(B[JS.key(k)], JS.arr({ [0] = 0 }, 1)), 0, 4), w))
			end
		end
		if JS.t(A.legs) or JS.t(B.legs) then
			local st
			st = function(q)
				return (if JS.t(q.legs) then q.legs else (JS.arr({ [0] = 0, 1 }, 2)):map(function() return JS.arr({ [0] = -0.6 * q.bend, 0.05, 1.2 * q.bend }, 3) end))
			end
			M.legs = st(A):map(function(l, i) return mixA(l, st(B)[JS.key(i)], w) end)
		end
		return M
	end
	
	-- bends an arm so the palm is at a place next to the body
	reach = function(a, to, w)
		dir:set(a.s * to[0], to[1], to[2]):sub(a.sh.position)
		local r = Game.clamp(dir:length(), 0.16, UPPER + HAND - 0.005)
		local bend = math.acos(Game.clamp((r * r - UPPER * UPPER - HAND * HAND) / (2 * UPPER * HAND), -1, 1))
		dir:normalize()
		hand:set(0, -(UPPER + HAND * math.cos(bend)), HAND * sin(bend)):normalize()
		q1:setFromUnitVectors(hand, dir)
		if JS.t(to[3]) then
			q1:premultiply(q2:setFromAxisAngle(dir, a.s * to[3]))
		end
		a.sh.quaternion:slerp(q1, w)
		a.el.rotation.x = Game.lerp(a.el.rotation.x, -bend, w)
	end
	
	Game.celebPose = function(p)
		local c, m, hips, torso, head, arms, legs, lids, t0, go, sd, armsTo, t, w, o, kneel
		c = p.celeb
		m = p.mesh
		local _t6 = p.parts
		hips = _t6.hips
		torso = _t6.torso
		head = _t6.head
		arms = _t6.arms
		legs = _t6.legs
		lids = _t6.lids
		t0 = startOf(c)
		go = goOf(c)
		sd = (if (c.s or NaN) < 0 then -1 else 1)
		-- Ar[0] is the right arm; left-handed players do everything the other way round
		armsTo = function(o, w)
			local point = 0
			for _, a in JS.each(arms) do
				local right = ((a.s or NaN) < 0) == (sd > 0)
				local to = (if right then o.R else o.L)
				if JS.t(to) then
					reach(a, to, w)
				end
				if (w or NaN) > 0.6 and JS.t((if right then o.fr else o.fl)) then
					if JS.t(p.hands) then
						point = JS.bor(point, (if (a.s or NaN) > 0 then 1 else 2))
					elseif JS.t(a.fing) then
						a.fing.visible = true
					end
				end
			end
			Game.pointHands(p, point)
		end
		if (c.t or NaN) < (t0 or NaN) then
			if go ~= "run" then
				armsTo(RUNS[JS.key(c.r)](c.t), Game.smooth(0.1, 0.35, c.t))
			end
			return
		end
		t = c.t - t0
		w = Game.smooth(0, 0.2, t)
		o = moveNow(c, t)
		m.position.y = 0
		if go == "run" then
			armsTo(o, w)
			m.rotation.z = Game.lerp(m.rotation.z, o.roll, w)
			torso.rotation.y *= 1 - w
			mixR(head, o.head[0], o.head[1] * sd, o.head[2] * sd, w)
			return
		end
		kneel = (if JS.t(c.low) then c.low else o.kneel)
		m.rotation.z = Game.lerp(m.rotation.z, (if JS.t(kneel) then 0 else o.roll * sd), w)
		mixR(torso, o.torso[0] - (if JS.t(c.low) then 0.15 else 0), o.torso[1] * sd, o.torso[2] * sd, w)
		mixR(head, o.head[0], o.head[1] * sd, o.head[2] * sd, w)
		if JS.t(kneel) then
			hips.position.y = Game.lerp(hips.position.y, 0.52, w)
			mixR(hips, -0.25, 0, 0, w)
			for _, l in JS.each(legs) do
				mixR(l.hp, 0.3, 0, l.s * 0.14, w)
				l.kn.rotation.x = Game.lerp(l.kn.rotation.x, 1.95, w)
				l.an.rotation.x = Game.lerp(l.an.rotation.x, 0.45, w)
			end
		elseif JS.t(o.sit) then
			hips.position.y = Game.lerp(hips.position.y, 0.15, w)
			mixR(hips, 0, 0, 0, w)
			for _, l in JS.each(legs) do
				l.hp.rotation.order = "YXZ"
				mixR(l.hp, -1.42, l.s * 0.95, 0, w)
				l.kn.rotation.x = Game.lerp(l.kn.rotation.x, 2.3, w)
				l.an.rotation.x = Game.lerp(l.an.rotation.x, 0.3, w)
			end
		else
			local up = 9
			for _, l in JS.each(legs) do
				local q = (if JS.t(o.legs) then o.legs[(if ((l.s or NaN) < 0) == (sd > 0) then 0 else 1)] else JS.arr({ [0] = -0.6 * o.bend, 0.05, 1.2 * o.bend }, 3))
				up = min(up, 0.93 - 0.44 * math.cos(q[0]) * math.cos(q[1]) - 0.43 * math.cos(q[0] + q[2]) * math.cos(q[1]) - 0.06)
				mixR(l.hp, q[0], 0, l.s * q[1], w)
				l.kn.rotation.x = Game.lerp(l.kn.rotation.x, q[2] + 0.04, w)
				l.an.rotation.x = Game.lerp(l.an.rotation.x, (if JS.t(o.flip) then 0.4 else -(q[0] + q[2])), w)
			end
			-- the hips come down as far as the straighter leg allows
			hips.position:set(hips.position.x * (1 - w), Game.lerp(hips.position.y, 0.965 - max(0, up), w), 0)
			mixR(hips, o.hip[0], o.hip[1] * sd, o.hip[2] * sd, w)
			m.position.y = o.y * w
			if JS.t(o.flip) then
				local k = (if go == "dive" then w else 1)
				local th = o.flip * k
				m.rotation.x = th
				m.position:set(p.pos.x - math.cos(p.facing) * sin(th) * 0.95, Game.lerp(0.95, o.low, k) - 0.95 * math.cos(th), p.pos.z - sin(p.facing) * sin(th) * 0.95)
			end
		end
		m.rotation.y += o.turn * sd * w
		armsTo(o, w)
		if JS.t(o.eyes) then
			for _, l in JS.each(lids) do
				l.rotation.x = 0.6
			end
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		sin = Game.Math.sin
		abs = Game.Math.abs
		PI = Game.Math.PI
		min = Game.Math.min
		max = Game.Math.max
		beat = function(t, v)
			if v == nil then v = 8 end
			return sin(t * v)
		end
		hop = function(t, v)
			if v == nil then v = 7 end
			return max(0, sin(t * v))
		end
		UP = JS.arr({ [0] = 0.12, 1.08, 0.06 }, 3)
		OUT = JS.arr({ [0] = 0.64, 0.44, 0.04 }, 3)
		HIP = JS.arr({ [0] = 0.27, 0.02, 0.05, 0.9 }, 4)
		DOWN = JS.arr({ [0] = 0.26, -0.12, 0.04 }, 3)
		FIST = JS.arr({ [0] = 0.24, 0.52, 0.3 }, 3)
		Game.MOVES = JS.ordered({
			slide = JS.ordered({
				n = "Knee slide",
				go = "slide",
				f = function()
					return {
						kneel = 1,
						R = JS.arr({ [0] = 0.6, 0.62, 0.12 }, 3),
						L = JS.arr({ [0] = 0.6, 0.62, 0.12 }, 3),
						torso = JS.arr({ [0] = -0.4 }, 1),
						head = JS.arr({ [0] = -0.45 }, 1),
					}
				end,
			}, { "n", "go", "f" }),
			siu = JS.ordered({ n = "SIU", star = 1, go = "siu", f = function() return {} end }, { "n", "star", "go", "f" }),
			sky = JS.ordered({
				n = "Points to the sky",
				star = 1,
				f = function()
					return { R = UP, L = UP, fr = 1, fl = 1, torso = JS.arr({ [0] = -0.12 }, 1), head = JS.arr({ [0] = -0.6 }, 1) }
				end,
			}, { "n", "star", "f" }),
			messi = JS.ordered({
				n = "Points to the sky",
				star = 1,
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.37, 0.94 + 0.02 * beat(t, 3), 0.12, 1.2 }, 4),
						L = JS.arr({ [0] = 0.37, 0.94 + 0.02 * beat(t, 3), 0.12, 1.2 }, 4),
						fr = 1,
						fl = 1,
						torso = JS.arr({ [0] = -0.1 }, 1),
						head = JS.arr({ [0] = -0.5 }, 1),
					}
				end,
			}, { "n", "star", "f" }),
			folded = JS.ordered({
				n = "Arms crossed",
				star = 1,
				f = function()
					return {
						R = JS.arr({ [0] = -0.17, 0.32, 0.17, 0.35 }, 4),
						L = JS.arr({ [0] = -0.15, 0.25, 0.2, 0.35 }, 4),
						legs = JS.arr({ [0] = JS.arr({ [0] = 0, 0.14, 0 }, 3), JS.arr({ [0] = 0, 0.14, 0 }, 3) }, 2),
						torso = JS.arr({ [0] = -0.08 }, 1),
						head = JS.arr({ [0] = -0.14 }, 1),
					}
				end,
			}, { "n", "star", "f" }),
			foldedSlide = JS.ordered({
				n = "Knee slide with crossed arms",
				star = 1,
				go = "slide",
				f = function()
					return {
						kneel = 1,
						R = JS.arr({ [0] = -0.17, 0.32, 0.17, 0.35 }, 4),
						L = JS.arr({ [0] = -0.15, 0.25, 0.2, 0.35 }, 4),
						torso = JS.arr({ [0] = -0.3 }, 1),
						head = JS.arr({ [0] = -0.25 }, 1),
					}
				end,
			}, { "n", "star", "go", "f" }),
			zen = JS.ordered({
				n = "Meditation",
				star = 1,
				f = function(t)
					return {
						sit = 1,
						eyes = (t or NaN) > 0.5,
						R = JS.arr({ [0] = 0.4, 0.06, 0.3 }, 3),
						L = JS.arr({ [0] = 0.4, 0.06, 0.3 }, 3),
						torso = JS.arr({ [0] = 0.02 }, 1),
						head = JS.arr({ [0] = 0.02 }, 1),
					}
				end,
			}, { "n", "star", "f" }),
			n304 = JS.ordered({
				n = "304",
				star = 1,
				f = function(t)
					return {
						R = JS.arr({ [0] = -0.1, 0.5, 0.33 }, 3),
						L = JS.arr({ [0] = -0.1, 0.43, 0.27 }, 3),
						fr = 1,
						fl = 1,
						torso = JS.arr({ [0] = -0.06 }, 1),
						head = JS.arr({ [0] = -0.1, 0, 0.08 * beat(t, 3) }, 3),
					}
				end,
			}, { "n", "star", "f" }),
			takeL = JS.ordered({
				n = "Take the L",
				star = 1,
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.03, 0.8, 0.17, 0.5 }, 4),
						L = JS.arr({ [0] = 0.42, 0.3, 0.1 }, 3),
						fr = 1,
						y = 0.1 * abs(beat(t, 6)),
						legs = JS.arr({ [0] = JS.arr({ [0] = -0.7 * max(0, beat(t, 6)), 0.25 * max(0, beat(t, 6)), 0.5 }, 3), JS.arr({ [0] = -0.7 * max(0, -beat(t, 6)), 0.25 * max(0, -beat(t, 6)), 0.5 }, 3) }, 2),
						head = JS.arr({ [0] = 0, 0, 0.1 * beat(t, 6) }, 3),
					}
				end,
			}, { "n", "star", "f" }),
			mask = JS.ordered({
				n = "The mask",
				star = 1,
				f = function()
					return { R = JS.arr({ [0] = -0.03, 0.62, 0.15, 1.1 }, 4), L = DOWN, head = JS.arr({ [0] = -0.05 }, 1) }
				end,
			}, { "n", "star", "f" }),
			bane = JS.ordered({
				n = "Both hands over his mouth",
				star = 1,
				f = function()
					return {
						R = JS.arr({ [0] = 0.02, 0.63, 0.17, 0.9 }, 4),
						L = JS.arr({ [0] = 0.02, 0.6, 0.18, 0.9 }, 4),
						head = JS.arr({ [0] = 0.04 }, 1),
					}
				end,
			}, { "n", "star", "f" }),
			camera = JS.ordered({
				n = "Camera",
				star = 1,
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.09, 0.72, 0.25, 0.7 }, 4),
						L = JS.arr({ [0] = 0.09, 0.72, 0.25, 0.7 }, 4),
						fr = 1,
						fl = 1,
						bend = 0.25,
						torso = JS.arr({ [0] = 0.05, 0.25 * beat(t, 2) }, 2),
						head = JS.arr({ [0] = 0, 0, 0.12 }, 3),
					}
				end,
			}, { "n", "star", "f" }),
			chestX = JS.ordered({
				n = "Fists crossed on his chest",
				star = 1,
				f = function()
					return {
						R = JS.arr({ [0] = -0.12, 0.46, 0.2 }, 3),
						L = JS.arr({ [0] = -0.12, 0.4, 0.18 }, 3),
						legs = JS.arr({ [0] = JS.arr({ [0] = 0, 0.12, 0 }, 3), JS.arr({ [0] = 0, 0.12, 0 }, 3) }, 2),
						head = JS.arr({ [0] = -0.15 }, 1),
					}
				end,
			}, { "n", "star", "f" }),
			shaka = JS.ordered({
				n = "Shaka dance",
				star = 1,
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.3, 0.78 + 0.05 * beat(t, 16), 0.28 }, 3),
						L = JS.arr({ [0] = 0.3, 0.78 - 0.05 * beat(t, 16), 0.28 }, 3),
						bend = 0.25 + 0.15 * abs(beat(t)),
						hip = JS.arr({ [0] = 0, 0.2 * beat(t), 0.12 * beat(t) }, 3),
						torso = JS.arr({ [0] = 0, 0, -0.1 * beat(t) }, 3),
						head = JS.arr({ [0] = -0.1, 0, 0.12 * beat(t) }, 3),
					}
				end,
			}, { "n", "star", "f" }),
			wag = JS.ordered({
				n = "Runs wagging his finger",
				star = 1,
				go = "run",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.22 + 0.13 * beat(t, 9), 0.98, 0.25 }, 3),
						L = OUT,
						fr = 1,
						head = JS.arr({ [0] = -0.15 }, 1),
					}
				end,
			}, { "n", "star", "go", "f" }),
			plane = JS.ordered({
				n = "Aeroplane",
				star = 1,
				go = "run",
				f = function(t) return { R = OUT, L = OUT, roll = 0.22 * beat(t, 3) } end,
			}, { "n", "star", "go", "f" }),
			oneArm = JS.ordered({
				n = "Runs with one arm up",
				star = 1,
				go = "run",
				f = function() return { R = JS.arr({ [0] = 0.17, 1.09, 0.08 }, 3), head = JS.arr({ [0] = -0.15 }, 1) } end,
			}, { "n", "star", "go", "f" }),
			crazy = JS.ordered({
				n = "Runs shaking his fists",
				star = 1,
				go = "run",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.32, 0.55 + 0.1 * beat(t, 15), 0.3 }, 3),
						L = JS.arr({ [0] = 0.32, 0.55 + 0.1 * beat(t, 15), 0.3 }, 3),
						head = JS.arr({ [0] = -0.3, 0, 0.18 * beat(t, 11) }, 3),
					}
				end,
			}, { "n", "star", "go", "f" }),
			shirt = JS.ordered({
				n = "Runs whirling one arm",
				star = 1,
				go = "run",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.2 + 0.24 * beat(t, 12), 1, 0.2 * beat(t + 0.13, 12) }, 3),
						head = JS.arr({ [0] = -0.15 }, 1),
					}
				end,
			}, { "n", "star", "go", "f" }),
			belly = JS.ordered({
				n = "Belly slide",
				star = 1,
				go = "dive",
				f = function()
					return {
						flip = 1.45,
						low = 0.16,
						R = JS.arr({ [0] = 0.2, 1.08, 0.05 }, 3),
						L = JS.arr({ [0] = 0.2, 1.08, 0.05 }, 3),
						head = JS.arr({ [0] = -0.6 }, 1),
					}
				end,
			}, { "n", "star", "go", "f" }),
			lie = JS.ordered({
				n = "Lies on his back",
				star = 1,
				f = function(t)
					return {
						flip = -1.55 * Game.smooth(0, 0.45, t),
						low = Game.lerp(0.95, 0.15, Game.smooth(0, 0.45, t)),
						R = JS.arr({ [0] = 0.55, 0.75, 0 }, 3),
						L = JS.arr({ [0] = 0.55, 0.75, 0 }, 3),
					}
				end,
			}, { "n", "star", "f" }),
			coverFace = JS.ordered({
				n = "Covers his face",
				star = 1,
				f = function(t)
					return {
						flip = -1.55 * Game.smooth(0.9, 1.35, t),
						low = Game.lerp(0.95, 0.15, Game.smooth(0.9, 1.35, t)),
						R = (if (t or NaN) < 1 then JS.arr({ [0] = 0.05, 0.68, 0.15 }, 3) else JS.arr({ [0] = 0.55, 0.75, 0 }, 3)),
						L = (if (t or NaN) < 1 then JS.arr({ [0] = 0.05, 0.68, 0.15 }, 3) else JS.arr({ [0] = 0.55, 0.75, 0 }, 3)),
						torso = JS.arr({ [0] = -0.1 }, 1),
					}
				end,
			}, { "n", "star", "f" }),
			frontFlip = JS.ordered({ n = "Front flip", star = 1, f = function(t) return FLIP(t, 1) end }, { "n", "star", "f" }),
			backFlip = JS.ordered({ n = "Backflip", star = 1, f = function(t) return FLIP(t, -1) end }, { "n", "star", "f" }),
			yoga = JS.ordered({
				n = "Tree pose",
				star = 1,
				f = function()
					return {
						R = JS.arr({ [0] = 0.02, 0.4, 0.27, 0.5 }, 4),
						L = JS.arr({ [0] = 0.02, 0.4, 0.27, 0.5 }, 4),
						legs = JS.arr({ [0] = JS.arr({ [0] = -0.75, 0.85, 1.9 }, 3), JS.arr({ [0] = 0, 0, 0 }, 3) }, 2),
						eyes = 1,
					}
				end,
			}, { "n", "star", "f" }),
			surf = JS.ordered({
				n = "Surfing",
				star = 1,
				f = function(t)
					return {
						turn = 1.2,
						R = JS.arr({ [0] = 0.6, 0.5 + 0.12 * beat(t, 4), 0.1 }, 3),
						L = JS.arr({ [0] = 0.6, 0.5 - 0.12 * beat(t, 4), 0.1 }, 3),
						bend = 0.55,
						legs = JS.arr({ [0] = JS.arr({ [0] = -0.5, 0.35, 0.95 }, 3), JS.arr({ [0] = -0.5, 0.35, 0.95 }, 3) }, 2),
						roll = 0.12 * beat(t, 4),
						head = JS.arr({ [0] = 0, -0.9 }, 2),
					}
				end,
			}, { "n", "star", "f" }),
			wand = JS.ordered({
				n = "Magic wand",
				star = 1,
				f = function(t)
					return {
						R = (if math.fmod(t, 1.4) < 0.9 then JS.arr({ [0] = 0.2 + 0.16 * beat(t, 7), 0.62 + 0.16 * beat(t + 0.22, 7), 0.4 }, 3) else JS.arr({ [0] = 0.15, 0.5, 0.62 }, 3)),
						L = DOWN,
						fr = 1,
						bend = 0.15,
					}
				end,
			}, { "n", "star", "f" }),
			think = JS.ordered({
				n = "The thinker",
				star = 1,
				go = "slide",
				f = function()
					return {
						kneel = 1,
						R = JS.arr({ [0] = 0.02, 0.56, 0.15 }, 3),
						L = JS.arr({ [0] = -0.1, 0.25, 0.2, 0.5 }, 4),
						fr = 1,
						head = JS.arr({ [0] = 0.05, 0.15, 0.1 }, 3),
					}
				end,
			}, { "n", "star", "go", "f" }),
			cane = JS.ordered({
				n = "Old man with a cane",
				star = 1,
				f = function(t)
					return {
						torso = JS.arr({ [0] = 0.75 }, 1),
						head = JS.arr({ [0] = -0.4 }, 1),
						bend = 0.3,
						R = JS.arr({ [0] = 0.22, 0.02 + 0.03 * beat(t, 5), 0.5 }, 3),
						L = JS.arr({ [0] = 0.02, 0.12, -0.17 }, 3),
						hip = JS.arr({ [0] = 0, 0.08 * beat(t, 5), 0.05 * beat(t, 5) }, 3),
					}
				end,
			}, { "n", "star", "f" }),
			milla = JS.ordered({
				n = "Corner flag dance",
				star = 1,
				f = function(t)
					return {
						L = JS.arr({ [0] = -0.02, 0.18, 0.19 }, 3),
						R = JS.arr({ [0] = 0.3, 0.95, 0.12 }, 3),
						bend = 0.35,
						hip = JS.arr({ [0] = 0.12 * beat(t + 0.2), 0.2 * beat(t), 0.2 * beat(t) }, 3),
						torso = JS.arr({ [0] = -0.05, 0, -0.18 * beat(t) }, 3),
					}
				end,
			}, { "n", "star", "f" }),
			penguin = JS.ordered({
				n = "Penguin walk",
				star = 1,
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.36, -0.1, 0.02 }, 3),
						L = JS.arr({ [0] = 0.36, -0.1, 0.02 }, 3),
						roll = 0.16 * beat(t, 7),
						legs = JS.arr({ [0] = JS.arr({ [0] = 0, 0.06, 0.25 * max(0, beat(t, 7)) }, 3), JS.arr({ [0] = 0, 0.06, 0.25 * max(0, -beat(t, 7)) }, 3) }, 2),
						turn = 0.25 * beat(t, 3.5),
					}
				end,
			}, { "n", "star", "f" }),
			deaf = JS.ordered({
				n = "Fingers in his ears",
				star = 1,
				f = function()
					return {
						R = JS.arr({ [0] = 0.15, 0.7, 0.03, 1 }, 4),
						L = JS.arr({ [0] = 0.15, 0.7, 0.03, 1 }, 4),
						eyes = 1,
						legs = JS.arr({ [0] = JS.arr({ [0] = 0, 0.08, 0 }, 3), JS.arr({ [0] = 0, 0.08, 0 }, 3) }, 2),
						head = JS.arr({ [0] = -0.05 }, 1),
					}
				end,
			}, { "n", "star", "f" }),
			temple = JS.ordered({
				n = "Points to his head",
				star = 1,
				f = function()
					return { R = JS.arr({ [0] = 0.12, 0.76, 0.1, 0.9 }, 4), L = DOWN, fr = 1, head = JS.arr({ [0] = -0.05, 0, -0.1 }, 3) }
				end,
			}, { "n", "star", "f" }),
			box = JS.ordered({
				n = "Boxing",
				star = 1,
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.08, 0.5, 0.27 + 0.33 * hop(t, 11) }, 3),
						L = JS.arr({ [0] = 0.08, 0.5, 0.27 + 0.33 * hop(t + PI / 11, 11) }, 3),
						bend = 0.3,
						torso = JS.arr({ [0] = 0.12, 0.25 * beat(t, 11) }, 2),
						head = JS.arr({ [0] = 0.05 }, 1),
					}
				end,
			}, { "n", "star", "f" }),
			thumb = JS.ordered({
				n = "Sucks his thumb",
				star = 1,
				f = function(t)
					return { R = JS.arr({ [0] = 0, 0.61, 0.16 }, 3), L = DOWN, head = JS.arr({ [0] = 0.02, 0.1 * beat(t, 3) }, 2) }
				end,
			}, { "n", "star", "f" }),
			rub = JS.ordered({
				n = "Rubs his hands",
				star = 1,
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.02, 0.4, 0.3 + 0.05 * beat(t, 18) }, 3),
						L = JS.arr({ [0] = 0.02, 0.4, 0.3 - 0.05 * beat(t, 18) }, 3),
						bend = 0.15,
						head = JS.arr({ [0] = 0.05 }, 1),
					}
				end,
			}, { "n", "star", "f" }),
			wide = JS.ordered({
				n = "Arms wide",
				f = function()
					return {
						R = JS.arr({ [0] = 0.6, 0.36, 0.1 }, 3),
						L = JS.arr({ [0] = 0.6, 0.36, 0.1 }, 3),
						legs = JS.arr({ [0] = JS.arr({ [0] = 0, 0.13, 0 }, 3), JS.arr({ [0] = 0, 0.13, 0 }, 3) }, 2),
						torso = JS.arr({ [0] = -0.12 }, 1),
						head = JS.arr({ [0] = -0.25 }, 1),
					}
				end,
			}, { "n", "f" }),
			samba = JS.ordered({
				n = "Samba",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.3, 0.42 + 0.22 * beat(t, 9), 0.36 }, 3),
						L = JS.arr({ [0] = 0.3, 0.42 - 0.22 * beat(t, 9), 0.36 }, 3),
						legs = JS.arr({ [0] = JS.arr({ [0] = -0.12, 0, 0.3 + 0.35 * max(0, beat(t, 9)) }, 3), JS.arr({ [0] = -0.12, 0, 0.3 + 0.35 * max(0, -beat(t, 9)) }, 3) }, 2),
						hip = JS.arr({ [0] = 0, 0.25 * beat(t, 9), 0.15 * beat(t, 9) }, 3),
						torso = JS.arr({ [0] = -0.05, -0.2 * beat(t, 9), -0.12 * beat(t, 9) }, 3),
						head = JS.arr({ [0] = -0.1, 0.2 * beat(t, 9), 0.1 * beat(t, 9) }, 3),
					}
				end,
			}, { "n", "f" }),
			punch = JS.ordered({
				n = "Jumps and punches the air",
				f = function(t)
					return {
						y = 0.42 * hop(t, 5.5),
						R = JS.arr({ [0] = 0.17, 0.62 + 0.47 * hop(t, 5.5), 0.2 - 0.12 * hop(t, 5.5) }, 3),
						L = FIST,
						bend = 0.5 * (1 - hop(t, 5.5)),
						head = JS.arr({ [0] = -0.3 }, 1),
					}
				end,
			}, { "n", "f" }),
			armsUp = JS.ordered({
				n = "Jumps with his arms up",
				f = function(t)
					return {
						y = 0.3 * hop(t),
						R = JS.arr({ [0] = 0.36, 1, 0.05 }, 3),
						L = JS.arr({ [0] = 0.36, 1, 0.05 }, 3),
						bend = 0.4 * (1 - hop(t)),
						head = JS.arr({ [0] = -0.35 }, 1),
					}
				end,
			}, { "n", "f" }),
			ears = JS.ordered({
				n = "Hands behind his ears",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.17, 0.74, 0.02, 1 }, 4),
						L = JS.arr({ [0] = 0.17, 0.74, 0.02, 1 }, 4),
						torso = JS.arr({ [0] = 0.1, 0.25 * beat(t, 2) }, 2),
					}
				end,
			}, { "n", "f" }),
			oneEar = JS.ordered({
				n = "Hand to his ear",
				f = function()
					return {
						R = JS.arr({ [0] = 0.18, 0.74, 0.04, 1 }, 4),
						L = HIP,
						torso = JS.arr({ [0] = 0.12, -0.3, -0.1 }, 3),
						head = JS.arr({ [0] = 0, -0.3, -0.12 }, 3),
					}
				end,
			}, { "n", "f" }),
			shush = JS.ordered({
				n = "Shh!",
				f = function()
					return {
						R = JS.arr({ [0] = 0, 0.6, 0.18 }, 3),
						L = DOWN,
						fr = 1,
						torso = JS.arr({ [0] = 0.06 }, 1),
						head = JS.arr({ [0] = 0.02 }, 1),
					}
				end,
			}, { "n", "f" }),
			archer = JS.ordered({
				n = "Bow and arrow",
				f = function(t)
					return {
						turn = 0.7,
						L = JS.arr({ [0] = 0.55, 0.62, 0.42 }, 3),
						R = (if math.fmod(t, 1.3) < 0.8 then JS.arr({ [0] = Game.lerp(-0.2, 0.2, math.fmod(t, 1.3) / 0.8), 0.6, Game.lerp(0.35, 0.15, math.fmod(t, 1.3) / 0.8), 1 }, 4) else JS.arr({ [0] = 0.45, 0.68, 0, 1 }, 4)),
						fl = 1,
						legs = JS.arr({ [0] = JS.arr({ [0] = 0, 0.16, 0 }, 3), JS.arr({ [0] = 0, 0.16, 0 }, 3) }, 2),
						head = JS.arr({ [0] = 0, 0.6 }, 2),
					}
				end,
			}, { "n", "f" }),
			heart = JS.ordered({
				n = "Heart with his hands",
				f = function()
					return {
						R = JS.arr({ [0] = 0.05, 0.5, 0.33, 0.7 }, 4),
						L = JS.arr({ [0] = 0.05, 0.5, 0.33, 0.7 }, 4),
						head = JS.arr({ [0] = 0.02 }, 1),
					}
				end,
			}, { "n", "f" }),
			bigHeart = JS.ordered({
				n = "Big heart over his head",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.03, 0.96, 0.03, 1.2 }, 4),
						L = JS.arr({ [0] = 0.03, 0.96, 0.03, 1.2 }, 4),
						torso = JS.arr({ [0] = 0, 0, 0.1 * beat(t, 4) }, 3),
					}
				end,
			}, { "n", "f" }),
			kiss = JS.ordered({
				n = "Blows kisses",
				f = function(t)
					return {
						R = (if math.fmod(t, 1.1) < 0.5 then JS.arr({ [0] = 0, 0.61, 0.17 }, 3) else JS.arr({ [0] = 0.35, 0.72, 0.42 }, 3)),
						L = DOWN,
						head = JS.arr({ [0] = -0.05 }, 1),
					}
				end,
			}, { "n", "f" }),
			badge = JS.ordered({
				n = "Thumps the badge",
				f = function(t)
					return {
						R = JS.arr({ [0] = -0.08, 0.34, 0.18 + 0.12 * hop(t, 10) }, 3),
						L = JS.arr({ [0] = 0.3, 0.98, 0.1 }, 3),
						torso = JS.arr({ [0] = -0.08 }, 1),
						head = JS.arr({ [0] = -0.2 }, 1),
					}
				end,
			}, { "n", "f" }),
			flex = JS.ordered({
				n = "Shows his muscles",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.4, 0.73, 0.06, 1.3 }, 4),
						L = JS.arr({ [0] = 0.4, 0.73, 0.06, 1.3 }, 4),
						bend = 0.15,
						torso = JS.arr({ [0] = 0, 0.2 * beat(t, 3) }, 2),
						head = JS.arr({ [0] = 0, 0.4 * beat(t, 3) }, 2),
					}
				end,
			}, { "n", "f" }),
			dab = JS.ordered({
				n = "Dab",
				f = function()
					return {
						R = JS.arr({ [0] = -0.12, 0.7, 0.22, 0.8 }, 4),
						L = JS.arr({ [0] = 0.55, 0.78, 0.05 }, 3),
						bend = 0.2,
						torso = JS.arr({ [0] = 0.15, 0.2, 0.12 }, 3),
						head = JS.arr({ [0] = 0.4, 0.25 }, 2),
					}
				end,
			}, { "n", "f" }),
			shuffle = JS.ordered({
				n = "Shuffle dance",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.26, 0.3 + 0.08 * beat(t, 10), 0.32 }, 3),
						L = JS.arr({ [0] = 0.26, 0.3 - 0.08 * beat(t, 10), 0.32 }, 3),
						legs = JS.arr({ [0] = JS.arr({ [0] = -0.45 * max(0, beat(t, 10)), 0.05, 0.75 * max(0, beat(t, 10)) + 0.15 }, 3), JS.arr({ [0] = -0.45 * max(0, -beat(t, 10)), 0.05, 0.75 * max(0, -beat(t, 10)) + 0.15 }, 3) }, 2),
						torso = JS.arr({ [0] = 0.08, 0.15 * beat(t, 5) }, 2),
					}
				end,
			}, { "n", "f" }),
			robot = JS.ordered({
				n = "Robot",
				f = function(t)
					local k = math.sign(beat(t, 5))
					return {
						R = (if k > 0 then JS.arr({ [0] = 0.25, 0.68, 0.3 }, 3) else JS.arr({ [0] = 0.25, 0.12, 0.3 }, 3)),
						L = (if k > 0 then JS.arr({ [0] = 0.25, 0.12, 0.3 }, 3) else JS.arr({ [0] = 0.25, 0.68, 0.3 }, 3)),
						torso = JS.arr({ [0] = 0, 0.3 * k }, 2),
						head = JS.arr({ [0] = 0, -0.4 * k }, 2),
						bend = 0.12,
					}
				end,
			}, { "n", "f" }),
			salute = JS.ordered({
				n = "Salute",
				f = function()
					return {
						R = JS.arr({ [0] = 0.12, 0.79, 0.11, 1.2 }, 4),
						L = JS.arr({ [0] = 0.21, -0.13, 0 }, 3),
						head = JS.arr({ [0] = -0.05 }, 1),
					}
				end,
			}, { "n", "f" }),
			bow = JS.ordered({
				n = "Takes a bow",
				f = function(t)
					local b = Game.smooth(0.2, 0.6, t) * (1 - Game.smooth(1.1, 1.45, t))
					return {
						R = JS.arr({ [0] = -0.06, 0.2, 0.2 }, 3),
						L = JS.arr({ [0] = 0.5, 0.3, -0.12 }, 3),
						torso = JS.arr({ [0] = 0.85 * b }, 1),
						head = JS.arr({ [0] = 0.3 * b }, 1),
					}
				end,
			}, { "n", "f" }),
			clap = JS.ordered({
				n = "Claps over his head",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.04 + 0.2 * abs(beat(t, 7)), 0.98, 0.1 }, 3),
						L = JS.arr({ [0] = 0.04 + 0.2 * abs(beat(t, 7)), 0.98, 0.1 }, 3),
						head = JS.arr({ [0] = -0.2 }, 1),
					}
				end,
			}, { "n", "f" }),
			guitar = JS.ordered({
				n = "Air guitar",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.05, 0.12 + 0.09 * beat(t, 14), 0.24 }, 3),
						L = JS.arr({ [0] = 0.42, 0.38, 0.3 }, 3),
						bend = 0.3,
						torso = JS.arr({ [0] = -0.15, 0.1 }, 2),
						head = JS.arr({ [0] = 0.2 * abs(beat(t, 7)), 0.2 }, 2),
					}
				end,
			}, { "n", "f" }),
			drums = JS.ordered({
				n = "Air drums",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.16, 0.24 + 0.15 * abs(beat(t, 9)), 0.38 }, 3),
						L = JS.arr({ [0] = 0.16, 0.24 + 0.15 * abs(beat(t + 0.17, 9)), 0.38 }, 3),
						bend = 0.35,
						torso = JS.arr({ [0] = 0.12 }, 1),
						head = JS.arr({ [0] = 0.2 * beat(t, 9) }, 1),
					}
				end,
			}, { "n", "f" }),
			conduct = JS.ordered({
				n = "Conducts the crowd",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.32 + 0.12 * beat(t, 4), 0.62 + 0.16 * beat(t, 8), 0.34 }, 3),
						L = JS.arr({ [0] = 0.32 + 0.12 * beat(t, 4), 0.62 + 0.16 * beat(t, 8), 0.34 }, 3),
						fr = 1,
						head = JS.arr({ [0] = -0.1 }, 1),
					}
				end,
			}, { "n", "f" }),
			raise = JS.ordered({
				n = "More noise!",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.45, 0.5 + 0.3 * beat(t, 6), 0.25 }, 3),
						L = JS.arr({ [0] = 0.45, 0.5 + 0.3 * beat(t, 6), 0.25 }, 3),
						torso = JS.arr({ [0] = -0.08 }, 1),
						head = JS.arr({ [0] = -0.15 }, 1),
					}
				end,
			}, { "n", "f" }),
			spin = JS.ordered({
				n = "Spins round",
				f = function(t)
					return {
						turn = 2 * PI * Game.smooth(0, 0.9, t),
						R = JS.arr({ [0] = 0.5, 0.6, 0.12 }, 3),
						L = JS.arr({ [0] = 0.5, 0.6, 0.12 }, 3),
						bend = 0.1,
					}
				end,
			}, { "n", "f" }),
			fistUp = JS.ordered({
				n = "One fist in the air",
				f = function()
					return { R = JS.arr({ [0] = 0.18, 1.06, 0.05 }, 3), L = HIP, head = JS.arr({ [0] = -0.12 }, 1) }
				end,
			}, { "n", "f" }),
			sleep = JS.ordered({
				n = "Goes to sleep",
				f = function()
					return {
						R = JS.arr({ [0] = 0.13, 0.62, 0.09 }, 3),
						L = JS.arr({ [0] = -0.1, 0.6, 0.11 }, 3),
						eyes = 1,
						torso = JS.arr({ [0] = 0, 0, -0.1 }, 3),
						head = JS.arr({ [0] = 0, 0, -0.45 }, 3),
					}
				end,
			}, { "n", "f" }),
			cradle = JS.ordered({
				n = "Rocks the baby",
				f = function(t)
					return {
						R = JS.arr({ [0] = -0.14, 0.2, 0.25, 0.4 }, 4),
						L = JS.arr({ [0] = -0.1, 0.17, 0.27, 0.4 }, 4),
						torso = JS.arr({ [0] = 0.05, 0, 0.16 * beat(t, 5) }, 3),
						hip = JS.arr({ [0] = 0, 0, -0.08 * beat(t, 5) }, 3),
						head = JS.arr({ [0] = 0.3 }, 1),
					}
				end,
			}, { "n", "f" }),
			roar = JS.ordered({
				n = "Clenches his fists and roars",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.34, 0.2 + 0.03 * beat(t, 20), 0.28 }, 3),
						L = JS.arr({ [0] = 0.34, 0.2 + 0.03 * beat(t, 20), 0.28 }, 3),
						bend = 0.35,
						torso = JS.arr({ [0] = -0.22 }, 1),
						head = JS.arr({ [0] = -0.4 }, 1),
					}
				end,
			}, { "n", "f" }),
			shrug = JS.ordered({
				n = "Shrugs",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.42, 0.32 + 0.05 * beat(t, 5), 0.24 }, 3),
						L = JS.arr({ [0] = 0.42, 0.32 + 0.05 * beat(t, 5), 0.24 }, 3),
						head = JS.arr({ [0] = 0, 0.35 * beat(t, 2.5), 0.12 }, 3),
					}
				end,
			}, { "n", "f" }),
			crown = JS.ordered({
				n = "Puts on his crown",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.12, Game.lerp(1.08, 0.84, Game.smooth(0.1, 0.6, t)), 0.03, 0.9 }, 4),
						L = JS.arr({ [0] = 0.12, Game.lerp(1.08, 0.84, Game.smooth(0.1, 0.6, t)), 0.03, 0.9 }, 4),
						head = JS.arr({ [0] = -0.08 }, 1),
					}
				end,
			}, { "n", "f" }),
			watch = JS.ordered({
				n = "Checks the time",
				f = function(t)
					return {
						L = JS.arr({ [0] = -0.02, 0.4, 0.3, 0.6 }, 4),
						R = JS.arr({ [0] = -0.04, 0.45 + 0.03 * beat(t, 12), 0.32 }, 3),
						fr = 1,
						head = JS.arr({ [0] = 0.3 }, 1),
					}
				end,
			}, { "n", "f" }),
			cold = JS.ordered({
				n = "Ice cold",
				f = function(t)
					return {
						R = JS.arr({ [0] = -0.2, 0.43, 0.13, 0.3 }, 4),
						L = JS.arr({ [0] = -0.2, 0.37, 0.16, 0.3 }, 4),
						roll = 0.02 * beat(t, 40),
						bend = 0.15,
						head = JS.arr({ [0] = 0.05 }, 1),
					}
				end,
			}, { "n", "f" }),
			phone = JS.ordered({
				n = "Phone call",
				f = function()
					return {
						R = JS.arr({ [0] = 0.15, 0.66, 0.09 }, 3),
						L = HIP,
						torso = JS.arr({ [0] = 0, 0, 0.06 }, 3),
						head = JS.arr({ [0] = 0, 0, -0.18 }, 3),
					}
				end,
			}, { "n", "f" }),
			specs = JS.ordered({
				n = "Looks for the ball",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.06, 0.79, 0.16, 1.1 }, 4),
						L = HIP,
						torso = JS.arr({ [0] = 0.08, 0.35 * beat(t, 2.5) }, 2),
						head = JS.arr({ [0] = 0, 0.35 * beat(t, 2.5) }, 2),
					}
				end,
			}, { "n", "f" }),
			dust = JS.ordered({
				n = "Dusts his shoulder",
				f = function(t)
					return {
						R = JS.arr({ [0] = -0.17 - 0.05 * beat(t, 12), 0.52, 0.12, 0.6 }, 4),
						L = DOWN,
						head = JS.arr({ [0] = 0.05, 0.4 }, 2),
					}
				end,
			}, { "n", "f" }),
			bigPoint = JS.ordered({
				n = "Points to the fans",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.35, 0.68 + 0.04 * beat(t, 8), 0.52 }, 3),
						L = HIP,
						fr = 1,
						torso = JS.arr({ [0] = -0.05 }, 1),
						head = JS.arr({ [0] = -0.05, -0.2 }, 2),
					}
				end,
			}, { "n", "f" }),
			swim = JS.ordered({
				n = "Swims",
				f = function(t)
					return {
						R = JS.arr({ [0] = 0.2, 0.55 + 0.4 * sin(t * 7), 0.35 + 0.2 * sin(t * 7 + 1.6) }, 3),
						L = JS.arr({ [0] = 0.2, 0.55 - 0.4 * sin(t * 7), 0.35 - 0.2 * sin(t * 7 + 1.6) }, 3),
						bend = 0.3,
						torso = JS.arr({ [0] = 0.35, 0.25 * beat(t, 7) }, 2),
						head = JS.arr({ [0] = -0.3 }, 1),
					}
				end,
			}, { "n", "f" }),
		}, { "slide", "siu", "sky", "messi", "folded", "foldedSlide", "zen", "n304", "takeL", "mask", "bane", "camera", "chestX", "shaka", "wag", "plane", "oneArm", "crazy", "shirt", "belly", "lie", "coverFace", "frontFlip", "backFlip", "yoga", "surf", "wand", "think", "cane", "milla", "penguin", "deaf", "temple", "box", "thumb", "rub", "wide", "samba", "punch", "armsUp", "ears", "oneEar", "shush", "archer", "heart", "bigHeart", "kiss", "badge", "flex", "dab", "shuffle", "robot", "salute", "bow", "clap", "guitar", "drums", "conduct", "raise", "spin", "fistUp", "sleep", "cradle", "roar", "shrug", "crown", "watch", "cold", "phone", "specs", "dust", "bigPoint", "swim" })
		RUNS = JS.arr({ [0] = function() return {} end, function() return { R = OUT, L = OUT } end, function() return { R = JS.arr({ [0] = 0.17, 1.08, 0.08 }, 3), fr = 1 } end, function(t)
			return {
				R = JS.arr({ [0] = 0.28, 0.55 + 0.12 * beat(t, 14), 0.3 }, 3),
				L = JS.arr({ [0] = 0.28, 0.55 - 0.12 * beat(t, 14), 0.3 }, 3),
			}
		end, function() return { R = JS.arr({ [0] = 0.36, 1, 0.05 }, 3), L = JS.arr({ [0] = 0.36, 1, 0.05 }, 3) } end, function() return { R = JS.arr({ [0] = 0.17, 0.74, 0.03, 1 }, 4) } end, function() return { R = JS.arr({ [0] = -0.08, 0.34, 0.18 }, 3) } end, function(t) return { R = JS.arr({ [0] = 0.22 + 0.13 * beat(t, 9), 0.98, 0.22 }, 3), fr = 1 } end }, 8)
		STAR_LIST = JS.ordered({
			siu = "C. Ronaldo",
			messi = "Messi",
			sky = "Kaká, Lampard, Falcao, Chicharito",
			folded = "Mbappé",
			foldedSlide = "Henry",
			zen = "Haaland",
			n304 = "Lamine Yamal",
			takeL = "Griezmann",
			mask = "Dybala",
			bane = "Gyökeres",
			camera = "Son Heung-min",
			chestX = "Lewandowski",
			shaka = "Ronaldinho",
			wag = "Ronaldo",
			plane = "Robben, Romário, Del Piero, Van Persie",
			oneArm = "Alan Shearer, Denis Law, Cruyff, George Best",
			crazy = "Marco Tardelli, Inzaghi, Stoichkov",
			shirt = "Giggs, Rivaldo, Agüero, Forlán",
			belly = "Klinsmann",
			lie = "Gascoigne",
			coverFace = "Bergkamp",
			frontFlip = "Klose",
			backFlip = "Nani, Hugo Sánchez",
			yoga = "Mohamed Salah",
			surf = "Rafael Leão",
			wand = "Kerem Aktürkoğlu, McKennie",
			think = "Thuram",
			cane = "Eto'o",
			milla = "Roger Milla",
			penguin = "Hakimi",
			deaf = "Depay",
			temple = "Lukaku",
			box = "Tim Cahill",
			thumb = "Totti, Tevez, Robinho",
			rub = "Michael Owen",
			slide = "Gerrard, Solskjær, Modrić, Drogba, Torres, Giroud, Beckham, Rooney",
			wide = "Bellingham, Ibrahimović, Weah, Zidane",
			samba = "Neymar, Vinícius Jr., Okocha, Roberto Carlos, Marcelo",
			punch = "Pelé, Harry Kane, Gerd Müller, Keegan, Benzema, Maradona",
			armsUp = "Paolo Rossi, Van Basten, Zico, Eusébio, Rummenigge",
			ears = "Icardi, Riquelme, Darwin Núñez",
			shush = "Raúl, Ousmane Dembélé",
			archer = "Cavani",
			heart = "Bale, Di María",
			kiss = "Suárez, Sergio Ramos",
			flex = "Gabriel Barbosa",
			dab = "Pogba",
			shuffle = "James Rodríguez, Cuadrado, Gullit, Yerry Mina",
			fistUp = "Sócrates",
		}, { "siu", "messi", "sky", "folded", "foldedSlide", "zen", "n304", "takeL", "mask", "bane", "camera", "chestX", "shaka", "wag", "plane", "oneArm", "crazy", "shirt", "belly", "lie", "coverFace", "frontFlip", "backFlip", "yoga", "surf", "wand", "think", "cane", "milla", "penguin", "deaf", "temple", "box", "thumb", "rub", "slide", "wide", "samba", "punch", "armsUp", "ears", "shush", "archer", "heart", "kiss", "flex", "dab", "shuffle", "fistUp" })
		KEYS = JS.Object.keys(Game.MOVES)
		STARS = {}
		FOR_ALL = KEYS:map(function(k, i) return i end):filter(function(i)
			return not JS.t(Game.MOVES[JS.key(KEYS[JS.key(i)])].star) and not JS.t(Game.MOVES[JS.key(KEYS[JS.key(i)])].go)
		end)
		for _, k in JS.each(JS.Object.keys(STAR_LIST)) do
			for _, nm in JS.each(JS.m.split(STAR_LIST[JS.key(k)], ", ")) do
				JS.put(STARS, nm, JS.m.indexOf(KEYS, k))
			end
		end
		moveOf = function(i)
			return (if JS.t(Game.MOVES[JS.key(KEYS[JS.key(i)])]) then Game.MOVES[JS.key(KEYS[JS.key(i)])] else Game.MOVES.slide)
		end
		Game.celebCode = function(c)
			return c.a + 100 * (c.b + 100 * (c.r + 10 * ((if (c.s or NaN) < 0 then 1 else 0) + 2 * (if JS.t(c.low) then 1 else 0))))
		end
		taken = nil
		Game.celebName = function(a, n)
			local c = Game.celebFor(a, n)
			return (if c.a == c.b then moveOf(c.a).n else JS.s(moveOf(c.a).n) .. ", then " .. JS.m.replace(moveOf(c.b).n, JS.regex("^[A-Z](?![A-Z])", ""), function(v) return JS.m.toLowerCase(v) end) .. (if JS.t(c.low) then " (on his knees)" else ""))
		end
		Game.isSiu = function(c) return KEYS[JS.key(c.a)] == "siu" end
		SPLIT = 1.6
		goOf = function(c) return (if JS.t(c.low) then "slide" else JS.or_(moveOf(c.a).go, "")) end
		startOf = function(c)
			return (if goOf(c) == "slide" then 0.85 else (if goOf(c) == "run" then 0.25 else (if goOf(c) == "dive" then 0.8 else 1.05)))
		end
		mixA = function(a, b, w) return a:map(function(v, i) return Game.lerp(v, JS.or_(b[JS.key(i)], 0), w) end) end
		UPPER = 0.29
		HAND = 0.35
		dir = Game.THREE.Vector3.new()
		hand = Game.THREE.Vector3.new()
		q1 = Game.THREE.Quaternion.new()
		q2 = Game.THREE.Quaternion.new()
		mixR = function(o, x, y, z, w)
			return o.rotation:set(Game.lerp(o.rotation.x, x, w), Game.lerp(o.rotation.y, y, w), Game.lerp(o.rotation.z, z, w))
		end
	end
end
