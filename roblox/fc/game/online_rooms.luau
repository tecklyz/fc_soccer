-- Made from src/online/rooms.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local PEER_PREFIX, newCode, cleanCode, showRoomOv, createRoom, joinRoom
	-- ----- Online: room codes (peer-to-peer, no backend) -----
	-- The PeerJS public broker only introduces the two browsers; after that the match runs over a direct WebRTC data channel.
	newCode = function()
		local A = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
		local s = ""
		for i = 0, 4 do
			s = JS.add(s, JS.at(A, JS.bor(math.random() * JS.len(A), 0)))
		end
		return s
	end
	
	-- Wraps a data connection in the same presence/peers/onPeers/leave shape the match sync already uses
	Game.makeLink = function(conn, peer)
		local L, gone
		L = {
			partnerPres = nil,
			cbs = JS.arr({}, 0),
			closed = false,
			onHello = nil,
			presence = function(obj)
				if JS.t(conn.open) then
					local ok3, done3, val3 = pcall(function()
						conn.send(obj)
					end)
				end
				return JS.Promise.resolve()
			end,
			peers = function()
				return (if JS.t(L.partnerPres) then JS.arr({ [0] = { peer = "partner", sameTab = false, presence = L.partnerPres } }, 1) else JS.arr({}, 0))
			end,
			onPeers = function(cb)
				L.cbs:push(cb)
				return function() L.cbs = L.cbs:filter(function(x) return x ~= cb end) end
			end,
			leave = function()
				L.closed = true
				local ok4, done4, val4 = pcall(function()
					conn.close()
				end)
				local ok5, done5, val5 = pcall(function()
					peer.destroy()
				end)
				return JS.Promise.resolve()
			end,
		}
		conn.on("data", function(d)
			if not JS.t(d) or JS.typeof(d) ~= "object" then
				return
			end
			if JS.t(d.hello) then
				if JS.t(L.onHello) then
					L.onHello(d.hello)
				end
			else
				L.partnerPres = JS.Object.assign({}, L.partnerPres, d)
			end
		end)
		gone = function()
			if not JS.t(L.closed) then
				L.closed = true
				L.cbs:forEach(function(cb) return cb({ left = JS.arr({ [0] = { peer = "partner" } }, 1) }) end)
			end
		end
		conn.on("close", gone)
		conn.on("error", gone)
		return L
	end
	
	showRoomOv = function(kind, code)
		Game.S_("#searchKick").textContent = (if kind == "host" then "Your room code" else "Joining room")
		Game.S_("#searchCount").textContent = code
		Game.S_("#searchMsg").textContent = (if kind == "host" then "Setting up the room…" else "Connecting to your friend…")
		Game.S_(".sbar").hidden = true
		Game.show("#copyCode", false)
		Game.S_("#copyCode").textContent = "Copy invite link"
		Game.show("#searchOv", true)
	end
	
	Game.stopRoom = function(msg)
		Game.net.searching = false
		JS.clearTimeout(Game.net.joinTimer)
		if JS.t(Game.net.peer) and not JS.t(Game.net.on) then
			local ok6, done6, val6 = pcall(function()
				Game.net.peer.destroy()
			end)
		end
		Game.net.peer = nil
		Game.show("#searchOv", false)
		Game.toHome(msg)
	end
	
	createRoom = function()
		if JS.t(Game.net.searching) or JS.t(Game.net.on) then
			return
		end
		if not JS.t(Game.Peer) then
			Game.toHome("Online play could not load. Check your internet connection and reload the page.")
			return
		end
		Game.sfx.init()
		Game.net.searching = true
		local code = newCode()
		Game.net.code = code
		showRoomOv("host", code)
		local peer = Game.Peer.new(JS.s(PEER_PREFIX) .. JS.m.toLowerCase(code), { debug = 0 })
		Game.net.peer = peer
		peer.on("open", function()
			if JS.t(Game.net.searching) then
				Game.S_("#searchMsg").textContent = "Tell your friend this code. They need to be in the same Roblox server as you. The match starts as soon as they join."
			end
		end)
		peer.on("error", function(e)
			if not JS.t(Game.net.searching) then
				return
			end
			if JS.t(e) and e.type == "unavailable-id" then
				local ok7, done7, val7 = pcall(function()
					peer.destroy()
				end)
				Game.net.searching = false
				createRoom()
				return
			end
			Game.stopRoom("Could not create the room. Check your internet connection and try again.")
		end)
		peer.on("connection", function(conn)
			if JS.t(Game.net.on) or not JS.t(Game.net.searching) then
				local ok8, done8, val8 = pcall(function()
					conn.close()
				end)
				return
			end
			conn.on("open", function()
				if JS.t(Game.net.on) then
					return
				end
				local L = Game.makeLink(conn, peer)
				L.onHello = function(h) return Game.beginRoomMatch(L, true, h) end
				L.presence(Game.helloMsg())
			end)
		end)
	end
	
	joinRoom = function()
		local code, peer, fail
		if JS.t(Game.net.searching) or JS.t(Game.net.on) then
			return
		end
		code = cleanCode(Game.S_("#roomCode").value)
		if (JS.len(code) or NaN) < 4 then
			local n = Game.S_("#homeNote")
			n.textContent = "Type the room code your friend sent you."
			n.hidden = false
			Game.S_("#roomCode").focus()
			return
		end
		if not JS.t(Game.Peer) then
			Game.toHome("Online play could not load. Check your internet connection and reload the page.")
			return
		end
		Game.sfx.init()
		Game.net.searching = true
		showRoomOv("join", code)
		peer = Game.Peer.new({ debug = 0 })
		Game.net.peer = peer
		fail = function(m)
			if JS.t(Game.net.searching) then
				Game.stopRoom(m)
				Game.setHomeView("pvp")
				Game.S_("#roomCode").value = code
				local n = Game.S_("#homeNote")
				n.textContent = m
				n.hidden = false
			end
		end
		peer.on("error", function(e)
			return fail((if JS.t(e) and e.type == "peer-unavailable" then "No room found with code " .. JS.s(code) .. ". Check the code, and that you are both in the same Roblox server." else "Could not join the room. Check your internet connection and try again."))
		end)
		peer.on("open", function()
			if not JS.t(Game.net.searching) then
				return
			end
			local conn = peer.connect(JS.s(PEER_PREFIX) .. JS.m.toLowerCase(code), { reliable = true, serialization = "json" })
			conn.on("open", function()
				if JS.t(Game.net.on) then
					return
				end
				local L = Game.makeLink(conn, peer)
				L.onHello = function(h) return Game.beginRoomMatch(L, false, h) end
				L.presence(Game.helloMsg())
			end)
		end)
		JS.clearTimeout(Game.net.joinTimer)
		Game.net.joinTimer = JS.setTimeout(function()
			return fail("Could not reach that room. Make sure your friend still has it open, then try again.")
		end, 15000)
	end
	
	Game.beginRoomMatch = function(L, host, h)
		if JS.t(Game.net.on) then
			return
		end
		Game.net.searching = false
		JS.clearTimeout(Game.net.joinTimer)
		local theirs = Game.clamp(JS.or_(math.floor(JS.num(h.club)), 0), 0, Game.CLUB_N - 1)
		local len = (if JS.m.includes(JS.arr({ [0] = 120, 240, 420 }, 3), JS.num(h.len)) then JS.num(h.len) else 240)
		local theirF = Game.clamp(JS.or_(math.floor(JS.num(h.fm)), 0), 0, JS.len(Game.FORMATIONS) - 1)
		Game.net.host = host
		Game.net.me = (if JS.t(host) then 0 else 1)
		Game.net.partner = "partner"
		Game.net.room = nil
		Game.net.game = L
		Game.net.savedPick = JS.arr({ [0] = JS.at(Game.pickIdx, 0), JS.at(Game.pickIdx, 1) }, 2)
		Game.net.savedForm = JS.arr({ [0] = JS.at(Game.formIdx, 0), JS.at(Game.formIdx, 1) }, 2)
		Game.net.savedMent = JS.arr({ [0] = JS.at(Game.ment, 0), JS.at(Game.ment, 1) }, 2)
		Game.net.savedStad = Game.stadium
		Game.net.savedLen = Game.state.matchLen
		if not JS.t(host) and Game.STADIUMS:some(function(x) return x.id == h.st end) then
			Game.applyStadium(h.st)
		end
		local theirM = JS.orf(Game.clamp(math.floor(JS.num(h.mt)), 0, 4), function() return (if JS.num(h.mt) == 0 then 0 else 2) end)
		local myM = JS.at(Game.ment, 0)
		JS.put(Game.ment, 0, (if JS.t(host) then myM else theirM))
		JS.put(Game.ment, 1, (if JS.t(host) then theirM else myM))
		local mine = JS.at(Game.pickIdx, 0)
		local myF = JS.at(Game.formIdx, 0)
		JS.put(Game.pickIdx, 0, (if JS.t(host) then mine else theirs))
		JS.put(Game.pickIdx, 1, (if JS.t(host) then theirs else mine))
		JS.put(Game.formIdx, 0, (if JS.t(host) then myF else theirF))
		JS.put(Game.formIdx, 1, (if JS.t(host) then theirF else myF))
		Game.applyFormation(0)
		Game.applyFormation(1)
		if not JS.t(host) then
			Game.state.matchLen = len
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
			shotN = 0,
			shot = nil,
			lastRecv = JS.performance.now(),
		})
		JS.put(Game.human, 1, true)
		Game.net.unsubGame = L.onPeers(function(ch)
			local review = (if JS.t(Game.state.replay) then Game.state.replay.review else Game.state.replay)
			-- watching a goal after full time
			if not JS.t(review) and Game.state.mode ~= "menu" and Game.state.mode ~= "end" and ch.left:some(function(p) return p.peer == Game.net.partner end) then
				Game.netAbort("Your friend left the match.", JS.performance.now() - Game.net.lastRecv < 3000)
			end
		end)
		-- data right up to the close = they left; silence first = the connection died
		Game.setMatchup(false)
		Game.show("#searchOv", false)
		if JS.t(host) then
			Game.startMatch()
		else
			Game.startGuest()
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		PEER_PREFIX = "fcfifa-room-"
		cleanCode = function(v)
			return JS.m.slice(JS.m.replace(JS.m.toUpperCase(JS.String(JS.or_(v, ""))), JS.regex("[^A-Z0-9]", "g"), ""), 0, 6)
		end
		Game.helloMsg = function()
			return {
				hello = {
					v = 12,
					club = JS.at(Game.pickIdx, 0),
					fm = JS.at(Game.formIdx, 0),
					len = Game.state.matchLen,
					mt = JS.at(Game.ment, 0),
					st = Game.stadium,
				},
			}
		end
		Game.S_("#createRoomBtn").onclick = function() return createRoom() end
		Game.S_("#joinRoomBtn").onclick = function() return joinRoom() end
		Game.S_("#roomCode").addEventListener("keydown", function(e)
			e.stopPropagation()
			if e.key == "Enter" then
				joinRoom()
			end
		end)
		Game.S_("#roomCode").addEventListener("input", function(e)
			local v = cleanCode(e.target.value)
			if v ~= e.target.value then
				e.target.value = v
			end
		end)
		Game.S_("#copyCode").onclick = function()
			local url, b, done
			url = JS.s(JS.add(JS.location.origin, JS.location.pathname)) .. "?room=" .. JS.s(Game.net.code)
			b = Game.S_("#copyCode")
			done = function() b.textContent = "Link copied!" end
			if JS.t(JS.navigator.clipboard) and JS.t(JS.navigator.clipboard.writeText) then
				JS.navigator.clipboard.writeText(url)["then"](done).catch(function() b.textContent = url end)
			else
				b.textContent = url
			end
		end
		do
			local qp = cleanCode(Game.URLSearchParams.new(JS.location.search):get("room"))
			if JS.t(qp) then
				Game.setHomeView("pvp")
				Game.S_("#roomCode").value = qp
			end
		end
	end
end
