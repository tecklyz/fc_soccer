-- Keeps every player's club, cards, tokens and tournaments between visits, and hands over what they buy with Robux.
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Bank = require(script.Parent.Bank)
local Products = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Products"))

Players.CharacterAutoLoads = false -- you play as your team, not as an avatar

local MAX_SIZE = 1000000 -- letters in one player's save
local store
do
	local ok, result = pcall(function() return DataStoreService:GetDataStore("FCFifa_v1") end)
	if ok then store = result else warn("Saving is off until the game is published: " .. tostring(result)) end
end

local folder = Instance.new("Folder")
folder.Name = "FCSave"
local load = Instance.new("RemoteFunction")
load.Name, load.Parent = "Load", folder
local save = Instance.new("RemoteEvent")
save.Name, save.Parent = "Save", folder

local ask = Instance.new("RemoteFunction")
ask.Name, ask.Parent = "Bank", folder
local began = Instance.new("RemoteEvent")
began.Name, began.Parent = "Began", folder

local shop = Instance.new("RemoteEvent")
shop.Name = "FCShop"

-- player -> { data, canSave, dirty, writing, done }. done: ids of past purchases, so none is ever given twice
local saves = {}

local function get(player)
	while saves[player] == "loading" do task.wait(0.1) end
	if saves[player] then return saves[player] end
	saves[player] = "loading"
	local data, canSave, bought = {}, false, nil
	if store then
		for attempt = 1, 3 do
			local ok, result = pcall(function() return store:GetAsync("p" .. player.UserId) end)
			if ok then
				canSave = true
				if type(result) == "table" then data = result end
				bought = data._shop
				data._shop = nil
				break
			end
			warn("Could not load a save: " .. tostring(result))
			if attempt < 3 then task.wait(attempt) end
		end
	end
	-- if loading failed, never save: that would wipe the player's real progress
	saves[player] = if player.Parent == Players then { data = data, canSave = canSave, dirty = false, done = bought and bought.done or {} } else nil
	return saves[player]
end

-- one save at a time for each player. Returns true if everything is safely stored
local function write(player)
	local s = saves[player]
	if type(s) ~= "table" or not s.canSave then return false end
	while s.writing do task.wait(0.1) end
	if not s.dirty then return true end
	s.dirty, s.writing = false, true
	local whole = table.clone(s.data)
	whole._shop = { done = table.clone(s.done) }
	local ok, message = pcall(function() store:SetAsync("p" .. player.UserId, whole) end)
	s.writing = false
	if not ok then
		s.dirty = true
		warn("Could not save: " .. tostring(message))
	end
	return ok
end

load.OnServerInvoke = function(player)
	local s = get(player)
	if not s then return nil end
	return s.data, s.canSave
end
-- everything a player's own game may save: lineups, tournaments, settings. Cards and tokens are the Bank's
save.OnServerEvent:Connect(function(player, changes)
	local s = saves[player]
	if type(s) ~= "table" or type(changes) ~= "table" then return end
	local size = 0
	local new = table.clone(s.data)
	for k, v in changes do
		if type(k) ~= "string" or #k > 100 or Bank.owns[k] or not k:match("^f%w+%-") then continue end
		if type(v) == "string" then new[k] = v elseif v == false then new[k] = nil end
	end
	for k, v in new do
		if not Bank.owns[k] then size += #k + #v end
	end
	if size > MAX_SIZE then return end
	s.data, s.dirty = new, true
end)
ask.OnServerInvoke = function(player, ...)
	local s = get(player)
	if not s then return nil end
	return Bank.ask(s, ...)
end
began.OnServerEvent:Connect(function(player)
	local s = saves[player]
	if type(s) == "table" then Bank.began(s) end
end)
-- ---------- Robux ----------
local function give(player, s, item)
	Bank.give(s, item)
	shop:FireClient(player, item, Bank.state(s))
end
-- only in Studio, and only while the product has no id yet
shop.OnServerEvent:Connect(function(player, action, item)
	local p = type(item) == "string" and Products[item]
	if action ~= "test" or not p or p.id ~= 0 or not RunService:IsStudio() then return end
	local s = get(player)
	if s then give(player, s, item) end
end)
-- Roblox calls this after someone pays, and again later until it hears "granted". That is only said once it's stored
MarketplaceService.ProcessReceipt = function(receipt)
	local later = Enum.ProductPurchaseDecision.NotProcessedYet
	local item
	for name, p in Products do
		if p.id ~= 0 and p.id == receipt.ProductId then item = name end
	end
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not item or not player then return later end
	local s = get(player)
	if not s or not s.canSave then return later end
	if not table.find(s.done, receipt.PurchaseId) then
		table.insert(s.done, receipt.PurchaseId)
		if #s.done > 300 then table.remove(s.done, 1) end
		give(player, s, item)
	end
	if not write(player) then return later end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

Players.PlayerRemoving:Connect(function(player)
	write(player)
	saves[player] = nil
end)
game:BindToClose(function()
	local waiting = 0
	for _, player in Players:GetPlayers() do
		waiting += 1
		task.spawn(function()
			write(player)
			waiting -= 1
		end)
	end
	while waiting > 0 do task.wait() end
end)
Bank.start()
folder.Parent = ReplicatedStorage
shop.Parent = ReplicatedStorage
while true do
	task.wait(60)
	for player in saves do task.spawn(write, player) end
end
