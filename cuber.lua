--//=====================================================
--// CUBER ANIMATION — no key system
--//=====================================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local parentGui = LocalPlayer:WaitForChild("PlayerGui")
pcall(function()
	local cg = game:GetService("CoreGui")
	if cg then parentGui = cg end
end)

do
	for _, n in ipairs({"CUBER_Animation", "NeonHub", "CUBER"}) do
		local old = parentGui:FindFirstChild(n)
		if old then old:Destroy() end
	end
end

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parent
	return inst
end

local function tween(obj, time, props, style, dir)
	local t = TweenService:Create(obj,
		TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
		props)
	t:Play()
	return t
end

local C = {
	bg       = Color3.fromRGB(5, 5, 12),
	bg2      = Color3.fromRGB(10, 10, 20),
	accent   = Color3.fromRGB(0, 220, 255),
	accent2  = Color3.fromRGB(180, 80, 255),
	text     = Color3.fromRGB(250, 250, 255),
	sub      = Color3.fromRGB(130, 130, 160),
	red      = Color3.fromRGB(255, 60, 90),
	green    = Color3.fromRGB(50, 240, 150),
	gold     = Color3.fromRGB(255, 200, 60),
}

-- SCREEN GUI
local screenGui = make("ScreenGui", {
	Name = "CUBER_Animation",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
}, parentGui)

-- SMALL DOG BUTTON
local openBtn = make("TextButton", {
	Name = "Open",
	Size = UDim2.fromOffset(72, 72),
	Position = UDim2.new(0, 30, 0.5, -36),
	BackgroundColor3 = C.bg2,
	Text = "",
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 10,
}, screenGui)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, openBtn)

local dogImg = make("ImageLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = "rbxassetid://8381793527",
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 11,
}, openBtn)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, dogImg)

local ring = make("Frame", {
	Size = UDim2.fromScale(1.2, 1.2),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 9,
}, openBtn)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
make("UIStroke", { Color = C.accent, Thickness = 3, Transparency = 0.2 }, ring)

local openStroke = make("UIStroke", { Color = C.accent, Thickness = 3, Transparency = 0.1 }, openBtn)
local openScale = make("UIScale", { Scale = 1 }, openBtn)

task.spawn(function()
	while openStroke.Parent do
		tween(openStroke, 0.8, { Transparency = 0 })
		task.wait(0.8)
		tween(openStroke, 0.8, { Transparency = 0.4 })
		task.wait(0.8)
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if not ring.Parent then return end
	ring.Rotation = (ring.Rotation + dt * 60) % 360
end)

local openDragging, openDragStart, openStartPos, openMoved = false, nil, nil, false
openBtn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		openDragging = true
		openMoved = false
		openDragStart = input.Position
		openStartPos = openBtn.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				openDragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if openDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
	or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - openDragStart
		if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then
			openMoved = true
		end
		openBtn.Position = UDim2.new(
			openStartPos.X.Scale, openStartPos.X.Offset + delta.X,
			openStartPos.Y.Scale, openStartPos.Y.Offset + delta.Y
		)
	end
end)

-- MAIN FRAME
local okCG, mainFrame = pcall(Instance.new, "CanvasGroup")
if not okCG or not mainFrame then mainFrame = Instance.new("Frame") end
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(620, 520)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = C.bg
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Visible = false
if mainFrame:IsA("CanvasGroup") then mainFrame.GroupTransparency = 1 end
mainFrame.Parent = screenGui
make("UICorner", { CornerRadius = UDim.new(0, 24) }, mainFrame)
local mainStroke = make("UIStroke", { Color = C.accent2, Thickness = 2, Transparency = 0.3 }, mainFrame)
local mainScale = make("UIScale", { Scale = 1 }, mainFrame)

-- BACKGROUND CONTAINER
local bgContainer = make("Frame", {
	Name = "BackgroundContainer",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(3, 3, 10),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 0,
}, mainFrame)
make("UICorner", { CornerRadius = UDim.new(0, 24) }, bgContainer)

-- base galaxy layer
local baseLayer = make("Frame", {
	Name = "BaseLayer",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(3, 3, 10),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 0,
}, bgContainer)
make("UICorner", { CornerRadius = UDim.new(0, 24) }, baseLayer)

local spaceGrad = make("UIGradient", {
	Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromRGB(5, 2, 20)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(20, 5, 50)),
		ColorSequenceKeypoint.new(0.7, Color3.fromRGB(40, 5, 60)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 2, 20)),
	},
	Rotation = 45,
}, baseLayer)

task.spawn(function()
	while spaceGrad.Parent do
		spaceGrad.Rotation = (spaceGrad.Rotation + 0.4) % 360
		task.wait(0.05)
	end
end)

-- nebulas
local function makeNebula(color, size, pos, trans)
	local neb = make("Frame", {
		Size = UDim2.fromScale(size, size),
		Position = UDim2.fromScale(pos.X, pos.Y),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color,
		BackgroundTransparency = trans,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, baseLayer)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, neb)
	return neb
end

local nebula1 = makeNebula(Color3.fromRGB(120, 0, 200), 0.6, Vector2.new(0.25, 0.3), 0.75)
local nebula2 = makeNebula(Color3.fromRGB(0, 150, 255), 0.5, Vector2.new(0.75, 0.6), 0.8)
local nebula3 = makeNebula(Color3.fromRGB(255, 50, 150), 0.45, Vector2.new(0.5, 0.8), 0.82)
local nebula4 = makeNebula(Color3.fromRGB(50, 100, 255), 0.55, Vector2.new(0.85, 0.2), 0.78)

task.spawn(function()
	local t = 0
	while baseLayer.Parent do
		t += 0.01
		nebula1.Position = UDim2.fromScale(0.25 + math.sin(t) * 0.08, 0.3 + math.cos(t * 0.7) * 0.08)
		nebula2.Position = UDim2.fromScale(0.75 + math.cos(t * 0.8) * 0.06, 0.6 + math.sin(t * 0.9) * 0.08)
		nebula3.Position = UDim2.fromScale(0.5 + math.sin(t * 1.1) * 0.1, 0.8 + math.cos(t * 0.6) * 0.06)
		nebula4.Position = UDim2.fromScale(0.85 + math.sin(t * 0.5) * 0.07, 0.2 + math.cos(t * 1.2) * 0.1)
		task.wait(0.03)
	end
end)

-- starfield
local starField = make("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 2,
}, baseLayer)

local STAR_COLORS = {
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(180, 220, 255),
	Color3.fromRGB(255, 200, 255),
	Color3.fromRGB(200, 255, 255),
}

local stars = {}
for i = 1, 80 do
	local size = math.random(1, 4)
	local star = make("Frame", {
		Size = UDim2.fromOffset(size, size),
		Position = UDim2.fromScale(math.random(), math.random()),
		BackgroundColor3 = STAR_COLORS[math.random(#STAR_COLORS)],
		BackgroundTransparency = math.random(10, 40) / 100,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, starField)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, star)
	table.insert(stars, {
		obj = star,
		baseX = star.Position.X.Scale,
		baseY = star.Position.Y.Scale,
		speed = math.random(20, 60) / 100,
		twinkle = math.random(0, 100) / 100,
	})
end

RunService.RenderStepped:Connect(function(dt)
	if not baseLayer.Parent then return end
	for _, s in ipairs(stars) do
		if s.obj and s.obj.Parent then
			s.twinkle = (s.twinkle + dt * s.speed) % 1
			s.obj.BackgroundTransparency = 0.1 + math.abs(math.sin(s.twinkle * math.pi)) * 0.5
			s.obj.Position = UDim2.fromScale((s.baseX + s.twinkle * 0.02) % 1, s.baseY)
		end
	end
end)

-- shooting stars
local function shootStar()
	local star = make("Frame", {
		Size = UDim2.fromOffset(3, 3),
		Position = UDim2.fromScale(-0.05, math.random(10, 80) / 100),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 4,
	}, starField)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, star)
	local trail = make("Frame", {
		Size = UDim2.fromOffset(40, 2),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(200, 230, 255),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, star)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, trail)
	make("UIGradient", {
		Transparency = NumberSequence.new{
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		},
	}, trail)
	tween(star, 1.5, {
		Position = UDim2.fromScale(1.05, star.Position.Y.Scale + 0.15),
	}, Enum.EasingStyle.Linear).Completed:Connect(function()
		star:Destroy()
	end)
end

task.spawn(function()
	while baseLayer.Parent do
		task.wait(math.random(3, 8))
		shootStar()
	end
end)

-- PIXEL CAT LAYER
local catLayer = make("Frame", {
	Name = "CatLayer",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(15, 15, 20),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 5,
	Visible = false,
}, bgContainer)

local catFrame = make("Frame", {
	Size = UDim2.fromOffset(160, 160),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	ZIndex = 6,
}, catLayer)

local catPixels = {
	{x=6, y=10, w=8, h=6, c=Color3.fromRGB(255, 170, 80)},
	{x=5, y=4, w=6, h=6, c=Color3.fromRGB(255, 170, 80)},
	{x=5, y=3, w=2, h=2, c=Color3.fromRGB(255, 150, 60)},
	{x=9, y=3, w=2, h=2, c=Color3.fromRGB(255, 150, 60)},
	{x=6, y=6, w=1, h=1, c=Color3.fromRGB(30, 30, 30)},
	{x=9, y=6, w=1, h=1, c=Color3.fromRGB(30, 30, 30)},
	{x=7.5, y=7, w=1, h=1, c=Color3.fromRGB(255, 120, 120)},
	{x=14, y=8, w=2, h=1, c=Color3.fromRGB(255, 150, 60)},
	{x=15, y=7, w=1, h=1, c=Color3.fromRGB(255, 150, 60)},
	{x=15, y=6, w=1, h=1, c=Color3.fromRGB(255, 150, 60)},
}
for _, p in ipairs(catPixels) do
	make("Frame", {
		Size = UDim2.fromOffset(p.w * 10, p.h * 10),
		Position = UDim2.fromOffset(p.x * 10, p.y * 10),
		BackgroundColor3 = p.c,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, catFrame)
end

task.spawn(function()
	local bounce = 0
	while catFrame.Parent do
		bounce = (bounce + 0.06) % (math.pi * 2)
		catFrame.Position = UDim2.new(
			0.5 + math.sin(bounce * 0.7) * 0.15,
			0,
			0.5 + math.sin(bounce) * 0.08,
			0
		)
		catFrame.Rotation = math.sin(bounce * 0.5) * 8
		task.wait(0.03)
	end
end)

-- PIXEL TIGER LAYER
local tigerLayer = make("Frame", {
	Name = "TigerLayer",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(15, 10, 10),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 8,
	Visible = false,
}, bgContainer)

local tigerFrame = make("Frame", {
	Size = UDim2.fromOffset(180, 180),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	ZIndex = 9,
}, tigerLayer)

local tigerPixels = {
	{x=5, y=10, w=9, h=6, c=Color3.fromRGB(255, 140, 40)},
	{x=4, y=4, w=7, h=7, c=Color3.fromRGB(255, 140, 40)},
	{x=4, y=3, w=2, h=2, c=Color3.fromRGB(255, 120, 30)},
	{x=9, y=3, w=2, h=2, c=Color3.fromRGB(255, 120, 30)},
	{x=5, y=6, w=1, h=1, c=Color3.fromRGB(20, 20, 20)},
	{x=9, y=6, w=1, h=1, c=Color3.fromRGB(20, 20, 20)},
	{x=7, y=7, w=1, h=1, c=Color3.fromRGB(255, 100, 100)},
	{x=6, y=4, w=1, h=2, c=Color3.fromRGB(20, 20, 20)},
	{x=8, y=4, w=1, h=2, c=Color3.fromRGB(20, 20, 20)},
	{x=5, y=11, w=1, h=3, c=Color3.fromRGB(20, 20, 20)},
	{x=7, y=11, w=1, h=3, c=Color3.fromRGB(20, 20, 20)},
	{x=9, y=11, w=1, h=3, c=Color3.fromRGB(20, 20, 20)},
	{x=11, y=11, w=1, h=3, c=Color3.fromRGB(20, 20, 20)},
	{x=14, y=9, w=2, h=1, c=Color3.fromRGB(255, 120, 30)},
	{x=15, y=8, w=1, h=1, c=Color3.fromRGB(20, 20, 20)},
	{x=15, y=7, w=1, h=1, c=Color3.fromRGB(255, 120, 30)},
}
for _, p in ipairs(tigerPixels) do
	make("Frame", {
		Size = UDim2.fromOffset(p.w * 10, p.h * 10),
		Position = UDim2.fromOffset(p.x * 10, p.y * 10),
		BackgroundColor3 = p.c,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, tigerFrame)
end

task.spawn(function()
	local t = 0
	while tigerFrame.Parent do
		t += 0.05
		tigerFrame.Position = UDim2.new(
			0.5 + math.sin(t * 0.8) * 0.18,
			0,
			0.5 + math.cos(t * 0.6) * 0.06,
			0
		)
		tigerFrame.Rotation = math.sin(t * 0.4) * 10
		task.wait(0.03)
	end
end)

-- GOLD RAIN LAYER
local goldLayer = make("Frame", {
	Name = "GoldLayer",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(5, 5, 10),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 11,
	Visible = false,
}, bgContainer)

local goldRunning = false

local function spawnGold()
	if not goldRunning or not goldLayer.Parent then return end
	local size = math.random(4, 9)
	local coin = make("Frame", {
		Size = UDim2.fromOffset(size, size),
		Position = UDim2.new(math.random(), 0, -0.1, 0),
		BackgroundColor3 = C.gold,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, goldLayer)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, coin)
	local glow = Instance.new("UIStroke")
	glow.Color = Color3.fromRGB(255, 240, 150)
	glow.Thickness = 2
	glow.Transparency = 0.3
	glow.Parent = coin

	local driftX = (math.random() - 0.5) * 0.2
	local startX = coin.Position.X.Scale
	local fallTime = math.random(10, 25) / 10
	coin.BackgroundTransparency = 1
	tween(coin, 0.3, { BackgroundTransparency = 0 })
	tween(coin, fallTime, {
		Position = UDim2.new(startX + driftX, 0, 1.1, 0),
	}, Enum.EasingStyle.Linear).Completed:Connect(function()
		coin:Destroy()
	end)
end

local function startGold()
	if goldRunning then return end
	goldRunning = true
	task.spawn(function()
		while goldRunning and goldLayer.Parent do
			spawnGold()
			task.wait(math.random(3, 8) / 100)
		end
	end)
end

local function stopGold()
	goldRunning = false
	for _, c in ipairs(goldLayer:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
end

-- TITLE BAR
local titleBar = make("Frame", {
	Name = "TitleBar",
	Size = UDim2.new(1, 0, 0, 60),
	BackgroundColor3 = Color3.fromRGB(10, 10, 25),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	ZIndex = 20,
}, mainFrame)
make("UICorner", { CornerRadius = UDim.new(0, 24) }, titleBar)

local titleLabel = make("TextLabel", {
	Size = UDim2.new(0, 200, 1, 0),
	Position = UDim2.fromOffset(20, 0),
	BackgroundTransparency = 1,
	Text = "CUBER ANIMATION",
	TextColor3 = C.text,
	Font = Enum.Font.GothamBlack,
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 21,
}, titleBar)
local titleGrad = make("UIGradient", {
	Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, C.accent),
		ColorSequenceKeypoint.new(0.5, Color3.new(1,1,1)),
		ColorSequenceKeypoint.new(1, C.accent2),
	},
}, titleLabel)
task.spawn(function()
	while titleGrad.Parent do
		titleGrad.Rotation = (titleGrad.Rotation + 2) % 360
		task.wait(0.05)
	end
end)

-- centered tabs
local tabContainer = make("Frame", {
	Name = "Tabs",
	Size = UDim2.new(0, 240, 0, 40),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	ZIndex = 21,
}, titleBar)

local mainTab = make("TextButton", {
	Name = "MainTab",
	Size = UDim2.fromOffset(110, 36),
	Position = UDim2.fromOffset(0, 2),
	BackgroundColor3 = C.accent,
	Text = "Main",
	TextColor3 = C.text,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ZIndex = 22,
}, tabContainer)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, mainTab)

local settingsTab = make("TextButton", {
	Name = "SettingsTab",
	Size = UDim2.fromOffset(110, 36),
	Position = UDim2.fromOffset(120, 2),
	BackgroundColor3 = Color3.fromRGB(30, 30, 55),
	Text = "Settings",
	TextColor3 = C.sub,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ZIndex = 22,
}, tabContainer)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, settingsTab)

local closeBtn = make("TextButton", {
	Size = UDim2.fromOffset(36, 36),
	Position = UDim2.new(1, -50, 0.5, 0),
	AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = Color3.fromRGB(30, 30, 55),
	Text = "✕",
	TextColor3 = C.red,
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ZIndex = 21,
}, titleBar)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, closeBtn)
local closeScale = make("UIScale", { Scale = 1 }, closeBtn)

-- CONTENT PAGES
local mainPage = make("Frame", {
	Name = "MainPage",
	Size = UDim2.new(1, -40, 1, -100),
	Position = UDim2.fromOffset(20, 80),
	BackgroundTransparency = 1,
	ZIndex = 20,
}, mainFrame)

make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 40),
	Position = UDim2.fromOffset(0, 180),
	BackgroundTransparency = 1,
	Text = "Welcome to CUBER ANIMATION",
	TextColor3 = C.text,
	Font = Enum.Font.GothamBold,
	TextSize = 22,
	ZIndex = 21,
}, mainPage)

local settingsPage = make("Frame", {
	Name = "SettingsPage",
	Size = UDim2.new(1, -40, 1, -100),
	Position = UDim2.fromOffset(20, 80),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 20,
}, mainFrame)

make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 32),
	Position = UDim2.fromOffset(0, 0),
	BackgroundTransparency = 1,
	Text = "Background Settings",
	TextColor3 = C.text,
	Font = Enum.Font.GothamBlack,
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 21,
}, settingsPage)

make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 20),
	Position = UDim2.fromOffset(0, 36),
	BackgroundTransparency = 1,
	Text = "Choose a background theme",
	TextColor3 = C.sub,
	Font = Enum.Font.Gotham,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 21,
}, settingsPage)

local themeContainer = make("Frame", {
	Size = UDim2.new(1, 0, 0, 300),
	Position = UDim2.fromOffset(0, 70),
	BackgroundTransparency = 1,
	ZIndex = 21,
}, settingsPage)

local THEMES = {
	{name = "Galaxy",     key = "galaxy"},
	{name = "Cat Pixel",  key = "cat"},
	{name = "Tiger Pixel", key = "tiger"},
	{name = "Gold Rain",  key = "gold"},
}

local currentTheme = "galaxy"
local themeButtons = {}

local function applyTheme(key)
	currentTheme = key
	baseLayer.Visible = (key == "galaxy")
	catLayer.Visible = (key == "cat")
	tigerLayer.Visible = (key == "tiger")
	goldLayer.Visible = (key == "gold")

	if key == "gold" then
		startGold()
	else
		stopGold()
	end
end

for i, theme in ipairs(THEMES) do
	local btn = make("TextButton", {
		Size = UDim2.new(1, 0, 0, 50),
		Position = UDim2.fromOffset(0, (i - 1) * 58),
		BackgroundColor3 = Color3.fromRGB(25, 25, 45),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 21,
	}, themeContainer)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, btn)
	local btnStroke = make("UIStroke", {
		Color = (i == 1) and C.accent or Color3.fromRGB(60, 60, 90),
		Thickness = (i == 1) and 2 or 1,
	}, btn)

	make("TextLabel", {
		Size = UDim2.new(1, -60, 1, 0),
		Position = UDim2.fromOffset(20, 0),
		BackgroundTransparency = 1,
		Text = theme.name,
		TextColor3 = C.text,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 22,
	}, btn)

	local check = make("TextLabel", {
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.new(1, -40, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Text = (i == 1) and "✓" or "",
		TextColor3 = C.accent,
		Font =
