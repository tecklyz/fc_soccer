-- Works out where everything on the page goes, from the website's own CSS. Knows blocks, text, flex, grid and tables.
return function(JS, DOM, rules, measure)
	local data = DOM.data
	local Layout = { safe = {} } -- safe: room kept free at the screen edges, for Roblox's own buttons
	local VW, VH = 1280, 720
	local INHERIT = {}
	for _, k in { "color", "font-size", "font-weight", "font-family", "font-style", "line-height", "letter-spacing", "text-align", "text-transform", "white-space", "visibility", "list-style", "pointer-events" } do INHERIT[k] = true end
	local BLOCK, INLINE = {}, {}
	for t in ("html body div p h1 h2 h3 h4 ul ol li section form dl dt dd header footer nav main details summary fieldset article"):gmatch("%S+") do BLOCK[t] = true end
	local UA = {
		b = { ["font-weight"] = "700" }, strong = { ["font-weight"] = "700" }, em = { ["font-style"] = "italic" }, small = { ["font-size"] = "0.83em" },
		h1 = { ["font-weight"] = "700", ["font-size"] = "2em" }, h2 = { ["font-weight"] = "700", ["font-size"] = "1.5em", ["margin-top"] = "0.83em", ["margin-bottom"] = "0.83em" },
		h3 = { ["font-weight"] = "700", ["font-size"] = "1.17em", ["margin-top"] = "1em", ["margin-bottom"] = "1em" },
		p = { ["margin-top"] = "1em", ["margin-bottom"] = "1em" }, ul = { ["margin-top"] = "1em", ["margin-bottom"] = "1em", ["padding-left"] = "40px" }, ol = { ["margin-top"] = "1em", ["margin-bottom"] = "1em", ["padding-left"] = "40px" },
		th = { ["font-weight"] = "700", ["text-align"] = "center", ["padding-top"] = "1px", ["padding-bottom"] = "1px", ["padding-left"] = "1px", ["padding-right"] = "1px" },
		td = { ["padding-top"] = "1px", ["padding-bottom"] = "1px", ["padding-left"] = "1px", ["padding-right"] = "1px" },
		button = { ["text-align"] = "center", ["box-sizing"] = "border-box", ["font-size"] = "13.3px", ["font-weight"] = "400", ["letter-spacing"] = "normal", ["text-transform"] = "none", ["line-height"] = "normal", ["padding-left"] = "6px", ["padding-right"] = "6px", color = "#000", ["background-color"] = "#efefef" },
		input = { ["box-sizing"] = "border-box", width = "170px", height = "34px" }, select = { ["box-sizing"] = "border-box", ["padding-left"] = "6px", ["padding-right"] = "22px" },
		dd = { ["margin-left"] = "40px" },
	}
	local DISPLAY = { button = "inline-block", input = "inline-block", select = "inline-block", img = "inline-block", canvas = "inline-block", svg = "none", textarea = "inline-block",
		table = "table", tr = "table-row", td = "table-cell", th = "table-cell", tbody = "table-group", thead = "table-group", caption = "block", script = "none", style = "none", option = "none", optgroup = "none" }

	-- ---------- which rules apply ----------
	local byKey, loose = {}, {}
	for _, r in rules do
		local selector, pseudo = r[1], nil
		local s = selector:match("^(.*)::?before$")
		if s then pseudo = "before" else
			s = selector:match("^(.*)::?after$")
			if s then pseudo = "after" end
		end
		local rule = { groups = DOM.compile(s or selector), weight = r[2], media = r[3], set = r[4], pseudo = pseudo }
		local steps = rule.groups[1]
		local lastStep = steps[#steps]
		local key = if lastStep.id then "#" .. lastStep.id elseif lastStep.classes[1] then "." .. lastStep.classes[1] else lastStep.tag
		if key then
			byKey[key] = byKey[key] or {}
			table.insert(byKey[key], rule)
		else
			table.insert(loose, rule)
		end
	end
	local mediaCache = {}
	local function media(q)
		if q == nil then return true end
		if mediaCache[q] == nil then
			local any = false
			for part in (q .. ","):gmatch("([^,]+),") do
				local ok = true
				local kind, v = part:match("%((%a+%-%a+):%s*(%d+)px%)")
				if kind == "max-width" then ok = VW <= tonumber(v) elseif kind == "max-height" then ok = VH <= tonumber(v) elseif kind == "min-width" then ok = VW >= tonumber(v)
				elseif part:find("portrait") then ok = VH > VW else ok = false end
				any = any or ok
			end
			mediaCache[q] = any
		end
		return mediaCache[q]
	end

	-- ---------- values ----------
	local function splitTop(s, sep)
		local out, depth, from = {}, 0, 1
		for i = 1, #s do
			local c = s:sub(i, i)
			if c == "(" then depth += 1 elseif c == ")" then depth -= 1 elseif c == sep and depth == 0 then
				if i > from then table.insert(out, s:sub(from, i - 1)) end
				from = i + 1
			end
		end
		if from <= #s then table.insert(out, s:sub(from)) end
		return out
	end
	Layout.split = splitTop
	local function vars(s, st)
		local guard = 0
		while s:find("var(", 1, true) and guard < 8 do
			guard += 1
			s = s:gsub("var(%b())", function(inner)
				local parts = splitTop(inner:sub(2, -2), ",")
				local v = st.vars[JS.m.trim(parts[1])]
				return v or (parts[2] and JS.m.trim(table.concat(parts, ",", 2))) or ""
			end)
		end
		return s
	end
	local px
	local function calc(s, st, base) -- sums and products, with brackets
		local i = 1
		local function skip() i = s:find("%S", i) or #s + 1 end
		local sum
		local function atom()
			skip()
			if s:sub(i, i) == "(" then
				i += 1
				local v = sum()
				skip()
				i += 1
				return v
			end
			local f = s:match("^%a+%b()", i)
			if f then
				i += #f
				return px(f, st, base) or 0
			end
			local n = s:match("^[+-]?[%d%.]+[%a%%]*", i)
			if not n then i = #s + 1 return 0 end
			i += #n
			return tonumber(n) or px(n, st, base) or 0
		end
		local function product()
			local v = atom()
			while true do
				skip()
				local o = s:sub(i, i)
				if o == "*" then i += 1 v *= atom() elseif o == "/" then i += 1 v /= atom() else return v end
			end
		end
		sum = function()
			local v = product()
			while true do
				skip()
				local o = s:sub(i, i)
				if o == "+" then i += 1 v += product() elseif o == "-" then i += 1 v -= product() else return v end
			end
		end
		return sum()
	end
	-- a length in pixels; nil for auto. base is what % means
	px = function(v, st, base)
		if v == nil or v == "auto" or v == "none" or v == "normal" or v == "" then return nil end
		if type(v) == "number" then return v end
		if v:find("var(", 1, true) then v = vars(v, st) end
		local n, unit = v:match("^%s*(-?[%d%.]+)([%a%%]*)%s*$")
		if n then
			n = tonumber(n)
			if unit == "px" or unit == "" then return n end
			if unit == "em" then return n * st.size end
			if unit == "rem" then return n * 16 end
			if unit == "%" then return if base then n / 100 * base else nil end
			if unit == "vw" then return n / 100 * VW end
			if unit == "vh" then return n / 100 * VH end
			if unit == "vmin" then return n / 100 * math.min(VW, VH) end
			if unit == "ch" then return n * st.size * 0.5 end
			return nil
		end
		local f, inner = v:match("^%s*([%a%-]+)(%b())%s*$")
		if not f then return nil end
		inner = inner:sub(2, -2)
		if f == "calc" then return calc(inner, st, base) end
		local p = splitTop(inner, ",")
		if f == "env" then
			local side = JS.m.trim(p[1])
			if Layout.safe[side] then return Layout.safe[side] end
			return px(p[2] or "0", st, base) or 0
		end
		local list = {}
		for _, x in p do
			local w = calc(x, st, base)
			if x:find("%%") and not base then w = math.huge end
			table.insert(list, w)
		end
		if f == "min" then return math.min(table.unpack(list)) end
		if f == "max" then return math.max(table.unpack(list)) end
		if f == "clamp" then return math.max(list[1], math.min(list[2], list[3])) end
		return nil
	end
	Layout.px = px
	local NAMED = { white = { 1, 1, 1, 1 }, black = { 0, 0, 0, 1 }, red = { 1, 0, 0, 1 }, transparent = { 0, 0, 0, 0 } }
	local colorCache = {}
	local function color(v, st)
		if v == nil or v == "none" then return nil end
		if v:find("var(", 1, true) then v = vars(v, st) end
		v = JS.m.trim(v)
		if v:lower() == "currentcolor" then return st.ink end
		if NAMED[v] then return NAMED[v] end
		if colorCache[v] then return colorCache[v] end
		local c
		local h = v:match("^#(%x+)$")
		if h then
			if #h <= 4 then h = h:gsub("%x", "%0%0") end
			c = { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255, if #h == 8 then tonumber(h:sub(7, 8), 16) / 255 else 1 }
		else
			local inside = v:match("^rgba?%((.*)%)$")
			if inside then
				local n = {}
				for x in inside:gmatch("[%d%.]+%%?") do table.insert(n, if x:sub(-1) == "%" then tonumber(x:sub(1, -2)) * 2.55 else tonumber(x)) end
				c = { (n[1] or 0) / 255, (n[2] or 0) / 255, (n[3] or 0) / 255, n[4] or 1 }
			end
		end
		colorCache[v] = c
		return c
	end
	Layout.color = color

	-- ---------- style of one element ----------
	local function compute(node, parent, pseudo)
		local d = data[node]
		local tag = d.tag
		local v = {}
		for k in INHERIT do v[k] = parent and parent.v[k] end
		if not pseudo then
			for k, x in UA[tag] or {} do v[k] = x end
		end
		local found = {}
		local function look(list)
			for _, r in list or {} do
				if r.pseudo == pseudo and media(r.media) and DOM.matches(node, r.groups) then table.insert(found, r) end
			end
		end
		if d.attrs.id then look(byKey["#" .. d.attrs.id]) end
		for c in d.class do look(byKey["." .. c]) end
		look(byKey[tag])
		look(loose)
		if pseudo and #found == 0 then return nil end
		table.sort(found, function(a, b) return a.weight < b.weight end)
		local st = { v = v, vars = if parent then parent.vars else {} }
		local own = false
		local function set(k, x)
			if k:sub(1, 2) == "--" then
				if not own then
					st.vars = table.clone(st.vars)
					own = true
				end
				st.vars[k] = x
			elseif x == "inherit" then
				v[k] = parent and parent.v[k]
			else
				v[k] = x
			end
		end
		for _, r in found do
			if r.weight < 1e9 then for k, x in r.set do set(k, x) end end
		end
		if not pseudo then
			for k, x in d.styleStore do
				if k:sub(1, 2) == "--" then set(k, x) else
					k = k:gsub("%u", function(c) return "-" .. c:lower() end)
					if k == "background" then
						v["background-image"] = if x:find("gradient") then x else "none"
						v["background-color"] = if x:find("gradient") then "transparent" else x
					elseif k == "border-color" then
						for _, side in { "top", "right", "bottom", "left" } do v["border-" .. side .. "-color"] = x end
					elseif k == "margin" or k == "padding" then
						for _, side in { "top", "right", "bottom", "left" } do v[k .. "-" .. side] = x end
					else
						v[k] = x
					end
				end
			end
		end
		for _, r in found do
			if r.weight >= 1e9 then for k, x in r.set do set(k, x) end end
		end
		st.size = if parent then parent.size else 14
		local size = v["font-size"]
		if size then st.size = px(size, st, st.size) or st.size end
		v["font-size"] = st.size
		local ls = v["letter-spacing"]
		if type(ls) == "string" then v["letter-spacing"] = px(ls, st) or 0 end
		local lh = v["line-height"]
		if type(lh) == "string" and lh ~= "normal" and not tonumber(lh) then v["line-height"] = (px(lh, st, st.size) or st.size * 1.2) .. "px" end
		st.ink = if parent then parent.ink else { 0, 0, 0, 1 }
		if v.color then st.ink = color(v.color, st) or st.ink end
		st.display = v.display or (if pseudo then "inline" else DISPLAY[tag] or (if BLOCK[tag] then "block" else "inline"))
		if d.props.hidden == true and not pseudo then st.display = "none" end
		st.pos = v.position or "static"
		if (st.pos == "absolute" or st.pos == "fixed") and (st.display == "inline" or st.display == "inline-block") then st.display = "block" end
		local fam = vars(tostring(v["font-family"] or ""), st)
		st.font = if fam:find("Saira") then "display" elseif fam:find("mono") then "mono" else "body"
		st.weight = tonumber(v["font-weight"]) or (if v["font-weight"] == "bold" then 700 else 400)
		return st
	end

	-- ---------- boxes ----------
	local function textBox(words, st) return { text = words, st = st, kids = {} } end
	local function build(node, parent)
		local d = data[node]
		if d.tag == "#text" then return textBox(d.text, parent) end
		local st = compute(node, parent)
		if st.display == "none" then return nil end
		local box = { node = node, st = st, kids = {}, tag = d.tag }
		local function extra(which)
			local ps = compute(node, st, which)
			if ps and ps.v.content and ps.display ~= "none" then
				local content = ps.v.content:match('^["\'](.*)["\']$') or ""
				local b = { st = ps, kids = {}, tag = "pseudo", pseudo = which, owner = node }
				if content ~= "" then table.insert(b.kids, textBox(content, ps)) end
				table.insert(box.kids, b)
			end
		end
		extra("before")
		if d.tag == "select" then
			local pickd = nil
			local function find(n)
				for _, c in data[n].children do
					if data[c].tag == "option" then
						local value = data[c].attrs.value or c.textContent
						if pickd == nil or value == d.props.value or (d.props.value == nil and data[c].attrs.selected) then pickd = c end
					elseif data[c].tag == "optgroup" then find(c) end
				end
			end
			find(node)
			table.insert(box.kids, textBox((pickd and pickd.textContent or "") .. " ▾", st))
		elseif d.tag == "input" then
			local shown = d.props.value or ""
			box.input = true
			if d.attrs.type == "range" or d.attrs.type == "checkbox" then box.control = d.attrs.type else box.placeholder = if shown == "" then d.attrs.placeholder or "" else shown end
		else
			for _, c in d.children do
				local shut = d.tag == "details" and not d.attrs.open and data[c].tag ~= "summary"
				local kid = not shut and build(c, st)
				if kid then table.insert(box.kids, kid) end
			end
		end
		extra("after")
		return box
	end

	local function edges(b, base)
		if b.edge and b.edgeBase == base then return end
		b.edgeBase = base
		local st, v = b.st, b.st.v
		local function n(k) return px(v[k], st, base) or 0 end
		b.m = { n("margin-top"), n("margin-right"), n("margin-bottom"), n("margin-left") }
		b.autoL, b.autoR = v["margin-left"] == "auto", v["margin-right"] == "auto"
		b.p = { n("padding-top"), n("padding-right"), n("padding-bottom"), n("padding-left") }
		b.bw = { n("border-top-width"), n("border-right-width"), n("border-bottom-width"), n("border-left-width") }
		b.edge = true
		b.ex, b.ey = b.p[2] + b.p[4] + b.bw[2] + b.bw[4], b.p[1] + b.p[3] + b.bw[1] + b.bw[3]
	end
	local function outer(st, v, extra) -- a CSS width as a full box width
		if v == nil then return nil end
		return if st.v["box-sizing"] == "border-box" then math.max(v, extra) else v + extra
	end
	local function isInline(b)
		return b.text ~= nil or b.st.display == "inline" or b.st.display == "inline-block" or b.st.display == "inline-grid" or b.st.display == "inline-flex"
	end
	local function flows(b) return b.text ~= nil or (b.st.pos ~= "absolute" and b.st.pos ~= "fixed") end
	local function shownText(b)
		local s, t = b.text, b.st.v["text-transform"]
		if t == "uppercase" then s = JS.m.toUpperCase(s) end
		return s
	end
	local function width(s, st)
		return measure(s, st.size, st.font, st.weight)
	end
	local function lineHeight(st)
		local lh = st.v["line-height"]
		if lh == nil or lh == "normal" then return st.size * 1.2 end
		local n = tonumber(lh)
		return if n then n * st.size else px(lh, st) or st.size * 1.2
	end

	local layout, content
	-- natural widths: smallest (longest word) and largest (no wrapping), of the whole box
	local function natural(b)
		if b.nat then return b.nat[1], b.nat[2] end
		local lo, hi = 0, 0
		if b.text then
			local s = shownText(b)
			hi = width(s, b.st)
			if b.st.v["white-space"] == "nowrap" then lo = hi else
				-- added up word by word, the way flow() places them, so a box as wide as its text never wraps it
				hi = 0
				for gap, w in s:gmatch("(%s*)(%S*)") do
					if gap ~= "" then hi += width(" ", b.st) end
					if w ~= "" then
						local one = width(w, b.st)
						lo = math.max(lo, one)
						hi += one
					end
				end
			end
			b.nat = { lo, hi }
			return lo, hi
		end
		edges(b, nil)
		local st = b.st
		local fixed = px(st.v.width, st)
		if fixed and b.tag ~= "table" then
			lo = outer(st, fixed, b.ex)
			hi = lo
		else
			local d = st.display
			local row = (d == "flex" or d == "inline-flex") and st.v["flex-direction"] ~= "column"
			local gap = px(st.v["column-gap"], st) or 0
			local grid = (d == "grid" or d == "inline-grid") and st.v["grid-template-columns"]
			if d == "table" then
				local cols = {}
				local function walk(x)
					for _, r in x.kids do
						if r.st.display == "table-row" then
							for i, c in r.kids do
								local a, z = natural(c)
								cols[i] = { math.max(cols[i] and cols[i][1] or 0, a), math.max(cols[i] and cols[i][2] or 0, z) }
							end
						elseif r.kids then walk(r) end
					end
				end
				walk(b)
				for _, c in cols do lo += c[1] hi += c[2] end
			elseif grid and grid ~= "1fr" then
				local tracks = splitTop(vars(grid, st), " ")
				local sizes, i = {}, 0
				for _, k in b.kids do
					if flows(k) and not (k.text and not k.text:find("%S")) then
						local a, z = natural(k)
						local at = i % #tracks + 1
						sizes[at] = { math.max(sizes[at] and sizes[at][1] or 0, a), math.max(sizes[at] and sizes[at][2] or 0, z) }
						i += 1
					end
				end
				for n, s in sizes do
					local f = px(tracks[n], st)
					lo += f or s[1]
					hi += f or s[2]
				end
				lo += gap * (#tracks - 1)
				hi += gap * (#tracks - 1)
			else
				local line = 0
				local n = 0
				for _, k in b.kids do
					if not flows(k) then continue end
					if k.text == nil then edges(k, nil) end
					local a, z = natural(k)
					local mm = if k.text then 0 else k.m[2] + k.m[4]
					a += mm
					z += mm
					if row then
						if k.text and not k.text:find("%S") then continue end
						n += 1
						hi += z
						if st.v["flex-wrap"] == "wrap" then lo = math.max(lo, a) else lo += a end
					elseif isInline(k) and d ~= "grid" and d ~= "flex" then
						line += z
						lo = math.max(lo, a)
						hi = math.max(hi, line)
					else
						line = 0
						lo, hi = math.max(lo, a), math.max(hi, z)
					end
				end
				if row and n > 1 then
					hi += gap * (n - 1)
					if st.v["flex-wrap"] ~= "wrap" then lo += gap * (n - 1) end
				end
			end
			lo += b.ex
			hi += b.ex
		end
		local ar = st.v["aspect-ratio"]
		if st.v["overflow-x"] and st.v["overflow-x"] ~= "visible" then lo = math.min(lo, b.ex) end
		local minw, maxw = outer(st, px(st.v["min-width"], st), b.ex), outer(st, px(st.v["max-width"], st), b.ex)
		if maxw then lo, hi = math.min(lo, maxw), math.min(hi, maxw) end
		if minw then lo, hi = math.max(lo, minw), math.max(hi, minw) end
		b.nat = { lo, hi }
		return lo, hi
	end

	-- text and small boxes flowing in lines; returns the height used
	local function flow(b, items, x0, y0, w)
		local lines, line, used = {}, {}, 0
		local align = b.st.v["text-align"]
		local function finish()
			while #line > 0 and line[#line].space do
				used -= line[#line].w
				table.remove(line)
			end
			table.insert(lines, { items = line, w = used })
			line, used = {}, 0
		end
		local function add(piece)
			if #line == 0 and piece.space then return end
			if used + piece.w > w + 0.5 and #line > 0 and not piece.stay then
				finish()
				if piece.space then return end
			end
			table.insert(line, piece)
			used += piece.w
		end
		local function walk(k, chain)
			if k.text then
				local nowrap = k.st.v["white-space"] == "nowrap"
				local s = shownText(k)
				if nowrap then
					add({ w = width(s, k.st), h = lineHeight(k.st), text = s, st = k.st, chain = chain })
				else
					for gap, word in s:gmatch("([ \n\t]*)([^ \n\t]*)") do
						if gap ~= "" then add({ w = width(" ", k.st), h = lineHeight(k.st), text = " ", space = true, st = k.st, chain = chain }) end
						if word ~= "" then add({ w = width(word, k.st), h = lineHeight(k.st), text = word, st = k.st, chain = chain }) end
					end
				end
			elseif k.tag == "br" then
				if #line == 0 then table.insert(line, { w = 0, h = lineHeight(b.st), text = "", st = b.st, chain = chain }) end
				finish()
			elseif not flows(k) then
				k.static = { x0, y0 }
			elseif k.st.display == "inline" then
				edges(k, w)
				k.runs = {}
				local before = k.m[4] + k.p[4] + k.bw[4]
				if before > 0 then add({ w = before, h = 0, pad = true, chain = chain, lead = k }) end
				for _, c in k.kids do
					local deeper = table.clone(chain)
					table.insert(deeper, k)
					walk(c, deeper)
				end
				local after = k.m[2] + k.p[2] + k.bw[2]
				if after > 0 then add({ w = after, h = 0, pad = true, stay = true, chain = chain }) end
			else
				edges(k, w)
				local _, hi = natural(k)
				local lo = k.nat[1]
				local wide = outer(k.st, px(k.st.v.width, k.st, w), k.ex) or math.clamp(w - k.m[2] - k.m[4], math.min(lo, hi), hi)
				layout(k, wide, w)
				add({ w = k.w + k.m[2] + k.m[4], h = k.h + k.m[1] + k.m[3], box = k })
			end
		end
		for _, k in items do walk(k, {}) end
		if #line > 0 then finish() end
		local y = y0
		for _, l in lines do
			local h = 0
			for _, p in l.items do h = math.max(h, p.h) end
			local x = x0
			if align == "center" then x += (w - l.w) / 2 elseif align == "right" then x += w - l.w end
			local run = nil
			for _, p in l.items do
				if p.box then
					p.box.x, p.box.y = x + p.box.m[4], y + (h - p.h) / 2 + p.box.m[1]
					run = nil
				elseif p.text then
					if run and run.st == p.st then
						run.text ..= p.text
						run.w += p.w
					elseif p.text ~= "" then
						run = { text = p.text, st = p.st, x = x, y = y + (h - p.h) / 2, w = p.w, h = p.h }
						b.texts = b.texts or {}
						table.insert(b.texts, run)
					end
					for _, owner in p.chain do
						local r = owner.runs[#owner.runs]
						if not r or r.line ~= l then
							r = { x = x, y = y + (h - p.h) / 2, w = 0, h = p.h, line = l }
							table.insert(owner.runs, r)
						end
						r.w = math.max(r.w, x + p.w - r.x)
					end
				else
					run = nil
				end
				x += p.w
			end
			y += h
		end
		return y - y0
	end

	local function real(b) -- children that take part in flex and grid
		local list = {}
		for _, k in b.kids do
			if k.text then
				if k.text:find("%S") then table.insert(list, { st = setmetatable({ display = "block", pos = "static", v = setmetatable({}, { __index = function(_, n) return if INHERIT[n] then k.st.v[n] else nil end }) }, { __index = k.st }), kids = { k }, tag = "anon", owner = b.node or b.owner }) end
			elseif flows(k) then
				table.insert(list, k)
			else
				k.static = { 0, 0 }
			end
		end
		local order = false
		for _, k in list do if k.st.v.order then order = true end end
		if order then
			local at = {}
			for i, k in list do at[k] = (tonumber(k.st.v.order) or 0) * 1000 + i end
			table.sort(list, function(a, c) return at[a] < at[c] end)
		end
		b.items = list
		return list
	end
	local function shift(how, free, count)
		if how == "center" then return free / 2, 0 end
		if how == "flex-end" or how == "end" then return free, 0 end
		if how == "space-between" and count > 1 then return 0, math.max(0, free) / (count - 1) end
		return 0, 0
	end
	local function fit(k, room, base) -- a width for something that isn't stretched
		edges(k, base)
		local own = outer(k.st, px(k.st.v.width, k.st, base), k.ex)
		if own then return own end
		local lo, hi = natural(k)
		return math.clamp(room, math.min(lo, hi), hi)
	end

	local function flex(b, x0, y0, w, h)
		local st = b.st
		local items = real(b)
		local column = st.v["flex-direction"] == "column"
		local gx, gy = px(st.v["column-gap"], st, w) or 0, px(st.v["row-gap"], st, w) or 0
		local align = st.v["align-items"] or "stretch"
		if column then
			local y, grow, tall = y0, 0, 0
			for i, k in items do
				edges(k, w)
				local a = k.st.v["align-self"] or align
				local room = w - k.m[2] - k.m[4]
				layout(k, if a == "stretch" and not px(k.st.v.width, k.st, w) then room else fit(k, room, w), w)
				k.x = x0 + k.m[4] + (if a == "center" then (room - k.w) / 2 elseif a == "flex-end" then room - k.w else 0)
				tall += k.h + k.m[1] + k.m[3] + (if i > 1 then gy else 0)
			end
			local extra = shift(st.v["justify-content"], (h or tall) - tall, #items)
			y += extra
			for _, k in items do
				k.y = y + k.m[1]
				y += k.h + k.m[1] + k.m[3] + gy
			end
			return tall
		end
		local lines, line, used = {}, {}, 0
		for _, k in items do
			edges(k, w)
			local basis = k.st.v["flex-basis"]
			local lo, hi = natural(k)
			local want = if basis and basis ~= "auto" then outer(k.st, px(basis, k.st, w) or 0, k.ex) else outer(k.st, px(k.st.v.width, k.st, w), k.ex) or hi
			local minw = px(k.st.v["min-width"], k.st, w)
			k.floor = if minw then outer(k.st, minw, k.ex) else math.min(lo, outer(k.st, px(k.st.v.width, k.st, w), k.ex) or lo)
			k.want = math.max(want, k.floor)
			local mm = k.m[2] + k.m[4]
			if st.v["flex-wrap"] == "wrap" and #line > 0 and used + gx + k.want + mm > w + 0.5 then
				table.insert(lines, line)
				line, used = {}, 0
			end
			used += k.want + mm + (if #line > 0 then gx else 0)
			table.insert(line, k)
		end
		if #line > 0 then table.insert(lines, line) end
		local y = y0
		for n, l in lines do
			local total, grow, shrink = gx * (#l - 1), 0, 0
			for _, k in l do
				total += k.want + k.m[2] + k.m[4]
				grow += tonumber(k.st.v["flex-grow"]) or 0
				shrink += (tonumber(k.st.v["flex-shrink"]) or 1) * k.want
			end
			local free = w - total
			for _, k in l do
				if free > 0 and grow > 0 then k.want += free * (tonumber(k.st.v["flex-grow"]) or 0) / grow
				elseif free < 0 and shrink > 0 then k.want = math.max(k.floor, k.want + free * (tonumber(k.st.v["flex-shrink"]) or 1) * k.want / shrink) end
			end
			local tall, sum = 0, gx * (#l - 1)
			local autos = 0
			for _, k in l do
				layout(k, k.want, w)
				tall = math.max(tall, k.h + k.m[1] + k.m[3])
				sum += k.w + k.m[2] + k.m[4]
				autos += (if k.autoL then 1 else 0) + (if k.autoR then 1 else 0)
			end
			if h and #lines == 1 then tall = math.max(tall, h) end
			local left = w - sum
			local start, between = shift(st.v["justify-content"], left, #l)
			if autos > 0 and left > 0 then start, between = 0, 0 end -- the auto margins take all the room
			local x = x0 + start
			for _, k in l do
				local a = k.st.v["align-self"] or align
				local room = tall - k.m[1] - k.m[3]
				if a == "stretch" and not k.st.v.height and not k.st.v["aspect-ratio"] then
					if room > k.h + 0.5 then layout(k, k.w, w, room) end
				end
				if k.autoL and left > 0 then x += left / autos end
				k.x = x + k.m[4]
				k.y = y + k.m[1] + (if a == "center" then (room - k.h) / 2 elseif a == "flex-end" or a == "end" or a == "baseline" then room - k.h else 0)
				x += k.w + k.m[2] + k.m[4] + gx + between
				if k.autoR and left > 0 then x += left / autos end
			end
			y += tall + (if n < #lines then gy else 0)
		end
		return y - y0
	end

	local function tracksOf(st, w, gap, count)
		local out = {}
		local source = vars(st.v["grid-template-columns"] or "", st)
		if source == "" or source == "none" then return { "auto" } end
		for _, t in splitTop(source, " ") do
			local inside = t:match("^repeat(%b())$")
			if inside then
				local p = splitTop(inside:sub(2, -2), ",")
				local track = JS.m.trim(table.concat(p, ",", 2))
				local n = tonumber(p[1])
				if not n then
					local least = px(JS.m.trim(splitTop(track:match("%((.*)%)") or track, ",")[1]), st, w) or 100
					n = math.max(1, math.floor((w + gap) / (least + gap)))
				end
				for _ = 1, n do for _, x in splitTop(track, " ") do table.insert(out, x) end end
			else
				table.insert(out, t)
			end
		end
		return out
	end
	local function grid(b, x0, y0, w, h)
		local st = b.st
		local items = real(b)
		local gx, gy = px(st.v["column-gap"], st, w) or 0, px(st.v["row-gap"], st, w) or 0
		local tracks = tracksOf(st, w, gx)
		local n = #tracks
		local rows, row, col = {}, {}, 1
		for _, k in items do
			local full = (k.st.v["grid-column"] or ""):gsub("%s", "") == "1/-1"
			if full and n > 1 then
				if #row > 0 then table.insert(rows, row) end
				table.insert(rows, { { k, 1, n } })
				row, col = {}, 1
			else
				table.insert(row, { k, col, 1 })
				col += 1
				if col > n then
					table.insert(rows, row)
					row, col = {}, 1
				end
			end
		end
		if #row > 0 then table.insert(rows, row) end
		-- column widths
		local sizes, fr, autos, left = {}, {}, {}, w - gx * (n - 1)
		for i, t in tracks do
			local lo, hi = 0, 0
			for _, r in rows do
				for _, cell in r do
					if cell[2] == i and cell[3] == 1 then
						edges(cell[1], nil)
						local a, z = natural(cell[1])
						local mm = cell[1].m[2] + cell[1].m[4]
						lo, hi = math.max(lo, a + mm), math.max(hi, z + mm)
					end
				end
			end
			local a, z = t:match("^minmax%((.-),%s*(.+)%)$")
			local least = if a then px(a, st, w) or 0 else nil
			local top = z or t
			local share = top:match("^([%d%.]+)fr$")
			if share then
				fr[i] = { tonumber(share), least or lo }
			else
				local f = px(top, st, w)
				if f and a then sizes[i] = math.clamp(left, least, f) elseif f then sizes[i] = f else autos[i] = { lo, hi } end
			end
			if sizes[i] then left -= sizes[i] end
		end
		local wantAll, leastAll, count = 0, 0, 0
		for _, a in autos do wantAll += a[2] leastAll += a[1] count += 1 end
		local least = 0
		for _, f in fr do least += f[2] end
		local room = math.max(leastAll, left - least)
		for i, a in autos do
			if wantAll <= room then
				sizes[i] = a[2] + (if next(fr) == nil and st.display == "grid" and (st.v["justify-content"] or "normal") == "normal" then (room - wantAll) / count else 0)
			else
				sizes[i] = a[1] + (a[2] - a[1]) * (if wantAll > leastAll then (room - leastAll) / (wantAll - leastAll) else 0)
			end
			left -= sizes[i]
		end
		local pending = table.clone(fr)
		while next(pending) do
			local sum, again = 0, false
			for _, f in pending do sum += f[1] end
			for i, f in pending do
				if left * f[1] / sum < f[2] then
					sizes[i] = f[2]
					left -= f[2]
					pending[i] = nil
					again = true
					break
				end
			end
			if not again then
				for i, f in pending do sizes[i] = math.max(0, left * f[1] / sum) end
				break
			end
		end
		local at, x = {}, 0
		for i = 1, n do
			at[i] = x
			x += sizes[i] + gx
		end
		local start = shift(st.v["justify-content"], w - (x - gx), n)
		local ai, ji = st.v["align-items"] or "stretch", st.v["justify-items"] or "stretch"
		local heights, total = {}, 0
		for r, cells in rows do
			local tall = 0
			for _, cell in cells do
				local k = cell[1]
				local cw = sizes[cell[2]]
				if cell[3] > 1 then cw = x - gx end
				edges(k, cw)
				local js = k.st.v["justify-self"] or ji
				local space = cw - k.m[2] - k.m[4]
				local own = px(k.st.v.width, k.st, cw)
				layout(k, if js == "stretch" and not own and not (k.autoL or k.autoR) then space else fit(k, space, cw), cw)
				local extra = space - k.w
				k.x = x0 + start + at[cell[2]] + k.m[4] + (if js == "center" or (k.autoL and k.autoR) then extra / 2 elseif js == "end" or js == "flex-end" or k.autoL then extra else 0)
				tall = math.max(tall, k.h + k.m[1] + k.m[3])
			end
			heights[r] = tall
			total += tall + (if r > 1 then gy else 0)
		end
		local spare = if h then h - total else 0
		local y = y0
		if spare > 0 then
			local ac = st.v["align-content"]
			if ac == "center" then y += spare / 2 elseif ac == nil or ac == "stretch" or ac == "normal" then
				for r in heights do heights[r] += spare / #rows end
			end
		end
		for r, cells in rows do
			for _, cell in cells do
				local k = cell[1]
				local a = k.st.v["align-self"] or ai
				local space = heights[r] - k.m[1] - k.m[3]
				if a == "stretch" and not k.st.v.height and not k.st.v["aspect-ratio"] and space > k.h + 0.5 then layout(k, k.w, k.w, space) end
				k.y = y + k.m[1] + (if a == "center" then (space - k.h) / 2 elseif a == "end" or a == "flex-end" then space - k.h else 0)
			end
			y += heights[r] + gy
		end
		return total
	end

	local function tableRows(b, x0, y0, w)
		local rows, y = {}, y0
		local function walk(x)
			for _, k in x.kids do
				if k.text then continue end
				if k.st.display == "table-row" then table.insert(rows, k) elseif k.tag == "caption" then
					edges(k, w)
					layout(k, w, w)
					k.x, k.y = x0, y
					y += k.h
					k.free = true
				else
					k.x, k.y, k.w, k.h = 0, 0, 0, 0
					edges(k, w)
					walk(k)
				end
			end
		end
		walk(b)
		local cols = {}
		for _, r in rows do
			local cells = {}
			for _, c in r.kids do if not c.text then table.insert(cells, c) end end
			r.cells = cells
			for i, c in cells do
				edges(c, nil)
				local a, z = natural(c)
				cols[i] = { math.max(cols[i] and cols[i][1] or 0, a), math.max(cols[i] and cols[i][2] or 0, z) }
			end
		end
		local lo, hi = 0, 0
		for _, c in cols do lo += c[1] hi += c[2] end
		local sizes = {}
		for i, c in cols do sizes[i] = if hi <= w then c[2] + (w - hi) * c[2] / math.max(hi, 1) else c[1] + (c[2] - c[1]) * math.max(0, w - lo) / math.max(hi - lo, 1) end
		for _, r in rows do
			edges(r, w)
			local tall, x = 0, x0
			for i, c in r.cells do
				layout(c, sizes[i], sizes[i])
				c.x = x
				x += sizes[i]
				tall = math.max(tall, c.h)
			end
			for _, c in r.cells do
				local move = (tall - c.h) / 2
				for _, t in c.texts or {} do t.y += move end
				for _, k in c.kids do if k.y then k.y += move end end
				c.h, c.y = tall, y
			end
			r.x, r.y, r.w, r.h = x0, y, w, tall
			r.flat = true
			y += tall
		end
		return y - y0
	end

	content = function(b, x0, y0, w, h)
		local d = b.st.display
		if d == "flex" or d == "inline-flex" then return flex(b, x0, y0, w, h) end
		if d == "grid" or d == "inline-grid" then return grid(b, x0, y0, w, h) end
		if d == "table" then return tableRows(b, x0, y0, w) end
		local y, run, below = y0, {}, 0
		local function lines()
			if #run == 0 then return end
			local solid = false
			for _, k in run do if not k.text or k.text:find("%S") then solid = true end end
			if solid then
				y += below
				below = 0
				y += flow(b, run, x0, y, w)
			end
			run = {}
		end
		for _, k in b.kids do
			if isInline(k) then
				table.insert(run, k)
			elseif not flows(k) then
				k.static = { x0, y }
			else
				lines()
				edges(k, w)
				local room = w - k.m[2] - k.m[4]
				local own = outer(k.st, px(k.st.v.width, k.st, w), k.ex)
				layout(k, own or (if k.st.display == "table" then math.min(room, natural(k) and k.nat[2]) else room), w)
				local first = y == y0 and b.p[1] + b.bw[1] == 0
				y += math.max(below, k.m[1])
				k.x = x0 + k.m[4] + (if k.autoL and k.autoR then math.max(0, (room - k.w) / 2) elseif k.autoL then math.max(0, room - k.w) else 0)
				k.y = y
				y += k.h
				below = k.m[3]
			end
		end
		lines()
		return y + below - y0
	end

	-- sizes a box whose full width is w; x and y inside are measured from its own corner
	layout = function(b, w, base, tall)
		edges(b, base)
		local st, v = b.st, b.st.v
		b.texts = nil
		local maxw, minw = outer(st, px(v["max-width"], st, base), b.ex), outer(st, px(v["min-width"], st, base), b.ex)
		if maxw then w = math.min(w, maxw) end
		if minw then w = math.max(w, minw) end
		w = math.max(w, b.ex)
		b.w = w
		local h = outer(st, px(v.height, st, b.parentH), b.ey) or tall
		if b.tag == "canvas" and not h then h = w * 0.5 end
		local a, c = (v["aspect-ratio"] or ""):match("^([%d%.]+)/?([%d%.]*)$")
		if a and not px(v.height, st) then h = w * (tonumber(c) or 1) / tonumber(a) end
		local maxh, minh = outer(st, px(v["max-height"], st, b.parentH), b.ey), outer(st, px(v["min-height"], st, b.parentH), b.ey)
		if h and minh then h = math.max(h, minh) end
		local x0, y0 = b.p[4] + b.bw[4], b.p[1] + b.bw[1]
		for _, k in b.kids do if k.st and not k.text then k.parentH = h and h - b.ey end end
		local target = h or minh
		local used = content(b, x0, y0, w - b.ex, if b.tag == "button" then nil else target and target - b.ey) + b.ey
		-- a button keeps its words in the middle
		if target and b.tag == "button" and target > used then
			local move = (target - used) / 2
			for _, t in b.texts or {} do t.y += move end
			for _, k in b.items or b.kids do if k.y then k.y += move end end
		end
		b.inner = used
		b.h = h or used
		if minh then b.h = math.max(b.h, minh) end
		if maxh then b.h = math.min(b.h, maxh) end
	end

	-- absolute and fixed boxes, once everything else has its place
	local function place(b, holder)
		local st = b.st
		if b.text then return end
		if st.pos ~= "static" or st.v.transform then holder = b end
		local function visit(k)
			if k.text then return end
			if not flows(k) then
				local fixed = k.st.pos == "fixed"
				local hw, hh = if fixed then VW else holder.w - holder.bw[2] - holder.bw[4], if fixed then VH else holder.h - holder.bw[1] - holder.bw[3]
				local ks, v = k.st, k.st.v
				edges(k, hw)
				local l, r, t, bo = px(v.left, ks, hw), px(v.right, ks, hw), px(v.top, ks, hh), px(v.bottom, ks, hh)
				k.parentH = hh
				local w = outer(ks, px(v.width, ks, hw), k.ex)
				if not w then
					if l and r then w = hw - l - r - k.m[2] - k.m[4] else w = fit(k, hw - (l or 0) - (r or 0), hw) end
				end
				local tall = if t and bo and not v.height then hh - t - bo - k.m[1] - k.m[3] else nil
				layout(k, w, hw, tall)
				local x = if l then l + k.m[4] elseif r then hw - r - k.w - k.m[2] else nil
				local y = if t then t + k.m[1] elseif bo then hh - bo - k.h - k.m[3] else nil
				k.out = { holder = if fixed then nil else holder, x = x, y = y, fixed = fixed }
				local static = k.static or { 0, 0 }
				k.x, k.y = x or static[1], y or static[2]
			end
			place(k, holder)
		end
		if b.items then
			local seen = {}
			for _, k in b.items do
				seen[k] = true
				visit(k)
			end
			for _, k in b.kids do if not seen[k] and not k.text and not flows(k) then visit(k) end end
		else
			for _, k in b.kids do visit(k) end
		end
	end

	-- ---------- what to draw, in order. Groups clip, scroll or stack above the rest ----------
	local function gradient(source, st)
		local best
		for _, layer in source:split(" ;; ") do
			layer = vars(layer, st)
			for kind, inside in layer:gmatch("(%a+%-?%a*)%-gradient(%b())") do
				local p = splitTop(inside:sub(2, -2), ",")
				local angle = 180
				local first = JS.m.trim(p[1])
				if first:match("^%-?[%d%.]+deg$") then angle = tonumber(first:match("^%-?[%d%.]+")) table.remove(p, 1)
				elseif first:find("^circle") or first:find("^ellipse") or first:find("^%d+%% %d+%%") or first:find("^to ") then table.remove(p, 1) end
				local stops = {}
				for i, s in p do
					local bits = splitTop(JS.m.trim(s), " ")
					local c = color(bits[1], st)
					if c then
						local at = bits[2] and bits[2]:match("^([%d%.]+)%%$")
						table.insert(stops, { if at then tonumber(at) / 100 else (i - 1) / math.max(#p - 1, 1), c })
					end
				end
				if #stops >= 2 then best = { kind = kind, angle = angle, stops = stops } end
			end
		end
		return best
	end
	local function visible(b)
		local st, v = b.st, b.st.v
		local bg = color(v["background-color"], st)
		local g = v["background-image"] and v["background-image"] ~= "none" and gradient(v["background-image"], st)
		local line, lineColor = 0, nil
		if b.bw and b.bw[1] > 0 and b.bw[2] > 0 and b.bw[3] > 0 then
			line, lineColor = b.bw[1], color(v["border-top-color"] or "currentcolor", st)
		end
		local shadow = v["box-shadow"]
		if shadow and line == 0 then
			local size, c = shadow:match("inset 0 0 0 ([%d%.]+)px (.+)$")
			if not size then size, c = shadow:match("^0 0 0 ([%d%.]+)px (.+)$") end
			if size then line, lineColor = tonumber(size), color(splitTop(c, ",")[1], st) end
		end
		local look = { bg = if bg and bg[4] > 0 then bg else nil, gradient = g or nil, line = line, lineColor = lineColor }
		if st.vars["--frame"] and g then -- a frame cut out of a coloured sheet
			look = { line = 3, lineColor = { 1, 1, 1, 1 }, lineGradient = g }
		end
		if tostring(v["background-image"]):find("ballon", 1, true) then look.trophy = true end
		if line == 0 and b.bw then
			for i, side in { "top", "right", "bottom", "left" } do
				if b.bw[i] > 0 then
					local c = color(v["border-" .. side .. "-color"] or "currentcolor", st)
					if c and c[4] > 0 then
						look.sides = look.sides or {}
						table.insert(look.sides, { side, b.bw[i], c })
					end
				end
			end
		end
		return look
	end

	local function emit(b, x, y, group, alpha, out)
		local st, v = b.st, b.st.v
		if v.visibility == "hidden" then return end
		alpha *= if v.animation and v.opacity == "0" then 1 else tonumber(v.opacity) or 1
		if b.flat then
			for _, c in b.cells do emit(c, x - b.x + c.x, y - b.y + c.y, group, alpha, out) end
			return
		end
		local transform = v.transform
		local w, h = b.w, b.h
		local spin
		if transform and transform ~= "none" then
			local tx, ty = transform:match("translate%(([^,]+),%s*([^%)]+)%)")
			tx = tx or transform:match("translateX%(([^%)]+)%)")
			ty = ty or transform:match("translateY%(([^%)]+)%)")
			if tx then x += px(tx, st, w) or 0 end
			if ty then y += px(ty, st, h) or 0 end
			local sx = transform:match("scaleX%(([%d%.]+)%)")
			if sx then w *= tonumber(sx) end
			spin = tonumber(transform:match("rotate%((%-?[%d%.]+)deg%)"))
		end
		local look = visible(b)
		local clip = v["overflow-y"] == "auto" or v["overflow-y"] == "hidden" or v["overflow-x"] == "hidden" or v["overflow-x"] == "auto"
		if b.tag == "body" or v["text-overflow"] == "ellipsis" then clip = false end -- long text is cut by its label; clipping would shave letters like y and g
		local scroll = v["overflow-y"] == "auto" and (b.inner or 0) > h + 1
		local z = tonumber(v["z-index"])
		local d = b.node and data[b.node]
		local click = d and (d.props.onclick ~= nil or (d.listeners.click and #d.listeners.click > 0) or d.tag == "select" or d.tag == "button" or d.tag == "input" or d.tag == "summary")
		local item
		local moving = v.animation ~= nil and v.animation ~= "none" and not v.animation:find("infinite")
		if look.bg or look.gradient or look.line > 0 or look.sides or moving or clip or click or z or b.input or (d and (d.tag == "img" or d.tag == "canvas")) then
			local r = v["border-radius"]
			item = {
				node = b.node or b.owner, part = b.pseudo or "box", x = x - group.ox, y = y - group.oy, w = w, h = h, group = group, z = z or 0, look = look, alpha = alpha, spin = spin,
				radius = if not r then 0 elseif r:find("%%") then math.min(w, h) / 2 else px(splitTop(r, " ")[1], st, w) or 0, clip = clip, scroll = scroll and b.inner, click = click or false, input = b.input, control = b.control,
				placeholder = b.placeholder, animation = if moving then v.animation else nil, delay = v["animation-delay"], quiet = v["pointer-events"] == "none", st = st, tag = b.tag, disabled = d and d.props.disabled == true, shape = v["clip-path"] and v["clip-path"]:find("polygon") and "shield" or nil,
			}
			table.insert(out, item)
			if clip or z or moving then
				group = item
				group.ox, group.oy = x, y
			end
		end
		for _, t in b.texts or {} do
			if t.text:find("%S") then
				table.insert(out, { node = b.node or b.owner, part = "text", x = x + t.x - group.ox, y = y + t.y - group.oy, w = t.w, h = t.h, group = group, z = 0, alpha = alpha * t.st.ink[4], text = t.text, st = t.st, spin = spin, quiet = v["pointer-events"] == "none", cut = v["text-overflow"] == "ellipsis" and w - b.ex or nil })
			end
		end
		local function inline(k)
			for i, r in k.runs or {} do
				local l = visible(k)
				if l.bg or l.gradient or l.line > 0 then
					local e = { x = x + r.x - k.p[4] - k.bw[4] - group.ox, y = y + r.y - k.p[1] - group.oy, w = r.w + k.ex, h = r.h + k.p[1] + k.p[3] }
					local at = #out + 1
					for n = #out, 1, -1 do
						if out[n].part == "text" and out[n].node == (b.node or b.owner) then at = n else break end
					end
					table.insert(out, at, { node = k.node or k.owner, part = "run" .. i, x = e.x, y = e.y, w = e.w, h = e.h, group = group, z = 0, look = l, alpha = alpha, radius = px(k.st.v["border-radius"], k.st, r.h) or 0, st = k.st })
				end
			end
			for _, c in k.kids do
				if not c.text then
					if c.st.display == "inline" and flows(c) then inline(c) elseif c.x then emit(c, if c.out then x + c.x else x + c.x, y + c.y, group, alpha, out) end
				end
			end
		end
		local function kid(k)
			if k.text then return end
			if k.st.display == "inline" and flows(k) and k.runs then inline(k) return end
			if not k.x then return end
			if k.out then
				local o = k.out
				if o.fixed then emit(k, k.x, k.y, group, alpha, out) else
					local hx, hy = o.holder.absX or x, o.holder.absY or y
					emit(k, if o.x then hx + o.holder.bw[4] + o.x else x + k.x, if o.y then hy + o.holder.bw[1] + o.y else y + k.y, group, alpha, out)
				end
			else
				local rx, ry = 0, 0
				if k.st.pos == "relative" then
					rx = px(k.st.v.left, k.st, w) or -(px(k.st.v.right, k.st, w) or 0)
					ry = px(k.st.v.top, k.st, h) or -(px(k.st.v.bottom, k.st, h) or 0)
				end
				emit(k, x + k.x + rx, y + k.y + ry, group, alpha, out)
			end
		end
		b.absX, b.absY = x, y
		if b.node then data[b.node].rect = { x, y, w, h } end
		local seen = {}
		for _, k in b.items or {} do seen[k] = true kid(k) end
		for _, k in b.kids do
			if not seen[k] and not (b.items and k.text) then
				if k.tag and k.st.display == "table-group" then for _, r in k.kids do kid(r) end else kid(k) end
			end
		end
	end

	function Layout.run(vw, vh)
		if vw ~= VW or vh ~= VH then table.clear(mediaCache) end
		VW, VH = vw, vh
		local root = build(DOM.page, nil)
		edges(root, VW)
		root.parentH = VH
		layout(root, VW, VW, VH)
		root.x, root.y = 0, 0
		place(root, root)
		local out = {}
		local top = { ox = 0, oy = 0 }
		emit(root, 0, 0, top, 1, out)
		return out, top
	end
	DOM.rect = function(node) return data[node].rect or { 0, 0, 0, 0 } end
	return Layout
end
