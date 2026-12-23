-- Made from src/players/looks.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local L_SKIN, L_HAIR, L_BEARD, L_CM, plainName, slotLooks, nameLooks, lastLooks, readLook, L_STYLE, headStrip, EXTRAS
	local extraGeo, NUM_CUT, realLook, setExtras, LOOKS, BALD, TAN, LIGHT, TEC_LOOK, numLook, lookFor0
	-- A player with a known name looks like that player: skin, hair, beard, height and extras come from data/player-looks.js.
	-- It follows the name shown in the game, so typing "Messi" for any shirt number gives that player Messi's look.
	-- the height of the 3D model at its normal size
	-- 'RMA#7' → look
	-- 'c ronaldo' → look
	-- 'ronaldo' → look, for full names typed in the names editor
	readLook = function(code)
		local m = (JS.regex("^([1-7])([a-z])([a-z0])([0-3MG]) (\\d{3})([BGHK]*)$", "")).exec(code)
		if not JS.t(m) then
			return nil
		end
		local sk = m[1]
		local hc = m[2]
		local st = m[3]
		local bd = m[4]
		local ht = m[5]
		local ex = m[6]
		return {
			named = code,
			tone = JS.num(sk),
			hairKey = hc,
			skin = L_SKIN[JS.key(sk)],
			hair = L_HAIR[JS.key(hc)],
			st = st,
			beard = JS.or_(L_BEARD[JS.key(bd)], 0),
			mou = bd == "M",
			goat = bd == "G",
			blue = JS.num(sk) < 3 and JS.m.includes("lywr", hc),
			cm = JS.num(ht),
			height = JS.num(ht) / L_CM,
			band = JS.m.includes(ex, "B"),
			goggles = JS.m.includes(ex, "G"),
			guard = JS.m.includes(ex, "H"),
			mask = JS.m.includes(ex, "K"),
		}
	end
	
	Game.namedLook = function(a, n)
		local nm = ""
		local ok0, done0, val0 = pcall(function()
			nm = Game.nmOf(a, n)
		end)
		-- the names aren't loaded yet while the game starts
		if not JS.t(nm) then
			return nil
		end
		if nm == JS.or_(Game.DEFAULT_NAMES[JS.key(a)], {})[JS.key(n)] then
			return JS.or_(slotLooks[JS.s(a) .. "#" .. JS.s(n)], nil)
		end
		local k = plainName(nm)
		local al = (if JS.t(JS.Object.hasOwn(Game.LOOK_ALIAS, k)) then plainName(Game.LOOK_ALIAS[JS.key(k)]) else k)
		return JS.or_((if JS.t(nameLooks[JS.key(al)]) then nameLooks[JS.key(al)] else JS.m.includes(k, " ") and lastLooks[JS.key(JS.m.split(k, " "):pop())]), nil)
	end
	
	-- hairstyle letter → hair shape, plus what hangs at the back
	-- headband, goggles and head guard: strips of the head shape, a little bigger. Made the first time a player needs one
	-- what the real head needs to know about a look (looks made for a shirt number have fewer details)
	realLook = function(V, kind, p)
		if JS.t(V) and JS.t(V.named) then
			return JS.arr({ [0] = JS.Object.assign({}, V, { st = kind.st, hair = V.hairCol }), V.id }, 2)
		end
		local L = p.lk
		local skin = (if JS.t(V) then V.skin else L.skin)
		local hair = (if JS.t(V) then V.hairCol else L.orig.hairCol)
		local hs = (if JS.t(V) then V.st else L.orig.style)
		local st = (if JS.t(V) and JS.t(V.mullet) then "m" else (if JS.t(V) and JS.t(V.pony) then "p" else (if JS.t(kind) and JS.t(NUM_CUT[JS.key(kind.style)]) then (if JS.t(kind) then NUM_CUT[JS.key(kind.style)] else kind) else (if hs == BALD then "0" else ("suzqcnz")[math.max(0, JS.m.indexOf(Game.HAIR, hs))]))))
		local tone = 1
		for i = 2, 7 do
			if (Game.cdist(skin, L_SKIN[i]) or NaN) < (Game.cdist(skin, L_SKIN[JS.key(tone)]) or NaN) then
				tone = i
			end
		end
		local beard = (if JS.t(V) then V.beard else L.orig.beard)
		return JS.arr({ [0] = {
			named = (JS.arr({ [0] = skin, hair, st, beard }, 4)):join("."),
			tone = tone,
			skin = skin,
			hair = hair,
			hairKey = "k",
			st = st,
			beard = beard,
		}, JS.s(Game.idA(p)) .. "#" .. JS.s(Game.idN(p)) }, 2)
	end
	
	setExtras = function(L, V)
		L.extra = JS.or_(L.extra, {})
		for _, k in JS.each(JS.Object.keys(EXTRAS)) do
			local on = not not (JS.t(V) and JS.t(V[JS.key(k)]))
			if on and not JS.t(L.extra[JS.key(k)]) then
				JS.put(L.extra, k, (function()
					JS.put(extraGeo, k, (if JS.t(extraGeo[JS.key(k)]) then extraGeo[JS.key(k)] else EXTRAS[JS.key(k)]()))
					return extraGeo[JS.key(k)]
				end)():map(function(_t2)
					local geo = _t2[0]
					local col = _t2[1]
					local op = _t2[2]
					local m = Game.THREE.MeshStandardMaterial.new({ color = col, roughness = 0.6, side = Game.THREE.DoubleSide })
					m.color.convertSRGBToLinear()
					m.userData.lin = true
					if JS.t(op) then
						m.transparent = true
						m.opacity = op
						m.roughness = 0.1
					end
					local o = Game.THREE.Mesh.new(geo, m)
					L.head:add(o)
					return o
				end))
			end
			if JS.t(L.extra[JS.key(k)]) then
				for _, o in JS.each(L.extra[JS.key(k)]) do
					o.visible = on
				end
			end
		end
	end
	
	-- Numbers 7, 10 and 11 on every team wear short black hair and are clean-shaven; everyone else keeps their own look
	-- Set looks: 'star' = short black hair, clean-shaven, light skin; 'pony' = blonde hair tied back in a ponytail, light skin
	-- a fully shaved head: no hair shell and no hair painted on the scalp
	-- Per-team looks. Objects describe a custom look: style (bald/buzz/bun/short), hair colour, skin, beard, ponytail length.
	numLook = function(a, n)
		local r, ST
		r = function(k)
			local h = 2166136261
			for _, ch in JS.each(JS.s(a) .. "#" .. JS.s(n) .. "#" .. JS.s(k)) do
				h = JS.imul(JS.bxor(h, JS.m.charCodeAt(ch, 0)), 16777619)
			end
			h = JS.bxor(h, JS.ushr(h, 15))
			h = JS.imul(h, 2246822507)
			h = JS.bxor(h, JS.ushr(h, 13))
			return JS.ushr(h, 0) / 4294967296
		end
		ST = JS.arr({ [0] = "short", "buzz", "full", "short", "buzz", "full", "short" }, 7)
		return {
			style = ST[math.floor(r(1) * JS.len(ST))],
			hair = Game.hairCols[math.floor(r(2) * JS.len(Game.hairCols))],
			skin = Game.skinTones[math.floor(r(3) * JS.len(Game.skinTones))],
			noBeard = true,
		}
	end
	
	Game.lookFor = function(T, p)
		do
			local c = Game.cardOf(p.num)
			if JS.t(c) then
				return Game.lookFor({ abbr = c.a, players = JS.arr({}, 0) }, { num = c.n, role = p.role })
			end
		end
		local own = Game.namedLook(T.abbr, p.num)
		if JS.t(own) then
			return own
		end
		local k = lookFor0(T, p)
		if k == "orig" or k == nil then
			return numLook(T.abbr, p.num)
		end
		if JS.typeof(k) == "object" and not JS.t(k.style) and not JS.t(k.from) and not JS.t(k.bun) then
			return JS.Object.assign({}, numLook(T.abbr, p.num), k)
		end
		return k
	end
	
	lookFor0 = function(T, p)
		-- Bayern's and Germany's keeper: orange-blonde mullet, light skin, clean-shaven
		if (T.abbr == "BAY" or T.abbr == "GER") and p.num == 1 then
			return { style = "short", skin = LIGHT, hair = 0xe0883a, noBeard = true, mullet = true }
		end
		local a = T.abbr
		local n = p.num
		local k = "orig"
		if a == "TEC" then
			if p.role == "GK" then
				return { style = "short", skin = LIGHT, hair = 0x0c0b0a, beard = 0.2 }
			end
			local src = TEC_LOOK[JS.key(n)]
			return (if JS.t(src) then Game.lookFor({ abbr = src[0], players = T.players }, { num = src[1], role = p.role }) else "orig")
		end
		if p.role ~= "GK" then
			if a == "MCI" and n == 4 then
				k = "pony"
			elseif a == "MCI" and n == 9 then
				k = {
					from = T.players:find(function(q) return q.num == 4 end),
					bun = true,
					shortPony = true,
					noBeard = true,
					hair = 0xc28f35,
					skin = LIGHT,
				}
			elseif a == "BRA" and n == 9 then
				k = "bald"
			elseif a == "BRA" and n == 10 then
				k = { style = "bun", longPony = true }
			elseif a == "FRA" and n == 10 then
				k = { style = "bald", skin = LIGHT }
			elseif a == "RMA" and n == 10 or a == "PSG" and n == 7 then
				k = { style = "short", hair = 0x0c0b0a, noBeard = true, skin = 0x5a3a28 }
			elseif a == "FRA" and n == 9 then
				k = { style = "buzz", hair = 0x0c0b0a, skin = 0x8a5a3c }
			elseif a == "SWE" and n == 10 then
				k = { style = "bun", smallBun = true, skin = LIGHT, hair = 0x0c0b0a }
			elseif a == "NOR" and n == 9 then
				k = { style = "full", halfPony = true, skin = LIGHT, hair = 0xc28f35 }
			elseif JS.m.includes(JS.arr({ [0] = 7, 10, 11 }, 3), n) then
				k = "star"
			end
		end
		if a == "BRA" then
			-- everyone on Brazil has a tan skin tone and black hair
			if k == "star" then
				k = { style = "short", hair = 0x0c0b0a, noBeard = true, skin = TAN }
			elseif k == "bald" then
				k = { style = "bald", skin = TAN }
			elseif JS.typeof(k) == "object" then
				k = JS.Object.assign({}, k, { skin = TAN, hair = 0x0c0b0a })
			else
				k = { skin = TAN, hair = 0x0c0b0a }
			end
		end
		return k
	end
	
	-- Everyone stands at his real height
	Game.heightOf = function(p)
		if not JS.t(p) or not JS.t(p.T) then
			return 1
		end
		local L = Game.namedLook(Game.idA(p), Game.idN(p))
		return (if JS.t(L) then L.height else 1)
	end
	
	Game.setLook = function(p, kind)
		local L = p.lk
		if not JS.t(L) then
			return
		end
		if JS.t(p.mesh) then
			p.mesh.scale:setScalar(Game.heightOf(p))
		end
		if kind == true then
			kind = "star"
		elseif not JS.t(kind) or JS.typeof(kind) == "object" and kind.from ~= nil and not (JS.t(kind.from) and JS.t(kind.from.lk)) then
			kind = "orig"
		end
		local V = nil
		local key = kind
		if JS.typeof(kind) == "object" and JS.t(kind.named) then
			local long = kind.st == "m" or kind.st == "t"
			V = JS.Object.assign({}, kind, { hairCol = kind.hair, st = L_STYLE()[JS.key(kind.st)], pony = long or kind.st == "p", mullet = long })
			key = "n:" .. JS.s(kind.named)
		elseif JS.typeof(kind) == "object" then
			local S = JS.or_((if JS.t(kind.from) then kind.from.lk else kind.from), L)
			local ST = { bald = BALD, buzz = Game.HAIR[2], bun = Game.HAIR[5], short = Game.HAIR[1], full = Game.HAIR[0] }
			V = {
				hairCol = (if kind.hair ~= nil then kind.hair else S.orig.hairCol),
				st = (if JS.t(kind.style) then ST[JS.key(kind.style)] else (if JS.t(kind.bun) then Game.HAIR[5] else S.orig.style)),
				beard = (if JS.t(kind.noBeard) then 0 else (if kind.beard ~= nil then kind.beard else S.orig.beard)),
				skin = (if kind.skin ~= nil then kind.skin else S.skin),
				pony = not not (JS.t(kind.shortPony) or JS.t(kind.longPony) or JS.t(kind.halfPony) or JS.t(kind.mullet)),
				mullet = not not JS.t(kind.mullet),
				short = not not JS.t(kind.shortPony),
				long = not not JS.t(kind.longPony),
				half = not not JS.t(kind.halfPony),
				bigBun = not not JS.t(kind.bigBun),
				smallBun = not not JS.t(kind.smallBun),
			}
			key = "o:" .. (JS.arr({ [0] = (if JS.t(kind.from) then JS.m.indexOf(Game.all, kind.from) else -1), JS.or_(kind.style, ""), (if JS.t(kind.bun) then 1 else 0), (if JS.t(kind.shortPony) then 1 else 0), (if JS.t(kind.longPony) then 1 else 0), (if JS.t(kind.halfPony) then 1 else 0), (if JS.t(kind.bigBun) then 1 else 0), (if JS.t(kind.smallBun) then 1 else 0), (if JS.t(kind.mullet) then 1 else 0), (if JS.t(kind.noBeard) then 1 else 0), (if kind.hair ~= nil then kind.hair else ""), (if kind.skin ~= nil then kind.skin else "") }, 12)):join(",")
		elseif kind == "bald" then
			V = { hairCol = L.orig.hairCol, st = BALD, beard = L.orig.beard, skin = L.skin }
		elseif JS.t(LOOKS[JS.key(kind)]) then
			local D = LOOKS[JS.key(kind)]
			V = { hairCol = D.hairCol, st = Game.HAIR[JS.key(D.style)], beard = D.beard, skin = D.skin, pony = D.pony }
		end
		if JS.t(Game.realReady()) then
			key = "real " .. JS.s(key) .. JS.s((if JS.t(V) and JS.t(V.named) then V.id else (if JS.t(p.T) then Game.idA(p) + Game.idN(p) else "")))
		end
		if L.key == key then
			return
		end
		L.key = key
		local hc = (if JS.t(V) then V.hairCol else L.orig.hairCol)
		local st = (if JS.t(V) then V.st else L.orig.style)
		local bd = (if JS.t(V) then V.beard else L.orig.beard)
		local sk = (if JS.t(V) then V.skin else L.skin)
		L.skinM.color.setHex(sk).convertSRGBToLinear()
		L.skinM.userData.lin = true
		if JS.t(Game.realReady()) and JS.t(Game.wearHead(L, JS.unpack(realLook(V, kind, p)))) then
			setExtras(L, nil)
			-- real heads bring their own headband, goggles or mask
			return
		end
		if JS.t(L.faceM.map) then
			L.faceM.map.dispose()
		end
		L.faceM.map = Game.faceTexture(sk, hc, bd, st, JS.or_(V, {}))
		if JS.t(L.eyeM) then
			L.eyes = (if JS.t(L.eyes) then L.eyes else L.eyeM.map)
			L.eyeM.map = (if JS.t(V) and JS.t(V.named) then Game.irisTex((if JS.t(V.blue) then "#4f7da0" else "#3b2a1c")) else L.eyes)
			L.eyeM.needsUpdate = true
		end
		setExtras(L, V)
		L.faceM.needsUpdate = true
		local hm = L.hairMesh.material
		L.hairMesh.geometry = st.geo
		if JS.t(st.dens) then
			L.hairMesh.visible = false
		else
			if JS.t(hm.map) then
				hm.map.dispose()
			end
			hm.map = Game.hairTexture(st, hc)
			hm.color.setHex(0xffffff)
			hm.needsUpdate = true
			L.hairMesh.visible = true
		end
		L.bunMesh.visible = not not JS.t(st.bun) and not (JS.t(V) and JS.t(V.pony))
		L.bunMesh.scale:setScalar((if JS.t(V) and JS.t(V.bigBun) then 1.65 else (if JS.t(V) and JS.t(V.smallBun) then 0.68 else 1)))
		if JS.t(L.ponyMesh) then
			L.ponyMesh.visible = not not (JS.t(V) and JS.t(V.pony))
			L.ponyMesh.userData.mullet = not not (JS.t(V) and JS.t(V.mullet))
			if JS.t(V) and JS.t(V.mullet) then
				L.ponyMesh.scale:set(2.9, 1.18, 0.95)
			else
				L.ponyMesh.scale:set((if JS.t(V) and JS.t(V.half) then 0.85 else 1), (if JS.t(V) and JS.t(V.short) then 0.55 else (if JS.t(V) and JS.t(V.long) then 1.9 else (if JS.t(V) and JS.t(V.half) then 0.4 else 1))), (if JS.t(V) and JS.t(V.half) then 0.85 else 1))
			end
		end
		L.hairSolid.color.setHex(hc).convertSRGBToLinear()
		L.hairSolid.userData.lin = true
	end
	
	-- Captains: #7 for Man United, Real Madrid, Al Nassr and Juventus; #10 for Inter Miami, Barcelona and Santos; the keeper everywhere else
	Game.updateCaptains = function()
		for _, T in JS.each(Game.teams) do
			if JS.t(T.abbr) then
				for _, p in JS.each(T.players) do
					Game.setLook(p, Game.lookFor(T, p))
				end
			end
			local n = Game.CAPT[JS.key(T.abbr)]
			local cap = JS.orf((if JS.t(n) then T.players:find(function(p) return p.num == n end) else n), function() return T.players[0] end)
			for _, p in JS.each(T.players) do
				if JS.t(p.armband) then
					local on = p == cap
					p.armband.visible = on
					if on and JS.t(T.kitDef) then
						local sl = (if p.role == "GK" then T.gk else (if T.kitDef.sleeve ~= nil then T.kitDef.sleeve else T.kitDef.body))
						local best = 0xffd400
						local bd = -1
						for _, c in JS.each(JS.arr({ [0] = 0xffd400, 0xffffff, 0x1a1a1a }, 3)) do
							local d = Game.cdist(c, sl)
							if (d or NaN) > (bd or NaN) then
								bd = d
								best = c
							end
						end
						p.armband.material.color.setHex(best).convertSRGBToLinear()
						p.armband.material.userData.lin = true
					end
				end
			end
		end
	end
	
	-- runs once, after every module has its functions
	return function()
		L_SKIN = JS.arr({ [0] = 0, 0xdba58a, 0xcf9877, 0xc08863, 0xab7657, 0x946650, 0x7f5945, 0x674737 }, 8)
		L_HAIR = JS.ordered({
			k = 0x1d1815,
			d = 0x35241a,
			b = 0x553a26,
			l = 0x84663f,
			y = 0xb8965f,
			w = 0xd8c8a2,
			r = 0x8c4f2b,
			g = 0x9a9a98,
			e = 0x1f9a4a,
		}, { "k", "d", "b", "l", "y", "w", "r", "g", "e" })
		L_BEARD = JS.ordered({ [1] = 0.3, [2] = 0.65, [3] = 1 }, { 1, 2, 3 })
		L_CM = 181
		plainName = function(s)
			return JS.m.trim(JS.m.replace(JS.m.toLowerCase(JS.m.replace(JS.m.normalizeText(s), JS.regex("[\\u0300-\\u036f]", "g"), "")), JS.regex("[^a-z0-9]+", "g"), " "))
		end
		slotLooks = {}
		nameLooks = {}
		lastLooks = {}
		do
			local rows = JS.m.split(JS.m.trim(Game.LOOK_LIST), "\n"):map(function(l) return JS.m.split(l, ": ") end):map(function(_t3)
				local a = _t3[0]
				local l = _t3[1]
				return JS.arr({ [0] = a, (JS.m.split(l, ", ")) }, 2)
			end)
			local plays = JS.Object.fromEntries(JS.m.split(JS.m.trim(Game.STYLE_LIST), "\n"):map(function(l) return JS.m.split(l, ": ") end))
			for _, _t4 in JS.each(rows) do
				local a = _t4[0]
				local codes = _t4[1]
				codes:forEach(function(c, i)
					if JS.m.charAt(c, 0) == "=" then
						return
					end
					local L = readLook(c)
					local k = plainName(JS.or_(Game.DEFAULT_NAMES[JS.key(a)][JS.key(i + 1)], ""))
					L.id = Game.DEFAULT_NAMES[JS.key(a)][JS.key(i + 1)]
					if JS.t((if Game.STAR_LOOKS[JS.key(L.id)] ~= nil then Game.STAR_LOOKS[JS.key(L.id)].skin else nil)) then
						L.skin = Game.STAR_LOOKS[JS.key(L.id)].skin
					end
					if JS.t(Game.STAR_LOOKS[JS.key(L.id)]) and JS.t(Game.STAR_LOOKS[JS.key(L.id)].hair) then
						L.hair = Game.STAR_LOOKS[JS.key(L.id)].hair
					end
					L.play = JS.m.charAt(plays[JS.key(a)], i)
					L.asia = a == "JPN" or a == "KOR"
					slotLooks[JS.s(a) .. "#" .. JS.s(i + 1)] = L
					if not JS.t(nameLooks[JS.key(k)]) then
						JS.put(nameLooks, k, L)
					end
					local w = JS.m.split(k, " "):pop()
					if (JS.len(w) or NaN) > 4 and not JS.t(lastLooks[JS.key(w)]) then
						JS.put(lastLooks, w, L)
					end
				end)
			end
			for _, _t6 in JS.each(rows) do
				local a = _t6[0]
				local codes = _t6[1]
				codes:forEach(function(c, i)
					if JS.m.charAt(c, 0) == "=" then
						slotLooks[JS.s(a) .. "#" .. JS.s(i + 1)] = nameLooks[JS.key(plainName(JS.or_(JS.orf(JS.m.slice(c, 1), function() return Game.DEFAULT_NAMES[JS.key(a)][JS.key(i + 1)] end), "")))]
					end
				end)
			end
			for _, nm in JS.each(JS.Object.keys(Game.EXTRA_LOOKS)) do
				local _t7 = Game.EXTRA_LOOKS[JS.key(nm)]
				local code = _t7[0]
				local play = _t7[1]
				local L = JS.Object.assign(readLook(code), { id = nm, play = play, asia = false })
				if JS.t((if Game.STAR_LOOKS[JS.key(nm)] ~= nil then Game.STAR_LOOKS[JS.key(nm)].skin else nil)) then
					L.skin = Game.STAR_LOOKS[JS.key(nm)].skin
				end
				if JS.t(Game.STAR_LOOKS[JS.key(nm)]) and JS.t(Game.STAR_LOOKS[JS.key(nm)].hair) then
					L.hair = Game.STAR_LOOKS[JS.key(nm)].hair
				end
				JS.put(nameLooks, plainName(nm), L)
			end
			for _, _t9 in JS.each(Game.BDO_PLAYERS) do
				local n = _t9.n
				local name = _t9.name
				local look = _t9.look
				local play = _t9.play
				local k = plainName(name)
				if JS.t(look) then
					local L = JS.Object.assign(readLook(look), { id = name, play = play, asia = false })
					if JS.t((if Game.STAR_LOOKS[JS.key(name)] ~= nil then Game.STAR_LOOKS[JS.key(name)].skin else nil)) then
						L.skin = Game.STAR_LOOKS[JS.key(name)].skin
					end
					JS.put(nameLooks, k, JS.or_(nameLooks[JS.key(k)], L))
				end
				slotLooks[JS.s(Game.BDO.abbr) .. "#" .. JS.s(n)] = nameLooks[JS.key(k)]
			end
		end
		L_STYLE = function()
			return {
				[0] = BALD,
				z = Game.HAIR[6],
				u = Game.HAIR[2],
				s = Game.HAIR[1],
				f = Game.HAIR[0],
				q = Game.HAIR[3],
				c = Game.HAIR[4],
				a = Game.HAIR_X.afro,
				n = Game.HAIR[5],
				p = Game.HAIR[5],
				m = Game.HAIR_X.long,
				t = Game.HAIR_X.dreads,
				w = Game.HAIR_X.rows,
				h = Game.HAIR_X.hawk,
				v = Game.HAIR_X.recede,
				o = Game.HAIR_X.horse,
				i = Game.HAIR_X.patch,
			}
		end
		headStrip = function(y0, y1, s, ph0, ph)
			if ph0 == nil then ph0 = 0 end
			if ph == nil then ph = math.pi * 2 end
			return Game.warp(Game.THREE.SphereGeometry.new(1, 40, 8, ph0, ph, math.acos(y1), math.acos(y0) - math.acos(y1)), function(x, y, z) return Game.headShape(x, y, z):map(function(v) return v * s end) end)
		end
		EXTRAS = JS.ordered({
			band = function() return JS.arr({ [0] = JS.arr({ [0] = headStrip(0.33, 0.46, 1.15), 0xf2f2f2 }, 2) }, 1) end,
			goggles = function()
				return JS.arr({ [0] = JS.arr({ [0] = headStrip(-0.06, 0.2, 1.1, math.pi * 0.22, math.pi * 0.56), 0x2a1206, 0.72 }, 3), JS.arr({ [0] = headStrip(0.04, 0.1, 1.085), 0x111111 }, 2) }, 2)
			end,
			guard = function()
				return JS.arr({ [0] = JS.arr({ [0] = headStrip(0.42, 0.999, 1.1), 0x14161c }, 2), JS.arr({ [0] = headStrip(-0.05, 0.43, 1.1, math.pi * 0.86, math.pi * 1.28), 0x14161c }, 2) }, 2)
			end,
		}, { "band", "goggles", "guard" })
		extraGeo = {}
		NUM_CUT = JS.ordered({ bald = "0", buzz = "u", bun = "n", short = "s", full = "f" }, { "bald", "buzz", "bun", "short", "full" })
		Game.CAPM = Game.THREE.MeshStandardMaterial.new(JS.ordered({ color = 0xffd400, roughness = 0.6, side = Game.THREE.DoubleSide }, { "color", "roughness", "side" }))
		LOOKS = JS.ordered({
			star = JS.ordered({ hairCol = 0x0c0b0a, style = 1, beard = 0, skin = 0xeec3a0 }, { "hairCol", "style", "beard", "skin" }),
			pony = JS.ordered({ hairCol = 0xc28f35, style = 5, beard = 0, skin = 0xeec3a0, pony = true }, { "hairCol", "style", "beard", "skin", "pony" }),
		}, { "star", "pony" })
		BALD = JS.ordered({ base = 1, top = 0, lineF = 3, side = 3, back = 3, dens = 0.0001 }, { "base", "top", "lineF", "side", "back", "dens" })
		TAN = 0xc08a5c
		LIGHT = 0xeec3a0
		TEC_LOOK = JS.ordered({
			[7] = JS.arr({ [0] = "POR", 7 }, 2),
			[10] = JS.arr({ [0] = "ARG", 10 }, 2),
			[9] = JS.arr({ [0] = "MCI", 9 }, 2),
			[6] = JS.arr({ [0] = "BRA", 10 }, 2),
			[5] = JS.arr({ [0] = "FRA", 10 }, 2),
			[4] = JS.arr({ [0] = "MCI", 4 }, 2),
			[8] = JS.arr({ [0] = "SWE", 10 }, 2),
		}, { 7, 10, 9, 6, 5, 4, 8 })
		Game.CAPT = JS.ordered({ MUN = 7, RMA = 7, NAS = 7, JUV = 7, MIA = 10, BAR = 10, SAN = 10, MCI = 9, TEC = 7 }, { "MUN", "RMA", "NAS", "JUV", "MIA", "BAR", "SAN", "MCI", "TEC" })
		Game.whenReal(Game.updateCaptains)
	end
end
