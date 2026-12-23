-- Made from src/teams/formations.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local mkF, ROLE_SWAP, TEC_NUMS
	-- Formations: a = distance along your attacking axis (own half is negative), z = across the pitch (negative = the team's right side)
	-- where that is on the pitch: the two teams face each other, so one team's right is the other team's left
	-- Mentality: 0 ultra defensive … 2 balanced … 4 ultra attacking. Moves the whole shape up or down the pitch and changes how hard the team presses.
	-- Man City: #4 plays the central midfield role (CDM/CAM); the player in that slot swaps numbers with him
	-- Shirt-number swaps so a chosen number plays a chosen role: 'cm' = the most central midfield slot, 'st' = the central striker slot
	-- Tecklyz: 7 up front, 10 right wing, 9 left wing, 6 at CAM, 4 and 8 holding, 5 and 3 centre-backs, 2 and 11 full-backs
	Game.slotNum = function(T, F, f)
		if JS.t(T) and T.abbr == "TEC" then
			return (if JS.t(JS.at(TEC_NUMS, f.num)) then JS.at(TEC_NUMS, f.num) else f.num)
		end
		local r = (if JS.t(T) then JS.at(ROLE_SWAP, T.abbr) else T)
		if JS.t(r) then
			local num = r[0]
			local kind = r[1]
			local tgt = JS.at(F.slots:filter(function(s) return s.role == (if kind == "cm" then "MID" else "FWD") end):sort(function(a, b)
				return JS.orf(math.abs(a.z) - math.abs(b.z), function() return (if kind == "cm" then a.a - b.a else b.a - a.a) end)
			end), 0)
			local own = F.slots:find(function(s) return s.num == num end)
			local already = (if JS.t(own) and JS.t(tgt) and own.role == tgt.role then math.abs(math.abs(own.z) - math.abs(tgt.z)) < 0.01 else (if JS.t(own) and JS.t(tgt) then own.role == tgt.role else (if JS.t(own) then tgt else own)))
			-- e.g. already one of a front two
			if JS.t(tgt) and tgt.num ~= num and not JS.t(already) then
				if f == tgt then
					return num
				end
				if f.num == num then
					return tgt.num
				end
			end
		end
		return f.num
	end
	
	-- runs once, after every module has its functions
	return function()
		mkF = function(name, lines)
			local slots = JS.arr({ [0] = { role = "GK", a = -Game.FL + 2, z = 0, num = 1 } }, 1)
			for _, _t1 in JS.each(lines) do
				local role = _t1[0]
				local a = _t1[1]
				local zs = _t1[2]
				local nums = _t1[3]
				zs:forEach(function(z, i)
					return slots:push({ role = role, a = (if JS.Array.isArray(a) then JS.at(a, i) else a), z = z, num = JS.at(nums, i) })
				end)
			end
			return { name = name, slots = slots }
		end
		Game.FORMATIONS = JS.arr({ [0] = mkF("4-4-2", JS.arr({ [0] = JS.arr({ [0] = "DEF", -36, JS.arr({ [0] = -21, -7, 7, 21 }, 4), JS.arr({ [0] = 2, 5, 4, 3 }, 4) }, 4), JS.arr({ [0] = "MID", JS.arr({ [0] = -19, -22, -22, -19 }, 4), JS.arr({ [0] = -22, -7, 7, 22 }, 4), JS.arr({ [0] = 7, 8, 6, 11 }, 4) }, 4), JS.arr({ [0] = "FWD", -6, JS.arr({ [0] = -6, 6 }, 2), JS.arr({ [0] = 9, 10 }, 2) }, 4) }, 3)), mkF("4-3-3", JS.arr({ [0] = JS.arr({ [0] = "DEF", -36, JS.arr({ [0] = -21, -7, 7, 21 }, 4), JS.arr({ [0] = 2, 5, 4, 3 }, 4) }, 4), JS.arr({ [0] = "MID", JS.arr({ [0] = -21, -25, -21 }, 3), JS.arr({ [0] = -12, 0, 12 }, 3), JS.arr({ [0] = 8, 6, 10 }, 3) }, 4), JS.arr({ [0] = "FWD", JS.arr({ [0] = -9, -6, -9 }, 3), JS.arr({ [0] = -20, 0, 20 }, 3), JS.arr({ [0] = 7, 9, 11 }, 3) }, 4) }, 3)), mkF("4-2-3-1", JS.arr({ [0] = JS.arr({ [0] = "DEF", -36, JS.arr({ [0] = -21, -7, 7, 21 }, 4), JS.arr({ [0] = 2, 5, 4, 3 }, 4) }, 4), JS.arr({ [0] = "MID", -27, JS.arr({ [0] = -8, 8 }, 2), JS.arr({ [0] = 6, 8 }, 2) }, 4), JS.arr({ [0] = "MID", JS.arr({ [0] = -15, -13, -15 }, 3), JS.arr({ [0] = -19, 0, 19 }, 3), JS.arr({ [0] = 7, 10, 11 }, 3) }, 4), JS.arr({ [0] = "FWD", -5, JS.arr({ [0] = 0 }, 1), JS.arr({ [0] = 9 }, 1) }, 4) }, 4)), mkF("3-5-2", JS.arr({ [0] = JS.arr({ [0] = "DEF", -36, JS.arr({ [0] = -13, 0, 13 }, 3), JS.arr({ [0] = 4, 5, 6 }, 3) }, 4), JS.arr({ [0] = "MID", JS.arr({ [0] = -18, -22, -26, -22, -18 }, 5), JS.arr({ [0] = -25, -11, 0, 11, 25 }, 5), JS.arr({ [0] = 2, 8, 7, 11, 3 }, 5) }, 4), JS.arr({ [0] = "FWD", -6, JS.arr({ [0] = -6, 6 }, 2), JS.arr({ [0] = 9, 10 }, 2) }, 4) }, 3)), mkF("5-3-2", JS.arr({ [0] = JS.arr({ [0] = "DEF", JS.arr({ [0] = -31, -37, -38, -37, -31 }, 5), JS.arr({ [0] = -25, -12, 0, 12, 25 }, 5), JS.arr({ [0] = 2, 5, 4, 6, 3 }, 5) }, 4), JS.arr({ [0] = "MID", -22, JS.arr({ [0] = -12, 0, 12 }, 3), JS.arr({ [0] = 7, 8, 11 }, 3) }, 4), JS.arr({ [0] = "FWD", -6, JS.arr({ [0] = -6, 6 }, 2), JS.arr({ [0] = 9, 10 }, 2) }, 4) }, 3)), (mkF("3-4-3", JS.arr({ [0] = JS.arr({ [0] = "DEF", -36, JS.arr({ [0] = -14, 0, 14 }, 3), JS.arr({ [0] = 4, 5, 6 }, 3) }, 4), JS.arr({ [0] = "MID", JS.arr({ [0] = -20, -23, -23, -20 }, 4), JS.arr({ [0] = -23, -7, 7, 23 }, 4), JS.arr({ [0] = 2, 8, 10, 3 }, 4) }, 4), JS.arr({ [0] = "FWD", JS.arr({ [0] = -9, -6, -9 }, 3), JS.arr({ [0] = -19, 0, 19 }, 3), JS.arr({ [0] = 7, 9, 11 }, 3) }, 4) }, 3))) }, 6)
		Game.slotZ = function(f, dir) return -f.z * dir end
		Game.formIdx = JS.arr({ [0] = 0, 1 }, 2)
		Game.MENTS = JS.arr({ [0] = "Ultra defensive", "Defensive", "Balanced", "Attacking", "Ultra attacking" }, 5)
		Game.MENT_SHORT = JS.arr({ [0] = "Ultra def", "Defensive", "Balanced", "Attacking", "Ultra att" }, 5)
		Game.MENT_PUSH = JS.arr({ [0] = -12, -6, 0, 6, 12 }, 5)
		Game.ment = JS.arr({ [0] = 2, 2 }, 2)
		local ok1, done1, val1 = pcall(function()
			local sv = JS.JSON.parse(JS.or_(JS.localStorage.getItem("fcfifa-ment"), "null"))
			if JS.Array.isArray(sv) and JS.len(sv) == 2 and sv:every(function(i) return JS.Number.isInteger(i) and (i or NaN) >= 0 and (i or NaN) < 5 end) then
				JS.put(Game.ment, 0, JS.at(sv, 0))
				JS.put(Game.ment, 1, JS.at(sv, 1))
			end
		end)
		Game.mentWeight = function(ti, role, z)
			return (if role == "GK" then 0 else (if role == "DEF" then (if (JS.at(Game.ment, ti) or NaN) >= 3 and math.abs(z) > 15 then 1 else 0.6) else 1))
		end
		local ok2, done2, val2 = pcall(function()
			local sv = JS.JSON.parse(JS.or_(JS.localStorage.getItem("f11-forms"), "null"))
			if JS.Array.isArray(sv) and JS.len(sv) == 2 and sv:every(function(i)
				return JS.Number.isInteger(i) and (i or NaN) >= 0 and (i or NaN) < (JS.len(Game.FORMATIONS) or NaN)
			end) then
				JS.put(Game.formIdx, 0, JS.at(sv, 0))
				JS.put(Game.formIdx, 1, JS.at(sv, 1))
			end
		end)
		ROLE_SWAP = JS.ordered({
			MCI = JS.arr({ [0] = 4, "cm" }, 2),
			SWE = JS.arr({ [0] = 10, "st" }, 2),
			POR = JS.arr({ [0] = 7, "st" }, 2),
			ARG = JS.arr({ [0] = 10, "st" }, 2),
			MUN = JS.arr({ [0] = 7, "st" }, 2),
			RMA = JS.arr({ [0] = 7, "st" }, 2),
			NAS = JS.arr({ [0] = 7, "st" }, 2),
			JUV = JS.arr({ [0] = 7, "st" }, 2),
			BAR = JS.arr({ [0] = 10, "st" }, 2),
			MIA = JS.arr({ [0] = 10, "st" }, 2),
		}, { "MCI", "SWE", "POR", "ARG", "MUN", "RMA", "NAS", "JUV", "BAR", "MIA" })
		TEC_NUMS = JS.ordered({ [1] = 1, [2] = 2, [3] = 11, [4] = 3, [5] = 5, [6] = 4, [7] = 10, [8] = 8, [9] = 7, [10] = 6, [11] = 9 }, { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 })
	end
end
