-- First Person mode on Roblox: the mouse is locked and turns your head, clicks shoot and pass, and an arrow points to the ball.
-- The mode itself (who you are, the camera, aiming) is in the game code: ../../port/first-person.js
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local FirstPerson = {}
local TURN, TOUCH_TURN = 0.0042, 0.0075 -- how far the view turns for each pixel
local Game, fp, Gui
local screen, dot, arrow, hint
local locked = false

local function label(size, text)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.AnchorPoint = 1, Vector2.new(0.5, 0.5)
	l.Font, l.TextSize, l.Text = Enum.Font.GothamBold, size, text
	l.TextColor3, l.TextStrokeTransparency = Color3.fromRGB(255, 224, 102), 0.5
	l.Size = UDim2.fromOffset(60, 60)
	l.Parent = screen
	return l
end

local function look(delta, speed)
	fp.yaw = (fp.yaw + delta.X * speed) % (2 * math.pi)
	fp.pitch = math.clamp(fp.pitch - delta.Y * speed, -1.35, 1.2)
end

function FirstPerson.start(game_, gui)
	Game, Gui = game_, gui
	fp = Game.fp
	screen = Instance.new("ScreenGui")
	screen.Name, screen.IgnoreGuiInset, screen.ResetOnSpawn, screen.DisplayOrder, screen.Enabled = "FirstPerson", true, false, 5, false
	dot = Instance.new("Frame")
	dot.AnchorPoint, dot.Position, dot.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(6, 6)
	dot.BackgroundColor3, dot.BorderSizePixel = Color3.new(1, 1, 1), 0
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = dot
	dot.Parent = screen
	arrow = label(40, "▲")
	hint = label(18, "")
	hint.TextColor3 = Color3.new(1, 1, 1)
	hint.Position, hint.Size = UDim2.fromScale(0.5, 0.66), UDim2.fromOffset(700, 26)
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	UserInputService.InputChanged:Connect(function(input)
		if not fp.now then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			if locked then look(input.Delta, TURN) end
		elseif input.UserInputType == Enum.UserInputType.Touch and Gui.free(input) then
			look(input.Delta, TOUCH_TURN)
		end
	end)
	UserInputService.InputBegan:Connect(function(input)
		if not locked or not fp.now or Game.state.mode ~= "play" then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			Game.startCharge()
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			Game.actionPass()
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if fp.on and input.UserInputType == Enum.UserInputType.MouseButton1 then Game.releaseCharge() end
	end)
end

local function hintText()
	local state, owner = Game.state, Game.ball.owner
	if state.mode ~= "play" or (state.goalTimer or 0) > 0 then return "" end
	local lock = state.koLock
	if lock then return if lock.tm == 0 then "Right-click to kick off with a pass" else "" end
	if not owner then return "" end
	if owner == fp.me then return "Hold click: shoot where you look    Right-click: pass    E: lob" end
	if owner.team == 0 then return "Right-click: call for the ball" end
	return "Click: tackle    Z: slide"
end

-- once a frame, after the game has moved its camera
function FirstPerson.update()
	local mode = Game.state.mode
	local overlay = not Game.S_("#subOv").hidden
	local want = fp.on == true and (mode == "play" or mode == "sp") and not overlay and not GuiService.MenuIsOpen and UserInputService.MouseEnabled
	if want then
		-- Roblox's own camera script may set this back, so it is set every frame
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		UserInputService.MouseIconEnabled = false
	elseif locked then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	end
	locked = want
	local seeing = fp.now == true and mode ~= "pause" and not overlay
	if screen.Enabled ~= seeing then screen.Enabled = seeing end
	if not seeing then return end
	local text = if UserInputService.MouseEnabled then hintText() else ""
	if hint.Text ~= text then hint.Text = text end
	-- the arrow: only when the ball is out of view
	local me, b = fp.me.pos, Game.ball.pos
	local dx, dz = b.x - me.x, b.z - me.z
	local turn = (math.atan2(dz, dx) - fp.yaw + math.pi) % (2 * math.pi) - math.pi
	local away = Game.ball.owner ~= fp.me and math.abs(turn) > 0.75 and dx * dx + dz * dz > 1
	if arrow.Visible ~= away then arrow.Visible = away end
	if away then
		arrow.Position = UDim2.new(0.5, math.sin(turn) * 170, 0.5, -math.cos(turn) * 170)
		arrow.Rotation = math.deg(turn)
	end
end
-- is the mouse being used to look around? Then clicks don't press buttons
function FirstPerson.locked() return locked end

return FirstPerson
