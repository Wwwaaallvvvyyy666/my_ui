local Triplesixxx = loadstring(game:HttpGet("https://raw.githubusercontent.com/Wwwaaallvvvyyy666/my_ui/refs/heads/main/triplesixxx_ui.lua"))()

local Window = Triplesixxx:Window({
	Title = "Triplesixxx Sample",
	Footer = "by Triplesixxx",
	Color = Color3.fromRGB(255, 0, 0),
	Version = 1,
	["Tab Width"] = 120,
	TitleWalking = true,
	ToggleKey = Enum.KeyCode.G,
})

local MainTab = Window:AddTab({ Name = "Main Features", Icon = "menu" })
local UITab = Window:AddTab({ Name = "UI Elements" })
local ConfigTab = Window:AddTab({ Name = "Configurations" })

local PlayerSection = MainTab:AddSection("Player Settings")

PlayerSection:AddParagraph({
	Title = "Player Info",
	Content = "Use the controls below to change your character settings.",
	Icon = "user",
})

PlayerSection:AddSlider({
	Title = "Walk Speed",
	Min = 16,
	Max = 100,
	Increment = 1,
	Default = 16,
	Callback = function(value)
		local plr = game:GetService("Players").LocalPlayer
		if plr and plr.Character and plr.Character:FindFirstChild("Humanoid") then
			plr.Character.Humanoid.WalkSpeed = value
		end
	end,
})

PlayerSection:AddSlider({
	Title = "Jump Power",
	Min = 50,
	Max = 200,
	Increment = 1,
	Default = 50,
	Callback = function(value)
		local plr = game:GetService("Players").LocalPlayer
		if plr and plr.Character and plr.Character:FindFirstChild("Humanoid") then
			plr.Character.Humanoid.JumpPower = value
		end
	end,
})

PlayerSection:AddToggle({
	Title = "Infinite Health",
	Default = false,
	Callback = function(state)
		if state then
			AddNotify("Infinite Health enabled", 3, Color3.fromRGB(100, 255, 100), "Infinite Health", "Enabled", "alert")
		else
			AddNotify("Infinite Health disabled", 3, Color3.fromRGB(255, 100, 100), "Infinite Health", "Disabled", "alert")
		end
	end,
})

PlayerSection:AddInput({
	Title = "Player Name",
	Default = "",
	Callback = function(text)
		AddNotify("Target set to: " .. text, 3, Color3.fromRGB(100, 200, 255), "Target", "Player", "user")
	end,
})

PlayerSection:AddButton({
	Title = "Heal Player",
	SubTitle = "Reset Stats",
	Callback = function()
		local plr = game:GetService("Players").LocalPlayer
		if plr and plr.Character and plr.Character:FindFirstChild("Humanoid") then
			plr.Character.Humanoid.Health = plr.Character.Humanoid.MaxHealth
			Triplesixxx:MakeNotify({
				Title = "Heal Action",
				Description = "Success",
				Content = "Player has been fully healed!",
				Icon = "stat",
				Time = 0.5,
				Delay = 3,
				Color = Color3.fromRGB(50, 255, 50),
			})
		else
			AddNotify("Character/Humanoid not found!", 3, Color3.fromRGB(255, 0, 0), "Heal Action", "Failed", "alert")
		end
	end,
	SubCallback = function()
		local plr = game:GetService("Players").LocalPlayer
		if plr and plr.Character and plr.Character:FindFirstChild("Humanoid") then
			plr.Character.Humanoid.WalkSpeed = 16
			plr.Character.Humanoid.JumpPower = 50
			AddNotify("Stats reset to default", 3, Color3.fromRGB(100, 200, 255), "Reset Stats", "Success", "loop")
		end
	end,
})

local ElementSection = UITab:AddSection("Various Elements")

ElementSection:AddSubSection("Information")

ElementSection:AddParagraph({
	Title = "Welcome to Triplesixxx GUI",
	Content = "This paragraph uses a named Icon from the Icons table.",
	Icon = "idea",
})

ElementSection:AddParagraph({
	Title = "Direct Asset Icon",
	Content = "You can also pass an rbxassetid directly into Icon.",
	Icon = "rbxassetid://6031280882",
})

ElementSection:AddDivider()

ElementSection:AddPanel({
	Type = "Triplesixxx",
	Title = "Join our Discord",
	Content = "Click here to join the community!",
})

ElementSection:AddSubSection("Inputs & Selectors")

ElementSection:AddInput({
	Title = "Set Target",
	Default = "",
	Callback = function(text)
		AddNotify("Target set to: " .. text, 3, Color3.fromRGB(255, 30, 30), "Target", "Selected", "crosshair")
	end,
})

ElementSection:AddDropdown({
	Title = "Select Mode",
	Options = { "Normal", "Fast", "Slow" },
	Default = "Normal",
	Callback = function(selected)
		AddNotify("Mode selected: " .. tostring(selected), 3, Color3.fromRGB(255, 30, 30), "Mode", "Selected", "gamepad")
	end,
})

ElementSection:AddDropdown({
	Title = "Select Features",
	Multi = true,
	Options = { "Aimbot", "ESP", "Fly", "Speed" },
	Default = {},
	Callback = function(selected)
		AddNotify("Selected: " .. table.concat(selected, ", "), 3, Color3.fromRGB(255, 30, 30), "Features", "Selected", "sword")
	end,
})

ElementSection:AddSubSection("Overlay & Notify")

ElementSection:AddButton({
	Title = "Create Overlay",
	Callback = function()
		local Overlay = Triplesixxx:MakeOverlay({
			Content = "Triplesixxx Overlay Active",
			Position = UDim2.new(0, 20, 0, 20),
		})
		task.delay(5, function()
			Overlay:Destroy()
		end)
	end,
})

ElementSection:AddButton({
	Title = "Test Notification",
	Callback = function()
		AddNotify("Notification system is working fine!", 4, Color3.fromRGB(255, 30, 30), "Test Notify", "Info", "idea")
	end,
})

ElementSection:AddButton({
	Title = "Test Notification With Asset Icon",
	Callback = function()
		AddNotify("Icon can also be a raw rbxassetid.", 4, Color3.fromRGB(255, 30, 30), "Test Notify", "Info", "rbxassetid://107005941750079")
	end,
})

local ConfigSection = ConfigTab:AddSection("Config Manager")

ConfigSection:AddParagraph({
	Title = "Config Manager",
	Content = "Save, load, delete, and autoload your configurations here.",
	Icon = "settings",
})

ConfigSection:AddConfigPanel()

Triplesixxx:MakeNotify({
	Title = "Script Loaded!",
	Description = "Welcome to Triplesixxx",
	Content = "Script is running successfully with all UI features loaded.",
	Icon = "start",
	Time = 0.5,
	Delay = 5,
	Color = Color3.fromRGB(255, 30, 30),
})
