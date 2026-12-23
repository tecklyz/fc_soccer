-- Made from src/data/star-sculpts.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- runs once, after every module has its functions
	return function()
		Game.SCULPTS = {}
		Game.HAIRDOS = {}
	end
end
