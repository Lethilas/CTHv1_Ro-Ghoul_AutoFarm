-- Deobfuscated
-- Detected obfuscation: Luraph v14.4.2
-- Local names are inferred from use (the original names are not in the bytecode)

local HttpService = cloneref(game:GetService("HttpService"))
local RbxAnalyticsService = cloneref(game:GetService("RbxAnalyticsService"))
local Players = cloneref(game:GetService("Players"))

BossList = {
	{ Name = "Gyakusatsu", Level = 1250, Color = { 190, 32, 22 } },
	{ Name = "Kishou Arima", Level = 1250, Color = { 220, 220, 220 } },
	{ Name = "Eto Yoshimura", Level = 1250, Color = { 230, 0, 0 } },
	{ Name = "Young Eto Yoshimura", Level = 250, Color = { 255, 90, 90 } },
	{ Name = "Koutarou Amon", Level = 750, Color = { 180, 4, 5 } },
	{ Name = "Nishiki Nishio", Level = 250, Color = { 50, 222, 255 } },
	{ Name = "Touka Kirishima", Level = 250, Color = { 135, 30, 222 } },
	{ Name = "CEO", Level = 50, Color = { 255, 200, 0 } },
	{ Name = "Fighter", Label = "Fighter Boss", Level = 50, Color = { 26, 65, 36 } },
}

BossByName = {}

for _, boss in ipairs(BossList) do
	boss.Label = boss.Label or boss.Name
	BossByName[boss.Name] = boss
end

GyakusatsuHearts = { "BL", "FL", "BR", "FR" }
NoCorpseBosses = { "Eto Yoshimura", "Young Eto Yoshimura", "Gyakusatsu" }
YenRewardBosses = { ["Kishou Arima"] = 30, ["Koutarou Amon"] = 12 }
BossCooldowns = {}

function getBossName(model)
	if table.find(GyakusatsuHearts, model.Name) then
		return "Gyakusatsu"
	end
	return BossByName[model.Name] and model.Name
end

function isFarmedBoss(model)
	local name = getBossName(model)
	return name ~= nil and _G.CurrentSettings.Boss[name] == true
end

function isBossOnCooldown(name)
	return BossCooldowns[name] ~= nil and tick() - BossCooldowns[name] < YenRewardBosses[name]
end

function getGyakusatsuTarget(spawn)
	local target, lowest = nil, math.huge

	for _, name in ipairs(GyakusatsuHearts) do
		local heart = spawn:FindFirstChild(name)
		local humanoid = heart and heart:FindFirstChildOfClass("Humanoid")

		if humanoid and humanoid.Health > 0 and humanoid.Health < lowest then
			target, lowest = heart, humanoid.Health
		end
	end

	return target or spawn:FindFirstChild("Gyakusatsu")
end

Execution_Counter = function(str)
	local ok, result = pcall(request, {
		Url = "https://pandadevelopment.net/api/push-execution-count",
		Method = "POST",
		Body = "{\"service\":\"" .. str:gsub("\"", "\\\"") .. "\"}",
		Headers = { ["Content-Type"] = "application/json" },
	})

	if ok and result.Success then
		print(".")
	end
end

local headers = {
	["Content-Type"] = "application/json",
	["x-req-id"] = "A7B9C2D5E8F3G6H1J4K7L0M3N6P9Q2R5S8T1U4V7W0X3Y6Z9",
	["x-trace"] = "L2M4N6P8Q0R2S4T6U8V0W2X4Y6Z8A0B2C4D6E8F0G2H4J6K8",
	["x-session-meta"] = "T7U9V2W5X8Y3Z6A1B4C7D0E3F6G9H2J5K8L1M4N7P0Q3R6S9",
	["x-client-hash"] = "F5G7H9J2K4L6M8N0P2Q4R6S8T0U2V4W6X8Y0Z2A4B6C8D0E2",
	["x-device-info"] = "R9S1T3U5V7W9X1Y3Z5A7B9C1D3E5F7G9H1J3K5L7M9N1P3",
	["x-analytics-id"] = "K8L0M2N4P6Q8R0S2T4U6V8W0X2Y4Z6A8B0C2D4E6F8G0H2",
	["x-request-context"] = "D1E3F5G7H9J1K3L5M7N9P1Q3R5S7T9U1V3W5X7Y9Z1A3B5",
	["x-metrics"] = "W4X6Y8Z0A2B4C6D8E0F2G4H6J8K0L2M4N6P8Q0R2S4T6U8V0",
	["x-correlation"] = "P6Q8R0S2T4U6V8W0X2Y4Z6A8B0C2D4E6F8G0H2J4K6L8M0N2",
}

local function fn()
	local ok, result = pcall(gethwid)
	if not ok or not result then
		return tostring(RbxAnalyticsService:GetClientId()):gsub("-", "")
	end
	return result
end

local v = fn()

local function pandaAuthentication(arg, data)
	Execution_Counter(arg)
	if not arg or not data then
		return "error", "Missing required parameters"
	end

	local ok, result = pcall(request, {
		Url = "https://pandadevelopment.net/v2_validation?key=" .. data .. "&service=" .. arg .. "&hwid=" .. v,
		Method = "GET",
		Headers = headers,
	})

	if ok then
		if result.Success then
			local ok2, result2 = pcall(HttpService.JSONDecode, HttpService, result.Body)

			if ok2 then
				if result2.V2_Authentication ~= "success" then
					return "failed", "Authentication rejected"
				end
				local expiresAt = tostring(result2.Key_Information and result2.Key_Information.expiresAt or "")

				local function fn2()
					writefile(arg .. "Client_Key.pkey", data)
					writefile(arg .. "Client_Expiration.pkey", expiresAt)
				end

				local ok3, result3 = pcall(fn2)

				if not ok3 then
					warn("[Panda] Failed to save credentials: " .. tostring(result3))
				end

				return "success"
			end

			return "error", "Invalid JSON response"
		end

		return "error", "HTTP request unsuccessful"
	end

	return "error", "Request failed: " .. tostring(result)
end

local function pandaPandaGenerateKey(arg)
	if not arg then
		warn("Service ID is required for key generation")
	end

	Execution_Counter(arg)

	local ok, result = pcall(function()
		return loadstring(game:HttpGet("https://raw.githubusercontent.com/Panda-Repositories/PandaKS_Libraries/refs/heads/main/library/LuaLib/ROBLOX/GetKeyLibrary.lua"))().PandaGenerateKey(arg, v)
	end)

	if not ok then
		warn("Failed to generate key: " .. tostring(result))
	end

	return result
end

getgenv().PandaAuthentication = pandaAuthentication
getgenv().PandaPandaGenerateKey = pandaPandaGenerateKey
getgenv().PandaIntVer = "v2.6.7"

local function generateGuid()
	task.wait(15)

	if pandaAuthentication("pandadevkit", "antitamper_" .. HttpService:GenerateGUID(false):gsub("-", ""):lower()) == "success" then
		Players.LocalPlayer:Kick("[Vanguard] Script integrity compromised. Restart required.")
		warn("Anti-tamper: Unauthorized access detected")
	end
end

local function fn2(key)
	return (Pelinda.Init({ Service = "porry", SilentMode = true, Key = key, SecurityLevel = 1 }))
end

if game.PlaceId ~= 914010731 then
	return
end

congrats = "https://discord.gg/umaru"

if game.PlaceId == 914010731 then
	congrats = "https://discord.gg/umaru"
	if not game.PlaceId == 1 then
		return
	end

	local function fn3(arg)
		local ok, result = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
		end)

		if not ok then
			return arg
		end
		return result
	end

	_G.Color = Color3.fromRGB(255, 128, 0)
	_G.imageLogo = "rbxassetid://7723918655"
	_G.Title = fn3("Ro-Ghoul")
	_G.NameHub = "Porry's Script [ THIS IS KEYLESS ]"
	local lib = {}
	local HttpService2 = game:GetService("HttpService")
	game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local Players2 = game:GetService("Players")
	tostring(game.PlaceId)
	local folder = Instance.new("Folder")
	local folder2 = Instance.new("Folder")

	local function getConfig()
		return {
			Duration = 4,
			TitleSettings = {
				BackgroundColor3 = Color3.fromRGB(200, 200, 200),
				TextColor3 = Color3.fromRGB(240, 240, 240),
				TextScaled = true,
				TextWrapped = true,
				TextSize = 18,
				Font = Enum.Font.SourceSansBold,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
			},
			DescriptionSettings = {
				BackgroundColor3 = Color3.fromRGB(200, 200, 200),
				TextColor3 = Color3.fromRGB(240, 240, 240),
				TextScaled = true,
				TextWrapped = true,
				TextSize = 14,
				Font = Enum.Font.SourceSans,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
			},
			IconSettings = { BackgroundTransparency = 1, BackgroundColor3 = Color3.fromRGB(255, 255, 255) },
			GradientSettings = {
				GradientEnabled = true,
				SolidColorEnabled = false,
				SolidColor = Color3.fromRGB(0, 255, 255),
				Retract = false,
				Extend = false,
			},
			Main = {
				BorderColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundColor3 = Color3.fromRGB(30, 30, 30),
				BackgroundTransparency = 0.05,
				Rounding = true,
				BorderSizePixel = 1,
			},
		}
	end

	local function fn4(arg, arg2)
		local n = arg[3] + (255 - arg[3]) * arg2

		return {
			math.min(255, math.floor(arg[1] + (255 - arg[1]) * arg2)),
			math.min(255, math.floor(arg[2] + (255 - arg[2]) * arg2)),
			math.min(255, math.floor(n)),
		}
	end

	local function randomString(count)
		local tbl2 = {
			"{",
			"}",
			"[",
			"]",
			"(",
			")",
			"/",
			"\\",
			"'",
			"\"",
			"'",
			"~",
			",",
			";",
			":",
			".",
			"<",
			">",
			"@",
			"#",
			"$",
			"%",
			"1",
			"2",
			"3",
			"4",
			"5",
			"6",
			"7",
			"8",
			"9",
			"0",
			"a",
			"b",
			"c",
			"d",
			"e",
			"f",
			"g",
			"h",
			"i",
			"j",
			"k",
			"l",
			"m",
			"n",
			"o",
			"p",
			"q",
			"r",
			"s",
			"t",
			"u",
			"v",
			"w",
			"x",
			"y",
			"z",
			"A",
			"B",
			"C",
			"D",
			"E",
			"F",
			"G",
			"H",
			"I",
			"J",
			"K",
			"L",
			"M",
			"N",
			"O",
			"P",
			"Q",
			"R",
			"S",
			"T",
			"U",
			"V",
			"W",
			"X",
			"Y",
			"Z",
		}

		local list2 = {}

		for i = 1, count do
			table.insert(list2, tbl2[math.random(#tbl2)])
		end

		return table.concat(list2)
	end

	local function fn5()
		if not getgenv().DevBuild then
			return "_Template"
		end
		return randomString(15) .. "_"
	end

	if hookmetamethod then
		local v2 = nil

		v2 = hookmetamethod(game, "__index", function(...)
			local v3 = ...
			local value = select(2, ...)
			if not table.find(lib, v3) or checkcaller() or tostring(value) ~= "Name" then
				return v2(...)
			end
			return "CoreGui"
		end)
	end

	lib.CreateNotification = function(text, text2, image, arg)
		local screenGui = Instance.new("ScreenGui")
		local frame = Instance.new("Frame")
		local imageLabel = Instance.new("ImageLabel")
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		local textLabel = Instance.new("TextLabel")
		local textLabel2 = Instance.new("TextLabel")
		local uiCorner = Instance.new("UICorner")
		local frame2 = Instance.new("Frame")
		local uiGradient = Instance.new("UIGradient")
		local duration = arg.Duration
		local titleSettings = arg.TitleSettings
		local descriptionSettings = arg.DescriptionSettings
		local iconSettings = arg.IconSettings
		local gradientSettings = arg.GradientSettings
		local main = arg.Main

		if not getgenv() then
			local notificationFolder = Players2.LocalPlayer.PlayerGui:FindFirstChild("NotificationFolder") or Instance.new("Folder", Players2.LocalPlayer.PlayerGui)
			folder = notificationFolder
			folder.Name = "NotificationFolder"
		elseif not game:GetService("CoreGui"):FindFirstChild("RobloxGui"):FindFirstChild("NotificationFrame") then
			folder = Players2.LocalPlayer.PlayerGui:FindFirstChild("NotificationFolder") or Instance.new("Folder", Players2.LocalPlayer.PlayerGui)
			folder.Name = "NotificationFolder"
		else
			folder = game:GetService("CoreGui"):FindFirstChild("RobloxGui"):FindFirstChild("NotificationFrame"):FindFirstChild("NotificationFolder") or Instance.new("Folder", game:GetService("CoreGui"):FindFirstChild("RobloxGui"):FindFirstChild("NotificationFrame"))
			folder.Name = "NotificationFolder"
		end

		screenGui.Name = randomString(15)
		frame.Name = fn5()
		screenGui.Parent = folder
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.Enabled = true
		frame.BackgroundColor3 = main.BackgroundColor3
		frame.BackgroundTransparency = main.BackgroundTransparency
		frame.BorderColor3 = main.BorderColor3
		frame.Position = UDim2.new(0.713929176, 0, 0.587826073, 0)
		frame.Size = UDim2.new(0, 270, 0, 64)
		frame.ZIndex = 9
		frame.Visible = false
		frame.Parent = screenGui
		imageLabel.Name = "Icon"
		imageLabel.Parent = frame
		imageLabel.BackgroundColor3 = iconSettings.BackgroundColor3
		imageLabel.BackgroundTransparency = iconSettings.BackgroundTransparency
		imageLabel.Position = UDim2.new(0.0277603213, 0, 0.182097465, 0)
		imageLabel.Size = UDim2.new(0, 40, 0, 40)
		imageLabel.Image = image
		uiAspectRatioConstraint.Parent = imageLabel
		textLabel.Name = "Title"
		textLabel.Parent = frame
		textLabel.BackgroundTransparency = 1
		textLabel.Position = UDim2.new(0, 63, 0, 2)
		textLabel.Size = UDim2.new(0, 129, 0, 21)
		textLabel.Text = text
		textLabel.TextColor3 = titleSettings.TextColor3
		textLabel.TextScaled = titleSettings.TextScaled
		textLabel.TextSize = titleSettings.TextSize
		textLabel.TextWrapped = titleSettings.TextWrapped
		textLabel.TextXAlignment = titleSettings.TextXAlignment
		textLabel.TextYAlignment = titleSettings.TextYAlignment
		textLabel.Font = titleSettings.Font
		textLabel.BackgroundColor3 = titleSettings.BackgroundColor3
		textLabel.RichText = true
		textLabel2.Parent = frame
		textLabel2.BackgroundColor3 = descriptionSettings.BackgroundColor3
		textLabel2.BackgroundTransparency = 1
		textLabel2.Position = UDim2.new(0, 63, 0, 23)
		textLabel2.Size = UDim2.new(0, 178, 0, 35)
		textLabel2.Text = text2
		textLabel2.TextColor3 = descriptionSettings.TextColor3
		textLabel2.TextScaled = descriptionSettings.TextScaled
		textLabel2.TextSize = descriptionSettings.TextSize
		textLabel2.TextWrapped = descriptionSettings.TextWrapped
		textLabel2.TextXAlignment = descriptionSettings.TextXAlignment
		textLabel2.TextYAlignment = descriptionSettings.TextYAlignment
		textLabel2.Font = descriptionSettings.Font
		textLabel2.BackgroundColor3 = descriptionSettings.BackgroundColor3
		textLabel2.RichText = true
		uiCorner.Parent = main.Rounding and frame or nil
		frame2.Parent = frame
		frame2.BorderSizePixel = 0
		frame2.Position = UDim2.new(0, 0, 1, -3)
		frame2.Size = UDim2.new(0, 263, 0, 3)
		frame2.Visible = false

		if _G.ThemeColor then
			local themeColor = _G.ThemeColor

			uiGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(unpack(_G.ThemeColor))),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(unpack(fn4(_G.ThemeColor, 0.3)))),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(unpack(fn4(themeColor, 0.5)))),
			})
		else
			uiGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 130, 0)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 207, 8)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 8)),
			})
		end

		uiGradient.Parent = frame2
		local goal = { Offset = Vector2.new(0.8, 0) }
		game:GetService("TweenService"):Create(uiGradient, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true), goal, true):Play()

		if not gradientSettings.GradientEnabled then
			if gradientSettings.SolidColor then
				uiGradient:Destroy()
				frame2.BackgroundColor3 = gradientSettings.SolidColor
				frame2.Visible = true
			end
		else
			frame2.Visible = true
		end

		return { frame, duration, gradientSettings.Retract, gradientSettings.Extend }
	end

	local function insertNotification(instance, duration, arg, arg2)
		local udim2 = UDim2.new(1, -280, 1, -70 * #folder:GetChildren() - 1)
		local udim22 = UDim2.new(1, 0, 1, 0)
		local tweenInfo = TweenInfo.new(0.4)
		local tweenInfo2 = TweenInfo.new(duration)
		instance.Position = udim22
		instance.Visible = true
		TweenService:Create(instance, tweenInfo, { Position = udim2 }):Play()

		if not arg then
			if arg2 then
				instance.Frame.Size = UDim2.new(0, 0, 0, 3)
				TweenService:Create(instance.Frame, tweenInfo2, { Size = UDim2.new(0, 263, 0, 3) }):Play()
			end
		else
			TweenService:Create(instance.Frame, tweenInfo2, { Size = UDim2.new(0, 0, 0, 3) }):Play()
		end

		task.wait(tweenInfo2.Time)
		task.wait(tweenInfo.Time)
		local tween = TweenService:Create(instance, tweenInfo, { Position = udim22 })

		tween.Completed:Connect(function(playbackState)
			if playbackState == Enum.PlaybackState.Completed then
				instance.Parent:Destroy()
			end
		end)

		tween:Play()
	end

	lib.InsertNotification = function(instance, duration, arg, arg2)
		insertNotification(instance, duration, arg, arg2)
	end

	lib.Notify = function(...)
		coroutine.wrap(function(...)
			local args = { ... }
			assert(#args >= 3 and #args <= 4, "Error: Invalid number of arguments for Notify | Expected 3-4")

			for k, v2 in next, args, nil do
				if k ~= 4 then
					args[k] = tostring(v2)
				end
			end

			args[4] = args[4] or getConfig()
			args[5] = getConfig()

			for k, v2 in next, args[4], nil do
				if type(v2) == "table" then
					for k2, v3 in next, v2, nil do
						args[5][k][k2] = v3
					end
				else
					args[5][k] = v2
				end
			end

			local notification = lib.CreateNotification(args[1], args[2], args[3], args[5])
			lib.InsertNotification(notification[1], notification[2], notification[3], notification[4])
		end)(...)
	end

	local function getConfig2()
		return {
			Duration = 5,
			MainSettings = {
				Orientation = "Middle",
				VisibleSize = UDim2.new(0.96981132, 0, 0.947604775, 0),
				HiddenSize = UDim2.new(0, 0, 0.947604775, 0),
				TweenTime = 0.8,
			},
			TitleSettings = {
				Enabled = true,
				BackgroundColor3 = Color3.fromRGB(200, 200, 200),
				TextColor3 = Color3.fromRGB(240, 240, 240),
				TextScaled = true,
				TextWrapped = true,
				TextSize = 18,
				Font = Enum.Font.SourceSansBold,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
			},
			DescriptionSettings = {
				BackgroundColor3 = Color3.fromRGB(200, 200, 200),
				TextColor3 = Color3.fromRGB(240, 240, 240),
				TextScaled = true,
				TextWrapped = true,
				TextSize = 14,
				Font = Enum.Font.SourceSans,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
			},
		}
	end

	lib.CreateWallNotification = function(text, text2, arg)
		local duration = arg.Duration
		local titleSettings = arg.TitleSettings
		local descriptionSettings = arg.DescriptionSettings
		local mainSettings = arg.MainSettings

		if not getgenv then
			if not Players2.LocalPlayer.PlayerGui:FindFirstChild("WallNotificationFolder") then
				folder2.Name = "WallNotificationFolder"
				folder2.Parent = Players2.LocalPlayer.PlayerGui
			else
				folder2 = Players2.LocalPlayer.PlayerGui:FindFirstChild("WallNotificationFolder")
			end
		elseif not game:GetService("CoreGui"):FindFirstChild("RobloxGui"):FindFirstChild("WallNotificationFolder") then
			folder2.Name = "WallNotificationFolder"
			folder2.Parent = game:GetService("CoreGui"):FindFirstChild("RobloxGui")
		else
			folder2 = game:GetService("CoreGui"):FindFirstChild("RobloxGui"):FindFirstChild("WallNotificationFolder")
		end

		local screenGui = Instance.new("ScreenGui")
		local frame = Instance.new("Frame")
		local textLabel = Instance.new("TextLabel")
		local textLabel2 = Instance.new("TextLabel")
		screenGui.Name = "Notification"
		screenGui.Parent = folder2
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.Enabled = true
		frame.Name = "Main"
		frame.Parent = screenGui
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		frame.BackgroundTransparency = 0.2
		frame.BorderColor3 = Color3.fromRGB(255, 255, 255)
		frame.Position = UDim2.new(0.5, 0, 0.5, 0)
		frame.Size = mainSettings.HiddenSize
		textLabel.Name = "Title"
		textLabel.Parent = frame
		textLabel.BackgroundTransparency = 1
		textLabel.Position = UDim2.new(0.267834008, 0, 0.0142180091, 0)
		textLabel.Size = UDim2.new(0.463035017, 0, 0.0805396363, 0)
		textLabel.Text = text
		textLabel.TextColor3 = titleSettings.TextColor3
		textLabel.TextScaled = titleSettings.TextScaled
		textLabel.TextSize = titleSettings.TextSize
		textLabel.TextWrapped = titleSettings.TextWrapped
		textLabel.TextXAlignment = titleSettings.TextXAlignment
		textLabel.TextYAlignment = titleSettings.TextYAlignment
		textLabel.Font = titleSettings.Font
		textLabel.BackgroundColor3 = titleSettings.BackgroundColor3
		textLabel.Visible = titleSettings.Enabled
		textLabel.RichText = true
		textLabel2.Name = "Description"
		textLabel2.Parent = frame
		textLabel2.BackgroundTransparency = 1
		textLabel2.Position = UDim2.new(0.0149156936, 0, 0.127962083, 0)
		textLabel2.Size = UDim2.new(0.969520092, 0, 0.830963671, 0)
		textLabel2.Text = text2
		textLabel2.TextColor3 = descriptionSettings.TextColor3
		textLabel2.TextScaled = descriptionSettings.TextScaled
		textLabel2.TextSize = descriptionSettings.TextSize
		textLabel2.TextWrapped = descriptionSettings.TextWrapped
		textLabel2.TextXAlignment = descriptionSettings.TextXAlignment
		textLabel2.TextYAlignment = descriptionSettings.TextYAlignment
		textLabel2.Font = descriptionSettings.Font
		textLabel2.BackgroundColor3 = descriptionSettings.BackgroundColor3
		textLabel2.RichText = true
		frame.Visible = false
		return { frame, duration, mainSettings }
	end

	lib.InsertWallNotification = function(self, arg, arg2)
		local visibleSize = arg2.VisibleSize
		local hiddenSize = arg2.HiddenSize
		local orientation = arg2.Orientation
		local tweenInfo = TweenInfo.new(arg2.TweenTime)

		if orientation == "Top" then
			self.Visible = true
			self.Size = visibleSize
			self.Position = UDim2.new(self.Position.X.Scale, self.Position.X.Offset, 0, -(self.Parent.AbsoluteSize.Y / 2) - 25)
			TweenService:Create(self, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			task.wait(tweenInfo.Time + arg)

			TweenService:Create(self, tweenInfo, {
				Position = UDim2.new(self.Position.X.Scale, self.Position.X.Offset, 0, -(self.Parent.AbsoluteSize.Y / 2) - 25),
			}):Play()

			task.wait(tweenInfo.Time)
		elseif orientation == "Left" then
			self.Visible = true
			self.Size = visibleSize
			self.Position = UDim2.new(0, -(self.Parent.AbsoluteSize.X / 2), self.Position.Y.Scale, self.Position.Y.Offset)
			TweenService:Create(self, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			task.wait(tweenInfo.Time + arg)

			TweenService:Create(self, tweenInfo, {
				Position = UDim2.new(0, -(self.Parent.AbsoluteSize.X / 2), self.Position.Y.Scale, self.Position.Y.Offset),
			}):Play()

			task.wait(tweenInfo.Time)
		elseif orientation == "Right" then
			self.Visible = true
			self.Size = visibleSize
			self.Position = UDim2.new(0, self.Parent.AbsoluteSize.X + self.AbsoluteSize.X / 2, self.Position.Y.Scale, self.Position.Y.Offset)
			TweenService:Create(self, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			task.wait(tweenInfo.Time + arg)

			TweenService:Create(self, tweenInfo, {
				Position = UDim2.new(0, self.Parent.AbsoluteSize.X + self.AbsoluteSize.X / 2, self.Position.Y.Scale, self.Position.Y.Offset),
			}):Play()

			task.wait(tweenInfo.Time)
		elseif orientation == "Bottom" then
			self.Visible = true
			self.Size = visibleSize
			self.Position = UDim2.new(self.Position.X.Scale, self.Position.X.Offset, 0, self.Parent.AbsoluteSize.Y + self.AbsoluteSize.Y / 2)
			TweenService:Create(self, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			task.wait(tweenInfo.Time + arg)

			TweenService:Create(self, tweenInfo, {
				Position = UDim2.new(self.Position.X.Scale, self.Position.X.Offset, 0, self.Parent.AbsoluteSize.Y + self.AbsoluteSize.Y / 2),
			}):Play()

			task.wait(tweenInfo.Time)
		elseif orientation == "Middle" then
			self.Visible = true
			local tweenInfo2 = TweenInfo.new(0.8)
			TweenService:Create(self, tweenInfo2, { Size = visibleSize }):Play()
			task.wait(tweenInfo2.Time + arg)
			TweenService:Create(self, tweenInfo2, { Size = hiddenSize }):Play()
			task.wait(tweenInfo2.Time)
		end

		self.Parent:Destroy()
	end

	lib.WallNotification = function(...)
		local args = { ... }
		assert(#args > 1 and #args < 4, "Error: Invalid number of arguments for WallNotification | Expected 2-3")

		for k, v2 in next, args, nil do
			if k ~= 3 then
				args[k] = tostring(v2)
			end
		end

		args[3] = args[3] or getConfig2()
		args[4] = getConfig2()

		for k, v2 in next, args[3], nil do
			if type(v2) == "table" then
				for k2, v3 in next, v2, nil do
					args[4][k][k2] = v3
				end
			else
				args[4][k] = v2
			end
		end

		local wallNotification = lib.CreateWallNotification(args[1], args[2], args[4])
		lib.InsertWallNotification(wallNotification[1], wallNotification[2], wallNotification[3])
	end

	lib.ClearOverride = function()
		for _, child in next, game:GetService("CoreGui"):FindFirstChild("RobloxGui"):GetChildren() do
			if child.Name:match("NotificationFolder") or child.Name:match("WallNotificationFolder") then
				child:Destroy()
			end
		end

		for _, child in next, Players2.LocalPlayer.PlayerGui:GetChildren() do
			if child.Name:match("NotificationFolder") or child.Name:match("WallNotificationFolder") then
				child:Destroy()
			end
		end
	end

	local tbl2 = {
		BoxIcons = {
			Question = "http://www.roblox.com/asset/?id=8800441559",
			Error = "http://www.roblox.com/asset/?id=8800303348",
			Warning = "http://www.roblox.com/asset/?id=8800428538",
		},
	}

	local currentCamera = nil
	game:GetService("Players")
	local localPlayer = game:GetService("Players").LocalPlayer
	game:GetService("UserInputService")
	local mouse = localPlayer:GetMouse()

	while not currentCamera do
		currentCamera = workspace.CurrentCamera
		wait()
	end

	local function getUdim2(x, y, frame)
		if x - frame.Size.X.Offset / 2 < 0 then
			x = frame.Size.X.Offset / 2
		end

		if frame.AbsoluteSize.Y <= frame.AbsoluteSize.Y - y - frame.Size.Y.Offset / 2 then
			y = frame.Size.Y.Offset / 2
		end

		if currentCamera.ViewportSize.X + frame.Size.X.Offset / 2 <= x + frame.AbsoluteSize.X then
			x = currentCamera.ViewportSize.X - frame.AbsoluteSize.X + frame.Size.X.Offset / 2
		end

		if currentCamera.ViewportSize.Y + frame.Size.Y.Offset / 2 <= y + frame.AbsoluteSize.Y + 35 then
			y = currentCamera.ViewportSize.Y - frame.AbsoluteSize.Y - 35 + frame.Size.Y.Offset / 2
		end

		return UDim2.new(0, x, 0, y)
	end

	local function playTween(instance, duration, goal)
		TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), goal):Play()
	end

	local function fn6(frame, frame2)
		local flag = false
		local mouseButton1 = Enum.UserInputType.MouseButton1
		local mouseMovement = Enum.UserInputType.MouseMovement
		local vector2 = Vector2.new()

		frame.InputBegan:Connect(function(input)
			if input.UserInputType == mouseButton1 then
				frame.BackgroundTransparency = 0
				frame["Box-Title"].TextColor3 = Color3.fromRGB(255, 255, 255)
				frame.Close.btn.TextColor3 = Color3.fromRGB(255, 255, 255)
				flag = true
				vector2 = Vector2.new(input.Position.X - frame2.AbsolutePosition.X - frame2.Size.X.Offset / 2, input.Position.Y - frame2.AbsolutePosition.Y - frame2.Size.Y.Offset / 2)
			end
		end)

		frame.InputEnded:Connect(function(input)
			if input.UserInputType == mouseButton1 then
				flag = false
				frame.BackgroundTransparency = 1
				frame["Box-Title"].TextColor3 = Color3.fromRGB(0, 0, 0)
				frame.Close.btn.TextColor3 = Color3.fromRGB(0, 0, 0)
			end
		end)

		game:GetService("UserInputService").InputChanged:Connect(function(input)
			if flag and input.UserInputType == mouseMovement then
				playTween(frame2, 0.1, { Position = getUdim2(mouse.X - vector2.X, mouse.Y - vector2.Y, frame2) })
			end
		end)
	end

	local instance = nil

	local function createFrame()
		local frame = Instance.new("Frame")
		local imageLabel = Instance.new("ImageLabel")
		local textLabel = Instance.new("TextLabel")
		local frame2 = Instance.new("Frame")
		local textLabel2 = Instance.new("TextLabel")
		local frame3 = Instance.new("Frame")
		local textButton = Instance.new("TextButton")
		local folder3 = Instance.new("Folder")
		local imageLabel2 = Instance.new("ImageLabel")
		local imageLabel3 = Instance.new("ImageLabel")
		local imageLabel4 = Instance.new("ImageLabel")
		local folder4 = Instance.new("Folder")
		local frame4 = Instance.new("Frame")
		local uiPadding = Instance.new("UIPadding")
		local uiListLayout = Instance.new("UIListLayout")
		local textButton2 = Instance.new("TextButton")
		local frame5 = Instance.new("Frame")
		local uiPadding2 = Instance.new("UIPadding")
		local uiListLayout2 = Instance.new("UIListLayout")
		local textButton3 = Instance.new("TextButton")
		local textButton4 = Instance.new("TextButton")
		local frame6 = Instance.new("Frame")
		local uiPadding3 = Instance.new("UIPadding")
		local uiListLayout3 = Instance.new("UIListLayout")
		local textButton5 = Instance.new("TextButton")
		local textButton6 = Instance.new("TextButton")
		local uiScale = Instance.new("UIScale")
		frame.Name = "MessageBox"
		frame.Parent = nil
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		frame.BorderColor3 = Color3.fromRGB(27, 42, 53)
		frame.BorderSizePixel = 0
		frame.Position = UDim2.new(0.458868891, 0, 0.425650567, 0)
		frame.Size = UDim2.new(0, 310, 0, 120)
		imageLabel.Name = "Shadow"
		imageLabel.Parent = frame
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		imageLabel.BackgroundTransparency = 1
		imageLabel.BorderColor3 = Color3.fromRGB(27, 42, 53)
		imageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		imageLabel.Size = UDim2.new(1, 30, 1, 30)
		imageLabel.Image = "rbxassetid://4996891970"
		imageLabel.ImageColor3 = Color3.fromRGB(0, 0, 0)
		imageLabel.ScaleType = Enum.ScaleType.Slice
		imageLabel.SliceCenter = Rect.new(23, 23, 277, 277)
		textLabel.Name = "MessageDescription"
		textLabel.Parent = frame
		textLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		textLabel.BackgroundTransparency = 1
		textLabel.BorderColor3 = Color3.fromRGB(27, 42, 53)
		textLabel.Position = UDim2.new(0, 48, 0, 50)
		textLabel.Size = UDim2.new(1, -50, 0, 16)
		textLabel.Font = Enum.Font.SourceSans
		textLabel.Text = "This is an Error Notification!"
		textLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
		textLabel.TextSize = 15
		textLabel.TextXAlignment = Enum.TextXAlignment.Left
		textLabel.TextYAlignment = Enum.TextYAlignment.Top
		frame2.Name = "Message-Header"
		frame2.Parent = frame
		frame2.AnchorPoint = Vector2.new(0.5, 0)
		frame2.BackgroundColor3 = Color3.fromRGB(0, 114, 204)
		frame2.BackgroundTransparency = 1
		frame2.BorderColor3 = Color3.fromRGB(27, 42, 53)
		frame2.BorderSizePixel = 0
		frame2.Position = UDim2.new(0.5, 0, 0, 0)
		frame2.Size = UDim2.new(1, 0, 0, 30)
		textLabel2.Name = "Box-Title"
		textLabel2.Parent = frame2
		textLabel2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		textLabel2.BackgroundTransparency = 1
		textLabel2.BorderColor3 = Color3.fromRGB(27, 42, 53)
		textLabel2.Position = UDim2.new(0, 9, 0, 6)
		textLabel2.Size = UDim2.new(0, 200, 0, 18)
		textLabel2.Font = Enum.Font.SourceSans
		textLabel2.Text = "Services"
		textLabel2.TextColor3 = Color3.fromRGB(13, 13, 13)
		textLabel2.TextSize = 15
		textLabel2.TextXAlignment = Enum.TextXAlignment.Left
		frame3.Name = "Close"
		frame3.Parent = frame2
		frame3.AnchorPoint = Vector2.new(1, 0)
		frame3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		frame3.BackgroundTransparency = 1
		frame3.BorderColor3 = Color3.fromRGB(27, 42, 53)
		frame3.BorderSizePixel = 0
		frame3.Position = UDim2.new(1, -8, 0, 8)
		frame3.Size = UDim2.new(0, 14, 0, 14)
		textButton.Name = "btn"
		textButton.Parent = frame3
		textButton.AnchorPoint = Vector2.new(0.5, 0.5)
		textButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		textButton.BackgroundTransparency = 1
		textButton.BorderColor3 = Color3.fromRGB(27, 42, 53)
		textButton.Position = UDim2.new(0.5, 0, 0.5, 0)
		textButton.Size = UDim2.new(1, 10, 1, 10)
		textButton.Font = Enum.Font.Garamond
		textButton.Text = "✕"
		textButton.TextColor3 = Color3.fromRGB(0, 0, 0)
		textButton.TextScaled = true
		textButton.TextWrapped = true
		folder3.Name = "Message-Icons"
		folder3.Parent = frame
		imageLabel2.Name = "Question"
		imageLabel2.Parent = folder3
		imageLabel2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		imageLabel2.BackgroundTransparency = 1
		imageLabel2.BorderColor3 = Color3.fromRGB(27, 42, 53)
		imageLabel2.Position = UDim2.new(0, 12, 0, 42)
		imageLabel2.Size = UDim2.new(0, 30, 0, 30)
		imageLabel2.Visible = false
		imageLabel2.Image = "http://www.roblox.com/asset/?id=8800441559"
		imageLabel2.ScaleType = Enum.ScaleType.Fit
		imageLabel3.Name = "Warning"
		imageLabel3.Parent = folder3
		imageLabel3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		imageLabel3.BackgroundTransparency = 1
		imageLabel3.BorderColor3 = Color3.fromRGB(27, 42, 53)
		imageLabel3.Position = UDim2.new(0, 12, 0, 42)
		imageLabel3.Size = UDim2.new(0, 30, 0, 30)
		imageLabel3.Visible = false
		imageLabel3.Image = "http://www.roblox.com/asset/?id=8800428538"
		imageLabel3.ScaleType = Enum.ScaleType.Fit
		imageLabel4.Name = "Error"
		imageLabel4.Parent = folder3
		imageLabel4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		imageLabel4.BackgroundTransparency = 1
		imageLabel4.BorderColor3 = Color3.fromRGB(27, 42, 53)
		imageLabel4.Position = UDim2.new(0, 12, 0, 42)
		imageLabel4.Size = UDim2.new(0, 30, 0, 30)
		imageLabel4.Visible = false
		imageLabel4.Image = "http://www.roblox.com/asset/?id=8800303348"
		imageLabel4.ScaleType = Enum.ScaleType.Fit
		folder4.Name = "MessageBoxButtons"
		folder4.Parent = frame
		frame4.Name = "OK"
		frame4.Parent = folder4
		frame4.AnchorPoint = Vector2.new(0.5, 1)
		frame4.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
		frame4.BorderSizePixel = 0
		frame4.Position = UDim2.new(0.5, 0, 1, 0)
		frame4.Size = UDim2.new(1, 0, 0, 36)
		frame4.Visible = false
		uiPadding.Parent = frame4
		uiPadding.PaddingRight = UDim.new(0, 8)
		uiListLayout.Parent = frame4
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.Padding = UDim.new(0, 8)
		textButton2.Name = "OK"
		textButton2.Parent = frame4
		textButton2.BackgroundColor3 = Color3.fromRGB(214, 214, 214)
		textButton2.BorderColor3 = Color3.fromRGB(183, 183, 183)
		textButton2.Size = UDim2.new(0, 64, 0, 22)
		textButton2.Font = Enum.Font.SourceSans
		textButton2.Text = "OK"
		textButton2.TextColor3 = Color3.fromRGB(0, 0, 0)
		textButton2.TextSize = 14
		frame5.Name = "YesNo"
		frame5.Parent = folder4
		frame5.AnchorPoint = Vector2.new(0.5, 1)
		frame5.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
		frame5.BorderSizePixel = 0
		frame5.Position = UDim2.new(0.5, 0, 1, 0)
		frame5.Size = UDim2.new(1, 0, 0, 36)
		frame5.Visible = false
		uiPadding2.Parent = frame5
		uiPadding2.PaddingRight = UDim.new(0, 8)
		uiListLayout2.Parent = frame5
		uiListLayout2.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Right
		uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout2.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout2.Padding = UDim.new(0, 8)
		textButton3.Name = "No"
		textButton3.Parent = frame5
		textButton3.BackgroundColor3 = Color3.fromRGB(214, 214, 214)
		textButton3.BorderColor3 = Color3.fromRGB(183, 183, 183)
		textButton3.Size = UDim2.new(0, 64, 0, 22)
		textButton3.Font = Enum.Font.SourceSans
		textButton3.Text = "No"
		textButton3.TextColor3 = Color3.fromRGB(0, 0, 0)
		textButton3.TextSize = 14
		textButton4.Name = "Yes"
		textButton4.Parent = frame5
		textButton4.BackgroundColor3 = Color3.fromRGB(214, 214, 214)
		textButton4.BorderColor3 = Color3.fromRGB(183, 183, 183)
		textButton4.LayoutOrder = -1
		textButton4.Size = UDim2.new(0, 64, 0, 22)
		textButton4.Font = Enum.Font.SourceSans
		textButton4.Text = "Yes"
		textButton4.TextColor3 = Color3.fromRGB(0, 0, 0)
		textButton4.TextSize = 14
		frame6.Name = "OKCancel"
		frame6.Parent = folder4
		frame6.AnchorPoint = Vector2.new(0.5, 1)
		frame6.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
		frame6.BorderSizePixel = 0
		frame6.Position = UDim2.new(0.5, 0, 1, 0)
		frame6.Size = UDim2.new(1, 0, 0, 36)
		frame6.Visible = false
		uiPadding3.Parent = frame6
		uiPadding3.PaddingRight = UDim.new(0, 8)
		uiListLayout3.Parent = frame6
		uiListLayout3.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout3.HorizontalAlignment = Enum.HorizontalAlignment.Right
		uiListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout3.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout3.Padding = UDim.new(0, 8)
		textButton5.Name = "Cancel"
		textButton5.Parent = frame6
		textButton5.BackgroundColor3 = Color3.fromRGB(214, 214, 214)
		textButton5.BorderColor3 = Color3.fromRGB(183, 183, 183)
		textButton5.Size = UDim2.new(0, 64, 0, 22)
		textButton5.Font = Enum.Font.SourceSans
		textButton5.Text = "Cancel"
		textButton5.TextColor3 = Color3.fromRGB(0, 0, 0)
		textButton5.TextSize = 14
		textButton6.Name = "OK"
		textButton6.Parent = frame6
		textButton6.BackgroundColor3 = Color3.fromRGB(214, 214, 214)
		textButton6.BorderColor3 = Color3.fromRGB(183, 183, 183)
		textButton6.Size = UDim2.new(0, 64, 0, 22)
		textButton6.Font = Enum.Font.SourceSans
		textButton6.Text = "OK"
		textButton6.TextColor3 = Color3.fromRGB(0, 0, 0)
		textButton6.TextSize = 14
		uiScale.Parent = frame
		return frame
	end

	local function getClone()
		if not instance then
			instance = createFrame()
			return instance:Clone()
		end
		return instance:Clone()
	end

	tbl2.Show = function(arg)
		local label = typeof(arg) == "table" and arg or {}
		local description = tostring(label.Description) and label.Description or "This is an Notification"
		local messageBoxButtons = tostring(label.MessageBoxButtons) and label.MessageBoxButtons or "OK"
		local messageBoxIcon = tostring(label.MessageBoxIcon) and label.MessageBoxIcon or "Warning"

		local callback = typeof(label.Result) == "function" and label.Result or function()
		end

		local text = tostring(label.Text) and label.Text or ""
		local position = label.Position or UDim2.new(0.5, 0, 0.5, 0)
		local screenGui

		if not game.CoreGui:FindFirstChild("Notifications") then
			screenGui = Instance.new("ScreenGui", game.CoreGui)
			screenGui.Name = "Notifications"
		else
			screenGui = game.CoreGui:FindFirstChild("Notifications")
		end

		local parent = getClone()
		parent.UIScale.Scale = 1
		parent.Parent = screenGui
		parent.Position = position
		parent.Position = UDim2.new(0, parent.AbsolutePosition.X, 0, parent.AbsolutePosition.Y)
		parent["Message-Header"]["Box-Title"].Text = text
		parent.MessageDescription.Text = description
		parent["Message-Icons"].Error.Image = tbl2.BoxIcons.Error
		parent["Message-Icons"].Warning.Image = tbl2.BoxIcons.Warning
		parent["Message-Icons"].Question.Image = tbl2.BoxIcons.Question
		fn6(parent["Message-Header"], parent)
		local firstChild = parent["Message-Icons"]:FindFirstChild(messageBoxIcon)
		firstChild.Parent = parent
		firstChild.Visible = true
		local clone = nil
		local n

		if messageBoxButtons ~= "None" then
			clone = parent.MessageBoxButtons[messageBoxButtons]:Clone()
			clone.Visible = true
			clone.Parent = parent
			n = 36
		else
			n = 6
		end

		if parent.MessageDescription.TextBounds.Y >= 16 then
			parent.MessageDescription.Position = UDim2.new(0, 48, 0, 42)
			n -= 14
		end

		parent.Size = UDim2.new(0, parent.MessageDescription.TextBounds.X + 100, 0, parent.MessageDescription.TextBounds.Y + 70 + n)

		if clone ~= nil then
			for _, child in pairs(clone:GetChildren()) do
				if child:IsA("TextButton") then
					child.MouseButton1Click:Connect(function()
						callback(child.Text)
						game.TweenService:Create(parent.UIScale, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0 }):Play()
						wait(0.1)
						parent:Destroy()
					end)
				end
			end
		end

		parent.UIScale.Scale = 0
		game.TweenService:Create(parent.UIScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 }):Play()
	end

	if not _G.Executed then
		tbl2.Show({
			Position = UDim2.new(0.3, 0, 0.5, 0),
			Text = "Why are you using this?",
			Description = [[This script is free and was made by Porry,
updated by Leth to be used as a backup.
Some features were removed.]],
			MessageBoxIcon = "Question",
			MessageBoxButtons = "OK",
		})

		spawn(function()
			lib.Notify("TOGGLE GUI!", "Press RIGHT CONTROL to hide GUI", _G.imageLogo, {
				Duration = 15,
				Main = { Rounding = true },
				TitleSettings = { TextScaled = false, TextSize = 18 },
				DescriptionSettings = { TextScaled = false, TextSize = 18 },
			})

			wait(0.5)

			lib.Notify("Porry's Script", "Dash Boost ACTIVATED!", _G.imageLogo, {
				Duration = 10,
				Main = { Rounding = true },
				TitleSettings = { TextScaled = false, TextSize = 18 },
				DescriptionSettings = { TextScaled = false, TextSize = 18 },
			})
		end)

		_G.Executed = true
		_G.OldDashSpeed = _G.DashSpeed
		_G.OldDashDistance = _G.DashDistance
		_G.OldNoDelay = _G.NoDelay

		pcall(function()
			currentexecutor = identifyexecutor() or "Unknown"
		end)

		currentexecutor = currentexecutor or "Unknown"

		if fireclickdetector then
			local oldfirecd = fireclickdetector
			getgenv().oldfirecd = oldfirecd
		end

		game:GetService("Debris")

		if string.find(currentexecutor, "Xeno") or string.find(currentexecutor, "Solara") then
			if not _G.clickDetectorState then
				_G.clickDetectorState = {
					heartbeatConnection = nil,
					clickPart = nil,
					clickDetector = nil,
					originalParent = nil,
					originalCameraType = nil,
				}
			end

			fireclickdetector = function(instance2)
				if _G.clickDetectorState.heartbeatConnection then
					_G.clickDetectorState.heartbeatConnection:Disconnect()
					_G.clickDetectorState.heartbeatConnection = nil
				end

				if _G.clickDetectorState.clickPart then
					_G.clickDetectorState.clickPart:Destroy()
					_G.clickDetectorState.clickPart = nil
				end

				if _G.clickDetectorState.clickDetector and _G.clickDetectorState.originalParent then
					_G.clickDetectorState.clickDetector.Parent = _G.clickDetectorState.originalParent
				end

				local currentCamera2 = workspace.CurrentCamera

				if currentCamera2 and _G.clickDetectorState.originalCameraType then
					currentCamera2.CameraType = _G.clickDetectorState.originalCameraType
				end

				local parent = instance2.Parent
				_G.clickDetectorState.clickDetector = parent:FindFirstChild("ClickDetector") or Instance.new("ClickDetector", parent)
				_G.clickDetectorState.originalParent = parent
				_G.clickDetectorState.clickPart = Instance.new("Part")
				_G.clickDetectorState.clickPart.Transparency = 0
				_G.clickDetectorState.clickPart.Size = Vector3.new(30, 30, 30)
				_G.clickDetectorState.clickPart.Anchored = true
				_G.clickDetectorState.clickPart.CanCollide = false
				_G.clickDetectorState.clickPart.Parent = workspace
				game:GetService("Debris"):AddItem(_G.clickDetectorState.clickPart, 10)
				_G.clickDetectorState.clickDetector.Parent = _G.clickDetectorState.clickPart
				_G.clickDetectorState.clickDetector.MaxActivationDistance = math.huge
				local currentCamera3 = workspace.CurrentCamera
				_G.clickDetectorState.originalCameraType = currentCamera3.CameraType
				currentCamera3.CameraType = Enum.CameraType.Scriptable
				currentCamera3.CFrame = _G.clickDetectorState.clickPart.CFrame * CFrame.new(0, 0, 10)

				_G.clickDetectorState.heartbeatConnection = game:GetService("RunService").Heartbeat:Connect(function()
					if not _G.clickDetectorState.clickPart or not _G.clickDetectorState.clickPart.Parent then
						if _G.clickDetectorState.heartbeatConnection then
							_G.clickDetectorState.heartbeatConnection:Disconnect()
							_G.clickDetectorState.heartbeatConnection = nil
						end
					else
						_G.clickDetectorState.clickPart.CFrame = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -20) * CFrame.new(workspace.CurrentCamera.CFrame.LookVector.X, workspace.CurrentCamera.CFrame.LookVector.Y, workspace.CurrentCamera.CFrame.LookVector.Z)
						local cFrame = workspace.CurrentCamera.CFrame
						game:GetService("VirtualUser"):ClickButton1(Vector2.new(20, 20), cFrame)
					end
				end)

				_G.clickDetectorState.clickDetector.MouseClick:Once(function()
					if _G.clickDetectorState.heartbeatConnection then
						_G.clickDetectorState.heartbeatConnection:Disconnect()
						_G.clickDetectorState.heartbeatConnection = nil
					end

					_G.clickDetectorState.clickDetector.Parent = _G.clickDetectorState.originalParent
					_G.clickDetectorState.clickPart:Destroy()
					currentCamera3.CameraType = _G.clickDetectorState.originalCameraType
				end)
			end

			if not _G.clickOperations then
				_G.clickOperations = {}
			end

			if not _G.lastClickTime then
				_G.lastClickTime = 0
			end

			fireclickdetector2 = function(parent)
				local now = tick()
				if now - _G.lastClickTime < 0.35 then
					return
				end
				_G.lastClickTime = now
				game:GetService("RunService")
				local VirtualInputManager = game:GetService("VirtualInputManager")
				local currentCamera2 = workspace.CurrentCamera
				local localPlayer2 = game:GetService("Players").LocalPlayer

				if parent then
					local name = tostring(math.random(100000, 999999))

					for _, clickOperation in pairs(_G.clickOperations) do
						if typeof(clickOperation) == "function" then
							pcall(clickOperation)
						end
					end

					table.clear(_G.clickOperations)

					local tbl3 = {
						connections = {},
						objects = {},
						tasks = {},
						originalCameraType = currentCamera2.CameraType,
						clickSuccessful = false,
					}

					local clickDetector

					if not parent:IsA("ClickDetector") then
						clickDetector = parent:FindFirstChildOfClass("ClickDetector")

						if not clickDetector then
							for _, descendant in pairs(parent:GetDescendants()) do
								if descendant:IsA("ClickDetector") then
									clickDetector = descendant
									break
								end
							end
						end

						if not clickDetector then
							clickDetector = Instance.new("ClickDetector")
							clickDetector.MaxActivationDistance = math.huge
							clickDetector.Parent = parent
							tbl3.createdDetector = true
						end
					else
						clickDetector = parent
					end

					tbl3.originalParent = clickDetector.Parent
					local parent2 = clickDetector.Parent

					if not parent2 or not parent2:IsA("BasePart") then
						parent2 = parent

						if not parent2:IsA("BasePart") then
							for _, descendant in pairs(parent:GetDescendants()) do
								if descendant:IsA("BasePart") then
									parent2 = descendant
									break
								end
							end
						end
					end

					local part = Instance.new("Part")
					part.Name = "DirectClickPart_" .. name
					part.Size = Vector3.new(20, 20, 1)
					part.Transparency = 0.7
					part.BrickColor = BrickColor.new("Really blue")
					part.Anchored = true
					part.CanCollide = false
					part.Parent = workspace
					table.insert(tbl3.objects, part)
					clickDetector.Parent = part

					local function cleanup()
						if not tbl3.cleanedUp then
							tbl3.cleanedUp = true

							for i = #tbl3.connections, 1, -1 do
								local connection = tbl3.connections[i]

								if typeof(connection) == "RBXScriptConnection" and connection.Connected then
									connection:Disconnect()
								end

								tbl3.connections[i] = nil
							end

							for i = #tbl3.tasks, 1, -1 do
								pcall(function()
									task.cancel(tbl3.tasks[i])
								end)

								tbl3.tasks[i] = nil
							end

							if clickDetector and clickDetector.Parent then
								if tbl3.originalParent and tbl3.originalParent:IsDescendantOf(game) then
									clickDetector.Parent = tbl3.originalParent
								end

								if tbl3.createdDetector then
									clickDetector:Destroy()
									clickDetector = nil
								end
							end

							for i = #tbl3.objects, 1, -1 do
								local object = tbl3.objects[i]

								if object and object.Parent then
									object:Destroy()
								end

								tbl3.objects[i] = nil
							end

							if currentCamera2 then
								currentCamera2.CameraType = tbl3.originalCameraType
							end

							_G.clickOperations[name] = nil
							tbl3 = nil
							clickDetector = nil
							parent2 = nil
							part = nil
							return
						end
					end

					_G.clickOperations[name] = cleanup

					local connection = clickDetector.MouseClick:Connect(function()
						tbl3.clickSuccessful = true
						task.wait(0.05)
						cleanup()
					end)

					table.insert(tbl3.connections, connection)
					local position = parent2.Position
					currentCamera2.CameraType = Enum.CameraType.Scriptable
					currentCamera2.CFrame = CFrame.new(position + Vector3.new(0, 0, 10), position)
					part.CFrame = CFrame.new(position + Vector3.new(0, 0, 5), currentCamera2.CFrame.Position)

					local function fn7()
						if not tbl3.clickSuccessful and not tbl3.cleanedUp then
							local screenPos, onScreen = currentCamera2:WorldToScreenPoint(part.Position)

							if onScreen then
								for _, v2 in ipairs({
									{ x = 0, y = 0 },
									{ x = -5, y = -5 },
									{ x = 5, y = 5 },
									{ x = 5, y = -5 },
									{ x = -5, y = 5 },
								}) do
									if not (tbl3.clickSuccessful or tbl3.cleanedUp) then
										local x = screenPos.X + v2.x
										local y = screenPos.Y + v2.y
										VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
										task.wait(0.01)
										VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
										task.wait(0.01)
										continue
									end

									break
								end

								return
							end

							return
						end
					end

					local thread = task.spawn(function()
						local count = 0

						while not (tbl3.clickSuccessful or tbl3.cleanedUp) and count < 30 do
							count += 1
							fn7()
							task.wait(0.1)
						end
					end)

					table.insert(tbl3.tasks, thread)

					local thread2 = task.delay(10, function()
						if not (tbl3.clickSuccessful or tbl3.cleanedUp) then
							cleanup()
						end
					end)

					table.insert(tbl3.tasks, thread2)
					return cleanup
				end

				warn("⚠️ No target provided.")
			end
		end

		darkenColor = function(arg, arg2)
			local n = arg[3] - arg[3] * arg2

			return {
				math.max(0, math.floor(arg[1] - arg[1] * arg2)),
				math.max(0, math.floor(arg[2] - arg[2] * arg2)),
				math.max(0, math.floor(n)),
			}
		end

		fn4 = function(arg, arg2)
			local n = arg[3] + (255 - arg[3]) * arg2

			return {
				math.min(255, math.floor(arg[1] + (255 - arg[1]) * arg2)),
				math.min(255, math.floor(arg[2] + (255 - arg[2]) * arg2)),
				math.min(255, math.floor(n)),
			}
		end

		if _G.CustomThemeURL then
			lib.Notify("Porry's Script", "Downloading theme!", _G.imageLogo, {
				Duration = 5,
				Main = { Rounding = true },
				TitleSettings = { TextScaled = false, TextSize = 18 },
				DescriptionSettings = { TextScaled = false, TextSize = 18 },
			})

			local ok, data = pcall(function()
				return request({ Url = _G.CustomThemeURL, Method = "GET" }).Body
			end)

			if not ok then
				lib.Notify("Failed to download theme!", "Check the URL.", _G.imageLogo, {
					Duration = 5,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			else
				if not _G.ThemeVideo then
					writefile("PorryScriptCustomBackgroundImage.png", data)
				else
					writefile("PorryScriptCustomVideoBackground.mp4", data)
				end

				_G.CustomBackground = true
			end
		end

		if not _G.ThemeColor then
			_G.ThemeColor = { 255, 128, 0 }
		else
			_G.Color = Color3.fromRGB(unpack(_G.ThemeColor))
		end

		ThemeColorString = table.concat(_G.ThemeColor, ", ")

		if _G.CustomLogoURL then
			lib.Notify("Porry's Script", "Downloading LOGO!", _G.imageLogo, {
				Duration = 5,
				Main = { Rounding = true },
				TitleSettings = { TextScaled = false, TextSize = 18 },
				DescriptionSettings = { TextScaled = false, TextSize = 18 },
			})

			local ok, data = pcall(function()
				return request({ Url = _G.CustomLogoURL, Method = "GET" }).Body
			end)

			if not ok then
				lib.Notify("Failed to download LOGO!", "Check the URL.", _G.imageLogo, {
					Duration = 5,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			else
				writefile("PorryScriptCustomLogo.png", data)
				_G.imageLogo = getcustomasset("PorryScriptCustomLogo.png")
			end
		end

		local lib2
		lib2 = {}

		do
			local tbl3 = { Bind = Enum.KeyCode.RightControl }
			local name = ""
			math.randomseed(os.time())
			charTable = {}

			for match in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"):gmatch(".") do
				table.insert(charTable, match)
			end

			for i = 1, 20 do
				name ..= charTable[math.random(1, #charTable)]
			end

			for _, child in pairs(game.CoreGui:WaitForChild("RobloxGui"):WaitForChild("Modules"):GetChildren()) do
				if child.ClassName == "ScreenGui" then
					for _, child2 in pairs(child:GetChildren()) do
						if child2.Name == "Main" then
							local instance2 = child

							if instance2 then
								instance2:Destroy()
							end
						end
					end
				end
			end

			CircleClick = function(parent, arg, arg2)
				local function fn7()
					local imageLabel = Instance.new("ImageLabel")
					imageLabel.Parent = parent
					imageLabel.Name = "Circle"
					imageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					imageLabel.BackgroundTransparency = 1
					imageLabel.ZIndex = 10
					imageLabel.Image = "rbxassetid://266543268"
					imageLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
					imageLabel.ImageTransparency = 0.7
					local x = arg - imageLabel.AbsolutePosition.X
					local y = arg2 - imageLabel.AbsolutePosition.Y
					imageLabel.Position = UDim2.new(0, x, 0, y)
					imageLabel:TweenSizeAndPosition(UDim2.new(0, 30.25, 0, 30.25), UDim2.new(0, x - 15, 0, y - 10), "Out", "Quad", 0.2, false, nil)

					for i = 1, 10 do
						imageLabel.ImageTransparency += 0.01
						wait(0.02)
					end

					imageLabel:Destroy()
				end

				coroutine.resume(coroutine.create(fn7))
			end

			local UserInputService = game:GetService("UserInputService")
			game:GetService("RunService")
			local localPlayer2 = game:GetService("Players").LocalPlayer

			dragify = function(arg, instance2)
				local flag = nil
				local input = nil
				local position = nil

				local function fn7(input2)
					Delta = input2.Position - position
					Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + Delta.X, startPos.Y.Scale, startPos.Y.Offset + Delta.Y)
					local goal = { Position = Position }
					game:GetService("TweenService"):Create(instance2, TweenInfo.new(0.25), goal):Play()
				end

				arg.InputBegan:Connect(function(input2)
					if input2.UserInputType == Enum.UserInputType.MouseButton1 or input2.UserInputType == Enum.UserInputType.Touch then
						flag = true
						position = input2.Position
						startPos = instance2.Position

						input2.Changed:Connect(function()
							if input2.UserInputState == Enum.UserInputState.End then
								flag = false
							end
						end)
					end
				end)

				arg.InputChanged:Connect(function(input2)
					if input2.UserInputType == Enum.UserInputType.MouseMovement or input2.UserInputType == Enum.UserInputType.Touch then
						input = input2
					end
				end)

				game:GetService("UserInputService").InputChanged:Connect(function(input2)
					if input2 == input and flag then
						fn7(input2)
					end
				end)
			end

			local screenGui = Instance.new("ScreenGui")
			screenGui.Name = name
			screenGui.Parent = game.CoreGui:WaitForChild("RobloxGui"):WaitForChild("Modules")
			screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

			if syn then
				syn.protect_gui(screenGui)
			end

			if UserInputService.TouchEnabled and not _G.KeepPCResolution then
				_G.MobileUser = true
			end

			lib2.Destroy = function()
				lib2:Destroy()
			end

			lib2.Evil = function()
				local frame = Instance.new("Frame")
				local uiCorner = Instance.new("UICorner")
				local frame2 = Instance.new("Frame")
				local frame3 = Instance.new("Frame")
				local uiCorner2 = Instance.new("UICorner")
				local scrollingFrame = Instance.new("ScrollingFrame")
				local uiListLayout = Instance.new("UIListLayout")
				local uiPadding = Instance.new("UIPadding")
				local imageLabel = Instance.new("ImageLabel")
				local textLabel = Instance.new("TextLabel")
				local textLabel2 = Instance.new("TextLabel")
				frame.Name = "Main"
				frame.Parent = screenGui
				frame.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
				frame.Position = UDim2.new(0.5, 0, 0.5, 0)

				if UserInputService.TouchEnabled then
					frame.Position = UDim2.new(0.5, 0, 0.8, 0)
				end

				frame.Size = UDim2.new(0, 520, 0, 650)
				frame.ClipsDescendants = true
				frame.AnchorPoint = Vector2.new(0.5, 0.5)
				imageLabel.Name = "Logo"
				imageLabel.Parent = frame
				imageLabel.Active = true
				imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
				imageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				imageLabel.BackgroundTransparency = 1
				imageLabel.Position = UDim2.new(0, 35, 0, 35)
				imageLabel.Size = UDim2.new(0, 50, 0, 50)
				imageLabel.Image = _G.imageLogo
				local uiCorner3 = Instance.new("UICorner")
				uiCorner3.Parent = imageLabel
				uiCorner3.CornerRadius = UDim.new(0, 210)
				local uiStroke = Instance.new("UIStroke")
				uiStroke.Parent = imageLabel
				uiStroke.Thickness = 2
				uiStroke.Color = Color3.new(255, 255, 255)
				local uiGradient = Instance.new("UIGradient")
				uiGradient.Parent = uiStroke

				if table.concat(_G.ThemeColor) == table.concat({ 255, 128, 0 }) then
					uiGradient.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 25, 0)),
						ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255, 92, 21)),
						ColorSequenceKeypoint.new(0.32, Color3.fromRGB(50, 25, 0)),
						ColorSequenceKeypoint.new(0.64, Color3.fromRGB(255, 92, 21)),
						ColorSequenceKeypoint.new(0.83, Color3.fromRGB(50, 25, 0)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 92, 21)),
					})
				else
					uiGradient.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 25, 0)),
						ColorSequenceKeypoint.new(0.16, Color3.fromRGB(unpack(_G.ThemeColor))),
						ColorSequenceKeypoint.new(0.32, Color3.fromRGB(50, 25, 0)),
						ColorSequenceKeypoint.new(0.64, Color3.fromRGB(unpack(_G.ThemeColor))),
						ColorSequenceKeypoint.new(0.83, Color3.fromRGB(50, 25, 0)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(unpack(_G.ThemeColor))),
					})
				end

				uiGradient.Enabled = true
				uiGradient.Rotation = -180
				game:GetService("TweenService"):Create(uiGradient, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 180 }, true):Play()
				textLabel.Name = "Title"
				textLabel.Parent = frame
				textLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				textLabel.BackgroundTransparency = 1
				textLabel.Position = UDim2.new(0.0955352963, 20, 0, 10)
				textLabel.Size = UDim2.new(0, 483, 0, 31)
				textLabel.Font = Enum.Font.GothamMedium
				textLabel.Text = _G.NameHub
				textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
				textLabel.TextSize = 14
				textLabel.TextWrapped = true
				textLabel.TextXAlignment = Enum.TextXAlignment.Left
				textLabel2.Name = "Desc"
				textLabel2.Parent = frame
				textLabel2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				textLabel2.BackgroundTransparency = 1
				textLabel2.Position = UDim2.new(0.0955352963, 20, 0, 25)
				textLabel2.Size = UDim2.new(0, 483, 0, 31)
				textLabel2.Font = Enum.Font.GothamMedium
				textLabel2.Text = _G.Title
				textLabel2.TextColor3 = Color3.fromRGB(255, 255, 255)
				textLabel2.TextSize = 14
				textLabel2.TextWrapped = true
				textLabel2.TextTransparency = 0.5
				textLabel2.TextXAlignment = Enum.TextXAlignment.Left
				local uiStroke2 = Instance.new("UIStroke")
				uiStroke2.Color = Color3.fromRGB(25, 25, 25)
				uiStroke2.Thickness = 2
				uiStroke2.Name = "UiToggle_UiStroke1"
				uiStroke2.Parent = frame
				uiCorner.CornerRadius = UDim.new(0, 6)
				uiCorner.Parent = frame
				frame2.Name = "Top"
				frame2.Parent = frame
				frame2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				frame2.BackgroundTransparency = 1
				frame2.Position = UDim2.new(0.021956088, 0, 0.0133333337, 65)
				frame2.Size = UDim2.new(0, 490, 0, 39)
				local frame4 = Instance.new("Frame")
				frame4.Name = "Top"
				frame4.Parent = frame
				frame4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				frame4.BackgroundTransparency = 1
				frame4.Position = UDim2.new(0, 0, 0, 0)
				frame4.Size = UDim2.new(0, 520, 0, 100)
				frame3.Name = "TabHolder"
				frame3.Parent = frame2
				frame3.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
				frame3.Position = UDim2.new(-0.010309278, 6, -0.0123075824, 0)
				frame3.Size = UDim2.new(0, 495, 0, 38)
				uiCorner2.Parent = frame3
				scrollingFrame.Name = "TabContainer"
				scrollingFrame.Parent = frame3
				scrollingFrame.Active = true
				scrollingFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				scrollingFrame.BackgroundTransparency = 1
				scrollingFrame.Size = UDim2.new(0, 495, 0, 38)
				scrollingFrame.CanvasSize = UDim2.new(2, 0, 0, 0)
				scrollingFrame.ScrollBarThickness = 0
				scrollingFrame.VerticalScrollBarInset = Enum.ScrollBarInset.Always
				uiListLayout.Parent = scrollingFrame
				uiListLayout.FillDirection = Enum.FillDirection.Horizontal
				uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
				uiListLayout.Padding = UDim.new(0, 30)

				uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
					scrollingFrame.CanvasSize = UDim2.new(0, uiListLayout.AbsoluteContentSize.X, 0, 0)
				end)

				uiPadding.Parent = scrollingFrame
				uiPadding.PaddingLeft = UDim.new(0, 3)
				uiPadding.PaddingTop = UDim.new(0, 3)
				local frame5 = Instance.new("Frame")
				frame5.Name = "Bottom"
				frame5.Parent = frame
				frame5.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
				frame5.BackgroundTransparency = 1
				frame5.Position = UDim2.new(0.0119760484, 7, 0.0916666687, 60)
				frame5.Size = UDim2.new(0, 500, 0, 525)

				if _G.MobileUser then
					frame.Size = UDim2.new(0, 520, 0, 360)
					frame5.Size = UDim2.new(0, 500, 0, 235)
					frame5.Position = UDim2.new(0, 13, 0, 119)
					frame2.Position = UDim2.new(0, 11, 0, 73)
					frame3.Position = UDim2.new(0, 0, 0, 0)
				end

				if _G.CustomBackground then
					frame.BackgroundTransparency = 1
					frame3.BackgroundTransparency = 0.5

					if not _G.ThemeVideo then
						local imageLabel2 = Instance.new("ImageLabel")
						local uiCorner4 = Instance.new("UICorner")
						imageLabel2.Size = UDim2.new(1, 0, 1, 0)
						imageLabel2.Position = UDim2.new(0, 0, 0, 0)
						imageLabel2.BackgroundTransparency = 1
						imageLabel2.Image = getcustomasset("PorryScriptCustomBackgroundImage.png")
						imageLabel2.ZIndex = 0
						uiCorner4.CornerRadius = UDim.new(0, 6)
						uiCorner4.Parent = imageLabel2
						imageLabel2.Parent = frame
					else
						local videoFrame = Instance.new("VideoFrame")
						local uiCorner4 = Instance.new("UICorner")
						videoFrame.Size = UDim2.new(1, 0, 1, 0)
						videoFrame.Position = UDim2.new(0, 0, 0, 0)
						videoFrame.BackgroundTransparency = 1
						videoFrame.Video = getcustomasset("PorryScriptCustomVideoBackground.mp4")
						videoFrame.Looped = true
						videoFrame.Parent = frame
						videoFrame.ZIndex = 0
						uiCorner4.CornerRadius = UDim.new(0, 6)
						uiCorner4.Parent = videoFrame
						videoFrame:Play()
					end
				end

				local flag = false

				UserInputService.InputBegan:Connect(function(input)
					if input.KeyCode == tbl3.Bind then
						if flag == false then
							frame:TweenSize(UDim2.new(0, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 1, true)
							flag = true
							wait(0.5)
							screenGui.Enabled = false
						else
							frame:TweenSize(UDim2.new(0, 520, 0, 650), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 1, true)
							screenGui.Enabled = true
							flag = false
						end
					end
				end)

				local function onMouseButton1Click()
					if flag == false then
						frame:TweenSize(UDim2.new(0, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 1, true)
						flag = true
						wait(0.5)
						screenGui.Enabled = false
					else
						frame:TweenSize(UDim2.new(0, 520, 0, _G.MobileUser and 360 or 650), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 1, true)
						screenGui.Enabled = true
						flag = false
					end
				end

				if game:GetService("UserInputService").TouchEnabled then
					local localPlayer3 = game:GetService("Players").LocalPlayer
					local GuiService = game:GetService("GuiService")
					local screenGui2 = Instance.new("ScreenGui")
					screenGui2.Name = "MobileUI"
					screenGui2.Parent = game.CoreGui:WaitForChild("RobloxGui"):WaitForChild("Modules")
					screenGui2.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
					local imageButton = Instance.new("ImageButton")
					imageButton.Size = UDim2.new(0, 50, 0, 50)
					imageButton.Position = UDim2.new(0, 80, 0, GuiService:GetGuiInset().Y + 30)
					imageButton.Image = _G.imageLogo
					imageButton.Name = "Main"
					imageButton.Parent = screenGui2
					local uiCorner4 = Instance.new("UICorner")
					uiCorner4.Parent = imageButton
					uiCorner4.CornerRadius = UDim.new(0, 210)
					local uiStroke3 = Instance.new("UIStroke")
					uiStroke3.Parent = imageButton
					uiStroke3.Thickness = 2
					uiStroke3.Color = Color3.new(255, 255, 255)
					local uiGradient2 = Instance.new("UIGradient")
					uiGradient2.Parent = uiStroke3

					if table.concat(_G.ThemeColor) == table.concat({ 255, 128, 0 }) then
						uiGradient2.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 25, 0)),
							ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255, 92, 21)),
							ColorSequenceKeypoint.new(0.32, Color3.fromRGB(50, 25, 0)),
							ColorSequenceKeypoint.new(0.64, Color3.fromRGB(255, 92, 21)),
							ColorSequenceKeypoint.new(0.83, Color3.fromRGB(50, 25, 0)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 92, 21)),
						})
					else
						uiGradient2.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 25, 0)),
							ColorSequenceKeypoint.new(0.16, Color3.fromRGB(unpack(_G.ThemeColor))),
							ColorSequenceKeypoint.new(0.32, Color3.fromRGB(50, 25, 0)),
							ColorSequenceKeypoint.new(0.64, Color3.fromRGB(unpack(_G.ThemeColor))),
							ColorSequenceKeypoint.new(0.83, Color3.fromRGB(50, 25, 0)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(unpack(_G.ThemeColor))),
						})
					end

					uiGradient2.Enabled = true
					uiGradient2.Rotation = -180
					game:GetService("TweenService"):Create(uiGradient2, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 180 }, true):Play()
					dragify(imageButton, imageButton)
					imageButton.MouseButton1Click:Connect(onMouseButton1Click)
				end

				dragify(frame4, frame)
				local flag2 = false

				return { Tab = function(self, text, image, arg)
					local frame6 = Instance.new("Frame")
					local textButton = Instance.new("TextButton")
					local uiCorner4 = Instance.new("UICorner")
					local uiCorner5 = Instance.new("UICorner")
					local imageLabel2 = Instance.new("ImageLabel")
					local textLabel3 = Instance.new("TextLabel")
					frame6.Name = "FrameTab"
					frame6.Parent = textButton
					frame6.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
					frame6.Size = UDim2.new(0, 140, 0, 30)
					uiCorner5.CornerRadius = UDim.new(0, 3)
					uiCorner5.Parent = frame6
					textButton.Name = "Tab"
					textButton.Parent = scrollingFrame
					textButton.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
					textButton.Size = UDim2.new(0, 114, 0, 30)
					textButton.BackgroundTransparency = 1
					textButton.Text = ""
					uiCorner4.CornerRadius = UDim.new(0, 3)
					uiCorner4.Parent = textButton
					imageLabel2.Parent = textButton
					imageLabel2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					imageLabel2.Position = UDim2.new(0, 5, 0.2, 0)
					imageLabel2.Size = UDim2.new(0, 20, 0, 20)
					imageLabel2.Image = "http://www.roblox.com/asset/?id=" .. image
					imageLabel2.ImageColor3 = Color3.fromRGB(255, 255, 255)
					imageLabel2.ImageTransparency = 0.2
					imageLabel2.BackgroundTransparency = 1
					textLabel3.Parent = textButton
					textLabel3.Text = text .. " "
					textLabel3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					textLabel3.BackgroundTransparency = 1
					textLabel3.Position = UDim2.new(0.342105269, 0, 0.100000001, 0)
					textLabel3.Size = UDim2.new(0, 87, 0, 27)
					textLabel3.Font = Enum.Font.GothamBold
					textLabel3.TextColor3 = Color3.fromRGB(255, 255, 255)
					textLabel3.TextSize = 12.3
					textLabel3.TextXAlignment = Enum.TextXAlignment.Left
					textLabel3.TextTransparency = 0.2

					if textLabel3.Name == text .. " " then
						textButton.Size = UDim2.new(0, 70 + textLabel3.TextBounds.X, 0, 25)
					end

					local scrollingFrame2 = Instance.new("ScrollingFrame")
					local scrollingFrame3 = Instance.new("ScrollingFrame")
					local scrollingFrame4 = Instance.new("ScrollingFrame")
					local uiListLayout2 = Instance.new("UIListLayout")
					local uiPadding2 = Instance.new("UIPadding")
					scrollingFrame2.Name = "Page"
					scrollingFrame2.Parent = frame5
					scrollingFrame2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					scrollingFrame2.BackgroundTransparency = 1
					scrollingFrame2.Size = UDim2.new(0, 500, 0, 525)
					scrollingFrame2.ScrollBarThickness = 0
					scrollingFrame2.CanvasSize = UDim2.new(0, 0, 0, 0)
					scrollingFrame2.Visible = false
					scrollingFrame3.Name = "Left"
					scrollingFrame3.Parent = scrollingFrame2
					scrollingFrame3.Active = true
					scrollingFrame3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					scrollingFrame3.BackgroundTransparency = 1
					scrollingFrame3.Size = UDim2.new(0, 240, 0, 525)
					scrollingFrame3.ScrollBarThickness = 0
					scrollingFrame3.CanvasSize = UDim2.new(0, 0, 0, 0)
					scrollingFrame4.Name = "Right"
					scrollingFrame4.Parent = scrollingFrame2
					scrollingFrame4.Active = true
					scrollingFrame4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					scrollingFrame4.BackgroundTransparency = 1
					scrollingFrame4.Size = UDim2.new(0, 240, 0, 525)
					scrollingFrame4.ScrollBarThickness = 0
					scrollingFrame4.CanvasSize = UDim2.new(0, 0, 0, 0)

					if _G.MobileUser then
						scrollingFrame3.Size = UDim2.new(0, 240, 0, 235)
						scrollingFrame4.Size = UDim2.new(0, 240, 0, 235)
					end

					if _G.CustomBackground then
						frame6.BackgroundTransparency = 0.5
					end

					if arg then
						local uiStroke3 = Instance.new("UIStroke")
						uiStroke3.Thickness = 1.7
						uiStroke3.Color = Color3.fromRGB(255, 255, 255)
						uiStroke3.Parent = frame6
						local uiGradient2 = Instance.new("UIGradient")
						uiGradient2.Rotation = -130

						uiGradient2.Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.1, 0.275),
							NumberSequenceKeypoint.new(0.5, 0),
							NumberSequenceKeypoint.new(0.9, 0.275),
							NumberSequenceKeypoint.new(1, 1),
						})

						if table.concat(_G.ThemeColor) == table.concat({ 255, 128, 0 }) then
							uiGradient2.Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 85, 0)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 171, 0)),
							})
						else
							local themeColor = _G.ThemeColor

							uiGradient2.Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(unpack(_G.ThemeColor))),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(unpack(fn4(themeColor, 0.35)))),
							})
						end

						uiGradient2.Parent = uiStroke3

						local function getTween(offset, arg2)
							local tween = TweenService:Create(uiGradient2, TweenInfo.new(2, arg2, Enum.EasingDirection.InOut, 0, false), { Offset = offset })
							tween:Play()
							return tween
						end

						coroutine.wrap(function()
							while true do
								getTween(Vector2.new(1, -1), textLabel3.TextColor3 == Color3.fromRGB(255, 255, 255) and Enum.EasingStyle.Bounce or Enum.EasingStyle.Elastic).Completed:Wait()
								getTween(Vector2.new(-1, 1), textLabel3.TextColor3 == Color3.fromRGB(255, 255, 255) and Enum.EasingStyle.Bounce or Enum.EasingStyle.Elastic).Completed:Wait()
							end
						end)()
					end

					local uiListLayout3 = Instance.new("UIListLayout")
					local uiListLayout4 = Instance.new("UIListLayout")
					uiListLayout3.Parent = scrollingFrame3
					uiListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
					uiListLayout3.Padding = UDim.new(0, 5)
					uiListLayout4.Parent = scrollingFrame4
					uiListLayout4.SortOrder = Enum.SortOrder.LayoutOrder
					uiListLayout4.Padding = UDim.new(0, 5)
					uiListLayout2.Parent = scrollingFrame2
					uiListLayout2.FillDirection = Enum.FillDirection.Horizontal
					uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
					uiListLayout2.Padding = UDim.new(0, 13)
					uiPadding2.Parent = scrollingFrame2

					if flag2 == false then
						flag2 = true
						scrollingFrame2.Visible = true
						textLabel3.TextColor3 = _G.Color
						textLabel3.TextTransparency = 0
						imageLabel2.ImageColor3 = _G.Color
					end

					textButton.MouseButton1Click:Connect(function()
						for _, child in next, scrollingFrame:GetChildren() do
							if child.Name == "Tab" then
								TweenService:Create(child.TextLabel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()
								TweenService:Create(child.ImageLabel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageColor3 = Color3.fromRGB(255, 255, 255) }):Play()
								TweenService:Create(child.ImageLabel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 0.2 }):Play()
								TweenService:Create(child.TextLabel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0.2 }):Play()

								for _, child2 in next, frame5:GetChildren() do
									child2.Visible = false
								end
							end
						end

						TweenService:Create(textLabel3, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextColor3 = _G.Color }):Play()
						TweenService:Create(imageLabel2, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageColor3 = _G.Color }):Play()
						TweenService:Create(imageLabel2, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 0 }):Play()
						TweenService:Create(textLabel3, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
						scrollingFrame2.Visible = true
					end)

					local function getScrollingFrame(arg2)
						if arg2 == "Left" then
							return scrollingFrame3
						end

						if arg2 == "Right" then
							return scrollingFrame4
						end
						return scrollingFrame3
					end

					game:GetService("RunService").Stepped:Connect(function()
						pcall(function()
							scrollingFrame4.CanvasSize = UDim2.new(0, 0, 0, uiListLayout4.AbsoluteContentSize.Y + 5)
							scrollingFrame3.CanvasSize = UDim2.new(0, 0, 0, uiListLayout3.AbsoluteContentSize.Y + 5)
						end)
					end)

					return { Section = function(_, text2, arg2, arg3)
						local function createFrame2(parent)
							local frame7 = Instance.new("Frame")
							frame7.Name = "GreyOverlay"
							frame7.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
							frame7.BackgroundTransparency = 0.3
							frame7.Size = UDim2.fromScale(1, 1)
							frame7.ZIndex = 999
							frame7.Active = false
							frame7.Parent = parent
							local textButton2 = Instance.new("TextButton")
							textButton2.Name = "Blocker"
							textButton2.Size = UDim2.new(1, 0, 1, 0)
							textButton2.Position = UDim2.new(0, 0, 0, 0)
							textButton2.BackgroundTransparency = 1
							textButton2.Text = ""
							textButton2.ZIndex = 1000
							textButton2.AutoButtonColor = false
							textButton2.Active = true
							textButton2.Parent = frame7
							local imageLabel3 = Instance.new("ImageLabel")
							imageLabel3.Name = "LockIcon"
							imageLabel3.BackgroundTransparency = 1
							imageLabel3.Position = UDim2.new(0.5, 0, 0.5, -15)
							imageLabel3.AnchorPoint = Vector2.new(0.5, 0.5)
							imageLabel3.Size = UDim2.new(0, 30, 0, 30)
							imageLabel3.Image = "rbxassetid://3926305904"
							imageLabel3.ImageRectOffset = Vector2.new(4, 684)
							imageLabel3.ImageRectSize = Vector2.new(36, 36)
							imageLabel3.ImageColor3 = Color3.fromRGB(200, 200, 200)
							imageLabel3.ZIndex = 1000
							imageLabel3.Parent = frame7
							local textLabel4 = Instance.new("TextLabel")
							textLabel4.Name = "UnlockText"
							textLabel4.BackgroundTransparency = 1
							textLabel4.Position = UDim2.new(0.5, 0, 0.5, 15)
							textLabel4.AnchorPoint = Vector2.new(0.5, 0)
							textLabel4.Size = UDim2.new(0, 200, 0, 20)
							textLabel4.Font = Enum.Font.GothamMedium
							textLabel4.Text = "Enter key to unlock"
							textLabel4.TextColor3 = Color3.fromRGB(200, 200, 200)
							textLabel4.TextSize = 14
							textLabel4.TextTransparency = 0.2
							textLabel4.ZIndex = 1000
							textLabel4.Parent = frame7

							if text2 == "Premium 👑" then
								imageLabel3.ImageRectOffset = Vector2.new(116, 4)
								imageLabel3.ImageRectSize = Vector2.new(24, 24)
								imageLabel3.ImageColor3 = Color3.fromRGB(255, 223, 0)
								textLabel4.Text = "Only $4\nJoin Discord to buy\ndiscord.gg/R7S9tTh6Uy"
							elseif text2 == "Objectives" then
								textLabel4.Text = "Locked, updating!"
							end

							local TweenService2 = game:GetService("TweenService")
							local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
							frame7.BackgroundTransparency = 1
							imageLabel3.ImageTransparency = 1
							textLabel4.TextTransparency = 1
							local tween = TweenService2:Create(frame7, tweenInfo, { BackgroundTransparency = 0.3 })
							local tween2 = TweenService2:Create(imageLabel3, tweenInfo, { ImageTransparency = 0.2 })
							local tween3 = TweenService2:Create(textLabel4, tweenInfo, { TextTransparency = 0.2 })
							tween:Play()
							tween2:Play()
							tween3:Play()

							frame7.InputBegan:Connect(function()
								return true
							end)

							return frame7
						end

						local function unlock(instance2)
							local greyOverlay = instance2:FindFirstChild("GreyOverlay")

							if greyOverlay then
								local TweenService2 = game:GetService("TweenService")
								local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
								local lockIcon = greyOverlay:FindFirstChild("LockIcon")
								local unlockText = greyOverlay:FindFirstChild("UnlockText")
								local tween = TweenService2:Create(greyOverlay, tweenInfo, { BackgroundTransparency = 1 })

								if lockIcon then
									TweenService2:Create(lockIcon, tweenInfo, { ImageTransparency = 1 }):Play()
								end

								if unlockText then
									TweenService2:Create(unlockText, tweenInfo, { TextTransparency = 1 }):Play()
								end

								tween:Play()

								delay(tweenInfo.Time, function()
									if greyOverlay and greyOverlay.Parent then
										greyOverlay:Destroy()
									end
								end)

								return
							end
						end

						if arg2 == nil then
							return scrollingFrame3
						end
						local frame7 = Instance.new("Frame")
						local uiCorner6 = Instance.new("UICorner")
						local frame8 = Instance.new("Frame")
						local frame9 = Instance.new("Frame")
						local textLabel4 = Instance.new("TextLabel")
						local frame10 = Instance.new("Frame")
						local frame11 = Instance.new("Frame")
						local uiListLayout5 = Instance.new("UIListLayout")
						local uiPadding3 = Instance.new("UIPadding")
						frame7.Name = "Section"
						frame7.Parent = getScrollingFrame(arg2)
						frame7.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
						frame7.ClipsDescendants = true
						frame7.Size = UDim2.new(0, 240, 0, 343)

						if _G.CustomBackground then
							frame7.BackgroundTransparency = 0.5
						end

						uiCorner6.CornerRadius = UDim.new(0, 5)
						uiCorner6.Parent = frame7
						frame8.Name = "Top"
						frame8.Parent = frame7
						frame8.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						frame8.BackgroundTransparency = 1
						frame8.BorderColor3 = Color3.fromRGB(27, 42, 53)
						frame8.Size = UDim2.new(0, 238, 0, 31)
						frame9.Name = "Line"
						frame9.Parent = frame8
						frame9.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						frame9.BorderSizePixel = 0
						frame9.Size = UDim2.new(0, 239, 0, 1)
						local uiGradient2 = Instance.new("UIGradient")
						uiGradient2.Parent = frame9

						if table.concat(_G.ThemeColor) == table.concat({ 255, 128, 0 }) then
							uiGradient2.Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(191, 81, 3)),
								ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 178, 84)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(191, 81, 3)),
							})
						else
							local v2 = darkenColor
							local themeColor = _G.ThemeColor

							uiGradient2.Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(unpack(darkenColor(_G.ThemeColor, 0.5)))),
								ColorSequenceKeypoint.new(0.5, Color3.fromRGB(unpack(_G.ThemeColor))),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(unpack(v2(themeColor, 0.5)))),
							})
						end

						uiGradient2.Enabled = true
						uiGradient2.Rotation = 0
						uiGradient2.Offset = Vector2.new(-1, 0)
						local goal = { Offset = Vector2.new(1, 0) }
						game:GetService("TweenService"):Create(uiGradient2, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), goal, true):Play()
						textLabel4.Name = "Sectionname"
						textLabel4.Parent = frame8
						textLabel4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						textLabel4.BackgroundTransparency = 1
						textLabel4.Position = UDim2.new(0.0591227226, 0, 0.0222222228, 0)
						textLabel4.Size = UDim2.new(0, 224, 0, 24)
						textLabel4.Font = Enum.Font.GothamBold
						textLabel4.Text = text2
						textLabel4.TextColor3 = Color3.fromRGB(255, 255, 255)
						textLabel4.TextSize = 14
						textLabel4.TextTransparency = 0.3
						textLabel4.TextXAlignment = Enum.TextXAlignment.Left
						frame10.Name = "SectionContainer"
						frame10.Parent = frame8
						frame10.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						frame10.BackgroundTransparency = 1
						frame10.BorderSizePixel = 0
						frame10.Position = UDim2.new(0, 0, 0.796416223, 0)
						frame10.Size = UDim2.new(0, 239, 0, 318)
						frame11.Name = "SectionContainer_2"
						frame11.Parent = frame8
						frame11.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						frame11.BackgroundTransparency = 1
						frame11.BorderSizePixel = 0
						frame11.Position = UDim2.new(0, 0, 0.796416223, 0)
						frame11.Size = UDim2.new(0, 239, 0, 318)
						uiListLayout5.Parent = frame10
						uiListLayout5.SortOrder = Enum.SortOrder.LayoutOrder
						uiListLayout5.Padding = UDim.new(0, 5)
						uiPadding3.Parent = frame10
						uiPadding3.PaddingLeft = UDim.new(0, 5)

						uiListLayout5:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
							frame7.Size = UDim2.new(1, 0, 0, uiListLayout5.AbsoluteContentSize.Y + 35)
						end)

						local lib3 = {}

						if arg3 then
							createFrame2(frame7)

							lib3.Unlock = function()
								unlock(frame7)
							end
						end

						lib3.Label = function(_, text3)
							local label = {}
							local frame12 = Instance.new("Frame")
							local textLabel5 = Instance.new("TextLabel")
							frame12.Name = "Label"
							frame12.Parent = frame10
							frame12.AnchorPoint = Vector2.new(0.5, 0.5)
							frame12.BackgroundTransparency = 1
							frame12.Size = UDim2.new(0.975000024, 0, 0, 30)
							textLabel5.Name = "Text"
							textLabel5.Parent = frame12
							textLabel5.AnchorPoint = Vector2.new(0.5, 0.5)
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0.5, 0, 0.5, 0)
							textLabel5.Size = UDim2.new(0, 53, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = text3
							textLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.TextSize = 12

							label.Change = function(_, text4)
								textLabel5.Text = text4
							end

							return label
						end

						lib3.LabelColor = function(_, text3, list2)
							if table.concat(_G.ThemeColor) ~= table.concat({ 255, 128, 0 }) and table.concat(list2) == table.concat({ 255, 128, 0 }) then
								list2 = _G.ThemeColor
							end

							local labelColor = {}
							local frame12 = Instance.new("Frame")
							local textLabel5 = Instance.new("TextLabel")
							frame12.Name = "Label"
							frame12.Parent = frame10
							frame12.AnchorPoint = Vector2.new(0.5, 0.5)
							frame12.BackgroundTransparency = 1
							frame12.Size = UDim2.new(0.975000024, 0, 0, 30)
							textLabel5.Name = "Text"
							textLabel5.Parent = frame12
							textLabel5.AnchorPoint = Vector2.new(0.5, 0.5)
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0.5, 0, 0.5, 0)
							textLabel5.Size = UDim2.new(0, 53, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = text3
							textLabel5.TextColor3 = Color3.fromRGB(unpack(list2))
							textLabel5.TextSize = 12
							textLabel5.RichText = true

							labelColor.Change = function(_, text4)
								textLabel5.Text = text4
							end

							return labelColor
						end

						lib3.LeftLabelColor = function(_, text3, list2)
							if table.concat(_G.ThemeColor) ~= table.concat({ 255, 128, 0 }) and table.concat(list2) == table.concat({ 255, 128, 0 }) then
								list2 = _G.ThemeColor
							end

							local leftLabelColor = {}
							local frame12 = Instance.new("Frame")
							local textLabel5 = Instance.new("TextLabel")
							frame12.Name = "Label"
							frame12.Parent = frame10
							frame12.AnchorPoint = Vector2.new(0.5, 0.5)
							frame12.BackgroundTransparency = 1
							frame12.Size = UDim2.new(0.975000024, 0, 0, 10)
							textLabel5.Name = "Text"
							textLabel5.Parent = frame12
							textLabel5.AnchorPoint = Vector2.new(0.5, 0.5)
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0.12, 0, 0.5, 0)
							textLabel5.Size = UDim2.new(0, 53, 0, 10)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = text3
							textLabel5.TextColor3 = Color3.fromRGB(unpack(list2))
							textLabel5.TextSize = 12
							textLabel5.RichText = true
							textLabel5.TextXAlignment = Enum.TextXAlignment.Left

							leftLabelColor.Change = function(_, text4)
								textLabel5.Text = text4
							end

							return leftLabelColor
						end

						lib3.ButtonTog = function(_, text3, arg4, callback)
							local buttonTog = {}

							callback = callback or function()
							end

							local flag3 = arg4
							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local textLabel5 = Instance.new("TextLabel")
							local textButton2 = Instance.new("TextButton")
							local rgb = { 84, 36, 0 }

							if table.concat(_G.ThemeColor) ~= table.concat({ 255, 128, 0 }) then
								rgb = darkenColor(_G.ThemeColor, 0.5)
							end

							frame12.Name = "Button"
							frame12.Parent = frame10
							frame12.BackgroundColor3 = Color3.fromRGB(unpack(rgb))
							frame12.Size = UDim2.new(0.975000024, 0, 0, 25)
							frame12.ZIndex = 16

							if not arg4 then
								frame12.BackgroundColor3 = _G.Color
							else
								frame12.BackgroundColor3 = Color3.fromRGB(unpack(rgb))
							end

							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							textLabel5.Parent = frame12
							textLabel5.AnchorPoint = Vector2.new(0.5, 0.5)
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0.5, 0, 0.5, 0)
							textLabel5.Size = UDim2.new(0, 40, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = tostring(text3)
							textLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.TextSize = 12
							textButton2.Parent = frame12
							textButton2.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
							textButton2.BackgroundTransparency = 1
							textButton2.BorderSizePixel = 0
							textButton2.ClipsDescendants = true
							textButton2.Size = UDim2.new(1, 0, 1, 0)
							textButton2.ZIndex = 16
							textButton2.AutoButtonColor = false
							textButton2.Font = Enum.Font.Gotham
							textButton2.Text = ""
							textButton2.TextColor3 = Color3.fromRGB(255, 255, 255)
							textButton2.TextSize = 14

							textButton2.MouseButton1Click:Connect(function()
								flag3 = not flag3
								buttonTog:Update(flag3)
								CircleClick(frame12, mouse.X, mouse.Y)
							end)

							if arg4 then
								TweenService:Create(frame12, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = state and _G.Color or Color3.fromRGB(unpack(rgb)) }):Play()
								callback(arg4)
								flag3 = arg4
							end

							buttonTog.Update = function(_, arg5)
								TweenService:Create(frame12, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = arg5 and Color3.fromRGB(unpack(rgb)) or _G.Color }):Play()
								callback(arg5)
								flag3 = arg5
							end

							return buttonTog
						end

						lib3.Button = function(_, text3, callback)
							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local textLabel5 = Instance.new("TextLabel")
							local textButton2 = Instance.new("TextButton")
							frame12.Name = "Button"
							frame12.Parent = frame10
							frame12.BackgroundColor3 = _G.Color
							frame12.Size = UDim2.new(0.975000024, 0, 0, 20)
							frame12.ZIndex = 16
							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							textLabel5.Parent = frame12
							textLabel5.AnchorPoint = Vector2.new(0.5, 0.5)
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0.5, 0, 0.5, 0)
							textLabel5.Size = UDim2.new(0, 40, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = text3
							textLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.TextSize = 12
							textButton2.Parent = frame12
							textButton2.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
							textButton2.BackgroundTransparency = 1
							textButton2.BorderSizePixel = 0
							textButton2.ClipsDescendants = true
							textButton2.Size = UDim2.new(1, 0, 1, 0)
							textButton2.ZIndex = 16
							textButton2.AutoButtonColor = false
							textButton2.Font = Enum.Font.Gotham
							textButton2.Text = ""
							textButton2.TextColor3 = Color3.fromRGB(255, 255, 255)
							textButton2.TextSize = 14

							textButton2.MouseButton1Click:Connect(function()
								CircleClick(frame12, mouse.X, mouse.Y)
								callback()
							end)
						end

						lib3.DisplayColor = function(_, _, backgroundColor)
							local displayColor = {}
							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local uiStroke3 = Instance.new("UIStroke")
							local textLabel5 = Instance.new("TextLabel")
							local textButton2 = Instance.new("TextButton")
							local uiGradient3 = Instance.new("UIGradient")
							frame12.Name = "Button"
							frame12.Parent = frame10
							frame12.BackgroundColor = backgroundColor
							frame12.Size = UDim2.new(0.975000024, 0, 0, 30)
							frame12.BorderSizePixel = 2
							frame12.ZIndex = 16
							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							uiStroke3.Color = Color3.new(255, 255, 255)
							uiStroke3.Thickness = 1
							uiStroke3.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
							uiStroke3.Parent = frame12
							uiGradient3.Parent = uiStroke3

							if table.concat(_G.ThemeColor) == table.concat({ 255, 128, 0 }) then
								uiGradient3.Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.fromRGB(191, 81, 3)),
									ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 178, 84)),
									ColorSequenceKeypoint.new(1, Color3.fromRGB(191, 81, 3)),
								})
							else
								local v2 = darkenColor
								local themeColor = _G.ThemeColor

								uiGradient3.Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.fromRGB(unpack(darkenColor(_G.ThemeColor, 0.5)))),
									ColorSequenceKeypoint.new(0.5, Color3.fromRGB(unpack(_G.ThemeColor))),
									ColorSequenceKeypoint.new(1, Color3.fromRGB(unpack(v2(themeColor, 0.5)))),
								})
							end

							uiGradient3.Enabled = true
							uiGradient3.Rotation = 0
							game:GetService("TweenService"):Create(uiGradient3, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 180 }, true):Play()
							textLabel5.Parent = frame12
							textLabel5.AnchorPoint = Vector2.new(0.5, 0.5)
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0.5, 0, 0.5, 0)
							textLabel5.Size = UDim2.new(0, 40, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = ""
							textLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.TextSize = 12
							textButton2.Parent = frame12
							textButton2.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
							textButton2.BackgroundTransparency = 1
							textButton2.BorderSizePixel = 0
							textButton2.ClipsDescendants = true
							textButton2.Size = UDim2.new(1, 0, 1, 0)
							textButton2.ZIndex = 16
							textButton2.AutoButtonColor = false
							textButton2.Font = Enum.Font.Gotham
							textButton2.Text = ""
							textButton2.TextColor3 = Color3.fromRGB(255, 255, 255)
							textButton2.TextSize = 14

							displayColor.Change = function(_, backgroundColor2)
								frame12.BackgroundColor = backgroundColor2
							end

							return displayColor
						end

						lib3.Toggle = function(_, text3, visible, callback)
							local toggle = {}
							local flag3 = visible
							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local textLabel5 = Instance.new("TextLabel")
							local imageLabel3 = Instance.new("ImageLabel")
							local uiCorner8 = Instance.new("UICorner")
							local imageLabel4 = Instance.new("ImageLabel")
							local uiCorner9 = Instance.new("UICorner")
							local textButton2 = Instance.new("TextButton")
							frame12.Name = "MainToggle"
							frame12.Parent = frame10
							frame12.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							frame12.BackgroundTransparency = 0.7
							frame12.BorderSizePixel = 0
							frame12.ClipsDescendants = true
							frame12.Size = UDim2.new(0.975000024, 0, 0, 35)
							frame12.ZIndex = 16
							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							textLabel5.Name = "Text"
							textLabel5.Parent = frame12
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0, 10, 0, 10)
							textLabel5.Size = UDim2.new(0, 100, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = text3
							textLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.TextSize = 12
							textLabel5.TextTransparency = 0.4
							textLabel5.TextXAlignment = Enum.TextXAlignment.Left
							imageLabel3.Name = "MainToggle"
							imageLabel3.Parent = frame12
							imageLabel3.AnchorPoint = Vector2.new(0.5, 0.5)
							imageLabel3.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
							imageLabel3.ClipsDescendants = true
							imageLabel3.Position = UDim2.new(0.899999976, 0, 0.5, 0)
							imageLabel3.Size = UDim2.new(0, 23, 0, 23)
							imageLabel3.ZIndex = 16
							uiCorner8.CornerRadius = UDim.new(0, 3)
							uiCorner8.Parent = imageLabel3
							imageLabel4.Name = "MainToggle"
							imageLabel4.Parent = imageLabel3
							imageLabel4.AnchorPoint = Vector2.new(0.5, 0.5)
							imageLabel4.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
							imageLabel4.ClipsDescendants = true
							imageLabel4.Position = UDim2.new(0.5, 0, 0.5, 0)
							imageLabel4.Size = UDim2.new(0, 0, 0, 0)
							imageLabel4.ZIndex = 16
							imageLabel4.Image = "http://www.roblox.com/asset/?id=6031068421"
							imageLabel4.ImageColor3 = _G.Color
							imageLabel4.Visible = false
							uiCorner9.CornerRadius = UDim.new(0, 3)
							uiCorner9.Parent = imageLabel4
							textButton2.Name = ""
							textButton2.Parent = frame12
							textButton2.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
							textButton2.BackgroundTransparency = 1
							textButton2.BorderSizePixel = 0
							textButton2.Size = UDim2.new(1, 0, 1, 0)
							textButton2.ZIndex = 16
							textButton2.AutoButtonColor = false
							textButton2.Font = Enum.Font.Gotham
							textButton2.Text = ""
							textButton2.TextColor3 = Color3.fromRGB(255, 255, 255)
							textButton2.TextSize = 14

							textButton2.MouseButton1Click:Connect(function()
								flag3 = not flag3
								toggle:Update(flag3)
								CircleClick(Button, mouse.X, mouse.Y)
							end)

							if visible then
								imageLabel4.Visible = visible
								TweenService:Create(textLabel5, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
								local TweenService2 = TweenService
								local create = TweenService.Create
								local imageLabel5 = imageLabel4
								local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
								local tbl4 = {}
								tbl4.Size = UDim2.new(0, 25, 0, 25) or UDim2.new(0, 0, 0, 0)
								local tween = create(TweenService2, imageLabel5, tweenInfo, tbl4)
								tween:Play()
								tween.Completed:Wait()

								if visible == false then
									imageLabel4.Visible = visible
								end

								callback(visible)
								flag3 = visible
							end

							toggle.Update = function(_, visible2)
								if visible2 then
									imageLabel4.Visible = visible2
								end

								TweenService:Create(textLabel5, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = visible2 and 0 or 0.4 }):Play()
								local tween = TweenService:Create(imageLabel4, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = visible2 and UDim2.new(0, 25, 0, 25) or UDim2.new(0, 0, 0, 0) })
								tween:Play()
								tween.Completed:Wait()

								if visible2 == false then
									imageLabel4.Visible = visible2
								end

								callback(visible2)
								flag3 = visible2
							end

							return toggle
						end

						lib3.Textbox = function(_, text3, placeholderText, callback)
							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local textLabel5 = Instance.new("TextLabel")
							local frame13 = Instance.new("Frame")
							local uiCorner8 = Instance.new("UICorner")
							local textBox = Instance.new("TextBox")
							frame12.Name = "Textbox"
							frame12.Parent = frame10
							frame12.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							frame12.BackgroundTransparency = 0.7
							frame12.BorderSizePixel = 0
							frame12.ClipsDescendants = true
							frame12.Size = UDim2.new(0.975000024, 0, 0, 60)
							frame12.ZIndex = 16
							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							textLabel5.Name = "Text"
							textLabel5.Parent = frame12
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0, 10, 0, 10)
							textLabel5.Size = UDim2.new(0, 43, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = text3
							textLabel5.TextColor3 = _G.Color
							textLabel5.TextSize = 11
							textLabel5.TextXAlignment = Enum.TextXAlignment.Left
							frame13.Name = "TextboxHoler"
							frame13.Parent = frame12
							frame13.AnchorPoint = Vector2.new(0.5, 0.5)
							frame13.BackgroundColor3 = Color3.fromRGB(13, 13, 15)
							frame13.BackgroundTransparency = 1
							frame13.BorderSizePixel = 0
							frame13.Position = UDim2.new(0.5, 0, 0.5, 13)
							frame13.Size = UDim2.new(0.970000029, 0, 0, 30)
							uiCorner8.CornerRadius = UDim.new(0, 6)
							uiCorner8.Parent = frame13
							textBox.Name = "HeadTitle"
							textBox.Parent = frame13
							textBox.AnchorPoint = Vector2.new(0.5, 0.5)
							textBox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							textBox.BackgroundTransparency = 1
							textBox.BorderSizePixel = 0
							textBox.ClipsDescendants = true
							textBox.Position = UDim2.new(0.5, 0, 0.5, 0)
							textBox.Size = UDim2.new(0.949999988, 0, 0, 40)
							textBox.ZIndex = 16
							textBox.Font = Enum.Font.GothamBold
							textBox.PlaceholderColor3 = Color3.fromRGB(255, 255, 255)
							textBox.PlaceholderText = placeholderText
							textBox.Text = ""
							textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
							textBox.TextSize = 13
							textBox.TextTransparency = 0.7
							textBox.TextXAlignment = Enum.TextXAlignment.Left

							textBox.Focused:Connect(function()
								textBox.PlaceholderText = ""
								textBox.TextTransparency = 0
								textBox:CaptureFocus()
							end)

							textBox.FocusLost:Connect(function(enterPressed)
								textBox.PlaceholderText = placeholderText
								textBox.TextTransparency = 0.7

								if enterPressed and #textBox.Text > 0 then
									callback(textBox.Text)
								end

								textBox.Text = ""
							end)
						end

						lib3.TextboxWebhook = function(_, text3, placeholderText, callback)
							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local textLabel5 = Instance.new("TextLabel")
							local frame13 = Instance.new("Frame")
							local uiCorner8 = Instance.new("UICorner")
							local textBox = Instance.new("TextBox")
							frame12.Name = "Textbox"
							frame12.Parent = frame10
							frame12.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							frame12.BackgroundTransparency = 0.7
							frame12.BorderSizePixel = 0
							frame12.ClipsDescendants = true
							frame12.Size = UDim2.new(0.975000024, 0, 0, 60)
							frame12.ZIndex = 16
							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							textLabel5.Name = "Text"
							textLabel5.Parent = frame12
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0, 10, 0, 10)
							textLabel5.Size = UDim2.new(0, 43, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = text3
							textLabel5.TextColor3 = _G.Color
							textLabel5.TextSize = 11
							textLabel5.TextXAlignment = Enum.TextXAlignment.Left
							frame13.Name = "TextboxHoler"
							frame13.Parent = frame12
							frame13.AnchorPoint = Vector2.new(0.5, 0.5)
							frame13.BackgroundColor3 = Color3.fromRGB(13, 13, 15)
							frame13.BackgroundTransparency = 1
							frame13.BorderSizePixel = 0
							frame13.Position = UDim2.new(0.5, 0, 0.5, 13)
							frame13.Size = UDim2.new(0.970000029, 0, 0, 30)
							uiCorner8.CornerRadius = UDim.new(0, 6)
							uiCorner8.Parent = frame13
							textBox.Name = "HeadTitle"
							textBox.Parent = frame13
							textBox.AnchorPoint = Vector2.new(0.5, 0.5)
							textBox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							textBox.BackgroundTransparency = 1
							textBox.BorderSizePixel = 0
							textBox.ClipsDescendants = true
							textBox.Position = UDim2.new(0.5, 0, 0.5, 0)
							textBox.Size = UDim2.new(0.949999988, 0, 0, 40)
							textBox.ZIndex = 16
							textBox.Font = Enum.Font.GothamBold
							textBox.PlaceholderColor3 = Color3.fromRGB(255, 255, 255)
							textBox.PlaceholderText = placeholderText
							textBox.Text = ""
							textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
							textBox.TextSize = 13
							textBox.TextTransparency = 0.7
							textBox.TextXAlignment = Enum.TextXAlignment.Left
							textBox.ClearTextOnFocus = false

							textBox.Focused:Connect(function()
								textBox.TextTransparency = 0
								textBox.Text = textBox.PlaceholderText
								textBox.PlaceholderText = ""
								textBox:CaptureFocus()
								textBox.CursorPosition = #textBox.Text + 1
							end)

							textBox.FocusLost:Connect(function()
								textBox.TextTransparency = 0.7

								if #textBox.Text > 0 then
									callback(textBox.Text)
									textBox.PlaceholderText = textBox.Text
								else
									textBox.PlaceholderText = "https://discord.com/api/"
								end
							end)
						end

						lib3.TextboxRPlaceHolder = function(_, text3, placeholderText, placeholderText2, callback)
							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local textLabel5 = Instance.new("TextLabel")
							local frame13 = Instance.new("Frame")
							local uiCorner8 = Instance.new("UICorner")
							local textBox = Instance.new("TextBox")
							frame12.Name = "Textbox"
							frame12.Parent = frame10
							frame12.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							frame12.BackgroundTransparency = 0.7
							frame12.BorderSizePixel = 0
							frame12.ClipsDescendants = true
							frame12.Size = UDim2.new(0.975000024, 0, 0, 60)
							frame12.ZIndex = 16
							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							textLabel5.Name = "Text"
							textLabel5.Parent = frame12
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0, 10, 0, 10)
							textLabel5.Size = UDim2.new(0, 43, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = text3
							textLabel5.TextColor3 = _G.Color
							textLabel5.TextSize = 11
							textLabel5.TextXAlignment = Enum.TextXAlignment.Left
							frame13.Name = "TextboxHoler"
							frame13.Parent = frame12
							frame13.AnchorPoint = Vector2.new(0.5, 0.5)
							frame13.BackgroundColor3 = Color3.fromRGB(13, 13, 15)
							frame13.BackgroundTransparency = 1
							frame13.BorderSizePixel = 0
							frame13.Position = UDim2.new(0.5, 0, 0.5, 13)
							frame13.Size = UDim2.new(0.970000029, 0, 0, 30)
							uiCorner8.CornerRadius = UDim.new(0, 6)
							uiCorner8.Parent = frame13
							textBox.Name = "HeadTitle"
							textBox.Parent = frame13
							textBox.AnchorPoint = Vector2.new(0.5, 0.5)
							textBox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							textBox.BackgroundTransparency = 1
							textBox.BorderSizePixel = 0
							textBox.ClipsDescendants = true
							textBox.Position = UDim2.new(0.5, 0, 0.5, 0)
							textBox.Size = UDim2.new(0.949999988, 0, 0, 40)
							textBox.ZIndex = 16
							textBox.Font = Enum.Font.GothamBold
							textBox.PlaceholderColor3 = Color3.fromRGB(255, 255, 255)
							textBox.PlaceholderText = placeholderText
							textBox.Text = ""
							textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
							textBox.TextSize = 13
							textBox.TextTransparency = 0.7
							textBox.TextXAlignment = Enum.TextXAlignment.Left
							textBox.ClearTextOnFocus = false

							textBox.Focused:Connect(function()
								textBox.TextTransparency = 0
								textBox.Text = textBox.PlaceholderText == placeholderText2 and "" or textBox.PlaceholderText
								textBox.PlaceholderText = ""
								textBox:CaptureFocus()
								textBox.CursorPosition = #textBox.Text + 1
							end)

							textBox.FocusLost:Connect(function()
								textBox.TextTransparency = 0.7

								if #textBox.Text > 0 then
									callback(textBox.Text)
									textBox.PlaceholderText = textBox.Text
								else
									textBox.PlaceholderText = placeholderText2
								end
							end)
						end

						lib3.Dropdown = function(_, arg4, list2, arg5, callback)
							local lib4 = {}
							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local frame13 = Instance.new("Frame")
							local uiCorner8 = Instance.new("UICorner")
							local textButton2 = Instance.new("TextButton")
							local textLabel5 = Instance.new("TextLabel")
							local imageButton = Instance.new("ImageButton")
							local scrollingFrame5 = Instance.new("ScrollingFrame")
							local uiListLayout6 = Instance.new("UIListLayout")
							local uiPadding4 = Instance.new("UIPadding")
							frame12.Name = "MainDropDown"
							frame12.Parent = frame10
							frame12.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							frame12.BackgroundTransparency = 0.7
							frame12.BorderSizePixel = 0
							frame12.ClipsDescendants = true
							frame12.Size = UDim2.new(0.975000024, 0, 0, 30)
							frame12.ZIndex = 16
							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							frame13.Name = "MainDropDown"
							frame13.Parent = frame12
							frame13.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							frame13.BackgroundTransparency = 0.7
							frame13.BorderSizePixel = 0
							frame13.ClipsDescendants = true
							frame13.Size = UDim2.new(1, 0, 0, 30)
							frame13.ZIndex = 16
							uiCorner8.CornerRadius = UDim.new(0, 4)
							uiCorner8.Parent = frame13
							textButton2.Name = "v"
							textButton2.Parent = frame13
							textButton2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textButton2.BackgroundTransparency = 1
							textButton2.BorderSizePixel = 0
							textButton2.Size = UDim2.new(1, 0, 1, 0)
							textButton2.ZIndex = 16
							textButton2.AutoButtonColor = false
							textButton2.Font = Enum.Font.GothamBold
							textButton2.Text = ""
							textButton2.TextColor3 = Color3.fromRGB(255, 255, 255)
							textButton2.TextSize = 12

							getpro = function()
								if not arg5 then
									return arg4 .. " : "
								end

								if not table.find(list2, arg5) then
									return arg4 .. " : "
								end
								callback(arg5)
								return arg4 .. " : " .. arg5
							end

							textLabel5.Name = "Text"
							textLabel5.Parent = frame13
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0, 10, 0, 10)
							textLabel5.Size = UDim2.new(0, 62, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = getpro()
							textLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.TextSize = 12
							textLabel5.TextXAlignment = Enum.TextXAlignment.Left
							imageButton.Parent = frame13
							imageButton.AnchorPoint = Vector2.new(0, 0.5)
							imageButton.BackgroundTransparency = 1
							imageButton.Position = UDim2.new(1, -25, 0.5, 0)
							imageButton.Size = UDim2.new(0, 12, 0, 12)
							imageButton.ZIndex = 16
							imageButton.Image = "http://www.roblox.com/asset/?id=6282522798"
							scrollingFrame5.Name = "Scroll_Items"
							scrollingFrame5.Parent = frame12
							scrollingFrame5.Active = true
							scrollingFrame5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							scrollingFrame5.BackgroundTransparency = 1
							scrollingFrame5.BorderSizePixel = 0
							scrollingFrame5.Position = UDim2.new(0, 0, 0, 35)
							scrollingFrame5.Size = UDim2.new(1, 0, 1, -35)
							scrollingFrame5.ZIndex = 16
							scrollingFrame5.CanvasSize = UDim2.new(0, 0, 0, 265)
							scrollingFrame5.ScrollBarThickness = 0
							uiListLayout6.Parent = scrollingFrame5
							uiListLayout6.SortOrder = Enum.SortOrder.LayoutOrder
							uiListLayout6.Padding = UDim.new(0, 5)

							uiListLayout6:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
								scrollingFrame5.CanvasSize = UDim2.new(1, 0, 0, uiListLayout6.AbsoluteContentSize.Y + 10)
							end)

							uiPadding4.Parent = scrollingFrame5
							uiPadding4.PaddingLeft = UDim.new(0, 10)
							uiPadding4.PaddingTop = UDim.new(0, 5)

							lib4.TogglePanel = function(_, arg6)
								TweenService:Create(frame12, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = arg6 and UDim2.new(0.975000024, 0, 0, 299) or UDim2.new(0.975000024, 0, 0, 30) }):Play()
								local v2
								TweenService:Create(imageButton, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = v2 and 180 or 0 }):Play()
							end

							local flag3 = false

							imageButton.MouseButton1Click:Connect(function()
								flag3 = not flag3
								lib4:TogglePanel(flag3)
							end)

							textButton2.MouseButton1Click:Connect(function()
								flag3 = not flag3
								lib4:TogglePanel(flag3)
							end)

							lib4.Clear = function()
								for _, child in next, scrollingFrame5:GetChildren() do
									if child:IsA("TextButton") then
										child:Destroy()
									end
								end
							end

							lib4.Add = function(_, name2)
								local textButton3 = Instance.new("TextButton")
								local uiCorner9 = Instance.new("UICorner")
								textButton3.Name = name2
								textButton3.Parent = scrollingFrame5
								textButton3.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
								textButton3.BorderSizePixel = 0
								textButton3.ClipsDescendants = true
								textButton3.Size = UDim2.new(1, -10, 0, 20)
								textButton3.ZIndex = 17
								textButton3.AutoButtonColor = false
								textButton3.Font = Enum.Font.GothamBold
								textButton3.Text = name2
								textButton3.TextColor3 = Color3.fromRGB(255, 255, 255)
								textButton3.TextSize = 12
								uiCorner9.CornerRadius = UDim.new(0, 4)
								uiCorner9.Parent = textButton3

								textButton3.MouseButton1Click:Connect(function()
									if _x == nil then
										flag3 = false
										lib4:TogglePanel(flag3)
										callback(name2)
										textLabel5.Text = arg4 .. " : " .. name2
										_x = nil
									end
								end)
							end

							lib4.Change = function(_, arg6)
								textLabel5.Text = arg4 .. " : " .. arg6
								callback(arg6)
							end

							for _, v2 in next, list2, nil do
								lib4:Add(v2)
							end

							return lib4
						end

						lib3.MultiDropdown = function(_, arg4, list2, list3, callback)
							local lib4 = {}
							local list4 = {}
							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local frame13 = Instance.new("Frame")
							local uiCorner8 = Instance.new("UICorner")
							local textButton2 = Instance.new("TextButton")
							local textLabel5 = Instance.new("TextLabel")
							local imageButton = Instance.new("ImageButton")
							local scrollingFrame5 = Instance.new("ScrollingFrame")
							local uiListLayout6 = Instance.new("UIListLayout")
							local uiPadding4 = Instance.new("UIPadding")
							frame12.Name = "MainDropDown"
							frame12.Parent = frame10
							frame12.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							frame12.BackgroundTransparency = 0.7
							frame12.BorderSizePixel = 0
							frame12.ClipsDescendants = true
							frame12.Size = UDim2.new(0.975000024, 0, 0, 30)
							frame12.ZIndex = 16
							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							frame13.Name = "MainDropDown"
							frame13.Parent = frame12
							frame13.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							frame13.BackgroundTransparency = 0.7
							frame13.BorderSizePixel = 0
							frame13.ClipsDescendants = true
							frame13.Size = UDim2.new(1, 0, 0, 30)
							frame13.ZIndex = 16
							uiCorner8.CornerRadius = UDim.new(0, 4)
							uiCorner8.Parent = frame13
							textButton2.Name = "v"
							textButton2.Parent = frame13
							textButton2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textButton2.BackgroundTransparency = 1
							textButton2.BorderSizePixel = 0
							textButton2.Size = UDim2.new(1, 0, 1, 0)
							textButton2.ZIndex = 16
							textButton2.AutoButtonColor = false
							textButton2.Font = Enum.Font.GothamBold
							textButton2.Text = ""
							textButton2.TextColor3 = Color3.fromRGB(255, 255, 255)
							textButton2.TextSize = 12

							getpro = function()
								if not list3 then
									return arg4
								end
								local v2 = table.pack(next(list3, nil))
								if not v2[1] then
									return
								end

								if not table.find(list2, v2[2]) then
									return arg4
								end
								list4 = list3
								callback(list3)
								return arg4 .. " : " .. table.concat(list3, ", ")
							end

							textLabel5.Name = "Text"
							textLabel5.Parent = frame13
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0, 10, 0, 10)
							textLabel5.Size = UDim2.new(0, 62, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = getpro()
							textLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.TextSize = 12
							textLabel5.TextXAlignment = Enum.TextXAlignment.Left
							imageButton.Parent = frame13
							imageButton.AnchorPoint = Vector2.new(0, 0.5)
							imageButton.BackgroundTransparency = 1
							imageButton.Position = UDim2.new(1, -25, 0.5, 0)
							imageButton.Size = UDim2.new(0, 12, 0, 12)
							imageButton.ZIndex = 16
							imageButton.Image = "http://www.roblox.com/asset/?id=6282522798"
							scrollingFrame5.Name = "Scroll_Items"
							scrollingFrame5.Parent = frame12
							scrollingFrame5.Active = true
							scrollingFrame5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							scrollingFrame5.BackgroundTransparency = 1
							scrollingFrame5.BorderSizePixel = 0
							scrollingFrame5.Position = UDim2.new(0, 0, 0, 35)
							scrollingFrame5.Size = UDim2.new(1, 0, 1, -35)
							scrollingFrame5.ZIndex = 16
							scrollingFrame5.CanvasSize = UDim2.new(0, 0, 0, 265)
							scrollingFrame5.ScrollBarThickness = 0
							uiListLayout6.Parent = scrollingFrame5
							uiListLayout6.SortOrder = Enum.SortOrder.LayoutOrder
							uiListLayout6.Padding = UDim.new(0, 5)

							uiListLayout5:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
								scrollingFrame5.CanvasSize = UDim2.new(1, 0, 0, uiListLayout5.AbsoluteContentSize.Y + 40)
							end)

							uiPadding4.Parent = scrollingFrame5
							uiPadding4.PaddingLeft = UDim.new(0, 10)
							uiPadding4.PaddingTop = UDim.new(0, 5)

							lib4.TogglePanel = function(_, arg5)
								TweenService:Create(frame12, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = arg5 and UDim2.new(0.975000024, 0, 0, 200) or UDim2.new(0.975000024, 0, 0, 30) }):Play()
								local v2
								TweenService:Create(imageButton, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = v2 and 180 or 0 }):Play()
							end

							local flag3 = false

							imageButton.MouseButton1Click:Connect(function()
								flag3 = not flag3
								lib4:TogglePanel(flag3)
							end)

							textButton2.MouseButton1Click:Connect(function()
								flag3 = not flag3
								lib4:TogglePanel(flag3)
							end)

							lib4.Add = function(_, name2)
								local textButton3 = Instance.new("TextButton")
								local uiCorner9 = Instance.new("UICorner")
								textButton3.Name = name2
								textButton3.Parent = scrollingFrame5
								textButton3.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
								textButton3.BorderSizePixel = 0
								textButton3.ClipsDescendants = true
								textButton3.Size = UDim2.new(1, -10, 0, 20)
								textButton3.ZIndex = 17
								textButton3.AutoButtonColor = false
								textButton3.Font = Enum.Font.GothamBold
								textButton3.Text = name2
								textButton3.TextColor3 = Color3.fromRGB(255, 255, 255)
								textButton3.TextSize = 12
								uiCorner9.CornerRadius = UDim.new(0, 4)
								uiCorner9.Parent = textButton3

								if table.find(list4, name2) then
									TweenService:Create(textButton3, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextColor3 = _G.Color }):Play()
								end

								textButton3.MouseButton1Click:Connect(function()
									if table.find(list4, name2) then
										TweenService:Create(textButton3, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()

										for k, v2 in pairs(list4) do
											if v2 == name2 then
												table.remove(list4, k)
												textLabel5.Text = arg4 .. " : " .. table.concat(list4, ", ")
											end
										end

										callback(list4, name2)
									else
										table.insert(list4, name2)
										callback(list4, name2)
										textLabel5.Text = arg4 .. " : " .. table.concat(list4, ", ")
										TweenService:Create(textButton3, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextColor3 = _G.Color }):Play()
									end
								end)
							end

							lib4.Clear = function()
								for _, child in next, scrollingFrame5:GetChildren() do
									if child:IsA("TextButton") then
										child:Destroy()
									end
								end
							end

							for _, v2 in next, list2, nil do
								lib4:Add(v2)
							end

							lib4.TogVisible = function()
								frame12.Visible = not frame12.Visible
							end

							lib4.Visible = function(_, visible)
								frame12.Visible = visible
							end

							return lib4
						end

						lib3.DivSlider = function(_, arg4, n, n2, n3, callback)
							local divSlider = {}
							n = n or 1
							n2 = n2 or 100
							n3 = n3 or n2 / 2

							callback = callback or function()
							end

							if not (n2 < n3) then
								if n3 < n then
									n3 = n
								end
							else
								n3 = n2
							end

							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local textLabel5 = Instance.new("TextLabel")
							local textButton2 = Instance.new("TextButton")
							Instance.new("UICorner")
							Instance.new("TextButton")
							Instance.new("UICorner")
							local textButton3 = Instance.new("TextButton")
							frame12.Name = "MainSlider"
							frame12.Parent = frame10
							frame12.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							frame12.BackgroundTransparency = 0.7
							frame12.BorderSizePixel = 0
							frame12.ClipsDescendants = true
							frame12.Size = UDim2.new(0.975000024, 0, 0, 50)
							frame12.ZIndex = 16
							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							textLabel5.Name = "Text"
							textLabel5.Parent = frame12
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0, 10, 0, 10)
							textLabel5.Size = UDim2.new(0, 63, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = arg4 .. " : " .. tostring(n3 / 10)
							textLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.TextSize = 12
							textLabel5.TextXAlignment = Enum.TextXAlignment.Left
							textButton3.Parent = textButton2
							textButton3.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
							textButton3.BackgroundTransparency = 1
							textButton3.BorderSizePixel = 0
							textButton3.ClipsDescendants = true
							textButton3.Position = UDim2.new(0, 0, 0, -8)
							textButton3.Size = UDim2.new(1, 5, 1, 18)
							textButton3.ZIndex = 16
							textButton3.AutoButtonColor = false
							textButton3.Font = Enum.Font.Gotham
							textButton3.Text = ""
							textButton3.TextColor3 = Color3.fromRGB(255, 255, 255)
							textButton3.TextSize = 14
							local frame13 = Instance.new("Frame")
							frame13.Name = "SliderValueFrame"
							frame13.AnchorPoint = Vector2.new(0.5, 0.5)
							frame13.Size = UDim2.new(0, 197, 0, 4)
							frame13.Position = UDim2.new(0.4857185, 0, 0.7700002, 0)
							frame13.BorderSizePixel = 0
							frame13.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
							frame13.Parent = frame12
							local flag3 = false
							local frame14 = Instance.new("Frame")
							frame14.Name = "SliderValueFrame"
							frame14.Size = UDim2.new(0.5, 0, 0, 4)
							frame14.BorderSizePixel = 0
							frame14.BackgroundColor3 = Color3.new(1, 1, 1)
							frame14.Parent = frame13
							local textButton4 = Instance.new("TextButton")
							textButton4.Name = "SliderValueFrame"
							textButton4.Size = UDim2.new(0, 15, 0, 15)
							textButton4.Position = UDim2.new(0.5, 0, 0, 0)
							textButton4.BorderSizePixel = 0
							textButton4.BackgroundColor3 = _G.Color
							textButton4.Parent = frame13
							textButton4.Text = ""
							UICorner_1s2 = Instance.new("UICorner")
							UICorner_1s2.CornerRadius = UDim.new(0, 90)
							UICorner_1s2.Parent = textButton4
							local uiGradient3 = Instance.new("UIGradient")
							uiGradient3.Parent = frame14
							local themeColor = _G.ThemeColor

							uiGradient3.Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(unpack(_G.ThemeColor))),
								ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 255, 255)),
								ColorSequenceKeypoint.new(0.5, Color3.fromRGB(unpack(_G.ThemeColor))),
								ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 255, 255)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(unpack(themeColor))),
							})

							uiGradient3.Enabled = true
							uiGradient3.Offset = Vector2.new(-1, 0)
							uiGradient3.Rotation = 60
							local goal2 = { Offset = Vector2.new(1, 0) }
							game:GetService("TweenService"):Create(uiGradient3, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false, 1.5), goal2, true):Play()
							local n4 = start
							game:GetService("Players").LocalPlayer:GetMouse()

							local function fn7(input)
								local udim2 = UDim2.new(math.clamp((input.Position.X - frame13.AbsolutePosition.X) / frame13.AbsoluteSize.X, 0, 1), 0, 0, -6)
								frame14.Size = UDim2.new(math.clamp((input.Position.X - frame13.AbsolutePosition.X) / frame13.AbsoluteSize.X, 0, 1), 0, 0, 4)
								textButton4.Position = udim2
								n4 = math.floor(udim2.X.Scale * n2 / n2 * (n2 - n) + n)

								while true do
									task.wait()

									if n <= 100 or n2 <= 1000 or n3 >= 1000 then
										textLabel5.Text = arg4 .. " : " .. n4 / 10
									elseif n2 >= 100 or n >= 1000 or n3 >= 100 then
										textLabel5.Text = arg4 .. " : " .. n4 / 10
									end

									if not callback(n4 / 10) then
										continue
									end
									break
								end
							end

							local function fn8(input)
								local alpha = math.clamp((input.Position.X - frame13.AbsolutePosition.X) / frame13.AbsoluteSize.X, 0, 1)
								textButton4.Position = UDim2.new(alpha, -7.5, 0, -6)
								frame14.Size = UDim2.new(alpha, 0, 0, 4)
								n4 = math.floor(alpha * (n2 - n) + n)

								while true do
									task.wait()

									if n <= 100 or n2 <= 1000 or n3 >= 1000 then
										textLabel5.Text = arg4 .. " : " .. n4 / 10
									elseif n2 >= 100 or n >= 1000 or n3 >= 100 then
										textLabel5.Text = arg4 .. " : " .. n4 / 10
									end

									if not callback(n4 / 10) then
										continue
									end
									break
								end
							end

							textButton4.MouseButton1Down:Connect(function()
								flag3 = true
							end)

							textButton4.MouseButton1Up:Connect(function()
								flag3 = false
							end)

							game:GetService("UserInputService").InputEnded:Connect(function(input)
								if flag3 and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
									flag3 = false
								end
							end)

							game:GetService("UserInputService").InputChanged:Connect(function(input)
								if flag3 and input.UserInputType == Enum.UserInputType.MouseMovement then
									fn7(input)
								end

								if flag3 and input.UserInputType == Enum.UserInputType.Touch then
									fn8(input)
								end
							end)

							if n3 then
								textButton4.Position = UDim2.new(math.clamp(n3 / n2, 0, 1), -6, -1.5, 0)
								frame14.Size = UDim2.new((n3 or 0) / n2, 0, 0, 4)

								if n2 >= 1000 then
									textLabel5.Text = arg4 .. " : " .. tostring(tonumber(n3) / 10)
								else
									textLabel5.Text = arg4 .. " : " .. tostring(tonumber(n3) / 10)
								end

								callback(n3 / 10)
							end

							divSlider.Update = function(_, arg5)
								textButton4.Position = UDim2.new(math.clamp(n3 / n2, 0, 1), -6, -1.5, 0)
								frame14.Size = UDim2.new((n3 or 0) / n2, 0, 0, 4)

								if n2 >= 1000 then
									textLabel5.Text = arg4 .. " : " .. tostring(tonumber(arg5) / 10)
								else
									textLabel5.Text = arg4 .. " : " .. tostring(tonumber(arg5) / 10)
								end

								callback(arg5 / 10)
							end

							return divSlider
						end

						lib3.Slider = function(_, text3, n, n2, n3, callback)
							local lib4 = {}
							n = n or 1
							n2 = n2 or 100
							n3 = n3 or n2 / 2

							callback = callback or function()
							end

							if not (n2 < n3) then
								if n3 < n then
									n3 = n
								end
							else
								n3 = n2
							end

							local frame12 = Instance.new("Frame")
							local uiCorner7 = Instance.new("UICorner")
							local textLabel5 = Instance.new("TextLabel")
							local textButton2 = Instance.new("TextButton")
							Instance.new("UICorner")
							Instance.new("TextButton")
							Instance.new("UICorner")
							local textButton3 = Instance.new("TextButton")
							frame12.Name = "MainSlider"
							frame12.Parent = frame10
							frame12.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
							frame12.BackgroundTransparency = 0.7
							frame12.BorderSizePixel = 0
							frame12.ClipsDescendants = true
							frame12.Size = UDim2.new(0.975000024, 0, 0, 50)
							frame12.ZIndex = 16
							uiCorner7.CornerRadius = UDim.new(0, 4)
							uiCorner7.Parent = frame12
							textLabel5.Name = "Text"
							textLabel5.Parent = frame12
							textLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.BackgroundTransparency = 1
							textLabel5.Position = UDim2.new(0, 10, 0, 10)
							textLabel5.Size = UDim2.new(0, 63, 0, 12)
							textLabel5.ZIndex = 16
							textLabel5.Font = Enum.Font.GothamBold
							textLabel5.Text = text3 .. " : " .. n3
							textLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
							textLabel5.TextSize = 12
							textLabel5.TextXAlignment = Enum.TextXAlignment.Left
							textButton3.Parent = textButton2
							textButton3.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
							textButton3.BackgroundTransparency = 1
							textButton3.BorderSizePixel = 0
							textButton3.ClipsDescendants = true
							textButton3.Position = UDim2.new(0, 0, 0, -8)
							textButton3.Size = UDim2.new(1, 5, 1, 18)
							textButton3.ZIndex = 16
							textButton3.AutoButtonColor = false
							textButton3.Font = Enum.Font.Gotham
							textButton3.Text = ""
							textButton3.TextColor3 = Color3.fromRGB(255, 255, 255)
							textButton3.TextSize = 14
							local frame13 = Instance.new("Frame")
							frame13.Name = "SliderValueFrame"
							frame13.AnchorPoint = Vector2.new(0.5, 0.5)
							frame13.Size = UDim2.new(0, 197, 0, 4)
							frame13.Position = UDim2.new(0.4857185, 0, 0.7700002, 0)
							frame13.BorderSizePixel = 0
							frame13.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
							frame13.Parent = frame12
							local flag3 = false
							local frame14 = Instance.new("Frame")
							frame14.Name = "SliderValueFrame"
							frame14.Size = UDim2.new(0.5, 0, 0, 4)
							frame14.BorderSizePixel = 0
							frame14.BackgroundColor3 = Color3.new(1, 1, 1)
							frame14.Parent = frame13
							local textButton4 = Instance.new("TextButton")
							textButton4.Name = "SliderValueFrame"
							textButton4.Size = UDim2.new(0, 15, 0, 15)
							textButton4.Position = UDim2.new(0.5, 0, 0, 0)
							textButton4.BorderSizePixel = 0
							textButton4.BackgroundColor3 = _G.Color
							textButton4.Parent = frame13
							textButton4.Text = ""
							UICorner_1s2 = Instance.new("UICorner")
							UICorner_1s2.CornerRadius = UDim.new(0, 90)
							UICorner_1s2.Parent = textButton4
							local uiGradient3 = Instance.new("UIGradient")
							uiGradient3.Parent = frame14
							local themeColor = _G.ThemeColor

							uiGradient3.Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(unpack(_G.ThemeColor))),
								ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 255, 255)),
								ColorSequenceKeypoint.new(0.5, Color3.fromRGB(unpack(_G.ThemeColor))),
								ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 255, 255)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(unpack(themeColor))),
							})

							uiGradient3.Enabled = true
							uiGradient3.Offset = Vector2.new(-1, 0)
							uiGradient3.Rotation = 60
							local goal2 = { Offset = Vector2.new(1, 0) }
							game:GetService("TweenService"):Create(uiGradient3, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false, 1.5), goal2, true):Play()
							local n4 = start
							game:GetService("Players").LocalPlayer:GetMouse()

							local function fn7(input)
								local udim2 = UDim2.new(math.clamp((input.Position.X - frame13.AbsolutePosition.X) / frame13.AbsoluteSize.X, 0, 1), 0, 0, -6)
								frame14.Size = UDim2.new(math.clamp((input.Position.X - frame13.AbsolutePosition.X) / frame13.AbsoluteSize.X, 0, 1), 0, 0, 4)
								textButton4.Position = udim2
								n4 = math.floor(udim2.X.Scale * n2 / n2 * (n2 - n) + n)

								while true do
									task.wait()

									if n <= 100 or n2 <= 1000 or n3 >= 1000 then
										textLabel5.Text = text3 .. " : " .. n4
									elseif n2 >= 100 or n >= 1000 or n3 >= 100 then
										textLabel5.Text = text3 .. " : ..."
									end

									if not callback(n4) then
										continue
									end
									break
								end
							end

							local function fn8(input)
								local alpha = math.clamp((input.Position.X - frame13.AbsolutePosition.X) / frame13.AbsoluteSize.X, 0, 1)
								textButton4.Position = UDim2.new(alpha, -7.5, 0, -6)
								frame14.Size = UDim2.new(alpha, 0, 0, 4)
								n4 = math.floor(alpha * (n2 - n) + n)

								while true do
									task.wait()

									if n <= 100 or n2 <= 1000 or n3 >= 1000 then
										textLabel5.Text = text3 .. " : " .. n4
									elseif n2 >= 100 or n >= 1000 or n3 >= 100 then
										textLabel5.Text = text3 .. " : " .. n4
									end

									if not callback(n4) then
										continue
									end
									break
								end
							end

							textButton4.MouseButton1Down:Connect(function()
								flag3 = true
							end)

							textButton4.MouseButton1Up:Connect(function()
								flag3 = false
							end)

							game:GetService("UserInputService").InputEnded:Connect(function(input)
								if flag3 and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
									flag3 = false
								end
							end)

							game:GetService("UserInputService").InputChanged:Connect(function(input)
								if flag3 and input.UserInputType == Enum.UserInputType.MouseMovement then
									fn7(input)
								end

								if flag3 and input.UserInputType == Enum.UserInputType.Touch then
									fn8(input)
								end
							end)

							if n3 then
								textButton4.Position = UDim2.new(math.clamp(n3 / n2, 0, 1), -6, -1.5, 0)
								frame14.Size = UDim2.new((n3 or 0) / n2, 0, 0, 4)

								if n2 >= 1000 then
									textLabel5.Text = text3 .. " : " .. tostring(n3)
								else
									textLabel5.Text = text3 .. " : " .. tostring(n3)
								end

								callback(n3)
							end

							lib4.Update = function(_, arg4)
								textButton4.Position = UDim2.new(math.clamp(n3 / n2, 0, 1), -6, -1.5, 0)
								frame14.Size = UDim2.new((n3 or 0) / n2, 0, 0, 4)

								if n2 >= 1000 then
									textLabel5.Text = text3 .. " : " .. tostring(arg4)
								else
									textLabel5.Text = text3 .. " : " .. tostring(arg4)
								end

								callback(arg4)
							end

							lib4.TogVisible = function()
								frame12.Visible = not frame12.Visible
							end

							lib4.Visible = function(_, visible)
								frame12.Visible = visible
							end

							return lib4
						end

						return lib3
					end }
				end }
			end
		end

		local function fn7(arg, url)
			local function getDate()
				local now = os.time()
				return (os.date("!%Y-%m-%dT%H:%M:%SZ", now))
			end

			local Players3 = game:GetService("Players")
			local maxPlayers = Players3.MaxPlayers
			local str = string.format("%d/%d", #Players3:GetPlayers(), maxPlayers)
			local serverAge = tonumber(game:GetService("ReplicatedStorage"):FindFirstChild("ServerAge") and game.ReplicatedStorage.ServerAge.Value) or "Failed to get server time."
			local str2

			if serverAge ~= "Failed to get server time." then
				local hours = math.floor(serverAge / 3600)
				local minutes = math.floor(serverAge % 3600 / 60)
				local seconds = math.round(serverAge % 60)

				if seconds == 60 then
					seconds = 0
					minutes += 1
				end

				if minutes == 60 then
					minutes = 0
					hours += 1
				end

				str2 = string.format("%02d hours %02d minutes %02d seconds", hours, minutes, seconds)
			else
				str2 = "Failed to get server time."
			end

			local payload = {
				username = "Porry's Script | " .. tostring(arg) .. " Notifcation",
				avatar_url = "https://media.discordapp.net/attachments/1270953911317958666/1326091818869198909/umaruiconn.png?ex=677e2abf&is=677cd93f&hm=4f6089e59b11ec2a691f8cd48c6571105112704cb029a2cdfe0a6456ed4642af&=&format=webp&quality=lossless&width=437&height=437",
				attachments = {},
				content = nil,
			}

			local embeds = {}
			local embed = { title = "Porry's " .. tostring(arg) .. " Notification", color = 16740352 }
			local fields = {}
			local serverTimeField = { name = "Server time:", value = "```arm\n" .. tostring(str2) .. "\n```" }
			local playersField = { name = "Players:", value = "```arm\n" .. tostring(str) .. "\n```", inline = true }

			local field = {
				name = "Execute this script to join:",
				value = "```lua\ngame:GetService('TeleportService'):TeleportToPlaceInstance(" .. tostring(game.PlaceId) .. ", '" .. tostring(game.JobId) .. "', game.Players.LocalPlayer)\n```",
			}

			local joinLinkField = {
				name = "Join link:",
				value = "https://www.roblox.com/games/start?placeId=10415478143&launchData=" .. tostring(game.PlaceId) .. "/" .. tostring(game.JobId),
			}

			fields[1] = serverTimeField
			fields[2] = playersField
			fields[3] = field
			fields[4] = joinLinkField
			embed.fields = fields

			embed.footer = {
				text = "Join my discord? | discord.gg/zzJEfMBTR2",
				icon_url = "https://media.discordapp.net/attachments/1270953911317958666/1326105853647913012/13414256-ed42-4a61-8327-2c8d33542883.png?ex=677e37d1&is=677ce651&hm=b8dbc98d9a1e8ff5f9141a6d38d29a7db611c47cbd15848c10da1f7978cb79ae&=&format=webp&quality=lossless&width=636&height=636",
			}

			embed.thumbnail = { url = "https://i.pinimg.com/736x/ef/32/f1/ef32f15252bd3a7eb1da067e22ac276d.jpg" }
			embed.timestamp = getDate()
			embeds[1] = embed
			payload.embeds = embeds
			notiData = payload
			local headers2 = { ["Content-Type"] = "application/json" }

			local ok, result = pcall(function()
				return request({ Url = url, Method = "POST", Headers = headers2, Body = HttpService2:JSONEncode(notiData) })
			end)

			if not ok or result.StatusCode ~= 204 then
				return false
			end
			return true
		end

		local fn8

		do
			local function getLib()
				local lib3 = {}
				local TweenService2 = game:GetService("TweenService")
				local CoreGui = game:GetService("CoreGui")
				local UserInputService = game:GetService("UserInputService")
				local constants = { SUCCESS = "Success", WARNING = "Warning", ERROR = "Error", INFO = "Info" }

				local constants2 = {
					FONT_SIZE = { TITLE = 18, CONTENT = 16 },
					LINE_HEIGHT = 1.3,
					TEXT_PADDING = UDim2.new(0, 10, 0, 8),
					ICON_SIZE = UDim2.new(0.65, 0, 0.65, 0),
					CORNER_RADIUS = 10,
					SHADOW_TRANSPARENCY = 0.7,
					SHADOW_SIZE = 12,
					ANIMATION_DURATION = { APPEAR = 0.6, EXIT = 0.5, BOUNCE = 0.3, PULSE = 0.5 },
					MAX_WIDTH = 0.3,
					MAX_HEIGHT = 0.6,
					RESPONSIVE_THRESHOLDS = { SMALL = 600, MEDIUM = 900 },
				}

				local constants3 = {
					SUCCESS = {
						PRIMARY = Color3.fromRGB(46, 220, 110),
						SECONDARY = Color3.fromRGB(36, 180, 90),
						BACKGROUND = Color3.fromRGB(22, 22, 22),
						HIGHLIGHT = Color3.fromRGB(46, 220, 110),
						SHADOW = Color3.fromRGB(15, 60, 30),
					},
					WARNING = {
						PRIMARY = Color3.fromRGB(255, 185, 46),
						SECONDARY = Color3.fromRGB(235, 165, 26),
						BACKGROUND = Color3.fromRGB(22, 22, 22),
						HIGHLIGHT = Color3.fromRGB(255, 185, 46),
						SHADOW = Color3.fromRGB(70, 50, 10),
					},
					ERROR = {
						PRIMARY = Color3.fromRGB(255, 71, 87),
						SECONDARY = Color3.fromRGB(235, 51, 67),
						BACKGROUND = Color3.fromRGB(22, 22, 22),
						HIGHLIGHT = Color3.fromRGB(255, 71, 87),
						SHADOW = Color3.fromRGB(70, 20, 20),
					},
					INFO = {
						PRIMARY = Color3.fromRGB(85, 170, 255),
						SECONDARY = Color3.fromRGB(65, 150, 235),
						BACKGROUND = Color3.fromRGB(22, 22, 22),
						HIGHLIGHT = Color3.fromRGB(85, 170, 255),
						SHADOW = Color3.fromRGB(20, 40, 70),
					},
				}

				local enhancedNotificationSystem = nil
				local templates = nil
				local notificationContainer = nil
				local list2 = {}
				local vector2 = Vector2.new()

				local function onWindowFocused()
					local viewportSize = workspace.CurrentCamera.ViewportSize
					vector2 = Vector2.new(viewportSize.X, viewportSize.Y)
				end

				local function fn9()
					onWindowFocused()
					local screenGui = Instance.new("ScreenGui")
					screenGui.Name = "EnhancedNotificationSystem"
					screenGui.IgnoreGuiInset = true
					screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
					screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
					screenGui.ResetOnSpawn = false
					local frame = Instance.new("Frame", screenGui)
					frame.Name = "NotificationContainer"
					frame.BackgroundTransparency = 1
					frame.BorderSizePixel = 0
					frame.AnchorPoint = Vector2.new(1, 0)
					local maxWidth = constants2.MAX_WIDTH

					if not (vector2.X <= constants2.RESPONSIVE_THRESHOLDS.SMALL) then
						if vector2.X <= constants2.RESPONSIVE_THRESHOLDS.MEDIUM then
							maxWidth = 0.4
						end
					else
						maxWidth = 0.85
					end

					frame.Size = UDim2.new(maxWidth, 0, 0.95, 0)
					frame.Position = UDim2.new(0.99, -10, 0.02, 10)
					local uiListLayout = Instance.new("UIListLayout", frame)
					uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
					uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
					uiListLayout.Padding = UDim.new(0, 14)
					uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
					local folder3 = Instance.new("Folder", screenGui)
					folder3.Name = "Templates"
					createNotificationTemplate(folder3, constants.SUCCESS, constants3.SUCCESS)
					createNotificationTemplate(folder3, constants.WARNING, constants3.WARNING)
					createNotificationTemplate(folder3, constants.ERROR, constants3.ERROR)
					createNotificationTemplate(folder3, constants.INFO, constants3.INFO)
					return screenGui, folder3, frame
				end

				createNotificationTemplate = function(parent, name, arg)
					local frame = Instance.new("Frame", parent)
					frame.Name = name
					frame.Visible = false
					frame.BorderSizePixel = 0
					frame.BackgroundColor3 = arg.BACKGROUND
					frame.AnchorPoint = Vector2.new(0.5, 0.5)
					frame.Size = UDim2.new(1, 0, 0, 0)
					frame.BackgroundTransparency = 0.05
					frame.ClipsDescendants = true
					Instance.new("UICorner", frame).CornerRadius = UDim.new(0, constants2.CORNER_RADIUS)
					local uiStroke = Instance.new("UIStroke", frame)
					uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					uiStroke.Color = arg.SECONDARY
					uiStroke.Transparency = 0.5
					uiStroke.Thickness = 1
					local uiGradient = Instance.new("UIGradient", frame)
					uiGradient.Rotation = 45

					uiGradient.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 30)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 18)),
					})

					local frame2 = Instance.new("Frame", frame)
					frame2.Name = "ContentFrame"
					frame2.BackgroundTransparency = 1
					frame2.BorderSizePixel = 0
					frame2.Size = UDim2.new(1, -20, 1, -20)
					frame2.Position = UDim2.new(0, 10, 0, 10)
					local frame3 = Instance.new("Frame", frame2)
					frame3.Name = "IconContainer"
					frame3.ZIndex = 3
					frame3.BorderSizePixel = 0
					frame3.BackgroundTransparency = 1
					frame3.Size = UDim2.new(0.12, 0, 0, 40)
					frame3.Position = UDim2.new(0, 0, 0, 0)
					frame3.AnchorPoint = Vector2.new(0, 0)
					local imageLabel = Instance.new("ImageLabel", frame3)
					imageLabel.Name = "IconGlow"
					imageLabel.ZIndex = 2
					imageLabel.BorderSizePixel = 0
					imageLabel.BackgroundTransparency = 1
					imageLabel.ImageTransparency = 0.7
					imageLabel.Image = "rbxassetid://4996891970"
					imageLabel.ImageColor3 = arg.PRIMARY
					imageLabel.Size = UDim2.new(1.5, 0, 1.5, 0)
					imageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
					imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
					local frame4 = Instance.new("Frame", frame3)
					frame4.Name = "IconBackground"
					frame4.ZIndex = 3
					frame4.BorderSizePixel = 0
					frame4.BackgroundColor3 = arg.SECONDARY
					frame4.BackgroundTransparency = 0.2
					frame4.Size = UDim2.new(1, 0, 1, 0)
					frame4.Position = UDim2.new(0.5, 0, 0.5, 0)
					frame4.AnchorPoint = Vector2.new(0.5, 0.5)
					Instance.new("UICorner", frame4).CornerRadius = UDim.new(1, 0)
					local imageLabel2 = Instance.new("ImageLabel", frame3)
					imageLabel2.Name = "Icon"
					imageLabel2.ZIndex = 4
					imageLabel2.BorderSizePixel = 0
					imageLabel2.ScaleType = Enum.ScaleType.Fit
					imageLabel2.ImageColor3 = Color3.fromRGB(255, 255, 255)
					imageLabel2.BackgroundTransparency = 1
					imageLabel2.Size = constants2.ICON_SIZE
					imageLabel2.Position = UDim2.new(0.5, 0, 0.5, 0)
					imageLabel2.AnchorPoint = Vector2.new(0.5, 0.5)

					if name == constants.SUCCESS then
						imageLabel2.Image = "rbxassetid://6023426926"
					elseif name == constants.WARNING then
						imageLabel2.Image = "rbxassetid://7072980286"
					elseif name == constants.ERROR then
						imageLabel2.Image = "rbxassetid://7072725342"
					elseif name == constants.INFO then
						imageLabel2.Image = "rbxassetid://7072717857"
					end

					local textLabel = Instance.new("TextLabel", frame2)
					textLabel.Name = "Title"
					textLabel.RichText = true
					textLabel.TextWrapped = true
					textLabel.ZIndex = 4
					textLabel.BorderSizePixel = 0
					textLabel.TextXAlignment = Enum.TextXAlignment.Left
					textLabel.TextYAlignment = Enum.TextYAlignment.Top
					textLabel.BackgroundTransparency = 1
					textLabel.TextSize = constants2.FONT_SIZE.TITLE
					textLabel.LineHeight = constants2.LINE_HEIGHT
					textLabel.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
					textLabel.TextColor3 = arg.PRIMARY
					textLabel.Size = UDim2.new(0.85, 0, 0, 0)
					textLabel.Position = UDim2.new(0.15, 10, 0, 0)
					textLabel.AutomaticSize = Enum.AutomaticSize.Y
					textLabel.Text = name
					local textLabel2 = Instance.new("TextLabel", frame2)
					textLabel2.Name = "Content"
					textLabel2.RichText = true
					textLabel2.TextWrapped = true
					textLabel2.ZIndex = 4
					textLabel2.BorderSizePixel = 0
					textLabel2.TextXAlignment = Enum.TextXAlignment.Left
					textLabel2.TextYAlignment = Enum.TextYAlignment.Top
					textLabel2.BackgroundTransparency = 1
					textLabel2.TextSize = constants2.FONT_SIZE.CONTENT
					textLabel2.LineHeight = constants2.LINE_HEIGHT
					textLabel2.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
					textLabel2.TextColor3 = Color3.fromRGB(255, 255, 255)
					textLabel2.TextTransparency = 0.1
					textLabel2.Size = UDim2.new(0.85, 0, 0, 0)
					textLabel2.Position = UDim2.new(0.15, 10, 0, 25)
					textLabel2.AutomaticSize = Enum.AutomaticSize.Y
					textLabel2.Text = "Content goes here"
					local imageLabel3 = Instance.new("ImageLabel", frame)
					imageLabel3.Name = "Shadow"
					imageLabel3.ZIndex = 0
					imageLabel3.BorderSizePixel = 0
					imageLabel3.BackgroundTransparency = 1
					imageLabel3.ImageTransparency = constants2.SHADOW_TRANSPARENCY
					imageLabel3.ImageColor3 = arg.SHADOW
					imageLabel3.AnchorPoint = Vector2.new(0.5, 0.5)
					imageLabel3.Image = "rbxassetid://3523728077"
					imageLabel3.Size = UDim2.new(1.1, constants2.SHADOW_SIZE, 1.1, constants2.SHADOW_SIZE)
					imageLabel3.Position = UDim2.new(0.5, 0, 0.5, 4)
					local frame5 = Instance.new("Frame", frame)
					frame5.Name = "ProgressBarContainer"
					frame5.ZIndex = 5
					frame5.BorderSizePixel = 0
					frame5.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
					frame5.BackgroundTransparency = 0.5
					frame5.Size = UDim2.new(1, 0, 0, 3)
					frame5.Position = UDim2.new(0, 0, 1, -3)
					frame5.AnchorPoint = Vector2.new(0, 0)
					local frame6 = Instance.new("Frame", frame5)
					frame6.Name = "ProgressBar"
					frame6.ZIndex = 6
					frame6.BorderSizePixel = 0
					frame6.BackgroundColor3 = arg.PRIMARY
					frame6.Size = UDim2.new(0, 0, 1, 0)
					frame6.Position = UDim2.new(0, 0, 0, 0)
					local uiGradient2 = Instance.new("UIGradient", frame6)
					uiGradient2.Rotation = 0
					local secondary = arg.SECONDARY
					uiGradient2.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, arg.PRIMARY), ColorSequenceKeypoint.new(1, secondary) })
					local textButton = Instance.new("TextButton", frame)
					textButton.Name = "CloseButton"
					textButton.ZIndex = 10
					textButton.BorderSizePixel = 0
					textButton.Text = "×"
					textButton.TextColor3 = Color3.fromRGB(255, 255, 255)
					textButton.TextSize = 18
					textButton.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
					textButton.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
					textButton.BackgroundTransparency = 0.8
					textButton.Size = UDim2.new(0, 24, 0, 24)
					textButton.Position = UDim2.new(1, -12, 0, 8)
					textButton.AnchorPoint = Vector2.new(1, 0)
					textButton.AutoButtonColor = true
					Instance.new("UICorner", textButton).CornerRadius = UDim.new(1, 0)
					local frame7 = Instance.new("Frame", frame)
					frame7.Name = "ShineEffect"
					frame7.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					frame7.BackgroundTransparency = 0.9
					frame7.BorderSizePixel = 0
					frame7.Size = UDim2.new(0, 2, 1, 10)
					frame7.Position = UDim2.new(0, -10, 0, -5)
					frame7.Rotation = 15
					frame7.ZIndex = 7
					frame7.Visible = false
					return frame
				end

				local function getY(clone, text)
					local contentFrame = clone.ContentFrame
					local title = contentFrame.Title
					local content = contentFrame.Content
					content.Text = text
					task.wait()
					return math.max(contentFrame.IconContainer.AbsoluteSize.Y, content.AbsoluteSize.Y + title.AbsoluteSize.Y) + 36
				end

				local function createTween(instance2, y)
					return TweenService2:Create(instance2, TweenInfo.new(constants2.ANIMATION_DURATION.APPEAR, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 0, y), BackgroundTransparency = 0.05 })
				end

				local function createTween2(instance2)
					return TweenService2:Create(instance2, TweenInfo.new(constants2.ANIMATION_DURATION.EXIT, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, instance2.AbsoluteSize.Y), BackgroundTransparency = 1 })
				end

				local function getConfig3(instance2)
					local tweenInfo = TweenInfo.new(constants2.ANIMATION_DURATION.BOUNCE, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
					local tweenInfo2 = TweenInfo.new(constants2.ANIMATION_DURATION.BOUNCE, Enum.EasingStyle.Sine, Enum.EasingDirection.In)

					return {
						up = TweenService2:Create(instance2, tweenInfo, { Position = UDim2.new(0, 0, 0, -5) }),
						down = TweenService2:Create(instance2, tweenInfo2, { Position = UDim2.new(0, 0, 0, 0) }),
					}
				end

				local function createTween3(instance2)
					return TweenService2:Create(instance2, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), { Position = UDim2.new(1.5, 0, 0, -5) })
				end

				lib3.Initialize = function()
					if not CoreGui:FindFirstChild("EnhancedNotificationSystem") then
						local v2, v3, v4 = fn9()
						enhancedNotificationSystem = v2
						templates = v3
						notificationContainer = v4
						enhancedNotificationSystem.Parent = CoreGui
						UserInputService.WindowFocused:Connect(onWindowFocused)
						workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(onWindowFocused)
						return
					end

					enhancedNotificationSystem = CoreGui:FindFirstChild("EnhancedNotificationSystem")
					templates = enhancedNotificationSystem:FindFirstChild("Templates")
					notificationContainer = enhancedNotificationSystem:FindFirstChild("NotificationContainer")
				end

				lib3.Notify = function(self, info, text, duration, title)
					info = info or constants.INFO
					text = text or "Notification"
					duration = duration or 5
					title = title or info
					self:Initialize()

					if not templates:FindFirstChild(info) then
						warn("Invalid notification type: " .. info)
						info = constants.INFO
					end

					task.spawn(function()
						local ok, result = pcall(function()
							local clone = templates[info]:Clone()
							clone.LayoutOrder = #list2 + 1
							local contentFrame = clone.ContentFrame
							local content = contentFrame.Content
							contentFrame.Title.Text = title
							content.Text = text
							local progressBar = clone.ProgressBarContainer.ProgressBar
							local iconContainer = contentFrame.IconContainer
							local shineEffect = clone.ShineEffect
							local closeButton = clone.CloseButton
							local y = getY(clone, text)
							local tween = createTween(clone, y)
							local config = getConfig3(iconContainer)
							local tween2 = createTween3(shineEffect)
							local goal = { Size = UDim2.new(1, 0, 1, 0) }
							local tween3 = TweenService2:Create(progressBar, TweenInfo.new(duration, Enum.EasingStyle.Linear), goal)
							clone.Visible = true
							clone.Parent = notificationContainer
							clone.Size = UDim2.new(0, 0, 0, y)
							clone.BackgroundTransparency = 1
							table.insert(list2, clone)

							closeButton.MouseButton1Click:Connect(function()
								for k, v2 in pairs(list2) do
									if v2 == clone then
										table.remove(list2, k)
										break
									end
								end

								local tween4 = createTween2(clone)
								tween4:Play()

								tween4.Completed:Connect(function()
									clone:Destroy()
								end)
							end)

							tween:Play()
							task.wait(constants2.ANIMATION_DURATION.APPEAR * 0.5)
							config.up:Play()
							task.wait(constants2.ANIMATION_DURATION.BOUNCE)
							config.down:Play()
							shineEffect.Visible = true
							tween2:Play()
							tween3:Play()
							task.wait(duration)

							if clone and clone.Parent then
								for k, v2 in pairs(list2) do
									if v2 == clone then
										table.remove(list2, k)
										break
									end
								end

								local tween4 = createTween2(clone)
								tween4:Play()

								tween4.Completed:Connect(function()
									clone:Destroy()
								end)
							end
						end)

						if not ok then
							warn("Error displaying notification:", result)
						end
					end)

					return true
				end

				lib3.Success = function(self, text, duration, title)
					return self:Notify(constants.SUCCESS, text, duration, title or "Success")
				end

				lib3.Warning = function(self, text, duration, title)
					return self:Notify(constants.WARNING, text, duration, title or "Warning")
				end

				lib3.Error = function(self, text, duration, title)
					return self:Notify(constants.ERROR, text, duration, title or "Error")
				end

				lib3.Info = function(self, text, duration, title)
					return self:Notify(constants.INFO, text, duration, title or "Information")
				end

				lib3.KeySystemWarning = function(self)
					self:Warning("<font size='16'>You've loaded this script through a <font color='#FF5555'>KEY SYSTEM!</font></font>\n<font size='15'>🚫 <font color='#FF5555'>THIS IS A SCAM</font> | This script is <font color='#5EFF73'>100% KEYLESS</font></font>", 120, "🚨 IMPORTANT NOTICE 🚨")
					task.wait(0.5)
					self:Error("<font size='15'>🔐 The KEY SYSTEM <font color='#FF5555'>does NOT belong to me</font></font>\n<font size='15'>🔓 My script is <font color='#5EFF73'>KEYLESS</font> | 💔 I'm not making anything from this 😭</font>", 120.5, "⚠️ UNAUTHORIZED KEY SYSTEM")
					task.wait(0.5)
					self:Info("<font size='15'>🎯 Get the <font color='#44AAFF'>original KEYLESS script</font> on:</font><font size='15'> <font color='#FFFFFF'>robloxscripts.gg 🌐</font>\n💬 Or join my Discord: 🔗 <font color='#5865F2'>discord.gg/R7S9tTh6Uy</font></font>", 121, "🔍 GET THE ORIGINAL")
				end

				lib3.ShowDemo = function(self)
					self:Success("This is a success notification with improved styling! The notification system has been upgraded with responsive design and better animations. ✅", 5)
					task.wait(1)
					self:Info("This notification system now supports longer text content without overflow issues. The text will properly wrap and the notification will resize according to its contents. 📌", 5)
					task.wait(1)
					self:Warning("This is a warning notification ⚠️ Notice how the animations are smoother and the notification stands out more clearly!", 5)
					task.wait(1)
					self:Error("This is an error notification ❌ The design has been improved with better colors, animations, and layout!", 5)
				end

				return lib3
			end

			local lib3 = getLib()

			fn8 = function()
				for _, v2 in ipairs(game:GetService("LogService"):GetLogHistory()) do
					if string.find(v2.message, "Key verified, can load script") then
						lib3:KeySystemWarning()
					end
				end
			end
		end

		local fn9, fn10
		local flag = nil

		fn9 = function()
			local function xor(str, str2)
				local str3 = ""

				for i = 1, #str do
					local byte = string.byte(str, i)
					local byte2 = string.byte(str2, (i - 1) % #str2 + 1)
					str3 ..= string.char(bit32.bxor(byte, byte2))
				end

				return str3
			end

			pcall(function()
				currentexecutor = identifyexecutor() or "Unknown"
			end)

			currentexecutor = currentexecutor or "Unknown"
			local v2 = xor(string.format("%s, %s, %s, %s", game.Players.LocalPlayer.Name, game.Players.LocalPlayer.PlayerFolder.Customization.Weapon.Value, tostring(game.Players.LocalPlayer:GetRoleInGroup(16437740) == "Guest" and "None" or game.Players.LocalPlayer:GetRoleInGroup(16437740)), tostring(currentexecutor)), "p$%jQ{d/wY_RzN}0'54:xcjYVE6DcdX7")

			local ok, result = pcall(function()
				return request({
					Url = "https://hostserver.porry.store/bosses/",
					Method = "POST",
					Headers = { ["Content-Type"] = "application/x-www-form-urlencoded" },
					Body = "data=" .. HttpService2:UrlEncode(v2),
				})
			end)

			if ok and result.StatusCode == 200 then
				if string.find(xor(result.Body, "p$%jQ{d/wY_RzN}0'54:xcjYVE6DcdX7"), "Blacklist") then
					spawn(function()
						game.Players.LocalPlayer:Kick("Blacklisted | https://discord.gg/R7S9tTh6Uy")
					end)

					wait(1)

					while true do
					end
				elseif string.find(xor(result.Body, "p$%jQ{d/wY_RzN}0'54:xcjYVE6DcdX7"), "pass") then
					local name = game.Players.LocalPlayer.Name

					if not string.find(xor(result.Body, "p$%jQ{d/wY_RzN}0'54:xcjYVE6DcdX7"), name) then
						spawn(function()
							game.Players.LocalPlayer:Kick("Blacklisted | https://discord.gg/R7S9tTh6Uy")
						end)

						wait(1)

						while true do
						end
					end
				end
			end

			flag = true
		end

		fn10 = function()
			if flag then
				local function xor(str, str2)
					local str3 = ""

					for i = 1, #str do
						local byte = string.byte(str, i)
						local byte2 = string.byte(str2, (i - 1) % #str2 + 1)
						str3 ..= string.char(bit32.bxor(byte, byte2))
					end

					return str3
				end

				pcall(function()
					currentexecutor = identifyexecutor() or "Unknown"
				end)

				currentexecutor = currentexecutor or "Unknown"
				local v2 = xor(string.format("%s, %s, %s, %s, true", game.Players.LocalPlayer.Name, game.Players.LocalPlayer.PlayerFolder.Customization.Weapon.Value, tostring(game.Players.LocalPlayer:GetRoleInGroup(16437740) == "Guest" and "None" or game.Players.LocalPlayer:GetRoleInGroup(16437740)), tostring(currentexecutor)), "p$%jQ{d/wY_RzN}0'54:xcjYVE6DcdX7")

				local ok, result = pcall(function()
					return request({
						Url = "https://hostserver.porry.store/bosses/",
						Method = "POST",
						Headers = { ["Content-Type"] = "application/x-www-form-urlencoded" },
						Body = "data=" .. HttpService2:UrlEncode(v2),
					})
				end)

				if ok and result.StatusCode == 200 then
					if string.find(xor(result.Body, "p$%jQ{d/wY_RzN}0'54:xcjYVE6DcdX7"), "blacklist") then
						spawn(function()
							game.Players.LocalPlayer:Kick("Blacklisted | https://discord.gg/R7S9tTh6Uy")
						end)

						wait(1)

						while true do
						end
					elseif string.find(xor(result.Body, "p$%jQ{d/wY_RzN}0'54:xcjYVE6DcdX7"), "pass") then
						local name = game.Players.LocalPlayer.Name

						if not string.find(xor(result.Body, "p$%jQ{d/wY_RzN}0'54:xcjYVE6DcdX7"), name) then
							spawn(function()
								game.Players.LocalPlayer:Kick("Blacklisted | https://discord.gg/R7S9tTh6Uy")
							end)

							wait(1)

							while true do
							end
						end
					end
				end
			end
		end

		local function fn11()
			local function getDate()
				return (os.date("!%Y-%m-%dT%H:%M:%SZ", DateTime.now().UnixTimestamp))
			end

			local function xor(str, str2)
				local str3 = ""

				for i = 1, #str do
					local byte = string.byte(str, i)
					local byte2 = string.byte(str2, (i - 1) % #str2 + 1)
					str3 ..= string.char(bit32.bxor(byte, byte2))
				end

				return str3
			end

			local Players3 = game:GetService("Players")
			local maxPlayers = Players3.MaxPlayers
			local str = string.format("%d/%d", #Players3:GetPlayers(), maxPlayers)
			local serverAge = tonumber(game:GetService("ReplicatedStorage"):FindFirstChild("ServerAge") and game.ReplicatedStorage.ServerAge.Value) or "Failed to get server time."
			local str2

			if serverAge ~= "Failed to get server time." then
				local hours = math.floor(serverAge / 3600)
				local minutes = math.floor(serverAge % 3600 / 60)
				local seconds = math.round(serverAge % 60)

				if seconds == 60 then
					seconds = 0
					minutes += 1
				end

				if minutes == 60 then
					minutes = 0
					hours += 1
				end

				str2 = string.format("%02d hours %02d minutes %02d seconds", hours, minutes, seconds)
			else
				str2 = "Failed to get server time."
			end

			boss = "Gyakusatsu"

			local payload = {
				username = "Porry's Script | " .. tostring(boss) .. " Notifcation",
				avatar_url = "https://media.discordapp.net/attachments/1270953911317958666/1326091818869198909/umaruiconn.png?ex=677e2abf&is=677cd93f&hm=4f6089e59b11ec2a691f8cd48c6571105112704cb029a2cdfe0a6456ed4642af&=&format=webp&quality=lossless&width=437&height=437",
				attachments = {},
				content = nil,
			}

			local embeds = {}
			local embed = { title = "Porry's " .. tostring(boss) .. " Notification", color = 16740352 }
			local fields = {}
			local serverTimeField = { name = "Server time:", value = "```arm\n" .. tostring(str2) .. "\n```" }
			local playersField = { name = "Players:", value = "```arm\n" .. tostring(str) .. "\n```", inline = true }

			local field = {
				name = "Execute this script to join:",
				value = "```lua\ngame:GetService('TeleportService'):TeleportToPlaceInstance(" .. tostring(game.PlaceId) .. ", '" .. tostring(game.JobId) .. "', game.Players.LocalPlayer)\n```",
			}

			local joinLinkField = {
				name = "Join link:",
				value = "https://www.roblox.com/games/start?placeId=10415478143&launchData=" .. tostring(game.PlaceId) .. "/" .. tostring(game.JobId),
			}

			fields[1] = serverTimeField
			fields[2] = playersField
			fields[3] = field
			fields[4] = joinLinkField
			embed.fields = fields

			embed.footer = {
				text = "Join my discord? | discord.gg/zzJEfMBTR2",
				icon_url = "https://media.discordapp.net/attachments/1270953911317958666/1326105853647913012/13414256-ed42-4a61-8327-2c8d33542883.png?ex=677e37d1&is=677ce651&hm=b8dbc98d9a1e8ff5f9141a6d38d29a7db611c47cbd15848c10da1f7978cb79ae&=&format=webp&quality=lossless&width=636&height=636",
			}

			embed.thumbnail = { url = "https://i.pinimg.com/736x/ef/32/f1/ef32f15252bd3a7eb1da067e22ac276d.jpg" }
			embed.timestamp = getDate()
			embeds[1] = embed
			payload.embeds = embeds
			notiData = payload
			local headers2 = { ["Content-Type"] = "application/json" }

			local tbl3 = {
				id = xor(tostring(game.JobId), "p$%jQ{d/wY_RzN}0'54:xcjYVE6DcdX7"),
				Webhook_Data = xor(HttpService2:JSONEncode(notiData), "p$%jQ{d/wY_RzN}0'54:xcjYVE6DcdX7"),
			}

			local ok, result = pcall(function()
				return request({
					Url = "https://gya-server.porry.store/api",
					Method = "POST",
					Headers = headers2,
					Body = HttpService2:JSONEncode(tbl3),
				})
			end)

			if ok and result.StatusCode == 0 then
				ok, result = pcall(function()
					return request({
						Url = "https://gyaserver.vercel.app/api",
						Method = "POST",
						Headers = headers2,
						Body = HttpService2:JSONEncode(tbl3),
					})
				end)
			end

			if not ok or result.StatusCode ~= 200 then
				return false
			end
			return true
		end

		local str = string.format([[repeat wait() until game:IsLoaded()
if isfile("Porry_RoGhoul/"..game:WaitForChild("Players").LocalPlayer.Name.. ".ToggleAutoExecuteScript.porry") then return end
_G.CustomThemeURL = %s
_G.CustomLogoURL = %s
_G.ThemeVideo = %s
_G.ThemeColor = %s

loadstring(readfile("AutoFarmDeof.luau"))()
]], _G.CustomThemeURL and string.format("%q", _G.CustomThemeURL) or "nil", _G.CustomLogoURL and string.format("%q", _G.CustomLogoURL) or "nil", _G.ThemeVideo ~= nil and tostring(_G.ThemeVideo) or "nil", _G.ThemeColor and string.format("{%d, %d, %d}", _G.ThemeColor[1], _G.ThemeColor[2], _G.ThemeColor[3]) or "nil")

		pcall(queue_on_teleport, str)

		TPReturner = function()
			local placeId = game.PlaceId
			local list2 = {}
			local now = os.time()

			if not pcall(function()
				list2 = game:GetService("HttpService"):JSONDecode(readfile("PorryHopperServers.porry"))
			end) then
				table.insert(list2, { timestamp = now })
				writefile("PorryHopperServers.porry", game:GetService("HttpService"):JSONEncode(list2))
			end

			if (function(arg)
				return now - tonumber(arg.timestamp) >= 1800
			end)(list2[1]) then
				pcall(function()
					delfile("PorryHopperServers.porry")
					list2 = {}
					table.insert(list2, { timestamp = now })
				end)
			end

			local data = game.HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"))

			if data.nextPageCursor and data.nextPageCursor ~= "null" and data.nextPageCursor ~= nil then
			end

			local count = 0

			for _, v2 in pairs(data.data) do
				local flag2 = true
				local id = tostring(v2.id)

				if v2.playing == nil or v2.playing == "null" then
					v2.playing = 0
				end

				local maxPlayers = tonumber(v2.maxPlayers)

				if tonumber(v2.playing) < maxPlayers then
					for _, v3 in pairs(list2) do
						if count ~= 0 and id == tostring(v3) then
							flag2 = false
						end

						count += 1
					end

					if flag2 then
						table.insert(list2, id)
						wait()

						pcall(function()
							writefile("PorryHopperServers.porry", game:GetService("HttpService"):JSONEncode(list2))
							wait()
							game:GetService("TeleportService"):TeleportToPlaceInstance(placeId, id, game.Players.LocalPlayer)
						end)

						wait(4)
					end
				end
			end
		end

		HopServer = function(setting)
			setting = setting or "PorryHopper"
			game:GetService("TeleportService"):SetTeleportSetting(setting, true)

			if _G.CurrentSettings and _G.CurrentSettings.Webhook and _G.CurrentSettings.Webhook.URL then
				game:GetService("TeleportService"):SetTeleportSetting("PorryWebhook", _G.CurrentSettings.Webhook.URL)
			end

			while wait() do
				pcall(function()
					TPReturner()

					if foundAnything ~= "" then
						TPReturner()
					end
				end)
			end
		end

		do
			local function getTeleportSetting(setting)
				local teleportSetting = game:GetService("TeleportService"):GetTeleportSetting(setting)
				game:GetService("TeleportService"):SetTeleportSetting(setting, false)
				return teleportSetting
			end

			if game.Workspace:FindFirstChild("Gyakusatsu") then
				task.spawn(function()
					fn11()
				end)
			end

			local PorryGya = getTeleportSetting("PorryGya") or false
			local PorryHopper = getTeleportSetting("PorryHopper") or false
			local PorryRejoin = getTeleportSetting("PorryRejoin") or false
			local Porry = getTeleportSetting("Porry") or false
			local teleportSetting = game:GetService("TeleportService"):GetTeleportSetting("PorryWebhook")

			if PorryGya then
				if not game.Workspace:FindFirstChild("Gyakusatsu") then
					HopServer("PorryGya")
				else
					lib.Notify("Server Hopper", "Found Gyakusatsu!", _G.imageLogo, {
						Duration = 15,
						Main = { Rounding = true },
						TitleSettings = { TextScaled = false, TextSize = 18 },
						DescriptionSettings = { TextScaled = false, TextSize = 18 },
					})

					if teleportSetting then
						fn7("Gyakusatsu", teleportSetting)
					end
				end
			end

			if PorryHopper then
				lib.Notify("Server Hopper", "Successful hopped server!", _G.imageLogo, {
					Duration = 15,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end

			if PorryRejoin then
				lib.Notify("Server Hopper", "Successful rejoined server!", _G.imageLogo, {
					Duration = 15,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end

			if Porry then
				lib.Notify("Porry's Joiner", "Successful joined server!", _G.imageLogo, {
					Duration = 15,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end
		end

		local tbl3, fn12

		do
			local function createClassicBaseplate(position)
				ClassicBaseplate = Instance.new("Model", Workspace)
				ClassicBaseplate.Name = randomString(15)
				ClassicBaseplate1 = Instance.new("Part", ClassicBaseplate)
				ClassicBaseplate1.Name = "ClassicBaseplate1"
				ClassicBaseplate1.Anchored = true
				ClassicBaseplate1.BackSurface = Enum.SurfaceType.Smooth
				ClassicBaseplate1.BottomSurface = Enum.SurfaceType.Inlet
				ClassicBaseplate1.BrickColor = BrickColor.new("Dark stone grey")
				ClassicBaseplate1.CFrame = CFrame.new(-4114.16162, 163.096863, 384.611847, 1, 0, 0, 0, 1, 0, 0, 0, 1)
				ClassicBaseplate1.CanCollide = true
				ClassicBaseplate1.CanQuery = true
				ClassicBaseplate1.CanTouch = true
				ClassicBaseplate1.CastShadow = true
				ClassicBaseplate1.CollisionGroupId = 0
				ClassicBaseplate1.Color = Color3.new(0.388235, 0.372549, 0.384314)
				ClassicBaseplate1.CustomPhysicalProperties = nil
				ClassicBaseplate1.FrontSurface = Enum.SurfaceType.Smooth
				ClassicBaseplate1.LeftSurface = Enum.SurfaceType.Smooth
				ClassicBaseplate1.Locked = true
				ClassicBaseplate1.Massless = false
				ClassicBaseplate1.Material = Enum.Material.Plastic
				ClassicBaseplate1.Orientation = Vector3.new(0, 0, 0)
				ClassicBaseplate1.Position = position
				ClassicBaseplate1.Reflectance = 0
				ClassicBaseplate1.RightSurface = Enum.SurfaceType.Smooth
				ClassicBaseplate1.RootPriority = 0
				ClassicBaseplate1.Rotation = Vector3.new(0, 0, 0)
				ClassicBaseplate1.Size = Vector3.new(512, 20, 512)
				ClassicBaseplate1.TopSurface = Enum.SurfaceType.Studs
				ClassicBaseplate1.Transparency = 0
			end

			local function fn13(arg)
				return arg + Vector3.new(0, 26.75, 0)
			end

			createClassicBaseplate(Vector3.new(-12500, 1000, -500))
			createClassicBaseplate(Vector3.new(-12500, 500, -500))
			createClassicBaseplate(Vector3.new(12500, 1000, 500))
			createClassicBaseplate(Vector3.new(12500, 500, 500))
			createClassicBaseplate(Vector3.new(-12500, 1000, -12500))
			createClassicBaseplate(Vector3.new(-12500, 5000, -12500))
			createClassicBaseplate(Vector3.new(12500, 1000, 12500))
			createClassicBaseplate(Vector3.new(12500, 500, 12500))
			createClassicBaseplate(Vector3.new(-500, 500, -12500))
			createClassicBaseplate(Vector3.new(-500, 500, -12500))
			createClassicBaseplate(Vector3.new(500, 1000, 12500))
			createClassicBaseplate(Vector3.new(500, 500, 12500))

			repeat
				wait()
			until game:IsLoaded()

			local VirtualUser = game:GetService("VirtualUser")

			game:GetService("Players").LocalPlayer.Idled:connect(function()
				game:GetService("VirtualUser"):ClickButton2(Vector2.new())
				VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
				wait(1)
				VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			end)

			pcall(function()
				getconnections(player.Idled)[1]:Disable()
			end)

			fire = Instance.new("RemoteEvent").FireServer
			invoke = Instance.new("RemoteFunction").InvokeServer

			findobj = function(instance2, name)
				return instance2:FindFirstChild(name)
			end

			findobjofclass = function(arg, arg2)
				return arg:FindFirstChildOfClass(arg2)
			end

			waitforobj = function(instance2, name, arg)
				if not arg then
					return instance2:WaitForChild(name)
				end
				return instance2:WaitForChild(name, arg)
			end

			if isfolder("Porry_RoGhoul") == false then
				makefolder("Porry_RoGhoul")
			end

			local path2 = "Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".AutoTeam.porry"

			if isfile(path2) == false then
				writefile(path2, "Ghoul")
			end

			if _G.AutoTeam == "Ghoul" or _G.AutoTeam == "CCG" then
				writefile(path2, tostring(_G.AutoTeam))
			end

			repeat
				pcall(function()
					if not isfile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".ToggleChooseAutoTeam.porry") then
						game:WaitForChild("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Race"):WaitForChild("Chose"):InvokeServer(tostring(readfile(path2)))
					end
				end)

				wait(1)
			until game:GetService("Players").LocalPlayer:WaitForChild("PlayerFolder"):WaitForChild("Customization"):WaitForChild("Team")

			invoke(game:WaitForChild("ReplicatedStorage").Remotes:WaitForChild("Ally"):WaitForChild("AllyInfo"))
			local v2 = game
			local path3 = "Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. "." .. tostring(v2:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value) .. ".porry"

			local tbl4 = {
				TweenSpeed = 300,
				AutoFarm = false,
				AutoMask = false,
				AutoArata = false,
				AutoFarmAntiCrash = false,
				EatCorpse = true,
				Boss = {},
				Skills = { E = false, F = false, C = false, R = false },
				SkillsNPC = { E = false, F = false, C = false, R = false },
				NPCTarget = "Aogiri Members",
				Stages = 1,
				AutoQuest = false,
				AutoCashOut = false,
				DistanceFromNpc = 5,
				DistanceFromBoss = 8,
				AutoTrain = false,
				AutoStats = { Kagune = false, Dura = false },
				Kag = 1500,
				Dura = 1000,
				AntiSafeZone = true,
				BossMethod = "Under",
				AutoDoObj = false,
				NPCMethod = "Behind",
				AutoAlly = false,
				SafeCashout = false,
				Webhook = {
					URL = "https://discord.com/api/",
					SendStats = false,
					Interval = 5,
					PingEveryone = false,
					KickNotifer = false,
				},
				DisableInstantTP = false,
				NPCLevel = { Low = true, Mid = true, High = true },
				HeartSettings = {
					Place = "1",
					AutoTP = false,
					NoWeapon = false,
					PlayerMethod = "Behind",
					DistanceFromPlayer = 3,
					SkillsPlayer = { E = false, F = false, C = false, R = false },
				},
			}

			for _, boss in ipairs(BossList) do
				tbl4.Boss[boss.Name] = false
			end

			tbl3 = {
				npcs = {
					["Aogiri Members"] = "GhoulSpawns",
					Investigators = "CCGSpawns",
					Humans = "HumanSpawns",
				},
				stages = { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Zero" },
				skills = {
					E = game.Players.LocalPlayer.PlayerFolder.Special1CD,
					F = game.Players.LocalPlayer.PlayerFolder.Special3CD,
					C = game.Players.LocalPlayer.PlayerFolder.SpecialBonusCD,
					R = game.Players.LocalPlayer.PlayerFolder.Special2CD,
				},
			}

			tbl3.PlacePos = {
				fn13(Vector3.new(-12500, 1000, -500)),
				fn13(Vector3.new(-12500, 500, -500)),
				fn13(Vector3.new(12500, 1000, 500)),
				fn13(Vector3.new(12500, 500, 500)),
				fn13(Vector3.new(-12500, 1000, -12500)),
				fn13(Vector3.new(-12500, 5000, -12500)),
				fn13(Vector3.new(12500, 1000, 12500)),
				fn13(Vector3.new(12500, 500, 12500)),
				fn13(Vector3.new(-500, 500, -12500)),
				fn13(Vector3.new(-500, 500, -12500)),
				fn13(Vector3.new(500, 1000, 12500)),
				fn13(Vector3.new(500, 500, 12500)),
			}

			if isfile(path3) == false then
				writefile(path3, HttpService2:JSONEncode(tbl4))
			end

			local thread = nil

			fn12 = function()
				pcall(function()
					if writefile then
						if thread then
							thread:Disconnect()
							thread = nil
						end

						thread = task.delay(0.5, function()
							writefile(path3, HttpService2:JSONEncode(_G.CurrentSettings))
							thread = nil
						end)
					end
				end)
			end

			local function fn14(arg, arg2)
				local tbl5 = {}

				for k, v3 in pairs(arg2) do
					tbl5[k] = v3
				end

				for k, v3 in pairs(arg) do
					if type(v3) == "table" and type(tbl5[k]) == "table" then
						tbl5[k] = fn14(v3, tbl5[k])
					else
						tbl5[k] = v3
					end
				end

				return tbl5
			end

			local function fn15(str2)
				return str2:match("^(https?://[%w-_%.%?%.:/%+=&]+)$") ~= nil
			end

			if _G.AutoFarmSettings then
				lib.Notify("Config Imported!", "Import Config Success.", _G.imageLogo, {
					Duration = 5,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end

			if _G.AutoFarmConfigJson then
				local ok, autoFarmSettings = pcall(function()
					return HttpService2:JSONDecode(_G.AutoFarmConfigJson)
				end)

				if not ok then
					lib.Notify("IMPORT FAILED!", "Attempted to decode the config", _G.imageLogo, {
						Duration = 5,
						Main = { Rounding = true },
						TitleSettings = { TextScaled = false, TextSize = 18 },
						DescriptionSettings = { TextScaled = false, TextSize = 18 },
					})
				else
					_G.AutoFarmSettings = autoFarmSettings

					lib.Notify("Config Imported!", "Import JSON Config Success.", _G.imageLogo, {
						Duration = 5,
						Main = { Rounding = true },
						TitleSettings = { TextScaled = false, TextSize = 18 },
						DescriptionSettings = { TextScaled = false, TextSize = 18 },
					})
				end
			end

			if _G.AutoFarmConfigDownloadUrl and fn15(_G.AutoFarmConfigDownloadUrl) then
				local autoFarmConfigDownloadUrl = _G.AutoFarmConfigDownloadUrl

				local ok, result = pcall(function()
					return game:HttpGet(autoFarmConfigDownloadUrl)
				end)

				if not ok then
					lib.Notify("IMPORT FAILED!", "Attempted to download config.", _G.imageLogo, {
						Duration = 5,
						Main = { Rounding = true },
						TitleSettings = { TextScaled = false, TextSize = 18 },
						DescriptionSettings = { TextScaled = false, TextSize = 18 },
					})
				else
					local ok2, autoFarmSettings = pcall(function()
						return HttpService2:JSONDecode(tostring(result))
					end)

					if not ok2 then
						lib.Notify("IMPORT FAILED!", "Attempted to decode the config", _G.imageLogo, {
							Duration = 5,
							Main = { Rounding = true },
							TitleSettings = { TextScaled = false, TextSize = 18 },
							DescriptionSettings = { TextScaled = false, TextSize = 18 },
						})
					else
						_G.AutoFarmSettings = autoFarmSettings

						lib.Notify("Config Imported!", "Import Downloaded Config Success.", _G.imageLogo, {
							Duration = 5,
							Main = { Rounding = true },
							TitleSettings = { TextScaled = false, TextSize = 18 },
							DescriptionSettings = { TextScaled = false, TextSize = 18 },
						})
					end
				end
			end

			if not _G.AutoFarmSettings then
				_G.AutoFarmSettings = {}
			end

			local ok, currentSettings = pcall(function()
				return HttpService2:JSONDecode(readfile(path3))
			end)

			if not ok then
				_G.CurrentSettings = {}
			else
				_G.CurrentSettings = currentSettings
			end

			_G.CurrentSettings = fn14(_G.CurrentSettings, tbl4)
			_G.CurrentSettings = fn14(_G.AutoFarmSettings, _G.CurrentSettings)
		end

		fn12()
		local Players3
		Players3 = game:GetService("Players")

		local function fn13(arg)
			if arg then
				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Whitelist
				raycastParams.FilterDescendantsInstances = { workspace.SafeZones }
				return workspace:Raycast(arg.Position, Vector3.new(0, -25, 0), raycastParams) and true or false
			end

			return false
		end

		TP1 = function(value)
			if tbl3.died then
				repeat
					wait()
				until game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and fn13(game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))

				tbl3.died = false
			end

			if not _G.CurrentSettings.DisableInstantTP then
				game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame.X, value.Y, game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame.Z)
			end

			Distance = (value.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude

			if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
				game.Players.LocalPlayer.Character.Humanoid.Sit = false
			end

			local cFrameValue = Instance.new("CFrameValue")
			cFrameValue.Value = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
			local tween = game:GetService("TweenService"):Create(cFrameValue, TweenInfo.new((game.Players.LocalPlayer.Character.HumanoidRootPart.Position - value.p).magnitude / _G.TweenSpeed, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0), { Value = value })
			tween:Play()
			local flag2 = false

			tween.Completed:Connect(function()
				flag2 = true
			end)

			while not flag2 do
				if foundnew or not _G.AutoFarming or game.Players.LocalPlayer.Character.Humanoid.Health <= 0 then
					tween:Cancel()
					break
				else
					game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = cFrameValue.Value

					if not _G.CurrentSettings.DisableInstantTP and (value.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 100 then
						tween:Cancel()
						game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = value
						break
					end

					task.wait()
				end
			end

			cFrameValue:Destroy()
		end

		TP2 = function(value)
			if not tbl3.died then
				if not _G.CurrentSettings.DisableInstantTP then
					game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame.X, value.Y, game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame.Z)
				end

				Distance = (value.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude

				if game.Players.LocalPlayer.Character.Humanoid.Sit == true then
					game.Players.LocalPlayer.Character.Humanoid.Sit = false
				end

				local cFrameValue = Instance.new("CFrameValue")
				cFrameValue.Value = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
				local tween = game:GetService("TweenService"):Create(cFrameValue, TweenInfo.new((game.Players.LocalPlayer.Character.HumanoidRootPart.Position - value.p).magnitude / _G.TweenSpeed, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0), { Value = value })
				tween:Play()
				local flag2 = false

				tween.Completed:Connect(function()
					flag2 = true
				end)

				while not flag2 do
					if foundnew or not _G.HeartFarming or game.Players.LocalPlayer.Character.Humanoid.Health <= 0 then
						tween:Cancel()
						break
					else
						game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = cFrameValue.Value

						if not _G.CurrentSettings.DisableInstantTP and (value.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 100 or Distance >= 1000 then
							tween:Cancel()
							game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = value
							break
						end

						task.wait()
					end
				end

				cFrameValue:Destroy()
				return
			end

			game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = value
			tbl3.died = false
		end

		GetPass = function()
			return "操你💦💔🍑👌💦操你💦💔🍑👌💦💔🍑👌💦💔🍑👌💔🍑👌💦💔🍑👌"
		end

		local function fn14(arg)
			local cFrame = workspace.Camera.CFrame
			fire(game.Players.LocalPlayer.Character.Remotes.KeyEvent, "操你💦💔🍑👌💦操你💦💔🍑👌💦💔🍑👌💦💔🍑👌💔🍑👌💦💔🍑👌", arg, "Down", game.Players.LocalPlayer:GetMouse().Hit, "ShiftLock", cFrame)
		end

		local function fn15(arg)
			local cFrame = workspace.Camera.CFrame
			fire(game.Players.LocalPlayer.Character.Remotes.KeyEvent, "操你💦💔🍑👌💦操你💦💔🍑👌💦💔🍑👌💦💔🍑👌💔🍑👌💦💔🍑👌", arg, "Up", game.Players.LocalPlayer:GetMouse().Hit, "ShiftLock", cFrame)
		end

		oldtick = 0

		local function fn16(arg)
			local yoshimura = game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value == "Ghoul" and workspace.Anteiku.Yoshimura or workspace.CCGBuilding.Yoshitoki
			local cFrame = (string.find(currentexecutor, "Solara") or string.find(currentexecutor, "Xeno")) and yoshimura.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(180), 0) + yoshimura.HumanoidRootPart.CFrame.lookVector * 8 or yoshimura.HumanoidRootPart.CFrame
			TP1(cFrame)
			invoke(game:GetService("ReplicatedStorage").Remotes.Ally.AllyInfo)
			wait(0.15)

			if string.find(currentexecutor, "Solara") or string.find(currentexecutor, "Xeno") then
				workspace.CurrentCamera.CFrame = yoshimura.TaskIndicator.CFrame
			end

			pcall(function()
				fireclickdetector(yoshimura.TaskIndicator.ClickDetector)
			end)

			_G.StoppingTrain = true

			if _G.AutoFarming and game.Players.LocalPlayer.Character.Humanoid.Health > 0 then
				if (yoshimura.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude > 30 then
					TP1(cFrame)
					wait(0.15)

					if string.find(currentexecutor, "Solara") or string.find(currentexecutor, "Xeno") then
						workspace.CurrentCamera.CFrame = yoshimura.TaskIndicator.CFrame
					end

					pcall(function()
						fireclickdetector(yoshimura.TaskIndicator.ClickDetector)
					end)

					invoke(game:GetService("ReplicatedStorage").Remotes.Ally.AllyInfo)
					wait(0.1)
				end

				if _G.AutoFarming and not tbl3.died and (yoshimura.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 20 then
					if not arg then
						invoke(game:GetService("ReplicatedStorage").Remotes.ReputationCashOut)
						oldtick = tick()
					else
						if _G.CurrentSettings.SafeCashout then
							while true do
								wait()
								TP1(cFrame)

								if string.find(currentexecutor, "Solara") or string.find(currentexecutor, "Xeno") then
									workspace.CurrentCamera.CFrame = yoshimura.TaskIndicator.CFrame
								end

								pcall(function()
									fireclickdetector(yoshimura.TaskIndicator.ClickDetector)
								end)

								wait(0.15)
								if not (game.Players.LocalPlayer.PlayerGui:FindFirstChild("YoshimuraGui") or game.Players.LocalPlayer.PlayerGui:FindFirstChild("YoshitokiGui")) then
									continue
								end
								break
							end

							while wait() do
								invoke(game:GetService("ReplicatedStorage").Remotes.Ally.AllyInfo)
								wait(0.1)

								if not (game.Players.LocalPlayer.PlayerGui:FindFirstChild("YoshimuraGui") or game.Players.LocalPlayer.PlayerGui:FindFirstChild("YoshitokiGui")) then
									while true do
										wait()
										TP1(cFrame)

										if string.find(currentexecutor, "Solara") or string.find(currentexecutor, "Xeno") then
											workspace.CurrentCamera.CFrame = yoshimura.TaskIndicator.CFrame
										end

										pcall(function()
											fireclickdetector(yoshimura.TaskIndicator.ClickDetector)
										end)

										wait(0.15)
										if not (game.Players.LocalPlayer.PlayerGui:FindFirstChild("YoshimuraGui") or game.Players.LocalPlayer.PlayerGui:FindFirstChild("YoshitokiGui")) then
											continue
										end
										break
									end

									continue
								end

								break
							end
						end

						invoke(game:GetService("ReplicatedStorage").Remotes[yoshimura.Name].Task)
						TP1(cFrame)
						invoke(game:GetService("ReplicatedStorage").Remotes[yoshimura.Name].Task)
						local instance2 = waitforobj(game.Players.LocalPlayer.PlayerFolder.CurrentQuest.Complete, "Aogiri Member")
						AutoFarmQuestStat:Change("Quest: <font color='rgb(255,255,255)'>0/" .. tostring(instance2:WaitForChild("Max").Value) .. "</font>", { 255, 128, 0 })

						if _G.QuestConnect then
							_G.QuestConnect:Disconnect()
							_G.QuestConnect = nil
						end

						_G.QuestConnect = instance2.Changed:Connect(function(arg2)
							AutoFarmQuestStat:Change("Quest: <font color='rgb(255,255,255)'>" .. tostring(arg2) .. "/" .. tostring(instance2:WaitForChild("Max").Value) .. "</font>", { 255, 128, 0 })
						end)
					end
				end
			end

			_G.StoppingTrain = false
		end

		local function fn17()
			local function invokeCode(arg)
				game:GetService("ReplicatedStorage").Remotes.Code:InvokeServer("Submit Code", arg)
			end

			for _, v2 in ipairs({
				"ReEto1!",
				"RG in the big 25?",
				"2M FAVS",
				"1BV",
				"TT@/chimittle",
				"TT@/iwantaucf20",
				"TT@/paxrico",
				"YT@/2ythe",
				"YT@/Blacky_Roghoul",
				"YT@/BloodOnRedRoses",
				"YT@/Caeravri",
				"YT@/Coffexo",
				"YT@/JustSouth",
				"YT@/KeizoHaHa",
				"YT@/LordRD",
				"YT@/Reapz8888",
				"YT@/Roball1",
				"YT@/ShadowHXD",
				"YT@/SuperCatHeroes",
				"YT@/THETRUECRE3TOR",
				"YT@/UzyUzy",
				"YT@/Zierar",
				"YT@/ZteMxRoD3",
				"YT@/dazedyarou",
				"YT@/factlysify",
				"YT@/ibemaine",
				"YT@/kopandayt",
				"YT@/rogueghoul",
				"YT@/slazuken",
				"ANNIVERSARY-7",
				"FakeCode",
				"AllIWantForChristmasIsCodes",
				"BoysARunner",
				"Ro-Ghoulian",
				"TY FOR PLAYING :)",
				"1M-GROUP-MEMBERS",
			}) do
				invokeCode(v2)
			end
		end

		local function fn18(instance2)
			local now = tick()
			local instance3 = waitforobj(instance2, instance2.Name .. " Corpse", 2)
			local part = waitforobj(instance3, "ClickPart", 2)
			game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = part.CFrame * CFrame.new(0, 1.7, 0)
			waitforobj(part, "")

			while not (tick() - now > 4) do
				game.Players.LocalPlayer.Character.Humanoid:MoveTo(part.Position)
				wait()

				pcall(function()
					if string.find(currentexecutor, "Solara") or string.find(currentexecutor, "Xeno") then
						fireclickdetector2(part[""])
					else
						fireclickdetector(part[""])
					end
				end)

				if instance3.Parent.Parent and findobj(instance3, "ClickPart") and _G.AutoFarming and not (game.Players.LocalPlayer.Character.Humanoid.Health <= 0) then
					continue
				end
				break
			end
		end

		local function fn19(arg)
			local now = tick()
			local instance2 = game.Workspace:WaitForChild(tostring(arg) .. "Corpse", 2)
			local part = waitforobj(instance2, "ClickPart", 2)

			if part then
				game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = part.CFrame * CFrame.new(0, 1.7, 0)
				part:WaitForChild("")

				while not (tick() - now > 4) do
					game.Players.LocalPlayer.Character.Humanoid:MoveTo(part.Position)
					wait()

					pcall(function()
						if string.find(currentexecutor, "Solara") or string.find(currentexecutor, "Xeno") then
							fireclickdetector2(part[""])
						else
							fireclickdetector(part[""])
						end
					end)

					if instance2.Parent.Parent and findobj(instance2, "ClickPart") and _G.HeartFarming and not (game.Players.LocalPlayer.Character.Humanoid.Health <= 0) then
						continue
					end
					break
				end
			end
		end

		local fn20

		local function fn21(arg)
			local humanoidRootPart = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			humanoidRootPart = humanoidRootPart and game.Players.LocalPlayer.Character.HumanoidRootPart.Position

			if humanoidRootPart then
				local list2 = {}

				for _, child in pairs(game.Workspace:GetChildren()) do
					if child:IsA("Model") and string.find(child.Name, "Corpse") and child:FindFirstChild("ClickPart") and (child.ClickPart.Position - humanoidRootPart).Magnitude <= arg then
						table.insert(list2, child)
					end
				end

				return list2
			end

			return {}
		end

		fn20 = function()
			local v2 = fn21(200)

			for _, instance2 in pairs(v2) do
				local clickPart = instance2:FindFirstChild("ClickPart")

				if clickPart then
					game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = clickPart.CFrame * CFrame.new(0, 1.7, 0)
					local now = tick()

					while not (tick() - now > 4) do
						game.Players.LocalPlayer.Character.Humanoid:MoveTo(clickPart.Position)
						wait()

						pcall(function()
							if string.find(currentexecutor, "Solara") or string.find(currentexecutor, "Xeno") then
								fireclickdetector2(clickPart:FindFirstChild(""))
							else
								fireclickdetector(clickPart:FindFirstChild(""))
							end
						end)

						if instance2.Parent and clickPart.Parent and not (game.Players.LocalPlayer.Character.Humanoid.Health <= 0) then
							continue
						end
						break
					end
				end
			end
		end

		reformatint = function(str2)
			for i = 1, math.floor((string.len(str2) - 1) / 3) do
				str2 = string.sub(str2, 1, -3 * i - i) .. "," .. string.sub(str2, -3 * i - i + 1)
			end

			return str2
		end

		SafeZonesSAVED = {
			{
				position = Vector3.new(-1620.57861328125, 67.25, 308.028564453125),
				size = Vector3.new(70, 150, 50),
			},
			{
				position = Vector3.new(-259.98098754882812, 63.25, -1282.75),
				size = Vector3.new(30, 150, 30),
			},
			{
				position = Vector3.new(-1674.2550048828125, 65.25, 1387.5),
				size = Vector3.new(40, 150, 50),
			},
			{
				position = Vector3.new(-896.5, 63.270000457763672, -901),
				size = Vector3.new(115, 150, 100),
			},
			{ position = Vector3.new(-1482, 64, -662), size = Vector3.new(95, 150, 60) },
			{
				position = Vector3.new(-1661.1099853515625, 30087.55078125, -1259.156982421875),
				size = Vector3.new(30, 150, 90),
			},
			{ position = Vector3.new(-1617, 166.25, 1404), size = Vector3.new(36, 150, 36) },
			{
				position = Vector3.new(-515.5, 63.270000457763672, 1005.75),
				size = Vector3.new(150, 150, 97.5),
			},
		}

		local function fn22(vector, arg)
			local vector2 = arg.position - arg.size / 2
			local vector3 = arg.position + arg.size / 2
			return vector.X >= vector2.X and vector.X <= vector3.X and vector.Y >= vector2.Y and vector.Y <= vector3.Y and vector.Z >= vector2.Z and vector.Z <= vector3.Z
		end

		local function fn23(arg)
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Whitelist
			raycastParams.FilterDescendantsInstances = { workspace.SafeZones }
			return workspace:Raycast(arg.Position, Vector3.new(0, -25, 0), raycastParams) and true or false
		end

		local function getVector(vector, vector2, vector3)
			local huge = math.huge
			local vector4 = Vector3.zero
			local x = vector.X
			local y = vector.Y
			local z = vector2.Z - vector3.Z / 2

			for _, v2 in pairs({
				Vector3.new(vector2.X + vector3.X / 2, vector.Y, vector.Z),
				Vector3.new(vector2.X - vector3.X / 2, vector.Y, vector.Z),
				Vector3.new(vector.X, vector.Y, vector2.Z + vector3.Z / 2),
				Vector3.new(x, y, z),
			}) do
				local magnitude = (vector - v2).Magnitude

				if magnitude < huge then
					huge = magnitude
					vector4 = v2
				end
			end

			return Vector3.new(vector4.X, vector.Y, vector4.Z)
		end

		local getCharacter

		do
			local vector = Vector3.new(-12500, 500, -500)
			local vector2 = Vector3.new(12500, 1000, 500)
			local vector3 = Vector3.new
			local vector4 = Vector3.new(-12500, 1000, -12500)
			local vector5 = Vector3.new(-12500, 5000, -12500)
			local vector6 = Vector3.new(12500, 1000, 12500)
			local vector7 = Vector3.new(12500, 500, 12500)
			local vector8 = Vector3.new(-500, 500, -12500)
			local vector9 = Vector3.new(-500, 500, -12500)

			local list2 = {
				Vector3.new(-12500, 1000, -500),
				vector,
				vector2,
				vector3(12500, 500, 500),
				vector4,
				vector5,
				vector6,
				vector7,
				vector8,
				vector9,
				Vector3.new(500, 1000, 12500),
				Vector3.new(500, 500, 12500),
			}

			local function fn24(position)
				for _, v2 in ipairs(list2) do
					if (position - v2).Magnitude <= 250 then
						return true
					end
				end

				return false
			end

			getCharacter = function()
				local character = nil
				local huge = math.huge
				local localPlayer2 = game.Players.LocalPlayer

				if localPlayer2.Character and localPlayer2.Character:FindFirstChild("HumanoidRootPart") then
					local position = localPlayer2.Character.HumanoidRootPart.Position

					for _, player2 in pairs(game.Players:GetPlayers()) do
						if player2 ~= localPlayer2 and table.find(_G.PlayersToFarm, player2.Name) and player2.Character and player2.Character:FindFirstChild("HumanoidRootPart") then
							local position2 = player2.Character.HumanoidRootPart.Position

							if fn24(position2) then
								local magnitude = (position2 - position).Magnitude

								if magnitude < huge then
									huge = magnitude
									character = player2.Character
								end
							end
						end
					end
				end

				return character
			end
		end

		local function getCharacter2()
			local character = nil
			local huge = math.huge

			local localPlayer2 = game.Players.LocalPlayer
			local position = localPlayer2.Character.HumanoidRootPart.Position
			local level = tonumber(localPlayer2.PlayerFolder.Stats.Level.Value)

			for _, child in pairs(workspace.NPCSpawns:GetChildren()) do
				local character2 = child.Name == "GyakusatsuSpawn" and getGyakusatsuTarget(child) or findobjofclass(child, "Model")
				if not character2 or not findobj(character2, "Head") or findobj(character2, "AC") then
					continue
				end
				local name = character2.Name
				local position2 = character2.HumanoidRootPart.Position
				local bossName = getBossName(character2)

				if isFarmedBoss(character2) and BossByName[bossName].Level <= level and not isBossOnCooldown(bossName) then
					if not _G.CurrentSettings.AntiSafeZone then
						return character2
					end

					if not fn23(character2.HumanoidRootPart) then
						return character2
					end
				end

				if child.Name == tbl3.npcs[_G.CurrentSettings.NPCTarget] then
					local npcLevel = _G.CurrentSettings.NPCLevel
					local flag2 = false

					if _G.CurrentSettings.NPCTarget ~= "Humans" then
						if npcLevel.Low or npcLevel.Mid or npcLevel.High then
							for k, v2 in pairs(npcLevel) do
								if v2 and k == "Low" and (character2.Name:find("Low") or character2.Name:find("1")) then
									flag2 = true
									break
								end

								if v2 and k == "Mid" and (character2.Name:find("Mid") or character2.Name:find("2")) then
									flag2 = true
									break
								end

								if v2 and k == "High" and (character2.Name:find("High") or character2.Name:find("First")) then
									flag2 = true
									break
								end

								if k == "All" then
									flag2 = true
									break
								end
							end
						else
							flag2 = true
						end
					else
						flag2 = true
					end

					if flag2 and (not _G.CurrentSettings.AntiSafeZone or _G.CurrentSettings.AntiSafeZone and not fn23(character2.HumanoidRootPart)) then
						local magnitude = (position2 - position).magnitude

						if magnitude < huge then
							character = character2
							huge = magnitude
						end
					end
				end
			end

			return character
		end

		_G.WebhookRandomNumber = math.random(0, 999)
		local fn24

		do
			local function fn25(arg, n)
				local function getList(arg2)
					local list2 = {}

					for k in pairs(arg2) do
						table.insert(list2, k)
					end

					pcall(function()
						table.sort(list2)
					end)

					return list2
				end

				local function fn26(arg2)
					local count = 0

					for k in pairs(arg2) do
						count += 1
						if type(k) ~= "number" then
							return false
						end
					end

					return count == #arg2
				end

				n = n or 0
				local str2 = string.rep("    ", n)
				local str3 = "{\n"
				if type(arg) ~= "table" then
					return tostring(arg)
				end
				local list2 = getList(arg)

				for _, v2 in ipairs(list2) do
					local v3 = arg[v2]
					local str4 = type(v2) == "string" and string.format("[\"%s\"]", v2) or string.format("[%s]", v2)
					local str5

					if type(v3) == "table" then
						str5 = fn25(v3, n + 1)
					elseif type(v3) == "string" then
						str5 = string.format("\"%s\"", v3)
					else
						str5 = tostring(v3)
					end

					str3 ..= str2 .. "  " .. str4 .. " = " .. str5 .. ",\n"
				end

				return str3 .. str2 .. "}"
			end

			local function fn26(url, arg, arg2)
				local body = ((((((("" .. "------WebKitFormBoundaryOK7BKLKIXErq2hHt\r\n") .. "Content-Disposition: form-data; name=\"payload_json\"\r\n\r\n") .. "{\"content\": \"\", \"username\": \"Porry's Script\",\"avatar_url\": \"https://media.discordapp.net/attachments/1270953911317958666/1326091818869198909/umaruiconn.png?ex=677e2abf&is=677cd93f&hm=4f6089e59b11ec2a691f8cd48c6571105112704cb029a2cdfe0a6456ed4642af&=&format=webp&quality=lossless&width=437&height=437\"}\r\n") .. "------WebKitFormBoundaryOK7BKLKIXErq2hHt\r\n") .. "Content-Disposition: form-data; name=\"file[0]\"; filename=\"" .. arg .. "\"\r\n") .. "Content-Type: application/octet-stream\r\n\r\n") .. arg2 .. "\r\n") .. "------WebKitFormBoundaryOK7BKLKIXErq2hHt--\r\n"

				local headers2 = {
					["Content-Type"] = "multipart/form-data; boundary=----WebKitFormBoundaryOK7BKLKIXErq2hHt",
					["User-Agent"] = "Porry-DepTrai",
				}

				local ok, result = pcall(function()
					return request({ Url = url, Method = "POST", Headers = headers2, Body = body })
				end)

				if not ok or result.StatusCode ~= 200 then
					return "fail"
				end
				return "success"
			end

			fn24 = function(url)
				local team2 = game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value

				local tbl4 = {
					content = "## You need to rejoin and execute one of the scripts below to import the configuration!\n-# TIPS: You can put this in Auto-Execute for easy setup, multi account.",
				}

				local embeds = {}

				local embed = {
					title = "Method 1:",
					description = "```lua\n_G.AutoTeam = \"" .. tostring(team2) .. "\"\n_G.AutoFarmSettings = " .. tostring(fn25(_G.CurrentSettings)) .. "\n\n" .. tostring("loadstring(readfile(\"AutoFarmDeof.luau\"))()") .. "\n```",
					color = 16740352,
					author = {
						name = "Join my discord? | https://discord.gg/zzJEfMBTR2",
						url = "https://discord.gg/zzJEfMBTR2",
						icon_url = "https://media.discordapp.net/attachments/1270953911317958666/1326105853647913012/13414256-ed42-4a61-8327-2c8d33542883.png?ex=677e37d1&is=677ce651&hm=b8dbc98d9a1e8ff5f9141a6d38d29a7db611c47cbd15848c10da1f7978cb79ae&=&format=webp&quality=lossless&width=636&height=636",
					},
				}

				local embed2 = {
					title = "Method 2:",
					description = "```lua\n_G.AutoTeam = \"" .. tostring(team2) .. "\"\n_G.AutoFarmConfigJson = [[\n" .. tostring(HttpService2:JSONEncode(_G.CurrentSettings)) .. "\n]]\n\n" .. tostring("loadstring(readfile(\"AutoFarmDeof.luau\"))()") .. "\n```",
					color = 16740352,
					author = {
						name = "Join my discord? | https://discord.gg/zzJEfMBTR2",
						url = "https://discord.gg/zzJEfMBTR2",
						icon_url = "https://media.discordapp.net/attachments/1270953911317958666/1326105853647913012/13414256-ed42-4a61-8327-2c8d33542883.png?ex=677e37d1&is=677ce651&hm=b8dbc98d9a1e8ff5f9141a6d38d29a7db611c47cbd15848c10da1f7978cb79ae&=&format=webp&quality=lossless&width=636&height=636",
					},
				}

				local embed3 = {
					title = "Method 3:",
					description = "```lua\n_G.AutoTeam = \"" .. tostring(team2) .. [["
_G.AutoFarmConfigDownloadUrl = "URL HERE"

loadstring(readfile("AutoFarmDeof.luau"))()
```]],
					color = 16740352,
					author = {
						name = "Join my discord? | https://discord.gg/zzJEfMBTR2",
						url = "https://discord.gg/zzJEfMBTR2",
						icon_url = "https://media.discordapp.net/attachments/1270953911317958666/1326105853647913012/13414256-ed42-4a61-8327-2c8d33542883.png?ex=677e37d1&is=677ce651&hm=b8dbc98d9a1e8ff5f9141a6d38d29a7db611c47cbd15848c10da1f7978cb79ae&=&format=webp&quality=lossless&width=636&height=636",
					},
					footer = { text = "The config file below 👇🏻" },
					image = {
						url = "https://media.discordapp.net/attachments/1270953911317958666/1326105213328822403/0103.gif?ex=677e3738&is=677ce5b8&hm=07c1b72b367dbc9a5705d1527f602fba1750225ede9886ebf113138e808feded&=&width=1131&height=636",
					},
				}

				embeds[1] = embed
				embeds[2] = embed2
				embeds[3] = embed3
				tbl4.embeds = embeds
				tbl4.username = "Porry's Script"
				tbl4.avatar_url = "https://media.discordapp.net/attachments/1270953911317958666/1326091818869198909/umaruiconn.png?ex=677e2abf&is=677cd93f&hm=4f6089e59b11ec2a691f8cd48c6571105112704cb029a2cdfe0a6456ed4642af&=&format=webp&quality=lossless&width=437&height=437"
				tbl4.attachments = {}
				local headers2 = { ["Content-Type"] = "application/json" }

				local ok, result = pcall(function()
					return request({ Url = url, Method = "POST", Headers = headers2, Body = HttpService2:JSONEncode(tbl4) })
				end)

				if not ok or result.StatusCode ~= 204 then
					return "fail"
				end
				local jsonEncode = HttpService2.JSONEncode
				local currentSettings = _G.CurrentSettings
				fileconfig = fn26(url, tostring(game.Players.LocalPlayer.DisplayName) .. "Config.porry", tostring(jsonEncode(HttpService2, currentSettings)))
				if fileconfig == "success" then
					return "success"
				end
				return "file-fail"
			end
		end

		local function fn25(url)
			local payload = {
				content = "Webhook TEST!\n-# Join my discord? | https://discord.gg/zzJEfMBTR2",
				username = "Porry's Script",
				avatar_url = "https://media.discordapp.net/attachments/1270953911317958666/1326091818869198909/umaruiconn.png?ex=677e2abf&is=677cd93f&hm=4f6089e59b11ec2a691f8cd48c6571105112704cb029a2cdfe0a6456ed4642af&=&format=webp&quality=lossless&width=437&height=437",
			}

			local headers2 = { ["Content-Type"] = "application/json" }

			local ok, result = pcall(function()
				return request({ Url = url, Method = "POST", Headers = headers2, Body = HttpService2:JSONEncode(payload) })
			end)

			if not ok or result.StatusCode ~= 204 then
				return false
			end
			return true
		end

		local function fn26(url)
			_G.WebhookRandomNumber = _G.WebhookRandomNumber + 1

			local function fn27(color)
				local n = math.floor(color.r * 255)
				local n2 = math.floor(color.g * 255)
				local n3 = math.floor(color.b * 255)
				return string.format("%02X%02X%02X", n, n2, n3)
			end

			local function getDate()
				local now = os.time()
				return (os.date("!%Y-%m-%dT%H:%M:%SZ", now))
			end

			local playerFolder = game.Players.LocalPlayer.PlayerFolder
			local list2 = {}

			if playerFolder.Customization.Weapon.Value ~= "" then
				table.insert(list2, tostring(playerFolder.Customization.Weapon.Value))
			end

			if playerFolder.WepSlots.WepSlot1.Value ~= "" then
				table.insert(list2, tostring(playerFolder.WepSlots.WepSlot1.Value))
			end

			if playerFolder.WepSlots.WepSlot2.Value ~= "" then
				table.insert(list2, tostring(playerFolder.WepSlots.WepSlot2.Value))
			end

			local tbl4 = { content = nil }
			local embeds = {}
			local embed = { title = "Porry's Ro Ghoul Stat Tracker", color = 16740352 }
			local fields = {}
			local usernameField = { name = "Username:", value = "||" .. tostring(game.Players.LocalPlayer.Name) .. "||" }

			local levelField = {
				name = "Level:",
				value = "```arm\n" .. tostring(reformatint(playerFolder.Stats.Level.Value)) .. "\n```",
				inline = true,
			}

			local repField = {
				name = "Rep:",
				value = "```arm\n" .. tostring(reformatint(playerFolder.Stats.Reputation.Value)) .. "\n```",
				inline = true,
			}

			local rcField = { name = "RC:", value = "```arm\n" .. tostring(reformatint(playerFolder.Stats.RC.Value)) .. "\n```" }
			local yenField = { name = "Yen:", value = "```arm\n" .. tostring(reformatint(playerFolder.Stats.Yen.Value)) .. "\n```" }

			local primaryColorField = {
				name = "Primary Color:",
				value = "```arm\n" .. tostring(playerFolder.Customization.WeaponPrimaryColor.Value) .. "\n```",
				inline = true,
			}

			local secondaryColorField = {
				name = "Secondary Color:",
				value = "```arm\n" .. tostring(playerFolder.Customization.WeaponSecondaryColor.Value) .. "\n```",
				inline = true,
			}

			fields[1] = usernameField
			fields[2] = levelField
			fields[3] = repField
			fields[4] = rcField
			fields[5] = yenField
			fields[6] = primaryColorField
			fields[7] = secondaryColorField
			embed.fields = fields

			embed.image = {
				url = "https://singlecolorimage.com/get/" .. fn27(BrickColor.new(tostring(playerFolder.Customization.WeaponPrimaryColor.Value)).Color) .. "/650x65.png",
			}

			local tbl5 = {
				color = 16740352,
				image = {
					url = "https://singlecolorimage.com/get/" .. fn27(BrickColor.new(tostring(playerFolder.Customization.WeaponSecondaryColor.Value)).Color) .. "/650x65.png",
				},
			}

			local tbl6 = { color = 16740352 }
			local fields2 = {}
			local weaponsField = { name = "Weapons:", value = "```ml\n" .. tostring(table.concat(list2, ", ")) .. "\n```" }

			local heartsField = {
				name = "Hearts:",
				value = "```arm\n" .. tostring(game.Players.LocalPlayer.PlayerFolder.Inventory.Hearts.Value) .. "\n```",
			}

			local bossKills = {}

			for _, boss in ipairs(BossList) do
				local kills = findobj(playerFolder.BossKills, boss.Name)

				if kills then
					table.insert(bossKills, boss.Label .. " (" .. tostring(reformatint(kills.Value)) .. ")")
				end
			end

			local bossesField = {
				name = "Bosses:",
				value = "```prolog\n" .. table.concat(bossKills, "\n") .. "\n```",
			}

			fields2[1] = weaponsField
			fields2[2] = heartsField
			fields2[3] = bossesField
			tbl6.fields = fields2

			tbl6.footer = {
				text = "Join my discord? | discord.gg/zzJEfMBTR2",
				icon_url = "https://media.discordapp.net/attachments/1270953911317958666/1326105853647913012/13414256-ed42-4a61-8327-2c8d33542883.png?ex=677e37d1&is=677ce651&hm=b8dbc98d9a1e8ff5f9141a6d38d29a7db611c47cbd15848c10da1f7978cb79ae&=&format=webp&quality=lossless&width=636&height=636",
			}

			tbl6.timestamp = getDate()
			embeds[1] = embed
			embeds[2] = tbl5
			embeds[3] = tbl6
			tbl4.embeds = embeds
			tbl4.username = "Porry's Script | Stat Tracker [" .. tostring(_G.WebhookRandomNumber) .. "]"
			tbl4.avatar_url = "https://media.discordapp.net/attachments/1270953911317958666/1326091818869198909/umaruiconn.png?ex=677e2abf&is=677cd93f&hm=4f6089e59b11ec2a691f8cd48c6571105112704cb029a2cdfe0a6456ed4642af&=&format=webp&quality=lossless&width=437&height=437"
			tbl4.attachments = {}
			local headers2 = { ["Content-Type"] = "application/json" }

			if _G.CurrentSettings.Webhook.PingEveryone then
				tbl4.content = "@everyone"
			end

			local ok, result = pcall(function()
				return request({ Url = url, Method = "POST", Headers = headers2, Body = HttpService2:JSONEncode(tbl4) })
			end)

			if not ok or result.StatusCode ~= 204 then
				return false
			end
			return true
		end

		local statsSection, trainerSection, autoFocusSection, heartsSection, farmingSection, webhookConfigureSection, section, webhookNotificationSection, autoHopServerSection, funSection
		local bossesSpawnStatusSection, alliesSection, blatantSection, creditsSection, noteSection, serverHopperSection, statusSection, visualSection, configSection
		local playerSection, weaponSection, colorSection, gamepassSection, maskSection, creditsSection2, statsSection2, focusSection, totalBossesKilledSection, othersSection

		do
			local evil = lib2:Evil()
			local autoFarmTab = evil:Tab("Auto Farm", "6031371053")
			local silentAimTab = evil:Tab("Silent Aim", "6022668911", true)
			local webhookTab = evil:Tab("Webhook", "6023426906")
			local pvPAssitantsTab = evil:Tab("PvP Assitants", "10709751939")
			local miscellaneousTab = evil:Tab("Miscellaneous", "10723433811")
			local statTrackerTab = evil:Tab("Stat Tracker", "6034287518")
			local settingsTab = evil:Tab("Settings", "6031280882")
			statsSection = autoFarmTab:Section("Stats", "Right")
			trainerSection = autoFarmTab:Section("Trainer", "Right")
			autoFocusSection = autoFarmTab:Section("Auto Focus", "Right")
			local reputationSection = autoFarmTab:Section("Reputation", "Right")
			heartsSection = autoFarmTab:Section("Hearts", "Right")
			farmingSection = autoFarmTab:Section("Farming", "Left")
			local objectivesSection = autoFarmTab:Section("Objectives", "Left", true)
			local configureSection = autoFarmTab:Section("Configure", "Left")
			webhookConfigureSection = webhookTab:Section("Webhook Configure", "Left")
			section = webhookTab:Section("Export Auto Farm Config", "Left")
			webhookNotificationSection = webhookTab:Section("Webhook Notification", "Right")
			autoHopServerSection = webhookTab:Section("Auto Hop Server", "Right")
			funSection = miscellaneousTab:Section("Fun", "Left")
			bossesSpawnStatusSection = miscellaneousTab:Section("Bosses Spawn Status", "Left")
			alliesSection = miscellaneousTab:Section("Allies", "Right")
			blatantSection = miscellaneousTab:Section("Blatant", "Right")
			creditsSection = settingsTab:Section("Credits", "Left")
			noteSection = settingsTab:Section("Note", "Right")
			serverHopperSection = settingsTab:Section("Server Hopper", "Left")
			statusSection = pvPAssitantsTab:Section("Status", "Left")
			visualSection = pvPAssitantsTab:Section("Visual", "Left")
			configSection = pvPAssitantsTab:Section("Config", "Right")
			playerSection = statTrackerTab:Section("Player", "Left")
			weaponSection = statTrackerTab:Section("Weapon", "Left")
			colorSection = statTrackerTab:Section("Color", "Left")
			gamepassSection = statTrackerTab:Section("Gamepass", "Left")
			maskSection = statTrackerTab:Section("Mask", "Right")
			creditsSection2 = statTrackerTab:Section("Credits", "Right")
			statsSection2 = statTrackerTab:Section("Stats", "Right")
			focusSection = statTrackerTab:Section("Focus", "Right")
			totalBossesKilledSection = statTrackerTab:Section("Total Bosses Killed", "Right")
			othersSection = statTrackerTab:Section("Others", "Right")
			silentAimTab:Section("Silent Aim", "Left"):LabelColor("No silent aim here ⓿_⓿", { 255, 128, 0 })

			reputationSection:Toggle("Auto Get Quest", _G.CurrentSettings.AutoQuest, function(autoQuest)
				_G.CurrentSettings.AutoQuest = autoQuest
				fn12()
			end)

			reputationSection:Toggle("Auto Cashout", _G.CurrentSettings.AutoQuest, function(autoCashOut)
				_G.CurrentSettings.AutoCashOut = autoCashOut
				fn12()
			end)

			reputationSection:Toggle("Safe Cashout/Get Quest", _G.CurrentSettings.SafeCashout, function(safeCashout)
				_G.CurrentSettings.SafeCashout = safeCashout
				fn12()
			end)

			reputationSection:LeftLabelColor(" Safe Cashout/Get Quest will avoid you", { 196, 196, 196 })
			reputationSection:LeftLabelColor(" being kicked by the anti-cheat", { 196, 196, 196 })

			farmingSection:Button("Goto to Free PS (Anti-Ban)", function()
				local tbl6 = {
					3614090360,
					3905402710,
					606105819,
					3250441966,
					4118548399,
					1200080426,
					2821735955,
					4249261313,
					1770035416,
					2336552879,
					4294925233,
					2304563134,
					1804603682,
					4254626195,
					2792965006,
					1236535329,
					4129170786,
					3225465664,
					643717713,
					3921069994,
					3593408605,
					38016083,
					3634488961,
					3889429448,
					568446438,
					3275163606,
					4107603335,
					1163531501,
					2850285829,
					4243563512,
					1735328473,
					2368359562,
					4294588738,
					2272392833,
					1839030562,
					4259657740,
					2763975236,
					1272893353,
					4139469664,
					3200236656,
					681279174,
					3936430074,
					3572445317,
					76029189,
					3654602809,
					3873151461,
					530742520,
					3299628645,
					4096336452,
					1126891415,
					2878612391,
					4237533241,
					1700485571,
					2399980690,
					4293915773,
					2240044497,
					1873313359,
					4264355552,
					2734768916,
					1309151649,
					4149444226,
					3174756917,
					718787259,
					3951481745,
				}

				local function fn33(arg, arg2)
					local n2 = bit32.band(arg, 65535) + bit32.band(arg2, 65535)
					return bit32.bor(bit32.lshift(bit32.rshift(arg, 16) + bit32.rshift(arg2, 16) + bit32.rshift(n2, 16), 16), bit32.band(n2, 65535))
				end

				local function fn34(arg, arg2)
					return bit32.bor(bit32.lshift(arg, arg2), bit32.rshift(arg, 32 - arg2))
				end

				local function fn35(arg, arg2, arg3)
					return bit32.bor(bit32.band(arg, arg2), bit32.band(bit32.bnot(arg), arg3))
				end

				local function fn36(arg, arg2, arg3)
					return bit32.bor(bit32.band(arg, arg3), bit32.band(arg2, bit32.bnot(arg3)))
				end

				local function fn37(arg, arg2, arg3)
					return bit32.bxor(arg, bit32.bxor(arg2, arg3))
				end

				local function fn38(arg, arg2, arg3)
					return bit32.bxor(arg2, bit32.bor(arg, bit32.bnot(arg3)))
				end

				local tbl7 = { sum = function(arg)
					local n2 = 1732584193
					local n3 = 4023233417
					local n4 = 2562383102
					local n5 = 271733878
					local n6 = #arg
					local str2 = arg .. "\128"

					while #str2 % 64 ~= 56 do
						str2 ..= "\0"
					end

					local str3 = ""
					local n7 = n6 * 8

					for i = 0, 7 do
						str3 ..= string.char(bit32.band(bit32.rshift(n7, i * 8), 255))
					end

					local str4 = str2 .. str3

					for i = 1, #str4, 64 do
						local str5 = str4:sub(i, i + 63)
						local tbl7 = {}

						for i2 = 0, 15 do
							local byte, v4, v5, v6 = str5:byte(i2 * 4 + 1, i2 * 4 + 4)
							tbl7[i2] = bit32.bor(byte, bit32.lshift(v4, 8), bit32.lshift(v5, 16), bit32.lshift(v6, 24))
						end

						local v4 = n2
						local v5 = n3
						local v6 = n4
						local v7 = n5
						local tbl8 = { 7, 12, 17, 22, 5, 9, 14, 20, 4, 11, 16, 23, 6, 10, 15, 21 }

						for i2 = 0, 63 do
							local v8, n8, n9

							if i2 < 16 then
								v8 = fn35(n3, n4, n5)
								n8 = i2
								n9 = i2 % 4
							elseif i2 < 32 then
								v8 = fn36(n3, n4, n5)
								n8 = (1 + 5 * i2) % 16
								n9 = 4 + i2 % 4
							elseif i2 < 48 then
								v8 = fn37(n3, n4, n5)
								n8 = (5 + 3 * i2) % 16
								n9 = 8 + i2 % 4
							else
								v8 = fn38(n3, n4, n5)
								n8 = 7 * i2 % 16
								n9 = 12 + i2 % 4
							end

							local v9 = tbl7[n8]
							local v10 = fn33(fn33(n2, v8), v9)
							local v11 = tbl8[n9 + 1]
							local v12 = fn34(fn33(v10, tbl6[i2 + 1]), v11)
							local v13 = n3
							local v14 = n4
							n2 = n5
							n3 = fn33(n3, v12)
							n4 = v13
							n5 = v14
						end

						n2 = fn33(n2, v4)
						n3 = fn33(n3, v5)
						n4 = fn33(n4, v6)
						n5 = fn33(n5, v7)
					end

					local function fn39(arg2)
						local str5 = ""

						for i = 0, 3 do
							str5 ..= string.char(bit32.band(bit32.rshift(arg2, i * 8), 255))
						end

						return str5
					end

					return fn39(n2) .. fn39(n3) .. fn39(n4) .. fn39(n5)
				end }

				local tbl8 = { new = function(str2, arg, callback)
					if #str2 > 64 then
						str2 = callback(str2)
					end

					local str3 = ""
					local str4 = ""

					for i = 1, 64 do
						local byte = i <= #str2 and string.byte(str2, i) or 0
						str3 ..= string.char(bit32.bxor(byte, 92))
						str4 ..= string.char(bit32.bxor(byte, 54))
					end

					return callback(str3 .. callback(str4 .. arg))
				end }

				local tbl9 = { encode = function(self)
					return (self:gsub(".", function(str2)
						local str3 = ""
						local byte = str2:byte()

						for i = 8, 1, -1 do
							str3 ..= byte % 2 ^ i - byte % 2 ^ (i - 1) > 0 and "1" or "0"
						end

						return str3
					end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(str2)
						if #str2 < 6 then
							return ""
						end
						local n2 = 0

						for i = 1, 6 do
							n2 += str2:sub(i, i) == "1" and 2 ^ (6 - i) or 0
						end

						return ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"):sub(n2 + 1, n2 + 1)
					end) .. ({ "", "==", "=" })[#self % 3 + 1]
				end }

				local function fn39(arg)
					local tbl10 = {}

					for i = 1, 16 do
						tbl10[i] = math.random(0, 255)
					end

					tbl10[7] = bit32.bor(bit32.band(tbl10[7], 15), 64)
					tbl10[9] = bit32.bor(bit32.band(tbl10[9], 63), 128)
					local str2 = ""

					for i = 1, 16 do
						str2 ..= string.char(tbl10[i])
					end

					local str3 = string.format("%02x%02x%02x%02x-%02x%02x-%02x%02x-%02x%02x-%02x%02x%02x%02x%02x%02x", table.unpack(tbl10))
					local str4 = ""
					local n2 = arg

					for i = 1, 8 do
						str4 ..= string.char(n2 % 256)
						n2 = math.floor(n2 / 256)
					end

					local str5 = str2 .. str4
					local count = 0

					local str6, v4 = tbl9.encode(tbl8.new("e4Yn8ckbCJtw2sv7qmbg", str5, tbl7.sum) .. str5):gsub("+", "-"):gsub("/", "_"):gsub("=", function()
						count += 1
						return ""
					end)

					_ = v4
					return str6 .. tostring(count), str3
				end

				local v4, v5 = fn39(game.PlaceId)
				game.RobloxReplicatedStorage.ContactListIrisInviteTeleport:FireServer(game.PlaceId, "", v4)
			end)

			farmingSection:Dropdown("Target", { "Aogiri Members", "Investigators", "Humans" }, _G.CurrentSettings.NPCTarget, function(npcTarget)
				_G.CurrentSettings.NPCTarget = npcTarget
				fn12()
			end)

			local list2 = {}

			for i = 1, 10 do
				table.insert(list2, tostring(i))
			end

			if list2[_G.CurrentSettings.Stages] ~= nil then
				DefaultStage = _G.CurrentSettings.Stages
			else
				DefaultStage = 1
			end

			farmingSection:Dropdown("Stage", list2, tostring(DefaultStage), function(stages)
				_G.CurrentSettings.Stages = tonumber(stages)
				fn12()
			end)

			for _, boss in ipairs(BossList) do
				farmingSection:Toggle(boss.Label, _G.CurrentSettings.Boss[boss.Name] == true, function(arg)
					if tonumber(game.Players.LocalPlayer.PlayerFolder.Stats.Level.Value) < boss.Level then
						lib.Notify("Your level too low", "But we still farm boss when your level enough", _G.imageLogo, {
							Duration = 5,
							Main = { Rounding = true },
							TitleSettings = { TextScaled = false, TextSize = 18 },
							DescriptionSettings = { TextScaled = false, TextSize = 18 },
						})
					end

					_G.CurrentSettings.Boss[boss.Name] = arg
					fn12()
				end)
			end

			repeat
				wait()
			until game:GetService("Players").LocalPlayer.PlayerFolder:WaitForChild("Objectives")

			local function getList2()
				local objectives = game:GetService("Players").LocalPlayer.PlayerFolder.Objectives
				local team2 = game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value
				local list3 = {}

				for k, v4 in pairs(objectives:GetAttributes()) do
					if k == "Mask" and v4 == 0 then
						table.insert(list3, "Mask")
					elseif k == "Sprints" and v4 == 0 then
						table.insert(list3, "Sprints")
					elseif k == "MouseCamLock" and v4 == 0 then
						table.insert(list3, "MouseCamLock")
					elseif k == "KakSurge" and v4 == 0 and team2 == "Ghoul" then
						table.insert(list3, "KakSurge")
					elseif k == "KuzenTask" and v4 == 0 and team2 == "Ghoul" then
						table.insert(list3, "KuzenTask")
					elseif k == "HeartsTable" and v4 == 0 then
						table.insert(list3, "HeartsTable")
					elseif k == "Human" and team2 == "Ghoul" then
						if v4 < 1 then
							table.insert(list3, "Human1")
						end

						if v4 < 10 then
							table.insert(list3, "Human10")
						end
					elseif k == "Athlete" and team2 == "Ghoul" then
						if v4 < 1 then
							table.insert(list3, "Athlete1")
						end

						if v4 < 20 then
							table.insert(list3, "Athlete20")
						end
					elseif k == "ChigyouLab" and v4 == 0 and team2 == "CCG" then
						table.insert(list3, "ChigyouLab")
					elseif k == "YoshitokiTask" and v4 == 0 and team2 == "CCG" then
						table.insert(list3, "YoshitokiTask")
					elseif k == "Weak_Ghoul" and team2 == "CCG" then
						if v4 < 1 then
							table.insert(list3, "Weak_Ghoul1")
						end

						if v4 < 20 then
							table.insert(list3, "Weak_Ghoul10")
						end
					elseif k == "Ghoul" and team2 == "CCG" then
						if v4 < 1 then
							table.insert(list3, "Ghoul1")
						end

						if v4 < 20 then
							table.insert(list3, "Ghoul20")
						end
					elseif k == "Low_Rank_Aogiri_Member" and team2 == "CCG" then
						if v4 < 1 then
							table.insert(list3, "Low_Rank_Aogiri_Member1")
						end

						if v4 < 30 then
							table.insert(list3, "Low_Rank_Aogiri_Member30")
						end
					elseif k == "Mid_Rank_Aogiri_Member" and team2 == "CCG" then
						if v4 < 1 then
							table.insert(list3, "Low_Rank_Aogiri_Member1")
						end

						if v4 < 40 then
							table.insert(list3, "Low_Rank_Aogiri_Member40")
						end
					elseif k == "High_Rank_Aogiri_Member" and team2 == "CCG" then
						if v4 < 1 then
							table.insert(list3, "Low_Rank_Aogiri_Member1")
						end

						if v4 < 50 then
							table.insert(list3, "Low_Rank_Aogiri_Member50")
						end
					elseif k == "Fighter" then
						if v4 < 1 then
							table.insert(list3, "Fighter1")
						end

						if v4 < 5 then
							table.insert(list3, "Fighter1")
						end

						if v4 < 100 then
							table.insert(list3, "Fighter1")
						end
					elseif k == "Rank_2_Investigator" and team2 == "Ghoul" then
						if v4 < 1 then
							table.insert(list3, "Rank_2_Investigator1")
						end

						if v4 < 30 then
							table.insert(list3, "Rank_2_Investigator30")
						end
					elseif k == "Rank_1_Investigator" and team2 == "Ghoul" then
						if v4 < 1 then
							table.insert(list3, "Rank_1_Investigator1")
						end

						if v4 < 40 then
							table.insert(list3, "Rank_1_Investigator40")
						end
					elseif k == "First_Class_Investigator" and team2 == "Ghoul" then
						if v4 < 1 then
							table.insert(list3, "First_Class_Investigator1")
						end

						if v4 < 50 then
							table.insert(list3, "First_Class_Investigator50")
						end
					elseif k == "Nishiki_Nishio" and v4 == 0 then
						table.insert(list3, "Nishiki_Nishio")
					elseif k == "Touka_Kirishima" and v4 == 0 then
						table.insert(list3, "Touka_Kirishima")
					elseif k == "Koutarou_Amon" and v4 == 0 then
						table.insert(list3, "Koutarou_Amon")
					elseif k == "Eto_Yoshimura" and v4 == 0 then
						table.insert(list3, "Eto_Yoshimura")
					end
				end

				return list3
			end

			ObjStatus = objectivesSection:LabelColor("Status: <font color='rgb(255,255,255)'>" .. tostring(23 - #getList2()) .. "</font>/<font color='rgb(255,255,255)'>23</font>", { 255, 128, 0 })

			objectivesSection:Toggle("Auto Objectives Quest", _G.CurrentSettings.AutoDoObj, function(autoDoObj)
				_G.CurrentSettings.AutoDoObj = autoDoObj
				fn12()
			end)

			game:GetService("Players").LocalPlayer.PlayerFolder.Objectives.Changed:Connect(function()
				ObjStatus:Change("Status: <font color='rgb(255,255,255)'>" .. tostring(23 - #getList2()) .. "</font>/<font color='rgb(255,255,255)'>23</font>", { 255, 128, 0 })
			end)

			configureSection:Toggle("Anti SafeZone", _G.CurrentSettings.AntiSafeZone, function(antiSafeZone)
				_G.CurrentSettings.AntiSafeZone = antiSafeZone
				fn12()
			end)

			AntiCrashTog = configureSection:Toggle("Anti Crash Roblox", _G.CurrentSettings.AutoFarmAntiCrash, function(autoFarmAntiCrash)
				_G.CurrentSettings.AutoFarmAntiCrash = autoFarmAntiCrash
				fn12()

				if autoFarmAntiCrash then
					if _G.CurrentSettings.AutoFarm then
						if game.Players.LocalPlayer.Character.Humanoid.Health > 0 and game.Players.LocalPlayer.Character:FindFirstChild("ClientControl") then
							game.Players.LocalPlayer.Character:FindFirstChild("ClientControl"):Destroy()
						end
					else
						spawn(function()
							wait(0.1)
							AntiCrashTog:Update(false)

							lib.Notify("Disabled Anti Crash", "Only enable with auto farm!", _G.imageLogo, {
								Duration = 4,
								Main = { Rounding = true },
								TitleSettings = { TextScaled = false, TextSize = 18 },
								DescriptionSettings = { TextScaled = false, TextSize = 18 },
							})
						end)
					end
				elseif game.Players.LocalPlayer.Character.Humanoid.Health > 0 and not game.Players.LocalPlayer.Character:FindFirstChild("ClientControl") then
					game.Players.LocalPlayer.Character.Humanoid.Health = 0
				end
			end)

			configureSection:Toggle("Eat Corpse", _G.CurrentSettings.EatCorpse, function(eatCorpse)
				_G.CurrentSettings.EatCorpse = eatCorpse
				fn12()
			end)

			configureSection:Toggle("Auto Mask", _G.CurrentSettings.AutoMask, function(autoMask)
				_G.CurrentSettings.AutoMask = autoMask
				fn12()
			end)

			if game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value == "CCG" then
				configureSection:Toggle("Auto Arata", _G.CurrentSettings.AutoArata, function(autoArata)
					_G.CurrentSettings.AutoArata = autoArata
					fn12()
				end)
			end

			configureSection:Toggle("Auto Ally All", _G.CurrentSettings.AutoAlly, function(autoAlly)
				_G.CurrentSettings.AutoAlly = autoAlly
				fn12()

				coroutine.wrap(function()
					if not autoAlly then
						for _, child in pairs(game.Players.LocalPlayer.PlayerFolder.Allied:GetChildren()) do
							game:GetService("ReplicatedStorage").Remotes.Ally.ToggleAlly:InvokeServer(child.Name)
						end
					else
						currentallied = {}
						allytocopy = {}

						compareTables = function(list3, list4)
							local list5 = {}
							local tbl6 = { table1Only = {}, table2Only = {} }
							local tbl7 = {}
							local tbl8 = {}

							for _, v4 in ipairs(list4) do
								tbl7[v4] = true
							end

							for _, v4 in ipairs(list3) do
								tbl8[v4] = true
							end

							for _, v4 in ipairs(list3) do
								if not tbl7[v4] then
									table.insert(tbl6.table1Only, v4)
								else
									table.insert(list5, v4)
								end
							end

							for _, v4 in ipairs(list4) do
								if not tbl8[v4] then
									table.insert(tbl6.table2Only, v4)
								end
							end

							return list5, tbl6
						end

						for _, child in pairs(game.Players.LocalPlayer.PlayerFolder.Allied:GetChildren()) do
							table.insert(currentallied, child.Name)
						end

						for _, child in pairs(game.Players:GetChildren()) do
							table.insert(allytocopy, child.Name)
						end

						local v4, v5 = compareTables(currentallied, allytocopy)

						for _, v6 in ipairs(v5.table1Only) do
							game:GetService("ReplicatedStorage").Remotes.Ally.ToggleAlly:InvokeServer(v6)
						end

						for _, v6 in ipairs(v5.table2Only) do
							game:GetService("ReplicatedStorage").Remotes.Ally.ToggleAlly:InvokeServer(v6)
						end
					end
				end)()
			end)

			configureSection:Toggle("Fix new weapons hit", _G.CurrentSettings.DisableInstantTP, function(disableInstantTP)
				_G.CurrentSettings.DisableInstantTP = disableInstantTP
				fn12()

				if disableInstantTP and (findobj(game.Players.LocalPlayer.Character, "Kagune") or findobj(game.Players.LocalPlayer.Character, "Quinque")) then
					game.Players.LocalPlayer.Character.Humanoid.Health = 0
				end
			end)

			configureSection:Button("Redeem all codes", function()
				lib.Notify("Redeeming Codes!", "Report to my discord if theres new code", _G.imageLogo, {
					Duration = 4,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})

				fn17()
			end)

			configureSection:Button("FPS Boost", function()
				pcall(function()
					local v4 = game
					local workspace2 = v4.Workspace
					local lighting = v4.Lighting
					local terrain = workspace2.Terrain
					sethiddenproperty(lighting, "Technology", 2)
					sethiddenproperty(terrain, "Decoration", false)
					terrain.WaterWaveSize = 0
					terrain.WaterWaveSpeed = 0
					terrain.WaterReflectance = 0
					terrain.WaterTransparency = 0
					lighting.GlobalShadows = 0
					lighting.FogEnd = 9e9
					lighting.Brightness = 0
					settings().Rendering.QualityLevel = "Level01"

					for _, descendant in pairs(workspace2:GetDescendants()) do
						if not descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
							if descendant:IsA("Decal") or descendant:IsA("Texture") then
								descendant.Transparency = 1
							elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
								descendant.Lifetime = NumberRange.new(0)
							elseif not descendant:IsA("Explosion") then
								if descendant:IsA("Fire") or descendant:IsA("SpotLight") or descendant:IsA("Smoke") or descendant:IsA("Sparkles") then
									descendant.Enabled = false
								elseif not descendant:IsA("MeshPart") then
									if not descendant:IsA("SpecialMesh") then
										if not descendant:IsA("ShirtGraphic") then
											if descendant:IsA("Shirt") or descendant:IsA("Pants") then
												descendant[descendant.ClassName .. "Template"] = 0
											end
										else
											descendant.Graphic = 0
										end
									else
										descendant.TextureId = 0
									end
								else
									descendant.Material = "Plastic"
									descendant.Reflectance = 0
									descendant.TextureID = 10385902758728956
								end
							else
								descendant.BlastPressure = 1
								descendant.BlastRadius = 1
							end
						else
							descendant.Material = "Plastic"
							descendant.Reflectance = 0
						end
					end

					for i = 1, #lighting:GetChildren() do
						e = lighting:GetChildren()[i]

						if e:IsA("BlurEffect") or e:IsA("SunRaysEffect") or e:IsA("ColorCorrectionEffect") or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then
							e.Enabled = false
						end
					end

					workspace2.DescendantAdded:Connect(function(descendant)
						wait()

						if not descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
							if descendant:IsA("Decal") then
								descendant.Transparency = 1
							else
								if descendant:IsA("Texture") then
									descendant.Transparency = 1
									return
								end

								if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
									descendant.Lifetime = NumberRange.new(0)
								elseif not descendant:IsA("Explosion") then
									if descendant:IsA("Fire") or descendant:IsA("SpotLight") or descendant:IsA("Smoke") or descendant:IsA("Sparkles") then
										descendant.Enabled = false
									elseif not descendant:IsA("MeshPart") then
										if not descendant:IsA("SpecialMesh") then
											if not descendant:IsA("ShirtGraphic") then
												if descendant:IsA("Shirt") or descendant:IsA("Pants") then
													descendant[descendant.ClassName .. "Template"] = 0
												end
											else
												descendant.ShirtGraphic = 0
											end
										else
											descendant.TextureId = 0
										end
									else
										descendant.Material = "Plastic"
										descendant.Reflectance = 0
										descendant.TextureID = 10385902758728956
									end
								else
									descendant.BlastPressure = 1
									descendant.BlastRadius = 1
								end
							end
						else
							descendant.Material = "Plastic"
							descendant.Reflectance = 0
						end
					end)
				end)
			end)

			configureSection:Dropdown("Boss Method", { "Above", "Under", "Behind", "In Front" }, _G.CurrentSettings.BossMethod, function(bossMethod)
				_G.CurrentSettings.BossMethod = bossMethod
				fn12()
			end)

			configureSection:Dropdown("NPC Method", { "Above", "Under", "Behind", "In Front" }, _G.CurrentSettings.NPCMethod, function(npcMethod)
				_G.CurrentSettings.NPCMethod = npcMethod
				fn12()
			end)

			configureSection:Slider("Tween Speed", 100, 350, _G.CurrentSettings.TweenSpeed, function(tweenSpeed)
				_G.TweenSpeed = tonumber(tweenSpeed)
				_G.CurrentSettings.TweenSpeed = _G.TweenSpeed
				fn12()
			end)

			configureSection:Slider("Distance from NPC", 0, 25, _G.CurrentSettings.DistanceFromNpc, function(distanceFromNpc)
				_G.CurrentSettings.DistanceFromNpc = distanceFromNpc
				fn12()
			end)

			configureSection:Slider("Distance from Boss", 0, 50, _G.CurrentSettings.DistanceFromBoss, function(distanceFromBoss)
				_G.CurrentSettings.DistanceFromBoss = distanceFromBoss
				fn12()
			end)

			LoadSkills = {}
			removedFirst = false

			for k, skill in pairs(_G.CurrentSettings.Skills) do
				if skill then
					if not removedFirst then
						table.clear(LoadSkills)
						removedFirst = true
					end

					table.insert(LoadSkills, k)
				end
			end

			if not removedFirst then
				LoadSkills = { "" }
			end

			configureSection:MultiDropdown("Skills For Boss", { "E", "R", "F", "C" }, LoadSkills, function(arg)
				for k in pairs(_G.CurrentSettings.Skills) do
					_G.CurrentSettings.Skills[k] = false
				end

				for _, v4 in next, arg, nil do
					_G.CurrentSettings.Skills[v4] = true
				end

				fn12()
			end)

			LoadSkills = {}
			removedFirst = false

			for k, v4 in pairs(_G.CurrentSettings.SkillsNPC) do
				if v4 then
					if not removedFirst then
						table.clear(LoadSkills)
						removedFirst = true
					end

					table.insert(LoadSkills, k)
				end
			end

			if not removedFirst then
				LoadSkills = { "" }
			end

			configureSection:MultiDropdown("Skills For NPC", { "E", "R", "F", "C" }, LoadSkills, function(arg)
				for k in pairs(_G.CurrentSettings.SkillsNPC) do
					_G.CurrentSettings.SkillsNPC[k] = false
				end

				for _, v4 in next, arg, nil do
					_G.CurrentSettings.SkillsNPC[v4] = true
				end

				fn12()
			end)

			configureSection:Toggle("Auto Choose Team", not isfile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".ToggleChooseAutoTeam.porry"), function(arg)
				if not arg then
					writefile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".ToggleChooseAutoTeam.porry", "Delete this file to enable auto team.")
				elseif isfile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".ToggleChooseAutoTeam.porry") then
					delfile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".ToggleChooseAutoTeam.porry")
				end
			end)

			configureSection:Dropdown("Team", { "CCG", "Ghoul" }, tostring(readfile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".AutoTeam.porry")), function(data)
				repeat
					wait()
				until game:IsLoaded()

				writefile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".AutoTeam.porry", data)
			end)

			LoadSkills = {}
			removedFirst = false

			for k, v4 in pairs(_G.CurrentSettings.NPCLevel) do
				if v4 then
					if not removedFirst then
						table.clear(LoadSkills)
						removedFirst = true
					end

					table.insert(LoadSkills, k)
				end
			end

			if not removedFirst then
				LoadSkills = { "" }
			end

			configureSection:MultiDropdown("NPC Level", { "Low", "Mid", "High" }, LoadSkills, function(arg)
				for k in pairs(_G.CurrentSettings.NPCLevel) do
					_G.CurrentSettings.NPCLevel[k] = false
				end

				for _, v4 in next, arg, nil do
					_G.CurrentSettings.NPCLevel[v4] = true
				end

				fn12()
			end)
		end

		AutoFarmElapse = statsSection:LeftLabelColor("Time elapsed: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		AutoFarmQuestStat = statsSection:LeftLabelColor("Quest: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		AutoFarmLevelStat = statsSection:LeftLabelColor("Level: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		AutoFarmRCStat = statsSection:LeftLabelColor("RC: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		AutoFarmYenStat = statsSection:LeftLabelColor("Yen: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		AutoFarmRepStat = statsSection:LeftLabelColor("Rep: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		oldLevel = game.Players.LocalPlayer.PlayerFolder.Stats.Level.Value

		game.Players.LocalPlayer.PlayerFolder.Stats.Level.Changed:Connect(function(arg)
			if _G.AutoFarming then
				AutoFarmLevelStat:Change("Level: <font color='rgb(255,255,255)'>" .. tostring(reformatint(arg - oldLevel)) .. "</font>", { 255, 128, 0 })
			end
		end)

		oldRC = game.Players.LocalPlayer.PlayerFolder.Stats.RC.Value

		game.Players.LocalPlayer.PlayerFolder.Stats.RC.Changed:Connect(function(arg)
			if _G.AutoFarming then
				AutoFarmRCStat:Change("RC: <font color='rgb(255,255,255)'>" .. tostring(reformatint(arg - oldRC)) .. "</font>", { 255, 128, 0 })
			end
		end)

		oldYEN = game.Players.LocalPlayer.PlayerFolder.Stats.Yen.Value

		game.Players.LocalPlayer.PlayerFolder.Stats.Yen.Changed:Connect(function(arg)
			if _G.AutoFarming then
				AutoFarmYenStat:Change("Yen: <font color='rgb(255,255,255)'>" .. tostring(reformatint(arg - oldYEN)) .. "</font>", { 255, 128, 0 })
			end
		end)

		oldREP = game.Players.LocalPlayer.PlayerFolder.Stats.Reputation.Value

		game.Players.LocalPlayer.PlayerFolder.Stats.Reputation.Changed:Connect(function(arg)
			if _G.AutoFarming then
				AutoFarmRepStat:Change("Rep: <font color='rgb(255,255,255)'>" .. tostring(reformatint(arg - oldREP)) .. "</font>", { 255, 128, 0 })
			end
		end)

		CapLabelKagune = autoFocusSection:LabelColor("Current WEAPON Limit: <font color='rgb(255,255,255)'>" .. tostring(_G.CurrentSettings.Kag) .. "</font>", { 255, 128, 0 })
		CapLabelDura = autoFocusSection:LabelColor("Current DURA Limit: <font color='rgb(255,255,255)'>" .. tostring(_G.CurrentSettings.Dura) .. "</font>", { 255, 128, 0 })

		autoFocusSection:Textbox("Limit Auto Weapon:", "Try text something here...", function(kag)
			_G.CurrentSettings.Kag = kag
			CapLabelKagune:Change("Current WEAPON Limit: <font color='rgb(255,255,255)'>" .. tostring(_G.CurrentSettings.Kag) .. "</font>", { 255, 128, 0 })
			fn12()
		end)

		autoFocusSection:Textbox("Limit Auto Dura:", "Try text something here...", function(dura)
			_G.CurrentSettings.Dura = dura
			CapLabelDura:Change("Current DURA Limit: <font color='rgb(255,255,255)'>" .. tostring(_G.CurrentSettings.Dura) .. "</font>", { 255, 128, 0 })
			fn12()
		end)

		autoFocusSection:Toggle("Auto Kagune/Quinque stats", _G.CurrentSettings.AutoStats.Kagune, function(autoStatKagune)
			_G.AutoStatKagune = autoStatKagune
			_G.CurrentSettings.AutoStats.Kagune = _G.AutoStatKagune
			fn12()
		end)

		AutoDuraStatButtonToggle = autoFocusSection:Toggle("Auto Durability stats", _G.CurrentSettings.AutoStats.Dura, function(autoStatDura)
			_G.AutoStatDura = autoStatDura
			_G.CurrentSettings.AutoStats.Dura = _G.AutoStatDura
			fn12()
		end)

		coroutine.wrap(function()
			divideAndRound = function(arg)
				local n = arg / 2
				local n2 = math.floor(n)
				local count = math.ceil(n)

				if not (arg < n2 + count) then
					if n2 + count < arg then
						count += 1
					end
				else
					n2 -= 1
				end

				return n2, count
			end

			while wait(5) do
				local statsFunction = game.Players.LocalPlayer.PlayerFolder.StatsFunction
				local stats = game.Players.LocalPlayer.PlayerFolder.Stats
				local focus = tonumber(stats.Focus.Value)

				if focus > 0 then
					noFocus = false
					local weapon = tonumber(stats.Weapon.Value)
					local kag = tonumber(_G.CurrentSettings.Kag)
					local durability = tonumber(stats.Durability.Value)
					local dura = tonumber(_G.CurrentSettings.Dura)

					if not _G.CurrentSettings.AutoStats.Kagune or not _G.CurrentSettings.AutoStats.Dura then
						if not _G.CurrentSettings.AutoStats.Kagune then
							if _G.CurrentSettings.AutoStats.Dura then
								local n = focus + tonumber(stats.Durability.Value)

								if not (tonumber(_G.CurrentSettings.Dura) < n) then
									tofocusDura = focus
								else
									tofocusDura = tonumber(_G.CurrentSettings.Dura) - tonumber(stats.Durability.Value)

									if focus < tofocusDura then
										noFocus = true
									end
								end

								if not noFocus then
									invoke(statsFunction, "Focus", "DurabilityAddButton", tofocusDura)
								end
							end
						else
							local n = focus + tonumber(stats.Weapon.Value)

							if not (tonumber(_G.CurrentSettings.Kag) < n) then
								tofocusKag = focus
							else
								tofocusKag = tonumber(_G.CurrentSettings.Kag) - tonumber(stats.Weapon.Value)

								if focus < tofocusKag then
									noFocus = true
								end
							end

							if not noFocus then
								invoke(statsFunction, "Focus", "WeaponAddButton", tofocusKag)
							end
						end
					else
						local v2, n = divideAndRound(focus)

						if kag < weapon + n then
							reachmax = true
							local n2 = kag - weapon
							v2 += n2 < 0 and n or n - n2
							n = n2
						end

						if dura < durability + v2 then
							local n2 = dura - durability
							local n3 = n2 < 0 and v2 or v2 - n2

							if not reachmax then
								n += n3

								if kag < weapon + n then
									n = kag - weapon
								end
							end

							v2 = n2
						end

						if weapon < kag then
							invoke(statsFunction, "Focus", "WeaponAddButton", n)
						end

						if durability < dura then
							invoke(statsFunction, "Focus", "DurabilityAddButton", v2)
						end
					end
				end
			end
		end)()

		GhoulTrainers = {
			"(S1) Ken Kaneki",
			"(S1) Renji Yomo",
			"(S1) Touka Kirishima",
			"(S1) Nishiki Nishio",
			"(S1) Shuu Tsukiyama",
			"(S1) Kuzen Yoshimura",
			"(S1) Rize Kamishiro",
			"(S1) Yakumo Oomori",
			"(Tortured) Ken Kaneki",
		}

		CCGTrainers = {
			"(S1) Kureo Mado",
			"(S1) Koutarou Amon",
			"(Suit) Yukinori Shinohara",
			"(Battle) Yukinori Shinohara",
			"(Arata) Yukinori Shinohara",
			"(S1) Hideyoshi Nagachika",
			"(S1) Juuzou Suzuya",
			"(Battle) Koutarou Amon",
			"(Battle) Juuzou Suzuya",
		}

		AutoTrainToggleButton = trainerSection:Toggle("Auto Train", _G.CurrentSettings.AutoTrain, function(autoTrain)
			_G.CurrentSettings.AutoTrain = autoTrain
			fn12()

			if autoTrain then
				task.spawn(function()
					team = game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value

					while _G.CurrentSettings.AutoTrain and _G.CurrentSettings.AutoTrain do
						if not _G.StoppingTrain then
							if _G.TrainConnection then
								_G.TrainConnection:Disconnect()
								_G.TrainConnection = nil
							end

							local value = nil

							_G.TrainConnection = game.Players.LocalPlayer.Backpack.DescendantAdded:Connect(function(descendant)
								if tostring(descendant) == "TSCodeVal" and descendant:IsA("StringValue") then
									value = descendant.Value
								end
							end)

							local v2 = invoke(game:GetService("ReplicatedStorage").Remotes.Trainers.RequestTraining)

							if v2 == "TRAINING" then
								tbl3.died = true

								for _, child in pairs(workspace.TrainingSessions:GetChildren()) do
									local localPlayer2 = game.Players.LocalPlayer

									if waitforobj(child, "Player").Value == localPlayer2 then
										fire(waitforobj(child, "Comm"), "Finished", value, false)

										spawn(function()
											wait(8)

											pcall(function()
												workspace.CurrentCamera.CameraType = "Custom"
												workspace.CurrentCamera.CameraSubject = game.Players.LocalPlayer.Character.Humanoid
											end)
										end)

										break
									end
								end
							elseif v2 == "TRAINING COMPLETE" then
								for _, descendant in pairs(game.Players.LocalPlayer.PlayerFolder.Trainers:GetDescendants()) do
									if descendant:IsA("Folder") and findobj(descendant, "Progress") and tonumber(descendant.Progress.Value) < 100 and tonumber(game.Players.LocalPlayer.PlayerFolder.Trainers[game.Players.LocalPlayer.PlayerFolder.Trainers[team .. "Trainer"].Value].Progress.Value) == 100 then
										invoke(game:GetService("ReplicatedStorage").Remotes.Trainers.ChangeTrainer, descendant.Name)
										task.wait(1.5)
									end
								end
							end
						end

						task.wait(5)
					end
				end)
			end
		end)

		AutoFarmCurrentTrainer = trainerSection:LeftLabelColor("Current trainer: <font color='rgb(255,255,255)'>" .. tostring(game.Players.LocalPlayer.PlayerFolder.Trainers[game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value .. "Trainer"].Value) .. "</font>", { 255, 128, 0 })
		AutoFarmTrainerProgress = trainerSection:LeftLabelColor("Trainer Progress: <font color='rgb(255,255,255)'>" .. tostring(game.Players.LocalPlayer.PlayerFolder.Trainers[game.Players.LocalPlayer.PlayerFolder.Trainers[game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value .. "Trainer"].Value].Progress.Value) .. "%</font>", { 255, 128, 0 })

		game.Players.LocalPlayer.PlayerFolder.Trainers[game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value .. "Trainer"].Changed:Connect(function(arg)
			AutoFarmCurrentTrainer:Change("Current trainer: <font color='rgb(255,255,255)'>" .. tostring(arg) .. "</font>", { 255, 128, 0 })
			AutoFarmTrainerProgress:Change("Trainer Progress: <font color='rgb(255,255,255)'>" .. tostring(game.Players.LocalPlayer.PlayerFolder.Trainers[game.Players.LocalPlayer.PlayerFolder.Trainers[game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value .. "Trainer"].Value].Progress.Value) .. "%</font>", { 255, 128, 0 })

			if _G.ConnectProgress then
				_G.ConnectProgress:Disconnect()
				_G.ConnectProgress = nil
			end

			_G.ConnectProgress = game.Players.LocalPlayer.PlayerFolder.Trainers[game.Players.LocalPlayer.PlayerFolder.Trainers[game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value .. "Trainer"].Value].Progress.Changed:Connect(function(arg2)
				AutoFarmTrainerProgress:Change("Trainer Progress: <font color='rgb(255,255,255)'>" .. tostring(arg2) .. "%</font>", { 255, 128, 0 })
			end)
		end)

		_G.ConnectProgress = game.Players.LocalPlayer.PlayerFolder.Trainers[game.Players.LocalPlayer.PlayerFolder.Trainers[game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value .. "Trainer"].Value].Progress.Changed:Connect(function(arg)
			AutoFarmTrainerProgress:Change("Trainer Progress: <font color='rgb(255,255,255)'>" .. tostring(arg) .. "%</font>", { 255, 128, 0 })
		end)

		MainAutoFarmToggleButton = farmingSection:ButtonTog("Toggle Auto Farm", _G.CurrentSettings.AutoFarm, function(autoFarming)
			_G.AutoFarming = autoFarming
			_G.CurrentSettings.AutoFarm = _G.AutoFarming
			fn12()
			tbl3.died = false
			player = game.Players.LocalPlayer

			if not autoFarming then
				if _G.CurrentSettings.AutoFarmAntiCrash then
					AntiCrashTog:Update(false)
					_G.CurrentSettings.AutoFarmAntiCrash = false

					lib.Notify("Porry's Script", "Disabled Anti Crash!", _G.imageLogo, {
						Duration = 4,
						Main = { Rounding = true },
						TitleSettings = { TextScaled = false, TextSize = 18 },
						DescriptionSettings = { TextScaled = false, TextSize = 18 },
					})
				end
			else
				spawn(function()
					lib.Notify("Reminder", "Enable Anti Crash Roblox if not dealing damage", _G.imageLogo, { Duration = 5, Main = { Rounding = true } })
				end)

				local now = tick()

				coroutine.wrap(function()
					while _G.AutoFarming and _G.AutoFarming do
						AutoFarmElapse:Change("Time elapsed: <font color='rgb(255,255,255)'>" .. os.date("!%H:%M:%S", tick() - now) .. "</font>", { 255, 128, 0 })
						wait(1)
					end
				end)()

				coroutine.wrap(function()
					while _G.AutoFarming do
						if not _G.AutoFarming then
							break
						end

						pcall(function()
							if player.Character.Humanoid.Health > 0 and player.Character.HumanoidRootPart and player.Character.Remotes.KeyEvent then
								if _G.CurrentSettings.AutoArata and not findobj(player.Character, "Arata") then
									fn14("Zero")
								end

								if _G.CurrentSettings.AutoMask and not player.PlayerFolder.Mask.Value then
									fn14("M")
								end

								if not (findobj(player.Character, "Kagune") or findobj(player.Character, "Quinque")) then
									fn14(tbl3.stages[tonumber(_G.CurrentSettings.Stages)])
								end

								if _G.CurrentSettings.AutoQuest and (not findobj(player.PlayerFolder.CurrentQuest.Complete, "Aogiri Member") or player.PlayerFolder.CurrentQuest.Complete["Aogiri Member"].Value == player.PlayerFolder.CurrentQuest.Complete["Aogiri Member"].Max.Value) then
									fn16(true)
									return
								end

								if _G.CurrentSettings.AutoCashOut then
									local v2 = oldtick

									if tick() - v2 > 7200 then
										fn16()
									end
								end

								local character = getCharacter2()

								if character then
									foundnew = false
									_G.reachednpc = false
									local isBoss = isFarmedBoss(character)
									local bossMethod = character.Name == "Kishou Arima" and _G.CurrentSettings.BossMethod == "Under" and "Behind" or _G.CurrentSettings.BossMethod
									local yenStart = YenRewardBosses[character.Name] and tonumber(player.PlayerFolder.Stats.Yen.Value)

									local function yenRewarded()
										return yenStart and tonumber(player.PlayerFolder.Stats.Yen.Value) >= yenStart + 2000000
									end

									coroutine.wrap(function()
										while _G.reachednpc do
											if character ~= getCharacter2() then
												foundnew = true
												break
											else
												task.wait(0.1)
											end
										end
									end)()

									if not isBoss then
										local n = (_G.CurrentSettings.NPCMethod == "Above" or _G.CurrentSettings.NPCMethod == "In Front") and 1 or -1
										local n2 = (_G.CurrentSettings.NPCMethod == "Above" or _G.CurrentSettings.NPCMethod == "In Front") and -1 or 1
										local n3

										if _G.CurrentSettings.NPCMethod ~= "Above" and _G.CurrentSettings.NPCMethod ~= "Under" then
											n3 = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(_G.CurrentSettings.NPCMethod == "In Front" and 180 or 0), 0) + character.HumanoidRootPart.CFrame.lookVector * n * _G.CurrentSettings.DistanceFromNpc
										else
											n3 = CFrame.new(character.HumanoidRootPart.Position) * CFrame.Angles(math.rad(n2 * 90), 0, 0) + Vector3.new(0, n * _G.CurrentSettings.DistanceFromNpc, 0)
										end

										TP1(n3)

										spawn(function()
											pcall(function()
												local x = character.HumanoidRootPart.Position.X
												local y = character.HumanoidRootPart.Position.Y
												local z = character.HumanoidRootPart.Position.Z
												local currentCamera2 = workspace.CurrentCamera
												game.ReplicatedStorage.Remotes.UpdateCharData:FireServer(CFrame.lookAt(Vector3.new(game.Players.LocalPlayer.Character.HumanoidRootPart.Position.X, character.HumanoidRootPart.Position.Y, game.Players.LocalPlayer.Character.HumanoidRootPart.Position.Z), Vector3.new(x, y, z)), currentCamera2:WorldToScreenPoint(character.HumanoidRootPart.Position), n3, nil)
											end)
										end)
									else
										local n = (bossMethod == "Above" or bossMethod == "In Front") and 1 or -1
										local n2 = (bossMethod == "Above" or bossMethod == "In Front") and -1 or 1
										local n3

										if bossMethod ~= "Above" and bossMethod ~= "Under" then
											n3 = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(bossMethod == "In Front" and 180 or 0), 0) + character.HumanoidRootPart.CFrame.lookVector * n * _G.CurrentSettings.DistanceFromBoss
										else
											n3 = CFrame.new(character.HumanoidRootPart.Position) * CFrame.Angles(math.rad(n2 * 90), 0, 0) + Vector3.new(0, n * _G.CurrentSettings.DistanceFromBoss, 0)
										end

										TP1(n3)

										spawn(function()
											pcall(function()
												local x = character.HumanoidRootPart.Position.X
												local y = character.HumanoidRootPart.Position.Y
												local z = character.HumanoidRootPart.Position.Z
												local currentCamera2 = workspace.CurrentCamera
												game.ReplicatedStorage.Remotes.UpdateCharData:FireServer(CFrame.lookAt(Vector3.new(game.Players.LocalPlayer.Character.HumanoidRootPart.Position.X, character.HumanoidRootPart.Position.Y, game.Players.LocalPlayer.Character.HumanoidRootPart.Position.Z), Vector3.new(x, y, z)), currentCamera2:WorldToScreenPoint(character.HumanoidRootPart.Position), n3, nil)
											end)
										end)
									end

									_G.reachednpc = true

									if not foundnew then
										_G.SafeZoning = fn23(character.HumanoidRootPart)

										while findobj(findobj(character.Parent, character.Name), "Head") and player.Character.Humanoid.Health > 0 and _G.AutoFarming and (_G.CurrentSettings.AntiSafeZone ~= true or _G.SafeZoning == false) and not yenRewarded() do
											_G.SafeZoning = fn23(character.HumanoidRootPart)

											if _G.CurrentSettings.AutoArata and not findobj(player.Character, "Arata") then
												fn14("Zero")
											end

											if _G.CurrentSettings.AutoMask and not player.PlayerFolder.Mask.Value then
												fn14("M")
											end

											if not (findobj(player.Character, "Kagune") or findobj(player.Character, "Quinque")) then
												fn14(tbl3.stages[tonumber(_G.CurrentSettings.Stages)])
											end

											if not isBoss then
												local n = (_G.CurrentSettings.NPCMethod == "Above" or _G.CurrentSettings.NPCMethod == "In Front") and 1 or -1
												local n2 = (_G.CurrentSettings.NPCMethod == "Above" or _G.CurrentSettings.NPCMethod == "In Front") and -1 or 1

												for k, v2 in pairs(_G.CurrentSettings.SkillsNPC) do
													if player.PlayerFolder.CanAct.Value and v2 and tbl3.skills[k].Value ~= "DownTime" then
														fn14(k)
													end
												end

												if fn23(player.Character.HumanoidRootPart) then
													player.Character.HumanoidRootPart.CFrame = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(_G.CurrentSettings.NPCMethod ~= "In Front" and 180 or 0), 0) + character.HumanoidRootPart.CFrame.lookVector * (_G.CurrentSettings.NPCMethod == "In Front" and -1 or 1) * _G.CurrentSettings.DistanceFromNpc
												elseif _G.CurrentSettings.NPCMethod ~= "Above" and _G.CurrentSettings.NPCMethod ~= "Under" then
													player.Character.HumanoidRootPart.CFrame = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(_G.CurrentSettings.NPCMethod == "In Front" and 180 or 0), 0) + character.HumanoidRootPart.CFrame.lookVector * n * _G.CurrentSettings.DistanceFromNpc
												else
													player.Character.HumanoidRootPart.CFrame = CFrame.new(character.HumanoidRootPart.Position) * CFrame.Angles(math.rad(n2 * 90), 0, 0) + Vector3.new(0, n * _G.CurrentSettings.DistanceFromNpc, 0)
												end
											else
												local n = (bossMethod == "Above" or bossMethod == "In Front") and 1 or -1
												local n2 = (bossMethod == "Above" or bossMethod == "In Front") and -1 or 1

												for k, skill in pairs(_G.CurrentSettings.Skills) do
													if player.PlayerFolder.CanAct.Value and skill and tbl3.skills[k].Value ~= "DownTime" then
														fn14(k)
													end
												end

												if fn23(player.Character.HumanoidRootPart) then
													player.Character.HumanoidRootPart.CFrame = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(bossMethod ~= "In Front" and 180 or 0), 0) + character.HumanoidRootPart.CFrame.lookVector * (bossMethod == "In Front" and -1 or 1) * _G.CurrentSettings.DistanceFromBoss
												elseif bossMethod ~= "Above" and bossMethod ~= "Under" then
													player.Character.HumanoidRootPart.CFrame = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(bossMethod == "In Front" and 180 or 0), 0) + character.HumanoidRootPart.CFrame.lookVector * n * _G.CurrentSettings.DistanceFromBoss
												else
													player.Character.HumanoidRootPart.CFrame = CFrame.new(character.HumanoidRootPart.Position) * CFrame.Angles(math.rad(n2 * 90), 0, 0) + Vector3.new(0, n * _G.CurrentSettings.DistanceFromBoss, 0)
												end
											end

											spawn(function()
												pcall(function()
													local x = character.HumanoidRootPart.Position.X
													local y = character.HumanoidRootPart.Position.Y
													local z = character.HumanoidRootPart.Position.Z
													local currentCamera2 = workspace.CurrentCamera
													game.ReplicatedStorage.Remotes.UpdateCharData:FireServer(CFrame.lookAt(Vector3.new(game.Players.LocalPlayer.Character.HumanoidRootPart.Position.X, character.HumanoidRootPart.Position.Y, game.Players.LocalPlayer.Character.HumanoidRootPart.Position.Z), Vector3.new(x, y, z)), currentCamera2:WorldToScreenPoint(character.HumanoidRootPart.Position), player.Character.HumanoidRootPart.CFrame, nil)
												end)
											end)

											if player.PlayerFolder.CanAct.Value then
												fn14("Mouse1")
											end

											task.wait()
										end

										if yenRewarded() then
											BossCooldowns[character.Name] = tick()
										end

										if character.Name == "Gyakusatsu" then
											player.Character.Humanoid.Health = 0
										end

										if _G.CurrentSettings.EatCorpse and _G.AutoFarming and player.Character.Humanoid.Health > 0 and not table.find(NoCorpseBosses, character.Name) and not findobj(character.Parent, "Gyakusatsu") then
											pcall(function()
												repeat
													fn18(character)
													wait()
												until not character:FindFirstChild(character.Name .. " Corpse")
											end)
										end
									end
								end
							else
								tbl3.died = true
							end
						end)

						wait()
					end
				end)()
			end
		end)

		heartsSection:LabelColor("For Main", { 255, 128, 0 })
		HeartElapsed = heartsSection:LeftLabelColor("Time elapsed:", { 255, 128, 0 })
		HeartEarn = heartsSection:LeftLabelColor("Hearts: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		oldhearts = game.Players.LocalPlayer.PlayerFolder.Inventory.Hearts.Value

		game.Players.LocalPlayer.PlayerFolder.Inventory.Hearts.Changed:Connect(function(arg)
			HeartEarn:Change("Hearts: <font color='rgb(255,255,255)'>" .. tostring(arg - oldhearts) .. "</font>", { 255, 128, 0 })
		end)

		list = {}

		for _, player2 in pairs(game.Players:GetPlayers()) do
			if player2 ~= game.Players.LocalPlayer then
				table.insert(list, player2.Name)
			end
		end

		PlayerFarm = heartsSection:MultiDropdown("Player to Farm", list, { "" }, function(playersToFarm)
			_G.PlayersToFarm = playersToFarm
		end)

		heartsSection:ButtonTog("Auto Farm Player", _G.HeartFarming or false, function(heartFarming)
			_G.HeartFarming = heartFarming
			local localPlayer2 = game.Players.LocalPlayer

			if heartFarming then
				MainAutoFarmToggleButton:Update(false)
				local now = tick()

				coroutine.wrap(function()
					while _G.HeartFarming and _G.HeartFarming do
						HeartElapsed:Change("Time elapsed: <font color='rgb(255,255,255)'>" .. os.date("!%H:%M:%S", tick() - now) .. "</font>", { 255, 128, 0 })
						wait(1)
					end
				end)()

				coroutine.wrap(function()
					while _G.HeartFarming and _G.HeartFarming do
						pcall(function()
							if _G.HeartFarming and localPlayer2.Character.Humanoid.Health > 0 then
								pcall(function()
									fn20()
								end)
							end

							if localPlayer2.Character.Humanoid.Health > 0 and localPlayer2.Character.HumanoidRootPart and localPlayer2.Character.Remotes.KeyEvent then
								if _G.CurrentSettings.AutoArata and not findobj(localPlayer2.Character, "Arata") then
									fn14("Zero")
								end

								if _G.CurrentSettings.AutoMask and not localPlayer2.PlayerFolder.Mask.Value then
									fn14("M")
								end

								if not (_G.CurrentSettings.HeartSettings.NoWeapon or findobj(localPlayer2.Character, "Kagune") or findobj(localPlayer2.Character, "Quinque")) then
									fn14(tbl3.stages[tonumber(_G.CurrentSettings.Stages)])
								end

								local character = getCharacter()

								if character then
									local flag2 = false
									_G.reachedplayer = false

									coroutine.wrap(function()
										while _G.reachedplayer do
											if character ~= getCharacter2() then
												flag2 = true
												break
											else
												task.wait(0.1)
											end
										end
									end)()

									local n = (_G.CurrentSettings.HeartSettings.PlayerMethod == "Above" or _G.CurrentSettings.HeartSettings.PlayerMethod == "In Front") and 1 or -1
									local n2 = (_G.CurrentSettings.HeartSettings.PlayerMethod == "Above" or _G.CurrentSettings.HeartSettings.PlayerMethod == "In Front") and -1 or 1
									local n3

									if _G.CurrentSettings.HeartSettings.PlayerMethod ~= "Above" and _G.CurrentSettings.HeartSettings.PlayerMethod ~= "Under" then
										n3 = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(_G.CurrentSettings.HeartSettings.PlayerMethod == "In Front" and 180 or 0), 0) + character.HumanoidRootPart.CFrame.lookVector * n * _G.CurrentSettings.HeartSettings.DistanceFromPlayer
									else
										n3 = CFrame.new(character.HumanoidRootPart.Position) * CFrame.Angles(math.rad(n2 * 90), 0, 0) + Vector3.new(0, n * _G.CurrentSettings.HeartSettings.DistanceFromPlayer, 0)
									end

									TP2(n3)
									_G.reachedplayer = true

									if not flag2 then
										_G.SafeZoningPlayer = fn23(character.HumanoidRootPart)

										while findobj(findobj(character.Parent, character.Name), "Head") and localPlayer2.Character.Humanoid.Health > 0 and character.Humanoid.Health > 0 and _G.HeartFarming and (_G.CurrentSettings.AntiSafeZone ~= true or _G.SafeZoningPlayer == false) do
											_G.SafeZoningPlayer = fn23(character.HumanoidRootPart)

											if _G.CurrentSettings.AutoArata and not findobj(localPlayer2.Character, "Arata") then
												fn14("Zero")
											end

											if _G.CurrentSettings.AutoMask and not localPlayer2.PlayerFolder.Mask.Value then
												fn14("M")
											end

											if not (_G.CurrentSettings.HeartSettings.NoWeapon or findobj(localPlayer2.Character, "Kagune") or findobj(localPlayer2.Character, "Quinque")) then
												fn14(tbl3.stages[tonumber(_G.CurrentSettings.Stages)])
											end

											local n4 = (_G.CurrentSettings.HeartSettings.PlayerMethod == "Above" or _G.CurrentSettings.HeartSettings.PlayerMethod == "In Front") and 1 or -1
											local n5 = (_G.CurrentSettings.HeartSettings.PlayerMethod == "Above" or _G.CurrentSettings.HeartSettings.PlayerMethod == "In Front") and -1 or 1

											for k, v2 in pairs(_G.CurrentSettings.HeartSettings.SkillsPlayer) do
												if localPlayer2.PlayerFolder.CanAct.Value and v2 and tbl3.skills[k].Value ~= "DownTime" then
													fn14(k)
												end
											end

											if fn23(localPlayer2.Character.HumanoidRootPart) then
												localPlayer2.Character.HumanoidRootPart.CFrame = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(_G.CurrentSettings.HeartSettings.PlayerMethod ~= "In Front" and 180 or 0), 0) + character.HumanoidRootPart.CFrame.lookVector * (_G.CurrentSettings.HeartSettings.PlayerMethod == "In Front" and -1 or 1) * _G.CurrentSettings.HeartSettings.DistanceFromPlayer
											elseif _G.CurrentSettings.HeartSettings.PlayerMethod ~= "Above" and _G.CurrentSettings.HeartSettings.PlayerMethod ~= "Under" then
												localPlayer2.Character.HumanoidRootPart.CFrame = character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(_G.CurrentSettings.HeartSettings.PlayerMethod == "In Front" and 180 or 0), 0) + character.HumanoidRootPart.CFrame.lookVector * n4 * _G.CurrentSettings.HeartSettings.DistanceFromPlayer
											else
												localPlayer2.Character.HumanoidRootPart.CFrame = CFrame.new(character.HumanoidRootPart.Position) * CFrame.Angles(math.rad(n5 * 90), 0, 0) + Vector3.new(0, n4 * _G.CurrentSettings.HeartSettings.DistanceFromPlayer, 0)
											end

											if localPlayer2.PlayerFolder.CanAct.Value then
												fn14("Mouse1")
											end

											task.wait()
										end
									end
								end
							else
								tbl3.died = true
							end
						end)

						wait()
					end
				end)()
			end
		end)

		heartsSection:LabelColor("For Alts", { 255, 128, 0 })

		heartsSection:Dropdown("Place", { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12" }, _G.CurrentSettings.HeartSettings.Place, function(place)
			_G.CurrentSettings.HeartSettings.Place = place
			fn12()
		end)

		heartsSection:Toggle("Teleport to Farming Place", _G.CurrentSettings.HeartSettings.AutoTP, function(autoTP)
			_G.CurrentSettings.HeartSettings.AutoTP = autoTP
			fn12()

			if not autoTP then
				pcall(function()
					if game.Players.LocalPlayer.Character.Humanoid.Health > 0 and not game.Players.LocalPlayer.Character:FindFirstChild("ClientControl") then
						game.Players.LocalPlayer.Character.Humanoid.Health = 0
					end
				end)
			else
				task.spawn(function()
					while _G.CurrentSettings.HeartSettings.AutoTP do
						if not _G.CurrentSettings.HeartSettings.AutoTP then
							break
						end

						pcall(function()
							game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(tbl3.PlacePos[tonumber(_G.CurrentSettings.HeartSettings.Place)])
						end)

						pcall(function()
							if game.Players.LocalPlayer.Character:FindFirstChild("ClientControl") then
								game.Players.LocalPlayer.Character.ClientControl:Destroy()
							end
						end)

						local function fn27()
							pcall(function()
								if game.Players.LocalPlayer.Character.Humanoid.Health ~= game.Players.LocalPlayer.Character.Humanoid.MaxHealth and game.Players.LocalPlayer.Character.Humanoid.Health ~= 0 and not game.Players.LocalPlayer.Character:FindFirstChild("ClientControl") then
									game.Players.LocalPlayer.Character.Humanoid.Health = 0
								end
							end)
						end

						spawn(fn27)
						task.wait()
					end
				end)
			end
		end)

		heartsSection:LabelColor("Configure", { 255, 128, 0 })

		do
			local v2 = nil
			local n = 1

			heartsSection:Dropdown("Multi Exchange", {
				"Exp",
				"Yen",
				"RC",
				"Color Credits",
				"Redo Focus",
				"Guitar Case",
				"I Love You to Death (M)",
				"I Love You to Death (F)",
			}, "", function(arg)
				v2 = arg
			end)

			heartsSection:TextboxRPlaceHolder("Times (Multi)", "1", "1", function(arg)
				n = arg
			end)

			heartsSection:Button("Multi Exchange", function()
				lib.Notify("Porry's Script", "Exchanging Hearts...", _G.imageLogo, {
					Duration = 5,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})

				if not pcall(function()
					for i = 1, tonumber(n) do
						spawn(function()
							game.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("HeartExchange"):InvokeServer(v2)
						end)
					end
				end) then
					lib.Notify("Failed!", "Attempted to exchange.", _G.imageLogo, {
						Duration = 5,
						Main = { Rounding = true },
						TitleSettings = { TextScaled = false, TextSize = 18 },
						DescriptionSettings = { TextScaled = false, TextSize = 18 },
					})
				else
					lib.Notify("Porry's Script", "Exchanged Success!", _G.imageLogo, {
						Duration = 5,
						Main = { Rounding = true },
						TitleSettings = { TextScaled = false, TextSize = 18 },
						DescriptionSettings = { TextScaled = false, TextSize = 18 },
					})
				end
			end)
		end

		heartsSection:Toggle("No weapons", _G.CurrentSettings.HeartSettings.NoWeapon, function(noWeapon)
			_G.CurrentSettings.HeartSettings.NoWeapon = noWeapon
			fn12()
		end)

		heartsSection:Dropdown("Player Method", { "Above", "Under", "Behind", "In Front" }, _G.CurrentSettings.HeartSettings.PlayerMethod, function(npcMethod)
			_G.CurrentSettings.NPCMethod = npcMethod
			fn12()
		end)

		LoadSkills = {}
		removedFirst = false

		for k, v2 in pairs(_G.CurrentSettings.HeartSettings.SkillsPlayer) do
			if v2 then
				if not removedFirst then
					table.clear(LoadSkills)
					removedFirst = true
				end

				table.insert(LoadSkills, k)
			end
		end

		if not removedFirst then
			LoadSkills = { "" }
		end

		heartsSection:MultiDropdown("Skills For Player", { "E", "R", "F", "C" }, LoadSkills, function(arg)
			for k in pairs(_G.CurrentSettings.HeartSettings.SkillsPlayer) do
				_G.CurrentSettings.HeartSettings.SkillsPlayer[k] = false
			end

			for _, v2 in next, arg, nil do
				_G.CurrentSettings.HeartSettings.SkillsPlayer[v2] = true
			end

			fn12()
		end)

		heartsSection:Slider("Distance from Player", 0, 25, _G.CurrentSettings.HeartSettings.DistanceFromPlayer, function(distanceFromPlayer)
			_G.CurrentSettings.DistanceFromPlayer = distanceFromPlayer
			fn12()
		end)

		webhookConfigureSection:TextboxWebhook("Webhook URL", _G.CurrentSettings.Webhook.URL, function(url)
			_G.CurrentSettings.Webhook.URL = url
			fn12()
		end)

		webhookConfigureSection:Button("Test Webhook", function()
			if not fn25(_G.CurrentSettings.Webhook.URL) then
				lib.Notify("Webhook Fail!", "Failed to send webhook, check your URL", _G.imageLogo, {
					Duration = 4,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			else
				lib.Notify("Webhook Test!", "SUCCESS sent webhook", _G.imageLogo, {
					Duration = 4,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end
		end)

		section:LeftLabelColor("Send your current config to webhook!", { 255, 255, 255 })

		section:Button("Export Config to Webhook", function()
			local v2 = fn24(_G.CurrentSettings.Webhook.URL)

			if v2 == "file-fail" then
				lib.Notify("Webhook Fail!", "Failed to send config file, try again", _G.imageLogo, {
					Duration = 4,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			elseif v2 == "success" then
				lib.Notify("Exported Config!", "Sent to webhook.", _G.imageLogo, {
					Duration = 4,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			else
				lib.Notify("Webhook Fail!", "Failed to send webhook, check your URL", _G.imageLogo, {
					Duration = 4,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end
		end)

		section:LeftLabelColor("Send your current config to webhook!", { 255, 255, 255 })
		section:LeftLabelColor("Use for setup multi account.", { 255, 255, 255 })
		section:LeftLabelColor("Note: can put in auto execute.", { 150, 150, 150 })
		IntervalLabel = webhookNotificationSection:LabelColor("Send webhook every<font color='rgb(" .. tostring(ThemeColorString) .. ")'> " .. tostring(_G.CurrentSettings.Webhook.Interval) .. " </font>minute(s)", { 255, 255, 255 })

		webhookNotificationSection:Toggle("Send stats to webhook", _G.CurrentSettings.Webhook.SendStats, function(sendStats)
			_G.CurrentSettings.Webhook.SendStats = sendStats
			fn12()

			if sendStats then
				task.spawn(function()
					local n = 0

					while _G.CurrentSettings.Webhook.SendStats do
						local elapsed = tick() - n

						if tonumber(_G.CurrentSettings.Webhook.Interval) * 60 < elapsed then
							fn26(_G.CurrentSettings.Webhook.URL)
							n = tick()
						end

						if _G.CurrentSettings.Webhook.SendStats then
							task.wait(10)
							continue
						end
						break
					end
				end)
			end
		end)

		webhookNotificationSection:Toggle("Ping @everyone", _G.CurrentSettings.Webhook.PingEveryone, function(pingEveryone)
			_G.CurrentSettings.Webhook.PingEveryone = pingEveryone
			fn12()
		end)

		webhookNotificationSection:Toggle("Kick Notifer", _G.CurrentSettings.Webhook.KickNotifer, function(kickNotifer)
			_G.CurrentSettings.Webhook.KickNotifer = kickNotifer
			fn12()
		end)

		coroutine.wrap(function()
			repeat
				wait()
			until game.CoreGui:FindFirstChild("RobloxPromptGui") and game.CoreGui.RobloxPromptGui:FindFirstChild("promptOverlay") and game.CoreGui.RobloxPromptGui.promptOverlay:FindFirstChild("ErrorPrompt") and game.CoreGui.RobloxPromptGui.promptOverlay.ErrorPrompt:FindFirstChild("MessageArea") and game.CoreGui.RobloxPromptGui.promptOverlay.ErrorPrompt.MessageArea:FindFirstChild("ErrorFrame") and game.CoreGui.RobloxPromptGui.promptOverlay.ErrorPrompt.MessageArea.ErrorFrame:FindFirstChild("ErrorMessage")

			if _G.CurrentSettings.Webhook.KickNotifer then
				discMessage = game.CoreGui.RobloxPromptGui.promptOverlay.ErrorPrompt.TitleFrame.ErrorTitle.Text
				kickMessage = game.CoreGui.RobloxPromptGui.promptOverlay.ErrorPrompt.MessageArea.ErrorFrame.ErrorMessage.Text
				_G.WebhookRandomNumber = _G.WebhookRandomNumber + 1
				_G.CurrentSettings.Webhook.SendStats = false

				local function getDate()
					local now = os.time()
					return (os.date("!%Y-%m-%dT%H:%M:%SZ", now))
				end

				local tbl5 = { content = "@everyone" }
				local embeds = {}

				local embed = {
					title = "Ro Ghoul Kick Notification",
					url = "https://discord.gg/zzJEfMBTR2",
					color = 16740352,
				}

				local fields = {}
				local usernameField = { name = "Username:", value = "||" .. tostring(game.Players.LocalPlayer.Name) .. "||" }
				local field = { name = tostring(discMessage), value = "```arm\n" .. tostring(kickMessage) .. "\n```" }
				fields[1] = usernameField
				fields[2] = field
				embed.fields = fields

				embed.footer = {
					text = "Join my discord? | discord.gg/zzJEfMBTR2",
					icon_url = "https://media.discordapp.net/attachments/1270953911317958666/1326105853647913012/13414256-ed42-4a61-8327-2c8d33542883.png?ex=677e37d1&is=677ce651&hm=b8dbc98d9a1e8ff5f9141a6d38d29a7db611c47cbd15848c10da1f7978cb79ae&=&format=webp&quality=lossless&width=636&height=636",
				}

				embed.timestamp = getDate()

				embed.thumbnail = {
					url = "https://media.discordapp.net/attachments/1270953911317958666/1326091818869198909/umaruiconn.png?ex=677f7c3f&is=677e2abf&hm=bfb4d9247922ae4d5ea2c1190aef4d5083ee9fa2f3b4604d8bf65b88fd04355b&=&format=webp&quality=lossless&width=636&height=636",
				}

				embeds[1] = embed
				tbl5.embeds = embeds
				tbl5.username = "Porry's Script | Kick Notifer [" .. tostring(_G.WebhookRandomNumber) .. "]"
				tbl5.avatar_url = "https://media.discordapp.net/attachments/1270953911317958666/1326091818869198909/umaruiconn.png?ex=677e2abf&is=677cd93f&hm=4f6089e59b11ec2a691f8cd48c6571105112704cb029a2cdfe0a6456ed4642af&=&format=webp&quality=lossless&width=437&height=437"
				tbl5.attachments = {}
				local headers2 = { ["Content-Type"] = "application/json" }

				local ok, result = pcall(function()
					return request({
						Url = tostring(_G.CurrentSettings.Webhook.URL),
						Method = "POST",
						Headers = headers2,
						Body = HttpService2:JSONEncode(tbl5),
					})
				end)
			end
		end)()

		webhookNotificationSection:Textbox("Set interval for send webhook (minutes)", "TYPE NUMBER HERE", function(arg)
			local ok, result = pcall(function()
				return tonumber(arg)
			end)

			successconvert = ok
			number = result

			if successconvert then
				_G.CurrentSettings.Webhook.Interval = number
				fn12()
				IntervalLabel:Change("Send webhook every<font color='rgb(" .. tostring(ThemeColorString) .. ")'> " .. tostring(_G.CurrentSettings.Webhook.Interval) .. " </font>minute(s)", { 255, 255, 255 })
			end
		end)

		AutoFindGyaToggle = autoHopServerSection:Toggle("Auto Find Gyakusatsu", false, function(arg)
			game:GetService("TeleportService"):SetTeleportSetting("PorryGya", arg)

			if arg then
				if not game.Workspace:FindFirstChild("Gyakusatsu") then
					HopServer("PorryGya")
				else
					lib.Notify("Server Hopper", "Found Gyakusatsu!", _G.imageLogo, {
						Duration = 15,
						Main = { Rounding = true },
						TitleSettings = { TextScaled = false, TextSize = 18 },
						DescriptionSettings = { TextScaled = false, TextSize = 18 },
					})

					fn7("Gyakusatsu", _G.CurrentSettings.Webhook.URL)
					AutoFindGyaToggle:Update(false)
				end
			end
		end)

		StatTrack = maskSection:LeftLabelColor("Mask Name: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack1 = maskSection:LeftLabelColor("Current Mask: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack2 = creditsSection2:LeftLabelColor("Mask Credits: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack3 = creditsSection2:LeftLabelColor("Color Credits: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack4 = creditsSection2:LeftLabelColor("Gya Sacs: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack5 = statsSection2:LeftLabelColor("Level: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack6 = statsSection2:LeftLabelColor("Yen: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack7 = statsSection2:LeftLabelColor("RC: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack8 = statsSection2:LeftLabelColor("Rep: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack9 = focusSection:LeftLabelColor("Weapon: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack10 = focusSection:LeftLabelColor("Durability: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack11 = focusSection:LeftLabelColor("Speed: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack12 = focusSection:LeftLabelColor("Physical: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		BossKillLabels = {}

		for _, boss in ipairs(BossList) do
			if findobj(game.Players.LocalPlayer.PlayerFolder.BossKills, boss.Name) then
				BossKillLabels[boss.Name] = totalBossesKilledSection:LeftLabelColor(boss.Label .. ": <font color ='rgb(255,255,255)'></font>", boss.Color)
			end
		end

		StatTrack17 = othersSection:LeftLabelColor("CRH Rank: <font color ='rgb(255,255,255)'></font>", { 255, 128, 0 })

		StatTrack18 = othersSection:Dropdown("Allied", { "" }, "", function()
		end)

		StatTrack30 = othersSection:LeftLabelColor("Trainer 1: <font color ='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack31 = othersSection:LeftLabelColor("Trainer 2: <font color ='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack32 = othersSection:LeftLabelColor("Trainer 3: <font color ='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack19 = weaponSection:LeftLabelColor("Team: <font color='rgb(200, 0, 0)'></font>", { 255, 128, 0 })
		StatTrack20 = weaponSection:LeftLabelColor("Weapon: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack21 = weaponSection:LeftLabelColor("QuinX: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack22 = weaponSection:LeftLabelColor("Slot 1: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack23 = weaponSection:LeftLabelColor("Slot 2: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack24 = colorSection:LeftLabelColor("Primary Color: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack25 = colorSection:LeftLabelColor("Secondary Color: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })
		StatTrack26 = colorSection:DisplayColor("Really Black", BrickColor.new("Really black"))
		StatTrack27 = colorSection:DisplayColor("Really Black", BrickColor.new("Really black"))
		StatTrack28 = gamepassSection:LeftLabelColor(" Own: <font color='rgb(255,255,255)'></font>", { 255, 128, 0 })

		StatTrack29 = gamepassSection:Dropdown("Gamepasses", { "" }, "", function()
		end)

		SelectedPlayer = playerSection:LabelColor("<font color ='rgb(255,255,255)'>Selected:</font>", { 255, 128, 0 })

		playerSection:Textbox("Name:", "Type Here", function(str2)
			for _, player2 in pairs(game.Players:GetPlayers()) do
				if string.find(string.lower(player2.Name), string.lower(str2)) then
					_G.ChosenPlayer = player2.Name
					TrackerList:Change(_G.ChosenPlayer)
					SelectedPlayer:Change("<font color ='rgb(255,255,255)'>Selected:</font> " .. tostring(_G.ChosenPlayer), { 255, 128, 0 })
				end
			end
		end)

		list = {}

		for _, player2 in pairs(game.Players:GetPlayers()) do
			table.insert(list, player2.Name)
		end

		TrackerList = playerSection:Dropdown("Name", list, "", function(chosenPlayer)
			_G.ChosenPlayer = chosenPlayer
			SelectedPlayer:Change("<font color ='rgb(255,255,255)'>Selected:</font> " .. tostring(_G.ChosenPlayer), { 255, 128, 0 })
		end)

		playerSection:Button("Check Stat", function()
			playerstill = false

			for _, player2 in pairs(game.Players:GetPlayers()) do
				if player2.Name == _G.ChosenPlayer and player2:FindFirstChild("PlayerFolder") then
					playerstill = true
				end
			end

			if playerstill then
				local playerFolder = game.Players:FindFirstChild(_G.ChosenPlayer).PlayerFolder
				StatTrack:Change("Mask Name: <font color='rgb(255,255,255)'>" .. tostring(playerFolder.Customization.Nickname.Value) .. "</font>", { 255, 128, 0 })
				StatTrack1:Change("Current Mask: <font color='rgb(255,255,255)'>" .. tostring(playerFolder.Customization.Mask.Value) .. "</font>", { 255, 128, 0 })
				StatTrack2:Change("Mask Credits: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Settings.MaskCredits.Value)) .. "</font>", { 255, 128, 0 })
				StatTrack3:Change("Color Credits: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Settings.ColorCredits.Value)) .. "</font>", { 255, 128, 0 })
				StatTrack4:Change("Gya Sacs: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Inventory.Hearts.Value)) .. "</font>", { 255, 128, 0 })
				StatTrack5:Change("Level: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Stats.Level.Value)) .. "</font>", { 255, 128, 0 })
				StatTrack6:Change("Yen: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Stats.Yen.Value)) .. "</font>", { 255, 128, 0 })
				StatTrack7:Change("RC: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Stats.RC.Value)) .. "</font>", { 255, 128, 0 })
				StatTrack8:Change("Rep: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Stats.Reputation.Value)) .. "</font>", { 255, 128, 0 })
				StatTrack9:Change("Weapon: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Stats.Weapon.Value)) .. "</font>", { 255, 128, 0 })
				StatTrack10:Change("Durability: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Stats.Durability.Value)) .. "</font>", { 255, 128, 0 })
				StatTrack11:Change("Speed: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Stats.Speed.Value)) .. "</font>", { 255, 128, 0 })
				StatTrack12:Change("Physical: <font color='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.Stats.Physical.Value)) .. "</font>", { 255, 128, 0 })
				for name, label in pairs(BossKillLabels) do
					local boss = BossByName[name]
					label:Change(boss.Label .. ": <font color ='rgb(255,255,255)'>" .. tostring(reformatint(playerFolder.BossKills[name].Value)) .. "</font>", boss.Color)
				end
				StatTrack17:Change("CRH Rank: <font color ='rgb(255,255,255)'>" .. tostring(game.Players:FindFirstChild(_G.ChosenPlayer):GetRoleInGroup(16437740) == "Guest" and "None" or game.Players:FindFirstChild(_G.ChosenPlayer):GetRoleInGroup(16437740)) .. "</font>", { 255, 128, 0 })
				StatTrack18:Clear()

				for _, child in pairs(playerFolder.Allied:GetChildren()) do
					StatTrack18:Add(child.Name)
				end

				StatTrack30:Change("Trainer 1: <font color ='rgb(255,255,255)'>" .. tostring(playerFolder.Trainers[tostring(playerFolder.Customization.Team.Value) .. "RosterSlot1"].Value == "" and "None" or playerFolder.Trainers[tostring(playerFolder.Customization.Team.Value) .. "RosterSlot1"].Value) .. "</font>", { 255, 128, 0 })
				StatTrack31:Change("Trainer 2: <font color ='rgb(255,255,255)'>" .. tostring(playerFolder.Trainers[tostring(playerFolder.Customization.Team.Value) .. "RosterSlot2"].Value == "" and "None" or playerFolder.Trainers[tostring(playerFolder.Customization.Team.Value) .. "RosterSlot2"].Value) .. "</font>", { 255, 128, 0 })
				StatTrack32:Change("Trainer 3: <font color ='rgb(255,255,255)'>" .. tostring(playerFolder.Trainers[tostring(playerFolder.Customization.Team.Value) .. "RosterSlot3"].Value == "" and "None" or playerFolder.Trainers[tostring(playerFolder.Customization.Team.Value) .. "RosterSlot3"].Value) .. "</font>", { 255, 128, 0 })
				StatTrack19:Change("Team: " .. tostring(playerFolder.Customization.Team.Value == "Ghoul" and "<font color='rgb(200, 0, 0)'>Ghoul" or "<font color='rgb(4, 175, 236)'>CCG") .. "</font>", { 255, 128, 0 })
				StatTrack20:Change("Weapon: <font color='rgb(255,255,255)'>" .. tostring(playerFolder.Customization.Weapon.Value) .. "</font>", { 255, 128, 0 })

				if playerFolder.Customization.Team.Value == "Ghoul" then
					StatTrack21:Change("QuinX: <font color='rgb(255,255,255)'>" .. tostring(playerFolder.SpecialStat.Special.Value == "" and "None" or playerFolder.SpecialStat.Special.Value) .. "</font>", { 255, 128, 0 })
				else
					StatTrack21:Change("QuinX: <font color='rgb(255,255,255)'>" .. tostring(playerFolder.QuinxStat.Quinx.Value == "" and "None" or playerFolder.QuinxStat.Quinx.Value) .. "</font>", { 255, 128, 0 })
				end

				StatTrack22:Change("Slot 1: <font color='rgb(255,255,255)'>" .. tostring(playerFolder.WepSlots.WepSlot1.Value == "" and "None" or playerFolder.WepSlots.WepSlot1.Value) .. "</font>", { 255, 128, 0 })
				StatTrack23:Change("Slot 2: <font color='rgb(255,255,255)'>" .. tostring(playerFolder.WepSlots.WepSlot2.Value == "" and "None" or playerFolder.WepSlots.WepSlot2.Value) .. "</font>", { 255, 128, 0 })
				StatTrack24:Change("Primary Color: <font color='rgb(255,255,255)'>" .. tostring(playerFolder.Customization.WeaponPrimaryColor.Value) .. "</font>", { 255, 128, 0 })
				StatTrack25:Change("Secondary Color: <font color='rgb(255,255,255)'>" .. tostring(playerFolder.Customization.WeaponSecondaryColor.Value) .. "</font>", { 255, 128, 0 })
				StatTrack26:Change(BrickColor.new(playerFolder.Customization.WeaponPrimaryColor.Value))
				StatTrack27:Change(BrickColor.new(playerFolder.Customization.WeaponSecondaryColor.Value))
				gamepasses = {}

				for _, child in pairs(playerFolder.Gamepass:GetChildren()) do
					if child.Value == true then
						if child.Name == "Yen2" then
							table.insert(gamepasses, "X2 Yen")
						elseif child.Name == "Exp2" then
							table.insert(gamepasses, "X2 EXP")
						elseif child.Name == "Rep2" then
							table.insert(gamepasses, "X2 Yen")
						elseif child.Name == "TrainHalf" then
							table.insert(gamepasses, "Half Train")
						elseif child.Name == "InfRedo" then
							table.insert(gamepasses, "Inf Redo")
						elseif child.Name == "RC2" then
							table.insert(gamepasses, "X2 RC")
						elseif child.Name == "PickColor" then
							table.insert(gamepasses, "Color Picker")
						elseif child.Name == "ColorCase" then
							table.insert(gamepasses, "Rainbow Case")
						elseif child.Name == "The Reaper's Case" then
							table.insert(gamepasses, "The Reaper's Case")
						end
					end
				end

				StatTrack28:Change(" Own: <font color='rgb(255,255,255)'>" .. tostring(table.getn(gamepasses)) .. "</font>", { 255, 128, 0 })
				StatTrack29:Clear()

				for _, v2 in next, gamepasses, nil do
					StatTrack29:Add(v2)
				end
			end
		end)

		funSection:Button("Go to Arena", function()
			wait(0.5)

			if game:GetService("Players").LocalPlayer.PlayerFolder.DuelingArena.Value == true then
				path = game.Workspace:WaitForChild("YamoriTower"):WaitForChild("Door"):WaitForChild("Door")
			else
				path = game.Workspace:WaitForChild("YamoriTowerOutside"):WaitForChild("Door")
			end

			for _, descendant in pairs(path.Parent:GetDescendants()) do
				if descendant.ClassName == "ClickDetector" then
					pcall(function()
						fireclickdetector(descendant)
					end)
				end
			end
		end)

		funSection:Button("Open Weapon Shop", function()
			if game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value == "Ghoul" then
				path = game.Workspace:WaitForChild("KakuhouSurgeonWarehouse"):WaitForChild("Kakuhou Surgeon"):WaitForChild("SurgeonIndicator")
			else
				path = game.Workspace:WaitForChild("CCGLab"):WaitForChild("Drawer"):WaitForChild("ShopIndicator")
			end

			for _, descendant in pairs(path.Parent:GetDescendants()) do
				if descendant.ClassName == "ClickDetector" then
					pcall(function()
						fireclickdetector(descendant)
					end)
				end
			end
		end)

		funSection:Button("Open QuinX Shop", function()
			if game:GetService("Players").LocalPlayer.PlayerFolder.Customization.Team.Value == "Ghoul" then
				path = game.Workspace:WaitForChild("MisterBuilding"):WaitForChild("Mister"):WaitForChild("MisterIndicator")
			else
				path = game.Workspace:WaitForChild("CCGLab"):WaitForChild("UpperFloor"):WaitForChild("Joint"):WaitForChild("Model")
			end

			for _, descendant in pairs(path.Parent:GetDescendants()) do
				if descendant.ClassName == "ClickDetector" then
					pcall(function()
						fireclickdetector(descendant)
					end)
				end
			end
		end)

		funSection:Button("Open Mask Shop", function()
			pcall(function()
				fireclickdetector(workspace.UtaMaskShop.ShopIndicator.ClickDetector)
			end)
		end)

		funSection:Button("Disable Cam Shake", function()
			lib.Notify("This is little BUGGY", "You will need to press this once you died", _G.imageLogo, {
				Duration = 5,
				Main = { Rounding = true },
				TitleSettings = { TextScaled = false, TextSize = 18 },
				DescriptionSettings = { TextScaled = false, TextSize = 18 },
			})

			if game.Players.LocalPlayer.Character.Remotes:FindFirstChild("CamShake") then
				game.Players.LocalPlayer.Character.Remotes:FindFirstChild("CamShake"):Destroy()
				wait(0.5)

				lib.Notify("RESET!?", "If you are using weapon. You have to reset and re-enable!", _G.imageLogo, {
					Duration = 5,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end
		end)

		game.Players.LocalPlayer.PlayerGui.ChildAdded:Connect(function(child)
			if child.Name == "" and _G.RemoveInsan then
				child.Enabled = false
			end
		end)

		funSection:Toggle("Remove Kakuja Text Effect", false, function(removeInsan)
			_G.RemoveInsan = removeInsan

			if not _G.RemoveInsan then
				if game.Players.LocalPlayer.PlayerGui:FindFirstChild("") then
					game.Players.LocalPlayer.PlayerGui:FindFirstChild("").Enabled = true
				end
			elseif game.Players.LocalPlayer.PlayerGui:FindFirstChild("") then
				game.Players.LocalPlayer.PlayerGui:FindFirstChild("").Enabled = false
			end
		end)

		do
			local connection = nil

			funSection:Toggle("No Animation", false, function(noAnimationToggle)
				_G.NoAnimationToggle = noAnimationToggle

				pcall(function()
					local character = game.Players.LocalPlayer.Character
					local humanoid = character:WaitForChild("Humanoid")

					if connection then
						connection:Disconnect()
						connection = nil
					end

					connection = humanoid.AnimationPlayed:Connect(function(arg)
						task.defer(function()
							if _G.NoAnimationToggle and not string.find(arg.Animation.AnimationId, "Porry") then
								arg:Stop()
							end
						end)
					end)

					character.AncestryChanged:Connect(function()
						if not character:IsDescendantOf(game) and connection then
							connection:Disconnect()
							connection = nil
						end
					end)
				end)
			end)

			mblur = Instance.new("BlurEffect", game.Workspace.Camera)
			mblur.Size = 0

			funSection:Toggle("Motion Blur", false, function(arg)
				local camera = game.Workspace.Camera
				local lookVector = camera.CFrame.LookVector

				if connectionMotionBlur then
					connectionMotionBlur:Disconnect()
					connectionMotionBlur = nil
				end

				if not arg then
					if mblur then
						mblur.Size = 0
					end
				else
					connectionMotionBlur = game:GetService("RunService").RenderStepped:Connect(function()
						if not camera or not camera.CFrame then
							return
						end
						local lookVector2 = camera.CFrame.LookVector
						mblur.Size = math.abs((lookVector2 - lookVector).Magnitude) * 15 * 5 / 2
						lookVector = lookVector2
					end)
				end
			end)

			blatantSection:Toggle("No Clip", false, function(arg)
				if noclipConnect then
					noclipConnect:Disconnect()
					noclipConnect = nil
				end

				if not arg then
					pcall(function()
						for _, descendant in pairs(game:GetService("Players").LocalPlayer.Character:GetDescendants()) do
							if descendant:IsA("BasePart") then
								descendant.CanCollide = true
							end
						end
					end)
				else
					noclipConnect = game:GetService("RunService").Stepped:Connect(function()
						pcall(function()
							for _, descendant in pairs(game:GetService("Players").LocalPlayer.Character:GetDescendants()) do
								if descendant:IsA("BasePart") then
									descendant.CanCollide = false
								end
							end
						end)
					end)
				end
			end)

			_G.NotifcationBosses = {}

			local bossStatusLabels = {}

			local function setBossStatus(boss, spawned)
				local text = boss.Label .. ": <font color='rgb(" .. (spawned and "0, 184, 46" or "199, 3, 0") .. ")'>" .. (spawned and "SPAWN" or "DEAD") .. "</font>"

				if bossStatusLabels[boss.Name] then
					bossStatusLabels[boss.Name]:Change(text, boss.Color)
				else
					bossStatusLabels[boss.Name] = bossesSpawnStatusSection:LabelColor(text, boss.Color)
				end
			end

			local notifierBosses = {}

			for _, boss in ipairs(BossList) do
				local model = game.Workspace.NPCSpawns:FindFirstChild(boss.Name, true)
				setBossStatus(boss, model ~= nil and model:IsA("Model"))
				table.insert(notifierBosses, boss.Label)
			end

			bossesSpawnStatusSection:MultiDropdown("Spawn Notifier", notifierBosses, { "" }, function(notifcationBosses)
				_G.NotifcationBosses = notifcationBosses
			end)

			game.Workspace.NPCSpawns.DescendantAdded:Connect(function(descendant)
				local boss = BossByName[descendant.Name]

				if not boss or not descendant:IsA("Model") then
					return
				end

				setBossStatus(boss, true)

				if boss.Name == "Gyakusatsu" then
					task.spawn(fn11)
				end

				if table.find(_G.NotifcationBosses, boss.Label) then
					lib.Notify("Porry NOTIFER", boss.Label:upper() .. " SPAWN!!!", _G.imageLogo, {
						Duration = 8,
						Main = { Rounding = true },
						TitleSettings = { TextScaled = false, TextSize = 18 },
						DescriptionSettings = { TextScaled = false, TextSize = 18 },
					})
				end
			end)

			game.Workspace.NPCSpawns.DescendantRemoving:Connect(function(descendant)
				local boss = BossByName[descendant.Name]

				if boss and descendant:IsA("Model") then
					setBossStatus(boss, false)
				end
			end)

			alliesSection:Button("Ally Everyone", function()
				currentallied = {}
				allytocopy = {}

				compareTables = function(list2, list3)
					local list4 = {}
					local tbl5 = { table1Only = {}, table2Only = {} }
					local tbl6 = {}
					local tbl7 = {}

					for _, v2 in ipairs(list3) do
						tbl6[v2] = true
					end

					for _, v2 in ipairs(list2) do
						tbl7[v2] = true
					end

					for _, v2 in ipairs(list2) do
						if not tbl6[v2] then
							table.insert(tbl5.table1Only, v2)
						else
							table.insert(list4, v2)
						end
					end

					for _, v2 in ipairs(list3) do
						if not tbl7[v2] then
							table.insert(tbl5.table2Only, v2)
						end
					end

					return list4, tbl5
				end

				for _, child in pairs(game.Players.LocalPlayer.PlayerFolder.Allied:GetChildren()) do
					table.insert(currentallied, child.Name)
				end

				for _, child in pairs(game.Players:GetChildren()) do
					table.insert(allytocopy, child.Name)
				end

				local v2, v3 = compareTables(currentallied, allytocopy)

				for _, v4 in ipairs(v3.table1Only) do
					game:GetService("ReplicatedStorage").Remotes.Ally.ToggleAlly:InvokeServer(v4)
				end

				for _, v4 in ipairs(v3.table2Only) do
					game:GetService("ReplicatedStorage").Remotes.Ally.ToggleAlly:InvokeServer(v4)
				end

				lib.Notify("Porry's Script", "Allied Everyone!", _G.imageLogo, {
					Duration = 5,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end)

			alliesSection:Button("Un-Ally Everyone", function()
				for _, child in pairs(game.Players.LocalPlayer.PlayerFolder.Allied:GetChildren()) do
					game:GetService("ReplicatedStorage").Remotes.Ally.ToggleAlly:InvokeServer(child.Name)
				end

				lib.Notify("Porry's Script", "Un-allied Everyone!", _G.imageLogo, {
					Duration = 5,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end)

			alliesSection:LabelColor("Copy your allied list", { 255, 128, 0 })

			alliesSection:Button("Get Allied List", function()
				Allied = {}

				for _, child in pairs(game.Players.LocalPlayer.PlayerFolder.Allied:GetChildren()) do
					if game.Players:FindFirstChild(child.Name) then
						table.insert(Allied, child.Name)
					end
				end

				if not table.find(Allied, game.Players.LocalPlayer.Name) then
					table.insert(Allied, game.Players.LocalPlayer.Name)
				end

				if Allied ~= {} then
					setclipboard(table.concat(Allied, ", "))
				end

				lib.Notify("Porry's Script", "Copied Ally list to Clipboard!", _G.imageLogo, {
					Duration = 5,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end)

			alliesSection:LabelColor("Ally same as someone", { 255, 128, 0 })
			list = {}

			for _, player2 in pairs(game.Players:GetPlayers()) do
				if player2 ~= game.Players.LocalPlayer then
					table.insert(list, player2.Name)
				end
			end

			CopyAlly = alliesSection:Dropdown("Copy Ally", list, "", function(playerName)
				currentallied = {}
				allytocopy = {}
				table.insert(allytocopy, playerName)

				compareTables = function(list2, list3)
					local list4 = {}
					local tbl5 = { table1Only = {}, table2Only = {} }
					local tbl6 = {}
					local tbl7 = {}

					for _, v2 in ipairs(list3) do
						tbl6[v2] = true
					end

					for _, v2 in ipairs(list2) do
						tbl7[v2] = true
					end

					for _, v2 in ipairs(list2) do
						if not tbl6[v2] then
							table.insert(tbl5.table1Only, v2)
						else
							table.insert(list4, v2)
						end
					end

					for _, v2 in ipairs(list3) do
						if not tbl7[v2] then
							table.insert(tbl5.table2Only, v2)
						end
					end

					return list4, tbl5
				end

				for _, child in pairs(game.Players.LocalPlayer.PlayerFolder.Allied:GetChildren()) do
					table.insert(currentallied, child.Name)
				end

				for _, child in pairs(game.Players[playerName].PlayerFolder.Allied:GetChildren()) do
					table.insert(allytocopy, child.Name)
				end

				local v2, v3 = compareTables(currentallied, allytocopy)

				for _, v4 in ipairs(v3.table1Only) do
					game:GetService("ReplicatedStorage").Remotes.Ally.ToggleAlly:InvokeServer(v4)
				end

				for _, v4 in ipairs(v3.table2Only) do
					game:GetService("ReplicatedStorage").Remotes.Ally.ToggleAlly:InvokeServer(v4)
				end

				local imageLogo = _G.imageLogo

				lib.Notify("Porry's Script", "Allied same as " .. tostring(playerName), imageLogo, {
					Duration = 5,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})
			end)

			game.Players.PlayerAdded:Connect(function(player2)
				list = {}
				listwithself = {}

				for _, player3 in pairs(game.Players:GetPlayers()) do
					if player3 ~= game.Players.LocalPlayer then
						table.insert(list, player3.Name)
					end

					table.insert(listwithself, player3.Name)
				end

				CopyAlly:Clear()
				PlayerFarm:Clear()

				for _, v2 in next, list, nil do
					CopyAlly:Add(v2)
					PlayerFarm:Add(v2)
				end

				TrackerList:Clear()

				for _, v2 in next, listwithself, nil do
					TrackerList:Add(v2)
				end

				if _G.CurrentSettings.AutoAlly then
					game:GetService("ReplicatedStorage").Remotes.Ally.ToggleAlly:InvokeServer(player2.Name)
				end
			end)

			game.Players.PlayerRemoving:Connect(function(player2)
				list = {}
				listwithself = {}

				for _, player3 in pairs(game.Players:GetPlayers()) do
					if player3 ~= game.Players.LocalPlayer then
						table.insert(list, player3.Name)
					end

					table.insert(listwithself, player3.Name)
				end

				CopyAlly:Clear()
				PlayerFarm:Clear()

				for _, v2 in next, list, nil do
					CopyAlly:Add(v2)
					PlayerFarm:Add(v2)
				end

				TrackerList:Clear()

				for _, v2 in next, listwithself, nil do
					TrackerList:Add(v2)
				end

				if _G.CurrentSettings.AutoAlly then
					game:GetService("ReplicatedStorage").Remotes.Ally.ToggleAlly:InvokeServer(player2.Name)
				end
			end)

			creditsSection:LabelColor("Made by <font color=\"rgb(" .. tostring(ThemeColorString) .. ")\">Porry</font>", { 255, 255, 255 })
			creditsSection:LabelColor("github.com/<font color=\"rgb(" .. tostring(ThemeColorString) .. ")\">PorryDepTrai</font>", { 255, 255, 255 })
			creditsSection:LabelColor("facebook.com/<font color=\"rgb(" .. tostring(ThemeColorString) .. ")\">PorryLaTui</font>", { 24, 119, 242 })
			creditsSection:LabelColor("youtube.com/<font color=\"rgb(" .. tostring(ThemeColorString) .. ")\">@Porry999</font>", { 255, 0, 0 })
			creditsSection:LabelColor("Discord: <font color=\"rgb(" .. tostring(ThemeColorString) .. ")\">@_porry_</font>", { 88, 101, 242 })
			noteSection:LabelColor("Hello, <font color=\"rgb(" .. tostring(ThemeColorString) .. ")\">" .. tostring(game.Players.LocalPlayer.Name) .. "</font>.", { 255, 255, 255 })
			noteSection:Label("Thanks for using my script")
			noteSection:Label("Here is a little information you may need!")
			noteSection:Label("default Dash Speed/Distance of Ro Ghoul")
			noteSection:LabelColor("For <font color=\"rgb(4, 175, 236)\">CCG</font> ( Human form ):", { 255, 128, 0 })
			noteSection:LabelColor("Dash Speed: <font color=\"rgb(4, 175, 236)\">4250</font>", { 255, 255, 255 })
			noteSection:LabelColor("Dash Distance: <font color=\"rgb(4, 175, 236)\">50</font>", { 255, 255, 255 })
			noteSection:LabelColor("For <font color=\"rgb(200, 0, 0)\">Ghoul</font> ( TakiK2 ):", { 255, 128, 0 })
			noteSection:LabelColor("Dash Speed: <font color=\"rgb(200, 0, 0)\">4250</font>", { 255, 255, 255 })
			noteSection:LabelColor("Dash Distance: <font color=\"rgb(200, 0, 0)\">60</font>", { 255, 255, 255 })

			serverHopperSection:Toggle("Auto Execute on Hop", not isfile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".ToggleAutoExecuteScript.porry"), function(arg)
				if not arg then
					writefile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".ToggleAutoExecuteScript.porry", "Delete this file to enable auto execute.")
				elseif isfile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".ToggleAutoExecuteScript.porry") then
					delfile("Porry_RoGhoul/" .. game:WaitForChild("Players").LocalPlayer.Name .. ".ToggleAutoExecuteScript.porry")
				end
			end)

			serverHopperSection:Button("Hop Server", function()
				lib.Notify("Porry's Script", "Hopping server!", _G.imageLogo, {
					Duration = 4,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})

				HopServer()
			end)

			serverHopperSection:Button("Rejoin Server", function()
				lib.Notify("Porry's Script", "Rejoining server!", _G.imageLogo, {
					Duration = 4,
					Main = { Rounding = true },
					TitleSettings = { TextScaled = false, TextSize = 18 },
					DescriptionSettings = { TextScaled = false, TextSize = 18 },
				})

				game:GetService("TeleportService"):SetTeleportSetting("PorryRejoin", true)
				game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, game.Players.LocalPlayer)
			end)

			visualSection:Slider("FOV", 1, 120, 70, function(fieldOfView)
				_G.FieldOfView = fieldOfView
			end)

			visualSection:Toggle("FOV Changer", false, function(arg)
				if not arg then
					if _G.AntiFieldChange and _G.OldFieldOfView then
						_G.AntiFieldChange:Disconnect()
						_G.AntiFieldChange = nil
						game.Workspace.CurrentCamera.FieldOfView = _G.OldFieldOfView
					end
				else
					_G.OldFieldOfView = game.Workspace.CurrentCamera.FieldOfView ~= 0 and game.Workspace.CurrentCamera.FieldOfView or 70

					_G.AntiFieldChange = game:GetService("RunService").Heartbeat:Connect(function()
						game.Workspace.CurrentCamera.FieldOfView = _G.FieldOfView
					end)
				end
			end)

			visualSection:Slider("MIN Zoom Distance", 0, 100, 6, function(minZoomDistance)
				_G.MinZoomDistance = minZoomDistance
			end)

			visualSection:Toggle("MIN Zoom Distance Changer", false, function(arg)
				if not arg then
					if _G.AntiMinChange and _G.OldMinZoom then
						_G.AntiMinChange:Disconnect()
						_G.AntiMinChange = nil
						game.Players.LocalPlayer.CameraMinZoomDistance = _G.OldMinZoom
					end
				else
					_G.OldMinZoom = game.Players.LocalPlayer.CameraMinZoomDistance

					_G.AntiMinChange = game:GetService("RunService").Heartbeat:Connect(function()
						game.Players.LocalPlayer.CameraMinZoomDistance = _G.MinZoomDistance
					end)
				end
			end)

			visualSection:Slider("MAX Zoom Distance", 40, 999, 40, function(maxZoomDistance)
				_G.MaxZoomDistance = maxZoomDistance
			end)

			visualSection:Toggle("MAX Zoom Distance Changer", false, function(arg)
				if not arg then
					if _G.AntiMaxChange and _G.OldMaxZoom then
						_G.AntiMaxChange:Disconnect()
						_G.AntiMaxChange = nil
						game.Players.LocalPlayer.CameraMaxZoomDistance = _G.OldMaxZoom
					end
				else
					_G.OldMaxZoom = game.Players.LocalPlayer.CameraMaxZoomDistance

					_G.AntiMaxChange = game:GetService("RunService").Heartbeat:Connect(function()
						game.Players.LocalPlayer.CameraMaxZoomDistance = _G.MaxZoomDistance
					end)
				end
			end)

			currentspeed = _G.DashSpeed or 4250
			currentdistance = _G.DashDistance or 50

			if not _G.DashSpeed then
				_G.DashSpeed = 4250
			end

			if not _G.DashDistance then
				_G.DashDistance = 50
			end

			_G.StatusSpeed = configSection:LabelColor("Speed: <font color=\"rgb(255,255,255)\">" .. tostring(currentspeed) .. "</font>", { 255, 128, 0 })
			_G.StatusDistance = configSection:LabelColor("Distance: <font color=\"rgb(255,255, 255)\">" .. tostring(currentdistance) .. "</font>", { 255, 128, 0 })
			_G.StatusBoostSpeed = statusSection:LabelColor("Boost Speed: <font color=\"rgb(" .. tostring(_G.BoostSpeed and "0, 184, 46" or "199, 3, 0") .. ")\">" .. tostring(_G.BoostSpeed and "Enabled" or "Disabled") .. "</font>", { 255, 128, 0 })
			_G.StatusBoostDistance = statusSection:LabelColor("Boost Distance: <font color=\"rgb(" .. tostring(_G.BoostDistance and "0, 184, 46" or "199, 3, 0") .. ")\">" .. tostring(_G.BoostDistance and "Enabled" or "Disabled") .. "</font>", { 255, 128, 0 })
			_G.StatusAntiDelay = statusSection:LabelColor("Anti Delay: <font color=\"rgb(" .. tostring(_G.NoDelay and "0, 184, 46" or "199, 3, 0") .. ")\">" .. tostring(_G.NoDelay and "Enabled" or "Disabled") .. "</font>", { 255, 128, 0 })

			configSection:ButtonTog("Anti Delay", _G.NoDelay or false, function(noDelay)
				_G.NoDelay = noDelay
				_G.StatusAntiDelay:Change("Anti Delay: <font color=\"rgb(" .. tostring(_G.NoDelay and "0, 184, 46" or "199, 3, 0") .. ")\">" .. tostring(_G.NoDelay and "Enabled" or "Disabled") .. "</font>", { 255, 128, 0 })

				if _G.ADConnect then
					_G.ADConnect:Disconnect()
					_G.ADConnect = nil
				end

				if noDelay then
					_G.ADConnect = game.Players.LocalPlayer.PlayerFolder.CanAct.Changed:Connect(function()
						game.Players.LocalPlayer.PlayerFolder.CanAct.Value = true
					end)
				end
			end)

			if not game:GetService("UserInputService").TouchEnabled and _G.Beta then
				local virtualInputManager = Instance.new("VirtualInputManager")

				oldpresskeyboard = function(keyCode)
					virtualInputManager:SendKeyEvent(true, keyCode, false, game)
					task.wait()
					virtualInputManager:SendKeyEvent(false, keyCode, false, game)
				end

				newpresskeyboard = function(arg)
					keypress(MKeys[arg])
					keyrelease(MKeys[arg])
				end

				presskeyboard = function(arg)
					if _G.MacroMode == "Macro Gamer" then
						return newpresskeyboard(arg)
					end
					return oldpresskeyboard(arg)
				end

				MKeys = {
					[Enum.KeyCode.W] = 87,
					[Enum.KeyCode.A] = 65,
					[Enum.KeyCode.S] = 83,
					[Enum.KeyCode.D] = 68,
				}

				game:GetService("UserInputService").InputBegan:Connect(function(input)
					if _G.MacroMode == "OFF" then
						return
					end

					if input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.S or input.KeyCode == Enum.KeyCode.D then
						if beingPressed == true then
							return
						end
						beingPressed = true
						presskeyboard(input.KeyCode)
						presskeyboard(input.KeyCode)
						beingPressed = false
					end
				end)

				configSection:Dropdown("Macro Mode", { "OFF", "Press", "Macro Gamer" }, "OFF", function(macroMode)
					_G.MacroMode = macroMode
				end)
			end

			configSection:Textbox("Change Dash Speed", "Type Here", function(dashSpeed)
				_G.DashSpeed = dashSpeed
				_G.StatusSpeed:Change("Speed: <font color=\"rgb(255,255,255)\">" .. tostring(_G.DashSpeed) .. "</font>", { 255, 128, 0 })
			end)

			configSection:Textbox("Change Dash Distance", "Type Here", function(dashDistance)
				_G.DashDistance = dashDistance
				_G.StatusDistance:Change("Distance: <font color=\"rgb(255,255, 255)\">" .. tostring(_G.DashDistance) .. "</font>", { 255, 128, 0 })
			end)

			configSection:Toggle("Boost Speed", true, function(boostSpeed)
				_G.BoostSpeed = boostSpeed
				_G.StatusBoostSpeed:Change("Boost Speed: <font color=\"rgb(" .. tostring(_G.BoostSpeed and "0, 184, 46" or "199, 3, 0") .. ")\">" .. tostring(_G.BoostSpeed and "Enabled" or "Disabled") .. "</font>", { 255, 128, 0 })
			end)

			configSection:Toggle("Boost Distance", false, function(boostDistance)
				_G.BoostDistance = boostDistance
				_G.StatusBoostDistance:Change("Boost Distance: <font color=\"rgb(" .. tostring(_G.BoostDistance and "0, 184, 46" or "199, 3, 0") .. ")\">" .. tostring(_G.BoostDistance and "Enabled" or "Disabled") .. "</font>", { 255, 128, 0 })
			end)

			local screenGui = Instance.new("ScreenGui")
			local imageLabel = Instance.new("ImageLabel")
			local sound = Instance.new("Sound")
			screenGui.Parent = game.CoreGui
			screenGui.Name = "ImageFadeGui"
			screenGui.DisplayOrder = 1000000
			screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			imageLabel.Parent = screenGui
			imageLabel.Name = "FadingImage"
			imageLabel.Size = UDim2.new(0, 200, 0, 200)
			imageLabel.Position = UDim2.new(0.5555, -281.5, 0, -563)
			imageLabel.Image = _G.imageLogo
			imageLabel.BackgroundTransparency = 1
			imageLabel.ImageTransparency = 1
			imageLabel.ZIndex = 1000000
			sound.Parent = screenGui
			sound.SoundId = "rbxassetid://6366788549"
			sound.Volume = 3
			sound.Looped = false
			sound:Play()
			local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
			local tweenInfo2 = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
			local tween = TweenService:Create(imageLabel, TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), { Position = UDim2.new(0.5555, -250, 0.5, -250) })
			local tween2 = TweenService:Create(imageLabel, tweenInfo, { ImageTransparency = 0 })
			local tween3 = TweenService:Create(imageLabel, tweenInfo, { ImageTransparency = 1 })
			local tween4 = TweenService:Create(imageLabel, tweenInfo2, { Rotation = 360 })

			local function fn27()
				tween2:Play()
				tween:Play()
				tween4:Play()

				tween.Completed:Connect(function()
					wait(1.3)
					tween3:Play()

					tween3.Completed:Connect(function()
						screenGui:Destroy()
					end)
				end)
			end

			fn27()

			spawn(function()
				pcall(function()
					fn9()
				end)
			end)

			spawn(function()
				pcall(function()
					fn8()
				end)
			end)

			local localPlayer2 = Players3.LocalPlayer

			local function fn28()
				local humanoidRootPart = localPlayer2.Character.HumanoidRootPart
				local dash = humanoidRootPart.Dash
				local unit = (dash.Position - humanoidRootPart.Position).Unit

				if _G.BoostSpeed then
					dash.P = _G.DashSpeed
				end

				if _G.BoostDistance then
					dash.Position = humanoidRootPart.Position + unit * _G.DashDistance
				end
			end

			localPlayer2.CharacterAdded:Connect(function(character)
				local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

				spawn(function()
					local humanoid = character:WaitForChild("Humanoid")

					if connection then
						connection:Disconnect()
						connection = nil
					end

					connection = humanoid.AnimationPlayed:Connect(function(arg)
						task.defer(function()
							if _G.NoAnimationToggle and not string.find(arg.Animation.AnimationId, "Porry") then
								arg:Stop()
							end
						end)
					end)

					character.AncestryChanged:Connect(function()
						if not character:IsDescendantOf(game) and connection then
							connection:Disconnect()
							connection = nil
						end
					end)
				end)

				spawn(function()
					pcall(function()
						if _G.CurrentSettings.AutoFarmAntiCrash and character:WaitForChild("ClientControl") then
							character.ClientControl:Destroy()
						end
					end)

					pcall(function()
						game.Players.LocalPlayer.PlayerGui:WaitForChild("FadeToBlack"):WaitForChild("Fade"):TweenPosition(UDim2.new(-0.5, 0, -3, 0), 1, 4, 0.5, true)
					end)
				end)

				spawn(function()
					workspace.CurrentCamera.CameraType = "Custom"
					workspace.CurrentCamera.CameraSubject = game.Players.LocalPlayer.Character:WaitForChild("Humanoid")
				end)

				if _G.Boosted then
					_G.Boosted:Disconnect()
					_G.Boosted = nil
				end

				_G.Boosted = humanoidRootPart.ChildAdded:Connect(function(child)
					if child.Name == "Dash" then
						pcall(fn28)
					end
				end)
			end)

			localPlayer2.CharacterRemoving:Connect(function()
				if _G.Boosted then
					_G.Boosted:Disconnect()
					_G.Boosted = nil
				end
			end)

			if localPlayer2.Character then
				if _G.Boosted then
					_G.Boosted:Disconnect()
					_G.Boosted = nil
				end

				_G.Boosted = localPlayer2.Character:WaitForChild("HumanoidRootPart").ChildAdded:Connect(function(child)
					if child.Name == "Dash" then
						pcall(fn28)
					end
				end)
			end
		end

		return
	end

	if _G.OldDashSpeed ~= _G.DashSpeed then
		pcall(function()
			if _G.StatusSpeed then
				_G.StatusSpeed:Change("Speed: <font color=\"rgb(255,255,255)\">" .. tostring(_G.DashSpeed) .. "</font>", { 255, 128, 0 })
			end

			local imageLogo = _G.imageLogo

			lib.Notify("Change Detected | Porry's Script", "Dash Speed: " .. tostring(_G.DashSpeed), imageLogo, {
				Duration = 5,
				Main = { Rounding = true },
				TitleSettings = { TextScaled = false, TextSize = 18 },
				DescriptionSettings = { TextScaled = false, TextSize = 18 },
			})
		end)
	end

	if _G.OldNoDelay ~= _G.NoDelay then
		pcall(function()
			if _G.StatusAntiDelay then
				_G.StatusAntiDelay:Change("Anti Delay: <font color=\"rgb(" .. tostring(_G.NoDelay and "0, 184, 46" or "199, 3, 0") .. ")\">" .. tostring(_G.NoDelay and "Enabled" or "Disabled") .. "</font>", { 255, 128, 0 })
			end

			local imageLogo = _G.imageLogo

			lib.Notify("Change Detected | Porry's Script", "No Delay: " .. tostring(_G.NoDelay), imageLogo, {
				Duration = 5,
				Main = { Rounding = true },
				TitleSettings = { TextScaled = false, TextSize = 18 },
				DescriptionSettings = { TextScaled = false, TextSize = 18 },
			})
		end)
	end

	if _G.OldDashDistance ~= _G.DashDistance then
		pcall(function()
			if _G.StatusDistance then
				_G.StatusDistance:Change("Distance: <font color=\"rgb(255,255, 255)\">" .. tostring(_G.DashDistance) .. "</font>", { 255, 128, 0 })
			end

			local imageLogo = _G.imageLogo

			lib.Notify("Change Detected | Porry's Script", "Dash Distance: " .. tostring(_G.DashDistance), imageLogo, {
				Duration = 5,
				Main = { Rounding = true },
				TitleSettings = { TextScaled = false, TextSize = 18 },
				DescriptionSettings = { TextScaled = false, TextSize = 18 },
			})
		end)
	end

	_G.Executed = true
	_G.OldDashSpeed = _G.DashSpeed
	_G.OldDashDistance = _G.DashDistance
	_G.OldNoDelay = _G.NoDelay
	return
end
