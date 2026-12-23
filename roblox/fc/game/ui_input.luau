-- Made from src/ui/input.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local GAME_KEYS, typing, coarse, enableTouch, zone, joyEl, jx, jy, joyEnd
	-- ----- Input wiring -----
	enableTouch = function()
		Game.touchOn = true
		JS.document.body.classList:add("touchUI")
		if Game.state.mode == "so" then
			return
		end
		Game.show("#touch", true)
		JS.document.querySelector(".keys").hidden = true
	end
	
	-- setters: other modules can read these variables but only this module can assign them
	Game.setJoyId = function(v)
		Game.joyId = v
		return Game.joyId
	end
	
	-- runs once, after every module has its functions
	return function()
		GAME_KEYS = JS.Set.new(JS.arr({ [0] = "KeyF", "KeyB", "Digit1", "Numpad1", "ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight", "Space", "KeyW", "KeyA", "KeyS", "KeyD", "KeyJ", "KeyK", "KeyL", "KeyQ", "KeyZ", "KeyE", "KeyR" }, 20))
		typing = function(e)
			return not not (JS.t(e.target) and JS.t(e.target.closest) and JS.t(e.target.closest("input:not([type=range]):not([type=checkbox]), textarea, select")))
		end
		Game.addEventListener("keydown", function(e)
			if JS.t(typing(e)) then
				return
			end
			if GAME_KEYS:has(e.code) and Game.state.mode == "play" then
				e.preventDefault()
			end
			JS.put(Game.keys, e.code, true)
			if JS.t(e["repeat"]) then
				return
			end
			Game.padLight(e.code, true)
			if Game.state.mode == "trophy" then
				if JS.t(Game.troph) and (Game.troph.t or NaN) > 1.5 then
					Game.endTrophy()
				end
				return
			end
			if e.code == "KeyC" and JS.m.includes(JS.arr({ [0] = "play", "replay", "sp", "fk" }, 4), Game.state.mode) and not (JS.t(Game.state.replay) and JS.t(Game.state.replay.review)) then
				Game.challenge(Game.chalTeam())
				return
			end
			if Game.state.mode == "replay" then
				if not JS.t(Game.guest()) or JS.t(Game.state.replay) and JS.t(Game.state.replay.review) then
					Game.endReplay()
				end
				return
			end
			if Game.state.mode == "sp" then
				if e.code == "KeyJ" or e.code == "Space" then
					e.preventDefault()
					Game.spKeyAct("near")
				elseif e.code == "KeyE" or e.code == "KeyK" then
					Game.spKeyAct("far")
				end
				return
			end
			if e.code == "KeyP" or e.code == "Escape" then
				Game.pause(Game.state.mode == "play")
				return
			end
			if e.code == "KeyH" then
				Game.setKeysOn(not JS.t(Game.keysOn))
				local ok0, done0, val0 = pcall(function()
					JS.localStorage.setItem("fcfifa-keys", (if JS.t(Game.keysOn) then "on" else "off"))
				end)
				return
			end
			if Game.state.mode == "half" and not JS.t(Game.net.on) and JS.t(Game.S_("#subOv").hidden) and (e.code == "Enter" or e.code == "Space") then
				e.preventDefault()
				Game.secondHalf()
				return
			end
			if Game.state.mode == "so" or Game.state.mode == "fk" then
				if e.code == "KeyA" or e.code == "ArrowLeft" then
					Game.chooseDive(-1)
				elseif e.code == "KeyS" or e.code == "ArrowDown" or e.code == "KeyW" or e.code == "ArrowUp" then
					Game.chooseDive(0)
				elseif e.code == "KeyD" or e.code == "ArrowRight" then
					Game.chooseDive(1)
				end
				return
			end
			if Game.state.mode == "menu" and e.code == "Enter" and (Game.homeMode == "ai" or Game.homeMode == "pens" or Game.homeMode == "fp") and not JS.t(Game.net.searching) and JS.document.activeElement == JS.document.body then
				Game.fpSet(Game.homeMode == "fp")
				Game.startMatch(Game.homeMode == "pens")
				return
			end
			if e.code == "KeyJ" or e.code == "Space" then
				Game.actionPass()
			elseif e.code == "KeyK" then
				Game.startCharge()
			elseif e.code == "KeyQ" then
				Game.doStepover()
			elseif e.code == "KeyB" then
				Game.openSubs()
			elseif e.code == "Digit1" or e.code == "Numpad1" then
				Game.doTrick()
			elseif e.code == "KeyF" then
				Game.doDive()
			elseif e.code == "KeyR" then
				Game.gkRush()
			elseif e.code == "KeyE" then
				Game.actionLob()
			elseif e.code == "KeyZ" then
				Game.doSlide()
			elseif e.code == "KeyL" then
				Game.manualSwitch()
			end
		end)
		Game.addEventListener("keyup", function(e)
			JS.put(Game.keys, e.code, false)
			Game.padLight(e.code, false)
			if e.code == "KeyK" then
				Game.releaseCharge()
			end
		end)
		Game.addEventListener("blur", function()
			for _, k in JS.each(JS.Object.keys(Game.keys)) do
				JS.put(Game.keys, k, false)
				Game.padLight(k, false)
			end
		end)
		coarse = JS.matchMedia("(pointer:coarse)").matches
		Game.touchOn = false
		if JS.t(coarse) then
			enableTouch()
		end
		Game.addEventListener("touchstart", function()
			if JS.t(Game.S_("#touch").hidden) then
				enableTouch()
			end
		end, JS.ordered({ once = true, passive = true }, { "once", "passive" }))
		zone = Game.S_("#joyZone")
		joyEl = Game.S_("#joy")
		Game.knob = Game.S_("#knob")
		Game.joyId = nil
		jx = 0
		jy = 0
		zone.addEventListener("pointerdown", function(e)
			if JS.t(Game.S_("#touch").classList.contains("drawing")) then
				return
			end
			Game.joyId = e.pointerId
			zone.setPointerCapture(e.pointerId)
			local r = zone.getBoundingClientRect()
			jx = e.clientX
			jy = e.clientY
			joyEl.style.left = JS.s(e.clientX - r.left) .. "px"
			joyEl.style.top = JS.s(e.clientY - r.top) .. "px"
			Game.knob.style.transform = ""
		end)
		zone.addEventListener("pointermove", function(e)
			if e.pointerId ~= Game.joyId then
				return
			end
			local dx = e.clientX - jx
			local dy = e.clientY - jy
			local m = JS.hypot(dx, dy)
			local R = 50
			if m > R then
				dx *= R / m
				dy *= R / m
			end
			Game.knob.style.transform = "translate(" .. JS.s(dx) .. "px," .. JS.s(dy) .. "px)"
			Game.joy.x = dx / R
			Game.joy.y = -dy / R
		end)
		joyEnd = function(e)
			if e.pointerId ~= Game.joyId then
				return
			end
			Game.joyId = nil
			Game.joy.y = 0
			Game.joy.x = Game.joy.y
			Game.knob.style.transform = ""
			Game.setKnobKey("")
		end
		zone.addEventListener("pointerup", joyEnd)
		zone.addEventListener("pointercancel", joyEnd)
		for _, b in JS.each(JS.document.querySelectorAll("#pads .pb")) do
			local act, up
			act = b.dataset.act
			b.addEventListener("pointerdown", function(e)
				e.preventDefault()
				b.classList:add("held")
				b.setPointerCapture(e.pointerId)
				Game.sfx.init()
				if act == "pass" then
					Game.actionPass()
				elseif act == "shoot" then
					Game.startCharge()
				elseif act == "switch" then
					Game.manualSwitch()
				elseif act == "skill" then
					Game.doStepover()
				elseif act == "trick" then
					Game.doTrick()
				elseif act == "slide" then
					Game.doSlide()
				elseif act == "lob" then
					Game.actionLob()
				elseif act == "rush" then
					Game.gkRush()
				elseif act == "sprint" then
					Game.setTouchSprint(true)
				end
			end)
			up = function()
				b.classList.remove("held")
				if act == "shoot" then
					Game.releaseCharge()
				end
				if act == "sprint" then
					Game.setTouchSprint(false)
				end
			end
			b.addEventListener("pointerup", up)
			b.addEventListener("pointercancel", up)
		end
	end
end
