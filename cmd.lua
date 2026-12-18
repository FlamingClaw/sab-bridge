--id:1797561319579
--to:trashgame6o9
--[[
  SaveWatch - check whether your progress in a Roblox game actually saved.

  What it does
    Snapshot : records every value of yours the game shows to your client
               (leaderstats, value folders under your player, player attributes,
               tools you hold, folders named after you in ReplicatedStorage).
               Saved to your executor workspace: SaveWatch/<placeId>_<userId>.json
    Compare  : after you leave and rejoin, compares what loaded against the
               snapshot. Match = that save went through. Values back at older
               numbers = the save didn't go through (a rollback).
    Signals  : runs the whole time and logs anything save-related the game
               tells your client: remote events, on-screen text, client output
               containing "save", "saving", "datastore", "rollback", etc.

  On rejoin (even into the same server), if a snapshot exists it compares by itself
  after 15 seconds (gives the game time to load your data).

  Also callable from the executor:
    getgenv().SaveWatch.snapshot()
    getgenv().SaveWatch.compare()
    getgenv().SaveWatch.showLog()
    getgenv().SaveWatch.stop()
    getgenv().SaveWatch.extra = function() return { Coins = someNumber } end
      (optional: add values the game only exposes another way, e.g. a remote reply)

  Limits
    The real save (DataStore) runs on the game's server. Your client never sees
    whether it succeeded, so this checks the result: does the data you had come
    back after rejoining? Data the game never sends to your client can't be checked.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local UserInputService = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local G = getgenv()

-- a new load stops the old one first
if G.SaveWatch and type(G.SaveWatch.stop) == "function" then
	pcall(G.SaveWatch.stop)
end

local SW = { alive = true, conns = {}, log = {}, last = nil, gui = nil, extra = nil }
G.SaveWatch = SW

local FOLDER = "SaveWatch"
local FILE = FOLDER .. "/" .. tostring(game.PlaceId) .. "_" .. tostring(LP.UserId) .. ".json"
local REPORT = FOLDER .. "/report_" .. tostring(game.PlaceId) .. ".txt"
local KEYWORDS = { "save", "saving", "datastore", "data store", "rollback", "roll back",
	"data loaded", "data failed", "failed to load", "loading data", "profile" }
local SKIP_UNDER_PLAYER = { PlayerGui = true, PlayerScripts = true, Backpack = true, StarterGear = true }
local MAX_DEPTH = 6
local MAX_LOG = 200
local AUTO_COMPARE_DELAY = 15

-- one id per game session: the executor clears getgenv on leave, so a rejoin gets a new id
-- (this catches rejoining into the very same server, which a JobId check misses)
if type(G.SaveWatchSession) ~= "string" then
	G.SaveWatchSession = HttpService:GenerateGUID(false)
end
local SESSION = G.SaveWatchSession

-- values that change on their own (timers, timestamps, ages) are left out of the verdict.
-- add your own exact names with getgenv().SaveWatch.ignore = { "SomeName", ... }
local TIME_WORDS = { "second", "timer", "time", "clock", "uptime", "nextfree", "fps" }

local statusLabel = nil
local lastSignalAt = {}

local function track(c)
	table.insert(SW.conns, c)
	return c
end

local function hasFs()
	return type(writefile) == "function" and type(readfile) == "function"
		and type(isfile) == "function"
end

local function ensureFolder()
	if type(isfolder) == "function" and type(makefolder) == "function" then
		if not isfolder(FOLDER) then makefolder(FOLDER) end
	end
end

local function status(msg)
	if statusLabel then statusLabel.Text = msg end
end

local function say(msg)
	print("[SaveWatch] " .. msg)
	status(msg)
end

---------------------------------------------------------------- collecting

local function isTimeName(name)
	if type(name) ~= "string" then return false end
	if string.match(name, "%lAt$") then return true end -- EndsAt, HideAt, ...
	local low = string.lower(name)
	for _, w in ipairs(TIME_WORDS) do
		if string.find(low, w, 1, true) then return true end
	end
	if type(SW.ignore) == "table" then
		for _, n in ipairs(SW.ignore) do
			if n == name then return true end
		end
	end
	return false
end

-- JSON text (e.g. PetsData) is rewritten with sorted keys and without timer/age fields,
-- so pets getting older or keys coming back in another order don't count as a change
local function canon(v, depth)
	depth = depth or 0
	local t = type(v)
	if t == "table" then
		if depth > 8 then return "{...}" end
		local keys = {}
		for k in pairs(v) do keys[#keys + 1] = k end
		table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
		local parts = {}
		for _, k in ipairs(keys) do
			if not isTimeName(k) then
				parts[#parts + 1] = tostring(k) .. ":" .. canon(v[k], depth + 1)
			end
		end
		return "{" .. table.concat(parts, ",") .. "}"
	elseif t == "string" then
		return string.format("%q", v)
	end
	return tostring(v)
end

local function normString(s)
	local first = string.sub(s, 1, 1)
	if first == "{" or first == "[" then
		local ok, t = pcall(function() return HttpService:JSONDecode(s) end)
		if ok and type(t) == "table" then return "json:" .. canon(t) end
	end
	return s
end

local function plain(v)
	local t = typeof(v)
	if t == "number" then
		if v ~= v or v == math.huge or v == -math.huge then return tostring(v) end
		return v
	elseif t == "string" then
		return normString(v)
	elseif t == "boolean" then
		return v
	elseif t == "nil" then
		return "nil"
	elseif t == "Instance" then
		return "Instance:" .. v:GetFullName()
	end
	return t .. ":" .. tostring(v)
end

local function addAttrs(out, inst, path)
	local ok, attrs = pcall(inst.GetAttributes, inst)
	if ok and attrs then
		for k, v in pairs(attrs) do
			out[path .. "@" .. k] = plain(v)
		end
	end
end

local function walk(out, inst, path, depth)
	if depth > MAX_DEPTH then return end
	addAttrs(out, inst, path)
	local seen = {}
	for _, child in ipairs(inst:GetChildren()) do
		local name = child.Name
		if not (inst == LP and SKIP_UNDER_PLAYER[name]) then
			local n = (seen[name] or 0) + 1
			seen[name] = n
			local p = path .. "/" .. name
			if n > 1 then p = p .. "#" .. n end
			if child:IsA("ValueBase") then
				out[p] = plain(child.Value)
			end
			walk(out, child, p, depth + 1)
		end
	end
end

local function findMyFolders()
	local found = {}
	local idStr, nm = tostring(LP.UserId), LP.Name
	local ok, list = pcall(ReplicatedStorage.GetDescendants, ReplicatedStorage)
	if not ok then return found end
	for _, d in ipairs(list) do
		if (d.Name == idStr or d.Name == nm) and not d:IsA("BasePart") and not d:IsA("Model") then
			table.insert(found, d)
			if #found >= 5 then break end
		end
	end
	return found
end

local function collect()
	local out = {}
	walk(out, LP, "Player", 0)

	-- tools (backpack + equipped), counted by name
	local counts = {}
	local function countTools(container)
		if not container then return end
		for _, c in ipairs(container:GetChildren()) do
			if c:IsA("Tool") then counts[c.Name] = (counts[c.Name] or 0) + 1 end
		end
	end
	countTools(LP:FindFirstChildOfClass("Backpack"))
	countTools(LP.Character)
	for name, n in pairs(counts) do
		out["Tools/" .. name] = n
	end

	-- folders named after you in ReplicatedStorage (common data pattern)
	for _, f in ipairs(findMyFolders()) do
		local base = "RS:" .. f:GetFullName()
		if f:IsA("ValueBase") then out[base] = plain(f.Value) end
		walk(out, f, base, 0)
	end

	-- optional custom values
	if type(SW.extra) == "function" then
		local ok, t = pcall(SW.extra)
		if ok and type(t) == "table" then
			for k, v in pairs(t) do
				out["Extra/" .. tostring(k)] = plain(v)
			end
		end
	end
	return out
end

local function countKeys(t)
	local n = 0
	for _ in pairs(t) do n = n + 1 end
	return n
end

local function same(a, b)
	if type(a) == "number" and type(b) == "number" then
		return math.abs(a - b) <= 1e-6 * math.max(1, math.abs(a))
	end
	return a == b
end

local function loadSnapshot()
	if hasFs() and isfile(FILE) then
		local ok, t = pcall(function()
			return HttpService:JSONDecode(readfile(FILE))
		end)
		if ok and type(t) == "table" and type(t.values) == "table" then return t end
	end
	return SW.last
end

---------------------------------------------------------------- snapshot / compare

function SW.snapshot()
	local values = collect()
	local n = countKeys(values)
	local rec = {
		placeId = game.PlaceId,
		jobId = game.JobId,
		session = SESSION,
		time = os.time(),
		count = n,
		values = values,
	}
	SW.last = rec
	local saved = false
	if hasFs() then
		local ok = pcall(function()
			ensureFolder()
			writefile(FILE, HttpService:JSONEncode(rec))
		end)
		saved = ok
	end
	if saved then
		say(("Snapshot: %d values. Now leave, rejoin, and press Compare (it also runs by itself on rejoin)."):format(n))
	else
		say(("Snapshot: %d values, but your executor can't write files, so it won't survive a rejoin."):format(n))
	end
	return rec
end

local function keyName(k)
	return string.match(k, "[@/]([^@/]+)$") or k
end

function SW.compare()
	local rec = loadSnapshot()
	if not rec then
		say("No snapshot yet. Press Snapshot first.")
		return
	end
	local now = collect()
	local down, up, other, missing, added, ignored = {}, {}, {}, {}, {}, 0
	for k, old in pairs(rec.values) do
		local new = now[k]
		if isTimeName(keyName(k)) then
			if new ~= nil and not same(old, new) then ignored = ignored + 1 end
		elseif new == nil then
			table.insert(missing, k)
		elseif not same(old, new) then
			if type(old) == "number" and type(new) == "number" then
				table.insert(new < old and down or up, { k, old, new })
			else
				table.insert(other, { k, old, new })
			end
		end
	end
	for k in pairs(now) do
		if rec.values[k] == nil and not isTimeName(keyName(k)) then table.insert(added, k) end
	end
	local byKey = function(x, y) return x[1] < y[1] end
	table.sort(down, byKey)
	table.sort(up, byKey)
	table.sort(other, byKey)
	table.sort(missing)
	table.sort(added)

	local ago = os.time() - (tonumber(rec.time) or os.time())
	local nowCount = countKeys(now)
	local oldCount = tonumber(rec.count) or countKeys(rec.values)
	local sameSession
	if rec.session ~= nil then
		sameSession = rec.session == SESSION
	else
		sameSession = rec.jobId == game.JobId -- snapshot from an older SaveWatch
	end
	local extras = ("%d went up, %d other values changed, %d timers ignored"):format(#up, #other, ignored)
	local verdict
	if sameSession then
		verdict = "SAME SESSION as the snapshot. Rejoin first; right now this only shows what changed while you played."
	elseif nowCount < oldCount * 0.5 then
		verdict = ("Only %d of %d values found. The game probably hasn't loaded your data yet; Compare again in a bit."):format(nowCount, oldCount)
	elseif #down == 0 and #missing == 0 then
		verdict = ("SAVED: nothing went backwards since the snapshot (%ds ago). %s."):format(ago, extras)
	else
		verdict = ("POSSIBLE ROLLBACK: %d numbers went down, %d values missing since the snapshot (%ds ago). If you didn't spend or lose them yourself, that save didn't go through. %s. Details in the console."):format(#down, #missing, ago, extras)
	end

	local lines = { "SaveWatch compare - " .. os.date("%Y-%m-%d %H:%M:%S"), verdict, "" }
	for _, c in ipairs(down) do
		table.insert(lines, ("  DOWN     %s: %s -> %s"):format(c[1], tostring(c[2]), tostring(c[3])))
	end
	for _, k in ipairs(missing) do
		table.insert(lines, ("  missing  %s (was %s)"):format(k, tostring(rec.values[k])))
	end
	for _, c in ipairs(other) do
		table.insert(lines, ("  changed  %s: %s -> %s"):format(c[1], string.sub(tostring(c[2]), 1, 120), string.sub(tostring(c[3]), 1, 120)))
	end
	for _, c in ipairs(up) do
		table.insert(lines, ("  up       %s: %s -> %s"):format(c[1], tostring(c[2]), tostring(c[3])))
	end
	for _, k in ipairs(added) do
		table.insert(lines, ("  new      %s = %s"):format(k, string.sub(tostring(now[k]), 1, 120)))
	end

	say(verdict)
	for i = 3, math.min(#lines, 63) do print(lines[i]) end
	if #lines > 63 then print(("  ... %d more lines in %s"):format(#lines - 63, REPORT)) end
	if hasFs() then
		pcall(function()
			ensureFolder()
			writefile(REPORT, table.concat(lines, "\n"))
		end)
	end
	return { verdict = verdict, down = down, up = up, other = other, missing = missing, added = added, ignored = ignored }
end

function SW.showLog()
	if #SW.log == 0 then
		say("No save-related signals seen yet in this server.")
		return
	end
	print("[SaveWatch] last save-related signals:")
	for i = math.max(1, #SW.log - 29), #SW.log do print("  " .. SW.log[i]) end
	status(("%d signals logged; last: %s"):format(#SW.log, SW.log[#SW.log]))
end

---------------------------------------------------------------- live signals

local function matchKeyword(s)
	if type(s) ~= "string" then return nil end
	s = string.lower(s)
	for _, kw in ipairs(KEYWORDS) do
		if string.find(s, kw, 1, true) then return kw end
	end
	return nil
end

local function brief(v, depth)
	depth = depth or 0
	if type(v) == "table" then
		if depth >= 2 then return "{...}" end
		local parts, n = {}, 0
		for k, x in pairs(v) do
			n = n + 1
			if n > 12 then table.insert(parts, "...") break end
			table.insert(parts, tostring(k) .. "=" .. brief(x, depth + 1))
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	end
	return string.sub(tostring(v), 1, 200)
end

local function logSignal(kind, where, text)
	local key = kind .. where
	local t = os.clock()
	if lastSignalAt[key] and t - lastSignalAt[key] < 1 then return end
	lastSignalAt[key] = t
	local line = ("[%s] %s %s: %s"):format(os.date("%H:%M:%S"), kind, where, string.sub(text, 1, 200))
	table.insert(SW.log, line)
	if #SW.log > MAX_LOG then table.remove(SW.log, 1) end
	print("[SaveWatch] " .. line)
	status("Signal: " .. string.sub(text, 1, 90))
end

local watchedRemotes = {}
local function watchRemote(r)
	if watchedRemotes[r] then return end
	if not (r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent")) then return end
	watchedRemotes[r] = true
	local nameHit = matchKeyword(r.Name) ~= nil
	track(r.OnClientEvent:Connect(function(...)
		if not SW.alive then return end
		local text = brief({ ... })
		if nameHit or matchKeyword(text) then
			logSignal("Remote", r.Name, text)
		end
	end))
end

local function isOurs(obj)
	return SW.gui ~= nil and obj:IsDescendantOf(SW.gui)
end

local function checkText(obj)
	if not SW.alive or isOurs(obj) then return end
	local ok, t = pcall(function() return obj.Text end)
	if ok and t and t ~= "" and matchKeyword(t) then
		logSignal("Screen", obj.Name, t)
	end
end

local function watchLabel(obj, isNew)
	if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
	if isOurs(obj) then return end
	track(obj:GetPropertyChangedSignal("Text"):Connect(function() checkText(obj) end))
	if isNew then task.defer(checkText, obj) end
end

local function startSignals()
	for _, d in ipairs(ReplicatedStorage:GetDescendants()) do pcall(watchRemote, d) end
	track(ReplicatedStorage.DescendantAdded:Connect(function(d) pcall(watchRemote, d) end))
	for _, d in ipairs(LP:GetDescendants()) do pcall(watchRemote, d) end

	local pg = LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 10)
	if pg then
		for _, d in ipairs(pg:GetDescendants()) do pcall(watchLabel, d, false) end
		track(pg.DescendantAdded:Connect(function(d) pcall(watchLabel, d, true) end))
	end

	track(LogService.MessageOut:Connect(function(msg)
		if not SW.alive or type(msg) ~= "string" then return end
		if string.sub(msg, 1, 11) == "[SaveWatch]" or string.find(msg, "SaveWatch", 1, true) then return end
		if matchKeyword(msg) then logSignal("Output", "client", msg) end
	end))
end

---------------------------------------------------------------- UI

local function guiParent(sg)
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then
			sg.Parent = h
			return
		end
	end
	if pcall(function() sg.Parent = game:GetService("CoreGui") end) then return end
	sg.Parent = LP:WaitForChild("PlayerGui")
end

local function makeButton(parent, text, x, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 80, 0, 26)
	b.Position = UDim2.new(0, x, 0, 28)
	b.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
	b.TextColor3 = Color3.fromRGB(235, 235, 235)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.Text = text
	b.BorderSizePixel = 0
	b.Parent = parent
	track(b.Activated:Connect(function()
		local ok, err = pcall(cb)
		if not ok then say("Error: " .. tostring(err)) end
	end))
	return b
end

local function buildGui()
	local sg = Instance.new("ScreenGui")
	sg.Name = "SaveWatch"
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	SW.gui = sg

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 268, 0, 120)
	frame.Position = UDim2.new(0, 12, 0, 180)
	frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	frame.BorderSizePixel = 0
	frame.Parent = sg

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -28, 0, 24)
	title.Position = UDim2.new(0, 6, 0, 0)
	title.BackgroundTransparency = 1
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "SaveWatch  (drag here)"
	title.Parent = frame

	local close = Instance.new("TextButton")
	close.Size = UDim2.new(0, 24, 0, 24)
	close.Position = UDim2.new(1, -24, 0, 0)
	close.BackgroundTransparency = 1
	close.TextColor3 = Color3.fromRGB(220, 120, 120)
	close.Font = Enum.Font.GothamBold
	close.TextSize = 14
	close.Text = "X"
	close.Parent = frame
	track(close.Activated:Connect(function() SW.stop() end))

	makeButton(frame, "Snapshot", 6, SW.snapshot)
	makeButton(frame, "Compare", 94, SW.compare)
	makeButton(frame, "Signals", 182, SW.showLog)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -12, 0, 58)
	lbl.Position = UDim2.new(0, 6, 0, 58)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = Color3.fromRGB(200, 200, 205)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 12
	lbl.TextWrapped = true
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextYAlignment = Enum.TextYAlignment.Top
	lbl.Text = "Ready."
	lbl.Parent = frame
	statusLabel = lbl

	-- drag by the title (mouse or touch)
	local dragging, dragStart, startPos = false, nil, nil
	track(title.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, input.Position, frame.Position
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	guiParent(sg)
end

---------------------------------------------------------------- stop / start

function SW.stop()
	SW.alive = false
	for _, c in ipairs(SW.conns) do
		pcall(function() c:Disconnect() end)
	end
	SW.conns = {}
	if SW.gui then
		pcall(function() SW.gui:Destroy() end)
		SW.gui = nil
	end
	statusLabel = nil
end

buildGui()
local okSig, errSig = pcall(startSignals)
if not okSig then print("[SaveWatch] signal watch failed: " .. tostring(errSig)) end

local prior = loadSnapshot()
if prior and ((prior.session ~= nil and prior.session ~= SESSION) or (prior.session == nil and prior.jobId ~= game.JobId)) then
	say(("Snapshot from an earlier session found. Comparing in %ds (waiting for your data to load)..."):format(AUTO_COMPARE_DELAY))
	task.delay(AUTO_COMPARE_DELAY, function()
		if SW.alive then pcall(SW.compare) end
	end)
elseif not hasFs() then
	say("Ready. Note: your executor has no file functions, so snapshots won't survive a rejoin.")
else
	say("Ready. Press Snapshot right before you leave.")
end

-- ===== bridge test v2 =====
task.wait(2)
local SWt = getgenv().SaveWatch
local rec = SWt.snapshot()
print(B.me, "SNAPSHOT", rec.count, "| session", string.sub(rec.session, 1, 8))
local r = SWt.compare()
print(B.me, "COMPARE", r.verdict)
print(B.me, "down", #r.down, "up", #r.up, "other", #r.other, "missing", #r.missing, "ignored", r.ignored)
local pd = rec.values["Player@PetsData"]
print(B.me, "PetsData normalized", string.sub(tostring(pd), 1, 160))
