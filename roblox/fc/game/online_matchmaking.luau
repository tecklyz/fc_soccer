-- Made from src/online/matchmaking.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local roomP, getRoom, SEARCH_MS, searchTimer, searchStart, mmPresence, stopSearch, myPeer, matchTick, beginMatch, restoreSaved
	-- ----- Online: matchmaking -----
	getRoom = function()
		if not JS.t(roomP) then
			local ok0, done0, val0 = pcall(function()
				roomP = (if JS.t(JS.window.claude) and JS.typeof(JS.window.claude.use) == "function" then JS.Promise.resolve(JS.window.claude.use("room")).catch(function() return nil end) else JS.Promise.resolve(nil))
			end)
			if not ok0 then
				local e = { message = done0 }
				roomP = JS.Promise.resolve(nil)
			end
		end
		return roomP
	end
	
	mmPresence = function(extra)
		return {
			mm = JS.Object.assign({
				s = "search",
				v = 11,
				club = JS.at(Game.pickIdx, 0),
				fm = JS.at(Game.formIdx, 0),
				len = Game.state.matchLen,
				t = Game.net.searchT,
			}, JS.or_(extra, {})),
		}
	end
	
	Game.findMatch = function()
		if JS.t(Game.net.searching) or JS.t(Game.net.on) then
			return
		end
		Game.sfx.init()
		Game.net.searching = true
		Game.net.proposed = nil
		searchStart = JS.performance.now()
		Game.S_("#searchMsg").textContent = "Looking for another player…"
		Game.S_("#searchCount").textContent = "10"
		Game.S_("#searchBar").style.transform = "scaleX(1)"
		Game.show("#searchOv", true)
		JS.clearInterval(searchTimer)
		searchTimer = JS.setInterval(function()
			local left = SEARCH_MS - (JS.performance.now() - searchStart)
			Game.S_("#searchCount").textContent = JS.String(math.max(0, math.ceil(left / 1000)))
			Game.S_("#searchBar").style.transform = "scaleX(" .. JS.s(Game.clamp(left / SEARCH_MS, 0, 1)) .. ")"
			if left <= 0 and JS.t(Game.net.searching) then
				stopSearch("No player found in 10 seconds. Try again, or play against the AI.")
			end
		end, 100)
		local room = nil
		if not JS.t(Game.net.searching) then
			return
		end
		if not JS.t(room) then
			stopSearch("Online play only works when the game is open in Claude while you are signed in.")
			return
		end
		Game.net.room = room
		Game.net.searchT = JS.Date.now()
		room.presence(mmPresence()).catch(function() end)
		Game.net.unsubLobby = room.onPeers(matchTick, function()
			if JS.t(Game.net.searching) then
				stopSearch("Online play is not available right now. Try again later.")
			end
		end)
		matchTick()
	end
	
	stopSearch = function(msg)
		Game.net.searching = false
		JS.clearInterval(searchTimer)
		local ok1, done1, val1 = pcall(function()
			if JS.t(Game.net.unsubLobby) then
				Game.net.unsubLobby()
			end
		end)
		Game.net.unsubLobby = nil
		if JS.t(Game.net.room) then
			Game.net.room.presence({ mm = nil }).catch(function() end)
		end
		Game.show("#searchOv", false)
		Game.toHome(msg)
	end
	
	myPeer = function(room)
		local me = room.peers():find(function(p) return p.sameTab end)
		return (if JS.t(me) then me.peer else me)
	end
	
	matchTick = function()
		if not JS.t(Game.net.searching) or not JS.t(Game.net.room) then
			return
		end
		local room = Game.net.room
		local me = myPeer(room)
		if not JS.t(me) then
			return
		end
		local S = room.peers():filter(function(p)
			return (if p.kind == "viewer" and JS.t(p.presence) and JS.t(p.presence.mm) and JS.typeof(p.presence.mm) == "object" and p.presence.mm.s == "search" and p.presence.mm.v == 11 then JS.Number.isFinite(JS.num(p.presence.mm.t)) else (if p.kind == "viewer" and JS.t(p.presence) and JS.t(p.presence.mm) and JS.typeof(p.presence.mm) == "object" and p.presence.mm.s == "search" then p.presence.mm.v == 11 else (if p.kind == "viewer" and JS.t(p.presence) and JS.t(p.presence.mm) and JS.typeof(p.presence.mm) == "object" then p.presence.mm.s == "search" else (if p.kind == "viewer" and JS.t(p.presence) and JS.t(p.presence.mm) then JS.typeof(p.presence.mm) == "object" else (if p.kind == "viewer" and JS.t(p.presence) then p.presence.mm else p.kind == "viewer" and p.presence)))))
		end):sort(function(a, b)
			return (if JS.t(JS.num(a.presence.mm.t) - JS.num(b.presence.mm.t)) then JS.num(a.presence.mm.t) - JS.num(b.presence.mm.t) else (if (a.peer or NaN) < (b.peer or NaN) then -1 else 1))
		end)
		local i = S:findIndex(function(p) return p.peer == me end)
		if i < 0 then
			return
		end
		local partner = JS.at(S, (if math.fmod(i, 2) == 0 then i + 1 else i - 1))
		if not JS.t(partner) then
			if JS.t(Game.net.proposed) then
				Game.net.proposed = nil
				room.presence(mmPresence({ to = nil })).catch(function() end)
			end
			return
		end
		if Game.net.proposed ~= partner.peer then
			Game.net.proposed = partner.peer
			room.presence(mmPresence({ to = partner.peer })).catch(function() end)
		end
		if partner.presence.mm.to == me then
			beginMatch(me, partner)
		end
	end
	
	beginMatch = function(me, partner)
		local pm, theirs, len, mine, theirF, myF, clean, name
		Game.net.searching = false
		JS.clearInterval(searchTimer)
		local ok2, done2, val2 = pcall(function()
			if JS.t(Game.net.unsubLobby) then
				Game.net.unsubLobby()
			end
		end)
		Game.net.unsubLobby = nil
		pm = partner.presence.mm
		theirs = Game.clamp(JS.or_(math.floor(JS.num(pm.club)), 0), 0, Game.CLUB_N - 1)
		len = (if JS.m.includes(JS.arr({ [0] = 120, 240, 420 }, 3), JS.num(pm.len)) then JS.num(pm.len) else 240)
		Game.net.host = (me or NaN) < (partner.peer or NaN)
		Game.net.me = (if JS.t(Game.net.host) then 0 else 1)
		Game.net.partner = partner.peer
		Game.net.savedPick = JS.arr({ [0] = JS.at(Game.pickIdx, 0), JS.at(Game.pickIdx, 1) }, 2)
		Game.net.savedForm = JS.arr({ [0] = JS.at(Game.formIdx, 0), JS.at(Game.formIdx, 1) }, 2)
		mine = JS.at(Game.pickIdx, 0)
		JS.put(Game.pickIdx, 0, (if JS.t(Game.net.host) then mine else theirs))
		JS.put(Game.pickIdx, 1, (if JS.t(Game.net.host) then theirs else mine))
		theirF = Game.clamp(JS.or_(math.floor(JS.num(pm.fm)), 0), 0, JS.len(Game.FORMATIONS) - 1)
		myF = JS.at(Game.formIdx, 0)
		JS.put(Game.formIdx, 0, (if JS.t(Game.net.host) then myF else theirF))
		JS.put(Game.formIdx, 1, (if JS.t(Game.net.host) then theirF else myF))
		Game.applyFormation(0)
		Game.applyFormation(1)
		if not JS.t(Game.net.host) then
			Game.state.matchLen = len
		end
		Game.net.room.presence({ mm = { s = "playing" } }).catch(function() end)
		Game.S_("#searchMsg").textContent = "Opponent found! Joining the match…"
		clean = function(x)
			return JS.or_(JS.m.slice(JS.m.replace(JS.m.toLowerCase(JS.String(x)), JS.regex("[^a-z0-9]", "g"), ""), 0, 20), "x")
		end
		name = JS.m.slice("fl11-" .. (JS.arr({ [0] = me, partner.peer }, 2)):sort():map(clean):join("-"), 0, 48)
		local ok3, done3, val3 = pcall(function()
			Game.net.game = Game.net.room:join(name)
		end)
		if not ok3 then
			local e = { message = done3 }
			restoreSaved()
			Game.setMatchup(false)
			stopSearch("Could not join the match. Try again.")
			return
		end
		JS.Object.assign(Game.net, {
			on = true,
			evSeq = 0,
			evs = JS.arr({}, 0),
			remoteSeq = 0,
			remoteIn = { x = 0, z = 0, sp = false },
			hb = 0,
			lastHb = -1,
			lastSt = nil,
			seen = nil,
			bn = nil,
			lastRecv = JS.performance.now(),
		})
		JS.put(Game.human, 1, true)
		Game.net.unsubGame = Game.net.game.onPeers(function(ch)
			if Game.state.mode == "play" and ch.left:some(function(p) return p.peer == Game.net.partner end) then
				Game.netAbort("Your opponent left the match.")
			end
		end)
		Game.setMatchup(false)
		Game.show("#searchOv", false)
		if JS.t(Game.net.host) then
			Game.startMatch()
		else
			Game.startGuest()
		end
	end
	
	restoreSaved = function()
		if JS.t(Game.net.savedLen) then
			Game.state.matchLen = Game.net.savedLen
			Game.net.savedLen = nil
		end
		if JS.t(Game.net.savedPick) then
			JS.put(Game.pickIdx, 0, JS.at(Game.net.savedPick, 0))
			JS.put(Game.pickIdx, 1, JS.at(Game.net.savedPick, 1))
			Game.net.savedPick = nil
		end
		if JS.t(Game.net.savedStad) then
			Game.applyStadium(Game.net.savedStad)
			Game.net.savedStad = nil
		end
		if JS.t(Game.net.savedMent) then
			JS.put(Game.ment, 0, JS.at(Game.net.savedMent, 0))
			JS.put(Game.ment, 1, JS.at(Game.net.savedMent, 1))
			Game.net.savedMent = nil
		end
		if JS.t(Game.net.savedForm) then
			JS.put(Game.formIdx, 0, JS.at(Game.net.savedForm, 0))
			JS.put(Game.formIdx, 1, JS.at(Game.net.savedForm, 1))
			Game.net.savedForm = nil
			Game.applyFormation(0)
			Game.applyFormation(1)
		end
	end
	
	Game.startGuest = function()
		Game.Bank.start()
		Game.sfx.init()
		Game.setD(Game.DIFF.normal)
		Game.comm.stop()
		Game.comm.seen = 0
		Game.statsReset()
		Game.renderSummary(nil)
		Game.restoreSquads()
		Game.state.subApplied = 0
		Game.state.subsLeft = JS.arr({ [0] = 5, 5 }, 2)
		JS.Object.assign(Game.state, {
			mode = "play",
			pensOnly = false,
			replay = nil,
			score = JS.arr({ [0] = 0, 0 }, 2),
			clock = 0,
			goalTimer = 0,
			shots = JS.arr({ [0] = 0, 0 }, 2),
			poss = JS.arr({ [0] = 0, 0 }, 2),
			charge = -1,
			freeze = 0,
			halfDone = false,
			so = nil,
			pens = nil,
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
		Game.placeFormation(0)
		for _, p in JS.each(Game.all) do
			p.net = nil
		end
		Game.ball.net = nil
		Game.ball.owner = nil
		Game.ball.pos:set(0, Game.BR, 0)
		Game.ball.vel:set(0, 0, 0)
		JS.put(Game.ctrls, 0, Game.striker(JS.at(Game.teams, 0)))
		Game.assignCtrl((function()
			JS.put(Game.ctrls, 1, Game.striker(JS.at(Game.teams, 1)))
			return JS.at(Game.ctrls, 1)
		end)())
		Game.S_("#ctrlNum").textContent = Game.tagOf(Game.ctrl)
		Game.S_("#netTag").textContent = " · Online vs " .. JS.s(JS.at(Game.teams, 0).name)
		Game.S_("#pauseBtn").hidden = true
		Game.updateBoard()
		Game.show("#menu", false)
		Game.show("#endOv", false)
		Game.show("#pauseOv", false)
		Game.setHud(true)
		Game.banner("Kick off", JS.s(JS.at(Game.teams, 0).name) .. " vs " .. JS.s(JS.at(Game.teams, 1).name), "l", 1.6)
	end
	
	-- left: the opponent closed the match. Without it the connection just dropped and nobody can tell whose fault it was, so no one gains
	-- from it: a player who was behind takes the loss, otherwise the match doesn't count.
	Game.netAbort = function(msg, left)
		local h2hP = nil
		if JS.typeof(Game.h2hPlaying) ~= "undefined" and JS.t(Game.h2hPlaying) and not JS.t(Game.h2hPlaying.done) and JS.t(msg) then
			h2hP = Game.h2hPlaying
			Game.setH2hPlaying(nil)
			local sc = Game.state.score
			local me = Game.net.me
			local gf = JS.at(sc, me)
			local ga = JS.at(sc, 1 - me)
			if JS.t(left) then
				Game.h2hApply("W", gf, ga, "Online player (left)", true)
				msg = "Your opponent left the match. You get the win."
			elseif (gf or NaN) < (ga or NaN) then
				Game.h2hApply("L", gf, ga, "Online player (connection lost)", true)
				msg = "The connection was lost while you were behind, so it counts as a loss."
			else
				msg = "The connection was lost. This match does not count."
			end
		end
		local g = Game.net.game
		Game.net.game = nil
		local ok4, done4, val4 = pcall(function()
			if JS.t(Game.net.unsubGame) then
				Game.net.unsubGame()
			end
		end)
		Game.net.unsubGame = nil
		if JS.t(g) then
			g.leave().catch(function() end)
		end
		Game.net.peer = nil
		if JS.t(Game.net.room) then
			Game.net.room.presence({ mm = nil }).catch(function() end)
		end
		Game.net.on = false
		Game.net.host = false
		Game.net.me = 0
		JS.put(Game.human, 1, false)
		Game.net.partner = nil
		for _, p in JS.each(Game.all) do
			p.net = nil
		end
		Game.ball.net = nil
		restoreSaved()
		Game.setMatchup(false)
		if Game.state.mode == "menu" or Game.state.mode == "end" then
			Game.placeFormation()
		end
		Game.assignCtrl((function()
			JS.put(Game.ctrls, 0, Game.striker(JS.at(Game.teams, 0)))
			return JS.at(Game.ctrls, 0)
		end)())
		Game.S_("#netTag").textContent = ""
		Game.S_("#pauseBtn").hidden = false
		Game.state.charge = -1
		Game.S_("#power").hidden = true
		if JS.t(h2hP) then
			Game.h2hRestore(h2hP)
		end
		Game.toHome(msg)
	end
	
	-- runs once, after every module has its functions
	return function()
		roomP = nil
		getRoom()
		SEARCH_MS = 10000
		searchTimer = 0
		searchStart = 0
		Game.S_("#cancelSearch").onclick = function()
			if JS.t(Game.h2hS) or JS.t(Game.h2hDropLink()) then
				Game.h2hStopSearch()
				Game.openH2H()
				return
			end
			if JS.t(Game.net.peer) or not JS.t(Game.net.room) then
				Game.stopRoom("")
			else
				stopSearch("")
			end
			if Game.homeMode == nil then
				Game.setHomeView("pvp")
			end
		end
	end
end
