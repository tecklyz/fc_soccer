-- A small web page: elements, innerHTML, selectors and clicks. The game's own menus run on this; Roblox draws the result.
return function(JS, html)
	local arr = JS.arr
	local DOM = { version = 0, focused = nil }
	local data = setmetatable({}, { __mode = "k" }) -- element -> what it holds
	DOM.data = data
	local VOID = { br = true, img = true, input = true, hr = true, meta = true, link = true, source = true }
	local ENTITY = { amp = "&", lt = "<", gt = ">", quot = '"', apos = "'", nbsp = "\u{a0}", times = "×", middot = "·", ndash = "–", mdash = "—", hellip = "…", lsaquo = "‹", rsaquo = "›", larr = "←", rarr = "→" }
	local make

	local function decode(s)
		if not s:find("&", 1, true) then return s end
		return (s:gsub("&(#?%w+);", function(e)
			if e:sub(1, 2) == "#x" then return utf8.char(tonumber(e:sub(3), 16) :: number) end
			if e:sub(1, 1) == "#" then return utf8.char(tonumber(e:sub(2)) :: number) end
			return ENTITY[e]
		end))
	end
	local function touch() DOM.version += 1 end
	local function camel(s) return (s:gsub("%-(%l)", string.upper)) end

	local function styleTable(text)
		local store = {}
		for name, value in text:gmatch("([%w%-]+)%s*:%s*([^;]+)") do
			store[if name:sub(1, 2) == "--" then name else camel(name)] = JS.m.trim(value)
		end
		local proxy
		proxy = setmetatable({}, {
			__index = function(_, k)
				if k == "setProperty" then return function(n, v) store[if n:sub(1, 2) == "--" then n else camel(n)] = JS.s(v) touch() end end
				if k == "removeProperty" then return function(n) store[if n:sub(1, 2) == "--" then n else camel(n)] = nil touch() end end
				if k == "getPropertyValue" then return function(n) return store[n] or "" end end
				if k == "cssText" then return "" end
				return store[k] or ""
			end,
			__newindex = function(_, k, v)
				if k == "cssText" then
					table.clear(store)
					for n, w in v:gmatch("([%w%-]+)%s*:%s*([^;]+)") do store[camel(n)] = w end
				else
					v = JS.s(v)
					if store[k] == v then return end
					store[k] = if v == "" then nil else v
				end
				touch()
			end,
		})
		return proxy, store
	end

	local function classes(d)
		local list = {}
		local function toggle(name, force)
			local on = d.class[name] == true
			if force == nil then force = not on else force = JS.t(force) end
			if force ~= on then
				d.class[name] = force or nil
				touch()
			end
			return force
		end
		local function either(f)
			return function(a, ...)
				if a == list then return f(...) end
				return f(a, ...)
			end
		end
		list.toggle = either(toggle)
		list.contains = either(function(n) return d.class[n] == true end)
		list.add = either(function(...) for _, n in { ... } do toggle(n, true) end end)
		list.remove = either(function(...) for _, n in { ... } do toggle(n, false) end end)
		return list
	end

	local function setClass(d, text)
		d.class = {}
		for name in text:gmatch("%S+") do d.class[name] = true end
	end
	local function setAttr(d, name, value)
		if name == "class" then setClass(d, value) return end
		if name == "style" then d.style, d.styleStore = styleTable(value) return end
		if name == "hidden" then d.props.hidden = true return end
		if name == "disabled" then d.props.disabled = true end
		if name == "checked" then d.props.checked = true end
		if name == "value" then d.props.value = value end
		if name:sub(1, 5) == "data-" then d.dataset[camel(name:sub(6))] = value end
		d.attrs[name] = value
	end

	local function detach(node)
		local d = data[node]
		local parent = d and d.parent
		if parent then
			local list = data[parent].children
			local at = table.find(list, node)
			if at then table.remove(list, at) end
			d.parent = nil
		end
	end
	local function attach(parent, node, at)
		if type(node) ~= "table" or not data[node] then node = make("#text", JS.s(node)) end
		detach(node)
		data[node].parent = parent
		local list = data[parent].children
		table.insert(list, at or #list + 1, node)
		touch()
		return node
	end

	local function parse(source, parent)
		local stack, i = { parent }, 1
		while i <= #source do
			local open = source:find("<", i, true)
			local words = source:sub(i, (open or #source + 1) - 1)
			if words ~= "" and (words:find("%S") or #data[stack[#stack]].children > 0) then
				attach(stack[#stack], make("#text", decode((words:gsub("%s+", " ")))))
			end
			if not open then break end
			if source:sub(open, open + 3) == "<!--" then
				i = (select(2, source:find("-->", open, true)) or #source) + 1
				continue
			end
			-- find the end of the tag, skipping quoted text
			local close, quote = open + 1, nil
			while close <= #source do
				local c = source:sub(close, close)
				if quote then
					if c == quote then quote = nil end
				elseif c == '"' or c == "'" then
					quote = c
				elseif c == ">" then
					break
				end
				close += 1
			end
			local inside = source:sub(open + 1, close - 1)
			i = close + 1
			local ending = inside:match("^/%s*([%w%-]+)")
			if ending then
				for n = #stack, 2, -1 do
					if data[stack[n]].tag == ending:lower() then
						for _ = n, #stack do table.remove(stack) end
						break
					end
				end
				continue
			end
			local tag, rest = inside:match("^([%w!%-]+)(.*)$")
			if not tag or tag:sub(1, 1) == "!" then continue end
			tag = tag:lower()
			local node = make(tag)
			local d = data[node]
			local p = 1
			while true do
				local a, b, name = rest:find("([%w%-:@_]+)", p)
				if not a then break end
				local value = ""
				local _, e, q = rest:find("^%s*=%s*([\"'])", b + 1)
				if e then
					local stop = rest:find(q, e + 1, true) or #rest + 1
					value = decode(rest:sub(e + 1, stop - 1))
					b = stop
				else
					local _, e2, bare = rest:find("^%s*=%s*([^%s]+)", b + 1)
					if e2 then value, b = decode(bare), e2 end
				end
				setAttr(d, name, value)
				p = b + 1
			end
			attach(stack[#stack], node)
			if tag == "svg" or tag == "script" or tag == "style" then
				local stop = select(2, source:find("</" .. tag .. ">", i, true))
				i = (stop or i - 1) + 1
			elseif not VOID[tag] and inside:sub(-1) ~= "/" then
				table.insert(stack, node)
			end
		end
	end

	local function words(node, out)
		local d = data[node]
		if d.tag == "#text" then table.insert(out, d.text) end
		for _, c in d.children do words(c, out) end
		return out
	end

	-- ---------- selectors ----------
	local cache = {}
	local function compile(selector)
		if cache[selector] then return cache[selector] end
		local groups = {}
		for part in (selector .. ","):gmatch("([^,]+),") do
			local steps, i, joiner = {}, 1, " "
			part = JS.m.trim(part)
			while i <= #part do
				local test = { classes = {}, attrs = {}, nots = {}, joiner = joiner }
				while i <= #part do
					local c = part:sub(i, i)
					if c == " " or c == ">" then break end
					local a, b, w = part:find("^([%w%-_]+)", i)
					if a then test.tag = w:lower() i = b + 1 continue end
					a, b, w = part:find("^#([%w%-_]+)", i)
					if a then test.id = w i = b + 1 continue end
					a, b, w = part:find("^%.([%w%-_]+)", i)
					if a then table.insert(test.classes, w) i = b + 1 continue end
					local op, v
					a, b, w, op, v = part:find("^%[([%w%-]+)([~%^]?=?)[\"']?([^%]\"']*)[\"']?%]", i)
					if a then table.insert(test.attrs, { w, op, v }) i = b + 1 continue end
					a, b, w = part:find("^:not(%b())", i)
					if a then table.insert(test.nots, compile(w:sub(2, -2))) i = b + 1 continue end
					a, b, w = part:find("^:([%w%-]+)%b()", i)
					if a then test.pseudo = w i = b + 1 continue end
					a, b, w = part:find("^:([%w%-]+)", i)
					if a then test.pseudo = w i = b + 1 continue end
					i += 1
				end
				table.insert(steps, test)
				local _, b, j = part:find("^%s*(>?)%s*", i)
				joiner = if j == ">" then ">" else " "
				i = b + 1
			end
			table.insert(groups, steps)
		end
		cache[selector] = groups
		return groups
	end
	local matches
	local function one(node, test)
		local d = data[node]
		if d.tag == "#text" then return false end
		if test.tag and test.tag ~= d.tag then return false end
		if test.id and test.id ~= d.attrs.id then return false end
		for _, c in test.classes do if not d.class[c] then return false end end
		for _, a in test.attrs do
			local v = d.attrs[a[1]]
			if v == nil then return false end
			if a[2] == "=" and v ~= a[3] then return false end
			if a[2] == "~=" and not (" " .. v .. " "):find(" " .. a[3] .. " ", 1, true) then return false end
		end
		if test.pseudo then
			local p, up = test.pseudo, d.parent
			if p == "root" then return node == DOM.page end
			if p == "empty" then return #d.children == 0 end
			if p == "disabled" then return d.props.disabled == true end
			local brothers = {}
			for _, c in up and data[up].children or {} do if data[c].tag ~= "#text" then table.insert(brothers, c) end end
			if p == "first-child" then if brothers[1] ~= node then return false end
			elseif p == "last-child" then if brothers[#brothers] ~= node then return false end
			elseif p == "nth-child" then if table.find(brothers, node) % 2 == 0 then return false end
			else return false end
		end
		for _, n in test.nots do if matches(node, n) then return false end end
		return true
	end
	matches = function(node, groups)
		for _, steps in groups do
			local function from(n, at)
				if not one(at, steps[n]) then return false end
				if n == 1 then return true end
				local up = data[at].parent
				if steps[n].joiner == ">" then return up ~= nil and from(n - 1, up) end
				while up do
					if from(n - 1, up) then return true end
					up = data[up].parent
				end
				return false
			end
			if from(#steps, node) then return true end
		end
		return false
	end
	local function search(root, selector, all)
		local groups, out = compile(selector), {}
		local function walk(node)
			for _, c in data[node].children do
				if data[c].tag ~= "#text" then
					if matches(c, groups) then
						table.insert(out, c)
						if not all then return true end
					end
					if walk(c) then return true end
				end
			end
			return false
		end
		walk(root)
		return out
	end
	DOM.compile, DOM.matches = compile, function(n, g) return matches(n, g) end
	local function list(items)
		local t = {}
		for i, v in items do t[i - 1] = v end
		return arr(t, #items)
	end

	-- ---------- elements ----------
	function DOM.fire(node, name, extra)
		local at, stopped = node, false
		local e = { type = name, target = node, currentTarget = node, preventDefault = function() end, stopPropagation = function() stopped = true end, pointerId = 1 }
		for k, v in extra or {} do e[k] = v end
		while at and not stopped do
			local d = data[at]
			if d.props.disabled and name == "click" then return end
			e.currentTarget = at
			for _, f in table.clone(d.listeners[name] or {}) do f(e) end
			local own = d.props["on" .. name]
			if own then own(e) end
			at = d.parent
		end
	end

	local methods = {}
	local function method(name, f)
		methods[name] = f
	end
	method("append", function(self, ...) for _, c in { ... } do attach(self, c) end end)
	method("appendChild", function(self, c) return attach(self, c) end)
	method("prepend", function(self, c) attach(self, c, 1) end)
	method("before", function(self, c)
		local parent = data[self].parent
		attach(parent, c, table.find(data[parent].children, self))
	end)
	method("replaceChildren", function(self, ...)
		self.innerHTML = ""
		for _, c in { ... } do attach(self, c) end
	end)
	method("insertAdjacentHTML", function(self, _, source) parse(source, self) touch() end)
	method("remove", function(self) detach(self) touch() end)
	method("removeChild", function(_, c) detach(c) touch() return c end)
	method("querySelector", function(self, s) return search(self, s, false)[1] end)
	method("querySelectorAll", function(self, s) return list(search(self, s, true)) end)
	method("matches", function(self, s) return matches(self, compile(s)) end)
	method("contains", function(self, n)
		while n do
			if n == self then return true end
			n = data[n].parent
		end
		return false
	end)
	method("closest", function(self, s)
		local groups, n = compile(s), self
		while n do
			if matches(n, groups) then return n end
			n = data[n].parent
		end
		return nil
	end)
	method("addEventListener", function(self, name, f)
		local l = data[self].listeners
		l[name] = l[name] or {}
		table.insert(l[name], f)
	end)
	method("removeEventListener", function(self, name, f)
		local l = data[self].listeners[name]
		local at = l and table.find(l, f)
		if at then table.remove(l, at) end
	end)
	method("setAttribute", function(self, name, v)
		v = JS.s(v)
		if data[self].attrs[name] ~= v then
			setAttr(data[self], name, v)
			touch()
		end
	end)
	method("getAttribute", function(self, name) return data[self].attrs[name] end)
	method("hasAttribute", function(self, name) return data[self].attrs[name] ~= nil end)
	method("removeAttribute", function(self, name)
		data[self].attrs[name] = nil
		if name == "hidden" or name == "disabled" then data[self].props[name] = false end
		touch()
	end)
	method("click", function(self) DOM.fire(self, "click") end)
	method("focus", function(self) DOM.focused = self end)
	-- drawings made on a <canvas> that is part of the page are kept as a list of simple shapes
	local function pen(canvas)
		local g = { ops = {}, version = 0, fillStyle = "#000", strokeStyle = "#000", lineWidth = 1 }
		local path = {}
		local function def(name, f)
			g[name] = function(a, ...)
				if a == g then return f(...) end
				return f(a, ...)
			end
		end
		local function op(t)
			table.insert(g.ops, t)
			g.version += 1
		end
		def("clearRect", function() table.clear(g.ops) g.version += 1 end)
		def("fillRect", function(x, y, w, h) op({ "rect", x, y, w, h, g.fillStyle }) end)
		def("strokeRect", function(x, y, w, h) op({ "frame", x, y, w, h, g.strokeStyle, g.lineWidth }) end)
		def("beginPath", function() path = {} end)
		def("moveTo", function(x, y) table.insert(path, { "move", x, y }) end)
		def("lineTo", function(x, y) table.insert(path, { "line", x, y }) end)
		def("arc", function(x, y, r) table.insert(path, { "arc", x, y, r }) end)
		def("fill", function()
			for _, p in path do if p[1] == "arc" then op({ "disc", p[2], p[3], p[4], g.fillStyle }) end end
		end)
		def("stroke", function()
			local x, y
			for _, p in path do
				if p[1] == "arc" then op({ "ring", p[2], p[3], p[4], g.strokeStyle, g.lineWidth })
				elseif p[1] == "line" and x and (x ~= p[2] or y ~= p[3]) then op({ "line", x, y, p[2], p[3], g.strokeStyle, g.lineWidth }) end
				x, y = p[2], p[3]
			end
		end)
		def("fillText", function(s, x, y) op({ "text", x, y, JS.s(s), g.fillStyle, g.font, g.textAlign }) end)
		for _, name in { "setTransform", "save", "restore", "closePath" } do def(name, function() end) end
		return g
	end
	DOM.shirts = {}
	method("getContext", function(self)
		local d = data[self]
		if d.attrs.id and d.attrs.id ~= "game" then
			d.pen = d.pen or pen(self)
			return d.pen
		end
		return JS.Stub
	end)
	method("toDataURL", function(self)
		if not data[self].props.kit then return "" end
		table.insert(DOM.shirts, { kit = data[self].props.kit, num = data[self].props.num })
		return "shirt:" .. #DOM.shirts
	end)
	method("getBoundingClientRect", function(self)
		local r = DOM.rect and DOM.rect(self) or { 0, 0, 100, 100 }
		return { left = r[1], top = r[2], width = r[3], height = r[4], right = r[1] + r[3], bottom = r[2] + r[4], x = r[1], y = r[2] }
	end)
	for _, name in { "blur", "scrollIntoView", "setPointerCapture", "releasePointerCapture", "select", "scrollTo", "showModal", "close", "play", "pause", "animate" } do
		method(name, function() end)
	end

	local elementMeta = {
		__index = function(self, k)
			local d = data[self]
			if methods[k] then
				local f = methods[k]
				local bound = function(a, ...)
					if a == self and k ~= "contains" then return f(self, ...) end
					return f(self, a, ...)
				end
				d.bound[k] = d.bound[k] or bound
				return d.bound[k]
			end
			if k == "classList" then
				d.list = d.list or classes(d)
				return d.list
			elseif k == "style" then return d.style
			elseif k == "dataset" then return d.dataset
			elseif k == "textContent" or k == "innerText" then return table.concat(words(self, {}))
			elseif k == "innerHTML" then return d.source or ""
			elseif k == "children" then
				local out = {}
				for _, c in d.children do if data[c].tag ~= "#text" then table.insert(out, c) end end
				return list(out)
			elseif k == "childNodes" then return list(d.children)
			elseif k == "firstChild" then return d.children[1]
			elseif k == "firstElementChild" then return self.children[0]
			elseif k == "lastElementChild" then return self.children[self.children.length - 1]
			elseif k == "parentElement" or k == "parentNode" then return d.parent
			elseif k == "tagName" then return d.tag:upper()
			elseif k == "id" then return d.attrs.id or ""
			elseif k == "className" then
				local out = {}
				for n in d.class do table.insert(out, n) end
				return table.concat(out, " ")
			elseif k == "options" then return self.children
			end
			local v = d.props[k]
			if v ~= nil then return v end
			if k == "hidden" or k == "disabled" or k == "checked" then return false end
			if k == "value" then return "" end
			if k == "width" then return tonumber(d.attrs.width) or 300 end
			if k == "height" then return tonumber(d.attrs.height) or 150 end
			if k == "scrollTop" or k == "scrollLeft" or k == "offsetWidth" or k == "offsetHeight" or k == "clientWidth" or k == "clientHeight" or k == "scrollHeight" then return 0 end
			return nil
		end,
		__newindex = function(self, k, v)
			local d = data[self]
			if k == "innerHTML" then
				v = JS.s(v)
				if d.source == v and not d.edited then return end
				for _, c in d.children do data[c].parent = nil end
				d.children = {}
				parse(v, self)
				d.source = v
				touch()
			elseif k == "textContent" or k == "innerText" then
				v = if v == nil then "" else JS.s(v)
				local only = d.children[1]
				if #d.children == 1 and data[only].tag == "#text" then
					if data[only].text == v then return end
					data[only].text = v
				elseif #d.children == 0 and v == "" then
					return
				else
					for _, c in d.children do data[c].parent = nil end
					d.children = {}
					if v ~= "" then attach(self, make("#text", v)) end
				end
				d.source = nil
				touch()
			elseif k == "className" then
				setClass(d, v)
				touch()
			elseif k == "id" then
				d.attrs.id = v
			else
				if d.props[k] ~= v then
					d.props[k] = v
					if k == "hidden" or k == "disabled" or k == "value" or k == "src" or k == "kit" or k == "checked" then touch() end
				end
			end
		end,
	}
	make = function(tag, text)
		local node = setmetatable({}, elementMeta)
		local dataset = setmetatable({}, { __newindex = function(t, k, v) rawset(t, k, JS.s(v)) touch() end })
		local d = { tag = tag, text = text, children = {}, attrs = {}, class = {}, props = {}, dataset = dataset, listeners = {}, bound = {} }
		data[node] = d
		d.style, d.styleStore = styleTable("")
		return node
	end

	local page, body = make("html"), make("body")
	attach(page, body)
	parse(html, body)
	DOM.page, DOM.body = page, body
	local byId = {}
	local document = {
		body = body, documentElement = page, hidden = false, activeElement = body,
		createElement = function(tag) return make(tag:lower()) end,
		createTextNode = function(t) return make("#text", JS.s(t)) end,
		querySelector = function(s)
			local id = s:match("^#([%w%-_]+)$")
			if id then
				local e = byId[id]
				local up = e
				while up and up ~= page do up = data[up].parent end
				if e and not up then e = nil end -- that part of the page was drawn again
				if not e then
					e = search(page, s, false)[1]
					byId[id] = e
				end
				return e
			end
			return search(page, s, false)[1]
		end,
		querySelectorAll = function(s) return list(search(page, s, true)) end,
		addEventListener = function() end,
		fonts = JS.Stub,
	}
	document.getElementById = function(id) return document.querySelector("#" .. id) end
	JS.document = document
	return DOM
end
