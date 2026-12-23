-- Draws the match: stadium, players, referee, ball and camera. Positions and poses come from the game code.
local Lighting = game:GetService("Lighting")
local View = {}

local M = 3 -- studs per metre
local WHITE = Color3.new(1, 1, 1)
local Game, folder, rigs, parked = nil, nil, {}, CFrame.new(0, -500, 0)
local ballPart, ringPart, conePart, yardParts
local ballSpin = CFrame.new()

local function hex(n) return Color3.fromRGB(n // 65536 % 256, n // 256 % 256, n % 256) end

local function part(name, size, color, parent, props)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color = name, size, color
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for key, value in props or {} do
		p[key] = value
	end
	p.Parent = parent
	return p
end

-- ---------- stadium: same measurements as the website's pitch, in metres ----------
local function stadium()
	local FL, FW, GW, GH = Game.FL, Game.FW, Game.GW, Game.GH
	local s = Instance.new("Folder")
	s.Name = "Stadium"
	s.Parent = folder
	local function put(name, x, y, z, w, h, d, color, props)
		local p = part(name, Vector3.new(w, h, d) * M, color, s, props)
		p.CFrame = CFrame.new(x * M, y * M, z * M)
		return p
	end
	put("Apron", 0, -0.52, 0, 170, 1, 130, hex(0x1d4a22), { Material = Enum.Material.Grass })
	put("Grass", 0, -0.5, 0, FL * 2 + 14, 1, FW * 2 + 12, hex(0x2c7433))
	local stripe = 2 * FL / 14
	for i = 0, 13, 2 do
		put("Stripe", -FL + (i + 0.5) * stripe, -0.495, 0, stripe, 1, FW * 2 + 12, hex(0x348540))
	end
	local function line(x0, z0, x1, z1)
		local w, d = math.max(math.abs(x1 - x0), 0.16), math.max(math.abs(z1 - z0), 0.16)
		put("Line", (x0 + x1) / 2, 0.008, (z0 + z1) / 2, w, 0.02, d, WHITE, { CastShadow = false })
	end
	local function box(x0, z0, x1, z1)
		line(x0, z0, x1, z0)
		line(x0, z1, x1, z1)
		line(x0, z0, x0, z1)
		line(x1, z0, x1, z1)
	end
	local function arc(x, z, r, a0, a1, steps)
		for i = 1, steps do
			local a = a0 + (a1 - a0) * (i - 0.5) / steps
			local p = part("Line", Vector3.new(0.16, 0.02, r * math.abs(a1 - a0) / steps + 0.03) * M, WHITE, s, { CastShadow = false })
			p.CFrame = CFrame.new((x + math.cos(a) * r) * M, 0.024, (z + math.sin(a) * r) * M) * CFrame.Angles(0, -a, 0)
		end
	end
	box(-FL, -FW, FL, FW)
	line(0, -FW, 0, FW)
	arc(0, 0, 7, 0, math.pi * 2, 48)
	put("Spot", 0, 0.008, 0, 0.5, 0.02, 0.5, WHITE)
	for _, side in { -1, 1 } do
		box(side * FL, -15, side * (FL - 13), 15)
		box(side * FL, -7, side * (FL - 5), 7)
		put("Spot", side * (FL - 9), 0.008, 0, 0.5, 0.02, 0.5, WHITE)
		local h = math.acos(4 / 7)
		if side > 0 then arc(FL - 9, 0, 7, math.pi - h, math.pi + h, 14) else arc(-FL + 9, 0, 7, -h, h, 14) end
		for _, edge in { -1, 1 } do
			local a = if side > 0 then math.pi / 2 else 0
			arc(side * FL, edge * FW, 1, if edge > 0 then a + math.pi else (if side > 0 then a else a), (if edge > 0 then a + math.pi else a) + math.pi / 2, 5)
			local pole = put("Flag", side * FL, 0.75, edge * FW, 0.06, 1.5, 0.06, WHITE)
			pole.CastShadow = false
			put("Flag", side * (FL - 0.25), 1.35, edge * FW, 0.5, 0.3, 0.03, hex(0xffd400))
		end
		-- goal
		for _, edge in { -1, 1 } do
			put("Post", side * FL, GH / 2, edge * GW, 0.2, GH, 0.2, WHITE)
			put("Net", side * (FL + 1), GH / 2, edge * GW, 2, GH, 0.03, WHITE, { Transparency = 0.72, Material = Enum.Material.DiamondPlate, CastShadow = false })
		end
		put("Bar", side * FL, GH, 0, 0.2, 0.2, GW * 2 + 0.2, WHITE)
		put("Net", side * (FL + 2), GH / 2, 0, 0.03, GH, GW * 2, WHITE, { Transparency = 0.72, Material = Enum.Material.DiamondPlate, CastShadow = false })
		put("Net", side * (FL + 1), GH, 0, 2, 0.03, GW * 2, WHITE, { Transparency = 0.72, Material = Enum.Material.DiamondPlate, CastShadow = false })
	end

	-- advertising boards and stands; the camera side stays low so it never blocks the view
	local random = Random.new(7)
	local boards = { 0x14306b, 0x8f1d2c, 0x0f5a3c, 0x3a2a78 }
	local function side(length, turn, away, rows)
		local at = CFrame.Angles(0, turn, 0)
		for i = 0, 7 do
			local b = part("Board", Vector3.new(length / 8 - 0.1, 0.9, 0.2) * M, hex(boards[i % 4 + 1]), s)
			b.CFrame = at * CFrame.new((-length / 2 + (i + 0.5) * length / 8) * M, 0.45 * M, -away * M)
		end
		for row = 1, rows do
			local z = -(away + 3 + row * 1.5)
			local step = part("Stand", Vector3.new(length, row * 0.85, 1.5) * M, hex(0x4a5263), s)
			step.CFrame = at * CFrame.new(0, row * 0.425 * M, z * M)
			local x = -length / 2 + 1
			while x < length / 2 - 1 do
				if random:NextNumber() < 0.75 then
					local fan = part("Fan", Vector3.new(0.5, 0.8, 0.35) * M, Color3.fromHSV(random:NextNumber(), 0.55, 0.85), s, { CastShadow = false })
					fan.CFrame = at * CFrame.new(x * M, (row * 0.85 + 0.4) * M, z * M)
				end
				x += 1.6 + random:NextNumber()
			end
		end
	end
	side(FL * 2 + 8, 0, FW + 4.5, 10)
	-- the stand behind the match camera: only there in First Person
	local main = s
	s = Instance.new("Folder")
	s.Name = "NearStand"
	side(FL * 2 + 8, math.pi, FW + 4.5, 10)
	View.near, s = s, main
	side(FW * 2 + 6, math.pi / 2, FL + 5.5, 8)
	side(FW * 2 + 6, -math.pi / 2, FL + 5.5, 8)
	Lighting.ClockTime = 15
	Lighting.Brightness = 2.5
	Lighting.GlobalShadows = true
	Lighting.Ambient = Color3.fromRGB(110, 115, 125)
	Lighting.OutdoorAmbient = Color3.fromRGB(135, 140, 150)
end

-- ---------- players ----------
-- joint, x, y, z, width, height, depth (metres, inside that joint), what it is coloured like
local BODY = {
	{ "hips", 0, 0, 0, 0.34, 0.2, 0.22, "shorts" },
	{ "torso", 0, 0.3, 0, 0.38, 0.54, 0.23, "shirt" },
	{ "torso", 0, 0.6, 0, 0.12, 0.1, 0.12, "skin" },
	{ "hip1", 0, -0.13, 0, 0.17, 0.28, 0.19, "shorts" }, { "hip2", 0, -0.13, 0, 0.17, 0.28, 0.19, "shorts" },
	{ "hip1", 0, -0.34, 0, 0.13, 0.22, 0.14, "skin" }, { "hip2", 0, -0.34, 0, 0.13, 0.22, 0.14, "skin" },
	{ "knee1", 0, -0.04, 0, 0.12, 0.1, 0.13, "skin" }, { "knee2", 0, -0.04, 0, 0.12, 0.1, 0.13, "skin" },
	{ "knee1", 0, -0.24, 0, 0.12, 0.34, 0.13, "socks" }, { "knee2", 0, -0.24, 0, 0.12, 0.34, 0.13, "socks" },
	{ "foot1", 0, -0.045, 0.055, 0.11, 0.09, 0.28, "boots" }, { "foot2", 0, -0.045, 0.055, 0.11, 0.09, 0.28, "boots" },
	{ "arm1", 0, -0.08, 0, 0.13, 0.2, 0.14, "sleeve" }, { "arm2", 0, -0.08, 0, 0.13, 0.2, 0.14, "sleeve" },
	{ "arm1", 0, -0.23, 0, 0.09, 0.14, 0.1, "arm" }, { "arm2", 0, -0.23, 0, 0.09, 0.14, 0.1, "arm" },
	{ "elbow1", 0, -0.13, 0, 0.085, 0.27, 0.09, "arm" }, { "elbow2", 0, -0.13, 0, 0.085, 0.27, 0.09, "arm" },
	{ "elbow1", 0, -0.31, 0.01, 0.08, 0.11, 0.09, "hand" }, { "elbow2", 0, -0.31, 0.01, 0.08, 0.11, 0.09, "hand" },
	{ "head", 0, 0.1, -0.01, 0.27, 0.1, 0.28, "hair" },
	{ "head", 0, 0.02, -0.105, 0.26, 0.17, 0.07, "hair" },
}

local LEGS = { hip1 = true, hip2 = true, knee1 = true, knee2 = true, foot1 = true, foot2 = true }

local function newRig(p)
	local model = Instance.new("Model")
	model.Name = "Player"
	local rig = { model = model, parts = {}, frames = {}, shown = true, look = "" }
	local scale = p.mesh.scale.x * M
	for i, b in BODY do
		rig.parts[i] = part(b[8], Vector3.new(b[5], b[6], b[7]) * scale, WHITE, model)
	end
	local h = 0.24 * scale
	rig.head = part("Head", Vector3.new(2 * h, h, h), WHITE, model)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Head
	mesh.Scale = Vector3.new(1.1, 1.25, 1.1)
	mesh.Parent = rig.head
	local face = Instance.new("Decal")
	face.Texture = "rbxasset://textures/face.png"
	face.Face = Enum.NormalId.Front
	face.Parent = rig.head

	-- the player looks along +Z, so his back is the part's Front side
	local back = Instance.new("SurfaceGui")
	back.Face = Enum.NormalId.Front
	back.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	back.PixelsPerStud = 60
	back.LightInfluence = 1
	back.Parent = rig.parts[2]
	local function words(y, height)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position, label.Size = UDim2.fromScale(0.04, y), UDim2.fromScale(0.92, height)
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.Parent = back
		return label
	end
	rig.name, rig.number = words(0.06, 0.15), words(0.24, 0.55)
	rig.stripes = {}
	rig.card = part("Card", Vector3.new(0.09, 0.13, 0.01) * M, WHITE, model)
	model.Parent = folder
	return rig
end

local function dress(rig, p)
	local T = p.T
	local isRef = p.isRef
	local id = if isRef then "ref" else `{T.abbr}|{p.num}|{T.css}|{p.role}|{Game.shirtN(p.num)}`
	if rig.look == id then
		return
	end
	rig.look = id
	local kit = if isRef then { body = 0x15171c, shorts = 0x101114, socks = 0x101114, num = "#15171c" } else T.kitDef or { body = 0xffffff, shorts = 0xffffff, socks = 0xffffff, num = "#111111" }
	local keeper = p.role == "GK"
	local a, n = nil, nil
	if not isRef then
		a, n = Game.idA(p), Game.idN(p)
	end
	local look = a and Game.namedLook(a, n)
	local skin = if look and look.skin then hex(look.skin) else hex(0xc48d6b)
	local shirt = hex(if keeper then T.gk or 0xd8f34a else kit.body)
	local colors = {
		shirt = shirt,
		sleeve = if keeper then shirt else hex(kit.sleeve or kit.body),
		shorts = if keeper then hex(0x22252e) else hex(kit.shorts),
		socks = if keeper then shirt else hex(kit.socks or kit.shorts),
		skin = skin, hand = if keeper then WHITE else skin,
		arm = if keeper then shirt else skin,
		boots = hex(({ 0xf2f2ee, 0x15171c, 0x1d4fd8, 0xff4f2e, 0x2bd96b, 0xffd23f })[(p.num or 0) % 6 + 1]),
		hair = if look and look.hair then hex(look.hair) else hex(0x2a1c12),
	}
	local bald = isRef or (look and look.st == "0")
	for i, b in BODY do
		rig.parts[i].Color = colors[b[8]]
		if b[8] == "hair" then
			rig.parts[i].Transparency = if bald then 1 else 0
		end
	end
	rig.head.Color = skin
	for _, s in rig.stripes do
		s:Destroy()
	end
	table.clear(rig.stripes)
	if kit.stripe and not keeper and not isRef then
		local scale = p.mesh.scale.x * M
		for _, x in { -0.115, 0, 0.115 } do
			local s = part("Stripe", Vector3.new(0.055, 0.542, 0.236) * scale, hex(kit.stripe), rig.model)
			table.insert(rig.stripes, s)
			s:SetAttribute("X", x)
		end
	end
	local ink = if keeper then Color3.fromRGB(20, 22, 28) else Color3.fromHex(kit.num or "#ffffff")
	rig.number.TextColor3, rig.name.TextColor3 = ink, ink
	rig.number.Text = if isRef then "" else tostring(Game.shirtN(p.num))
	rig.name.Text = if isRef then "" else string.upper(Game.nmOf(a, n) or "")
end

local function turn(r)
	if r.order == "YXZ" then
		return CFrame.fromEulerAnglesYXZ(r.x, r.y, r.z)
	end
	return CFrame.Angles(r.x, r.y, r.z)
end

local movedParts, movedFrames = {}, {}
local function move(p, cf)
	table.insert(movedParts, p)
	table.insert(movedFrames, cf)
end

local function pose(p)
	local rig = rigs[p]
	if not rig then
		rig = newRig(p)
		rigs[p] = rig
	end
	rig.used = true
	if not p.mesh.visible then
		if rig.shown then
			rig.shown = false
			for _, item in rig.model:GetChildren() do
				move(item, parked)
			end
		end
		return
	end
	rig.shown = true
	dress(rig, p)
	local s = p.mesh.scale.x * M
	local at = p.mesh.position
	local root = CFrame.new(at.x * M, at.y * M, at.z * M) * turn(p.mesh.rotation)
	local function joint(parent, o)
		local q = o.position
		return parent * CFrame.new(q.x * s, q.y * s, q.z * s) * turn(o.rotation)
	end
	local P, f = p.parts, rig.frames
	f.hips = joint(root, P.hips)
	f.torso = joint(f.hips, P.torso)
	f.head = joint(f.torso, P.head)
	for i = 0, 1 do
		local arm, leg = P.arms[i], P.legs[i]
		local a, l = "arm" .. i + 1, "hip" .. i + 1
		f[a] = joint(f.torso, arm.sh)
		f["elbow" .. i + 1] = joint(f[a], arm.el)
		f[l] = joint(f.hips, leg.hp)
		f["knee" .. i + 1] = joint(f[l], leg.kn)
		f["foot" .. i + 1] = joint(f["knee" .. i + 1], leg.an)
	end
	-- in First Person you only see your own legs
	local inside = Game.fp.now and p == Game.fp.me
	for i, b in BODY do
		if inside and not LEGS[b[1]] then
			move(rig.parts[i], parked)
			continue
		end
		move(rig.parts[i], f[b[1]] * CFrame.new(b[2] * s, b[3] * s, b[4] * s))
	end
	for _, stripe in rig.stripes do
		move(stripe, if inside then parked else f.torso * CFrame.new(stripe:GetAttribute("X") * s, 0.3 * s, 0))
	end
	move(rig.head, if inside then parked else f.head * CFrame.Angles(0, math.pi, 0))
	if p.card and p.card.visible then
		local c = p.card.material.color
		rig.card.Color = Color3.new(c.r, c.g, c.b)
		move(rig.card, f.elbow2 * CFrame.new(0, -0.4 * s, 0.03 * s))
	else
		move(rig.card, parked)
	end
end

function View.start(theGame)
	Game = theGame
	folder = Instance.new("Folder")
	folder.Name = "FCFifa"
	folder.Parent = workspace
	stadium()
	ballPart = part("Ball", Vector3.one * Game.BR * 2 * M, WHITE, folder, { Shape = Enum.PartType.Ball })
	for _, normal in Enum.NormalId:GetEnumItems() do
		local spot = part("Spot", Vector3.one * Game.BR * 0.8 * M, Color3.fromRGB(20, 20, 24), folder, { Shape = Enum.PartType.Ball })
		spot:SetAttribute("Offset", Vector3.fromNormalId(normal) * Game.BR * 0.66 * M)
		table.insert(View.spots, spot)
	end
	local function ring(radius, width, color, steps)
		local list = {}
		for i = 1, steps do
			local p = part("Ring", Vector3.new(width, 0.02, 2 * math.pi * radius / steps + 0.03) * M, color, folder, { Material = Enum.Material.Neon, CastShadow = false })
			local a = i / steps * math.pi * 2
			list[p] = CFrame.new(math.cos(a) * radius * M, 0, math.sin(a) * radius * M) * CFrame.Angles(0, -a, 0)
		end
		return list
	end
	ringPart = ring(0.66, 0.2, hex(0xffe066), 16)
	yardParts = ring(Game.R10, 0.14, WHITE, 48)
	for p in yardParts do
		p.Transparency = 0.6
	end
	conePart = part("Marker", Vector3.new(0.3, 0.3, 0.3) * M, hex(0xffe066), folder, { Material = Enum.Material.Neon, CastShadow = false })
end
View.spots = {}

local last = nil
function View.draw()
	table.clear(movedParts)
	table.clear(movedFrames)
	for _, rig in rigs do
		rig.used = false
	end
	local near = if Game.fp.on then folder else nil
	if View.near.Parent ~= near then View.near.Parent = near end
	for i = 0, Game.all.length - 1 do
		pose(Game.all[i])
	end
	pose(Game.ref)
	local sub = Game.state.subC
	if sub and sub.g then
		pose(sub.g)
	end
	for p, rig in rigs do
		if not rig.used then
			rig.model:Destroy()
			rigs[p] = nil
		end
	end

	local b = Game.ball.pos
	local at = Vector3.new(b.x, b.y, b.z) * M
	if last then
		local step = at - last
		local flat = Vector3.new(step.X, 0, step.Z)
		if flat.Magnitude > 0.001 and flat.Magnitude < 12 then
			ballSpin = CFrame.fromAxisAngle(Vector3.yAxis:Cross(flat.Unit), flat.Magnitude / (Game.BR * M)) * ballSpin
			ballSpin = ballSpin:Orthonormalize()
		end
	end
	last = at
	local ballFrame = CFrame.new(at) * ballSpin
	move(ballPart, ballFrame)
	for _, spot in View.spots do
		move(spot, ballFrame * CFrame.new(spot:GetAttribute("Offset")))
	end
	local function marks(list, object, height)
		local q = object.position
		local base = CFrame.new(q.x * M, height, q.z * M)
		for p, offset in list do
			move(p, if object.visible then base * offset else parked)
		end
	end
	marks(ringPart, Game.ring, 0.09)
	marks(yardParts, Game.yardRing, 0.08)
	local c = Game.cone
	move(conePart, if c.visible then CFrame.new(c.position.x * M, c.position.y * M, c.position.z * M) * CFrame.Angles(0, os.clock() * 2, 0) * CFrame.Angles(math.pi / 4, 0, math.atan(math.sqrt(0.5))) else parked)
	workspace:BulkMoveTo(movedParts, movedFrames, Enum.BulkMoveMode.FireCFrameChanged)

	local camera, eye = workspace.CurrentCamera, Game.camera
	local look = eye.lookingAt
	if look then
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = math.clamp(eye.fov, 1, 120)
		local from = Vector3.new(eye.position.x, eye.position.y, eye.position.z) * M
		local to = Vector3.new(look.x, look.y, look.z) * M
		if (to - from).Magnitude > 0.01 then
			camera.CFrame = CFrame.lookAt(from, to)
		end
	end
end

return View
