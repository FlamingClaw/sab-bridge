-- Offline tests for sab-farm/team.lua (the multi-account module). Run: texlua teamtests.lua [test]
-- A small stand-in for the Roblox side: instances with children/attributes, remotes that record
-- their calls, an in-memory executor workspace, a clock that task.wait moves on.
local FILE = os.getenv("SAB_TEAM") or "/home/claude/sab-farm/team.lua"
local only = arg and arg[1]

CLOCK, TIME = 1000, 1795713000
os.clock = function() return CLOCK end
local realtime = os.time
os.time = function(t) if t then return realtime(t) end return TIME end

CALLS, PRESSED, FS, PROMPTS = {}, {}, {}, {}
local Inst = {}
local function sigNew(name) return { _name = name, _c = {}, Connect = function(self, f) self._c[#self._c + 1] = f return { Disconnect = function() end } end } end
Inst.__index = function(self, k)
  local m = rawget(Inst, k)
  if m ~= nil then return m end
  local p = rawget(self, "_props")
  if p[k] ~= nil then return p[k] end
  for _, ch in ipairs(rawget(self, "_kids")) do if ch._props.Name == k then return ch end end
  return nil
end
Inst.__newindex = function(self, k, v) rawget(self, "_props")[k] = v end
function new(class, name, parent, props)
  local o = setmetatable({ _props = { ClassName = class, Name = name }, _kids = {}, _attrs = {}, _asig = {} }, Inst)
  for k, v in pairs(props or {}) do o._props[k] = v end
  if class == "TextButton" then o._props.Activated = sigNew("Activated") o._props.MouseButton1Click = sigNew("MouseButton1Click") end
  if class == "RemoteEvent" then o._props.OnClientEvent = sigNew("OnClientEvent") end
  if parent then o._props.Parent = parent parent._kids[#parent._kids + 1] = o end
  return o
end
function Inst.FindFirstChild(self, n, rec)
  for _, c in ipairs(self._kids) do if c._props.Name == n then return c end end
  if rec then for _, c in ipairs(self._kids) do local f = c:FindFirstChild(n, true) if f then return f end end end
  return nil
end
function Inst.WaitForChild(self, n) return self:FindFirstChild(n) end
function Inst.GetChildren(self) local t = {} for i, c in ipairs(self._kids) do t[i] = c end return t end
function Inst.GetDescendants(self) local t = {} for _, c in ipairs(self._kids) do t[#t + 1] = c for _, d in ipairs(c:GetDescendants()) do t[#t + 1] = d end end return t end
function Inst.GetAttribute(self, k) return self._attrs[k] end
function Inst.SetAttribute(self, k, v)
  local old = self._attrs[k]
  self._attrs[k] = v
  local sg = self._asig[k]
  if sg and old ~= v then for _, f in ipairs(sg._c) do f() end end
end
function Inst.GetAttributeChangedSignal(self, k) self._asig[k] = self._asig[k] or sigNew(k) return self._asig[k] end
function Inst.IsA(self, c)
  local cl = self._props.ClassName
  if cl == c then return true end
  if c == "GuiObject" then return cl == "Frame" or cl == "TextButton" or cl == "TextLabel" end
  if c == "BasePart" then return cl == "Part" end
  return false
end
function Inst.FindFirstChildOfClass(self, c) for _, ch in ipairs(self._kids) do if ch._props.ClassName == c then return ch end end return nil end
function Inst.FindFirstChildWhichIsA(self, c) for _, ch in ipairs(self._kids) do if ch:IsA(c) then return ch end end return nil end
function Inst.InvokeServer(self, ...) CALLS[#CALLS + 1] = { name = self._props.Name, args = { ... } } local f = self._props._invoke if f then return f(...) end return nil end
function Inst.FireServer(self, ...) CALLS[#CALLS + 1] = { name = self._props.Name, args = { ... }, fire = true } local f = self._props._fire if f then return f(...) end end
function Inst.GetService(self, n) return SERVICES[n] end
function Inst.Destroy(self) self._props.Parent = nil end
function Inst.GetServerTimeNow() return TIME end

local VM = {}
VM.__index = VM
local function V(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, VM) end
VM.__add = function(a, b) return V(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
VM.__sub = function(a, b) return V(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
Vector3 = { new = V }
local CFM = {}
CFM.__index = CFM
CFM.__mul = function(a, b) return setmetatable({ Position = a.Position }, CFM) end
CFrame = { new = function(x, y, z) return setmetatable({ Position = type(x) == "table" and x or V(x, y, z) }, CFM) end }
UDim2 = { new = function() return {} end }

-- the executor
function getgenv() return GENV end
function listfiles(dir) local t = {} for p in pairs(FS) do if p:sub(1, #dir + 1) == dir .. "/" and not p:sub(#dir + 2):find("/") then t[#t + 1] = p end end table.sort(t) return t end
function readfile(p) if FS[p] == nil then error("no file " .. p) end return FS[p] end
function writefile(p, b) FS[p] = b end
function makefolder() end
function firesignal(sig) PRESSED[#PRESSED + 1] = sig and sig._name or "nil" if sig and sig._c then for _, f in ipairs(sig._c) do f() end end end
getconnections = nil
function fireproximityprompt(p) PROMPTS[#PROMPTS + 1] = p._props.Name local f = p._props._on if f then f() end end
function require(m) return m._props._mod end
WAITS = 0
task = {
  wait = function(n)
    WAITS = WAITS + 1
    if WAITS > 3000 then error("stand-in: waited too long") end
    CLOCK = CLOCK + (n or 0.03) TIME = TIME + math.floor(n or 0) return n
  end,
  spawn = function(f, ...) SPAWNED[#SPAWNED + 1] = { f = f, a = { ... } } end,
  delay = function(n, f) end,
}

local HttpService = {}
local function jdecode(str)
  local i = 1
  local function ws() i = str:find("[^ \t\r\n]", i) or (#str + 1) end
  local val
  local function strv()
    local j, out = i + 1, {}
    while true do
      local c = str:sub(j, j)
      if c == '"' then i = j + 1 return table.concat(out) end
      if c == "\\" then j = j + 1 c = str:sub(j, j) end
      out[#out + 1] = c
      j = j + 1
    end
  end
  function val()
    ws()
    local c = str:sub(i, i)
    if c == "{" then
      local t = {} i = i + 1 ws()
      if str:sub(i, i) == "}" then i = i + 1 return t end
      while true do ws() local k = strv() ws() i = i + 1 t[k] = val() ws() local d = str:sub(i, i) i = i + 1 if d == "}" then return t end end
    elseif c == "[" then
      local t = {} i = i + 1 ws()
      if str:sub(i, i) == "]" then i = i + 1 return t end
      while true do t[#t + 1] = val() ws() local d = str:sub(i, i) i = i + 1 if d == "]" then return t end end
    elseif c == '"' then return strv()
    elseif str:sub(i, i + 3) == "true" then i = i + 4 return true
    elseif str:sub(i, i + 4) == "false" then i = i + 5 return false
    elseif str:sub(i, i + 3) == "null" then i = i + 4 return nil
    else local n = str:match("^-?[%d%.eE+-]+", i) i = i + #n return tonumber(n) end
  end
  return val()
end
function HttpService.JSONDecode(_, s) return jdecode(s) end
function HttpService.JSONEncode() return "{}" end

-- one world per test
local SI = {
  SushiButter = { rarity = "Dotonbori", price = 1e18 },
  RamenButter = { rarity = "Dotonbori", price = 5e17 },
  ApplePieButter = { rarity = "Picnic", price = 4e16 },
  CookieButter = { rarity = "Common", price = 100 },
  MangoButter = { rarity = "Sugar Rush", price = 1e12 },
  PecanPieButter = { rarity = "Limited", price = 0 },
}
local function world(o)
  o = o or {}
  CALLS, PRESSED, FS, PROMPTS, SPAWNED, WAITS = {}, {}, {}, {}, {}, 0
  CLOCK, TIME = 1000, 1795713000
  GENV = {}
  local W = { o = o }
  local game = new("DataModel", "game")
  local Players = new("Players", "Players", game)
  local RS = new("ReplicatedStorage", "ReplicatedStorage", game)
  local WS = new("Workspace", "Workspace", game)
  SERVICES = { Players = Players, ReplicatedStorage = RS, HttpService = HttpService, Workspace = WS }
  _G.game = game
  workspace = WS
  local mods = new("Folder", "Modules", RS)
  new("ModuleScript", "SquishyInfo", mods)._mod = SI
  new("ModuleScript", "WaxPrices", mods)._mod = { 1, 2, 3 }
  new("ModuleScript", "PlotInfo", mods)._mod = { stationsPerFloor = 6, floors = {} }
  new("ModuleScript", "StackSlots", mods)._mod = { getNextPack = function() return nil end }
  local rem = new("Folder", "Remotes", RS)
  W.clan = new("RemoteFunction", "ClanRequest", rem)
  W.tasks = o.tasks or {}
  W.points = o.points or 0
  W.shop = o.shop
  W.clan._invoke = function(a, b)
    if a == "state" then
      if o.noGuild then return { ok = true, data = { loaded = true, inClan = false, invites = o.invites } } end
      return { ok = true, data = { loaded = true, inClan = true, points = W.points, shop = W.shop,
        clan = { name = "TALK", tag = "BAT", level = 16, id = "7b54abbe6303" }, tasks = { list = W.tasks, done = 0, resetsAt = o.resetsAt or (TIME + 6 * 3600) } } }
    end
    if a == "buy" then W.bought = b return { ok = true, text = "Bought!" } end
    if a == "respond" then W.responded = (W.responded or "") .. tostring(b) .. ";" return { ok = true } end
    return { ok = false }
  end
  W.pass = o.pass
  new("RemoteFunction", "ThanksgivingAction", rem)._invoke = function(a, rank)
    local P = W.pass
    if not P then return { live = false, quests = {} } end
    if a == "state" then
      local cl = {} for _, r in ipairs(P.claimed or {}) do cl[r] = true end
      return { live = true, rank = P.rank, points = P.points or 0, claimed = { free = cl }, quests = {} }
    end
    if a == "claim" then
      P.claimed = P.claimed or {}
      P.claimed[#P.claimed + 1] = rank
      W.claims = (W.claims or "") .. tostring(rank) .. ";"
      if rank == 20 then W.me:SetAttribute("SquishyEquipped", P.reward or "PecanPieButter") end
      return { ok = true }
    end
    if a == "claimAll" then W.claimAll = true return { ok = true } end
  end
  new("RemoteEvent", "LeaveSeat", rem)
  new("RemoteEvent", "GiveSquishy", rem)
  new("RemoteFunction", "ClaimDaily", rem)
  new("RemoteFunction", "ClaimOfflineEarnings", rem)
  local me = new("Player", o.me or "FlamedYou2", Players)
  Players._props.LocalPlayer = me
  me:SetAttribute("WaxStations", o.stations or 24)
  me:SetAttribute("ThanksgivingReady", o.ready or 0)
  me:SetAttribute("SquishyEquipped", o.held)
  me:SetAttribute("WaxingCount", o.waxing or 0)
  local pg = new("PlayerGui", "PlayerGui", me)
  new("ScreenGui", "MainGui", pg)
  local char = new("Model", "Character", nil)
  new("Part", "HumanoidRootPart", char, { CFrame = CFrame.new(0, 0, 0), Position = V(0, 0, 0) })
  new("Humanoid", "Humanoid", char, { Sit = o.seated or false })
  me._props.Character = char
  new("NumberValue", "MoneyValue", me, { Value = o.cash or 1e20 })
  W.me, W.pg, W.rem, W.RS, W.Players = me, pg, rem, RS, Players
  -- my plot: stations (busy ones), the pad, the lever
  local plot = new("Model", "Plot", WS)
  local ws = new("Folder", "WaxStations", plot)
  for i = 1, (o.busy or 0) do new("Model", tostring(i), ws):SetAttribute("HasSquishy", true) end
  local holder = new("Part", "RolledSquishyPlaceHolder", plot, { Position = V(5, 0, 5) })
  local att = new("Attachment", "BuyPromptAttachment", holder)
  W.buyPrompt = new("ProximityPrompt", "BuyPrompt", att, { Enabled = true })
  local rolled = new("Model", "RolledSquishy", plot)
  if o.pad then new("Model", o.pad, rolled) end
  W.buyPrompt._on = function()
    local c = rolled:GetChildren()[1]
    if c then me:SetAttribute("SquishyEquipped", c._props.Name) c._props.Parent = nil rolled._kids = {} end
  end
  local lever = new("Model", "Lever", plot)
  local wheel = new("Part", "Wheel", lever, { CFrame = CFrame.new(9, 0, 9), Position = V(9, 0, 9) })
  W.leverPrompt = new("ProximityPrompt", "LeverPrompt", wheel, { Enabled = true })
  W.pulls = 0
  W.leverPrompt._on = function() W.pulls = W.pulls + 1 end
  -- CHURN, as much of it as the module reads
  W.CFG = { Pets = {}, Targets = {}, Best = 0, NoWax = false, AutoIndex = true, Campfire = o.campfire or false, HelpGuild = false }
  W.SAB = {
    S = { alive = true, running = true, plot = plot, reason = "" },
    CFG = W.CFG,
    CF = { nextAt = 0 },
    IX = { fetch = function() end, disc = {}, scanWax = function() end, waxing = {}, compute = function() end, sync = function() end },
    QX = { lever = function() return W.leverPrompt, wheel end },
    PX = { data = function() return o.myPets or { pets = {}, maxOwned = 60 } end, info = function() return { Pets = {} } end,
      call = function() return { ok = false } end, nice = function(n, v) return (v or "") .. " " .. n end },
    FU = { needFor = function() return 3 end, goal = function(n) return o.goals and o.goals[n] or nil end,
      dream = function() return o.dream or {} end, score = function() return 0 end },
    TM = {},
    logAll = {},
  }
  GENV.SAB = W.SAB
  -- the other accounts here: a status file each, and a Player with a Give prompt
  for _, p in ipairs(o.peers or {}) do
    local pl = new("Player", p.name, Players)
    local c = new("Model", "Character", nil)
    local hrp = new("Part", "HumanoidRootPart", c, { CFrame = CFrame.new(1, 0, 1), Position = V(1, 0, 1) })
    local gp = new("ProximityPrompt", "GivePrompt", hrp, { Enabled = true })
    gp._on = function()
      if p.refuse then return end
      W.givenTo = W.givenTo or {}
      W.givenTo[#W.givenTo + 1] = p.name .. ":" .. tostring(me:GetAttribute("SquishyEquipped"))
      me:SetAttribute("SquishyEquipped", nil)
    end
    pl._props.Character = c
    if p.petsJson then pl:SetAttribute("PetsData", p.petsJson) end
    local L = { "t=" .. TIME, "role=" .. (p.role or "alt"), "job=", "free=" .. (p.free or 0), "stations=" .. (p.stations or 24),
      "holding=" .. (p.holding or ""), "cash=" .. (p.cash or 1e20), "upmax=" .. tostring(p.upmax ~= false), "trading=false", "want=",
      "plan=" .. (p.plan or ""), "goal=" .. (p.goal or ""), "pets=" .. (p.pets or 0), "petMax=" .. (p.petMax or 60),
      "gid=" .. (p.gid or ""), "graw=" .. (p.graw or "") }
    FS["SAB/team/" .. p.name .. ".txt"] = table.concat(L, "\n")
  end
  game._props.JobId = ""
  -- load the module
  local chunk, err = loadfile(FILE)
  assert(chunk, err)
  W.T = chunk()
  return W
end

-- tests
local R = { pass = 0, fail = 0 }
local function expect(c, msg) if c then R.pass = R.pass + 1 else R.fail = R.fail + 1 print("  FAIL: " .. msg) end end
local function q(id, kind, goal, prog, desc) return { id = id, kind = kind, goal = goal, progress = prog or 0, done = (prog or 0) >= goal, desc = desc, text = id } end
local function called(name, a1) for _, c in ipairs(CALLS) do if c.name == name and (a1 == nil or c.args[1] == a1) then return true end end return false end
local function logHas(W, s) for _, l in ipairs(W.T.log) do if l:find(s, 1, true) then return true end end return false end
local S = {}

S.clan_state_shape = function()
  local W = world({ tasks = { q("giveTo3", "giveTo", 3, 1, "Give butters to 3 different players"), q("rare1", "rare", 1, 0, "Stack a Picnic butter or rarer"),
    q("giveRare", "give", 1, 0, "Give someone a Sugar Rush butter or rarer"), q("give1", "give", 1, 0, "Hold a butter and Give it to another player"),
    q("help3", "help", 2, 2, "Help 2 waxes"), q("pull50", "pull", 10, 4, "Pull the lever 10 times") }, points = 38 })
  local Cn = W.T.refreshClan()
  expect(Cn.inClan == true, "a member is seen as one")
  expect(Cn.name == "TALK [BAT] lv16", "the guild's name (" .. tostring(Cn.name) .. ")")
  expect(Cn.n == 6 and Cn.done == 1 and Cn.open == 5, "6 quests, 1 done")
  expect(Cn.left.giveTo == 2 and Cn.left.pull == 6, "what is left of each kind")
  expect(Cn.left.give == 1 and Cn.left.giveRare == 1 and Cn.giveRar == "Sugar Rush", "the plain give and the rare give are counted apart")
  expect(Cn.need == true, "a stack/rare quest asks for waxing")
  expect(Cn.points == 38, "the points")
  -- the other order of the two give quests gives the same
  W.tasks[3], W.tasks[4] = W.tasks[4], W.tasks[3]
  Cn = W.T.refreshClan()
  expect(Cn.left.give == 1 and Cn.left.giveRare == 1, "same either order")
end

S.clan_not_member = function()
  local W = world({ noGuild = true })
  local Cn = W.T.refreshClan()
  expect(Cn.inClan == false and Cn.n == 0, "not in a guild: nothing open")
  W.T.altTick = nil
  local ok = W.T.guildTick()
  expect(ok == false, "no guild work")
  expect(W.CFG.HelpGuild == false, "HelpGuild untouched")
end

S.clan_failed_call_keeps = function()
  local W = world({ tasks = { q("pull50", "pull", 10, 0) } })
  W.T.refreshClan()
  W.clan._invoke = function() error("server busy") end
  local Cn = W.T.refreshClan()
  expect(Cn.inClan and Cn.left.pull == 10, "a failed call keeps what was known")
end

S.status_file = function()
  local W = world({ tasks = { q("pull50", "pull", 10, 0) }, points = 77 })
  W.T.refreshClan()
  -- the loop writes it; writeMe is local: run one loop round
  local loop = SPAWNED[#SPAWNED].f
  W.T.alive = true
  -- run one round only: stop after the first wait
  local tw = task.wait
  task.wait = function(n) W.T.alive = false return tw(n) end
  pcall(loop)
  task.wait = tw
  local body = FS["SAB/team/FlamedYou2.txt"] or ""
  if os.getenv("DBG") then for _, l in ipairs(W.T.log) do print("LOG", l) end for k in pairs(FS) do print("FS", k) end end
  expect(body:find("guild=0/1", 1, true) ~= nil, "guild progress in the status file")
  expect(body:find("gname=TALK [BAT] lv16", 1, true) ~= nil, "guild name in the status file")
  expect(body:find("gpts=77", 1, true) ~= nil, "guild points in the status file")
end

S.give_sushi_to_alt_with_room = function()
  local W = world({ held = "SushiButter", tasks = { q("giveTo3", "giveTo", 3, 0) },
    peers = { { name = "o_oFlame3", role = "main", free = 24 }, { name = "PINKYSAYSG", free = 0 }, { name = "Lightning_God121", free = 5 } } })
  local did = W.T.guildTick()
  expect(did == true, "it did something")
  expect(W.givenTo and W.givenTo[1] == "Lightning_God121:SushiButter", "the Sushi went to the alt with a free station (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  expect(W.T.g.given["Lightning_God121"] == W.T.clan.resetsAt, "remembered until the reset")
  -- the next Sushi: Lightning had one already, PINKY has no room, the main does not wax: kept
  W.me:SetAttribute("SquishyEquipped", "SushiButter")
  CLOCK = CLOCK + 60
  W.T.feed.globalWait = 0
  did = W.T.guildTick()
  expect(not did and #W.givenTo == 1, "no second Sushi to someone already given or without room")
end

S.give_junk_to_poorest = function()
  local W = world({ held = "CookieButter", tasks = { q("give1", "give", 1, 0, "Hold a butter and Give it to another player") },
    peers = { { name = "o_oFlame3", role = "main", free = 24, cash = 1 }, { name = "PINKYSAYSG", cash = 5e10 }, { name = "trashgame6o9", cash = 3e9 } } })
  W.T.guildTick()
  expect(W.givenTo and W.givenTo[1] == "trashgame6o9:CookieButter", "junk goes to the poorest alt, not the main (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
end

S.give_rare_only = function()
  local W = world({ held = "CookieButter", tasks = { q("giveRare", "give", 1, 0, "Give someone a Sugar Rush butter or rarer") },
    peers = { { name = "PINKYSAYSG", free = 3 } } })
  local did = W.T.guildTick()
  expect(not did and not W.givenTo, "a Common is not given for the rare quest")
  W.me:SetAttribute("SquishyEquipped", "MangoButter")
  did = W.T.guildTick()
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:MangoButter", "a Sugar Rush one is")
end

S.give_never_limited = function()
  local W = world({ held = "PecanPieButter", tasks = { q("give1", "give", 1, 0, "Hold a butter and Give it to another player") },
    peers = { { name = "PINKYSAYSG", free = 3 } } })
  local did = W.T.guildTick()
  expect(not did and not W.givenTo, "a Limited is never passed on for a quest")
end

S.give_idle_then_buy = function()
  local W = world({ pad = "CookieButter", tasks = { q("giveTo3", "giveTo", 3, 0) }, peers = { { name = "PINKYSAYSG", free = 3 } } })
  local did = W.T.guildTick()
  expect(not did and #PROMPTS == 0, "first it waits for a butter to pass on")
  CLOCK = CLOCK + 301
  did = W.T.guildTick()
  expect(did and PROMPTS[1] == "BuyPrompt" and W.me:GetAttribute("SquishyEquipped") == "CookieButter", "after 5 min it buys the pad's butter")
  CLOCK = CLOCK + 5
  did = W.T.guildTick()
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:CookieButter", "and gives it")
end

S.buy_quest_short_cash = function()
  local W = world({ pad = "SushiButter", cash = 1.5e18, tasks = { q("buy20", "buy", 5, 0) }, peers = {} })
  local did = W.T.guildTick()
  expect(did and not called("never"), "it acted")
  expect(PROMPTS[1] ~= "BuyPrompt", "a butter it cannot pay twice over is not bought (" .. tostring(PROMPTS[1]) .. ")")
  expect(W.pulls == 1, "it rolls the lever instead")
end

S.shop_alt_wax = function()
  local W = world({ waxing = 4, points = 420, tasks = { q("pull50", "pull", 10, 0) },
    shop = { daily = { { id = "d_finish", kind = "finish", price = 120 }, { id = "d_wax15", kind = "perk", perk = "wax", minutes = 15, price = 300 } },
      list = { { id = "cash1", kind = "income", price = 60 }, { id = "xp300", kind = "xp", price = 200 } } } })
  W.T.refreshClan()
  W.T.guildShop()
  expect(W.bought == "d_wax15", "Speedy Wax while 4 waxes run (" .. tostring(W.bought) .. ")")
  W.bought = nil
  CLOCK = CLOCK + 100
  W.T.guildShop()
  expect(W.bought == nil, "not again while it lasts, and no Guild XP under 300 left over")
  expect(not called("ClanRequest", "refresh"), "never the paid Refresh")
end

S.shop_alt_xp_and_never_finish = function()
  local W = world({ waxing = 0, points = 900, tasks = {},
    shop = { daily = { { id = "d_finish", kind = "finish", price = 120 }, { id = "d_xp600", kind = "xp", price = 350 } }, list = { { id = "waxParty", kind = "perk", perk = "wax", price = 900, party = true, exclusive = true } } } })
  W.T.refreshClan()
  W.T.guildShop()
  expect(W.bought == "d_xp600", "Guild XP with what is over 300 (" .. tostring(W.bought) .. ")")
  expect(not called("ClanRequest", "finish"), "no Free Finish (it would need the blocked wax-offer remote)")
end

S.shop_main_never = function()
  local W = world({ me = "o_oFlame3", waxing = 6, points = 5000, tasks = {},
    shop = { daily = { { id = "d_wax15", kind = "perk", perk = "wax", price = 300 }, { id = "d_xp600", kind = "xp", price = 350 } } } })
  W.T.refreshClan()
  W.T.guildShop()
  expect(W.bought == nil, "the main's points are left alone")
end

S.alt_tick_guild = function()
  local W = world({ campfire = true, seated = true, tasks = { q("pull50", "pull", 10, 0), q("stack10", "stack", 3, 0) }, resetsAt = TIME + 5 * 3600 })
  W.T.altTick()
  expect(W.CFG.HelpGuild == true, "an alt in a guild answers guildmates' calls")
  expect(W.CFG.Campfire == false, "a lever quest keeps it off the campfire")
  expect(W.CFG.Targets.cookie == nil, "5 h before the reset: no waxing of everything yet")
  TIME = TIME + 3 * 3600
  W.T.refreshClan()
  W.T.altTick()
  expect(W.CFG.Targets.cookie == true, "in the last 3 h a stack quest waxes everything")
end

S.alt_tick_no_guild = function()
  local W = world({ noGuild = true, campfire = false })
  W.CFG.HelpGuild = true
  W.T.altTick()
  expect(W.CFG.HelpGuild == false, "out of a guild: no guild calls")
  expect(W.CFG.Campfire == true, "back to the campfire with nothing open")
end

S.main_pull_off_campfire = function()
  local W = world({ me = "o_oFlame3", campfire = true, seated = true, tasks = { q("pull50", "pull", 10, 0) }, peers = { { name = "PINKYSAYSG", free = 0 } } })
  W.T.mainTick()
  expect(W.CFG.Campfire == false, "the main stays up for a guild lever quest")
  expect(W.T.mode == "guild quest: pulling the lever", "and says so (" .. tostring(W.T.mode) .. ")")
end

S.main_giveto_rotates = function()
  local W = world({ me = "o_oFlame3", held = "SushiButter", tasks = { q("giveTo3", "giveTo", 3, 1) },
    peers = { { name = "Lightning_God121", free = 10 }, { name = "PINKYSAYSG", free = 3 } } })
  W.T.refreshClan()
  W.T.g.given["Lightning_God121"] = W.T.clan.resetsAt
  W.T.mainTick()
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:SushiButter", "a different alt first while giveTo is open (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
end

S.main_feeds_most_free_otherwise = function()
  local W = world({ me = "o_oFlame3", held = "SushiButter", tasks = {},
    peers = { { name = "Lightning_God121", free = 10 }, { name = "PINKYSAYSG", free = 3 } } })
  W.T.refreshClan()
  W.T.g.given["Lightning_God121"] = W.T.clan.resetsAt
  W.T.mainTick()
  expect(W.givenTo and W.givenTo[1] == "Lightning_God121:SushiButter", "no giveTo quest: the most free stations as before")
end

S.popup_help_thanks = function()
  local W = world({})
  local g = new("ScreenGui", "HelpNoteGui", W.pg)
  local card = new("Frame", "Card", g, { Visible = true })
  local b = new("TextButton", "ThanksButton", card)
  b.Activated:Connect(function() card._props.Visible = false end)
  W.T.popupTick()
  expect(PRESSED[1] == "Activated", "the helpers' Thank button is pressed")
  expect(card.Visible == false, "and the card goes")
end

local function petsJ(list, teams) -- list of {id, name, variant}
  local out = {}
  for _, p in ipairs(list) do out[#out + 1] = ('{"id":"%s","name":"%s","variant":"%s"}'):format(p[1], p[2], p[3] or "") end
  local tm = {}
  for _, t in ipairs(teams or {}) do local ids = {} for _, id in ipairs(t) do ids[#ids + 1] = '"' .. id .. '"' end tm[#tm + 1] = '{"pets":[' .. table.concat(ids, ",") .. ']}' end
  return '{"pets":[' .. table.concat(out, ",") .. '],"teams":[' .. table.concat(tm, ",") .. '],"maxOwned":60}'
end
local function lastTrade() for i = #SPAWNED, 1, -1 do local a = SPAWNED[i].a[1] if type(a) == "table" and a.alt then return a end end end

S.pet_trade_fullest_first = function()
  local full = { { "1", "Goat" }, { "2", "Goat" } }
  for i = 3, 60 do full[#full + 1] = { tostring(i), "Rock" .. i } end
  local half = {}
  for i = 1, 5 do half[#half + 1] = { "h" .. i, "Goat" } end
  local W = world({ me = "o_oFlame3", dream = { Goat = true }, myPets = { pets = {}, maxOwned = 210 },
    peers = { { name = "FlamedYou2", plan = "Goat", pets = 5, petsJson = petsJ(half) },
              { name = "PINKYSAYSG", plan = "Goat", pets = 60, petMax = 60, petsJson = petsJ(full) } } })
  W.T.pet.nextAt = 0
  W.T.petTick()
  local t = lastTrade()
  expect(t and t.alt.name == "PINKYSAYSG", "the alt at its pet limit trades first, though the other has more spares (" .. tostring(t and t.alt.name) .. ")")
  expect(t and #t.give == 2, "its 2 spare Goats go")
end

S.pet_trade_biggest_otherwise = function()
  local a, b = {}, {}
  for i = 1, 2 do a[#a + 1] = { "a" .. i, "Goat" } end
  for i = 1, 5 do b[#b + 1] = { "b" .. i, "Goat" } end
  local W = world({ me = "o_oFlame3", dream = { Goat = true }, myPets = { pets = {}, maxOwned = 210 },
    peers = { { name = "FlamedYou2", plan = "Goat", pets = 40, petsJson = petsJ(a) }, { name = "PINKYSAYSG", plan = "Goat", pets = 20, petsJson = petsJ(b) } } })
  W.T.pet.nextAt = 0
  W.T.petTick()
  local t = lastTrade()
  expect(t and t.alt.name == "PINKYSAYSG", "nobody full: the biggest trade first")
end

S.pet_spare_bigs_off_plan_go_to_main = function()
  -- FlamedYou2's plan is Goat only; it holds a spare Big Eagle (a target: the main's plan) and a team Big Eagle
  local W = world({ me = "o_oFlame3", dream = { Eagle = true }, myPets = { pets = {}, maxOwned = 210 },
    peers = { { name = "FlamedYou2", plan = "Goat", goal = "Goat:0/2/0", pets = 3,
      petsJson = petsJ({ { "e1", "Eagle", "Big" }, { "e2", "Eagle", "Big" }, { "g1", "Goat", "Big" } }, { { "e2", "g1" } }) } } })
  W.T.pet.nextAt = 0
  W.T.petTick()
  local t = lastTrade()
  local ids = t and table.concat(t.give, ",") or ""
  expect(t and ids == "e1", "the spare Big Eagle (not its plan) goes to the main, the team one stays (" .. ids .. ")")
end

S.pet_team_never_traded = function()
  local W = world({ me = "o_oFlame3", dream = { Goat = true }, myPets = { pets = {}, maxOwned = 210 },
    peers = { { name = "FlamedYou2", plan = "Goat", pets = 2, petsJson = petsJ({ { "g1", "Goat" }, { "g2", "Goat" } }, { { "g1", "g2" } }) } } })
  W.T.pet.nextAt = 0
  W.T.petTick()
  expect(lastTrade() == nil, "pets in a saved team are never traded")
end

S.give_on_arrival = function()
  local W = world({ tasks = { q("giveTo3", "giveTo", 3, 0) }, peers = { { name = "PINKYSAYSG", free = 4 } } })
  W.T.refreshClan()
  W.me:SetAttribute("SquishyEquipped", "SushiButter")
  for _, f in ipairs(W.me:GetAttributeChangedSignal("SquishyEquipped")._c) do f() end
  expect(W.SAB.S.running == false, "CHURN is held at once (it would wax it)")
  for i = 2, #SPAWNED do pcall(SPAWNED[i].f, table.unpack(SPAWNED[i].a)) end -- (1 is the module's loop)
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:SushiButter", "the gift is passed on straight away")
  expect(W.SAB.S.running == true, "and CHURN runs again")
end

S.give_on_arrival_nobody = function()
  local W = world({ tasks = { q("giveTo3", "giveTo", 3, 0) }, peers = { { name = "PINKYSAYSG", free = 0 } } })
  W.T.refreshClan()
  W.me:SetAttribute("SquishyEquipped", "SushiButter")
  for _, f in ipairs(W.me:GetAttributeChangedSignal("SquishyEquipped")._c) do f() end
  expect(W.SAB.S.running == true, "nobody can wax it: CHURN keeps it and waxes it here")
end

S.give_keeps_pass_butters = function()
  local W = world({ held = "CookieButter", tasks = { q("giveTo3", "giveTo", 3, 0) }, peers = { { name = "PINKYSAYSG", free = 4, cash = 1 } } })
  W.RS.Remotes.ThanksgivingAction._props._invoke = function() return { live = true, quests = { { kind = "stack", done = false, goal = 5, progress = 0 } } } end
  W.T.refreshPass()
  local did = W.T.guildTick()
  expect(not did and not W.givenTo, "a butter kept for the pass's stack quest is not given away")
  W.T.g.mine = "CookieButter"
  did = W.T.guildTick()
  expect(W.givenTo ~= nil, "one it bought for the guild quest is")
end

S.join_main_guild_only = function()
  local W = world({ noGuild = true, invites = { { id = "aaaa11112222", name = "Other", from = "stranger" }, { id = "7b54abbe6303", name = "TALK", from = "Dee" } },
    peers = { { name = "o_oFlame3", role = "main", gid = "7b54abbe6303", graw = "TALK" } } })
  W.T.refreshClan()
  W.T.guildJoin()
  expect(W.responded == "7b54abbe6303;", "the main's guild's invite is taken, the other is not (" .. tostring(W.responded) .. ")")
end

S.join_nothing_without_main = function()
  local W = world({ noGuild = true, invites = { { id = "7b54abbe6303", name = "TALK", from = "Dee" } }, peers = { { name = "PINKYSAYSG" } } })
  W.T.refreshClan()
  W.T.guildJoin()
  expect(W.responded == nil, "no main guild known: nothing is joined")
end

S.status_gid_main = function()
  local W = world({ me = "o_oFlame3", tasks = {} })
  W.T.refreshClan()
  local loop = SPAWNED[1].f
  local tw = task.wait
  task.wait = function(n) W.T.alive = false return tw(n) end
  pcall(loop)
  task.wait = tw
  local body = FS["SAB/team/o_oFlame3.txt"] or ""
  expect(body:find("gid=7b54abbe6303", 1, true) ~= nil and body:find("graw=TALK", 1, true) ~= nil, "the main says which guild it is in")
end

S.popup_guild_cards = function()
  local W = world({})
  local mg = W.pg.MainGui
  local cp = new("Frame", "ClanPopupGui", mg, { Visible = true })
  local content = new("Frame", "Content", cp)
  local btns = new("Frame", "Buttons", content)
  local pb = new("TextButton", "PrimaryButton", btns)
  local sb = new("TextButton", "SecondaryButton", btns, { Visible = true })
  W.T.popupTick()
  expect(#PRESSED == 0, "a card with a choice (an invite) is left alone")
  sb._props.Visible = false
  CLOCK = CLOCK + 3
  W.T.popupTick()
  expect(PRESSED[1] == "Activated", "a news card (one button) is closed with its button")
end

S.given_survives_reload = function()
  local W = world({ held = "SushiButter", tasks = { q("giveTo3", "giveTo", 3, 0) },
    peers = { { name = "Lightning_God121", free = 5 }, { name = "PINKYSAYSG", free = 5 } } })
  W.T.refreshClan()
  W.T.guildTick()
  local first = W.givenTo and W.givenTo[1]
  expect(FS["SAB/team/given_FlamedYou2.txt"] ~= nil, "written down")
  -- a reload: the same workspace, a fresh module
  local keep = FS
  local W2 = world({ held = "SushiButter", tasks = { q("giveTo3", "giveTo", 3, 1) },
    peers = { { name = "Lightning_God121", free = 5 }, { name = "PINKYSAYSG", free = 5 } } })
  for k, v in pairs(keep) do if k:find("given_") then FS[k] = v end end
  local chunk = loadfile(FILE)
  W2.T = chunk()
  W2.T.refreshClan()
  W2.T.guildTick()
  local second = W2.givenTo and W2.givenTo[1]
  expect(first and second and first:match("^[^:]+") ~= second:match("^[^:]+"), "after a reload the next one still goes to someone else (" .. tostring(first) .. " / " .. tostring(second) .. ")")
  local peers = W2.T.peers()
  local named = false
  for _, p in ipairs(peers) do if p.name:find("given_") then named = true end end
  expect(not named, "the file is not taken for an account")
end

local function claimedList(n) local t = {} for i = 1, n do t[i] = i end return t end
local MAINP = function(extra) local p = { name = "o_oFlame3", role = "main", free = 24 } for k, v in pairs(extra or {}) do p[k] = v end return p end

S.pecan_claimed_and_to_main = function()
  local W = world({ ready = 1, pass = { rank = 20, claimed = claimedList(19) }, peers = { MAINP(), { name = "PINKYSAYSG", free = 10 } } })
  local loop = SPAWNED[1].f
  -- one loop round claims (rank 20 only, one by one, never claimAll on an alt)
  local tw, rounds = task.wait, 0
  W.T.claimPecan(W.RS.Remotes.ThanksgivingAction)
  for i = 2, #SPAWNED do pcall(SPAWNED[i].f, table.unpack(SPAWNED[i].a)) end
  expect(W.claims == "20;", "rank 20 claimed (" .. tostring(W.claims) .. ")")
  expect(not W.claimAll, "never claimAll on an alt")
  expect(W.givenTo and W.givenTo[1] == "o_oFlame3:PecanPieButter", "the Pecan Pie went to the main (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  expect(#W.givenTo == 1, "to nobody else")
  expect(W.SAB.S.running == true, "the farm runs again once it is out of the hands")
  expect(W.T.toMain == 1, "counted")
end

S.pecan_claim_waits = function()
  local cases = {
    { "no main", { { name = "PINKYSAYSG" } } },
    { "main's hands full", { MAINP({ holding = "SushiButter" }) } },
    { "another alt bringing one", { MAINP(), { name = "PINKYSAYSG", holding = "PecanPieButter" } } },
  }
  for _, c in ipairs(cases) do
    local W = world({ ready = 1, pass = { rank = 20, claimed = claimedList(19) }, peers = c[2] })
    W.T.claimPecan(W.RS.Remotes.ThanksgivingAction)
    expect(W.claims == nil, "no claim: " .. c[1] .. " (" .. tostring(W.T.lim.msg) .. ")")
    expect(W.SAB.S.running == true, "the farm goes on: " .. c[1])
  end
  local W = world({ ready = 1, held = "CookieButter", pass = { rank = 20, claimed = claimedList(19) }, peers = { MAINP() } })
  W.T.claimPecan(W.RS.Remotes.ThanksgivingAction)
  expect(W.claims == nil, "no claim with something in this account's hands")
end

S.pecan_claim_window = function()
  local W = world({ ready = 1, pass = { rank = 20, claimed = claimedList(19) }, peers = { MAINP() } })
  TIME = 1796112000 + 10
  W.T.claimPecan(W.RS.Remotes.ThanksgivingAction)
  expect(W.claims == nil, "nothing after the claim window")
end

S.pecan_ranks_one_by_one = function()
  local W = world({ ready = 3, pass = { rank = 20, claimed = claimedList(17) }, peers = { MAINP() } })
  local loop = SPAWNED[1].f
  local tw = task.wait
  task.wait = function(n) W.T.alive = false return tw(n) end
  pcall(loop)
  task.wait = tw
  expect(W.claims and W.claims:find("18;19;", 1, true) == 1, "ranks 18 and 19 one by one first (" .. tostring(W.claims) .. ")")
  expect(not W.claimAll, "no claimAll")
end

S.limited_held_waits_for_main = function()
  local W = world({ held = nil, peers = { { name = "PINKYSAYSG", free = 10 }, { name = "Lightning_God121", free = 4 } } })
  W.me:SetAttribute("SquishyEquipped", "PecanPieButter") -- (a gift, a claim: it is in hand)
  for i = 2, #SPAWNED do pcall(SPAWNED[i].f, table.unpack(SPAWNED[i].a)) end
  expect(W.givenTo == nil, "the main is not here: given to nobody")
  expect(W.SAB.S.running == false, "and the farm stays paused (nothing waxes or sells it)")
  expect(W.me:GetAttribute("SquishyEquipped") == "PecanPieButter", "still in hand")
  -- guild and cascade work does not touch it
  W.tasks = { q("giveTo3", "giveTo", 3, 0) }
  W.T.refreshClan()
  expect(W.T.guildTick() == false and W.T.guildPass("PecanPieButter") == false, "a guild give quest never takes it")
  expect(W.T.cascadeTick() == false, "nor the giving to poorer alts")
end

S.limited_waits_for_main_hands = function()
  local W = world({ peers = { MAINP({ holding = "SushiButter" }) } })
  W.me:SetAttribute("SquishyEquipped", "PecanPieButter")
  for i = 2, #SPAWNED do pcall(SPAWNED[i].f, table.unpack(SPAWNED[i].a)) end
  expect(W.givenTo == nil, "not while the main's hands are full")
  expect(logHas(W, "waiting for the main's hands to be free (SushiButter)"), "and says why")
end

S.limited_loop_does_nothing_else = function()
  local W = world({ held = "PecanPieButter", tasks = { q("giveTo3", "giveTo", 3, 0) }, pad = "CookieButter", cash = 1e30,
    peers = { { name = "PINKYSAYSG", free = 10, cash = 1 } } })
  local loop = SPAWNED[1].f
  local tw = task.wait
  task.wait = function(n) W.T.alive = false return tw(n) end
  pcall(loop)
  task.wait = tw
  expect(W.SAB.S.running == false, "paused")
  expect(W.pulls == 0 and #PROMPTS == 0, "no lever, no buying, no giving (" .. table.concat(PROMPTS, ",") .. ")")
  expect(W.T.mode:find("for the main", 1, true) ~= nil, "it says what it is doing (" .. tostring(W.T.mode) .. ")")
end

S.main_keeps_hands_free = function()
  local W = world({ me = "o_oFlame3", peers = { { name = "PINKYSAYSG", free = 0, holding = "PecanPieButter" } } })
  W.T.mainTick()
  expect(W.SAB.S.running == false, "hands empty: the main's farm is paused until the Limited is in")
  -- it arrives
  W.me:SetAttribute("SquishyEquipped", "PecanPieButter")
  W.T.mainTick()
  expect(W.SAB.S.running == true, "in: the farm runs")
  expect(W.CFG.NoWax == false and W.CFG.Targets.pecanpie == true, "and waxes it here")
end

S.main_empties_hands_for_limited = function()
  local W = world({ me = "o_oFlame3", held = "SushiButter", peers = { { name = "PINKYSAYSG", free = 0, holding = "PecanPieButter" }, { name = "Lightning_God121", free = 5 } } })
  W.T.mainTick()
  expect(W.givenTo and W.givenTo[1] == "Lightning_God121:SushiButter", "its Sushi goes to an alt with room first")
  local W2 = world({ me = "o_oFlame3", held = "SushiButter", peers = { { name = "PINKYSAYSG", free = 0, holding = "PecanPieButter" } } })
  W2.T.mainTick()
  expect(W2.givenTo == nil and W2.CFG.Targets.sushi == true, "nobody has room: kept for a minute")
  CLOCK = CLOCK + 61
  W2.T.mainTick()
  W2.T.mainTick()
  expect(W2.CFG.Targets.sushi == nil, "then let go (sold) so the Limited can come in")
end

-- run
local names = {}
for k in pairs(S) do names[#names + 1] = k end
table.sort(names)
for _, n in ipairs(names) do
  if not only or only == n then
    local p0, f0 = R.pass, R.fail
    local ok, err = pcall(S[n])
    if not ok then R.fail = R.fail + 1 print("  ERROR in " .. n .. ": " .. tostring(err)) end
    print(("== %s: %d passed, %d failed"):format(n, R.pass - p0, R.fail - f0))
  end
end
print(("TEAM TOTAL: %d passed, %d failed"):format(R.pass, R.fail))
