-- Made from src/match/var-challenge.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local chalTarget
	-- ----- VAR challenge (C): one per team each half, kept if the decision is overturned -----
	chalTarget = function(ti)
		local m = Game.state.mode
		local now = Game.state.time
		local G = Game.state.lastGoal
		local F = Game.state.lastFoul
		local O = Game.state.lastOff
		local B = Game.state.lastBoxLoss
		if JS.t(G) and not JS.t(G.done) and G.t ~= ti and ((Game.state.goalTimer or NaN) > 0 or m == "replay" or m == "play" and JS.t(Game.state.koLock) and JS.hypot(Game.ball.pos.x, Game.ball.pos.z) < 1.5) then
			return { kind = "goal", src = G }
		end
		if JS.t(F) and not JS.t(F.done) and F.tm ~= ti and now - F.time < 25 and (m == "fk" or m == "sp") then
			return { kind = "foul", src = F }
		end
		if JS.t(O) and not JS.t(O.done) and O.att == ti and now - O.time < 25 and m == "sp" then
			return { kind = "off", src = O }
		end
		if JS.t(B) and not JS.t(B.done) and B.tm == ti and now - B.time < 5 and m == "play" and (Game.state.goalTimer or NaN) <= 0 and not JS.t(Game.state.koLock) then
			return { kind = "chk", src = B }
		end
		return nil
	end
	
	-- once the kick is taken, the foul or offside it was given for can't be challenged any more
	Game.chalExpire = function()
		if JS.t(Game.state.lastFoul) then
			Game.state.lastFoul.done = true
		end
		if JS.t(Game.state.lastOff) then
			Game.state.lastOff.done = true
		end
	end
	
	Game.challenge = function(ti)
		if JS.t(Game.state.pensOnly) or not JS.t(Game.state.matchLen) or JS.t(Game.state.subC) or not JS.m.includes(JS.arr({ [0] = "play", "replay", "fk", "sp" }, 4), Game.state.mode) or Game.state.mode == "var" or JS.t(Game.state.replay) and JS.t(Game.state.replay.review) then
			return
		end
		if JS.t(Game.guest()) then
			Game.sendEv("chal")
			return
		end
		if JS.t(Game.state.varPending) and Game.state.mode ~= "replay" and (Game.state.goalTimer or NaN) <= 0 then
			return
		end
		if not JS.t(Game.state.chal) then
			Game.state.chal = JS.arr({ [0] = 1, 1 }, 2)
		end
		local nm = Game.teams[JS.key(ti)].name
		if (Game.state.chal[JS.key(ti)] or NaN) <= 0 then
			Game.banner("No challenges left", JS.s(nm) .. " have used their VAR challenge this half", "", 1.8)
			return
		end
		local c = chalTarget(ti)
		if not JS.t(c) then
			Game.banner("Nothing to challenge", "Press C right after a goal, foul, penalty or offside against you", "", 2.2)
			return
		end
		Game.state.chal[JS.key(ti)] -= 1
		c.src.done = true
		local S = c.src
		if c.kind == "goal" then
			if (Game.state.goalTimer or NaN) > 0 then
				Game.clipNow()
				Game.state.goalTimer = 0
			end
			if Game.state.mode == "replay" then
				Game.show("#replayTag", false)
				Game.state.replay = nil
				JS.setLen(Game.REC, 0)
			end
			for _, p in JS.each(Game.all) do
				p.celeb = nil
				p.dive = nil
			end
			Game.state.varPending = { kind = "goal", t = S.t, p = S.p, hand = S.hand, off = S.off, seen = S.seen, ev = S.ev, ch = ti }
		elseif c.kind == "foul" then
			Game.fkShowUI(false)
			Game.spShowUI(false)
			Game.state.varPending = (if JS.t(S.inBox) and S.card ~= "red" then { kind = "pen", tm = S.tm, x = S.x, z = S.z, off = S.off, card = S.card, clean = S.clean, ch = ti } else {
				kind = "foul",
				tm = S.tm,
				x = S.x,
				z = S.z,
				off = S.off,
				card = S.card,
				second = S.second,
				inBox = S.inBox,
				direct = S.direct,
				clean = S.clean,
				ch = ti,
			})
		elseif c.kind == "off" then
			Game.spShowUI(false)
			Game.state.varPending = { kind = "off", att = S.att, x = S.x, z = S.z, by = S.by, line = S.line, px = S.px, ch = ti }
		else
			local o = Game.ball.owner
			Game.state.varPending = {
				kind = "chk",
				tm = ti,
				ball = Game.ball.pos:clone(),
				owner = (if JS.t(o) then JS.m.indexOf(Game.all, o) else -1),
				foul = S.foul,
				ch = ti,
			}
			Game.ball.owner = nil
		end
		Game.state.charge = -1
		Game.S_("#power").hidden = true
		Game.startVAR()
	end
	
	Game.varLabel = function()
		local b = Game.S_("#varBtn")
		if not JS.t(b) then
			return
		end
		local n = (if JS.t(Game.state.chal) then Game.state.chal[JS.key(Game.chalTeam())] else 1)
		local t = "VAR (C) · " .. JS.s(n)
		if b.textContent ~= t then
			b.textContent = t
		end
		b.disabled = (n or NaN) <= 0
		b.hidden = not not JS.t(Game.state.pensOnly)
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.chalTeam = function()
			return (if JS.t(Game.net.on) then Game.net.me else (if JS.t(Game.human[0]) then 0 else 1))
		end
	end
end
