local v_u_1 = game:GetService("Players").LocalPlayer
local v_u_2 = v_u_1:WaitForChild("PlayerGui")
local v_u_3 = v_u_2:WaitForChild("SettingsScreen"):WaitForChild("SettingsGui")
local v_u_4 = v_u_3:WaitForChild("Well"):WaitForChild("List")
local v_u_5 = v_u_4:WaitForChild("RowTemplate")
local v_u_6 = v_u_3:WaitForChild("Well")
local v_u_7 = v_u_6:WaitForChild("Rail")
local v_u_8 = v_u_7:WaitForChild("TabTemplate")
local v_u_9 = v_u_3:WaitForChild("Title")
local v_u_10 = v_u_3:FindFirstChildOfClass("UIScale")
local v_u_11 = Color3.fromRGB(88, 54, 40)
local function v18(p12, p13) -- name: makeHeader
	-- upvalues: (copy) v_u_4, (copy) v_u_5, (copy) v_u_11
	local v14 = ("%*Header"):format(p12)
	local v15 = nil
	for _, v16 in v_u_4:GetChildren() do
		if v16.Name ~= v14 then
			continue
		end
		if v15 then
			v16:Destroy()
		else
			v15 = v16
		end
	end
	local v17 = v15 or Instance.new("TextLabel")
	v17.Name = v14
	v17.BackgroundTransparency = 1
	v17.FontFace = v_u_5:FindFirstChild("Label").FontFace
	v17.TextColor3 = v_u_11
	v17.TextXAlignment = Enum.TextXAlignment.Left
	v17.TextSize = 18
	v17.Text = p12
	v17.LayoutOrder = p13
	v17.Size = UDim2.new(1, 0, 0, 24)
	v17.Parent = v_u_4
	return v17
end
local v_u_19 = v18("General", 0)
local v_u_20 = v18("Gameplay", 900)
local v_u_21 = v_u_4:FindFirstChild("GameGrid") or Instance.new("Frame")
v_u_21.Name = "GameGrid"
v_u_21.BackgroundTransparency = 1
v_u_21.LayoutOrder = 901
v_u_21.Size = UDim2.new(1, 0, 0, 0)
local v_u_22 = v_u_21:FindFirstChildOfClass("UIGridLayout") or Instance.new("UIGridLayout")
v_u_22.SortOrder = Enum.SortOrder.LayoutOrder
v_u_22.Parent = v_u_21
v_u_21.Parent = v_u_4
local v_u_23 = game:GetService("HttpService")
local v_u_24 = game:GetService("TextService")
local v_u_25 = game:GetService("ReplicatedStorage")
local v_u_26 = game:GetService("UserInputService")
local v_u_27 = v_u_25:WaitForChild("Music")
local v_u_28 = v_u_25:WaitForChild("Remotes"):WaitForChild("SaveSetting")
local v_u_29 = require(v_u_25:WaitForChild("Modules"):WaitForChild("SavedSettings"))
local v30 = require(v_u_25:WaitForChild("Modules"):WaitForChild("RollConfirmConfig"))
local v_u_31 = require(v_u_25:WaitForChild("Modules"):WaitForChild("AdminShowConfig")).Show
local v_u_32 = require(script.Parent:WaitForChild("MusicHandler"))
local v_u_33 = require(script.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_34 = require(script:WaitForChild("RowView"))
local v_u_35 = require(script:WaitForChild("SlowPrompt"))
local v_u_36 = require(script:WaitForChild("SoundEffects"))
local v_u_37 = require(script:WaitForChild("HidePlayers"))
local v_u_38 = require(script:WaitForChild("BoardHide"))
local v_u_39 = require(script.Parent:WaitForChild("ToppingCullHandler"))
local v_u_40 = require(script.Parent:WaitForChild("UpdateLogHandler"))
local v_u_41 = require(script.Parent:WaitForChild("StatsHandler"))
local v_u_42 = require(script.Parent:WaitForChild("VirtualCursorHandler"):WaitForChild("State"))
local v_u_43 = { "MainGui", "WeatherBanner" }
local v_u_44 = {}
local v_u_45 = {}
local v46 = {}
local v_u_47 = {}
local v_u_48 = {}
local v_u_49 = {
	{
		["id"] = "General",
		["label"] = "General",
		["icon"] = "\226\154\153\239\184\143"
	},
	{
		["id"] = "Sound",
		["label"] = "Sound",
		["icon"] = "\240\159\142\181"
	},
	{
		["id"] = "Gameplay",
		["label"] = "Gameplay",
		["icon"] = "\240\159\167\136"
	}
}
local v_u_50 = nil
local v_u_51 = "General"
local v_u_52 = {
	["General"] = true,
	["Sound"] = true
}
local v_u_53 = nil
local function v_u_56() -- name: showNightNote
	-- upvalues: (copy) v_u_45, (copy) v_u_25, (copy) v_u_31, (copy) v_u_44
	local v54 = v_u_45.NightMode
	if v54 then
		local v55 = (v_u_25:GetAttribute(v_u_31.WeatherAttribute) or "") ~= "" and true or v_u_25:GetAttribute(v_u_31.SkyAttribute) == true
		v54:FindFirstChild("Description").Text = v_u_44.NightMode and v55 and "On after this weather ends" or "A cozy starry night sky, just for you"
	end
end
local v_u_57 = {}
local v_u_58 = {}
local function v_u_62(p59) -- name: setUiVisible
	-- upvalues: (copy) v_u_43, (copy) v_u_2
	for _, v60 in v_u_43 do
		local v61 = v_u_2:FindFirstChild(v60)
		if not (v61 and v61:IsA("ScreenGui")) then
			continue
		end
		v61.Enabled = p59
	end
end
for _, v63 in v30.Modes do
	local v64 = v30.Labels[v63]
	table.insert(v46, v64)
end
local v_u_76 = {
	{
		["key"] = "PerformanceMode",
		["label"] = "Graphics",
		["tab"] = "General",
		["description"] = "High looks best, Low runs smoother",
		["icon"] = "\240\159\142\168",
		["default"] = false,
		["choices"] = nil,
		["apply"] = nil,
		["choices"] = { "High", "Low" },
		["apply"] = function(p65) -- name: apply
			-- upvalues: (copy) v_u_39, (copy) v_u_1
			v_u_39.setEnabled(p65)
			v_u_1:SetAttribute("GraphicsLow", p65)
		end
	},
	{
		["key"] = "Music",
		["label"] = "Music",
		["tab"] = "Sound",
		["description"] = "The background songs",
		["icon"] = "\240\159\142\181",
		["default"] = true,
		["apply"] = nil,
		["apply"] = function(p66) -- name: apply
			-- upvalues: (copy) v_u_27, (copy) v_u_32, (copy) v_u_1
			local v67 = p66 and 0.3 or 0
			for _, v68 in v_u_27:GetChildren() do
				if not v68:IsA("Sound") then
					continue
				end
				v68.Volume = v67
			end
			if v_u_32.currentSong then
				v_u_32.currentSong.Volume = v67
			end
			v_u_1:SetAttribute("MusicOn", p66)
		end
	},
	{
		["key"] = "SoundEffects",
		["label"] = "Sound Effects",
		["tab"] = "Sound",
		["description"] = "Clicks, pops and rolls",
		["icon"] = "\240\159\148\138",
		["default"] = true,
		["apply"] = nil,
		["apply"] = function(p69) -- name: apply
			-- upvalues: (copy) v_u_36
			v_u_36.setOn(p69)
		end
	},
	{
		["key"] = "UI",
		["label"] = "Show UI",
		["tab"] = "General",
		["description"] = "Hide the buttons for screenshots",
		["icon"] = "\240\159\145\129\239\184\143",
		["default"] = true,
		["apply"] = nil,
		["apply"] = function(p70) -- name: apply
			-- upvalues: (copy) v_u_62
			v_u_62(p70)
		end
	},
	{
		["key"] = "NightMode",
		["label"] = "Night Mode",
		["tab"] = "General",
		["description"] = "A cozy starry night sky, just for you",
		["icon"] = "\240\159\140\153",
		["default"] = false,
		["apply"] = nil,
		["apply"] = function(p71) -- name: apply
			-- upvalues: (copy) v_u_1, (copy) v_u_45, (copy) v_u_25, (copy) v_u_31, (copy) v_u_44
			v_u_1:SetAttribute("NightMode", p71)
			local v72 = v_u_45.NightMode
			if v72 then
				local v73 = (v_u_25:GetAttribute(v_u_31.WeatherAttribute) or "") ~= "" and true or v_u_25:GetAttribute(v_u_31.SkyAttribute) == true
				v72:FindFirstChild("Description").Text = v_u_44.NightMode and v73 and "On after this weather ends" or "A cozy starry night sky, just for you"
			end
		end
	},
	{
		["key"] = "Vibrations",
		["label"] = "Vibrations",
		["tab"] = "General",
		["description"] = "Buzz on phones and controllers",
		["icon"] = "\240\159\147\179",
		["default"] = true,
		["shown"] = nil,
		["apply"] = nil,
		["shown"] = function() -- name: shown
			-- upvalues: (copy) v_u_26
			return v_u_26.TouchEnabled or #v_u_26:GetConnectedGamepads() > 0
		end,
		["apply"] = function() -- name: apply end
	},
	{
		["key"] = "ConsoleCursor",
		["label"] = "Controller Cursor",
		["tab"] = "General",
		["description"] = "Point and press with your controller, like a mouse",
		["icon"] = "\240\159\142\174",
		["default"] = true,
		["shown"] = nil,
		["apply"] = nil,
		["shown"] = function() -- name: shown
			-- upvalues: (copy) v_u_26
			return v_u_26.GamepadEnabled
		end,
		["apply"] = function(p74) -- name: apply
			-- upvalues: (copy) v_u_42
			v_u_42.setEnabled(p74)
		end
	},
	{
		["key"] = "RollConfirmMode",
		["label"] = "Ask Before Rolling",
		["tab"] = "Gameplay",
		["description"] = nil,
		["descriptions"] = nil,
		["icon"] = "\240\159\167\136",
		["default"] = true,
		["modes"] = nil,
		["defaultMode"] = nil,
		["choices"] = nil,
		["apply"] = nil,
		["description"] = v30.Descriptions[v30.DefaultMode],
		["descriptions"] = v30.Descriptions,
		["modes"] = v30.Modes,
		["defaultMode"] = v30.DefaultMode,
		["choices"] = v46,
		["apply"] = function() -- name: apply end
	},
	{
		["key"] = "WaxHelp",
		["label"] = "Others Can Help My Wax",
		["tab"] = "Gameplay",
		["description"] = "Other players can help finish your wax",
		["icon"] = "\240\159\146\155",
		["default"] = true,
		["apply"] = nil,
		["apply"] = function() -- name: apply end
	},
	{
		["key"] = "HideOthers",
		["label"] = "Hide Other Players",
		["tab"] = "Gameplay",
		["description"] = "Hides other players, but not your friends",
		["icon"] = "\240\159\153\136",
		["default"] = false,
		["apply"] = nil,
		["apply"] = function(p75) -- name: apply
			-- upvalues: (copy) v_u_37
			v_u_37.set(p75)
		end
	},
	{
		["key"] = "TradeRequests",
		["label"] = "Trade Requests",
		["tab"] = "Gameplay",
		["description"] = "Let other players invite you to trade pets",
		["icon"] = "\240\159\164\157",
		["default"] = true,
		["apply"] = nil,
		["apply"] = function() -- name: apply end
	},
	{
		["key"] = "HideFromBoards",
		["label"] = "Hide From Leaderboards",
		["tab"] = "Gameplay",
		["description"] = "Take yourself off Top Stacks and Most Money",
		["icon"] = "\240\159\149\182\239\184\143",
		["default"] = false,
		["choices"] = nil,
		["available"] = nil,
		["read"] = nil,
		["onTap"] = nil,
		["apply"] = nil,
		["choices"] = v_u_38.CHOICES,
		["available"] = v_u_38.available,
		["read"] = v_u_38.isOn,
		["onTap"] = v_u_38.tap,
		["apply"] = function() -- name: apply end
	},
	{
		["key"] = "MyStats",
		["label"] = "My Stats",
		["tab"] = "Gameplay",
		["description"] = "Every boost you have, added up",
		["icon"] = "\240\159\147\138",
		["default"] = false,
		["choices"] = nil,
		["read"] = nil,
		["onTap"] = nil,
		["apply"] = nil,
		["choices"] = { "Open", "Open" },
		["read"] = function() -- name: read
			return false
		end,
		["onTap"] = function() -- name: onTap
			-- upvalues: (copy) v_u_41
			v_u_41.open()
		end,
		["apply"] = function() -- name: apply end
	},
	{
		["key"] = "UpdateLog",
		["label"] = "Update Log",
		["tab"] = "Gameplay",
		["description"] = "See what\'s new in the game",
		["icon"] = "\240\159\147\156",
		["default"] = false,
		["choices"] = nil,
		["read"] = nil,
		["onTap"] = nil,
		["apply"] = nil,
		["choices"] = { "Open", "Open" },
		["read"] = function() -- name: read
			return false
		end,
		["onTap"] = function() -- name: onTap
			-- upvalues: (copy) v_u_40
			v_u_40.open()
		end,
		["apply"] = function() -- name: apply end
	}
}
function v_u_57.get(p77) -- name: get
	-- upvalues: (copy) v_u_44
	return v_u_44[p77] == true
end
function v_u_57.set(p78, p79) -- name: set
	-- upvalues: (copy) v_u_76, (copy) v_u_44, (copy) v_u_45, (copy) v_u_34, (copy) v_u_29, (copy) v_u_28
	for _, v80 in v_u_76 do
		if v80.key ~= p78 then
			continue
		end
		v_u_44[p78] = p79
		if v_u_45[p78] then
			v_u_34.draw(v_u_45[p78], v80.choices, p79)
		end
		v80.apply(p79)
		if not table.find(v_u_29, p78) then
			continue
		end
		v_u_28:FireServer(p78, p79)
	end
end
function v_u_57.getMode(p81) -- name: getMode
	-- upvalues: (copy) v_u_58
	return v_u_58[p81]
end
function v_u_57.setMode(p82, p83) -- name: setMode
	-- upvalues: (copy) v_u_76, (copy) v_u_58, (copy) v_u_45, (copy) v_u_34, (ref) v_u_53, (ref) v_u_50, (copy) v_u_29, (copy) v_u_28
	for _, v84 in v_u_76 do
		if v84.key ~= p82 or not (v84.modes and v84.choices) then
			continue
		end
		local v85 = table.find(v84.modes, p83)
		if not v85 then
			return
		end
		v_u_58[p82] = p83
		if v_u_45[p82] then
			v_u_34.drawCycle(v_u_45[p82], v84.choices, v85)
			v_u_45[p82]:FindFirstChild("Description").Text = (v84.descriptions or {})[p83] or v84.description
			if v_u_53 then
				task.spawn(v_u_50)
			end
		end
		v84.apply(v85 ~= 1)
		if not table.find(v_u_29, p82) then
			continue
		end
		v_u_28:FireServer(p82, p83)
	end
end
local function v_u_91() -- name: readSaved
	-- upvalues: (copy) v_u_1, (copy) v_u_23
	local v86 = v_u_1:GetAttribute("SavedSettings")
	if typeof(v86) ~= "string" then
		return {}
	end
	local v87 = v_u_23.JSONDecode
	local v88 = v_u_23
	local v89, v90 = pcall(v87, v88, v86)
	if v89 and typeof(v90) == "table" then
		return v90
	end
	warn((("SettingsHandler: couldn\'t read saved settings: %*"):format(v90)))
	return {}
end
local v_u_92 = Color3.fromRGB(255, 255, 255)
local v_u_93 = Color3.fromRGB(88, 54, 40)
local v_u_94 = {}
local function v_u_106(p95, p96, p97) -- name: textHeight
	-- upvalues: (copy) v_u_94, (copy) v_u_24
	local v98 = ("%*|%*|%*"):format(p95.Text, p96, (math.floor(p97)))
	if v_u_94[v98] then
		return v_u_94[v98]
	end
	local v99 = Instance.new("GetTextBoundsParams")
	v99.Text = p95.Text
	v99.Font = p95.FontFace
	v99.Size = p96
	v99.Width = math.max(p97, 1)
	local v100 = v_u_24.GetTextBoundsAsync
	local v101 = v_u_24
	local v102, v103 = pcall(v100, v101, v99)
	if not v102 then
		warn((("SettingsHandler: couldn\'t measure \"%*\": %*"):format(p95.Text, v103)))
		return p96 + 4
	end
	local v104 = v_u_94
	local v105 = v103.Y
	v104[v98] = math.ceil(v105)
	return v_u_94[v98]
end
local function v_u_129(p107, p108, p109, p110, p111) -- name: layoutRow
	-- upvalues: (copy) v_u_106
	local v112 = p108 < 380
	local v113 = p109 - 24
	local v114 = math.min(v113, 34)
	local v115 = v114 + 12 + 12
	local v116
	if v112 then
		v116 = Vector2.new(96, 32)
	else
		v116 = Vector2.new(116, 36)
	end
	local v117
	if v112 then
		v117 = Vector2.new(68, 28)
	else
		v117 = Vector2.new(84, 32)
	end
	local v118
	if p107.Choice.Visible then
		v118 = v116.X
	else
		v118 = v117.X
	end
	local v119 = p108 - v115 - v118 - 12 - 10
	local v120 = p110 and 19 or (p111 and 21 or 24)
	local v121 = p110 and 13 or (p111 and 14 or 16)
	local v122 = p109 - 8
	p107.Icon.Visible = true
	p107.Icon.Position = UDim2.new(0, 12, 0.5, 0)
	p107.Icon.Size = UDim2.fromOffset(v114, v114)
	p107.Toggle.Size = UDim2.fromOffset(v117.X, v117.Y)
	p107.Toggle.Position = UDim2.new(1, -12, 0.5, 0)
	p107.Choice.Size = UDim2.fromOffset(v116.X, v116.Y)
	p107.Choice.Position = UDim2.new(1, -12, 0.5, 0)
	local v123 = v_u_106(p107.Label, v120, v119)
	local v124 = math.min(v123, v122)
	local v125 = v_u_106(p107.Description, v121, v119)
	local v126 = v122 < v124 + v125 and 0 or v125
	local v127 = (p109 - v124 - v126) / 2
	local v128 = math.floor(v127)
	p107.Label.TextSize = v120
	p107.Label.TextWrapped = true
	p107.Label.TextYAlignment = Enum.TextYAlignment.Center
	p107.Label.Position = UDim2.fromOffset(v115, v128)
	p107.Label.Size = UDim2.fromOffset(v119, v124)
	p107.Description.Visible = v126 > 0
	p107.Description.TextSize = v121
	p107.Description.TextWrapped = true
	p107.Description.TextYAlignment = Enum.TextYAlignment.Top
	p107.Description.Position = UDim2.fromOffset(v115, v128 + v124)
	p107.Description.Size = UDim2.fromOffset(v119, v126)
end
local function v_u_150() -- name: fit
	-- upvalues: (copy) v_u_3, (copy) v_u_10, (copy) v_u_9, (copy) v_u_6, (copy) v_u_7, (copy) v_u_4, (copy) v_u_45, (copy) v_u_21, (copy) v_u_129, (copy) v_u_22, (copy) v_u_20, (copy) v_u_19
	local v130 = v_u_3.AbsoluteSize
	local v131 = v_u_10.Scale
	local v132 = v130 / math.max(v131, 0.01)
	local v133 = v132.Y < 340
	local v134 = v133 and 40 or 48
	v_u_9.Size = UDim2.new(1, -32, 0, v134)
	v_u_6.Position = UDim2.new(0.5, 0, 0, v134 + 20)
	v_u_6.Size = UDim2.new(1, -32, 1, -(v134 + 32))
	v_u_7.Visible = false
	v_u_4.Position = UDim2.fromOffset(8, 8)
	v_u_4.Size = UDim2.new(1, -16, 1, -16)
	local v135 = v132.X - 32 - 16 - 4 - 16
	local v136 = v135 >= 488 and 2 or 1
	local v137 = (v135 - (v136 - 1) * 8) / v136
	local v138 = math.floor(v137)
	local v139 = 0
	local v140 = v133 and 70 or 88
	local v141 = v133 and 58 or 66
	for _, v142 in v_u_45 do
		if v142.Parent == v_u_21 then
			if v142.Visible then
				v139 = v139 + 1
			end
			v_u_129(v142, v138, v140, v133, true)
		else
			v142.Size = UDim2.new(1, 0, 0, v141)
			v_u_129(v142, v135, v141, v133, false)
		end
	end
	local v143 = v139 / v136
	local v144 = math.ceil(v143)
	v_u_22.CellSize = UDim2.fromOffset(v138, v140)
	v_u_22.CellPadding = UDim2.fromOffset(8, 8)
	local v145 = v_u_21
	local v146 = UDim2.new
	local v147 = v144 * v140
	local v148 = v144 - 1
	v145.Size = v146(1, 0, 0, v147 + math.max(v148, 0) * 8)
	v_u_21.Visible = v139 > 0
	v_u_20.Visible = v139 > 0
	for _, v149 in { v_u_19, v_u_20 } do
		v149.TextSize = v133 and 18 or 21
		v149.Size = UDim2.new(1, 0, 0, 26)
	end
end
local function v_u_159(p151) -- name: showTab
	-- upvalues: (ref) v_u_51, (copy) v_u_76, (copy) v_u_45, (copy) v_u_47, (copy) v_u_92, (copy) v_u_93, (copy) v_u_4
	v_u_51 = p151
	for _, v152 in v_u_76 do
		local v153 = v_u_45[v152.key]
		if not v153 then
			continue
		end
		v153.Visible = not v152.available or v152.available()
	end
	for v154, v155 in v_u_47 do
		local v156 = v154 == p151
		local v157 = v155:FindFirstChild("Label")
		v155.BackgroundTransparency = v156 and 0 or 1
		v155:FindFirstChild("Edge").Transparency = v156 and 0 or 1
		v157:FindFirstChildOfClass("UIStroke").Transparency = v156 and 0 or 1
		local v158
		if v156 then
			v158 = v_u_92
		else
			v158 = v_u_93
		end
		v157.TextColor3 = v158
	end
	v_u_4.CanvasPosition = Vector2.zero
end
local v_u_160 = Color3.fromRGB(255, 190, 60)
function v_u_57.openAt(p161) -- name: openAt
	-- upvalues: (ref) v_u_53, (ref) v_u_150, (copy) v_u_45, (copy) v_u_159, (copy) v_u_48, (copy) v_u_4, (copy) v_u_10, (copy) v_u_5, (copy) v_u_160
	if v_u_53 then
		task.spawn(v_u_150)
		if not v_u_53.isOpen() then
			v_u_53.open()
		end
		local v_u_162 = v_u_45[p161]
		if v_u_162 then
			v_u_159(v_u_48[p161])
			local function v168() -- name: scrollToRow
				-- upvalues: (ref) v_u_4, (copy) v_u_162, (ref) v_u_10
				local v163 = v_u_4
				local v164 = Vector2.new
				local v165 = v_u_162.AbsolutePosition.Y - v_u_4.AbsolutePosition.Y
				local v166 = v_u_10.Scale
				local v167 = v165 / math.max(v166, 0.01) + v_u_4.CanvasPosition.Y - 4
				v163.CanvasPosition = v164(0, (math.max(v167, 0)))
			end
			task.delay(0.1, v168)
			task.delay(0.35, v168)
			local v_u_169 = v_u_162:FindFirstChildOfClass("UIStroke")
			local v_u_170 = v_u_5:FindFirstChildOfClass("UIStroke")
			v_u_169.Color = v_u_160
			v_u_169.Thickness = v_u_170.Thickness * 2.5
			task.delay(1.5, function()
				-- upvalues: (copy) v_u_169, (copy) v_u_170
				v_u_169.Color = v_u_170.Color
				v_u_169.Thickness = v_u_170.Thickness
			end)
		end
	else
		return
	end
end
function v_u_57.toggle() -- name: toggle
	-- upvalues: (ref) v_u_53, (ref) v_u_150
	if v_u_53.isOpen() then
		v_u_53.close()
	else
		task.spawn(v_u_150)
		v_u_53.open()
	end
end
function v_u_57.init(_) -- name: init
	-- upvalues: (ref) v_u_53, (copy) v_u_33, (copy) v_u_3, (copy) v_u_4, (copy) v_u_91, (copy) v_u_36, (copy) v_u_76, (copy) v_u_44, (copy) v_u_5, (copy) v_u_48, (copy) v_u_52, (copy) v_u_21, (copy) v_u_45, (copy) v_u_58, (copy) v_u_34, (copy) v_u_57, (copy) v_u_29, (copy) v_u_49, (copy) v_u_8, (copy) v_u_7, (copy) v_u_47, (copy) v_u_159, (ref) v_u_150, (ref) v_u_51, (copy) v_u_38, (copy) v_u_25, (copy) v_u_31, (copy) v_u_56, (copy) v_u_35
	v_u_53 = v_u_33.newPanel("SettingsGui", v_u_3)
	local v_u_171 = v_u_4:FindFirstChildOfClass("UIPadding")
	v_u_33.fitCanvas(v_u_4)
	local function v173() -- name: updateScrollbar
		-- upvalues: (ref) v_u_4, (copy) v_u_171
		local v172 = v_u_4.AbsoluteCanvasSize.Y > v_u_4.AbsoluteWindowSize.Y + 1
		v_u_4.ScrollBarThickness = v172 and 4 or 0
		v_u_171.PaddingRight = UDim.new(0, v172 and 10 or 2)
	end
	v_u_4:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(v173)
	v_u_4:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(v173)
	local v174 = v_u_91()
	v_u_36.init()
	if v174.SoundEffects == nil then
		local v175 = v174.SfxVolume
		if typeof(v175) == "number" then
			v174.SoundEffects = v174.SfxVolume > 0
		end
	end
	for v176, v_u_177 in v_u_76 do
		if v_u_177.shown and not v_u_177.shown() then
			v_u_44[v_u_177.key] = false
		else
			local v178 = v_u_5:Clone()
			v178.Name = v_u_177.key
			v178.LayoutOrder = v176
			v178:FindFirstChild("Label").Text = v_u_177.label
			v178:FindFirstChild("Icon").Text = v_u_177.icon
			v178:FindFirstChild("Description").Text = v_u_177.description
			v178.Visible = not v_u_177.available or v_u_177.available()
			v_u_48[v_u_177.key] = v_u_177.tab
			local v179
			if v_u_52[v_u_177.tab] then
				v179 = v_u_4
			else
				v179 = v_u_21
			end
			v178.Parent = v179
			v_u_45[v_u_177.key] = v178
			if v_u_177.modes and v_u_177.choices then
				local v_u_180 = v_u_177.modes
				local v181 = v174[v_u_177.key]
				if typeof(v181) ~= "string" or not table.find(v_u_180, v181) then
					v181 = v_u_177.defaultMode or v_u_180[1]
				end
				local v182 = table.find(v_u_180, v181) or 1
				v_u_58[v_u_177.key] = v181
				v178:FindFirstChild("Description").Text = (v_u_177.descriptions or {})[v181] or v_u_177.description
				v_u_34.setup(v178, v_u_177.choices)
				v_u_34.drawCycle(v178, v_u_177.choices, v182, true)
				v_u_177.apply(v182 ~= 1)
				v_u_33.bindTap(v178, function()
					-- upvalues: (ref) v_u_33, (ref) v_u_57, (copy) v_u_177, (copy) v_u_180, (ref) v_u_58
					v_u_33.click()
					v_u_57.setMode(v_u_177.key, v_u_180[(table.find(v_u_180, v_u_58[v_u_177.key]) or 0) % #v_u_180 + 1])
				end)
			else
				local v183
				if v_u_177.read then
					v183 = v_u_177.read()
				else
					local v184 = v174[v_u_177.key]
					if typeof(v184) == "boolean" and table.find(v_u_29, v_u_177.key) then
						v183 = v174[v_u_177.key]
					else
						v183 = v_u_177.default
					end
				end
				v_u_44[v_u_177.key] = v183
				v_u_34.setup(v178, v_u_177.choices)
				v_u_34.draw(v178, v_u_177.choices, v183, true)
				v_u_177.apply(v183)
				v_u_33.bindTap(v178, function()
					-- upvalues: (ref) v_u_33, (copy) v_u_177, (ref) v_u_57, (ref) v_u_44
					v_u_33.click()
					if v_u_177.onTap then
						v_u_177.onTap()
					else
						v_u_57.set(v_u_177.key, not v_u_44[v_u_177.key])
					end
				end)
			end
		end
	end
	for v185, v_u_186 in v_u_49 do
		local v187 = v_u_8:Clone()
		v187.Name = v_u_186.id
		v187.LayoutOrder = v185
		v187:FindFirstChild("Icon").Text = v_u_186.icon
		v187:FindFirstChild("Label").Text = v_u_186.label
		v187.Visible = true
		v187.Parent = v_u_7
		v_u_47[v_u_186.id] = v187
		v187.Activated:Connect(function()
			-- upvalues: (ref) v_u_33, (ref) v_u_159, (copy) v_u_186, (ref) v_u_150
			v_u_33.click()
			v_u_159(v_u_186.id)
			v_u_150()
		end)
	end
	v_u_159(v_u_51)
	task.spawn(v_u_150)
	v_u_38.init(function()
		-- upvalues: (ref) v_u_45, (ref) v_u_38, (ref) v_u_44, (ref) v_u_34, (ref) v_u_150
		local v188 = v_u_45.HideFromBoards
		if v188 then
			local v189 = v188:FindFirstChild("Description")
			local v190 = v_u_38.description()
			local v191 = v_u_38.available()
			v_u_44.HideFromBoards = v_u_38.isOn()
			v_u_34.draw(v188, v_u_38.CHOICES, v_u_44.HideFromBoards)
			if v188.Visible ~= v191 or v189.Text ~= v190 then
				v189.Text = v190
				v188.Visible = v191
				task.spawn(v_u_150)
			end
		end
	end)
	v_u_25:GetAttributeChangedSignal(v_u_31.WeatherAttribute):Connect(v_u_56)
	v_u_25:GetAttributeChangedSignal(v_u_31.SkyAttribute):Connect(v_u_56)
	v_u_3:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_150)
	local v192 = {
		["isOn"] = function() -- name: isOn
			-- upvalues: (ref) v_u_57
			return v_u_57.get("PerformanceMode")
		end,
		["turnOn"] = function() -- name: turnOn
			-- upvalues: (ref) v_u_57
			v_u_57.set("PerformanceMode", true)
		end
	}
	v_u_35.start(v192)
end
return v_u_57