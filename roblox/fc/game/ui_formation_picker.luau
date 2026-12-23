-- Made from src/ui/formation-picker.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local buildFormSeg, syncOffSeg
	-- ----- Formation picker -----
	buildFormSeg = function(si)
		local el = Game.S_("#formSeg" .. JS.s(si))
		el.innerHTML = Game.FORMATIONS:map(function(F, i)
			return "<button type=\"button\" data-i=\"" .. JS.s(i) .. "\" aria-pressed=\"" .. JS.s(i == JS.at(Game.formIdx, si)) .. "\">" .. JS.s(F.name) .. "</button>"
		end):join("")
		el.querySelectorAll("button"):forEach(function(b)
			return b.addEventListener("click", function()
				JS.put(Game.formIdx, si, JS.num(b.dataset.i))
				Game.applyFormation(si)
				Game.setMatchup()
				if Game.state.mode == "menu" then
					Game.placeFormation()
				end
			end)
		end)
	end
	
	Game.drawFormPrev = function()
		local cv, g, w, h, pad, X, Z, solo
		cv = Game.S_("#formPrev")
		if not JS.t(cv) then
			return
		end
		for _, si in JS.each(JS.arr({ [0] = 0, 1 }, 2)) do
			JS.document.querySelectorAll("#formSeg" .. JS.s(si) .. " button"):forEach(function(b)
				return b.setAttribute("aria-pressed", JS.String(JS.num(b.dataset.i) == JS.at(Game.formIdx, si)))
			end)
		end
		g = cv.getContext("2d")
		w = cv.width
		h = cv.height
		pad = 12
		X = function(x) return pad + JS.add(x, Game.FL) / (2 * Game.FL) * (w - 2 * pad) end
		Z = function(z) return pad + JS.add(z, Game.FW) / (2 * Game.FW) * (h - 2 * pad) end
		g.clearRect(0, 0, w, h)
		g.fillStyle = "#1f5a29"
		g.fillRect(0, 0, w, h)
		g.strokeStyle = "rgba(255,255,255,.4)"
		g.lineWidth = 2
		g.strokeRect(X(-Game.FL), Z(-Game.FW), X(Game.FL) - X(-Game.FL), Z(Game.FW) - Z(-Game.FW))
		g.beginPath()
		g.moveTo(X(0), Z(-Game.FW))
		g.lineTo(X(0), Z(Game.FW))
		g.stroke()
		g.beginPath()
		g.arc(X(0), Z(0), X(7) - X(0), 0, 7)
		g.stroke()
		g.strokeRect(X(-Game.FL), Z(-15), X(-Game.FL + 13) - X(-Game.FL), Z(15) - Z(-15))
		g.strokeRect(X(Game.FL - 13), Z(-15), X(Game.FL) - X(Game.FL - 13), Z(15) - Z(-15))
		solo = Game.homeMode == "pvp"
		g.font = "700 14px \"Saira Condensed\",\"Arial Narrow\",sans-serif"
		g.textAlign = "center"
		g.textBaseline = "middle"
		local _ = (JS.arr({ [0] = 0, 1 }, 2)):forEach(function(ti)
			if ti == 1 and solo then
				return
			end
			local T = JS.at(Game.teams, ti)
			local k = T.kitDef
			local dir = (if JS.t(ti) then -1 else 1)
			if not JS.t(k) then
				return
			end
			for _, f in JS.each(JS.at(Game.FORMATIONS, JS.at(Game.formIdx, ti)).slots) do
				local x = X(JS.add(f.a, JS.at(Game.MENT_PUSH, JS.at(Game.ment, ti)) * Game.mentWeight(ti, f.role, f.z) * 0.8) * dir)
				local y = Z(Game.slotZ(f, dir))
				local gk = f.role == "GK"
				g.fillStyle = Game.hexCss((if gk then T.gk else k.body))
				g.beginPath()
				g.arc(x, y, 12, 0, 7)
				g:fill()
				g.lineWidth = 2
				g.strokeStyle = "rgba(7,11,20,.75)"
				g.stroke()
				g.fillStyle = (if gk then "#14161c" else k.num)
				g.fillText(JS.String(Game.slotNum(T, JS.at(Game.FORMATIONS, JS.at(Game.formIdx, ti)), f)), x, JS.add(y, 1))
			end
			g.fillStyle = "rgba(238,243,234,.85)"
			g.font = "700 15px \"Saira Condensed\",\"Arial Narrow\",sans-serif"
			g.fillText(JS.s(T.abbr) .. " · " .. JS.s(JS.at(Game.FORMATIONS, JS.at(Game.formIdx, ti)).name), (if JS.t(ti) then X(Game.FL / 2) else X(-Game.FL / 2)), JS.add(Z(-Game.FW), 12))
			g.font = "700 14px \"Saira Condensed\",\"Arial Narrow\",sans-serif"
		end)
	end
	
	syncOffSeg = function()
		JS.document.querySelectorAll("#offSeg button"):forEach(function(b) return b.setAttribute("aria-pressed", JS.String((b.dataset.v == "on") == Game.offsideOn)) end)
	end
	
	-- runs once, after every module has its functions
	return function()
		JS.document.querySelectorAll(".side"):forEach(function(el)
			local si = JS.num(el.dataset.side)
			el.querySelectorAll(".arw"):forEach(function(b)
				return b.addEventListener("click", function()
					local i = JS.at(Game.pickIdx, si)
					repeat
						i = math.fmod(JS.add(JS.add(i, JS.num(b.dataset.d)), Game.CLUB_N), Game.CLUB_N)
					until not (i == JS.at(Game.pickIdx, 1 - si))
					JS.put(Game.pickIdx, si, i)
					Game.setMatchup()
				end)
			end)
		end)
		buildFormSeg(0)
		buildFormSeg(1)
		Game.buildStadSeg()
		JS.document.querySelectorAll("#offSeg button"):forEach(function(b)
			return b.addEventListener("click", function()
				Game.setOffsideOn(b.dataset.v == "on")
				local ok0, done0, val0 = pcall(function()
					JS.localStorage.setItem("fcfifa-offside", (if JS.t(Game.offsideOn) then "on" else "off"))
				end)
				syncOffSeg()
			end)
		end)
		syncOffSeg()
	end
end
