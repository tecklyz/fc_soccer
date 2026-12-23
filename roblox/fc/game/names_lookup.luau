-- Made from src/names/lookup.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local NAME_LINK
	-- a few players appear for two teams (Bayern's and Germany's keeper): naming either one names both
	-- the name typed in the names editor, or the built-in one
	Game.nmOf = function(a, n)
		local v = JS.at(JS.or_(JS.at(Game.pnames, a), {}), n)
		if JS.t(v) then
			return v
		end
		local L = NAME_LINK[JS.s(a) .. "#" .. JS.s(n)]
		return JS.or_(JS.orf((if JS.t(L) then JS.at(JS.or_(JS.at(Game.pnames, JS.at(L, 0)), {}), JS.at(L, 1)) else L), function() return JS.at(JS.or_(JS.at(Game.DEFAULT_NAMES, a), {}), n) end), "")
	end
	
	Game.pname = function(p)
		if not JS.t(p) or not JS.t(p.T) then
			return ""
		end
		return Game.nmOf(Game.idA(p), Game.idN(p))
	end
	
	Game.tagOf = function(p)
		if not JS.t(p) then
			return ""
		end
		local n = Game.pname(p)
		return "#" .. JS.s(Game.shirtN(p.num)) .. (if JS.t(n) then " " .. JS.s(n) else "")
	end
	
	-- runs once, after every module has its functions
	return function()
		NAME_LINK = JS.ordered({ ["BAY#1"] = JS.arr({ [0] = "GER", 1 }, 2), ["GER#1"] = JS.arr({ [0] = "BAY", 1 }, 2) }, { "BAY#1", "GER#1" })
	end
end
