-- Made from src/match/state.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local BANNER_COL
	-- ----- State -----
	-- Online play: one browser hosts the match; the other sends its controls and mirrors the host's state.
	Game.setCtrl = function(p)
		if JS.t(p) and JS.t(Game.fpKeep(p)) then
			return
		end
		if JS.t(p) and JS.t(Game.human[JS.key(p.team)]) and (p.role ~= "GK" or JS.t(p.feet) and Game.ball.owner == p) and not JS.t(p.off) then
			JS.put(Game.ctrls, p.team, p)
			if p.team == Game.net.me then
				Game.ctrl = p
				Game.S_("#ctrlNum").textContent = Game.tagOf(p)
			end
		end
	end
	
	Game.nearestTo = function(ti, pt, exGK, exP)
		local b = nil
		local bd = 1000000000
		for _, p in JS.each(Game.teams[JS.key(ti)].players) do
			if JS.t(p.off) then
				continue
			end
			if JS.t(exGK) and p.role == "GK" then
				continue
			end
			if p == exP then
				continue
			end
			local d = (p.pos.x - pt.x) ^ 2 + (p.pos.z - pt.z) ^ 2
			if d < (bd or NaN) then
				bd = d
				b = p
			end
		end
		return b
	end
	
	Game.nearestOpp = function(p) return Game.nearestTo(1 - p.team, p.pos, false) end
	
	Game.banner = function(big, small, col, dur)
		if dur == nil then dur = 1.6 end
		local b = Game.S_("#banner")
		b.textContent = ""
		if col == "y" or col == "r" then
			local c = JS.document.createElement("i")
			c.className = "cardIco"
			c.style.background = (if col == "y" then "#ffd400" else "#e5322d")
			b.append(c)
		end
		if JS.t(big) then
			b.append(JS.document.createTextNode(big))
		end
		if JS.t(small) then
			local e = JS.document.createElement("small")
			e.textContent = small
			if not JS.t(big) then
				e.style.margin = "0"
			end
			b.append(e)
		end
		if JS.m.test(JS.regex("^(Off the (bar|post)|Saved|Wide|Over the bar|Missed)", ""), JS.or_(big, "")) then
			Game.sfx.ooh()
		end
		if col == "y" or col == "r" then
			Game.refShowCard(col)
		end
		b.style.color = JS.or_(BANNER_COL[JS.key(col)], "var(--chalk)")
		b.classList:add("on")
		Game.state.bannerT = dur
		if JS.t(Game.net.on) and JS.t(Game.net.host) then
			Game.net.bn = {
				n = (function()
					Game.net.bnN += 1
					return Game.net.bnN
				end)(),
				b = JS.or_(big, ""),
				s = JS.or_(small, ""),
				c = JS.or_(col, ""),
				d = dur,
			}
		end
	end
	
	-- setters: other modules can read these variables but only this module can assign them
	Game.assignCtrl = function(v)
		Game.ctrl = v
		return Game.ctrl
	end
	
	Game.setD = function(v)
		Game.D = v
		return Game.D
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.state = JS.ordered({
			mode = "menu",
			diff = "normal",
			matchLen = 240,
			score = JS.arr({ [0] = 0, 0 }, 2),
			clock = 0,
			freeze = 0,
			goalTimer = 0,
			lastTouch = 0,
			lastKicker = nil,
			switchCD = 0,
			charge = -1,
			shots = JS.arr({ [0] = 0, 0 }, 2),
			poss = JS.arr({ [0] = 0, 0 }, 2),
			bannerT = 0,
			kickoffNext = 1,
			time = 0,
		}, { "mode", "diff", "matchLen", "score", "clock", "freeze", "goalTimer", "lastTouch", "lastKicker", "switchCD", "charge", "shots", "poss", "bannerT", "kickoffNext", "time" })
		Game.net = JS.ordered({
			on = false,
			host = false,
			me = 0,
			room = nil,
			game = nil,
			partner = nil,
			searching = false,
			proposed = nil,
			searchT = 0,
			evSeq = 0,
			evs = JS.arr({}, 0),
			remoteSeq = 0,
			remoteIn = JS.ordered({ x = 0, z = 0, sp = false }, { "x", "z", "sp" }),
			hb = 0,
			lastHb = -1,
			lastRecv = 0,
			sendT = 0,
			frame = 0,
			kc = 0,
			wc = 0,
			wn = 1,
			rc = 0,
			bn = nil,
			bnN = 0,
			seen = nil,
			lastSt = nil,
			savedPick = nil,
		}, { "on", "host", "me", "room", "game", "partner", "searching", "proposed", "searchT", "evSeq", "evs", "remoteSeq", "remoteIn", "hb", "lastHb", "lastRecv", "sendT", "frame", "kc", "wc", "wn", "rc", "bn", "bnN", "seen", "lastSt", "savedPick" })
		Game.human = JS.arr({ [0] = true, false }, 2)
		Game.ctrls = JS.arr({ [0] = Game.striker(Game.teams[0]), (Game.striker(Game.teams[1])) }, 2)
		Game.ctrl = Game.ctrls[0]
		Game.D = Game.DIFF.normal
		Game.ranks = JS.arr({ [0] = JS.arr({}, 0), JS.arr({}, 0) }, 2)
		Game.swCD = JS.arr({ [0] = 0, 0 }, 2)
		Game.isCtrl = function(p)
			return (if JS.t(Game.human[JS.key(p.team)]) then Game.ctrls[JS.key(p.team)] == p else Game.human[JS.key(p.team)])
		end
		Game.gkInBox = function(p) return math.abs(p.pos.x + p.T.dir * Game.FL) < 13 and math.abs(p.pos.z) < 15 end
		Game.inHands = function(o) return not not JS.t(o) and o.role == "GK" and not JS.t(o.feet) end
		BANNER_COL = JS.ordered({ h = "var(--home)", a = "var(--away)", l = "var(--lamp)", y = "#ffd400", r = "#ff4a3d" }, { "h", "a", "l", "y", "r" })
	end
end
