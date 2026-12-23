-- Made from src/ui/draw-shot.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local drawCv, dctx, stroke, strokeFade, lastStroke, drawStroke, endStroke, submitStroke
	-- ----- Drag a line to take a penalty -----
	Game.canDrag = function()
		if Game.state.mode == "sp" then
			local sp = Game.state.sp
			return not not JS.t(sp) and not JS.t(Game.fp.on) and sp.ph == "aim" and sp.tm == Game.net.me and not JS.t(sp.shot) and not JS.t(sp.pending)
		end
		if Game.state.mode == "play" then
			return not not JS.t(Game.gkHolding(Game.net.me))
		end
		local so = Game.state.so
		local fk = Game.state.fk
		if Game.state.mode == "fk" then
			return not not JS.t(fk) and fk.ph == "aim" and fk.tm == Game.net.me and not JS.t(fk.shot) and not JS.t(fk.pending)
		end
		return (if Game.state.mode == "so" and JS.t(so) and so.ph == "aim" and so.tm == Game.net.me and not JS.t(so.shot) then not JS.t(so.pending) else (if Game.state.mode == "so" and JS.t(so) and so.ph == "aim" and so.tm == Game.net.me then not JS.t(so.shot) else (if Game.state.mode == "so" and JS.t(so) and so.ph == "aim" then so.tm == Game.net.me else (if Game.state.mode == "so" and JS.t(so) then so.ph == "aim" else Game.state.mode == "so" and so))))
	end
	
	drawStroke = function(pts, alpha)
		local dpr = math.min(Game.devicePixelRatio, 2)
		if drawCv.width ~= JS.round(JS.innerWidth * dpr) then
			drawCv.width = JS.round(JS.innerWidth * dpr)
			drawCv.height = JS.round(JS.innerHeight * dpr)
		end
		dctx.setTransform(dpr, 0, 0, dpr, 0, 0)
		dctx.clearRect(0, 0, JS.innerWidth, JS.innerHeight)
		if not JS.t(pts) or (JS.len(pts) or NaN) < 2 or (alpha or NaN) <= 0 then
			return
		end
		dctx.lineCap = "round"
		dctx.lineJoin = "round"
		for _, _t1 in JS.each(JS.arr({ [0] = JS.arr({ [0] = 14, "rgba(255,224,102," .. JS.s(0.18 * alpha) .. ")" }, 2), JS.arr({ [0] = 5, "rgba(255,224,102," .. JS.s(0.95 * alpha) .. ")" }, 2) }, 2)) do
			local w = _t1[0]
			local c = _t1[1]
			dctx.lineWidth = w
			dctx.strokeStyle = c
			dctx.beginPath()
			dctx.moveTo(JS.at(pts, 0).x, JS.at(pts, 0).y)
			for _, q in JS.each(pts) do
				dctx.lineTo(q.x, q.y)
			end
			dctx.stroke()
		end
		local q = JS.at(pts, JS.len(pts) - 1)
		dctx.fillStyle = "rgba(255,224,102," .. JS.s(alpha) .. ")"
		dctx.beginPath()
		dctx.arc(q.x, q.y, 7, 0, 7)
		dctx:fill()
	end
	
	submitStroke = function(st)
		if not JS.t(Game.canDrag()) then
			return
		end
		if Game.state.mode == "sp" then
			Game.spStroke(st)
			return
		end
		if Game.state.mode == "play" then
			local q = JS.at(st, JS.len(st) - 1)
			local v = Game.THREE.Vector3.new(q.x / JS.innerWidth * 2 - 1, -(q.y / JS.innerHeight) * 2 + 1, 0.5):unproject(Game.camera):sub(Game.camera.position):normalize()
			if (v.y or NaN) >= -0.001 then
				return
			end
			local P = Game.camera.position:clone():addScaledVector(v, -Game.camera.position.y / v.y)
			if JS.t(Game.guest()) then
				Game.sendEv("d", Game.r2(P.x), Game.r2(P.z))
			else
				Game.gkAct(Game.net.me, nil, P.x, P.z)
			end
			return
		end
		local len = 0
		local cum = JS.arr({ [0] = 0 }, 1)
		for i = 1, JS.len(st) - 1 do
			len += JS.hypot(JS.at(st, i).x - JS.at(st, i - 1).x, JS.at(st, i).y - JS.at(st, i - 1).y)
			cum:push(len)
		end
		if (JS.len(st) or NaN) < 3 or (len or NaN) < 40 then
			Game.S_("#soMsg").textContent = "Drag a longer line from the ball toward the goal."
			Game.show("#soMsg", true)
			return
		end
		-- each point of the line sits on a slice of the run-up between the spot and the goal line, so the 3D path matches what you drew
		local fkm = Game.state.mode == "fk"
		local G0 = (if fkm then Game.state.fk.O else Game.THREE.Vector3.new(Game.SPOT, Game.BR, 0))
		local GA = (if fkm then Game.state.fk.A else Game.THREE.Vector3.new(1, 0, 0))
		local GL = (if fkm then Game.state.fk.Lg else Game.FL - Game.SPOT)
		local raw = JS.arr({}, 0)
		local cam = Game.camera.position
		for i = 0, JS.len(st) - 1 do
			local u = JS.at(cum, i) / len
			local v = Game.THREE.Vector3.new(JS.at(st, i).x / JS.innerWidth * 2 - 1, -(JS.at(st, i).y / JS.innerHeight) * 2 + 1, 0.5):unproject(Game.camera)
			local d = v:sub(cam):normalize()
			local den = d:dot(GA)
			if (den or NaN) <= 0.001 then
				continue
			end
			local Q = G0:clone():addScaledVector(GA, u * GL)
			raw:push({ u = u, P = cam:clone():addScaledVector(d, Q:sub(cam):dot(GA) / den) })
		end
		if (JS.len(raw) or NaN) < 2 then
			return
		end
		local off = G0:clone():sub(JS.at(raw, 0).P)
		local pts = JS.arr({}, 0)
		for k = 0, 23 do
			local u = k / 23
			local j = 1
			while (j or NaN) < JS.len(raw) - 1 and (JS.at(raw, j).u or NaN) < u do
				j += 1
			end
			local a = JS.at(raw, j - 1)
			local b = JS.at(raw, j)
			local f = (if (b.u or NaN) > (a.u or NaN) then Game.clamp((u - a.u) / (b.u - a.u), 0, 1) else 1)
			local P = a.P:clone():lerp(b.P, f):addScaledVector(off, 1 - u)
			P:addScaledVector(GA, u * GL - P:clone():sub(G0):dot(GA))
			-- a line drawn near the edge of the screen can point almost past the goal, kilometres away: keep it near the pitch
			-- (the same limits as shots received online), or the ball would never arrive
			P.x = Game.clamp(P.x, -Game.FL - 2, JS.add(Game.FL, 2))
			P.y = Game.clamp(P.y, Game.BR, 9)
			P.z = (if fkm then Game.clamp(P.z, -Game.FW, Game.FW) else Game.clamp(P.z, -16, 16))
			pts:push(P)
		end
		for r = 0, 1 do
			for k = 1, 22 do
				JS.at(pts, k).y = JS.add(JS.add(JS.at(pts, k - 1).y, JS.at(pts, k).y * 2), JS.at(pts, k + 1).y) / 4
				JS.at(pts, k).z = JS.add(JS.add(JS.at(pts, k - 1).z, JS.at(pts, k).z * 2), JS.at(pts, k + 1).z) / 4
			end
		end
		local dur = math.max(0.06, (JS.at(st, JS.len(st) - 1).t - JS.at(st, 0).t) / 1000)
		local v = Game.clamp(7 + len / dur / JS.innerHeight * 13, 10, 34)
		if v > 29 then
			local e = (v - 29) / 5
			local E = JS.at(pts, 23)
			E.y += math.random() * 0.6 * e
			E.z += (math.random() - 0.5) * 0.6 * e
		end
		local so = (if fkm then Game.state.fk else Game.state.so)
		if JS.t(Game.guest()) then
			Game.setFkKey("")
			Game.net.shotN = JS.add(JS.or_(Game.net.shotN, 0), 1)
			Game.net.shot = {
				n = Game.net.shotN,
				p = pts:flatMap(function(q) return JS.arr({ [0] = Game.r2(q.x), Game.r2(q.y), (Game.r2(q.z)) }, 3) end),
				v = Game.r2(v),
			}
			so.pending = true
			Game.setSoKey("")
			Game.netSend(true)
		else
			so.shot = { pts = pts, v = v }
		end
	end
	
	Game.fadeStrokeTick = function(dt)
		if (strokeFade or NaN) > 0 and not JS.t(stroke) then
			strokeFade = math.max(0, strokeFade - dt * 1.4)
			drawStroke(lastStroke, strokeFade)
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		drawCv = Game.S_("#drawCv")
		dctx = drawCv.getContext("2d")
		stroke = nil
		strokeFade = 0
		lastStroke = nil
		Game.canvas.addEventListener("pointerdown", function(e)
			if not JS.t(Game.canDrag()) then
				return
			end
			e.preventDefault()
			Game.sfx.init()
			stroke = JS.arr({ [0] = { x = e.clientX, y = e.clientY, t = JS.performance.now() } }, 1)
			local ok1, done1, val1 = pcall(function()
				Game.canvas.setPointerCapture(e.pointerId)
			end)
			strokeFade = 0
			drawStroke(stroke, 1)
		end)
		Game.canvas.addEventListener("pointermove", function(e)
			if not JS.t(stroke) then
				return
			end
			local q = { x = e.clientX, y = e.clientY, t = JS.performance.now() }
			local l = JS.at(stroke, JS.len(stroke) - 1)
			if JS.hypot(q.x - l.x, q.y - l.y) >= 3 then
				stroke:push(q)
				drawStroke(stroke, 1)
			end
		end)
		endStroke = function()
			if not JS.t(stroke) then
				return
			end
			local st = stroke
			stroke = nil
			lastStroke = st
			strokeFade = 1
			submitStroke(st)
		end
		Game.canvas.addEventListener("pointerup", endStroke)
		Game.canvas.addEventListener("pointercancel", function()
			stroke = nil
			drawStroke(nil, 0)
		end)
		JS.document.querySelectorAll("#soDive button"):forEach(function(b)
			return b.addEventListener("click", function() return Game.chooseDive(JS.num(b.dataset.s)) end)
		end)
		Game.S_("#secondHalfBtn").onclick = function() return Game.secondHalf() end
	end
end
