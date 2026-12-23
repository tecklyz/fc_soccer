-- Made from src/match/first-person.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local FP_PITCH, fpTake
	-- ----- First Person (Roblox only; put after match/human-actions.js by build.mjs) -----
	-- You are one player for the whole match and see through his eyes. Teammates play by themselves.
	-- yaw: which way you look (0 is towards +x, like a player's facing), pitch: up and down, both in radians.
	-- on: this match is first person, now: the camera is in his eyes at this moment, last: the last match was first person
	Game.fpSet = function(v)
		Game.fp.last = v
		Game.fp.on = Game.fp.last
		Game.fp.now = false
	end
	
	fpTake = function(p)
		Game.fp.me = p
		JS.put(Game.ctrls, 0, p)
		Game.assignCtrl(p)
		Game.S_("#ctrlNum").textContent = Game.tagOf(p)
	end
	
	Game.fpBegin = function()
		if not JS.t(Game.fp.on) then
			return
		end
		local role = JS.or_(Game.state.fpRole, "FWD")
		local L = Game.teams[0].players:filter(function(p) return p.role == role end):sort(function(a, b) return math.abs(a.f.z) - math.abs(b.f.z) end)
		fpTake((if role == "FWD" or not JS.t(JS.len(L)) then Game.striker(Game.teams[0]) else L[0]))
		Game.fp.ko = nil
	end
	
	-- may the game give you another player? Not in first person, unless yours was sent off
	Game.fpInput = function(sx, sy)
		local x = math.cos(Game.fp.yaw)
		local z = math.sin(Game.fp.yaw)
		return { x = x * sy - z * sx, z = z * sy + x * sx }
	end
	
	-- passes and lobs go where you look
	Game.fpCam = function(camPos, camLook)
		Game.fp.now = false
		if not JS.t(Game.fp.on) or not JS.m.includes(JS.arr({ [0] = "play", "sp", "pause" }, 3), Game.state.mode) or JS.t(Game.state.subC) then
			return
		end
		if JS.t(Game.fp.me.off) then
			local n = Game.nearestTo(0, Game.fp.me.pos, true)
			if JS.t(n) then
				fpTake(n)
			end
		end
		-- a kick-off: face the other goal
		if JS.t(Game.state.koLock) and Game.state.koLock ~= Game.fp.ko then
			Game.fp.yaw = (if (Game.teams[0].dir or NaN) > 0 then 0 else math.pi)
			Game.fp.pitch = FP_PITCH
		end
		Game.fp.ko = Game.state.koLock
		if (Game.state.goalTimer or NaN) > 0 and (Game.state.goalTimer or NaN) < JS.or_(Game.state.goalT0, Game.GOAL_T) - 0.3 then
			return
		end
		-- the celebration has its own camera
		local p = Game.fp.me
		local x = math.cos(Game.fp.yaw)
		local z = math.sin(Game.fp.yaw)
		local low = (if (p.slide or NaN) > 0 or (p.fallT or NaN) > 0 or JS.t(p.dive) then 0.9 else 0)
		local c = math.cos(Game.fp.pitch)
		camPos:set(p.pos.x + x * 0.12, 1.7 * Game.heightOf(p) - low, p.pos.z + z * 0.12)
		camLook:set(camPos.x + x * c * 10, camPos.y + math.sin(Game.fp.pitch) * 10, camPos.z + z * c * 10)
		Game.camera.fov = 78
		Game.fp.now = true
	end
	
	-- the shot goes where you look: look up for a high one
	Game.fpShoot = function(power)
		local c = Game.fp.me
		if not (Game.ball.owner == c or not JS.t(Game.ball.owner) and Game.dxz(c.pos, Game.ball.pos) < 2.4 and (Game.ball.pos.y or NaN) < 1.6 and (c.kickCD or NaN) <= 0) then
			return
		end
		power = math.max(0.15, power)
		local x = math.cos(Game.fp.yaw)
		local z = math.sin(Game.fp.yaw)
		local gx = c.T.dir * Game.FL - c.pos.x
		local d = (if x * c.T.dir > 0.05 then gx / x else -1)
		local at = c.pos.z + z * d
		-- how far along your look the goal line is
		if d > 0 and d < 60 and math.abs(at) < Game.GW * 2.5 then
			local high = 1.7 + math.tan(Game.fp.pitch) * d
			Game.shootAt(c, at, power, (math.random() - 0.5) * (0.5 + d * 0.05), Game.clamp(high - (0.25 + power * 1.5), -1, 3) + (if (power or NaN) > 0.92 then (power - 0.92) * 14 else 0))
		else
			local v = 11 + 19 * power
			Game.kick(c, x * v, Game.clamp(1.5 + power * 4 + Game.fp.pitch * 6, 0.4, 9), z * v, power)
		end
	end
	
	-- a teammate has the ball: ask him to pass it to you
	Game.fpCall = function(c)
		local o = Game.ball.owner
		if not JS.t(o) or o.team ~= 0 or o == c or JS.t(o.trick) or JS.t(Game.state.koLock) or (Game.state.freeze or NaN) > 0 or (Game.state.goalTimer or NaN) > 0 or (o.hold or NaN) < 0.35 then
			return
		end
		Game.doPass(o, c)
	end
	
	-- runs once, after every module has its functions
	return function()
		FP_PITCH = -0.32
		Game.fp = JS.ordered({ on = false, now = false, last = false, me = nil, yaw = 0, pitch = FP_PITCH, ko = nil }, { "on", "now", "last", "me", "yaw", "pitch", "ko" })
		Game.fpKeep = function(p)
			return (if JS.t(Game.fp.on) and p.team == 0 and p ~= Game.fp.me then not JS.t(Game.fp.me.off) else (if JS.t(Game.fp.on) and p.team == 0 then p ~= Game.fp.me else (if JS.t(Game.fp.on) then p.team == 0 else Game.fp.on)))
		end
		Game.fpAim = function(iw) return (if JS.t(Game.fp.now) then Game.fpInput(0, 1) else iw) end
	end
end
