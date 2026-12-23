-- Every player's tokens, shards, cards and ranks. The server runs the game's own card code here, with one player's cards
-- swapped in at a time. A player's game can only ask for things; what it gets is decided here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Engine = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Engine"))
local Codes = require(script.Parent.Codes)
local sha256 = require(script.Parent.Sha256)
local JS = Engine.JS

local DRAFT, UPG, LINEUP = "fcfifa-draft", "fcfifa-upg", "fcfifa-lineup"
local MATCH_TIME = 55 -- seconds: the shortest match is 60 on the clock
local LEFT_TIME = 30 -- a win because the opponent left
local CUP_MATCHES = 5 -- matches you have to play yourself for each trophy prize
local MAX_RATE = 15 -- requests a second
local CODE_WAIT = 1 -- seconds between two secret codes, so nobody can guess them by trying thousands
local DIVISIONS = 6 -- in Head to Head, from Amateur to FC Champion

local Bank = { owns = { [DRAFT] = true, [UPG] = true } }
local Game

function Bank.start()
	local quiet = function() end
	local silent = setmetatable({ muted = true, ctx = false }, { __index = function() return quiet end })
	JS.innerWidth, JS.innerHeight = 1280, 720
	JS.matchMedia = function() return { matches = false, addEventListener = quiet } end
	Game = Engine.start(function() return 0, 0 end, silent, nil, JS.Stub, { price = function() return 0 end, blocked = function() return "" end, buy = quiet }, { on = false })
	-- nobody looks at the server's screen
	Game.renderClub, Game.renderDraft = quiet, quiet
end

local function parse(text)
	local ok, v = pcall(function() return JS.JSON.parse(text) end)
	return if ok and type(v) == "table" then v else nil
end
local function open(s)
	if not s.bank then
		local d = parse(s.data[DRAFT] or "null")
		if not d or d.v ~= 1 or not JS.Array.isArray(d.cards) then d = JS.JSON.parse('{"v":1,"tokens":30,"cards":[]}') end
		if d.myClub == "TEC" then d.myClub = nil end
		s.bank = { draft = d, upg = parse(s.data[UPG] or "{}") or JS.JSON.parse("{}"), version = s.bankVersion or 0 }
	end
	Game.draftInv, Game.upg = s.bank.draft, s.bank.upg
	Game.lineups = parse(s.data[LINEUP] or "{}") or JS.JSON.parse("{}")
end

-- runs f with this player's cards. If anything goes wrong, nothing changes
local function change(s, f, ...)
	open(s)
	local ok, result = xpcall(f, function(m) return tostring(m) .. "\n" .. debug.traceback() end, ...)
	if not ok then
		s.bank = nil
		warn("FC Fifa bank: " .. result)
		return nil
	end
	s.data[DRAFT], s.data[UPG] = JS.JSON.stringify(Game.draftInv), JS.JSON.stringify(Game.upg)
	s.bankVersion = (s.bankVersion or 0) + 1
	s.dirty = true
	return result
end
function Bank.state(s)
	return { version = s.bankVersion or 0, draft = s.data[DRAFT], upg = s.data[UPG] }
end
function Bank.give(s, item)
	change(s, function() Game.robuxGive(item) end)
end

local function whole(x) return type(x) == "number" and x == math.floor(x) and math.abs(x) < 1e9 end
local function list(t)
	if type(t) ~= "table" or #t > 20000 then return nil end
	local out = {}
	for i, v in ipairs(t) do
		if not whole(v) then return nil end
		out[i - 1] = v
	end
	return JS.arr(out, #t)
end

local asks = {}
function asks.draft(_, page, n) return whole(page) and whole(n) and Game.bankDraft(page, n) end
function asks.buy(_, page, a, n) return whole(page) and type(a) == "string" and whole(n) and Game.bankBuy(page, a, n) end
function asks.pick(_, kind, a, n) return type(kind) == "string" and type(a) == "string" and whole(n) and Game.bankPick(kind, a, n) end
-- a secret code. "no" if it's wrong; if it lets you choose a player, that is remembered until you do
function asks.code(s, code)
	if type(code) ~= "string" or #code > 128 or os.clock() - (s.codeAt or -CODE_WAIT) < CODE_WAIT then return nil end
	s.codeAt = os.clock()
	local kind = Codes[sha256("fccode|" .. code)]
	if not kind then return "no" end
	if kind == "cur" then Game.bankCode() else s.codePick = kind end
	return kind
end
function asks.codePick(s, a, n)
	local r = s.codePick and type(a) == "string" and whole(n) and Game.bankCodePick(s.codePick, a, n)
	if r then s.codePick = nil end
	return r
end
function asks.sell(_, i) return whole(i) and Game.bankSell(i) end
function asks.feed(_, n) return whole(n) and Game.feedCard(n) end
function asks.rank(_, n) return whole(n) and Game.bankRank(n) end
function asks.dups(_, cards)
	local l = list(cards)
	return l and Game.dupPoints(l)
end
function asks.train(_, n, cards)
	local l = list(cards)
	return l and whole(n) and Game.bankTrain(n, l)
end
function asks.club(_, a) return type(a) == "string" and Game.bankClub(a) end
-- the match runs in the player's game, so the result can't be checked, but the time and the amounts can
function asks.claim(s, why, n)
	local m, d = s.match, Game.draftInv
	if not m or type(why) ~= "string" or not whole(n) then return false end
	local time = os.clock() - m.began
	if why == "match" then
		if m.paid or time < MATCH_TIME or (n ~= 2 and n ~= 3 and n ~= 5) then return false end
		m.paid = true
		d.played = (d.played or 0) + 1
	elseif why == "win" then
		if m.win or n ~= 3 or not (m.paid or time >= LEFT_TIME) then return false end
		m.win = true
	elseif why == "division" then
		-- each division's bonus once, and one for each match
		local at = n / 10
		if m.division or not m.win or not whole(at) or at < 1 or at > DIVISIONS then return false end
		local bit = bit32.lshift(1, at)
		if bit32.band(d.divs or 0, bit) ~= 0 then return false end
		m.division = true
		d.divs = bit32.bor(d.divs or 0, bit)
	else
		return false
	end
	Game.drTokens(n)
	return true
end
function asks.cup()
	local d = Game.draftInv
	if (d.played or 0) < CUP_MATCHES then return false end
	d.played = 0
	Game.drTokens(25)
	Game.drElite()
	return true
end

-- a request from a player's game. Returns the answer as text, and the player's cards as they are now
function Bank.ask(s, name, ...)
	local now = math.floor(os.clock())
	if s.askSecond ~= now then s.askSecond, s.asked = now, 0 end
	s.asked += 1
	if s.asked > MAX_RATE or type(name) ~= "string" or not asks[name] then return nil end
	local result = change(s, asks[name], s, ...)
	return if result then JS.JSON.stringify(result) else nil, Bank.state(s)
end
function Bank.began(s)
	s.match = { began = os.clock() }
end

return Bank
