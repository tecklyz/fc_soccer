-- Made from src/core/utils.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- runs once, after every module has its functions
	return function()
		Game.AK = function(k) return (if JS.t(Game.ACC) then JS.s(k) .. "@" .. JS.s(Game.ACC) else k) end
		Game.pwHash = function(u, pw) return Game.sha256("fcfifa|" .. JS.s(u) .. "|" .. JS.s(pw)) end
		Game.FL = 50
		Game.FW = 32
		Game.GW = 5
		Game.GH = 2.7
		Game.BR = 0.17
		Game.G = 20
		-- 34 cm across: bigger than a real ball (22 cm), so it can be seen from the match camera
		Game.DIFF = JS.ordered({
			easy = JS.ordered({ spd = 0.86, tackle = 0.7, acc = 0.5, save = -0.12 }, { "spd", "tackle", "acc", "save" }),
			normal = JS.ordered({ spd = 0.96, tackle = 1.3, acc = 0.72, save = 0 }, { "spd", "tackle", "acc", "save" }),
			hard = JS.ordered({ spd = 1.05, tackle = 2.1, acc = 0.9, save = 0.1 }, { "spd", "tackle", "acc", "save" }),
		}, { "easy", "normal", "hard" })
		Game.S_ = function(s) return JS.document.querySelector(s) end
		Game.clamp = function(v, a, b)
			return (if (v or NaN) < (a or NaN) then a else (if (v or NaN) > (b or NaN) then b else v))
		end
		Game.rand = function(a, b) return JS.add(a, math.random() * (b - a)) end
		Game.lerpAngle = function(a, b, t)
			local d = math.fmod(math.fmod(JS.add(b - a, math.pi), 2 * math.pi) + 2 * math.pi, 2 * math.pi) - math.pi
			return JS.add(a, d * t)
		end
		Game.dxz = function(a, b) return JS.hypot(a.x - b.x, a.z - b.z) end
	end
end
