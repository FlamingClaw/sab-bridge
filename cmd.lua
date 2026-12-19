--id:1797661183914
--to:trashgame6o9
--[[
  ConsoleOverlay - shows console output in a window on your screen.

  Catches:
    - print / warn from any script, executor scripts included (hooked directly: Real sends
      executor prints only to its own console, not to Roblox output); executor script errors
      (LogService.MessageOut, plus what was already printed before it loaded)
    - Executor console: rconsoleprint / rconsolewarn / rconsoleerr / rconsoleinfo and
      the other names below, if your executor has them (wrapped, still go to the real console too)

  Window: drag by the title bar. Buttons: Key (pick the show/hide key), Copy (all lines),
  Clear, Pause, - (minimize), X (hide).
  Show/hide: your toggle key (default Right Ctrl), or the small "C" button on the right
  edge of the screen (for phones / no keyboard). Output keeps being collected while hidden.
  Key button: click it, then press the key you want. Esc cancels, Backspace = no key.
  Your key is saved (ConsoleOverlay_key.txt in the executor workspace).
  Tap/click any single line to copy just that line.
  Fully unload: getgenv().ConsoleOverlay.stop()
  Running it again replaces the old window.
  Settings: edit CONFIG below.
]]

local CONFIG = {
	maxLines = 250,        -- older lines are dropped
	showBacklog = true,    -- include what was printed before this loaded
	showTime = true,
	textSize = 13,
	width = 460, height = 240,
	filter = nil,          -- e.g. "SaveWatch" to only show lines containing that text
	toggleKey = "RightControl", -- default show/hide key (Enum.KeyCode name); the Key button overrides it
	showToggleButton = true,    -- small on-screen "C" button that shows/hides the window
	startHidden = false,
}
local KEYFILE = "ConsoleOverlay_key.txt"

local Players = game:GetService("Players")
local LogService = game:GetService("LogService")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local G = getgenv()

if G.ConsoleOverlay and type(G.ConsoleOverlay.stop) == "function" then
	pcall(G.ConsoleOverlay.stop)
end
local CO = { alive = true, conns = {}, hooks = {}, paused = false, count = 0 }
G.ConsoleOverlay = CO

local COLORS = {
	out   = Color3.fromRGB(225, 225, 225),
	info  = Color3.fromRGB(120, 180, 255),
	warn  = Color3.fromRGB(255, 200, 80),
	error = Color3.fromRGB(255, 95, 95),
	exec  = Color3.fromRGB(150, 230, 150),
}

local function track(c) table.insert(CO.conns, c) return c end

---------------------------------------------------------------- UI

local sg = Instance.new("ScreenGui")
sg.Name = "ConsoleOverlay"
sg.ResetOnSpawn = false
sg.DisplayOrder = 999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
CO.gui = sg

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, CONFIG.width, 0, CONFIG.height)
frame.Position = UDim2.new(0, 12, 1, -CONFIG.height - 60)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 0
frame.Parent = sg

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 24)
bar.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
bar.BorderSizePixel = 0
bar.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -338, 1, 0)
title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "Console"
title.Parent = bar

local function barButton(text, xFromRight, w, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, w, 0, 20)
	b.Position = UDim2.new(1, -xFromRight, 0, 2)
	b.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.TextColor3 = Color3.fromRGB(230, 230, 230)
	b.Text = text
	b.Parent = bar
	track(b.Activated:Connect(function() pcall(cb, b) end))
	return b
end

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -8, 1, -30)
list.Position = UDim2.new(0, 4, 0, 28)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 6
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = frame

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 1)
layout.Parent = list

local lines = {}
local minimized = false

-- clipboard: name differs between executors
local function copyText(text)
	local f = (type(setclipboard) == "function" and setclipboard)
		or (type(toclipboard) == "function" and toclipboard)
		or (type(set_clipboard) == "function" and set_clipboard)
		or (type(Clipboard) == "table" and type(Clipboard.set) == "function" and Clipboard.set)
	if not f then return false end
	return (pcall(f, text))
end

local flashId = 0
local function flash(msg)
	flashId = flashId + 1
	local my = flashId
	title.Text = msg
	task.delay(2, function()
		if flashId == my and CO.alive then title.Text = "Console" end
	end)
end

local function atBottom()
	return list.CanvasPosition.Y >= list.AbsoluteCanvasSize.Y - list.AbsoluteWindowSize.Y - 30
end

local function drawLine(text, kind)
	if not CO.alive or CO.paused then return end
	text = tostring(text)
	if CONFIG.filter and not string.find(text, CONFIG.filter, 1, true) then return end
	if #text > 600 then text = string.sub(text, 1, 600) .. " ..." end
	local follow = atBottom()
	CO.count = CO.count + 1
	local l = Instance.new("TextButton")
	l.AutoButtonColor = false
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, -8, 0, 0)
	l.AutomaticSize = Enum.AutomaticSize.Y
	l.Font = Enum.Font.Code
	l.TextSize = CONFIG.textSize
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = COLORS[kind] or COLORS.out
	l.Text = (CONFIG.showTime and (os.date("%H:%M:%S") .. "  ") or "") .. text
	l.LayoutOrder = CO.count
	l.Parent = list
	l.Activated:Connect(function() -- not tracked: Destroy() on the line disconnects it
		flash(copyText(l.Text) and "Copied line" or "No clipboard function")
	end)
	table.insert(lines, l)
	while #lines > CONFIG.maxLines do
		table.remove(lines, 1):Destroy()
	end
	if follow then
		task.defer(function()
			list.CanvasPosition = Vector2.new(0, math.max(0, list.AbsoluteCanvasSize.Y - list.AbsoluteWindowSize.Y))
		end)
	end
end

-- every source only queues; the overlay's own thread draws (a game script that prints
-- may not be allowed to touch the overlay's GUI)
local pending = {}
local function addLine(text, kind)
	if not CO.alive or CO.paused then return end
	if #pending < 1000 then pending[#pending + 1] = { tostring(text), kind } end
end
CO.add = addLine
task.spawn(function()
	while CO.alive do
		if #pending > 0 then
			local batch = pending
			pending = {}
			for _, e in ipairs(batch) do pcall(drawLine, e[1], e[2]) end
		end
		task.wait(0.1)
	end
end)

barButton("Copy", 220, 50, function()
	local t = {}
	for i, l in ipairs(lines) do t[i] = l.Text end
	if #t == 0 then flash("Nothing to copy") return end
	flash(copyText(table.concat(t, "\n")) and ("Copied " .. #t .. " lines") or "No clipboard function")
end)
barButton("Clear", 166, 48, function()
	for _, l in ipairs(lines) do l:Destroy() end
	lines = {}
end)
barButton("Pause", 114, 50, function(b)
	CO.paused = not CO.paused
	b.Text = CO.paused and "Go" or "Pause"
end)
barButton("-", 60, 26, function()
	minimized = not minimized
	list.Visible = not minimized
	frame.Size = minimized and UDim2.new(0, CONFIG.width, 0, 24) or UDim2.new(0, CONFIG.width, 0, CONFIG.height)
end)
---------------------------------------------------------------- show / hide + keybind

local function setShown(v)
	frame.Visible = v
	CO.shown = v
end
function CO.toggle() setShown(not frame.Visible) end

barButton("X", 30, 26, function() setShown(false) end)

local toggleKey = nil
pcall(function() toggleKey = Enum.KeyCode[CONFIG.toggleKey] end)
if type(isfile) == "function" and type(readfile) == "function" then
	pcall(function()
		if isfile(KEYFILE) then
			local name = string.gsub(readfile(KEYFILE), "%s", "")
			if name == "None" then toggleKey = nil else toggleKey = Enum.KeyCode[name] end
		end
	end)
end

local function keyLabel()
	local n = toggleKey and toggleKey.Name or "none"
	n = string.gsub(n, "Control", "Ctrl")
	return "Key: " .. n
end

local waitingKey = false
local keyBtn = barButton(keyLabel(), 326, 102, function(b)
	waitingKey = true
	b.Text = "Press a key..."
end)

track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if waitingKey then
		waitingKey = false
		local kc = input.KeyCode
		if kc == Enum.KeyCode.Escape then
			flash("Key unchanged")
		else
			toggleKey = (kc ~= Enum.KeyCode.Backspace) and kc or nil
			if type(writefile) == "function" then
				pcall(writefile, KEYFILE, toggleKey and toggleKey.Name or "None")
			end
			flash(toggleKey and ("Show/hide key: " .. toggleKey.Name) or "No show/hide key")
		end
		keyBtn.Text = keyLabel()
		return
	end
	if gameProcessed then return end -- typing in chat or a text box
	if toggleKey and input.KeyCode == toggleKey then CO.toggle() end
end))

if CONFIG.showToggleButton then
	local tb = Instance.new("TextButton")
	tb.Name = "Toggle"
	tb.Size = UDim2.new(0, 34, 0, 34)
	tb.Position = UDim2.new(1, -42, 0.5, -17)
	tb.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
	tb.BackgroundTransparency = 0.15
	tb.BorderSizePixel = 0
	tb.Font = Enum.Font.GothamBold
	tb.TextSize = 16
	tb.TextColor3 = Color3.fromRGB(150, 230, 150)
	tb.Text = "C"
	tb.Parent = sg
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = tb
	track(tb.Activated:Connect(function() CO.toggle() end))
end

setShown(not CONFIG.startHidden)

-- drag by the title bar (mouse or touch)
do
	local dragging, startIn, startPos = false, nil, nil
	track(bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, startIn, startPos = true, i.Position, frame.Position
		end
	end))
	track(UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startIn
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

-- parent: hidden executor container > CoreGui > PlayerGui
do
	local placed = false
	if type(gethui) == "function" then
		placed = pcall(function() sg.Parent = gethui() end) and sg.Parent ~= nil
	end
	if not placed then placed = pcall(function() sg.Parent = game:GetService("CoreGui") end) end
	if not placed then sg.Parent = LP:WaitForChild("PlayerGui") end
end

---------------------------------------------------------------- sources

local TYPE = {
	[Enum.MessageType.MessageOutput] = "out",
	[Enum.MessageType.MessageInfo] = "info",
	[Enum.MessageType.MessageWarning] = "warn",
	[Enum.MessageType.MessageError] = "error",
}

if CONFIG.showBacklog then
	pcall(function()
		local hist = LogService:GetLogHistory()
		for i = math.max(1, #hist - CONFIG.maxLines + 1), #hist do
			addLine(hist[i].message, TYPE[hist[i].messageType])
		end
		addLine("---- console overlay started ----", "info")
	end)
end

-- lines a hook already added, so LogService doesn't show them a second time
local recent, recentN = {}, 0
local function fromHook(text, kind)
	recentN = recentN + 1
	if recentN > 500 then recent, recentN = {}, 0 end
	recent[text] = os.clock()
	addLine(text, kind)
end

local function joinArgs(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
	return table.concat(parts, " ")
end

track(LogService.MessageOut:Connect(function(msg, mtype)
	local t = recent[msg]
	if t and os.clock() - t < 1 then return end
	addLine(msg, TYPE[mtype])
end))

-- errors from executor scripts (no Roblox script behind them) don't always reach LogService
pcall(function()
	track(game:GetService("ScriptContext").Error:Connect(function(msg, trace, scr)
		if scr == nil then addLine(tostring(msg), "error") end
	end))
end)

-- executor console functions (names differ between executors; wrap the ones that exist)
local EXEC_FUNCS = {
	rconsoleprint = "exec", rconsoleinfo = "info", rconsolewarn = "warn",
	rconsoleerr = "error", rconsoleerror = "error",
	consoleprint = "exec", consoleinfo = "info", consolewarn = "warn", consoleerror = "error",
}
local hookedFns = {} -- some executors give one function two names; hook it once

-- print / warn: some executors (Real) send these only to their own console, not to Roblox's
-- output, so hook them directly (this also catches the game's own client prints)
if type(hookfunction) == "function" and type(newcclosure) == "function" then
	for _, pair in ipairs({ { "print", "out" }, { "warn", "warn" } }) do
		local f = G[pair[1]]
		if type(f) == "function" and not hookedFns[f] then
			hookedFns[f] = true
			local kind = pair[2]
			local old
			local ok = pcall(function()
				old = hookfunction(f, newcclosure(function(...)
					pcall(fromHook, joinArgs(...), kind)
					return old(...)
				end))
			end)
			if ok then table.insert(CO.hooks, { f = f, old = old }) end
		end
	end
end
for name, kind in pairs(EXEC_FUNCS) do
	local f = G[name]
	if type(f) == "function" and not hookedFns[f] then
		hookedFns[f] = true
		local ok = false
		if type(hookfunction) == "function" and type(newcclosure) == "function" then
			local old
			ok = pcall(function()
				old = hookfunction(f, newcclosure(function(...)
					pcall(fromHook, (string.gsub(joinArgs(...), "@@%u+@@", "")), kind)
					return old(...)
				end))
			end)
			if ok then table.insert(CO.hooks, { f = f, old = old }) end
		end
		if not ok then -- fallback: replace the global (only catches calls made after this)
			local orig = f
			G[name] = function(...)
				local parts = {}
				for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
				pcall(addLine, table.concat(parts, " "), kind)
				return orig(...)
			end
			table.insert(CO.hooks, { name = name, orig = orig })
		end
	end
end

---------------------------------------------------------------- stop

function CO.stop()
	CO.alive = false
	for _, c in ipairs(CO.conns) do pcall(function() c:Disconnect() end) end
	CO.conns = {}
	for _, h in ipairs(CO.hooks) do
		if h.f and h.old and type(restorefunction) == "function" then
			pcall(restorefunction, h.f)
		elseif h.f and h.old then
			pcall(hookfunction, h.f, h.old)
		elseif h.name then
			G[h.name] = h.orig
		end
	end
	CO.hooks = {}
	pcall(function() sg:Destroy() end)
end

-- ===== bridge test 2 =====
local CO = getgenv().ConsoleOverlay
local G = getgenv()
print(B.me, "hooks", #CO.hooks)
local before = CO.count
G.print("COTEST print line")
G.warn("COTEST warn line")
task.spawn(function() error("COTEST error line") end)
pcall(G.rconsoleprint, "COTEST rconsoleprint line\n")
pcall(G.rconsolewarn, "COTEST rconsolewarn line")
pcall(G.rconsoleerr, "COTEST rconsoleerr line")
task.wait(1.5)
local got = {}
for _, c in ipairs(CO.gui:GetDescendants()) do
  if c:IsA("TextButton") and string.find(c.Text, "COTEST", 1, true) then got[#got+1] = string.sub(c.Text, 11) end
end
print(B.me, "new lines", CO.count - before, "| COTEST lines seen", #got)
for _, t in ipairs(got) do print(B.me, "  ", t) end
