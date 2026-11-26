local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local TextChatService = game:GetService("TextChatService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local HUB_NAME = "f3liks hub"
local GUI_OBJECT_NAME = "f3liks_hub_v37_gui"
local INTRO_BLUR_NAME = "f3liks_hub_v37_intro_blur"

local function getUiParent()
	local okGui, gui = pcall(function()
		return gethui and gethui()
	end)
	if okGui and gui and typeof(gui) == "Instance" then
		return gui
	end

	local okCore, core = pcall(function()
		return CoreGui
	end)
	if okCore and core and typeof(core) == "Instance" then
		return core
	end

	return LocalPlayer:WaitForChild("PlayerGui")
end

local function trimStr(s)
	return string.match(tostring(s or ""), "^%s*(.-)%s*$") or ""
end

local function safeClipboard(txt)
	local copyFn = setclipboard or toclipboard or set_clipboard
	if type(copyFn) == "function" then
		local ok = pcall(copyFn, tostring(txt))
		return ok
	end
	return false
end

local function getQueueFn()
	return queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
end

local function getChar()
	return LocalPlayer.Character
end

local function getHumanoid()
	local char = getChar()
	return char and char:FindFirstChildOfClass("Humanoid") or nil
end

local function getRoot()
	local char = getChar()
	return char and char:FindFirstChild("HumanoidRootPart") or nil
end

local function bindTap(button, callback)
	local lastFire = 0
	local function fire()
		local now = os.clock()
		if now - lastFire < 0.12 then return end
		lastFire = now
		pcall(callback)
	end
	button.Activated:Connect(fire)
	button.MouseButton1Click:Connect(fire)
end

local function prepInput(tb)
	tb.ClearTextOnFocus = false
	tb.TextEditable = true
	return tb
end

local uiParent = getUiParent()
do
	local old = uiParent:FindFirstChild(GUI_OBJECT_NAME)
	if old then
		pcall(function() old:Destroy() end)
	end
	local oldBlur = Lighting:FindFirstChild(INTRO_BLUR_NAME)
	if oldBlur then
		pcall(function() oldBlur:Destroy() end)
	end
end

local THEME = {
	BgMain = Color3.fromRGB(15, 17, 24),
	BgTop = Color3.fromRGB(22, 25, 36),
	BgSide = Color3.fromRGB(18, 20, 29),
	BgCard = Color3.fromRGB(26, 30, 43),
	BgCardAlt = Color3.fromRGB(36, 41, 58),
	BgInput = Color3.fromRGB(11, 13, 19),
	Stroke = Color3.fromRGB(54, 62, 86),
	Accent = Color3.fromRGB(99, 132, 255),
	AccentSoft = Color3.fromRGB(38, 52, 108),
	TextMain = Color3.fromRGB(246, 248, 255),
	TextSub = Color3.fromRGB(156, 165, 190),
	Success = Color3.fromRGB(52, 196, 136),
	Danger = Color3.fromRGB(238, 76, 98),
	Warn = Color3.fromRGB(248, 174, 48),
}

local function addCorner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = inst
	return c
end

local function addStroke(inst, col, thick)
	local s = Instance.new("UIStroke")
	s.Color = col or THEME.Stroke
	s.Thickness = thick or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function addPadding(inst, pad)
	local p = Instance.new("UIPadding")
	local v = pad or 8
	p.PaddingTop = UDim.new(0, v)
	p.PaddingBottom = UDim.new(0, v)
	p.PaddingLeft = UDim.new(0, v)
	p.PaddingRight = UDim.new(0, v)
	p.Parent = inst
	return p
end

local function makeCard(parent, height, order)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, height or 50)
	f.LayoutOrder = order or 1
	f.BackgroundColor3 = THEME.BgCard
	f.BorderSizePixel = 0
	f.Parent = parent
	addCorner(f, 8)
	addStroke(f, THEME.Stroke, 1)
	return f
end

local function makeLabel(parent, text, size, bold, color, order)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, size and (size + 10) or 22)
	l.LayoutOrder = order or 1
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextSize = size or 12
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	l.TextColor3 = color or THEME.TextMain
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.Parent = parent
	return l
end

local function makeButton(parent, txt, col, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 102, 0, 28)
	b.BackgroundColor3 = col or THEME.BgCardAlt
	b.BorderSizePixel = 0
	b.Text = txt
	b.TextSize = 11
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = THEME.TextMain
	b.AutoButtonColor = true
	b.Parent = parent
	addCorner(b, 6)
	addStroke(b, THEME.Stroke, 1)
	bindTap(b, cb)
	return b
end

local function makeInput(parent, ph, def, w)
	local tb = prepInput(Instance.new("TextBox"))
	tb.Size = UDim2.new(0, w or 66, 0, 28)
	tb.BackgroundColor3 = THEME.BgInput
	tb.BorderSizePixel = 0
	tb.PlaceholderText = ph or ""
	tb.Text = tostring(def or "")
	tb.TextSize = 11
	tb.Font = Enum.Font.Code
	tb.TextColor3 = THEME.TextMain
	tb.PlaceholderColor3 = THEME.TextSub
	tb.Parent = parent
	addCorner(tb, 6)
	addStroke(tb, THEME.Stroke, 1)
	return tb
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_OBJECT_NAME
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = uiParent

-- =========================================================
-- STARTUP BLUR + "Welcome" -> "made by f3liks/11f3liks"
-- =========================================================
local introOverlay = Instance.new("Frame")
introOverlay.Name = "IntroOverlay"
introOverlay.Size = UDim2.fromScale(1, 1)
introOverlay.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
introOverlay.BackgroundTransparency = 0.35
introOverlay.BorderSizePixel = 0
introOverlay.ZIndex = 80
introOverlay.Parent = screenGui

local introTitle = Instance.new("TextLabel")
introTitle.Size = UDim2.new(0.86, 0, 0, 64)
introTitle.Position = UDim2.new(0.07, 0, 0.5, -32)
introTitle.BackgroundTransparency = 1
introTitle.Text = "Welcome"
introTitle.TextSize = 36
introTitle.Font = Enum.Font.GothamBold
introTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
introTitle.TextTransparency = 1
introTitle.TextScaled = true
introTitle.ZIndex = 81
introTitle.Parent = introOverlay

local introBlur = Instance.new("BlurEffect")
introBlur.Name = INTRO_BLUR_NAME
introBlur.Size = 0
introBlur.Parent = Lighting

-- =========================================================
-- MAIN WINDOW & TOP BAR
-- =========================================================
local DEFAULT_POS = UDim2.new(0.5, -268, 0.5, -174)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.Size = UDim2.new(0, 536, 0, 348)
mainFrame.Position = DEFAULT_POS
mainFrame.BackgroundColor3 = THEME.BgMain
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Visible = false
mainFrame.Parent = screenGui
addCorner(mainFrame, 12)
addStroke(mainFrame, THEME.Stroke, 1.5)

local reopenBtn = Instance.new("TextButton")
reopenBtn.Name = "ReopenBtn"
reopenBtn.Size = UDim2.new(0, 114, 0, 34)
reopenBtn.Position = UDim2.fromOffset(14, 62)
reopenBtn.BackgroundColor3 = THEME.BgTop
reopenBtn.BorderSizePixel = 0
reopenBtn.Text = HUB_NAME .. " +"
reopenBtn.TextSize = 12
reopenBtn.Font = Enum.Font.GothamBold
reopenBtn.TextColor3 = THEME.TextMain
reopenBtn.Visible = false
reopenBtn.Parent = screenGui
addCorner(reopenBtn, 8)
addStroke(reopenBtn, THEME.Accent, 1.5)

local skipIntroOnStart = false
local introToken = 0

local function playIntro(revealMainAfter)
	introToken += 1
	local myToken = introToken

	if skipIntroOnStart and revealMainAfter then
		introBlur.Size = 0
		introOverlay.Visible = false
		mainFrame.Visible = true
		return
	end

	introOverlay.Visible = true
	introOverlay.BackgroundTransparency = 0.35
	introTitle.Text = "Welcome"
	introTitle.TextTransparency = 1
	introBlur.Size = 0
	if revealMainAfter then
		mainFrame.Visible = false
	end

	task.spawn(function()
		local fadeIn = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local fadeOut = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		if introToken ~= myToken or not screenGui.Parent then return end
		TweenService:Create(introBlur, fadeIn, { Size = 18 }):Play()
		TweenService:Create(introTitle, fadeIn, { TextTransparency = 0 }):Play()
		task.wait(0.95)

		if introToken ~= myToken or not screenGui.Parent then return end
		TweenService:Create(introTitle, fadeOut, { TextTransparency = 1 }):Play()
		task.wait(0.37)

		if introToken ~= myToken or not screenGui.Parent then return end
		introTitle.Text = "made by f3liks/11f3liks"
		TweenService:Create(introTitle, fadeIn, { TextTransparency = 0 }):Play()
		task.wait(1.05)

		if introToken ~= myToken or not screenGui.Parent then return end
		TweenService:Create(introTitle, fadeOut, { TextTransparency = 1 }):Play()
		TweenService:Create(introOverlay, fadeOut, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(introBlur, fadeOut, { Size = 0 }):Play()
		task.wait(0.4)

		if introToken ~= myToken or not screenGui.Parent then return end
		introBlur.Size = 0
		introOverlay.Visible = false
		if revealMainAfter then
			mainFrame.Visible = true
		end
	end)
end

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = THEME.BgTop
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
addCorner(topBar, 12)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -112, 1, 0)
titleLabel.Position = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = HUB_NAME .. "  |  v3.7"
titleLabel.TextSize = 14
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextColor3 = THEME.TextMain
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 28, 0, 24)
minBtn.Position = UDim2.new(1, -66, 0.5, -12)
minBtn.BackgroundColor3 = THEME.BgCardAlt
minBtn.Text = "-"
minBtn.TextSize = 16
minBtn.Font = Enum.Font.GothamBold
minBtn.TextColor3 = THEME.TextMain
minBtn.Parent = topBar
addCorner(minBtn, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 24)
closeBtn.Position = UDim2.new(1, -34, 0.5, -12)
closeBtn.BackgroundColor3 = THEME.Danger
closeBtn.Text = "X"
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextColor3 = THEME.TextMain
closeBtn.Parent = topBar
addCorner(closeBtn, 6)

bindTap(closeBtn, function()
	introToken += 1
	pcall(function() introBlur:Destroy() end)
	screenGui:Destroy()
end)

bindTap(minBtn, function()
	mainFrame.Visible = false
	reopenBtn.Visible = true
end)

bindTap(reopenBtn, function()
	reopenBtn.Visible = false
	mainFrame.Visible = true
end)

do
	local dragging = false
	local dragStart, startPos
	topBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = mainFrame.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			mainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- =========================================================
-- SIDEBAR & TAB SYSTEM
-- =========================================================
local sidebar = Instance.new("ScrollingFrame")
sidebar.Size = UDim2.new(0, 134, 1, -46)
sidebar.Position = UDim2.new(0, 6, 0, 42)
sidebar.BackgroundColor3 = THEME.BgSide
sidebar.BorderSizePixel = 0
sidebar.ScrollBarThickness = 3
sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
sidebar.Parent = mainFrame
addCorner(sidebar, 8)
addStroke(sidebar, THEME.Stroke, 1)
addPadding(sidebar, 6)

local sideList = Instance.new("UIListLayout")
sideList.Padding = UDim.new(0, 6)
sideList.SortOrder = Enum.SortOrder.LayoutOrder
sideList.Parent = sidebar

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -148, 1, -46)
contentArea.Position = UDim2.new(0, 144, 0, 42)
contentArea.BackgroundTransparency = 1
contentArea.Parent = mainFrame

local pages = {}
local tabButtons = {}

local function createPage(name, order)
	local page = Instance.new("ScrollingFrame")
	page.Name = name:gsub("%s+", "") .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 4
	page.ScrollingDirection = Enum.ScrollingDirection.Y
	page.Visible = false
	page.Parent = contentArea
	addPadding(page, 4)

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 18)
	end)

	pages[name] = page

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.LayoutOrder = order
	btn.BackgroundColor3 = THEME.BgCard
	btn.BorderSizePixel = 0
	btn.Text = name
	btn.TextSize = 11.5
	btn.Font = Enum.Font.GothamBold
	btn.TextColor3 = THEME.TextSub
	btn.Parent = sidebar
	addCorner(btn, 7)
	addStroke(btn, THEME.Stroke, 1)
	tabButtons[name] = btn

	bindTap(btn, function()
		for pName, pFrame in pairs(pages) do
			local isSel = (pName == name)
			pFrame.Visible = isSel
			if isSel then
				pFrame.CanvasPosition = Vector2.new(0, 0)
			end
		end
		for bName, bInst in pairs(tabButtons) do
			local active = (bName == name)
			bInst.BackgroundColor3 = active and THEME.AccentSoft or THEME.BgCard
			bInst.TextColor3 = active and THEME.TextMain or THEME.TextSub
		end
	end)

	return page
end

-- Activity Log helper (used across tabs + Tools & Console)
local logLines = {}
local logLabelRef = nil
local logScrollRef = nil

local function logActivity(msg)
	local stamp = os.date("%H:%M:%S")
	table.insert(logLines, string.format("[%s] %s", stamp, tostring(msg)))
	if #logLines > 60 then
		table.remove(logLines, 1)
	end
	if logLabelRef then
		logLabelRef.Text = table.concat(logLines, "\n")
	end
	if logScrollRef then
		task.defer(function()
			logScrollRef.CanvasPosition = Vector2.new(0, math.max(0, logScrollRef.AbsoluteCanvasSize.Y))
		end)
	end
end

-- =========================================================
-- TAB 1: SEARCH HUB (Joiner + Server Card + Built-In Rejoin)
-- =========================================================
local searchPage = createPage("Search Hub", 1)

local searchCard = makeCard(searchPage, 314, 1)
addPadding(searchCard, 6)

local subBar = Instance.new("Frame")
subBar.Size = UDim2.new(1, 0, 0, 20)
subBar.Position = UDim2.fromOffset(0, 0)
subBar.BackgroundTransparency = 1
subBar.Parent = searchCard

local joinerSubBtn = Instance.new("TextButton")
joinerSubBtn.Size = UDim2.new(0.5, -3, 1, 0)
joinerSubBtn.BackgroundColor3 = THEME.AccentSoft
joinerSubBtn.Text = "JOINER"
joinerSubBtn.TextColor3 = THEME.TextMain
joinerSubBtn.Font = Enum.Font.GothamBold
joinerSubBtn.TextSize = 9
joinerSubBtn.Parent = subBar
addCorner(joinerSubBtn, 5)
addStroke(joinerSubBtn, THEME.Stroke, 1)

local rejoinSubBtn = Instance.new("TextButton")
rejoinSubBtn.Size = UDim2.new(0.5, -3, 1, 0)
rejoinSubBtn.Position = UDim2.new(0.5, 3, 0, 0)
rejoinSubBtn.BackgroundColor3 = THEME.BgCardAlt
rejoinSubBtn.Text = "REJOIN EXEC"
rejoinSubBtn.TextColor3 = THEME.TextSub
rejoinSubBtn.Font = Enum.Font.GothamBold
rejoinSubBtn.TextSize = 9
rejoinSubBtn.Parent = subBar
addCorner(rejoinSubBtn, 5)
addStroke(rejoinSubBtn, THEME.Stroke, 1)

local joinerSubPage = Instance.new("Frame")
joinerSubPage.Size = UDim2.new(1, 0, 1, -40)
joinerSubPage.Position = UDim2.fromOffset(0, 24)
joinerSubPage.BackgroundTransparency = 1
joinerSubPage.Parent = searchCard

local rejoinSubPage = Instance.new("Frame")
rejoinSubPage.Size = UDim2.new(1, 0, 1, -40)
rejoinSubPage.Position = UDim2.fromOffset(0, 24)
rejoinSubPage.BackgroundTransparency = 1
rejoinSubPage.Visible = false
rejoinSubPage.Parent = searchCard

local shFooter = Instance.new("TextLabel")
shFooter.Size = UDim2.new(1, 0, 0, 15)
shFooter.Position = UDim2.new(0, 0, 1, -15)
shFooter.BackgroundTransparency = 1
shFooter.Text = "Enter a username, JobId, or hop servers."
shFooter.TextColor3 = THEME.TextSub
shFooter.TextXAlignment = Enum.TextXAlignment.Left
shFooter.TextTruncate = Enum.TextTruncate.AtEnd
shFooter.Font = Enum.Font.GothamSemibold
shFooter.TextSize = 9.5
shFooter.Parent = searchCard

bindTap(joinerSubBtn, function()
	joinerSubPage.Visible = true
	rejoinSubPage.Visible = false
	searchPage.CanvasPosition = Vector2.new(0, 0)
	joinerSubBtn.BackgroundColor3 = THEME.AccentSoft
	joinerSubBtn.TextColor3 = THEME.TextMain
	rejoinSubBtn.BackgroundColor3 = THEME.BgCardAlt
	rejoinSubBtn.TextColor3 = THEME.TextSub
end)

bindTap(rejoinSubBtn, function()
	joinerSubPage.Visible = false
	rejoinSubPage.Visible = true
	searchPage.CanvasPosition = Vector2.new(0, 0)
	rejoinSubBtn.BackgroundColor3 = THEME.AccentSoft
	rejoinSubBtn.TextColor3 = THEME.TextMain
	joinerSubBtn.BackgroundColor3 = THEME.BgCardAlt
	joinerSubBtn.TextColor3 = THEME.TextSub
end)

-- Joiner Row 1: Username + SEARCH
local inp = prepInput(Instance.new("TextBox"))
inp.Size = UDim2.new(1, -78, 0, 22)
inp.Position = UDim2.fromOffset(0, 0)
inp.BackgroundColor3 = THEME.BgInput
inp.PlaceholderText = "Enter username..."
inp.PlaceholderColor3 = THEME.TextSub
inp.Text = ""
inp.TextColor3 = THEME.TextMain
inp.Font = Enum.Font.GothamSemibold
inp.TextSize = 10
inp.Parent = joinerSubPage
addCorner(inp, 6)
addStroke(inp, THEME.Stroke, 1)

local sBtn = Instance.new("TextButton")
sBtn.Size = UDim2.fromOffset(72, 22)
sBtn.Position = UDim2.new(1, -72, 0, 0)
sBtn.BackgroundColor3 = THEME.Accent
sBtn.Text = "SEARCH"
sBtn.TextColor3 = THEME.TextMain
sBtn.Font = Enum.Font.GothamBold
sBtn.TextSize = 10
sBtn.Parent = joinerSubPage
addCorner(sBtn, 6)

-- Joiner Row 2: JobId + JOIN JOB + CLR
local jobInp = prepInput(Instance.new("TextBox"))
jobInp.Size = UDim2.new(1, -114, 0, 20)
jobInp.Position = UDim2.fromOffset(0, 26)
jobInp.BackgroundColor3 = THEME.BgInput
jobInp.PlaceholderText = "Paste JobId to join..."
jobInp.PlaceholderColor3 = THEME.TextSub
jobInp.Text = ""
jobInp.TextColor3 = THEME.TextMain
jobInp.Font = Enum.Font.Code
jobInp.TextSize = 9.5
jobInp.Parent = joinerSubPage
addCorner(jobInp, 6)
addStroke(jobInp, THEME.Stroke, 1)

local joinJobBtn = Instance.new("TextButton")
joinJobBtn.Size = UDim2.fromOffset(72, 20)
joinJobBtn.Position = UDim2.new(1, -108, 0, 26)
joinJobBtn.BackgroundColor3 = THEME.Success
joinJobBtn.Text = "JOIN JOB"
joinJobBtn.TextColor3 = THEME.TextMain
joinJobBtn.Font = Enum.Font.GothamBold
joinJobBtn.TextSize = 9.5
joinJobBtn.Parent = joinerSubPage
addCorner(joinJobBtn, 5)

local clrBtn = Instance.new("TextButton")
clrBtn.Size = UDim2.fromOffset(32, 20)
clrBtn.Position = UDim2.new(1, -32, 0, 26)
clrBtn.BackgroundColor3 = THEME.BgCardAlt
clrBtn.Text = "CLR"
clrBtn.TextColor3 = THEME.TextMain
clrBtn.Font = Enum.Font.GothamBold
clrBtn.TextSize = 9.5
clrBtn.Parent = joinerSubPage
addCorner(clrBtn, 5)

-- Joiner Row 3: Optional PlaceId + JOBID + HOP + REF ID
local placeInp = prepInput(Instance.new("TextBox"))
placeInp.Size = UDim2.new(1, -170, 0, 20)
placeInp.Position = UDim2.fromOffset(0, 50)
placeInp.BackgroundColor3 = THEME.BgInput
placeInp.PlaceholderText = "PlaceId (opt)"
placeInp.PlaceholderColor3 = THEME.TextSub
placeInp.Text = ""
placeInp.TextColor3 = THEME.TextMain
placeInp.Font = Enum.Font.Code
placeInp.TextSize = 9.5
placeInp.Parent = joinerSubPage
addCorner(placeInp, 6)
addStroke(placeInp, THEME.Stroke, 1)

local cpBtn = Instance.new("TextButton")
cpBtn.Size = UDim2.fromOffset(54, 20)
cpBtn.Position = UDim2.new(1, -164, 0, 50)
cpBtn.BackgroundColor3 = Color3.fromRGB(34, 88, 68)
cpBtn.Text = "JOBID"
cpBtn.TextColor3 = THEME.TextMain
cpBtn.Font = Enum.Font.GothamBold
cpBtn.TextSize = 9
cpBtn.Parent = joinerSubPage
addCorner(cpBtn, 5)

local hopBtn = Instance.new("TextButton")
hopBtn.Size = UDim2.fromOffset(48, 20)
hopBtn.Position = UDim2.new(1, -106, 0, 50)
hopBtn.BackgroundColor3 = Color3.fromRGB(82, 56, 128)
hopBtn.Text = "HOP"
hopBtn.TextColor3 = THEME.TextMain
hopBtn.Font = Enum.Font.GothamBold
hopBtn.TextSize = 9
hopBtn.Parent = joinerSubPage
addCorner(hopBtn, 5)

local sampleJobBtn = Instance.new("TextButton")
sampleJobBtn.Size = UDim2.fromOffset(54, 20)
sampleJobBtn.Position = UDim2.new(1, -54, 0, 50)
sampleJobBtn.BackgroundColor3 = Color3.fromRGB(54, 44, 112)
sampleJobBtn.Text = "REF ID"
sampleJobBtn.TextColor3 = THEME.TextMain
sampleJobBtn.Font = Enum.Font.GothamBold
sampleJobBtn.TextSize = 9
sampleJobBtn.Parent = joinerSubPage
addCorner(sampleJobBtn, 5)

-- Server Snapshot Card
local srvCard = Instance.new("Frame")
srvCard.Size = UDim2.new(1, 0, 0, 68)
srvCard.Position = UDim2.fromOffset(0, 74)
srvCard.BackgroundColor3 = Color3.fromRGB(48, 24, 126)
srvCard.BorderSizePixel = 0
srvCard.Parent = joinerSubPage
addCorner(srvCard, 7)

local srvCapLbl = Instance.new("TextLabel")
srvCapLbl.Size = UDim2.new(1, -12, 0, 14)
srvCapLbl.Position = UDim2.fromOffset(6, 3)
srvCapLbl.BackgroundTransparency = 1
srvCapLbl.Text = "99 of 100 people max (Live Sync)"
srvCapLbl.TextColor3 = Color3.fromRGB(248, 246, 255)
srvCapLbl.TextXAlignment = Enum.TextXAlignment.Left
srvCapLbl.Font = Enum.Font.GothamBold
srvCapLbl.TextSize = 9.5
srvCapLbl.Parent = srvCard

local capTrack = Instance.new("Frame")
capTrack.Size = UDim2.new(1, -12, 0, 4)
capTrack.Position = UDim2.fromOffset(6, 18)
capTrack.BackgroundColor3 = Color3.fromRGB(25, 12, 70)
capTrack.BorderSizePixel = 0
capTrack.Parent = srvCard
addCorner(capTrack, 2)

local capFill = Instance.new("Frame")
capFill.Size = UDim2.new(0.99, 0, 1, 0)
capFill.BackgroundColor3 = Color3.fromRGB(225, 222, 255)
capFill.BorderSizePixel = 0
capFill.Parent = capTrack
addCorner(capFill, 2)

local srvStatsLbl = Instance.new("TextLabel")
srvStatsLbl.Size = UDim2.new(1, -12, 0, 28)
srvStatsLbl.Position = UDim2.fromOffset(6, 24)
srvStatsLbl.BackgroundTransparency = 1
srvStatsLbl.Text = "Estimated Ping: 420 ms  |  Server Performance: 100%\n89 English Speakers  |  Latest Place Version"
srvStatsLbl.TextColor3 = Color3.fromRGB(238, 236, 255)
srvStatsLbl.TextXAlignment = Enum.TextXAlignment.Left
srvStatsLbl.TextYAlignment = Enum.TextYAlignment.Top
srvStatsLbl.TextWrapped = true
srvStatsLbl.Font = Enum.Font.GothamSemibold
srvStatsLbl.TextSize = 9
srvStatsLbl.Parent = srvCard

local srvIdLbl = Instance.new("TextLabel")
srvIdLbl.Size = UDim2.new(1, -12, 0, 13)
srvIdLbl.Position = UDim2.fromOffset(6, 52)
srvIdLbl.BackgroundTransparency = 1
srvIdLbl.Text = "ID: 945b53b1-c171-47d7-879b-696c0ae9f98e"
srvIdLbl.TextColor3 = Color3.fromRGB(210, 205, 255)
srvIdLbl.TextXAlignment = Enum.TextXAlignment.Left
srvIdLbl.TextTruncate = Enum.TextTruncate.AtEnd
srvIdLbl.Font = Enum.Font.Code
srvIdLbl.TextSize = 9
srvIdLbl.Parent = srvCard

-- Search Results List
local resultsBox = Instance.new("Frame")
resultsBox.Size = UDim2.new(1, 0, 1, -146)
resultsBox.Position = UDim2.fromOffset(0, 146)
resultsBox.BackgroundColor3 = THEME.BgInput
resultsBox.BorderSizePixel = 0
resultsBox.Parent = joinerSubPage
addCorner(resultsBox, 7)
addStroke(resultsBox, THEME.Stroke, 1)

local resultsScroll = Instance.new("ScrollingFrame")
resultsScroll.Size = UDim2.new(1, -8, 1, -8)
resultsScroll.Position = UDim2.fromOffset(4, 4)
resultsScroll.BackgroundTransparency = 1
resultsScroll.BorderSizePixel = 0
resultsScroll.ScrollBarThickness = 2
resultsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
resultsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
resultsScroll.Parent = resultsBox

local resultsLayout = Instance.new("UIListLayout", resultsScroll)
resultsLayout.SortOrder = Enum.SortOrder.LayoutOrder
resultsLayout.Padding = UDim.new(0, 6)

-- Built-In Rejoin Auto-Exec Sub-Tab (ONLY queues when using built-in rejoin)
local rejoinInfoLbl = makeLabel(
	rejoinSubPage,
	"Auto-exec queues ONLY when tapping REJOIN + QUEUE below (normal hops/joins do not queue).",
	10.5,
	true,
	THEME.TextMain,
	1
)
rejoinInfoLbl.Position = UDim2.fromOffset(0, 2)
rejoinInfoLbl.Size = UDim2.new(1, 0, 0, 30)

local queueUrlInp = prepInput(Instance.new("TextBox"))
queueUrlInp.Size = UDim2.new(1, 0, 0, 26)
queueUrlInp.Position = UDim2.fromOffset(0, 38)
queueUrlInp.BackgroundColor3 = THEME.BgInput
queueUrlInp.PlaceholderText = "Raw URL for auto-exec on built-in rejoin..."
queueUrlInp.PlaceholderColor3 = THEME.TextSub
queueUrlInp.Text = "https://raw.githubusercontent.com/scriptguypro1/f3liks-hub-v3.7/refs/heads/main/hub.lua"
queueUrlInp.TextColor3 = THEME.TextMain
queueUrlInp.Font = Enum.Font.Code
queueUrlInp.TextSize = 9.5
queueUrlInp.Parent = rejoinSubPage
addCorner(queueUrlInp, 6)
addStroke(queueUrlInp, THEME.Stroke, 1)

local sameJobMode = false
local sameJobBtn = makeButton(rejoinSubPage, "MODE: ANY SRV", THEME.BgCardAlt, function() end)
sameJobBtn.Size = UDim2.new(0.48, -4, 0, 28)
sameJobBtn.Position = UDim2.fromOffset(0, 72)

local rejoinExecBtn = makeButton(rejoinSubPage, "REJOIN + QUEUE", THEME.Success, function() end)
rejoinExecBtn.Size = UDim2.new(0.52, -4, 0, 28)
rejoinExecBtn.Position = UDim2.new(0.48, 4, 0, 72)

bindTap(sameJobBtn, function()
	sameJobMode = not sameJobMode
	sameJobBtn.Text = sameJobMode and "MODE: SAME ID" or "MODE: ANY SRV"
	sameJobBtn.BackgroundColor3 = sameJobMode and THEME.AccentSoft or THEME.BgCardAlt
end)

local function triggerBuiltInRejoin(forceSameJob)
	local qFn = getQueueFn()
	local rawUrl = trimStr(queueUrlInp.Text)
	if type(qFn) == "function" and rawUrl ~= "" then
		local payload = string.format("pcall(function() loadstring(game:HttpGet(%q))() end)", rawUrl)
		pcall(qFn, payload)
		shFooter.Text = "Armed auto-exec for built-in rejoin..."
		shFooter.TextColor3 = THEME.Success
		logActivity("Armed queue_on_teleport for built-in rejoin.")
	else
		shFooter.Text = "Rejoining (no queue URL set or queue API N/A)..."
		shFooter.TextColor3 = THEME.Warn
		logActivity("Started built-in rejoin.")
	end

	task.spawn(function()
		local ok, err = pcall(function()
			if (forceSameJob or sameJobMode) and game.JobId ~= "" then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
			else
				TeleportService:Teleport(game.PlaceId, LocalPlayer)
			end
		end)
		if not ok then
			shFooter.Text = "Rejoin failed: " .. tostring(err)
			shFooter.TextColor3 = THEME.Danger
			logActivity("Built-in rejoin error: " .. tostring(err))
		end
	end)
end

bindTap(rejoinExecBtn, function()
	triggerBuiltInRejoin(sameJobMode)
end)

local function teleportToJob(rawJobId, rawPlaceId)
	local cleanJob = trimStr(rawJobId)
	if cleanJob == "" then
		shFooter.Text = "Paste a JobId first."
		shFooter.TextColor3 = THEME.Warn
		return
	end
	local targetPlace = tonumber(trimStr(rawPlaceId)) or game.PlaceId
	shFooter.Text = "Joining JobId: " .. cleanJob .. "..."
	shFooter.TextColor3 = THEME.Success
	logActivity("Joining JobId " .. cleanJob)
	task.spawn(function()
		local ok, err = pcall(function()
			TeleportService:TeleportToPlaceInstance(targetPlace, cleanJob, LocalPlayer)
		end)
		if not ok then
			shFooter.Text = "JobId join error: " .. tostring(err)
			shFooter.TextColor3 = THEME.Danger
		end
	end)
end

bindTap(sampleJobBtn, function()
	local refId = "945b53b1-c171-47d7-879b-696c0ae9f98e"
	jobInp.Text = refId
	srvIdLbl.Text = "ID: " .. refId
	shFooter.Text = "Loaded reference JobId. Tap JOIN JOB."
	shFooter.TextColor3 = THEME.Accent
end)

bindTap(joinJobBtn, function()
	teleportToJob(jobInp.Text, placeInp.Text)
end)

bindTap(clrBtn, function()
	inp.Text = ""
	jobInp.Text = ""
	placeInp.Text = ""
	shFooter.Text = "Cleared inputs."
	shFooter.TextColor3 = THEME.TextSub
end)

bindTap(cpBtn, function()
	local jid = game.JobId ~= "" and game.JobId or "N/A"
	if game.JobId ~= "" then
		safeClipboard(game.JobId)
		jobInp.Text = game.JobId
	end
	shFooter.Text = "Current JobId: " .. jid
	shFooter.TextColor3 = THEME.Success
end)

bindTap(hopBtn, function()
	shFooter.Text = "Searching for a new server..."
	shFooter.TextColor3 = THEME.Accent
	logActivity("Server hop requested.")
	task.spawn(function()
		local hopped = false
		local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&limit=100", game.PlaceId)
		local ok, raw = pcall(function() return game:HttpGet(url) end)
		if ok and raw then
			local dOk, data = pcall(function() return HttpService:JSONDecode(raw) end)
			if dOk and data and type(data.data) == "table" then
				for _, srv in ipairs(data.data) do
					if srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 999) then
						if pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer) end) then
							hopped = true
							break
						end
					end
				end
			end
		end
		if not hopped then
			pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
		end
	end)
end)

local function resolveGameName(placeId, fallbackLocation)
	if placeId and placeId > 0 then
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(placeId) end)
		if ok and info and info.Name and info.Name ~= "" then
			return info.Name
		end
	end
	if fallbackLocation and fallbackLocation ~= "" then
		return fallbackLocation
	end
	return "None / Unknown"
end

bindTap(sBtn, function()
	local q = trimStr(inp.Text)
	if q == "" then
		shFooter.Text = "Enter a username first."
		shFooter.TextColor3 = THEME.Warn
		return
	end
	local customJob = trimStr(jobInp.Text)
	if customJob == "" then customJob = nil end

	shFooter.Text = "Fetching data for " .. q .. "..."
	shFooter.TextColor3 = THEME.Accent

	local cardItem = Instance.new("Frame")
	cardItem.Size = UDim2.new(1, 0, 0, 118)
	cardItem.BackgroundColor3 = THEME.BgCard
	cardItem.BorderSizePixel = 0
	cardItem.Parent = resultsScroll
	addCorner(cardItem, 6)
	addStroke(cardItem, THEME.Stroke, 1)

	local xBtn = Instance.new("TextButton")
	xBtn.Size = UDim2.fromOffset(18, 18)
	xBtn.Position = UDim2.new(1, -22, 0, 4)
	xBtn.BackgroundColor3 = THEME.Danger
	xBtn.Text = "X"
	xBtn.TextColor3 = THEME.TextMain
	xBtn.Font = Enum.Font.GothamBold
	xBtn.TextSize = 9
	xBtn.Parent = cardItem
	addCorner(xBtn, 4)
	bindTap(xBtn, function() cardItem:Destroy() end)

	local img = Instance.new("ImageLabel")
	img.Size = UDim2.fromOffset(44, 44)
	img.Position = UDim2.fromOffset(6, 6)
	img.BackgroundColor3 = THEME.BgCardAlt
	img.BorderSizePixel = 0
	img.Parent = cardItem
	addCorner(img, 5)

	local joinBtn = Instance.new("TextButton")
	joinBtn.Size = UDim2.fromOffset(44, 18)
	joinBtn.Position = UDim2.fromOffset(6, 54)
	joinBtn.BackgroundColor3 = THEME.Success
	joinBtn.Text = "JOIN"
	joinBtn.TextColor3 = THEME.TextMain
	joinBtn.Font = Enum.Font.GothamBold
	joinBtn.TextSize = 9
	joinBtn.Visible = false
	joinBtn.Parent = cardItem
	addCorner(joinBtn, 4)

	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -80, 1, -8)
	txt.Position = UDim2.fromOffset(54, 4)
	txt.BackgroundTransparency = 1
	txt.Font = Enum.Font.GothamSemibold
	txt.TextColor3 = THEME.TextMain
	txt.TextSize = 9
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.TextYAlignment = Enum.TextYAlignment.Top
	txt.TextWrapped = true
	txt.Text = "Fetching data..."
	txt.Parent = cardItem

	task.spawn(function()
		local ok, uid = pcall(function() return Players:GetUserIdFromNameAsync(q) end)
		if not ok or not uid then
			txt.Text = "Error: User not found."
			shFooter.Text = "User not found."
			shFooter.TextColor3 = THEME.Danger
			return
		end

		local tOk, tUrl = pcall(function()
			return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		end)
		if tOk and tUrl then img.Image = tUrl end

		local aOk, aData = pcall(function()
			return HttpService:JSONDecode(game:HttpGet("https://users.roblox.com/v1/users/" .. uid))
		end)
		local dName, name, bio = "Unknown", q, "None"
		if aOk and aData then
			dName = aData.displayName or "Unknown"
			name = aData.name or q
			bio = (aData.description and aData.description ~= "") and aData.description or "None"
		end

		local st = "Offline / Unknown"
		local targetPlaceId = nil
		local targetJobId = customJob
		local gameName = "Not in a game"

		if Players:GetPlayerByUserId(uid) then
			st = "In This Server"
			targetPlaceId = game.PlaceId
			if not targetJobId and game.JobId ~= "" then
				targetJobId = game.JobId
			end
			gameName = resolveGameName(game.PlaceId, "Current Game")
		else
			local onOk, onList = pcall(function() return LocalPlayer:GetFriendsOnline(200) end)
			if onOk and onList then
				for _, fr in ipairs(onList) do
					if fr.VisitorId == uid or fr.UserId == uid then
						st = "Online (Friend)"
						if fr.PlaceId and fr.PlaceId > 0 then
							targetPlaceId = fr.PlaceId
							gameName = resolveGameName(fr.PlaceId, fr.LastLocation)
						elseif fr.LastLocation and fr.LastLocation ~= "" then
							gameName = fr.LastLocation
						end
						if not targetJobId and fr.GameId and fr.GameId ~= "" then
							targetJobId = fr.GameId
						end
						break
					end
				end
			end
		end

		if not targetPlaceId and targetJobId then
			targetPlaceId = tonumber(trimStr(placeInp.Text)) or game.PlaceId
			gameName = resolveGameName(targetPlaceId, "Current Game")
		end

		if targetPlaceId and targetPlaceId > 0 then
			joinBtn.Visible = true
			bindTap(joinBtn, function()
				shFooter.Text = "Teleporting to server..."
				shFooter.TextColor3 = THEME.Success
				local tpOk, tpErr = pcall(function()
					if targetJobId and targetJobId ~= "" then
						TeleportService:TeleportToPlaceInstance(targetPlaceId, targetJobId, LocalPlayer)
					else
						TeleportService:Teleport(targetPlaceId, LocalPlayer)
					end
				end)
				if not tpOk then
					shFooter.Text = "Join failed: " .. tostring(tpErr)
					shFooter.TextColor3 = THEME.Danger
				end
			end)
		end

		txt.Text = string.format(
			"User: %s (@%s) | ID: %s\nStatus: %s | Game: %s\nJobId: %s\nBio: %s",
			dName, name, tostring(uid), st, gameName, tostring(targetJobId or "Hidden/N/A"), bio
		)
		shFooter.Text = "Found @" .. name .. " (" .. st .. ")"
		shFooter.TextColor3 = THEME.Accent
	end)
end)

task.spawn(function()
	while screenGui.Parent do
		local curCount = #Players:GetPlayers()
		local maxCount = math.max(Players.MaxPlayers, 1)
		capFill.Size = UDim2.new(math.clamp(curCount / maxCount, 0, 1), 0, 1, 0)
		srvCapLbl.Text = string.format("%d of %d people max (Live Sync)", curCount, maxCount)

		local pingMs = 420
		pcall(function()
			local v = Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
			if type(v) == "number" and v > 0 then
				pingMs = math.round(v)
			end
		end)

		local activeJob = game.JobId ~= "" and game.JobId or "945b53b1-c171-47d7-879b-696c0ae9f98e"
		srvStatsLbl.Text = string.format(
			"Estimated Ping: %d ms  |  Server Performance: 100%%\n%d English Speakers  |  Latest Place Version",
			pingMs,
			curCount
		)
		srvIdLbl.Text = "ID: " .. activeJob
		task.wait(1.5)
	end
end)

-- =========================================================
-- TAB 2: MOVEMENT & VISUALS
-- =========================================================
local movePage = createPage("Movement & Visuals", 2)

local moveCard = makeCard(movePage, 114, 1)
addPadding(moveCard, 7)

local wsInput = makeInput(moveCard, "WalkSpeed", "24", 58)
wsInput.Position = UDim2.fromOffset(7, 7)
local wsApply = makeButton(moveCard, "Set Speed", THEME.Accent, function()
	local hum = getHumanoid()
	local val = tonumber(trimStr(wsInput.Text))
	if hum and val then
		hum.WalkSpeed = math.clamp(val, 0, 250)
		logActivity("Set WalkSpeed to " .. tostring(hum.WalkSpeed))
	end
end)
wsApply.Size = UDim2.fromOffset(78, 28)
wsApply.Position = UDim2.fromOffset(70, 7)

local hhInput = makeInput(moveCard, "HipHeight", "2", 56)
hhInput.Position = UDim2.fromOffset(156, 7)
local hhApply = makeButton(moveCard, "Set Hip", THEME.AccentSoft, function()
	local hum = getHumanoid()
	local val = tonumber(trimStr(hhInput.Text))
	if hum and val then
		hum.HipHeight = math.clamp(val, -10, 50)
		logActivity("Set HipHeight to " .. tostring(hum.HipHeight))
	end
end)
hhApply.Size = UDim2.fromOffset(66, 28)
hhApply.Position = UDim2.fromOffset(217, 7)

local noclipOn = false
local noclipBtn = makeButton(moveCard, "Noclip: OFF", THEME.BgCardAlt, function() end)
noclipBtn.Size = UDim2.fromOffset(92, 28)
noclipBtn.Position = UDim2.fromOffset(7, 42)
noclipBtn.MouseButton1Click:Connect(function()
	noclipOn = not noclipOn
	noclipBtn.Text = noclipOn and "Noclip: ON" or "Noclip: OFF"
	noclipBtn.BackgroundColor3 = noclipOn and THEME.Success or THEME.BgCardAlt
	logActivity("Noclip " .. (noclipOn and "enabled" or "disabled"))
end)

local spinOn = false
local spinSpeedInput = makeInput(moveCard, "Spin", "8", 46)
spinSpeedInput.Position = UDim2.fromOffset(105, 42)
local spinBtn = makeButton(moveCard, "Spin: OFF", THEME.BgCardAlt, function() end)
spinBtn.Size = UDim2.fromOffset(74, 28)
spinBtn.Position = UDim2.fromOffset(156, 42)
spinBtn.MouseButton1Click:Connect(function()
	spinOn = not spinOn
	spinBtn.Text = spinOn and "Spin: ON" or "Spin: OFF"
	spinBtn.BackgroundColor3 = spinOn and THEME.Success or THEME.BgCardAlt
	logActivity("Spin " .. (spinOn and "enabled" or "disabled"))
end)

local resetCharBtn = makeButton(moveCard, "Reset Char", THEME.Danger, function()
	local hum = getHumanoid()
	if hum then
		hum.Health = 0
		logActivity("Reset character.")
	end
end)
resetCharBtn.Size = UDim2.fromOffset(126, 28)
resetCharBtn.Position = UDim2.fromOffset(236, 42)

-- Waypoints Card (Save Pos, TP Saved, Clear Pos)
local wpCard = makeCard(movePage, 74, 2)
addPadding(wpCard, 7)
local savedCFrame = nil
local wpStatus = makeLabel(wpCard, "Saved Position: None", 11, true, THEME.TextSub, 1)
wpStatus.Position = UDim2.fromOffset(7, 5)
wpStatus.Size = UDim2.new(1, -14, 0, 18)

local savePosBtn = makeButton(wpCard, "Save Pos", THEME.Accent, function()
	local root = getRoot()
	if root then
		savedCFrame = root.CFrame
		wpStatus.Text = string.format("Saved Pos: %.0f, %.0f, %.0f", root.Position.X, root.Position.Y, root.Position.Z)
		wpStatus.TextColor3 = THEME.Success
		logActivity("Saved current position.")
	end
end)
savePosBtn.Size = UDim2.fromOffset(104, 28)
savePosBtn.Position = UDim2.fromOffset(7, 36)

local tpSavedBtn = makeButton(wpCard, "TP Saved", THEME.Success, function()
	local root = getRoot()
	if root and savedCFrame then
		root.CFrame = savedCFrame + Vector3.new(0, 2, 0)
		logActivity("Teleported to saved position.")
	end
end)
tpSavedBtn.Size = UDim2.fromOffset(104, 28)
tpSavedBtn.Position = UDim2.fromOffset(117, 36)

local clearPosBtn = makeButton(wpCard, "Clear Pos", THEME.BgCardAlt, function()
	savedCFrame = nil
	wpStatus.Text = "Saved Position: None"
	wpStatus.TextColor3 = THEME.TextSub
	logActivity("Cleared saved position.")
end)
clearPosBtn.Size = UDim2.fromOffset(104, 28)
clearPosBtn.Position = UDim2.fromOffset(227, 36)

-- Visuals Card (Fullbright & No Fog)
local visCard = makeCard(movePage, 44, 3)
addPadding(visCard, 7)
local fullbrightBtn = makeButton(visCard, "Fullbright", THEME.AccentSoft, function()
	Lighting.Brightness = 2
	Lighting.ClockTime = 14
	Lighting.GlobalShadows = false
	Lighting.Ambient = Color3.fromRGB(200, 200, 200)
	logActivity("Applied Fullbright preset.")
end)
fullbrightBtn.Size = UDim2.fromOffset(120, 28)
fullbrightBtn.Position = UDim2.fromOffset(7, 8)

local noFogBtn = makeButton(visCard, "No Fog", THEME.AccentSoft, function()
	Lighting.FogStart = 1e6
	Lighting.FogEnd = 1e6
	for _, desc in ipairs(Lighting:GetDescendants()) do
		if desc:IsA("Atmosphere") then
			desc.Density = 0
		end
	end
	logActivity("Cleared fog/atmosphere.")
end)
noFogBtn.Size = UDim2.fromOffset(120, 28)
noFogBtn.Position = UDim2.fromOffset(134, 8)

RunService.Stepped:Connect(function()
	local char = getChar()
	if noclipOn and char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	if spinOn then
		local root = getRoot()
		local spd = tonumber(trimStr(spinSpeedInput.Text)) or 8
		if root then
			root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(spd * 45) * dt, 0)
		end
	end
end)

-- =========================================================
-- TAB 3: PLAYER & SERVER (Session Card + Auto-Rejoin + List)
-- =========================================================
local psPage = createPage("Player & Server", 3)

local sessionCard = makeCard(psPage, 88, 1)
addPadding(sessionCard, 7)

local sessionLbl = makeLabel(sessionCard, "Loading session stats...", 10.5, true, THEME.TextMain, 1)
sessionLbl.Position = UDim2.fromOffset(7, 5)
sessionLbl.Size = UDim2.new(1, -14, 0, 38)

local copyPlaceBtn = makeButton(sessionCard, "Copy PlaceId", THEME.BgCardAlt, function()
	safeClipboard(tostring(game.PlaceId))
	logActivity("Copied PlaceId " .. tostring(game.PlaceId))
end)
copyPlaceBtn.Size = UDim2.fromOffset(102, 26)
copyPlaceBtn.Position = UDim2.fromOffset(7, 52)

local copyJobPsBtn = makeButton(sessionCard, "Copy JobId", THEME.BgCardAlt, function()
	if game.JobId ~= "" then
		safeClipboard(game.JobId)
		logActivity("Copied JobId.")
	end
end)
copyJobPsBtn.Size = UDim2.fromOffset(102, 26)
copyJobPsBtn.Position = UDim2.fromOffset(115, 52)

local afkOn = false
local afkBtn = makeButton(sessionCard, "Anti-AFK: OFF", THEME.BgCardAlt, function() end)
afkBtn.Size = UDim2.fromOffset(104, 26)
afkBtn.Position = UDim2.fromOffset(223, 52)
afkBtn.MouseButton1Click:Connect(function()
	afkOn = not afkOn
	afkBtn.Text = afkOn and "Anti-AFK: ON" or "Anti-AFK: OFF"
	afkBtn.BackgroundColor3 = afkOn and THEME.Success or THEME.BgCardAlt
	logActivity("Anti-AFK " .. (afkOn and "enabled" or "disabled"))
end)

LocalPlayer.Idled:Connect(function()
	if afkOn then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

-- Auto-Rejoin on Kick / Disconnect Card
local autoRejoinCard = makeCard(psPage, 46, 2)
addPadding(autoRejoinCard, 7)

local autoRejoinOn = false
local autoRejoinSameSrv = true
local autoRejoinBtn = makeButton(autoRejoinCard, "Auto-Rejoin: OFF", THEME.BgCardAlt, function() end)
autoRejoinBtn.Size = UDim2.fromOffset(132, 28)
autoRejoinBtn.Position = UDim2.fromOffset(7, 8)
autoRejoinBtn.MouseButton1Click:Connect(function()
	autoRejoinOn = not autoRejoinOn
	autoRejoinBtn.Text = autoRejoinOn and "Auto-Rejoin: ON" or "Auto-Rejoin: OFF"
	autoRejoinBtn.BackgroundColor3 = autoRejoinOn and THEME.Success or THEME.BgCardAlt
	logActivity("Auto-Rejoin on kick/disconnect " .. (autoRejoinOn and "enabled" or "disabled"))
end)

local arModeBtn = makeButton(autoRejoinCard, "Target: Same ID", THEME.AccentSoft, function() end)
arModeBtn.Size = UDim2.fromOffset(124, 28)
arModeBtn.Position = UDim2.fromOffset(145, 8)
arModeBtn.MouseButton1Click:Connect(function()
	autoRejoinSameSrv = not autoRejoinSameSrv
	arModeBtn.Text = autoRejoinSameSrv and "Target: Same ID" or "Target: Any Srv"
end)

game:GetService("GuiService").ErrorMessageChanged:Connect(function(msg)
	if autoRejoinOn and msg and msg ~= "" then
		task.spawn(function()
			task.wait(1)
			pcall(function()
				if autoRejoinSameSrv and game.JobId ~= "" then
					TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
				else
					TeleportService:Teleport(game.PlaceId, LocalPlayer)
				end
			end)
		end)
	end
end)

-- Compact Live Player List (One-tap TP or Copy Name/UserId)
local plrListCard = makeCard(psPage, 134, 3)
addPadding(plrListCard, 6)
makeLabel(plrListCard, "Live Server Players (Tap TP or Copy)", 11, true, THEME.TextMain, 1)

local plrScroll = Instance.new("ScrollingFrame")
plrScroll.Size = UDim2.new(1, 0, 1, -24)
plrScroll.Position = UDim2.fromOffset(0, 24)
plrScroll.BackgroundColor3 = THEME.BgInput
plrScroll.BorderSizePixel = 0
plrScroll.ScrollBarThickness = 3
plrScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
plrScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
plrScroll.Parent = plrListCard
addCorner(plrScroll, 6)

local plrLayout = Instance.new("UIListLayout", plrScroll)
plrLayout.SortOrder = Enum.SortOrder.LayoutOrder
plrLayout.Padding = UDim.new(0, 4)

local function refreshPlayerList()
	for _, child in ipairs(plrScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	for idx, plr in ipairs(Players:GetPlayers()) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 24)
		row.LayoutOrder = idx
		row.BackgroundColor3 = THEME.BgCardAlt
		row.BorderSizePixel = 0
		row.Parent = plrScroll
		addCorner(row, 5)

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -108, 1, 0)
		nameLbl.Position = UDim2.fromOffset(6, 0)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Text = string.format("%s (@%s)", plr.DisplayName, plr.Name)
		nameLbl.TextColor3 = THEME.TextMain
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		nameLbl.Font = Enum.Font.GothamSemibold
		nameLbl.TextSize = 10
		nameLbl.Parent = row

		local tpBtn = Instance.new("TextButton")
		tpBtn.Size = UDim2.fromOffset(36, 18)
		tpBtn.Position = UDim2.new(1, -98, 0.5, -9)
		tpBtn.BackgroundColor3 = THEME.Accent
		tpBtn.Text = "TP"
		tpBtn.TextColor3 = THEME.TextMain
		tpBtn.Font = Enum.Font.GothamBold
		tpBtn.TextSize = 9
		tpBtn.Parent = row
		addCorner(tpBtn, 4)
		bindTap(tpBtn, function()
			local myRoot = getRoot()
			local targetRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if myRoot and targetRoot then
				myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
				logActivity("Teleported to @" .. plr.Name)
			end
		end)

		local cpPlrBtn = Instance.new("TextButton")
		cpPlrBtn.Size = UDim2.fromOffset(54, 18)
		cpPlrBtn.Position = UDim2.new(1, -58, 0.5, -9)
		cpPlrBtn.BackgroundColor3 = THEME.BgCard
		cpPlrBtn.Text = "Copy ID"
		cpPlrBtn.TextColor3 = THEME.TextMain
		cpPlrBtn.Font = Enum.Font.GothamBold
		cpPlrBtn.TextSize = 9
		cpPlrBtn.Parent = row
		addCorner(cpPlrBtn, 4)
		bindTap(cpPlrBtn, function()
			safeClipboard(string.format("%s (%d)", plr.Name, plr.UserId))
			logActivity("Copied @" .. plr.Name .. " (" .. tostring(plr.UserId) .. ")")
		end)
	end
end

Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(refreshPlayerList)
refreshPlayerList()

local startClock = os.clock()
local lastFps = 60
RenderStepped:Connect(function(dt)
	if dt > 0 then
		lastFps = math.round(1 / dt)
	end
end)

task.spawn(function()
	while screenGui.Parent do
		local pingMs = 0
		pcall(function()
			local v = Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
			if type(v) == "number" then pingMs = math.round(v) end
		end)
		local elapsed = math.floor(os.clock() - startClock)
		local mins = math.floor(elapsed / 60)
		local secs = elapsed % 60
		local jid = game.JobId ~= "" and game.JobId or "Studio/Local"
		sessionLbl.Text = string.format(
			"FPS: %d | Ping: %d ms | Players: %d/%d | Session: %02d:%02d\nPlaceId: %d | JobId: %s",
			lastFps, pingMs, #Players:GetPlayers(), math.max(Players.MaxPlayers, 1), mins, secs, game.PlaceId, jid
		)
		task.wait(1)
	end
end)

-- =========================================================
-- TAB 4: TOOLS & CONSOLE (Chat Sender + Activity Log + Intro)
-- =========================================================
local toolsPage = createPage("Tools & Console", 4)

-- Quick Chat Sender Card
local chatCard = makeCard(toolsPage, 76, 1)
addPadding(chatCard, 7)

local chatMsgInp = makeInput(chatCard, "Chat message...", "", 224)
chatMsgInp.Position = UDim2.fromOffset(7, 7)

local chatDelayInp = makeInput(chatCard, "Sec", "2.5", 48)
chatDelayInp.Position = UDim2.fromOffset(237, 7)

local sendChatBtn = makeButton(chatCard, "Send", THEME.Accent, function() end)
sendChatBtn.Size = UDim2.fromOffset(64, 28)
sendChatBtn.Position = UDim2.fromOffset(291, 7)

local autoChatLoop = false
local loopChatBtn = makeButton(chatCard, "Loop Chat: OFF", THEME.BgCardAlt, function() end)
loopChatBtn.Size = UDim2.fromOffset(124, 26)
loopChatBtn.Position = UDim2.fromOffset(7, 42)
loopChatBtn.MouseButton1Click:Connect(function()
	autoChatLoop = not autoChatLoop
	loopChatBtn.Text = autoChatLoop and "Loop Chat: ON" or "Loop Chat: OFF"
	loopChatBtn.BackgroundColor3 = autoChatLoop and THEME.Success or THEME.BgCardAlt
end)

local function sendChatMessage(rawText)
	local clean = trimStr(rawText)
	if clean == "" then return false end
	local okSent = false
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService and TextChatService.TextChannels then
			local general = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
			if general and general.SendAsync then
				general:SendAsync(clean)
				okSent = true
			end
		end
	end)
	if not okSent then
		pcall(function()
			local events = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
			if events and events:FindFirstChild("SayMessageRequest") then
				events.SayMessageRequest:FireServer(clean, "All")
				okSent = true
			end
		end)
	end
	return okSent
end

bindTap(sendChatBtn, function()
	if sendChatMessage(chatMsgInp.Text) then
		logActivity("Sent chat: " .. trimStr(chatMsgInp.Text))
	else
		logActivity("Chat send skipped (empty or unavailable).")
	end
end)

task.spawn(function()
	while screenGui.Parent do
		if autoChatLoop then
			sendChatMessage(chatMsgInp.Text)
		end
		local waitSec = math.clamp(tonumber(trimStr(chatDelayInp.Text)) or 2.5, 0.8, 30)
		task.wait(waitSec)
	end
end)

-- Intro & Window Helpers Card
local introCtrlCard = makeCard(toolsPage, 44, 2)
addPadding(introCtrlCard, 7)

local replayIntroBtn = makeButton(introCtrlCard, "Replay Intro", THEME.AccentSoft, function()
	playIntro(false)
end)
replayIntroBtn.Size = UDim2.fromOffset(108, 28)
replayIntroBtn.Position = UDim2.fromOffset(7, 8)

local skipToggleBtn = makeButton(introCtrlCard, "Skip Intro: OFF", THEME.BgCardAlt, function() end)
skipToggleBtn.Size = UDim2.fromOffset(118, 28)
skipToggleBtn.Position = UDim2.fromOffset(121, 8)
skipToggleBtn.MouseButton1Click:Connect(function()
	skipIntroOnStart = not skipIntroOnStart
	skipToggleBtn.Text = skipIntroOnStart and "Skip Intro: ON" or "Skip Intro: OFF"
	skipToggleBtn.BackgroundColor3 = skipIntroOnStart and THEME.AccentSoft or THEME.BgCardAlt
end)

local resetWinBtn = makeButton(introCtrlCard, "Reset Pos", THEME.BgCardAlt, function()
	mainFrame.Position = DEFAULT_POS
	logActivity("Reset hub window position.")
end)
resetWinBtn.Size = UDim2.fromOffset(96, 28)
resetWinBtn.Position = UDim2.fromOffset(245, 8)

-- Activity Log Card with Clear Log button
local logCard = makeCard(toolsPage, 128, 3)
addPadding(logCard, 6)
makeLabel(logCard, "Activity Log", 11, true, THEME.TextMain, 1)

local clearLogBtn = makeButton(logCard, "Clear Log", THEME.BgCardAlt, function()
	table.clear(logLines)
	if logLabelRef then
		logLabelRef.Text = ""
	end
end)
clearLogBtn.Size = UDim2.fromOffset(78, 20)
clearLogBtn.Position = UDim2.new(1, -84, 0, 4)

local logScroll = Instance.new("ScrollingFrame")
logScroll.Size = UDim2.new(1, 0, 1, -28)
logScroll.Position = UDim2.fromOffset(0, 28)
logScroll.BackgroundColor3 = THEME.BgInput
logScroll.BorderSizePixel = 0
logScroll.ScrollBarThickness = 3
logScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
logScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
logScroll.Parent = logCard
addCorner(logScroll, 6)
logScrollRef = logScroll

local logTxt = Instance.new("TextLabel")
logTxt.Size = UDim2.new(1, -10, 0, 20)
logTxt.Position = UDim2.fromOffset(5, 4)
logTxt.BackgroundTransparency = 1
logTxt.Text = ""
logTxt.TextColor3 = THEME.TextSub
logTxt.TextXAlignment = Enum.TextXAlignment.Left
logTxt.TextYAlignment = Enum.TextYAlignment.Top
logTxt.TextWrapped = true
logTxt.AutomaticSize = Enum.AutomaticSize.Y
logTxt.Font = Enum.Font.Code
logTxt.TextSize = 9.5
logTxt.Parent = logScroll
logLabelRef = logTxt

-- Select initial tab ("Search Hub")
do
	pages["Search Hub"].Visible = true
	tabButtons["Search Hub"].BackgroundColor3 = THEME.AccentSoft
	tabButtons["Search Hub"].TextColor3 = THEME.TextMain
end

logActivity("Initialized f3liks hub v3.7.")
playIntro(true)
