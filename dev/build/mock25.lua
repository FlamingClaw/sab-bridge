-- Minimal Roblox mock (Lua 5.3) + tiny game-server simulation for SAB v11 tests
unpack = unpack or table.unpack
math.clamp = function(x, a, b) return math.max(a, math.min(b, x)) end

CLOCK = 1000.0
local threads = {}
THREAD_ERRORS = {}
task = {}
local function schedule(co, at) threads[#threads + 1] = { co = co, at = at } end
function task.spawn(f, ...)
    local co = coroutine.create(f)
    local args = table.pack(...)
    local ok, v = coroutine.resume(co, table.unpack(args, 1, args.n))
    if not ok then THREAD_ERRORS[#THREAD_ERRORS + 1] = tostring(v) print("THREAD ERROR: " .. tostring(v)) return co end
    if coroutine.status(co) == "suspended" then schedule(co, CLOCK + (tonumber(v) or 0)) end
    return co
end
function task.defer(f, ...) return task.delay(0, f, ...) end
function task.delay(t, f, ...)
    local args = table.pack(...)
    return task.spawn(function() task.wait(t) f(table.unpack(args, 1, args.n)) end)
end
local function advance(dt)
    local target = CLOCK + dt
    while true do
        local bi, bt
        for i, th in ipairs(threads) do
            if th.at <= target and (not bt or th.at < bt.at) then bi, bt = i, th end
        end
        if not bt then CLOCK = target return end
        table.remove(threads, bi)
        if bt.at > CLOCK then CLOCK = bt.at end
        local ok, v = coroutine.resume(bt.co)
        if not ok then THREAD_ERRORS[#THREAD_ERRORS + 1] = tostring(v) print("THREAD ERROR: " .. tostring(v))
        elseif coroutine.status(bt.co) == "suspended" then schedule(bt.co, CLOCK + (tonumber(v) or 0)) end
    end
end
function task.wait(t)
    t = t or 0.03
    if not coroutine.isyieldable() then advance(t) return t end
    coroutine.yield(t)
    return t
end
function sim(sec) advance(sec) end
tick = function() return CLOCK end

---------------------------------------------------------------- vectors / cframes
local V3 = {}
local function v3(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V3) end
V3.__index = function(t, k)
    if k == "Magnitude" then return math.sqrt(t.X ^ 2 + t.Y ^ 2 + t.Z ^ 2) end
    if k == "Unit" then local m = math.sqrt(t.X ^ 2 + t.Y ^ 2 + t.Z ^ 2) return v3(t.X / m, t.Y / m, t.Z / m) end
    return V3[k]
end
V3.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__unm = function(a) return v3(-a.X, -a.Y, -a.Z) end
V3.__div = function(a, b) return v3(a.X / b, a.Y / b, a.Z / b) end
V3.__mul = function(a, b)
    if type(a) == "number" then return v3(a * b.X, a * b.Y, a * b.Z) end
    if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end
    return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V3.__tostring = function(a) return ("(%.1f,%.1f,%.1f)"):format(a.X, a.Y, a.Z) end
Vector3 = { new = function(x, y, z) return v3(x or 0, y or 0, z or 0) end }
Vector3.zero = v3(0, 0, 0)
Vector2 = { new = function(x, y) return { X = x or 0, Y = y or 0 } end }
local function cross(a, b) return v3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end

local CF = {}
local function cf(p, r) return setmetatable({ p = p, r = r or { 1, 0, 0, 0, 1, 0, 0, 0, 1 } }, CF) end
local function rot(r, v) return v3(r[1] * v.X + r[2] * v.Y + r[3] * v.Z, r[4] * v.X + r[5] * v.Y + r[6] * v.Z, r[7] * v.X + r[8] * v.Y + r[9] * v.Z) end
local function mm(a, b)
    local o = {}
    for i = 0, 2 do for j = 0, 2 do
        o[i * 3 + j + 1] = a[i * 3 + 1] * b[j + 1] + a[i * 3 + 2] * b[j + 4] + a[i * 3 + 3] * b[j + 7]
    end end
    return o
end
local function tr(r) return { r[1], r[4], r[7], r[2], r[5], r[8], r[3], r[6], r[9] } end
CF.__index = function(t, k)
    if k == "Position" then return t.p end
    if k == "LookVector" then return v3(-t.r[3], -t.r[6], -t.r[9]) end
    if k == "RightVector" then return v3(t.r[1], t.r[4], t.r[7]) end
    if k == "UpVector" then return v3(t.r[2], t.r[5], t.r[8]) end
    return CF[k]
end
CF.__mul = function(a, b)
    if getmetatable(b) == V3 then return a.p + rot(a.r, b) end
    return cf(a.p + rot(a.r, b.p), mm(a.r, b.r))
end
CF.__add = function(a, b) return cf(a.p + b, a.r) end
CF.__sub = function(a, b) return cf(a.p - b, a.r) end
function CF:ToObjectSpace(c)
    local rt = tr(self.r)
    local inv = cf(-rot(rt, self.p), rt)
    return inv * c
end
function CF:GetComponents()
    local r = self.r
    return self.p.X, self.p.Y, self.p.Z, r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9]
end
CFrame = { new = function(a, b, c, ...)
    if type(a) == "number" and b == nil then return cf(v3(0, 0, 0)) end
    if type(a) == "number" and select("#", ...) >= 8 then
        local rest = { ... }
        return cf(v3(a, b, c), { rest[1], rest[2], rest[3], rest[4], rest[5], rest[6], rest[7], rest[8], rest[9] })
    end
    if type(a) == "number" then return cf(v3(a, b, c)) end
    if b == nil then return cf(a) end
    local look = (b - a)
    if look.Magnitude < 1e-6 then return cf(a) end
    look = look.Unit
    local right = cross(look, v3(0, 1, 0))
    if right.Magnitude < 1e-6 then return cf(a) end
    right = right.Unit
    local up = cross(right, look)
    return cf(a, { right.X, up.X, -look.X, right.Y, up.Y, -look.Y, right.Z, up.Z, -look.Z })
end }
UDim = { new = function(s, o) return { Scale = s or 0, Offset = o or 0 } end }
UDim2 = {
    new = function(xs, xo, ys, yo) return { X = { Scale = xs or 0, Offset = xo or 0 }, Y = { Scale = ys or 0, Offset = yo or 0 } } end,
    fromOffset = function(x, y) return { X = { Scale = 0, Offset = x }, Y = { Scale = 0, Offset = y } } end,
    fromScale = function(x, y) return { X = { Scale = x, Offset = 0 }, Y = { Scale = y, Offset = 0 } } end,
}
Color3 = {
    new = function(r, g, b) return { R = r, G = g, B = b } end,
    fromRGB = function(r, g, b) return { R = r / 255, G = g / 255, B = b / 255 } end,
}
ColorSequence = { new = function(a, b) return { Keypoints = { a, b or a } } end }
ColorSequenceKeypoint = { new = function(t, c) return { Time = t, Value = c } end }
NumberSequence = { new = function(a, b) return { Keypoints = { a, b or a } } end }
Enum = setmetatable({}, { __index = function(t, k)
    local sub = setmetatable({}, { __index = function(_, n) return k .. "." .. n end })
    rawset(t, k, sub) return sub
end })
RaycastParams = { new = function() return {} end }
OverlapParams = { new = function() return {} end }

---------------------------------------------------------------- signals + instances
local Signal = {}
Signal.__index = Signal
local function newSignal() return setmetatable({ fns = {} }, Signal) end
function Signal:Connect(fn)
    local c = { fn = fn, connected = true }
    c.Disconnect = function(self) self.connected = false end
    self.fns[#self.fns + 1] = c
    return c
end
function Signal:Fire(...)
    local args = table.pack(...)
    for _, c in ipairs(self.fns) do
        if c.connected then task.spawn(function() c.fn(table.unpack(args, 1, args.n)) end) end
    end
end
SIGNALS = { MouseButton1Click = 1, Activated = 1, MouseButton1Down = 1, MouseButton1Up = 1, TouchTap = 1, ChildAdded = 1,
    ErrorMessageChanged = 1, TeleportInitFailed = 1, OnTeleport = 1, FocusLost = 1, InputBegan = 1, InputChanged = 1, InputEnded = 1, OnClientEvent = 1, Idled = 1, Changed = 1,
    Heartbeat = 1, DescendantAdded = 1 }
GROUND_Y = 0

local Inst = {}
local ISA = {
    Part = { BasePart = true }, MeshPart = { BasePart = true },
    TextLabel = { GuiObject = true }, TextButton = { GuiObject = true, GuiButton = true }, TextBox = { GuiObject = true },
    ImageButton = { GuiObject = true, GuiButton = true }, ImageLabel = { GuiObject = true },
    Frame = { GuiObject = true }, ScrollingFrame = { GuiObject = true },
    RemoteEvent = {}, Model = {}, Folder = {}, Tool = {},
    BlurEffect = { PostEffect = true }, ScreenGui = { LayerCollector = true }, BillboardGui = { LayerCollector = true },
}
local DEFAULTS = {
    ProximityPrompt = function() return { Enabled = true, HoldDuration = 0, MaxActivationDistance = 10, ObjectText = "", ActionText = "" } end,
    TextLabel = function() return { Text = "", Visible = true } end,
    TextButton = function() return { Text = "", Visible = true } end,
    TextBox = function() return { Text = "", Visible = true } end,
    Frame = function() return { Visible = true } end,
    ScrollingFrame = function() return { Visible = true } end,
    Humanoid = function() return { Health = 100, HipHeight = 2 } end,
    Part = function() return { Size = v3(4, 1, 4), CFrame = cf(v3(0, 0, 0)), Color = Color3.new(0.5, 0.5, 0.5), Transparency = 0 } end,
    MeshPart = function() return { Size = v3(4, 1, 4), CFrame = cf(v3(0, 0, 0)), Color = Color3.new(0.5, 0.5, 0.5), Transparency = 0 } end,
    Attachment = function() return { Position = v3(0, 0, 0) } end,
}
local NILABLE = { PrimaryPart = 1, Character = 1, LocalPlayer = 1 }
local METHODS = {}
local function isa(o, c)
    if o.ClassName == c or c == "Instance" then return true end
    if c == "Seat" and rawget(o, "_seat") then return true end
    local t = ISA[o.ClassName]
    return t ~= nil and t[c] == true
end
NC_TRACK, NC_WRAP = true, {}
local function absOf(o, which)
    local p = rawget(o, "_p")
    local v = p[which == "pos" and "Position" or "Size"]
    if type(v) ~= "table" or not v.X then return nil end
    local vp = (W_CAM and W_CAM._p.ViewportSize) or { X = 900, Y = 400 }
    local x = (v.X.Scale or 0) * (which == "pos" and vp.X or vp.X) + (v.X.Offset or 0)
    local y = (v.Y.Scale or 0) * (which == "pos" and vp.Y or vp.Y) + (v.Y.Offset or 0)
    return Vector3.new(x, y, 0)
end
Inst.__index = function(o, k)
    if k == "AbsolutePosition" and rawget(o, "_p").AbsolutePosition == nil then
        local v = absOf(o, "pos")
        if v then return v end
    elseif k == "AbsoluteSize" and rawget(o, "_p").AbsoluteSize == nil then
        local v = absOf(o, "size")
        if v then return v end
    end
    if METHODS[k] then
        -- Like Roblox: every o:Method() call is a namecall and becomes "the call in progress".
        -- A hook that calls a method before passing the game's call on replaces it.
        if NC_TRACK then
            NC_WRAP[k] = NC_WRAP[k] or function(self, ...)
                if NC and NC.busy then NC.method = k end
                return METHODS[k](self, ...)
            end
            return NC_WRAP[k]
        end
        return METHODS[k]
    end
    if k == "ClassName" then return rawget(o, "_class") end
    if k == "Parent" then return rawget(o, "_parent") end
    local p = rawget(o, "_p")
    local cls = rawget(o, "_class")
    if cls == "Humanoid" and k == "SeatPart" then return p.SeatPart end
    if k == "Occupant" and rawget(o, "_seat") then return p.Occupant end
    if cls == "Humanoid" and k == "FloorMaterial" then
        local hrp = o.Parent and o.Parent:FindFirstChild("HumanoidRootPart")
        return (hrp and hrp.CFrame.p.Y <= GROUND_Y + 3.6) and "Material.Plastic" or "Material.Air"
    end
    if (cls == "Part" or cls == "MeshPart") and k == "Position" then return p.CFrame.p end
    if cls == "Attachment" and k == "WorldPosition" then
        local par = rawget(o, "_parent")
        return par.CFrame.p + p.Position
    end
    if p[k] ~= nil then return p[k] end
    for _, c in ipairs(rawget(o, "_kids")) do if c.Name == k then return c end end
    if SIGNALS[k] then
        local s = rawget(o, "_sig")
        s[k] = s[k] or newSignal()
        return s[k]
    end
    if NILABLE[k] then return nil end
    error(("%s is not a valid member of %s"):format(tostring(k), tostring(cls)), 2)
end
Inst.__newindex = function(o, k, v)
    if k == "Parent" then
        local old = rawget(o, "_parent")
        if old then for i, c in ipairs(old._kids) do if c == o then table.remove(old._kids, i) break end end end
        rawset(o, "_parent", v)
        if v then
            v._kids[#v._kids + 1] = o
            local sg = rawget(v, "_sig")
            if sg and sg.ChildAdded then sg.ChildAdded:Fire(o) end
            local a = v -- DescendantAdded on every ancestor that is listening
            while a do
                local sa = rawget(a, "_sig")
                if sa and sa.DescendantAdded then sa.DescendantAdded:Fire(o) end
                a = rawget(a, "_parent")
            end
        end
        return
    end
    local cls = rawget(o, "_class")
    if (cls == "Part" or cls == "MeshPart") and k == "Position" then o._p.CFrame = cf(v, o._p.CFrame.r) return end
    local old = o._p[k]
    o._p[k] = v
    local sg = rawget(o, "_sig")
    local ps = sg and sg["prop:" .. tostring(k)]
    if ps and old ~= v then ps:Fire() end
end
Instance = { new = function(cls)
    local o = setmetatable({ _class = cls, _p = {}, _kids = {}, _sig = {}, _attrs = {} }, Inst)
    local d = DEFAULTS[cls]
    if d then for k, v in pairs(d()) do o._p[k] = v end end
    o._p.Name = cls
    return o
end }
local function descend(o, out)
    for _, c in ipairs(o._kids) do out[#out + 1] = c descend(c, out) end
    return out
end
function METHODS.IsA(o, c) return isa(o, c) end
function METHODS.GetChildren(o) local t = {} for i, c in ipairs(o._kids) do t[i] = c end return t end
function METHODS.GetDescendants(o) return descend(o, {}) end
function METHODS.FindFirstChild(o, name, rec)
    for _, c in ipairs(o._kids) do if c.Name == name then return c end end
    if rec then for _, c in ipairs(descend(o, {})) do if c.Name == name then return c end end end
end
function METHODS.FindFirstChildOfClass(o, cls) for _, c in ipairs(o._kids) do if c.ClassName == cls then return c end end end
function METHODS.FindFirstChildWhichIsA(o, cls, rec)
    local list = rec and descend(o, {}) or o._kids
    for _, c in ipairs(list) do if isa(c, cls) then return c end end
end
function METHODS.FindFirstAncestorOfClass(o, cls)
    local p = o.Parent
    while p do if p.ClassName == cls then return p end p = p.Parent end
end
function METHODS.IsDescendantOf(o, a) local p = o.Parent while p do if p == a then return true end p = p.Parent end return false end
function METHODS.IsAncestorOf(o, d) return METHODS.IsDescendantOf(d, o) end
function METHODS.GetFullName(o)
    local parts, p = {}, o
    while p and p.ClassName ~= "DataModel" do table.insert(parts, 1, p.Name) p = p.Parent end
    return table.concat(parts, ".")
end
function METHODS.GetAttribute(o, k) return o._attrs[k] end
function METHODS.SetAttribute(o, k, v) o._attrs[k] = v end
function METHODS.Destroy(o) o.Parent = nil rawset(o, "_destroyed", true) end
function METHODS.WaitForChild(o, name) return METHODS.FindFirstChild(o, name) end
function METHODS.GetPivot(o)
    local b = METHODS.FindFirstChildWhichIsA(o, "BasePart", true)
    return b and b.CFrame or cf(v3(0, 0, 0))
end
function METHODS.GetService(o, name) return GAME_SERVICES[name] end
function METHODS.IsFocused() return false end
function METHODS.CaptureFocus(o) rawget(o, "_p")._focused = true end
function METHODS.ReleaseFocus(o) rawget(o, "_p")._focused = false end
function METHODS.CaptureController() end
function METHODS.ClickButton2() end
function METHODS.Raycast(o, origin, dir, params)
    if math.abs(origin.X) > 100 then return nil end -- void beyond |x|>100
    if origin.Y >= GROUND_Y and origin.Y + dir.Y <= GROUND_Y then return { Position = v3(origin.X, GROUND_Y, origin.Z) } end
end
function METHODS.GetPartBoundsInRadius(o, pos, r)
    local out = {}
    for _, d in ipairs(descend(o, {})) do
        if isa(d, "BasePart") and (d.Position - pos).Magnitude <= r then out[#out + 1] = d end
    end
    return out
end
-- ProximityPrompt behaviour
local function promptPos(p)
    local par = p.Parent
    if par.ClassName == "Attachment" then return par.WorldPosition end
    return par.Position
end
local function trigger(p)
    if not p.Enabled then return end
    local char = PLAYER.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if (hrp.Position - promptPos(p)).Magnitude > p.MaxActivationDistance + 0.01 then
        PROMPT_FAR = (PROMPT_FAR or 0) + 1
        return
    end
    if p._server then task.spawn(p._server, p) end
end
function METHODS.InputHoldBegin(p) if HOLD_BROKEN then return end p._holdAt = CLOCK end
function METHODS.InputHoldEnd(p)
    if HOLD_BROKEN then return end
    if p._holdAt and CLOCK - p._holdAt >= p.HoldDuration - 0.001 then trigger(p) end
    p._holdAt = nil
end
fireproximityprompt = function(p) trigger(p) end
TOUCHES = {}
firetouchinterest = function(a, b, c) TOUCHES[#TOUCHES + 1] = { b.Name, c } end

GENV = { SAB_NCHOOK = true } -- (CHURN v35: the __namecall hook is off unless asked; these tests cover it)
getgenv = function() return GENV end
setclipboard = function(s) CLIPBOARD = s end

---------------------------------------------------------------- world
local function mkp(class, name, parent, props)
    local o = Instance.new(class)
    o.Name = name
    if props then for k, v in pairs(props) do o[k] = v end end
    o.Parent = parent
    return o
end
local function part(name, parent, x, y, z, sx, sy, sz, col)
    return mkp("Part", name, parent, { CFrame = CFrame.new(x, y, z), Size = Vector3.new(sx or 4, sy or 1, sz or 4), Color = col or Color3.new(0.6, 0.6, 0.6) })
end


-- attributes: full read + change signals (added for the spy tests)
function METHODS.GetAttributes(o)
    local t = {}
    for k, v in pairs(rawget(o, "_attrs")) do t[k] = v end
    return t
end
function METHODS.GetAttributeChangedSignal(o, k)
    local s = rawget(o, "_sig")
    local key = "attr:" .. k
    s[key] = s[key] or newSignal()
    return s[key]
end
function METHODS.SetAttribute(o, k, v)
    local a = rawget(o, "_attrs")
    local changed = a[k] ~= v
    a[k] = v
    local s = rawget(o, "_sig")["attr:" .. k]
    if changed and s then s:Fire() end
end

_G.mkp = mkp -- exported for the spy tests

---------------------------------------------------------------- world, built to match the real game
local BUTTERS = {
    { "SugarButter", "Common" }, { "SaltedButter", "Common" }, { "ChocolateButter", "Common" }, { "PeanutButter", "Common" },
    { "BlueberryButter", "Rare" }, { "StrawberryButter", "Rare" },
    { "CakeButter", "Epic" }, { "GrapeButter", "Epic" }, { "OrangeButter", "Epic" },
    { "CookieButter", "Legendary" }, { "DubaiButter", "Legendary" },
    { "MatchaButter", "Mythic" }, { "BobaButter", "Mythic" }, { "RoyalButter", "Mythic" },
    { "UbeButter", "Celestial" }, { "StrawberryMatchaButter", "Celestial" },
    { "PistachioButter", "Divine" }, { "PeachButter", "Divine" },
    { "ChurroButter", "Dream" }, { "HoneyToastButter", "Dream" },
    { "CherryButter", "Sugar Rush" }, { "StrawberryCrepeButter", "Sugar Rush" }, { "CreamPuffButter", "Sugar Rush" },
    { "CheesecakeButter", "Sugar Rush" }, { "TiramisuButter", "Sugar Rush" },
    { "CantaloupeButter", "Picnic" }, { "CinnamonRollButter", "Picnic" }, { "StrawberryShortcakeButter", "Picnic" },
    { "BreakfastButter", "Picnic" }, { "ApplePieButter", "Picnic" },
}
local PICNIC_CRATE = { rarity = "Picnic", opened = false, price = 97656250000000000, title = "Picnic Crate", name = "PicnicCrate",
    contents = { { butter = "CantaloupeButter", chance = 50 }, { butter = "CinnamonRollButter", chance = 25 },
        { butter = "StrawberryShortcakeButter", chance = 12 }, { butter = "BreakfastButter", chance = 8 },
        { butter = "ApplePieButter", chance = 5 } } }
local SR_CRATE = { rarity = "Sugar Rush", opened = false, price = 1953125000000000, title = "Sugar Rush Crate", name = "SugarRushCrate",
    contents = { { butter = "CherryButter", chance = 50 }, { butter = "StrawberryCrepeButter", chance = 25 },
        { butter = "CreamPuffButter", chance = 12 }, { butter = "CheesecakeButter", chance = 8 },
        { butter = "TiramisuButter", chance = 5 } } }
CRATES = { Picnic = PICNIC_CRATE, ["Sugar Rush"] = SR_CRATE }
local RAROF = {}
for _, b in ipairs(BUTTERS) do RAROF[b[1]] = b[2] end
local function pretty(n) return (n:gsub("Butter$", " Butter")) end

function buildWorld(o)
    o = o or {}
    local W = { bought = {}, waxed = {}, sold = {}, refused = 0, collects = 0, limitedFired = false, leverFired = false,
        cash = o.cash or 1.9e18, price = o.price or 4.6875e16, autoOn = false, nextRollAt = 0, queue = o.queue or {},
        dead = false, stopRule = o.stopRule or function() return false end, placeNoItem = 0, rarOf = RAROF }
    HOLD_BROKEN = o.holdBroken
    PROMPT_FAR = 0
    local game_ = Instance.new("DataModel")
    game = game_
    game_._p.PlaceId = 80959592833753
    game_._p.JobId = "job-1"
    local ws = mkp("Workspace", "Workspace", game_)
    local camera = mkp("Camera", "Camera", ws, { ViewportSize = Vector3.new(o.vpx or 900, o.vpy or 400, 0) })
    ws._p.CurrentCamera = camera
    W_CAM = camera
    local rs = mkp("ReplicatedStorage", "ReplicatedStorage", game_)
    local players = mkp("Players", "Players", game_)
    local uis = mkp("UserInputService", "UserInputService", game_)
    local vu = mkp("VirtualUser", "VirtualUser", game_)
    local http = mkp("HttpService", "HttpService", game_)
    -- v25 smoother running: RunService, Stats, Lighting, Terrain
    local runs = mkp("RunService", "RunService", game_)
    W.render3d = true
    runs._p.Set3dRenderingEnabled = function(_, on) W.render3d = on end
    local stats = mkp("Stats", "Stats", game_)
    W.memMb = 500
    stats._p.GetTotalMemoryUsageMb = function() return W.memMb end
    local light = mkp("Lighting", "Lighting", game_)
    light._p.GlobalShadows = true
    W.blur = mkp("BlurEffect", "Blur", light, { Enabled = true })
    local terr = mkp("Terrain", "Terrain", ws)
    terr._p.Decoration = true
    W.terrain, W.lighting = terr, light
    -- Robux prompts: the game's scripts call these through __namecall like any method
    local mps = mkp("MarketplaceService", "MarketplaceService", game_)
    for _, m in ipairs({ "PromptProductPurchase", "PromptGamePassPurchase", "PromptPurchase" }) do
        mps._p[m] = function(self, ...) return VIA_HOOK(m, self, ...) end -- (defined further down)
    end
    W.mps = mps
    GAME_SERVICES = { Workspace = ws, ReplicatedStorage = rs, Players = players, UserInputService = uis, VirtualUser = vu,
        HttpService = http, RunService = runs, Stats = stats, Lighting = light, MarketplaceService = mps }
    ws._p.FallenPartsDestroyHeight = -500
    task.spawn(function() -- a frame every 0.05 s, for anything tied to Heartbeat
        while true do task.wait(0.05) runs.Heartbeat:Fire(0.05) end
    end)
    FPS_CAP = nil
    setfpscap = function(n) FPS_CAP = n end
    W.uis = uis
    local player = mkp("Player", "o_oFlame3", players)
    players._p.LocalPlayer = player
    PLAYER = player
    player._p.UserId = 471277440
    player:SetAttribute("PlotNumber", 4)
    player:SetAttribute("BoardValueMoney", W.cash)
    player:SetAttribute("WaxStations", 18)
    if o.arFresh then -- what a fresh join looks like: the pass is off and has no choices
        player:SetAttribute("AutoRoll", false)
        player:SetAttribute("AutoRollOn", false)
        player:SetAttribute("AutoRollRules", "")
        player:SetAttribute("AutoRollStop", "Mythic")
    else
        player:SetAttribute("AutoRoll", true)
        player:SetAttribute("AutoRollOn", o.autoRollOn ~= false)
        player:SetAttribute("AutoRollRules", o.rules or "adv:;butters:ApplePieButter;crates:PicnicCrate")
        player:SetAttribute("AutoRollStop", o.stopRar or "Picnic")
    end
    mkp("PlayerGui", "PlayerGui", player)
    mkp("Backpack", "Backpack", player)
    local char = mkp("Model", "o_oFlame3", ws)
    mkp("Humanoid", "Humanoid", char)
    part("HumanoidRootPart", char, 0, 3, 0, 2, 2, 1)
    player._p.Character = char
    W.char, W.player = char, player
    -- remotes
    local remotes = mkp("Folder", "Remotes", rs)
    W.evRoll = mkp("RemoteEvent", "SquishyRollAnimation", remotes)
    W.evInit = mkp("RemoteEvent", "InitSquishy", remotes)
    W.evCrate = mkp("RemoteEvent", "CrateUpdate", remotes)
    W.evGift = mkp("RemoteEvent", "GiftReceived", remotes)
    W.rTimeSkip = mkp("RemoteEvent", "PromptTimeSkip", remotes)     -- asks the server for a Robux prompt
    W.rFinishOffer = mkp("RemoteEvent", "FinishWaxOffer", remotes)
    W.evSell = mkp("RemoteEvent", "SellSquishy", remotes)
    W.evThanks = mkp("RemoteEvent", "GiftThanks", remotes)
    -- AutoRollAction, in one of three plausible designs (o.arProto): "whole" = one message with every
    -- choice, "ticks" = one message per choice, "start" = choices and switch-on in one message
    W.arRemote = mkp("RemoteEvent", "AutoRollAction", remotes)
    W.arProto = o.arProto or "whole"
    local function setRules(str)
        player:SetAttribute("AutoRollRules", str)
        local stop = "Mythic"
        for nm in str:gmatch("butters:([^;]*)") do
            for b in nm:gmatch("[^,]+") do if RAROF[b] then stop = RAROF[b] end end
        end
        player:SetAttribute("AutoRollStop", stop)
    end
    local function setOn(v)
        player:SetAttribute("AutoRollOn", v)
        player:SetAttribute("AutoRoll", v)
        W.autoOn = v
        if v then W.nextRollAt = CLOCK + 0.5 end
    end
    W.arSetOn = setOn
    local ticked = { butters = {}, crates = {} }
    local function rebuild()
        local function list(t) local o2 = {} for k in pairs(t) do o2[#o2 + 1] = k end table.sort(o2) return table.concat(o2, ",") end
        setRules("adv:;butters:" .. list(ticked.butters) .. ";crates:" .. list(ticked.crates))
    end
    W.arRemote._fire = function(action, a1)
        W.arCalls = (W.arCalls or 0) + 1
        if W.arProto == "whole" then
            if action == "rules" and type(a1) == "string" then setRules(a1)
            elseif action == "toggle" then setOn(not (player:GetAttribute("AutoRollOn") == true)) end
        elseif W.arProto == "ticks" then
            if action == "butter" or action == "crate" then
                local t = ticked[action .. "s"]
                t[a1] = (not t[a1]) or nil
                rebuild()
            elseif action == "enabled" then setOn(a1 == true) end
        elseif W.arProto == "start" then
            if action == "start" and type(a1) == "string" then setRules(a1) setOn(true)
            elseif action == "stop" then setOn(false) end
        end
    end
    -- you, using the game's own Auto Roll menu: what it would send
    function W.youSetAutoRoll(on)
        local r = W.arRemote
        local rules = "adv:;butters:ApplePieButter;crates:PicnicCrate"
        if W.arProto == "whole" then
            r:FireServer("rules", rules)
            task.wait(2)
            if (player:GetAttribute("AutoRollOn") == true) ~= on then r:FireServer("toggle") end
        elseif W.arProto == "ticks" then
            r:FireServer("butter", "ApplePieButter")
            task.wait(2)
            r:FireServer("crate", "PicnicCrate")
            task.wait(2)
            r:FireServer("enabled", on)
        else
            if on then r:FireServer("start", rules) else r:FireServer("stop") end
        end
        task.wait(2)
    end
    -- CrateAction: what the game's Open!/Discard buttons call. Some servers only accept it while
    -- the crate's window is up (o.crateNeedsView); W.openWord lets a test change what it expects.
    W.crateAction = mkp("RemoteFunction", "CrateAction", remotes)
    W.crateNeedsView, W.openWord = o.crateNeedsView, "open"
    -- since the Nov update the real server answers { ok, prize | reason } and only opens a crate for
    -- someone standing at the stand; o.crateAnywhere models the older server that opened from anywhere
    W.crateAnywhere = o.crateAnywhere
    W.crateAction._invoke = function(action)
        W.crateActions = (W.crateActions or 0) + 1
        if not W.crateLive then return { ok = false, reason = "No crate here" } end
        if W.crateNeedsView and not W.viewing then W.crateRejected = (W.crateRejected or 0) + 1 return { ok = false } end
        if not W.crateAnywhere then
            local hrp = PLAYER.Character and PLAYER.Character:FindFirstChild("HumanoidRootPart")
            local spot = W.crateStand and W.crateStand:FindFirstChild("Spot")
            if not (hrp and spot) or (hrp.Position - spot.Position).Magnitude > 12 then
                W.crateFar = (W.crateFar or 0) + 1
                return { ok = false }
            end
        end
        if action == W.openWord then
            local prize = W.crateResult or (W.crateLive.contents and W.crateLive.contents[#W.crateLive.contents].butter)
            W.serverOpen()
            return { ok = true, prize = prize }
        end
        if action == "discard" then W.serverDiscard() return { ok = true } end
        return { ok = false }
    end
    -- the real client sends SellSquishy:FireServer() with no arguments; the server sells what you hold
    W.evSell._fire = function(...)
        W.sellRemoteCalls = (W.sellRemoteCalls or 0) + 1
        if o.sellRemote == false then return end
        local nm = W.held()
        if not nm then return end
        W.sold[#W.sold + 1] = nm
        W.soldBy = "remote"
        W.drop()
        W.cash = W.cash + 1e14
        W.player:SetAttribute("BoardValueMoney", W.cash)
    end
    -- assets: every butter with its own InfoGui labels, exactly like the game
    local assets = mkp("Folder", "Assets", rs)
    local sq = mkp("Folder", "Squishies", assets)
    local skip = o.skipAssets or {}
    for _, b in ipairs(BUTTERS) do
        if not skip[b[1]] then
            local m = mkp("Model", b[1], sq)
            local hb = mkp("Part", "Hitbox", m)
            local g = mkp("BillboardGui", "InfoGui", hb)
            mkp("TextLabel", "NameText", g, { Text = pretty(b[1]) })
            mkp("TextLabel", "RarityText", g, { Text = b[2] })
            mkp("TextLabel", "PriceText", g, { Text = "" })
        end
    end
    local ap = mkp("Folder", "Plot", assets)
    local hold0 = mkp("Part", "RolledSquishyPlaceHolder", ap)
    for r in pairs({ Common = 1, Rare = 1, Epic = 1, Legendary = 1, Mythic = 1, Celestial = 1, Divine = 1, Dream = 1,
        ["Sugar Rush"] = 1, Picnic = 1 }) do mkp("Sound", r .. "Sound", hold0) end
    -- plots
    local plots = mkp("Folder", "Plots", ws)
    for _, n in ipairs({ "1", "2" }) do
        local pl = mkp("Folder", n, plots)
        local h = part("RolledSquishyPlaceHolder", pl, 300, 2, 300)
        local a2 = mkp("Attachment", "BuyPromptAttachment", h)
        mkp("ProximityPrompt", "BuyPrompt", a2, { Enabled = true, HoldDuration = 0.2 })
        mkp("Model", "RolledSquishy", pl)
    end
    local plot = mkp("Folder", "4", plots)
    W.plot = plot
    local plate = part("Plate", plot, 0, 2, -10, 10, 1, 10)
    mkp("Attachment", "EditStackAttachment", plate)
    local lever = mkp("Model", "Lever", plot)
    local wheel = part("Wheel", lever, 0, 2, 20)
    W.leverPrompt = mkp("ProximityPrompt", "ProximityPrompt", wheel, { HoldDuration = 0.2, ActionText = "Roll Squishy" })
    W.leverPrompt._server = function() W.leverFired = true end
    local holder = part("RolledSquishyPlaceHolder", plot, 10, 2, 10, 4, 1, 4)
    W.holder = holder
    local a = mkp("Attachment", "BuyPromptAttachment", holder)
    W.buyBP = mkp("ProximityPrompt", "BuyPrompt", a, { Enabled = false, HoldDuration = 0.2, ActionText = "Buy" })
    local lim = part("LimitedSquishyPlaceHolder", plot, 20, 2, 10, 4, 1, 4)
    local la = mkp("Attachment", "BuyPromptAttachment", lim)
    W.limBP = mkp("ProximityPrompt", "BuyPrompt", la, { Enabled = true, HoldDuration = 0, ActionText = "Buy" })
    W.limBP._server = function() W.limitedFired = true end
    mkp("Model", "KeyboardButter", lim)
    -- where a rolled crate lands and waits
    W.crateStand = mkp("Model", "CrateStand", plot)
    W.crateHolder = mkp("Folder", "Holder", W.crateStand)
    local spot = part("Spot", W.crateStand, -20, 2, 10, 4, 1, 4)
    local ig = mkp("BillboardGui", "InfoGui", spot)
    W.crateTitleLabel = mkp("TextLabel", "TitleLabel", ig, { Text = "" })
    mkp("TextLabel", "PriceLabel", ig, { Text = "" })
    local pa = mkp("Attachment", "PromptAttachment", spot)
    W.cratePrompt = mkp("ProximityPrompt", "CratePrompt", pa,
        { Enabled = false, HoldDuration = 0.2, ActionText = "Open", ObjectText = "" })
    -- the two holders the script reads
    W.rolled = mkp("Model", "RolledSquishy", plot)
    W.equipped = mkp("Model", "SquishyEquipped", plot)
    mkp("Model", "SquishyShadows", plot)
    W.stack = mkp("Folder", "SquishyStack", plot)
    W.glazeRolls = {}
    -- Measured on the real server (Nov 17): a running wax speeds up and slows down with the pets you
    -- wear RIGHT NOW. PourEnd is only the guess made when it was placed, and goes stale after a team
    -- change; the station's TimerGui text is the server's own countdown. The glaze is rolled at the finish.
    W.waxMult = function(long)
        local ws_ = tonumber(PLAYER:GetAttribute("PetWaxSpeed")) or 0
        if long then ws_ = ws_ + (tonumber(PLAYER:GetAttribute("PetLongWax")) or 0) end
        local so_ = tonumber(PLAYER:GetAttribute("PetSocialWax")) or 0
        return (1 + ws_) * (1 + so_)
    end
    W.fmtLeft = function(x)
        x = math.max(0, math.floor(x + 0.5))
        return ("%02d:%02d"):format(math.floor(x / 60), x % 60)
    end
    W.pours = {}
    W.timerOf = function(st)
        local h = st:FindFirstChild("SquishyPlaceHolder")
        local tg = h and h:FindFirstChild("TimerGui")
        return tg and tg:FindFirstChild("TimerLabel")
    end
    -- work = seconds of wax at no pet speed; finishes when the work is done at whatever speed is worn
    W.startPour = function(st, pp, h, nm, work)
        W.pourN = (W.pourN or 0) + 1
        local id = "p" .. W.pourN
        local p = { work = work, done = 0, long = work >= 3600, id = id, last = CLOCK }
        W.pours[st] = p
        st:SetAttribute("HasSquishy", true)
        st:SetAttribute("PourEnd", SERVER_T0 + CLOCK + work / W.waxMult(p.long))
        st:SetAttribute("PourId", id)
        st:SetAttribute("PourOwner", 471277440)
        W.watchPour(st, pp, h, nm)
        return p
    end
    W.leftOf = function(st)
        local p = W.pours[st]
        return p and (p.work - p.done) / W.waxMult(p.long) or nil
    end
    W.help = function(st, left) -- a help: the server cuts the wax and writes a new PourEnd
        local p = W.pours[st]
        p.done = p.work - left * W.waxMult(p.long)
        st:SetAttribute("PourEnd", SERVER_T0 + CLOCK + left)
    end
    W.watchPour = function(st, pp, h, nm)
        task.spawn(function()
            local p = W.pours[st]
            local id = st:GetAttribute("PourId")
            local lab, nextText = W.timerOf(st), CLOCK + 0.5 -- the label lags a moment behind a new wax
            while st:GetAttribute("PourId") == id do
                local dt = CLOCK - p.last
                p.last = CLOCK
                p.done = p.done + dt * W.waxMult(p.long)
                if p.done >= p.work then break end
                if lab and CLOCK >= nextText and not (W.labelFrozen and W.labelFrozen[st]) then lab.Text = W.fmtLeft(W.leftOf(st)) nextText = CLOCK + 0.5 end
                task.wait(0.05)
            end
            if st:GetAttribute("PourId") ~= id then return end
            W.glazeRolls[#W.glazeRolls + 1] = { st = st.Name, at = CLOCK, glaze = tonumber(PLAYER:GetAttribute("PetGlazeBonus")) or 0,
                team = W.petTeamName and W.petTeamName() or nil }
            -- (measured Dec 25: the glaze is rolled when the butter lands on the stack, ~3 s after the station clears)
            W.glazeLands = W.glazeLands or {}
            task.delay(3, function()
                W.glazeLands[#W.glazeLands + 1] = { st = st.Name, at = CLOCK, team = W.petTeamName and W.petTeamName() or nil }
            end)
            if lab then lab.Text = "0-1:59" end
            W.pours[st] = nil
            for _, a in ipairs({ "PourId", "PourOwner", "PourEnd", "PourFull", "PourLong", "Helpers" }) do st:SetAttribute(a, nil) end
            st:SetAttribute("HasSquishy", false)
            local m = h:FindFirstChild(nm)
            if m then m.Parent = nil end
            pp.Enabled = true
        end)
    end
    -- stations
    local wst = mkp("Model", "WaxStations", plot)
    W.stations = {}
    for k = 1, 18 do
        local st = mkp("Folder", tostring(k), wst)
        local x = (o.voidTest and k == 18) and 99 or (-40 + k * 4.5)
        local h = part("SquishyPlaceHolder", st, x, 3, 40 + (k % 3) * 6, 3, 1, 3)
        st:SetAttribute("Unlocked", true)
        local pp = mkp("ProximityPrompt", "PlacePrompt", h, { Enabled = true, HoldDuration = 0, ActionText = "Place Squishy" })
        W.stations[k] = pp
        local tg = mkp("BillboardGui", "TimerGui", h, { Enabled = false })
        mkp("TextLabel", "TimerLabel", tg, { Text = "0-1:59" })
        pp._server = function()
            if o.placeBroken then return end
            task.wait(0.15)
            local nm = W.held()
            if not nm or not pp.Enabled then W.placeNoItem = W.placeNoItem + 1 return end
            W.drop()
            mkp("Model", nm, W.stack)
            pp.Enabled = false
            -- what you wear at this moment is recorded (head starts are decided now); the speed is live
            local ws_ = (tonumber(PLAYER:GetAttribute("PetWaxSpeed")) or 0)
            local so_ = (tonumber(PLAYER:GetAttribute("PetSocialWax")) or 0)
            local work = o.waxTime or 25
            W.waxed[#W.waxed + 1] = { nm, k, dur = work / W.waxMult(work >= 3600), waxSpeed = ws_, social = so_,
                team = W.petTeamName and W.petTeamName() or nil }
            mkp("Model", nm, h)
            task.delay(0.2, function() W.evInit.OnClientEvent:Fire(mkp("Model", nm, W.stack)) end)
            W.startPour(st, pp, h, nm, work)
        end
    end
    -- somewhere to sell, unless the test says there is none
    if o.sell ~= false then
        local bin = part("SellBin", plot, 30, 2, -30, 4, 3, 4)
        W.sellPrompt = mkp("ProximityPrompt", "SellPrompt", bin,
            { Enabled = true, HoldDuration = 0.2, ActionText = "Sell Squishy", ObjectText = "" })
        W.sellPrompt._server = function()
            task.wait(0.1)
            local nm = W.held()
            if not nm then return end
            W.sold[#W.sold + 1] = nm
            W.drop()
            W.cash = W.cash + 1e14
            player:SetAttribute("BoardValueMoney", W.cash)
        end
    end
    -- collect pad
    if o.pad ~= false then
        W.pad = part("CollectPad", plot, 40, 1, 0, 6, 0.5, 6, Color3.new(0.2, 0.8, 0.3))
        W.padIncome = 2e16
    end
    ---------------------------------------------------------------- server behaviour
    -- How the real game reports a carried butter: it sets the SquishyEquipped ATTRIBUTE and
    -- clears it again when you put the butter down. The plot model of the same name stays empty.
    W.carryMode = o.carry or "attr"
    function W.held()
        local m = W.equipped:FindFirstChildWhichIsA("Model")
        if m then return m.Name end
        for _, d in ipairs(W.char:GetChildren()) do
            if d.ClassName == "Model" and d.Name:find("Butter") then return d.Name end
        end
        local a = W.player:GetAttribute("SquishyEquipped")
        if type(a) == "string" and a ~= "" then return a end
    end
    function W.hold(name)
        W.drop()
        if W.carryMode == "model" then W.mkButter(name, W.equipped)
        elseif W.carryMode == "char" then W.mkButter(name, W.char) end
        W.player:SetAttribute("SquishyEquipped", name)
    end
    function W.drop()
        for _, c in ipairs(W.equipped:GetChildren()) do c.Parent = nil end
        for _, d in ipairs(W.char:GetChildren()) do
            if d.ClassName == "Model" and d.Name:find("Butter") then d.Parent = nil end
        end
        W.player:SetAttribute("SquishyEquipped", "")
    end
    local function mkButter(name, parent)
        local m = mkp("Model", name, parent)
        local hb = part("Hitbox", m, 10, 4, 10, 2, 2, 2)
        local g = mkp("BillboardGui", "InfoGui", hb)
        mkp("TextLabel", "NameText", g, { Text = pretty(name) })
        mkp("TextLabel", "RarityText", g, { Text = RAROF[name] or "?" })
        mkp("TextLabel", "PriceText", g, { Text = o.priceText or "$46.9Qa" })
        return m
    end
    W.mkButter = mkButter
    function W.clearPad()
        for _, c in ipairs(W.rolled:GetChildren()) do c.Parent = nil end
        W.buyBP.Enabled = false
    end
    function W.putOnPad(name) -- already sitting there when the script starts: no events
        W.clearPad()
        mkButter(name, W.rolled)
        W.buyBP.Enabled = true
    end
    function W.roll(name, silent)
        W.clearPad()
        local m = mkButter(name, W.rolled)
        if not silent then
            W.evRoll.OnClientEvent:Fire(name, RAROF[name] or "?", false)
            W.evInit.OnClientEvent:Fire(m)
        end
        task.delay(0.8, function()
            if m.Parent == W.rolled then W.buyBP.Enabled = true end
        end)
    end
    function W.give(name, from) -- a gift lands straight in your hands
        W.hold(name)
        W.evGift.OnClientEvent:Fire({ giftId = "x", note = "enjoy", fromUserId = 123, key = "Butter",
            fromName = from or "PremiumCurry", butter = name, itemName = pretty(name) })
    end
    function W.sendCrate(rar) W.evCrate.OnClientEvent:Fire(CRATES[rar], true) end
    function W.squishyInfo(t) -- the game's SquishyInfo module (where Limited butters are marked)
        local rs = game:GetService("ReplicatedStorage")
        local mods = rs:FindFirstChild("Modules") or mkp("Folder", "Modules", rs)
        local m = mods:FindFirstChild("SquishyInfo") or mkp("ModuleScript", "SquishyInfo", mods)
        m._module = t
    end
    W.buyBP._server = function()
        if (W.ignoreBuys or 0) > 0 then W.ignoreBuys = W.ignoreBuys - 1 W.ignoredBuys = (W.ignoredBuys or 0) + 1 return end
        local item = W.rolled:FindFirstChildWhichIsA("Model")
        if not item then return end
        task.wait(0.15)
        if not W.buyBP.Enabled or item.Parent ~= W.rolled then return end
        if W.cash < W.price then W.refused = W.refused + 1 return end
        W.cash = W.cash - W.price
        player:SetAttribute("BoardValueMoney", W.cash)
        W.buyBP.Enabled = false
        local nm = item.Name
        item.Parent = nil
        W.hold(nm)
        W.bought[#W.bought + 1] = nm
        W.autoOn = player:GetAttribute("AutoRollOn") ~= false -- Auto Roll carries on after a buy (if it is on)
        W.nextRollAt = CLOCK + 1.2
    end
    W.autoOn = o.autoOn or false
    task.spawn(function()
        while not W.dead do
            task.wait(0.1)
            if W.autoOn and CLOCK >= W.nextRollAt and #W.queue > 0 then
                local nm = table.remove(W.queue, 1)
                W.roll(nm)
                W.nextRollAt = CLOCK + 3
                if W.stopRule(nm, RAROF[nm]) then W.autoOn = false end
            end
        end
    end)
    ensureCrateUI(W)
    if o.vim ~= false then
        local vim = mkp("VirtualInputManager", "VirtualInputManager", game_)
        vim._p.SendMouseButtonEvent = function(_, x, y, btn, down)
            if down then return end
            VIM_CLICKS = (VIM_CLICKS or 0) + 1
            local b = vimButtonAt and vimButtonAt(x, y)
            if b and b._vim then b._vim() end
        end
        GAME_SERVICES.VirtualInputManager = vim
        local gs = mkp("GuiService", "GuiService", game_)
        gs._p.GetGuiInset = function() return { Y = 0 } end
        GAME_SERVICES.GuiService = gs
    end
    if W.pad then
        task.spawn(function()
            local touching = false
            while not W.dead do
                task.wait(0.1)
                local hp = char.HumanoidRootPart.Position
                local pp = W.pad.Position
                local on = math.abs(hp.X - pp.X) <= 3 and math.abs(hp.Z - pp.Z) <= 3 and hp.Y >= pp.Y and hp.Y <= pp.Y + 6
                if on and not touching then
                    touching = true
                    W.collects = W.collects + 1
                    W.cash = W.cash + W.padIncome
                    player:SetAttribute("BoardValueMoney", W.cash)
                elseif not on then touching = false end
            end
        end)
    end
    return W
end

function runScript(path)
    local f, e = loadfile(path)
    assert(f, e)
    local ok, err = pcall(f)
    if not ok then print("SCRIPT LOAD ERROR: " .. tostring(err)) THREAD_ERRORS[#THREAD_ERRORS + 1] = tostring(err) end
    -- (CHURN v38 ticks no crate by default; the crate tests were written with Picnic ticked)
    local S0 = GENV.SAB
    if S0 and S0.CFG and type(S0.CFG.CrateTicks) == "table" and next(S0.CFG.CrateTicks) == nil and not GENV.SAB_TEST_NOTICK then
        S0.CFG.CrateTicks.picniccrate = true
    end
    return GENV.SAB
end
function findGui(W) return W.player:FindFirstChild("PlayerGui"):FindFirstChild("SABFarmGui") end
_G.mkp = mkp

function METHODS.FireServer(o, ...)
    SERVER_CALLS[#SERVER_CALLS + 1] = { name = o.Name, args = { ... }, n = select("#", ...) }
    if o._fire then return o._fire(...) end
end
SERVER_CALLS = {}

---------------------------------------------------------------- crate window + GUI tapping
-- executor helpers the script may use to press a button in the game's own window
function getconnections(sig)
    local out = {}
    for _, c in ipairs(sig.fns) do
        if c.connected then
            out[#out + 1] = { Fire = function(_, ...) c.fn(...) end, Function = c.fn,
                Disable = function() c.connected = false c.off = true end,
                Enable = function() if c.off then c.connected, c.off = true, nil end end, Enabled = true }
        end
    end
    return out
end
VIM_HITS = {}
local function shownChain(b)
    local o = b
    while o and o.ClassName ~= "ScreenGui" do
        local ok, v = pcall(function() return o.Visible end)
        if ok and v == false then return false end
        o = o.Parent
    end
    return true
end
function vimButtonAt(x, y) return vimButtons(x, y) end
function vimButtons(x, y) -- which registered button covers this point
    for _, b in ipairs(VIM_HITS) do
        local p, s = b.AbsolutePosition, b.AbsoluteSize
        if shownChain(b) and x >= p.X and x <= p.X + s.X and y >= p.Y and y <= p.Y + s.Y then return b end
    end
end
-- The game's crate window, built once the way a game LocalScript would, and connected to
-- CrateUpdate BEFORE the farm script (the game loads first). Like most game buttons, Open and
-- Discard play a press animation: MouseButton1Down marks the button held until MouseButton1Up.
-- While a button is held, the window refuses to close - on CrateUpdate(nil) and on its X.
function ensureCrateUI(W)
    if W.crateUI then return W.crateUI end
    local pgui = W.player:FindFirstChild("PlayerGui")
    local g = mkp("ScreenGui", "MainGui", pgui, { Enabled = true, IgnoreGuiInset = false })
    local dark = mkp("Frame", "Darken", g, { Visible = false, Active = true, Size = UDim2.new(1, 0, 1, 0) })
    local cg = mkp("Frame", "CrateGui", g, { Visible = false, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 1, 0) })
    local panel = mkp("ImageLabel", "Panel", cg, { Visible = true, Position = UDim2.new(0, 470, 0, 50), Size = UDim2.new(0, 340, 0, 470) })
    local title = mkp("TextLabel", "Title", panel, { Text = "Crate", Visible = true })
    mkp("TextLabel", "CanContain", panel, { Text = "Can contain:", Visible = true })
    mkp("TextLabel", "Cost", panel, { Text = "Cost: $97.656Qa", Visible = true })
    local function btn(name, words, x, y)
        local cls = W.textButtons and "TextButton" or "ImageButton"
        local b = mkp(cls, name, panel, { Visible = true, AbsolutePosition = Vector3.new(x, y, 0), AbsoluteSize = Vector3.new(160, 50, 0) })
        if cls == "TextButton" then b.Text = words else mkp("TextLabel", "Label", b, { Text = words, Visible = true }) end
        return b
    end
    local ui = { gui = g, frame = cg, panel = panel, title = title, busy = false, shows = 0, open_ = false,
        shownAt = -100, ignored = 0, dark = dark, errors = 0 }
    ui.disc = btn("DiscardButton", "Discard", 490, 460)
    ui.open = btn("OpenButton", "Open!", 620, 460)
    ui.x = btn("CloseButton", "X", 790, 50)
    local function openMenu()
        ui.open_, dark.Visible, cg.Visible, ui.shownAt = true, true, true, CLOCK
        ui.shows = ui.shows + 1
    end
    local function closeMenu()
        if ui.busy then return end -- the game will not close while a button is still working
        ui.open_, dark.Visible, cg.Visible = false, false, false
    end
    ui.close = closeMenu
    -- like the real game: buttons listen to Activated only, and use where you tapped
    local function handler(fn)
        return function(input, clicks)
            if ui.busy then return end -- debounce: taps are ignored while a press is still being handled
            if not cg.Visible or CLOCK - ui.shownAt < 0.3 then ui.ignored = ui.ignored + 1 return end
            ui.busy = true
            local ok = fn()
            local _ = input.Position.X -- a fired Activated has no input: this errors and leaves busy set
            ui.busy = false
            return ok
        end
    end
    ui.open.Activated:Connect(handler(function()
        return W.crateAction:InvokeServer(W.openWord) -- the window stays up showing the result until X
    end))
    ui.disc.Activated:Connect(handler(function()
        local ok = W.crateAction:InvokeServer("discard")
        if ok then task.delay(0.05, closeMenu) end
        return ok
    end))
    ui.x.Activated:Connect(function() W.xPresses = (W.xPresses or 0) + 1 closeMenu() end)
    W.evCrate.OnClientEvent:Connect(function(d, shown)
        if type(d) == "table" and shown == true then
            title.Text = d.title or "Crate"
            if not ui.open_ then openMenu() end
        end
        -- CrateUpdate(nil) does not close it: the result stays up until X
    end)
    -- a real finger: everything a tap delivers, with where it landed
    for _, b in ipairs({ ui.open, ui.disc, ui.x }) do
        b._vim = function()
            local p, sz = b.AbsolutePosition, b.AbsoluteSize
            local input = { Position = Vector3.new(p.X + sz.X / 2, p.Y + sz.Y / 2, 0), UserInputType = "Touch" }
            b.MouseButton1Down:Fire(input.Position.X, input.Position.Y)
            b.MouseButton1Up:Fire(input.Position.X, input.Position.Y)
            b.MouseButton1Click:Fire()
            b.Activated:Fire(input, 1)
        end
    end
    W.crateUI = ui
    W.crateFrame, W.openBtn, W.discardBtn, W.xBtn, W.darken = cg, ui.open, ui.disc, ui.x, dark
    VIM_HITS = { ui.open, ui.disc, ui.x }
    task.spawn(function()
        while not W.dead do
            if cg.Visible then ui.visibleTicks = (ui.visibleTicks or 0) + 1 end
            task.wait(0.05)
        end
    end)
    return ui
end
-- Real flow: roll -> ~2s -> lands on the CrateStand (prompt on), CrateUpdate(data, false) -> the
-- prompt makes the server send CrateUpdate(data, true) -> window -> Open! (CrateAction "open").
function rollCrate(W, rar, result, opts)
    opts = opts or {}
    W.crateOpened, W.crateDiscarded, W.crateGot, W.crateResult = false, false, nil, result
    W.textButtons = opts.textButtons
    local data = CRATES[rar]
    W.crateLive, W.viewing = data, false
    W.buyBP.Enabled = false
    local function gone()
        if W.crateModel then W.crateModel.Parent = nil W.crateModel = nil end
        W.crateLive, W.viewing = nil, false
        if W.promptLag then -- seen live: the stand's prompt stays lit a moment after the crate went
            local title = W.cratePrompt.ObjectText
            W.cratePrompt.Enabled = true
            task.delay(W.promptLag, function()
                if not W.crateLive then W.cratePrompt.Enabled, W.cratePrompt.ObjectText, W.crateTitleLabel.Text = false, "", "" end
            end)
            W.cratePrompt.ObjectText = title
        else
            W.cratePrompt.Enabled, W.cratePrompt.ObjectText, W.crateTitleLabel.Text = false, "", ""
        end
        task.delay(0.1, function() W.evCrate.OnClientEvent:Fire(nil, false) end)
    end
    W.serverOpen = function()
        if not W.crateLive or W.crateOpened then return end
        W.crateOpened = true
        W.cash = W.cash - (data.price or 0)
        W.player:SetAttribute("BoardValueMoney", W.cash)
        gone()
        task.delay(0.3, function()
            W.crateGot = W.crateResult or data.contents[#data.contents].butter
            W.hold(W.crateGot)
        end)
    end
    W.serverDiscard = function()
        if not W.crateLive or W.crateOpened then return end
        W.crateDiscarded = true
        gone()
    end
    W.cratePrompt._server = function()
        W.cratePrompted = (W.cratePrompted or 0) + 1
        if W.crateLive then W.viewing = true W.evCrate.OnClientEvent:Fire(data, true) end
    end
    local function land(silent)
        W.crateModel = mkp("Model", data.name, W.crateHolder)
        W.crateTitleLabel.Text = data.title
        if not opts.noPrompt then W.cratePrompt.Enabled, W.cratePrompt.ObjectText = true, data.title end
        if not silent then W.evCrate.OnClientEvent:Fire(data, false) end
        if opts.autoWindow then W.viewing = true W.evCrate.OnClientEvent:Fire(data, true) end
    end
    if opts.already then land(true) return end
    W.evRoll.OnClientEvent:Fire(data.name, rar)
    task.delay(opts.delay or 2, function() land(false) end)
end
-- you press E on the crate yourself
function youOpenCrate(W) if W.cratePrompt then W.cratePrompt._server() end end
local realGetService
function setupVIM(W) -- only a real tap: no getconnections / firesignal
    W.guiMode = "vim"
    getconnections, firesignal = nil, nil
end

function METHODS.FindFirstAncestor(o, name)
    local p = o.Parent
    while p do
        if p.Name == name then return p end
        p = p.Parent
    end
end
function METHODS.FindFirstAncestorWhichIsA(o, cls)
    local p = o.Parent
    while p do
        if isa(p, cls) then return p end
        p = p.Parent
    end
end

---------------------------------------------------------------- a tiny file system + teleport, like an executor gives
FS = {}
loadstring = load
function writefile(p, b) FS[p] = b end
function readfile(p) if FS[p] == nil then error("no file " .. p) end return FS[p] end
function isfile(p) return FS[p] ~= nil end
function appendfile(p, b) FS[p] = (FS[p] or "") .. b end
function delfile(p) FS[p] = nil end
function makefolder(d) FS["<dir>" .. d] = true end
function isfolder(d) return FS["<dir>" .. d] == true end
function listfiles(d)
    local out = {}
    for k in pairs(FS) do
        if not k:find("^<dir>") then
            local dir, file = k:match("^(.*)/([^/]+)$")
            dir = dir or ""
            if dir == d then out[#out + 1] = k end
        end
    end
    table.sort(out)
    return out
end
QUEUED = {}
function queueonteleport(src) QUEUED[#QUEUED + 1] = src end
function addTeleport(W)
    local ts = mkp("TeleportService", "TeleportService", game)
    W.teleports = 0
    ts._p.Teleport = function(_, placeId, who)
        W.teleports = W.teleports + 1
        W.teleportTo = placeId
    end
    GAME_SERVICES.TeleportService = ts
    local gs = mkp("GuiService", "GuiService", game)
    GAME_SERVICES.GuiService = gs
    W.guiService = gs
    local cg = mkp("CoreGui", "CoreGui", game)
    local pg2 = mkp("ScreenGui", "RobloxPromptGui", cg)
    W.promptOverlay = mkp("Frame", "promptOverlay", pg2)
    GAME_SERVICES.CoreGui = cg
    return ts
end
function fakeDisconnect(W)
    mkp("Frame", "ErrorPrompt", W.promptOverlay)
end

function METHODS.GetPropertyChangedSignal(o, prop)
    local s = rawget(o, "_sig")
    local k = "prop:" .. prop
    s[k] = s[k] or newSignal()
    return s[k]
end

---------------------------------------------------------------- remotes go through __namecall, like in Roblox
NC = { hook = nil, method = nil, busy = false }
local function realRemote(m, o, ...)
    SERVER_CALLS[#SERVER_CALLS + 1] = { name = o.Name, method = m, args = { ... }, n = select("#", ...) }
    local okF, fire = pcall(function() return o._fire end)     -- a remote with no server side: just recorded
    local okI, invoke = pcall(function() return o._invoke end)
    if m == "FireServer" and okF and fire then return fire(...) end
    if m == "InvokeServer" and okI and invoke then return invoke(...) end
end
local function viaHook(m, o, ...)
    if NC.hook and not NC.busy then
        NC.busy, NC.method = true, m
        local r = table.pack(pcall(NC.hook, o, ...))
        NC.busy = false
        if not r[1] then error(r[2], 2) end
        return table.unpack(r, 2, r.n)
    end
    return realRemote(m, o, ...)
end
VIA_HOOK = viaHook
function METHODS.FireServer(o, ...) return viaHook("FireServer", o, ...) end
function METHODS.InvokeServer(o, ...) return viaHook("InvokeServer", o, ...) end
function hookmetamethod(obj, name, fn) -- chains like a real executor: the old hook is what you get back
    if name ~= "__namecall" then return nil end
    local prev = NC.hook
    NC.hook = fn
    return prev or function(self, ...) return realRemote(NC.method, self, ...) end
end
function getnamecallmethod() return NC.method end
function setnamecallmethod(m) NC.method = m end

---------------------------------------------------------------- v25: server time, JSON, require, pets
SERVER_T0 = 1794960000
function METHODS.GetServerTimeNow() return SERVER_T0 + CLOCK end
-- small JSON, enough for PetsData / Wishes
JSON = {}
function JSON.enc(v)
    local t = type(v)
    if t == "table" then
        if #v > 0 or next(v) == nil and getmetatable(v) == "array" then
            local o = {}
            for i, x in ipairs(v) do o[i] = JSON.enc(x) end
            return "[" .. table.concat(o, ",") .. "]"
        end
        local ks = {}
        for k in pairs(v) do ks[#ks + 1] = tostring(k) end
        table.sort(ks)
        if #ks == 0 then return "[]" end
        local o = {}
        for _, k in ipairs(ks) do o[#o + 1] = JSON.enc(k) .. ":" .. JSON.enc(v[k]) end
        return "{" .. table.concat(o, ",") .. "}"
    elseif t == "string" then return '"' .. v:gsub('[%c"\\]', function(c) return string.format("\\u%04x", c:byte()) end) .. '"'
    elseif t == "number" then return string.format("%.17g", v)
    elseif t == "boolean" then return tostring(v)
    else return "null" end
end
function JSON.dec(s)
    local i = 1
    local function ws() i = s:find("[^ \t\r\n]", i) or #s + 1 end
    local val
    local function str()
        local o, j = {}, i + 1
        while true do
            local c = s:sub(j, j)
            if c == '"' then i = j + 1 return table.concat(o) end
            if c == "\\" then
                local n = s:sub(j + 1, j + 1)
                if n == "u" then o[#o + 1] = string.char(tonumber(s:sub(j + 2, j + 5), 16) % 256) j = j + 6
                else o[#o + 1] = ({ n = "\n", t = "\t", r = "\r" })[n] or n j = j + 2 end
            else o[#o + 1] = c j = j + 1 end
        end
    end
    function val()
        ws()
        local c = s:sub(i, i)
        if c == "{" then
            i = i + 1
            local o = {}
            ws()
            if s:sub(i, i) == "}" then i = i + 1 return o end
            while true do
                ws()
                local k = str()
                ws() i = i + 1 -- :
                o[k] = val()
                ws()
                local d = s:sub(i, i) i = i + 1
                if d == "}" then return o end
            end
        elseif c == "[" then
            i = i + 1
            local o = {}
            ws()
            if s:sub(i, i) == "]" then i = i + 1 return o end
            while true do
                o[#o + 1] = val()
                ws()
                local d = s:sub(i, i) i = i + 1
                if d == "]" then return o end
            end
        elseif c == '"' then return str()
        elseif s:sub(i, i + 3) == "true" then i = i + 4 return true
        elseif s:sub(i, i + 4) == "false" then i = i + 5 return false
        elseif s:sub(i, i + 3) == "null" then i = i + 4 return nil
        else
            local n = s:match("^-?[%d%.eE+-]+", i)
            i = i + #n
            return tonumber(n)
        end
    end
    return val()
end
function METHODS.JSONDecode(_, s)
    if type(s) ~= "string" then error("Can't parse JSON") end
    return JSON.dec(s)
end
function METHODS.JSONEncode(_, v) return JSON.enc(v) end
local realRequire = require
require = function(m)
    local pp = type(m) == "table" and rawget(m, "_p")
    if pp and pp._module then return pp._module end
    return realRequire(m)
end
if not table.find then
    table.find = function(t, v) for i, x in ipairs(t) do if x == v then return i end end end
end
-- the pet pen, PetRequest and saved teams, as measured in the real game on Nov 17
PET_INFO = {
    Rarities = { "Common", "Rare", "Epic", "Legendary", "Mythic", "Exotic" },
    Wish = { cashShare = 2, mult = 10, duration = 1200 },
    Pets = {
        Frog = { displayName = "Frog", rarity = "Common", price = 250000, boost = { kind = "price", value = 0.03 } },
        Hamster = { displayName = "Hamster", rarity = "Common", price = 150000, boost = { kind = "income", value = 0.05 } },
        Koala = { displayName = "Koala", rarity = "Rare", price = 25000000, boost = { kind = "waxStir", value = 20, every = 120 } },
        Capybara = { displayName = "Capybara", rarity = "Epic", price = 350000000, boost = { kind = "income", value = 0.2 } },
        PolarBear = { displayName = "Polar Bear", rarity = "Legendary", price = 6000000000, boost = { kind = "waxSpeed", value = 0.15 } },
        Unicorn = { displayName = "Unicorn", rarity = "Mythic", price = 80000000000, boost = { kind = "glaze", value = 0.05 } },
        Snail = { displayName = "Snail", rarity = "Exotic", price = 220000000000000, boost = { kind = "longWax", value = 0.2 } },
        Elephant = { displayName = "Elephant", rarity = "Exotic", price = 280000000000000, boost = { kind = "socialWax", value = 0.2 } },
        Kitsune = { displayName = "Kitsune", rarity = "Mythic", price = 160000000000, boost = { kind = "luck", value = 2 } },
        Pony = { displayName = "Pony", rarity = "Legendary", price = 9000000000, boost = { kind = "luck", value = 1 } },
        Goldfish = { displayName = "Goldfish", rarity = "Exotic", price = 360000000000000, boost = { kind = "socialLuck", value = 2 } },
        Eagle = { displayName = "Eagle", rarity = "Exotic", price = 300000000000000, boost = { kind = "newFind", value = 1 } },
        Parrot = { displayName = "Rainbow Parrot", rarity = "Mythic", price = 140000000000, boost = { kind = "glazeUp", value = 0.25 } },
        Jellyfish = { displayName = "Jellyfish", rarity = "Legendary", price = 7500000000, boost = { kind = "glaze", value = 0.03 } },
        Goat = { displayName = "Goat", rarity = "Epic", price = 550000000, boost = { kind = "headStart", value = 0.15 } },
        Seal = { displayName = "Seal", rarity = "Epic", price = 450000000, boost = { kind = "waxStir", value = 20, every = 60 } },
        Kangaroo = { displayName = "Kangaroo", rarity = "Rare", price = 22000000, boost = { kind = "cashGift", value = 15, every = 300 } },
        BobaAxolotl = { displayName = "Boba Axolotl", rarity = "Legendary", price = 7000000000, boost = { kind = "socialIncome", value = 0.1 } },
    },
    Order = { "Hamster", "Frog", "Kangaroo", "Koala", "Capybara", "Seal", "Goat", "Jellyfish", "BobaAxolotl", "Pony", "PolarBear",
        "Unicorn", "Parrot", "Kitsune", "Snail", "Elephant", "Eagle", "Goldfish" },
}
PET_INFO.describe = function(n) return "boost of " .. n end
PET_INFO.Wish.maxStacks = 5
PET_INFO.HugeCaps = { income = 0.6, price = 0.3, waxSpeed = 0.3, offline = 1.25, luck = 4, waxStirPerMinute = 36, cratePulls = 3, glaze = 0.3,
    glazeUp = 0.6, headStart = 0.5, cashGiftPerMinute = 11, newFind = 2.5, longWax = 0.4, rollSpeed = 0.5 }
PET_INFO.fuseNeed = function(plr, variant) -- the game's: 3 with the Fuse Pass, 5 with Fuse Pass 5, else 7 (Bigs -> Huge alike)
    if plr:GetAttribute("FusePass") == true or plr:GetAttribute("FusePass4") == true then return 3 end
    if plr:GetAttribute("FusePass5") == true then return 5 end
    return 7
end
PET_INFO.wishPrice = function(name, stacks) return math.floor(PET_INFO.Pets[name].price * 2 * 3 ^ ((stacks or 1) - 1)) end
function METHODS.GetPlayerByUserId(o, id)
    for _, c in ipairs(o._kids) do if c.ClassName == "Player" and rawget(c, "_p").UserId == id then return c end end
end
-- other players' waxes and the game's Help request (ClanHandler.Prompts: ClanRequest("help", owner, station)).
-- Measured Nov 18: the server only takes a help from someone standing at the station ("Walk up to the wax
-- station to help!"); a good one answers { ok = true, text = "You helped!" }, adds you to Helpers and
-- takes 10% of the full time off.
function setupHelp(W, o)
    o = o or {}
    local players = GAME_SERVICES.Players
    local rem = GAME_SERVICES.ReplicatedStorage:FindFirstChild("Remotes")
    W.clanReq = mkp("RemoteFunction", "ClanRequest", rem)
    W.clanEv = mkp("RemoteEvent", "ClanEvent", rem)
    W.helps, W.callHelps, W.helpRange = {}, {}, o.range or 18
    W.others = {}
    local plots = GAME_SERVICES.Workspace:FindFirstChild("Plots")
    for i, spec in ipairs(o.players or { { name = "casinkdinko", id = 1001, plot = "1", x = 60, n = 3 } }) do
        local pl = mkp("Player", spec.name, players)
        pl._p.UserId = spec.id
        pl._p.DisplayName = spec.display or spec.name
        if spec.off then pl:SetAttribute("WaxHelpOff", true) end
        W.others[i] = pl
        local plot = plots:FindFirstChild(spec.plot)
        local ws = plot:FindFirstChild("WaxStations") or mkp("Folder", "WaxStations", plot)
        for k = 1, spec.n or 3 do
            local st = mkp("Model", tostring(k), ws)
            local h = part("SquishyPlaceHolder", st, spec.x + (k - 1) * 9, 2, spec.z or 60, 24, 6, 6)
            local tg = mkp("BillboardGui", "TimerGui", h, { Enabled = false })
            local lab = mkp("TextLabel", "TimerLabel", tg, { Text = "0-1:59" })
            local left = (spec.left and spec.left[k]) or 3000
            st:SetAttribute("HasSquishy", true)
            st:SetAttribute("PourOwner", spec.id)
            st:SetAttribute("PourId", spec.name .. k)
            st:SetAttribute("PourLong", spec.short ~= true)
            st:SetAttribute("PourEnd", SERVER_T0 + CLOCK + left)
            st:SetAttribute("Helpers", spec.helpers and spec.helpers[k] or "")
            lab.Text = W.fmtLeft(left)
            W.helpSt = W.helpSt or {}
            W.helpSt[#W.helpSt + 1] = { st = st, h = h, lab = lab, full = left / 0.7, left = left, owner = pl }
        end
    end
    W.clanReq._invoke = function(action, a, b)
        if action == "help" then
            for _, x in ipairs(W.helpSt) do
                if x.st:GetAttribute("PourOwner") == a and tonumber(x.st.Name) == b then
                    local hrp = PLAYER.Character and PLAYER.Character:FindFirstChild("HumanoidRootPart")
                    if not hrp or (hrp.Position - x.h.Position).Magnitude > W.helpRange then
                        W.helps[#W.helps + 1] = { st = x.st, ok = false }
                        return { ok = false, reason = "Walk up to the wax station to help!" }
                    end
                    if o.pace and W.lastHelpAt and CLOCK - W.lastHelpAt < o.pace then
                        W.paced = (W.paced or 0) + 1
                        return { ok = false, reason = "One moment!" }
                    end
                    local hs = x.st:GetAttribute("Helpers") or ""
                    if hs:find(tostring(PLAYER.UserId), 1, true) then return { ok = false, reason = "You already helped this wax." } end
                    if x.owner:GetAttribute("WaxHelpOff") then return { ok = false, reason = "They turned helping off." } end
                    x.st:SetAttribute("Helpers", hs == "" and tostring(PLAYER.UserId) or (hs .. "," .. PLAYER.UserId))
                    x.left = math.max(60, x.left - 0.1 * x.full)
                    x.lab.Text = W.fmtLeft(x.left)
                    W.helps[#W.helps + 1] = { st = x.st, ok = true, at = CLOCK, from = hrp.Position }
                    W.lastHelpAt = CLOCK
                    task.delay(0.1, function() W.clanEv.OnClientEvent:Fire("helpFx", x.st, PLAYER.UserId) end)
                    return { ok = true, text = "You helped! \240\159\146\155" }
                end
            end
            return { ok = false, reason = "That wax is gone." }
        elseif action == "callHelp" then
            W.callHelps[#W.callHelps + 1] = { u = a, at = CLOCK }
            if o.callReason then return { ok = false, reason = o.callReason } end
            return { ok = true, text = "You helped from afar!" }
        end
        return { ok = false }
    end
    W.guildCall = function(t) W.clanEv.OnClientEvent:Fire("call", t) end
end
-- the event campfire: NightSeats with 6 LogSeats; each seat's prompt seats you (server side) and
-- CampfireBoost = 50% per camper. Moving around while seated keeps the seat (as seen live).
function setupCampfire(W, o) -- Nov 22: the logs are Parts run by SitService (Occupant attribute = UserId) and hold you
    o = o or {}
    local ws = GAME_SERVICES.Workspace
    local folder = mkp("Folder", "NightSeats", ws)
    W.seats = {}
    local hum = PLAYER.Character:FindFirstChildOfClass("Humanoid")
    local function mine() for _, st in ipairs(W.seats) do if st:GetAttribute("Occupant") == 471277440 then return st end end end
    local function boost()
        local n = o.others or 0
        if mine() then n = n + 1 end
        PLAYER:SetAttribute("CampfireBoost", mine() and 50 * n or nil)
        PLAYER:SetAttribute("SitServiceSeated", mine() ~= nil)
    end
    W.campBoost = boost
    W.seatOf = mine
    for i = 1, 6 do
        local st = part("LogSeat", folder, 16 + math.cos(i) * 7, 1.3, -28 + math.sin(i) * 7, 2, 1, 2)
        local pr = mkp("ProximityPrompt", "ProximityPrompt", st, { Enabled = true, HoldDuration = 0, MaxActivationDistance = 8, ActionText = "Sit" })
        if (o.taken or 0) >= i then st:SetAttribute("Occupant", 1000 + i) end
        pr._server = function()
            if o.brokenPrompt or st:GetAttribute("Occupant") ~= nil or mine() then return end
            st:SetAttribute("Occupant", 471277440)
            W.sits = (W.sits or 0) + 1
            boost()
        end
        W.seats[i] = st
    end
    -- the seat holds you: a teleport snaps back onto the log
    task.spawn(function()
        while folder.Parent do
            local st = mine()
            local root = PLAYER.Character and PLAYER.Character:FindFirstChild("HumanoidRootPart")
            if st and root and (root.Position - st.Position).Magnitude > 3 then
                W.snaps = (W.snaps or 0) + 1
                root.CFrame = CFrame.new(st.Position + Vector3.new(0, 1.5, 0))
            end
            task.wait(0.1)
        end
    end)
    W.standUp = function()
        for _, st in ipairs(W.seats) do if st:GetAttribute("Occupant") == 471277440 then st:SetAttribute("Occupant", nil) end end
        boost()
    end
    W.endEvent = function() W.standUp() folder.Parent = nil end
end
-- quests (read Nov 19, reply shape Nov 26): guild tasks come with ClanRequest("state") as { ok, data = { tasks } },
-- event quests with <Event>Action
-- ("state" / "claimQuest" / "claimBonus"). Auto Roll's pulls do not count for "pull" quests.
function setupQuests(W, o)
    o = o or {}
    local rem = GAME_SERVICES.ReplicatedStorage:FindFirstChild("Remotes")
    local cr = rem:FindFirstChild("ClanRequest") or mkp("RemoteFunction", "ClanRequest", rem)
    W.clanReq = cr
    local prev = rawget(cr, "_p")._invoke
    W.tasks = o.tasks or {}
    W.quests = o.quests or {}
    W.bonusReady, W.claims, W.bonusClaims, W.leverPulls = o.bonusReady or false, {}, 0, 0
    cr._invoke = function(action, ...)
        if action == "state" then return { ok = true, data = { loaded = true, inClan = true, tasks = { list = W.tasks, done = 0 } } } end
        if prev then return prev(action, ...) end
        return { ok = false }
    end
    local act = mkp("RemoteFunction", "ThanksgivingAction", rem)
    act._invoke = function(action, id)
        if action == "state" then return { live = true, quests = W.quests, bonusReady = W.bonusReady, bonus = false } end
        if action == "claimQuest" then
            for _, q in ipairs(W.quests) do
                if q.id == id and q.done and not q.claimed then q.claimed = true W.claims[#W.claims + 1] = id return { ok = true, text = "Claimed!" } end
            end
            return { ok = false, text = "Nothing to claim" }
        end
        if action == "claimBonus" and W.bonusReady then W.bonusReady = false W.bonusClaims = W.bonusClaims + 1 return { ok = true } end
        return { ok = false }
    end
    local old = mkp("RemoteFunction", "HalloweenAction", rem)
    old._invoke = function(action)
        if action == "state" then return { live = false, quests = { { id = "x", kind = "pull", goal = 9, progress = 0, done = true, claimed = false } } } end
        W.oldTouched = true
        return { ok = false }
    end
    W.askEv = mkp("RemoteEvent", "RollConfirmAsk", rem)
    local function bump(kind)
        for _, list in ipairs({ W.tasks, W.quests }) do
            for _, q in ipairs(list) do
                if q.kind == kind and not q.done then
                    q.progress = q.progress + 1
                    if q.progress >= q.goal then q.done = true end
                end
            end
        end
    end
    W.questBump = bump
    W.leverPrompt._server = function()
        W.leverFired = true
        W.leverPulls = W.leverPulls + 1
        local onPad = W.rolled:FindFirstChildWhichIsA("Model")
        if o.ask and onPad then W.askEv.OnClientEvent:Fire(onPad.Name, "upgrade") return end
        if not W.autoOn then bump("pull") end
        local nm = table.remove(W.queue, 1) or "CookieButter"
        W.roll(nm)
    end
end
function setupPets(W, o)
    o = o or {}
    local rs = game:GetService("ReplicatedStorage")
    local mods = rs:FindFirstChild("Modules") or mkp("Folder", "Modules", rs)
    local pi = mkp("ModuleScript", "PetInfo", mods)
    pi._module = PET_INFO
    W.pen = mkp("Folder", "PetMeadowSpawns", rs)
    W.pen:SetAttribute("Wishes", JSON.enc(o.wishes or {}))
    W.petRemote = mkp("RemoteFunction", "PetRequest", rs:FindFirstChild("Remotes"))
    W.pd = { pets = o.pets or {}, teams = o.teams or {}, equipped = o.equipped or {}, maxOwned = o.maxOwned or 60, slots = o.slots or 5,
        teamsMax = 6, discovered = {}, arriving = {} }
    W.teamAttrs = o.teamAttrs or {}
    W.adopts, W.wishCalls, W.teamCalls = {}, {}, {}
    W.petLastEquip = -100
    local function push()
        W.player:SetAttribute("PetsData", JSON.enc(W.pd))
    end
    -- the adopt card and the naming window (MainGui.PetAdoptGui / PetNameGui, PetHandler.Naming)
    if o.naming ~= false then
        local pgui = W.player:FindFirstChild("PlayerGui")
        local mg = pgui:FindFirstChild("MainGui") or mkp("ScreenGui", "MainGui", pgui, { Enabled = true })
        W.adoptGui = mkp("Frame", "PetAdoptGui", mg, { Visible = false })
        W.nameGui = mkp("Frame", "PetNameGui", mg, { Visible = false })
        mkp("UIScale", "UIScale", W.nameGui)
        local box = mkp("Frame", "BoxFrame", W.nameGui)
        W.nameBox = mkp("TextBox", "NameBox", box)
        W.nameLater = mkp("TextButton", "LaterButton", W.nameGui)
        W.nameOpens, W.nameCloses = 0, 0
        W.nameOpen = function(id)
            W.nameFor, W.nameOpens = id, W.nameOpens + 1
            W.nameGui.Visible = true
            W.nameBox:CaptureFocus()
        end
        local ps = W.player:FindFirstChild("PlayerScripts") or mkp("Folder", "PlayerScripts", W.player)
        local ls = ps:FindFirstChild("LocalScript") or mkp("LocalScript", "LocalScript", ps)
        local ph = mkp("ModuleScript", "PetHandler", ls)
        local nmod = mkp("ModuleScript", "Naming", ph)
        nmod._module = { close = function()
            W.nameFor, W.nameCloses = nil, W.nameCloses + 1
            W.nameBox:ReleaseFocus()
            W.nameGui.Visible = false
        end, open = W.nameOpen }
        if o.namingNoRequire then nmod._module = nil end
    end
    W.petTeamName = function()
        local eq = {}
        for _, id in ipairs(W.pd.equipped) do eq[id] = true end
        for _, t in ipairs(W.pd.teams) do
            local same = #t.pets == #W.pd.equipped
            for _, id in ipairs(t.pets) do if not eq[id] then same = false end end
            if same then return t.name end
        end
    end
    local function applyAttrs()
        local nm = W.petTeamName() or ""
        local a = W.teamAttrs[nm] or {}
        for _, k in ipairs({ "PetWaxSpeed", "PetLongWax", "PetGlazeBonus", "PetIncomeMult" }) do W.player:SetAttribute(k, a[k] or 0) end
        -- social pets reach your stats 1-2 s later (measured on the real server)
        task.delay(W.socialLag or 1.5, function()
            if (W.petTeamName() or "") == nm then W.player:SetAttribute("PetSocialWax", a.PetSocialWax or 0) end
        end)
    end
    push()
    applyAttrs()
    W.player:SetAttribute("PetWishCredits", o.credits or 0)
    W.nextPet = 300
    W.addSpawn = function(pet, variant, life)
        W.nextPet = W.nextPet + 1
        local c = mkp("Configuration", tostring(W.nextPet), W.pen)
        c:SetAttribute("Pet", pet)
        c:SetAttribute("Variant", variant or "")
        c:SetAttribute("ExpiresAt", SERVER_T0 + CLOCK + (life or 240))
        return c
    end
    W.petRemote._invoke = function(action, arg)
        local t = SERVER_T0 + CLOCK
        if action == "adopt" then
            W.adopts[#W.adopts + 1] = arg
            local sp = W.pen:FindFirstChild(tostring(arg))
            if not sp then return { ok = false, reason = "That pet already left the pen" } end
            if sp:GetAttribute("A_471277440") then return { ok = false, reason = "You already adopted this one!" } end
            local info = PET_INFO.Pets[sp:GetAttribute("Pet")]
            if #W.pd.pets >= W.pd.maxOwned then return { ok = false, reason = "Your pets are full", bagFull = true } end
            if W.cash < info.price then return { ok = false, reason = "Not enough money" } end
            W.cash = W.cash - info.price
            W.player:SetAttribute("BoardValueMoney", W.cash)
            sp:SetAttribute("A_471277440", true)
            local pet = { id = tostring(500 + #W.adopts), name = sp:GetAttribute("Pet"), variant = sp:GetAttribute("Variant"), gender = "F", ageSeconds = 0 }
            table.insert(W.pd.pets, pet)
            push()
            if W.nameGui then
                W.adoptGui.Visible = true
                task.delay(2.6, function()
                    W.adoptGui.Visible = false
                    task.delay(0.25, function() W.nameOpen(pet.id) end)
                end)
            end
            return { ok = true, pet = pet }
        elseif action == "wish" or action == "wishCredit" then
            W.wishCalls[#W.wishCalls + 1] = { action, arg, CLOCK }
            local w = JSON.dec(W.pen:GetAttribute("Wishes") or "{}") or {}
            local st = JSON.dec(W.pen:GetAttribute("WishStacks") or "{}") or {}
            local stacked = false
            if type(w[arg]) == "number" and w[arg] > t then
                -- the real game (Nov 22): wishing again stacks it, up to 5, timer back to 20 min
                if W.noStacks or (st[arg] or 1) >= 5 then
                    return { ok = false, reason = ("The %s wish is already running (%d min left). Pick another pet!"):format(arg, math.ceil((w[arg] - t) / 60)) }
                end
                stacked = true
            end
            if action == "wishCredit" then
                local c = W.player:GetAttribute("PetWishCredits") or 0
                if c <= 0 then return { ok = false, reason = "No free wishes" } end
                W.player:SetAttribute("PetWishCredits", c - 1)
            else
                local price = PET_INFO.wishPrice(arg, stacked and ((st[arg] or 1) + 1) or 1)
                if W.cash < price then return { ok = false, reason = "Not enough money" } end
                W.cash = W.cash - price
                W.player:SetAttribute("BoardValueMoney", W.cash)
            end
            w[arg] = t + 1200
            st[arg] = stacked and ((st[arg] or 1) + 1) or 1
            W.pen:SetAttribute("Wishes", JSON.enc(w))
            W.pen:SetAttribute("WishStacks", JSON.enc(st))
            return { ok = true }
        elseif action == "equip" or action == "unequip" then
            W.equipCalls = (W.equipCalls or 0) + 1
            local id = tostring(arg)
            local has = false
            for _, p in ipairs(W.pd.pets) do if p.id == id then has = true end end
            if not has then return { ok = false, reason = "No such pet" } end
            local at = table.find(W.pd.equipped, id)
            if action == "equip" then
                if at then return { ok = true } end
                if #W.pd.equipped >= W.pd.slots then return { ok = false, reason = "All slots are full" } end
                table.insert(W.pd.equipped, id)
            elseif at then table.remove(W.pd.equipped, at) end
            push() applyAttrs()
            return { ok = true }
        elseif action == "teamSave" then
            local t = W.pd.teams[arg]
            if not t then return { ok = false } end
            t.pets = {} for i, id in ipairs(W.pd.equipped) do t.pets[i] = id end
            push()
            return { ok = true }
        elseif action == "teamNew" then
            if #W.pd.teams >= W.pd.teamsMax then return { ok = false, reason = "Too many teams" } end
            local t = { name = "Team " .. (#W.pd.teams + 1), pets = {} }
            for i, id in ipairs(W.pd.equipped) do t.pets[i] = id end
            table.insert(W.pd.teams, t)
            push()
            return { ok = true, index = #W.pd.teams, text = "Saved " .. t.name .. "!" }
        elseif action == "teamRename" then
            local t = W.pd.teams[arg.index]
            if not t then return { ok = false } end
            t.name = arg.name push()
            return { ok = true }
        elseif action == "fuse" then
            W.fuseCalls = W.fuseCalls or {}
            table.insert(W.fuseCalls, arg)
            local ids = arg and arg.ids or {}
            local need = PET_INFO.fuseNeed(W.player, "")
            if #ids ~= need then return { ok = false, reason = ("Pick %d of the same pet"):format(need) } end
            local name, idx, var = nil, {}, nil
            for _, id in ipairs(ids) do
                local found
                for i, p in ipairs(W.pd.pets) do if p.id == tostring(id) then found = i end end
                if not found then return { ok = false, reason = "missing pet" } end
                local p = W.pd.pets[found]
                if p.variant == "Huge" then return { ok = false, reason = "Huge pets cannot be fused" } end
                if (name and p.name ~= name) or (var and p.variant ~= var) then return { ok = false, reason = "Pick the same pet" } end
                var = p.variant
                if table.find(W.pd.equipped, p.id) then return { ok = false, reason = "Unequip it first" } end
                name = p.name
                idx[#idx + 1] = found
            end
            table.sort(idx, function(a, b) return a > b end)
            for _, i in ipairs(idx) do table.remove(W.pd.pets, i) end
            for _, t in ipairs(W.pd.teams) do
                for i = #t.pets, 1, -1 do if table.find(ids, t.pets[i]) then table.remove(t.pets, i) end end
            end
            W.nextPetId = (W.nextPetId or 900) + 1
            local big = { id = tostring(W.nextPetId), name = name, variant = var == "Big" and "Huge" or "Big", gender = "M", ageSeconds = 0 }
            table.insert(W.pd.pets, big)
            push()
            return { ok = true, id = big.id }
        elseif action == "teamEquip" then
            W.teamCalls[#W.teamCalls + 1] = { arg, CLOCK }
            if CLOCK - W.petLastEquip < 1 then return { ok = false } end -- about one switch a second
            local tm = W.pd.teams[arg]
            if not tm then return { ok = false, reason = "No such team" } end
            W.petLastEquip = CLOCK
            W.pd.equipped = {}
            for i, id in ipairs(tm.pets) do W.pd.equipped[i] = id end
            push()
            applyAttrs()
            return { ok = true, text = tm.name .. " equipped!" }
        end
        return { ok = false }
    end
    W.othersWish = function(pet, secs)
        local w = JSON.dec(W.pen:GetAttribute("Wishes") or "{}") or {}
        w[pet] = SERVER_T0 + CLOCK + (secs or 1200)
        W.pen:SetAttribute("Wishes", JSON.enc(w))
    end
    return W
end

-- game:HttpGet, as an executor gives it (a test sets HTTP_GET; otherwise it fails like a blocked request)
function METHODS.HttpGet(_, url)
    HTTP_GETS = (HTTP_GETS or 0) + 1
    if HTTP_GET then return HTTP_GET(url) end
    error("HttpGet failed")
end
