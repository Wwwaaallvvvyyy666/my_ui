local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local CoreGui = game:GetService("CoreGui")
local viewport = workspace.CurrentCamera.ViewportSize

if not isfolder("Triplesixxx") then
	makefolder("Triplesixxx")
end

local gameFolder = nil
local AutoloadFile = nil

ConfigData = {}
Elements = {}
CURRENT_VERSION = nil

function GetConfigList()
	local configs = {}
	if isfolder and listfiles and gameFolder then
		local files = listfiles(gameFolder)
		for _, filepath in pairs(files) do
			local filename = filepath:match("([^/\\]+)%.json$")
			if filename then
				table.insert(configs, filename)
			end
		end
	end
	return configs
end

function GetAutoload()
	if isfile and AutoloadFile and isfile(AutoloadFile) then
		local success, content = pcall(function()
			return readfile(AutoloadFile)
		end)
		if success and content and content ~= "" then
			return content:match("^%s*(.-)%s*$")
		end
	end
	return nil
end

function SetAutoload(configName)
	if writefile and AutoloadFile then
		writefile(AutoloadFile, configName)
		print("[Triplesixxx] Autoload config set to: " .. configName)
	end
end

function ClearAutoload()
	if delfile and AutoloadFile and isfile(AutoloadFile) then
		delfile(AutoloadFile)
		print("[Triplesixxx] Autoload config cleared")
	end
end

function SaveConfigAs(configName)
	if not configName or configName == "" then
		warn("[Triplesixxx] Config name cannot be empty")
		return false
	end

	if writefile and gameFolder then
		local filepath = gameFolder .. "/" .. configName .. ".json"
		ConfigData._version = CURRENT_VERSION
		writefile(filepath, HttpService:JSONEncode(ConfigData))
		CurrentConfigName = configName
		print("[Triplesixxx] Config saved as: " .. configName)
		return true
	end
	return false
end

function LoadConfig(configName)
	if not configName or configName == "" then
		warn("Config name cannot be empty")
		return false
	end

	local filepath = gameFolder .. "/" .. configName .. ".json"

	if not CURRENT_VERSION then
		return false
	end
	if isfile and isfile(filepath) then
		local success, result = pcall(function()
			return HttpService:JSONDecode(readfile(filepath))
		end)
		if success and type(result) == "table" then
			if result._version == CURRENT_VERSION then
				ConfigData = result
				CurrentConfigName = configName
				LoadConfigElements()
				print("[Triplesixxx] Config loaded: " .. configName)
				return true
			else
				warn("[Triplesixxx] Config version mismatch")
				return false
			end
		else
			warn("[Triplesixxx] Failed to decode config")
			return false
		end
	else
		warn("[Triplesixxx] Config file not found: " .. configName)
		return false
	end
end

function DeleteConfig(configName)
	if not configName or configName == "" then
		warn("[Triplesixxx] Config name cannot be empty")
		return false
	end

	local filepath = gameFolder .. "/" .. configName .. ".json"
	if delfile and isfile(filepath) then
		delfile(filepath)
		print("[Triplesixxx] Config deleted: " .. configName)

		if GetAutoload() == configName then
			ClearAutoload()
		end

		return true
	else
		warn("[Triplesixxx] Config file not found: " .. configName)
		return false
	end
end

function LoadConfigElements()
	for key, element in pairs(Elements) do
		if ConfigData[key] ~= nil and element.Set then
			element:Set(ConfigData[key], true)
		end
	end
end

function ResetElements()
	ConfigData = { _version = CURRENT_VERSION }

	for key, element in pairs(Elements) do
		if element.Set then
			pcall(function()
				if key:match("^Toggle_") then
					element:Set(false)
				elseif key:match("^Slider_") then
					element:Set(20)
				elseif key:match("^Input_") then
					element:Set("")
				elseif key:match("^Dropdown_") then
					if type(element.Value) == "table" then
						element:Set({})
					else
						element:Set(nil)
					end
				end
			end)
		end
	end

	print("[Triplesixxx] Elements reset to defaults")
end

function LoadExternalConfigFromJSON(jsonString)
	if not jsonString or jsonString == "" then
		warn("[Triplesixxx] External config JSON kosong")
		return false
	end

	local ok, data = pcall(function()
		return HttpService:JSONDecode(jsonString)
	end)

	if not ok or type(data) ~= "table" then
		warn("[Triplesixxx] External config JSON invalid")
		return false
	end

	if data._version and CURRENT_VERSION and data._version ~= CURRENT_VERSION then
		warn("[Triplesixxx] External config version mismatch")
		return false
	end

	ConfigData = data

	for key, element in pairs(Elements) do
		if data[key] ~= nil and element.Set then
			pcall(function()
				element:Set(data[key], true)
			end)
		end
	end

	print("[Triplesixxx] External config loaded from JSON input")
	return true
end

local Icons = {
    player    = "rbxassetid://12120698352",
    web       = "rbxassetid://137601480983962",
    bag       = "rbxassetid://8601111810",
    shop      = "rbxassetid://4985385964",
    cart      = "rbxassetid://128874923961846",
    plug      = "rbxassetid://137601480983962",
    settings  = "rbxassetid://70386228443175",
    loop      = "rbxassetid://122032243989747",
    gps       = "rbxassetid://17824309485",
    compas    = "rbxassetid://125300760963399",
    gamepad   = "rbxassetid://84173963561612",
    boss      = "rbxassetid://13132186360",
    scroll    = "rbxassetid://114127804740858",
    menu      = "rbxassetid://6340513838",
    crosshair = "rbxassetid://12614416478",
    user      = "rbxassetid://108483430622128",
    stat      = "rbxassetid://12094445329",
    eyes      = "rbxassetid://14321059114",
    sword     = "rbxassetid://82472368671405",
    discord   = "rbxassetid://94434236999817",
    star      = "rbxassetid://107005941750079",
    skeleton  = "rbxassetid://17313330026",
    payment   = "rbxassetid://18747025078",
    scan      = "rbxassetid://109869955247116",
    alert     = "rbxassetid://73186275216515",
    question  = "rbxassetid://17510196486",
    idea      = "rbxassetid://16833255748",
    strom     = "rbxassetid://13321880293",
    water     = "rbxassetid://100076212630732",
    dcs       = "rbxassetid://15310731934",
    start     = "rbxassetid://108886429866687",
    next      = "rbxassetid://12662718374",
    rod       = "rbxassetid://103247953194129",
    fish      = "rbxassetid://97167558235554",
}

local function isMobileDevice()
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and not UserInputService.MouseEnabled
end

local isMobile = isMobileDevice()

local function PressEffect(button)
	if not button then
		return
	end
	local pressInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local releaseInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(button, pressInfo, { BackgroundTransparency = 0.75 }):Play()
	task.delay(0.1, function()
		if button and button.Parent then
			TweenService:Create(button, releaseInfo, { BackgroundTransparency = 0.935 }):Play()
		end
	end)
end

local function safeSize(pxWidth, pxHeight)
	local scaleX = pxWidth / viewport.X
	local scaleY = pxHeight / viewport.Y

	if isMobile then
		if scaleX > 0.5 then
			scaleX = 0.5
		end
		if scaleY > 0.3 then
			scaleY = 0.3
		end
	end

	return UDim2.new(scaleX, 0, scaleY, 0)
end

local function MakeDraggable(topbarobject, object)
	local function CustomPos(topbarobject, object)
		local Dragging, DragInput, DragStart, StartPosition

		local function UpdatePos(input)
			local Delta = input.Position - DragStart
			local pos = UDim2.new(
				StartPosition.X.Scale,
				StartPosition.X.Offset + Delta.X,
				StartPosition.Y.Scale,
				StartPosition.Y.Offset + Delta.Y
			)
			local Tween = TweenService:Create(object, TweenInfo.new(0.2), { Position = pos })
			Tween:Play()
		end

		topbarobject.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				Dragging = true
				DragStart = input.Position
				StartPosition = object.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						Dragging = false
					end
				end)
			end
		end)

		topbarobject.InputChanged:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			then
				DragInput = input
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if input == DragInput and Dragging then
				UpdatePos(input)
			end
		end)
	end

	local function CustomSize(object)
		local Dragging, DragInput, DragStart, StartSize

		local minSizeX, minSizeY
		local defSizeX, defSizeY

		if isMobile then
			minSizeX, minSizeY = 100, 100
			defSizeX, defSizeY = 470, 270
		else
			minSizeX, minSizeY = 100, 100
			defSizeX, defSizeY = 640, 400
		end

		object.Size = UDim2.new(0, defSizeX, 0, defSizeY)

		local changesizeobject = Instance.new("Frame")
		changesizeobject.AnchorPoint = Vector2.new(1, 1)
		changesizeobject.BackgroundTransparency = 1
		changesizeobject.Size = UDim2.new(0, 40, 0, 40)
		changesizeobject.Position = UDim2.new(1, 20, 1, 20)
		changesizeobject.Name = "changesizeobject"
		changesizeobject.Parent = object

		local function UpdateSize(input)
			local Delta = input.Position - DragStart
			local newWidth = StartSize.X.Offset + Delta.X
			local newHeight = StartSize.Y.Offset + Delta.Y

			newWidth = math.max(newWidth, minSizeX)
			newHeight = math.max(newHeight, minSizeY)

			local Tween =
				TweenService:Create(object, TweenInfo.new(0.2), { Size = UDim2.new(0, newWidth, 0, newHeight) })
			Tween:Play()
		end

		changesizeobject.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				Dragging = true
				DragStart = input.Position
				StartSize = object.Size
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						Dragging = false
					end
				end)
			end
		end)

		changesizeobject.InputChanged:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			then
				DragInput = input
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if input == DragInput and Dragging then
				UpdateSize(input)
			end
		end)
	end

	CustomSize(object)
	CustomPos(topbarobject, object)
end

local Triplesixxx = {}

function Triplesixxx:MakeNotify(NotifyConfig)
	NotifyConfig = NotifyConfig or {}
	NotifyConfig.Title = NotifyConfig.Title or "TriplesixxxX"
	NotifyConfig.Description = NotifyConfig.Description or "Notification"
	NotifyConfig.Content = NotifyConfig.Content or "Content"
	NotifyConfig.Color = NotifyConfig.Color or Color3.fromRGB(255, 0, 255)
	NotifyConfig.Time = NotifyConfig.Time or 0.5
	NotifyConfig.Delay = NotifyConfig.Delay or 5

	local NotifyFunction = {}

	task.spawn(function()
		if not CoreGui:FindFirstChild("NotifyGui") then
			local NotifyGui = Instance.new("ScreenGui")
			NotifyGui.Name = "NotifyGui"
			NotifyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			NotifyGui.Parent = CoreGui
		end

		if not CoreGui.NotifyGui:FindFirstChild("NotifyLayout") then
			local NotifyLayout = Instance.new("Frame")
			NotifyLayout.Name = "NotifyLayout"
			NotifyLayout.AnchorPoint = Vector2.new(1, 1)
			NotifyLayout.Position = UDim2.new(1, -30, 1, -30)
			NotifyLayout.Size = UDim2.new(0, 320, 1, 0)
			NotifyLayout.BackgroundTransparency = 1
			NotifyLayout.BorderSizePixel = 0
			NotifyLayout.Parent = CoreGui.NotifyGui

			CoreGui.NotifyGui.NotifyLayout.ChildRemoved:Connect(function()
				local count = 0
				for _, v in ipairs(CoreGui.NotifyGui.NotifyLayout:GetChildren()) do
					TweenService:Create(
						v,
						TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
						{ Position = UDim2.new(0, 0, 1, -((v.Size.Y.Offset + 12) * count)) }
					):Play()
					count += 1
				end
			end)
		end

		local NotifyPosHeigh = 0
		for _, v in ipairs(CoreGui.NotifyGui.NotifyLayout:GetChildren()) do
			NotifyPosHeigh = -v.Position.Y.Offset + v.Size.Y.Offset + 12
		end

		local NotifyFrame = Instance.new("Frame")
		NotifyFrame.Name = "NotifyFrame"
		NotifyFrame.BackgroundTransparency = 1
		NotifyFrame.BorderSizePixel = 0
		NotifyFrame.Size = UDim2.new(1, 0, 0, 150)
		NotifyFrame.AnchorPoint = Vector2.new(0, 1)
		NotifyFrame.Position = UDim2.new(0, 0, 1, -NotifyPosHeigh)
		NotifyFrame.Parent = CoreGui.NotifyGui.NotifyLayout

		local NotifyFrameReal = Instance.new("Frame")
		NotifyFrameReal.Name = "NotifyFrameReal"
		NotifyFrameReal.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		NotifyFrameReal.BorderSizePixel = 0
		NotifyFrameReal.Position = UDim2.new(0, 400, 0, 0)
		NotifyFrameReal.Size = UDim2.new(1, 0, 1, 0)
		NotifyFrameReal.Parent = NotifyFrame

		local UICorner = Instance.new("UICorner")
		UICorner.CornerRadius = UDim.new(0, 8)
		UICorner.Parent = NotifyFrameReal

		local Top = Instance.new("Frame")
		Top.Name = "Top"
		Top.Size = UDim2.new(1, 0, 0, 36)
		Top.BackgroundTransparency = 1
		Top.BorderSizePixel = 0
		Top.Parent = NotifyFrameReal

		local hasIcon = NotifyConfig.Icon ~= nil

		local Icon = Instance.new("ImageLabel")
		Icon.BackgroundTransparency = 1
		Icon.Size = UDim2.new(0, 22, 0, 22)
		Icon.Position = UDim2.new(0, 12, 0.5, 0)
		Icon.AnchorPoint = Vector2.new(0, 0.5)
		Icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
		Icon.Image = ""
		Icon.Visible = false
		Icon.Parent = Top

		if hasIcon then
			Icon.Visible = true
			if Icons and Icons[NotifyConfig.Icon] then
				Icon.Image = Icons[NotifyConfig.Icon]
			else
				Icon.Image = NotifyConfig.Icon
			end
		end

		local Title = Instance.new("TextLabel")
		Title.Font = Enum.Font.GothamBold
		Title.Text = NotifyConfig.Title
		Title.TextSize = 14
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.BackgroundTransparency = 1
		Title.TextColor3 = NotifyConfig.Color
		Title.Size = UDim2.new(1, hasIcon and -46 or 0, 1, 0)
		Title.Position = UDim2.new(0, hasIcon and 42 or 10, 0, 0)
		Title.Parent = Top

		local Close = Instance.new("TextButton")
		Close.Text = "X"
		Close.Font = Enum.Font.GothamBold
		Close.TextColor3 = Color3.fromRGB(255, 255, 255)
		Close.Size = UDim2.new(0, 25, 0, 25)
		Close.AnchorPoint = Vector2.new(1, 0.5)
		Close.Position = UDim2.new(1, -5, 0.5, 0)
		Close.BackgroundTransparency = 1
		Close.BorderSizePixel = 0
		Close.Parent = Top

		local CloseIcon = Instance.new("ImageLabel")
		CloseIcon.Image = ""
		CloseIcon.Visible = false
		CloseIcon.BackgroundTransparency = 1
		CloseIcon.Size = UDim2.new(1, -8, 1, -8)
		CloseIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
		CloseIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		CloseIcon.Parent = Close

		local Content = Instance.new("TextLabel")
		Content.Font = Enum.Font.GothamBold
		Content.Text = NotifyConfig.Content
		Content.TextWrapped = true
		Content.TextXAlignment = Enum.TextXAlignment.Left
		Content.TextYAlignment = Enum.TextYAlignment.Top
		Content.TextSize = 13
		Content.BackgroundTransparency = 1
		Content.TextColor3 = Color3.fromRGB(220, 220, 220)
		Content.Position = UDim2.new(0, hasIcon and 42 or 10, 0, 27)
		Content.Size = UDim2.new(1, hasIcon and -52 or -20, 0, 13)
		Content.Parent = NotifyFrameReal

		task.wait()
		local lines = math.max(1, math.ceil(Content.TextBounds.X / math.max(1, Content.AbsoluteSize.X)))
		Content.Size = UDim2.new(1, hasIcon and -52 or -20, 0, 13 + (13 * (lines - 1)))

		if Content.AbsoluteSize.Y < 27 then
			NotifyFrame.Size = UDim2.new(1, 0, 0, 65)
		else
			NotifyFrame.Size = UDim2.new(1, 0, 0, Content.AbsoluteSize.Y + 40)
		end

		local closed = false
		function NotifyFunction:Close()
			if closed then
				return
			end
			closed = true
			TweenService:Create(
				NotifyFrameReal,
				TweenInfo.new(NotifyConfig.Time, Enum.EasingStyle.Back, Enum.EasingDirection.InOut),
				{ Position = UDim2.new(0, 400, 0, 0) }
			):Play()
			task.wait(NotifyConfig.Time / 1.2)
			NotifyFrame:Destroy()
		end

		Close.Activated:Connect(function()
			NotifyFunction:Close()
		end)

		TweenService:Create(
			NotifyFrameReal,
			TweenInfo.new(NotifyConfig.Time, Enum.EasingStyle.Back, Enum.EasingDirection.InOut),
			{ Position = UDim2.new(0, 0, 0, 0) }
		):Play()

		task.wait(NotifyConfig.Delay)
		NotifyFunction:Close()
	end)

	return NotifyFunction
end

function AddNotify(msg, delay, color, title, desc, icon)
	return Triplesixxx:MakeNotify({
		Title = title or "Triplesixxx",
		Description = desc or "Notification",
		Content = msg or "Content",
		Color = color or Color3.fromRGB(255, 30, 30),
		Delay = delay or 4,
		Icon = icon,
	})
end

Triplesixxx.AddNotify = AddNotify

function triplesixxx(msg, delay, color, title, desc, icon)
	return AddNotify(msg, delay, color, title, desc, icon)
end

function Triplesixxx:MakeOverlay(OverlayConfig)
	OverlayConfig = OverlayConfig or {}
	OverlayConfig.Content = OverlayConfig.Content or "Status"
	OverlayConfig.Position = UDim2.new(0, 20, 0, 20)

	local OverlayFunc = {}

	local OverlayGui = Instance.new("ScreenGui")
	OverlayGui.Name = "OverlayGui"
	OverlayGui.ResetOnSpawn = false
	OverlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	OverlayGui.Parent = CoreGui

	local OverlayFrame = Instance.new("Frame")
	OverlayFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	OverlayFrame.BackgroundTransparency = 0.4
	OverlayFrame.BorderSizePixel = 0
	OverlayFrame.Position = OverlayConfig.Position
	OverlayFrame.Size = UDim2.new(0, 150, 0, 30)
	OverlayFrame.AutomaticSize = Enum.AutomaticSize.Y
	OverlayFrame.Parent = OverlayGui

	local UICorner = Instance.new("UICorner")
	UICorner.CornerRadius = UDim.new(0, 6)
	UICorner.Parent = OverlayFrame

	local ContentLabel = Instance.new("TextLabel")
	ContentLabel.Font = Enum.Font.GothamBold
	ContentLabel.Text = OverlayConfig.Content
	ContentLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	ContentLabel.TextSize = 13
	ContentLabel.BackgroundTransparency = 1
	ContentLabel.TextWrapped = true
	ContentLabel.AutomaticSize = Enum.AutomaticSize.Y
	ContentLabel.Size = UDim2.new(1, -10, 0, 0)
	ContentLabel.Position = UDim2.new(0, 10, 0, 5)
	ContentLabel.TextXAlignment = Enum.TextXAlignment.Left
	ContentLabel.Parent = OverlayFrame

	local dragging, dragStart, startPos
	OverlayFrame.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			dragStart = input.Position
			startPos = OverlayFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			local delta = input.Position - dragStart
			OverlayFrame.Position =
				UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	function OverlayFunc:SetContent(text)
		ContentLabel.Text = text or ""
	end

	function OverlayFunc:SetVisible(bool)
		OverlayFrame.Visible = bool
	end

	function OverlayFunc:Destroy()
		OverlayGui:Destroy()
	end

	return OverlayFunc
end

function Triplesixxx:Window(GuiConfig)
	GuiConfig = GuiConfig or {}
	GuiConfig.Title = GuiConfig.Title or "Triplesixxx"
	GuiConfig.Footer = GuiConfig.Footer or "by Triplesixxx"
	GuiConfig.Color = GuiConfig.Color or Color3.fromRGB(255, 30, 30)
	GuiConfig["Tab Width"] = GuiConfig["Tab Width"] or 120
	GuiConfig.Version = GuiConfig.Version or 1

	local folderName = GuiConfig.Folder or GuiConfig.Title:gsub("[^%w_ ]", ""):gsub("%s+", "_")
	gameFolder = "Triplesixxx/" .. folderName
	AutoloadFile = gameFolder .. "/autoload.txt"

	if not isfolder(gameFolder) then
		makefolder(gameFolder)
	end

	CURRENT_VERSION = GuiConfig.Version

	local autoloadName = GetAutoload()
	if autoloadName then
		LoadConfig(autoloadName)
	else
		ConfigData = { _version = CURRENT_VERSION }
	end

	local GuiFunc = {}

	for _, existing in ipairs(CoreGui:GetChildren()) do
		if existing.Name == "Triplesixxxex" then
			existing:Destroy()
		end
	end

	local Triplesixxxex = Instance.new("ScreenGui")
	local DropShadowHolder = Instance.new("Frame")
	local DropShadow = Instance.new("ImageLabel")
	local Main = Instance.new("Frame")
	local UICorner = Instance.new("UICorner")
	local Top = Instance.new("Frame")
	local TextLabel = Instance.new("TextLabel")
	local UICorner1 = Instance.new("UICorner")
	local TextLabel1 = Instance.new("TextLabel")
	local Close = Instance.new("TextButton")
	local ImageLabel1 = Instance.new("ImageLabel")
	local Min = Instance.new("TextButton")
	local ImageLabel2 = Instance.new("ImageLabel")
	local LayersTab = Instance.new("Frame")
	local UICorner2 = Instance.new("UICorner")
	local DecideFrame = Instance.new("Frame")
	local DecideFrame2 = Instance.new("Frame")
	local DecideSaparator = Instance.new("Frame")
	local Layers = Instance.new("Frame")
	local UICorner6 = Instance.new("UICorner")
	local LayersReal = Instance.new("Frame")
	local LayersFolder = Instance.new("Folder")
	local LayersPageLayout = Instance.new("UIPageLayout")

	Triplesixxxex.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	Triplesixxxex.Name = "Triplesixxxex"
	Triplesixxxex.ResetOnSpawn = false
	Triplesixxxex.Parent = game:GetService("CoreGui")

	DropShadowHolder.BackgroundTransparency = 1
	DropShadowHolder.BorderSizePixel = 0
	DropShadowHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	DropShadowHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
	if isMobile then
		DropShadowHolder.Size = safeSize(470, 270)
	else
		DropShadowHolder.Size = safeSize(640, 400)
	end
	DropShadowHolder.ZIndex = 0
	DropShadowHolder.Name = "DropShadowHolder"
	DropShadowHolder.Parent = Triplesixxxex

	DropShadowHolder.Position = UDim2.new(
		0,
		(Triplesixxxex.AbsoluteSize.X // 2 - DropShadowHolder.Size.X.Offset // 2),
		0,
		(Triplesixxxex.AbsoluteSize.Y // 2 - DropShadowHolder.Size.Y.Offset // 2)
	)
	DropShadow.Image = "rbxassetid://6015897843"
	DropShadow.ImageColor3 = Color3.fromRGB(15, 15, 15)
	DropShadow.ImageTransparency = 1
	DropShadow.ScaleType = Enum.ScaleType.Slice
	DropShadow.SliceCenter = Rect.new(49, 49, 450, 450)
	DropShadow.AnchorPoint = Vector2.new(0.5, 0.5)
	DropShadow.BackgroundTransparency = 1
	DropShadow.BorderSizePixel = 0
	DropShadow.Position = UDim2.new(0.5, 0, 0.5, 0)
	DropShadow.Size = UDim2.new(1, 47, 1, 47)
	DropShadow.ZIndex = 0
	DropShadow.Name = "DropShadow"
	DropShadow.Parent = DropShadowHolder

	if GuiConfig.Theme then
		Main:Destroy()
		Main = Instance.new("ImageLabel")
		Main.Image = ""
		Main.ScaleType = Enum.ScaleType.Crop
		Main.BackgroundTransparency = 0
		Main.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	end

	Main.AnchorPoint = Vector2.new(0.5, 0.5)
	Main.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Main.BorderSizePixel = 0
	Main.Position = UDim2.new(0.5, 0, 0.5, 0)
	Main.Size = UDim2.new(1, -47, 1, -47)
	Main.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	Main.BackgroundTransparency = 0
	Main.Name = "Main"
	Main.Parent = DropShadow

	UICorner.Parent = Main

	Top.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	Top.BackgroundTransparency = 0.9990000128746033
	Top.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Top.BorderSizePixel = 0
	Top.Size = UDim2.new(1, 0, 0, 52)
	Top.Name = "Top"
	Top.Parent = Main

	TextLabel.Font = Enum.Font.GothamBold
	TextLabel.Text = GuiConfig.Title
	TextLabel.TextColor3 = GuiConfig.Color
	TextLabel.TextSize = 14
	TextLabel.TextXAlignment = Enum.TextXAlignment.Left
	TextLabel.BackgroundTransparency = 1
	TextLabel.BorderSizePixel = 0
	TextLabel.Size = UDim2.new(1, -120, 0, 18)
	TextLabel.Position = UDim2.new(0, 10, 0, 3)
	TextLabel.Parent = Top

	if GuiConfig.TitleWalking then
		local fullTitle = GuiConfig.Title
		TextLabel.Text = ""
		task.spawn(function()
			while true do
				for i = 1, #fullTitle do
					TextLabel.Text = string.sub(fullTitle, 1, i)
					task.wait(0.07)
				end
				task.wait(1.5)
				for i = #fullTitle, 0, -1 do
					TextLabel.Text = string.sub(fullTitle, 1, i)
					task.wait(0.04)
				end
				task.wait(0.5)
			end
		end)
	end

	UICorner1.Parent = Top

	TextLabel1.Font = Enum.Font.Gotham
	TextLabel1.Text = GuiConfig.Footer
	TextLabel1.TextColor3 = Color3.fromRGB(180, 80, 80)
	TextLabel1.TextSize = 10
	TextLabel1.TextXAlignment = Enum.TextXAlignment.Left
	TextLabel1.TextYAlignment = Enum.TextYAlignment.Top
	TextLabel1.BackgroundTransparency = 1
	TextLabel1.BorderSizePixel = 0
	TextLabel1.Size = UDim2.new(1, -120, 0, 14)
	TextLabel1.Position = UDim2.new(0, 10, 0, 21)
	TextLabel1.Parent = Top

	Close.Font = Enum.Font.GothamBold
	Close.Text = "X"
	Close.TextYAlignment = Enum.TextYAlignment.Center
	Close.TextColor3 = Color3.fromRGB(255, 80, 80)
	Close.TextSize = 12
	Close.AnchorPoint = Vector2.new(1, 0.5)
	Close.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Close.BackgroundTransparency = 0.97
	Close.BorderSizePixel = 0
	Close.Position = UDim2.new(1, -8, 0.5, 0)
	Close.Size = UDim2.new(0, 32, 0, 32)
	Close.Name = "Close"
	Close.Parent = Top

	ImageLabel1.Visible = false
	ImageLabel1.Parent = Close

	Min.Font = Enum.Font.GothamBold
	Min.Text = "-"
	Min.TextYAlignment = Enum.TextYAlignment.Center
	Min.TextColor3 = Color3.fromRGB(200, 200, 200)
	Min.TextSize = 12
	Min.AnchorPoint = Vector2.new(1, 0.5)
	Min.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Min.BackgroundTransparency = 0.97
	Min.BorderSizePixel = 0
	Min.Position = UDim2.new(1, -44, 0.5, 0)
	Min.Size = UDim2.new(0, 32, 0, 32)
	Min.Name = "Min"
	Min.Parent = Top

	ImageLabel2.Visible = false
	ImageLabel2.Parent = Min
	ImageLabel2.ImageTransparency = 0.2
	ImageLabel2.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ImageLabel2.BorderSizePixel = 0
	ImageLabel2.Position = UDim2.new(0.5, 0, 0.5, 0)
	ImageLabel2.Size = UDim2.new(1, -9, 1, -9)
	ImageLabel2.Parent = Min

	LayersTab.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	LayersTab.BackgroundTransparency = 0.9990000128746033
	LayersTab.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LayersTab.BorderSizePixel = 0
	LayersTab.Position = UDim2.new(0, 9, 0, 50)
	LayersTab.Size = UDim2.new(0, GuiConfig["Tab Width"], 1, -93)
	LayersTab.Name = "LayersTab"
	LayersTab.Parent = Main

	UICorner2.CornerRadius = UDim.new(0, 2)
	UICorner2.Parent = LayersTab

	DecideFrame.AnchorPoint = Vector2.new(0.5, 0)
	DecideFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	DecideFrame.BackgroundTransparency = 0.85
	DecideFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	DecideFrame.BorderSizePixel = 0
	DecideFrame.Position = UDim2.new(0.5, 0, 0, 38)
	DecideFrame.Size = UDim2.new(1, 0, 0, 1)
	DecideFrame.Name = "DecideFrame"
	DecideFrame.Parent = Main

	DecideSaparator.AnchorPoint = Vector2.new(1, 0)
	DecideSaparator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	DecideSaparator.BackgroundTransparency = 0.85
	DecideSaparator.BorderColor3 = Color3.fromRGB(0, 0, 0)
	DecideSaparator.BorderSizePixel = 0
	DecideSaparator.Position = UDim2.new(1, -3, 0, -11)
	DecideSaparator.Size = UDim2.new(0, 1, 1, 17)
	DecideSaparator.Rotation = 0
	DecideSaparator.Name = "DecideSaparator"
	DecideSaparator.Parent = LayersTab

	Layers.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Layers.BackgroundTransparency = 0.9990000128746033
	Layers.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Layers.BorderSizePixel = 0
	Layers.Position = UDim2.new(0, GuiConfig["Tab Width"] + 13, 0, 40)
	Layers.Size = UDim2.new(1, -(GuiConfig["Tab Width"] + 20), 1, -83)
	Layers.Name = "Layers"
	Layers.Parent = Main

	UICorner6.CornerRadius = UDim.new(0, 2)
	UICorner6.Parent = Layers

	LayersReal.AnchorPoint = Vector2.new(0, 1)
	LayersReal.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	LayersReal.BackgroundTransparency = 0.9990000128746033
	LayersReal.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LayersReal.BorderSizePixel = 0
	LayersReal.ClipsDescendants = true
	LayersReal.Position = UDim2.new(0, 0, 1, 0)
	LayersReal.Size = UDim2.new(1, 0, 1, 0)
	LayersReal.Name = "LayersReal"
	LayersReal.Parent = Layers

	LayersFolder.Name = "LayersFolder"
	LayersFolder.Parent = LayersReal

	LayersPageLayout.SortOrder = Enum.SortOrder.LayoutOrder
	LayersPageLayout.Name = "LayersPageLayout"
	LayersPageLayout.Parent = LayersFolder
	LayersPageLayout.TweenTime = 0.5
	LayersPageLayout.EasingDirection = Enum.EasingDirection.InOut
	LayersPageLayout.EasingStyle = Enum.EasingStyle.Quad

	local ScrollTab = Instance.new("ScrollingFrame")
	local UIListLayout = Instance.new("UIListLayout")

	ScrollTab.CanvasSize = UDim2.new(0, 0, 0, 0)
	ScrollTab.ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0)
	ScrollTab.ScrollBarThickness = 0
	ScrollTab.Active = true
	ScrollTab.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ScrollTab.BackgroundTransparency = 0.9990000128746033
	ScrollTab.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ScrollTab.BorderSizePixel = 0
	ScrollTab.Size = UDim2.new(1, 0, 0.89, 30)
	ScrollTab.Name = "ScrollTab"
	ScrollTab.Parent = LayersTab

	UIListLayout.Padding = UDim.new(0, 3)
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Parent = ScrollTab

	local function UpdateSize1()
		ScrollTab.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y)
	end

	UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateSize1)
	ScrollTab.ChildAdded:Connect(UpdateSize1)
	ScrollTab.ChildRemoved:Connect(UpdateSize1)
	UpdateSize1()




	function GuiFunc:DestroyGui()
		if CoreGui:FindFirstChild("Triplesixxxex") then
			Triplesixxxex:Destroy()
		end
	end

	Min.Activated:Connect(function()
		DropShadowHolder.Visible = false
	end)

	Close.Activated:Connect(function()
		local Overlay = Instance.new("Frame")
		Overlay.Size = UDim2.new(1, 0, 1, 0)
		Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		Overlay.BackgroundTransparency = 0.3
		Overlay.ZIndex = 50
		Overlay.Parent = DropShadowHolder

		local Dialog = Instance.new("Frame")
		Dialog.Size = UDim2.new(0, 300, 0, 150)
		Dialog.Position = UDim2.new(0.5, -150, 0.5, -75)
		Dialog.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		Dialog.BorderSizePixel = 0
		Dialog.ZIndex = 51
		Dialog.Parent = Overlay
		local UICorner = Instance.new("UICorner", Dialog)
		UICorner.CornerRadius = UDim.new(0, 8)

		local DialogGlow = Instance.new("Frame")
		DialogGlow.Size = UDim2.new(0, 310, 0, 160)
		DialogGlow.Position = UDim2.new(0.5, -155, 0.5, -80)
		DialogGlow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		DialogGlow.BackgroundTransparency = 0.75
		DialogGlow.BorderSizePixel = 0
		DialogGlow.ZIndex = 50
		DialogGlow.Parent = Overlay

		local GlowCorner = Instance.new("UICorner", DialogGlow)
		GlowCorner.CornerRadius = UDim.new(0, 10)

		local Gradient = Instance.new("UIGradient")
		Gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.0, Color3.fromRGB(230, 20, 20)),
			ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 10, 10)),
			ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1.0, Color3.fromRGB(230, 20, 20)),
		})
		Gradient.Rotation = 90
		Gradient.Parent = DialogGlow

		local Title = Instance.new("TextLabel")
		Title.Size = UDim2.new(1, 0, 0, 40)
		Title.Position = UDim2.new(0, 0, 0, 4)
		Title.BackgroundTransparency = 1
		Title.Font = Enum.Font.GothamBold
		Title.Text = "Triplesixxx Window"
		Title.TextSize = 22
		Title.TextColor3 = Color3.fromRGB(255, 255, 255)
		Title.ZIndex = 52
		Title.Parent = Dialog

		local Message = Instance.new("TextLabel")
		Message.Size = UDim2.new(1, -20, 0, 60)
		Message.Position = UDim2.new(0, 10, 0, 30)
		Message.BackgroundTransparency = 1
		Message.Font = Enum.Font.Gotham
		Message.Text = "Do you want to close this window?\nYou will not be able to open it again"
		Message.TextSize = 14
		Message.TextColor3 = Color3.fromRGB(200, 200, 200)
		Message.TextWrapped = true
		Message.ZIndex = 52
		Message.Parent = Dialog

		local Yes = Instance.new("TextButton")
		Yes.Size = UDim2.new(0.45, -10, 0, 35)
		Yes.Position = UDim2.new(0.05, 0, 1, -55)
		Yes.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Yes.BackgroundTransparency = 0.935
		Yes.Text = "Yes"
		Yes.Font = Enum.Font.GothamBold
		Yes.TextSize = 15
		Yes.TextColor3 = Color3.fromRGB(255, 255, 255)
		Yes.TextTransparency = 0.3
		Yes.ZIndex = 52
		Yes.Name = "Yes"
		Yes.Parent = Dialog
		Instance.new("UICorner", Yes).CornerRadius = UDim.new(0, 6)

		local Cancel = Instance.new("TextButton")
		Cancel.Size = UDim2.new(0.45, -10, 0, 35)
		Cancel.Position = UDim2.new(0.5, 10, 1, -55)
		Cancel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Cancel.BackgroundTransparency = 0.935
		Cancel.Text = "Cancel"
		Cancel.Font = Enum.Font.GothamBold
		Cancel.TextSize = 15
		Cancel.TextColor3 = Color3.fromRGB(255, 255, 255)
		Cancel.TextTransparency = 0.3
		Cancel.ZIndex = 52
		Cancel.Name = "Cancel"
		Cancel.Parent = Dialog
		Instance.new("UICorner", Cancel).CornerRadius = UDim.new(0, 6)

		Yes.MouseButton1Click:Connect(function()
			if Triplesixxxex then
				Triplesixxxex:Destroy()
			end
			if game.CoreGui:FindFirstChild("ToggleUIButton") then
				game.CoreGui.ToggleUIButton:Destroy()
			end
		end)

		Cancel.MouseButton1Click:Connect(function()
			Overlay:Destroy()
		end)
	end)

	local ToggleKey = GuiConfig.ToggleKey or Enum.KeyCode.G
	UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then
			return
		end
		if input.KeyCode == ToggleKey then
			if DropShadowHolder then
				DropShadowHolder.Visible = not DropShadowHolder.Visible
			end
		end
	end)

	function GuiFunc:ToggleUI()
		for _, existing in ipairs(CoreGui:GetChildren()) do
			if existing.Name == "ToggleUIButton" then
				existing:Destroy()
			end
		end

		local ScreenGui = Instance.new("ScreenGui")
		ScreenGui.Parent = game:GetService("CoreGui")
		ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		ScreenGui.Name = "ToggleUIButton"

		local MainButton = Instance.new("ImageLabel")
		MainButton.Parent = ScreenGui
		MainButton.Size = UDim2.new(0, 40, 0, 40)
		MainButton.Position = UDim2.new(0, 20, 0, 100)
		MainButton.BackgroundTransparency = 1
		MainButton.Image = "rbxassetid://" .. tostring(GuiConfig.Image or "119356895650599") -- button open close ui buble on left 
		MainButton.ScaleType = Enum.ScaleType.Fit

		local UICorner = Instance.new("UICorner")
		UICorner.CornerRadius = UDim.new(0, 6)
		UICorner.Parent = MainButton

		local Button = Instance.new("TextButton")
		Button.Parent = MainButton
		Button.Size = UDim2.new(1, 0, 1, 0)
		Button.BackgroundTransparency = 1
		Button.Text = ""

		Button.MouseButton1Click:Connect(function()
			if DropShadowHolder then
				DropShadowHolder.Visible = not DropShadowHolder.Visible
			end
		end)

		local dragging = false
		local dragStart, startPos

		local function update(input)
			local delta = input.Position - dragStart
			MainButton.Position =
				UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end

		Button.InputBegan:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = true
				dragStart = input.Position
				startPos = MainButton.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)

		game:GetService("UserInputService").InputChanged:Connect(function(input)
			if
				dragging
				and (
					input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch
				)
			then
				update(input)
			end
		end)
	end

	GuiFunc:ToggleUI()

	DropShadowHolder.Size = UDim2.new(0, math.max(300, 115 + TextLabel.TextBounds.X + 80), 0, 350)
	MakeDraggable(Top, DropShadowHolder)

	local MoreBlur = Instance.new("Frame")
	local DropShadowHolder1 = Instance.new("Frame")
	local DropShadow1 = Instance.new("ImageLabel")
	local UICorner28 = Instance.new("UICorner")
	local ConnectButton = Instance.new("TextButton")

	MoreBlur.AnchorPoint = Vector2.new(1, 1)
	MoreBlur.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	MoreBlur.BackgroundTransparency = 0.999
	MoreBlur.BorderColor3 = Color3.fromRGB(0, 0, 0)
	MoreBlur.BorderSizePixel = 0
	MoreBlur.ClipsDescendants = true
	MoreBlur.Position = UDim2.new(1, 8, 1, 8)
	MoreBlur.Size = UDim2.new(1, 154, 1, 54)
	MoreBlur.Visible = false
	MoreBlur.Name = "MoreBlur"
	MoreBlur.Parent = Layers

	DropShadowHolder1.BackgroundTransparency = 1
	DropShadowHolder1.BorderSizePixel = 0
	DropShadowHolder1.Size = UDim2.new(1, 0, 1, 0)
	DropShadowHolder1.ZIndex = 0
	DropShadowHolder1.Name = "DropShadowHolder"
	DropShadowHolder1.Parent = MoreBlur

	DropShadow1.Image = "rbxassetid://6015897843"
	DropShadow1.ImageColor3 = Color3.fromRGB(0, 0, 0)
	DropShadow1.ImageTransparency = 1
	DropShadow1.ScaleType = Enum.ScaleType.Slice
	DropShadow1.SliceCenter = Rect.new(49, 49, 450, 450)
	DropShadow1.AnchorPoint = Vector2.new(0.5, 0.5)
	DropShadow1.BackgroundTransparency = 1
	DropShadow1.BorderSizePixel = 0
	DropShadow1.Position = UDim2.new(0.5, 0, 0.5, 0)
	DropShadow1.Size = UDim2.new(1, 35, 1, 35)
	DropShadow1.ZIndex = 0
	DropShadow1.Name = "DropShadow"
	DropShadow1.Parent = DropShadowHolder1

	UICorner28.Parent = MoreBlur

	ConnectButton.Font = Enum.Font.SourceSans
	ConnectButton.Text = ""
	ConnectButton.TextColor3 = Color3.fromRGB(0, 0, 0)
	ConnectButton.TextSize = 14
	ConnectButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ConnectButton.BackgroundTransparency = 0.999
	ConnectButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ConnectButton.BorderSizePixel = 0
	ConnectButton.Size = UDim2.new(1, 0, 1, 0)
	ConnectButton.Name = "ConnectButton"
	ConnectButton.Parent = MoreBlur

	local DropdownSelect = Instance.new("Frame")
	local UICorner36 = Instance.new("UICorner")
	local UIStroke14 = Instance.new("UIStroke")
	local DropdownSelectReal = Instance.new("Frame")
	local DropdownFolder = Instance.new("Folder")
	local DropPageLayout = Instance.new("UIPageLayout")

	DropdownSelect.AnchorPoint = Vector2.new(1, 0.5)
	DropdownSelect.BackgroundColor3 = Color3.fromRGB(120, 10, 10)
	DropdownSelect.BackgroundTransparency = 0.75
	DropdownSelect.BorderColor3 = Color3.fromRGB(0, 0, 0)
	DropdownSelect.BorderSizePixel = 0
	DropdownSelect.LayoutOrder = 1
	DropdownSelect.Position = UDim2.new(1, 172, 0.5, 0)
	DropdownSelect.Size = UDim2.new(0, 160, 1, -16)
	DropdownSelect.Name = "DropdownSelect"
	DropdownSelect.ClipsDescendants = true
	DropdownSelect.Parent = MoreBlur

	ConnectButton.Activated:Connect(function()
		if MoreBlur.Visible then
			TweenService:Create(MoreBlur, TweenInfo.new(0.3), { BackgroundTransparency = 0.999 }):Play()
			TweenService:Create(DropdownSelect, TweenInfo.new(0.3), { Position = UDim2.new(1, 172, 0.5, 0) }):Play()
			task.wait(0.3)
			MoreBlur.Visible = false
		end
	end)
	UICorner36.CornerRadius = UDim.new(0, 3)
	UICorner36.Parent = DropdownSelect

	UIStroke14.Color = Color3.fromRGB(255, 30, 30)
	UIStroke14.Thickness = 2.5
	UIStroke14.Transparency = 0.8
	UIStroke14.Parent = DropdownSelect

	DropdownSelectReal.AnchorPoint = Vector2.new(0.5, 0.5)
	DropdownSelectReal.BackgroundColor3 = Color3.fromRGB(25, 5, 5)
	DropdownSelectReal.BackgroundTransparency = 0.1
	DropdownSelectReal.BorderColor3 = Color3.fromRGB(0, 0, 0)
	DropdownSelectReal.BorderSizePixel = 0
	DropdownSelectReal.LayoutOrder = 1
	DropdownSelectReal.Position = UDim2.new(0.5, 0, 0.5, 0)
	DropdownSelectReal.Size = UDim2.new(1, 1, 1, 1)
	DropdownSelectReal.Name = "DropdownSelectReal"
	DropdownSelectReal.Parent = DropdownSelect

	DropdownFolder.Name = "DropdownFolder"
	DropdownFolder.Parent = DropdownSelectReal

	DropPageLayout.EasingDirection = Enum.EasingDirection.InOut
	DropPageLayout.EasingStyle = Enum.EasingStyle.Quad
	DropPageLayout.TweenTime = 0.009999999776482582
	DropPageLayout.SortOrder = Enum.SortOrder.LayoutOrder
	DropPageLayout.FillDirection = Enum.FillDirection.Vertical
	DropPageLayout.Archivable = false
	DropPageLayout.Name = "DropPageLayout"
	DropPageLayout.Parent = DropdownFolder

	local Tabs = {}
	local CountTab = 0
	local CountDropdown = 0
	function Tabs:AddTab(TabConfig)
		TabConfig = TabConfig or {}
		TabConfig.Name = TabConfig.Name or "Tab"

		local ScrolLayers = Instance.new("ScrollingFrame")
		local UIListLayout1 = Instance.new("UIListLayout")

		ScrolLayers.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
		ScrolLayers.ScrollBarThickness = 0
		ScrolLayers.Active = true
		ScrolLayers.LayoutOrder = CountTab
		ScrolLayers.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ScrolLayers.BackgroundTransparency = 0.9990000128746033
		ScrolLayers.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ScrolLayers.BorderSizePixel = 0
		ScrolLayers.Size = UDim2.new(1, 0, 1, 0)
		ScrolLayers.Name = "ScrolLayers"
		ScrolLayers.Parent = LayersFolder

		UIListLayout1.Padding = UDim.new(0, 3)
		UIListLayout1.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout1.Parent = ScrolLayers

		local Tab = Instance.new("Frame")
		local UICorner3 = Instance.new("UICorner")
		local TabButton = Instance.new("TextButton")
		local TabName = Instance.new("TextLabel")
		local UIStroke2 = Instance.new("UIStroke")
		local UICorner4 = Instance.new("UICorner")

		Tab.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Tab.BackgroundTransparency = (CountTab == 0) and 0.9200000166893005 or 0.9990000128746033
		Tab.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Tab.BorderSizePixel = 0
		Tab.LayoutOrder = CountTab
		Tab.Size = UDim2.new(1, -20, 0, 25)
		Tab.Name = "Tab"
		Tab.Parent = ScrollTab

		UICorner3.CornerRadius = UDim.new(0, 4)
		UICorner3.Parent = Tab

		TabButton.Font = Enum.Font.GothamBold
		TabButton.Text = ""
		TabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
		TabButton.TextSize = 13
		TabButton.TextXAlignment = Enum.TextXAlignment.Left
		TabButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TabButton.BackgroundTransparency = 0.9990000128746033
		TabButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabButton.BorderSizePixel = 0
		TabButton.Size = UDim2.new(1, 0, 1, 0)
		TabButton.Name = "TabButton"
		TabButton.Parent = Tab

		TabName.Font = Enum.Font.GothamBold
		TabName.Text = tostring(TabConfig.Name)
		TabName.TextColor3 = Color3.fromRGB(255, 255, 255)
		TabName.TextSize = 13
		TabName.TextXAlignment = Enum.TextXAlignment.Left
		TabName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TabName.BackgroundTransparency = 0.9990000128746033
		TabName.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabName.BorderSizePixel = 0
		TabName.Size = UDim2.new(1, -10, 1, 0)
		TabName.Position = UDim2.new(0, 10, 0, 0)
		TabName.Name = "TabName"
		TabName.Parent = Tab

		if TabConfig.Icon then
			local TabIcon = Instance.new("ImageLabel")
			TabIcon.Name = "TabIcon"
			TabIcon.BackgroundTransparency = 1
			TabIcon.AnchorPoint = Vector2.new(0, 0.5)
			TabIcon.Position = UDim2.new(0, 10, 0.5, 0)
			TabIcon.Size = UDim2.new(0, 16, 0, 16)
			TabIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
			if Icons and Icons[TabConfig.Icon] then
				TabIcon.Image = Icons[TabConfig.Icon]
			else
				TabIcon.Image = TabConfig.Icon
			end
			TabIcon.Parent = Tab
			TabName.Position = UDim2.new(0, 32, 0, 0)
			TabName.Size = UDim2.new(1, -40, 1, 0)
		end

		if CountTab == 0 then
			LayersPageLayout:JumpToIndex(0)
			local ChooseFrame = Instance.new("Frame")
			ChooseFrame.BackgroundColor3 = GuiConfig.Color
			ChooseFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			ChooseFrame.BorderSizePixel = 0
			ChooseFrame.Position = UDim2.new(0, 2, 0, 9)
			ChooseFrame.Size = UDim2.new(0, 1, 0, 12)
			ChooseFrame.Name = "ChooseFrame"
			ChooseFrame.Parent = Tab

			UIStroke2.Color = GuiConfig.Color
			UIStroke2.Thickness = 1.600000023841858
			UIStroke2.Parent = ChooseFrame

			UICorner4.Parent = ChooseFrame
		end

		TabButton.Activated:Connect(function()
			local FrameChoose

			for _, tabFrame in ScrollTab:GetChildren() do
				if tabFrame.Name == "Tab" then
					local cf = tabFrame:FindFirstChild("ChooseFrame")
					if cf then
						FrameChoose = cf
						break
					end
				end
			end

			if FrameChoose and Tab.LayoutOrder ~= LayersPageLayout.CurrentPage.LayoutOrder then
				for _, TabFrame in ScrollTab:GetChildren() do
					if TabFrame.Name == "Tab" then
						TweenService:Create(
							TabFrame,
							TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.InOut),
							{ BackgroundTransparency = 0.9990000128746033 }
						):Play()
					end
				end

				TweenService:Create(
					Tab,
					TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.InOut),
					{ BackgroundTransparency = 0.9200000166893005 }
				):Play()

				FrameChoose.Parent = Tab
				FrameChoose.Position = UDim2.new(0, 2, 0, 6)

				LayersPageLayout:JumpToIndex(Tab.LayoutOrder)
				task.wait(0.05)
				TweenService:Create(
					FrameChoose,
					TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ Size = UDim2.new(0, 1, 0, 20) }
				):Play()

				task.wait(0.2)

				TweenService:Create(
					FrameChoose,
					TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ Size = UDim2.new(0, 1, 0, 12) }
				):Play()
			end
		end)

		local Sections = {}
		local CountSection = 0
		function Sections:AddSection(Title, AlwaysOpen)
			local Title = Title or "Title"
			local Section = Instance.new("Frame")

			Section.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			Section.BackgroundTransparency = 0.9990000128746033
			Section.BorderSizePixel = 0
			Section.LayoutOrder = CountSection
			Section.ClipsDescendants = true
			Section.Size = UDim2.new(1, 0, 0, 30)
			Section.Name = "Section"
			Section.Parent = ScrolLayers

			local SectionReal = Instance.new("Frame")
			local UICorner = Instance.new("UICorner")
			local SectionButton = Instance.new("TextButton")
			local FeatureFrame = Instance.new("Frame")
			local FeatureImg = Instance.new("ImageLabel")
			local SectionTitle = Instance.new("TextLabel")

			SectionReal.AnchorPoint = Vector2.new(0.5, 0)
			SectionReal.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			SectionReal.BackgroundTransparency = 1
			SectionReal.BorderSizePixel = 0
			SectionReal.Position = UDim2.new(0.5, 0, 0, 0)
			SectionReal.Size = UDim2.new(1, 1, 0, 30)
			SectionReal.Parent = Section

			UICorner.CornerRadius = UDim.new(0, 4)
			UICorner.Parent = SectionReal

			SectionButton.Font = Enum.Font.SourceSans
			SectionButton.Text = ""
			SectionButton.BackgroundTransparency = 1
			SectionButton.Size = UDim2.new(1, 0, 1, 0)
			SectionButton.Parent = SectionReal

			FeatureFrame.AnchorPoint = Vector2.new(1, 0.5)
			FeatureFrame.BackgroundTransparency = 1
			FeatureFrame.Position = UDim2.new(1, -5, 0.5, 0)
			FeatureFrame.Size = UDim2.new(0, 20, 0, 20)
			FeatureFrame.Parent = SectionReal

			FeatureImg.Image = "rbxassetid://16851841101"
			FeatureImg.AnchorPoint = Vector2.new(0.5, 0.5)
			FeatureImg.BackgroundTransparency = 1
			FeatureImg.Position = UDim2.new(0.5, 0, 0.5, 0)
			FeatureImg.Rotation = -90
			FeatureImg.Size = UDim2.new(1, 6, 1, 6)
			FeatureImg.Parent = FeatureFrame

			SectionTitle.Font = Enum.Font.GothamBold
			SectionTitle.Text = Title
			SectionTitle.TextColor3 = Color3.fromRGB(230, 230, 230)
			SectionTitle.TextSize = 13
			SectionTitle.TextXAlignment = Enum.TextXAlignment.Left
			SectionTitle.AnchorPoint = Vector2.new(0, 0.5)
			SectionTitle.BackgroundTransparency = 1
			SectionTitle.Position = UDim2.new(0, 10, 0.5, 0)
			SectionTitle.Size = UDim2.new(1, -50, 0, 13)
			SectionTitle.Parent = SectionReal

			local SectionAdd = Instance.new("Frame")
			local UICorner8 = Instance.new("UICorner")
			local UIListLayout2 = Instance.new("UIListLayout")

			SectionAdd.AnchorPoint = Vector2.new(0.5, 0)
			SectionAdd.BackgroundTransparency = 1
			SectionAdd.BorderSizePixel = 0
			SectionAdd.ClipsDescendants = true
			SectionAdd.Position = UDim2.new(0.5, 0, 0, 30)
			SectionAdd.Size = UDim2.new(1, 0, 0, 0)
			SectionAdd.Parent = Section

			UICorner8.CornerRadius = UDim.new(0, 2)
			UICorner8.Parent = SectionAdd

			UIListLayout2.Padding = UDim.new(0, 3)
			UIListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
			UIListLayout2.Parent = SectionAdd

			local COLOR_NORMAL = Color3.fromRGB(230, 230, 230)
			local COLOR_OPEN = Color3.fromRGB(255, 30, 30)

			local OpenSection = false

			local function UpdateSizeScroll()
				ScrolLayers.CanvasSize = UDim2.new(0, 0, 0, UIListLayout1.AbsoluteContentSize.Y)
			end

			UIListLayout1:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateSizeScroll)

			local function UpdateSizeSection()
				if not OpenSection then
					return
				end
				SectionTitle.TextColor3 = COLOR_OPEN

				local SectionSizeY = 30
				for _, v in SectionAdd:GetChildren() do
					if not v:IsA("UIListLayout") and not v:IsA("UICorner") then
						SectionSizeY += v.Size.Y.Offset + 3
					end
				end

				TweenService:Create(FeatureFrame, TweenInfo.new(0.3), { Rotation = 90 }):Play()
				TweenService:Create(Section, TweenInfo.new(0.3), { Size = UDim2.new(1, 0, 0, SectionSizeY) }):Play()
				TweenService:Create(SectionAdd, TweenInfo.new(0.3), { Size = UDim2.new(1, 0, 0, SectionSizeY - 30) })
					:Play()

				task.wait(0.3)
				UpdateSizeScroll()
			end

			if AlwaysOpen then
				SectionButton:Destroy()
				FeatureFrame:Destroy()
				OpenSection = true
				UpdateSizeSection()
			end

			if not AlwaysOpen then
				SectionButton.Activated:Connect(function()
					if OpenSection then
						SectionTitle.TextColor3 = COLOR_NORMAL
						TweenService:Create(FeatureFrame, TweenInfo.new(0.3), { Rotation = 0 }):Play()
						TweenService:Create(Section, TweenInfo.new(0.3), { Size = UDim2.new(1, 0, 0, 30) }):Play()
						TweenService:Create(SectionAdd, TweenInfo.new(0.3), { Size = UDim2.new(1, 0, 0, 0) }):Play()
						OpenSection = false
						task.wait(0.3)
						UpdateSizeScroll()
					else
						OpenSection = true
						UpdateSizeSection()
					end
				end)
			end

			SectionAdd.ChildAdded:Connect(UpdateSizeSection)
			SectionAdd.ChildRemoved:Connect(UpdateSizeSection)

			local Items = {}
			local CountItem = 0

			function Items:AddParagraph(ParagraphConfig)
				local ParagraphConfig = ParagraphConfig or {}
				ParagraphConfig.Title = ParagraphConfig.Title or "Title"
				ParagraphConfig.Content = ParagraphConfig.Content or "Content"
				local ParagraphFunc = {}

				local Paragraph = Instance.new("Frame")
				local UICorner14 = Instance.new("UICorner")
				local ParagraphTitle = Instance.new("TextLabel")
				local ParagraphContent = Instance.new("TextLabel")

				Paragraph.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Paragraph.BackgroundTransparency = 0.935
				Paragraph.BorderSizePixel = 0
				Paragraph.LayoutOrder = CountItem
				Paragraph.Size = UDim2.new(1, 0, 0, 46)
				Paragraph.Name = "Paragraph"
				Paragraph.Parent = SectionAdd

				UICorner14.CornerRadius = UDim.new(0, 4)
				UICorner14.Parent = Paragraph

				local iconOffset = 10
				if ParagraphConfig.Icon then
					local IconImg = Instance.new("ImageLabel")
					IconImg.Size = UDim2.new(0, 20, 0, 20)
					IconImg.Position = UDim2.new(0, 8, 0, 12)
					IconImg.BackgroundTransparency = 1
					IconImg.Name = "ParagraphIcon"
					IconImg.Parent = Paragraph

					if Icons and Icons[ParagraphConfig.Icon] then
						IconImg.Image = Icons[ParagraphConfig.Icon]
					else
						IconImg.Image = ParagraphConfig.Icon
					end

					iconOffset = 30
				end

				ParagraphTitle.Font = Enum.Font.GothamBold
				ParagraphTitle.Text = ParagraphConfig.Title
				ParagraphTitle.TextColor3 = GuiConfig.Color
				ParagraphTitle.TextSize = 13
				ParagraphTitle.TextXAlignment = Enum.TextXAlignment.Left
				ParagraphTitle.TextYAlignment = Enum.TextYAlignment.Top
				ParagraphTitle.BackgroundTransparency = 1
				ParagraphTitle.Position = UDim2.new(0, iconOffset, 0, 10)
				ParagraphTitle.Size = UDim2.new(1, -16, 0, 13)
				ParagraphTitle.Name = "ParagraphTitle"
				ParagraphTitle.Parent = Paragraph

				ParagraphContent.Font = Enum.Font.GothamBold
				ParagraphContent.Text = ParagraphConfig.Content
				ParagraphContent.TextColor3 = Color3.fromRGB(255, 255, 255)
				ParagraphContent.TextSize = 12
				ParagraphContent.TextXAlignment = Enum.TextXAlignment.Left
				ParagraphContent.TextYAlignment = Enum.TextYAlignment.Top
				ParagraphContent.BackgroundTransparency = 1
				ParagraphContent.Position = UDim2.new(0, iconOffset, 0, 25)
				ParagraphContent.Name = "ParagraphContent"
				ParagraphContent.TextWrapped = false
				ParagraphContent.RichText = true
				ParagraphContent.Parent = Paragraph

				ParagraphContent.Size = UDim2.new(1, -16, 0, ParagraphContent.TextBounds.Y)

				local ParagraphButton
				if ParagraphConfig.ButtonText then
					ParagraphButton = Instance.new("TextButton")
					ParagraphButton.Position = UDim2.new(0, 10, 0, 42)
					ParagraphButton.Size = UDim2.new(1, -22, 0, 28)
					ParagraphButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					ParagraphButton.BackgroundTransparency = 0.935
					ParagraphButton.Font = Enum.Font.GothamBold
					ParagraphButton.TextSize = 12
					ParagraphButton.TextTransparency = 0.3
					ParagraphButton.TextColor3 = Color3.fromRGB(255, 255, 255)
					ParagraphButton.Text = ParagraphConfig.ButtonText
					ParagraphButton.Parent = Paragraph

					local btnCorner = Instance.new("UICorner")
					btnCorner.CornerRadius = UDim.new(0, 6)
					btnCorner.Parent = ParagraphButton

					if ParagraphConfig.ButtonCallback then
						ParagraphButton.MouseButton1Click:Connect(ParagraphConfig.ButtonCallback)
					end
				end

				local function UpdateSize()
					local totalHeight = ParagraphContent.TextBounds.Y + 33
					if ParagraphButton then
						totalHeight = totalHeight + ParagraphButton.Size.Y.Offset + 5
					end
					Paragraph.Size = UDim2.new(1, 0, 0, totalHeight)
				end

				UpdateSize()

				ParagraphContent:GetPropertyChangedSignal("TextBounds"):Connect(UpdateSize)

				function ParagraphFunc:SetContent(content)
					content = content or "Content"
					ParagraphContent.Text = content
					UpdateSize()
				end

				CountItem = CountItem + 1
				return ParagraphFunc
			end

			function Items:AddPanel(PanelConfig)
				PanelConfig = PanelConfig or {}

				local isTriplesixxx = PanelConfig.Type == "Triplesixxx"

				local Panel = Instance.new("Frame")
				Panel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Panel.BackgroundTransparency = 0.1
				Panel.Size = UDim2.new(1, 0, 0, 115)
				Panel.LayoutOrder = CountItem
				Panel.Parent = SectionAdd

				local UICorner = Instance.new("UICorner")
				UICorner.CornerRadius = UDim.new(0, 10)
				UICorner.Parent = Panel

				local UIGradient = Instance.new("UIGradient")
				UIGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 5, 5)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(30, 8, 8)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 10, 10)),
				})
				UIGradient.Rotation = 80
				UIGradient.Parent = Panel

				local Accent = Instance.new("Frame")
				Accent.Size = UDim2.new(0.6, 0, 0, 2)
				Accent.Position = UDim2.new(0, 12, 1, -4)
				Accent.BackgroundColor3 = Color3.fromRGB(255, 30, 30)
				Accent.BackgroundTransparency = 0.4
				Accent.BorderSizePixel = 0
				Instance.new("UICorner", Accent).CornerRadius = UDim.new(1, 0)
				Accent.Parent = Panel

				if isTriplesixxx then
					local TriplesixxxIcon = Instance.new("ImageLabel")
					TriplesixxxIcon.BackgroundTransparency = 1
					TriplesixxxIcon.Position = UDim2.new(0, 12, 0, 12)
					TriplesixxxIcon.Size = UDim2.new(0, 44, 0, 44)
					TriplesixxxIcon.Image = ""
					TriplesixxxIcon.Visible = false
					TriplesixxxIcon.Parent = Panel
				else
					local UgphoneIcon = Instance.new("ImageLabel")
					UgphoneIcon.BackgroundTransparency = 1
					UgphoneIcon.Position = UDim2.new(0, 12, 0, 12)
					UgphoneIcon.Size = UDim2.new(0, 44, 0, 44)
					UgphoneIcon.Image = ""
					UgphoneIcon.Visible = false
					UgphoneIcon.Parent = Panel
				end

				local Title = Instance.new("TextLabel")
				Title.BackgroundTransparency = 1
				Title.Position = UDim2.new(0, 12, 0, 12)
				Title.Size = UDim2.new(1, -24, 0, 24)
				Title.Font = Enum.Font.MontserratBold
				Title.TextSize = 16
				Title.TextWrapped = true
				Title.TextXAlignment = Enum.TextXAlignment.Left
				Title.TextYAlignment = Enum.TextYAlignment.Center
				Title.TextColor3 = Color3.fromRGB(255, 255, 255)
				Title.Text = isTriplesixxx and "Triplesixxx Official Discord" or "UgPhone Android CloudPhone"
				Title.Parent = Panel

				local Content = Instance.new("TextLabel")
				Content.BackgroundTransparency = 1
				Content.Position = UDim2.new(0, 12, 0, 36)
				Content.Size = UDim2.new(1, -24, 0, 20)
				Content.Font = Enum.Font.MontserratBold
				Content.TextSize = 15
				Content.TextWrapped = true
				Content.TextXAlignment = Enum.TextXAlignment.Left
				Content.TextYAlignment = Enum.TextYAlignment.Top
				Content.TextColor3 = Color3.fromRGB(255, 255, 255)
				Content.Text = isTriplesixxx and "Triplesixxx best Utility for AFK 24/7"
					or "24/7 AFK, Stable, Smooth For Roblox Farming"
				Content.Parent = Panel

				local Padding = 12
				local Gap = 8

				if isTriplesixxx then
					local Button = Instance.new("TextButton")
					Button.Size = UDim2.new(1, -Padding * 2, 0, 30)
					Button.Position = UDim2.new(0, Padding, 1, -45)
					Button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					Button.BackgroundTransparency = 0.85
					Button.Text = "Copy Discord"
					Button.Font = Enum.Font.MontserratBold
					Button.TextSize = 13
					Button.TextColor3 = Color3.fromRGB(255, 255, 255)
					Button.Parent = Panel
					Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 8)

					Button.MouseButton1Click:Connect(function()
						setclipboard("https://discord.gg/triplesixxx")
						triplesixxx("Triplesixxx Discord link copied to clipboard!")
					end)
				else
					local DiscordButton = Instance.new("TextButton")
					DiscordButton.Size = UDim2.new(0.5, -Padding - Gap / 2, 0, 30)
					DiscordButton.Position = UDim2.new(0, Padding, 1, -45)
					DiscordButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					DiscordButton.BackgroundTransparency = 0.85
					DiscordButton.Text = "Discord Ugphone"
					DiscordButton.Font = Enum.Font.MontserratBold
					DiscordButton.TextSize = 13
					DiscordButton.TextColor3 = Color3.fromRGB(255, 255, 255)
					DiscordButton.Parent = Panel
					Instance.new("UICorner", DiscordButton).CornerRadius = UDim.new(0, 8)

					DiscordButton.MouseButton1Click:Connect(function()
						setclipboard("https://discord.com/invite/ugphone-official")
						triplesixxx("Ugphone Discord link copied!")
					end)

					local LinkButton = Instance.new("TextButton")
					LinkButton.Size = UDim2.new(0.5, -Padding - Gap / 2, 0, 30)
					LinkButton.Position = UDim2.new(0.5, Gap / 2, 1, -45)
					LinkButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					LinkButton.BackgroundTransparency = 0.85
					LinkButton.Text = "Link Ugphone"
					LinkButton.Font = Enum.Font.MontserratBold
					LinkButton.TextSize = 13
					LinkButton.TextColor3 = Color3.fromRGB(255, 255, 255)
					LinkButton.Parent = Panel
					Instance.new("UICorner", LinkButton).CornerRadius = UDim.new(0, 8)

					LinkButton.MouseButton1Click:Connect(function()
						setclipboard(
							"https://www.ugphone.com/toc-page/promotion/#/r?partner_id=61c46edd-49e6-0379-b03c-a1bd797557&invitation_code=triplesixxx"
						)
						triplesixxx("Ugphone referral link copied!")
					end)
				end

				return Panel
			end

			function Items:AddButton(ButtonConfig)
				ButtonConfig = ButtonConfig or {}
				ButtonConfig.Title = ButtonConfig.Title or "Confirm"
				ButtonConfig.Callback = ButtonConfig.Callback or function() end
				ButtonConfig.SubTitle = ButtonConfig.SubTitle or nil
				ButtonConfig.SubCallback = ButtonConfig.SubCallback or function() end

				local Button = Instance.new("Frame")
				Button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Button.BackgroundTransparency = 0.935
				Button.Size = UDim2.new(1, 0, 0, 40)
				Button.LayoutOrder = CountItem
				Button.Parent = SectionAdd
				Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 4)

				local Padding = 3
				local Gap = 4

				local MainButton = Instance.new("TextButton")
				MainButton.Font = Enum.Font.GothamBold
				MainButton.Text = tostring(ButtonConfig.Title)
				MainButton.TextSize = 12
				MainButton.TextColor3 = Color3.fromRGB(255, 255, 255)
				MainButton.TextTransparency = 0.3
				MainButton.BackgroundTransparency = 0.935
				MainButton.Parent = Button
				MainButton.AutoButtonColor = true
				MainButton.ZIndex = 10
				Instance.new("UICorner", MainButton).CornerRadius = UDim.new(0, 4)

				if ButtonConfig.SubTitle then
					MainButton.Size = UDim2.new(0.5, -Padding - Gap, 1, -10)
					MainButton.Position = UDim2.new(0, Padding, 0, 5)
				else
					MainButton.Size = UDim2.new(1, -Padding * 2, 1, -10)
					MainButton.Position = UDim2.new(0, Padding, 0, 5)
				end

				MainButton.MouseButton1Down:Connect(function()
					PressEffect(MainButton)
				end)

				MainButton.MouseButton1Click:Connect(function()
					pcall(ButtonConfig.Callback)
				end)

				if ButtonConfig.SubTitle then
					local SubButton = Instance.new("TextButton")
					SubButton.Font = Enum.Font.GothamBold
					SubButton.Text = tostring(ButtonConfig.SubTitle)
					SubButton.TextSize = 12
					SubButton.TextTransparency = 0.3
					SubButton.TextColor3 = Color3.fromRGB(255, 255, 255)
					SubButton.BackgroundTransparency = 0.935
					SubButton.Size = UDim2.new(0.5, -Padding - Gap, 1, -10)
					SubButton.Position = UDim2.new(0.5, Gap, 0, 5)
					SubButton.Parent = Button
					SubButton.AutoButtonColor = true
					SubButton.ZIndex = 10
					Instance.new("UICorner", SubButton).CornerRadius = UDim.new(0, 4)

					SubButton.MouseButton1Down:Connect(function()
						PressEffect(SubButton)
					end)

					SubButton.MouseButton1Click:Connect(function()
						pcall(ButtonConfig.SubCallback)
					end)
				end

				CountItem += 1
			end

			function Items:AddToggle(ToggleConfig)
				local ToggleConfig = ToggleConfig or {}
				ToggleConfig.Title = ToggleConfig.Title or "Title"
				ToggleConfig.Default = ToggleConfig.Default or false
				ToggleConfig.Callback = ToggleConfig.Callback or function() end

				local configKey = "Toggle_" .. ToggleConfig.Title
				if ConfigData[configKey] ~= nil then
					ToggleConfig.Default = ConfigData[configKey]
				end

				local ToggleFunc = { Value = ToggleConfig.Default }

				local Toggle = Instance.new("Frame")
				local UICorner20 = Instance.new("UICorner")
				local ToggleTitle = Instance.new("TextLabel")
				local ToggleButton = Instance.new("TextButton")
				local FeatureFrame2 = Instance.new("Frame")
				local UICorner22 = Instance.new("UICorner")
				local UIStroke8 = Instance.new("UIStroke")
				local ToggleCircle = Instance.new("Frame")
				local UICorner23 = Instance.new("UICorner")

				Toggle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Toggle.BackgroundTransparency = 0.935
				Toggle.BorderSizePixel = 0
				Toggle.LayoutOrder = CountItem
				Toggle.Name = "Toggle"
				Toggle.Parent = SectionAdd

				UICorner20.CornerRadius = UDim.new(0, 4)
				UICorner20.Parent = Toggle

				ToggleTitle.Font = Enum.Font.GothamBold
				ToggleTitle.Text = ToggleConfig.Title
				ToggleTitle.TextSize = 13
				ToggleTitle.TextColor3 = Color3.fromRGB(231, 231, 231)
				ToggleTitle.TextXAlignment = Enum.TextXAlignment.Left
				ToggleTitle.TextYAlignment = Enum.TextYAlignment.Top
				ToggleTitle.BackgroundTransparency = 1
				ToggleTitle.Position = UDim2.new(0, 10, 0, 15)
				ToggleTitle.Size = UDim2.new(1, -100, 0, 13)
				ToggleTitle.Name = "ToggleTitle"
				ToggleTitle.Parent = Toggle
				Toggle.Size = UDim2.new(1, 0, 0, 46)

				ToggleButton.Font = Enum.Font.SourceSans
				ToggleButton.Text = ""
				ToggleButton.BackgroundTransparency = 1
				ToggleButton.Size = UDim2.new(1, 0, 1, 0)
				ToggleButton.Name = "ToggleButton"
				ToggleButton.Parent = Toggle

				FeatureFrame2.AnchorPoint = Vector2.new(1, 0.5)
				FeatureFrame2.BackgroundTransparency = 0.92
				FeatureFrame2.BorderSizePixel = 0
				FeatureFrame2.Position = UDim2.new(1, -15, 0.5, 0)
				FeatureFrame2.Size = UDim2.new(0, 30, 0, 15)
				FeatureFrame2.Name = "FeatureFrame"
				FeatureFrame2.Parent = Toggle

				UICorner22.Parent = FeatureFrame2

				UIStroke8.Color = Color3.fromRGB(255, 255, 255)
				UIStroke8.Thickness = 2
				UIStroke8.Transparency = 0.9
				UIStroke8.Parent = FeatureFrame2

				ToggleCircle.BackgroundColor3 = Color3.fromRGB(230, 230, 230)
				ToggleCircle.BorderSizePixel = 0
				ToggleCircle.Size = UDim2.new(0, 14, 0, 14)
				ToggleCircle.Name = "ToggleCircle"
				ToggleCircle.Parent = FeatureFrame2

				UICorner23.CornerRadius = UDim.new(0, 15)
				UICorner23.Parent = ToggleCircle

				ToggleButton.Activated:Connect(function()
					ToggleFunc.Value = not ToggleFunc.Value
					ToggleFunc:Set(ToggleFunc.Value)
				end)

				function ToggleFunc:Set(Value)
					if typeof(ToggleConfig.Callback) == "function" then
						local ok, err = pcall(function()
							ToggleConfig.Callback(Value)
						end)
						if not ok then
							warn("Toggle Callback error:", err)
						end
					end
					ConfigData[configKey] = Value
					if Value then
						TweenService:Create(ToggleTitle, TweenInfo.new(0.2), { TextColor3 = GuiConfig.Color }):Play()
						TweenService:Create(ToggleCircle, TweenInfo.new(0.2), { Position = UDim2.new(0, 15, 0, 0) })
							:Play()
						TweenService
							:Create(UIStroke8, TweenInfo.new(0.2), { Color = GuiConfig.Color, Transparency = 0 })
							:Play()
						TweenService:Create(
							FeatureFrame2,
							TweenInfo.new(0.2),
							{ BackgroundColor3 = GuiConfig.Color, BackgroundTransparency = 0 }
						):Play()
					else
						TweenService
							:Create(ToggleTitle, TweenInfo.new(0.2), { TextColor3 = Color3.fromRGB(230, 230, 230) })
							:Play()
						TweenService:Create(ToggleCircle, TweenInfo.new(0.2), { Position = UDim2.new(0, 0, 0, 0) })
							:Play()
						TweenService:Create(
							UIStroke8,
							TweenInfo.new(0.2),
							{ Color = Color3.fromRGB(255, 255, 255), Transparency = 0.9 }
						):Play()
						TweenService:Create(
							FeatureFrame2,
							TweenInfo.new(0.2),
							{ BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.92 }
						):Play()
					end
				end

				ToggleFunc:Set(ToggleFunc.Value)
				CountItem = CountItem + 1
				Elements[configKey] = ToggleFunc
				return ToggleFunc
			end

			function Items:AddSlider(SliderConfig)
				local SliderConfig = SliderConfig or {}
				SliderConfig.Title = SliderConfig.Title or "Slider"
				SliderConfig.Increment = SliderConfig.Increment or 1
				SliderConfig.Min = SliderConfig.Min or 0
				SliderConfig.Max = SliderConfig.Max or 100
				SliderConfig.Default = SliderConfig.Default or 50
				SliderConfig.Callback = SliderConfig.Callback or function() end

				local configKey = "Slider_" .. SliderConfig.Title
				if ConfigData[configKey] ~= nil then
					SliderConfig.Default = ConfigData[configKey]
				end

				local SliderFunc = { Value = SliderConfig.Default }

				local Slider = Instance.new("Frame")
				local UICorner15 = Instance.new("UICorner")
				local SliderTitle = Instance.new("TextLabel")
				local SliderInput = Instance.new("Frame")
				local UICorner16 = Instance.new("UICorner")
				local TextBox = Instance.new("TextBox")
				local SliderFrame = Instance.new("Frame")
				local UICorner17 = Instance.new("UICorner")
				local SliderDraggable = Instance.new("Frame")
				local UICorner18 = Instance.new("UICorner")
				local SliderCircle = Instance.new("Frame")
				local UICorner19 = Instance.new("UICorner")
				local UIStroke6 = Instance.new("UIStroke")

				Slider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Slider.BackgroundTransparency = 0.9350000023841858
				Slider.BorderSizePixel = 0
				Slider.LayoutOrder = CountItem
				Slider.Size = UDim2.new(1, 0, 0, 46)
				Slider.Name = "Slider"
				Slider.Parent = SectionAdd

				UICorner15.CornerRadius = UDim.new(0, 4)
				UICorner15.Parent = Slider

				SliderTitle.Font = Enum.Font.GothamBold
				SliderTitle.Text = SliderConfig.Title
				SliderTitle.TextColor3 = Color3.fromRGB(230, 230, 230)
				SliderTitle.TextSize = 13
				SliderTitle.TextXAlignment = Enum.TextXAlignment.Left
				SliderTitle.TextYAlignment = Enum.TextYAlignment.Top
				SliderTitle.BackgroundTransparency = 1
				SliderTitle.Position = UDim2.new(0, 10, 0, 15)
				SliderTitle.Size = UDim2.new(1, -180, 0, 13)
				SliderTitle.Parent = Slider

				SliderInput.AnchorPoint = Vector2.new(0, 0.5)
				SliderInput.BackgroundTransparency = 1
				SliderInput.Position = UDim2.new(1, -155, 0.5, 0)
				SliderInput.Size = UDim2.new(0, 40, 0, 20)
				SliderInput.Parent = Slider

				UICorner16.CornerRadius = UDim.new(0, 2)
				UICorner16.Parent = SliderInput

				TextBox.Font = Enum.Font.GothamBold
				TextBox.Text = ""
				TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
				TextBox.TextSize = 13
				TextBox.BackgroundTransparency = 1
				TextBox.Size = UDim2.new(1, 0, 1, 0)
				TextBox.Parent = SliderInput

				SliderFrame.AnchorPoint = Vector2.new(1, 0.5)
				SliderFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				SliderFrame.BackgroundTransparency = 0.8
				SliderFrame.Position = UDim2.new(1, -20, 0.5, 0)
				SliderFrame.Size = UDim2.new(0, 100, 0, 3)
				SliderFrame.Parent = Slider

				UICorner17.Parent = SliderFrame

				SliderDraggable.AnchorPoint = Vector2.new(0, 0.5)
				SliderDraggable.BackgroundColor3 = GuiConfig.Color
				SliderDraggable.Position = UDim2.new(0, 0, 0.5, 0)
				SliderDraggable.Size = UDim2.new(0, 0, 0, 1)
				SliderDraggable.Parent = SliderFrame

				UICorner18.Parent = SliderDraggable

				SliderCircle.AnchorPoint = Vector2.new(1, 0.5)
				SliderCircle.BackgroundColor3 = GuiConfig.Color
				SliderCircle.Position = UDim2.new(1, 4, 0.5, 0)
				SliderCircle.Size = UDim2.new(0, 8, 0, 8)
				SliderCircle.Parent = SliderDraggable

				UICorner19.Parent = SliderCircle

				UIStroke6.Color = GuiConfig.Color
				UIStroke6.Parent = SliderCircle

				local Dragging = false

				local function Round(Number, Factor)
					return math.floor((Number / Factor) + 0.5) * Factor
				end

				function SliderFunc:Set(Value)
					Value = math.clamp(Round(Value, SliderConfig.Increment), SliderConfig.Min, SliderConfig.Max)
					Value = tonumber(string.format("%.2f", Value))

					SliderFunc.Value = Value
					TextBox.Text = tostring(Value)

					TweenService
						:Create(SliderDraggable, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Size = UDim2.fromScale(
								(Value - SliderConfig.Min) / (SliderConfig.Max - SliderConfig.Min),
								1
							),
						})
						:Play()

					SliderConfig.Callback(Value)
					ConfigData[configKey] = Value
				end

				SliderFrame.InputBegan:Connect(function(Input)
					if
						Input.UserInputType == Enum.UserInputType.MouseButton1
						or Input.UserInputType == Enum.UserInputType.Touch
					then
						Dragging = true

						local SizeScale = math.clamp(
							(Input.Position.X - SliderFrame.AbsolutePosition.X) / SliderFrame.AbsoluteSize.X,
							0,
							1
						)

						SliderFunc:Set(SliderConfig.Min + ((SliderConfig.Max - SliderConfig.Min) * SizeScale))
					end
				end)

				SliderFrame.InputEnded:Connect(function(Input)
					if
						Input.UserInputType == Enum.UserInputType.MouseButton1
						or Input.UserInputType == Enum.UserInputType.Touch
					then
						Dragging = false
					end
				end)

				UserInputService.InputChanged:Connect(function(Input)
					if
						Dragging
						and (
							Input.UserInputType == Enum.UserInputType.MouseMovement
							or Input.UserInputType == Enum.UserInputType.Touch
						)
					then
						local SizeScale = math.clamp(
							(Input.Position.X - SliderFrame.AbsolutePosition.X) / SliderFrame.AbsoluteSize.X,
							0,
							1
						)

						SliderFunc:Set(SliderConfig.Min + ((SliderConfig.Max - SliderConfig.Min) * SizeScale))
					end
				end)

				TextBox:GetPropertyChangedSignal("Text"):Connect(function()
					local Valid = TextBox.Text:gsub("[^%d%.]", "")
					if Valid ~= "" then
						local ValidNumber = tonumber(Valid)
						if ValidNumber then
							ValidNumber = math.clamp(ValidNumber, SliderConfig.Min, SliderConfig.Max)
							SliderFunc:Set(ValidNumber)
						end
					end
				end)

				SliderFunc:Set(SliderConfig.Default)
				CountItem = CountItem + 1
				Elements[configKey] = SliderFunc
				return SliderFunc
			end
			
			function Items:AddInput(InputConfig)
				InputConfig = InputConfig or {}
				InputConfig.Title = InputConfig.Title or "Title"
				InputConfig.Callback = InputConfig.Callback or function() end
				InputConfig.Default = InputConfig.Default or ""

				local configKey = "Input_" .. InputConfig.Title
				if ConfigData[configKey] ~= nil then
					InputConfig.Default = ConfigData[configKey]
				end

				local InputFunc = { Value = InputConfig.Default }

				local Input = Instance.new("Frame")
				local UICorner = Instance.new("UICorner")
				local InputTitle = Instance.new("TextLabel")
				local InputTextBox = Instance.new("TextBox")

				Input.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Input.BackgroundTransparency = 0.935
				Input.BorderSizePixel = 0
				Input.LayoutOrder = CountItem
				Input.Size = UDim2.new(1, 0, 0, 58)
				Input.Parent = SectionAdd

				UICorner.CornerRadius = UDim.new(0, 4)
				UICorner.Parent = Input

				InputTitle.Font = Enum.Font.GothamBold
				InputTitle.Text = InputConfig.Title
				InputTitle.TextSize = 13
				InputTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
				InputTitle.TextXAlignment = Enum.TextXAlignment.Left
				InputTitle.BackgroundTransparency = 1
				InputTitle.Position = UDim2.new(0, 10, 0, 6)
				InputTitle.Size = UDim2.new(1, -20, 0, 14)
				InputTitle.Parent = Input

				InputTextBox.Font = Enum.Font.GothamBold
				InputTextBox.PlaceholderText = "Write you input there"
				InputTextBox.PlaceholderColor3 = Color3.fromRGB(255, 255, 255)
				InputTextBox.TextTransparency = 0.4
				InputTextBox.Text = InputConfig.Default
				InputTextBox.TextSize = 11
				InputTextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
				InputTextBox.BackgroundTransparency = 0.92
				InputTextBox.TextXAlignment = Enum.TextXAlignment.Left
				InputTextBox.ClearTextOnFocus = false
				InputTextBox.Position = UDim2.new(0, 10, 0, 26)
				InputTextBox.Size = UDim2.new(1, -20, 0, 24)
				InputTextBox.ClipsDescendants = true
				InputTextBox.TextTruncate = Enum.TextTruncate.AtEnd
				InputTextBox.Parent = Input

				local Padding = Instance.new("UIPadding")
				Padding.PaddingLeft = UDim.new(0, 4)
				Padding.Parent = InputTextBox

				InputTextBox.Focused:Connect(function()
					InputTextBox.CursorPosition = #InputTextBox.Text + 1
				end)

				function InputFunc:Set(Value)
					InputFunc.Value = Value
					InputTextBox.Text = Value
					ConfigData[configKey] = Value
					InputConfig.Callback(Value)
				end

				InputTextBox:GetPropertyChangedSignal("Text"):Connect(function()
					InputFunc.Value = InputTextBox.Text
					ConfigData[configKey] = InputTextBox.Text
				end)

				InputTextBox.FocusLost:Connect(function()
					InputFunc:Set(InputTextBox.Text)
				end)

				InputFunc:Set(InputFunc.Value)

				CountItem += 1
				Elements[configKey] = InputFunc
				return InputFunc
			end

			function Items:AddDropdown(DropdownConfig)
				DropdownConfig = DropdownConfig or {}
				DropdownConfig.Title = DropdownConfig.Title or "Title"
				DropdownConfig.Multi = DropdownConfig.Multi or false
				DropdownConfig.Options = DropdownConfig.Options or {}
				DropdownConfig.Default = DropdownConfig.Default or (DropdownConfig.Multi and {} or nil)
				DropdownConfig.Callback = DropdownConfig.Callback or function() end

				local configKey = "Dropdown_" .. DropdownConfig.Title
				if ConfigData[configKey] ~= nil then
					DropdownConfig.Default = ConfigData[configKey]
				end

				local DropdownFunc = { Value = DropdownConfig.Default, Options = DropdownConfig.Options }

				local Dropdown = Instance.new("Frame")
				local DropdownButton = Instance.new("TextButton")
				local UICorner10 = Instance.new("UICorner")
				local DropdownTitle = Instance.new("TextLabel")
				local SelectOptionsFrame = Instance.new("Frame")
				local UICorner11 = Instance.new("UICorner")
				local OptionSelecting = Instance.new("TextLabel")
				local OptionImg = Instance.new("ImageLabel")

				Dropdown.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Dropdown.BackgroundTransparency = 0.935
				Dropdown.BorderSizePixel = 0
				Dropdown.LayoutOrder = CountItem
				Dropdown.Size = UDim2.new(1, 0, 0, 46)
				Dropdown.Name = "Dropdown"
				Dropdown.Parent = SectionAdd

				DropdownButton.Text = ""
				DropdownButton.BackgroundTransparency = 1
				DropdownButton.Size = UDim2.new(1, 0, 1, 0)
				DropdownButton.Name = "ToggleButton"
				DropdownButton.Parent = Dropdown

				UICorner10.CornerRadius = UDim.new(0, 4)
				UICorner10.Parent = Dropdown

				DropdownTitle.Font = Enum.Font.GothamBold
				DropdownTitle.Text = DropdownConfig.Title
				DropdownTitle.TextColor3 = Color3.fromRGB(230, 230, 230)
				DropdownTitle.TextSize = 13
				DropdownTitle.TextXAlignment = Enum.TextXAlignment.Left
				DropdownTitle.BackgroundTransparency = 1
				DropdownTitle.Position = UDim2.new(0, 10, 0, 0)
				DropdownTitle.Size = UDim2.new(1, -180, 1, 0)
				DropdownTitle.Name = "DropdownTitle"
				DropdownTitle.Parent = Dropdown

				SelectOptionsFrame.AnchorPoint = Vector2.new(1, 0.5)
				SelectOptionsFrame.BackgroundTransparency = 0.95
				SelectOptionsFrame.Position = UDim2.new(1, -7, 0.5, 0)
				SelectOptionsFrame.Size = UDim2.new(0, 148, 0, 30)
				SelectOptionsFrame.Name = "SelectOptionsFrame"
				SelectOptionsFrame.LayoutOrder = CountDropdown
				SelectOptionsFrame.Parent = Dropdown

				UICorner11.CornerRadius = UDim.new(0, 4)
				UICorner11.Parent = SelectOptionsFrame

				OptionSelecting.Font = Enum.Font.GothamBold
				OptionSelecting.Text = DropdownConfig.Multi and "Select Options" or "Select Option"
				OptionSelecting.TextColor3 = Color3.fromRGB(255, 255, 255)
				OptionSelecting.TextSize = 12
				OptionSelecting.TextTransparency = 0.6
				OptionSelecting.TextXAlignment = Enum.TextXAlignment.Left
				OptionSelecting.AnchorPoint = Vector2.new(0, 0.5)
				OptionSelecting.BackgroundTransparency = 1
				OptionSelecting.Position = UDim2.new(0, 5, 0.5, 0)
				OptionSelecting.Size = UDim2.new(1, -30, 1, -8)
				OptionSelecting.Name = "OptionSelecting"
				OptionSelecting.Parent = SelectOptionsFrame

				OptionImg.Image = "rbxassetid://16851841101"
				OptionImg.ImageColor3 = Color3.fromRGB(230, 230, 230)
				OptionImg.AnchorPoint = Vector2.new(1, 0.5)
				OptionImg.BackgroundTransparency = 1
				OptionImg.Position = UDim2.new(1, 0, 0.5, 0)
				OptionImg.Size = UDim2.new(0, 25, 0, 25)
				OptionImg.Name = "OptionImg"
				OptionImg.Parent = SelectOptionsFrame

				DropdownButton.Activated:Connect(function()
					if not MoreBlur.Visible then
						MoreBlur.Visible = true
						DropPageLayout:JumpToIndex(SelectOptionsFrame.LayoutOrder)
						TweenService:Create(MoreBlur, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
						TweenService
							:Create(DropdownSelect, TweenInfo.new(0.3), { Position = UDim2.new(1, -11, 0.5, 0) })
							:Play()
					end
				end)

				local DropdownContainer = Instance.new("Frame")
				DropdownContainer.Size = UDim2.new(1, 0, 1, 0)
				DropdownContainer.BackgroundTransparency = 1
				DropdownContainer.Parent = DropdownFolder

				local SearchBox = Instance.new("TextBox")
				SearchBox.PlaceholderText = "Search"
				SearchBox.Font = Enum.Font.GothamBold
				SearchBox.Text = ""
				SearchBox.TextSize = 12
				SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
				SearchBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
				SearchBox.BackgroundTransparency = 0.9
				SearchBox.BorderSizePixel = 0
				SearchBox.Size = UDim2.new(1, 0, 0, 25)
				SearchBox.Position = UDim2.new(0, 0, 0, 0)
				SearchBox.ClearTextOnFocus = false
				SearchBox.Name = "SearchBox"
				SearchBox.Parent = DropdownContainer

				local ScrollSelect = Instance.new("ScrollingFrame")
				ScrollSelect.Size = UDim2.new(1, 0, 1, -30)
				ScrollSelect.Position = UDim2.new(0, 0, 0, 30)
				ScrollSelect.ScrollBarImageTransparency = 1
				ScrollSelect.BorderSizePixel = 0
				ScrollSelect.BackgroundTransparency = 1
				ScrollSelect.ScrollBarThickness = 0
				ScrollSelect.CanvasSize = UDim2.new(0, 0, 0, 0)
				ScrollSelect.Name = "ScrollSelect"
				ScrollSelect.Parent = DropdownContainer

				local UIListLayout = Instance.new("UIListLayout")
				UIListLayout.Padding = UDim.new(0, 3)
				UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
				UIListLayout.Parent = ScrollSelect

				UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
					ScrollSelect.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y)
				end)

				SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
					local query = string.lower(SearchBox.Text)
					for _, option in ipairs(ScrollSelect:GetChildren()) do
						if option.Name == "Option" and option:FindFirstChild("OptionText") then
							local text = string.lower(option.OptionText.Text)
							option.Visible = (query == "") or string.find(text, query, 1, true)
						end
					end
					ScrollSelect.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y)
				end)

				function DropdownFunc:Clear()
					for _, DropFrame in ipairs(ScrollSelect:GetChildren()) do
						if DropFrame.Name == "Option" then
							DropFrame:Destroy()
						end
					end
					DropdownFunc.Value = DropdownConfig.Multi and {} or nil
					DropdownFunc.Options = {}
					OptionSelecting.Text = DropdownConfig.Multi and "Select Options" or "Select Option"
				end

				function DropdownFunc:AddOption(option)
					local label, value
					if typeof(option) == "table" and option.Label and option.Value ~= nil then
						label = tostring(option.Label)
						value = option.Value
					else
						label = tostring(option)
						value = option
					end

					local Option = Instance.new("Frame")
					local OptionButton = Instance.new("TextButton")
					local OptionText = Instance.new("TextLabel")
					local ChooseFrame = Instance.new("Frame")
					local UIStroke15 = Instance.new("UIStroke")
					local UICorner38 = Instance.new("UICorner")
					local UICorner37 = Instance.new("UICorner")

					Option.BackgroundTransparency = 1
					Option.Size = UDim2.new(1, 0, 0, 30)
					Option.Name = "Option"
					Option.Parent = ScrollSelect

					UICorner37.CornerRadius = UDim.new(0, 3)
					UICorner37.Parent = Option

					OptionButton.BackgroundTransparency = 1
					OptionButton.Size = UDim2.new(1, 0, 1, 0)
					OptionButton.Text = ""
					OptionButton.Name = "OptionButton"
					OptionButton.Parent = Option

					OptionText.Font = Enum.Font.GothamBold
					OptionText.Text = label
					OptionText.TextSize = 13
					OptionText.TextColor3 = Color3.fromRGB(230, 230, 230)
					OptionText.Position = UDim2.new(0, 8, 0, 8)
					OptionText.Size = UDim2.new(1, -100, 0, 13)
					OptionText.BackgroundTransparency = 1
					OptionText.TextXAlignment = Enum.TextXAlignment.Left
					OptionText.Name = "OptionText"
					OptionText.Parent = Option

					Option:SetAttribute("RealValue", value)

					ChooseFrame.AnchorPoint = Vector2.new(0, 0.5)
					ChooseFrame.BackgroundColor3 = GuiConfig.Color
					ChooseFrame.Position = UDim2.new(0, 2, 0.5, 0)
					ChooseFrame.Size = UDim2.new(0, 0, 0, 0)
					ChooseFrame.Name = "ChooseFrame"
					ChooseFrame.Parent = Option

					UIStroke15.Color = GuiConfig.Color
					UIStroke15.Thickness = 1.6
					UIStroke15.Transparency = 0.999
					UIStroke15.Parent = ChooseFrame
					UICorner38.Parent = ChooseFrame

					OptionButton.Activated:Connect(function()
						if DropdownConfig.Multi then
							DropdownFunc.Value = type(DropdownFunc.Value) == "table" and DropdownFunc.Value or {}
							if not table.find(DropdownFunc.Value, value) then
								table.insert(DropdownFunc.Value, value)
							else
								for i, v in pairs(DropdownFunc.Value) do
									if v == value then
										table.remove(DropdownFunc.Value, i)
										break
									end
								end
							end
						else
							DropdownFunc.Value = value
						end
						DropdownFunc:Set(DropdownFunc.Value)
					end)
				end

				function DropdownFunc:Set(Value)
					if DropdownConfig.Multi then
						DropdownFunc.Value = type(Value) == "table" and Value or {}
					else
						DropdownFunc.Value = (type(Value) == "table" and Value[1]) or Value
					end

					ConfigData[configKey] = DropdownFunc.Value

					local texts = {}
					for _, Drop in ipairs(ScrollSelect:GetChildren()) do
						if Drop.Name == "Option" and Drop:FindFirstChild("OptionText") then
							local v = Drop:GetAttribute("RealValue")
							local selected = DropdownConfig.Multi and table.find(DropdownFunc.Value, v)
								or DropdownFunc.Value == v

							if selected then
								TweenService
									:Create(Drop.ChooseFrame, TweenInfo.new(0.2), { Size = UDim2.new(0, 1, 0, 12) })
									:Play()
								if Drop.ChooseFrame:FindFirstChild("UIStroke") then
									TweenService
										:Create(Drop.ChooseFrame.UIStroke, TweenInfo.new(0.2), { Transparency = 0 })
										:Play()
								end
								TweenService:Create(Drop, TweenInfo.new(0.2), { BackgroundTransparency = 0.935 }):Play()
								table.insert(texts, Drop.OptionText.Text)
							else
								TweenService
									:Create(Drop.ChooseFrame, TweenInfo.new(0.1), { Size = UDim2.new(0, 0, 0, 0) })
									:Play()
								if Drop.ChooseFrame:FindFirstChild("UIStroke") then
									TweenService
										:Create(Drop.ChooseFrame.UIStroke, TweenInfo.new(0.1), { Transparency = 0.999 })
										:Play()
								end
								TweenService:Create(Drop, TweenInfo.new(0.1), { BackgroundTransparency = 0.999 }):Play()
							end
						end
					end

					OptionSelecting.Text = (#texts == 0)
							and (DropdownConfig.Multi and "Select Options" or "Select Option")
						or table.concat(texts, ", ")

					if DropdownConfig.Callback then
						if DropdownConfig.Multi then
							DropdownConfig.Callback(DropdownFunc.Value)
						else
							local str = (DropdownFunc.Value ~= nil) and tostring(DropdownFunc.Value) or ""
							DropdownConfig.Callback(str)
						end
					end
				end

				function DropdownFunc:SetValue(val)
					self:Set(val)
				end

				function DropdownFunc:GetValue()
					return self.Value
				end

				function DropdownFunc:SetValues(newList, selecting)
					newList = newList or {}
					selecting = selecting or (DropdownConfig.Multi and {} or nil)
					DropdownFunc:Clear()
					for _, v in ipairs(newList) do
						DropdownFunc:AddOption(v)
					end
					DropdownFunc.Options = newList
					DropdownFunc:Set(selecting)
				end

				function DropdownFunc:Refresh(newList)
					newList = newList or {}
					DropdownFunc:Clear()
					for _, v in ipairs(newList) do
						DropdownFunc:AddOption(v)
					end
					DropdownFunc.Options = newList
					DropdownFunc:Set(DropdownConfig.Multi and {} or nil)
				end

				DropdownFunc:SetValues(DropdownFunc.Options, DropdownFunc.Value)

				CountItem = CountItem + 1
				CountDropdown = CountDropdown + 1
				Elements[configKey] = DropdownFunc
				return DropdownFunc
			end

			function Items:AddDivider()
				local Divider = Instance.new("Frame")
				Divider.Name = "Divider"
				Divider.Parent = SectionAdd
				Divider.AnchorPoint = Vector2.new(0.5, 0)
				Divider.Position = UDim2.new(0.5, 0, 0, 0)
				Divider.Size = UDim2.new(1, 0, 0, 2)
				Divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Divider.BackgroundTransparency = 0
				Divider.BorderSizePixel = 0
				Divider.LayoutOrder = CountItem

				local UIGradient = Instance.new("UIGradient")
				UIGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 20)),
					ColorSequenceKeypoint.new(0.5, GuiConfig.Color),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20)),
				})
				UIGradient.Parent = Divider

				local UICorner = Instance.new("UICorner")
				UICorner.CornerRadius = UDim.new(0, 2)
				UICorner.Parent = Divider

				CountItem = CountItem + 1
				return Divider
			end

			function Items:AddSubSection(title)
				title = title or "Sub Section"

				local SubSection = Instance.new("Frame")
				SubSection.Name = "SubSection"
				SubSection.Parent = SectionAdd
				SubSection.BackgroundTransparency = 1
				SubSection.Size = UDim2.new(1, 0, 0, 22)
				SubSection.LayoutOrder = CountItem

				local Background = Instance.new("Frame")
				Background.Parent = SubSection
				Background.Size = UDim2.new(1, 0, 1, 0)
				Background.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Background.BackgroundTransparency = 1
				Background.BorderSizePixel = 0
				Instance.new("UICorner", Background).CornerRadius = UDim.new(0, 6)

				local Label = Instance.new("TextLabel")
				Label.Parent = SubSection
				Label.AnchorPoint = Vector2.new(0, 0.5)
				Label.Position = UDim2.new(0, 10, 0.5, 0)
				Label.Size = UDim2.new(1, -20, 1, 0)
				Label.BackgroundTransparency = 1
				Label.Font = Enum.Font.GothamBold
				Label.Text = tostring(title)
				Label.TextColor3 = Color3.fromRGB(255, 30, 30)
				Label.TextSize = 13
				Label.TextXAlignment = Enum.TextXAlignment.Left

				CountItem = CountItem + 1
				return SubSection
			end

			function Items:AddConfigPanel()
				local selectedConfigName = CurrentConfigName or ""

				local StatusParagraph = Items:AddParagraph({
					Title = "Config Manager",
					Content = "Current: "
						.. (CurrentConfigName or "None")
						.. " | Autoload: "
						.. (GetAutoload() or "None"),
					Icon = "settings",
				})

				local ConfigNameInput = Items:AddInput({
					Title = "Config Name",
					Content = "Enter the name for your config",
					Placeholder = "e.g., Default, PVP, Farming",
					Default = CurrentConfigName or "",
					Callback = function(value)
						selectedConfigName = value
					end,
				})

				local configs = GetConfigList()
				local ConfigDropdown = Items:AddDropdown({
					Title = "Select Config",
					Content = "Choose from existing configs",
					Options = configs,
					Default = nil,
					Callback = function(selected)
						selectedConfigName = selected
						ConfigNameInput:Set(selected)
					end,
				})

				Items:AddButton({
					Title = "Save Config",
					SubTitle = "Load Config",
					Callback = function()
						if selectedConfigName ~= "" then
							if SaveConfigAs(selectedConfigName) then
								triplesixxx("Config saved: " .. selectedConfigName, 3, Color3.fromRGB(100, 255, 100))
								local newConfigs = GetConfigList()
								ConfigDropdown:SetValues(newConfigs)
								StatusParagraph:SetContent(
									"Current: " .. selectedConfigName .. " | Autoload: " .. (GetAutoload() or "None")
								)
							end
						else
							triplesixxx("Please enter a config name", 3, Color3.fromRGB(255, 100, 100))
						end
					end,
					SubCallback = function()
						if selectedConfigName ~= "" then
							if LoadConfig(selectedConfigName) then
								triplesixxx("Config loaded: " .. selectedConfigName, 3, Color3.fromRGB(100, 255, 100))
								StatusParagraph:SetContent(
									"Current: " .. selectedConfigName .. " | Autoload: " .. (GetAutoload() or "None")
								)
							else
								triplesixxx("Failed to load: " .. selectedConfigName, 3, Color3.fromRGB(255, 100, 100))
							end
						else
							triplesixxx("Please select a config", 3, Color3.fromRGB(255, 100, 100))
						end
					end,
				})

				Items:AddButton({
					Title = "Delete Config",
					SubTitle = "Set Autoload",
					Callback = function()
						if selectedConfigName ~= "" then
							task.wait(0.5)
							if DeleteConfig(selectedConfigName) then
								triplesixxx("Config deleted: " .. selectedConfigName, 3, Color3.fromRGB(255, 100, 100))
								selectedConfigName = ""
								ConfigNameInput:Set("")
								local newConfigs = GetConfigList()
								ConfigDropdown:Set(newConfigs)
								StatusParagraph:SetContent(
									"Current: "
										.. (CurrentConfigName or "None")
										.. " | Autoload: "
										.. (GetAutoload() or "None")
								)
							end
						else
							triplesixxx("Please select a config to delete", 3, Color3.fromRGB(255, 100, 100))
						end
					end,
					SubCallback = function()
						if selectedConfigName ~= "" then
							SetAutoload(selectedConfigName)
							triplesixxx("Autoload set to: " .. selectedConfigName, 3, Color3.fromRGB(100, 200, 255))
							StatusParagraph:SetContent(
								"Current: " .. (CurrentConfigName or "None") .. " | Autoload: " .. selectedConfigName
							)
						else
							triplesixxx("Please enter a config name", 3, Color3.fromRGB(255, 100, 100))
						end
					end,
				})

				Items:AddButton({
					Title = "Refresh List",
					SubTitle = "Clear Autoload",
					Callback = function()
						local newConfigs = GetConfigList()
						ConfigDropdown:Set(newConfigs)
						triplesixxx(
							"Config list refreshed (" .. #newConfigs .. " configs)",
							2,
							Color3.fromRGB(150, 150, 255)
						)
					end,
					SubCallback = function()
						ClearAutoload()
						triplesixxx("Autoload cleared", 3, Color3.fromRGB(200, 200, 100))
						StatusParagraph:SetContent("Current: " .. (CurrentConfigName or "None") .. " | Autoload: None")
					end,
				})

				Items:AddButton({
					Title = "Reset All Elements to Default",
					Callback = function()
						ResetElements()
						triplesixxx("All elements reset to default values", 3, Color3.fromRGB(255, 200, 100))
					end,
				})

				Items:AddButton({
					Title = "Export Config",
					Callback = function()
						if not setclipboard then
							triplesixxx("Clipboard not supported", 3, Color3.fromRGB(255, 100, 100))
							return
						end

						ConfigData._version = CURRENT_VERSION
						local json = HttpService:JSONEncode(ConfigData)

						setclipboard(json)
						triplesixxx("Config copied to clipboard", 3, Color3.fromRGB(100, 255, 100))
					end,
				})

				Items:AddSubSection("Load From External")

				Items:AddInput({
					Title = "Input External Config",
					Content = "Paste raw JSON config here",
					Placeholder = '{ "Toggle_AutoFish": true }',
				})

				Items:AddButton({
					Title = "Import Config",
					Callback = function()
						local input = Elements["Input_Input External Config"]
						local json = input and input.Value

						if not json or json == "" then
							triplesixxx("External config JSON kosong", 3, Color3.fromRGB(255, 100, 100))
							return
						end

						ResetElements()

						local ok, err = pcall(function()
							LoadExternalConfigFromJSON(json)
						end)

						if ok then
							triplesixxx("External config loaded successfully", 3, Color3.fromRGB(100, 255, 100))
							StatusParagraph:SetContent(
								"Current: External JSON | Autoload: " .. (GetAutoload() or "None")
							)
						else
							warn(err)
							triplesixxx("Failed to load external JSON", 3, Color3.fromRGB(255, 100, 100))
						end
					end,
				})

				return {
					UpdateStatus = function()
						StatusParagraph:SetContent(
							"Current: " .. (CurrentConfigName or "None") .. " | Autoload: " .. (GetAutoload() or "None")
						)
					end,
					RefreshList = function()
						local newConfigs = GetConfigList()
						ConfigDropdown:Set(newConfigs)
					end,
				}
			end

			CountSection = CountSection + 1
			return Items
		end

		CountTab = CountTab + 1
		local safeName = TabConfig.Name:gsub("%s+", "_")
		_G[safeName] = Sections
		return Sections
	end

	return Tabs
end

return Triplesixxx
