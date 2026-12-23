-- FC Fifa on Roblox: starts the real game code, then runs it every frame.
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Engine = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Engine"))
local Gui = require(script.Parent:WaitForChild("Gui"))
local View = require(script.Parent:WaitForChild("View"))
local Online = require(script.Parent:WaitForChild("Online"))
local Robux = require(script.Parent:WaitForChild("Robux"))
local Bank = require(script.Parent:WaitForChild("Bank"))
local FirstPerson = require(script.Parent:WaitForChild("FirstPerson"))
local JS = Engine.JS

-- ---------- loading screen ----------
local loading = Instance.new("ScreenGui")
loading.Name, loading.IgnoreGuiInset, loading.DisplayOrder = "Loading", true, 10
local back = Instance.new("Frame")
back.Size, back.BackgroundColor3, back.BorderSizePixel = UDim2.fromScale(1, 1), Color3.fromRGB(7, 11, 20), 0
back.Parent = loading
local title = Instance.new("TextLabel")
title.BackgroundTransparency, title.AnchorPoint = 1, Vector2.new(0.5, 0.5)
title.Position, title.Size = UDim2.fromScale(0.5, 0.45), UDim2.fromOffset(600, 90)
title.Font, title.TextSize, title.TextColor3, title.Text = Enum.Font.Oswald, 80, Color3.fromRGB(255, 224, 102), "FC FIFA"
title.Parent = back
local bar = Instance.new("Frame")
bar.AnchorPoint, bar.Position = Vector2.new(0, 0.5), UDim2.new(0.5, -150, 0.56, 0)
bar.Size, bar.BackgroundColor3, bar.BorderSizePixel = UDim2.fromOffset(0, 6), Color3.fromRGB(255, 224, 102), 0
bar.Parent = back
loading.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

for _, item in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.Chat } do
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, item, false)
end
pcall(function() GuiService.TouchControlsEnabled = false end)

-- ---------- your saved club, cards and progress ----------
local remotes = ReplicatedStorage:WaitForChild("FCSave")
local ok, saved, canSave = pcall(function() return remotes.Load:InvokeServer() end)
if ok and type(saved) == "table" then
	for k, v in saved do JS.saved[k] = v end
else
	warn("FC Fifa: your progress could not be loaded, so it won't be saved this time.")
end
local changedKeys, sendAt = {}, nil
JS.onSave = function(k)
	changedKeys[k] = true
	sendAt = sendAt or os.clock() + 1
end
local function sendSaves()
	if not sendAt or os.clock() < sendAt or not ok or type(saved) ~= "table" then return end
	local changes = {}
	for k in changedKeys do changes[k] = JS.saved[k] or false end
	changedKeys, sendAt = {}, nil
	remotes.Save:FireServer(changes)
end
Bank.connect(JS, remotes)
Bank.flush = function()
	if sendAt then
		sendAt = 0
		sendSaves()
	end
end

-- ---------- sound: put your own Roblox sound ids here ----------
local SOUNDS = {
	kick = "rbxasset://sounds/action_jump_land.mp3",
	whistle = "", roar = "", ooh = "", crowd = "",
}
local pool = {}
local function play(name, volume, speed)
	if SOUNDS[name] == "" then return end
	local s = pool[name]
	if not s then
		s = Instance.new("Sound")
		s.SoundId = SOUNDS[name]
		s.Parent = SoundService
		pool[name] = s
	end
	s.Volume, s.PlaybackSpeed = volume, speed or 1
	s:Play()
end
local quiet = function() end
local sfx = setmetatable({
	muted = false, ctx = false,
	kick = function(a, b)
		local power = tonumber(b) or tonumber(a) or 0.5
		play("kick", math.clamp(0.25 + power * 0.5, 0.2, 1), 1.5)
	end,
	whistle = function() play("whistle", 0.6) end,
	roar = function() play("roar", 0.8) end,
	ooh = function() play("ooh", 0.7) end,
}, { __index = function() return quiet end })

JS.matchMedia = function(q)
	return { matches = tostring(q):find("coarse") ~= nil and UserInputService.TouchEnabled and not UserInputService.MouseEnabled, addEventListener = quiet }
end
local Game
Robux.start(ok and canSave == true, function()
	if Game and not Game.S_("#draftOv").hidden then Game.renderDraft() end
end)
local size = workspace.CurrentCamera.ViewportSize
JS.innerWidth, JS.innerHeight = size.X, size.Y

Game = Engine.start(Gui.measure, sfx, function(f) bar.Size = UDim2.fromOffset(300 * f, 6) end, Online.start(JS), Robux, Bank)
Bank.start(Game)
View.start(Game)
Gui.start(Engine)
FirstPerson.start(Game, Gui)
Gui.busy = FirstPerson.locked
Game.placeFormation(0)
Game.ball.pos:set(0, Game.BR, 0)
Game.setHud(false)

-- ---------- keyboard ----------
local NAMES = {
	One = "Digit1", KeypadOne = "Numpad1", Up = "ArrowUp", Down = "ArrowDown", Left = "ArrowLeft", Right = "ArrowRight",
	LeftShift = "ShiftLeft", RightShift = "ShiftRight", Return = "Enter", Space = "Space", Escape = "Escape",
}
for i = 65, 90 do NAMES[string.char(i)] = "Key" .. string.char(i) end
local function key(name, input)
	local code = NAMES[input.KeyCode.Name]
	if not code or UserInputService:GetFocusedTextBox() or GuiService.MenuIsOpen then return end
	local stopped = false
	local e = { code = code, key = code, target = Engine.DOM.body, preventDefault = quiet, stopPropagation = quiet, stopImmediatePropagation = function() stopped = true end }
	e["repeat"] = false
	for _, f in Game.heard[name] or {} do
		local good, message = pcall(f, e)
		if not good then warn("FC Fifa key: " .. tostring(message)) end
		if stopped then break end
	end
end
UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then key("keydown", input) end
	if input.UserInputType == Enum.UserInputType.Touch and Game.heard.touchstart then
		for _, f in Game.heard.touchstart do pcall(f, {}) end
		Game.heard.touchstart = nil
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then key("keyup", input) end
end)
UserInputService.WindowFocusReleased:Connect(function()
	for _, f in Game.heard.blur or {} do pcall(f, {}) end
end)

-- ---------- every frame ----------
local seen = {}
local function safely(name, f, dt)
	local good, message = xpcall(f, function(m) return tostring(m) .. "\n" .. debug.traceback() end, dt)
	if not good and not seen[message] then
		seen[message] = true
		warn("FC Fifa " .. name .. ": " .. message)
	end
end
RunService:BindToRenderStep("FCFifa", Enum.RenderPriority.Camera.Value + 1, function(delta)
	local dt = math.clamp(delta, 0, 0.05)
	safely("online", Online.tick)
	safely("shop", function() Robux.tick(Game, Bank) end)
	safely("timers", JS.tick)
	safely("stamina", Game.stamHud, dt)
	safely("offside", Game.offVisTick, dt)
	safely("match", Game.step, dt)
	safely("camera", Game.render, dt)
	safely("line", Game.fadeStrokeTick, dt)
	safely("first person", FirstPerson.update)
	safely("stadium", View.draw)
	safely("screen", Gui.update)
	sendSaves()
end)
loading:Destroy()
