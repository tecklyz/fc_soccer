-- Asks the server for everything that changes your tokens, shards, cards and ranks, and shows what it answers.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bank = { on = true, flush = function() end }
local JS, Game, remotes
local version, busy, queue = 0, false, {}

function Bank.connect(js, folder)
	JS, remotes = js, folder
end
function Bank.start(game_)
	if game_ then Game = game_ else remotes.Began:FireServer() end -- the game calls it without anything when a match starts
end
function Bank.apply(state)
	if type(state) ~= "table" or state.version <= version then return end
	version = state.version
	Game.draftInv, Game.upg = JS.JSON.parse(state.draft), JS.JSON.parse(state.upg)
end
local function ask(...)
	busy = true
	Bank.flush() -- the server has to know your lineup first
	local ok, result, state = pcall(function(...) return remotes.Bank:InvokeServer(...) end, ...)
	if ok then Bank.apply(state) else warn("FC Fifa bank: " .. tostring(result)) end
	busy = false
	local nextOne = table.remove(queue, 1)
	if nextOne then task.spawn(nextOne) end
	return if ok and result then JS.JSON.parse(result) else nil
end
-- for a button: a second tap while the server is still answering does nothing
local function tap(...)
	if busy then return nil end
	return ask(...)
end
-- for everything else: waits its turn
local function later(f)
	if busy then table.insert(queue, f) else task.spawn(f) end
end
local function plain(a)
	local t = {}
	for i = 0, a.length - 1 do t[i + 1] = a[i] end
	return t
end

function Bank.draft(page, n) return tap("draft", page, n) end
function Bank.buy(page, a, n) return tap("buy", page, a, n) end
function Bank.pick(kind, a, n) return tap("pick", kind, a, n) end
function Bank.code(code) return tap("code", code) end
function Bank.codePick(a, n) return tap("codePick", a, n) end
function Bank.sell(i) return tap("sell", i) end
function Bank.feed(n) return tap("feed", n) end
function Bank.rank(n) return tap("rank", n) end
function Bank.dups(cards) return tap("dups", plain(cards)) end
function Bank.train(n, cards) return tap("train", n, plain(cards)) end
function Bank.club(a) later(function() ask("club", a) end) end
function Bank.claim(why, n) later(function() ask("claim", why, n) end) end
function Bank.cup(done) later(function() done(ask("cup") == true) end) end

return Bank
