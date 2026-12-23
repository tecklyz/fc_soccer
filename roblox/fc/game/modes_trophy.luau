-- Made from src/modes/trophy.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- ----- Winning a tournament on Roblox: the prize, without the website's trophy scene (used instead of modes/trophy.js) -----
	Game.startTrophy = function(kind, code, idx, reopen)
		Game.toMenu()
		reopen()
		local p = JS.document.createElement("p")
		p.className = "clubMsg"
		p.textContent = "Champions!"
		Game.Bank.cup(function(won)
			p.textContent = (if JS.t(won) then "Champions! +25 draft tokens and +" .. JS.s(Game.ELITE_WIN) .. " elite rank-up points." else "Champions! There is no prize this time: you have to play at least 5 matches yourself for each trophy.")
		end)
		local el = Game.S_(JS.at({ league = "#lgBody", ucl = "#uclBody", wc = "#wcBody" }, kind))
		el.prepend(p)
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.troph = nil
		Game.endTrophy = function() end
		Game.trophyPlace = function() end
		Game.trophyStep = function() end
	end
end
