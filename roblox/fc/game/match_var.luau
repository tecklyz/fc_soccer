-- Made from src/match/var.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local metres, varAnnounce, window_banner, varDecide, varResume
	-- ----- VAR: only when a team challenges -----
	-- It never steps in by itself, and it never guesses: "over" (the decision changes) comes from what really happened.
	Game.startVAR = function()
		local v = Game.state.varPending
		if not JS.t(v) then
			return
		end
		Game.state.mode = "var"
		Game.state.varT = 0
		v.ph = 0
		Game.ball.vel:set(0, 0, 0)
		for _, p in JS.each(Game.all) do
			p.vel:set(0, 0, 0)
		end
		if v.kind == "goal" then
			v.reason = (if JS.t(Game.offsideOn) then "Offside or handball?" else "Handball?")
			v.over = not not (JS.t(v.hand) or JS.t(v.off))
		elseif v.kind == "off" then
			v.reason = "Was he offside?"
			v.over = (v.by or NaN) <= 0
		elseif v.kind == "chk" then
			v.reason = "Possible penalty for " .. JS.s(Game.teams[JS.key(v.tm)].name)
			v.over = not not JS.t(v.foul)
		else
			v.reason = "Was it a foul?"
			v.over = not not JS.t(v.clean)
		end
		varAnnounce()
	end
	
	varAnnounce = function()
		local v = Game.state.varPending
		v.ph = 1
		local what = (if v.kind == "goal" then "Checking the goal · " .. JS.s(v.reason) else (if v.kind == "pen" then "Checking the penalty" else v.reason))
		if v.ch ~= nil then
			Game.banner("VAR challenge", JS.s(Game.teams[JS.key(v.ch)].name) .. " challenge · " .. JS.s(what), (if v.ch == 0 then "h" else "a"), 3.6)
		else
			Game.banner("VAR check", what, "", 3.6)
		end
		Game.sfx.whistle(1)
		Game.commEv("var", { kind = v.kind, reason = v.reason, t = (if v.kind == "goal" then v.t else v.tm) })
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	Game.varStep = function(dt)
		local v = Game.state.varPending
		if not JS.t(v) then
			Game.state.mode = "play"
			return
		end
		Game.state.varT += dt
		if v.ph == 0 then
			if (Game.state.varT or NaN) >= 0 then
				varAnnounce()
			end
			return
		end
		if v.ph == 1 and (Game.state.varT or NaN) >= 3.6 then
			v.ph = 2
			Game.state.varT = (if v.kind == "off" or JS.t(v.seen) or JS.t(v.off) then -0.7 else 0)
			-- longer when there are lines to look at
			varDecide(v)
			return
		end
		if v.ph == 2 and (Game.state.varT or NaN) >= 1.8 then
			Game.state.varPending = nil
			varResume(v)
		end
	end
	
	varDecide = function(v)
		local banner
		banner = function(a, b, c, d)
			return window_banner(a, (if v.ch ~= nil then JS.s(b) .. " · challenge " .. (if JS.t(v.over) then "won, kept" else "lost") else b), c, d)
		end
		if v.ch ~= nil and JS.t(v.over) and JS.t(Game.state.chal) then
			Game.state.chal[JS.key(v.ch)] += 1
		end
		if v.kind == "goal" then
			if not JS.t(v.over) then
				if JS.t(v.seen) then
					Game.showOffLines(v.seen.line, v.seen.x)
				end
				banner((if JS.t(v.seen) then "Not offside" else "Goal stands"), (if JS.t(v.seen) then "VAR: the goal stands" else "VAR: nothing wrong with it"), (if v.t == 0 then "h" else "a"), 2.4)
				Game.commEv("varRes", { kind = "goal", ok = 1, on = (if JS.t(v.seen) then 1 else 0) })
				return
			end
			local why = (if JS.t(v.hand) then "Handball" else "Offside")
			if not JS.t(v.hand) then
				Game.showOffLines(v.off.line, v.off.x)
			end
			JS.put(Game.state.score, v.t, math.max(0, Game.state.score[JS.key(v.t)] - 1))
			Game.updateBoard()
			if (v.p or NaN) >= 0 then
				JS.put(Game.state.gls, v.p, math.max(0, JS.or_(Game.state.gls[JS.key(v.p)], 1) - 1))
				local ok0, done0, val0 = pcall(function()
					if JS.t(Game.lgPlaying) and JS.t(JS.len(Game.lgPlaying.sc)) then
						Game.lgPlaying.sc:pop()
					end
				end)
			end
			local sc = Game.all[JS.key(v.p)]
			local card = ""
			if JS.t(v.hand) and JS.t(sc) and not JS.t(sc.off) then
				Game.state.yel[JS.key(sc.team)] += 1
				sc.yc = JS.or_(sc.yc, 0) + 1
				card = " · yellow card"
				if (sc.yc or NaN) >= 2 then
					Game.state.red[JS.key(sc.team)] += 1
					Game.sendOff(sc)
					card = " · second yellow, sent off"
				end
			end
			local ok1, done1, val1 = pcall(function()
				local E = Game.state.events[JS.key(v.ev)]
				if JS.t(E) then
					E.dis = why
					local sk = Game.all[JS.key(E.pI)]
					local as = Game.all[JS.key(E.asI)]
					if JS.t(sk) and JS.t(sk.st) then
						sk.st.g = math.max(0, sk.st.g - 1)
					end
					if JS.t(as) and JS.t(as.st) then
						as.st.a = math.max(0, as.st.a - 1)
					end
				end
				if JS.t(v.hand) and JS.t(sc) then
					Game.evPush(JS.Object.assign({ ty = (if JS.t(sc.off) then "2y" else "y"), t = sc.team, hand = 1 }, Game.evWho(sc)))
				end
				if JS.t(v.hand) and JS.t(sc) and JS.t(sc.st) then
					sc.st.y += 1
				end
			end)
			banner("No goal", "VAR: " .. why .. JS.s(card), "r", 2)
			Game.sfx.whistle(2)
			Game.commEv("varRes", { kind = "goal", ok = 0, why = why })
		elseif v.kind == "pen" then
			if not JS.t(v.over) then
				banner("Penalty stands", "VAR check complete", "", 1.8)
				Game.commEv("varRes", { kind = "pen", ok = 1 })
				return
			end
			local off = Game.all[JS.key(v.off)]
			if JS.t(off) then
				JS.put(Game.state.fouls, off.team, math.max(0, Game.state.fouls[JS.key(off.team)] - 1))
			end
			if v.card == "yellow" and JS.t(off) then
				JS.put(Game.state.yel, off.team, math.max(0, Game.state.yel[JS.key(off.team)] - 1))
				off.yc = math.max(0, JS.or_(off.yc, 1) - 1)
				if JS.t(off.st) then
					off.st.y = math.max(0, off.st.y - 1)
				end
				local E = JS.m.slice(JS.or_(Game.state.events, JS.arr({}, 0))):reverse():find(function(e)
					return e.ty == "y" and e.t == off.team and e.n == Game.shirtN(off.num) and not JS.t(e.dis)
				end)
				if JS.t(E) then
					E.dis = "no foul"
				end
			end
			banner("No penalty", "VAR: no foul, the decision is overturned", "", 2)
			Game.commEv("varRes", { kind = "pen", ok = 0 })
		elseif v.kind == "foul" then
			if not JS.t(v.over) then
				banner((if JS.t(v.inBox) then "Penalty stands" else "Free kick stands"), "VAR check complete", "", 1.8)
				Game.commEv("varRes", { kind = "pen", ok = 1 })
			else
				local off = Game.all[JS.key(v.off)]
				if JS.t(off) then
					JS.put(Game.state.fouls, off.team, math.max(0, Game.state.fouls[JS.key(off.team)] - 1))
					if v.card == "yellow" then
						JS.put(Game.state.yel, off.team, math.max(0, Game.state.yel[JS.key(off.team)] - 1))
						off.yc = math.max(0, JS.or_(off.yc, 1) - 1)
						if JS.t(off.st) then
							off.st.y = math.max(0, off.st.y - 1)
						end
					elseif v.card == "red" then
						JS.put(Game.state.red, off.team, math.max(0, Game.state.red[JS.key(off.team)] - 1))
						if JS.t(off.st) then
							off.st.r = math.max(0, off.st.r - 1)
						end
						if JS.t(v.second) then
							JS.put(Game.state.yel, off.team, math.max(0, Game.state.yel[JS.key(off.team)] - 1))
							off.yc = math.max(0, JS.or_(off.yc, 2) - 1)
							if JS.t(off.st) then
								off.st.y = math.max(0, off.st.y - 1)
							end
						end
						if JS.t(off.off) then
							off.off = false
							off.mesh.visible = true
							off.pos:set(Game.clamp(v.x, -Game.FL + 2, Game.FL - 2), 0, Game.clamp(v.z + 2, -Game.FW + 1, Game.FW - 1))
							off.vel:set(0, 0, 0)
						end
					end
					if JS.t(v.card) then
						local E = JS.m.slice(JS.or_(Game.state.events, JS.arr({}, 0))):reverse():find(function(e)
							return (e.ty == "y" or e.ty == "2y" or e.ty == "r") and e.t == off.team and e.n == Game.shirtN(off.num) and not JS.t(e.dis)
						end)
						if JS.t(E) then
							E.dis = "no foul"
						end
					end
					Game.updateBoard()
				end
				banner("No foul", "VAR: the decision is overturned", "", 2)
				Game.commEv("varRes", { kind = "pen", ok = 0 })
			end
		elseif v.kind == "off" then
			Game.showOffLines(v.line, v.px)
			Game.commEv("varRes", { kind = "off", ok = (if JS.t(v.over) then 0 else 1) })
			if not JS.t(v.over) then
				banner("Offside", "VAR: offside by " .. JS.s(metres(math.max(v.by, 0.1))), "", 2.4)
			else
				JS.put(Game.state.offN, v.att, math.max(0, Game.state.offN[JS.key(v.att)] - 1))
				banner("Not offside", "VAR: the flag was wrong", (if v.att == 0 then "h" else "a"), 2.4)
				Game.sfx.whistle(1)
			end
		else
			if JS.t(v.over) then
				banner("Penalty!", "VAR: penalty to " .. JS.s(Game.teams[JS.key(v.tm)].name), (if v.tm == 0 then "h" else "a"), 2)
				Game.sfx.whistle(1)
				Game.commEv("varRes", { kind = "chk", ok = 0, t = v.tm })
			else
				banner("No penalty", "VAR check complete, play on", "", 1.8)
				Game.commEv("varRes", { kind = "chk", ok = 1 })
			end
		end
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
	end
	
	varResume = function(v)
		Game.state.mode = "play"
		if v.kind == "goal" then
			if not JS.t(v.over) then
				Game.afterGoal()
				return
			end
			if (Game.state.clock or NaN) >= (Game.matchEnd() or NaN) then
				Game.fullTime()
				return
			end
			if JS.t(Game.state.halfDue) then
				Game.state.halfDue = false
				Game.halftime()
				return
			end
			if JS.t(v.off) and not JS.t(v.hand) then
				Game.restart(1 - v.t, Game.clamp(v.off.x, -Game.FL + 1, Game.FL - 1), Game.clamp(v.off.z, -Game.FW + 1, Game.FW - 1), "Free kick")
				return
			end
			local def = 1 - v.t
			local own = -Game.teams[def].dir * Game.FL
			Game.restart(def, own + Game.teams[def].dir * 11, Game.rand(-6, 6), "Free kick")
			return
		end
		if v.kind == "pen" then
			if not JS.t(v.over) then
				Game.startFK(v.tm, v.x, v.z, true)
			else
				Game.restart(1 - v.tm, v.x, v.z, "Free kick")
			end
			return
		end
		if v.kind == "foul" then
			if not JS.t(v.over) then
				if JS.t(v.inBox) or JS.t(v.direct) then
					Game.startFK(v.tm, v.x, v.z, v.inBox)
				else
					Game.restart(v.tm, v.x, v.z, "Free kick")
				end
			else
				Game.restart(1 - v.tm, v.x, v.z, "Free kick")
			end
			return
		end
		if v.kind == "off" then
			Game.restart((if JS.t(v.over) then v.att else 1 - v.att), v.x, v.z, "Free kick")
			return
		end
		if JS.t(v.over) then
			local gx = Game.teams[JS.key(v.tm)].dir * Game.FL
			Game.startFK(v.tm, gx - Game.teams[JS.key(v.tm)].dir * 11, 0, true)
			return
		end
		Game.ball.pos:copy(v.ball)
		Game.ball.vel:set(0, 0, 0)
		if (v.owner or NaN) >= 0 and JS.t(Game.all[JS.key(v.owner)]) and not JS.t(Game.all[JS.key(v.owner)].off) then
			Game.take(Game.all[JS.key(v.owner)])
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		metres = function(d) return (if math.abs(d) < 0.1 then "level" else JS.m.toFixed(math.abs(d), 1) .. " m") end
		window_banner = function(...)
			local a = JS.pack(...)
			return Game.banner(JS.unpack(a))
		end
	end
end
