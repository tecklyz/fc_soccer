-- Made from src/scene/renderer.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	-- ----- Renderer & scene -----
	Game.canvasTex = function(w, h, draw)
		local c = JS.document.createElement("canvas")
		c.width = w
		c.height = h
		local t = Game.THREE.CanvasTexture.new(c)
		t.anisotropy = Game.renderer.capabilities.getMaxAnisotropy()
		t.encoding = Game.THREE.sRGBEncoding
		return t
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.canvas = Game.S_("#game")
		Game.renderer = Game.THREE.WebGLRenderer.new(JS.ordered({ canvas = Game.canvas, antialias = true }, { "canvas", "antialias" }))
		Game.renderer.setPixelRatio(math.min(Game.devicePixelRatio, 2))
		Game.renderer.shadowMap.enabled = true
		Game.renderer.shadowMap.type = Game.THREE.PCFSoftShadowMap
		Game.renderer.outputEncoding = Game.THREE.sRGBEncoding
		Game.renderer.toneMapping = Game.THREE.ACESFilmicToneMapping
		Game.renderer.toneMappingExposure = 1.25
		Game.scene = Game.THREE.Scene.new()
		Game.scene.background = Game.THREE.Color.new(0x070b14).convertSRGBToLinear()
		Game.scene.fog = Game.THREE.Fog.new(Game.THREE.Color.new(0x070b14).convertSRGBToLinear(), 95, 210)
		Game.camera = Game.THREE.PerspectiveCamera.new(42, 1, 0.5, 500)
		Game.hemi = Game.THREE.HemisphereLight.new(0xc8d8ff, 0x1c2b14, 0.6)
		Game.scene:add(Game.hemi)
		Game.key = Game.THREE.DirectionalLight.new(0xffffff, 0.9)
		Game.key.position:set(-30, 70, 45)
		Game.key.castShadow = true
		Game.key.shadow.mapSize:set(2048, 2048)
		JS.Object.assign(Game.key.shadow.camera, JS.ordered({ left = -68, right = 68, top = 48, bottom = -48, near = 10, far = 180 }, { "left", "right", "top", "bottom", "near", "far" }))
		Game.key.shadow.bias = -0.0006
		Game.scene:add(Game.key)
		Game.fill = Game.THREE.DirectionalLight.new(0xfff2d6, 0.35)
		Game.fill.position:set(40, 50, -40)
		Game.scene:add(Game.fill)
		Game.rim = Game.THREE.DirectionalLight.new(0xc4d6ff, 0.45)
		Game.rim.position:set(10, 25, -60)
		Game.scene:add(Game.rim)
	end
end
