-- Made from src/ui/flow.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- ----- Flow -----
	Game.show = function(el, on) Game.S_(el).hidden = not JS.t(on) end
	
	Game.setHud = function(on)
		for _, id in JS.each(JS.arr({ [0] = "#board", "#ctrlTag", "#tools", "#radar" }, 4)) do
			Game.S_(id).style.visibility = (if JS.t(on) then "visible" else "hidden")
		end
	end
	
	Game.startMatch = function(pensOnly)
		pensOnly = pensOnly == true and not JS.t(Game.net.on)
		Game.sfx.init()
		Game.setD((if JS.t(Game.net.on) then Game.DIFF.normal else JS.at(Game.DIFF, Game.state.diff)))
		if not JS.t(Game.net.on) then
			JS.put(Game.human, 1, false)
			Game.net.me = 0
		end
		Game.assignCtrl((function()
			JS.put(Game.ctrls, 0, Game.striker(JS.at(Game.teams, 0)))
			return JS.at(Game.ctrls, 0)
		end)())
		JS.put(Game.ctrls, 1, Game.striker(JS.at(Game.teams, 1)))
		Game.fpBegin()
		if not JS.t(pensOnly) then
			Game.Bank.start()
		end
		Game.S_("#netTag").textContent = (if JS.t(Game.net.on) then " · Online vs " .. JS.s(JS.at(Game.teams, 1).name) else "")
		Game.S_("#pauseBtn").hidden = Game.net.on
		Game.show("#searchOv", false)
		JS.Object.assign(Game.state, {
			mode = "play",
			score = JS.arr({ [0] = 0, 0 }, 2),
			clock = 0,
			goalTimer = 0,
			shots = JS.arr({ [0] = 0, 0 }, 2),
			poss = JS.arr({ [0] = 0, 0 }, 2),
			charge = -1,
			halfDone = false,
			halfDue = false,
			so = nil,
			pens = nil,
			pensOnly = pensOnly,
			fk = nil,
			et = nil,
			fouls = JS.arr({ [0] = 0, 0 }, 2),
			yel = JS.arr({ [0] = 0, 0 }, 2),
			red = JS.arr({ [0] = 0, 0 }, 2),
			offN = JS.arr({ [0] = 0, 0 }, 2),
			offs = nil,
			corners = JS.arr({ [0] = 0, 0 }, 2),
		})
		for _, p in JS.each(Game.all) do
			p.dive = nil
			p.off = false
			p.yc = 0
			p.slide = 0
			p.mesh.visible = true
		end
		Game.soShowUI(false)
		Game.show("#halfOv", false)
		Game.updateBoard()
		Game.show("#menu", false)
		Game.show("#endOv", false)
		Game.show("#pauseOv", false)
		Game.setHud(true)
		Game.comm.reset()
		Game.state.gls = {}
		Game.state.varPending = nil
		Game.state.chal = JS.arr({ [0] = 1, 1 }, 2)
		Game.state.lastBoxLoss = nil
		Game.state.lastOff = Game.state.lastBoxLoss
		Game.state.lastFoul = Game.state.lastOff
		Game.state.lastGoal = Game.state.lastFoul
		Game.subCEnd(true)
		Game.state.subQ = JS.arr({}, 0)
		Game.statsReset()
		Game.renderSummary(nil)
		Game.restoreSquads()
		Game.state.bench = JS.arr({ [0] = Game.makeBench(0), (Game.makeBench(1)) }, 2)
		Game.state.subsLeft = JS.arr({ [0] = 5, 5 }, 2)
		Game.state.lastSub = JS.arr({ [0] = -99, -99 }, 2)
		Game.state.subLog = JS.arr({}, 0)
		Game.state.subT = 1
		Game.subLabel()
		if JS.t(pensOnly) then
			Game.placeFormation(0)
			Game.ball.owner = nil
			Game.commEv("introPens", {})
			Game.startShootout()
			return
		end
		Game.kickoff(0)
		Game.banner("Kick off", JS.s(JS.at(Game.teams, 0).name) .. " vs " .. JS.s(JS.at(Game.teams, 1).name), "l", 1.6)
		Game.commEv("intro", {})
		if JS.t(Game.net.on) then
			Game.netSend(true)
		end
	end
	
	Game.endMatch = function()
		Game.state.mode = "end"
		Game.sfx.whistle(3)
		Game.state.charge = -1
		Game.S_("#power").hidden = true
		local ok0, done0, val0 = pcall(function()
			if not JS.t(Game.guest()) then
				Game.state.summary = Game.buildSummary()
			end
		end)
		if not ok0 then
			local e = { message = done0 }
			Game.state.summary = nil
		end
		Game.commEv("ft", {})
		local _t2 = Game.state.score
		local a = _t2[0]
		local b = _t2[1]
		Game.S_("#endScore").textContent = JS.s(a) .. " – " .. JS.s(b)
		local pe = Game.state.pens
		local won = (if JS.t(pe) then (if (JS.at(pe, 0) or NaN) > (JS.at(pe, 1) or NaN) then 0 else 1) else (if (a or NaN) > (b or NaN) then 0 else (if (a or NaN) < (b or NaN) then 1 else -1)))
		local pTxt = (if JS.t(pe) then " " .. JS.s(JS.at(pe, 0)) .. "–" .. JS.s(JS.at(pe, 1)) .. " on penalties" else "")
		Game.S_("#endLine").textContent = (if JS.t(Game.net.on) then (if won < 0 then "A draw after 90." else (if won == Game.net.me then "You win" .. pTxt .. "! Good game." else "You lost" .. pTxt .. ". Good game.")) else (if JS.t(pe) then JS.s(JS.at(Game.teams, won).name) .. " win" .. pTxt .. "." else (if (a or NaN) > (b or NaN) then JS.s(JS.at(Game.teams, 0).name) .. " take it under the lights." else (if (a or NaN) < (b or NaN) then JS.s(JS.at(Game.teams, 1).name) .. " win this one. Run it back?" else "Honours even after 90."))))
		if JS.t(Game.state.et) and not JS.t(Game.state.pensOnly) and not JS.t(pe) and a ~= b then
			Game.S_("#endLine").textContent ..= " (after extra time)"
		end
		Game.soShowUI(false)
		Game.show("#halfOv", false)
		for _, p in JS.each(Game.all) do
			p.dive = nil
		end
		Game.S_("#againBtn").textContent = (if JS.t(Game.net.on) then "New room" else (if JS.t(Game.state.pensOnly) then "New shootout" else "Play again"))
		Game.S_("#menuBtn").textContent = (if JS.t(Game.net.on) then "Back to home" else "Change settings")
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.netSend(true)
		end
		local tp = JS.or_(JS.add(JS.at(Game.state.poss, 0), JS.at(Game.state.poss, 1)), 1)
		local pa = JS.round(JS.at(Game.state.poss, 0) / tp * 100)
		if JS.t(Game.state.pensOnly) then
			Game.S_("#endScore").textContent = (if JS.t(pe) then JS.s(JS.at(pe, 0)) .. " – " .. JS.s(JS.at(pe, 1)) else "0 – 0")
			Game.S_("#endLine").textContent = (if JS.t(pe) then JS.s(JS.at(Game.teams, won).name) .. " win the shootout " .. JS.s(JS.at(pe, 0)) .. "–" .. JS.s(JS.at(pe, 1)) .. "." else "")
		end
		local ok2, done2, val2 = pcall(function()
			Game.renderSummary(Game.state.summary)
		end)
		if not ok2 then
			local e = { message = done2 }
			Game.renderSummary(nil)
		end
		Game.S_("#endStats").innerHTML = (if JS.t(Game.state.pensOnly) then "" else JS.s(Game.statRows()) .. (if JS.t(Game.state.pens) then "<span class=\"l\">" .. JS.s(JS.at(Game.state.pens, 0)) .. "</span><span class=\"c\">Penalties</span><span>" .. JS.s(JS.at(Game.state.pens, 1)) .. "</span>" else ""))
		if not JS.t(Game.net.on) and not JS.t(Game.state.pensOnly) then
			local sc = Game.state.score
			local me = 0
			local w = (if JS.t(pe) then (if (JS.at(pe, 0) or NaN) > (JS.at(pe, 1) or NaN) then 0 else 1) else (if (JS.at(sc, 0) or NaN) > (JS.at(sc, 1) or NaN) then 0 else (if (JS.at(sc, 0) or NaN) < (JS.at(sc, 1) or NaN) then 1 else -1)))
			local g = (if w == me then 5 else (if w < 0 then 3 else 2))
			Game.drTokens(g, "match")
			Game.S_("#endLine").textContent ..= " +" .. JS.s(g) .. " draft tokens."
		end
		if JS.t(Game.h2hPlaying) then
			Game.h2hRecord()
		end
		if JS.t(Game.wcPlaying) and not JS.t(Game.net.on) then
			Game.wcRecord()
		end
		if JS.t(Game.uclPlaying) and not JS.t(Game.net.on) then
			Game.uclRecord()
		end
		if JS.t(Game.lgPlaying) and not JS.t(Game.net.on) then
			Game.lgRecord()
		end
		Game.show("#endOv", true)
	end
	
	Game.pause = function(on)
		if JS.t(Game.net.on) or not JS.t(Game.S_("#subOv").hidden) then
			return
		end
		-- the substitutions screen pauses the match itself
		Game.syncMent()
		if Game.state.mode ~= "play" and Game.state.mode ~= "pause" then
			return
		end
		Game.state.mode = (if JS.t(on) then "pause" else "play")
		Game.show("#pauseOv", on)
		if JS.t(on) then
			Game.comm.stop()
		end
		if JS.t(on) then
			Game.state.charge = -1
			Game.S_("#power").hidden = true
		end
	end
	
	Game.toMenu = function()
		Game.fp.now = false
		Game.fp.on = Game.fp.now
		Game.subCEnd(true)
		Game.state.subQ = JS.arr({}, 0)
		Game.show("#subOv", false)
		Game.state.subPrev = nil
		Game.state.mode = "menu"
		Game.state.replay = nil
		Game.show("#replayTag", false)
		Game.comm.stop()
		for _, p in JS.each(Game.all) do
			p.off = false
			p.mesh.visible = true
			p.dive = nil
		end
		Game.fkShowUI(false)
		Game.updateBoard()
		if JS.typeof(Game.soShowUI) == "function" then
			Game.soShowUI(false)
		end
		Game.show("#halfOv", false)
		Game.show("#pauseOv", false)
		Game.show("#endOv", false)
		Game.show("#searchOv", false)
		Game.show("#menu", true)
		Game.setHud(false)
	end
	
	Game.setHomeView = function(mode)
		Game.homeMode = mode
		Game.show("#modePick", not JS.t(mode))
		Game.show("#setup", not not JS.t(mode))
		if JS.t(mode) then
			Game.S_("#homeNote").hidden = true
			local pvp = mode == "pvp"
			local pens = mode == "pens"
			Game.S_("#pick").classList.toggle("solo", pvp)
			Game.show("#diffRow", not pvp)
			Game.S_("#kitNote").style.display = (if pvp then "none" else "")
			Game.S_("#setupSub").textContent = (if pvp then "Pick your club, then create a room and send your friend the code, or type their code to join. The match length of whoever creates the room is used." else (if pens then "Pick both clubs and go straight to penalties. Five kicks each, then sudden death. Difficulty sets how well the AI keeper reads your shot." else (if mode == "fp" then "You are one player and see through his eyes. Look around with the mouse, move with WASD, hold click to shoot where you look, right-click to pass or call for the ball." else "Pick your club and the opponent. You attack left to right.")))
			Game.S_("#startBtn").textContent = (if pvp then "Find opponent" else (if pens then "Start shootout" else "Kick off"))
			Game.show("#formRowOpp", not pvp and not pens)
			Game.show("#mentRowOpp", not pvp and not pens)
			Game.show("#mentRowMe", not pens)
			Game.show("#startBtn", not pvp)
			Game.show("#roomRow", pvp)
			Game.show("#fpRow", mode == "fp")
			Game.show("#formRowMe", not pens)
			Game.show("#lenRow", not pens)
			Game.show("#formPrev", not pens)
			Game.drawFormPrev()
		end
	end
	
	Game.toHome = function(msg)
		Game.toMenu()
		Game.setHomeView(nil)
		local n = Game.S_("#homeNote")
		n.textContent = JS.or_(msg, "")
		n.hidden = not JS.t(msg)
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.homeMode = nil
		Game.S_("#fcBack").addEventListener("click", function() return Game.S_("#modePick").classList.remove("fcOpen") end)
		JS.document.querySelectorAll(".mode"):forEach(function(b)
			return b.addEventListener("click", function()
				Game.sfx.init()
				if b.dataset.mode == "fc" then
					Game.S_("#modePick").classList:add("fcOpen")
					return
				end
				if b.dataset.mode == "club" then
					Game.openClub()
					return
				end
				if b.dataset.mode == "h2h" then
					Game.openH2H()
					return
				end
				if b.dataset.mode == "draft" then
					Game.openDraft()
					return
				end
				if b.dataset.mode == "wc" then
					Game.openWC()
					return
				end
				if b.dataset.mode == "ucl" then
					Game.openUCL()
					return
				end
				if b.dataset.mode == "lg" then
					Game.openLG()
					return
				end
				Game.setHomeView(b.dataset.mode)
			end)
		end)
		Game.S_("#backBtn").onclick = function() return Game.setHomeView(nil) end
	end
end
