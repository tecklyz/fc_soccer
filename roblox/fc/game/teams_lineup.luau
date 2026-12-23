-- Made from src/teams/lineup.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local TAKER
	Game.fixNums = function(ti)
		local T = JS.at(Game.teams, ti)
		local F = JS.at(Game.FORMATIONS, JS.at(Game.formIdx, ti))
		T.players:forEach(function(p)
			if JS.t(p.f) then
				p.num = Game.luNum(T.abbr, Game.slotNum(T, F, p.f))
			end
		end)
	end
	
	Game.applyFormation = function(ti)
		local F = JS.at(Game.FORMATIONS, JS.at(Game.formIdx, ti))
		JS.at(Game.teams, ti).players:forEach(function(p, i)
			local f = JS.at(F.slots, i)
			if not JS.t(f) then
				return
			end
			p.f = f
			p.role = f.role
			p.num = Game.luNum(JS.at(Game.teams, ti).abbr, Game.slotNum(JS.at(Game.teams, ti), F, f))
			do
				local K = JS.at(Game.teams, ti).kitDef
				if JS.t(K) and JS.t(p.numM) and JS.typeof(Game.numberTex) == "function" then
					p.numM.map = (if p.role == "GK" then Game.numberTex(Game.shirtN(p.num), "#14161c") else Game.numberTex(Game.shirtN(p.num), K.num, K.numStroke))
				end
			end
			if JS.typeof(Game.setLook) == "function" then
				Game.setLook(p, Game.lookFor(JS.at(Game.teams, ti), p))
			end
		end)
		if JS.typeof(Game.updateCaptains) == "function" then
			Game.updateCaptains()
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.fwdOrder = function(T)
			return T.players:filter(function(p) return p.role ~= "GK" and not JS.t(p.off) end):sort(function(a, b) return (if JS.t(b.f.a - a.f.a) then b.f.a - a.f.a else math.abs(a.f.z) - math.abs(b.f.z)) end)
		end
		-- Designated set-piece takers: shooting free kicks and penalties (and the first kick of a shootout)
		TAKER = JS.ordered({ MUN = 7, RMA = 7, NAS = 7, JUV = 7, MCI = 9, MIA = 10, BAR = 10, TEC = 7 }, { "MUN", "RMA", "NAS", "JUV", "MCI", "MIA", "BAR", "TEC" })
		Game.setPieceTaker = function(T)
			local n = JS.at(TAKER, T.abbr)
			return JS.orf((if JS.t(n) then T.players:find(function(p) return p.num == n and not JS.t(p.off) and p.role ~= "GK" end) else n), function() return JS.at(Game.fwdOrder(T), 0) end)
		end
		Game.striker = function(T) return JS.at(Game.fwdOrder(T), 0) end
	end
end
