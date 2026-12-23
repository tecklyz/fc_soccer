-- Made from src/ui/menu.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local buildMentSeg
	buildMentSeg = function(id, si)
		local el = Game.S_(id)
		el.innerHTML = Game.MENT_SHORT:map(function(t, i)
			return "<button type=\"button\" data-i=\"" .. JS.s(i) .. "\" title=\"" .. JS.s(JS.at(Game.MENTS, i)) .. "\" aria-label=\"" .. JS.s(JS.at(Game.MENTS, i)) .. "\" aria-pressed=\"" .. JS.s(i == JS.at(Game.ment, si)) .. "\">" .. JS.s(t) .. "</button>"
		end):join("")
		el.querySelectorAll("button"):forEach(function(b)
			return b.addEventListener("click", function()
				JS.put(Game.ment, si, JS.num(b.dataset.i))
				Game.syncMent()
				local ok0, done0, val0 = pcall(function()
					if not JS.t(Game.net.on) then
						JS.localStorage.setItem("fcfifa-ment", JS.JSON.stringify(Game.ment))
					end
				end)
				Game.drawFormPrev()
			end)
		end)
	end
	
	Game.syncMent = function()
		for _, _t2 in JS.each(JS.arr({ [0] = JS.arr({ [0] = "#mentSeg0", 0 }, 2), JS.arr({ [0] = "#mentSeg1", 1 }, 2), JS.arr({ [0] = "#mentSegP", Game.net.me }, 2) }, 3)) do
			local id = _t2[0]
			local si = _t2[1]
			JS.document.querySelectorAll(JS.s(id) .. " button"):forEach(function(b)
				return b.setAttribute("aria-pressed", JS.String(JS.num(b.dataset.i) == JS.at(Game.ment, si)))
			end)
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		buildMentSeg("#mentSeg0", 0)
		buildMentSeg("#mentSeg1", 1)
		buildMentSeg("#mentSegP", 0)
		Game.setMatchup()
		if JS.t(JS.document.fonts) and JS.t(JS.document.fonts.ready) then
			JS.document.fonts.ready["then"](function()
				for _, k in JS.each(JS.Object.keys(Game.numTexCache)) do
					Game.numTexCache[JS.key(k)] = nil
				end
				Game.setMatchup()
			end).catch(function() end)
		end
		Game.S_("#startBtn").onclick = function()
			if Game.homeMode == "pvp" then
				Game.findMatch()
			else
				Game.fpSet(Game.homeMode == "fp")
				Game.startMatch(Game.homeMode == "pens")
			end
		end
		Game.S_("#againBtn").onclick = function()
			if JS.t(Game.h2hPlaying) then
				Game.h2hFinish(false)
				return
			end
			if JS.t(Game.lgPlaying) then
				Game.lgFinish(false)
				return
			end
			if JS.t(Game.wcPlaying) then
				Game.wcFinish(false)
				return
			end
			if JS.t(Game.uclPlaying) then
				Game.uclFinish(false)
				return
			end
			if JS.t(Game.net.on) then
				Game.netAbort("")
				Game.setHomeView("pvp")
			else
				Game.startMatch(not not JS.t(Game.state.pensOnly))
			end
		end
		Game.S_("#menuBtn").onclick = function()
			if JS.t(Game.h2hPlaying) then
				Game.h2hFinish(true)
				return
			end
			if JS.t(Game.lgPlaying) then
				Game.lgFinish(true)
				return
			end
			if JS.t(Game.wcPlaying) then
				Game.wcFinish(true)
				return
			end
			if JS.t(Game.uclPlaying) then
				Game.uclFinish(true)
				return
			end
			if JS.t(Game.net.on) then
				Game.netAbort("")
			else
				Game.toMenu()
				Game.setHomeView((if JS.t(Game.state.pensOnly) then "pens" else (if JS.t(Game.fp.last) then "fp" else "ai")))
			end
		end
		Game.addEventListener("keydown", function(e)
			if JS.t(Game.S_("#subOv").hidden) then
				return
			end
			if e.code == "Escape" or e.code == "KeyB" then
				e.preventDefault()
				e.stopImmediatePropagation()
				Game.closeSubs()
			end
		end, true)
		Game.S_("#subBtn").onclick = function(e)
			e.currentTarget.blur()
			Game.openSubs()
		end
		Game.S_("#varBtn").onclick = function(e)
			e.currentTarget.blur()
			Game.challenge(Game.chalTeam())
		end
		Game.S_("#resumeBtn").onclick = function() return Game.pause(false) end
		Game.S_("#quitBtn").onclick = function()
			if JS.t(Game.h2hPlaying) then
				Game.h2hQuit()
			end
			if JS.t(Game.lgPlaying) then
				Game.lgCancel()
			end
			if JS.t(Game.wcPlaying) then
				Game.wcCancel()
			end
			if JS.t(Game.uclPlaying) then
				Game.uclCancel()
			end
			Game.toHome("")
		end
		Game.S_("#pauseBtn").onclick = function() return Game.pause(Game.state.mode == "play") end
		Game.S_("#muteBtn").onclick = function()
			Game.sfx.init()
			Game.sfx.setMuted(not JS.t(Game.sfx.muted))
			Game.S_("#muteBtn").textContent = (if JS.t(Game.sfx.muted) then "Sound off" else "Sound on")
		end
		JS.document.addEventListener("visibilitychange", function()
			if JS.t(JS.document.hidden) then
				Game.pause(true)
			end
		end)
	end
end
