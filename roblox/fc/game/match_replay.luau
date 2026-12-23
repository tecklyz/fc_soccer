-- Made from src/match/replay.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local REC_N, REC_MAX, REPLAY_CLIP, recT
	-- ----- Goal celebration and replay -----
	-- numbers kept per player and frame; 14-17 are the keeper's pose, 18 the thrower's hands, 19 a header
	-- one saved replay per goal, in the order the goals went in, so they can be rewatched at full time
	-- Every rendered frame of open play is kept for the last few seconds so a goal can be replayed
	Game.recFrame = function(dt)
		recT += dt
		local m = Game.state.mode
		if not (m == "play" or m == "fk" or m == "sp") then
			return
		end
		if (Game.state.goalTimer or NaN) > 0 and (Game.state.goalTimer or NaN) < JS.or_(Game.state.goalT0, Game.GOAL_T) - 1.1 then
			return
		end
		local P = JS.Float32Array.new(JS.len(Game.all) * REC_N)
		Game.all:forEach(function(p, i)
			local o = i * REC_N
			JS.put(P, o + 13, (if JS.t(p.trick) then p.trick.t + Game.trickCode(p.trick) * 100 else 0))
			JS.put(P, o, p.pos.x)
			JS.put(P, o + 1, p.pos.z)
			JS.put(P, o + 2, p.facing)
			JS.put(P, o + 3, p.vel.x)
			JS.put(P, o + 4, p.vel.z)
			JS.put(P, o + 5, math.max(0, JS.or_(p.kickAnim, 0)))
			JS.put(P, o + 6, math.max(0, JS.or_(p.touchAnim, 0)))
			JS.put(P, o + 7, JS.or_(p.touchFoot, 0))
			JS.put(P, o + 8, math.max(0, JS.or_(p.stepAnim, 0)))
			JS.put(P, o + 9, (if (p.stepLeg or NaN) < 0 then -1 else 1) * (1 + math.max(0, JS.m.indexOf(Game.SK_KEYS, JS.or_(p.skK, "stepover")))))
			JS.put(P, o + 10, math.max(0, JS.or_(p.slide, 0)))
			JS.put(P, o + 11, math.max(0, JS.or_(p.stun, 0)))
			JS.put(P, o + 12, (if JS.t(p.off) then 1 else 0))
			JS.put(P, o + 18, JS.or_(p.thr, 0))
			JS.put(P, o + 19, math.max(0, JS.or_(p.header, 0)))
			if JS.t(p.gkP) then
				P:set(p.gkP, o + 14)
			end
		end)
		Game.REC:push({
			t = recT,
			P = P,
			b = JS.arr({ [0] = Game.ball.pos.x, Game.ball.pos.y, Game.ball.pos.z }, 3),
			o = (if JS.t(Game.ball.owner) then JS.m.indexOf(Game.all, Game.ball.owner) else -1),
		})
		while JS.t(JS.len(Game.REC)) and recT - Game.REC[0].t > (REC_MAX or NaN) do
			Game.REC:shift()
		end
	end
	
	Game.clipNow = function()
		if (JS.len(Game.REC) or NaN) < 10 then
			Game.CLIPS:push(nil)
			return nil
		end
		local end_ = Game.REC[JS.len(Game.REC) - 1].t
		local i0 = math.max(0, Game.REC:findIndex(function(f) return (f.t or NaN) >= end_ - REPLAY_CLIP end))
		local c = { frames = JS.m.slice(Game.REC, i0), t0 = Game.REC[i0].t, dur = (end_ - Game.REC[i0].t) / Game.REPLAY_RATE }
		Game.CLIPS:push(c)
		return c
	end
	
	Game.startReplay = function(guestSide)
		local c = Game.clipNow()
		if not JS.t(c) then
			if not JS.t(guestSide) then
				Game.afterGoal()
			end
			return
		end
		Game.state.replay = { frames = c.frames, t0 = c.t0, t = 0, dur = c.dur, idx = 0, snap = true }
		Game.state.mode = "replay"
		for _, p in JS.each(Game.all) do
			p.celeb = nil
			p.dive = nil
		end
		Game.S_("#replayTag").querySelector("span").textContent = (if JS.t(guestSide) then "" else "Press any key or tap to skip")
		Game.show("#replayTag", true)
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	Game.replayStep = function()
		local r = Game.state.replay
		if JS.t(r) and (r.t or NaN) >= (r.dur or NaN) then
			Game.endReplay()
		end
	end
	
	-- Rewatch a goal from the full-time screen
	Game.watchGoal = function(gi)
		local c = Game.CLIPS[JS.key(gi)]
		if not JS.t(c) or Game.state.mode ~= "end" then
			return
		end
		for _, p in JS.each(Game.all) do
			p.celeb = nil
			p.dive = nil
		end
		Game.state.replay = { frames = c.frames, t0 = c.t0, t = 0, dur = c.dur, idx = 0, snap = true, review = true }
		Game.state.mode = "replay"
		Game.show("#endOv", false)
		Game.state.bannerT = 0
		Game.S_("#banner").classList.remove("on")
		Game.S_("#replayTag").querySelector("span").textContent = "Tap or press any key to go back"
		Game.show("#replayTag", true)
	end
	
	Game.endReplay = function()
		if Game.state.mode ~= "replay" then
			return
		end
		if JS.t(Game.state.replay) and JS.t(Game.state.replay.review) then
			Game.show("#replayTag", false)
			Game.state.replay = nil
			Game.state.mode = "end"
			for _, p in JS.each(Game.all) do
				p.mesh.visible = not JS.t(p.off)
				p.vel:set(0, 0, 0)
				p.kickAnim = 0
				p.stepAnim = 0
				p.slide = 0
				p.trickT = 0
				p.trickB = 0
			end
			Game.show("#endOv", true)
			return
		end
		Game.show("#replayTag", false)
		Game.state.mode = "play"
		Game.state.replay = nil
		JS.setLen(Game.REC, 0)
		if JS.t(Game.guest()) then
			return
		end
		Game.afterGoal()
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	Game.afterGoal = function()
		Game.state.mode = "play"
		if (Game.state.clock or NaN) >= (Game.matchEnd() or NaN) then
			Game.fullTime()
			return
		end
		if JS.t(Game.state.halfDue) then
			Game.state.halfDue = false
			Game.halftime()
			return
		end
		Game.kickoff(Game.state.kickoffNext)
	end
	
	Game.replayApply = function(dt)
		local r = Game.state.replay
		if not JS.t(r) then
			return
		end
		r.t += dt
		local F = r.frames
		local tt = math.min(r.t0 + r.t * Game.REPLAY_RATE, F[JS.len(F) - 1].t)
		while (r.idx or NaN) < JS.len(F) - 2 and (F[JS.key(r.idx + 1)].t or NaN) <= tt do
			r.idx += 1
		end
		local a = F[JS.key(r.idx)]
		local b = F[math.min(r.idx + 1, JS.len(F) - 1)]
		local f = (if (b.t or NaN) > (a.t or NaN) then Game.clamp((tt - a.t) / (b.t - a.t), 0, 1) else 0)
		Game.all:forEach(function(p, i)
			local o = i * REC_N
			local tk = (if (b.P[o + 13] or NaN) > 0 then b.P[o + 13] else a.P[o + 13])
			local tc = math.floor(tk / 100)
			p.trickB = tc
			p.trickT = (if (tk or NaN) > 0 then Game.lerp((if JS.t(math.fmod(a.P[o + 13], 100)) then math.fmod(a.P[o + 13], 100) else math.fmod(tk, 100)), math.fmod(tk, 100), f) else 0)
			p.pos.x = Game.lerp(a.P[o], b.P[o], f)
			p.pos.z = Game.lerp(a.P[o + 1], b.P[o + 1], f)
			p.facing = Game.lerpAngle(a.P[o + 2], b.P[o + 2], f)
			p.vel.x = a.P[o + 3]
			p.vel.z = a.P[o + 4]
			p.kickAnim = a.P[o + 5]
			p.touchAnim = a.P[o + 6]
			p.touchFoot = a.P[o + 7]
			p.stepAnim = a.P[o + 8]
			p.stepLeg = (if (a.P[o + 9] or NaN) < 0 then -1 else 1)
			p.skK = JS.or_(Game.SK_KEYS[math.abs(a.P[o + 9]) - 1], "stepover")
			p.skDur = Game.SK[JS.key(p.skK)].dur
			p.slide = a.P[o + 10]
			p.stun = a.P[o + 11]
			p.save = nil
			p.thr = a.P[o + 18]
			p.header = a.P[o + 19]
			p.gkP = (JS.arr({ [0] = 14, 15, 16, 17 }, 4)):map(function(k) return Game.lerp(a.P[JS.key(o + k)], b.P[JS.key(o + k)], f) end)
			if not p.gkP:some(JS.Boolean) then
				p.gkP = nil
			end
			p.mesh.visible = not ((a.P[o + 12] or NaN) > 0)
		end)
		local ox = Game.ball.pos.x
		local oz = Game.ball.pos.z
		Game.ball.pos:set(Game.lerp(a.b[0], b.b[0], f), Game.lerp(a.b[1], b.b[1], f), Game.lerp(a.b[2], b.b[2], f))
		local dx = Game.ball.pos.x - ox
		local dz = Game.ball.pos.z - oz
		local d = JS.hypot(dx, dz)
		if d > 0.0001 and d < 3 then
			Game.ballMesh:rotateOnWorldAxis(Game.THREE.Vector3.new(dz / d, 0, -dx / d), d / Game.BR)
		end
		Game.ball.owner = (if (a.o or NaN) >= 0 then Game.all[JS.key(a.o)] else nil)
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.GOAL_T = 3.8
		Game.REC = JS.arr({}, 0)
		REC_N = 20
		REC_MAX = 6
		REPLAY_CLIP = 4.2
		Game.REPLAY_RATE = 0.6
		Game.CLIPS = JS.arr({}, 0)
		recT = 0
		Game.canvas.addEventListener("pointerdown", function()
			if Game.state.mode == "trophy" then
				if JS.t(Game.troph) and (Game.troph.t or NaN) > 1.5 then
					Game.endTrophy()
				end
				return
			end
			if Game.state.mode == "replay" and (not JS.t(Game.guest()) or JS.t(Game.state.replay) and JS.t(Game.state.replay.review)) then
				Game.endReplay()
			end
		end)
	end
end
