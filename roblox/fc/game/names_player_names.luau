-- Made from src/names/player-names.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local localNames, namesTyping, NAMES_URLS, fetchNames
	-- ----- Player names (typed by the player, saved in this browser) -----
	Game.saveNames = function(stamp)
		if not JS.t(Game.isAdmin()) then
			return
		end
		local ok0, done0, val0 = pcall(function()
			JS.localStorage.setItem("fcfifa-names", JS.JSON.stringify(Game.pnames))
			JS.localStorage.setItem("fcfifa-names-t", JS.String((if JS.t(stamp) then stamp else JS.Date.now())))
		end)
		if not JS.t(stamp) and JS.typeof(Game.ghQueue) == "function" then
			Game.ghQueue()
		end
	end
	
	-- shared names: names.json in the same folder as the game (only the owner of the GitHub repo can change it)
	Game.cleanShared = function(o)
		local out = {}
		if not JS.t(o) or JS.typeof(o) ~= "object" then
			return out
		end
		for _, _t2 in JS.each(JS.Object.entries(o)) do
			local ab = _t2[0]
			local m = _t2[1]
			if not JS.m.test(JS.regex("^[A-Z]{2,4}$", ""), ab) or not JS.t(m) or JS.typeof(m) ~= "object" then
				continue
			end
			for _, _t3 in JS.each(JS.Object.entries(m)) do
				local n = _t3[0]
				local v = _t3[1]
				local k = JS.parseInt(n, 10)
				if (k or NaN) >= 1 and (k or NaN) <= 16 and JS.typeof(v) == "string" and JS.t(JS.m.trim(v)) then
					JS.put((function()
						JS.put(out, ab, JS.or_(JS.at(out, ab), {}))
						return JS.at(out, ab)
					end)(), k, JS.m.slice(JS.m.trim(v), 0, 24))
				end
			end
		end
		return out
	end
	
	-- Player names and skill moves are set by the admin only.
	-- Shared copy: names.json in your GitHub repo (the admin's game writes it there automatically when a GitHub token is set up).
	-- Every account on every device loads it and checks again every minute. One rule for everyone: the newest names win.
	Game.cleanSkills = function(o)
		local out = {}
		if not JS.t(o) or JS.typeof(o) ~= "object" then
			return out
		end
		for _, _t4 in JS.each(JS.Object.entries(o)) do
			local ab = _t4[0]
			local m = _t4[1]
			if JS.m.test(JS.regex("^[A-Z]{2,4}$", ""), ab) and JS.t(m) and JS.typeof(m) == "object" then
				for _, _t5 in JS.each(JS.Object.entries(m)) do
					local n = _t5[0]
					local v = _t5[1]
					if JS.t(JS.at(Game.SK, v)) and JS.num(n) >= 1 and JS.num(n) <= 16 then
						JS.put((function()
							JS.put(out, ab, JS.or_(JS.at(out, ab), {}))
							return JS.at(out, ab)
						end)(), JS.num(n), v)
					end
				end
			end
		end
		return out
	end
	
	localNames = function()
		local ok5, done5, val5 = pcall(function()
			return true, {
				n = Game.cleanShared(JS.JSON.parse(JS.or_(JS.localStorage.getItem("fcfifa-names"), "{}"))),
				s = Game.cleanSkills(JS.JSON.parse(JS.or_(JS.localStorage.getItem("fcfifa-skills"), "{}"))),
				t = JS.or_(JS.num(JS.localStorage.getItem("fcfifa-names-t")), 0),
			}
		end)
		if not ok5 then
			local e = { message = done5 }
			return { n = {}, s = {}, t = 0 }
		end
		if ok5 and done5 then return val5 end
	end
	
	Game.applyNames = function()
		local L = localNames()
		local use = L
		if JS.t(Game.remoteNames) and ((Game.remoteNames.t or NaN) > (L.t or NaN) or not JS.t(L.t) and not JS.t(Game.namesCount(L.n))) then
			use = Game.remoteNames
		end
		Game.pnames = JS.JSON.parse(JS.JSON.stringify(use.n))
		Game.setPskills(JS.JSON.parse(JS.JSON.stringify(use.s)))
		if use == Game.remoteNames and JS.t(Game.isAdmin()) then
			local ok6, done6, val6 = pcall(function()
				JS.localStorage.setItem("fcfifa-names", JS.JSON.stringify(Game.pnames))
				JS.localStorage.setItem("fcfifa-skills", JS.JSON.stringify(Game.pskills))
				JS.localStorage.setItem("fcfifa-names-t", JS.String(JS.or_(Game.remoteNames.t, 1)))
			end)
		end
		local ok7, done7, val7 = pcall(function()
			Game.updateCaptains()
		end)
		-- looks follow the names
		local ok8, done8, val8 = pcall(function()
			if not JS.t(Game.S_("#clubOv").hidden) and JS.t(Game.draftInv.myClub) then
				Game.renderClub()
			end
			if not JS.t(Game.S_("#draftOv").hidden) then
				Game.renderDraft()
			end
			if not JS.t(Game.S_("#namesOv").hidden) and not JS.t(namesTyping()) then
				Game.renderNames()
			end
		end)
	end
	
	-- where everyone reads names.json from: next to the game on your site, plus your GitHub Pages address so the copy inside Claude gets them too
	fetchNames = function()
		for _, u in JS.each(NAMES_URLS) do
			local ok9, done9, val9 = pcall(function()
				Game.fetch(JS.s(u) .. (if JS.m.includes(u, "?") then "&" else "?") .. "v=" .. JS.s(JS.Date.now()), { cache = "no-store" })["then"](function(r) return (if JS.t(r.ok) then r.json() else nil) end)["then"](function(d)
					if not JS.t(d) or JS.typeof(d) ~= "object" or not JS.t(d.names) then
						return
					end
					local R = { n = Game.cleanShared(d.names), s = Game.cleanSkills(d.skills), t = JS.or_(JS.num(d.t), 0) }
					if JS.t(Game.remoteNames) and (Game.remoteNames.t or NaN) > (R.t or NaN) then
						return
					end
					Game.remoteNames = R
					Game.namesFile = { t = R.t, n = Game.namesCount(R.n) }
					Game.applyNames()
				end).catch(function() end)
			end)
			if ok9 and done9 then return val9 end
		end
	end
	
	-- setters: other modules can read these variables but only this module can assign them
	Game.setNamesFile = function(v)
		Game.namesFile = v
		return Game.namesFile
	end
	
	Game.setRemoteNames = function(v)
		Game.remoteNames = v
		return Game.remoteNames
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.pnames = {}
		local ok10, done10, val10 = pcall(function()
			local v = JS.JSON.parse(JS.or_(JS.localStorage.getItem("fcfifa-names"), "{}"))
			if JS.t(v) and JS.typeof(v) == "object" then
				Game.pnames = v
			end
		end)
		Game.cleanName = function(s)
			return JS.m.slice(JS.m.trim(JS.m.replace(JS.m.replace(JS.String(JS.or_(s, "")), JS.regex("[\\u0000-\\u001f\\u007f<>]", "g"), ""), JS.regex("\\s+", "g"), " ")), 0, 24)
		end
		Game.namesFile = nil
		Game.remoteNames = nil
		Game.namesCount = function(N)
			return JS.Object.values(N):reduce(function(s2, m) return JS.add(s2, JS.len(JS.Object.keys(JS.or_(m, {})))) end, 0)
		end
		namesTyping = function()
			local a = JS.document.activeElement
			return not not (JS.t(a) and JS.t(a.closest) and JS.t(a.closest("#namesGrid")))
		end
		Game.applyNames()
		JS.window.addEventListener("storage", function(e)
			if e.key == "fcfifa-names" or e.key == "fcfifa-skills" or e.key == "fcfifa-names-t" then
				Game.applyNames()
			end
		end)
		NAMES_URLS = (function()
			local u = JS.arr({ [0] = "names.json" }, 1)
			if not JS.m.test(JS.regex("github\\.io$", ""), JS.location.hostname) then
				u:push("https://tecklyz.github.io/fcfifa/names.json")
			end
			return u
		end)()
		fetchNames()
		JS.setInterval(function()
			if Game.state.mode == "menu" or Game.state.mode == "end" then
				fetchNames()
			end
		end, 60000)
	end
end
