-- Made from src/core/accounts.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- ----- Accounts: username + password, kept on this device. Each account has its own club, draft, upgrades and tournaments.
	-- Only the admin account can name players; everyone else gets the names from names.json next to the game. -----
	Game.sha256 = function(str)
		local ascii, rr, mp, maxW, res, words, hash, k, pc, isC, bitLen, m
		ascii = Game.unescape(Game.encodeURIComponent(str))
		rr = function(v, a) return JS.bor(JS.ushr(v, a), JS.shl(v, 32 - a)) end
		mp = math.pow
		maxW = mp(2, 32)
		res = ""
		words = JS.arr({}, 0)
		hash = JS.arr({}, 0)
		k = JS.arr({}, 0)
		pc = 0
		isC = {}
		bitLen = JS.len(ascii) * 8
		m = ascii
		do
			local c = 2
			local _t1 = false
			while true do
				if _t1 then
					c += 1
				end
				_t1 = true
				if not ((pc or NaN) < 64) then break end
				if not JS.t(JS.at(isC, c)) then
					do
						local i = 0
						local _t2 = false
						while true do
							if _t2 then
								i = JS.add(i, c)
							end
							_t2 = true
							if not ((i or NaN) < 313) then break end
							JS.put(isC, i, c)
						end
					end
					JS.put(hash, pc, JS.bor(mp(c, 0.5) * maxW, 0))
					JS.put(k, (function()
						local v = pc
						pc += 1
						return v
					end)(), JS.bor(mp(c, 1 / 3) * maxW, 0))
				end
			end
		end
		m ..= ""
		while JS.t(math.fmod(JS.len(m), 64) - 56) do
			m ..= "\0"
		end
		for i = 0, JS.len(m) - 1 do
			local j = JS.m.charCodeAt(m, i)
			JS.put(words, JS.shr(i, 2), JS.bor(JS.at(words, JS.shr(i, 2)), JS.shl(j, math.fmod(3 - i, 4) * 8)))
		end
		JS.put(words, JS.len(words), JS.bor(bitLen / maxW, 0))
		JS.put(words, JS.len(words), bitLen)
		do
			local j = 0
			while true do
				if not ((j or NaN) < (JS.len(words) or NaN)) then break end
				local w = JS.m.slice(words, j, (function()
					j += 16
					return j
				end)())
				local old = hash
				hash = JS.m.slice(hash, 0, 8)
				for i = 0, 63 do
					local w15 = JS.at(w, i - 15)
					local w2 = JS.at(w, i - 2)
					local a = JS.at(hash, 0)
					local e = JS.at(hash, 4)
					local t1 = JS.add(JS.add(JS.add(JS.add(JS.at(hash, 7), JS.bxor(JS.bxor(rr(e, 6), rr(e, 11)), rr(e, 25))), JS.bxor(JS.band(e, JS.at(hash, 5)), JS.band(JS.bnot(e), JS.at(hash, 6)))), JS.at(k, i)), (function()
						JS.put(w, i, (if i < 16 then JS.at(w, i) else JS.bor(JS.add(JS.add(JS.add(JS.at(w, i - 16), JS.bxor(JS.bxor(rr(w15, 7), rr(w15, 18)), JS.ushr(w15, 3))), JS.at(w, i - 7)), JS.bxor(JS.bxor(rr(w2, 17), rr(w2, 19)), JS.ushr(w2, 10))), 0)))
						return JS.at(w, i)
					end)())
					local t2 = JS.bxor(JS.bxor(rr(a, 2), rr(a, 13)), rr(a, 22)) + JS.bxor(JS.bxor(JS.band(a, JS.at(hash, 1)), JS.band(a, JS.at(hash, 2))), JS.band(JS.at(hash, 1), JS.at(hash, 2)))
					hash = JS.m.concat(JS.arr({ [0] = JS.bor(JS.add(t1, t2), 0) }, 1), hash)
					JS.put(hash, 4, JS.bor(JS.add(JS.at(hash, 4), t1), 0))
				end
				for i = 0, 7 do
					JS.put(hash, i, JS.bor(JS.add(JS.at(hash, i), JS.at(old, i)), 0))
				end
			end
		end
		for i = 0, 7 do
			do
				local j = 3
				local _t4 = false
				while true do
					if _t4 then
						j -= 1
					end
					_t4 = true
					if not JS.t(JS.add(j, 1)) then break end
					local b = JS.band(JS.shr(JS.at(hash, i), j * 8), 255)
					res = JS.add(res, JS.add((if b < 16 then 0 else ""), JS.m.toString(b, 16)))
				end
			end
		end
		return res
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.ACC = (function()
			local ok4, done4, val4 = pcall(function()
				return true, JS.or_(JS.localStorage.getItem("fcfifa-user"), "")
			end)
			if not ok4 then
				local e = { message = done4 }
				return ""
			end
			if ok4 and done4 then return val4 end
		end)()
		Game.ADMIN_USER = "29.609715"
		Game.ADMIN_HASH = "aa588241fbcdf0ac8a7cb731023a0e059dbccca3162857b053205fe62811ac73"
		Game.isAdmin = function() return Game.ACC == Game.ADMIN_USER end
	end
end
