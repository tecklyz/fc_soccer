-- Made from src/data/face-version.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- runs once, after every module has its functions
	return function()
		-- The version of the face model in use. `node face-model/version.mjs` changes it
		Game.FACE_VERSION = 10
	end
end
