-- Made from src/modes/my-club.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local cardStats, pr, prCache, PR_W, PR_H, prInit, portrait, clubAb, clubSel, clubSaved, clubMsg, clubChg
	local clubLoad, renderStarter, closeClub, clubXI, clubBench, clubPortrait, faceKey, CARDS, ready, cardsLoaded, readyFace, kitOf
	local clubKit, faceT, FACE_WORK, FACE_WAIT, nameOfN, cardHTML, clubFillT, clubShirts, clubShirt, clubFill, trPick, trSpare
	local upgPanel, upgDo, trConfirm, clubReserves, clubTap, bankHas
	-- ----- My Club: the squad as player cards on a pitch; tap one card, then another, to swap them -----
	Game.posOf = function(f)
		if not JS.t(f) or f.role == "GK" then
			return "GK"
		end
		local z = f.z
		local w = math.abs(z)
		local sd = (if (z or NaN) < 0 then "R" else "L")
		if f.role == "DEF" then
			return (if w >= 24 then sd .. "WB" else (if w >= 17 then sd .. "B" else "CB"))
		end
		if f.role == "MID" then
			return (if w >= 17 then (if (f.a or NaN) > -17 then sd .. "W" else sd .. "M") else (if (f.a or NaN) <= -25 then "CDM" else (if (f.a or NaN) >= -16 then "CAM" else "CM")))
		end
		return (if w >= 15 then sd .. "W" else "ST")
	end
	
	Game.natPos = function(abbr, num, fi)
		do
			local c = Game.cardOf(num)
			if JS.t(c) then
				return c.pos
			end
		end
		if num == 1 then
			return "GK"
		end
		if (num or NaN) >= 12 then
			return JS.or_(JS.at(Game.BENCH_POS, num), "CM")
		end
		local T = { abbr = abbr }
		local F = JS.at(Game.FORMATIONS, (if fi == nil then JS.at(Game.formIdx, 0) else fi))
		local f = F.slots:find(function(f) return Game.slotNum(T, F, f) == num end)
		return (if JS.t(f) then Game.posOf(f) else "CM")
	end
	
	cardStats = function(abbr, num)
		local o, r, h, nz, P, u, t, TR, sty
		o = Game.ovrFor(abbr, num)
		r = Game.roleOfNum(abbr, num)
		h = 3
		for _, ch in JS.each(JS.s(abbr) .. "#" .. JS.s(num)) do
			h = JS.ushr(h * 31 + JS.m.charCodeAt(ch, 0), 0)
		end
		nz = function(k) return math.fmod(JS.ushr(h, k * 4), 7) - 3 end
		P = (if r == "GK" then JS.arr({ [0] = JS.arr({ [0] = "DIV", 2 }, 2), JS.arr({ [0] = "HAN", 0 }, 2), JS.arr({ [0] = "KIC", -6 }, 2), JS.arr({ [0] = "REF", 3 }, 2), JS.arr({ [0] = "SPD", -10 }, 2), JS.arr({ [0] = "POS", 1 }, 2) }, 6) else (if r == "FWD" then JS.arr({ [0] = JS.arr({ [0] = "PAC", 3 }, 2), JS.arr({ [0] = "SHO", 4 }, 2), JS.arr({ [0] = "PAS", -3 }, 2), JS.arr({ [0] = "DRI", 3 }, 2), JS.arr({ [0] = "DEF", -28 }, 2), JS.arr({ [0] = "PHY", -2 }, 2) }, 6) else (if r == "MID" then JS.arr({ [0] = JS.arr({ [0] = "PAC", 0 }, 2), JS.arr({ [0] = "SHO", -3 }, 2), JS.arr({ [0] = "PAS", 4 }, 2), JS.arr({ [0] = "DRI", 2 }, 2), JS.arr({ [0] = "DEF", -9 }, 2), JS.arr({ [0] = "PHY", -1 }, 2) }, 6) else JS.arr({ [0] = JS.arr({ [0] = "PAC", -2 }, 2), JS.arr({ [0] = "SHO", -24 }, 2), JS.arr({ [0] = "PAS", -5 }, 2), JS.arr({ [0] = "DRI", -8 }, 2), JS.arr({ [0] = "DEF", 4 }, 2), JS.arr({ [0] = "PHY", 3 }, 2) }, 6))))
		u = Game.upgOf(abbr, num)
		t = (if JS.t(u) then math.min(Game.TRAIN_MAX, JS.or_(u.tr, 0)) else 0)
		TR = (if r == "GK" then { DIV = 1, HAN = 1, KIC = 1, SPD = 1 } else { PAC = 1, SHO = 1, DEF = 1, PHY = 1 })
		sty = Game.playOf(Game.srcA(abbr, num), Game.srcN(num)).card
		return P:map(function(_t1, i)
			local k = _t1[0]
			local d = _t1[1]
			return JS.arr({ [0] = k, math.max(40, JS.round(JS.add(JS.add(JS.add(o, d), JS.at(sty, i)), nz(i) / 3))) + (if JS.t(JS.at(TR, k)) then t else 0) }, 2)
		end)
	end
	
	-- portraits: the player's own 3D model, rendered once by a small second renderer and kept as an image
	-- the pictures are taken again once the real heads have loaded
	prInit = function()
		if JS.t(pr) then
			return pr
		end
		local r = Game.THREE.WebGLRenderer.new({ antialias = true, alpha = true, preserveDrawingBuffer = true })
		r.setPixelRatio(1)
		r.setSize(PR_W * 2, PR_H * 2, false)
		-- twice the size, then shrunk, for smooth hair edges
		r.outputEncoding = Game.renderer.outputEncoding
		r.toneMapping = Game.renderer.toneMapping
		r.toneMappingExposure = 1.15
		local sc = Game.THREE.Scene.new()
		sc:add(Game.THREE.HemisphereLight.new(0xffffff, 0x3a4450, 0.65))
		local d = Game.THREE.DirectionalLight.new(0xffffff, 1.1)
		d.position:set(1.6, 3, 4)
		sc:add(d)
		local d2 = Game.THREE.DirectionalLight.new(0xcfe0ff, 0.6)
		d2.position:set(-3, 2, -2)
		sc:add(d2)
		local out = JS.document.createElement("canvas")
		out.width = PR_W
		out.height = PR_H
		pr = { out = out, r = r, sc = sc, cam = Game.THREE.PerspectiveCamera.new(26, PR_W / PR_H, 0.1, 20) }
		return pr
	end
	
	portrait = function(p, key)
		if prCache:has(key) then
			return prCache:get(key)
		end
		local _t2 = prInit()
		local out = _t2.out
		local r = _t2.r
		local sc = _t2.sc
		local cam = _t2.cam
		local m = p.mesh
		local par = m.parent
		local op = p.pos:clone()
		local of = p.facing
		local ov = p.vel:clone()
		local vis = m.visible
		p.pos:set(0, 0, 0)
		p.facing = math.pi / 2 - 0.28
		p.vel:set(0, 0, 0)
		m.visible = true
		local kA = p.kickAnim
		local cel = p.celeb
		local role = p.role
		p.role = "MID"
		-- keepers stand up straight too
		p.kickAnim = 0
		p.celeb = nil
		local ok2, done2, val2 = pcall(function()
			Game.animatePlayer(p, 1 / 60, false, nil, 0)
		end)
		p.parts.head.rotation:set(-0.04, 0.06, 0)
		-- look at the camera, not at the ball
		if JS.t(par) then
			par.remove(m)
		end
		sc:add(m)
		local h = Game.heightOf(p)
		cam.position:set(0.2, 1.7 * h, 1.22)
		cam.lookAt(0, 1.61 * h, 0)
		r.render(sc, cam)
		-- keep the compiled shaders when a stand-in's materials are freed, or every picture compiles them again
		for _, q in JS.each(r.info.programs) do
			if not JS.t(q.kept) then
				q.kept = true
				q.usedTimes += 1
			end
		end
		local g = out.getContext("2d")
		g.clearRect(0, 0, PR_W, PR_H)
		g.imageSmoothingQuality = "high"
		g.drawImage(r.domElement, 0, 0, PR_W, PR_H)
		local url = out.toDataURL("image/webp", 0.9)
		sc.remove(m)
		if JS.t(par) then
			par:add(m)
		end
		p.pos:copy(op)
		p.facing = of
		p.vel:copy(ov)
		m.visible = vis
		p.kickAnim = kA
		p.celeb = cel
		p.role = role
		prCache:set(key, url)
		return url
	end
	
	clubLoad = function()
		local i = Game.clubIdx(clubAb)
		JS.put(Game.pickIdx, 0, i)
		if JS.at(Game.pickIdx, 1) == i then
			JS.put(Game.pickIdx, 1, (if JS.t(i) then 0 else 1))
		end
		Game.setMatchup(false)
		Game.applyFormation(0)
	end
	
	Game.openClub = function()
		Game.toMenu()
		Game.show("#menu", false)
		if not JS.t(clubSaved) then
			clubSaved = JS.arr({ [0] = JS.at(Game.pickIdx, 0), JS.at(Game.pickIdx, 1) }, 2)
		end
		clubSel = nil
		clubMsg = ""
		trPick = nil
		Game.show("#clubOv", true)
		if not JS.t(Game.draftInv.myClub) then
			renderStarter()
			Game.S_("#clubOv").scrollTop = 0
			return
		end
		clubAb = Game.draftInv.myClub
		clubLoad()
		Game.renderClub()
		Game.S_("#clubOv").scrollTop = 0
	end
	
	-- first visit: pick one of the 13 clubs as your starter club (its 16 players and kit); drafted players then join it
	renderStarter = function()
		local el, L, tOvr
		el = Game.S_("#clubBody")
		L = JS.m.slice(Game.CLUBS, 0, Game.CLUB_N)
		tOvr = function(a)
			local t = 0
			for n = 1, 11 do
				t = JS.add(t, Game.starterOvr(a, n))
			end
			return JS.round(t / 11)
		end
		el.innerHTML = "<div class=\"kick\">My Club</div><h2 class=\"wcH\">Pick your starter club</h2>\n    <p class=\"sub\">This becomes your own club: you start with its 16 players (rated 92–100) and its kit. Every player you pull in the Draft joins your club, and you build your lineup from all of them.</p>\n    <div class=\"stGrid\">" .. L:map(function(c)
			local o = tOvr(c.abbr)
			return "<button type=\"button\" class=\"stPick\" data-a=\"" .. JS.s(c.abbr) .. "\"><span class=\"tOvr t-" .. JS.s(Game.tierOf(o)) .. "\"><small>OVR</small><b>" .. JS.s(o) .. "</b></span><span class=\"stNm\">" .. JS.s(Game.chip2(c.abbr)) .. JS.s(Game.esc(c.name)) .. "</span></button>"
		end):join("") .. "</div>\n    <div class=\"wcBtns\"><button class=\"ibtn\" id=\"stBack\" type=\"button\">Back to menu</button></div>"
		el.querySelectorAll(".stPick"):forEach(function(b)
			b.onclick = function()
				Game.draftInv.myClub = b.dataset.a
				Game.Bank.club(b.dataset.a)
				clubAb = Game.draftInv.myClub
				clubSel = nil
				clubMsg = "Welcome to your club! You start with " .. JS.s(Game.clubOf(clubAb).name) .. "'s squad."
				clubLoad()
				Game.renderClub()
				Game.S_("#clubOv").scrollTop = 0
			end
			return b.onclick
		end)
		Game.S_("#stBack").onclick = function()
			closeClub(false)
			Game.toHome("")
		end
	end
	
	closeClub = function(keep)
		Game.show("#clubOv", false)
		if JS.t(clubSaved) then
			if not JS.t(keep) then
				JS.put(Game.pickIdx, 0, JS.at(clubSaved, 0))
				JS.put(Game.pickIdx, 1, JS.at(clubSaved, 1))
			end
			clubSaved = nil
			Game.setMatchup(not not JS.t(keep))
			Game.applyFormation(0)
			Game.applyFormation(1)
		end
		clubSel = nil
	end
	
	clubXI = function() return JS.m.slice(JS.at(Game.teams, 0).players) end
	
	clubBench = function()
		return (JS.arr({ [0] = 12, 13, 14, 15, 16 }, 5)):map(function(d) return Game.luNum(clubAb, d) end)
	end
	
	clubPortrait = function(num)
		local key = JS.s(clubAb) .. "#" .. JS.s(num)
		if prCache:has(key) then
			return prCache:get(key)
		end
		local p = JS.at(Game.teams, 0).players:find(function(q) return q.num == num end)
		if JS.t(p) then
			return portrait(p, key)
		end
		local role = (if Game.roleOfNum(clubAb, num) == "GK" then "MID" else Game.roleOfNum(clubAb, num))
		local g = Game.makeGhost(0, role, num, Game.lookFor(JS.at(Game.teams, 0), { num = num, role = role, T = JS.at(Game.teams, 0) }))
		local u = portrait(g, key)
		Game.scene.remove(g.mesh)
		Game.release(g.lk)
		Game.dropBody(g)
		return u
	end
	
	-- 3D pictures for the Draft, shop and reward cards: a stand-in of the player in his own club's kit, drawn one at a time.
	-- A card shows the shirt until its picture is ready.
	-- Ready-made pictures in public/cards, so a whole page of cards loads at once. Made by face-model/scripts/card-pictures.mjs.
	-- They are used only for the face version they were made with, and only while the player still has the same name.
	-- 'club#number': name
	-- no ready-made pictures: they are drawn here instead
	-- a ready-made picture that can't load is drawn here instead
	clubKit = function(a, gk)
		local k = JS.add(a, gk)
		if JS.t(JS.at(kitOf, k)) then
			return JS.at(kitOf, k)
		end
		local C = Game.clubOf(a)
		local h = C.home
		local src = (if JS.t(gk) then JS.at(Game.GKM, 0) else JS.at(Game.KM, 0))
		local c = JS.document.createElement("canvas")
		local out = JS.Map.new()
		c.width = 256
		c.height = 32
		local g = c.getContext("2d")
		g.fillStyle = Game.hexCss(h.body)
		g.fillRect(0, 0, 256, 32)
		if h.stripe ~= nil then
			g.fillStyle = Game.hexCss(h.stripe)
			do
				local i = 1
				local _t4 = false
				while true do
					if _t4 then
						i += 2
					end
					_t4 = true
					if not ((i or NaN) < 10) then break end
					g.fillRect(i * 25.6, 0, 25.6, 32)
				end
			end
		end
		local col = (if JS.t(gk) then { chest = JS.or_(C.gk, 0xd8f34a), sleeve = JS.or_(C.gk, 0xd8f34a), trim = 0x22252e } else { sleeve = (if h.sleeve ~= nil then h.sleeve else h.body), trim = h.trim })
		for _, part in JS.each(JS.arr({ [0] = "chest", "sleeve", "trim" }, 3)) do
			local m = Game.THREE.MeshStandardMaterial.new({ roughness = 0.72 })
			if part == "chest" and not JS.t(gk) then
				m.map = Game.THREE.CanvasTexture.new(c)
				m.map.encoding = Game.THREE.sRGBEncoding
			else
				m.color.setHex(JS.at(col, part)).convertSRGBToLinear()
			end
			m.userData.lin = true
			m.skinning = true
			if not out:has(JS.at(src, part)) then
				out:set(JS.at(src, part), m)
			end
		end
		JS.put(kitOf, k, out)
		return JS.at(kitOf, k)
	end
	
	Game.drawCardFace = function(a, n)
		local role = (if n == 1 then "GK" else Game.roleOfNum(a, n))
		local T = { abbr = a, players = JS.at(Game.teams, 0).players }
		local C = Game.clubOf(a)
		local g = Game.makeGhost(0, role, n, Game.lookFor(T, { num = n, role = role, T = T }))
		local kit = clubKit(a, role == "GK")
		local ok4, done4, val4 = pcall(function()
			g.numM.map = (if role == "GK" then Game.numberTex(Game.shirtOf(a, n), (if a == Game.BDO.abbr then "#e8b93f" else "#14161c")) else Game.numberTex(Game.shirtOf(a, n), C.home.num, C.home.numStroke))
			g.mesh.traverse(function(o)
				if JS.t(o.isMesh) and kit:has(o.material) then
					o.material = kit:get(o.material)
				end
			end)
			g.T = T
			g.mesh.scale:setScalar(Game.heightOf(g))
			return true, portrait(g, faceKey(a, n))
		end)
		if ok4 and done4 then return val4 end
	end
	
	-- draw for about this long (ms), then let the screen update
	-- show what is ready at least this often (ms)
	Game.fillFaces = function()
		local since, step
		if JS.t(faceT) then
			return
		end
		since = 0
		-- when the group being drawn was started
		step = function()
			local L, t0, near, faceNow, isDone
			faceT = nil
			L = JS.cat(JS.document.querySelectorAll("img[data-face]"))
			if not JS.t(JS.len(L)) or not JS.t(Game.realReady()) then
				return
			end
			t0 = JS.performance.now()
			near = L:filter(function(e)
				local r = e.getBoundingClientRect()
				return (if JS.t(r.width) and (r.bottom or NaN) > -200 then (r.top or NaN) < JS.add(JS.innerHeight, 300) else (if JS.t(r.width) then (r.bottom or NaN) > -200 else r.width))
			end)
			faceNow = function(e) return Game.cardFace(JS.unpack(JS.m.split(e.dataset.face, "#"))) end
			isDone = function(e) return prCache:has("card " .. JS.s(e.dataset.face)) or not not JS.t(faceNow(e)) end
			since = JS.or_(since, t0)
			for _, e in JS.each(near) do
				if JS.t(isDone(e)) then
					continue
				end
				local _t6 = JS.m.split(e.dataset.face, "#")
				local a = _t6[0]
				local n = _t6[1]
				local ok6, done6, val6 = pcall(function()
					Game.drawCardFace(a, JS.num(n))
				end)
				if not ok6 then
					local err = { message = done6 }
					JS.console.warn("Card picture failed for " .. JS.s(e.dataset.face), err)
					prCache:set(faceKey(a, JS.num(n)), "")
				end
				if JS.performance.now() - t0 > (FACE_WORK or NaN) then
					break
				end
			end
			-- the cards on screen change together, not one by one
			if near:every(isDone) or JS.performance.now() - since > (FACE_WAIT or NaN) then
				since = 0
				for _, e in JS.each(L:filter(isDone)) do
					local u = faceNow(e)
					e.dataset.face = nil
					if JS.t(u) then
						e.src = u
						e.parentElement.classList.remove("shirt")
					end
				end
			end
			faceT = JS.setTimeout(step, (if JS.t(JS.len(near)) then 0 else 250))
		end
		-- cards further down wait until they are scrolled to
		faceT = JS.setTimeout(step, 0)
	end
	
	cardHTML = function(num, slotPos, k, extra)
		if extra == nil then extra = "" end
		local o = Game.ovrFor(clubAb, num)
		local np = Game.natPos(clubAb, num)
		local nm = nameOfN(clubAb, num)
		local url = JS.or_(prCache:get(JS.s(clubAb) .. "#" .. JS.s(num)), "")
		local cd = Game.cardOf(num)
		local off = not not JS.t(slotPos) and slotPos ~= "SUB" and not JS.t(Game.posClose(np, slotPos, o))
		local oR = (if off then JS.round(o * 0.8) else o)
		return "<button type=\"button\" class=\"pc t-" .. JS.s(Game.tierOf(o)) .. (if JS.t(cd) and cd.a == Game.BDO.abbr then " bdo" else "") .. (if clubSel == k then " sel" else "") .. "\" data-k=\"" .. JS.s(k) .. "\" data-n=\"" .. JS.s(num) .. "\" " .. JS.s(extra) .. ">\n    <span class=\"ovr" .. (if off then " oop" else "") .. "\"" .. (if off then " title=\"Out of position: " .. JS.s(o) .. " → " .. JS.s(oR) .. "\"" else "") .. ">" .. JS.s(oR) .. "</span><span class=\"pos\">" .. JS.s(np) .. "</span>" .. JS.s(Game.chip2(Game.srcA(clubAb, num))) .. JS.s((function()
			local u = Game.upgOf(clubAb, num)
			return (if (o or NaN) >= 130 and JS.t(u.el) then "<span class=\"rkP el\">★</span>" else (if JS.t(u.rk) then "<span class=\"rkP r" .. JS.s(u.rk) .. "\">★" .. JS.s(u.rk) .. "</span>" else "")) .. (if JS.t(u.tr) then "<span class=\"trP2\">T" .. JS.s(math.min(Game.TRAIN_MAX, u.tr)) .. "</span>" else "")
		end)()) .. "\n    <span class=\"ph\"><img alt=\"\" data-who=\"" .. JS.s(Game.srcA(clubAb, num)) .. "#" .. JS.s(Game.srcN(num)) .. "\" src=\"" .. JS.s(clubShirt(num)) .. "\"></span>\n    <span class=\"nm" .. (if JS.t(cd) and cd.a == Game.BDO.abbr and (JS.len(nm) or NaN) > 9 then " long" else "") .. "\">" .. JS.s(Game.esc((if JS.t(nm) then nm else "Number " .. JS.s(Game.shirtN(num))))) .. "</span><span class=\"no\">" .. (if JS.t(cd) then JS.s(Game.esc(JS.orf(JS.orf(Game.bdoTag(cd.a, cd.n), function() return Game.clubOf(cd.a).short end), function() return Game.clubOf(cd.a).name end))) .. " · " else "") .. "#" .. JS.s(Game.shirtN(num)) .. "</span></button>" .. (if JS.t(slotPos) then "<em class=\"slot" .. (if off then " off" else "") .. "\">" .. JS.s(slotPos) .. "</em>" else "")
	end
	
	Game.renderClub = function()
		local el, T, F, xi, bench, C, tOvr, rowsA, rowOf, pitch, benchH, used, res, resH, det, selNum, opts
		el = Game.S_("#clubBody")
		T = JS.at(Game.teams, 0)
		F = JS.at(Game.FORMATIONS, JS.at(Game.formIdx, 0))
		xi = clubXI()
		bench = clubBench()
		C = Game.clubOf(clubAb)
		tOvr = JS.round(xi:reduce(function(s, p) return JS.add(s, Game.ovrP(p)) end, 0) / JS.len(xi))
		-- lay the formation out in evenly spaced rows (one per line of the team) so cards never sit on top of each other
		rowsA = JS.arr({}, 0)
		for _, a in JS.each(xi:map(function(p) return p.f.a end):sort(function(u, v) return u - v end)) do
			if not JS.t(JS.len(rowsA)) or a - JS.at(rowsA, JS.len(rowsA) - 1) > 3.5 then
				rowsA:push(a)
			end
		end
		rowOf = function(a)
			local best = 0
			rowsA:forEach(function(r, i)
				if math.abs(r - a) < math.abs(JS.at(rowsA, best) - a) then
					best = i
				end
			end)
			return best
		end
		pitch = xi:map(function(p, i)
			local f = p.f
			local x = 50 - f.z / 25 * 40
			local R = JS.len(rowsA)
			local y = 100 - JS.add(rowOf(f.a), 0.5) / R * 100
			return "<div class=\"slotW\" style=\"left:" .. JS.m.toFixed(x, 1) .. "%;top:" .. JS.m.toFixed(y, 1) .. "%\">" .. JS.s(cardHTML(p.num, Game.posOf(f), "xi:" .. JS.s(i))) .. "</div>"
		end):join("")
		benchH = bench:map(function(n, k) return "<div class=\"benchW\">" .. JS.s(cardHTML(n, "SUB", "b:" .. JS.s(k))) .. "</div>" end):join("")
		used = JS.Set.new(JS.cat(xi:map(function(p) return p.num end), bench))
		res = clubReserves(used)
		resH = (if JS.t(JS.len(res)) then res:map(function(n) return "<div class=\"benchW\">" .. JS.s(cardHTML(n, "", "r:" .. JS.s(n))) .. "</div>" end):join("") else "<p class=\"sub\" style=\"margin:0\">Players you pull in the Draft land here. Swap them into your lineup.</p>")
		det = "<p class=\"sub\">Tap a player to see his card. Tap a second player to swap them. Bench players can be swapped in too.</p>"
		selNum = (if JS.t(clubSel) then (if JS.at(clubSel, 0) == "x" then JS.at(xi, JS.num(JS.at(JS.m.split(clubSel, ":"), 1))).num else (if JS.at(clubSel, 0) == "r" then JS.num(JS.at(JS.m.split(clubSel, ":"), 1)) else JS.at(bench, JS.num(JS.at(JS.m.split(clubSel, ":"), 1))))) else nil)
		if selNum ~= nil then
			local st = cardStats(clubAb, selNum)
			local r = Game.roleOfNum(clubAb, selNum)
			local sA = Game.srcA(clubAb, selNum)
			local sN = Game.srcN(selNum)
			local play = Game.playOf(sA, sN)
			local lk = Game.namedLook(sA, sN)
			local sk = (if r == "GK" then "—" else JS.orf(JS.orf(JS.at(Game.SK, JS.at(JS.or_(JS.at(Game.pskills, sA), {}), sN)), function() return JS.at(Game.SK, Game.autoSkill(sA, sN, r)) end), function() return { name = "—" } end).name)
			local cd = Game.cardOf(selNum)
			det = "<div class=\"pcBig\">" .. JS.s(cardHTML(selNum, "", "big")) .. "</div>\n      <div class=\"pcInfo\"><h3>" .. JS.s(Game.esc(JS.orf(nameOfN(clubAb, selNum), function() return "Number " .. JS.s(sN) end))) .. "</h3><p class=\"sub\">" .. JS.s(Game.esc(Game.clubOf(sA).name)) .. (if JS.t(cd) then " · Draft card" else "") .. " · #" .. JS.s(Game.shirtN(selNum)) .. " · " .. JS.s(Game.natPos(clubAb, selNum)) .. " · OVR " .. JS.s(Game.ovrFor(clubAb, selNum)) .. "</p>\n      <div class=\"pcStats\">" .. st:map(function(_t8)
				local k = _t8[0]
				local v = _t8[1]
				return "<div><b>" .. JS.s(v) .. "</b><small>" .. JS.s(k) .. "</small></div>"
			end):join("") .. "</div>\n      <p class=\"sub\" style=\"margin:8px 0 0\">" .. (if JS.t(play.name) then "Playstyle: <b>" .. JS.s(play.name) .. "</b> · " else "") .. (if JS.t(lk) then "Height: <b>" .. JS.s(lk.cm) .. " cm</b> · " else "") .. "Skill move: <b>" .. JS.s(Game.esc(sk)) .. "</b>" .. (if r == "GK" then "" else " · Celebration: <b>" .. JS.s(Game.esc(Game.celebName(sA, sN))) .. "</b>") .. (if JS.at(Game.CAPT, clubAb) == selNum then " · <b>Captain</b>" else "") .. "</p>\n      " .. JS.s((function()
				local line = Game.allRound(Game.natPos(clubAb, selNum), Game.ovrFor(clubAb, selNum))
				return (if JS.t(line) then "<p class=\"sub\" style=\"margin:4px 0 0\">Full OVR: he can play every <b>" .. JS.s(line) .. "</b> position.</p>" else "")
			end)()) .. "\n      " .. JS.s(upgPanel(sA, sN, selNum)) .. "\n      " .. JS.s((function()
				if JS.at(clubSel, 0) ~= "x" then
					return ""
				end
				local p = JS.at(xi, JS.num(JS.at(JS.m.split(clubSel, ":"), 1)))
				local sp = Game.posOf(p.f)
				local np = Game.natPos(clubAb, selNum)
				return (if JS.t(Game.posClose(np, sp, Game.ovrFor(clubAb, selNum))) then "" else "<p class=\"oopMsg\">Out of position: he's a " .. JS.s(np) .. " playing " .. JS.s(sp) .. ", so he plays at 80% (" .. JS.s(Game.ovrFor(clubAb, selNum)) .. " → " .. JS.s(JS.round(Game.ovrFor(clubAb, selNum) * 0.8)) .. ").</p>")
			end)()) .. "\n      <p class=\"sub\" style=\"margin:4px 0 0\">" .. (if r == "GK" then "Keepers can only swap with keepers." else "Now tap another player to swap him in.") .. "</p></div>"
		end
		opts = Game.namesClubs():map(function(_t9)
			local lbl = _t9[0]
			local list = _t9[1]
			return "<optgroup label=\"" .. JS.s(Game.esc(lbl)) .. "\">" .. list:map(function(c)
				return "<option value=\"" .. JS.s(c.abbr) .. "\"" .. (if c.abbr == clubAb then " selected" else "") .. ">" .. JS.s(Game.esc(c.name)) .. "</option>"
			end):join("") .. "</optgroup>"
		end):join("")
		el.innerHTML = "<div class=\"clubHead\"><div><div class=\"kick\">My Club</div><h2 class=\"wcH\">" .. JS.s(Game.chip2(clubAb)) .. "Your club</h2></div>\n      <div class=\"clubCur\"><span title=\"Spare draft players for training\">🏋️ <b>" .. JS.s(trSpare(-1):reduce(function(s2, x) return JS.add(s2, JS.or_(x.c.cnt, 1)) end, 0)) .. "</b> spare</span><span title=\"Rank-up points\">⭐ <b>" .. JS.s(JS.or_(Game.draftInv.rp, 0)) .. "</b></span><span class=\"elite\" title=\"Elite rank-up points: win a World Cup, Champions League or League\">" .. JS.s(Game.ELITE_STAR) .. " <b>" .. JS.s(JS.or_(Game.draftInv.erp, 0)) .. "</b></span></div>\n      <div class=\"tOvr t-" .. JS.s(Game.tierOf(tOvr)) .. "\"><small>Team OVR</small><b>" .. JS.s(tOvr) .. "</b></div></div>\n    <div class=\"clubBar\"><span class=\"lbl\">Starter club: <b>" .. JS.s(Game.esc(C.name)) .. "</b></span><button type=\"button\" class=\"ibtn\" id=\"clubChange\">" .. (if JS.t(clubChg) then "Tap again: your lineup resets" else "Change starter club") .. "</button>\n      <div class=\"seg\" id=\"clubForm\">" .. Game.FORMATIONS:map(function(F2, i)
			return "<button type=\"button\" data-i=\"" .. JS.s(i) .. "\" aria-pressed=\"" .. JS.s(i == JS.at(Game.formIdx, 0)) .. "\">" .. JS.s(F2.name) .. "</button>"
		end):join("") .. "</div></div>\n    " .. (if JS.t(clubMsg) then "<p class=\"clubMsg\">" .. JS.s(Game.esc(clubMsg)) .. "</p>" else "") .. "\n    <div class=\"clubCols\"><div><div class=\"clubPitch\" style=\"height:calc(" .. JS.s(JS.len(rowsA)) .. " * (var(--cw) * 1.383 + 30px))\">" .. pitch .. "</div><div class=\"kick\" style=\"margin:12px 0 4px\">Bench</div><div class=\"clubBench\">" .. benchH .. "</div>\n      <div class=\"kick\" style=\"margin:14px 0 4px\">Reserves" .. (if JS.t(JS.len(Game.draftInv.cards)) then " · " .. JS.s(JS.len(Game.draftInv.cards)) .. " draft card" .. (if JS.len(Game.draftInv.cards) == 1 then "" else "s") else "") .. "</div><div class=\"clubBench res\">" .. resH .. "</div></div>\n      <div class=\"clubDet\">" .. JS.s(det) .. "</div></div>\n    <div class=\"wcBtns\"><button class=\"btn\" id=\"clubPlay\" type=\"button\">Play with " .. JS.s(Game.esc((if JS.t(C.short) then C.short else C.name))) .. "</button><button class=\"ibtn\" id=\"clubReset\" type=\"button\">Reset lineup</button><button class=\"ibtn\" id=\"clubBack\" type=\"button\">Back to menu</button></div>"
		el.querySelectorAll(".pc[data-k]"):forEach(function(b)
			b.onclick = function() return clubTap(b.dataset.k) end
			return b.onclick
		end)
		if JS.t(Game.S_("#upTrain")) then
			Game.S_("#upTrain").onclick = function()
				local b = Game.S_("#upTrain")
				trPick = { k = b.dataset.k, num = JS.num(b.dataset.n), sel = {} }
				Game.renderClub()
			end
		end
		el.querySelectorAll(".trP"):forEach(function(b)
			b.onclick = function()
				local i = JS.num(b.dataset.i)
				JS.put(trPick.sel, i, JS.add(JS.or_(JS.at(trPick.sel, i), 0), 1))
				Game.renderClub()
			end
			return b.onclick
		end)
		el.querySelectorAll(".trM"):forEach(function(b)
			b.onclick = function()
				local i = JS.num(b.dataset.i)
				JS.put(trPick.sel, i, math.max(0, JS.or_(JS.at(trPick.sel, i), 0) - 1))
				Game.renderClub()
			end
			return b.onclick
		end)
		if JS.t(Game.S_("#trCancel")) then
			Game.S_("#trCancel").onclick = function()
				trPick = nil
				Game.renderClub()
			end
		end
		if JS.t(Game.S_("#trGo")) then
			Game.S_("#trGo").onclick = trConfirm
		end
		if JS.t(Game.S_("#trAuto")) then
			Game.S_("#trAuto").onclick = function()
				local u = Game.upgOf(clubAb, trPick.num)
				local need = JS.at(Game.TRAIN_FIB, math.min(Game.TRAIN_MAX, JS.or_(u.tr, 0)))
				local left = need
				trPick.sel = {}
				for _, x in JS.each(trSpare(trPick.num):sort(function(x, y) return Game.cardOvr(x.num) - Game.cardOvr(y.num) end)) do
					if (left or NaN) <= 0 then
						break
					end
					local t = math.min(left, JS.or_(x.c.cnt, 1))
					JS.put(trPick.sel, x.i, t)
					left -= t
				end
				Game.renderClub()
			end
		end
		if JS.t(Game.S_("#upRank")) then
			Game.S_("#upRank").onclick = function() return upgDo("rk", JS.num(Game.S_("#upRank").dataset.n)) end
		end
		Game.sellWire(el, Game.renderClub, function(v, nm)
			clubSel = nil
			clubMsg = "Sold " .. JS.s(nm) .. " for 💠 " .. JS.s(Game.fmtShards(v)) .. "."
			Game.renderClub()
		end)
		if JS.t(Game.S_("#upFeed")) then
			Game.S_("#upFeed").onclick = function()
				local n = JS.num(Game.S_("#upFeed").dataset.n)
				local c = Game.cardOf(n)
				if not JS.t(c) then
					return
				end
				local v = Game.Bank.feed(n)
				if not JS.t(v) then
					return
				end
				clubSel = nil
				clubMsg = "Converted into " .. JS.s(v) .. " rank-up points."
				Game.renderClub()
			end
		end
		Game.S_("#clubChange").onclick = function()
			if not JS.t(clubChg) then
				clubChg = true
				Game.renderClub()
				return
			end
			clubChg = false
			Game.lineups[JS.key(clubAb)] = nil
			Game.luSave()
			Game.draftInv.myClub = nil
			Game.Bank.club("")
			clubSel = nil
			renderStarter()
		end
		el.querySelectorAll("#clubForm button"):forEach(function(b)
			b.onclick = function()
				JS.put(Game.formIdx, 0, JS.num(b.dataset.i))
				local ok9, done9, val9 = pcall(function()
					JS.localStorage.setItem("f11-forms", JS.JSON.stringify(Game.formIdx))
				end)
				Game.applyFormation(0)
				Game.drawFormPrev()
				clubSel = nil
				Game.renderClub()
			end
			return b.onclick
		end)
		Game.S_("#clubReset").onclick = function()
			Game.lineups[JS.key(clubAb)] = nil
			Game.luSave()
			clubSel = nil
			clubMsg = "Lineup reset to the default."
			Game.applyFormation(0)
			Game.renderClub()
		end
		Game.S_("#clubBack").onclick = function()
			closeClub(false)
			Game.toHome("")
		end
		Game.S_("#clubPlay").onclick = function()
			closeClub(true)
			Game.toHome("")
			local b = JS.document.querySelector(".mode[data-mode=ai]")
			if JS.t(b) then
				b.click()
			end
		end
		clubFill()
	end
	
	-- draw any missing portraits a few at a time so the screen opens straight away
	clubShirt = function(num)
		local C = Game.clubOf(clubAb)
		local gk = Game.natPos(clubAb, num) == "GK"
		local k = JS.s(clubAb) .. (if gk then "-" else "#") .. JS.s(Game.shirtN(num))
		if not JS.t(clubShirts[k]) then
			local cv = JS.document.createElement("canvas")
			Game.drawShirt(cv, (if gk then { body = JS.or_(C.gk, 0x2a2f38), shorts = JS.or_(C.gk, 0x2a2f38), num = "#14161c" } else C.home), JS.String(Game.shirtN(num)))
			clubShirts[k] = cv.toDataURL()
		end
		return clubShirts[k]
	end
	
	clubFill = function()
		JS.clearTimeout(clubFillT)
		local used = JS.Set.new(JS.cat(clubXI():map(function(p) return p.num end), clubBench()))
		local want = (JS.arr({}, 0)):filter(function(n) return not prCache:has(JS.s(clubAb) .. "#" .. JS.s(n)) end)
		if not JS.t(JS.len(want)) or JS.t(Game.S_("#clubOv").hidden) then
			return
		end
		clubFillT = JS.setTimeout(function()
			if JS.t(Game.S_("#clubOv").hidden) then
				return
			end
			local n = JS.at(want, 0)
			local ok10, done10, val10 = pcall(function()
				clubPortrait(n)
			end)
			if not ok10 then
				local e = { message = done10 }
				prCache:set(JS.s(clubAb) .. "#" .. JS.s(n), "")
			end
			JS.document.querySelectorAll("#clubBody .pc[data-n=\"" .. JS.s(n) .. "\"] .ph"):forEach(function(ph)
				local u = prCache:get(JS.s(clubAb) .. "#" .. JS.s(n))
				ph.innerHTML = (if JS.t(u) then "<img alt=\"\" src=\"" .. JS.s(u) .. "\">" else "")
			end)
			clubFill()
		end, 20)
	end
	
	-- {k, need, sel:{cardIndex:count}}
	upgPanel = function(a, n, num)
		local u = Game.upgOf(clubAb, num)
		local o = Game.ovrFor(clubAb, num)
		local rc = JS.at(Game.RANK_COST, JS.or_(u.rk, 0))
		local rp = JS.or_(Game.draftInv.rp, 0)
		local k = Game.upgKey(clubAb, num)
		local tl = math.min(Game.TRAIN_MAX, JS.or_(u.tr, 0))
		local need = JS.at(Game.TRAIN_FIB, tl)
		local gk = Game.roleOfNum(a, n) == "GK"
		local stars = (JS.arr({ [0] = 0, 1, 2, 3, 4 }, 5)):map(function(i)
			return "<i class=\"" .. (if (i or NaN) < (JS.or_(u.rk, 0) or NaN) then "on" else "") .. "\">★</i>"
		end):join("") .. (if (o or NaN) >= 130 then "<i class=\"el\">★</i>" else "")
		local rank = JS.or_(u.rk, 0)
		local erp = JS.or_(Game.draftInv.erp, 0)
		local elite = o == 129 and (rank or NaN) >= 5
		-- only the elite rank is left
		local spare = trSpare(num)
		local have = spare:reduce(function(s2, x) return JS.add(s2, JS.or_(x.c.cnt, 1)) end, 0)
		local cd = Game.cardOf(num)
		local inLine = (if JS.t(cd) then JS.Object.values(Game.lineups):some(function(L) return JS.m.includes(JS.Object.values(L), num) end) else cd)
		local boosts = (if gk then JS.arr({ [0] = "Diving", "Rush", "High balls", "Throws" }, 4) else JS.arr({ [0] = "Stamina", "Speed", "Shooting", "Physical", "Defending" }, 5))
		local pick = ""
		if JS.t(trPick) and trPick.k == k then
			local tot = JS.Object.values(trPick.sel):reduce(function(s2, v) return JS.add(s2, v) end, 0)
			pick = "<div class=\"trPick\"><p class=\"sub\" style=\"margin:0 0 6px\">Pick <b>" .. JS.s(need) .. "</b> spare player" .. (if need == 1 then "" else "s") .. " to use up. They leave your club for good. <b>" .. JS.s(tot) .. "/" .. JS.s(need) .. "</b> picked.</p>\n      <div class=\"trList\">" .. spare:sort(function(x, y) return Game.cardOvr(x.num) - Game.cardOvr(y.num) end):map(function(x)
				local v = JS.or_(JS.at(trPick.sel, x.i), 0)
				local nm = Game.nmOf(x.c.a, x.c.n)
				return "<div class=\"trItem" .. (if JS.t(v) then " on" else "") .. "\"><span class=\"o\">" .. JS.s(Game.cardOvr(x.num)) .. "</span><span class=\"t\">" .. JS.s(Game.esc((if JS.t(nm) then nm else "#" .. JS.s(x.c.n)))) .. " <small>" .. JS.s(Game.esc(JS.orf(JS.orf(Game.bdoTag(x.c.a, x.c.n), function() return Game.clubOf(x.c.a).short end), function() return Game.clubOf(x.c.a).name end))) .. " · " .. JS.s(x.c.pos) .. (if (JS.or_(x.c.cnt, 1) or NaN) > 1 then " · you have " .. JS.s(x.c.cnt) else "") .. "</small></span>\n          <button type=\"button\" class=\"ibtn trM\" data-i=\"" .. JS.s(x.i) .. "\"" .. (if JS.t(v) then "" else " disabled") .. ">−</button><b>" .. JS.s(v) .. "</b><button type=\"button\" class=\"ibtn trP\" data-i=\"" .. JS.s(x.i) .. "\"" .. (if (v or NaN) >= (JS.or_(x.c.cnt, 1) or NaN) or (tot or NaN) >= (need or NaN) then " disabled" else "") .. ">+</button></div>"
			end):join("") .. "</div>\n      <div class=\"trBtns\"><button type=\"button\" class=\"ibtn\" id=\"trAuto\">Pick the lowest</button><button type=\"button\" class=\"ibtn\" id=\"trCancel\">Cancel</button><button type=\"button\" class=\"btn\" id=\"trGo\"" .. (if tot == need then "" else " disabled") .. ">Train to level " .. JS.s(tl + 1) .. "</button></div></div>"
		end
		return "<div class=\"upg\"><div class=\"upRow tr\"><div><b>Training</b> <span class=\"sub\">level " .. JS.s(tl) .. "/" .. JS.s(Game.TRAIN_MAX) .. "</span>\n        <div class=\"trBar\"><i style=\"width:" .. JS.m.toFixed(tl / Game.TRAIN_MAX * 100, 1) .. "%\"></i></div>\n        <div class=\"sub trBoost\">" .. (if JS.t(tl) then "+" .. JS.s(tl) .. " " .. boosts:join(", ") else "Boosts " .. JS.m.toLowerCase(boosts:join(", ")) .. " (not OVR)") .. "</div></div>\n      <button type=\"button\" class=\"ibtn\" id=\"upTrain\" data-k=\"" .. JS.s(k) .. "\" data-n=\"" .. JS.s(num) .. "\"" .. (if tl >= (Game.TRAIN_MAX or NaN) or (have or NaN) < (need or NaN) then " disabled" else "") .. ">" .. (if tl >= (Game.TRAIN_MAX or NaN) then "Fully trained" else "Train · uses " .. JS.s(need) .. " player" .. (if need == 1 then "" else "s")) .. "</button></div>\n    " .. (if tl < (Game.TRAIN_MAX or NaN) and (have or NaN) < (need or NaN) and not JS.t(pick) then "<p class=\"sub\" style=\"margin:-2px 0 0;font-size:12px\">You have " .. JS.s(have) .. " spare draft player" .. (if have == 1 then "" else "s") .. "; level " .. JS.s(tl + 1) .. " needs " .. JS.s(need) .. ".</p>" else "") .. JS.s(pick) .. "\n    <div class=\"upRow\"><div><b>Rank</b> <span class=\"sub\">" .. JS.s(JS.or_(u.rk, 0)) .. "/5</span><div class=\"upStars\">" .. stars .. "</div></div>\n      <button type=\"button\" class=\"ibtn" .. (if elite then " elite" else "") .. "\" id=\"upRank\" data-n=\"" .. JS.s(num) .. "\"" .. (if (o or NaN) >= 130 or (if elite then (erp or NaN) < (Game.ELITE_COST or NaN) else (rank or NaN) >= 5 or (rp or NaN) < (rc or NaN)) then " disabled" else "") .. ">" .. (if (o or NaN) >= 130 then "Max OVR" else (if elite then "Elite rank up to 130 · " .. JS.s(Game.ELITE_STAR) .. " " .. JS.s(Game.ELITE_COST) else (if (rank or NaN) >= 5 then "Max rank" else "Rank up +1 OVR · ⭐ " .. JS.s(rc)))) .. "</button></div>\n    " .. (if elite and (erp or NaN) < (Game.ELITE_COST or NaN) then "<p class=\"sub\" style=\"margin:-2px 0 0;font-size:12px\">You have " .. JS.s(erp) .. " " .. JS.s(Game.ELITE_STAR) .. " elite points. Win a World Cup, Champions League or League to get 100.</p>" else "") .. "\n    " .. (if JS.t(cd) and not JS.t(inLine) then "<button type=\"button\" class=\"ibtn\" id=\"upFeed\" data-n=\"" .. JS.s(num) .. "\">Convert this card into ⭐ " .. JS.s(JS.or_(JS.at(Game.RP_VAL, Game.cardBase(cd)), 20)) .. " rank-up points" .. (if (JS.or_(cd.cnt, 1) or NaN) > 1 then " (you have " .. JS.s(cd.cnt) .. ")" else "") .. "</button>" else "") .. JS.s((if JS.t(cd) then Game.sellBtn(num - 100) else "")) .. "</div>"
	end
	
	upgDo = function(kind, num)
		if JS.t(Game.Bank.on) then
			local m = Game.Bank.rank(num)
			if not JS.t(m) then
				return
			end
			clubMsg = m
			Game.sfx.kick(0.4)
			Game.renderClub()
			return
		end
		local k = Game.upgKey(clubAb, num)
		local u = (function()
			JS.put(Game.upg, k, (if JS.t(JS.at(Game.upg, k)) then JS.at(Game.upg, k) else { tr = 0, rk = 0 }))
			return JS.at(Game.upg, k)
		end)()
		local o = Game.ovrFor(clubAb, num)
		if kind == "rk" then
			if (o or NaN) >= 130 then
				return
			end
			if (JS.or_(u.rk, 0) or NaN) >= 5 then
				if o ~= 129 or (JS.or_(Game.draftInv.erp, 0) or NaN) < (Game.ELITE_COST or NaN) then
					return
				end
				Game.draftInv.erp -= Game.ELITE_COST
				u.el = 1
				clubMsg = "Elite rank up: OVR " .. JS.s(o) .. " → " .. JS.s(Game.ovrFor(clubAb, num)) .. "!"
			else
				local c = JS.at(Game.RANK_COST, JS.or_(u.rk, 0))
				if (JS.or_(Game.draftInv.rp, 0) or NaN) < (c or NaN) then
					return
				end
				Game.draftInv.rp -= c
				u.rk = JS.add(JS.or_(u.rk, 0), 1)
				clubMsg = "Ranked up to rank " .. JS.s(u.rk) .. ": OVR " .. JS.s(o) .. " → " .. JS.s(Game.ovrFor(clubAb, num)) .. "."
			end
		end
		Game.upgSave()
		Game.drSave()
		local ok11, done11, val11 = pcall(function()
			Game.sfx.init()
			Game.sfx.kick(0.4)
		end)
		Game.renderClub()
	end
	
	trConfirm = function()
		local P = trPick
		if not JS.t(P) then
			return
		end
		if JS.t(Game.Bank.on) then
			local m = Game.Bank.train(P.num, JS.Object.entries(P.sel):filter(function(_t13)
				local v = _t13[1]
				return (v or NaN) > 0
			end):flatMap(function(_t14)
				local i = _t14[0]
				local v = _t14[1]
				return JS.arr({ [0] = JS.num(i), v }, 2)
			end))
			if not JS.t(m) then
				return
			end
			trPick = nil
			clubMsg = m
			Game.sfx.kick(0.4)
			Game.renderClub()
			return
		end
		local u = (function()
			JS.put(Game.upg, P.k, (if JS.t(JS.at(Game.upg, P.k)) then JS.at(Game.upg, P.k) else { tr = 0, rk = 0 }))
			return JS.at(Game.upg, P.k)
		end)()
		local tl = math.min(Game.TRAIN_MAX, JS.or_(u.tr, 0))
		local need = JS.at(Game.TRAIN_FIB, tl)
		local tot = JS.Object.values(P.sel):reduce(function(s2, v) return JS.add(s2, v) end, 0)
		if tot ~= need or tl >= (Game.TRAIN_MAX or NaN) then
			return
		end
		for _, _t15 in JS.each(JS.Object.entries(P.sel)) do
			local i = _t15[0]
			local v = _t15[1]
			local c = JS.at(Game.draftInv.cards, JS.num(i))
			if not JS.t(c) or not JS.t(v) then
				continue
			end
			c.cnt = JS.or_(c.cnt, 1) - v
			if (c.cnt or NaN) <= 0 then
				c.cnt = 1
				c.gone = true
			end
		end
		u.tr = tl + 1
		Game.upgSave()
		Game.drSave()
		trPick = nil
		clubMsg = "Training level " .. JS.s(u.tr) .. ": +" .. JS.s(u.tr) .. " to every trained stat."
		local ok15, done15, val15 = pcall(function()
			Game.sfx.init()
			Game.sfx.kick(0.4)
		end)
		Game.renderClub()
	end
	
	clubReserves = function(used)
		local own = JS.arr({}, 0)
		for n = 1, 16 do
			if not used:has(n) then
				own:push(n)
			end
		end
		local cards = Game.draftInv.cards:map(function(c, i) return JS.add(100, i) end):filter(function(n) return not used:has(n) and not JS.t(Game.cardOf(n).gone) end):sort(function(x, y) return Game.ovrFor(clubAb, y) - Game.ovrFor(clubAb, x) end)
		return JS.cat(own, cards)
	end
	
	clubTap = function(k)
		local T, F, xi, dOf, d1, d2, n1, n2, gk1, gk2, L, lab
		if k == "big" then
			return
		end
		Game.sellReset()
		clubChg = false
		trPick = nil
		if not JS.t(clubSel) or clubSel == k then
			clubSel = (if clubSel == k then nil else k)
			clubMsg = ""
			Game.renderClub()
			return
		end
		T = JS.at(Game.teams, 0)
		F = JS.at(Game.FORMATIONS, JS.at(Game.formIdx, 0))
		xi = clubXI()
		if JS.at(clubSel, 0) == "r" and JS.at(k, 0) == "r" then
			clubSel = k
			clubMsg = ""
			Game.renderClub()
			return
		end
		dOf = function(key)
			return (if JS.at(key, 0) == "x" then Game.slotNum(T, F, JS.at(xi, JS.num(JS.at(JS.m.split(key, ":"), 1))).f) else 12 + JS.num(JS.at(JS.m.split(key, ":"), 1)))
		end
		d1 = nil
		d2 = nil
		n1 = nil
		n2 = nil
		if JS.at(clubSel, 0) == "r" or JS.at(k, 0) == "r" then
			local rk = (if JS.at(clubSel, 0) == "r" then clubSel else k)
			local sk = (if rk == clubSel then k else clubSel)
			n1 = JS.num(JS.at(JS.m.split(rk, ":"), 1))
			d2 = dOf(sk)
			n2 = Game.luNum(clubAb, d2)
			d1 = nil
		else
			d1 = dOf(clubSel)
			d2 = dOf(k)
			n1 = Game.luNum(clubAb, d1)
			n2 = Game.luNum(clubAb, d2)
		end
		gk1 = Game.roleOfNum(clubAb, n1) == "GK" or d1 == 1
		gk2 = Game.roleOfNum(clubAb, n2) == "GK" or d2 == 1
		if gk1 ~= gk2 or d1 == nil and (d2 == 1) ~= (Game.roleOfNum(clubAb, n1) == "GK") then
			clubMsg = "Keepers can only swap with keepers."
			clubSel = k
			Game.renderClub()
			return
		end
		L = (function()
			JS.put(Game.lineups, clubAb, JS.or_(JS.at(Game.lineups, clubAb), {}))
			return JS.at(Game.lineups, clubAb)
		end)()
		if d1 ~= nil then
			JS.put(L, d1, n2)
		end
		JS.put(L, d2, n1)
		for _, key in JS.each(JS.Object.keys(L)) do
			if JS.num(key) == JS.at(L, key) then
				L[JS.key(key)] = nil
			end
		end
		if not JS.t(JS.len(JS.Object.keys(L))) then
			Game.lineups[JS.key(clubAb)] = nil
		end
		Game.luSave()
		clubSel = nil
		lab = function(n)
			local nm = nameOfN(clubAb, n)
			return (if JS.t(nm) then nm else "#" .. JS.s(Game.shirtN(n)) .. (if JS.t(Game.cardOf(n)) then " " .. JS.s(JS.or_(Game.clubOf(Game.cardOf(n).a).short, "")) else ""))
		end
		clubMsg = "Swapped " .. JS.s(lab(n1)) .. " and " .. JS.s(lab(n2)) .. "."
		Game.applyFormation(0)
		Game.renderClub()
	end
	
	-- ----- Rank-ups and training as the server does them (added to modes/my-club.js) -----
	Game.bankRank = function(num)
		if not JS.t(bankHas(num)) then
			return false
		end
		clubAb = Game.draftInv.myClub
		clubMsg = ""
		upgDo("rk", num)
		return clubMsg
	end
	
	-- sel: [card, how many, card, how many, …]
	Game.bankTrain = function(num, sel)
		if not JS.t(bankHas(num)) then
			return false
		end
		clubAb = Game.draftInv.myClub
		local S = {}
		do
			local i = 0
			local _t17 = false
			while true do
				if _t17 then
					i += 2
				end
				_t17 = true
				if not (JS.add(i, 1) < (JS.len(sel) or NaN)) then break end
				local c = JS.at(sel, i)
				local v = JS.at(sel, JS.add(i, 1))
				if not JS.t(Game.isCard(c)) or c == num - 100 or JS.t(Game.isBusy(c)) or JS.t(JS.at(S, c)) then
					return false
				end
				if not JS.Number.isInteger(v) or (v or NaN) < 1 or (v or NaN) > (JS.or_(JS.at(Game.draftInv.cards, c).cnt, 1) or NaN) then
					return false
				end
				JS.put(S, c, v)
			end
		end
		clubMsg = ""
		trPick = { k = Game.upgKey(clubAb, num), num = num, sel = S }
		trConfirm()
		trPick = nil
		return clubMsg
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.BENCH_POS = JS.ordered({ [12] = "CB", [13] = "LB", [14] = "CM", [15] = "CM", [16] = "ST" }, { 12, 13, 14, 15, 16 })
		Game.tierOf = function(o)
			return (if (o or NaN) >= 130 then "icon" else (if (o or NaN) >= 125 then "elite" else (if (o or NaN) >= 119 then "gold" else (if (o or NaN) >= 110 then "silver" else "bronze"))))
		end
		pr = nil
		prCache = JS.Map.new()
		Game.whenReal(function()
			prCache:clear()
			if not JS.t(Game.S_("#clubOv").hidden) and JS.t(Game.draftInv.myClub) then
				Game.renderClub()
			end
		end)
		PR_W = 210
		PR_H = 252
		clubAb = nil
		clubSel = nil
		clubSaved = nil
		clubMsg = ""
		clubChg = false
		faceKey = function(a, n) return "card " .. JS.s(a) .. "#" .. JS.s(n) end
		CARDS = "" .. "cards/"
		Game.cardFile = function(a, n) return JS.s(a) .. "-" .. JS.s(n) .. ".webp" end
		ready = {}
		cardsLoaded = Game.fetch(CARDS .. "index.json?v=" .. JS.s(Game.FACE_VERSION))["then"](function(r) return (if JS.t(r.ok) then r.json() else nil) end)["then"](function(j)
			if JS.t(j) and j.version == Game.FACE_VERSION then
				ready = j.players
			end
		end).catch(function() end)
		readyFace = function(a, n)
			return (if ready[JS.s(a) .. "#" .. JS.s(n)] == JS.or_(Game.nmOf(a, n), "") then CARDS .. JS.s(Game.cardFile(a, n)) .. "?v=" .. JS.s(Game.FACE_VERSION) else "")
		end
		Game.cardFace = function(a, n) return JS.orf(prCache:get(faceKey(a, n)), function() return readyFace(a, n) end) end
		Game.addEventListener("error", function(e)
			local im = e.target
			local k = (if JS.t(im) and JS.t(im.dataset) then im.dataset.ready else (if JS.t(im) then im.dataset else im))
			if not JS.t(k) then
				return
			end
			ready[JS.key(k)] = nil
			im.dataset.ready = nil
			im.dataset.face = k
			Game.fillFaces()
		end, true)
		kitOf = {}
		faceT = nil
		FACE_WORK = 45
		FACE_WAIT = 500
		cardsLoaded["then"](function() return Game.whenReal(Game.fillFaces) end)
		nameOfN = function(abbr, num) return Game.nmOf(Game.srcA(abbr, num), Game.srcN(num)) end
		clubFillT = nil
		clubShirts = {}
		trPick = nil
		trSpare = function(exNum)
			return Game.draftInv.cards:map(function(c, i) return { c = c, i = i, num = JS.add(100, i) } end):filter(function(x)
				return not JS.t(x.c.gone) and x.num ~= exNum and not JS.Object.values(Game.lineups):some(function(L) return JS.m.includes(JS.Object.values(L), x.num) end)
			end)
		end
		bankHas = function(num)
			return not not JS.t(Game.draftInv.myClub) and JS.Number.isInteger(num) and (if (num or NaN) >= 100 then Game.isCard(num - 100) else (num or NaN) >= 1 and (num or NaN) <= 16)
		end
	end
end
