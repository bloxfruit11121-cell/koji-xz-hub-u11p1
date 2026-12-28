-- King Legacy (Update 11 Part 1) - Wukong HUD | Delta Executor LocalScript
-- Single-file, self-contained. All remotes are called through pcall.
-- NOTE: Where remote argument shapes are not documented in the verified data,
--       the call is flagged with "Integration Required" in the UI/log.

pcall(function()
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local HttpService = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")
	local RunService = game:GetService("RunService")

	local LocalPlayer = Players.LocalPlayer
	if not LocalPlayer then
		return
	end

	-- Wait for PlayerGui with timeout and nil-check
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15)
	if not PlayerGui then
		return
	end

	-- =========================================================
	-- THEME
	-- =========================================================
	local Theme = {
		Window = Color3.fromHex("#0C0B0A"),
		Sidebar = Color3.fromHex("#100F0E"),
		Panel = Color3.fromHex("#191817"),
		Row = Color3.fromHex("#262421"),
		Field = Color3.fromHex("#302D2A"),
		Border = Color3.fromHex("#393632"),
		Accent = Color3.fromHex("#FFAA32"),
		ActiveFill = Color3.fromHex("#503A1C"),
		Primary = Color3.fromHex("#F5F5F5"),
		Secondary = Color3.fromHex("#B8B8B8"),
	}

	local Font = Enum.Font.Gotham
	local FontBold = Enum.Font.GothamBold

	-- =========================================================
	-- STATE
	-- =========================================================
	local State = {
		Sea = 3,
		ActiveTab = "HUD Information",
		Search = "",
		Flags = {},
		TabCounts = {},
		Logs = {},
		WebhookURL = "",
		WebhookEnabled = false,
		ESPEnabled = false,
		ESPObjects = {},
		HudVisible = true,
		GuiHudVisible = true,
		AutoFarmRunning = false,
		AutoBossRunning = false,
		AutoMaterialRunning = false,
		AutoQuestRunning = false,
		AutoUpgradeRunning = false,
		AutoDungeonRunning = false,
		AutoKeyRunning = false,
		AutoServerHopRunning = false,
	}

	local TABS = {
		"HUD Information",
		"Main Farm",
		"Halloween",
		"Material",
		"Boss",
		"Boss Live",
		"Sea",
		"Dungeon",
		"Upgrades & Unlocks",
		"Shop / Fruit",
		"Players & ESP",
		"Server & Travel",
		"Webhook",
		"Settings",
		"GUI HUD",
	}

	-- =========================================================
	-- REMOTE HELPERS (all pcall)
	-- =========================================================
	local function getRemotes()
		local ok, chest = pcall(function()
			return ReplicatedStorage:WaitForChild("Chest", 10)
		end)
		if not ok or not chest then
			return nil, nil
		end
		local ok2, remotes = pcall(function()
			return chest:WaitForChild("Remotes", 10)
		end)
		if not ok2 or not remotes then
			return nil, nil
		end
		local events, functions = {}, {}
		for _, child in ipairs(remotes:GetChildren()) do
			if child:IsA("RemoteEvent") then
				events[child.Name] = child
			elseif child:IsA("RemoteFunction") then
				functions[child.Name] = child
			end
		end
		return events, functions
	end

	local Events, Functions = getRemotes()

	local function fireEvent(name, ...)
		if not Events or not Events[name] then
			return false
		end
		local args = { ... }
		local ok = pcall(function()
			Events[name]:FireServer(table.unpack(args))
		end)
		return ok
	end

	local function invokeFunction(name, ...)
		if not Functions or not Functions[name] then
			return nil
		end
		local args = { ... }
		local ok, result = pcall(function()
			return Functions[name]:InvokeServer(table.unpack(args))
		end)
		if ok then
			return result
		end
		return nil
	end

	-- =========================================================
	-- LOGGING
	-- =========================================================
	local function log(msg)
		local line = string.format("[%s] %s", os.date("%H:%M:%S"), tostring(msg))
		table.insert(State.Logs, 1, line)
		if #State.Logs > 200 then
			table.remove(State.Logs)
		end
	end

	-- =========================================================
	-- UI ROOT
	-- =========================================================
	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "WukongHUD_KingLegacy"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = PlayerGui

	local Window = Instance.new("Frame")
	Window.Name = "Window"
	Window.Size = UDim2.new(0, 1162, 0, 720)
	Window.Position = UDim2.new(0.5, -581, 0.5, -360)
	Window.BackgroundColor3 = Theme.Window
	Window.BorderSizePixel = 0
	Window.Active = true
	Window.Draggable = true
	Window.Parent = ScreenGui

	local WindowCorner = Instance.new("UICorner")
	WindowCorner.CornerRadius = UDim.new(0, 14)
	WindowCorner.Parent = Window

	local WindowStroke = Instance.new("UIStroke")
	WindowStroke.Color = Theme.Accent
	WindowStroke.Thickness = 2
	WindowStroke.Transparency = 0.25
	WindowStroke.Parent = Window

	-- Title Bar
	local TitleBar = Instance.new("Frame")
	TitleBar.Name = "TitleBar"
	TitleBar.Size = UDim2.new(1, 0, 0, 48)
	TitleBar.BackgroundColor3 = Theme.Sidebar
	TitleBar.BorderSizePixel = 0
	TitleBar.Parent = Window

	local TitleCorner = Instance.new("UICorner")
	TitleCorner.CornerRadius = UDim.new(0, 14)
	TitleCorner.Parent = TitleBar

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.new(0, 260, 1, 0)
	TitleLabel.Position = UDim2.new(0, 18, 0, 0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Text = "WUKONG HUD  ·  KING LEGACY"
	TitleLabel.TextColor3 = Theme.Primary
	TitleLabel.Font = FontBold
	TitleLabel.TextSize = 15
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.Parent = TitleBar

	-- Sea selector in title bar
	local SeaFrame = Instance.new("Frame")
	SeaFrame.Size = UDim2.new(0, 190, 0, 30)
	SeaFrame.Position = UDim2.new(0, 290, 0.5, -15)
	SeaFrame.BackgroundColor3 = Theme.Field
	SeaFrame.BorderSizePixel = 0
	SeaFrame.Parent = TitleBar

	local SeaCorner = Instance.new("UICorner")
	SeaCorner.CornerRadius = UDim.new(0, 8)
	SeaCorner.Parent = SeaFrame

	local SeaLabel = Instance.new("TextLabel")
	SeaLabel.Size = UDim2.new(0, 50, 1, 0)
	SeaLabel.Position = UDim2.new(0, 8, 0, 0)
	SeaLabel.BackgroundTransparency = 1
	SeaLabel.Text = "Sea"
	SeaLabel.TextColor3 = Theme.Secondary
	SeaLabel.Font = Font
	SeaLabel.TextSize = 12
	SeaLabel.TextXAlignment = Enum.TextXAlignment.Left
	SeaLabel.Parent = SeaFrame

	local SeaButtons = {}
	local function makeSeaButton(seaNum, offsetX)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, 40, 0, 22)
		btn.Position = UDim2.new(0, offsetX, 0.5, -11)
		btn.BackgroundColor3 = (State.Sea == seaNum) and Theme.ActiveFill or Theme.Row
		btn.BorderSizePixel = 0
		btn.Text = tostring(seaNum)
		btn.TextColor3 = (State.Sea == seaNum) and Theme.Accent or Theme.Primary
		btn.Font = FontBold
		btn.TextSize = 12
		btn.AutoButtonColor = false
		btn.Parent = SeaFrame
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 6)
		c.Parent = btn
		SeaButtons[seaNum] = btn
		btn.MouseButton1Click:Connect(function()
			State.Sea = seaNum
			for n, b in pairs(SeaButtons) do
				b.BackgroundColor3 = (n == seaNum) and Theme.ActiveFill or Theme.Row
				b.TextColor3 = (n == seaNum) and Theme.Accent or Theme.Primary
			end
			log("Sea set to " .. seaNum)
		end)
	end
	makeSeaButton(1, 56)
	makeSeaButton(2, 100)
	makeSeaButton(3, 144)

	-- Close button
	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.new(0, 30, 0, 30)
	CloseBtn.Position = UDim2.new(1, -40, 0.5, -15)
	CloseBtn.BackgroundColor3 = Theme.Row
	CloseBtn.BorderSizePixel = 0
	CloseBtn.Text = "X"
	CloseBtn.TextColor3 = Theme.Primary
	CloseBtn.Font = FontBold
	CloseBtn.TextSize = 13
	CloseBtn.AutoButtonColor = false
	CloseBtn.Parent = TitleBar
	local CloseCorner = Instance.new("UICorner")
	CloseCorner.CornerRadius = UDim.new(0, 8)
	CloseCorner.Parent = CloseBtn
	CloseBtn.MouseButton1Click:Connect(function()
		Window.Visible = false
	end)

	-- Sidebar
	local Sidebar = Instance.new("Frame")
	Sidebar.Name = "Sidebar"
	Sidebar.Size = UDim2.new(0, 240, 1, -48)
	Sidebar.Position = UDim2.new(0, 0, 0, 48)
	Sidebar.BackgroundColor3 = Theme.Sidebar
	Sidebar.BorderSizePixel = 0
	Sidebar.Parent = Window

	local SidebarCorner = Instance.new("UICorner")
	SidebarCorner.CornerRadius = UDim.new(0, 14)
	SidebarCorner.Parent = Sidebar

	-- Search input
	local SearchBox = Instance.new("TextBox")
	SearchBox.Size = UDim2.new(1, -24, 0, 32)
	SearchBox.Position = UDim2.new(0, 12, 0, 12)
	SearchBox.BackgroundColor3 = Theme.Field
	SearchBox.BorderSizePixel = 0
	SearchBox.PlaceholderText = "Search All Tabs..."
	SearchBox.PlaceholderColor3 = Theme.Secondary
	SearchBox.Text = ""
	SearchBox.TextColor3 = Theme.Primary
	SearchBox.Font = Font
	SearchBox.TextSize = 12
	SearchBox.TextXAlignment = Enum.TextXAlignment.Left
	SearchBox.ClearTextOnFocus = false
	SearchBox.Parent = Sidebar
	local SearchCorner = Instance.new("UICorner")
	SearchCorner.CornerRadius = UDim.new(0, 8)
	SearchCorner.Parent = SearchBox

	-- Tab list container
	local TabScroll = Instance.new("ScrollingFrame")
	TabScroll.Size = UDim2.new(1, -16, 1, -64)
	TabScroll.Position = UDim2.new(0, 8, 0, 52)
	TabScroll.BackgroundTransparency = 1
	TabScroll.BorderSizePixel = 0
	TabScroll.ScrollBarThickness = 4
	TabScroll.ScrollBarImageColor3 = Theme.Border
	TabScroll.CanvasSize = UDim2.new(0, 0, 0, #TABS * 40)
	TabScroll.Parent = Sidebar

	local TabLayout = Instance.new("UIListLayout")
	TabLayout.Padding = UDim.new(0, 4)
	TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	TabLayout.Parent = TabScroll

	local TabButtons = {}
	local function refreshTabCounts()
		for _, tabName in ipairs(TABS) do
			local count, on = 0, 0
			for key, val in pairs(State.Flags) do
				if string.sub(key, 1, #tabName + 1) == tabName .. "|" then
					count += 1
					if val == true then
						on += 1
					end
				end
			end
			State.TabCounts[tabName] = { count = count, on = on }
			local btn = TabButtons[tabName]
			if btn then
				local badge = btn:FindFirstChild("Badge")
				if badge then
					badge.Text = string.format("%d functions · %d on", count, on)
				end
			end
		end
	end

	local function selectTab(tabName)
		State.ActiveTab = tabName
		for name, btn in pairs(TabButtons) do
			local active = (name == tabName)
			btn.BackgroundColor3 = active and Theme.ActiveFill or Theme.Row
			local lbl = btn:FindFirstChild("Label")
			if lbl then
				lbl.TextColor3 = active and Theme.Accent or Theme.Primary
			end
		end
		if State.TabContentContainers then
			for name, frame in pairs(State.TabContentContainers) do
				frame.Visible = (name == tabName)
			end
		end
	end

	for i, tabName in ipairs(TABS) do
		local btn = Instance.new("TextButton")
		btn.Name = tabName
		btn.Size = UDim2.new(1, 0, 0, 36)
		btn.BackgroundColor3 = Theme.Row
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.LayoutOrder = i
		btn.Parent = TabScroll
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = btn

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.Size = UDim2.new(1, -16, 0, 18)
		lbl.Position = UDim2.new(0, 12, 0, 3)
		lbl.BackgroundTransparency = 1
		lbl.Text = tabName
		lbl.TextColor3 = Theme.Primary
		lbl.Font = FontBold
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = btn

		local badge = Instance.new("TextLabel")
		badge.Name = "Badge"
		badge.Size = UDim2.new(1, -16, 0, 12)
		badge.Position = UDim2.new(0, 12, 0, 20)
		badge.BackgroundTransparency = 1
		badge.Text = "0 functions · 0 on"
		badge.TextColor3 = Theme.Secondary
		badge.Font = Font
		badge.TextSize = 10
		badge.TextXAlignment = Enum.TextXAlignment.Left
		badge.Parent = btn

		TabButtons[tabName] = btn
		btn.MouseButton1Click:Connect(function()
			selectTab(tabName)
		end)
	end

	-- Content area
	local Content = Instance.new("Frame")
	Content.Name = "Content"
	Content.Size = UDim2.new(1, -252, 1, -60)
	Content.Position = UDim2.new(0, 248, 0, 52)
	Content.BackgroundColor3 = Theme.Panel
	Content.BorderSizePixel = 0
	Content.Parent = Window
	local ContentCorner = Instance.new("UICorner")
	ContentCorner.CornerRadius = UDim.new(0, 12)
	ContentCorner.Parent = Content

	local ContentScroll = Instance.new("ScrollingFrame")
	ContentScroll.Size = UDim2.new(1, -16, 1, -16)
	ContentScroll.Position = UDim2.new(0, 8, 0, 8)
	ContentScroll.BackgroundTransparency = 1
	ContentScroll.BorderSizePixel = 0
	ContentScroll.ScrollBarThickness = 4
	ContentScroll.ScrollBarImageColor3 = Theme.Border
	ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ContentScroll.Parent = Content

	local ContentLayout = Instance.new("UIListLayout")
	ContentLayout.Padding = UDim.new(0, 8)
	ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ContentLayout.Parent = ContentScroll

	State.TabContentContainers = {}
	for _, tabName in ipairs(TABS) do
		local frame = Instance.new("Frame")
		frame.Name = tabName
		frame.Size = UDim2.new(1, 0, 0, 0)
		frame.AutomaticSize = Enum.AutomaticSize.Y
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Visible = (tabName == State.ActiveTab)
		frame.Parent = ContentScroll
		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 8)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = frame
		State.TabContentContainers[tabName] = frame
	end

	local function getTabFrame(tabName)
		return State.TabContentContainers[tabName]
	end

	-- =========================================================
	-- REUSABLE CONTROLS
	-- =========================================================
	local function makeSectionHeader(tabName, title)
		local frame = getTabFrame(tabName)
		if not frame then return end
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 26)
		lbl.BackgroundTransparency = 1
		lbl.Text = title
		lbl.TextColor3 = Theme.Accent
		lbl.Font = FontBold
		lbl.TextSize = 14
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = frame
	end

	local function makeRow(tabName, name, callback)
		local frame = getTabFrame(tabName)
		if not frame then return nil end
		local row = Instance.new("Frame")
		row.Name = name
		row.Size = UDim2.new(1, 0, 0, 40)
		row.BackgroundColor3 = Theme.Row
		row.BorderSizePixel = 0
		row.Parent = frame
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -100, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = name
		lbl.TextColor3 = Theme.Primary
		lbl.Font = Font
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local toggle = Instance.new("TextButton")
		toggle.Size = UDim2.new(0, 60, 0, 24)
		toggle.Position = UDim2.new(1, -72, 0.5, -12)
		toggle.BackgroundColor3 = Theme.Field
		toggle.BorderSizePixel = 0
		toggle.Text = "OFF"
		toggle.TextColor3 = Theme.Secondary
		toggle.Font = FontBold
		toggle.TextSize = 10
		toggle.AutoButtonColor = false
		toggle.Parent = row
		local tc = Instance.new("UICorner")
		tc.CornerRadius = UDim.new(0, 6)
		tc.Parent = toggle

		local key = tabName .. "|" .. name
		State.Flags[key] = false

		local function setState(on)
			State.Flags[key] = on
			toggle.BackgroundColor3 = on and Theme.ActiveFill or Theme.Field
			toggle.TextColor3 = on and Theme.Accent or Theme.Secondary
			toggle.Text = on and "ON" or "OFF"
			refreshTabCounts()
			if callback then
				pcall(callback, on)
			end
		end

		toggle.MouseButton1Click:Connect(function()
			setState(not State.Flags[key])
		end)
		return setState
	end

	local function makeActionButton(tabName, label, callback)
		local frame = getTabFrame(tabName)
		if not frame then return end
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 36)
		btn.BackgroundColor3 = Theme.Field
		btn.BorderSizePixel = 0
		btn.Text = label
		btn.TextColor3 = Theme.Primary
		btn.Font = FontBold
		btn.TextSize = 12
		btn.AutoButtonColor = false
		btn.Parent = frame
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = btn
		btn.MouseButton1Click:Connect(function()
			pcall(callback)
		end)
	end

	local function makeInfoCard(tabName, title, text)
		local frame = getTabFrame(tabName)
		if not frame then return end
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 60)
		card.BackgroundColor3 = Theme.Row
		card.BorderSizePixel = 0
		card.Parent = frame
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = card
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -20, 0, 20)
		t.Position = UDim2.new(0, 12, 0, 6)
		t.BackgroundTransparency = 1
		t.Text = title
		t.TextColor3 = Theme.Accent
		t.Font = FontBold
		t.TextSize = 12
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Parent = card
		local b = Instance.new("TextLabel")
		b.Size = UDim2.new(1, -20, 0, 28)
		b.Position = UDim2.new(0, 12, 0, 26)
		b.BackgroundTransparency = 1
		b.Text = text
		b.TextColor3 = Theme.Secondary
		b.Font = Font
		b.TextSize = 11
		b.TextWrapped = true
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.Parent = card
	end

	-- =========================================================
	-- HUD INFORMATION TAB
	-- =========================================================
	makeSectionHeader("HUD Information", "Session Overview")
	makeInfoCard("HUD Information", "Status", "Wukong HUD loaded. Use the sidebar to switch tabs.")
	makeRow("HUD Information", "Master HUD", function(on)
		State.HudVisible = on
		Window.Visible = on
	end)
	makeActionButton("HUD Information", "Reopen HUD", function()
		Window.Visible = true
	end)
	makeActionButton("HUD Information", "Refresh Remotes", function()
		Events, Functions = getRemotes()
		log("Remotes refreshed: " .. (Events and "OK" or "FAIL"))
	end)

	-- =========================================================
	-- MAIN FARM TAB
	-- =========================================================
	makeSectionHeader("Main Farm", "Auto Farm")
	makeRow("Main Farm", "Auto Level / Auto Farm", function(on)
		State.AutoFarmRunning = on
		if on then
			task.spawn(function()
				while State.AutoFarmRunning do
					local ok, err = pcall(function()
						local monsterFolder = Workspace:FindFirstChild("Monster")
						if not monsterFolder then return end
						local monFolder = monsterFolder:FindFirstChild("Mon")
						if not monFolder then return end
						local char = LocalPlayer.Character
						if not char then return end
						local hrp = char:FindFirstChild("HumanoidRootPart")
						if not hrp then return end
						local nearest, nearestDist = nil, math.huge
						for _, m in ipairs(monFolder:GetChildren()) do
							local hum = m:FindFirstChildOfClass("Humanoid")
							local root = m:FindFirstChild("HumanoidRootPart")
							if hum and root and hum.Health > 0 then
								local d = (root.Position - hrp.Position).Magnitude
								if d < nearestDist then
									nearestDist = d
									nearest = root
								end
							end
						end
						if nearest then
							hrp.CFrame = nearest.CFrame * CFrame.new(0, 0, 3)
							fireEvent("AttackMover")
							fireEvent("Skill_Effect")
						end
					end)
					if not ok then
						log("AutoFarm error: " .. tostring(err))
					end
					task.wait(0.2)
				end
			end)
		end
	end)
	makeRow("Main Farm", "Auto Quest", function(on)
		State.AutoQuestRunning = on
		if on then
			task.spawn(function()
				while State.AutoQuestRunning do
					pcall(function()
						invokeFunction("CheckQuest")
						invokeFunction("Quest")
					end)
					task.wait(1)
				end
			end)
		end
	end)
	makeRow("Main Farm", "Auto Key (Buy/Use)", function(on)
		State.AutoKeyRunning = on
		if on then
			task.spawn(function()
				while State.AutoKeyRunning do
					pcall(function()
						invokeFunction("BuyKey")
						invokeFunction("UseKey")
					end)
					task.wait(2)
				end
			end)
		end
	end)
	makeActionButton("Main Farm", "Stop All Farm", function()
		State.AutoFarmRunning = false
		State.AutoQuestRunning = false
		State.AutoKeyRunning = false
		log("Farm stopped")
	end)

	-- =========================================================
	-- HALLOWEEN TAB
	-- =========================================================
	makeSectionHeader("Halloween", "Halloween Events")
	makeRow("Halloween", "Auto Halloween Boss", function(on)
		if on then
			task.spawn(function()
				while State.Flags["Halloween|Auto Halloween Boss"] do
					pcall(function()
						local monsterFolder = Workspace:FindFirstChild("Monster")
						if not monsterFolder then return end
						local bossFolder = monsterFolder:FindFirstChild("Boss")
						if not bossFolder then return end
						local char = LocalPlayer.Character
						local hrp = char and char:FindFirstChild("HumanoidRootPart")
						if not hrp then return end
						for _, b in ipairs(bossFolder:GetChildren()) do
							if string.find(string.lower(b.Name), "halloween") or string.find(string.lower(b.Name), "pumpkin") then
								local root = b:FindFirstChild("HumanoidRootPart")
								if root then
									hrp.CFrame = root.CFrame * CFrame.new(0, 0, 3)
									fireEvent("AttackMover")
								end
							end
						end
					end)
					task.wait(0.3)
				end
			end)
		end
	end)
	makeInfoCard("Halloween", "Note", "Halloween boss names are matched by keyword. Integration Required if names differ.")

	-- =========================================================
	-- MATERIAL TAB
	-- =========================================================
	makeSectionHeader("Material", "Auto Material")
	makeRow("Material", "Auto Collect Material", function(on)
		State.AutoMaterialRunning = on
		if on then
			task.spawn(function()
				while State.AutoMaterialRunning do
					pcall(function()
						local char = LocalPlayer.Character
						local hrp = char and char:FindFirstChild("HumanoidRootPart")
						if not hrp then return end
						local stats = LocalPlayer:FindFirstChild("PlayerStats")
						local mat = stats and stats:FindFirstChild("Material")
						if not mat then return end
						for _, item in ipairs(mat:GetChildren()) do
							local island = Workspace:FindFirstChild("Island")
							if island then
								local target = island:FindFirstChild(item.Name, true)
								if target and target:IsA("BasePart") then
									hrp.CFrame = target.CFrame * CFrame.new(0, 3, 0)
									fireEvent("UseCollectible")
								end
							end
						end
					end)
					task.wait(0.5)
				end
			end)
		end
	end)
	makeInfoCard("Material", "Sea 3 Materials", "Essence of Fire, Log, Coral, Pearl, Leather, Shark's Canine, Rusted Trident, Samurai's Badage, Candy, Depth Scale, Depth Crystal, Depth King's Blood, Turtle Core, Ancient Shell, Depth King's Armor, Chronicle's Lore, Samurai Bandage, Iron Ingot, Pile of Bones, Withered Straw, Corrupted String, Rotten Handle")

	-- =========================================================
	-- BOSS TAB
	-- =========================================================
	makeSectionHeader("Boss", "Auto Boss")
	makeRow("Boss", "Auto Boss Farm", function(on)
		State.AutoBossRunning = on
		if on then
			task.spawn(function()
				while State.AutoBossRunning do
					pcall(function()
						local monsterFolder = Workspace:FindFirstChild("Monster")
						if not monsterFolder then return end
						local char = LocalPlayer.Character
						local hrp = char and char:FindFirstChild("HumanoidRootPart")
						if not hrp then return end
						local folders = { monsterFolder:FindFirstChild("Boss"), Workspace:FindFirstChild("SeaMonster") }
						for _, folder in ipairs(folders) do
							if folder then
								for _, b in ipairs(folder:GetChildren()) do
									local hum = b:FindFirstChildOfClass("Humanoid")
									local root = b:FindFirstChild("HumanoidRootPart")
									if hum and root and hum.Health > 0 then
										hrp.CFrame = root.CFrame * CFrame.new(0, 0, 4)
										fireEvent("AttackMover")
										fireEvent("Skill_Effect")
									end
								end
							end
						end
					end)
					task.wait(0.3)
				end
			end)
		end
	end)
	makeActionButton("Boss", "Stop Boss", function()
		State.AutoBossRunning = false
	end)

	-- =========================================================
	-- BOSS LIVE TAB
	-- =========================================================
	makeSectionHeader("Boss Live", "Live Boss List")
	local BossLiveLabel = Instance.new("TextLabel")
	BossLiveLabel.Size = UDim2.new(1, 0, 0, 120)
	BossLiveLabel.BackgroundColor3 = Theme.Row
	BossLiveLabel.BorderSizePixel = 0
	BossLiveLabel.Text = "Scanning..."
	BossLiveLabel.TextColor3 = Theme.Secondary
	BossLiveLabel.Font = Font
	BossLiveLabel.TextSize = 11
	BossLiveLabel.TextWrapped = true
	BossLiveLabel.TextXAlignment = Enum.TextXAlignment.Left
	BossLiveLabel.TextYAlignment = Enum.TextYAlignment.Top
	BossLiveLabel.Parent = getTabFrame("Boss Live")
	local BossLiveCorner = Instance.new("UICorner")
	BossLiveCorner.CornerRadius = UDim.new(0, 8)
	BossLiveCorner.Parent = BossLiveLabel

	task.spawn(function()
		while true do
			pcall(function()
				local monsterFolder = Workspace:FindFirstChild("Monster")
				local lines = {}
				if monsterFolder then
					for _, folderName in ipairs({ "Boss", "SeaMonster" }) do
						local folder = monsterFolder:FindFirstChild(folderName) or Workspace:FindFirstChild(folderName)
						if folder then
							for _, b in ipairs(folder:GetChildren()) do
								local hum = b:FindFirstChildOfClass("Humanoid")
								if hum then
									table.insert(lines, string.format("%s  HP: %d/%d", b.Name, math.floor(hum.Health), math.floor(hum.MaxHealth)))
								end
							end
						end
					end
				end
				BossLiveLabel.Text = (#lines > 0) and table.concat(lines, "\n") or "No bosses found."
			end)
			task.wait(2)
		end
	end)

	-- =========================================================
	-- SEA TAB
	-- =========================================================
	makeSectionHeader("Sea", "Sea Detection")
	makeInfoCard("Sea", "Current Sea", "Use the Sea selector in the title bar. Default: Sea 3.")
	makeActionButton("Sea", "Detect Sea", function()
		local stats = LocalPlayer:FindFirstChild("PlayerStats")
		local unlock = stats and stats:FindFirstChild("IslandUnlock")
		local detected

		if unlock then
			local count = 0
			for _, child in ipairs(unlock:GetChildren()) do
				if child:IsA("BoolValue") and child.Value then
					count += 1
				end
			end
			log("IslandUnlock true entries: " .. count)
		end
		local island = Workspace:FindFirstChild("Island")
		if island then
			local names = {}
			for _, child in ipairs(island:GetChildren()) do
				table.insert(names, child.Name)
			end
			log("Islands: " .. table.concat(names, ", "))
		end
		log("Sea detection complete (Integration Required for exact sea mapping)")
	end)
	makeInfoCard("Sea", "Sea 3 Bosses", "Depth King, Serpent, Pteranodon, Lord of Saber, Bushido Ape, Abyssal Tyrant, Chaos Kraken, Deepsea Crusher, Drakenfyr, Galleons")
	makeInfoCard("Sea", "Sea 2 Bosses", "Sea King, Hydra, King Samurai, Dragon, Jack o'Lantern, Ms. Mother, Kraken Tentacle, Ghost Ship, Duke, Magician, Kitsune Samurai, Gazelle Man, Violet Samurai, Bear Man, Bean, Meji, Petra, Kappa, Joey, Sunken Vessel, Biscuit Man, Dough Master, Ice King, Crimson Demon, Sally, Dark Beard, Pondere, Hefty, Lucidus")
	makeInfoCard("Sea", "Sea 1 Bosses", "Smoky, Tashi, Buggy the Clown, The Captain, The Barbaric, Shark Man, Dark Leg, Dory, King Snow, Little Dear, Candle Man, Bomb Man, King of Sand, Ball Man, Rumble Man, Leader, Pasta, Wolf, Giraffe, Leo, Shadow Master, Expert Swordman")

	-- =========================================================
	-- DUNGEON TAB
	-- =========================================================
	makeSectionHeader("Dungeon", "Auto Dungeon")
	makeRow("Dungeon", "Auto Dungeon", function(on)
		State.AutoDungeonRunning = on
		if on then
			task.spawn(function()
				while State.AutoDungeonRunning do
					pcall(function()
						invokeFunction("SelectDungeon", "Easy")
						local assets = ReplicatedStorage:FindFirstChild("DungeonAssets")
						local target = assets and assets:FindFirstChild("TargetGUI")
						if target and target:IsA("BasePart") then
							local char = LocalPlayer.Character
							local hrp = char and char:FindFirstChild("HumanoidRootPart")
							if hrp then
								hrp.CFrame = target.CFrame * CFrame.new(0, 3, 0)
							end
						end
					end)
					task.wait(1)
				end
			end)
		end
	end)
	makeActionButton("Dungeon", "Select Easy Dungeon", function()
		invokeFunction("SelectDungeon", "Easy")
		log("Selected Easy Dungeon")
	end)
	makeActionButton("Dungeon", "Select Normal Dungeon", function()
		invokeFunction("SelectDungeon", "Normal")
		log("Selected Normal Dungeon")
	end)
	makeActionButton("Dungeon", "Select Hard Dungeon", function()
		invokeFunction("SelectDungeon", "Hard")
		log("Selected Hard Dungeon")
	end)
	makeInfoCard("Dungeon", "Note", "SelectDungeon argument shape is Integration Required.")

	-- =========================================================
	-- UPGRADES & UNLOCKS TAB
	-- =========================================================
	makeSectionHeader("Upgrades & Unlocks", "Auto Upgrade")
	makeRow("Upgrades & Unlocks", "Auto Upgrade", function(on)
		State.AutoUpgradeRunning = on
		if on then
			task.spawn(function()
				while State.AutoUpgradeRunning do
					pcall(function()
						invokeFunction("Upgrade")
						invokeFunction("UpgradeAccessory")
						invokeFunction("CraftMaterial")
						invokeFunction("CraftSword")
					end)
					task.wait(2)
				end
			end)
		end
	end)
	makeActionButton("Upgrades & Unlocks", "Upgrade Once", function()
		invokeFunction("Upgrade")
		log("Upgrade invoked")
	end)
	makeActionButton("Upgrades & Unlocks", "Upgrade Accessory", function()
		invokeFunction("UpgradeAccessory")
		log("UpgradeAccessory invoked")
	end)
	makeActionButton("Upgrades & Unlocks", "Craft Material", function()
		invokeFunction("CraftMaterial")
		log("CraftMaterial invoked")
	end)
	makeActionButton("Upgrades & Unlocks", "Craft Sword", function()
		invokeFunction("CraftSword")
		log("CraftSword invoked")
	end)
	makeInfoCard("Upgrades & Unlocks", "Note", "Upgrade/Craft argument shapes are Integration Required.")

	-- =========================================================
	-- SHOP / FRUIT TAB
	-- =========================================================
	makeSectionHeader("Shop / Fruit", "Shop Actions")
	makeActionButton("Shop / Fruit", "Get DF Shop", function()
		local result = invokeFunction("GetDFShop")
		log("GetDFShop: " .. tostring(result))
	end)
	makeActionButton("Shop / Fruit", "Buy Fruit Stock", function()
		invokeFunction("BuyFruitStock")
		log("BuyFruitStock invoked")
	end)
	makeActionButton("Shop / Fruit", "Deal Fruit", function()
		invokeFunction("DealFruit")
		log("DealFruit invoked")
	end)
	makeActionButton("Shop / Fruit", "Redeem Code", function()
		invokeFunction("RedeemCode")
		log("RedeemCode invoked")
	end)
	makeActionButton("Shop / Fruit", "Buy Battlepass", function()
		invokeFunction("BuyBattlepass")
		log("BuyBattlepass invoked")
	end)
	makeActionButton("Shop / Fruit", "Claim Battlepass", function()
		invokeFunction("ClaimBattlepass")
		log("ClaimBattlepass invoked")
	end)
	makeActionButton("Shop / Fruit", "Claim All Battlepass", function()
		invokeFunction("ClaimAllBattlepass")
		log("ClaimAllBattlepass invoked")
	end)
	makeInfoCard("Shop / Fruit", "Note", "Fruit/code argument shapes are Integration Required.")

	-- =========================================================
	-- PLAYERS & ESP TAB
	-- =========================================================
	makeSectionHeader("Players & ESP", "ESP")
	makeRow("Players & ESP", "Player ESP", function(on)
		State.ESPEnabled = on
		if on then
			task.spawn(function()
				while State.ESPEnabled do
					pcall(function()
						local char = LocalPlayer.Character
						local hrp = char and char:FindFirstChild("HumanoidRootPart")
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= LocalPlayer then
								local pchar = plr.Character
								local root = pchar and pchar:FindFirstChild("HumanoidRootPart")
								if root and hrp then
									local dist = (root.Position - hrp.Position).Magnitude
									local billboard = State.ESPObjects[plr]
									if not billboard then
										billboard = Instance.new("BillboardGui")
										billboard.Name = "WukongESP"
										billboard.Size = UDim2.new(0, 120, 0, 30)
										billboard.AlwaysOnTop = true
										billboard.Adornee = root
										billboard.Parent = root
										local label = Instance.new("TextLabel")
										label.Size = UDim2.new(1, 0, 1, 0)
										label.BackgroundTransparency = 1
										label.TextColor3 = Theme.Accent
										label.Font = FontBold
										label.TextSize = 12
										label.Parent = billboard
										State.ESPObjects[plr] = billboard
									end
									local label = billboard:FindFirstChildOfClass("TextLabel")
									if label then
										label.Text = string.format("%s [%d]", plr.Name, math.floor(dist))
									end
									billboard.Adornee = root
								end
							end
						end
					end)
					task.wait(0.3)
				end
			end)
		else
			for plr, billboard in pairs(State.ESPObjects) do
				pcall(function()
					billboard:Destroy()
				end)
			end
			State.ESPObjects = {}
		end
	end)
	makeInfoCard("Players & ESP", "Note", "ESP uses BillboardGui on HumanoidRootPart. No executor APIs.")

	-- =========================================================
	-- SERVER & TRAVEL TAB
	-- =========================================================
	makeSectionHeader("Server & Travel", "Server Hop")
	makeRow("Server & Travel", "Auto Server Hop", function(on)
		State.AutoServerHopRunning = on
		if on then
			task.spawn(function()
				while State.AutoServerHopRunning do
					pcall(function()
						local servers = invokeFunction("GetServers")
						if type(servers) == "table" and #servers > 0 then
							local target = nil
							for _, s in ipairs(servers) do
								if type(s) == "table" and s.Id and s.Id ~= game.JobId then
									target = s.Id
									break
								end
							end
							if target then
								fireEvent("TeleportPrepare")
								task.wait(1)
								TeleportService:TeleportToPlaceInstance(game.PlaceId, target, LocalPlayer)
							end
						end
					end)
					task.wait(5)
				end
			end)
		end
	end)
	makeActionButton("Server & Travel", "Hop Once", function()
		local servers = invokeFunction("GetServers")
		if type(servers) == "table" and #servers > 0 then
			for _, s in ipairs(servers) do
				if type(s) == "table" and s.Id and s.Id ~= game.JobId then
					fireEvent("TeleportPrepare")
					task.wait(1)
					TeleportService:TeleportToPlaceInstance(game.PlaceId, s.Id, LocalPlayer)
					break
				end
			end
		end
	end)
	makeInfoCard("Server & Travel", "Note", "GetServers return shape is Integration Required.")

	-- =========================================================
	-- WEBHOOK TAB
	-- =========================================================
	makeSectionHeader("Webhook", "Discord Webhook")
	local WebhookBox = Instance.new("TextBox")
	WebhookBox.Size = UDim2.new(1, 0, 0, 34)
	WebhookBox.BackgroundColor3 = Theme.Field
	WebhookBox.BorderSizePixel = 0
	WebhookBox.PlaceholderText = "https://discord.com/api/webhooks/..."
	WebhookBox.PlaceholderColor3 = Theme.Secondary
	WebhookBox.Text = State.WebhookURL
	WebhookBox.TextColor3 = Theme.Primary
	WebhookBox.Font = Font
	WebhookBox.TextSize = 11
	WebhookBox.TextXAlignment = Enum.TextXAlignment.Left
	WebhookBox.ClearTextOnFocus = false
	WebhookBox.Parent = getTabFrame("Webhook")
	local WebhookCorner = Instance.new("UICorner")
	WebhookCorner.CornerRadius = UDim.new(0, 8)
	WebhookCorner.Parent = WebhookBox
	WebhookBox.FocusLost:Connect(function()
		State.WebhookURL = WebhookBox.Text
	end)

	makeRow("Webhook", "Enable Webhook", function(on)
		State.WebhookEnabled = on
	end)
	makeActionButton("Webhook", "Send Test Webhook", function()
		if State.WebhookURL == "" then
			log("Webhook URL empty")
			return
		end
		local body = HttpService:JSONEncode({
			content = "Wukong HUD test message from " .. LocalPlayer.Name,
		})
		local ok, err = pcall(function()
			request({
				Url = State.WebhookURL,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = body,
			})
		end)
		log("Webhook test: " .. (ok and "OK" or tostring(err)))
	end)
	makeInfoCard("Webhook", "Note", "Uses standard request() with pcall. URL is not persisted between sessions.")

	-- =========================================================
	-- SETTINGS TAB
	-- =========================================================
	makeSectionHeader("Settings", "General")
	makeRow("Settings", "Show Logs", function(on)
		State.ShowLogs = on
	end)
	makeActionButton("Settings", "Clear Logs", function()
		State.Logs = {}
		log("Logs cleared")
	end)
	makeActionButton("Settings", "Reset All Toggles", function()
		for key, _ in pairs(State.Flags) do
			State.Flags[key] = false
		end
		State.AutoFarmRunning = false
		State.AutoBossRunning = false
		State.AutoMaterialRunning = false
		State.AutoQuestRunning = false
		State.AutoUpgradeRunning = false
		State.AutoDungeonRunning = false
		State.AutoKeyRunning = false
		State.AutoServerHopRunning = false
		State.ESPEnabled = false
		refreshTabCounts()
		log("All toggles reset")
	end)
	makeInfoCard("Settings", "Note", "Settings are session-only. Persistence requires executor file APIs.")

	-- =========================================================
	-- GUI HUD TAB
	-- =========================================================
	makeSectionHeader("GUI HUD", "HUD Visibility")
	makeRow("GUI HUD", "Show Window", function(on)
		State.GuiHudVisible = on
		Window.Visible = on
	end)
	makeActionButton("GUI HUD", "Center Window", function()
		Window.Position = UDim2.new(0.5, -581, 0.5, -360)
	end)
	makeInfoCard("GUI HUD", "Note", "Window is draggable from the title bar.")

	-- =========================================================
	-- SEARCH FILTER
	-- =========================================================
	SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		State.Search = string.lower(SearchBox.Text)
		for _, tabName in ipairs(TABS) do
			local frame = getTabFrame(tabName)
			if frame then
				local query = State.Search
				local tabMatch = query == "" or string.find(string.lower(tabName), query, 1, true) ~= nil
				for _, child in ipairs(frame:GetChildren()) do
					if child:IsA("Frame") or child:IsA("TextButton") or child:IsA("TextLabel") or child:IsA("TextBox") then
						local name = child.Name
						if child:IsA("TextButton") or child:IsA("TextLabel") then
							name = child.Text
						end
						local match = tabMatch or (query ~= "" and string.find(string.lower(tostring(name)), query, 1, true) ~= nil)
						child.Visible = match
					end
				end
			end
		end
	end)

	-- =========================================================
	-- FINALIZE
	-- =========================================================
	refreshTabCounts()
	selectTab(State.ActiveTab)
	log("Wukong HUD initialized. Remotes: " .. (Events and "OK" or "FAIL"))
end)