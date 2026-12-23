-- Made from src/match/offside.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local SLACK, LINESMAN
	-- ----- Offside -----
	-- Judged when a teammate plays the ball; called only if a player who was offside then gets involved (touches it or plays it).
	Game.showOffLines = function(a, b, t)
		if t == nil then t = 3.2 end
		Game.offVis.t = t
		Game.offVis.a = a
		Game.offVis.b = b
		Game.offVis.lines[0].position.x = a
		Game.offVis.lines[1].position.x = b
		for _, m in JS.each(Game.offVis.lines) do
			m.visible = true
		end
	end
	
	Game.offVisTick = function(dt)
		if (Game.offVis.t or NaN) > 0 then
			Game.offVis.t -= dt
			if (Game.offVis.t or NaN) <= 0 then
				for _, m in JS.each(Game.offVis.lines) do
					m.visible = false
				end
			end
		end
	end
	
	-- position (along team ti's attacking direction) of the second-last opponent
	Game.offLineA = function(ti)
		local dir = Game.teams[JS.key(ti)].dir
		local as = Game.teams[1 - ti].players:filter(function(o) return not JS.t(o.off) end):map(function(o) return o.pos.x * dir end):sort(function(a, b) return b - a end)
		return (if (JS.len(as) or NaN) > 1 then as[1] else 0)
	end
	
	-- The linesman is only human: in a very tight one (less than half a metre) he can get it wrong. VAR measures it exactly.
	-- level is onside
	Game.offsideSnap = function(p)
		local was = Game.state.passOff
		Game.state.passOff = nil
		Game.state.offs = Game.state.passOff
		if not JS.t(Game.offsideOn) or JS.t(Game.state.pensOnly) or Game.state.mode ~= "play" and Game.state.mode ~= "sp" or not JS.t(p) then
			return
		end
		local ti = p.team
		local dir = Game.teams[JS.key(ti)].dir
		local line = math.max(Game.offLineA(ti), Game.ball.pos.x * dir, 0)
		local set = JS.Map.new()
		local miss = JS.Map.new()
		local at = JS.Map.new()
		if JS.t(was) and was.ti == ti and was.at:has(p) then
			Game.state.lastOn = was.at:get(p)
		end
		for _, q in JS.each(Game.teams[JS.key(ti)].players) do
			if q == p or JS.t(q.off) or q.role == "GK" then
				continue
			end
			local by = q.pos.x * dir - line - SLACK
			local flag = by + Game.rand(-LINESMAN, LINESMAN) > 0
			local e = { p = q, x = q.pos.x, z = q.pos.z, line = line * dir, by = by, time = Game.state.time }
			at:set(q, e)
			if flag then
				set:set(q, e)
			elseif by > 0 then
				miss:set(q, e)
			end
		end
		Game.state.passOff = { ti = ti, at = at }
		if JS.t(set.size) or JS.t(miss.size) then
			Game.state.offs = { ti = ti, set = set, miss = miss, line = line * dir }
		end
	end
	
	Game.offsideHit = function(p)
		local o = Game.state.offs
		if not JS.t(o) or Game.state.mode ~= "play" or (Game.state.goalTimer or NaN) > 0 then
			return false
		end
		if o.miss:has(p) then
			Game.state.missOff = o.miss:get(p)
			o.miss:delete(p)
			return false
		end
		if not o.set:has(p) then
			return false
		end
		local at = o.set:get(p)
		Game.state.offs = nil
		Game.state.offN = (if JS.t(Game.state.offN) then Game.state.offN else JS.arr({ [0] = 0, 0 }, 2))
		Game.state.offN[JS.key(p.team)] += 1
		local L = {
			att = p.team,
			x = Game.clamp(at.x, -Game.FL + 1, Game.FL - 1),
			z = Game.clamp(at.z, -Game.FW + 1, Game.FW - 1),
			time = Game.state.time,
			by = at.by,
			line = o.line,
			px = at.x,
			done = false,
		}
		Game.state.lastOff = L
		Game.ball.owner = nil
		Game.ball.vel:set(0, 0, 0)
		Game.showOffLines(o.line, at.x)
		Game.restart(1 - p.team, L.x, L.z, "Free kick")
		Game.commEv("offside", { p = JS.m.indexOf(Game.all, p) })
		Game.banner("Offside", JS.s(Game.tagOf(p)) .. " · " .. JS.s(Game.teams[JS.key(p.team)].name) .. " · free kick to " .. JS.s(Game.teams[1 - p.team].name), "l", 2.4)
		return true
	end
	
	Game.offsideWatch = function()
		local o = Game.state.offs
		if not JS.t(o) then
			return
		end
		if Game.state.lastTouch ~= o.ti or (Game.state.goalTimer or NaN) > 0 then
			Game.state.offs = nil
			return
		end
		for _, q in JS.each(JS.cat(o.set:keys(), o.miss:keys())) do
			if JS.t(q.off) then
				continue
			end
			if (Game.ball.owner == q or Game.dxz(q.pos, Game.ball.pos) < 1.1 and (Game.ball.pos.y or NaN) < 2.2) and JS.t(Game.offsideHit(q)) then
				return
			end
		end
	end
	
	-- setters: other modules can read these variables but only this module can assign them
	Game.setOffsideOn = function(v)
		Game.offsideOn = v
		return Game.offsideOn
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.offsideOn = true
		local ok0, done0, val0 = pcall(function()
			Game.offsideOn = JS.localStorage.getItem("fcfifa-offside") ~= "off"
		end)
		Game.offVis = JS.ordered({ t = 0, a = 0, b = 0, lines = JS.arr({}, 0) }, { "t", "a", "b", "lines" })
		for _, c in JS.each(JS.arr({ [0] = 0x5fd3ff, 0xff4a3d }, 2)) do
			local m = Game.THREE.Mesh.new(Game.THREE.PlaneGeometry.new(0.14, Game.FW * 2), Game.THREE.MeshBasicMaterial.new({ color = c, transparent = true, opacity = 0.85, side = Game.THREE.DoubleSide, depthWrite = false }))
			m.rotation.x = -math.pi / 2
			m.position.y = 0.04
			m.visible = false
			Game.scene:add(m)
			Game.offVis.lines:push(m)
		end
		SLACK = 0.35
		LINESMAN = 0.45
	end
end
