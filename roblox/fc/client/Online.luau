-- Takes the place of PeerJS, the part of the website that connected two browsers. The game's own room, matchmaking and
-- match-sync code runs on top of it unchanged; messages go through Roblox (see Online.server.luau).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Online = {}

function Online.start(JS)
	local remote = ReplicatedStorage:WaitForChild("FCOnline")
	local Peer = {}
	local peers, links, waiting = {}, {}, {}
	local lastPeer = 0
	local stubMeta = getmetatable(JS.Stub)

	local function events(o)
		local list = {}
		o.on = function(name, f)
			list[name] = list[name] or {}
			table.insert(list[name], f)
			return o
		end
		return function(name, ...)
			for _, f in table.clone(list[name] or {}) do f(...) end
		end
	end

	-- ---------- messages: only what changed since the last one is sent, and the 22 players are packed small ----------
	local function pack(P)
		local rows, cols = P.length, P[0].length
		local b = buffer.create(2 + rows * cols * 2)
		buffer.writeu8(b, 0, rows)
		buffer.writeu8(b, 1, cols)
		local at = 2
		for i = 0, rows - 1 do
			local row = P[i]
			for k = 0, cols - 1 do
				local v = tonumber(row[k]) or 0
				if k == 2 then v = (v + math.pi) % (2 * math.pi) - math.pi end -- which way they face
				if v ~= v then v = 0 end
				buffer.writei16(b, at, math.clamp(math.round(v * 100), -32768, 32767))
				at += 2
			end
		end
		return b
	end
	local function unpackPlayers(b)
		local rows, cols = buffer.readu8(b, 0), buffer.readu8(b, 1)
		if buffer.len(b) ~= 2 + rows * cols * 2 then error("bad player list") end
		local P, at = {}, 2
		for i = 0, rows - 1 do
			local row = {}
			for k = 0, cols - 1 do
				row[k] = buffer.readi16(b, at) / 100
				at += 2
			end
			P[i] = JS.arr(row, cols)
		end
		return JS.arr(P, rows)
	end
	local function newConn(id)
		local conn = { open = id ~= nil, id = id }
		local fire = events(conn)
		local sent, got = {}, {}
		conn.fire = fire
		conn.send = function(message)
			if not conn.open then return end
			for kind, value in message do
				if type(value) ~= "table" then continue end
				local before = sent[kind] or {}
				sent[kind] = before
				local out = { kind = kind, set = {} }
				for k, v in value do
					if type(v) == "table" and getmetatable(v) == stubMeta then continue end -- parts Roblox doesn't have
					if k == "P" then
						out.players = pack(v)
						continue
					end
					local text = JS.JSON.stringify(v)
					if before[k] ~= text then
						before[k] = text
						out.set[k] = text
					end
				end
				for k in before do
					if value[k] == nil and before[k] ~= "null" then -- a value that was emptied
						before[k] = "null"
						out.set[k] = "null"
					end
				end
				remote:FireServer("send", conn.id, out)
			end
		end
		conn.receive = function(message)
			local whole = got[message.kind] or {}
			got[message.kind] = whole
			for k, text in message.set do whole[k] = JS.JSON.parse(text) end
			if message.players then whole.P = unpackPlayers(message.players) end
			fire("data", { [message.kind] = table.clone(whole) })
		end
		conn.lost = function()
			if not conn.open then return end
			conn.open = false
			links[conn.id] = nil
			fire("close")
		end
		conn.close = function()
			if not conn.open then return end
			remote:FireServer("close", conn.id)
			conn.lost()
		end
		return conn
	end

	-- ---------- Peer ----------
	Peer.new = function(name)
		lastPeer += 1
		local id = lastPeer
		local peer = { destroyed = false }
		peer.fire = events(peer)
		peers[id] = peer
		if type(name) == "string" then
			peer.name = name
			remote:FireServer("host", id, name)
		else
			table.insert(waiting, { "open", id })
		end
		peer.connect = function(room)
			local conn = newConn(nil)
			peer.conn = conn
			remote:FireServer("join", id, room)
			return conn
		end
		peer.destroy = function()
			if peer.destroyed then return end
			peer.destroyed = true
			peers[id] = nil
			if peer.conn then peer.conn.close() end
			if peer.name and not peer.refused then remote:FireServer("stop", peer.name) end
		end
		return peer
	end

	local handle = {}
	function handle.open(id)
		if peers[id] then peers[id].fire("open") end
	end
	function handle.taken(id)
		if not peers[id] then return end
		peers[id].refused = true
		peers[id].fire("error", { type = "unavailable-id" })
	end
	function handle.missing(id)
		if peers[id] then peers[id].fire("error", { type = "peer-unavailable" }) end
	end
	function handle.connection(id, link)
		local peer = peers[id]
		if not peer then
			remote:FireServer("close", link)
			return
		end
		local conn = newConn(link)
		links[link] = conn
		peer.conn = conn
		peer.fire("connection", conn)
		if conn.open then conn.fire("open") end
	end
	function handle.joined(id, link)
		local peer = peers[id]
		if not peer or not peer.conn then
			remote:FireServer("close", link)
			return
		end
		local conn = peer.conn
		conn.id, conn.open = link, true
		links[link] = conn
		conn.fire("open")
	end
	function handle.data(link, message)
		if links[link] then links[link].receive(message) end
	end
	function handle.closed(link)
		if links[link] then links[link].lost() end
	end

	remote.OnClientEvent:Connect(function(...) table.insert(waiting, { ... }) end)
	-- called once a frame, so messages never arrive in the middle of the game's own work
	Online.tick = function()
		if #waiting == 0 then return end
		local now = waiting
		waiting = {}
		for _, m in now do
			local ok, message = xpcall(handle[m[1]], function(e) return tostring(e) .. "\n" .. debug.traceback() end, m[2], m[3])
			if not ok then warn("FC Fifa online: " .. message) end
		end
	end
	Online.Peer = Peer
	return Peer
end

return Online
