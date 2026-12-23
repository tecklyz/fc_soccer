-- Made from src/ui/controls-hud.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local KB, HUD_SETS, keysKey, padSide, padGK, padTick, JK
	-- ----- On-screen controls reminder -----
	-- On-screen stick and buttons: shown in open play, swapped between attack and defence by who has the ball
	padTick = function()
		local ko = Game.state.mode == "play" and not not JS.t(Game.koMine(Game.net.me))
		if Game.S_("#koMsg").hidden == ko then
			Game.S_("#koMsg").hidden = not ko
		end
		Game.S_("#pads").classList.toggle("ko", ko)
		local gh = Game.state.mode == "play" and not not JS.t(Game.gkHolding(Game.net.me))
		-- while your keeper holds the ball the stick steps aside so you can draw the kick anywhere
		if Game.S_("#touch").classList.contains("drawing") ~= gh then
			Game.S_("#touch").classList.toggle("drawing", gh)
			if gh and Game.joyId ~= nil then
				Game.setJoyId(nil)
				Game.joy.y = 0
				Game.joy.x = Game.joy.y
				Game.knob.style.transform = ""
				Game.knobKey = ""
			end
		end
		if Game.S_("#gkMsg").hidden == gh then
			Game.S_("#gkMsg").hidden = not gh
		end
		if gh ~= padGK then
			local setT
			padGK = gh
			setT = function(sel, t)
				local b = JS.document.querySelector(JS.s(sel) .. " b")
				if JS.t(b) then
					b.textContent = t
				end
			end
			setT("#pads .pb.att[data-act=pass]", (if gh then "Throw" else "Pass"))
			setT("#pads .pb.att[data-act=lob]", (if gh then "Dropkick" else "Lob"))
			setT("#pads .pb.att[data-act=shoot]", (if gh then "Kick" else "Shoot"))
			Game.S_("#pads").classList.toggle("gk", gh)
		end
		local want = Game.state.mode == "play" and not ((Game.state.goalTimer or NaN) > 0) and JS.or_(Game.touchOn, Game.keysOn)
		local el = Game.S_("#touch")
		if el.hidden == want then
			el.hidden = not JS.t(want)
		end
		if not JS.t(want) then
			return
		end
		local o = Game.ball.owner
		if JS.t(o) then
			local side = (if o.team == Game.net.me then "att" else "def")
			if side ~= padSide then
				padSide = side
				Game.S_("#pads").dataset.side = side
				Game.S_("#padTag").textContent = (if side == "att" then "Attack" else "Defend")
			end
		end
		if Game.joyId == nil then
			local sx = (if JS.t(Game.keys.KeyD) or JS.t(Game.keys.ArrowRight) then 1 else 0) - (if JS.t(Game.keys.KeyA) or JS.t(Game.keys.ArrowLeft) then 1 else 0)
			local sy = (if JS.t(Game.keys.KeyS) or JS.t(Game.keys.ArrowDown) then 1 else 0) - (if JS.t(Game.keys.KeyW) or JS.t(Game.keys.ArrowUp) then 1 else 0)
			local m = JS.or_(JS.hypot(sx, sy), 1)
			local k = JS.s(sx) .. "," .. JS.s(sy)
			if k ~= Game.knobKey then
				Game.knobKey = k
				Game.knob.style.transform = (if JS.t(sx) or JS.t(sy) then "translate(" .. JS.s(sx / m * 36) .. "px," .. JS.s(sy / m * 36) .. "px)" else "")
			end
		end
	end
	
	Game.padLight = function(code, on)
		if not JS.m.test(JS.regex("^[A-Za-z]+$", ""), code) then
			return
		end
		JS.document.querySelectorAll("#pads .pb[data-k~=\"" .. JS.s(code) .. "\"]"):forEach(function(b) return b.classList.toggle("held", on) end)
		local j = JS.at(JK, code)
		if JS.t(j) then
			JS.document.querySelector("#joy .jk." .. JS.s(j)).classList.toggle("on", on)
		end
	end
	
	Game.keysHudTick = function()
		local set = nil
		local m = Game.state.mode
		if m == "play" then
			set = nil
		elseif m == "so" and JS.t(Game.state.so) then
			set = (if Game.state.so.tm == Game.net.me then "shoot" else "dive")
		elseif m == "sp" and JS.t(Game.state.sp) then
			set = (if Game.state.sp.tm == Game.net.me then "sp" else nil)
		elseif m == "fk" and JS.t(Game.state.fk) then
			set = (if Game.state.fk.tm == Game.net.me then "shoot" else (if JS.t(Game.state.fk.pen) then "dive" else nil))
		end
		if not JS.t(Game.keysOn) or JS.t(Game.touchOn) then
			set = nil
		end
		padTick()
		if set == keysKey then
			return
		end
		keysKey = set
		local el = Game.S_("#keysHud")
		el.hidden = not JS.t(set)
		if not JS.t(set) then
			return
		end
		el.innerHTML = JS.at(HUD_SETS, set):map(function(_t1)
			local k = _t1[0]
			local d = _t1[1]
			return "<span>" .. JS.s(k) .. "</span><span>" .. JS.s(d) .. "</span>"
		end):join("")
	end
	
	Game.buildStadSeg = function()
		local el = Game.S_("#stadSeg")
		el.innerHTML = Game.STADIUMS:map(function(s)
			return "<button type=\"button\" data-id=\"" .. JS.s(s.id) .. "\" title=\"" .. JS.s(s.desc) .. "\" aria-pressed=\"" .. JS.s(s.id == Game.stadium) .. "\">" .. JS.s(s.name) .. "</button>"
		end):join("")
		el.querySelectorAll("button"):forEach(function(b)
			return b.addEventListener("click", function()
				Game.applyStadium(b.dataset.id)
				local ok1, done1, val1 = pcall(function()
					JS.localStorage.setItem("fcfifa-stadium", b.dataset.id)
				end)
			end)
		end)
	end
	
	Game.updateBoard = function()
		local t = JS.s(JS.at(Game.state.score, 0)) .. " – " .. JS.s(JS.at(Game.state.score, 1))
		Game.S_("#score").textContent = t
		Game.S_("#pauseScore").textContent = t
		local ok2, done2, val2 = pcall(function()
			local g = (if JS.t(Game.uclPlaying) then Game.uclPlaying.agg else Game.uclPlaying)
			Game.S_("#aggTag").hidden = not JS.t(g) or Game.state.mode == "menu"
			if JS.t(g) then
				Game.S_("#aggTag").textContent = "Aggregate " .. JS.s(JS.at(Game.teams, 0).abbr) .. " " .. JS.s(JS.add(JS.at(Game.state.score, 0), g.me)) .. " – " .. JS.s(JS.add(JS.at(Game.state.score, 1), g.opp)) .. " " .. JS.s(JS.at(Game.teams, 1).abbr)
			end
		end)
		for _, ti in JS.each(JS.arr({ [0] = 0, 1 }, 2)) do
			Game.S_("#rc" .. JS.s(ti)).innerHTML = JS.m.repeat_("<i></i>", JS.len(JS.at(Game.teams, ti).players:filter(function(p) return p.off end)))
		end
	end
	
	-- setters: other modules can read these variables but only this module can assign them
	Game.setKeysOn = function(v)
		Game.keysOn = v
		return Game.keysOn
	end
	
	Game.setKnobKey = function(v)
		Game.knobKey = v
		return Game.knobKey
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.keysOn = true
		local ok3, done3, val3 = pcall(function()
			Game.keysOn = JS.localStorage.getItem("fcfifa-keys") ~= "off"
		end)
		KB = function(...)
			local k = JS.pack(...)
			return k:map(function(x) return "<kbd>" .. JS.s(x) .. "</kbd>" end):join(" ")
		end
		HUD_SETS = JS.ordered({
			play = JS.arr({ [0] = JS.arr({ [0] = KB("W", "A", "S", "D"), "Move" }, 2), JS.arr({ [0] = KB("Shift"), "Sprint" }, 2), JS.arr({ [0] = JS.s(KB("J")) .. " / " .. JS.s(KB("Space")), "Pass · tackle" }, 2), JS.arr({ [0] = JS.s(KB("K")) .. " hold", "Shoot" }, 2), JS.arr({ [0] = KB("Z"), "Slide tackle" }, 2), JS.arr({ [0] = KB("Q"), "Stepover" }, 2), JS.arr({ [0] = KB("L"), "Switch player" }, 2), JS.arr({ [0] = KB("P"), "Pause" }, 2), JS.arr({ [0] = KB("H"), "Hide controls" }, 2) }, 9),
			shoot = JS.arr({ [0] = JS.arr({ [0] = "Drag from ball", "Aim the shot" }, 2), JS.arr({ [0] = "Drag faster", "Hit it harder" }, 2), JS.arr({ [0] = KB("H"), "Hide controls" }, 2) }, 3),
			sp = JS.arr({ [0] = JS.arr({ [0] = "Tap a teammate", "Pass to him" }, 2), JS.arr({ [0] = "Drag a line", "Bend the pass" }, 2), JS.arr({ [0] = KB("J"), "Short pass" }, 2), JS.arr({ [0] = KB("E"), "Long ball" }, 2) }, 4),
			dive = JS.arr({ [0] = JS.arr({ [0] = KB("A"), "Dive left" }, 2), JS.arr({ [0] = KB("S"), "Stay in the middle" }, 2), JS.arr({ [0] = KB("D"), "Dive right" }, 2), JS.arr({ [0] = KB("H"), "Hide controls" }, 2) }, 4),
		}, { "play", "shoot", "sp", "dive" })
		keysKey = ""
		padSide = "att"
		Game.knobKey = ""
		padGK = false
		JK = JS.ordered({
			KeyW = "w",
			ArrowUp = "w",
			KeyA = "a",
			ArrowLeft = "a",
			KeyS = "s",
			ArrowDown = "s",
			KeyD = "d",
			ArrowRight = "d",
		}, { "KeyW", "ArrowUp", "KeyA", "ArrowLeft", "KeyS", "ArrowDown", "KeyD", "ArrowRight" })
	end
end
