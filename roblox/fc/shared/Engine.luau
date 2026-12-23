-- Starts the real FC Fifa game code (translated to Luau) and returns its shared table, Game.
local FC = script.Parent.FC
local JS = require(FC.JS)
local List = require(FC.Game._List)

local Engine = { JS = JS }

function Engine.start(measure, sound, progress, Peer, Robux, Bank)
	local DOM = require(FC.DOM)(JS, require(FC.Game._Page))
	Engine.DOM = DOM
	Engine.Layout = require(FC.Layout)(JS, DOM, require(FC.Game._Css), measure)
	local Game = { THREE = require(FC.THREE)(JS), Math = JS.Math, devicePixelRatio = 1, fetch = JS.Stub }
	for _, name in List.stubs do
		Game[name] = JS.Stub
	end
	Game.sfx = sound
	Game.Peer = Peer -- connects two players
	Game.Robux = Robux -- the Robux shop
	Game.Bank = Bank -- your tokens and cards, kept by the server
	Game.realReady = function() return false end
	Game.heard = {} -- window events the game listens for: keydown, keyup, blur, resize
	Game.addEventListener = function(name, f)
		Game.heard[name] = Game.heard[name] or {}
		table.insert(Game.heard[name], f)
	end
	Game.URLSearchParams = { new = function() return { get = function() return nil end } end } -- Roblox has no invite links
	Game.Path2D = { new = function() return JS.stub() end }

	local starts = {}
	for i, name in List.modules do
		table.insert(starts, { name, require(FC.Game[name])(Game) })
		if i % 6 == 0 then
			task.wait()
		end
	end
	for i, item in starts do
		local ok, message = xpcall(item[2], function(m) return tostring(m) .. "\n" .. debug.traceback() end)
		if not ok then
			warn("FC Fifa: " .. item[1] .. " did not start: " .. message)
		end
		if progress then
			progress(i / #starts)
		end
		if i % 4 == 0 then
			task.wait()
		end
	end
	-- parts of the website that don't exist here: menu music, sharing name lists
	local page = JS.document
	for _, s in { "#musicBox", "#musFab", "#muteBtn", "#acct", ".acct" } do
		local e = page.querySelector(s)
		if e then
			e.hidden = true
		end
	end
	local buttons = page.querySelectorAll("#modePick .ibtn")
	for i = 0, buttons.length - 1 do
		if buttons[i].textContent:find("Edit player names") then
			buttons[i].hidden = true
		end
	end
	Engine.Game = Game
	return Game
end

return Engine
