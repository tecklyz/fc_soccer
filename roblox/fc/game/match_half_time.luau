-- Made from src/match/half-time.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local needsWinner, isLevel, startET
	-- ----- Half-time -----
	Game.statRows = function()
		local tp = JS.or_(Game.state.poss[0] + Game.state.poss[1], 1)
		local pa = JS.round(Game.state.poss[0] / tp * 100)
		return "<span class=\"l\">" .. JS.s(pa) .. "%</span><span class=\"c\">Possession</span><span>" .. JS.s(100 - pa) .. "%</span><span class=\"l\">" .. JS.s(Game.state.shots[0]) .. "</span><span class=\"c\">Shots</span><span>" .. JS.s(Game.state.shots[1]) .. "</span>" .. JS.s(Game.cardRows())
	end
	
	Game.showHalf = function()
		Game.S_("#halfHome").textContent = Game.teams[0].name
		Game.S_("#halfAway").textContent = Game.teams[1].name
		Game.S_("#halfScore").textContent = JS.s(Game.state.score[0]) .. " – " .. JS.s(Game.state.score[1])
		Game.S_("#halfStats").innerHTML = Game.statRows()
		Game.S_("#secondHalfBtn").hidden = Game.net.on
		Game.show("#halfOv", true)
	end
	
	Game.halftime = function()
		Game.flushSubs()
		Game.state.halfDone = true
		Game.state.mode = "half"
		Game.state.halfT = 10
		Game.state.charge = -1
		Game.S_("#power").hidden = true
		for _, p in JS.each(Game.all) do
			p.vel:set(0, 0, 0)
		end
		Game.ball.vel:set(0, 0, 0)
		Game.sfx.whistle(2)
		Game.showHalf()
		Game.halfMsg()
		Game.commEv("half", {})
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	Game.halfMsg = function()
		Game.S_("#halfMsg").textContent = (if JS.t(Game.net.on) then "The second half starts in " .. JS.s(math.max(0, math.ceil(Game.state.halfT))) .. " seconds." else "The match is paused. Start the second half when you are ready.")
	end
	
	Game.halfStep = function(dt)
		if not JS.t(Game.net.on) then
			return
		end
		Game.state.halfT -= dt
		Game.halfMsg()
		if (Game.state.halfT or NaN) <= 0 then
			Game.secondHalf()
		end
	end
	
	Game.secondHalf = function()
		if Game.state.mode ~= "half" then
			return
		end
		Game.show("#halfOv", false)
		Game.state.mode = "play"
		Game.state.lastGoal = nil
		Game.state.chal = JS.arr({ [0] = 1, 1 }, 2)
		for _, p in JS.each(Game.all) do
			if p.stam ~= nil then
				p.stam = math.min(1, p.stam + 0.08)
			end
		end
		Game.kickoff(1)
		Game.banner("Second half", JS.s(Game.teams[1].name) .. " kick off", "l", 1.6)
		Game.commEv("second", {})
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	-- Extra time: whenever a match needs a winner and it's level at full time (on aggregate in a Champions League second leg),
	-- play a short extra period (a quarter of the match length, at least 30 seconds), then penalties if it's still level.
	Game.matchMinute = function()
		if JS.t(Game.state.et) and (Game.state.clock or NaN) > (Game.state.matchLen or NaN) then
			return 90 + math.min(30, math.floor((Game.state.clock - Game.state.matchLen) / Game.state.et.len * 30))
		end
		return math.min(90, math.floor(Game.state.clock / Game.state.matchLen * 90))
	end
	
	needsWinner = function()
		if JS.t(Game.state.pensOnly) or JS.t(Game.lgPlaying) or JS.t(Game.h2hPlaying) then
			return false
		end
		if JS.t(Game.wcPlaying) then
			return Game.wcPlaying.ko
		end
		if JS.t(Game.uclPlaying) then
			return Game.uclPlaying.ko
		end
		return true
	end
	
	isLevel = function()
		local s = Game.state.score
		local g = (if JS.t(Game.uclPlaying) then Game.uclPlaying.agg else Game.uclPlaying)
		return (if JS.t(g) then s[0] + g.me == s[1] + g.opp else s[0] == s[1])
	end
	
	Game.fullTime = function()
		if JS.t(needsWinner()) and JS.t(isLevel()) then
			if not JS.t(Game.state.et) then
				startET()
				return
			end
			Game.startShootout()
		else
			Game.endMatch()
		end
	end
	
	startET = function()
		Game.state.lastGoal = nil
		Game.state.chal = JS.arr({ [0] = 1, 1 }, 2)
		Game.state.et = { len = math.max(30, JS.round(Game.state.matchLen / 4)) }
		Game.state.halfDue = false
		Game.sfx.whistle(2)
		Game.kickoff(0)
		Game.banner("Extra time", (if JS.t(Game.uclPlaying) and JS.t(Game.uclPlaying.agg) then "Level on aggregate" else "Level after 90 minutes"), "l", 2.2)
		Game.commEv("et", {})
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.matchEnd = function() return Game.state.matchLen + (if JS.t(Game.state.et) then Game.state.et.len else 0) end
	end
end
