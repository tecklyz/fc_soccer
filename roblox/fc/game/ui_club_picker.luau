-- Made from src/ui/club-picker.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local seg, setC
	seg = function(id, keyName, parse)
		for _, b in JS.each(JS.document.querySelectorAll(JS.s(id) .. " button")) do
			b.addEventListener("click", function()
				for _, o in JS.each(JS.document.querySelectorAll(JS.s(id) .. " button")) do
					o.setAttribute("aria-pressed", o == b)
				end
				JS.put(Game.state, keyName, parse(b.dataset.v))
			end)
		end
	end
	
	-- ----- Club picker -----
	Game.drawShirt = function(cv, k, num)
		cv.num = num
		cv.kit = k
		if JS.t(cv.kit) then
			return
		end
		local g = cv.getContext("2d")
		g.setTransform(2, 0, 0, 2, 0, 0)
		g.clearRect(0, 0, 120, 110)
		local body = Game.Path2D.new("M40 8 L20 15 L3 38 L18 50 L28 40 L28 102 L92 102 L92 40 L102 50 L117 38 L100 15 L80 8 Q60 24 40 8 Z")
		g.save()
		g.clip(body)
		g.fillStyle = Game.hexCss(k.body)
		g.fillRect(0, 0, 120, 110)
		if k.stripe ~= nil then
			g.fillStyle = Game.hexCss(k.stripe)
			local w = 64 / 7
			do
				local i = 1
				local _t1 = false
				while true do
					if _t1 then
						i += 2
					end
					_t1 = true
					if not ((i or NaN) < 7) then break end
					g.fillRect(28 + i * w, 0, w, 110)
				end
			end
			for _, x in JS.each(JS.arr({ [0] = 3, 102 }, 2)) do
				g.fillRect(x, 0, 15, 110)
			end
		end
		if k.sleeve ~= nil then
			g.fillStyle = Game.hexCss(k.sleeve)
			g.beginPath()
			g.moveTo(20, 15)
			g.lineTo(3, 38)
			g.lineTo(18, 50)
			g.lineTo(31, 36)
			g.lineTo(31, 12)
			g:fill()
			g.beginPath()
			g.moveTo(100, 15)
			g.lineTo(117, 38)
			g.lineTo(102, 50)
			g.lineTo(89, 36)
			g.lineTo(89, 12)
			g:fill()
		end
		g.fillStyle = "rgba(0,0,0,.14)"
		g.fillRect(28, 92, 64, 10)
		g.restore()
		g.strokeStyle = Game.hexCss(k.trim)
		g.lineWidth = 4
		g.beginPath()
		g.moveTo(40, 8)
		g.quadraticCurveTo(60, 24, 80, 8)
		g.stroke()
		g.strokeStyle = "rgba(238,243,234,.35)"
		g.lineWidth = 1.2
		g.stroke(body)
		g.font = "800 40px \"Saira Condensed\",\"Arial Narrow\",Impact,sans-serif"
		g.textAlign = "center"
		g.textBaseline = "middle"
		if JS.t(k.numStroke) then
			g.lineWidth = 4
			g.lineJoin = "round"
			g.strokeStyle = k.numStroke
			g.strokeText(num, 60, 62)
		end
		g.fillStyle = k.num
		g.fillText(num, 60, 62)
	end
	
	setC = function(mat, hex)
		mat.color.setHex(hex).convertSRGBToLinear()
		mat.userData.lin = true
	end
	
	Game.setMatchup = function(save)
		if save == nil then save = true end
		local H = JS.at(Game.CLUBS, JS.at(Game.pickIdx, 0))
		local A = JS.at(Game.CLUBS, JS.at(Game.pickIdx, 1))
		local hk = H.home
		local useAway = (Game.clashScore(hk, A.home) or NaN) < 140 and (Game.clashScore(hk, A.away) or NaN) > (Game.clashScore(hk, A.home) or NaN)
		local ak = (if useAway then A.away else A.home)
		local gk0 = Game.pickGK(JS.arr({ [0] = hk, ak }, 2))
		local gk1 = Game.pickGK(JS.arr({ [0] = hk, ak }, 2), gk0)
		local _ = (JS.arr({ [0] = JS.arr({ [0] = H, hk, gk0 }, 3), JS.arr({ [0] = A, ak, gk1 }, 3) }, 2)):forEach(function(_t2, ti)
			local C = _t2[0]
			local k = _t2[1]
			local gk = _t2[2]
			local T = JS.at(Game.teams, ti)
			JS.Object.assign(T, { name = C.short, full = C.name, abbr = C.abbr, kitDef = k, gk = gk, css = Game.hexCss(k.body) })
			Game.fixNums(ti)
			Game.drawKit(ti, k)
			local M = JS.at(Game.KM, ti)
			setC(M.sleeve, (if k.sleeve ~= nil then k.sleeve else k.body))
			setC(M.trim, k.trim)
			setC(M.short, k.shorts)
			setC(M.sock, k.socks)
			setC(M.sole, k.trim)
			setC(JS.at(Game.GKM, ti).chest, gk)
			setC(JS.at(Game.GKM, ti).sock, gk)
			for _, p in JS.each(T.players) do
				p.numM.map = (if p.role == "GK" then Game.numberTex(Game.shirtN(p.num), "#14161c") else Game.numberTex(Game.shirtN(p.num), k.num, k.numStroke))
			end
			JS.document.documentElement.style.setProperty((if JS.t(ti) then "--away" else "--home"), T.css)
		end)
		Game.S_("#homeAb").textContent = H.abbr
		Game.S_("#awayAb").textContent = A.abbr
		Game.S_("#endHome").textContent = H.short
		Game.S_("#endAway").textContent = A.short
		Game.S_("#kitNote").textContent = (if useAway then JS.s(A.short) .. " wear their change kit to avoid a colour clash." else "")
		JS.document.querySelectorAll(".side"):forEach(function(el)
			local si = JS.num(el.dataset.side)
			local C = JS.at(Game.CLUBS, JS.at(Game.pickIdx, si))
			el.querySelector(".nm").textContent = C.name
			Game.drawShirt(el.querySelector(".shirt"), (if JS.t(si) then ak else hk), (if JS.t(si) then "10" else "9"))
			el.querySelector(".dots").innerHTML = JS.m.slice(Game.CLUBS, 0, Game.CLUB_N):map(function(_, i) return "<i class=\"" .. (if i == JS.at(Game.pickIdx, si) then "on" else "") .. "\"></i>" end):join("")
		end)
		if JS.t(save) and not JS.t(Game.net.on) then
			local ok2, done2, val2 = pcall(function()
				JS.localStorage.setItem("f5-clubs", JS.JSON.stringify(Game.pickIdx))
				JS.localStorage.setItem("f11-forms", JS.JSON.stringify(Game.formIdx))
			end)
		end
		Game.updateCaptains()
		Game.drawFormPrev()
	end
	
	-- runs once, after every module has its functions
	return function()
		seg("#diffSeg", "diff", function(v) return v end)
		seg("#lenSeg", "matchLen", JS.Number)
		seg("#fpSeg", "fpRole", function(v) return v end)
		Game.pickIdx = JS.arr({ [0] = 0, 1 }, 2)
		local ok3, done3, val3 = pcall(function()
			local sv = JS.JSON.parse(JS.or_(JS.localStorage.getItem("f5-clubs"), "null"))
			if JS.Array.isArray(sv) and sv:every(function(i) return JS.Number.isInteger(i) and (i or NaN) >= 0 and (i or NaN) < (Game.CLUB_N or NaN) end) and JS.at(sv, 0) ~= JS.at(sv, 1) then
				JS.put(Game.pickIdx, 0, JS.at(sv, 0))
				JS.put(Game.pickIdx, 1, JS.at(sv, 1))
			end
		end)
	end
end
