-- A stand-in for Roblox, for testing outside Studio. Refuses property names, types and enums that Roblox doesn't have.
local API = API_TABLE
local F = { clock = 0, problems = {}, warnings = {}, made = 0, sets = 0 }
local function bad(m) local w = debug.traceback(m, 3) if not F.problems[w] then F.problems[w] = true table.insert(F.problems, w) end end
local function class(name, make, meta)
	meta.__index = meta.__index or meta
	meta.__type = name
	return make
end
-- numbers
local V3 = {}
local function v3(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3) end
V3.kind = "Vector3"
V3.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X ^ 2 + v.Y ^ 2 + v.Z ^ 2) end
	if k == "Unit" then local m = v.Magnitude return v3(v.X / m, v.Y / m, v.Z / m) end
	if k == "Cross" then return function(a, b) return v3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end end
	if k == "Dot" then return function(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end end
	error("Vector3 has no " .. tostring(k), 2)
end
V3.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__mul = function(a, b)
	if type(a) == "number" then a, b = b, a end
	if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end
	return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V3.__div = function(a, b) return v3(a.X / b, a.Y / b, a.Z / b) end
V3.__unm = function(a) return v3(-a.X, -a.Y, -a.Z) end
V3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
Vector3 = { new = v3, zero = v3(), one = v3(1, 1, 1), xAxis = v3(1), yAxis = v3(0, 1), zAxis = v3(0, 0, 1) }
Vector3.fromNormalId = function(n) return ({ Right = v3(1), Top = v3(0, 1), Back = v3(0, 0, 1), Left = v3(-1), Bottom = v3(0, -1), Front = v3(0, 0, -1) })[n.Name] end
local CF = { kind = "CFrame" }
local function cf(p, m) return setmetatable({ p = p, m = m }, CF) end
local I = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
local function mm(a, b)
	local r = {}
	for i = 0, 2 do for j = 0, 2 do r[i * 3 + j + 1] = a[i * 3 + 1] * b[j + 1] + a[i * 3 + 2] * b[j + 4] + a[i * 3 + 3] * b[j + 7] end end
	return r
end
local function mv(m, v) return v3(m[1] * v.X + m[2] * v.Y + m[3] * v.Z, m[4] * v.X + m[5] * v.Y + m[6] * v.Z, m[7] * v.X + m[8] * v.Y + m[9] * v.Z) end
CF.__index = function(c, k)
	if k == "Position" then return c.p end
	if k == "LookVector" then return v3(-c.m[3], -c.m[6], -c.m[9]) end
	if k == "Orthonormalize" then return function(s) return s end end
	error("CFrame has no " .. tostring(k), 2)
end
CF.__mul = function(a, b)
	if getmetatable(b) == V3 then return a.p + mv(a.m, b) end
	return cf(a.p + mv(a.m, b.p), mm(a.m, b.m))
end
local function rx(a) local c, s = math.cos(a), math.sin(a) return { 1, 0, 0, 0, c, -s, 0, s, c } end
local function ry(a) local c, s = math.cos(a), math.sin(a) return { c, 0, s, 0, 1, 0, -s, 0, c } end
local function rz(a) local c, s = math.cos(a), math.sin(a) return { c, -s, 0, s, c, 0, 0, 0, 1 } end
CFrame = {
	new = function(x, y, z) if type(x) == "table" then return cf(x, I) end return cf(v3(x, y, z), I) end,
	Angles = function(x, y, z) return cf(v3(), mm(mm(rx(x), ry(y)), rz(z))) end,
	fromEulerAnglesYXZ = function(x, y, z) return cf(v3(), mm(mm(ry(y), rx(x)), rz(z))) end,
	fromAxisAngle = function() return cf(v3(), I) end,
	lookAt = function(a, b)
		local f = (b - a).Unit
		local r = f:Cross(v3(0, 1, 0)).Unit
		local u = r:Cross(f)
		return cf(a, { r.X, u.X, -f.X, r.Y, u.Y, -f.Y, r.Z, u.Z, -f.Z })
	end,
}
CFrame.identity = CFrame.new(0, 0, 0)
local function plain(kind, fields)
	local meta = { kind = kind }
	meta.__index = function(_, k) error(kind .. " has no " .. tostring(k), 2) end
	meta.__eq = function(a, b) for _, f in fields do if rawget(a, f) ~= rawget(b, f) then return false end end return true end
	return function(...)
		local t = {}
		for i, f in fields do t[f] = (select(i, ...)) or 0 if t[f] ~= t[f] then bad("not a number in " .. kind) end end
		return setmetatable(t, meta)
	end, meta
end
local c3, c3m = plain("Color3", { "R", "G", "B" })
c3m.__index = function(a, k) if k == "Lerp" then return function(s, b, f) return c3(s.R + (b.R - s.R) * f, s.G + (b.G - s.G) * f, s.B + (b.B - s.B) * f) end end error("Color3 has no " .. tostring(k), 2) end
local function hsv(h, s, v)
	local i = math.floor(h * 6) % 6
	local f = h * 6 - math.floor(h * 6)
	local a, b, c = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
	return c3(table.unpack(({ [0] = { v, c, a }, { b, v, a }, { a, v, c }, { a, b, v }, { c, a, v }, { v, a, b } })[i]))
end
Color3 = { fromHSV = hsv, new = c3, fromRGB = function(r, g, b) return c3((r or 0) / 255, (g or 0) / 255, (b or 0) / 255) end, fromHex = function(h) h = h:gsub("#", "") assert(#h == 6 or #h == 3, "bad hex " .. h) if #h == 3 then h = h:gsub("%x", "%0%0") end return c3(tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255) end }
local v2 = plain("Vector2", { "X", "Y" })
Vector2 = { new = v2, zero = v2(0, 0) }
local ud = plain("UDim", { "Scale", "Offset" })
UDim = { new = ud }
Random = { new = function() return { NextNumber = function(_, a, b) return if a then a + math.random() * (b - a) else math.random() end, NextInteger = function(_, a, b) return math.random(a, b) end } end }
NumberRange = { new = function(a, b) return setmetatable({ Min = a, Max = b or a }, { kind = "NumberRange" }) end }
PhysicalProperties = { new = function() return setmetatable({}, { kind = "PhysicalProperties" }) end }
local ud2 = plain("UDim2", { "sx", "ox", "sy", "oy" })
UDim2 = { new = ud2, fromScale = function(x, y) return ud2(x, 0, y, 0) end, fromOffset = function(x, y) return ud2(0, x, 0, y) end }
local function keys(name)
	return { new = function(a, b)
		if type(a) == "table" and #a > 0 then
			if a[1].Time ~= 0 or a[#a].Time ~= 1 then bad(name .. " must run from 0 to 1") end
			if #a > 20 then bad(name .. " has too many points") end
			for i = 2, #a do if a[i].Time < a[i - 1].Time then bad(name .. " is out of order") end end
		end
		return setmetatable({ Keypoints = a }, { kind = name })
	end }
end
ColorSequence, NumberSequence = keys("ColorSequence"), keys("NumberSequence")
ColorSequenceKeypoint = { new = plain("ColorSequenceKeypoint", { "Time", "Value" }) }
NumberSequenceKeypoint = { new = plain("NumberSequenceKeypoint", { "Time", "Value" }) }
Enum = setmetatable({}, { __index = function(t, name)
	local list = API.enums[name] or error("no Enum." .. tostring(name), 2)
	local e, items = { }, {}
	for k, v in list do
		e[k] = setmetatable({ Name = k, Value = v }, { kind = "Enum." .. name, __index = function(_, x) error("enum item has no " .. tostring(x), 2) end })
		table.insert(items, e[k])
	end
	e.GetEnumItems = function() return items end
	rawset(t, name, setmetatable(e, { __index = function(_, k) error("no Enum." .. name .. "." .. tostring(k), 2) end }))
	return e
end })
local function signal()
	local s = { list = {} }
	function s:Connect(f) table.insert(s.list, f) return { Disconnect = function() local i = table.find(s.list, f) if i then table.remove(s.list, i) end end } end
	function s:Fire(...) for _, f in table.clone(s.list) do f(...) end end
	return s
end
local state = setmetatable({}, { __mode = "k" })
F.state = state
local make
local METHODS = {
	GetChildren = function(o) return table.clone(state[o].kids) end,
	FindFirstChild = function(o, n) for _, k in state[o].kids do if state[k].p.Name == n then return k end end return nil end,
	WaitForChild = function(o, n) for _, k in state[o].kids do if state[k].p.Name == n then return k end end error("WaitForChild would wait for ever: " .. n, 2) end,
	Destroy = function(o)
		for _, k in table.clone(state[o].kids) do k:Destroy() end
		if state[o].p.Parent then local l = state[state[o].p.Parent].kids table.remove(l, table.find(l, o)) end
		state[o].p.Parent, state[o].dead = nil, true
	end,
	SetAttribute = function(o, k, v) state[o].attrs[k] = v end,
	GetAttribute = function(o, k) return state[o].attrs[k] end,
	GetPropertyChangedSignal = function(o, k) local s = state[o] s.watch[k] = s.watch[k] or signal() return s.watch[k] end,
	Play = function() F.sounds = (F.sounds or 0) + 1 end,
	BulkMoveTo = function(_, parts, frames) F.moved = #parts for i, p in parts do local q = frames[i].p if q.X ~= q.X or q.Y ~= q.Y or q.Z ~= q.Z then bad("part moved to a broken place") end state[p].p.CFrame = frames[i] end end,
	GetTextSize = function(_, s, size) return v2((utf8.len(s) or #s) * size * 0.46, size) end,
	GetGuiInset = function() return v2(0, 58), v2(0, 0) end,
	GetFocusedTextBox = function() return nil end,
	SetCoreGuiEnabled = function() end,
	BindToRenderStep = function(_, _, _, f) F.frame = f end,
	GetDataStore = function() return { GetAsync = function(_, k) return F.store and F.store[k] end, SetAsync = function(_, k, v) if F.storeFails then error('store is down') end F.store = F.store or {} F.store[k] = v end } end,
	InvokeServer = function(o, ...) if F.slow and coroutine.isyieldable() then table.insert(F.slow, coroutine.running()) coroutine.yield() end return o.OnServerInvoke(F.player, ...) end,
	FireServer = function(o, ...) if F.toServer and F.toServer(o, ...) then return end o.OnServerEvent:Fire(F.player, ...) end,
	FireClient = function(o, p, ...) if F.toClient then F.toClient(o, p, ...) else o.OnClientEvent:Fire(...) end end,
	GetPlayers = function() return { F.player } end,
	IsStudio = function() return F.live ~= true end,
	GetPlayerByUserId = function(_, id) return if id == 1 then F.player else nil end,
	GetPolicyInfoForPlayerAsync = function() return { ArePaidRandomItemsRestricted = F.restricted == true } end,
	GetProductInfo = function(_, id) return { PriceInRobux = F.prices and F.prices[id] } end,
	PromptProductPurchase = function(_, p, id) F.prompted = id end,
	BindToClose = function(_, f) F.close = f end,
}
local WANT = { Color3 = "Color3", Vector2 = "Vector2", Vector3 = "Vector3", UDim2 = "UDim2", UDim = "UDim", CFrame = "CFrame", CoordinateFrame = "CFrame", ColorSequence = "ColorSequence", NumberSequence = "NumberSequence", string = "string", bool = "boolean", int = "number", float = "number", double = "number", int64 = "number", Content = "string", ContentId = "string" }
local ometa = {}
ometa.kind = "Instance"
ometa.__index = function(o, k)
	local s = state[o]
	local kind = API.classes[s.class][2][k]
	if not kind then
		local kid = METHODS.FindFirstChild(o, k)
		if kid then return kid end
		error(k .. " is not a member of " .. s.class .. " " .. tostring(s.p.Name), 2)
	end
	if kind == "f" then return METHODS[k] or error("the stand-in has no method " .. k, 2) end
	if kind == "e" then s.ev[k] = s.ev[k] or signal() return s.ev[k] end
	if k == "ClassName" then return s.class end
	if s.p[k] ~= nil then return s.p[k] end
	if k == "AbsolutePosition" or k == "CanvasPosition" then return v2(0, 0) end
	if k == "AbsoluteSize" then return v2(100, 100) end
	if k == "MenuIsOpen" then return false end
	return nil
end
ometa.__newindex = function(o, k, v)
	local s = state[o]
	F.sets += 1
	if s.dead then bad("changed a destroyed " .. s.class .. "." .. k) end
	local kind = API.classes[s.class][2][k]
	if kind == "c" then s.p[k] = v return end
	if not kind then bad(s.class .. " has no property " .. tostring(k)) return end
	if kind:sub(1, 1) ~= "p" then bad(s.class .. "." .. k .. " can't be set") return end
	local cat, want = kind:match("^p:(%w+):(%w+)")
	local got = type(v) == "table" and getmetatable(v) and getmetatable(v).kind or type(v)
	local need = if cat == "Enum" then "Enum." .. want elseif cat == "Class" then "Instance" else WANT[want]
	if need and got ~= need and not (v == nil and cat == "Class") and not (got == "number" and need == "string") then bad(`{s.class}.{k} needs {need}, got {got}`) end
	if v ~= v then bad(s.class .. "." .. k .. " is not a number") end
	if k == "Parent" then
		if s.p.Parent then local l = state[s.p.Parent].kids table.remove(l, table.find(l, o)) end
		if v then table.insert(state[v].kids, o) end
	end
	s.p[k] = v
	if s.watch[k] then s.watch[k]:Fire() end
end
make = function(c, name, free)
	local info = API.classes[c] or error("no class " .. c, 3)
	if not info[1] and not free then error(c .. " can't be created", 3) end
	F.made += 1
	local o = setmetatable({}, ometa)
	state[o] = { class = c, p = { Name = name or c }, kids = {}, attrs = {}, ev = {}, watch = {} }
	return o
end
Instance = { new = function(c, parent) local o = make(c) if parent then o.Parent = parent end return o end }
local services = {}
game = make("DataModel", "Game", true)
state[game].service = true
local gmeta = getmetatable(game)
METHODS.Clone = function(o)
	local c = make(state[o].class, nil, true)
	for k, v in state[o].p do if k ~= "Parent" then state[c].p[k] = v end end
	for k, v in state[o].attrs do state[c].attrs[k] = v end
	for _, k in state[o].kids do k:Clone().Parent = c end
	return c
end
METHODS.GetService = function(_, n) if not services[n] then services[n] = make(n, n, true) services[n].Parent = game end return services[n] end
workspace = game:GetService("Workspace")
workspace.CurrentCamera = make("Camera", "Camera", true)
state[workspace.CurrentCamera].p.ViewportSize = v2(1280, 720)
local Players = game:GetService("Players")
F.player = make("Player", "Tester", true)
state[F.player].p.UserId = 1
F.player.Parent = Players
state[Players].p.LocalPlayer = F.player
make("PlayerGui", "PlayerGui", true).Parent = F.player
for _, n in { "Lighting", "ReplicatedStorage", "SoundService", "StarterGui" } do game:GetService(n) end
F.warn = function(...) local t = table.concat({ ... }, " ") table.insert(F.warnings, t) end
warn = F.warn
task = { wait = function() end, spawn = function(f, ...) coroutine.wrap(f)(...) end, delay = function() end, defer = function(f, ...) f(...) end }
-- scripts
local loaded = {}
F.scripts = {}
function F.module(path, f)
	local at = game
	local parts = path:split("/")
	for i, n in parts do
		local kid = METHODS.FindFirstChild(at, n)
		if not kid then
			kid = if i == 1 then game:GetService(n) else make(if i == #parts then "ModuleScript" else "Folder", n)
			kid.Parent = at
		end
		at = kid
	end
	F.scripts[at] = f
	return at
end
function require(o)
	if loaded[o] == nil then loaded[o] = { F.scripts[o](o) } end
	return loaded[o][1]
end
-- the server has its own copy of every module
local serverLoaded = {}
function F.serverRequire(o)
	if serverLoaded[o] == nil then serverLoaded[o] = { F.scripts[o](o, F.serverRequire) } end
	return serverLoaded[o][1]
end
local realclock = os.clock
F.real = realclock
os = setmetatable({ clock = function() return F.clock end }, { __index = os })
FAKE = F
