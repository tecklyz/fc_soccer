-- Connects two players for "Play a friend" and "Head to Head": it opens rooms and passes messages between the pair.
-- The match itself runs on the computer of whoever opened the room, the same as on the website.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MAX_ROOMS = 6 -- one player can have open at once
local MAX_SIZE = 40000 -- letters in one message
local MAX_RATE = 150 -- messages a second

local remote = Instance.new("RemoteEvent")
remote.Name = "FCOnline"

local rooms = {} -- room name -> { player, peer, link }
local links = {} -- link id -> { a, b, room }
local nextLink = 0
local rate = {} -- player -> { second, count }

local function closeLink(id)
	local link = links[id]
	if not link then return end
	links[id] = nil
	if link.room.link == id then link.room.link = nil end
	for _, player in { link.a, link.b } do
		if player.Parent == Players then remote:FireClient(player, "closed", id) end
	end
end
local function closeRoom(name)
	local room = rooms[name]
	if not room then return end
	rooms[name] = nil
	if room.link then closeLink(room.link) end
end

local function goodMessage(m)
	if type(m) ~= "table" or (m.kind ~= "hello" and m.kind ~= "st" and m.kind ~= "inp") or type(m.set) ~= "table" then return false end
	local size, count = 0, 0
	for k, v in m.set do
		if type(k) ~= "string" or type(v) ~= "string" then return false end
		size += #k + #v
		count += 1
	end
	if m.players ~= nil then
		if typeof(m.players) ~= "buffer" then return false end
		size += buffer.len(m.players)
	end
	return size <= MAX_SIZE and count <= 80
end

local actions = {}
function actions.host(player, peer, name)
	if type(peer) ~= "number" or type(name) ~= "string" or #name > 40 then return end
	local mine = 0
	for _, room in rooms do
		if room.player == player then mine += 1 end
	end
	if rooms[name] or mine >= MAX_ROOMS then
		remote:FireClient(player, "taken", peer)
		return
	end
	rooms[name] = { player = player, peer = peer }
	remote:FireClient(player, "open", peer)
end
function actions.join(player, peer, name)
	if type(peer) ~= "number" or type(name) ~= "string" then return end
	local room = rooms[name]
	if not room or room.link or room.player == player then
		remote:FireClient(player, "missing", peer)
		return
	end
	nextLink += 1
	room.link = nextLink
	links[nextLink] = { a = room.player, b = player, room = room }
	remote:FireClient(room.player, "connection", room.peer, nextLink)
	remote:FireClient(player, "joined", peer, nextLink)
end
function actions.send(player, id, message)
	local link = links[id]
	if not link or (link.a ~= player and link.b ~= player) then return end
	if not goodMessage(message) then
		closeLink(id)
		return
	end
	remote:FireClient(if link.a == player then link.b else link.a, "data", id, { kind = message.kind, set = message.set, players = message.players })
end
function actions.close(player, id)
	local link = links[id]
	if link and (link.a == player or link.b == player) then closeLink(id) end
end
function actions.stop(player, name)
	if type(name) == "string" and rooms[name] and rooms[name].player == player then closeRoom(name) end
end

local function leave(player)
	for name, room in table.clone(rooms) do
		if room.player == player then closeRoom(name) end
	end
	for id, link in table.clone(links) do
		if link.a == player or link.b == player then closeLink(id) end
	end
end

remote.OnServerEvent:Connect(function(player, action, a, b)
	local now, r = math.floor(os.clock()), rate[player]
	if not r or r.second ~= now then
		r = { second = now, count = 0 }
		rate[player] = r
	end
	r.count += 1
	if r.count > MAX_RATE then
		if r.count == MAX_RATE + 1 then leave(player) end -- nobody playing normally sends this much
		return
	end
	if type(action) ~= "string" or a == nil or a ~= a then return end
	local f = actions[action]
	if f then f(player, a, b) end
end)
Players.PlayerRemoving:Connect(function(player)
	leave(player)
	rate[player] = nil
end)
remote.Parent = ReplicatedStorage
