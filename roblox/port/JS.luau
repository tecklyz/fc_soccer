-- The parts of JavaScript the translated game needs. Arrays start at 0 and keep their size in `length`.
local JS = {}
local NaN = 0 / 0
local floor = math.floor

-- Stands in for browser things Roblox doesn't have: any field or call gives another stub
local stubMeta = {}
local Stub = setmetatable({}, stubMeta)
stubMeta.__index = function() return Stub end
stubMeta.__call = function() return Stub end
stubMeta.__tostring = function() return "" end
stubMeta.__concat = function(a, b) return (if type(a) == "table" then "" else tostring(a)) .. (if type(b) == "table" then "" else tostring(b)) end
stubMeta.__iter = function() return function() end end
for _, op in { "__add", "__sub", "__mul", "__div", "__mod", "__unm", "__pow" } do
	stubMeta[op] = function() return 0 end
end
JS.Stub = Stub
function JS.stub(fields) return setmetatable(fields or {}, stubMeta) end

local Arr = {}
Arr.__index = Arr
local Map, Set = {}, {}
Map.__index, Set.__index = Map, Set
local Regex = {}
Regex.__index = Regex
local order = setmetatable({}, { __mode = "k" })

local function isArr(x) return type(x) == "table" and getmetatable(x) == Arr end
local function arr(t, n)
	t.length = n
	return setmetatable(t, Arr)
end
JS.arr = arr

function JS.t(v)
	return not (v == nil or v == false or v == 0 or v == "" or v ~= v)
end
local truthy = JS.t

function JS.key(k)
	if type(k) == "number" then return k end
	if type(k) == "string" then
		local n = tonumber(k)
		if n and tostring(n) == k then return n end
		return k
	end
	if k == nil then return "undefined" end
	if type(k) == "boolean" then return tostring(k) end
	return k
end
local key = JS.key

function JS.s(v)
	if type(v) == "string" then return v end
	if v == nil then return "undefined" end
	if type(v) == "number" then
		if v ~= v then return "NaN" end
		if v == math.huge then return "Infinity" elseif v == -math.huge then return "-Infinity" end
		if v == 0 then return "0" end
		return if v == floor(v) and math.abs(v) < 1e15 then string.format("%d", v) else tostring(v)
	end
	if isArr(v) then return v:join(",") end
	if type(v) == "table" and getmetatable(v) == nil then return "[object Object]" end
	return tostring(v)
end
local str = JS.s

function JS.num(v)
	if type(v) == "number" then return v end
	if type(v) == "boolean" then return if v then 1 else 0 end
	if type(v) == "string" then
		local s = v:match("^%s*(.-)%s*$")
		return if s == "" then 0 else tonumber(s) or NaN
	end
	return NaN
end

-- + and [i] for code that mixes text and numbers. JS.mixed is told about it, so tests can look for more of them
JS.mixed = function() end
function JS.add(a, b)
	if type(a) == "number" and type(b) == "number" then return a + b end
	if type(a) == "string" or type(b) == "string" or type(a) == "table" or type(b) == "table" then
		JS.mixed("+")
		return JS.s(a) .. JS.s(b)
	end
	return JS.num(a) + JS.num(b)
end
function JS.at(o, k)
	if type(o) == "string" then
		JS.mixed("[]")
		if type(k) ~= "number" then return nil end
		local c = JS.m.charAt(o, k)
		return if c == "" then nil else c
	end
	return o[JS.key(k)]
end

function JS.ordered(t, keys)
	order[t] = keys
	return t
end

function JS.put(o, k, v)
	k = key(k)
	if type(k) == "number" and getmetatable(o) == Arr then
		o[k] = v
		if k >= o.length then o.length = k + 1 end
		return
	end
	if v ~= nil and o[k] == nil and getmetatable(o) == nil then
		local list = order[o]
		if not list then
			list = {}
			order[o] = list
		end
		if #list < 5000 then table.insert(list, k) end
	end
	o[k] = v
end

function JS.setLen(a, n)
	for i = n, a.length - 1 do a[i] = nil end
	a.length = n
end

-- ---------- text ----------
local function ascii(s) return not s:find("[\128-\255]") end
local function chars(s)
	local out = {}
	for c in s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do table.insert(out, c) end
	return out
end
function JS.len(x)
	if type(x) == "string" then return if ascii(x) then #x else #chars(x) end
	if x == nil then error("length of nil", 2) end
	local n = rawget(x, "length")
	return if n ~= nil then n else 0
end
local len = JS.len

local function sub(s, a, b) -- from a up to b, counting characters from 0
	if b <= a then return "" end
	if ascii(s) then return s:sub(a + 1, b) end
	return table.concat(chars(s), "", a + 1, math.min(b, #chars(s)))
end
local function range(n, a, b)
	a, b = a or 0, if b == nil then n else b
	if a < 0 then a = math.max(0, n + a) end
	if b < 0 then b = math.max(0, n + b) end
	return math.min(a, n), math.min(b, n)
end

function JS.each(x)
	if type(x) == "string" then
		local c, i = chars(x), 0
		return function()
			i += 1
			if c[i] then return i, c[i] end
			return nil
		end
	end
	local mt = getmetatable(x)
	if mt == Arr then
		local i = -1
		return function()
			i += 1
			if i < x.length then return i, x[i] end
			return nil
		end
	elseif mt == Map or mt == Set then
		local i = 0
		return function()
			while i < #x.list do
				i += 1
				local k = x.list[i]
				if k ~= nil and x.at[k] == i then
					if mt == Set then return i, k end
					return i, arr({ [0] = k, x.vals[k] }, 2)
				end
			end
			return nil
		end
	end
	return function() return nil end
end
local each = JS.each

local function toArr(x)
	if isArr(x) then return x end
	local out, n = {}, 0
	if x ~= nil then
		for _, v in each(x) do
			out[n] = v
			n += 1
		end
	end
	return arr(out, n)
end

function JS.cat(...)
	local out, n = {}, 0
	for i = 1, select("#", ...) do
		local part = toArr((select(i, ...)))
		for j = 0, part.length - 1 do out[n + j] = part[j] end
		n += part.length
	end
	return arr(out, n)
end
function JS.pack(...)
	local out, n = {}, select("#", ...)
	for i = 1, n do out[i - 1] = (select(i, ...)) end
	return arr(out, n)
end
function JS.unpack(a)
	a = toArr(a)
	if a.length == 0 then return end
	return table.unpack(a, 0, a.length - 1)
end

-- ---------- arrays ----------
function Arr:push(...)
	local n = self.length
	for i = 1, select("#", ...) do self[n + i - 1] = (select(i, ...)) end
	self.length = n + select("#", ...)
	return self.length
end
function Arr:pop()
	local n = self.length
	if n == 0 then return nil end
	local v = self[n - 1]
	self[n - 1] = nil
	self.length = n - 1
	return v
end
function Arr:splice(at, count, ...)
	local n, extra = self.length, select("#", ...)
	at = if at < 0 then math.max(0, n + at) else math.min(at, n)
	count = if count == nil then n - at else math.clamp(count, 0, n - at)
	local gone, tail = {}, {}
	for i = 0, count - 1 do gone[i] = self[at + i] end
	for i = at + count, n - 1 do tail[i - at - count] = self[i] end
	for i = 1, extra do self[at + i - 1] = (select(i, ...)) end
	local kept = n - at - count
	for i = 0, kept - 1 do self[at + extra + i] = tail[i] end
	local total = at + extra + kept
	for i = total, n - 1 do self[i] = nil end
	self.length = total
	return arr(gone, count)
end
function Arr:shift()
	if self.length == 0 then return nil end
	return self:splice(0, 1)[0]
end
function Arr:unshift(...)
	self:splice(0, 0, ...)
	return self.length
end
function Arr:map(f)
	local out = {}
	for i = 0, self.length - 1 do out[i] = f(self[i], i, self) end
	return arr(out, self.length)
end
function Arr:filter(f)
	local out, n = {}, 0
	for i = 0, self.length - 1 do
		local v = self[i]
		if truthy(f(v, i, self)) then
			out[n] = v
			n += 1
		end
	end
	return arr(out, n)
end
function Arr:forEach(f)
	local i = 0
	while i < self.length do
		f(self[i], i, self)
		i += 1
	end
end
function Arr:findIndex(f)
	for i = 0, self.length - 1 do
		if truthy(f(self[i], i, self)) then return i end
	end
	return -1
end
function Arr:find(f)
	return self[self:findIndex(f)]
end
function Arr:some(f) return self:findIndex(f) >= 0 end
function Arr:every(f)
	for i = 0, self.length - 1 do
		if not truthy(f(self[i], i, self)) then return false end
	end
	return true
end
function Arr:reduce(f, ...)
	local i, acc = 0, (...)
	if select("#", ...) == 0 then
		acc = self[0]
		i = 1
	end
	while i < self.length do
		acc = f(acc, self[i], i, self)
		i += 1
	end
	return acc
end
function Arr:reverse()
	local n = self.length
	for i = 0, floor(n / 2) - 1 do self[i], self[n - 1 - i] = self[n - 1 - i], self[i] end
	return self
end
function Arr:join(sep)
	local parts = {}
	for i = 0, self.length - 1 do parts[i + 1] = if self[i] == nil then "" else str(self[i]) end
	return table.concat(parts, sep or ",")
end
function Arr:fill(v, a, b)
	local from, to = range(self.length, a, b)
	for i = from, to - 1 do self[i] = v end
	return self
end
function Arr:flat()
	local out = arr({}, 0)
	for i = 0, self.length - 1 do
		if isArr(self[i]) then
			for _, v in each(self[i]) do out:push(v) end
		else
			out:push(self[i])
		end
	end
	return out
end
function Arr:flatMap(f) return self:map(f):flat() end
function Arr:keys()
	return self:map(function(_, i) return i end)
end
function Arr:values() return JS.cat(self) end
function Arr:entries()
	return self:map(function(v, i) return arr({ [0] = i, v }, 2) end)
end
function Arr:set(from, at) -- typed arrays
	for i, v in each(from) do self[(at or 0) + i] = v end
end
function Arr:sort(cmp) -- keeps equal items in order, as JavaScript does
	local n = self.length
	local a, b = {}, {}
	for i = 0, n - 1 do a[i] = self[i] end
	local function after(x, y)
		if cmp then
			local r = cmp(x, y)
			return if type(r) == "boolean" then r else type(r) == "number" and r > 0
		end
		return str(x) > str(y)
	end
	local w = 1
	while w < n do
		for lo = 0, n - 1, 2 * w do
			local mid, hi = math.min(lo + w, n), math.min(lo + 2 * w, n)
			local i, j = lo, mid
			for k = lo, hi - 1 do
				if i < mid and (j >= hi or not after(a[i], a[j])) then
					b[k] = a[i]
					i += 1
				else
					b[k] = a[j]
					j += 1
				end
			end
		end
		a, b = b, a
		w *= 2
	end
	for i = 0, n - 1 do self[i] = a[i] end
	return self
end

-- ---------- Map and Set ----------
local function collection(class)
	return function(from)
		local c = setmetatable({ list = {}, at = {}, vals = {}, size = 0 }, class)
		if from ~= nil then
			for _, v in each(from) do
				if class == Set then c:add(v) else c:set(v[0], v[1]) end
			end
		end
		return c
	end
end
local function insert(c, k, v)
	if k == nil then return c end
	if not c.at[k] then
		table.insert(c.list, k)
		c.at[k] = #c.list
		c.size += 1
	end
	c.vals[k] = v
	return c
end
for _, class in { Map, Set } do
	function class:has(k) return k ~= nil and self.at[k] ~= nil end
	function class:clear() self.list, self.at, self.vals, self.size = {}, {}, {}, 0 end
	function class:delete(k)
		if k == nil or not self.at[k] then return false end
		self.at[k], self.vals[k] = nil, nil
		self.size -= 1
		if #self.list > 32 and #self.list > self.size * 3 then
			local list = {}
			for i, item in self.list do
				if self.at[item] == i then
					table.insert(list, item)
				end
			end
			for i, item in list do self.at[item] = i end
			self.list = list
		end
		return true
	end
	function class:forEach(f)
		for _, k in self:keys() do f(self:get(k), k, self) end
	end
	function class:values()
		local out = arr({}, 0)
		for i, k in self.list do
			if self.at[k] == i then out:push(if class == Set then k else self.vals[k]) end
		end
		return out
	end
end
function Map:get(k) return if k == nil then nil else self.vals[k] end
function Map:set(k, v) return insert(self, k, v) end
function Map:keys()
	local out = arr({}, 0)
	for i, k in self.list do
		if self.at[k] == i then out:push(k) end
	end
	return out
end
function Map:entries() return toArr(self) end
function Map:forEach(f)
	for _, k in each(self:keys()) do f(self.vals[k], k, self) end
end
function Set:add(k) return insert(self, k, true) end
Set.keys = Set.values
function Set:forEach(f)
	for _, k in each(self:values()) do f(k, k, self) end
end
JS.Map, JS.Set = { new = collection(Map) }, { new = collection(Set) }

-- ---------- regular expressions (a small backtracking matcher over characters) ----------
local function parseRegex(src)
	local p, i, groups = chars(src), 1, 0
	local parseAlt
	local function escape(c)
		if c == "d" then return function(x) return x:match("^%d$") ~= nil end end
		if c == "w" then return function(x) return x:match("^[%w_]$") ~= nil end end
		if c == "s" then return function(x) return x:match("^%s$") ~= nil or x == "\u{a0}" end end
		if c == "D" or c == "W" or c == "S" then
			local f = escape(c:lower())
			return function(x) return not f(x) end
		end
		if c == "u" then
			local hex = table.concat(p, "", i, i + 3)
			i += 4
			return nil, utf8.char(tonumber(hex, 16) :: number)
		end
		return nil, ({ n = "\n", t = "\t", r = "\r" })[c] or c
	end
	local function class()
		local negate, tests = false, {}
		if p[i] == "^" then
			negate = true
			i += 1
		end
		local function one()
			local c = p[i]
			i += 1
			if c == "\\" then
				local e = p[i]
				i += 1
				return escape(e)
			end
			return nil, c
		end
		while p[i] ~= "]" do
			local f, c = one()
			if f then
				table.insert(tests, f)
			elseif p[i] == "-" and p[i + 1] ~= "]" then
				i += 1
				local _, d = one()
				local lo, hi = utf8.codepoint(c), utf8.codepoint(d)
				table.insert(tests, function(x)
					local n = utf8.codepoint(x)
					return n >= lo and n <= hi
				end)
			else
				table.insert(tests, function(x) return x == c end)
			end
		end
		i += 1
		return function(x)
			for _, f in tests do
				if f(x) then return not negate end
			end
			return negate
		end
	end
	local function atom()
		local c = p[i]
		i += 1
		if c == "(" then
			local kind = "group"
			if p[i] == "?" then
				kind = ({ [":"] = "plain", ["="] = "ahead", ["!"] = "notahead" })[p[i + 1]]
				i += 2
			end
			local index
			if kind == "group" then
				groups += 1
				index = groups
			end
			local inner = parseAlt()
			i += 1
			return { kind = kind, alt = inner, index = index }
		elseif c == "[" then
			return { kind = "char", test = class() }
		elseif c == "." then
			return { kind = "char", test = function(x) return x ~= "\n" end }
		elseif c == "^" or c == "$" then
			return { kind = c }
		elseif c == "\\" then
			local e = p[i]
			i += 1
			if e == "b" then return { kind = "b" } end
			local f, lit = escape(e)
			return { kind = "char", test = f, lit = lit }
		end
		return { kind = "char", lit = c }
	end
	local function seq()
		local items = {}
		while p[i] and p[i] ~= "|" and p[i] ~= ")" do
			local a = atom()
			local lo, hi = 1, 1
			local q = p[i]
			if q == "*" then lo, hi = 0, math.huge elseif q == "+" then lo, hi = 1, math.huge elseif q == "?" then lo, hi = 0, 1 end
			if q == "*" or q == "+" or q == "?" then
				i += 1
			elseif q == "{" then
				local body = ""
				i += 1
				while p[i] ~= "}" do
					body ..= p[i]
					i += 1
				end
				i += 1
				local x, comma, y = body:match("^(%d+)(,?)(%d*)$")
				lo = tonumber(x)
				hi = if comma == "" then lo else tonumber(y) or math.huge
			end
			local lazy = false
			if (lo ~= 1 or hi ~= 1) and p[i] == "?" then
				lazy = true
				i += 1
			end
			table.insert(items, { atom = a, lo = lo, hi = hi, lazy = lazy })
		end
		return items
	end
	parseAlt = function()
		local alts = { seq() }
		while p[i] == "|" do
			i += 1
			table.insert(alts, seq())
		end
		return alts
	end
	return parseAlt()
end

local regexCache = {}
function JS.regex(src, flags)
	local id = flags .. "/" .. src
	local r = regexCache[id]
	if not r then
		r = setmetatable({ alt = parseRegex(src), global = flags:find("g") ~= nil, fold = flags:find("i") ~= nil }, Regex)
		r.exec = function(s) return (JS.exec(r, s)) end
		r.test = function(s) return JS.m.test(r, s) end
		regexCache[id] = r
	end
	return r
end

local function word(c) return c ~= nil and c:match("^[%w_]$") ~= nil end
local function matchAt(re, s, start)
	local caps = {}
	local matchAlt
	local function matchSeq(items, n, pos, k)
		local item = items[n]
		if not item then return k(pos) end
		local a = item.atom
		local function once(at, nextK)
			if a.kind == "char" then
				local c = s[at]
				if c == nil then return nil end
				local ok
				if a.lit then
					ok = c == a.lit or (re.fold and c:lower() == a.lit:lower())
				else
					ok = a.test(c) or (re.fold and (a.test(c:lower()) or a.test(c:upper())))
				end
				return if ok then nextK(at + 1) else nil
			elseif a.kind == "^" then
				return if at == 1 then nextK(at) else nil
			elseif a.kind == "$" then
				return if at == #s + 1 then nextK(at) else nil
			elseif a.kind == "b" then
				return if word(s[at - 1]) ~= word(s[at]) then nextK(at) else nil
			elseif a.kind == "ahead" or a.kind == "notahead" then
				local found = matchAlt(a.alt, at, function(e) return e end)
				return if (found ~= nil) == (a.kind == "ahead") then nextK(at) else nil
			end
			return matchAlt(a.alt, at, function(e)
				local old = a.index and caps[a.index]
				if a.index then caps[a.index] = { at, e - 1 } end
				local r = nextK(e)
				if r == nil and a.index then caps[a.index] = old end
				return r
			end)
		end
		local function rep(count, at)
			local function more()
				if count >= item.hi then return nil end
				return once(at, function(e)
					if e == at and count >= item.lo then return nil end
					return rep(count + 1, e)
				end)
			end
			local function done()
				return if count >= item.lo then matchSeq(items, n + 1, at, k) else nil
			end
			if item.lazy then return done() or more() end
			return more() or done()
		end
		return rep(0, pos)
	end
	matchAlt = function(alts, pos, k)
		for _, items in alts do
			local r = matchSeq(items, 1, pos, k)
			if r then return r end
		end
		return nil
	end
	local stop = matchAlt(re.alt, start, function(e) return e end)
	return stop, caps
end
local function countGroups(alts)
	local n = 0
	for _, items in alts do
		for _, item in items do
			if item.atom.index then n += 1 end
			if item.atom.alt then n += countGroups(item.atom.alt) end
		end
	end
	return n
end
local function exec(re, s, from)
	for start = from, #s + 1 do
		local stop, caps = matchAt(re, s, start)
		if stop then
			local out = arr({ [0] = table.concat(s, "", start, stop - 1) }, 1 + countGroups(re.alt))
			for i, c in caps do out[i] = table.concat(s, "", c[1], c[2]) end
			out.index = start - 1
			return out, start, stop
		end
	end
	return nil
end

function JS.exec(re, s) return (exec(re, chars(str(s)), 1)) end

-- ---------- methods that text and arrays share ----------
local m = {}
JS.m = m
function m.slice(x, a, b)
	if type(x) == "string" then
		local from, to = range(len(x), a, b)
		return sub(x, from, to)
	end
	local from, to = range(x.length, a, b)
	local out = {}
	for i = from, to - 1 do out[i - from] = x[i] end
	return arr(out, math.max(0, to - from))
end
function m.concat(x, ...)
	if type(x) == "string" then
		for i = 1, select("#", ...) do x ..= str((select(i, ...))) end
		return x
	end
	local out = JS.cat(x)
	for i = 1, select("#", ...) do
		local v = (select(i, ...))
		if isArr(v) then
			for _, w in each(v) do out:push(w) end
		else
			out:push(v)
		end
	end
	return out
end
function m.indexOf(x, v, from)
	if type(x) == "string" then
		if ascii(x) then return (x:find(v, (from or 0) + 1, true) or 0) - 1 end
		local at = x:find(v, 1, true)
		return if at then len(x:sub(1, at - 1)) else -1
	end
	for i = from or 0, x.length - 1 do
		if x[i] == v then return i end
	end
	return -1
end
function m.includes(x, v) return m.indexOf(x, v) >= 0 end
function m.at(x, i)
	if type(x) == "string" then
		if i < 0 then i += len(x) end
		return m.charAt(x, i)
	end
	return x[if i < 0 then x.length + i else i]
end
function JS.at(x, i) -- x[i] when x may be text
	if type(x) ~= "string" then return x[key(i)] end
	local c = m.charAt(x, i)
	return if c == "" then nil else c
end
function m.charAt(s, i) return sub(s, i or 0, (i or 0) + 1) end
function m.charCodeAt(s, i)
	local c = m.charAt(s, i or 0)
	return if c == "" then NaN else utf8.codepoint(c)
end
m.codePointAt = m.charCodeAt
function m.toString(x, base)
	if type(x) == "number" and base and base ~= 10 then
		local digits, n, out = "0123456789abcdefghijklmnopqrstuvwxyz", floor(math.abs(x)), ""
		repeat
			out = digits:sub(n % base + 1, n % base + 1) .. out
			n = n // base
		until n == 0
		return (if x < 0 then "-" else "") .. out
	end
	return str(x)
end
function m.toFixed(x, n) return string.format("%." .. (n or 0) .. "f", x) end
function m.split(s, by, limit)
	local out = arr({}, 0)
	if type(by) == "table" then
		local list, from = chars(s), 1
		while true do
			local found, a, b = exec(by, list, from)
			if not found or b == a then break end
			out:push(table.concat(list, "", from, a - 1))
			from = b
		end
		out:push(table.concat(list, "", from))
	elseif by == nil then
		out:push(s)
	elseif by == "" then
		for _, c in chars(s) do out:push(c) end
	else
		local at = 1
		while true do
			local a, b = s:find(by, at, true)
			if not a then break end
			out:push(s:sub(at, a - 1))
			at = b + 1
		end
		out:push(s:sub(at))
	end
	return if limit then m.slice(out, 0, limit) else out
end
local UP = { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ", ["ö"] = "Ö", ["ü"] = "Ü", ["ç"] = "Ç", ["ø"] = "Ø", ["å"] = "Å", ["ä"] = "Ä", ["ã"] = "Ã", ["š"] = "Š", ["č"] = "Č", ["ć"] = "Ć", ["ž"] = "Ž", ["ě"] = "Ě", ["ê"] = "Ê", ["ï"] = "Ï" }
local LOW = {}
for a, b in UP do LOW[b] = a end
local function recase(s, map, f)
	s = f(s)
	if ascii(s) then return s end
	local c = chars(s)
	for i, x in c do c[i] = map[x] or x end
	return table.concat(c)
end
function m.toLowerCase(s) return recase(s, LOW, string.lower) end
function m.toUpperCase(s) return recase(s, UP, string.upper) end
-- accents: the plain letter, then every accented form of it
local PLAIN = {}
for base, list in {
	A = "ÀÁÂÃÄÅĀĂĄǍǞǠǺȀȂȦḀẠẢẤẦẨẪẬẮẰẲẴẶ",
	C = "ÇĆĈĊČḈ",
	E = "ÈÉÊËĒĔĖĘĚȄȆȨḔḖḘḚḜẸẺẼẾỀỂỄỆ",
	I = "ÌÍÎÏĨĪĬĮİǏȈȊḬḮỈỊ",
	N = "ÑŃŅŇǸṄṆṈṊ",
	O = "ÒÓÔÕÖŌŎŐƠǑǪǬȌȎȪȬȮȰṌṎṐṒỌỎỐỒỔỖỘỚỜỞỠỢ",
	U = "ÙÚÛÜŨŪŬŮŰŲƯǓǕǗǙǛȔȖṲṴṶṸṺỤỦỨỪỬỮỰ",
	Y = "ÝŶŸȲẎỲỴỶỸ",
	a = "àáâãäåāăąǎǟǡǻȁȃȧḁạảấầẩẫậắằẳẵặ",
	c = "çćĉċčḉ",
	e = "èéêëēĕėęěȅȇȩḕḗḙḛḝẹẻẽếềểễệ",
	i = "ìíîïĩīĭįǐȉȋḭḯỉị",
	n = "ñńņňǹṅṇṉṋ",
	o = "òóôõöōŏőơǒǫǭȍȏȫȭȯȱṍṏṑṓọỏốồổỗộớờởỡợ",
	u = "ùúûüũūŭůűųưǔǖǘǚǜȕȗṳṵṷṹṻụủứừửữự",
	y = "ýÿŷȳẏẙỳỵỷỹ",
	D = "ĎḊḌḎḐḒ",
	d = "ďḋḍḏḑḓ",
	G = "ĜĞĠĢǦǴḠ",
	g = "ĝğġģǧǵḡ",
	H = "ĤȞḢḤḦḨḪ",
	h = "ĥȟḣḥḧḩḫẖ",
	J = "Ĵ",
	j = "ĵǰ",
	K = "ĶǨḰḲḴ",
	k = "ķǩḱḳḵ",
	L = "ĹĻĽḶḸḺḼ",
	l = "ĺļľḷḹḻḽ",
	R = "ŔŖŘȐȒṘṚṜṞ",
	r = "ŕŗřȑȓṙṛṝṟ",
	S = "ŚŜŞŠȘṠṢṤṦṨ",
	s = "śŝşšșṡṣṥṧṩ",
	T = "ŢŤȚṪṬṮṰ",
	t = "ţťțṫṭṯṱẗ",
	W = "ŴẀẂẄẆẈ",
	w = "ŵẁẃẅẇẉẘ",
	Z = "ŹŻŽẐẒẔ",
	z = "źżžẑẓẕ",
	B = "ḂḄḆ",
	b = "ḃḅḇ",
	F = "Ḟ",
	f = "ḟ",
	M = "ḾṀṂ",
	m = "ḿṁṃ",
	P = "ṔṖ",
	p = "ṕṗ",
	V = "ṼṾ",
	v = "ṽṿ",
	X = "ẊẌ",
	x = "ẋẍ",
} do
	for _, c in chars(list) do PLAIN[c] = base end
end
function m.normalizeText(s)
	if ascii(s) then return s end
	local c = chars(s)
	for i, x in c do c[i] = PLAIN[x] or x end
	return table.concat(c)
end
function m.trim(s) return (s:match("^%s*(.-)%s*$")) end
function m.padStart(s, n, c) return string.rep(c or " ", math.max(0, n - len(s))) .. s end
function m.padEnd(s, n, c) return s .. string.rep(c or " ", math.max(0, n - len(s))) end
function m.repeat_(s, n) return string.rep(s, n) end
function m.startsWith(s, v) return s:sub(1, #v) == v end
function m.endsWith(s, v) return v == "" or s:sub(-#v) == v end
function m.localeCompare(a, b) return if a < b then -1 elseif a > b then 1 else 0 end
function m.toLocaleString(n)
	local s = str(n)
	local head, tail = s:match("^(-?%d+)(.*)$")
	if not head then return s end
	head = head:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""):gsub("^%-,", "-")
	return head .. tail
end
function m.test(re, s) return exec(re, chars(str(s)), 1) ~= nil end
function m.match(s, re)
	if re.global then
		local out, list, from = arr({}, 0), chars(s), 1
		while true do
			local found, a, b = exec(re, list, from)
			if not found then break end
			out:push(found[0])
			from = math.max(b, a + 1)
		end
		return if out.length > 0 then out else nil
	end
	return (exec(re, chars(s), 1))
end
function m.replace(s, what, with)
	local function put(found)
		if type(with) == "function" then return str(with(JS.unpack(found))) end
		return (with:gsub("%$([&%d])", function(d) return if d == "&" then found[0] else found[tonumber(d)] or "" end))
	end
	if type(what) == "string" then
		local a, b = s:find(what, 1, true)
		return if a then s:sub(1, a - 1) .. put(arr({ [0] = what }, 1)) .. s:sub(b + 1) else s
	end
	local list, from, out = chars(s), 1, {}
	while from <= #list + 1 do
		local found, a, b = exec(what, list, from)
		if not found then break end
		table.insert(out, table.concat(list, "", from, a - 1))
		table.insert(out, put(found))
		if b == a then
			table.insert(out, list[a] or "")
			b = a + 1
		end
		from = b
		if not what.global then break end
	end
	table.insert(out, table.concat(list, "", from))
	return table.concat(out)
end

-- ---------- operators ----------
function JS.or_(a, b) return if truthy(a) then a else b end
function JS.orf(a, f) return if truthy(a) then a else f() end
function JS.andf(a, f) return if truthy(a) then f() else a end
function JS.nn(a, f) return if a ~= nil then a else f() end
function JS.opt(a, f) return if a ~= nil then f(a) else nil end
function JS.typeof(x)
	if x == nil then return "undefined" end
	local t = type(x)
	return if t == "table" then "object" else t
end
function JS.round(x) return floor(x + 0.5) end
function JS.trunc(x) return if x < 0 then math.ceil(x) else floor(x) end
function JS.hypot(...)
	local sum = 0
	for i = 1, select("#", ...) do
		local v = (select(i, ...))
		sum += v * v
	end
	return math.sqrt(sum)
end
local function u32(x)
	if type(x) == "boolean" then return if x then 1 else 0 end
	if type(x) ~= "number" or x ~= x or math.abs(x) == math.huge then return 0 end
	return JS.trunc(x) % 4294967296
end
local function i32(x) return if x >= 2147483648 then x - 4294967296 else x end
function JS.bor(a, b) return i32(bit32.bor(u32(a), u32(b))) end
function JS.band(a, b) return i32(bit32.band(u32(a), u32(b))) end
function JS.bxor(a, b) return i32(bit32.bxor(u32(a), u32(b))) end
function JS.bnot(a) return i32(bit32.bnot(u32(a))) end
function JS.shl(a, b) return i32(bit32.lshift(u32(a), b % 32)) end
function JS.shr(a, b) return i32(bit32.arshift(u32(a), b % 32)) end
function JS.ushr(a, b) return bit32.rshift(u32(a), b % 32) end
function JS.imul(a, b)
	a, b = u32(a), u32(b)
	local low = (a % 65536) * b
	local high = ((a // 65536) * (b % 65536)) % 65536
	return i32((low + high * 65536) % 4294967296)
end
function JS.max(...) return if select("#", ...) == 0 then -math.huge else math.max(...) end
function JS.min(...) return if select("#", ...) == 0 then math.huge else math.min(...) end
function JS.parseInt(s, base) return tonumber(str(s):match("^%s*([+-]?%w+)") or "", base or 10) or tonumber(str(s):match("^%s*([+-]?%d+)")) or NaN end
function JS.parseFloat(s) return tonumber(str(s):match("^%s*([+-]?%d*%.?%d*)")) or NaN end
function JS.isNaN(x) x = JS.num(x) return x ~= x end
function JS.isFinite(x) return JS.Number.isFinite(JS.num(x)) end

JS.Math = { sin = math.sin, cos = math.cos, abs = math.abs, min = math.min, max = math.max, floor = math.floor, ceil = math.ceil, sqrt = math.sqrt, atan2 = math.atan2, exp = math.exp, PI = math.pi, sign = math.sign, round = JS.round, hypot = JS.hypot, random = math.random }
local function callable(t, f)
	return setmetatable(t, { __call = function(_, ...) return f(...) end })
end
JS.Number = callable({
	isInteger = function(x) return type(x) == "number" and x == floor(x) and math.abs(x) ~= math.huge end,
	isFinite = function(x) return type(x) == "number" and x == x and math.abs(x) ~= math.huge end,
	MAX_SAFE_INTEGER = 9007199254740991, EPSILON = 2.220446049250313e-16,
}, JS.num)
JS.String = callable({ fromCharCode = function(...) return utf8.char(...) end }, str)
JS.Boolean = callable({}, truthy)
local function newArr(n, ...)
	if type(n) == "number" and select("#", ...) == 0 then return arr({}, n) end
	return JS.pack(n, ...)
end
JS.Array = callable({
	new = newArr,
	isArray = isArr,
	from = function(x, f)
		local a = if type(x) == "table" and getmetatable(x) == nil then arr({}, x.length or 0) else JS.cat(x)
		return if f then a:map(f) else a
	end,
	of = JS.pack,
}, newArr)
local function typed(x) return if type(x) == "number" then arr({}, x):fill(0) else JS.cat(x) end
for _, name in { "Float32Array", "Uint8Array", "Uint8ClampedArray", "Uint16Array", "Uint32Array", "Int32Array" } do
	JS[name] = { new = typed }
end
JS.Error = { new = function(message) return { message = message, stack = message } end }

local Obj = {}
JS.Object = Obj
function Obj.keys(o)
	local out = arr({}, 0)
	if o == nil or type(o) ~= "table" then return out end
	if isArr(o) then return o:keys():map(str) end
	local nums, seen, rest = {}, {}, {}
	for k in next, o do
		if type(k) == "number" then table.insert(nums, k) end
	end
	table.sort(nums)
	for _, k in nums do out:push(str(k)) end
	for _, k in order[o] or {} do
		if type(k) == "string" and not seen[k] and rawget(o, k) ~= nil then
			seen[k] = true
			out:push(k)
		end
	end
	for k in next, o do
		if type(k) == "string" and not seen[k] then table.insert(rest, k) end
	end
	table.sort(rest)
	for _, k in rest do out:push(k) end
	return out
end
function Obj.values(o)
	return Obj.keys(o):map(function(k) return o[key(k)] end)
end
function Obj.entries(o)
	return Obj.keys(o):map(function(k) return arr({ [0] = k, o[key(k)] }, 2) end)
end
function Obj.fromEntries(list)
	local out = {}
	for _, e in each(list) do JS.put(out, e[0], e[1]) end
	return out
end
function Obj.assign(to, ...)
	for i = 1, select("#", ...) do
		local from = (select(i, ...))
		if type(from) == "table" then
			for _, k in each(Obj.keys(from)) do JS.put(to, k, from[key(k)]) end
		end
	end
	return to
end
function Obj.hasOwn(o, k) return rawget(o, key(k)) ~= nil end
function Obj.freeze(o) return o end

-- ---------- JSON ----------
local JSON = {}
JS.JSON = JSON
local ESC = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }
function JSON.stringify(v)
	if v == nil then return "null" end
	if type(v) == "boolean" then return tostring(v) end
	if type(v) == "number" then return if v ~= v or math.abs(v) == math.huge then "null" else str(v) end
	if type(v) == "string" then
		return '"' .. v:gsub('[%c"\\]', function(c) return ESC[c] or string.format("\\u%04x", c:byte()) end) .. '"'
	end
	local parts = {}
	if isArr(v) then
		for i = 0, v.length - 1 do parts[i + 1] = JSON.stringify(v[i]) end
		return "[" .. table.concat(parts, ",") .. "]"
	end
	for _, k in each(Obj.keys(v)) do
		local x = v[key(k)]
		if type(x) ~= "function" then table.insert(parts, JSON.stringify(k) .. ":" .. JSON.stringify(x)) end
	end
	return "{" .. table.concat(parts, ",") .. "}"
end
function JSON.parse(s)
	local i = 1
	local value
	local function space() i = s:find("[^%s]", i) or #s + 1 end
	local function text()
		local out = {}
		i += 1
		while true do
			local a = s:find('["\\]', i)
			if not a then error("bad JSON") end
			table.insert(out, s:sub(i, a - 1))
			if s:sub(a, a) == '"' then
				i = a + 1
				return table.concat(out)
			end
			local e = s:sub(a + 1, a + 1)
			i = a + 2
			if e == "u" then
				table.insert(out, utf8.char(tonumber(s:sub(i, i + 3), 16) :: number))
				i += 4
			else
				table.insert(out, ({ n = "\n", t = "\t", r = "\r", b = "\b", f = "\f" })[e] or e)
			end
		end
	end
	value = function()
		space()
		local c = s:sub(i, i)
		if c == '"' then return text() end
		if c == "{" then
			local out = {}
			i += 1
			space()
			if s:sub(i, i) == "}" then
				i += 1
				return out
			end
			while true do
				space()
				local k = text()
				space()
				i += 1
				JS.put(out, k, value())
				space()
				local d = s:sub(i, i)
				i += 1
				if d == "}" then return out elseif d ~= "," then error("bad JSON") end
			end
		end
		if c == "[" then
			local out = arr({}, 0)
			i += 1
			space()
			if s:sub(i, i) == "]" then
				i += 1
				return out
			end
			while true do
				out:push(value())
				space()
				local d = s:sub(i, i)
				i += 1
				if d == "]" then return out elseif d ~= "," then error("bad JSON") end
			end
		end
		local w = s:match("^[%w%.%+%-]+", i) or error("bad JSON")
		i += #w
		if w == "true" then return true elseif w == "false" then return false elseif w == "null" then return nil end
		return tonumber(w) or error("bad JSON")
	end
	return value()
end
function JS.structuredClone(v) return JSON.parse(JSON.stringify(v)) end

-- ---------- time ----------
local began = os.clock()
JS.now = function() return (os.clock() - began) * 1000 end -- tests replace this
JS.performance = { now = function() return JS.now() end }
JS.Date = { now = function() return os.time() * 1000 end, new = function() return JS.stub() end }
local timers, timerId = {}, 0
function JS.setTimeout(f, ms, ...)
	timerId += 1
	timers[timerId] = { at = JS.now() + (ms or 0), f = f, args = table.pack(...) }
	return timerId
end
function JS.setInterval(f, ms)
	local id = JS.setTimeout(f, ms)
	timers[id].every = math.max(ms or 0, 10)
	return id
end
function JS.clearTimeout(id)
	if id ~= nil then timers[id] = nil end
end
JS.clearInterval = JS.clearTimeout
JS.requestAnimationFrame = function() return 0 end
function JS.tick() -- call once a frame
	local due = {}
	for id, t in timers do
		if t.at <= JS.now() then table.insert(due, id) end
	end
	table.sort(due)
	for _, id in due do
		local t = timers[id]
		if t then
			if t.every then t.at = JS.now() + t.every else timers[id] = nil end
			t.f(table.unpack(t.args, 1, t.args.n))
		end
	end
end

-- ---------- saves ----------
local saved = {}
JS.saved = saved
JS.onSave = function() end
JS.localStorage = {
	getItem = function(k) return saved[k] end,
	setItem = function(k, v)
		saved[k] = str(v)
		JS.onSave(k)
	end,
	removeItem = function(k)
		saved[k] = nil
		JS.onSave(k)
	end,
}
JS.sessionStorage = { getItem = function() return nil end, setItem = function() end, removeItem = function() end }

JS.innerWidth, JS.innerHeight = 1280, 720
JS.window = { addEventListener = function() end, removeEventListener = function() end, innerWidth = 1280, innerHeight = 720 }
JS.navigator = { onLine = true, maxTouchPoints = 0, userAgent = "Roblox" }
JS.location = { search = "", pathname = "/", origin = "", hostname = "roblox", hash = "", href = "" }
JS.matchMedia = function() return { matches = false, addEventListener = function() end } end
JS.console = { error = function(...) print("[game error]", ...) end, log = print, warn = print }
JS.Promise = { resolve = function() return Stub end, all = function() return Stub end, new = function() return Stub end }

return JS
