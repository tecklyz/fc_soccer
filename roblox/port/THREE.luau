-- The parts of Three.js the match rules use: vectors, rotations and a tree of positions. Drawing is done by Roblox.
return function(JS)
	local THREE = {}
	local V3 = {}
	V3.__index = V3
	local function v3(x, y, z) return setmetatable({ x = x or 0, y = y or 0, z = z or 0 }, V3) end
	THREE.Vector3 = { new = v3 }
	function V3:set(x, y, z) self.x, self.y, self.z = x, y, z return self end
	function V3:setScalar(s) return self:set(s, s, s) end
	function V3:setX(x) self.x = x return self end
	function V3:setY(y) self.y = y return self end
	function V3:setZ(z) self.z = z return self end
	function V3:clone() return v3(self.x, self.y, self.z) end
	function V3:copy(v) return self:set(v.x, v.y, v.z) end
	function V3:add(v) return self:set(self.x + v.x, self.y + v.y, self.z + v.z) end
	function V3:sub(v) return self:set(self.x - v.x, self.y - v.y, self.z - v.z) end
	function V3:addVectors(a, b) return self:set(a.x + b.x, a.y + b.y, a.z + b.z) end
	function V3:subVectors(a, b) return self:set(a.x - b.x, a.y - b.y, a.z - b.z) end
	function V3:addScaledVector(v, s) return self:set(self.x + v.x * s, self.y + v.y * s, self.z + v.z * s) end
	function V3:multiplyScalar(s) return self:set(self.x * s, self.y * s, self.z * s) end
	function V3:multiply(v) return self:set(self.x * v.x, self.y * v.y, self.z * v.z) end
	function V3:negate() return self:multiplyScalar(-1) end
	function V3:dot(v) return self.x * v.x + self.y * v.y + self.z * v.z end
	function V3:cross(v) return self:set(self.y * v.z - self.z * v.y, self.z * v.x - self.x * v.z, self.x * v.y - self.y * v.x) end
	function V3:lengthSq() return self:dot(self) end
	function V3:length() return math.sqrt(self:dot(self)) end
	function V3:normalize()
		local n = self:length()
		return self:multiplyScalar(if n > 0 then 1 / n else 1)
	end
	function V3:distanceTo(v) return math.sqrt((self.x - v.x) ^ 2 + (self.y - v.y) ^ 2 + (self.z - v.z) ^ 2) end
	function V3:lerp(v, t) return self:set(self.x + (v.x - self.x) * t, self.y + (v.y - self.y) * t, self.z + (v.z - self.z) * t) end
	function V3:lerpVectors(a, b, t) return self:copy(a):lerp(b, t) end
	function V3:divideScalar(s) return self:multiplyScalar(1 / s) end
	function V3:crossVectors(a, b) return self:copy(a):cross(b) end
	function V3:setLength(n) return self:normalize():multiplyScalar(n) end
	function V3:clampLength(a, b) return self:setLength(math.clamp(self:length(), a, b)) end
	function V3:applyQuaternion(q)
		local x, y, z = self.x, self.y, self.z
		local ix, iy, iz = q.w * x + q.y * z - q.z * y, q.w * y + q.z * x - q.x * z, q.w * z + q.x * y - q.y * x
		local iw = -q.x * x - q.y * y - q.z * z
		return self:set(ix * q.w - iw * q.x - iy * q.z + iz * q.y, iy * q.w - iw * q.y - iz * q.x + ix * q.z, iz * q.w - iw * q.z - ix * q.y + iy * q.x)
	end
	-- a point on the screen (-1..1) becomes a point one metre in front of the camera, in that direction
	function V3:unproject(camera)
		local eye = camera.position
		local f = (camera.lookingAt or v3()):clone():sub(eye):normalize()
		local right = f:clone():cross(v3(0, 1, 0)):normalize()
		local up = right:clone():cross(f)
		local h = math.tan(math.rad(camera.fov) / 2)
		local x, y = self.x * h * camera.aspect, self.y * h
		return self:copy(eye):add(f):addScaledVector(right, x):addScaledVector(up, y)
	end
	function V3:project(camera)
		local eye = camera.position
		local f = (camera.lookingAt or v3()):clone():sub(eye):normalize()
		local right = f:clone():cross(v3(0, 1, 0)):normalize()
		local up = right:clone():cross(f)
		local d = self:clone():sub(eye)
		local z, h = d:dot(f), math.tan(math.rad(camera.fov) / 2)
		if z <= 0.01 then return self:set(0, 0, 2) end
		return self:set(d:dot(right) / (z * h * camera.aspect), d:dot(up) / (z * h), 0.5)
	end
	THREE.Vector2 = { new = function(x, y) return v3(x, y, 0) end }

	local Q = {}
	Q.__index = Q
	local function quat(x, y, z, w) return setmetatable({ x = x or 0, y = y or 0, z = z or 0, w = w or 1 }, Q) end
	THREE.Quaternion = { new = quat }
	function Q:set(x, y, z, w) self.x, self.y, self.z, self.w = x, y, z, w return self end
	function Q:copy(q) return self:set(q.x, q.y, q.z, q.w) end
	function Q:clone() return quat(self.x, self.y, self.z, self.w) end
	local function times(a, b)
		return a.x * b.w + a.w * b.x + a.y * b.z - a.z * b.y, a.y * b.w + a.w * b.y + a.z * b.x - a.x * b.z,
			a.z * b.w + a.w * b.z + a.x * b.y - a.y * b.x, a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z
	end
	function Q:multiply(q) return self:set(times(self, q)) end
	function Q:premultiply(q) return self:set(times(q, self)) end
	function Q:multiplyQuaternions(a, b) return self:set(times(a, b)) end
	function Q:normalize()
		local n = math.sqrt(self.x ^ 2 + self.y ^ 2 + self.z ^ 2 + self.w ^ 2)
		if n == 0 then return self:set(0, 0, 0, 1) end
		return self:set(self.x / n, self.y / n, self.z / n, self.w / n)
	end
	function Q:setFromAxisAngle(a, angle)
		local s = math.sin(angle / 2)
		return self:set(a.x * s, a.y * s, a.z * s, math.cos(angle / 2))
	end
	function Q:setFromUnitVectors(a, b)
		local r = a:dot(b) + 1
		if r < 1e-6 then
			if math.abs(a.x) > math.abs(a.z) then self:set(-a.y, a.x, 0, 0) else self:set(0, -a.z, a.y, 0) end
		else
			self:set(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x, r)
		end
		return self:normalize()
	end
	function Q:slerp(q, t)
		local c = self.x * q.x + self.y * q.y + self.z * q.z + self.w * q.w
		local s = if c < 0 then -1 else 1
		c = math.min(1, math.abs(c))
		local a, b = 1 - t, t
		if c < 0.9995 then
			local angle = math.acos(c)
			a, b = math.sin((1 - t) * angle) / math.sin(angle), math.sin(t * angle) / math.sin(angle)
		end
		b *= s
		return self:set(self.x * a + q.x * b, self.y * a + q.y * b, self.z * a + q.z * b, self.w * a + q.w * b):normalize()
	end

	local C = {}
	C.__index = C
	function C:set(c)
		if type(c) == "string" then c = tonumber((c:gsub("#", "")), 16) or 0 end
		if type(c) == "number" then
			self.r, self.g, self.b = c // 65536 % 256 / 255, c // 256 % 256 / 255, c % 256 / 255
		elseif type(c) == "table" then
			self.r, self.g, self.b = c.r, c.g, c.b
		end
		return self
	end
	C.copy = C.set
	function C:lerp(c, t)
		self.r += (c.r - self.r) * t
		self.g += (c.g - self.g) * t
		self.b += (c.b - self.b) * t
		return self
	end
	function C:multiplyScalar(s) self.r *= s self.g *= s self.b *= s return self end
	THREE.Color = {}
	function THREE.Color.new(c, g, b)
		local color = setmetatable({ r = 1, g = 1, b = 1 }, C)
		if g then color.r, color.g, color.b = c, g, b else color:set(c) end
		color.convertSRGBToLinear = function() return color end
		color.setHex = function(h) return color:set(h) end
		color.setRGB = function(r, g2, b2) color.r, color.g, color.b = r, g2, b2 return color end
		color.setHSL = function() return color end
		color.offsetHSL = function() return color end
		color.getHex = function() return math.round(color.r * 255) * 65536 + math.round(color.g * 255) * 256 + math.round(color.b * 255) end
		color.getHexString = function() return string.format("%06x", color.getHex()) end
		color.getStyle = function() return "#" .. color.getHexString() end
		color.clone = function() return THREE.Color.new(color.r, color.g, color.b) end
		return color
	end

	-- A thing with a place in the scene
	local O = {}
	O.__index = function(_, k) return O[k] end
	function O:add(...)
		for _, child in { ... } do
			if type(child) == "table" and rawget(child, "children") then
				child.parent = self
				self.children:push(child)
			end
		end
		return self
	end
	function O:remove(...)
		for _, child in { ... } do
			local i = JS.m.indexOf(self.children, child)
			if i >= 0 then self.children:splice(i, 1) end
		end
	end
	local function object(geometry, material)
		local o = setmetatable({
			position = v3(), scale = v3(1, 1, 1), quaternion = quat(), rotation = v3(), up = v3(0, 1, 0), children = JS.arr({}, 0),
			visible = true, userData = {}, geometry = geometry, material = material, renderOrder = 0, castShadow = false,
			matrix = JS.stub(), matrixWorld = JS.stub(), layers = JS.stub(), aspect = 1, fov = 42,
		}, O)
		o.rotation.order = "XYZ"
		o.traverse = function(f)
			f(o)
			for _, c in JS.each(o.children) do
				if c.traverse then c.traverse(f) end
			end
		end
		o.remove = function(...)
			if (...) == o then return O.remove(...) end
			return O.remove(o, ...)
		end
		o.getWorldPosition = function(out) return out:copy(o.position) end
		o.getWorldQuaternion = function(out) return out:copy(o.quaternion) end
		o.lookAt = function(x, y, z) o.lookingAt = if type(x) == "table" then x:clone() else v3(x, y, z) end
		o.worldToLocal = function(v) return v end
		o.localToWorld = function(v) return v end
		for _, name in { "updateMatrixWorld", "updateMatrix", "updateProjectionMatrix", "updateWorldMatrix", "rotateX", "rotateY", "rotateZ", "rotateOnWorldAxis", "translateY" } do
			o[name] = function() return o end
		end
		return o
	end
	for _, name in { "Mesh", "SkinnedMesh", "InstancedMesh", "Group", "Object3D", "Scene", "PerspectiveCamera", "OrthographicCamera", "Points", "Sprite", "LineSegments", "Line", "Bone" } do
		THREE[name] = { new = object }
	end
	for _, name in { "DirectionalLight", "HemisphereLight", "AmbientLight", "PointLight", "SpotLight" } do
		THREE[name] = { new = function()
			local light = object()
			light.shadow, light.target, light.color, light.intensity = JS.stub(), object(), THREE.Color.new(0xffffff), 1
			return light
		end }
	end
	-- geometries, materials, textures and settings don't matter to the rules
	return setmetatable(THREE, { __index = function(t, name)
		local class = { new = function(options)
			local thing = { userData = {} }
			if name:find("Geometry$") then
				thing.attributes = { position = JS.stub({ count = 0 }), normal = JS.stub({ count = 0 }), uv = JS.stub({ count = 0 }) }
				thing.parameters = {}
			end
			if type(options) == "table" and getmetatable(options) == nil then
				for k, v in options do thing[k] = v end
				if options.color ~= nil and type(options.color) == "number" then thing.color = THREE.Color.new(options.color) end
			end
			thing.clone = function() return t[name].new(options) end
			return JS.stub(thing)
		end }
		rawset(t, name, class)
		return class
	end })
end
