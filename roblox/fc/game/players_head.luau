-- Made from src/players/head.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local HR, toUV
	-- Sculpted head: a unit sphere pushed into a skull, jaw, chin, cheekbones, brow, eye sockets, nose and lips. Front is +z.
	Game.headShape = function(x, y, z)
		local l = JS.or_(JS.hypot(x, y, z), 1)
		x /= l
		y /= l
		z /= l
		local X = x * 0.8
		local Y = y * 1.06
		local Z = z * 0.94
		if (z or NaN) < 0 then
			Z *= 1 + 0.07 * -z
		end
		if (y or NaN) < -0.05 then
			local t = math.min(1, (-y - 0.05) / 0.95)
			X *= 1 - 0.34 * t * t
		end
		local fz = math.max(0, z)
		Z += 0.1 * Game.gb(y + 0.8, 0.12) * Game.gb(x, 0.22) * fz
		X += math.sign(x) * 0.05 * Game.gb(y + 0.05, 0.12) * Game.gb(math.abs(x) - 0.62, 0.18) * fz
		Z += 0.06 * Game.gb(y - 0.2, 0.06) * Game.gb(x, 0.4) * math.max(0, z - 0.5)
		Z -= 0.07 * Game.gb(y - 0.06, 0.075) * Game.gb(math.abs(x) - 0.33, 0.11) * fz
		local nw = 0.055 + 0.05 * Game.gb(y + 0.18, 0.06)
		local nf = math.pow(fz, 6)
		Z += nf * Game.gb(x, nw) * (0.09 * Game.gb(y + 0.01, 0.11) + 0.17 * Game.gb(y + 0.17, 0.055))
		Z += 0.035 * Game.gb(y + 0.42, 0.06) * Game.gb(x, 0.2) * fz * fz
		Z -= 0.012 * Game.gb(y + 0.43, 0.012) * Game.gb(x, 0.16) * fz
		return JS.arr({ [0] = X * HR, Y * HR, Z * HR }, 3)
	end
	
	-- x: extras for a player's own look: mou (moustache), goat (goatee), mask
	Game.faceTexture = function(skin, hair, beard, st, x)
		if x == nil then x = {} end
		return Game.canvasTex(512, 256, function(g, W, H)
			local sc, hc, blob, lc, lcs, mu, mv
			sc = Game.THREE.Color.new(skin)
			hc = "#" .. JS.s(Game.THREE.Color.new(hair).getHexString())
			g.fillStyle = "#" .. JS.s(sc.getHexString())
			g.fillRect(0, 0, W, H)
			for i = 0, 699 do
				g.fillStyle = (if math.random() < 0.5 then "rgba(110,55,35,.035)" else "rgba(255,235,215,.03)")
				g.beginPath()
				g.arc(Game.rand(0, W), Game.rand(0, H), Game.rand(2, 12), 0, 7)
				g:fill()
			end
			do
				local img = g.getImageData(0, 0, W, H)
				local d = img.data
				local hcol = Game.THREE.Color.new(hair)
				local hr = hcol.r * 255
				local hg = hcol.g * 255
				local hb = hcol.b * 255
				local dens = JS.or_((if JS.t(st.dens) then st.dens else st.thin), 0.75)
				for j = 0, H - 1 do
					local th = (j + 0.5) / H * math.pi
					local y = math.cos(th)
					local sn = math.sin(th)
					for i = 0, W - 1 do
						local ph = (i + 0.5) / W * math.pi * 2
						local x = -math.cos(ph) * sn
						local z = math.sin(ph) * sn
						local r = Game.hairRule(st, x, y, z)
						if not JS.t(r) then
							continue
						end
						local a = (if r == 2 then 0.9 else (if math.random() < (dens or NaN) then 0.45 + 0.35 * math.random() else 0.12))
						local k = (j * W + i) * 4
						JS.put(d, k, Game.lerp(d[k], hr, a))
						JS.put(d, k + 1, Game.lerp(d[k + 1], hg, a))
						JS.put(d, k + 2, Game.lerp(d[k + 2], hb, a))
					end
				end
				g.putImageData(img, 0, 0)
			end
			blob = function(x, y, z, rx, ry, col)
				local _t1 = toUV(W, H, x, y, z)
				local u = _t1[0]
				local v = _t1[1]
				g.save()
				g.translate(u, v)
				g.scale(rx, ry)
				local gr = g.createRadialGradient(0, 0, 0, 0, 0, 1)
				gr.addColorStop(0, col)
				gr.addColorStop(1, JS.m.replace(col, JS.regex("[\\d.]+\\)$", ""), "0)"))
				g.fillStyle = gr
				g.beginPath()
				g.arc(0, 0, 1, 0, 7)
				g:fill()
				g.restore()
			end
			for _, s in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
				blob(s * 0.5, -0.18, 0.84, 26, 18, "rgba(190,70,60,.12)")
				blob(s * 0.33, 0.07, 0.94, 15, 10, "rgba(60,30,20,.26)")
				blob(s * 0.3, -0.02, 0.95, 12, 5, "rgba(60,30,20,.12)")
			end
			blob(0, -0.3, 0.95, 12, 6, "rgba(60,30,20,.16)")
			blob(0, 0.32, 0.95, 40, 14, "rgba(255,240,225,.06)")
			-- beard and stubble
			if (beard or NaN) > 0 then
				local n = math.floor((if (beard or NaN) > 0.8 then 11000 else 5200) * beard)
				g.fillStyle = hc
				for i = 0, n - 1 do
					local y = Game.rand(-1, -0.24)
					local st = math.sqrt(1 - y * y)
					local ph = Game.rand(0.22, 0.78) * math.pi * (1 + 0) + math.pi * 0
					local x = -math.cos(ph) * st
					local z = math.sin(ph) * st
					-- rounded gap around the mouth, and an upper edge that rises softly toward the ears
					local ax = math.abs(x)
					local must = (beard or NaN) > 0.6 and y > -0.385 and y < -0.3 and ax < 0.2
					local lip = (x / 0.21) ^ 2 + ((y + 0.44) / 0.085) ^ 2 < 1
					if lip and not must then
						continue
					end
					if not must and y > Game.lerp(-0.4, -0.2, Game.smooth(0.22, 0.62, ax)) + Game.rand(-0.035, 0.035) then
						continue
					end
					local _t2 = toUV(W, H, x, y, z)
					local u = _t2[0]
					local v = _t2[1]
					g.globalAlpha = 0.25 + 0.45 * beard * math.random()
					g.fillRect(u, v, 1.6, 1.6)
				end
				g.globalAlpha = 1
			end
			if JS.t(x.mou) or JS.t(x.goat) then
				local _t3 = toUV(W, H, 0, -0.335, 0.94)
				local u = _t3[0]
				local v = _t3[1]
				g.strokeStyle = hc
				g.lineCap = "round"
				g.lineWidth = 5
				g.globalAlpha = 0.85
				g.beginPath()
				g.moveTo(u - 15, v + 4)
				g.quadraticCurveTo(u, v - 3, u + 15, v + 4)
				g.stroke()
				if JS.t(x.goat) then
					local _t4 = toUV(W, H, 0, -0.68, 0.73)
					local cu = _t4[0]
					local cv = _t4[1]
					g.fillStyle = hc
					g.beginPath()
					g.ellipse(cu, cv, 15, 13, 0, 0, 7)
					g:fill()
				end
				g.globalAlpha = 1
			end
			-- lips
			lc = sc:clone():lerp(Game.THREE.Color.new(0x9a4a45), 0.4):multiplyScalar(0.86)
			lcs = "#" .. JS.s(lc.getHexString())
			local _t5 = toUV(W, H, 0, -0.43, 0.9)
			mu = _t5[0]
			mv = _t5[1]
			g.fillStyle = lcs
			g.beginPath()
			g.ellipse(mu, mv - 2.5, 13, 3.2, 0, 0, 7)
			g:fill()
			g.beginPath()
			g.ellipse(mu, mv + 3, 11.5, 4, 0, 0, 7)
			g:fill()
			g.strokeStyle = "rgba(40,15,10,.55)"
			g.lineWidth = 1.4
			g.beginPath()
			g.moveTo(mu - 13, mv + 0.6)
			g.quadraticCurveTo(mu, mv + 1.6, mu + 13, mv + 0.6)
			g.stroke()
			-- nostrils
			g.fillStyle = "rgba(35,15,10,.6)"
			for _, s in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
				local _t6 = toUV(W, H, s * 0.055, -0.24, 0.97)
				local u = _t6[0]
				local v = _t6[1]
				g.beginPath()
				g.ellipse(u, v, 2.4, 1.4, 0, 0, 7)
				g:fill()
			end
			-- eyebrows
			g.strokeStyle = hc
			g.lineCap = "round"
			for _, s in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
				local a = toUV(W, H, s * 0.15, 0.2, 0.97)
				local b = toUV(W, H, s * 0.33, 0.255, 0.91)
				local c = toUV(W, H, s * 0.5, 0.2, 0.84)
				for _, _t7 in JS.each(JS.arr({ [0] = JS.arr({ [0] = 4.5, 0.35 }, 2), JS.arr({ [0] = 2.6, 0.7 }, 2) }, 2)) do
					local lw = _t7[0]
					local al = _t7[1]
					g.globalAlpha = al
					g.lineWidth = lw
					g.beginPath()
					g.moveTo(a[0], a[1])
					g.quadraticCurveTo(b[0], b[1] - 3, c[0], c[1])
					g.stroke()
				end
			end
			g.globalAlpha = 1
			-- a protective face mask, open around the eyes
			if JS.t(x.mask) then
				g.fillStyle = "#101114"
				g.beginPath()
				local _t8 = toUV(W, H, -0.62, 0.3, 0.72)
				local l = _t8[0]
				local top = _t8[1]
				local _t9 = toUV(W, H, 0.62, 0.3, 0.72)
				local r = _t9[0]
				local _t10 = toUV(W, H, 0, -0.16, 0.98)
				local bot = _t10[1]
				g.rect(math.min(l, r), top, math.abs(r - l), bot - top)
				for _, s in JS.each(JS.arr({ [0] = -1, 1 }, 2)) do
					local _t11 = toUV(W, H, s * 0.33, 0.07, 0.94)
					local u = _t11[0]
					local v = _t11[1]
					g.moveTo(u + 12, v)
					g.ellipse(u, v, 12, 8, 0, 0, math.pi * 2, true)
				end
				g:fill("evenodd")
			end
		end)
	end
	
	-- runs once, after every module has its functions
	return function()
		HR = 0.112
		toUV = function(W, H, x, y, z)
			local l = JS.hypot(x, y, z)
			x /= l
			y /= l
			z /= l
			local ph = math.atan2(z, -x)
			if (ph or NaN) < 0 then
				ph += math.pi * 2
			end
			return JS.arr({ [0] = ph / (math.pi * 2) * W, math.acos(Game.clamp(y, -1, 1)) / math.pi * H }, 2)
		end
	end
end
