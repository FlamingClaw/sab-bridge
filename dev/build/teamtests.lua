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
function Inst.GetPivot(self) return self._props.Pivot or CFrame.new(0, 0, 0) end

local VM = {}
VM.__index = function(t, k) if k == "Magnitude" then return math.sqrt(t.X ^ 2 + t.Y ^ 2 + t.Z ^ 2) end return rawget(VM, k) end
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
function delfile(p) FS[p] = nil end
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

PETINFO = { Rarities = { "Common", "Rare", "Epic", "Legendary", "Mythic", "Exotic", "Cosmic" }, Pets = {
  Kangaroo = { rarity = "Rare", price = 22e6 }, Goat = { rarity = "Epic", price = 55e7 }, Capybara = { rarity = "Epic", price = 35e7 },
  BobaAxolotl = { rarity = "Legendary", price = 7e9 }, Unicorn = { rarity = "Mythic", price = 8e10 }, Kitsune = { rarity = "Mythic", price = 16e10 },
  Parrot = { rarity = "Mythic", price = 14e10 }, Eagle = { rarity = "Exotic", price = 3e14 }, Snail = { rarity = "Exotic", price = 22e13 }, StarWhale = { rarity = "Cosmic", price = 9e17 }, PolarBear = { rarity = "Legendary", price = 6e9 }, NebulaSeahorse = { rarity = "Cosmic", price = 1e18 } } }
-- one world per test
local SI = {
  SushiButter = { rarity = "Dotonbori", price = 1e18, income = 16 },
  RamenButter = { rarity = "Dotonbori", price = 5e17, income = 8 },
  SoupDumplingButter = { rarity = "Dotonbori", price = 2.5e17, income = 4 },
  LycheeButter = { rarity = "Dotonbori", price = 1.2e17, income = 2 },
  StarfruitButter = { rarity = "Dotonbori", price = 6e16, income = 1 },
  OnigiriTestButter = { rarity = "Night Market", price = 3e16, income = 0.5 },
  CroissantButter = { rarity = "Bakery", price = 5e18, income = 48 },
  TiramisuButter = { rarity = "Sugar Rush", price = 6e13, income = 0.006 },
  ApplePieButter = { rarity = "Picnic", price = 4e16, income = 0.32 },
  CookieButter = { rarity = "Common", price = 100 },
  MangoButter = { rarity = "Sugar Rush", price = 1e12 },
  PecanPieButter = { rarity = "Limited", price = 0 },
}
local function world(o)
  o = o or {}
  CALLS, PRESSED, FS, PROMPTS, SPAWNED, WAITS = {}, {}, {}, {}, {}, 0
  CLOCK, TIME = 1000, o.time or 1795713000
  for k, v in pairs(o.fs or {}) do FS[k] = v end
  GENV = { SAB_TEAM_PETSTOCK = o.petstop ~= true, SAB_TEAM_UNFREEZE = false, SAB_TEAM_PEERCACHE = o.peercache == true, SAB_TEAM_GUILDSHOP = true, SAB_TEAM_ALTGLAZE_MAINFIRST = o.altglaze ~= true, SAB_TEAM_MAINFEEDFIRST = o.mainown ~= true, SAB_TEAM_ALTHOLD = o.mainown ~= true, SAB_TEAM_GUILDSAVE = o.guildsave == true, SAB_TEAM_BESTONLY = o.best == true, SAB_TEAM_MAINKEEP = o.mainkeep or {}, SAB_TEAM_EXOTIC_FLOW = o.flow,
    SAB_TEAM_LOWFIRST = o.lowfirst, SAB_TEAM_MAINSTOCK = o.mainstock }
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
  for nm, m in pairs(o.mods or {}) do new("ModuleScript", nm, mods)._mod = m end
  local rem = new("Folder", "Remotes", RS)
  if o.stack then
    local es = new("RemoteFunction", "EditStack", rem)
    es._invoke = function() return { state = o.stack } end
  end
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
      return { live = true, rank = P.rank, points = P.points or 0, claimed = { free = cl }, quests = P.quests or {} }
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
  W.adv = o.advent
  new("RemoteFunction", "AdventAction", rem)._invoke = function(a, i)
    local A = W.adv
    if not A then return nil end
    if a == "state" then
      local op = {} for d in pairs(A.opened or {}) do op[#op + 1] = d end
      local n = #op
      return { revealed = true, reachable = true, today = A.today, opened = op, openedCount = n,
        butterReady = n >= 20, butter = A.butter == true, cake = false, cakeReady = false, missed = 0 }
    end
    if a == "open" then
      W.opens = (W.opens or "") .. tostring(i) .. ";"
      if i > A.today or (A.refuse and A.refuse[i]) then return { ok = false, text = "not yet" } end
      A.opened = A.opened or {} A.opened[i] = true
      return { ok = true, text = "door " .. i }
    end
    if a == "butter" then
      W.butterClaims = (W.butterClaims or 0) + 1
      A.butter = true
      W.me:SetAttribute("SquishyEquipped", A.reward or "PecanPieButter")
      return { ok = true }
    end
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
  W.myPets = o.myPets or { pets = {}, maxOwned = 60 }
  W.CFG = { Pets = o.cfgPets or {}, Targets = {}, Best = 0, NoWax = false, AutoIndex = true, Campfire = o.campfire or false, HelpGuild = false }
  W.SAB = {
    S = { alive = true, running = true, plot = plot, reason = "" },
    CFG = W.CFG,
    CF = { nextAt = 0 },
    IX = { fetch = function() end, disc = {}, scanWax = function() end, waxing = {}, compute = function() end, sync = function() end },
    QX = { lever = function() return W.leverPrompt, wheel end },
    PX = { data = function() return W.myPets end, info = function() return PETINFO end,
      call = function(a, arg)
        W.petCalls = W.petCalls or {}
        W.petCalls[#W.petCalls + 1] = { a = a, arg = arg }
        if a == "sellMany" then
          local gone = {} for _, id in ipairs(arg.ids) do gone[tostring(id)] = true end
          local keep = {} for _, p in ipairs(W.myPets.pets) do if not gone[tostring(p.id)] then keep[#keep + 1] = p end end
          W.myPets.pets = keep
          W.soldIds = W.soldIds or {} for _, id in ipairs(arg.ids) do W.soldIds[#W.soldIds + 1] = tostring(id) end
          return { ok = true }
        end
        if a == "fuse" then W.fused = W.fused or {} W.fused[#W.fused + 1] = table.concat(arg.ids, ",") return { ok = true } end
        return { ok = false }
      end, nice = function(n, v) return ((v or "") ~= "" and (v .. " ") or "") .. n end },
    FU = { needFor = function() return o.me == "o_oFlame3" and 3 or 7 end, goal = function(n) return o.goals and o.goals[n] or nil end,
      dream = function() return o.goals or o.dream or {} end, score = function() return 0 end, slots = function() return o.me == "o_oFlame3" and 6 or 3 end,
      -- the best team: the pets whose name|variant is in o.pick, in list order
      best = function(role, pets, slots)
        local ids = {}
        for _, p in ipairs(pets) do
          if #ids < slots and o.pick and o.pick[p.name .. "|" .. (p.variant or "")] then ids[#ids + 1] = p.id end
        end
        return ids, #ids
      end },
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
      "gid=" .. (p.gid or ""), "graw=" .. (p.graw or ""), "takes=" .. (p.takes or "sushi"), "want=" .. (p.want or ""),
      "fill=" .. (p.fill or ""), "fcap=" .. (p.fcap or 150), "claimwait=" .. tostring(p.claimwait == true), "pause=" .. tostring(p.pause == true), "home=" .. tostring(p.home or "") }
    FS["SAB/team/" .. p.name .. ".txt"] = table.concat(L, "\n")
  end
  game._props.JobId = ""
  -- load the module
  local chunk, err = loadfile(FILE)
  assert(chunk, err)
  W.T = chunk()
  if OLD_EXOTIC and W.T then W.T.NOBUY = {} end -- (tests of the pre-v62 Exotic flow)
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
  GENV.SAB_TEAM_DERBYPULL = false -- (audit Dec 14: with the Derby pulls on, CHURN rolls instead - audit_guild_no_extra_pull)
  local did = W.T.guildTick()
  expect(did and not called("never"), "it acted")
  expect(PROMPTS[1] ~= "BuyPrompt", "a butter it cannot pay twice over is not bought (" .. tostring(PROMPTS[1]) .. ")")
  expect(W.pulls == 1, "it rolls the lever instead")
end

S.shop_alt_xp_only = function()
  local W = world({ waxing = 4, points = 420, tasks = { q("pull50", "pull", 10, 0) },
    shop = { daily = { { id = "d_finish", kind = "finish", price = 120 }, { id = "d_wax15", kind = "perk", perk = "wax", minutes = 15, price = 300 } },
      list = { { id = "cash1", kind = "income", price = 60 }, { id = "xp300", kind = "xp", amount = 300, price = 200 } } } })
  W.T.refreshClan()
  W.SAB.CFG.GuildXpBuy = true -- (v55: the switch on)
  W.T.guildShop()
  expect(W.bought == "xp300", "an alt spends its points on Guild XP only, not Speedy Wax (" .. tostring(W.bought) .. ")")
  expect(not called("ClanRequest", "refresh"), "never the paid Refresh")
end
S.shop_alt_best_xp_first = function()
  local W = world({ points = 900, tasks = {},
    shop = { daily = {}, list = { { id = "xp300", kind = "xp", amount = 300, price = 200 }, { id = "xp1000", kind = "xp", amount = 1000, price = 600 } } } })
  W.T.refreshClan()
  W.SAB.CFG.GuildXpBuy = true -- (v55: the switch on)
  W.T.guildShop()
  expect(W.bought == "xp1000", "the Big Guild XP Gift first (more XP a point) (" .. tostring(W.bought) .. ")")
end
S.shop_xp_switch_off = function()
  -- v55 (the user, Dec 7): the alts stop buying Guild XP gifts unless CHURN's GUILD XP BUYS switch is on
  local W = world({ points = 900, tasks = {},
    shop = { daily = {}, list = { { id = "xp300", kind = "xp", amount = 300, price = 200 }, { id = "xp1000", kind = "xp", amount = 1000, price = 600 } } } })
  W.T.refreshClan()
  W.SAB.CFG.GuildXpBuy = nil
  W.T.guildShop()
  expect(W.bought == nil, "switch off (or an older CHURN): no Guild XP bought (" .. tostring(W.bought) .. ")")
  W.SAB.CFG.GuildXpBuy = true
  W.T.g.shopAt = 0
  W.T.guildShop()
  expect(W.bought == "xp1000", "switch on: bought as before")
end
S.shop_choice_file = function()
  local W = world({ waxing = 4, points = 900, tasks = {},
    shop = { daily = { { id = "d_wax15", kind = "perk", perk = "wax", minutes = 15, price = 300 } },
      list = { { id = "xp300", kind = "xp", amount = 300, price = 200 }, { id = "luckParty", kind = "perk", perk = "luck", party = true, price = 800 }, { id = "luck10", kind = "perk", perk = "luck", price = 300 } } } })
  FS["SAB/team/shop_FlamedYou2.txt"] = "wax"
  W.T.refreshClan()
  W.T.guildShop()
  expect(W.bought == "d_wax15", "a choice file: only what it names (" .. tostring(W.bought) .. ")")
  FS["SAB/team/shop_FlamedYou2.txt"] = "none"
  W.bought = nil CLOCK = CLOCK + 100
  W.T.guildShop()
  expect(W.bought == nil, "\"none\": nothing")
  FS["SAB/team/shop_FlamedYou2.txt"] = "luck"
  W.bought = nil CLOCK = CLOCK + 100
  W.T.guildShop()
  expect(W.bought == "luck10", "\"luck\": the plain Lucky Pulls, not the party (" .. tostring(W.bought) .. ")")
  FS["SAB/team/shop_FlamedYou2.txt"] = nil
end

S.shop_alt_xp_and_never_finish = function()
  local W = world({ waxing = 0, points = 900, tasks = {},
    shop = { daily = { { id = "d_finish", kind = "finish", price = 120 }, { id = "d_xp600", kind = "xp", price = 350 } }, list = { { id = "waxParty", kind = "perk", perk = "wax", price = 900, party = true, exclusive = true } } } })
  W.T.refreshClan()
  W.SAB.CFG.GuildXpBuy = true -- (v55: the switch on)
  W.T.guildShop()
  expect(W.bought == "d_xp600", "Guild XP (" .. tostring(W.bought) .. ")")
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
  OLD_EXOTIC = true
  local full = { { "1", "Eagle" }, { "2", "Eagle" } }
  for i = 3, 60 do full[#full + 1] = { tostring(i), "Rock" .. i } end
  local half = {}
  for i = 1, 5 do half[#half + 1] = { "h" .. i, "Eagle" } end
  local W = world({ me = "o_oFlame3", dream = { Eagle = true }, myPets = { pets = {}, maxOwned = 210 },
    peers = { { name = "FlamedYou2", plan = "Eagle", pets = 5, petsJson = petsJ(half) },
              { name = "PINKYSAYSG", plan = "Eagle", pets = 60, petMax = 60, petsJson = petsJ(full) } } })
  W.T.econ = W.T.econCompute()
  W.T.pet.nextAt = 0
  W.T.petTick()
  local t = lastTrade()
  expect(t and t.alt.name == "PINKYSAYSG", "the alt at its pet limit trades first, though the other has more spares (" .. tostring(t and t.alt.name) .. ")")
  expect(t and #t.give == 2, "its 2 spare Eagles go")
end

S.pet_trade_biggest_otherwise = function()
  OLD_EXOTIC = true
  local a, b = {}, {}
  for i = 1, 2 do a[#a + 1] = { "a" .. i, "Eagle" } end
  for i = 1, 5 do b[#b + 1] = { "b" .. i, "Eagle" } end
  local W = world({ me = "o_oFlame3", dream = { Eagle = true }, myPets = { pets = {}, maxOwned = 210 },
    peers = { { name = "FlamedYou2", plan = "Eagle", pets = 40, petsJson = petsJ(a) }, { name = "PINKYSAYSG", plan = "Eagle", pets = 20, petsJson = petsJ(b) } } })
  W.T.econ = W.T.econCompute()
  W.T.pet.nextAt = 0
  W.T.petTick()
  local t = lastTrade()
  expect(t and t.alt.name == "PINKYSAYSG", "nobody full: the biggest trade first")
end

S.pet_spare_bigs_off_plan_go_to_main = function()
  OLD_EXOTIC = true
  -- FlamedYou2's plan is Goat only; it holds a spare Big Eagle (a target: the main's plan) and a team Big Eagle
  local W = world({ me = "o_oFlame3", dream = { Eagle = true }, myPets = { pets = {}, maxOwned = 210 },
    peers = { { name = "FlamedYou2", plan = "Eagle", goal = "Goat:0/2/0", pets = 3,
      petsJson = petsJ({ { "e1", "Eagle", "Big" }, { "e2", "Eagle", "Big" }, { "g1", "Eagle", "Big" } }, { { "e2", "g1" } }) } } })
  W.T.econ = W.T.econCompute()
  W.T.pet.nextAt = 0
  W.T.petTick()
  local t = lastTrade()
  local ids = t and table.concat(t.give, ",") or ""
  expect(t and ids == "e1", "the spare Big Eagle (not its plan) goes to the main, the team one stays (" .. ids .. ")")
end

S.pet_team_never_traded = function()
  local W = world({ me = "o_oFlame3", dream = { Eagle = true }, myPets = { pets = {}, maxOwned = 210 },
    peers = { { name = "FlamedYou2", plan = "Eagle", pets = 2, petsJson = petsJ({ { "g1", "Eagle" }, { "g2", "Eagle" } }, { { "g1", "g2" } }) } } })
  W.T.econ = W.T.econCompute()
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
  TIME = W.T.passClaimEnd + 10
  W.T.claimPecan(W.RS.Remotes.ThanksgivingAction)
  expect(W.claims == nil, "nothing after the claim window")
  -- v44: the game moved claimEndsAt from Dec 1 to Dec 4: Dec 1 10:00 UTC still claims
  local W2 = world({ ready = 1, pass = { rank = 20, claimed = claimedList(19) }, peers = { MAINP() } })
  TIME = 1796112000 + 7200
  FS["SAB/team/o_oFlame3.txt"] = FS["SAB/team/o_oFlame3.txt"]:gsub("t=%d+", "t=" .. TIME)
  expect(W2.T.passClaimEnd >= 1796371200, "window read from the config (" .. tostring(W2.T.passClaimEnd) .. ")")
  W2.T.claimPecan(W2.RS.Remotes.ThanksgivingAction)
  expect(W2.claims ~= nil, "claimed inside the moved window (" .. tostring(W2.T.lim.msg) .. ")")
end

S.xmas_tree_alt_to_main = function()
  -- v85 (Dec 14 audit): an alt at Christmas pass rank 20 claims the Christmas Tree and hands it to the main
  local function xworld(peers, held)
    local W = world({ held = held, peers = peers })
    W.T.LIMITED.christmastree = true
    W.xc = { claims = "", states = 0, claimed = {} }
    for i = 1, 19 do W.xc.claimed[tostring(i)] = true end
    new("RemoteFunction", "ChristmasPassAction", W.rem)._invoke = function(a, rank)
      if a == "state" then W.xc.states = W.xc.states + 1 return { live = true, rank = 20, claimed = { free = W.xc.claimed } } end
      if a == "claim" then
        W.xc.claims = W.xc.claims .. tostring(rank) .. ";"
        W.xc.claimed[tostring(rank)] = true
        if rank == 20 then W.me:SetAttribute("SquishyEquipped", "ChristmasTreeButter") end
        return { ok = true }
      end
      if a == "claimAll" then W.xc.all = true return { ok = true } end
    end
    W.me:SetAttribute("ChristmasPassReady", 1)
    return W
  end
  local W = xworld({ MAINP(), { name = "PINKYSAYSG", free = 10 } })
  W.T.claimXmas()
  for i = 2, #SPAWNED do pcall(SPAWNED[i].f, table.unpack(SPAWNED[i].a)) end
  expect(W.xc.claims == "20;", "rank 20 claimed on the alt (" .. W.xc.claims .. ")")
  expect(not W.xc.all, "never claimAll on an alt")
  expect(W.givenTo and W.givenTo[1] == "o_oFlame3:ChristmasTreeButter", "the Christmas Tree went to the main (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  local W2 = xworld({ MAINP({ holding = "SushiButter" }) })
  W2.T.claimXmas()
  expect(W2.xc.claims == "", "main's hands full: waits (" .. tostring(W2.T.lim.msg) .. ")")
  local n = W2.xc.states
  CLOCK = CLOCK + 31
  W2.T.claimXmas()
  expect(W2.xc.states == n, "the state is not read every tick while rank 20 waits")
  TIME = W2.T.xmasClaimEnd - 3600
  FS["SAB/team/o_oFlame3.txt"] = FS["SAB/team/o_oFlame3.txt"]:gsub("t=%d+", "t=" .. TIME)
  CLOCK = CLOCK + 61
  W2.T.claimXmas()
  expect(W2.xc.claims == "20;", "last day: claimed anyway, the main frees its hands for it (" .. tostring(W2.T.lim.msg) .. ")")
  local W3 = xworld({ { name = "PINKYSAYSG" } })
  W3.T.claimXmas()
  expect(W3.xc.claims == "", "no main here: no claim")
  local W4 = xworld({ MAINP() })
  TIME = W4.T.xmasClaimEnd + 10
  FS["SAB/team/o_oFlame3.txt"] = FS["SAB/team/o_oFlame3.txt"]:gsub("t=%d+", "t=" .. TIME)
  W4.T.claimXmas()
  expect(W4.xc.claims == "", "after the claim window: nothing")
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

-- the team's pet store
local function P(id, name, v) return { id = id, name = name, variant = v or "" } end
local function mainPets(list, teams) return { pets = list, teams = teams or {}, equipped = {}, maxOwned = 210 } end
local function soldSet(W) local t = {} for _, id in ipairs(W.soldIds or {}) do t[id] = true end return t end

S.econ_sells_low_spares = function()
  OLD_EXOTIC = true
  -- the main: a Huge Kangaroo in its team (its plan wants 1), 3 more Huge + a Big spare; 2 Huge Goats in team
  -- (plan 2) and 4 spare Bigs; a spare Big Eagle (Exotic). An alt: a plain Kangaroo nobody plans.
  local W = world({ me = "o_oFlame3",
    myPets = mainPets({ P("k1", "Kangaroo", "Huge"), P("k2", "Kangaroo", "Huge"), P("k3", "Kangaroo", "Huge"), P("k4", "Kangaroo", "Huge"), P("k5", "Kangaroo", "Big"),
      P("g1", "Goat", "Huge"), P("g2", "Goat", "Huge"), P("g3", "Goat", "Big"), P("g4", "Goat", "Big"), P("g5", "Goat", "Big"), P("g6", "Goat", "Big"),
      P("pb", "PolarBear", "Huge"), P("e1", "Eagle", "Big") }, { { name = "full", pets = { "k1", "g1", "g2" } } }),
    goals = { Kangaroo = { [""] = 0, Big = 0, Huge = 1 }, Goat = { [""] = 0, Big = 0, Huge = 2 } }, mainstock = {},
    peers = { { name = "PINKYSAYSG", goal = "Goat:0/0/2", pets = 3, petsJson = petsJ({ { "a1", "Kangaroo" }, { "a2", "Goat", "Huge" }, { "a3", "Goat", "Huge" } }, { { "a2", "a3" } }) } } })
  GENV.SAB_TEAM_PETKEEP = false -- (v119 keeps every Huge: the old way here)
  local e = W.T.econCompute()
  W.T.econ = e
  local ms = {} for _, id in ipairs(e.sell["o_oFlame3"] or {}) do ms[id] = true end
  expect(ms.k2 and ms.k3 and ms.k4 and ms.k5, "the main's spare Kangaroos are sold")
  expect(not ms.k1 and not ms.g1 and not ms.g2, "never the ones in its team")
  expect(ms.g3 and ms.g4 and ms.g5 and ms.g6, "spare Goat Bigs nobody's plan needs are sold")
  expect(not ms.e1, "an Exotic is never sold")
  expect(e.sell["PINKYSAYSG"] and e.sell["PINKYSAYSG"][1] == "a1", "the alt's plain Kangaroo is on its own list")
  expect(e.wanted.Eagle and not e.wanted.Kangaroo and not e.wanted.Goat, "adopting: the Exotic yes, the covered ones no")
  -- the main sells its own
  W.T.sellTick()
  local sold = soldSet(W)
  expect(sold.k2 and sold.k5 and sold.g3 and not sold.k1 and not sold.e1, "sold through the game's multi-sell (" .. table.concat(W.soldIds or {}, ",") .. ")")
end

S.econ_keeps_material = function()
  -- two alts each lack a Huge Boba; the main has 4 spare Big Bobas, each alt 2 spare + 1 in its team
  local alt = function(nm, ids) return { name = nm, goal = "BobaAxolotl:0/0/1", pets = 3,
    petsJson = petsJ({ { ids[1], "BobaAxolotl", "Big" }, { ids[2], "BobaAxolotl", "Big" }, { ids[3], "BobaAxolotl", "Big" } }, { { ids[1] } }) } end
  local W = world({ me = "o_oFlame3",
    myPets = mainPets({ P("b1", "BobaAxolotl", "Big"), P("b2", "BobaAxolotl", "Big"), P("b3", "BobaAxolotl", "Big"), P("b4", "BobaAxolotl", "Big"),
      P("bh", "BobaAxolotl", "Huge") }, { { name = "full", pets = { "bh" } } }),
    goals = { BobaAxolotl = { [""] = 0, Big = 0, Huge = 1 } },
    peers = { alt("FlamedYou2", { "f1", "f2", "f3" }), alt("PINKYSAYSG", { "p1", "p2", "p3" }) } })
  local e = W.T.econCompute()
  W.T.econ = e
  -- 2 Huges missing = 18 copies; spare: main 4 Bigs (12) + alts 4 Bigs (12) = 24 -> 6 copies (2 Bigs) too many
  local sellN = 0 for _, l in pairs(e.sell) do sellN = sellN + #l end
  expect(sellN == 2, "only what is past the shortfall is sold (" .. sellN .. ")")
  expect(not (e.sell["o_oFlame3"] and #e.sell["o_oFlame3"] > 0), "the main's own Bigs are kept first (material)")
  expect(e.short.BobaAxolotl and e.short.BobaAxolotl.FlamedYou2.H == 1, "the shortfall is known")
  expect(not e.wanted.BobaAxolotl, "enough is there: no more adopting")
  expect(e.move.FlamedYou2 or e.move.PINKYSAYSG, "alts' material is sent to the main")
  -- the main fuses a Huge for them, and hands it to one
  W.T.mainFuse()
  expect(W.fused and #W.fused == 1, "the main fuses a Huge from its spare Bigs (" .. tostring(W.fused and W.fused[1]) .. ")")
end

S.econ_wanted_when_short = function()
  local W = world({ me = "o_oFlame3", myPets = mainPets({ P("t1", "Kitsune", "Huge") }, { { name = "farm", pets = { "t1" } } }),
    goals = { Kitsune = { [""] = 0, Big = 0, Huge = 1 } },
    peers = { { name = "FlamedYou2", goal = "Kitsune:0/0/1", pets = 1, petsJson = petsJ({ { "f1", "Kitsune", "Big" } }, { { "f1" } }) } } })
  local e = W.T.econCompute()
  expect(e.wanted.Kitsune, "a shortfall with nothing spare: adopted")
end

S.econ_low_first = function()
  OLD_EXOTIC = true
  -- v51: while a pet below Exotic is short anywhere, no Exotic / Cosmic is wanted (adopted / wished)
  local W = world({ me = "o_oFlame3", myPets = mainPets({ P("t1", "Kitsune", "Huge") }, { { name = "farm", pets = { "t1" } } }),
    goals = { Kitsune = { [""] = 0, Big = 0, Huge = 1 } },
    peers = { { name = "FlamedYou2", goal = "Kitsune:0/0/1", pets = 1, petsJson = petsJ({ { "f1", "Kitsune", "Big" } }, { { "f1" } }) } } })
  local e = W.T.econCompute()
  expect(e.wanted.Kitsune and e.lowFirst, "a Mythic short: it is wanted, low first on")
  local hi = 0 for n in pairs(e.wanted) do if W.T.isHigh and W.T.isHigh(n) then hi = hi + 1 end end
  expect(not e.wanted.Goldfish and not e.wanted.StarWhale and not e.wanted.Eagle, "no Exotic / Cosmic wanted meanwhile")
  local W2 = world({ me = "o_oFlame3", myPets = mainPets({ P("t1", "Kitsune", "Huge"), P("pb", "PolarBear", "Huge"), P("e1", "Eagle", "Big") }, { { name = "farm", pets = { "t1" } } }),
    goals = { Kitsune = { [""] = 0, Big = 0, Huge = 1 } }, mainstock = {} })
  local e2 = W2.T.econCompute()
  local wl, sl = {}, {} for n in pairs(e2.wanted) do wl[#wl + 1] = n end for n in pairs(e2.short) do sl[#sl + 1] = n end
  expect(not e2.lowFirst and e2.wanted.Eagle, "nothing low short: Exotics wanted again (wanted " .. table.concat(wl, ",") .. " short " .. table.concat(sl, ",") .. ")")
  local W3 = world({ me = "o_oFlame3", myPets = mainPets({ P("t1", "Kitsune", "Huge"), P("e1", "Eagle", "Big") }, { { name = "farm", pets = { "t1" } } }),
    goals = { Kitsune = { [""] = 0, Big = 0, Huge = 1 } }, mainstock = { Unicorn = 30 } })
  local e3 = W3.T.econCompute()
  expect(e3.lowFirst and e3.wanted.Unicorn and not e3.wanted.Eagle, "the main's 30 Huge Unicorns first (Mythic), then Exotics")
end

S.econ_useful_goes_to_alt = function()
  -- a plain Kitsune the main does not need, which would go in an alt's glaze team
  local W = world({ me = "o_oFlame3", pick = { ["Kitsune|"] = true, ["Eagle|Huge"] = true },
    myPets = mainPets({ P("h1", "Eagle", "Huge"), P("h2", "Eagle", "Huge"), P("h3", "Eagle", "Huge"), P("h4", "Eagle", "Huge"), P("h5", "Eagle", "Huge"), P("h6", "Eagle", "Huge"),
      P("u1", "Kitsune"), P("u2", "Kitsune") }, { { name = "glaze", pets = { "u1" } } }),
    goals = { Kitsune = { [""] = 1, Big = 0, Huge = 0 } },
    peers = { { name = "FlamedYou2", goal = "", pets = 2, petScore = 1, petsJson = petsJ({ { "f1", "Goat", "Huge" } }) } } })
  local e = W.T.econCompute()
  W.T.econ = e
  -- (the main's own best team would take both: here only u1 is in its best)
  expect(e.useful.u2 == "FlamedYou2", "the spare Kitsune goes to the alt whose team it betters")
  expect(not (e.sell["o_oFlame3"] and #e.sell["o_oFlame3"] > 0), "and is not sold")
end

S.econ_own_best_kept = function()
  -- a spare pet that this account's own best team would take (just came, not saved yet) is never sold
  local W = world({ me = "o_oFlame3", pick = { ["Goat|Huge"] = true },
    myPets = mainPets({ P("g1", "Goat", "Huge"), P("g2", "Goat", "Huge"), P("g3", "Goat", "Huge") }, {}),
    goals = { Goat = { [""] = 0, Big = 0, Huge = 0 } } })
  local e = W.T.econCompute()
  local ms = {} for _, id in ipairs(e.sell["o_oFlame3"] or {}) do ms[id] = true end
  expect(not ms.g1 and not ms.g2 and not ms.g3, "the ones its own best team takes stay")
end

S.sell_rechecks_on_alt = function()
  local W = world({ myPets = { pets = { P("x1", "Kangaroo"), P("x2", "Kangaroo"), P("x3", "Eagle"), P("x4", "Goat", "Huge") }, teams = { { name = "wax", pets = { "x2" } } }, equipped = {}, maxOwned = 60 } })
  FS["SAB/team/econ.txt"] = "t=" .. TIME .. "\nwanted=Eagle\nsell_FlamedYou2=x1,x2,x3,x9"
  W.T.sellTick()
  local sold = soldSet(W)
  expect(sold.x1, "a spare Kangaroo on its list is sold")
  expect(not sold.x2, "not one that is in a team now")
  expect(not sold.x3, "never an Exotic, whatever the list says")
  expect(not sold.x4, "nothing that is not on the list")
end

S.sell_old_list_ignored = function()
  local W = world({ myPets = { pets = { P("x1", "Kangaroo") }, teams = {}, equipped = {}, maxOwned = 60 } })
  FS["SAB/team/econ.txt"] = "t=" .. (TIME - 1000) .. "\nsell_FlamedYou2=x1"
  W.T.sellTick()
  expect(not W.soldIds, "a list older than 5 min is not used")
end

S.pet_ticks_follow_wanted = function()
  local W = world({ cfgPets = { Kangaroo = { b = true, w = true }, Goat = { b = true, w = true, f = -1 } } })
  FS["SAB/team/econ.txt"] = "t=" .. TIME .. "\nwanted=Eagle,StarWhale,Kitsune"
  W.T.petTicks()
  local P0 = W.CFG.Pets
  expect(not P0.Kangaroo, "Kangaroo: adopting off")
  expect(P0.Goat and P0.Goat.b, "a pet the user marked KEEP is left alone")
  expect(P0.Eagle and P0.Eagle.b and P0.Eagle.w and P0.Eagle.s, "Exotic: adopt + wish, for good (stock)")
  expect(P0.StarWhale and P0.StarWhale.s, "Cosmic too")
  expect(P0.Kitsune and P0.Kitsune.b and not P0.Kitsune.s, "a wanted lower pet: adopt, only up to the need")
end

S.fuse_high_stock_not_low = function()
  OLD_EXOTIC = true
  local W = world({ me = "o_oFlame3",
    myPets = mainPets({ P("k1", "Kangaroo", "Big"), P("k2", "Kangaroo", "Big"), P("k3", "Kangaroo", "Big"), P("e1", "Eagle", "Big"), P("e2", "Eagle", "Big"), P("e3", "Eagle", "Big") }) })
  W.T.econ = W.T.econCompute()
  W.T.mainFuse()
  expect(W.fused and W.fused[1]:find("e", 1, true) == 1, "Exotic Bigs go on to a Huge (" .. tostring(W.fused and W.fused[1]) .. ")")
  W.fused = nil
  W.T.econ.short = {}
  W.myPets.pets = { P("k1", "Kangaroo", "Big"), P("k2", "Kangaroo", "Big"), P("k3", "Kangaroo", "Big") }
  W.T.mainFuse()
  expect(not W.fused, "Kangaroo Bigs nobody needs are not fused on")
end

S.designate_shortfall_huge = function()
  local W = world({ me = "o_oFlame3",
    myPets = mainPets({ P("bh1", "BobaAxolotl", "Huge"), P("bh2", "BobaAxolotl", "Huge") }, { { name = "full", pets = { "bh1" } } }),
    goals = { BobaAxolotl = { [""] = 0, Big = 0, Huge = 1 } },
    peers = { { name = "FlamedYou2", goal = "BobaAxolotl:0/0/1", pets = 1, petsJson = petsJ({ { "f1", "BobaAxolotl", "Big" } }, { { "f1" } }) },
              { name = "PINKYSAYSG", goal = "Goat:0/0/1", pets = 1, petsJson = petsJ({ { "p1", "Goat", "Huge" } }) } } })
  W.T.econ = W.T.econCompute()
  local d = W.T.designate(W.T.inventory(W.myPets), {})
  expect(#d == 1 and d[1].alt == "FlamedYou2" and d[1].id == "bh2", "the spare Huge Boba goes to the alt that lacks one")
end

S.trade_sends_move_list = function()
  OLD_EXOTIC = true
  local W = world({ me = "o_oFlame3", myPets = mainPets({}),
    peers = { { name = "FlamedYou2", goal = "", pets = 3, petsJson = petsJ({ { "f1", "Eagle" }, { "f2", "Eagle", "Big" }, { "f3", "Kangaroo" } }, { { "f2" } }) } } })
  W.T.econ = W.T.econCompute()
  W.T.pet.nextAt = 0
  W.T.petTick()
  local t = lastTrade()
  local ids = t and table.concat(t.give, ",") or ""
  expect(ids == "f1", "the alt's spare Exotic comes to the main, its team Big stays, the Kangaroo is sold there instead (" .. ids .. ")")
end

-- the main's pet storage (team v37, the user Nov 29)
local function bigAlt(nm, n, extra) -- an alt with n pets (of 60) and some of its own
  local l = {}
  for _, x in ipairs(extra or {}) do l[#l + 1] = x end
  for i = #l + 1, n do l[#l + 1] = { nm .. i, "Rock" .. i } end
  return { name = nm, goal = "", pets = n, petsJson = petsJ(l) }
end
S.mainstock_exotic_huges_flamed_first = function()
  local W = world({ flow = "alts", me = "o_oFlame3",
    myPets = mainPets({ P("e1", "Eagle", "Huge"), P("e2", "Eagle", "Huge"), P("e3", "Snail", "Huge"), P("w1", "StarWhale", "Huge"), P("w2", "StarWhale", "Huge") }),
    peers = { bigAlt("PINKYSAYSG", 5), bigAlt("FlamedYou2", 20) } })
  W.T.econ = W.T.econCompute()
  local d = W.T.designate(W.T.inventory(W.myPets), {})
  local to = {} for _, x in ipairs(d) do to[x.id] = x.alt end
  expect(to.e1 == "FlamedYou2" and to.e2 == "FlamedYou2" and to.e3 == "FlamedYou2", "the main's Exotic Huges go to FlamedYou2 first, though PINKYSAYSG has more room")
  expect(not to.w1 and not to.w2, "the Huge Star Whales stay on the main")
end
S.mainstock_flamed_full_then_others = function()
  local W = world({ flow = "alts", me = "o_oFlame3",
    myPets = mainPets({ P("e1", "Eagle", "Huge"), P("e2", "Eagle", "Huge") }),
    peers = { bigAlt("FlamedYou2", 54), bigAlt("PINKYSAYSG", 10) } })
  W.T.econ = W.T.econCompute()
  local d = W.T.designate(W.T.inventory(W.myPets), {})
  local to = {} for _, x in ipairs(d) do to[x.id] = x.alt end
  expect(to.e1 == "PINKYSAYSG" and to.e2 == "PINKYSAYSG", "FlamedYou2 full (it keeps 5 free): the next alt")
  local W2 = world({ flow = "alts", me = "o_oFlame3", myPets = mainPets({ P("e1", "Eagle", "Huge") }), peers = { bigAlt("FlamedYou2", 55), bigAlt("PINKYSAYSG", 56) } })
  W2.T.econ = W2.T.econCompute()
  local d2 = W2.T.designate(W2.T.inventory(W2.myPets), {})
  expect(#d2 == 0, "every alt full: the Exotic Huge stays on the main")
end
S.mainstock_kept_on_main = function()
  local list = {}
  for i = 1, 17 do list[#list + 1] = P("u" .. i, "Unicorn", "Huge") end
  local W = world({ me = "o_oFlame3", myPets = mainPets(list), peers = { bigAlt("FlamedYou2", 10, { { "fu1", "Unicorn", "Big" } }) } })
  W.T.econ = W.T.econCompute()
  local e = W.T.econ
  local ms = {} for _, id in ipairs(e.sell["o_oFlame3"] or {}) do ms[id] = true end
  local kept = 0 for i = 1, 17 do if not ms["u" .. i] then kept = kept + 1 end end
  expect(kept >= 15, "the main keeps 15 Huge Unicorns (" .. kept .. ")")
  expect(e.short.Parrot and e.short.Parrot["o_oFlame3"] and e.short.Parrot["o_oFlame3"].H == 10, "it lacks 10 Huge Rainbow Parrots: a shortfall")
  expect(e.wanted.Parrot, "so Parrots are adopted")
  local W2 = world({ me = "o_oFlame3", myPets = mainPets({}), peers = { bigAlt("FlamedYou2", 10, { { "fu1", "Unicorn", "Big" } }) } })
  W2.T.econ = W2.T.econCompute()
  local mv = table.concat(W2.T.econ.move.FlamedYou2 or {}, ",")
  expect(mv:find("fu1", 1, true) ~= nil, "an alt's spare Unicorn Big comes to the main for its 15 (" .. mv .. ")")
end
S.mainstock_keeps_what_it_had = function()
  local W = world({ flow = "alts", me = "o_oFlame3", mainkeep = { Eagle = 2 },
    myPets = mainPets({ P("e1", "Eagle", "Huge"), P("e2", "Eagle", "Huge"), P("e3", "Eagle", "Huge") }),
    peers = { bigAlt("FlamedYou2", 10) } })
  W.T.econ = W.T.econCompute()
  local d = W.T.designate(W.T.inventory(W.myPets), {})
  expect(#d == 1 and d[1].alt == "FlamedYou2", "the main keeps the 2 Huge Eagles it had; only the new one goes (" .. #d .. ")")
  local W2 = world({ flow = "alts", me = "o_oFlame3", mainkeep = { Eagle = 2 }, myPets = mainPets({ P("e1", "Eagle", "Huge") }), peers = { bigAlt("FlamedYou2", 10) } })
  W2.T.econ = W2.T.econCompute()
  expect(#W2.T.designate(W2.T.inventory(W2.myPets), {}) == 0, "below what it had: nothing goes")
end
local function goalAlt(t, g) t.goal = g return t end
S.alt_star_whale = function()
  -- v58 (the user, Dec 8: "give the alts huge whale + some luck or whatever makes most sense"): each alt
  -- keeps one Huge Star Whale from the main's stock; never more, the rest stay on the main
  local W = world({ me = "o_oFlame3", myPets = mainPets({ P("w1", "StarWhale", "Huge"), P("w2", "StarWhale", "Huge"), P("w3", "StarWhale", "Huge"), P("w4", "StarWhale", "Big") }),
    peers = { goalAlt(bigAlt("FlamedYou2", 10), "StarWhale:0/0/1"), goalAlt(bigAlt("PINKYSAYSG", 10), "StarWhale:0/0/2"),
      goalAlt(bigAlt("Lightning_God121", 10, { { "lw", "StarWhale", "Huge" } }), "StarWhale:0/0/1") } })
  W.T.econ = W.T.econCompute()
  local d = W.T.designate(W.T.inventory(W.myPets), {})
  local n = {} for _, x in ipairs(d) do if x.name == "StarWhale" then n[x.alt] = (n[x.alt] or 0) + 1 expect(x.v == "Huge", "a Huge one (" .. tostring(x.id) .. ")") end end
  expect(n.FlamedYou2 == 1 and n.PINKYSAYSG == 1, "one Huge Star Whale each (FY2 " .. tostring(n.FlamedYou2) .. ", PINKY " .. tostring(n.PINKYSAYSG) .. ")")
  expect(not n.Lightning_God121, "an alt that has its one: none")
  local mv = {} for _, id in ipairs(W.T.econ.move.Lightning_God121 or {}) do mv[id] = true end
  expect(not mv.lw, "and its own one is not called back to the main")
  -- an alt says so in its goal
  local Wa = world({})
  expect(Wa.T.goalText():find("StarWhale:0/0/1", 1, true), "an alt's goal asks for one Huge Star Whale (" .. Wa.T.goalText() .. ")")
end
S.derby_team_score = function()
  -- v58: a full alt wears roll speed first, then income, a little luck
  local W = world({})
  local V = { StarWhale = { "rollSpeed", 0.6125 }, Capybara = { "income", 0.35 }, Kitsune = { "luck", 3.5 }, Eagle = { "newFind", 1.75 }, Elephant = { "socialWax", 0.35 } }
  local FU = { caps = function() return { rollSpeed = 0.4, income = 0.5, luck = 3, newFind = 2 } end,
    hcaps = function() return { rollSpeed = 0.5, income = 0.6, luck = 4, newFind = 2.5 } end,
    cosmic = function() return { StarWhale = 0.1 } end,
    stats = function(list)
      local st, soc, hk, cos = {}, {}, {}, {}
      for _, p in ipairs(list) do
        local k, v = V[p.name][1], V[p.name][2]
        hk[k] = true
        if k:sub(1, 6) == "social" then soc[k] = math.max(soc[k] or 0, v) else st[k] = (st[k] or 0) + v end
        if p.name == "StarWhale" then cos[k] = cos[k] or {} cos[k][p.name] = (cos[k][p.name] or 0) + v end
      end
      return st, soc, hk, cos
    end }
  local function sc(a, b, c) return W.T.derbyScore(FU, { { name = a, variant = "Huge" }, { name = b, variant = "Huge" }, { name = c, variant = "Huge" } }) end
  local best = sc("StarWhale", "Capybara", "Capybara")
  expect(best > sc("StarWhale", "Capybara", "Kitsune"), "whale + 2 income over whale + income + luck")
  expect(sc("StarWhale", "Capybara", "Kitsune") > sc("Kitsune", "Eagle", "Elephant"), "over the old luck team")
  expect(sc("Capybara", "Capybara", "Kitsune") < best, "the whale counts")
  local eagle = sc("StarWhale", "Capybara", "Eagle")
  expect(eagle > best, "Dec 24: an Eagle in place of the second income pet")
  expect(eagle > sc("StarWhale", "Eagle", "Kitsune"), "one income pet stays")
  expect(eagle > sc("Capybara", "Capybara", "Eagle"), "the whale stays")
  GENV.SAB_TEAM_EAGLE = false
  expect(sc("StarWhale", "Capybara", "Capybara") > sc("StarWhale", "Capybara", "Eagle"), "off switch: as before")
  GENV.SAB_TEAM_EAGLE = nil
end
S.seahorse_goals = function()
  -- v59 (the user, Dec 10): a Huge Nebula Seahorse on every account, 7 on one alt (trashgame6o9), never more
  local Wa = world({ me = "trashgame6o9" })
  expect(Wa.T.goalText():find("NebulaSeahorse:0/0/7", 1, true), "trashgame6o9 asks for 7 (" .. Wa.T.goalText() .. ")")
  local Wb = world({ me = "PINKYSAYSG" })
  expect(Wb.T.goalText():find("NebulaSeahorse:0/0/1", 1, true), "another alt for 1")
  -- the main: 2 Huge, every alt short: one each out, the main keeps its 1; wanted while short
  local W = world({ me = "o_oFlame3", myPets = mainPets({ P("h1", "NebulaSeahorse", "Huge"), P("h2", "NebulaSeahorse", "Huge") }),
    peers = { goalAlt(bigAlt("FlamedYou2", 10), "NebulaSeahorse:0/0/1"), goalAlt(bigAlt("trashgame6o9", 10), "NebulaSeahorse:0/0/7") } })
  W.T.econ = W.T.econCompute()
  expect(W.T.econ.wanted.NebulaSeahorse, "wanted while short")
  local d = W.T.designate(W.T.inventory(W.myPets), {})
  local n = 0 for _, x in ipairs(d) do if x.name == "NebulaSeahorse" then n = n + 1 end end
  expect(n == 1, "one Huge out, the main keeps its own (" .. n .. ")")
  -- every goal met: not wanted, nothing more fused or handed out
  local l = { P("m1", "NebulaSeahorse", "Huge") }
  for i = 1, 9 do l[#l + 1] = P("c" .. i, "NebulaSeahorse") end
  local W2 = world({ me = "o_oFlame3", myPets = mainPets(l),
    peers = { goalAlt(bigAlt("FlamedYou2", 10, { { "f1", "NebulaSeahorse", "Huge" } }), "NebulaSeahorse:0/0/1"),
      goalAlt(bigAlt("trashgame6o9", 20, { { "t1", "NebulaSeahorse", "Huge" }, { "t2", "NebulaSeahorse", "Huge" }, { "t3", "NebulaSeahorse", "Huge" }, { "t4", "NebulaSeahorse", "Huge" },
        { "t5", "NebulaSeahorse", "Huge" }, { "t6", "NebulaSeahorse", "Huge" }, { "t7", "NebulaSeahorse", "Huge" } }), "NebulaSeahorse:0/0/7") } })
  W2.T.econ = W2.T.econCompute()
  -- v62 (the user, Dec 10: "no cap just keep making huge of seahorse and whales"): the goals are minimums
  expect(W2.T.econ.wanted.NebulaSeahorse or W2.T.econ.lowFirst, "all goals met: still bought (no cap; after the lower pets' shortfalls)")
  expect(W2.T.mainFuse(), "the copies are fused on into more Huges")
end
S.exotic_flow_main = function()
  OLD_EXOTIC = true
  local W = world({ me = "o_oFlame3", myPets = mainPets({ P("e1", "Eagle", "Huge"), P("e2", "Eagle", "Huge"), P("s1", "Snail", "Huge") }),
    peers = { bigAlt("FlamedYou2", 10, { { "fe", "Eagle", "Huge" }, { "fb", "Eagle", "Big" }, { "fw", "StarWhale", "Huge" } }), bigAlt("PINKYSAYSG", 5) } })
  W.T.econ = W.T.econCompute()
  local mv = {} for _, id in ipairs(W.T.econ.move.FlamedYou2 or {}) do mv[id] = true end
  expect(mv.fe and mv.fb and mv.fw, "flip: an alt's spare Exotic Huge, Exotic Big and Star Whale all come to the main")
  local d = W.T.designate(W.T.inventory(W.myPets), {})
  expect(#d == 0, "and the main's Exotic Huges stay on the main (" .. #d .. " handed out)")
end
S.exotic_flow_main_full = function()
  local list = {}
  for i = 1, 205 do list[#list + 1] = P("r" .. i, "Eagle", "Huge") end
  local mp = mainPets(list) mp.maxOwned = 210
  local W = world({ me = "o_oFlame3", myPets = mp, peers = { bigAlt("FlamedYou2", 10, { { "fb", "Eagle", "Big" } }) } })
  W.T.econ = W.T.econCompute()
  W.T.pet.nextAt = 0
  W.T.petTick()
  local t = lastTrade()
  expect(not t or #t.give == 0, "the main full: nothing more comes in (it stays on the alts)")
end
local function mainWith(nonWhaleRocks, exo, whales)
  local l = {}
  for i = 1, nonWhaleRocks do l[#l + 1] = P("r" .. i, "Kangaroo", "Huge") end
  for i = 1, exo do l[#l + 1] = P("e" .. i, "Eagle", "Huge") end
  for i = 1, whales do l[#l + 1] = P("w" .. i, "StarWhale", "Huge") end
  local mp = mainPets(l) mp.maxOwned = 240
  return mp
end
S.main_cap_overflow = function()
  -- 205 pets, no whales: 5 past 200 -> 5 spare Exotic Huges out, FlamedYou2 first
  local W = world({ me = "o_oFlame3", myPets = mainWith(195, 10, 0), peers = { bigAlt("PINKYSAYSG", 5), bigAlt("FlamedYou2", 20) } })
  W.T.econ = W.T.econCompute()
  local d = W.T.designate(W.T.inventory(W.myPets), {})
  local n, toF = 0, 0
  for _, x in ipairs(d) do if x.name == "Eagle" then n = n + 1 if x.alt == "FlamedYou2" then toF = toF + 1 end end end
  expect(n == 5 and toF == 5, "past 200: the 5 extra Exotic Huges go out, to FlamedYou2 (" .. n .. "/" .. toF .. ")")
  local W2 = world({ me = "o_oFlame3", myPets = mainWith(150, 30, 0), peers = { bigAlt("FlamedYou2", 20) } })
  W2.T.econ = W2.T.econCompute()
  expect(#W2.T.designate(W2.T.inventory(W2.myPets), {}) == 0, "under 200: nothing goes")
end
S.main_cap_unicorns_215 = function()
  -- v45 (the user, Dec 2): 30 Huge Unicorns, the cap 215 - the 15 more only for Huge Unicorns
  local function withU(rocks, exo, whales, hu, su)
    local mp = mainWith(rocks, exo, whales)
    for i = 1, hu do table.insert(mp.pets, P("u" .. i, "Unicorn", "Huge")) end
    for i = 1, su or 0 do table.insert(mp.pets, P("s" .. i, "Unicorn", "")) end
    return mp
  end
  local W = world({ me = "o_oFlame3" })
  expect(W.T.MAINSTOCK.Unicorn == 30, "30 Huge Unicorns kept")
  local room = W.T.mainRoomOf(withU(170, 0, 15, 15))
  expect(room == 0, "200 (15 Huge Unicorns): no room for others (" .. room .. ")")
  room = W.T.mainRoomOf(withU(170, 0, 15, 30))
  expect(room == 0, "215 with 30 Huge Unicorns: still no room, none too many (" .. room .. ")")
  room = W.T.mainRoomOf(withU(170, 0, 15, 20, 12))
  expect(room == 0, "Unicorn copies on their way to Huge take none of the 200 (" .. room .. ")")
  room = W.T.mainRoomOf(withU(170, 0, 15, 32))
  expect(room == -2, "past 30 Huge Unicorns they count again (" .. room .. ")")
  room = W.T.mainRoomOf(withU(160, 0, 15, 30))
  expect(room == 10, "the 15 more are not room for Exotics: 10 free only from 10 fewer others (" .. room .. ")")
  local W2 = world({ me = "o_oFlame3", myPets = withU(160, 20, 10, 25), peers = { bigAlt("FlamedYou2", 20) } })
  W2.T.econ = W2.T.econCompute()
  local d = W2.T.designate(W2.T.inventory(W2.myPets), {})
  local exo, uni = 0, 0
  for _, x in ipairs(d) do if x.name == "Eagle" then exo = exo + 1 elseif x.name == "Unicorn" then uni = uni + 1 end end
  expect(exo == 5 and uni == 0, "215 total with 25 Huge Unicorns: 5 Exotic Huges past the 200 go out, no Unicorn (" .. exo .. "/" .. uni .. ")")
end
S.main_cap_whales_past_200 = function()
  -- 200 others + 20 whales: the whales stay past 200, the others make room: 20 Exotic Huges out
  local W = world({ me = "o_oFlame3", myPets = mainWith(170, 30, 20), peers = { bigAlt("FlamedYou2", 10), bigAlt("PINKYSAYSG", 10) } })
  W.T.econ = W.T.econCompute()
  local d = W.T.designate(W.T.inventory(W.myPets), {})
  local exo, wh = 0, 0
  for _, x in ipairs(d) do if x.name == "Eagle" then exo = exo + 1 elseif x.name == "StarWhale" then wh = wh + 1 end end
  expect(exo == 20 and wh == 0, "only Huge whales stay past 200: 20 Exotic Huges out, no whale (" .. exo .. "/" .. wh .. ")")
end
S.main_cap_intake = function()
  OLD_EXOTIC = true
  local W = world({ me = "o_oFlame3", myPets = mainWith(200, 0, 0),
    peers = { bigAlt("FlamedYou2", 10, { { "fe", "Eagle", "Huge" }, { "fb", "Eagle", "Big" }, { "fw", "StarWhale", "Big" } }) } })
  W.T.econ = W.T.econCompute()
  local mv = {} for _, id in ipairs(W.T.econ.move.FlamedYou2 or {}) do mv[id] = true end
  expect(not mv.fe, "at 200: an alt's Exotic Huge stays on the alt")
  expect(mv.fb and mv.fw, "its Exotic Big (to be fused) and a whale still come")
end
S.mainstock_alt_moves = function()
  OLD_EXOTIC = true
  local W = world({ flow = "alts", me = "o_oFlame3", myPets = mainPets({}),
    peers = { bigAlt("FlamedYou2", 10, { { "fe", "Eagle", "Huge" }, { "fb", "Eagle", "Big" }, { "fw", "StarWhale", "Huge" } }) } })
  W.T.econ = W.T.econCompute()
  local mv = {} for _, id in ipairs(W.T.econ.move.FlamedYou2 or {}) do mv[id] = true end
  expect(not mv.fe, "an alt's Exotic Huge stays on the alt (no back and forth)")
  expect(mv.fb, "its Exotic Big goes to the main to be fused on")
  expect(mv.fw, "its Star Whale goes to the main")
end
S.mainstock_full_main_still_hands_out = function()
  local list = {}
  for i = 1, 205 do list[#list + 1] = P("r" .. i, "Kangaroo") end
  list[#list + 1] = P("e1", "Eagle", "Huge")
  local mp = mainPets(list) mp.maxOwned = 210
  local W = world({ flow = "alts", me = "o_oFlame3", myPets = mp, peers = { bigAlt("FlamedYou2", 10, { { "fb", "Eagle", "Big" } }) } })
  W.T.econ = W.T.econCompute()
  W.T.pet.nextAt = 0
  W.T.petTick()
  local t = lastTrade()
  expect(t and #t.get >= 1 and #t.give == 0, "the main at its pet limit still hands an Exotic Huge out, and takes none in (" .. tostring(t and #t.get) .. "/" .. tostring(t and #t.give) .. ")")
end

-- Sushi focus
local function tg(W) local t = {} for k, v in pairs(W.CFG.Targets) do if v then t[#t + 1] = k end end table.sort(t) return table.concat(t, ",") end
DISC_ALL = { sushi = true, ramen = true, soupdumpling = true, lychee = true, starfruit = true, applepie = true }
S.alt_sushi_focus = function()
  local W = world({ stations = 24, busy = 22, noGuild = true })
  W.SAB.IX.disc = DISC_ALL W.T.altTick()
  local t = tg(W)
  expect(t:find("sushi", 1, true) and not t:find("ramen", 1, true), "2 free: Sushi only (" .. t .. ")")
  expect(W.CFG.Best == 0, "the stack's 'anything better' mode is off on an alt")
  local W2 = world({ stations = 24, busy = 19, noGuild = true })
  W2.SAB.IX.disc = DISC_ALL W2.T.altTick()
  t = tg(W2)
  expect(t:find("ramen", 1, true) and t:find("soupdumpling", 1, true) and not t:find("lychee", 1, true), "5 free: + Ramen, Soup Dumpling (" .. t .. ")")
  local W3 = world({ stations = 24, busy = 10, noGuild = true })
  W3.SAB.IX.disc = DISC_ALL W3.T.altTick()
  t = tg(W3)
  expect(t:find("lychee", 1, true) and t:find("starfruit", 1, true), "14 free: + Lychee, Starfruit (" .. t .. ")")
  expect(not t:find("applepie", 1, true), "never an Apple Pie (" .. t .. ")")
  expect(W3.T.takes:find("sushi", 1, true) and W3.T.takes:find("lychee", 1, true), "what it takes is published (" .. W3.T.takes .. ")")
end

S.alt_index_once = function()
  local W = world({ stations = 24, busy = 22, noGuild = true })
  W.SAB.IX.disc = { sushi = true, ramen = true, soupdumpling = true, lychee = true, starfruit = true }
  W.T.altTick()
  expect(W.CFG.Targets.applepie == true, "a good butter still missing in the index is waxed once, with a station free")
end

S.main_routes_by_takes = function()
  local W = world({ me = "o_oFlame3", held = "RamenButter", noGuild = true,
    peers = { { name = "PINKYSAYSG", free = 9, takes = "sushi" }, { name = "Lightning_God121", free = 5, takes = "sushi,ramen,soupdumpling" } } })
  W.T.mainTick()
  expect(W.givenTo and W.givenTo[1] == "Lightning_God121:RamenButter", "a Ramen goes to the alt that takes it, not the one with most room (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  local W2 = world({ me = "o_oFlame3", held = "ApplePieButter", noGuild = true, peers = { { name = "PINKYSAYSG", free = 20, takes = "sushi,ramen" } } })
  W2.T.mainTick()
  expect(W2.givenTo == nil, "an Apple Pie goes to nobody (every alt has bought its upgrades)")
  expect(W2.CFG.Targets.applepie == nil and W2.CFG.Targets.ramen == true and W2.CFG.Targets.sushi == true, "the main keeps (Auto Roll stops on) only what an alt takes")
end

S.main_brings_index_butter = function()
  local W = world({ me = "o_oFlame3", noGuild = true, peers = { { name = "FlamedYou2", free = 2, takes = "sushi", want = "tiramisu" } } })
  W.T.mainTick()
  expect(W.CFG.Targets.tiramisu == true, "an index butter an alt misses is kept")
  W.me:SetAttribute("SquishyEquipped", "TiramisuButter")
  W.T.mainTick()
  expect(W.givenTo and W.givenTo[1] == "FlamedYou2:TiramisuButter", "and brought to it")
end

S.selfroll_waits_for_buy = function()
  local W = world({ stations = 24, busy = 2, pad = "SushiButter", noGuild = true })
  W.T.up.max = true
  W.CFG.Targets.sushi = true
  local did = W.T.selfRoll()
  expect(not did and W.pulls == 0, "a Sushi on the pad: no pull (CHURN buys it first)")
  local W2 = world({ stations = 24, busy = 2, pad = "CookieButter", noGuild = true })
  W2.T.up.max = true
  did = W2.T.selfRoll()
  expect(did and W2.pulls == 1, "junk on the pad: it rolls on")
  local W3 = world({ stations = 24, busy = 22, noGuild = true })
  W3.T.up.max = true
  expect(not W3.T.selfRoll(), "3 or fewer free: no own rolling (kept for the main's Sushis)")
end

S.main_never_sells_sushi = function()
  local W = world({ me = "o_oFlame3", held = "SushiButter", busy = 24, noGuild = true, peers = { { name = "PINKYSAYSG", free = 0 } } })
  for _ = 1, 10 do W.T.mainTick() CLOCK = CLOCK + 60 end
  expect(W.CFG.Targets.sushi == true and not W.givenTo, "no room for 10 min: the Sushi is still kept (never sold)")
  expect(W.T.mode:find("holding a Sushi", 1, true) ~= nil, "and it says so (" .. tostring(W.T.mode) .. ")")
  W2 = world({ me = "o_oFlame3", held = "RamenButter", noGuild = true, peers = { { name = "PINKYSAYSG", free = 0, takes = "sushi" } } })
  for _ = 1, 3 do W2.T.mainTick() CLOCK = CLOCK + 60 end
  expect(W2.CFG.Targets.ramen == nil, "a Ramen nobody takes is let go")
end

S.main_waxes_sushi_when_alts_full = function()
  local W = world({ me = "o_oFlame3", held = "SushiButter", busy = 10, campfire = true, seated = true, noGuild = true, peers = { { name = "PINKYSAYSG", free = 0 } } })
  W.T.mainTick()
  expect(W.CFG.WaxOk and W.CFG.WaxOk.sushi, "every alt full: the main may wax its Sushi")
  expect(W.CFG.Campfire == false, "off the campfire to place it")
  expect(W.T.mode:find("waxing a Sushi here", 1, true) ~= nil, "it says so (" .. tostring(W.T.mode) .. ")")
  expect(not W.givenTo, "nothing given")
  local W2 = world({ me = "o_oFlame3", held = "SushiButter", busy = 10, noGuild = true, peers = { { name = "PINKYSAYSG", free = 2 } } })
  W2.T.mainTick()
  expect(W2.CFG.WaxOk == nil and W2.givenTo and W2.givenTo[1] == "PINKYSAYSG:SushiButter", "an alt with room: it goes there (the alts first)")
end

S.main_farms_itself_when_alts_full = function()
  local W = world({ me = "o_oFlame3", busy = 4, campfire = true, seated = true, noGuild = true, peers = { { name = "PINKYSAYSG", free = 0 } } })
  W.T.mainTick()
  expect(W.CFG.Campfire == false, "stations of its own free: no campfire, it farms")
  expect(W.T.mode:find("farming here", 1, true) ~= nil, "mode (" .. tostring(W.T.mode) .. ")")
  local W2 = world({ me = "o_oFlame3", busy = 24, campfire = false, noGuild = true, peers = { { name = "PINKYSAYSG", free = 0 } } })
  W2.T.mainTick()
  expect(W2.CFG.Campfire == true, "everything busy everywhere: the campfire")
end

S.main_no_wax_for_pass_at_top = function()
  local stackQ = { { kind = "stack", done = false, goal = 6, progress = 0 } }
  local W = world({ me = "o_oFlame3", noGuild = true, pass = { rank = 20, claimed = claimedList(20), quests = stackQ }, busy = 24, peers = { { name = "PINKYSAYSG", free = 0 } } })
  W.T.refreshPass()
  W.T.mainTick()
  expect(W.CFG.NoWax == true, "at the pass's top rank a pass quest is no reason to wax on the main")
  local W2 = world({ me = "o_oFlame3", noGuild = true, pass = { rank = 12, claimed = claimedList(12), quests = stackQ }, busy = 24, peers = { { name = "PINKYSAYSG", free = 0 } } })
  W2.T.refreshPass()
  W2.T.mainTick()
  expect(W2.CFG.NoWax == false, "below it, it is")
end

S.bakery_is_top = function()
  local W = world({ noGuild = true })
  expect(W.T.isTop("CroissantButter") and W.T.isTop("SushiButter"), "Bakery (more than a Sushi) and Sushi are top")
  expect(not W.T.isTop("RamenButter") and not W.T.isTop("ApplePieButter"), "Ramen / Apple Pie are not")
  expect(W.T.altTakes("croissant", 1) and W.T.altTakes("sushi", 1), "an alt always takes a top butter")
  expect(W.T.altTakes("ramen", 4) and not W.T.altTakes("ramen", 3), "a Ramen still weighed against a Sushi (as before)")
  expect(W.T.GOOD.onigiritest and W.T.GOOD.croissant, "Night Market and Bakery butters are good ones")
  expect(W.T.RANK["Bakery"] > W.T.RANK["Night Market"] and W.T.RANK["Night Market"] > W.T.RANK["Picnic"], "rarity order: Picnic < Night Market < Bakery")
  local W2 = world({ me = "o_oFlame3", held = "CroissantButter", busy = 10, campfire = true, seated = true, noGuild = true, peers = { { name = "PINKYSAYSG", free = 0 } } })
  W2.T.mainTick()
  expect(W2.CFG.WaxOk and W2.CFG.WaxOk.croissant and W2.CFG.WaxOk.sushi, "every alt full: the main may wax a Croissant too")
  expect(W2.CFG.Targets.croissant == true and not W2.givenTo, "kept, nothing given")
  local W3 = world({ me = "o_oFlame3", held = "CroissantButter", busy = 24, noGuild = true, peers = { { name = "PINKYSAYSG", free = 0 } } })
  for _ = 1, 10 do W3.T.mainTick() CLOCK = CLOCK + 60 end
  expect(W3.CFG.Targets.croissant == true, "no room anywhere for 10 min: still kept (never sold)")
  local W4 = world({ me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, peers = { { name = "PINKYSAYSG", free = 2 } } })
  W4.T.mainTick()
  expect(W4.givenTo and W4.givenTo[1] == "PINKYSAYSG:CroissantButter", "an alt with room: it goes there")
end

-- best only (team v32): in this stand-in the best butter is the Croissant (income 48)
local function stackOf(n, name, cap)
  local e = {}
  for i = 1, n do e[i] = { name = name, glaze = "" } end
  return { entries = e, capacity = cap or 150 }
end
S.best_only_alt = function()
  local W = world({ best = true, stations = 24, busy = 10, noGuild = true })
  W.T.altTick()
  expect(W.T.BEST == "croissant", "the best butter is the one earning most (" .. tostring(W.T.BEST) .. ")")
  expect(W.CFG.Targets.croissant == true and W.T.takes == "croissant", "an alt takes the best butter (" .. tostring(W.T.takes) .. ")")
  expect(not W.CFG.Targets.sushi and not W.CFG.Targets.ramen and not W.CFG.Targets.applepie, "and nothing else: no Sushi, no Ramen")
  expect(W.CFG.Targets.pecanpie == true, "Limiteds still kept (they go to the main)")
  local stackQ = { { kind = "stack", done = false, goal = 6, progress = 0 } }
  local W2 = world({ best = true, stations = 24, busy = 10, noGuild = true, pass = { rank = 8, claimed = claimedList(8), quests = stackQ } })
  W2.T.refreshPass()
  W2.T.altTick()
  expect(not W2.CFG.Targets.cookie and not W2.CFG.Targets.sushi, "a pass stack quest waits for the best butter too")
  expect(W2.T.mode:find("best only", 1, true) ~= nil, "mode says so (" .. tostring(W2.T.mode) .. ")")
end
S.best_only_main_first = function()
  local W = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(40, "SushiButter"),
    peers = { { name = "FlamedYou2", free = 6 }, { name = "PINKYSAYSG", free = 9 } } })
  W.T.mainTick()
  expect(not W.givenTo, "the main's stack is not full of the best yet: it keeps it")
  expect(W.CFG.WaxOk and W.CFG.WaxOk.croissant, "and waxes it here")
  expect(W.T.mode:find("waxing the", 1, true) ~= nil, "mode (" .. tostring(W.T.mode) .. ")")
  local W2 = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 24, noGuild = true, stack = stackOf(40, "SushiButter"),
    peers = { { name = "PINKYSAYSG", free = 9 }, { name = "FlamedYou2", free = 2 } } })
  W2.T.mainTick()
  expect(W2.givenTo and W2.givenTo[1] == "FlamedYou2:CroissantButter", "the main's stations all busy: FlamedYou2 first, before an alt with more room")
end
S.best_only_main_full = function()
  local W = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "PINKYSAYSG", free = 9 }, { name = "FlamedYou2", free = 3 } } })
  W.T.mainTick()
  expect(not (W.CFG.WaxOk and W.CFG.WaxOk.croissant), "the main's stack is full of the best: not waxed here")
  expect(W.givenTo and W.givenTo[1] == "FlamedYou2:CroissantButter", "it goes to FlamedYou2")
  local W2 = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "PINKYSAYSG", free = 9 }, { name = "FlamedYou2", free = 0 } } })
  W2.T.mainTick()
  expect(W2.givenTo and W2.givenTo[1] == "PINKYSAYSG:CroissantButter", "FlamedYou2 full: the next account")
  local W3 = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "PINKYSAYSG", free = 0, fill = 150 }, { name = "FlamedYou2", free = 0, fill = 150 } } })
  W3.T.mainTick()
  expect(W3.CFG.WaxOk and W3.CFG.WaxOk.croissant and not W3.givenTo, "every alt full of them: waxed here (a glaze upgrade)")
  local W4 = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 24, noGuild = true, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "PINKYSAYSG", free = 0, holding = "CroissantButter" }, { name = "FlamedYou2", free = 0, fill = 150 } } })
  for _ = 1, 10 do W4.T.mainTick() CLOCK = CLOCK + 60 end
  expect(W4.CFG.Targets.croissant == true and not W4.givenTo, "no room anywhere for 10 min: still kept, never sold")
end
S.best_only_main_drops_rest = function()
  local W = world({ best = true, me = "o_oFlame3", busy = 10, noGuild = true, stack = stackOf(40, "SushiButter"), peers = { { name = "PINKYSAYSG", free = 3 } } })
  W.CFG.Targets.sushi, W.CFG.Targets.ramen = true, true
  W.T.mainTick()
  expect(W.CFG.Targets.croissant == true and not W.CFG.Targets.sushi and not W.CFG.Targets.ramen, "the main keeps the best only (Sushi / Ramen ticks gone)")
  expect(W.CFG.Targets.pecanpie == true, "Limiteds kept")
  local W2 = world({ best = true, me = "o_oFlame3", held = "SushiButter", busy = 10, noGuild = true, stack = stackOf(40, "SushiButter"), peers = { { name = "PINKYSAYSG", free = 3 } } })
  W2.T.mainTick()
  expect(not W2.givenTo, "a Sushi is not handed to an alt any more")
  local stackQ = { { kind = "stack", done = false, goal = 6, progress = 0 } }
  local W3 = world({ best = true, me = "o_oFlame3", held = "CookieButter", noGuild = true, stack = stackOf(40, "SushiButter"), busy = 10, pass = { rank = 12, claimed = claimedList(12), quests = stackQ }, peers = { { name = "PINKYSAYSG", free = 0 } } })
  W3.T.refreshPass()
  W3.T.mainTick()
  expect(W3.CFG.NoWax == true and not (W3.CFG.WaxOk and W3.CFG.WaxOk.cookie), "a pass quest does not make the main wax junk")
end
S.best_only_guild = function()
  local W = world({ best = true, held = "CookieButter", tasks = { q("giveTo3", "giveTo", 3, 0) }, peers = { { name = "PINKYSAYSG", free = 4, cash = 1 } } })
  W.T.refreshClan()
  expect(not W.T.guildPass("CookieButter"), "junk is not passed on for a guild give quest")
  local did = W.T.guildTick()
  expect(not did and not W.givenTo, "nor given by the guild tick")
  local W2 = world({ best = true, me = "Trashgame6o9o", tasks = { q("giveTo3", "giveTo", 3, 0) }, peers = { { name = "PINKYSAYSG", free = 4 }, { name = "FlamedYou2", free = 1 } } })
  W2.T.refreshClan()
  W2.me:SetAttribute("SquishyEquipped", "CroissantButter")
  expect(W2.T.guildPass("CroissantButter"), "the best butter is")
  W2.T.guildTick(true)
  expect(W2.givenTo and W2.givenTo[1] == "FlamedYou2:CroissantButter", "to FlamedYou2 first (" .. tostring(W2.givenTo and W2.givenTo[1]) .. ")")
end

-- v42 (the user, Nov 29): "do not try to farm glaze on any alts" - the alts get full stacks of the best
-- butter first, then the main farms glazes; a full alt keeps rolling and passes what it rolls on
S.fill_alt_full_no_wax = function()
  local W = world({ best = true, stations = 24, busy = 4, noGuild = true, stack = stackOf(150, "CroissantButter") })
  W.T.altTick()
  expect(W.T.full == true, "150 of 150 best: full")
  expect(W.CFG.NoWax == true and not (W.CFG.WaxOk and W.CFG.WaxOk.croissant), "a full alt waxes no more of them (no glaze farm on alts)")
  expect(W.CFG.Targets.croissant == true, "but keeps them (never sold)")
  expect(not tostring(W.T.takes):find("croissant", 1, true), "and does not say it takes them (" .. tostring(W.T.takes) .. ")")
  expect(W.T.mode:find("full", 1, true) ~= nil, "mode says so (" .. tostring(W.T.mode) .. ")")
  local W2 = world({ best = true, stations = 24, busy = 4, noGuild = true, stack = stackOf(120, "CroissantButter") })
  W2.T.altTick()
  expect(not W2.T.full and W2.CFG.NoWax == false and W2.T.takes == "croissant", "120 of 150: it still waxes them")
end
S.fill_status_line = function()
  local W = world({ best = true, stations = 24, busy = 0, noGuild = true, stack = stackOf(97, "CroissantButter") })
  W.T.altTick()
  W.T.writeMe()
  local body = FS["SAB/team/FlamedYou2.txt"] or ""
  expect(body:find("fill=97", 1, true) and body:find("fcap=150", 1, true), "the status line carries the fill (" .. body:sub(1, 0) .. ")")
end
S.fill_main_skips_full_alt = function()
  local W = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "FlamedYou2", free = 6, fill = 173 }, { name = "PINKYSAYSG", free = 2, fill = 108 } } })
  W.T.mainTick()
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:CroissantButter", "FlamedYou2 is full of them: the next alt (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
end
S.fill_main_waits_for_alts = function()
  local W = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "FlamedYou2", free = 6, fill = 150 }, { name = "PINKYSAYSG", free = 0, fill = 108, holding = "CroissantButter" } } })
  W.T.mainTick()
  expect(not W.givenTo, "nobody with a free station needs it: not given (not to the full FlamedYou2 either)")
  expect(W.CFG.WaxOk and W.CFG.WaxOk.croissant, "v43: every alt short of them busy (and holding one) - the main glaze-farms in the meantime")
  FS["SAB/team/PINKYSAYSG.txt"] = FS["SAB/team/PINKYSAYSG.txt"]:gsub("holding=CroissantButter", "holding=")
  expect(W.T.mode:find("waxing", 1, true) ~= nil, "mode (" .. tostring(W.T.mode) .. ")")
  FS["SAB/team/PINKYSAYSG.txt"] = FS["SAB/team/PINKYSAYSG.txt"]:gsub("free=0", "free=1")
  W.me:SetAttribute("SquishyEquipped", "CroissantButter")
  W.T.mainTick()
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:CroissantButter", "a station of the alt short of them frees: the next one goes there")
  local W2 = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "FlamedYou2", free = 0, fill = 160 }, { name = "PINKYSAYSG", free = 0, fill = 150 } } })
  W2.T.mainTick()
  expect(W2.CFG.WaxOk and W2.CFG.WaxOk.croissant and not W2.givenTo, "every alt full (waxing ones counted): the main farms glazes for itself")
end
S.fill_full_alt_passes_on = function()
  local function main(free, holding) return { name = "o_oFlame3", role = "main", free = free, holding = holding } end
  local W = world({ best = true, stations = 24, busy = 4, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { main(3), { name = "Lightning_God121", free = 0, fill = 92 }, { name = "PINKYSAYSG", free = 2, fill = 108 } } })
  W.T.altTick()
  local did = W.T.bestPass()
  expect(did and W.givenTo and W.givenTo[1] == "PINKYSAYSG:CroissantButter", "a full alt passes it to an alt short of them with a station (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  local W2 = world({ best = true, stations = 24, busy = 4, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { main(3), { name = "PINKYSAYSG", free = 2, fill = 150 } } })
  W2.T.altTick()
  W2.T.bestPass()
  expect(W2.givenTo and W2.givenTo[1] == "o_oFlame3:CroissantButter", "every alt full: to the main (its glaze farm)")
  local W3 = world({ best = true, stations = 24, busy = 4, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { main(3), { name = "PINKYSAYSG", free = 0, fill = 120 } } })
  W3.T.altTick()
  W3.T.bestPass()
  expect(W3.givenTo and W3.givenTo[1] == "PINKYSAYSG:CroissantButter", "v43: the alt short of them is busy but its hands are free - it holds it for its next station")
  local W6 = world({ best = true, stations = 24, busy = 4, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { main(3), { name = "PINKYSAYSG", free = 0, fill = 120, holding = "CroissantButter" } } })
  W6.T.altTick()
  W6.T.bestPass()
  expect(W6.givenTo and W6.givenTo[1] == "o_oFlame3:CroissantButter", "v43: it holds one already - to the main meanwhile (its glaze farm)")
  local W4 = world({ best = true, stations = 24, busy = 4, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { main(0), { name = "PINKYSAYSG", free = 0, fill = 150 } } })
  W4.T.altTick()
  W4.T.bestPass()
  expect(not W4.givenTo and W4.CFG.Targets.croissant == true, "the main has no free station either: held, never sold")
  local W5 = world({ best = true, stations = 24, busy = 4, noGuild = true, held = "CroissantButter", stack = stackOf(100, "CroissantButter"),
    peers = { main(3), { name = "PINKYSAYSG", free = 2, fill = 90 } } })
  W5.T.altTick()
  expect(not W5.T.bestPass() and not W5.givenTo, "an alt still short of them keeps and waxes its own")
end
S.fill_pad_waits = function()
  local W = world({ best = true, stations = 24, busy = 4, noGuild = true, pad = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 0 }, { name = "PINKYSAYSG", free = 3, fill = 150 } } })
  GENV.SAB_TEAM_ALTGLAZE = false -- (the rule before v59's glaze farm on full alts)
  W.T.altTick()
  W.T.bestPass()
  expect(W.T.bp.held == true and (W.SAB.S.lastBuyAt or 0) > os.clock(), "nobody can take it: CHURN's buy is held off (it stays on the pad)")
  expect(W.T.mode:find("pad", 1, true) ~= nil, "mode (" .. tostring(W.T.mode) .. ")")
  FS["SAB/team/o_oFlame3.txt"] = FS["SAB/team/o_oFlame3.txt"]:gsub("free=0", "free=2")
  W.T.bestPass()
  expect(W.T.bp.held == false and W.SAB.S.lastBuyAt == 0, "the main has a free station now: CHURN buys it")
  -- every station of this alt busy: CHURN would not buy, so it is bought here and passed on
  local W2 = world({ best = true, stations = 6, busy = 6, noGuild = true, pad = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 0 }, { name = "PINKYSAYSG", free = 3, fill = 100 } } })
  W2.T.altTick()
  expect(W2.T.bestPass() and W2.me:GetAttribute("SquishyEquipped") == "CroissantButter", "bought off the pad with no station of its own free")
  CLOCK = CLOCK + 30
  W2.T.bestPass()
  expect(W2.givenTo and W2.givenTo[1] == "PINKYSAYSG:CroissantButter", "then passed on (" .. tostring(W2.givenTo and W2.givenTo[1]) .. ")")
  local W3 = world({ best = true, stations = 6, busy = 6, noGuild = true, pad = "CroissantButter", cash = 1e18, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "PINKYSAYSG", free = 3, fill = 100 } } })
  W3.T.altTick()
  W3.T.bestPass()
  expect(W3.me:GetAttribute("SquishyEquipped") == nil, "never bought without the money")
end
S.fill_full_alt_rolls = function()
  local W = world({ best = true, stations = 6, busy = 6, noGuild = true, stack = stackOf(150, "CroissantButter") })
  W.T.up.max = true
  W.T.altTick()
  expect(W.T.selfRoll(), "a full alt rolls with every station busy too (what it rolls is passed on)")
  local W2 = world({ best = true, stations = 6, busy = 6, noGuild = true, stack = stackOf(120, "CroissantButter") })
  W2.T.up.max = true
  W2.T.altTick()
  expect(not W2.T.selfRoll(), "one still short of them with no station free waits")
end
S.fill_guild_skips_full = function()
  local W = world({ best = true, me = "Trashgame6o9o", tasks = { q("giveTo3", "giveTo", 3, 0) },
    peers = { { name = "FlamedYou2", free = 3, fill = 173 }, { name = "PINKYSAYSG", free = 1, fill = 40 } } })
  W.T.refreshClan()
  W.me:SetAttribute("SquishyEquipped", "CroissantButter")
  W.T.guildTick(true)
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:CroissantButter", "the guild give skips an alt full of them (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
end

S.fill_queue_in_hand = function()
  -- v43: every alt short of the best busy: one with empty hands holds it for its next free station
  local W = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "FlamedYou2", free = 6, fill = 174 }, { name = "PINKYSAYSG", free = 0, fill = 110 }, { name = "Lightning_God121", free = 0, fill = 94, claimwait = true } } })
  W.T.mainTick()
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:CroissantButter", "queued into PINKYSAYSG's hands (not the full FlamedYou2, not LG whose rank 20 claim waits) (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  expect(not (W.CFG.WaxOk and W.CFG.WaxOk.croissant), "not waxed on the main while an alt can hold it")
  local W2 = world({ best = true, held = "CroissantButter", stations = 24, busy = 24, noGuild = true, stack = stackOf(110, "CroissantButter") })
  for _ = 1, 3 do W2.T.altTick() CLOCK = CLOCK + 60 end
  expect(W2.CFG.Targets.croissant == true and W2.CFG.NoWax == false, "the alt keeps it for its next station (never sold)")
end

S.pause_main_for_new_rarity = function()
  -- v46 (the user, Dec 5): from 12:00 the main waxes no more of the best, so its stations are free for
  -- one of each new butter; the index still waxes; it ends once the new ones are all waxing / indexed
  local full = { { name = "FlamedYou2", free = 24, fill = 150 }, { name = "PINKYSAYSG", free = 24, fill = 150 } }
  local W0 = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"), peers = full })
  W0.T.mainTick()
  expect(W0.CFG.WaxOk and W0.CFG.WaxOk.croissant, "before 12:00: waxed as before")
  expect(FS["SAB/team/si_known.txt"] and FS["SAB/team/si_known.txt"]:find("CroissantButter", 1, true), "the butters known before the update are written down")
  local W = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"), peers = full, time = 1796493600 + 60 })
  W.SAB.IX.need = { ramen = true }
  W.T.mainTick()
  expect(not (W.CFG.WaxOk and W.CFG.WaxOk.croissant), "from 12:00: no more of the best waxed on the main")
  expect(W.CFG.WaxOk and W.CFG.WaxOk.ramen, "its index still waxes")
  expect(W.CFG.Targets.croissant == true and not W.givenTo, "the held one is kept, never sold")
  expect(W.T.mode:find("kept free", 1, true) ~= nil, "mode (" .. tostring(W.T.mode) .. ")")
  -- after the update: a butter not in the list is new; once it is waxing the pause ends
  local known = {}
  for n in pairs({ CroissantButter = 1, SushiButter = 1, CookieButter = 1, MangoButter = 1, TiramisuButter = 1, ApplePieButter = 1, StarfruitButter = 1, LycheeButter = 1, SoupDumplingButter = 1, OnigiriTestButter = 1 }) do known[#known + 1] = n end
  local W2 = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"), peers = full,
    time = 1796493600 + 7200, fs = { ["SAB/team/si_known.txt"] = table.concat(known, "\n") } })
  expect(W2.T.newButters.ramen == "RamenButter", "a butter the list misses is new (" .. tostring(W2.T.newButters.ramen) .. ")")
  W2.SAB.IX.need = { ramen = true }
  W2.T.mainTick()
  expect(not (W2.CFG.WaxOk and W2.CFG.WaxOk.croissant), "a new one not waxing yet: still paused")
  W2.SAB.IX.need = {}
  W2.T.mainTick()
  expect(W2.CFG.WaxOk and W2.CFG.WaxOk.croissant and W2.T.pauseDone, "every new one waxing: the best is waxed again")
  expect(FS["SAB/team/si_known.txt"]:find("RamenButter", 1, true), "and the list now has them")
  local W3 = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"), peers = full, time = 1796515200 + 1 })
  W3.T.mainTick()
  expect(W3.CFG.WaxOk and W3.CFG.WaxOk.croissant, "18:00 at the latest: waxed again")
end
S.ranks_follow_the_game = function()
  local W = world({})
  expect(W.T.RANK.Bakery and W.T.RANK["Night Market"] and W.T.RANK.Bakery > W.T.RANK["Night Market"], "Bakery above Night Market")
  local n = 0 for _ in pairs(W.T.RANK) do n = n + 1 end
  expect(n >= 12, "every rarity ranked (" .. n .. ")")
end

S.pause_alts_roll_on = function()
  -- v47 (the user, Dec 5): while the main's wax pause runs, a full alt neither keeps nor waits for the
  -- best butter (one in hand is sold, rolls go on) - its Derby points do not stall
  local W = world({ best = true, stations = 24, busy = 0, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 10, pause = true }, { name = "PINKYSAYSG", free = 24, fill = 150 } } })
  W.T.altTick()
  expect(W.T.dropBest == true and W.CFG.Targets.croissant == nil, "main paused: the best is not kept on a full alt")
  expect(not W.T.bestPass() and not W.givenTo and W.T.bp.held == false, "not passed, no pad hold")
  local W2 = world({ best = true, stations = 24, busy = 0, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 10 }, { name = "PINKYSAYSG", free = 24, fill = 150 } } })
  W2.T.altTick()
  expect(not W2.T.dropBest and W2.CFG.Targets.croissant == true, "no pause: kept as before")
  -- v57 (Dec 8): every account full of the best, the main too: nobody will take it - rolled past, sold
  local W5 = world({ best = true, stations = 24, busy = 0, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 0, fill = 174, fcap = 150 }, { name = "PINKYSAYSG", free = 24, fill = 150, fcap = 150 } } })
  GENV.SAB_TEAM_ALTGLAZE = false
  W5.T.altTick()
  expect(W5.T.dropBest == true and W5.CFG.Targets.croissant == nil, "everyone full: the best is not kept on a full alt")
  local W6 = world({ best = true, stations = 24, busy = 0, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 0, fill = 174, fcap = 150 }, { name = "PINKYSAYSG", free = 24, fill = 120, fcap = 150 } } })
  W6.T.altTick()
  expect(not W6.T.dropBest and W6.CFG.Targets.croissant == true, "an alt still short: kept for it")
  local W3 = world({ best = true, stations = 24, busy = 0, noGuild = true, stack = stackOf(100, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 10, pause = true } } })
  W3.T.altTick()
  expect(W3.CFG.Targets.croissant == true, "an alt still short of them keeps waxing them")
  local W4 = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 10, noGuild = true, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "PINKYSAYSG", free = 24, fill = 150 } }, time = 1796493600 + 60 })
  W4.T.mainTick()
  W4.T.writeMe()
  expect((FS["SAB/team/o_oFlame3.txt"] or ""):find("pause=true", 1, true), "the main says it is paused")
end

S.advent_doors = function()
  -- v49 (Dec 5): every door the account can open is opened; refused ones are not asked again
  local W = world({ me = "o_oFlame3", advent = { today = 5, opened = { [2] = true }, refuse = { [4] = true } } })
  W.T.adventTick()
  expect(W.opens == "1;3;4;5;", "doors 1, 3, 4, 5 tried, 2 was open (" .. tostring(W.opens) .. ")")
  expect(W.adv.opened[1] and W.adv.opened[3] and W.adv.opened[5] and not W.adv.opened[4], "opened all but the refused one")
  CLOCK = CLOCK + 400
  W.opens = nil
  W.T.adventTick()
  -- (v96) a door refused for another reason than "missed" is asked again; opened ones are not
  expect(W.opens == "4;", "only the refused door asked again (" .. tostring(W.opens) .. ")")
end
S.advent_butter_main_first = function()
  -- the 20-door Limited: the main claims its own; an alt only once the main's came into the hand,
  -- and then only with the main here, hands empty - straight to the main
  local twenty = {} for i = 1, 20 do twenty[i] = true end
  local Wa = world({ advent = { today = 20, opened = twenty }, peers = { MAINP() } })
  Wa.T.adventTick()
  expect(not Wa.butterClaims, "an alt does not claim before the main did")
  local Wm = world({ me = "o_oFlame3", advent = { today = 20, opened = twenty } })
  Wm.T.adventTick()
  expect(Wm.butterClaims == 1 and Wm.me:GetAttribute("SquishyEquipped") == "PecanPieButter", "the main claims its own")
  expect((FS["SAB/team/advent_hand.txt"] or ""):find("hand", 1, true) == 1, "and notes it came into the hand")
  local hand = FS["SAB/team/advent_hand.txt"]
  local Wa2 = world({ advent = { today = 20, opened = twenty }, peers = { MAINP() }, fs = { ["SAB/team/advent_hand.txt"] = hand } })
  Wa2.T.adventTick()
  expect(Wa2.butterClaims == 1, "then an alt claims")
  expect(Wa2.givenTo and Wa2.givenTo[1]:find("^o_oFlame3:") ~= nil, "and takes it straight to the main (" .. tostring(Wa2.givenTo and Wa2.givenTo[1]) .. ")")
  local Wa3 = world({ held = "CroissantButter", advent = { today = 20, opened = twenty }, peers = { MAINP() }, fs = { ["SAB/team/advent_hand.txt"] = hand } })
  Wa3.T.adventTick()
  expect(not Wa3.butterClaims, "hands full: waits")
  local Wa4 = world({ advent = { today = 20, opened = twenty }, fs = { ["SAB/team/advent_hand.txt"] = hand } })
  Wa4.T.adventTick()
  expect(not Wa4.butterClaims, "the main not here: waits")
end

S.free_auto_roll = function()
  -- v50: the update made Auto Roll free; an alt without the pass switches it on (top rarity as its stop)
  local W = world({})
  new("RemoteEvent", "AutoRollAction", W.RS.Remotes)
  W.me:SetAttribute("AutoRollFree", true)
  W.me:SetAttribute("AutoRoll", false)
  W.me:SetAttribute("AutoRollStop", "Mythic")
  W.SAB.IX.rulesNow = function() return "butters:CroissantButter" end
  W.SAB.IX.canon = function(x) return x end
  W.T.freeAutoRoll()
  local seen = {}
  for _, c in ipairs(CALLS) do if c.name == "AutoRollAction" then seen[#seen + 1] = tostring(c.args[1]) .. ":" .. tostring(c.args[2]) end end
  local txt = table.concat(seen, " ")
  expect(txt:find("Toggle:true", 1, true) and txt:find("Stop:" .. W.T.RANKS[#W.T.RANKS], 1, true), "top stop and on (" .. txt .. ")")
  -- on and paused (a crate / a top butter): after 6 s one lever pull starts it again
  W.me:SetAttribute("AutoRollOn", true)
  W.T.up.max = true
  W.me:SetAttribute("AutoRollPaused", nil)
  expect(not W.T.selfRoll(), "running: no lever pull")
  W.me:SetAttribute("AutoRollPaused", "Auto Roll stopped: a crate")
  expect(not W.T.selfRoll(), "just paused: waits")
  CLOCK = CLOCK + 7
  W.T.self.at = 0
  expect(W.T.selfRoll(), "paused 6 s: the lever")
  local W2 = world({ me = "o_oFlame3" })
  new("RemoteEvent", "AutoRollAction", W2.RS.Remotes)
  W2.me:SetAttribute("AutoRollFree", true)
  expect(not W2.T.freeAutoRoll(), "not the main (it has the pass)")
  local W3 = world({})
  W3.me:SetAttribute("AutoRollFree", false)
  expect(not W3.T.freeAutoRoll(), "nothing without the free one")
end

S.housekeep = function()
  -- v54: memory limit 1600 on every account, its config saved (so the next join loads today's choices)
  local W = world({})
  local saved
  W.SAB.saveConfig = function(n) saved = n end
  W.SAB.CFG.MemLimit = 1200
  FS["SAB/team/gxp_on_" .. W.T.me .. ".txt"] = "done" -- (v59's one-time guild XP switch already made)
  W.T.housekeep()
  expect(W.SAB.CFG.MemLimit == 1600, "memory limit 1600")
  expect(saved == nil, "not saved in the first 2 min")
  CLOCK = CLOCK + 200
  W.T.housekeep()
  expect(saved == "acct_FlamedYou2", "then saved as its own config (" .. tostring(saved) .. ")")
end

S.ar_unstick = function()
  -- v56 (the user, Dec 7): Auto Roll stopped after a crate with a butter nobody wants on the pad ->
  -- one lever pull; never over a wanted one, with full hands, or more than every 15 s
  local W = world({ me = "o_oFlame3", pad = "SushiButter", noGuild = true })
  W.me:SetAttribute("AutoRollOn", true)
  W.SAB.CFG.Targets = {}
  W.T.arUnstick()
  expect(W.T.unstick.pulls == 0, "a fresh pad: waits")
  CLOCK = CLOCK + 21
  expect(W.T.arUnstick() and W.T.unstick.pulls == 1, "the same unwanted butter 20 s: pulled")
  W.me:SetAttribute("AutoRollPaused", "Auto Roll stopped: a crate")
  W.T.arUnstick()
  CLOCK = CLOCK + 9
  expect(not W.T.arUnstick(), "not again within 15 s")
  CLOCK = CLOCK + 10
  expect(W.T.arUnstick() and W.T.unstick.pulls == 2, "stopped 8 s+: pulled")
  local W2 = world({ me = "o_oFlame3", pad = "CroissantButter", noGuild = true })
  W2.me:SetAttribute("AutoRollOn", true)
  W2.SAB.CFG.Targets = { croissant = true }
  W2.me:SetAttribute("AutoRollPaused", "stopped")
  W2.T.arUnstick() CLOCK = CLOCK + 30
  expect(not W2.T.arUnstick(), "a wanted butter on the pad: never pulled (CHURN buys it)")
  local W3 = world({ me = "o_oFlame3", pad = "SushiButter", held = "CookieButter", noGuild = true })
  W3.me:SetAttribute("AutoRollOn", true)
  W3.SAB.CFG.Targets = {}
  W3.T.arUnstick() CLOCK = CLOCK + 30
  expect(not W3.T.arUnstick(), "full hands: not pulled")
end
S.hold_roll_pulls = function() -- (Dec 25) every station busy, the best butter in hand: the lever is really pulled
  local W = world({ best = true, held = "CroissantButter", busy = 24, stations = 24 })
  W.T.clan.inClan = true
  W.SAB.S.running = true
  W.pulls = 0
  W.T.derbyPullOn = function() return true end
  W.leverPrompt._props.Enabled = true
  W.T.dp.nextAt = 0
  expect(W.T.holdPullStep() == true and W.pulls == 1, "pulled with the butter in hand (" .. tostring(W.pulls) .. ")")
  W.T.derbyPull()
  expect(W.pulls == 1, "CHURN's own empty-handed pull still stops for full hands")
end
S.derby_fast_pull = function() -- (Dec 24) pulls the moment the lever is ready, never over a wanted butter
  local W = world({})
  W.T.clan.inClan = true
  W.SAB.S.running = true
  W.pulls = 0
  W.leverPrompt._props.Enabled = false
  local t0 = CLOCK
  local realWait = task.wait
  task.wait = function(n) local r = realWait(n) if CLOCK - t0 >= 0.4 then W.leverPrompt._props.Enabled = true end return r end
  W.T.derbyPull()
  task.wait = realWait
  expect(W.pulls == 1 and CLOCK - t0 < 1.0, ("waited for the lever and pulled at once (%d, %.2f s)"):format(W.pulls, CLOCK - t0))
  W.leverPrompt._props.Enabled = false
  t0 = CLOCK
  W.T.derbyPull()
  expect(W.pulls == 1 and CLOCK - t0 < 1.2 and W.T.dp.nextAt > os.clock(), "gives the turn back after 0.8 s")
  W.leverPrompt._props.Enabled = true
  -- the roll event names a wanted butter before the pad shows it
  local tk = (type(tick) == "function") and tick or os.clock
  local best = next(W.SAB.CFG.Targets) or "mooncake"
  W.SAB.CFG.Targets[best] = true
  W.SAB.EV = { name = best .. "Butter", at = tk() }
  W.pulls = 0
  W.T.derbyPull()
  expect(W.pulls == 0, "a wanted butter is landing: not rolled away")
  W.SAB.EV.at = tk() - 5
  W.T.derbyPull()
  expect(W.pulls == 1, "an old roll no longer holds it")
  W.SAB.EV = { name = "SugarButter", at = tk() }
  GENV.SAB_TEAM_FASTPULL = false
  W.leverPrompt._props.Enabled = false
  t0 = CLOCK
  W.T.derbyPull()
  expect(CLOCK == t0 and W.pulls == 1, "switched off: the old way (no waiting in the pull)")
  GENV.SAB_TEAM_FASTPULL = nil
end
S.derby_pull = function()
  -- v57 (the user, Dec 7: the fastest Derby points on every account): an alt in a guild pulls its lever
  -- by hand (~40 rolls a minute) instead of the free Auto Roll (~8); the main keeps its paid one
  local W = world({})
  W.T.clan.inClan = true
  expect(W.T.derbyPullOn(), "an alt in a guild: on")
  GENV.SAB_TEAM_DERBYPULL = false
  expect(not W.T.derbyPullOn(), "getgenv off switch")
  GENV.SAB_TEAM_DERBYPULL = nil
  local Wm = world({ me = "o_oFlame3" })
  Wm.T.clan.inClan = true
  expect(not Wm.T.derbyPullOn(), "not the main (paid Auto Roll, as fast)")
  local Wn = world({ noGuild = true })
  expect(not Wn.T.derbyPullOn(), "not outside a guild")
  -- the free Auto Roll is switched off at the lever
  W = world({})
  W.T.clan.inClan = true
  new("RemoteEvent", "AutoRollAction", W.RS.Remotes)
  W.me:SetAttribute("AutoRollFree", true)
  W.me:SetAttribute("AutoRoll", false)
  W.me:SetAttribute("AutoRollOn", true)
  CALLS = {}
  W.T.freeAutoRoll()
  local seen = {}
  for _, c in ipairs(CALLS) do if c.name == "AutoRollAction" then seen[#seen + 1] = tostring(c.args[1]) .. ":" .. tostring(c.args[2]) end end
  expect(table.concat(seen, " "):find("Toggle:false", 1, true), "free Auto Roll switched off (" .. table.concat(seen, " ") .. ")")
  expect(not table.concat(seen, " "):find("Toggle:true", 1, true), "and not on again")
  W.me:SetAttribute("AutoRollOn", false)
  -- due: nothing else to do
  W.SAB.CFG.Help, W.SAB.CFG.Collect = false, false
  expect(W.T.derbyDue(), "due with empty hands and the Auto Roll off")
  W.me:SetAttribute("SquishyEquipped", "CookieButter")
  expect(not W.T.derbyDue(), "not with full hands")
  W.me:SetAttribute("SquishyEquipped", nil)
  W.SAB.CFG.Help = true
  W.SAB.HX = { nextAt = 0 }
  expect(not W.T.derbyDue(), "a help round is due: CHURN helps first (6 points)")
  W.SAB.HX.nextAt = os.clock() + 60
  expect(W.T.derbyDue(), "help not due: pulls")
  W.SAB.S.running = false
  expect(not W.T.derbyDue(), "not while the farm is held")
  W.SAB.S.running = true
  -- the pull
  W.pulls = 0
  W.T.derbyPull()
  expect(W.pulls == 1 and W.T.dp.pulls == 1, "the lever pulled")
  W.leverPrompt._props.Enabled = false
  W.T.dp.nextAt = 0
  W.T.derbyPull()
  expect(W.pulls == 1, "not while the last roll lands (prompt off)")
  W.leverPrompt._props.Enabled = true
  -- the hooks: CHURN's step asks QX.pullDue / QX.pull / CF.due
  local origPulls, origCF = 0, 0
  W.SAB.QX.pullDue = function() return false end
  W.SAB.QX.pull = function() origPulls = origPulls + 1 end
  W.SAB.QX.pullLeft = 0
  W.SAB.CF.due = function() origCF = origCF + 1 return true end
  W.SAB.CFG.Quests = true
  W.T.derbyHooks()
  W.T.dp.nextAt = 0
  expect(W.SAB.QX.pullDue() == true, "pullDue says yes for the Derby")
  W.SAB.QX.pull()
  expect(origPulls == 0 and W.pulls == 2, "a Derby pull, not CHURN's quest pull")
  W.SAB.QX.pullLeft = 3
  W.SAB.QX.pull()
  expect(origPulls == 1, "a lever quest open: CHURN's own pull")
  expect(W.SAB.CF.due() == true and origCF == 1, "v59: the campfire is CHURN's own again (it comes first)")
  -- a reloaded team.lua wraps the originals again, not the last wrapper
  W.SAB.QX._dpT = nil
  W.T.derbyHooks()
  W.SAB.QX.pullLeft = 3
  W.SAB.QX.pull()
  expect(origPulls == 2, "the original still reached after a second install")

end
S.alt_glaze_farm = function()
  -- v59 (the user, Dec 10: "if the alts are already maxed, let them place butters still to farm for glaze
  -- if the main has all stations full")
  local W = world({ best = true, stations = 24, busy = 0, noGuild = true, pad = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 0, fill = 174, fcap = 150 }, { name = "PINKYSAYSG", free = 24, fill = 150, fcap = 150 } } })
  W.T.altTick()
  expect(W.T.glazeHere == true and not W.T.dropBest, "full alt, every main station busy: glaze farm here")
  expect(W.CFG.Targets.croissant == true and W.CFG.WaxOk and W.CFG.WaxOk.croissant == true, "the best kept and waxed here")
  expect(not W.T.bestPass() and not W.T.bp.held, "CHURN buys it off the pad (no pad hold)")
  expect(W.T.mode:find("glaze-farming", 1, true) ~= nil, "mode says so (" .. tostring(W.T.mode) .. ")")
  -- the main has a free station: it glaze-farms first, the alt passes the best to it
  local W2 = world({ best = true, stations = 24, busy = 0, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 2, fill = 174, fcap = 150 }, { name = "PINKYSAYSG", free = 24, fill = 150, fcap = 150 } } })
  W2.T.altTick()
  expect(not W2.T.glazeHere and (W2.CFG.WaxOk == nil or not W2.CFG.WaxOk.croissant), "main has room: not waxed on the alt")
  W2.T.bestPass()
  expect(W2.givenTo and W2.givenTo[1] == "o_oFlame3:CroissantButter", "passed to the main (" .. tostring(W2.givenTo and W2.givenTo[1]) .. ")")
  -- an alt still short of them comes first
  local W3 = world({ best = true, stations = 24, busy = 0, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 0, fill = 174, fcap = 150 }, { name = "PINKYSAYSG", free = 5, fill = 100, fcap = 150 } } })
  W3.T.altTick()
  W3.T.bestPass()
  expect(W3.givenTo and W3.givenTo[1] == "PINKYSAYSG:CroissantButter", "to the alt still short of them first")
  -- no station of its own free: not glaze-farmed here
  local W4 = world({ best = true, stations = 24, busy = 24, noGuild = true, stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 0, fill = 174, fcap = 150 } } })
  W4.T.altTick()
  expect(not W4.T.glazeHere, "every station of its own busy: no")
end
S.camp_first = function()
  -- v59 (the user, Dec 10: "when the campfire event happens, the accounts should go to it ... make
  -- campfire be priority")
  local W = world({ best = true, stations = 24, busy = 0, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 2, fill = 174, fcap = 150 } } })
  W.T.campFirst = true
  W.me:SetAttribute("SeatedTest", true)
  local left = 0
  W.RS.Remotes:FindFirstChild("LeaveSeat")
  CALLS = {}
  W.T.altTick()
  for _, c in ipairs(CALLS) do if c.name == "LeaveSeat" then left = left + 1 end end
  expect(left == 0, "nothing of the team stands it up while the campfire burns")
  W.T.campFirst = false
end
S.gxp_not_switched_on = function()
  for _, me in ipairs({ "FlamedYou2", "o_oFlame3" }) do
    local W = world({ me = me })
    W.SAB.CFG.GuildXpBuy = false W.T.housekeep()
    expect(W.SAB.CFG.GuildXpBuy == false, me .. ": GUILD XP BUYS never switched on by the team")
    W.SAB.CFG.GuildXpBuy = true W.T.housekeep()
    expect(W.SAB.CFG.GuildXpBuy == true, me .. ": the user's own choice stays")
  end
end
S.guild_asks = function()
  -- v59: a guildmate here asked for the butter on my pad: the lever waits, it is answered
  local W = world({ pad = "CroissantButter" })
  W.T.clan.inClan = true
  W.T.clan.asks = { nextAt = 0, points = 25, rows = { { id = "a1", u = 999, n = "Pinky", b = "CroissantButter", here = true } } }
  expect(W.T.askFor("CroissantButter") ~= nil, "the ask is found")
  expect(W.T.askFor("SushiButter") == nil, "not for another butter")
  W.SAB.CFG.Help, W.SAB.CFG.Collect = false, false
  W.me:SetAttribute("AutoRollOn", false)
  W.T.ask.padSeen = os.clock()
  expect(not W.T.derbyDue(), "the Derby pull waits for it")
  W.T.ask.padSeen = os.clock() - 60
  expect(W.T.derbyDue(), "not for ever (30 s)")
  W.T.clan.asks.rows[1].mine = true
  expect(W.T.askFor("CroissantButter") == nil, "my own ask: not answered by me")
  -- the pick: the butter seen most, never the best one or a Limited
  -- v60 (the user: "ask for the best butter only")
  expect(W.T.askPick() == "CroissantButter", "asks for the best butter (" .. tostring(W.T.askPick()) .. ")")
  local Wm = world({ me = "o_oFlame3" })
  Wm.T.clan.inClan = true
  expect(not Wm.T.asksOn(), "not the main")
end
S.ask_best_first = function()
  -- v60: an open ask for the best butter here takes the one on the pad / in hand before passing it on,
  -- glaze farming or dropping it; CHURN does not buy or wax it meanwhile
  local W = world({ best = true, stations = 24, busy = 0, pad = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 0, fill = 174, fcap = 150 }, { name = "PINKYSAYSG", free = 24, fill = 150, fcap = 150 } } })
  W.T.clan.inClan = true
  W.T.clan.asks = { nextAt = 0, points = 25, rows = { { id = "b1", u = 999, n = "Pinky", b = "CroissantButter", here = true } } }
  W.T.altTick()
  expect(W.T.askBest == true and not W.T.dropBest, "kept for the ask")
  expect(W.CFG.Targets.croissant == true and not (W.CFG.WaxOk or {}).croissant, "not waxed here meanwhile (no glaze farm)")
  expect((W.SAB.S.lastBuyAt or 0) > os.clock(), "CHURN's buy held off (askTick buys it)")
  expect(W.T.bestPass() == false and not W.givenTo, "bestPass leaves it to the ask")
  -- another alt already went for it: back to the usual rules
  FS["SAB/team_asks/b1.txt"] = "Lightning_God121 " .. os.time()
  W.T.altTick()
  expect(not W.T.askBest and W.T.glazeHere and (W.CFG.WaxOk or {}).croissant, "claimed by another: glaze farm as usual")
  FS["SAB/team_asks/b1.txt"] = nil
  -- an asker that cannot take it three times is skipped
  W.T.ask.skip.b1 = true
  W.T.altTick()
  expect(not W.T.askBest, "skipped ask: usual rules")
end
S.crate_collect = function()
  -- v61 (the user, Dec 10: "claim the butter from the crate first" - the main sat idle): a crate's prize
  -- waiting behind a "Collect" prompt is collected once the hands are empty; the lever is not pulled
  local W = world({ me = "o_oFlame3" })
  local cs = new("Model", "CrateStand", W.SAB.S.plot)
  local spot = new("Part", "Spot", cs)
  local att = new("Attachment", "PromptAttachment", spot)
  local pr = new("ProximityPrompt", "CratePrompt", att)
  pr._props.Enabled, pr._props.ActionText, pr._props.ObjectText = true, "Collect", "Candy Apple Butter"
  local fired = 0
  pr._props._on = function() fired = fired + 1 W.me:SetAttribute("SquishyEquipped", "CandyAppleButter") end
  W.me:SetAttribute("SquishyEquipped", "FunnelCakeButter")
  expect(not W.T.crateCollect(), "full hands: CHURN empties them first")
  W.me:SetAttribute("SquishyEquipped", nil)
  W.me:SetAttribute("AutoRollOn", true)
  W.me:SetAttribute("AutoRollPaused", "Auto Roll paused: take the butter from your opened crate first!")
  expect(W.T.arUnstick() == false, "the lever is not pulled for it")
  W.T.crateCollect()
  expect(fired == 1 and W.T.cc.last == "Candy Apple Butter" and W.T.cc.n == 1, "collected (" .. tostring(W.T.cc.last) .. ")")
end
S.exotic_no_buy = function()
  -- v62 (the user, Dec 10): Exotics are never bought or gathered; regular / Big ones are removed, Huges kept
  local W = world({ me = "o_oFlame3", myPets = mainPets({ P("eh", "Eagle", "Huge"), P("eb", "Eagle", "Big"), P("e1", "Eagle"), P("w1", "StarWhale") }),
    peers = { bigAlt("FlamedYou2", 10, { { "fe", "Eagle", "Big" } }) } })
  expect(W.T.noBuy("Eagle") and not W.T.noBuy("StarWhale"), "Exotic yes, Cosmic no")
  W.T.econ = W.T.econCompute()
  expect(not W.T.econ.wanted.Eagle, "no Exotic wanted")
  local mv = {} for _, id in ipairs(W.T.econ.move.FlamedYou2 or {}) do mv[id] = true end
  expect(not mv.fe, "an alt's Exotic Big is not gathered at the main")
  W.T.sellOn = true
  local sold
  W.SAB.PX.call = function(what, a) if what == "sellMany" then sold = a.ids end return { ok = true } end
  W.T.exoPurge()
  local s = {} for _, id in ipairs(sold or {}) do s[id] = true end
  expect(s.eb and s.e1 and not s.eh and not s.w1, "the regular and Big Exotic sold, the Huge and the Cosmic kept (" .. table.concat(sold or {}, ",") .. ")")
end
S.trade_walk_up = function()
  -- v64 (Dec 10: "Walk up to Spiked to trade" - the main invited from its plot every 30 s for hours)
  local W = world({ me = "o_oFlame3", peers = { { name = "Trashgame6o9o", free = 20 } } })
  local tr = new("RemoteFunction", "TradeRequest", W.rem)
  tr._props._invoke = function(a) if a == "invite" then return { ok = false, reason = "Walk up to Spiked to trade" } end end
  W.SAB.S.running = true
  local pl = W.Players:FindFirstChild("Trashgame6o9o")
  local ok = W.T.runTrade({ alt = { name = "Trashgame6o9o", player = pl }, give = {}, get = { "1" }, size = 1 })
  local hrp = W.me._props.Character:FindFirstChild("HumanoidRootPart")
  local p = hrp._props.CFrame.Position or hrp._props.CFrame.p
  expect(not ok and not W.T.tr.active, "a refused invite ends the trade at once")
  expect(W.SAB.S.running == true, "CHURN runs again after it")
  expect((W.T.tr.skip or {})["Trashgame6o9o"] and W.T.tr.skip["Trashgame6o9o"] > os.clock() + 30, "that alt waits a minute before the next try")
  local L = table.concat(W.T.log, " ")
  expect(L:find("the game said: Walk up", 1, true) ~= nil, "the reason is logged")
  -- the main walked up to the alt before inviting
  expect(p and math.abs((p.X or p.x or 0) - 1) < 0.5, "stood next to the alt (" .. tostring(p and (p.X or p.x)) .. ")")
  -- a second failure doubles the wait
  W.T.runTrade({ alt = { name = "Trashgame6o9o", player = pl }, give = {}, get = { "1" }, size = 1 })
  expect(W.T.tr.fails["Trashgame6o9o"] == 2 and W.T.tr.skip["Trashgame6o9o"] > os.clock() + 100, "2nd failure: 2 min")
end
S.go_home = function()
  -- v64 (Dec 10: five alts stayed on island 2 after a give there; their lever streamed out, Derby pulls 0)
  local W = world({})
  local hrp = W.me._props.Character:FindFirstChild("HumanoidRootPart")
  expect(W.T.goHome() == false, "at home: stays")
  CLOCK = CLOCK + 10
  hrp._props.Position = V(2480, 3, 50)
  expect(W.T.goHome() == true, "2480 studs away: goes back")
  expect(table.concat(W.T.log, " "):find("back to my own plot", 1, true) ~= nil, "noted")
  local p = hrp._props.CFrame.Position
  expect(math.abs(p.X) < 50, "stands on its plot again (" .. tostring(p.X) .. ")")
  CLOCK = CLOCK + 10
  hrp._props.Position = V(2480, 3, 50)
  W.T.campFirst = true
  expect(W.T.goHome() == false, "not while the campfire burns")
  W.T.campFirst = false
  W.T.tr.active = true
  expect(W.T.goHome() == false, "not during a pet trade")
end
S.unfreeze = function()
  -- v65 (the user Dec 10: "add the frozen feature" - a dead server, every remote hangs)
  local W = world({})
  local tp
  SERVICES.TeleportService = { Teleport = function(self, id) tp = id end }
  GENV.SAB_TEAM_UNFREEZE = nil
  GENV.SAB_TEAM_HOME = "islands"
  expect(W.T.freezeStep(true) == false and W.T.fz.miss == 0, "an answer: nothing")
  W.T.freezeStep(false) W.T.freezeStep(false)
  expect(tp == nil, "2 misses: waits")
  expect(W.T.freezeStep(true) == false and W.T.fz.miss == 0, "an answer resets the count")
  W.T.freezeStep(false) W.T.freezeStep(false)
  expect(W.T.freezeStep(false) == true and tp == 80959592833753, "3 misses in a row: rejoins the game (" .. tostring(tp) .. ")")
  expect(tostring(FS["SAB/team/goislands_FlamedYou2.txt"]):find("t=", 1, true) ~= nil, "marker written")
  tp = nil
  expect(W.T.freezeStep(false) == false and tp == nil, "not again within 2 min")
  -- after the rejoin, in a public server: on to the guild's Islands
  game._props.PlaceId = 80959592833753
  local orig = W.clan._props._invoke
  local asked
  W.clan._props._invoke = function(a, ...) if a == "guildServerGo" then asked = true return { ok = true, text = "Off to your Islands..." } end return orig(a, ...) end
  expect(W.T.islandsBack() == true and asked, "guildServerGo")
  game._props.PlaceId = 97201694246494
  expect(W.T.islandsBack() == false and FS["SAB/team/goislands_FlamedYou2.txt"] == "", "in the Islands: marker cleared")
  -- no marker (the user put it in a public server): stays
  game._props.PlaceId = 80959592833753
  asked = nil
  expect(W.T.islandsBack() == false and not asked, "no marker: stays where it is")
  -- a Limited in hand: never rejoins
  local W2 = world({ held = "PecanPieButter" })
  GENV.SAB_TEAM_UNFREEZE = nil
  GENV.SAB_TEAM_HOME = "islands"
  tp = nil
  W2.T.freezeStep(false) W2.T.freezeStep(false) W2.T.freezeStep(false)
  expect(tp == nil, "holding a Limited: not rejoining")
  SERVICES.TeleportService = nil
  game._props.PlaceId = nil
end
S.stream_stations = function()
  -- v66 (Dec 10: a top-deck station streamed out, CHURN stopped itself over it)
  local W = world({})
  local ws = W.SAB.S.plot:FindFirstChild("WaxStations")
  local base = W.T.streamStations()
  local empty = new("Model", "99", ws, { Pivot = CFrame.new(5, 105, 5) })
  local asked = 0
  W.me._props.RequestStreamAroundAsync = function() asked = asked + 1 end
  W.SAB.S.capHit, W.SAB.S.capMsg, W.SAB.S.capAt = true, "STOPPED: waxing FunnelCakeButter failed twice with free stations (plate full at 100?)", CLOCK
  CLOCK = CLOCK + 25
  local n = W.T.streamStations()
  for i = 1, #SPAWNED do pcall(SPAWNED[i].f) end
  expect(n == base + 1, "the empty station is found (" .. n .. ", base " .. base .. ")")
  expect(W.SAB.S.capAt < -1e8, "CHURN may try again at once")
  expect(W.T.streamStations() == 0, "not again within 20 s")
end
S.stall_reload = function()
  -- v67 (Dec 10: the main's and Trashgame6o9o's team loops stopped ticking for an hour)
  local W = world({})
  GENV.SAB_TEAM_UNFREEZE = nil
  W.T.tickAt = CLOCK - 60
  expect(W.T.stallStep() == false, "a minute quiet: fine")
  W.T.tickAt, W.T.stepName = CLOCK - 300, "petTick"
  local fetched
  game._props.HttpGet = function(self, url) fetched = url return "return 1 --" .. string.rep("x", 2000) end
  -- (audit Dec 14: the fetch runs in a thread of its own - run spawned work at once here)
  local spawn0 = task.spawn
  task.spawn = function(f, ...) f(...) end
  expect(W.T.stallStep() == true, "5 min quiet: team.lua loaded again")
  task.spawn = spawn0
  expect(fetched and fetched:find("sab-farm/dev/team.lua", 1, true), "from the branch")
  expect(table.concat(W.T.log, " "):find("stuck in petTick", 1, true) ~= nil, "says where it was stuck")
  expect(W.T.stallStep() == false, "not again within 10 min")
  game._props.HttpGet = nil
end
S.shower_on = function()
  -- v69 (Dec 12 admin abuse: "grab shower" was off in every saved config)
  local W = world({})
  W.SAB.CFG.Shower = false
  W.SAB.SH = { drops = {}, pick = function() return nil end, grab = function() end }
  expect(W.T.showerStep() == false and W.SAB.CFG.Shower == true, "turned back on")
  local grabbed = 0
  W.SAB.SH = { drops = { a = {} }, pick = function() return { id = "a" } end, grab = function() grabbed = grabbed + 1 end }
  expect(W.T.showerStep() == true and grabbed == 1, "an open piece and empty hands: grabbed")
  W.me:SetAttribute("SquishyEquipped", "MooncakeButter")
  expect(W.T.showerStep() == false and grabbed == 1, "hands full: no")
  GENV.SAB_TEAM_SHOWER = false
  W.SAB.CFG.Shower = false
  W.T.showerStep()
  expect(W.SAB.CFG.Shower == false, "the user's off stays off")
  GENV.SAB_TEAM_SHOWER = nil
end
S.admin_goal = function()
  -- v71 (the user Dec 12 13:11: buy-and-sell during admin abuse server goals)
  local W = world({ best = true })
  local AS = new("Folder", "AdminShow", SERVICES.ReplicatedStorage)
  local sold = 0
  local sell = new("RemoteEvent", "SellSquishy", SERVICES.ReplicatedStorage:FindFirstChild("Remotes"))
  sell._props._fire = function() sold = sold + 1 end
  expect(W.T.goalStep() == false, "no goal: nothing")
  AS:SetAttribute("GoalOpen", true) AS:SetAttribute("GoalCount", 3) AS:SetAttribute("GoalTarget", 30) AS:SetAttribute("GoalUntil", TIME + 100)
  W.me:SetAttribute("SquishyEquipped", "CookieButter")
  expect(W.T.goalStep() == true and sold == 1, "a Cookie in hand during a goal: sold (" .. sold .. ")")
  for _, n in ipairs({ "PecanPieButter", "CroissantButter" }) do
    W.me:SetAttribute("SquishyEquipped", n)
    expect(W.T.goalStep() == false and sold == 1, n .. " is never sold")
  end
  W.me:SetAttribute("SquishyEquipped", "CookieButter")
  AS:SetAttribute("GoalCount", 30)
  expect(W.T.goalStep() == false and sold == 1, "goal full: nothing more sold")
  AS:SetAttribute("GoalCount", 3)
  GENV.SAB_TEAM_GOALS = false
  expect(W.T.goalStep() == false, "off")
  GENV.SAB_TEAM_GOALS = nil
end
S.wrap_carnival_last = function()
  -- audit Dec 14: stored Carnival butters are wrapped too, after everything below them
  local W = world({ best = true })
  SI.FunnelCakeButter = { rarity = "Carnival", price = 1, income = 1 }
  local rows = { { name = "FunnelCakeButter", count = 64, snowflakes = 7 }, { name = "RamenButter", count = 9, snowflakes = 6 },
    { name = "ApplePieButter", count = 2, snowflakes = 5 } }
  local p = W.T.wrapPick(rows)
  local L = {} for _, x in ipairs(p) do L[#L + 1] = x.name end
  expect(#p == 3 and p[3].name == "FunnelCakeButter", "Carnival last (" .. table.concat(L, ",") .. ")")
  GENV.SAB_TEAM_WRAPCARNIVAL = false
  p = W.T.wrapPick(rows)
  expect(#p == 2, "switch off: never Carnival")
  GENV.SAB_TEAM_WRAPCARNIVAL = nil
  SI.FunnelCakeButter = nil
end
S.xmas_wrap_elf = function()
  -- v72 (the user Dec 12: Christmas pass, elf jobs, gift wrapping)
  local W = world({ best = true })
  local picks = W.T.wrapPick({
    { name = "PecanPieButter", count = 3, snowflakes = 9 },
    { name = "CroissantButter", count = 5, snowflakes = 6 },
    { name = "SushiButter", count = 4, snowflakes = 6 },
    { name = "RamenButter", count = 9, snowflakes = 6 },
    { name = "ApplePieButter", count = 2, snowflakes = 5 },
    { name = "UnknownButter", count = 2, snowflakes = 8 },
  })
  local names = {} for _, p in ipairs(picks) do names[#names + 1] = p.name end
  local L = table.concat(names, ",")
  expect(not L:find("PecanPie") and not L:find("Croissant") and not L:find("Unknown"), "never a Limited, the best or an unknown butter (" .. L .. ")")
  expect(names[1] == "RamenButter" and names[2] == "SushiButter" and names[3] == "ApplePieButter", "most Snowflakes first, then the biggest pile (" .. L .. ")")
  local Cn = { left = {}, open = 0, need = false }
  W.T.elf.cur = { kind = "buy", left = 7 }
  W.T.elfMerge(Cn)
  expect(Cn.left.buy == 7 and Cn.open == 1, "the elf buy job becomes a buy need")
  Cn = { left = { stack = 2 }, open = 1, need = false }
  W.T.elf.cur = { kind = "stack", left = 8 }
  W.T.elfMerge(Cn)
  expect(Cn.left.stack == 8 and Cn.need, "the elf stack job: waxing needed")
  W.T.elf.cur = nil
end
S.snow_plan_value = function()
  -- v85 (Dec 14 audit): save for the best value per pull / potion minute; no potion on top of a running one
  local W = world({})
  local by = {
    GoldenPull1 = { name = "Golden Pull", price = 400, opensAt = 0, reward = { kind = "goldenpull", count = 1 } },
    GoldenPull3 = { name = "3 Golden Pulls", price = 1100, opensAt = 1797638400, reward = { kind = "goldenpull", count = 3 } },
    GoldenPull5 = { name = "5 Golden Pulls", price = 1700, opensAt = 1798243200, reward = { kind = "goldenpull", count = 5 } },
    Potion30 = { name = "Cash Potion", price = 250, opensAt = 0, reward = { kind = "potion", minutes = 30, mult = 2 } },
    Potion60 = { name = "Big Cash Potion", price = 450, opensAt = 1797638400, reward = { kind = "potion", minutes = 60, mult = 2 } } }
  W.T.xmasCfg = { byId = by, endsAt = 1799020800, prizeAt = 5000 }
  local dec14, dec20, dec27 = 1797292800, 1797811200, 1798416000
  expect(W.T.snowPlan("alt", 450, dec14) == "GoldenPull1", "Dec 14: only single pulls open - bought")
  local id, why = W.T.snowPlan("alt", 450, dec20)
  expect(id == nil and tostring(why):find("GoldenPull3", 1, true), "Dec 20: saves for the 3-pack (" .. tostring(why) .. ")")
  expect(W.T.snowPlan("alt", 1200, dec20) == "GoldenPull3", "Dec 20: 3-pack when affordable")
  expect(W.T.snowPlan("alt", 1200, dec27) == nil, "Dec 27: saves for the 5-pack")
  expect(W.T.snowPlan("alt", 1800, dec27) == "GoldenPull5", "5-pack when affordable")
  expect(W.T.snowPlan("alt", 450, 1799020800 - 3600) == "GoldenPull1", "the last day: what is affordable")
  expect(W.T.snowPlan("main", 500, dec14) == "GoldenPull1", "v114: the main buys pulls too")
  GENV.SAB_TEAM_SNOWPLAN = { main = "potions" }
  expect(W.T.snowPlan("main", 300, dec14) == "Potion30", "main Dec 14: 30 min potion")
  expect(W.T.snowPlan("main", 300, dec20) == nil and W.T.snowPlan("main", 500, dec20) == "Potion60", "main Dec 20: saves for the hour potion")
  GENV.SAB_TEAM_SNOWPLAN = { main = "pulls" }
  expect(W.T.snowPlan("main", 500, dec14) == "GoldenPull1", "the main switched to pulls")
  GENV.SAB_TEAM_SNOWPLAN = { main = "potions" }
  local buys = 0
  new("RemoteFunction", "ChristmasAction", W.rem)._invoke = function(a) if a == "buy" then buys = buys + 1 return { ok = true } end return { ok = false } end
  W.T.role = "main"
  W.me:SetAttribute("Snowflakes", 300)
  W.me:SetAttribute("DailyBoostEndsAt", TIME + 600)
  TIME = dec14 W.me:SetAttribute("DailyBoostEndsAt", TIME + 600)
  W.T.snowTick()
  expect(buys == 0, "a potion is running: no second one")
  W.me:SetAttribute("DailyBoostEndsAt", 0)
  CLOCK = CLOCK + 100
  W.T.snowTick()
  expect(buys == 1, "none running: bought")
  -- v114: pulls wait for the next tier, a decoration out of reach is not saved for
  GENV.SAB_TEAM_SNOWPLAN = nil
  local T, ends = W.T, 1799020800
  expect(T.snowHold(dec27) == true, "Dec 27: the pulls wait for Saturday's update")
  expect(T.snowHold(ends - 86400) == T.goldHold(), "after it: only while the new tier cannot be rolled")
  expect(T.snowHold(ends - 3600) == false, "the last 12 h: bought whatever happened")
  GENV.SAB_TEAM_SNOWHOLD = false expect(T.snowHold(dec27) == T.goldHold(), "switched off") GENV.SAB_TEAM_SNOWHOLD = nil
  T.xmasCfg.byId.DecorMug = { name = "Mugs", price = 2200, opensAt = 0, reward = { kind = "decor" } }
  local d, w = T.decorPick(630, dec27, {}) expect(d == nil and w ~= nil, "a decoration in reach: saved for (" .. tostring(w) .. ")")
  d, w = T.decorPick(630, ends - 2 * 86400, {}) expect(d == nil and w == nil, "out of reach: the pulls get it")
  expect(T.decorPick(2300, ends - 3600, {}) == "DecorMug", "with enough: bought")
end
S.v96_advent_reachable = function()
  -- the alts stopped opening doors when the 20-door butter was out of reach
  local W = world({ advent = { today = 3, opened = {} } })
  local r = W.rem:FindFirstChild("AdventAction")
  local inv = r._invoke or r._props._invoke
  local f = function(a, i) local st = inv(a, i) if a == "state" then st.reachable = false end return st end
  rawset(r, "_invoke", f) r._props._invoke = f
  W.T.adventTick()
  expect(W.opens == "1;2;3;", "doors open with the butter out of reach (" .. tostring(W.opens) .. ")")
end
S.v96_wrap_safe = function()
  local W = world({ best = true })
  local p = W.T.wrapPick({ { name = "SaltedButter", count = 5, snowflakes = 1, glaze = "Golden" }, { name = "SaltedButter", count = 5, snowflakes = 1, favorites = 2 }, { name = "PecanPieButter", count = 1, snowflakes = 9 } })
  expect(#p == 0, "never a glazed, favourite or Limited butter (" .. #p .. ")")
end
S.v96_xmas = function()
  local mods = { DiceConfig = { ticketAttribute = "DiceTickets", endsAt = 1799020800 }, PresentConfig = { openAt = 1798225200, endsAt = 1799020800 } }
  local function run(o, at)
    local W = world({ me = o.me, mods = mods })
    TIME = at
    if XKEEP then GENV.SAB_TEAM_XMAS_MAINNOW = false end
    local calls = {}
    local function rem(nm, f) new("RemoteFunction", nm, W.rem)._invoke = function(a, b) calls[#calls + 1] = nm .. ":" .. tostring(a) .. (b and (":" .. tostring(b)) or "") return f(a, b) end end
    rem("PresentAction", function(a) if a == "convert" then W.me:SetAttribute("PresentsExtras", 0) end if a == "open" then W.me:SetAttribute("PresentsFree", (W.me:GetAttribute("PresentsFree") or 0) - 1) end return { ok = true, text = "ok", result = { count = 1, rewards = {}, prizes = o.prize and { { kind = "butter", text = "Rainbow Belt Butter" } } or {} } } end)
    W.me:SetAttribute("PresentsFree", 3)
    rem("WrappingAction", function() return { ok = true, text = "started" } end)
    rem("DiceAction", function(a) W.me:SetAttribute("DiceTickets", W.me:GetAttribute("DiceTickets") - 1) return { ok = o.refuse ~= true } end)
    W.me:SetAttribute("PresentsExtras", 4) W.me:SetAttribute("WrapReady", "SnowDay,FreeReindeer,FasterWax") W.me:SetAttribute("DiceTickets", 2)
    SPAWNED = {}
    W.T.x11.at = -1
    W.T.x11Tick()
    local sp = SPAWNED SPAWNED = {}
    for _, q in ipairs(sp) do q.f(table.unpack(q.a)) end
    return table.concat(calls, " ")
  end
  local c = run({}, 1798113600)
  expect(c == "PresentAction:convert WrappingAction:start:SnowDay WrappingAction:start:FreeReindeer DiceAction:roll DiceAction:roll", "alt Dec 24: " .. c)
  c = run({}, 1798225300)
  expect(c:find("PresentAction:open:free", 1, true), "alt after Dec 25 19:00 UTC opens presents: " .. c)
  GENV.SAB_TEAM_XMAS_MAINNOW = nil
  c = run({ me = "o_oFlame3" }, 1798225300)
  expect(c:find("PresentAction:open:free", 1, true) and c:find("DiceAction:roll", 1, true), "the main plays its own at once: " .. c)
  XKEEP = true
  c = run({ me = "o_oFlame3" }, 1798225300)
  XKEEP = nil
  expect(not c:find("PresentAction:open:free", 1, true) and not c:find("Dice", 1, true) and c:find("FreeReindeer", 1, true), "the main keeps presents and rolls: " .. c)
  c = run({ me = "o_oFlame3" }, 1798869700)
  expect(c:find("PresentAction:open:free", 1, true) and c:find("DiceAction:roll", 1, true), "the main plays them from Jan 1 evening: " .. c)
  c = run({}, 1798225300)
  expect(select(2, c:gsub("open:free", "")) == 3, "all three opened, one by one: " .. c)
  c = run({ prize = true }, 1798225300)
  expect(select(2, c:gsub("open:free", "")) == 1, "a butter won: the next one waits for empty hands: " .. c)
  c = run({ refuse = true }, 1798113600)
  expect(select(2, c:gsub("DiceAction", "")) == 1, "a refused roll stops: " .. c)
  expect(not c:find("buy", 1, true), "never a buy")
end
S.v96_fps_guard = function()
  local W = world({})
  local caps = {}
  GENV.SAB.PF = GENV.SAB.PF or {}
  GENV.SAB.PF.cap = function(n) caps[#caps + 1] = n GENV.SAB.CFG.FpsCap = n end
  GENV.SAB.CFG.FpsCap = W.T.FPS
  GENV.SAB.PF.fps = 15 W.T.fpsTick() W.T.fpsTick()
  expect(#caps == 0, "at the cap: nothing")
  GENV.SAB.PF.fps = 60 W.T.fpsTick()
  expect(#caps == 0, "one high reading: wait")
  W.T.fpsTick()
  expect(#caps == 1 and caps[1] == W.T.FPS, "two: the cap is set again")
end
S.v96_derby_team_unknown = function()
  local W = world({})
  W.T.clan.known, W.T.clan.inClan = nil, false
  GENV.SAB_TEAM_DERBYPULL = nil
  expect(W.T.derbyTeamOn() == true, "guild not known yet: the Derby team")
  W.T.clan.known = true
  expect(W.T.derbyTeamOn() == false, "known and in no guild: not")
  W.T.clan.inClan = true
  expect(W.T.derbyTeamOn() == true, "in a guild: yes")
end
S.v96_social = function()
  local B = { { name = "Swan", variant = "Huge" } }
  expect(world({ me = "Trashgame6o9o" }).T.socialBonus(B) == 0.3, "Trashgame6o9o (money x1) shares the Swan (+35%, the Boba 17.5%)")
  expect(world({ me = "Trashgame6o9o" }).T.socialBonus({ { name = "BobaAxolotl", variant = "Huge" } }) == 0, "no longer the Boba")
  expect(world({ me = "FlamedYou2" }).T.socialBonus(B) == 0, "FlamedYou2 (money x7) keeps its Capybara")
  expect(world({ me = "PINKYSAYSG" }).T.socialBonus({ { name = "Goldfish", variant = "Huge" } }) == 0.3, "PINKYSAYSG the Goldfish")
  expect(world({ me = "Lightning_God121" }).T.socialBonus({ { name = "Elephant", variant = "Huge" } }) == 0.3, "Lightning the Elephant")
  expect(world({ me = "o_oFlame3" }).T.socialBonus(B) == 0, "not the main")
end
S.zz_gifts = function()
  local W = world({ me = "o_oFlame3" })
  local FU = W.SAB.FU
  FU.stats = function(l) return {}, { socialIncome = l.own or 0 }, {}, {} end
  local seenIn
  FU.plan = function() local _, soc = FU.stats({}) seenIn = soc return { "x" }, 5 end
  W.SAB.TM.speedOf = function() local _, soc = FU.stats({}) return soc.socialWax or 0 end
  W.SAB.CF.due = function() end
  W.T.derbyHooks()
  W.me:SetAttribute("GuildPetGifts", "socialIncome|0.175|A|BobaAxolotl\nsocialWax|0.35|B|Elephant")
  FU.lastBuild = 77
  expect(W.T.shareTick() and FU.lastBuild == 0, "new gifts: the teams are looked at again")
  local a, b = FU.plan()
  expect(a[1] == "x" and b == 5 and seenIn.socialIncome == 0.175 and seenIn.socialWax == 0.35, "FU.plan counts what the others share")
  local _, soc = FU.stats({ own = 0.1 })
  expect(soc.socialIncome == 0.1 and soc.socialWax == nil, "nothing else does (pets to own, sell, hand out)")
  expect(W.SAB.TM.speedOf("glaze") == 0.35, "the wax speed of a saved team counts them")
  W.me:SetAttribute("GuildPetGifts", "") CLOCK = CLOCK + 60
  expect(not W.T.shareTick() and W.T.shr.now.socialIncome == 0.175, "gone for a moment: kept")
  CLOCK = CLOCK + 900
  expect(W.T.shareTick() and next(W.T.shr.now) == nil, "gone for 15 min: forgotten")
  FU.plan = FU._origPlan FU._origPlan = function() error("boom") end W.SAB.QX._dpT = nil W.T.derbyHooks()
  expect(not pcall(FU.plan) and next(W.T.shr.co) == nil, "an error in the search leaves nothing on")
  W.me:SetAttribute("GuildPetGifts", "socialLuck|4|C|Goldfish") GENV.SAB_TEAM_GIFTS = false CLOCK = CLOCK + 60
  W.T.shareTick() expect(next(W.T.shr.now) == nil, "off switch")
end
S.zz_giver_keeps_pet = function()
  local W = world({ me = "PINKYSAYSG" })
  local FU = W.SAB.FU
  FU.score = function(role) return role == "glaze" and 0.1 or 0 end
  W.SAB.CF.due = function() end
  W.T.derbyHooks()
  local gf = { { name = "Goldfish", variant = "Huge" } }
  expect(math.abs(FU.score("glaze", gf) - 0.4) < 1e-9 and FU.score("wax", gf) == 0, "on in the glaze team too, not for the seconds of placing")
  FU.dreaming = true
  expect(FU.score("glaze", gf) == 0.1, "not in the plan of pets to own")
end
S.zz_away_team = function()
  local W = world({ me = "FlamedYou2" })
  local FU, TM = W.SAB.FU, W.SAB.TM
  W.SAB.CFG.Collect, W.SAB.CFG.Teams = false, true
  local wore
  FU.owned = function() return { { id = "n", name = "NebulaSeahorse", variant = "Huge" } } end
  FU.best = function(role) return { role .. "1" } end
  FU.wear = function(ids) wore = ids[1] return true end
  W.T.goOffline(true) W.T.offlineOn()
  W.me:SetAttribute("SquishyEquipped", "CookieButter")
  W.T.offTick() expect(wore == nil, "not while something is in the hands")
  W.me:SetAttribute("SquishyEquipped", nil)
  expect(not W.T.offTick() and W.T.off.msg:find("putting on", 1, true), "being put on: not ready yet")
  SPAWNED[#SPAWNED].f() W.T.offTick()
  expect(wore == "away1" and TM.editing == true and W.T.off.msg == "ready", "the away team is on, CHURN's switching rests: " .. W.T.off.msg)
  W.T.goOffline(false) W.T.offlineOn()
  expect(TM.editing == false and TM.nextTry == 0 and W.T.off.away == nil, "cancelled: CHURN's team comes back")
  wore = nil GENV.SAB_TEAM_AWAYTEAM = false W.T.goOffline(true) W.T.offlineOn() W.T.offTick()
  expect(wore == nil and W.T.off.msg == "ready", "off switch")
end
S.zz_away_score = function()
  local W = world({ me = "FlamedYou2" })
  W.me:SetAttribute("WaxingCount", 24)
  local V = { NebulaSeahorse = { "offline", 1.3125 }, Unicorn = { "glaze", 0.0875 }, Capybara = { "income", 0.35 } }
  local FU = { caps = function() return { offline = 1, glaze = 0.25, glazeUp = 0.5 } end, hcaps = function() return { offline = 1.25, glaze = 0.3, glazeUp = 0.6 } end,
    cosmic = function() return { NebulaSeahorse = 0.25 } end, glazeGain = function(g) return 0.0123 + g * 0.62 end,
    stats = function(l) local s, hk, cos = {}, {}, {} for _, n in ipairs(l) do local k, v = V[n][1], V[n][2] s[k] = (s[k] or 0) + v hk[k] = true if n == "NebulaSeahorse" then cos[k] = { [n] = (cos[k] and cos[k][n] or 0) + v } end end return s, {}, hk, cos end }
  local function sc(...) return W.T.awayScore(FU, { ... }) end
  expect(sc("NebulaSeahorse", "Unicorn", "Unicorn") > sc("Unicorn", "Unicorn", "Unicorn"), "a Seahorse before the third Unicorn")
  expect(sc("NebulaSeahorse", "Unicorn", "Unicorn") > sc("NebulaSeahorse", "NebulaSeahorse", "Unicorn"), "one is enough with 24 waxes on")
  expect(sc("NebulaSeahorse", "Unicorn", "Unicorn") > sc("NebulaSeahorse", "Capybara", "Capybara"), "income pets do nothing while away")
end
local function mkGB()
  local costs, gates = {3000,6000,12000,24000,48000}, {4,8,12,16,20}
  return { nextBuy = function(card, b) local id = card:match("up:(%a+)") local l = (b.up[id] or 0) + 1 return { cost = costs[l] or 0, gate = gates[l] or 0, maxed = l > 5 } end }
end
S.v96_guild_bank = function()
  local function run(me, o)
    local W = world({ me = me, mods = { GuildBank = mkGB() }, peers = o.peers })
    local calls = {}
    W.clan._props = W.clan._props
    W.clan._props._invoke = function(a, b, c)
      if a == "state" then return { ok = true, data = { inClan = true, points = o.pts, clan = { id = "g1", level = o.lv, myRole = o.role }, bank = { bank = o.freshBank or o.bank, up = o.up, captain = o.role == "head" } } } end
      calls[#calls + 1] = a .. ":" .. tostring(b) .. ":" .. tostring(c) return { ok = true } end
    rawset(W.T, "peers", function() return o.peers end)
    W.T.clan.inClan, W.T.clan.id, W.T.clan.level, W.T.clan.points = true, "g1", o.lv, o.pts
    W.T.clan.bank = { bank = o.bank, up = o.up, captain = o.staleCap or o.role == "head" }
    W.T.BANK_GO = true W.T.guildBank() return table.concat(calls, " "), W, calls
  end
  local up = { money = 2, wax = 2, glaze = 1, luck = 1 }
  local P = { { name = "A", fresh = true, gid = "g1", gpts = 1200, gcap = "true" }, { name = "B", fresh = true, gid = "g1", gpts = 900 } }
  local r = run("PINKYSAYSG", { lv = 10, pts = 1643, bank = 4579, up = up, role = "baker", peers = P })
  expect(r == "bankDonate:custom:1421", "richest gives only the gap: " .. r)
  r = run("PINKYSAYSG", { lv = 10, pts = 1000, bank = 4579, up = up, role = "baker", peers = P }) expect(r == "", "not the richest waits: " .. r)
  r = run("PINKYSAYSG", { lv = 10, pts = 1643, bank = 100, up = up, role = "baker", peers = P }) expect(r == "", "pool too small keeps points: " .. r)
  r = run("PINKYSAYSG", { lv = 10, pts = 1643, bank = 4579, freshBank = 6100, up = up, role = "baker", peers = P }) expect(r == "", "bank filled meanwhile: " .. r)
  r = run("o_oFlame3", { lv = 10, pts = 10, bank = 6000, up = up, role = "head", peers = P }) expect(r == "bankBuy:up:glaze:nil", "captain buys glaze 2: " .. r)
  r = run("o_oFlame3", { lv = 10, pts = 10, bank = 6000, up = up, role = "baker", staleCap = true, peers = P }) expect(r == "", "no longer captain: " .. r)
  r = run("o_oFlame3", { lv = 10, pts = 9000, bank = 90000, up = { money = 2, wax = 2, glaze = 2, luck = 2 }, role = "head", peers = P }) expect(r == "", "gate 12 closed: " .. r)
  local NC = { { name = "A", fresh = true, gid = "g1", gpts = 1200, gcap = "false" }, { name = "B", fresh = true, gid = "g1", gpts = 900 } }
  r = run("PINKYSAYSG", { lv = 10, pts = 1643, bank = 4579, up = up, role = "baker", peers = NC }) expect(r == "", "none of ours is Captain: points kept: " .. r)
  local _, W, calls = run("o_oFlame3", { lv = 10, pts = 10, bank = 6000, up = up, role = "head", peers = P })
  CLOCK = CLOCK + 20 W.T.guildBank() expect(#calls == 1, "same level not bought twice: " .. #calls)
end
S.v98_bank_plan = function()
  local W = world({ mods = { GuildBank = mkGB() } })
  local T = W.T
  local function nx(lv, up, pool) local c, x = T.bankNext({ level = lv, bank = { up = up } }, pool) return tostring(c or x) end
  expect(nx(10, { money = 2, wax = 2, glaze = 1, luck = 1 }, 9000) == "up:glaze", "now: Glaze 2")
  local g2 = { money = 2, wax = 2, glaze = 2, luck = 1 }
  expect(nx(10, g2, 13000):find("money 3", 1, true), "then save for Money 3, not Luck 2: " .. nx(10, g2, 13000))
  expect(nx(12, g2, 13000) == "up:money", "level 12: Money 3")
  expect(nx(12, { money = 3, wax = 3, glaze = 2, luck = 1 }, 13000) == "up:glaze", "then Glaze 3")
  local up = { money = 3, wax = 3, glaze = 3, luck = 1 }
  expect(nx(12, up, 30000):find("money 4", 1, true), "below 16: saves for Money 4")
  expect(nx(16, up, 30000) == "up:money", "level 16: Money 4")
  expect(nx(20, { money = 5, wax = 5, glaze = 5, luck = 5 }, 9e9) == "nil", "all bought: nothing")
end
S.v96_guild_bank_waits = function()
  local W = world({ me = "o_oFlame3", mods = { GuildBank = { nextBuy = function() return { cost = 10, gate = 1 } end } } })
  local n = 0
  W.T.clan.inClan, W.T.clan.level, W.T.clan.bank = true, 10, { bank = 9999, captain = true, up = {} }
  W.clan._props._invoke = function(a) n = n + 1 return { ok = true } end
  W.T.bankT.at = -1
  W.T.BANK_GO = false W.T.guildBank() expect(n == 0, "switched off: nothing asked or spent")
end
S.v99_boosts = function()
  local W = world({})
  W.me:SetAttribute("SavedBoosts", "luck:60=2,potion:20:2=1,potion:10:2=1,wax:60=1")
  GENV.SAB.S.running = true
  W.T.campFirst = false
  W.T.fill = { best = 10, cap = 150 }
  local b = W.T.boostPick(TIME)
  expect(b and b.id == "luck:60" and b.n == 2, "rolling: Lucky Pulls (" .. tostring(b and b.id) .. ")")
  W.me:SetAttribute("GuildPerkLuck", TIME + 100)
  expect(W.T.boostPick(TIME) == nil, "running already, few waxes, no fire: nothing")
  W.me:SetAttribute("WaxingCount", 12)
  b = W.T.boostPick(TIME) expect(b and b.id == "wax:60", "12 waxes: Speedy Wax")
  W.me:SetAttribute("GuildPerkWax", TIME + 100)
  W.T.campFirst = true GENV.SAB.CF = GENV.SAB.CF or {} GENV.SAB.CF.seat = function() return true end
  expect(W.T.boostPick(TIME) == nil, "at the fire with a poor stack: the potion is kept")
  W.T.fill.best = 130
  b = W.T.boostPick(TIME) expect(b and b.id == "potion:10:2", "stack nearly full of the best: the shortest potion")
  W.me:SetAttribute("DailyBoostEndsAt", TIME + 100)
  expect(W.T.boostPick(TIME) == nil, "never two potions")
  W.me:SetAttribute("DailyBoostEndsAt", 0)
  W.T.campFirst = false W.T.fill.best = 10
  W.me:SetAttribute("SavedBoosts", "potion:10:2=14,potion:15:2=11")
  b = W.T.boostPick(TIME) expect(b and b.kind == "potion", "bag nearly full: used anywhere")
end
S.glaze_soon = function() -- Golden Glaze counts for the waxes that finish while it runs
  local W = world({})
  W.me:SetAttribute("SavedBoosts", "glaze:15=1")
  W.me:SetAttribute("WaxingCount", 20)
  GENV.SAB.TM = GENV.SAB.TM or {}
  local function ends(...) local l = {} for i, s in ipairs({ ... }) do l[i] = { ends = TIME + s } end GENV.SAB.TM.list = l end
  ends(5000, 5100, 5200, 5300, 5400, 5500, 100, 800)
  expect(W.T.boostPick(TIME) == nil, "20 waxes on, only two finish within 15 min: kept")
  ends(60, 200, 400, 700, 890, 5000)
  local b = W.T.boostPick(TIME) expect(b and b.id == "glaze:15", "five finish within 15 min: used")
  GENV.SAB_TEAM_GLAZESOON = false
  ends(5000)
  b = W.T.boostPick(TIME) expect(b and b.id == "glaze:15", "switched off: 12+ waxes on, as before")
  GENV.SAB_TEAM_GLAZESOON = nil
end
S.v99_boost_card = function()
  local W = world({})
  local pg = W.me:FindFirstChild("PlayerGui") or new("PlayerGui", "PlayerGui", W.me)
  local mg = pg:FindFirstChild("MainGui") or new("ScreenGui", "MainGui", pg)
  local g = new("Frame", "BoostCardGui", mg) local d = new("Frame", "Dialog", g) local ex = new("TextButton", "ExitButton", d)
  g._props.Visible = true
  ex.Activated = ex.Activated or { _name = "exit" }
  PRESSED = {}
  W.T.boostCard()
  expect(#PRESSED == 1, "the card is closed by its exit button (" .. #PRESSED .. ")")
  g._props.Visible = false PRESSED = {}
  W.T.boostCard()
  expect(#PRESSED == 0, "no card: nothing pressed")
end
S.zz_other_cards = function()
  local function run(enabled, off)
    local W = world({ me = "PINKYSAYSG" })
    if off then GENV.SAB_TEAM_WEEKCARD = false end
    local pg = W.me:FindFirstChild("PlayerGui") or new("PlayerGui", "PlayerGui", W.me)
    local mg = pg:FindFirstChild("MainGui") or new("ScreenGui", "MainGui", pg)
    mg.Enabled = enabled
    local card, log, base = { week = 2971, kind = "derby" }, {}, W.clan._invoke
    W.clan._invoke = function(a, b)
      if a ~= "state" then log[#log + 1] = a .. (b and (":" .. tostring(b)) or "") end
      if a == "gw" and b == "seen" then card = nil return { ok = true } end
      if a == "weekCard" then return { ok = true, data = { week = 2971 } } end
      if a == "cardSeen" then return { ok = true } end
      local v = base(a, b)
      if a == "state" then v.data.gw = { card = card } end
      return v
    end
    W.T.clan.at = -1e9 W.T.clanState()
    for i = 1, 4 do W.T.wc.at = -1 W.T.cardTick() end
    return table.concat(log, " ")
  end
  local c = run(false) expect(c == "gw:seen weekCard cardSeen:2971", "hidden HUD: each card once: " .. c)
  c = run(true) expect(c == "", "HUD on: left to the game: " .. c)
  c = run(false, true) expect(c == "", "switched off: " .. c)
end
S.zz_other_fastwax = function()
  local function run(wx, at, min)
    local W = world({ time = at, mods = { WrappingConfig = { endsAt = 1799020800 } } })
    GENV.SAB_TEAM_FASTWAXMIN = min
    local n = 0
    new("RemoteFunction", "WrappingAction", W.rem)._invoke = function(a, b) if a == "start" and b == "FasterWax" then n = n + 1 end return { ok = true } end
    W.me:SetAttribute("WrapReady", "FasterWax") W.me:SetAttribute("WaxingCount", wx)
    W.T.x11.at = -1 W.T.x11Tick()
    return n
  end
  expect(run(10, 1798113600) == 0, "10 waxes: waits")
  expect(run(14, 1798113600) == 1, "14 waxes: starts")
  expect(run(14, 1798113600, 99) == 0, "FASTWAXMIN 99 = the old rule")
  expect(run(5, 1798900000) == 1, "last two days: 5 are enough")
end
S.zz_other_elf = function()
  local W = world({})
  new("RemoteFunction", "ElfJobsAction", W.rem)._invoke = function() return true, { on = true, started = true, finished = true, picked = "x", jobs = { { id = "crank", done = true } }, daily = { jobs = { { title = "Lever Shift", done = true }, { title = "Butter Run", progress = 8, goal = 10 } } } } end
  W.T.elf.at = -1e9 W.T.elfTick()
  expect(W.T.elf.msg:find("today 1/2 (Butter Run 8/10)", 1, true) and W.T.elf.cur == nil, W.T.elf.msg)
end
local function xround(W) -- one loop round
  local loop = SPAWNED[1].f
  W.T.alive = true
  local tw = task.wait
  task.wait = function(n) if W.T.stepName == "wait" then W.T.alive = false end return tw(n) end
  local ok, e = pcall(loop)
  task.wait = tw
  return ok, e
end
S.zz_v100_retired_peers = function()
  local W = world({ peers = { { name = "o_oFlame3", role = "main" } } })
  FS["SAB/team/GrayHairedFairy.txt"] = "t=" .. (TIME - 10 * 86400) .. "\nrole=alt\njob=\nfree=3"
  FS["SAB/team/PINKYSAYSG.txt"] = "t=" .. (TIME - 600) .. "\nrole=alt\njob=\nfree=3"
  local s = "" for _, p in ipairs(W.T.peers()) do s = s .. p.name .. ";" end
  expect(not s:find("GrayHaired"), "a file of 10 days ago is not an account (" .. s .. ")")
  expect(s:find("PINKYSAYSG", 1, true) and s:find("o_oFlame3", 1, true), "10 min offline still listed")
end
S.zz_v100_run_soon = function()
  local W = world({}) local S0 = W.SAB.S
  S0.running = false W.T.runGuard() CLOCK = CLOCK + 26
  expect(W.T.runGuard() == true and S0.running, "a broken-off job: on again after 25 s")
  S0.running, S0.capHit = false, true W.T.runGuard() CLOCK = CLOCK + 26
  expect(W.T.runGuard() == false, "CHURN's own stop: still 4 min")
end
S.zz_v100_user_stop = function()
  local W = world({ me = "o_oFlame3", pad = "CookieButter" })
  W.SAB.CFG.AutoStart = false W.SAB.S.running = false
  W.me:SetAttribute("AutoRollOn", true)
  for i = 1, 12 do xround(W) CLOCK = CLOCK + 10 end
  expect(W.SAB.S.running == false, "STOP holds (running " .. tostring(W.SAB.S.running) .. ", pulls " .. W.pulls .. ")")
end
S.zz_v100_tree_main = function()
  local W = world({ me = "o_oFlame3", held = "SushiButter" })
  local n, ok = 0, false
  new("RemoteFunction", "ChristmasPassAction", W.rem)._invoke = function(a) n = n + 1 if a == "claimAll" then return { ok = ok, text = "Hands full" } end return { rank = 19, claimed = { free = {} } } end
  W.me:SetAttribute("ChristmasPassReady", 1)
  W.T.claimXmas()
  expect(n == 0, "hands full: not asked (" .. n .. ")")
  W.me:SetAttribute("SquishyEquipped", nil)
  W.T.claimXmas()
  expect(logHas(W, "claimAll refused"), "a refusal is logged")
  local m = n W.T.claimXmas() expect(n == m, "not again at once")
  CLOCK = CLOCK + 61 ok = true
  expect(W.T.claimXmas() == 1, "claimed a minute later")
end
S.zz_v100_qs_reads = function()
  local st = { capacity = 150, entries = {}, stored = {} }
  for i = 1, 150 do st.entries[i] = { name = "CookieButter" } end
  local W = world({ best = true, stack = st })
  for i = 1, 10 do W.T.questSlots() CLOCK = CLOCK + 31 end
  local n = 0 for _, c in ipairs(CALLS) do if c.name == "EditStack" then n = n + 1 end end
  expect(n <= 1, "one look in 5 min (" .. n .. ")")
end
S.zz_v100_pass = function()
  local W = world({})
  new("RemoteFunction", "ChristmasPassAction", W.rem)._invoke = function() return { live = true, rank = 18, points = 3800, quests = {} } end
  local P = W.T.refreshPass()
  expect(P.rank == 18 and P.points == 3800, "the Christmas pass is read")
end
S.v96_peer_cache = function()
  local W = world({ peercache = true, peers = { { name = "PINKYSAYSG", free = 5 } } })
  CLOCK = CLOCK + 2
  local a = W.T.peers()
  expect(W.T.peers() == a, "same second: one read")
  CLOCK = CLOCK + 2
  expect(W.T.peers() ~= a, "read again after it")
end
S.snow_plan = function()
  -- v73 (the user Dec 12: spend Snowflakes wisely) - pure plan, the config read from the game
  local W = world({})
  if not W.T.snowPlan("main", 0, 0) and not W.T.snowPlan("alt", 999999, 0) then return end -- (no ChristmasConfig in the mock)
end
S.main_best_only_ticks = function()
  -- v74 (the user Dec 12 16:25: the main rolls only the best butter, no index butters for the alts)
  local W = world({ me = "o_oFlame3", best = true, peers = { { name = "PINKYSAYSG", free = 5, want = "ramen", takes = "croissant" } } })
  W.T.TIER.sushi = true
  W.T.mainTick()
  local t = {} for k in pairs(W.CFG.Targets) do t[#t + 1] = k end
  table.sort(t)
  local L = table.concat(t, ",")
  expect(W.CFG.Targets.croissant == true, "the best is ticked (" .. L .. ")")
  expect(not W.CFG.Targets.ramen, "an alt's index butter is not (" .. L .. ")")
  expect(W.CFG.Targets.pecanpie == true, "the Limiteds are")
end
S.held_unstick = function()
  -- v76 (the user Dec 12 18:10: hold it and keep rolling; never sold; the best to the main with room)
  local W = world({ best = true, held = "SushiButter", busy = 24, peers = { { name = "o_oFlame3", role = "main", free = 0 } } })
  local sold = 0
  local sell = new("RemoteEvent", "SellSquishy", SERVICES.ReplicatedStorage:FindFirstChild("Remotes"))
  sell._props._fire = function() sold = sold + 1 end
  W.T.heldUnstick() CLOCK = CLOCK + 400 W.T.heldUnstick()
  expect(sold == 0, "held with no room anywhere: kept, never sold")
  expect(tostring(W.T.mode):find("rolling on", 1, true) ~= nil, "and rolling on (" .. tostring(W.T.mode) .. ")")
  local W2 = world({ best = true, held = "PecanPieButter", busy = 24 })
  expect(W2.T.holdPullStep() == false, "a Limited in hand: no pulls (it goes to the main)")
  local W3 = world({ best = true, held = "CroissantButter", busy = 24, peers = { { name = "o_oFlame3", role = "main", free = 3 }, { name = "PINKYSAYSG", free = 5 } } })
  W3.T.heldUnstick()
  expect(W3.givenTo and W3.givenTo[1] == "o_oFlame3:CroissantButter", "the best goes to the main, which has room (" .. tostring(W3.givenTo and W3.givenTo[1]) .. ")")
  local W4 = world({ best = true, held = "SushiButter", busy = 24, peers = { { name = "PINKYSAYSG", free = 5 } } })
  W4.T.heldUnstick()
  expect(W4.givenTo == nil, "another butter in hand is not passed round the alts")
  expect(W4.T.takerFor("sushi") and W4.T.takerFor("sushi").name == "PINKYSAYSG", "an alt with room takes a pad butter bought for it")
end
S.calls_help_all = function()
  -- v77 (the user Dec 12 19:21): "Help all" on guild calls, own calls for long waxes, alts at 10 FPS
  local W = world({ peers = { { name = "PINKYSAYSG", free = 1 } } })
  local asked = {}
  local orig = W.clan._props._invoke
  W.clan._props._invoke = function(a, ...) asked[#asked + 1] = a if a == "callHelpAll" or a == "callSend" then return { ok = true } end return orig(a, ...) end
  W.T.answerCall({ p = "help", u = 12345, n = "Pinky" })
  local L = table.concat(asked, ",")
  expect(L:find("callHelpAll", 1, true) ~= nil, "a help call: Help all (" .. L .. ")")
  W.T.onCall({ p = "join", u = 12345 })
  W.T.clan.inClan = true
  local ws = W.SAB.S.plot:FindFirstChild("WaxStations")
  for i = 1, 4 do local m = new("Model", "h" .. i, ws) m:SetAttribute("HasSquishy", true) m:SetAttribute("PourLong", true) end
  expect(W.T.helpableWaxes() >= 4, "long waxes counted")
  expect(W.T.callTick() == true and W.T.calls.sent == 1, "with 3+ long waxes: a help call goes out")
  expect(W.T.callTick() == false, "not again within 4 min")
end
S.main_hold_roll = function()
  -- v77: the main with every station busy hands its best butter to an alt with room
  local W = world({ me = "o_oFlame3", best = true, held = "CroissantButter", busy = 24, peers = { { name = "PINKYSAYSG", free = 5 } } })
  W.T.heldUnstick()
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:CroissantButter", "given to the alt with room (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  local W2 = world({ me = "o_oFlame3", best = true, held = "CroissantButter", busy = 24, peers = { { name = "PINKYSAYSG", free = 0 } } })
  W2.T.heldUnstick()
  expect(W2.givenTo == nil, "nobody has room: kept")
end
S.hud_strip = function()
  -- v78 (the user Dec 12 19:42): game menus hidden on alts except while a crate waits; effects stripped
  local W = world({})
  local calls = {}
  W.SAB.PF = W.SAB.PF or {}
  W.SAB.PF.hideHud = function(on) W.SAB.CFG.HideHud = on calls[#calls + 1] = tostring(on) end
  W.SAB.CRATE = { on = false, waiting = false }
  W.SAB.CFG.HideHud = false
  expect(W.T.hudTick() == true and W.SAB.CFG.HideHud == true, "alt: menus hidden")
  W.SAB.CRATE.waiting = true
  expect(W.T.hudTick() == true and W.SAB.CFG.HideHud == false, "a crate waits: menus back for its Open button")
  W.SAB.CRATE.waiting = false
  W.T.hudTick()
  expect(W.SAB.CFG.HideHud == true, "and hidden again after")
  local Wm = world({ me = "o_oFlame3" })
  Wm.SAB.PF = Wm.SAB.PF or {} Wm.SAB.PF.hideHud = function(on) Wm.SAB.CFG.HideHud = on end
  Wm.SAB.CFG.HideHud = false
  expect(Wm.T.hudTick() == false and Wm.SAB.CFG.HideHud == false, "the main keeps its menus")
  local pe = new("ParticleEmitter", "Sparkle", W.SAB.S.plot, { Enabled = true })
  local tg = new("BillboardGui", "TimerGui", W.SAB.S.plot, { Enabled = true })
  W.T.stripOne(pe) W.T.stripOne(tg)
  expect(pe._props.Enabled == false, "particles off")
  expect(tg._props.Enabled == true, "the wax timers CHURN reads stay")
end
S.prompt_leak = function()
  -- Dec 25: the game's prompt pop-up keeps every prompt it showed; dead entries out, live ones stay
  local W = world({})
  local T = W.T
  local function trove(...) return { _cleaning = false, _objects = { ... } } end
  local function scope(alive) return { InnerScope = function() end, Trove = alive and trove() or nil } end
  local live, thing = scope(true), {}
  local root = trove({ scope(false), "Destroy" }, { live, "Destroy" }, { scope(false), "Destroy" }, { thing, "Destroy" })
  local busy = trove({ {}, "Disconnect" })
  local val = trove({ trove(), "Destroy" }, { busy, "Destroy" }, { trove(), "Destroy" })
  T.pf.root, T.pf.vals, T.pf.at = root, { val }, 0
  W.SAB.CFG.NoRender = true
  local c = { Function = "pop", Enabled = true }
  function c:Disable() self.Enabled = false end
  function c:Enable() self.Enabled = true end
  local other = { Function = "other", Enabled = true, Disable = function(self) self.Enabled = false end }
  local oGC, oInfo, oSv = getconnections, debug.info, SERVICES.ProximityPromptService
  SERVICES.ProximityPromptService = { PromptShown = {} }
  getconnections = function() return { c, other } end
  debug.info = function(f, w) if f == "pop" then return "ReplicatedStorage.Packages.ExpressivePrompts" elseif f == "other" then return "Finder" end return oInfo and oInfo(f, w) end
  expect(T.promptTick() == true, "swept")
  expect(#root._objects == 2 and root._objects[1][1] == live and root._objects[2][1] == thing, "dead scopes out, the live one and other things stay in order")
  expect(#val._objects == 1 and val._objects[1][1] == busy, "emptied Troves out, one in use stays")
  expect(T.pf.scopes == 2 and T.pf.troves == 2, "counted")
  expect(c.Enabled == false and other.Enabled == true, "alt, 3D off: only the pop-up listener is paused")
  expect(T.promptTick() == false, "once a minute")
  root._cleaning = true root._objects[1] = { scope(false), "Destroy" } T.pf.at = 0 T.promptTick()
  expect(#root._objects == 2, "a list being cleaned is left alone")
  W.SAB.CFG.NoRender = false T.pf.at = 0 T.promptTick()
  expect(c.Enabled == true, "3D on: pop-ups back")
  W.SAB.CFG.NoRender = true GENV.SAB_TEAM_PROMPTFIX = false T.pf.at = 0
  expect(T.promptTick() == false and c.Enabled == true, "switched off: nothing done")
  GENV.SAB_TEAM_PROMPTFIX = nil
  local Wm = world({ me = "o_oFlame3" })
  Wm.SAB.CFG.NoRender = true Wm.T.pf.root, Wm.T.pf.vals, Wm.T.pf.at = trove(), {}, 0
  Wm.T.promptTick()
  expect(c.Enabled == true, "the main keeps its pop-ups")
  getconnections, debug.info, SERVICES.ProximityPromptService = oGC, oInfo, oSv
end
S.sound_free = function()
  local W = world({})
  local Inst = getmetatable(W.me) Inst.FindFirstAncestor = Inst.FindFirstAncestor or function() return nil end
  local s1 = new("Sound", "Pop", W.SAB.S.plot, { Volume = 1, SoundId = "rbxassetid://1" })
  local s2 = new("Sound", "Song", W.SAB.S.plot, { Volume = 1, SoundId = "rbxassetid://2" })
  s2._attrs.LazySoundId = "rbxassetid://2"
  W.T.stripOne(s1) W.T.stripOne(s2)
  expect(s1._props.Volume == 0 and s2._props.Volume == 0, "both muted")
  expect(s1._props.SoundId == "" and s2._props.SoundId == "rbxassetid://2", "audio dropped, a lazy song keeps its id")
  GENV.SAB_TEAM_SNDFREE = false
  local s3 = new("Sound", "Pop", W.SAB.S.plot, { Volume = 1, SoundId = "rbxassetid://1" })
  W.T.stripOne(s3)
  GENV.SAB_TEAM_SNDFREE = nil
  expect(s3._props.SoundId == "rbxassetid://1", "off switch")
end
S.alt_glaze_own_first = function()
  -- v79 (the user Dec 12 20:19): a full alt glaze-farms on its own free stations, the main busy or not
  local W = world({ best = true, altglaze = true, stations = 24, busy = 20, noGuild = true, pad = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 5, fill = 174, fcap = 150 }, { name = "PINKYSAYSG", free = 5, fill = 10, fcap = 150 } } })
  W.T.altTick()
  expect(W.T.glazeHere == true, "full, 4 stations free: glaze-farms here although the main has room")
  expect(W.CFG.WaxOk and W.CFG.WaxOk.croissant == true, "CHURN may wax the best here")
  expect(W.T.bestPass() == false and W.givenTo == nil, "and nothing is passed while it has room")
  local W2 = world({ best = true, altglaze = true, stations = 24, busy = 24, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "o_oFlame3", role = "main", free = 5, fill = 174, fcap = 150 } } })
  W2.T.altTick()
  expect(W2.T.glazeHere ~= true, "every station busy: no glaze farm")
end
S.islands_auto = function()
  -- v80 (the user Dec 12 21:32): outside the guild's Islands -> go there by itself
  local W = world({})
  local asked = 0
  local orig = W.clan._props._invoke
  W.clan._props._invoke = function(a, ...) if a == "guildServerGo" then asked = asked + 1 return { ok = true, text = "Off to your Islands..." } end return orig(a, ...) end
  game._props.PlaceId = 80959592833753
  GENV.SAB_TEAM_HOME = "islands"
  W.T.clan.inClan = true
  expect(W.T.islandsTick() == false and asked == 0, "right after loading: waits")
  CLOCK = CLOCK + 60
  expect(W.T.islandsTick() == true and asked == 1, "then: to the Islands")
  expect(W.T.islandsTick() == false and asked == 1, "not again within 2 min")
  CLOCK = CLOCK + 130
  game._props.PlaceId = 97201694246494
  expect(W.T.islandsTick() == false and asked == 1, "in the Islands: nothing")
  game._props.PlaceId = 80959592833753
  GENV.SAB_TEAM_ISLANDS = false
  expect(W.T.islandsTick() == false and asked == 1, "off")
  GENV.SAB_TEAM_ISLANDS = nil
  game._props.PlaceId = nil
end
S.ghost_fps = function()
  -- v84 (the user Dec 14 02:19): every account at 15 FPS and GHOST: FULL; team.lua moves let the pin go
  local W = world({ me = "o_oFlame3" })
  local hrp = W.me._props.Character:FindFirstChild("HumanoidRootPart")
  local parked = 0
  local PF = { hold = nil }
  PF.cap = function(n) W.CFG.FpsCap = n end
  PF.setGhost = function(m) W.CFG.Ghost = m == 2 end
  PF.pinTick = function() hrp._props.CFrame = PF.hold hrp._props.Position = PF.hold.Position end
  PF.unpin = function() PF.hold = nil end
  PF.parkTick = function() parked = parked + 1 end
  W.SAB.PF = PF
  W.CFG.FpsCap, W.CFG.Ghost = 0, false
  expect(W.T.fpsTick() == true and W.CFG.FpsCap == 15, "the main too: 15 FPS")
  expect(W.T.fpsTick() == false, "once")
  expect(W.T.ghostTick() == true and W.CFG.Ghost == true, "ghost FULL on")
  PF.hold = CFrame.new(0, -20, 0)
  PF.pinTick() PF.pinTick()
  expect(PF.hold ~= nil and hrp.Position.Y == -20, "the pin holds it under")
  hrp._props.Position = V(300, 5, 0) -- team.lua teleported it to the main
  PF.pinTick()
  expect(PF.hold == nil and W.T.gh.released == 1, "a team move lets the pin go (no snap back)")
  PF.parkTick()
  expect(parked == 0, "no parking right after")
  CLOCK = CLOCK + 9
  PF.parkTick()
  expect(parked == 1, "parks again 8 s later")
  PF.hold = CFrame.new(0, -20, 0) PF.pinTick()
  PF.hold = CFrame.new(50, -20, 0) PF.pinTick()
  expect(PF.hold ~= nil and W.T.gh.released == 1, "a new pin of CHURN's own (ghost help) is not a team move")
end
S.ghost_roll_decor = function()
  -- v88 (the user Dec 14 02:43): on the ground while rolling; the main unlocks every decoration first
  local W = world({ me = "o_oFlame3" })
  local parked = 0
  W.SAB.PF = { hold = nil, pinTick = function() end, unpin = function() end, setGhost = function() end,
    parkTick = function() parked = parked + 1 end, parkHome = function() return true end }
  W.T.ghostHooks()
  W.CFG.AutoRoll = true
  W.SAB.PF.parkTick()
  expect(parked == 0 and W.SAB.PF.parkHome() == false, "rolling: never parks, comes up after a help")
  W.CFG.AutoRoll = false
  CLOCK = CLOCK + 20
  W.SAB.PF.parkTick()
  expect(parked == 1, "not rolling: parks as before")
  W.T.xmasCfg = { byId = {
    DecorTree = { price = 600, reward = { kind = "decor" } }, DecorWreath = { price = 300, reward = { kind = "decor" } },
    Potion30 = { price = 250, reward = { kind = "potion", minutes = 30 } } } }
  local id = W.T.decorPick(1000, 0, { owned = { DecorWreath = true } })
  expect(id == "DecorTree", "the cheapest decoration not owned yet (" .. tostring(id) .. ")")
  local id2, why = W.T.decorPick(100, 0, {})
  expect(id2 == nil and tostring(why):find("saving", 1, true), "saves for it")
  expect(W.T.decorPick(1000, 0, { owned = { "DecorTree", "DecorWreath" } }) == nil, "all owned: on to potions")
  local W2 = world({})
  W2.T.xmasCfg = W.T.xmasCfg
  expect(W2.T.decorPick(1000, 0, {}) == nil, "alts never buy decorations")
end
S.main_waxes_own = function()
  -- v93 (the user Dec 14 14:39): the main waxes every best butter it rolls while a station is free, even with
  -- its stack full of them; an alt gets one only with a free station of its own (no "holding" alts)
  local W = world({ me = "o_oFlame3", best = true, mainown = true, held = "CroissantButter", stations = 6, busy = 2,
    peers = { { name = "FlamedYou2", free = 0, stations = 24 }, { name = "PINKYSAYSG", free = 0, stations = 24 } } })
  W.T.fill = { at = os.clock() + 999, best = 150, cap = 150, entries = 150 }
  W.T.mainTick()
  expect(W.CFG.WaxOk and W.CFG.WaxOk.croissant == true, "the main waxes it here (stack full of them or not)")
  expect(W.given == nil, "no alt without a free station is given it to hold (" .. tostring(W.given) .. ")")
end
S.guild_save = function()
  -- v95 (the user Dec 15 11:12-11:13): every account keeps its Guild Points - no donations, no shop buys
  for _, me in ipairs({ "o_oFlame3", "FlamedYou2" }) do
    local W = world({ me = me, guildsave = true })
    local asked = 0
    local orig = W.clan._props._invoke
    W.clan._props._invoke = function(a, ...) if a ~= "state" then asked = asked + 1 end return orig(a, ...) end
    W.T.clan.inClan = true
    W.T.clan.bank = { bank = 0, up = {} }
    W.CFG.GuildXpBuy = true
    W.T.guildBank()
    W.T.guildShop()
    expect(asked == 0 and W.CFG.GuildXpBuy == false, me .. ": nothing donated or bought, XP buys off")
  end
end
S.private_home = function()
  -- v83 (the user Dec 14 02:13): home = his private server; never a guild Islands trip or a teleport out
  local W = world({})
  local asked, tp = 0, nil
  local orig = W.clan._props._invoke
  W.clan._props._invoke = function(a, ...) if a == "guildServerGo" then asked = asked + 1 return { ok = true } end return orig(a, ...) end
  SERVICES.TeleportService = { Teleport = function(self, id) tp = id end }
  W.T.clan.inClan = true
  game._props.PlaceId = 80959592833753
  game._props.PrivateServerId = ""
  rawset(W.Players, "GetPlayers", function() return { { Name = "FlamedYou2" }, { Name = "SomeStranger" } } end)
  CLOCK = CLOCK + 60
  expect(W.T.islandsTick() == false and asked == 0, "public server: no Islands trip")
  expect(W.T.isl.msg:find("NOT in the private server", 1, true) ~= nil, "says it is not in the private server")
  game._props.PrivateServerId = "abc"
  W.T.islandsTick()
  expect(W.T.isl.msg == "" and W.T.serverKind() == "private", "private server: all good")
  -- v89: the client reads PrivateServerId as "": only our own accounts in the server = private
  game._props.PrivateServerId = ""
  rawset(W.Players, "GetPlayers", function() return { { Name = "FlamedYou2" } } end)
  expect(W.T.serverKind() == "private", "only our accounts: private")
  rawset(W.Players, "GetPlayers", nil)
  GENV.SAB_TEAM_UNFREEZE = nil
  W.T.freezeStep(false) W.T.freezeStep(false)
  expect(W.T.freezeStep(false) == false and tp == nil, "frozen: no teleport (would land public)")
  expect(W.T.islandsBack() == false and asked == 0, "no Islands after a rejoin")
  expect(W.T.campIsland() == nil and W.T.campTravel(true) == false, "no island campfire trips here")
  GENV.SAB_TEAM_UNFREEZE = false
  SERVICES.TeleportService = nil
  game._props.PlaceId = nil
  game._props.PrivateServerId = nil
end
S.camp_plan = function()
  -- v81 (the user Dec 12 22:03): the main camps where most of ours live, 6 there, the rest at the other fire
  local peers = {
    { name = "o_oFlame3", role = "main", home = 2 }, { name = "GrayHairedFairy", home = 2 }, { name = "Trashgame6o9o", home = 2 },
    { name = "autofarmcash0", home = 2 }, { name = "Lightning_God121", home = 1 }, { name = "PINKYSAYSG", home = 1 },
    { name = "SeatOnMyPickle", home = 1 }, { name = "YourSeniorPapi", home = 1 }, { name = "trashgame6o9", home = 1 } }
  local function planFor(me, home)
    local list = {}
    for _, p in ipairs(peers) do if p.name ~= me then list[#list + 1] = p end end
    if me ~= "FlamedYou2" then list[#list + 1] = { name = "FlamedYou2", home = 1 } end
    local W = world({ me = me, peers = list })
    W.T.homeIsland = function() return home end
    game._props.PlaceId = 97201694246494
    local r = W.T.campIsland()
    game._props.PlaceId = nil
    return r
  end
  expect(planFor("o_oFlame3", 2) == 1, "the main goes to island 1's fire (6 of ours live there)")
  expect(planFor("FlamedYou2", 1) == 1, "FlamedYou2 stays at island 1's")
  expect(planFor("trashgame6o9", 1) == 2, "the 6th alt of island 1 goes to island 2's fire")
  expect(planFor("GrayHairedFairy", 2) == 2, "island 2's alts stay")
end
S.guild_bank = function()
  -- v62 (the user, Dec 10: upgrade the new guild as fast as possible)
  local W = world({})
  W.T.clan.inClan = true
  W.T.clan.level = 1
  W.T.clan.bank = { bank = 0, up = {}, captain = false }
  expect(W.T.bankNeed(W.T.clan) == 0, "level 1: nothing to save for yet")
  W.T.clan.level = 3
  expect(W.T.bankNeed(W.T.clan) == 12000, "level 3: the four level-4 upgrades (" .. W.T.bankNeed(W.T.clan) .. ")")
  W.T.clan.level = 4
  W.T.clan.bank.up = { money = 1 }
  expect(W.T.bankNeed(W.T.clan) == 9000, "money 1 bought: 9000")
  -- (v96: donating and buying: S.v96_guild_bank)
  local Wl = world({ me = "o_oFlame3" })
  Wl.T.clan.inClan, Wl.T.clan.level, Wl.T.clan.count = true, 3, 10
  Wl.T.clan.bank = { bank = 9000, up = {}, captain = true }
  CALLS = {}
  Wl.T.guildBank()
  local b2 for _, c in ipairs(CALLS) do if c.name == "ClanRequest" and c.args[1] == "bankBuy" then b2 = c.args[2] end end
  expect(b2 == nil, "below the gate (level 3): nothing (10 members fit 2 islands)")
end
S.starter_alt = function()
  -- v62: a new account (cash and an hour of income below the best butter's price) climbs with UPGRADES
  local W = world({ best = true, cash = 1000, stations = 2, busy = 0, noGuild = true })
  W.T.altTick()
  expect(W.T.starter == true and W.CFG.Best == 4, "a new account: Best = UPGRADES (" .. tostring(W.CFG.Best) .. ")")
  local W2 = world({ best = true, cash = 1e30, stations = 24, busy = 0, noGuild = true })
  W2.T.altTick()
  expect(not W2.T.starter and W2.CFG.Best == 0, "an established one: best only")
end
S.best_no_taker_waxed = function()
  -- v62: a full alt holding the best butter with nobody able to take it for 60 s waxes it itself
  local W = world({ best = true, stations = 24, busy = 0, noGuild = true, held = "CroissantButter", stack = stackOf(150, "CroissantButter"),
    peers = { { name = "PINKYSAYSG", free = 0, fill = 10, fcap = 100, holding = "CookieButter" } } })
  W.T.altTick()
  expect(not W.T.glazeHere, "first: held for an account that needs it")
  W.T.bestPass()
  expect(W.T.bp.noTakerSince ~= nil, "nobody to take it: noted")
  CLOCK = CLOCK + 61
  W.T.altTick()
  expect(W.T.glazeHere and (W.CFG.WaxOk or {}).croissant, "after 60 s: waxed here (no Derby pulls lost)")
end
S.unstick_wanted_stale = function()
  -- v57: a wanted butter not bought in 60 s is rolled on (nothing may hold the lever for good), also
  -- with the Derby pulls (Auto Roll off); a Limited never
  local W = world({ pad = "CroissantButter" })
  W.T.clan.inClan = true
  W.SAB.CFG.Targets = { croissant = true }
  W.T.arUnstick()
  CLOCK = CLOCK + 30
  expect(not W.T.arUnstick(), "wanted, 30 s: waits for CHURN to buy it")
  CLOCK = CLOCK + 31
  expect(W.T.arUnstick() and W.T.unstick.pulls == 1, "wanted but not bought in 60 s: pulled")
  local W2 = world({ pad = "PecanPieButter" })
  W2.T.clan.inClan = true
  W2.T.arUnstick()
  CLOCK = CLOCK + 120
  expect(not W2.T.arUnstick(), "a Limited on the pad: never rolled away")
end
S.crate_ticks_cleared = function()
  -- v56: a crate ticked below the best butter's rarity is cleared (PicnicCrate stuck from long ago)
  local W = world({ best = true, me = "o_oFlame3" })
  local bestRar = SI[W.T.BESTNAME] and SI[W.T.BESTNAME].rarity
  W.SAB.CFG.CrateTicks = { lowcrate = true, topcrate = true }
  W.SAB.CR = W.SAB.CR or {}
  W.SAB.CR.list = function() return { { k = "lowcrate", rar = "Common" }, { k = "topcrate", rar = bestRar } } end
  W.T.housekeep()
  expect(W.SAB.CFG.CrateTicks.lowcrate == nil, "a Common crate tick cleared")
  expect(W.SAB.CFG.CrateTicks.topcrate == true, "the best rarity's crate kept (" .. tostring(bestRar) .. ")")
end

S.best_only_crate_gate = function()
  -- (no CrateInfo in this stand-in: a crate costs 0 here, the best butter - the Croissant - 5e18)
  local W = world({ best = true, cash = 1e18, noGuild = true })
  expect(not W.T.crateOk("BakeShopCrate"), "short of the best butter's price: no crate is opened")
  local W2 = world({ best = true, cash = 6e18, noGuild = true })
  expect(W2.T.crateOk("BakeShopCrate"), "with it: crates open")
  W.SAB.CR = { wanted = function(n) return n == "BakeShopCrate" end }
  W.T.crateGate()
  expect(W.SAB.CR.wanted("BakeShopCrate") == false and W.SAB.CR._teamOrig ~= nil, "CHURN's crate check is held by it")
  W.T.stop()
  expect(W.SAB.CR.wanted("BakeShopCrate") == true and W.SAB.CR._teamOrig == nil, "a stop puts CHURN's own back")
  local W3 = world({ cash = 1e18, noGuild = true })
  expect(W3.T.crateOk("BakeShopCrate"), "the old rules: no gate")
end
S.audit_no_rejoin = function()
  -- audit Dec 14: a failed teleport cleared S.rejoining; a memory rejoin then went to a public server
  local W = world({})
  local tp = 0
  W.SAB.S.rejoining = false
  W.SAB.CFG.Rejoin = true
  W.SAB.PF = { rejoinSame = function() tp = tp + 1 return true end }
  W.T.housekeep()
  expect(W.SAB.S.rejoining == true and W.SAB.CFG.Rejoin == false, "private home: rejoin guard back on")
  expect(W.SAB.PF.rejoinSame("memory 1700 MB > 1600 MB") == false and tp == 0, "a memory rejoin does not teleport")
  expect(logHas(W, "no rejoin (private server"), "and says so")
  GENV.SAB_TEAM_HOME = "islands"
  W.SAB.PF.rejoinSame("x")
  expect(tp == 1, "the Islands home keeps CHURN's own")
  GENV.SAB_TEAM_HOME = nil
end
S.audit_run_guard = function()
  -- audit Dec 14: CHURN left paused by a hung team job / its own capHit stop is switched on again
  local W = world({})
  local S0 = W.SAB.S
  S0.running = false
  expect(W.T.runGuard() == false, "paused: waits first")
  CLOCK = CLOCK + 250
  expect(W.T.runGuard() == true and S0.running == true, "4 min paused for nothing: running again")
  S0.running, S0.capHit, S0.capAt = false, true, CLOCK
  W.T.runGuard() CLOCK = CLOCK + 250
  expect(W.T.runGuard() == true and S0.capAt < 0, "CHURN's own stop: its retry made due")
  S0.running = false
  W.SAB.CFG.AutoStart = false
  W.T.runGuard() CLOCK = CLOCK + 250
  expect(W.T.runGuard() == false and S0.running == false, "the user's STOP stays")
  W.SAB.CFG.AutoStart = true
  W.me:SetAttribute("SquishyEquipped", "PecanPieButter")
  W.T.runGuard() CLOCK = CLOCK + 250
  expect(W.T.runGuard() == false and S0.running == false, "a Limited in hand: stays paused")
  W.me:SetAttribute("SquishyEquipped", nil)
  GENV.SAB_TEAM_RUNGUARD = false
  W.T.runGuard() CLOCK = CLOCK + 250
  expect(W.T.runGuard() == false, "off")
  GENV.SAB_TEAM_RUNGUARD = nil
end
S.audit_campfire_main_place = function()
  -- audit Dec 14: in the private server (main place) an account far from spawn goes to the fire
  local W = world({})
  tick = function() return CLOCK end
  local fire = new("Model", "NightCampfire", workspace, { Pivot = CFrame.new(100, 0, 100) })
  local ns = new("Folder", "NightSeats", workspace)
  W.SAB.CF = { nextAt = 0 }
  W.SAB.PF = { unpin = function() end }
  W.me._props.UserId = 7
  W.T.campHooks()
  local hrp = W.me._props.Character:FindFirstChild("HumanoidRootPart")
  W.SAB.CF.sit()
  expect(hrp._props.CFrame.Position.X == 100 and hrp._props.CFrame.Position.Z == 109, "went over to the campfire")
  expect(tostring(W.SAB.CF.msg):find("did not load", 1, true) ~= nil, "logs never came: tries again later")
  local log = new("Part", "LogSeat", ns, { CFrame = CFrame.new(100, 0, 104), Position = V(100, 0, 104) })
  local p = new("ProximityPrompt", "SitPrompt", log, { Enabled = true })
  log.CFrame.LookVector = V(0, 0, 1)
  p._on = function() log:SetAttribute("Occupant", W.me.UserId) end
  W.SAB.CF.sit()
  expect(W.SAB.CF.seat() == log, "a loaded log: sits")
  tick = nil
  fire._props.Parent, ns._props.Parent = nil, nil
  workspace._kids = {}
end

S.audit_goal_buy_needs_cash = function()
  -- audit Dec 14: a server goal never buys what the cash does not cover (that opens a Robux offer)
  local W = world({ pad = "SushiButter", cash = 1, noGuild = true })
  local AS = new("Folder", "AdminShow", W.RS)
  AS:SetAttribute("GoalOpen", true) AS:SetAttribute("GoalCount", 0) AS:SetAttribute("GoalTarget", 30)
  AS:SetAttribute("GoalUntil", 9e12)
  if not workspace.GetServerTimeNow then workspace._props.GetServerTimeNow = function() return TIME end end
  local did = W.T.goalStep()
  expect(not did and #PROMPTS == 0, "short of the price: not bought (" .. tostring(PROMPTS[1]) .. ")")
  W.me:FindFirstChild("MoneyValue")._props.Value = 1e30
  did = W.T.goalStep()
  expect(did and PROMPTS[1] == "BuyPrompt", "with the cash: bought for the goal")
end
S.audit_ghost_no_park_while_pulling = function()
  -- audit Dec 14: a FULL ghost does not park between Derby lever pulls
  local W = world({})
  local parked = 0
  local PF = { hold = nil, pinTick = function() end, unpin = function() end, parkTick = function() parked = parked + 1 end }
  W.SAB.PF = PF
  W.T.ghostHooks()
  W.T.dp.lastAt = CLOCK
  PF.parkTick()
  expect(parked == 0, "no parking right after a pull")
  CLOCK = CLOCK + 9
  PF.parkTick()
  expect(parked == 1, "parks again once the pulls stop")
end
S.audit_guild_no_extra_pull = function()
  -- audit Dec 14: with the Derby pulls on, the guild quest's own (slower) lever pull is left to CHURN
  local W = world({ tasks = { q("giveTo3", "giveTo", 3, 0) }, peers = { { name = "PINKYSAYSG", free = 3 } } })
  W.T.clanState()
  W.T.guildTick()
  CLOCK = CLOCK + 301
  local did = W.T.guildTick()
  expect(W.T.derbyPullOn() and not did and (W.pulls or 0) == 0, "no extra lever pull (" .. tostring(W.pulls) .. ")")
end

S.advent_butter_soon = function()
  local d = {} for i = 1, 20 do d[i] = true end
  local W = world({ me = "o_oFlame3", held = "CookieButter", advent = { today = 25, opened = d, reward = "PecanPieButter" } })
  for i = 21, 25 do d[i] = true end
  W.T.adventTick()
  expect(not W.butterClaims and W.T.adv.at - CLOCK <= 21, "hands full: again in 20 s (" .. tostring(W.T.adv.at - CLOCK) .. ")")
  W.me:SetAttribute("SquishyEquipped", nil) CLOCK = CLOCK + 25
  W.T.adventTick() expect(W.butterClaims == 1, "claimed with empty hands")
end

S.golden_main = function()
  local W = world({ me = "o_oFlame3" })
  W.SAB.CFG.Quests, W.SAB.QX.pullLeft = true, 0
  W.T.goldTick()
  expect(W.SAB.QX.pullLeft == 0, "no Golden Pull: nothing")
  W.me:SetAttribute("GoldenPulls", 2)
  CLOCK = CLOCK + 100
  W.me:SetAttribute("SquishyEquipped", "MooncakeButter")
  expect(not W.T.goldTick(), "not with full hands")
  W.me:SetAttribute("SquishyEquipped", nil)
  CLOCK = CLOCK + 100
  W.T.campFirst = true
  expect(not W.T.goldTick(), "not during the campfire")
  W.T.campFirst = false
  CLOCK = CLOCK + 100
  GENV.SAB_TEAM_GOLD = false
  expect(not W.T.goldTick(), "off switch")
  GENV.SAB_TEAM_GOLD = nil
  expect(W.T.goldTick() and W.SAB.QX.pullLeft == 3, "2 ready: 2 pulls by hand + 1 that clears the pad (" .. tostring(W.SAB.QX.pullLeft) .. ")")
  CLOCK = CLOCK + 100
  expect(not W.T.goldTick(), "not while those are still to be pulled")
  local A = world({})
  A.SAB.CFG.Quests, A.SAB.QX.pullLeft = true, 0
  A.me:SetAttribute("GoldenPulls", 2)
  expect(not A.T.goldTick(), "alts: their Derby pulls use them already")
end

-- ---- Dec 25: leftover panels, mission control, going offline
local function uiKit(W) -- just enough of CHURN's window kit
  local U = { C = setmetatable({}, { __index = function(_, k) return k end }), FT = { mono = "mono" }, made = 0, shown = {} }
  U.alt = new("ScrollingFrame", "alt", nil, { Visible = true })
  local function mk(cl, parent, props) U.made = U.made + 1 props = props or {} props.Visible = true return new(cl, cl, parent, props) end
  U.mk = mk
  U.card = function(p) return mk("Frame", p) end
  U.row = function(p) return mk("Frame", p) end
  U.lbl = function(p, t) return mk("TextLabel", p, { Text = t }) end
  U.line = function(p) local r = mk("Frame", p) return mk("TextLabel", r, { Text = "" }), mk("Frame", r) end
  U.grow = function(p) return mk("TextLabel", p, { Text = "" }) end
  U.button = function(p, t) return mk("TextButton", p, { Text = t }) end
  U.click = function(b, f) b._click = f end
  U.put = function(o, t) o.Text = t end
  W.SAB.U = U
  return U
end
local function peerFile(n, o)
  local L = { "t=" .. (o.t or TIME), "role=" .. (o.role or "alt"), "job=" .. (o.job or "") }
  for k, v in pairs(o) do if k ~= "t" and k ~= "role" and k ~= "job" then L[#L + 1] = k .. "=" .. tostring(v) end end
  FS["SAB/team/" .. n .. ".txt"] = table.concat(L, "\n")
end
S.zz_panels = function()
  local W = world({ me = "o_oFlame3" })
  local mg = W.pg.MainGui
  local away = new("Frame", "AwayButterGui", mg, { Visible = true })
  local ok = new("TextButton", "OkButton", new("Frame", "Well", away, { Visible = true }), { Visible = true })
  ok.Activated:Connect(function() away.Visible = false end)
  local pr = new("Frame", "PresentOpenGui", mg, { Visible = true })
  local ex = new("TextButton", "ExitButton", pr, { Visible = false })
  ex.Activated:Connect(function() pr.Visible = false end)
  local buy = new("TextButton", "Buy", pr, { Visible = true })
  buy.Activated:Connect(function() W.bad = true end)
  expect(not W.T.panelTick() and away.Visible, "not at once: the user may be reading it")
  CLOCK = CLOCK + 25
  expect(W.T.panelTick() and not away.Visible and pr.Visible, "away card closed after 20 s, presents still open")
  CLOCK = CLOCK + 80
  expect(not W.T.panelTick() and pr.Visible, "never while its own close button is hidden (a present is opening)")
  ex.Visible = true
  CLOCK = CLOCK + 11 W.T.panelTick()
  CLOCK = CLOCK + 95
  expect(W.T.panelTick() and not pr.Visible and not W.bad, "presents screen closed by its own X, no other button")
  GENV.SAB_TEAM_PANELS = false
  away.Visible = true CLOCK = CLOCK + 100 W.T.panelTick() CLOCK = CLOCK + 100
  expect(not W.T.panelTick() and away.Visible, "off switch")
end
S.zz_health_own = function()
  local W = world({ me = "FlamedYou2", busy = 4 })
  GENV.SAB_BRIDGE = { alive = true, last = "ok" }
  W.SAB.S.rolls = 1
  expect(#W.T.healthCheck() == 0, "a healthy account: nothing (" .. table.concat(W.T.hl.own, ";") .. ")")
  W.me:SetAttribute("SquishyEquipped", "CookieButter")
  W.T.healthCheck() CLOCK = CLOCK + 200
  expect(#W.T.healthCheck() == 0, "holding for 200 s is normal")
  CLOCK = CLOCK + 100
  expect(table.concat(W.T.healthCheck(), ";"):find("holding Cookie for 5 min", 1, true), "5 min with a free station is not (" .. table.concat(W.T.hl.own, ";") .. ")")
  W.me:SetAttribute("SquishyEquipped", nil)
  CLOCK = CLOCK + 200
  expect(table.concat(W.T.healthCheck(), ";"):find("no roll for 8 min", 1, true), "rolls stopped (" .. table.concat(W.T.hl.own, ";") .. ")")
  W.SAB.S.rolls = 2
  expect(#W.T.healthCheck() == 0, "a roll clears it")
  GENV.SAB_BRIDGE.alive = false
  W.T.healthCheck() CLOCK = CLOCK + 130 W.SAB.S.rolls = 3
  expect(table.concat(W.T.healthCheck(), ";"):find("bridge off", 1, true), "bridge gone")
  GENV.SAB_BRIDGE.alive = true
  for _ = 1, 3 do W.T.note("TEAM TEST error: boom") end
  expect(table.concat(W.T.healthCheck(), ";"):find("3 script errors", 1, true), "errors counted")
end
S.zz_mission_view = function()
  local W = world({ me = "o_oFlame3" })
  GENV.SAB_BRIDGE = { alive = true, last = "" }
  W.SAB.S.rolls = 1
  local up = {}
  GENV.SAB_BRIDGE.upload = function(p, t) up[#up + 1] = { p, t } end
  W.T.writeMe()
  local V = W.T.teamView()
  expect(V.n == 6 and V.ok == 1 and #V.probs == 5 and V.probs[1][2] == "not connected", "alone: five missing (" .. V.ok .. ", " .. #V.probs .. ")")
  for _, n in ipairs({ "FlamedYou2", "Lightning_God121", "trashgame6o9", "PINKYSAYSG" }) do new("Player", n, W.Players) peerFile(n, { ver = W.T.version, free = 4, stations = 24, inc = 2e25, dph = 1900 }) end
  peerFile("Trashgame6o9o", { t = TIME - 720, ver = W.T.version })
  peerFile("PINKYSAYSG", { t = TIME - 300, ver = W.T.version })
  peerFile("FlamedYou2", { ver = W.T.version, prob = "no roll for 9 min" })
  V = W.T.teamView()
  local txt = {} for _, p in ipairs(V.probs) do txt[#txt + 1] = p[1] .. ": " .. p[2] end txt = table.concat(txt, "\n")
  expect(V.ok == 4 and txt:find("Trashgame6o9o: not connected (last seen 12m ago)", 1, true), "gone: " .. txt)
  expect(txt:find("PINKYSAYSG: in the server, but its farm has been silent for 5m", 1, true), "frozen: " .. txt)
  expect(txt:find("FlamedYou2: no roll for 9 min", 1, true), "its own problem: " .. txt)
  -- the file: once it has stayed the same for 90 s, then not again until something changes / 15 min
  W.T.beatTick()
  expect(#up == 0, "not at once")
  local function fresh() for _, n in ipairs({ "FlamedYou2", "Lightning_God121", "trashgame6o9" }) do local f = FS["SAB/team/" .. n .. ".txt"] FS["SAB/team/" .. n .. ".txt"] = f:gsub("t=%d+", "t=" .. TIME, 1) end W.T.writeMe() end
  local function pass(s) for _ = 1, s / 30 do CLOCK, TIME = CLOCK + 30, TIME + 30 W.SAB.S.rolls = W.SAB.S.rolls + 1 fresh() W.T.beatTick() end end
  pass(120)
  expect(#up == 1 and up[1][1] == "out/health.txt" and up[1][2]:find("4 of 6 connected, 3 problem(s)", 1, true), "sent once: " .. #up .. " " .. tostring(up[1] and up[1][2]))
  pass(600)
  expect(#up == 1, "the minutes in the text do not count as a change (" .. #up .. ")")
  pass(400)
  expect(#up == 2, "again after 15 min")
  FS["SAB/team/FlamedYou2.txt"] = FS["SAB/team/FlamedYou2.txt"]:gsub("prob=[^\n]*", "prob=")
  pass(150)
  expect(#up == 3 and not up[3][2]:find("no roll", 1, true), "a solved problem is sent within 2.5 min")
  GENV.SAB_TEAM_BEAT = false pass(1800)
  expect(#up == 3, "off switch")
end
S.zz_mission_lead = function()
  local W = world({ me = "FlamedYou2" })
  peerFile("o_oFlame3", { role = "main" }) new("Player", "o_oFlame3", W.Players)
  expect(not W.T.isLead(), "the main leads")
  peerFile("o_oFlame3", { role = "main", t = TIME - 200 })
  expect(W.T.isLead(), "without the main the first by name")
end
S.zz_mission_paint = function()
  local W = world({ me = "o_oFlame3" })
  local U = uiKit(W)
  W.T.writeMe()
  W.T.paint()
  expect(W.T.ui.mc and W.T.ui.mc.Text:find("1 of 6 connected", 1, true), "headline: " .. tostring(W.T.ui.mc and W.T.ui.mc.Text))
  expect(W.T.ui.mcRows[1].Text:find("o_oFlame3", 1, true) and W.T.ui.mcRows[2].Text:find("not connected", 1, true), "rows: " .. W.T.ui.mcRows[1].Text)
  expect(W.T.ui.mcNext.Text:find("campfire", 1, true), "next events: " .. W.T.ui.mcNext.Text)
  local mc = U.made
  GENV = GENV
  local O = world({ me = "o_oFlame3" })
  GENV.SAB_TEAM_MISSION = false
  local U2 = uiKit(O)
  O.T.writeMe() O.T.paint()
  expect(not O.T.ui.mc and O.T.ui.rows[1].l.Text:find("o_oFlame3", 1, true), "off switch: the old cards")
  print(("  window objects made by the module: %d with mission control, %d with the old cards"):format(mc, U2.made))
end
S.zz_history = function()
  local W = world({ me = "FlamedYou2" })
  W.me:SetAttribute("SteadyIncomePerSecond", 1e25)
  W.T.fill.best, W.T.clan.derbyMine, W.T.clan.xp = 10, 1000, 500
  W.T.histTick()
  expect(FS["SAB/stats/FlamedYou2.csv"] == nil, "nothing before the first reading")
  for i = 0, 6 do
    CLOCK, TIME = CLOCK + 601, TIME + 601
    W.T.fill.best, W.T.clan.derbyMine, W.T.clan.xp = 10 + i, 1000 + 300 * i, 500 + 150 * i
    W.me:SetAttribute("SteadyIncomePerSecond", 1e25 * (1 + i))
    W.T.histTick()
  end
  local f = FS["SAB/stats/FlamedYou2.csv"]
  local _, lines = f:gsub("\n", "")
  expect(lines == 7 and #f < 7 * 70, "one short line per 10 min (" .. lines .. ", " .. #f .. " bytes)")
  expect(math.abs(W.T.rates.dph - 1797) <= 10, "Derby per hour " .. tostring(W.T.rates.dph))
  expect(W.T.rates.text:find("income x7", 1, true) and W.T.rates.text:find("+6 best", 1, true), W.T.rates.text)
  CLOCK, TIME = CLOCK + 601, TIME + 601
  W.T.clan.derbyMine = 5
  W.T.histTick()
  expect(W.T.rates.dph == "", "a new Derby week is not a negative rate")
  W.T.hist = { at = 0 }
  W.T.histTick()
  expect(#W.T.hist.list == 8, "read back after a reload (" .. #W.T.hist.list .. ")")
end
S.zz_events = function()
  local wx = { CycleOrder = { "Comet", "Snowfall", "GoldenHour" }, RotateFrom = 1795287600, Weathers = { { Id = "Comet", Name = "Comet", Effect = "1.5x Roll Luck" }, { Id = "Snowfall", Name = "Snowfall", Effect = "1.5x Money" }, { Id = "GoldenHour", Name = "Golden Hour", Effect = "2x Wax Speed" } } }
  local W = world({ me = "o_oFlame3", mods = { WeatherConfig = wx }, time = 1795287600 + 600 })
  W.SAB.IX.aac = { GetState = function() return { NextStartsAt = 1795287600 + 7300 } end }
  W.T.clan.derbyEnds = 1795287600 + 7200
  local E = W.T.events(TIME)
  expect(E[1].text == "campfire + Golden Hour (2x Wax Speed)" and E[1].t == 1795287600 + 3600, "next hour's weather: " .. E[1].text)
  W.RS:SetAttribute("WeatherCycle", '{"endsAt":1795288080,"startsAt":1795287600,"id":"Comet"}')
  expect(W.T.events(TIME)[1].text == "campfire + Snowfall (1.5x Money)", "the running weather corrects the order")
  W.RS:SetAttribute("WeatherCycle", "[]")
  expect(W.T.events(TIME)[1].text == "campfire + Snowfall (1.5x Money)", "and is remembered")
  expect(E[2].text == "Derby week ends" and E[3].text:find("admin show", 1, true), "in order")
  expect(W.T.span(754) == "13m" and W.T.span(11100) == "3h05" and W.T.span(190000) == "2d4h", "spans")
end
S.zz_offline = function()
  local W = world({ me = "FlamedYou2", busy = 3, held = "CookieButter" })
  W.T.clan.inClan = true
  W.SAB.CFG.Collect = true
  W.SAB.S.lastCollect = CLOCK
  expect(not W.T.offlineOn() and W.T.derbyPullOn(), "normal: pulls on")
  FS["SAB/going_offline.txt"] = "t=" .. (TIME - 60) .. " by=x"
  expect(not W.T.offlineOn(), "a flag from before this script started does not count")
  W.T.goOffline(true)
  expect(W.T.offlineOn() and not W.T.derbyPullOn(), "on: no new pulls")
  expect(not W.T.offTick() and W.T.off.msg:find("holding Cookie", 1, true), "waits for the hands: " .. W.T.off.msg)
  W.me:SetAttribute("SquishyEquipped", nil)
  expect(not W.T.offTick() and W.T.off.msg == "collecting the cash", "waits for the cash: " .. W.T.off.msg)
  W.SAB.S.lastCollect = CLOCK
  expect(W.T.offTick() and W.T.off.msg == "ready" and W.SAB.S.running, "ready, CHURN still running")
  W.T.writeMe()
  local n, wait = W.T.offCount()
  expect(n == 1 and #wait == 0, "counted: " .. n .. "/" .. #wait)
  TIME = TIME + 1300
  expect(not W.T.offlineOn() and W.T.derbyPullOn(), "not closed in 20 min: farming again")
  W.T.goOffline(true) W.T.goOffline(false)
  expect(not W.T.offlineOn(), "cancelled")
  W.T.goOffline(true) GENV.SAB_TEAM_OFFLINE = false
  expect(not W.T.offlineOn(), "off switch")
end

S.zz_gold_run_survives_refresh = function()
  local W = world({ me = "o_oFlame3" })
  local QX = W.SAB.QX
  W.SAB.CFG.Quests, QX.pullLeft, QX.pulls = true, 0, 7
  QX.refresh = function() QX.pullLeft = 0 end -- (CHURN: no open lever quest)
  QX.pullDue = function() return QX.pullLeft > 0 end
  QX.pull = function() QX.pulls, QX.pullLeft = QX.pulls + 1, QX.pullLeft - 1 end
  W.SAB.CF.due = function() return false end
  W.T.elfHooks() W.T.derbyHooks()
  W.me:SetAttribute("GoldenPulls", 2) CLOCK = CLOCK + 100
  expect(W.T.goldTick(), "asked for") QX.refresh()
  expect(QX.pullLeft == 3, "the refresh keeps the run (" .. tostring(QX.pullLeft) .. ")")
  QX.pull() QX.refresh() expect(QX.pullLeft == 2, "one done, two left")
  local rolled = W.SAB.S.plot:FindFirstChild("RolledSquishy")
  local m = new("Model", "PecanPieButter", rolled)
  QX.pull() expect(QX.pulls == 8, "a butter the farm wants is not pulled over")
  rolled._kids = {}
  QX.pull() QX.pull() QX.refresh()
  expect(QX.pulls == 10 and QX.pullLeft == 0 and W.T.gold.run == nil, "all done: Auto Roll may come back")
  CLOCK = CLOCK + 100 W.T.goldTick() CLOCK = CLOCK + 70 QX.refresh()
  expect(QX.pullLeft == 0, "never longer than a minute")
  GENV.SAB_TEAM_GOLDRUN = false CLOCK = CLOCK + 100 W.T.goldTick()
  expect(QX.pullLeft == 2 and W.T.gold.run == nil, "off switch: the old way")
end
local function arr(top) -- the game's roll table with `top` tiers
  local keys = { "Common", "Rare", "Epic", "Picnic", "Dotonbori", "Bakery" }
  local tierOf = {}
  for n, v in pairs(SI) do if type(v) == "table" then for i = 1, top do if v.rarity == keys[i] then tierOf[n] = keys[i] end end end end
  return { tierOf = tierOf, rankOf = function(r) for i = 1, top do if keys[i] == r then return i end end return 0 end }
end
S.zz_uphold_window = function()
  local sat = 1798308000
  local W = world({ me = "o_oFlame3", time = sat - 20 * 3600 })
  local T = W.T
  expect(T.tierSoon(sat - 37 * 3600) == false, "37 h before: not yet")
  expect(T.tierSoon(sat - 35 * 3600) and T.tierSoon(sat + 3600), "35 h before and an hour after without a tier: kept")
  expect(T.tierSoon(sat + 7 * 3600) == false, "7 h after: given up")
  expect(T.tierSoon(sat + 604800 - 3600), "every week")
  W.me:SetAttribute("SavedBoosts", "potion:20:2=1")
  T.campFirst = true W.SAB.CF.seat = function() return true end T.fill = { best = 150, cap = 150 }
  expect(T.boostPick(TIME) == nil, "the day before: the potion is kept")
  expect(T.boostPick(sat - 40 * 3600) ~= nil, "earlier in the week: used at the fire")
  W.me:SetAttribute("SavedBoosts", "potion:20:2=25")
  expect(T.boostPick(TIME) ~= nil, "the bag nearly full: used all the same")
  T.campFirst = false W.SAB.CFG.Quests, W.SAB.QX.pullLeft = true, 0
  W.me:SetAttribute("GoldenPulls", 3)
  expect(not T.goldTick(), "Golden Pulls are kept")
  W.me:SetAttribute("SavedBoosts", "potion:20:2=1") T.campFirst = true
  GENV.SAB_TEAM_UPHOLD = false
  expect(T.boostPick(TIME) ~= nil, "off switch")
end
S.zz_tier_new = function()
  local sat = 1798308000
  local W = world({ me = "o_oFlame3", best = true, time = sat + 600, mods = { AutoRollRules = arr(5) } })
  expect(FS["SAB/tier_o_oFlame3.txt"] ~= nil and not W.T.tierNew, "the first load only writes down the tier")
  local fs = { ["SAB/tier_o_oFlame3.txt"] = "4 0 X" }
  W = world({ me = "o_oFlame3", best = true, time = sat + 600, fs = fs, mods = { AutoRollRules = arr(5) } })
  expect(W.T.tierNew and W.T.tierSoon(TIME) == false, "a higher tier than last time: new, the waiting is over")
  W.me:SetAttribute("LuckRange", "15|4") expect(W.T.tierLocked() and W.T.goldHold(), "not rolled yet: Golden Pulls still kept")
  W.me:SetAttribute("LuckRange", "15|5") expect(not W.T.tierLocked() and not W.T.goldHold(), "its first butter is in: used")
  local txt = FS["SAB/tier_o_oFlame3.txt"]
  W = world({ me = "o_oFlame3", best = true, time = sat + 3 * 86400, fs = { ["SAB/tier_o_oFlame3.txt"] = txt }, mods = { AutoRollRules = arr(5) } })
  expect(not W.T.tierNew, "three days later: not new any more")
end
S.zz_tier_gate = function()
  local shut = true
  local gate = { isOpen = function(r) return not (shut and r == "Dotonbori") end }
  local W = world({ me = "o_oFlame3", best = true, mods = { AutoRollRules = arr(5), TierGate = gate } })
  expect(W.T.gated == "Dotonbori" and SI[W.T.BESTNAME].rarity == "Picnic", "a closed tier is not the best butter (" .. tostring(W.T.BESTNAME) .. ")")
  expect(not W.T.gateTick(), "still closed")
  shut = false
  expect(W.T.gateTick() and not W.T.gateTick(), "open: loaded again, once")
  GENV.SAB_TEAM_TIERGATE = false shut = true
  expect(W.T.tierOpen("Dotonbori"), "off switch")
end

---------------------------------------------------------------- Derby waxes (v109, Dec 25)
-- the user: alts "that have all best butters in stack already" may wax the lowest butter that still earns full help
-- points on stations set aside for it, only when the Derby needs it, and never anything of it on the main
local DWSI = {
  CakeButter = { rarity = "Epic", price = 5e5, income = 1e-15, waxDuration = 375 },
  SpicyButter = { rarity = "Legendary", price = 1e8, income = 1e-13, waxDuration = 1875 },
  BlossomButter = { rarity = "Legendary", price = 1e8, income = 1e-13, waxDuration = 1875 },
  EventTestButter = { rarity = "Legendary", price = 1, income = 1, incomeType = "MultBest", waxDuration = 1875 },
  OldTestButter = { rarity = "Legendary", price = 1, income = 1e-13, hiddenAfter = 1, waxDuration = 1875 },
  BobaButter = { rarity = "Mythic", price = 6e8, income = 1e-12, waxDuration = 3200 },
  UbeButter = { rarity = "Celestial", price = 6e9, income = 1e-11, waxDuration = 5400 },
  PeachButter = { rarity = "Divine", price = 6e10, income = 1e-10, waxDuration = 9000 },
  GingerbreadTestButter = { rarity = "Limited", price = 1, waxDuration = 700 },
  PizzaButter = { rarity = "Bakery", price = 1e18, income = 10, waxDuration = 650 }, -- (the best's own rarity)
}
local function dw(f) -- the game's wax times are in the catalogue for this test only
  return function()
    for n, v in pairs(DWSI) do SI[n] = v end
    SI.CroissantButter.waxDuration = 27000
    local ok, err = pcall(f)
    for n in pairs(DWSI) do SI[n] = nil end
    SI.CroissantButter.waxDuration = nil
    if not ok then error(err, 0) end
  end
end
local function dwStations(W) return W.SAB.S.plot:FindFirstChild("WaxStations") end
-- a butter on a station of `ws` (a new one, or the busy one `st`)
local function dwPut(ws, name, id, o)
  o = o or {}
  local st = o.st or new("Model", tostring(#ws:GetChildren() + 1), ws)
  st:SetAttribute("HasSquishy", true) st:SetAttribute("PourId", id)
  st:SetAttribute("PourLong", o.long ~= false) st:SetAttribute("PourOwner", o.owner) st:SetAttribute("Helpers", o.helpers)
  local ph = new("Part", "SquishyPlaceHolder", st)
  new("Model", name, ph)
  return st
end
local function dwClear(st) st:SetAttribute("HasSquishy", false) st._kids = {} end
-- a full alt in a guild, as live (it glaze-farms on its own free stations); o.sw: the switch
local function dwAlt(o)
  o = o or {}
  local W = world({ best = true, altglaze = true, stations = o.stations or 24, busy = o.busy or 24, held = o.held, pad = o.pad, me = o.me,
    cash = o.cash, stack = o.stack or stackOf(150, "CroissantButter"), mods = o.mods, seated = o.seated, noGuild = o.noGuild,
    peers = o.peers or { { name = "o_oFlame3", role = "main", free = 0, fill = 174 }, { name = "PINKYSAYSG", free = 0, fill = 150 } } })
  GENV.SAB_TEAM_DERBYWAX = o.sw
  return W
end
local function dwTick(W, s) CLOCK = CLOCK + (s or 0) TIME = TIME + (s or 0) W.T.altTick() end
local function dwCount(W, s) local n = 0 for _, l in ipairs(W.T.log) do if l:find(s, 1, true) then n = n + 1 end end return n end
local function dwPeer(name, extra) local f = "SAB/team/" .. name .. ".txt" FS[f] = FS[f] .. "\n" .. extra end
-- which of the cheap ones CHURN would stop on / wax now
local function dwTargets(W) return W.CFG.Targets.spicy == true and W.CFG.Targets.blossom == true end
local function dwNone(W)
  for _, k in ipairs({ "cake", "spicy", "blossom", "eventtest", "oldtest", "boba", "ube", "peach", "pizza" }) do
    if W.CFG.Targets[k] or (type(W.CFG.WaxOk) == "table" and W.CFG.WaxOk[k]) then return false, k end
  end
  return true
end

S.derby_wax_tiers = dw(function()
  local T = dwAlt().T
  local names = {}
  for i, t in ipairs(T.DW_TIERS) do names[i] = t.rar end
  local L = table.concat(names, ",")
  expect(L == "Legendary,Mythic,Celestial,Divine", "fastest first, no Epic, no Limited, not the best's own rarity (" .. L .. ")")
  local K = T.DW_TIERS[1].keys
  expect(K.spicy == "SpicyButter" and K.blossom == "BlossomButter", "the Legendary ones")
  expect(not K.eventtest and not K.oldtest, "none that earns by event or is out of the game")
  expect(T.isDerbyWax("SpicyButter") and T.isDerbyWax("spicy") and not T.isDerbyWax("CakeButter") and not T.isDerbyWax("BobaButter")
    and not T.isDerbyWax("CroissantButter") and not T.isDerbyWax("PizzaButter") and not T.isDerbyWax("GingerbreadTestButter")
    and not T.isDerbyWax(nil) and not T.isDerbyWax(""), "isDerbyWax: the tier in use only")
  expect(T.maybeDerbyWax("BobaButter") and T.maybeDerbyWax("UbeButter") and not T.maybeDerbyWax("PeachButter")
    and not T.maybeDerbyWax("CroissantButter") and not T.maybeDerbyWax("CakeButter"), "what another alt may be on: up to the slowest allowed")
  -- a butter an event names as its free one is a Limited whatever its rarity says
  T = dwAlt({ mods = { EventConfig = { freeButter = "BlossomButter" } } }).T
  expect(T.DW_TIERS[1].keys.spicy and not T.DW_TIERS[1].keys.blossom, "an event's free butter is never one")
  -- the game's own limit is read
  T = dwAlt({ mods = { ClanConfig = { help = { minSeconds = 300 } } } }).T
  expect(T.DW_TIERS[1].rar == "Epic", "helps from 300 s on: Epic would do (" .. tostring(T.DW_TIERS[1].rar) .. ")")
  T = dwAlt({ mods = { ClanConfig = { help = { minSeconds = 1876 } } } }).T
  expect(T.DW_TIERS[1].rar == "Mythic", "Legendary too short: Mythic")
  -- only what Auto Roll can stop on
  T = dwAlt({ mods = { AutoRollRules = { tierOf = { CroissantButter = "Bakery", SpicyButter = "Legendary" }, rankOf = function() return 1 end } } }).T
  expect(#T.DW_TIERS == 1 and not T.DW_TIERS[1].keys.blossom, "only butters Auto Roll can stop on")
end)

S.derby_wax_tier_up = dw(function()
  local W = dwAlt({ busy = 0, sw = 8 })
  local T, ws = W.T, dwStations(W)
  dwTick(W)
  local function short(n, long)
    local st = dwPut(ws, SI[n] and n, "u" .. #ws:GetChildren(), { long = long })
    T.derbyWaxLive() CLOCK = CLOCK + 3 T.derbyWaxCount()
    local early = T.dw.bad
    CLOCK = CLOCK + 3 T.derbyWaxCount()
    return st, early
  end
  local _, early = short("SpicyButter", false)
  expect(early == 0 and T.dw.bad == 1, "PourLong is looked at 5 s after it was placed, not before")
  T.derbyWaxCount() T.derbyWaxCount()
  expect(T.dw.bad == 1, "each one counted once")
  short("SpicyButter", false)
  expect(T.dw.tier == 1 and T.dw.bad == 2, "two short ones: still Legendary")
  short("SpicyButter", true)
  expect(T.dw.bad == 0, "one that can be helped starts the count again")
  for _ = 1, 3 do short("BlossomButter", false) end
  expect(T.dw.tier == 2 and dwCount(W, "too fast to be helped now - Mythic") == 1, "three in a row: Mythic from here on")
  expect(T.isDerbyWax("BobaButter") and T.isDerbyWax("SpicyButter"), "one placed before is still one")
  for _, st in ipairs(ws:GetChildren()) do dwClear(st) end
  dwTick(W, 31)
  expect(W.CFG.Targets.boba == true and not W.CFG.Targets.spicy and W.CFG.WaxOk.boba == true, "the targets are the new tier's")
  for _ = 1, 3 do short("BobaButter", false) end
  expect(T.dw.tier == 3, "and again")
  for _ = 1, 4 do short("UbeButter", false) end
  expect(T.dw.tier == 3 and not T.isDerbyWax("PeachButter"), "never past the slowest allowed (" .. T.dw.tier .. ")")
end)

S.derby_wax_off_default = dw(function()
  local W = dwAlt({ busy = 20 })
  dwTick(W)
  local ok, k = dwNone(W)
  expect(W.T.dw.n == 0 and ok, "no Derby known: none of them wanted (" .. tostring(k) .. ")")
  local eff, real = W.T.freeStations()
  expect(eff == 4 and real == 4 and W.T.glazeHere == true and W.CFG.WaxOk.croissant == true, "every free station is the best butter's")
  expect(W.T.dw.can == true and W.T.dw.why == "no Derby", "it could (" .. W.T.dw.why .. ")")
  -- the off switch, also with a Derby that needs them
  W.T.derbyWaxNeed = function() return 5, "short" end
  W.T.clan.derby = { endsAt = TIME + 7200, score = 5 }
  GENV.SAB_TEAM_DERBYWAX = false
  dwTick(W, 31)
  expect(W.T.dw.n == 0 and dwNone(W) and W.T.dw.why == "switched off", "SAB_TEAM_DERBYWAX = false: off")
  GENV.SAB_TEAM_DERBYWAX = nil
  dwTick(W, 31)
  expect(W.T.dw.n == 5 and dwTargets(W), "no switch: the Derby decides")
  GENV.SAB_TEAM_DERBYWAX = false
  dwTick(W, 1)
  expect(W.T.dw.n == 0 and dwNone(W), "switched off while on: gone with the next tick")
end)

S.derby_wax_switch_number = dw(function()
  for _, c in ipairs({ { 5, 5 }, { 20, 8 }, { 1, 1 }, { 2.9, 2 }, { 0, 0 }, { -3, 0 }, { "4", 4 } }) do
    local W = dwAlt({ busy = 10, sw = c[1] })
    dwTick(W)
    expect(W.T.dw.n == c[2] and dwTargets(W) == (c[2] > 0), ("switch %s: %s stations"):format(tostring(c[1]), tostring(W.T.dw.n)))
  end
  local W = dwAlt({ busy = 10, sw = 3 })
  dwTick(W)
  expect(W.CFG.WaxOk.spicy == true and W.CFG.WaxOk.blossom == true and W.CFG.NoWax == true, "and CHURN may wax them on a full alt")
  expect(W.CFG.Targets.cake == nil and W.CFG.Targets.boba == nil and W.CFG.Targets.pizza == nil, "nothing but the Legendary ones")
  expect(W.CFG.Targets.croissant == true and W.CFG.Targets.pecanpie == true, "the best and the Limiteds as before")
  expect(W.T.mode:find("Derby waxes 0/3", 1, true) ~= nil, "mode says so (" .. tostring(W.T.mode) .. ")")
  GENV.SAB_TEAM_DERBYWAX = 6
  dwTick(W, 1)
  expect(W.T.dw.n == 6, "a changed switch counts at once")
end)

S.derby_wax_only_full_stack = dw(function()
  -- 146 in the stack and 24 waxing: full by the old count, but the 24 may still be sold or given: not here yet
  local st = stackOf(146, "CroissantButter")
  local W = dwAlt({ busy = 0, sw = 5, stack = st })
  for i = 1, 24 do dwPut(dwStations(W), "CroissantButter", "c" .. i) end
  dwTick(W)
  expect(W.T.full == true and W.T.fill.best == 170 and W.T.fill.inStack == 146, "146 + 24 waxing: full for the best butter")
  expect(W.T.dw.n == 0 and dwNone(W) and W.T.dw.can == false and W.T.dw.why == "stack 146/150", "but no Derby waxes (" .. W.T.dw.why .. ")")
  for i = 147, 150 do st.entries[i] = { name = "CroissantButter", glaze = "" } end
  dwTick(W, 61)
  expect(W.T.dw.n == 5 and W.T.dw.can == true, "150 in it: yes")
  -- a cheaper one in it is not a best one; a Limited (0.95x) counts as one
  st.entries[150] = { name = "SushiButter", glaze = "" }
  dwTick(W, 61)
  expect(W.T.dw.n == 0 and dwNone(W), "one lesser butter in it: off at once")
  st.entries[150] = { name = "PecanPieButter", glaze = "", limited = true }
  dwTick(W, 61)
  expect(W.T.dw.n == 5, "a Limited in it is fine")
  st.capacity = 160
  dwTick(W, 61)
  expect(W.T.dw.n == 0, "a bigger stack to fill: off")
  local W2 = dwAlt({ busy = 0, sw = 5, stack = stackOf(150, "SushiButter") }) -- (last week's best)
  dwTick(W2)
  expect(W2.T.dw.n == 0 and dwNone(W2), "full of last week's best: off (a new tier)")
end)

S.derby_wax_who = dw(function()
  local function off(o, f, msg)
    o.sw = 4
    local X = dwAlt(o)
    if f then f(X) end
    dwTick(X)
    expect(X.T.dw.n == 0 and dwNone(X), msg .. " (" .. tostring(X.T.dw.why) .. ")")
  end
  off({ busy = 5, noGuild = true }, nil, "no guild: no")
  off({ busy = 5, stations = 11 }, nil, "11 stations: no")
  off({ busy = 5 }, function(X) X.T.paused = true end, "wax pause: no")
  off({ busy = 5 }, function(X) X.CFG.AutoStart = false X.SAB.S.running = false end, "the user pressed STOP: no")
  off({ busy = 5 }, function(X) X.T.off.on = true end, "going offline: no")
  local Y = dwAlt({ busy = 5, stations = 12, sw = 4 }) dwTick(Y)
  expect(Y.T.dw.n == 4, "12 stations: yes")
end)

S.derby_wax_set_aside = dw(function()
  -- 20 best ones waxing, 4 stations empty, 4 set aside: for everything about the best butter this alt has none free
  local main = { name = "o_oFlame3", role = "main", free = 3, fill = 174 }
  local W = dwAlt({ busy = 20, sw = 4, peers = { main } })
  dwTick(W)
  local eff, real = W.T.freeStations()
  expect(eff == 0 and real == 4, "0 free, 4 real (" .. eff .. "/" .. real .. ")")
  dwTick(W, 6)
  expect(W.T.glazeHere == false and not W.CFG.WaxOk.croissant and W.CFG.Targets.croissant == true, "the best is not waxed here, but still kept")
  W.T.writeMe()
  local body = FS["SAB/team/FlamedYou2.txt"]
  expect(body:find("\nfree=0\n", 1, true) ~= nil, "the others read free=0")
  -- so no account sends one here
  local M = world({ best = true, me = "o_oFlame3", held = "CroissantButter", busy = 24, peers = { { name = "FlamedYou2", free = 5 } } })
  FS["SAB/team/FlamedYou2.txt"] = body:gsub("^t=%d+", "t=" .. TIME)
  expect(M.T.takerFor("croissant") == nil and M.T.takerFor("sushi") == nil, "takerFor on the main: nobody")
  M.T.heldUnstick()
  expect(M.givenTo == nil, "nothing given to it")
  -- 6 real, 4 aside: two for the best butter as ever
  local W2 = dwAlt({ busy = 18, sw = 4, peers = { main } })
  dwTick(W2) dwTick(W2, 6)
  expect(W2.T.freeStations() == 2 and W2.T.glazeHere == true and W2.CFG.WaxOk.croissant == true and dwTargets(W2), "6 empty: 2 of them for the best butter")
  -- the ones waxing take up the stations set aside, not more
  for i = 1, 3 do dwPut(dwStations(W2), "SpicyButter", "s" .. i) end
  local e2, r2 = W2.T.freeStations()
  expect(e2 == 2 and r2 == 3, "3 of them waxing: 1 left aside, 2 for the best (" .. e2 .. "/" .. r2 .. ")")
  -- fewer empty than wanted: they come free one by one, none is ever taken off a best butter
  local W3 = dwAlt({ busy = 24, sw = 4, peers = { main } })
  dwTick(W3)
  expect(W3.T.freeStations() == 0 and dwNone(W3) and W3.T.dw.n == 4, "all busy: waits, nothing wanted yet")
  dwStations(W3):GetChildren()[1]:SetAttribute("HasSquishy", false)
  dwTick(W3, 6)
  expect(dwTargets(W3) and W3.T.freeStations() == 0 and W3.T.glazeHere == false, "the first one that empties is theirs")
end)

S.derby_wax_best_to_main = dw(function()
  local main = { name = "o_oFlame3", role = "main", free = 3, fill = 174 }
  -- on the pad: bought and passed to the main although stations here are empty
  local W = dwAlt({ busy = 20, sw = 4, pad = "CroissantButter", peers = { main } })
  dwTick(W) dwTick(W, 6)
  expect(W.T.bestPass() == true and W.me:GetAttribute("SquishyEquipped") == "CroissantButter", "a best on the pad is bought to pass on")
  dwTick(W, 30)
  expect(not (W.CFG.WaxOk and W.CFG.WaxOk.croissant), "not waxed on a station set aside")
  W.T.bestPass()
  expect(W.givenTo and W.givenTo[1] == "o_oFlame3:CroissantButter", "and goes to the main (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  -- the other two ways it gets there
  local W2 = dwAlt({ busy = 20, sw = 4, held = "CroissantButter", peers = { main } })
  dwTick(W2) dwTick(W2, 6)
  W2.T.heldUnstick()
  expect(W2.givenTo and W2.givenTo[1] == "o_oFlame3:CroissantButter", "heldUnstick: one in hand to the main")
  local W3 = dwAlt({ busy = 20, sw = 4, pad = "CroissantButter", peers = { main } })
  dwTick(W3) dwTick(W3, 6)
  expect(W3.T.padFlow() == true and W3.givenTo and W3.givenTo[1] == "o_oFlame3:CroissantButter", "padFlow: bought and given to the main")
  -- the cheap ones never move
  local W4 = dwAlt({ busy = 20, sw = 4, pad = "SpicyButter", peers = { main, { name = "PINKYSAYSG", free = 9, fill = 150 } } })
  dwTick(W4)
  expect(W4.T.padFlow() == false and W4.T.bestPass() == false and W4.me:GetAttribute("SquishyEquipped") == nil, "a cheap one on the pad is CHURN's")
  local W5 = dwAlt({ busy = 20, sw = 4, held = "SpicyButter", peers = { main, { name = "PINKYSAYSG", free = 9, fill = 150 } } })
  dwTick(W5)
  W5.T.bestPass()
  expect(W5.T.heldUnstick() == false and W5.T.holdPullStep() == false and W5.givenTo == nil, "one in hand is not passed on nor pulled over")
end)

S.derby_wax_main_unchanged = dw(function()
  -- the main with every station busy and a lesser butter in hand hands it to an alt with room, as before v109
  local W = world({ me = "o_oFlame3", best = true, held = "SpicyButter", busy = 24, peers = { { name = "PINKYSAYSG", free = 5 } } })
  W.T.heldUnstick()
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:SpicyButter", "main: heldUnstick as it was (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
end)

S.derby_wax_guard = dw(function()
  -- between two ticks
  local W = dwAlt({ busy = 19, sw = 4 })
  dwTick(W) dwTick(W, 6)
  expect(W.CFG.WaxOk.croissant == true and W.T.glazeHere == true, "5 empty, 4 aside: one best may be waxed")
  W.T.derbyWaxGuard()
  expect(W.CFG.WaxOk.croissant == true, "the guard leaves it while there is one")
  local st = dwPut(dwStations(W), "CroissantButter", "b1")
  W.T.derbyWaxGuard()
  expect(not W.CFG.WaxOk.croissant and W.T.glazeHere == false, "it is on: no second one on a station set aside")
  expect(W.CFG.WaxOk.spicy == true and dwTargets(W) and W.CFG.Targets.croissant == true, "the cheap ones still may, the best is still kept")
  -- no more than n
  for i = 1, 3 do dwPut(dwStations(W), "SpicyButter", "g" .. i) end
  W.T.derbyWaxGuard()
  expect(dwTargets(W), "3 of 4: one more")
  W.me:SetAttribute("SquishyEquipped", "SpicyButter")
  local s4 = dwPut(dwStations(W), "BlossomButter", "g4")
  W.T.derbyWaxGuard()
  expect(dwTargets(W), "something in hand: left as it is (never sold on the way)")
  W.me:SetAttribute("SquishyEquipped", nil)
  W.T.derbyWaxGuard()
  expect(not W.CFG.Targets.spicy and not W.CFG.Targets.blossom and W.CFG.Targets.croissant == true, "4 of 4: no more are bought")
  -- run by itself as soon as the hands change (the hook)
  local W2 = dwAlt({ busy = 19, sw = 4 })
  W2.SAB.TM.waxes, W2.SAB.HX = function() return {} end, { can = function() return true end, list = function() return {} end }
  expect(W2.T.derbyWaxHooks() == true, "hooks in")
  dwTick(W2) dwTick(W2, 6)
  W2.me:SetAttribute("SquishyEquipped", "CroissantButter")
  expect(W2.CFG.WaxOk.croissant == true, "in hand: may be placed")
  dwPut(dwStations(W2), "CroissantButter", "b1")
  W2.me:SetAttribute("SquishyEquipped", nil)
  expect(not W2.CFG.WaxOk.croissant, "placed: the next one may not, without waiting for a tick")
end)

S.derby_wax_no_more_than_n = dw(function()
  local W = dwAlt({ busy = 10, sw = 3 })
  local ws = dwStations(W)
  dwTick(W)
  for i = 1, 3 do
    expect(dwTargets(W), "before number " .. i .. ": wanted")
    dwPut(ws, i == 2 and "BlossomButter" or "SpicyButter", "n" .. i)
    dwTick(W, 6)
  end
  expect(dwNone(W) and W.T.derbyWaxLive() == 3 and W.T.dw.want == false, "3 of 3 on: none wanted")
  local eff, real = W.T.freeStations()
  expect(eff == 11 and real == 11, "the other 11 are the best butter's")
  dwClear(ws:GetChildren()[11])
  dwTick(W, 6)
  expect(W.T.derbyWaxLive() == 2 and dwTargets(W) and W.T.freeStations() == 11, "one finished: its station gets the next")
  -- one bought meanwhile goes to a station
  local W2 = dwAlt({ busy = 10, sw = 1, held = "SpicyButter" })
  dwPut(dwStations(W2), "SpicyButter", "x1")
  dwTick(W2)
  expect(W2.CFG.Targets.spicy == true and W2.CFG.WaxOk.spicy == true, "one in hand is waxed, not sold")
  -- none free at all: not kept
  local W3 = dwAlt({ busy = 24, sw = 4, held = "SpicyButter" })
  dwTick(W3)
  expect(not W3.CFG.Targets.spicy, "no station at all for the one in hand: sold like any other")
end)

S.derby_wax_release = dw(function()
  local W = dwAlt({ busy = 18, sw = 4 })
  dwTick(W) dwTick(W, 6)
  dwPut(dwStations(W), "SpicyButter", "r1") dwPut(dwStations(W), "SpicyButter", "r2")
  dwTick(W, 6)
  expect(W.T.freeStations() == 2, "on: 4 empty, 2 of them aside")
  GENV.SAB_TEAM_DERBYWAX = false
  dwTick(W, 6)
  local eff, real = W.T.freeStations()
  expect(W.T.dw.n == 0 and dwNone(W) and eff == 4 and real == 4, "off: every empty station is the best butter's again")
  expect(W.T.glazeHere == true and W.CFG.WaxOk.croissant == true, "with that very tick")
  expect(W.T.derbyWaxLive() == 2 and not W.T.mode:find("Derby waxes", 1, true), "the two on finish by themselves")
  -- the best butter gets the set-aside stations back in the tick it goes off, not one later
  local W1 = dwAlt({ busy = 20, sw = 4 })
  dwTick(W1) dwTick(W1, 6)
  expect(W1.T.glazeHere == false, "4 empty, all aside")
  GENV.SAB_TEAM_DERBYWAX = false
  dwTick(W1, 6) dwTick(W1, 6)
  expect(W1.T.glazeHere == true and W1.CFG.WaxOk.croissant == true and W1.T.freeStations() == 4, "back within two ticks at most")
  -- one in hand when it goes off still goes to a station (20 s), later ones are sold
  local W2 = dwAlt({ busy = 18, sw = 4 })
  dwTick(W2)
  W2.me:SetAttribute("SquishyEquipped", "SpicyButter")
  GENV.SAB_TEAM_DERBYWAX = false
  dwTick(W2, 6)
  expect(W2.CFG.Targets.spicy == true and W2.CFG.WaxOk.spicy == true, "bought before it went off: waxed")
  expect(not W2.CFG.Targets.blossom, "but nothing else is bought any more")
  W2.me:SetAttribute("SquishyEquipped", nil)
  dwTick(W2, 6)
  expect(dwNone(W2), "nothing after that")
  W2.me:SetAttribute("SquishyEquipped", "SpicyButter")
  dwTick(W2, 60)
  expect(dwNone(W2), "one that turns up later is sold like any other")
  -- the Derby over
  local W3 = dwAlt({ busy = 18 })
  W3.T.clan.derby = { endsAt = TIME + 100, score = 5 }
  W3.T.derbyWaxNeed = function(dd, _, now) return now < dd.endsAt and 4 or 0, "x" end
  dwTick(W3)
  expect(W3.T.dw.n == 4, "on")
  dwTick(W3, 101)
  expect(W3.T.dw.n == 0 and dwNone(W3), "the Derby over: off")
end)

S.derby_wax_campfire_ask = dw(function()
  local W = dwAlt({ busy = 10, sw = 4 })
  W.T.campFirst = true
  dwTick(W)
  expect(dwNone(W) and W.T.dw.n == 4 and W.T.dw.want == false, "campfire: none bought")
  expect(W.T.freeStations() == 10, "the stations stay aside")
  W.me:SetAttribute("SquishyEquipped", "SpicyButter")
  dwTick(W, 6)
  expect(W.CFG.Targets.spicy == true, "one in hand is still waxed")
  W.me:SetAttribute("SquishyEquipped", nil)
  W.T.campFirst = false
  dwTick(W, 6)
  expect(dwTargets(W), "after it: again")
  -- a guildmate here asked for the best butter
  local W2 = dwAlt({ busy = 10, sw = 4 })
  dwTick(W2)
  W2.T.clan.asks = { rows = { { id = "a1", u = 99, n = "Pal", b = "CroissantButter", here = true, left = 9000 } } }
  dwTick(W2, 6)
  expect(W2.T.askBest == true and dwNone(W2), "an open ask: the pad is kept for the best butter")
  expect(W2.CFG.Targets.croissant == true, "which is still wanted")
  W2.T.clan.asks = { rows = {} }
  dwTick(W2, 6)
  expect(dwTargets(W2), "answered: again")
end)

S.derby_wax_pace = dw(function()
  -- more stations at once, fewer only after 10 min of asking for fewer
  local W = dwAlt({ busy = 10 })
  local T, n = W.T, 3
  T.clan.derby = { endsAt = TIME + 7200, score = 5 }
  T.derbyWaxNeed = function() return n, "short" end
  dwTick(W)
  expect(T.dw.n == 3, "on with 3")
  n = 7 dwTick(W, 10)
  expect(T.dw.n == 3, "looked at every 30 s")
  dwTick(W, 21)
  expect(T.dw.n == 7, "more: at once")
  n = 4 dwTick(W, 31)
  expect(T.dw.n == 7, "fewer: not yet")
  dwTick(W, 300) expect(T.dw.n == 7, "5 min later: not yet")
  n = 7 dwTick(W, 31) n = 4 dwTick(W, 31)
  dwTick(W, 400) expect(T.dw.n == 7, "asked for 7 in between: the 10 min start again")
  dwTick(W, 250) expect(T.dw.n == 4, "10 min of fewer: fewer")
  n = 0 dwTick(W, 31)
  expect(T.dw.n == 0, "none needed: off at once")
  expect(dwCount(W, "TEAM DERBY: 3 of my stations wax Legendary") == 1, "said once when it goes on")
  expect(dwCount(W, "TEAM DERBY: back to the best butter only") == 1, "and once when it goes off")
  expect(dwCount(W, "TEAM DERBY") == 2, "nothing in between (" .. dwCount(W, "TEAM DERBY") .. ")")
  for _ = 1, 5 do dwTick(W, 31) end
  expect(dwCount(W, "TEAM DERBY") == 2, "nor while it stays off")
  -- an error in the plan: off, said once, the alt goes on
  T.derbyWaxNeed = function() error("boom") end
  for _ = 1, 4 do dwTick(W, 31) end
  expect(T.dw.n == 0 and dwNone(W) and dwCount(W, "boom") == 1, "an error is off and said once")
end)

S.derby_wax_glaze_team = dw(function()
  local W = dwAlt({ busy = 0, sw = 4 })
  local TM, ws = W.SAB.TM, dwStations(W)
  W.SAB.HX = { can = function() return true end, list = function() return {} end }
  TM.running = {}
  TM.waxes = function()
    local out = {}
    for _, st in ipairs(ws:GetChildren()) do
      if st:GetAttribute("HasSquishy") then out[#out + 1] = { st = st, id = st:GetAttribute("PourId"), name = st:FindFirstChild("SquishyPlaceHolder"):GetChildren()[1].Name } end
    end
    return out
  end
  W.T.derbyWaxHooks()
  dwTick(W)
  dwPut(ws, "CroissantButter", "c1") dwPut(ws, "SpicyButter", "s1") dwPut(ws, "CroissantButter", "c2")
  dwTick(W, 6)
  TM.running = { c1 = true, s1 = true, c2 = true }
  local L = TM.waxes()
  expect(#L == 2 and L[1].id == "c1" and L[2].id == "c2", "the glaze team sees only the best ones (" .. #L .. ")")
  expect(TM.running.s1 == nil and TM.running.c1 and TM.running.c2, "and does not wait for the cheap one's end")
  -- one that waxes as part of the index (not off a Derby run) before the rule ever ran is seen as ever
  local W2 = dwAlt({ busy = 0 })
  W2.SAB.HX = { can = function() return true end, list = function() return {} end }
  W2.SAB.TM.waxes = function() return { { id = "s9", name = "SpicyButter" } } end
  W2.T.derbyWaxHooks()
  expect(#W2.SAB.TM.waxes() == 1, "nothing of ours known: CHURN's list as it is")
end)

-- helpers of the help tests: three plots of others and CHURN's HX as it is used here
local function dwHelp(W, alts)
  local ids, players = {}, {}
  for i, p in ipairs(alts) do
    local pl = W.Players:FindFirstChild(p) or new("Player", p, W.Players)
    pl._props.UserId = 100 + i
    players[100 + i], ids[p] = pl, 100 + i
  end
  W.Players._props.GetPlayerByUserId = function(_, id) return players[id] end
  local far = new("Folder", "FarStations", nil)
  local HX = { asked = 0, listed = 0 }
  HX.can = function(st) HX.asked = HX.asked + 1 if st:GetAttribute("Skip") then return false end return true, players[st:GetAttribute("PourOwner")], st:GetAttribute("PourId") end
  HX.list = function()
    HX.listed = HX.listed + 1
    local out = {}
    for _, st in ipairs(far:GetChildren()) do local ok, p, id = HX.can(st, TIME) if ok then out[#out + 1] = { st = st, p = p, id = id } end end
    return out
  end
  W.SAB.HX, W.SAB.TM.waxes = HX, function() return {} end
  return HX, far, ids
end
local function dwIds(L) local t = {} for i, w in ipairs(L) do t[i] = tostring(w.id) end table.sort(t) return table.concat(t, ",") end

S.derby_wax_main_helps = dw(function()
  local W = dwAlt({ me = "o_oFlame3", busy = 24, peers = { { name = "FlamedYou2", free = 0 }, { name = "PINKYSAYSG", free = 0 } } })
  local HX, far, id = dwHelp(W, { "FlamedYou2", "PINKYSAYSG", "Stranger" })
  expect(W.T.derbyWaxHooks() == true, "hooks in")
  local cheap = dwPut(far, "SpicyButter", "a", { owner = id.FlamedYou2 })
  local mythic = dwPut(far, "BobaButter", "b", { owner = id.PINKYSAYSG })
  local best = dwPut(far, "CroissantButter", "c", { owner = id.FlamedYou2 })
  local other = dwPut(far, "SpicyButter", "d", { owner = id.Stranger })
  local gone = dwPut(far, "SpicyButter", "e", { owner = 555 })
  -- (the user, Dec 25 18:14: the main may take part)
  expect((HX.can(cheap, TIME)) == true and (HX.can(mythic, TIME)) == true, "the main may help the cheap ones too")
  local ok, p, pid = HX.can(best, TIME)
  expect(ok == true and p and p.Name == "FlamedYou2" and pid == "c", "its best ones as ever, everything passed through")
  expect((HX.can(other, TIME)) == true, "a stranger's Legendary as ever")
  expect((HX.can(gone, TIME)) == true, "an owner who left: CHURN decides")
  best:SetAttribute("Skip", true)
  expect(HX.can(best, TIME) == false, "CHURN's own no stays a no")
  best:SetAttribute("Skip", nil)
  expect(dwIds(HX.list()) == "c", "but the best ones first (" .. dwIds(HX.list()) .. ")")
  best:SetAttribute("Skip", true)
  expect(dwIds(HX.list()) == "a,b,d,e", "then the rest (" .. dwIds(HX.list()) .. ")")
end)

S.derby_wax_alts_help_order = dw(function()
  local W = dwAlt({ busy = 24, peers = { { name = "o_oFlame3", role = "main", free = 0 }, { name = "PINKYSAYSG", free = 0 } } })
  local HX, far, id = dwHelp(W, { "o_oFlame3", "PINKYSAYSG", "Stranger" })
  W.T.derbyWaxHooks()
  local c1 = dwPut(far, "SpicyButter", "cheap1", { owner = id.PINKYSAYSG })
  local c2 = dwPut(far, "BlossomButter", "cheap2", { owner = id.PINKYSAYSG })
  local b1 = dwPut(far, "CroissantButter", "best1", { owner = id.PINKYSAYSG })
  local b2 = dwPut(far, "CroissantButter", "best2", { owner = id.Stranger })
  local m1 = dwPut(far, "CroissantButter", "main1", { owner = id.o_oFlame3 })
  local m2 = dwPut(far, "SushiButter", "main2", { owner = id.o_oFlame3 })
  expect(dwIds(HX.list()) == "main1,main2", "the main's first (" .. dwIds(HX.list()) .. ")")
  m1:SetAttribute("Skip", true) m2:SetAttribute("Skip", true)
  expect(dwIds(HX.list()) == "best1,best2", "then the best ones (" .. dwIds(HX.list()) .. ")")
  b1:SetAttribute("Skip", true) b2:SetAttribute("Skip", true)
  expect(dwIds(HX.list()) == "cheap1,cheap2", "then the cheap ones")
  c1:SetAttribute("Skip", true)
  expect(dwIds(HX.list()) == "cheap2", "one alone")
  c2:SetAttribute("Skip", true)
  expect(#HX.list() == 0, "none: none")
  expect((HX.can(dwPut(far, "SpicyButter", "x", { owner = id.PINKYSAYSG }), TIME)) == true, "an alt may help a cheap one")
end)

S.derby_wax_hooks_reload = dw(function()
  local W = dwAlt({ busy = 0, sw = 4, peers = { { name = "o_oFlame3", role = "main", free = 0 }, { name = "PINKYSAYSG", free = 0 } } })
  local HX, far, id = dwHelp(W, { "o_oFlame3", "PINKYSAYSG" })
  local TM, seen = W.SAB.TM, 0
  local oCan, oList = HX.can, HX.list
  local oWaxes = function() seen = seen + 1 return { { id = "s1", name = "SpicyButter" }, { id = "c1", name = "CroissantButter" } } end
  TM.waxes = oWaxes
  expect(W.T.derbyWaxHooks() == true, "in")
  local wCan = HX.can
  expect(W.T.derbyWaxHooks() == false and HX.can == wCan, "a second call changes nothing")
  local T1 = W.T
  local T2 = loadfile(FILE)()
  expect(GENV.SAB_TEAM == T2 and T2 ~= T1 and T1.alive == false, "team.lua loaded a second time")
  -- until the new one is in, the old wrappers let everything through
  seen = 0
  expect(#TM.waxes() == 2 and seen == 1, "the old module's wrapper steps aside")
  expect(T2.derbyWaxHooks() == true, "the new one hooks in")
  expect(HX.can == oCan and HX._origList == oList and TM._origWaxes == oWaxes, "round CHURN's own functions, not the old wrappers")
  dwPut(far, "SpicyButter", "h1", { owner = id.PINKYSAYSG })
  seen, HX.asked, HX.listed = 0, 0, 0
  TM.waxes() HX.can(far:GetChildren()[1], TIME)
  expect(seen == 1 and HX.asked == 1, "each called once")
  HX.list()
  expect(HX.listed == 1, "and the list once")
  -- CHURN itself loaded again: fresh tables are hooked again
  W.SAB.HX, W.SAB.TM = { can = oCan, list = oList }, { waxes = oWaxes }
  expect(T2.derbyWaxHooks() == true and W.SAB.HX.list ~= oList, "a new CHURN is hooked too")
  W.SAB.HX = nil
  expect(T2.derbyWaxHooks() == false, "no CHURN help: nothing")
end)

S.derby_wax_off_no_chain = dw(function()
  -- switched off with one in hand: it is waxed, and in the seconds before the next tick no other one is bought
  local W = dwAlt({ busy = 18, sw = 4 })
  dwHelp(W, { "o_oFlame3" })
  W.T.derbyWaxHooks()
  dwTick(W)
  W.me:SetAttribute("SquishyEquipped", "SpicyButter")
  GENV.SAB_TEAM_DERBYWAX = false
  dwTick(W, 6)
  expect(W.CFG.Targets.spicy == true, "the one in hand goes to a station")
  dwPut(dwStations(W), "SpicyButter", "z1")
  W.me:SetAttribute("SquishyEquipped", nil)
  expect(not W.CFG.Targets.spicy and not W.CFG.Targets.blossom, "placed: no next one (it would keep itself going, 20 s at a time)")
end)

S.derby_wax_held_not_sold = dw(function()
  -- one in hand waits longer than a minute (a campfire, 5 min): its station is there, it is not sold
  local W = dwAlt({ busy = 20, sw = 4, held = "SpicyButter" })
  for _ = 1, 20 do dwTick(W, 6) end
  expect(W.CFG.Targets.spicy == true and dwCount(W, "no free station for Spicy") == 0, "2 min in hand, 4 stations set aside for it: still wanted")
end)

S.derby_wax_reload_counts = dw(function()
  -- team.lua loaded again (every deploy): the helps its last run counted are not counted once more
  local W = dwAlt({ busy = 0, sw = 4 })
  dwTick(W)
  local a = dwPut(dwStations(W), "SpicyButter", "p1", { helpers = "101,102,103" })
  dwTick(W, 6)
  expect(W.T.dw.helped == 3, "3 helps")
  W.T = loadfile(FILE)()
  dwTick(W, 6) dwTick(W, 6)
  expect(W.T.dw.n == 4 and W.T.derbyWaxLive() == 1, "on again, and the one waxing is known")
  expect(W.T.dw.helped == 0, "nothing new since (" .. W.T.dw.helped .. " counted again)")
  dwClear(a)
  dwPut(dwStations(W), "SpicyButter", "p2", { helpers = "101,102" })
  dwTick(W, 6)
  expect(W.T.dw.helped == 2, "new ones count (" .. W.T.dw.helped .. ")")
end)

S.derby_wax_quiet_guild = dw(function()
  -- the guild's real members are not called for them
  local W = dwAlt({ busy = 0, sw = 4 })
  local ws = dwStations(W)
  local sent = 0
  local orig = W.clan._props._invoke
  W.clan._props._invoke = function(a, ...) if a == "callSend" then sent = sent + 1 return { ok = true } end return orig(a, ...) end
  dwTick(W)
  for i = 1, 4 do dwPut(ws, "SpicyButter", "q" .. i) end
  dwPut(ws, "CroissantButter", "qb")
  dwTick(W, 6)
  expect(W.T.helpableWaxes() == 1, "only the best one counts (" .. W.T.helpableWaxes() .. ")")
  for i = 1, 4 do dwPut(ws, "CroissantButter", "qc" .. i) end
  CLOCK = CLOCK + 500
  expect(W.T.callTick() == false and sent == 0, "no call at all while it is on")
  GENV.SAB_TEAM_DERBYWAX = false
  dwTick(W, 6)
  expect(W.T.helpableWaxes() == 5, "off: the cheap ones still waxing are not called for")
  CLOCK = CLOCK + 500
  expect(W.T.callTick() == false and sent == 0, "nor while one of them still runs (Help all would take the main to it)")
  for _, st in ipairs(ws:GetChildren()) do
    local ph = st:FindFirstChild("SquishyPlaceHolder")
    if ph and ph:FindFirstChild("SpicyButter") then st:SetAttribute("HasSquishy", nil) st:SetAttribute("PourId", nil) end
  end
  dwTick(W, 6)
  CLOCK = CLOCK + 500
  expect(W.T.callTick() == true and sent == 1, "the calls for the best ones are back")
end)

S.derby_wax_counters = dw(function()
  local W = dwAlt({ busy = 0, sw = 8 })
  local T, ws = W.T, dwStations(W)
  dwTick(W)
  local a = dwPut(ws, "SpicyButter", "k1")
  dwPut(ws, "CroissantButter", "k2", { helpers = "1,2,3" })
  for _ = 1, 4 do dwTick(W, 6) end
  expect(T.dw.placed == 1 and T.dw.helped == 0, "one placed, however often it is looked at; a best one never")
  a:SetAttribute("Helpers", "101") dwTick(W, 6)
  expect(T.dw.helped == 1, "one help")
  a:SetAttribute("Helpers", "101,102,103") dwTick(W, 6) dwTick(W, 6)
  expect(T.dw.helped == 3, "three, not four (" .. T.dw.helped .. ")")
  dwClear(a) dwTick(W, 6)
  dwPut(ws, "BlossomButter", "k3", { st = a, helpers = "101" }) dwTick(W, 6) dwTick(W, 6)
  expect(T.dw.placed == 2 and T.dw.helped == 4, "the next on the same station is a new one (" .. T.dw.placed .. "/" .. T.dw.helped .. ")")
  -- the 400-id clean-up: what is waxing now is not counted again
  for i = 1, 420 do
    a:SetAttribute("PourId", "m" .. i)
    a:SetAttribute("Helpers", "101,102,103")
    T.derbyWaxLive() T.derbyWaxCount()
  end
  expect(T.dw.seen < 400 and T.dw.placed == 422 and T.dw.helped == 4 + 3 * 420, ("420 more: each once (%d placed, %d helps, %d kept)"):format(T.dw.placed, T.dw.helped, T.dw.seen))
  local n = 0 for _ in pairs(T.dw.ids) do n = n + 1 end
  expect(n < 400, "the list does not grow (" .. n .. ")")
  -- the clean-up while others keep waxing
  local W2 = dwAlt({ busy = 0, sw = 8 })
  local T2, ws2 = W2.T, dwStations(W2)
  dwTick(W2)
  for i = 1, 3 do dwPut(ws2, "SpicyButter", "stay" .. i, { helpers = "101,102,103" }) end
  T2.derbyWaxLive() T2.derbyWaxCount()
  local r = dwPut(ws2, "SpicyButter", "go0", { helpers = "101" })
  for i = 1, 900 do r:SetAttribute("PourId", "go" .. i) T2.derbyWaxLive() T2.derbyWaxCount() end
  expect(T2.dw.placed == 903 and T2.dw.helped == 9 + 900, ("the three that stay are counted once over two clean-ups (%d, %d)"):format(T2.dw.placed, T2.dw.helped))
  expect(T2.derbyWaxLive() == 4, "and still known")
  -- off: one of them (an index butter) is not counted as a Derby wax
  local W3 = dwAlt({ busy = 0 })
  dwPut(dwStations(W3), "SpicyButter", "i1", { helpers = "101" })
  dwTick(W3) dwTick(W3, 6)
  expect(W3.T.dw.placed == 0 and W3.T.dw.helped == 0, "off: nothing counted")
end)

local function dwH(ends, a, z, w0, w1) -- two samples an hour apart
  return { ends = ends, list = { { t = z.t - 3600, own = a.own, w = w0 or 0, oth = a.oth }, { t = z.t, own = z.own, w = w1 or 0, oth = z.oth } } }
end
S.derby_wax_need = dw(function()
  local T = dwAlt().T
  GENV.SAB_TEAM_DERBYFIRST = false -- (the first place: S.derby_wax_first)
  local now = 1798200000
  local ends = now + 3 * 3600
  local dd = { endsAt = ends, up = 2, over = false }
  local function need(o)
    local H = dwH(o.ends or ends, { own = o.own0, oth = o.oth0 }, { t = now, own = o.own, oth = o.oth }, o.w0, o.w1)
    return T.derbyWaxNeed({ endsAt = o.ends or ends, up = o.up or 2, over = o.over }, H, now, o.alts or 5, o.on == true)
  end
  local base = { own0 = 10000, own = 10600, oth0 = { A = 20000, B = 14000, C = 13000 }, oth = { A = 21000, B = 14800, C = 13100 } }
  local function with(o) local c = {} for k, v in pairs(base) do c[k] = v end for k, v in pairs(o) do c[k] = v end return need(c) end
  -- mine 12400 at the end, the 2nd 17200, cushion 500: 5300 short; one station brings 280 x 2.7 h = 756
  local n, why = with({})
  expect(n == 3 and why == "about 5300 short of the top 2 at the end", ("5 alts: 2 would do, 3 at least (%d, %s)"):format(n, why))
  expect((with({ alts = 2 })) == 4, "2 alts: 4 each (" .. with({ alts = 2 }) .. ")")
  expect((with({ alts = 1 })) == 8, "1 alt: all 8 (" .. with({ alts = 1 }) .. ")")
  -- safe
  n, why = with({ own0 = 15000, own = 16000 })
  expect(n == 0 and why:find("top 2 without them", 1, true), "top 2 by itself: not needed (" .. why .. ")")
  n = with({ up = 3 }) expect(n == 3, "top 3 would be 13400: the cushion wants a little help (" .. n .. ")")
  -- the cushion once on: off only when it is safe twice over
  local close = { own0 = 14000, own = 15000 } -- (18000 at the end: 800 ahead; cushion 500)
  expect((with(close)) == 0, "800 ahead: not switched on")
  close.on = true
  expect((with(close)) == 3, "but not switched off either")
  expect((with({ own0 = 14100, own = 15200, on = true })) == 0, "1300 ahead: off")
  -- what the Derby waxes brought does not hide why they are on
  expect((with({ own0 = 14000, own = 16000, w0 = 0, w1 = 1800, on = true })) == 3, "2000 in the last hour, 1800 by them: still needed")
  -- an account that loaded again starts at 0
  local H = dwH(ends, { own = 14000, oth = base.oth0 }, { t = now, own = 16000, oth = base.oth }, 3000, 400)
  table.insert(H.list, 2, { t = now - 1800, own = 15000, w = 4400, oth = base.oth0 })
  n = T.derbyWaxNeed(dd, H, now, 5, true)
  expect(n == 3, "3000 -> 4400 -> 0 -> 400 counts as 1400, not as -2600 (" .. n .. ")")
  -- out of reach
  n, why = with({ oth0 = { A = 90000, B = 80000 }, oth = { A = 91000, B = 81000 } })
  expect(n == 0 and why:find("out of reach", 1, true), "out of reach: not at all (" .. why .. ")")
  -- the end
  expect((with({ over = true })) == 0 and (with({ ends = now - 5, on = true })) == 0, "over: off")
  expect((with({ ends = now + 800 })) == 0, "not switched on for the last 15 min")
  expect((with({ ends = now + 800, on = true, oth = { A = 21000, B = 11500 }, oth0 = { A = 20000, B = 11400 } })) >= 3, "but not switched off for them")
  expect((with({ ends = now + 50, on = true })) == 0, "the last minute: off")
  expect((T.derbyWaxNeed(nil, H, now, 5, true)) == 0 and (T.derbyWaxNeed({}, H, now, 5, true)) == 0, "no Derby: off")
  -- too early, and sooner when 6 h are not enough
  n, why = with({ ends = now + 25 * 3600 })
  expect(n == 0 and why == "too early", "25 h before: too early")
  n, why = with({ ends = now + 10 * 3600 })
  expect(n == 0 and why:find("not yet", 1, true), "10 h before, a little short: not yet (" .. why .. ")")
  local far = { ends = now + 10 * 3600, oth0 = { A = 70000, B = 60000 }, oth = { A = 71000, B = 61000 } }
  n, why = with(far)
  expect(n == 5, ("10 h before, 54900 short: 6 h would not be enough, it starts now (%d, %s)"):format(n, why))
  far.ends = now + 5.9 * 3600
  expect((with(far)) == 7, "5.9 h before, 53260 short: 7 each (" .. with(far) .. ")")
  -- once on it does not go off again because it is early
  expect((with({ ends = now + 10 * 3600, on = true })) == 3, "on early: stays on while it is needed")
  -- nothing to go by
  n, why = T.derbyWaxNeed(dd, { list = {} }, now, 5, false)
  expect(n == 0 and why == "watching the pace", "no samples yet")
  n = T.derbyWaxNeed(dd, { list = { { t = now - 1100, own = 1, w = 0, oth = base.oth }, { t = now, own = 2, w = 0, oth = base.oth } } }, now, 5, false)
  expect(n == 0, "less than 20 min of samples: not yet")
  expect((with({ oth0 = {}, oth = {} })) == 0 and (with({ oth0 = { A = 1 }, oth = { A = 90000 } })) == 0, "no standings, or fewer guilds than places: off")
  expect((T.derbyWaxNeed({ endsAt = ends }, dwH(ends, { own = 10000, oth = base.oth0 }, { t = now, own = 10600, oth = base.oth }), now, 5, false)) == 3, "without `up` it is 2")
  -- a guild that only just showed up in the standings counts with what it has
  expect((with({ oth = { A = 21000, B = 14800, D = 17150 } })) == 3, "a new guild in the list")
  -- once on, given up only when it is twice as far as they can bring (5 alts x 8 x 280 x 2.7 h = 30240)
  local farm = { oth0 = { A = 90000, B = 55000 }, oth = { A = 91000, B = 55500 } }
  expect((with(farm)) == 0, "44600 short: not begun")
  farm.on = true
  expect((with(farm)) == 8, "but not given up half way")
  farm.oth0, farm.oth = { A = 90000, B = 80000 }, { A = 91000, B = 81000 }
  expect((with(farm)) == 0, "71600 short: given up")
  GENV.SAB_TEAM_DERBYFIRST = nil
end)

S.derby_wax_first = dw(function()
  -- Dec 25 18:03: LOHO 319526 (45/min), Dawg 298093 (204/min), BIG DAWGS 294020 (2/min), 117 min left
  local T = dwAlt().T
  local now = 1798243383
  local ends = now + 117 * 60
  local function need(o)
    o = o or {}
    local l, d, b = o.l or 319526, o.d or 298093, o.b or 294020
    local z = { t = now, own = d, oth = { L = l, B = b, S = 222499 } }
    local H = dwH(o.ends or ends, { own = d - (o.dr or 204) * 60, oth = { L = l - 45 * 60, B = b - 2 * 60, S = 222300 } }, z)
    return T.derbyWaxNeed({ endsAt = o.ends or ends, up = o.up or 2 }, H, now, o.alts or 5, o.on == true)
  end
  local n, why = need()
  expect(n == 3 and why:find("first place", 1, true) ~= nil, ("second safe, the first a coin flip: on (%d, %s)"):format(n, why))
  n, why = need({ dr = 400 })
  expect(n == 0 and why:find("top 2", 1, true) and why:find("first place without", 1, true), "first by itself: off (" .. why .. ")")
  n, why = need({ l = 390000 })
  expect(n == 0 and why:find("first place is out of reach", 1, true) ~= nil, "too far for the first, second safe: off (" .. why .. ")")
  n, why = need({ b = 335000 })
  expect(n > 0 and why:find("top 2", 1, true) ~= nil, "second not safe: that comes first (" .. why .. ")")
  n, why = need({ b = 420000, l = 430000 })
  expect(n == 0 and why:find("top 2 is out of reach", 1, true) ~= nil, "nothing to win: off (" .. why .. ")")
  n = need({ ends = now + 8 * 3600, l = 395000 })
  expect(n == 0, "for the first place never before the last 6 h")
  n = need({ up = 1 }) expect(n == 3, "a league where only one moves up")
  GENV.SAB_TEAM_DERBYFIRST = false
  n = need() expect(n == 0, "switched off: only the top 2")
  GENV.SAB_TEAM_DERBYFIRST = nil
end)

S.derby_wax_sample = dw(function()
  local W = dwAlt()
  local T = W.T
  local now = 1798200000
  local dd = { endsAt = now + 7200, score = 100, standings = { { me = true, id = "us", s = 111 }, { id = "A", nm = "Aa", s = 500 }, { nm = "Bb", s = 400 } } }
  local H = T.derbyWaxSample(dd, now, { a = 36 })
  local z = H.list[1]
  expect(#H.list == 1 and z.own == 111 and z.w == 0 and z.oth.A == 500 and z.oth.Bb == 400 and z.oth.us == nil, "own and the others' points")
  T.derbyWaxSample(dd, now + 60, { a = 72, b = 500 })
  expect(H.w == 36, "what an account brought before it was first seen is not new (" .. H.w .. ")")
  T.derbyWaxSample(dd, now + 70, { b = 536 })
  T.derbyWaxSample(dd, now + 80, { a = 12, b = 536 })
  expect(H.w == 84, "one was late, one loaded again and brought 12 since (" .. H.w .. ")")
  expect(#H.list == 1, "one every ~2 min")
  for i = 1, 100 do T.derbyWaxSample(dd, now + i * 120, { a = 12 }) end
  local L = H.list
  expect(L[#L].t - L[1].t >= 5400 and L[#L].t - L[1].t <= 5640 and #L < 50, ("the last 90 min are kept (%d, %d s)"):format(#L, L[#L].t - L[1].t))
  -- kept over a reload of team.lua
  local T2 = loadfile(FILE)()
  expect(T2.derbyWaxSample(dd, now + 12001, {}) == H, "a reload goes on with them")
  -- the next week starts at nothing
  local H2 = T2.derbyWaxSample({ endsAt = dd.endsAt + 604800, score = 3, standings = { { id = "A", s = 1 } } }, now + 12200, {})
  expect(H2 ~= H and #H2.list == 1 and H2.list[1].own == 3 and GENV.SAB_DERBYHIST == H2, "a new week: new samples")
  GENV.SAB_DERBYHIST = nil
  expect(#T2.derbyWaxSample({ endsAt = 6, score = 9, standings = {} }, now, {}).list == 0, "no table: no sample")
  expect(#T2.derbyWaxSample({ endsAt = 5 }, now, {}).list == 0, "no points in it: no sample")
end)

S.derby_wax_end_to_end = dw(function()
  -- as the server sends it: 25 min of standings, on; the guild pulls ahead, off; next week, off
  local W = dwAlt({ busy = 10, peers = { { name = "o_oFlame3", role = "main", free = 0, fill = 174 }, { name = "PINKYSAYSG", free = 0, fill = 150 } } })
  local T = W.T
  local ends = TIME + 3 * 3600
  local own, oth, over = 10000, 14000, false
  local orig = W.clan._props._invoke
  W.clan._props._invoke = function(a, b)
    local v = orig(a, b)
    if a == "state" then v.data.gw = { derby = { endsAt = ends, up = 2, over = over, score = own, mine = 5,
      standings = { { id = "us", me = true, s = own }, { id = "A", s = 30000 }, { id = "B", s = oth }, { id = "C", s = 9000 } } } } end
    return v
  end
  local function min(n, a, b) for _ = 1, n do own, oth = own + a, oth + b CLOCK = CLOCK + 48 TIME = TIME + 48 FS["SAB/team/PINKYSAYSG.txt"] = FS["SAB/team/PINKYSAYSG.txt"]:gsub("^t=%d+", "t=" .. TIME) dwTick(W, 12) end end
  min(15, 10, 14)
  expect(T.dw.n == 0 and T.dw.why == "watching the pace" and dwNone(W), "15 min: watching (" .. T.dw.why .. ")")
  min(12, 10, 14)
  expect(T.dw.n >= 3 and dwTargets(W), "27 min, short of the 2nd: on (" .. T.dw.n .. ", " .. T.dw.why .. ")")
  min(1, 9000, 14) min(3, 10, 14)
  expect(T.dw.n == 0 and dwNone(W), "far ahead: off (" .. T.dw.why .. ")")
  ends, own, oth = ends + 604800, 0, 0
  min(30, 1, 200)
  expect(T.dw.n == 0 and T.dw.why == "too early", "next week: too early (" .. T.dw.why .. ")")
end)

S.derby_wax_stale_peer = dw(function()
  -- an alt whose status is late for a minute did not earn its helps a second time when it is back
  local W = dwAlt({ busy = 10 })
  local T = W.T
  dwPeer("PINKYSAYSG", "dwcan=true\ndwh=200")
  local f = "SAB/team/PINKYSAYSG.txt"
  local function stamp(t) FS[f] = FS[f]:gsub("^t=%d+", "t=" .. t) end
  local dd = { endsAt = TIME + 3 * 3600, score = 1000, standings = { { id = "A", s = 1 } } }
  T.clan.inClan, T.clan.derby = true, dd
  T.bestFill()
  stamp(TIME) T.derbyWaxPlan()
  local H = GENV.SAB_DERBYHIST
  TIME = TIME + 120 T.derbyWaxPlan() -- (its file is 120 s old)
  TIME = TIME + 120 stamp(TIME) T.derbyWaxPlan()
  local got = 0
  for i = 2, #H.list do got = got + math.max(0, H.list[i].w - H.list[i - 1].w) end
  expect(#H.list == 3 and got == 0, ("no new helps: %d points counted"):format(got))
end)

S.derby_wax_status = dw(function()
  local W = dwAlt({ busy = 10, sw = 4 })
  dwTick(W)
  local a = dwPut(dwStations(W), "SpicyButter", "w1", { helpers = "101,102" })
  dwTick(W, 6)
  W.T.writeMe()
  local body = FS["SAB/team/FlamedYou2.txt"]
  expect(body:find("\ndw=4\n", 1, true) and body:find("\ndwcan=true\n", 1, true) and (body .. "\n"):find("\ndwh=2\n", 1, true), "dw=4 dwcan=true dwh=2")
  GENV.SAB_TEAM_DERBYWAX = false
  dwTick(W, 6) W.T.writeMe()
  body = FS["SAB/team/FlamedYou2.txt"]
  expect(body:find("\ndw=0\n", 1, true) and body:find("\ndwcan=true\n", 1, true) and (body .. "\n"):find("\ndwh=2\n", 1, true), "off: dw=0, it still could, the count stays")
  local M = world({ me = "o_oFlame3", best = true, busy = 10 })
  M.T.writeMe()
  body = FS["SAB/team/o_oFlame3.txt"]
  expect(body:find("\ndw=0\n", 1, true) and body:find("\ndwcan=false\n", 1, true) and (body .. "\n"):find("\ndwh=0\n", 1, true), "the main: 0, false, 0")
  -- the others read them: alts that can share the work, the helps of all of them count
  local W2 = dwAlt({ busy = 10, peers = { { name = "o_oFlame3", role = "main" }, { name = "PINKYSAYSG" }, { name = "Trashgame6o9o" } } })
  dwPeer("PINKYSAYSG", "dwcan=true\ndwh=10") dwPeer("Trashgame6o9o", "dwcan=false\ndwh=5") dwPeer("o_oFlame3", "dwcan=true\ndwh=99")
  local alts, w
  W2.T.derbyWaxNeed = function(_, H, _, n) alts, w = n, H.list[#H.list].w return 0, "x" end
  W2.T.clan.derby = { endsAt = TIME + 7200, score = 5, standings = { { id = "A", s = 1 } } }
  dwTick(W2)
  TIME = TIME + 120
  for n, x in pairs({ PINKYSAYSG = { "dwh=10", "dwh=20" }, Trashgame6o9o = { "dwh=5", "dwh=10" }, o_oFlame3 = { "dwh=99", "dwh=199" } }) do
    local f = "SAB/team/" .. n .. ".txt"
    FS[f] = FS[f]:gsub("^t=%d+", "t=" .. TIME):gsub(x[1], x[2])
  end
  CLOCK = CLOCK + 40
  W2.T.derbyWaxPlan()
  expect(alts == 2, "me and the one that can (" .. tostring(alts) .. ")")
  expect(w == 1380, "115 more helps of the alts and the main = 1380 points (" .. tostring(w) .. ")")
end)

-- ===== flow review
local function dwWorld(o)
  SI.CookieButter = { rarity = "Legendary", price = 5e7, income = 1e-9, waxDuration = 1875 }
  SI.CroissantButter.waxDuration = 27000
  o.best, o.altglaze, o.mainown, o.stations = true, true, true, 24
  o.stack = o.stack or stackOf(150, "CroissantButter")
  local W = world(o)
  local ws = W.SAB.S.plot:FindFirstChild("WaxStations")
  W.st = {}
  for i = 1, 24 do
    local s = ws:FindFirstChild(tostring(i)) or new("Model", tostring(i), ws)
    new("Part", "SquishyPlaceHolder", s)
    W.st[i] = s
    if s:GetAttribute("HasSquishy") then s:SetAttribute("PourId", "b" .. i) new("Model", "CroissantButter", s.SquishyPlaceHolder) end
  end
  W.T.clan.inClan = true
  W.clear = function(i) W.st[i]:SetAttribute("HasSquishy", nil) W.st[i]:SetAttribute("PourId", nil) W.st[i].SquishyPlaceHolder._kids = {} end
  W.put = function(i, n, id) W.st[i]:SetAttribute("HasSquishy", true) W.st[i]:SetAttribute("PourId", id) new("Model", n, W.st[i].SquishyPlaceHolder) end
  -- what CHURN's decide() does with the thing in hand
  W.act = function()
    local h = W.me:GetAttribute("SquishyEquipped")
    if not h then return "empty" end
    local k = h:lower():gsub("butter$", "")
    if not W.CFG.Targets[k] then return "SELL" end
    if W.CFG.NoWax and not (type(W.CFG.WaxOk) == "table" and W.CFG.WaxOk[k]) then return "hold" end
    local busy = 0 for i = 1, 24 do if W.st[i]:GetAttribute("HasSquishy") then busy = busy + 1 end end
    return busy < 24 and "place" or "hold"
  end
  return W
end
local need = { { name = "o_oFlame3", role = "main", free = 0, fill = 174 }, { name = "PINKYSAYSG", free = 0, fill = 100 } }
local allfull = { { name = "o_oFlame3", role = "main", free = 0, fill = 174 }, { name = "PINKYSAYSG", free = 0, fill = 170 } }
local function fresh() for _, n in ipairs({ "o_oFlame3", "PINKYSAYSG" }) do local f = "SAB/team/" .. n .. ".txt" FS[f] = FS[f]:gsub("^t=%d+", "t=" .. TIME) end end
local function run(W, secs) for _ = 1, math.floor(secs / 6) do CLOCK = CLOCK + 6 TIME = TIME + 6 fresh() W.T.altTick() W.T.heldUnstick() W.T.bestPass() end W.T.altTick() end
S.dwf_deadlock = function()
  for _, n in ipairs({ 0, 8 }) do
    local W = dwWorld({ busy = 24, held = "CroissantButter", peers = need })
    GENV.SAB_TEAM_DERBYWAX = n > 0 and n or false
    run(W, 60)
    local at
    for f = 1, 10 do W.clear(f) run(W, 120) if os.getenv("DBG") then print(f, n, W.act(), W.T.dw.n, tostring(W.T.glazeHere), tostring(W.T.full), W.T.freeStations(), W.T.mode, tostring(W.me:GetAttribute("SquishyEquipped"))) end if not at and W.act() == "place" then at = f end if at then break end end
    print(("  n=%d: the best in hand gets a station after %s finishes"):format(n, tostring(at)))
    expect(at == 1, "n=" .. n .. ": placed at the first free station")
  end
end
S.dwf_sold = function()
  local W = dwWorld({ busy = 23, held = "CroissantButter", peers = allfull })
  GENV.SAB_TEAM_DERBYWAX = false
  W.T.altTick() print("  rule off, 1 free: " .. W.act())
  GENV.SAB_TEAM_DERBYWAX = 3
  W.T.altTick() print("  turn-on tick: " .. W.act() .. " n=" .. W.T.dw.n)
  CLOCK = CLOCK + 6 TIME = TIME + 6 fresh() W.T.altTick() print("  next tick: " .. W.act())
  expect(W.act() ~= "SELL", "a best butter in hand is not sold")
end
S.dwf_chain = function()
  local W = dwWorld({ busy = 16, held = "CookieButter", peers = need })
  GENV.SAB_TEAM_DERBYWAX = 3 W.T.altTick()
  GENV.SAB_TEAM_DERBYWAX = false
  CLOCK = CLOCK + 6 W.T.altTick()
  print("  n=" .. W.T.dw.n .. " hand=" .. W.act() .. " cookie ticked")
  local k = 0
  for i = 17, 22 do -- each tick finds a new one in hand (bought because still ticked)
    W.me:SetAttribute("SquishyEquipped", nil) W.put(i, "CookieButter", "c" .. i) W.T.derbyWaxGuard()
    if not W.CFG.Targets.cookie then break end
    k = k + 1 W.me:SetAttribute("SquishyEquipped", "CookieButter") CLOCK = CLOCK + 6 W.T.altTick()
    if W.act() ~= "place" then break end
  end
  local other = 0 for kk in pairs(W.T.derbyWaxKeys()) do if kk ~= "cookie" and W.CFG.Targets[kk] then other = other + 1 end end
  print("  waxed after the rule was off: " .. k)
  expect(k <= 1, "back to the best only at once")
end
S.dwf_off = function()
  local W = dwWorld({ busy = 21, held = "CroissantButter", peers = need })
  GENV.SAB_TEAM_DERBYWAX = 3 W.T.altTick()
  W.SAB.CFG.Collect = false GENV.SAB_TEAM_AWAYTEAM = false W.T.off.on = true
  W.T.offTick()
  print("  n=" .. W.T.dw.n .. " " .. W.act() .. " / " .. tostring(W.T.off.msg) .. " / cookie ticked: " .. tostring(W.CFG.Targets.cookie))
  expect(W.act() == "place" and W.T.dw.n == 0 and not W.CFG.Targets.cookie, "going offline gives the stations back")
end
S.dwf_quest = function()
  local W = dwWorld({ busy = 21, peers = need })
  GENV.SAB_TEAM_DERBYWAX = 3 W.T.altTick() print("  before: n=" .. W.T.dw.n)
  W.T.qs.stored, W.o.stack.entries = 20, stackOf(130, "CroissantButter").entries W.T.fill.at = -1e9
  W.T.altTick() print("  20 stored for a stack quest: n=" .. W.T.dw.n .. " full=" .. tostring(W.T.full) .. " " .. W.T.dw.msg)
end
S.dwf_hooks = function()
  local W = dwWorld({ busy = 24, peers = need })
  local base = function() return { { name = "CroissantButter", id = "b1" }, { name = "CookieButter", id = "c1" } } end
  W.SAB.TM.waxes = base W.SAB.HX = { can = function() return true end, list = function() return {} end }
  W.T.derbyWaxHooks() local w1 = W.SAB.TM.waxes
  W.clear(1) W.put(1, "CookieButter", "c1") W.T.derbyWaxLive()
  expect(#W.SAB.TM.waxes() == 1, "cheap one hidden, the best one kept")
  local old = W.T old.stop() GENV.SAB_TEAM = nil
  local T2 = loadfile(FILE)() T2.derbyWaxHooks() T2.derbyWaxHooks()
  expect(W.SAB.TM._origWaxes == base and W.SAB.TM.waxes ~= w1, "reload wraps the original")
  T2.derbyWaxLive() expect(#W.SAB.TM.waxes() == 1, "and still hides it")
end

S.derby_wax_main = dw(function()
  -- the user, Dec 25 18:14: "i dont mind if the main also has to hop on this method ... just make sure there are still
  -- dedicated stations for glaze farms": only on stations that stand empty, the best butter first
  local function mk(o)
    o.me = "o_oFlame3"
    o.peers = o.peers or { { name = "FlamedYou2", free = 0, fill = 150 }, { name = "PINKYSAYSG", free = 0, fill = 150 } }
    return dwAlt(o)
  end
  local function tick(W, s) CLOCK = CLOCK + (s or 0) TIME = TIME + (s or 0) W.T.mainTick() W.T.derbyWax(W.CFG, W.Players.LocalPlayer:GetAttribute("SquishyEquipped")) end
  local W = mk({ busy = 10, sw = 6 })
  tick(W) tick(W, 6)
  local T = W.T
  expect(T.dw.on and T.dw.n == 0 and dwTargets(W) and W.CFG.WaxOk.spicy == true, "14 stations empty: on (" .. T.dw.msg .. ")")
  expect((T.freeStations()) == 14 and T.freeFor("CroissantButter") == 14, "none set aside: the best butter sees all of them")
  expect(W.CFG.Targets.croissant == true and W.CFG.WaxOk.croissant == true, "the best one is still taken and waxed")
  T.derbyWaxGuard()
  expect(W.CFG.WaxOk.croissant == true and dwTargets(W), "the guard leaves both")
  expect(W.CFG.Targets.pizza == nil and W.CFG.Targets.boba == nil, "nothing dearer")
  local ws = dwStations(W)
  for i = 1, 4 do dwPut(ws, "SpicyButter", "m" .. i, { helpers = "101,102,103" }) end
  T.derbyWaxGuard()
  expect(dwNone(W) or not W.CFG.Targets.spicy, "4 of them: no more, at once")
  tick(W, 6)
  expect(not W.CFG.Targets.spicy and T.dw.live == 4 and T.dw.helped == 12, "nor at the next tick (" .. T.dw.live .. ", " .. T.dw.helped .. ")")
  -- two stay free for the best ones
  local W2 = mk({ busy = 22, sw = 6 })
  tick(W2) tick(W2, 6)
  expect(W2.T.dw.on and dwNone(W2), "2 empty: they are for the best butter")
  local W3 = mk({ busy = 21, sw = 6 })
  tick(W3) tick(W3, 6)
  expect(dwNone(W3), "3 empty: not begun (one more could be on its way)")
  local W3b = mk({ busy = 20, sw = 6 })
  tick(W3b) tick(W3b, 6)
  expect(dwTargets(W3b), "4 empty: one may be used")
  local W4 = mk({ busy = 24, sw = 6 })
  tick(W4) tick(W4, 6)
  expect(dwNone(W4) and (W4.T.freeStations()) == 0, "all on best butters: the glaze farm is not touched")
  -- its Auto Roll stopped on one as the last place went: that one is taken
  local W5 = mk({ busy = 22, sw = 6, pad = "SpicyButter" })
  tick(W5) tick(W5, 6)
  expect(dwNone(W5), "one on the pad never takes one of the two kept free")
  local W5b = mk({ busy = 21, sw = 6, pad = "SpicyButter" })
  tick(W5b) tick(W5b, 6)
  expect(W5b.CFG.Targets.spicy == true and W5b.CFG.Targets.blossom == nil, "3 empty: the one on the pad is taken, no other")
  -- one in hand goes to a station; with none it is let go
  local W6 = mk({ busy = 23, sw = 6, held = "SpicyButter" })
  tick(W6) tick(W6, 6)
  expect(W6.CFG.Targets.spicy == true and W6.CFG.WaxOk.spicy == true and W6.CFG.Targets.blossom == nil, "in hand, one empty: placed, no other one")
  local W7 = mk({ busy = 24, sw = 6, held = "SpicyButter" })
  tick(W7) tick(W7, 6)
  expect(not W7.CFG.Targets.spicy, "in hand, none empty: sold, the hands stay free for the best ones")
  -- a Limited on its way
  local W8 = mk({ busy = 5, sw = 6, peers = { { name = "FlamedYou2", free = 0, fill = 150, holding = "PecanPieButter" } } })
  dwPeer("FlamedYou2", "holding=PecanPieButter")
  tick(W8) tick(W8, 6)
  expect(dwNone(W8), "an alt brings a Limited: hands kept free")
  -- off again: gone at the next tick, and nothing before it is on
  GENV.SAB_TEAM_DERBYWAX = 6
  local W9 = mk({ busy = 10, sw = 6 })
  tick(W9) tick(W9, 6)
  GENV.SAB_TEAM_DERBYWAX = false
  tick(W9, 6)
  expect(not W9.T.dw.on and dwNone(W9) and W9.CFG.Targets.croissant == true, "off: best only")
  local W10 = mk({ busy = 10 })
  tick(W10) tick(W10, 40)
  expect(not W10.T.dw.on and dwNone(W10), "no need: nothing")
  -- its own switch, and a stack that is not full yet
  local W11 = mk({ busy = 10, sw = 6 })
  GENV.SAB_TEAM_DERBYMAIN = false
  tick(W11) tick(W11, 6)
  expect(not W11.T.dw.on and dwNone(W11), "switched off for the main")
  GENV.SAB_TEAM_DERBYMAIN = nil
  local W12 = mk({ busy = 10, sw = 6, stack = stackOf(146, "CroissantButter") })
  tick(W12) tick(W12, 6)
  expect(not W12.T.dw.on and dwNone(W12), "its stack first")
end)

S.derby_wax_quest_butter = dw(function()
  -- a guild quest's butter may use a set-aside station, the best one may not
  local W = dwAlt({ busy = 20, sw = 6 })
  dwTick(W) dwTick(W, 6)
  expect((W.T.freeStations()) == 0 and W.T.freeFor("CroissantButter") == 0 and W.T.freeFor("PizzaButter") == 4, "closed to the best one only")
end)

-- v110 (the user, Dec 25 18:43): a quest's butter blocked hands, pad and pulls of a full alt with every station busy
S.v110_hold_rolls_over = dw(function()
  local W = dwAlt({ busy = 24, held = "CroissantButter", pad = "CroissantButter" })
  local T = W.T
  W.CFG.Targets.croissant = true
  expect(T.rollWanted() == "CroissantButter", "hands empty: the best one on the pad is waited for")
  expect(T.rollWanted(true) == nil, "hands full, nobody with room: rolled over")
  GENV.SAB_TEAM_PADFIX = false
  expect(T.rollWanted(true) == "CroissantButter", "switched off: as in v101")
  GENV.SAB_TEAM_PADFIX = nil
  -- somebody has room: a moment for it
  local W2 = dwAlt({ busy = 24, held = "CroissantButter", pad = "CroissantButter", peers = { { name = "o_oFlame3", role = "main", free = 3, fill = 174 } } })
  W2.CFG.Targets.croissant = true
  W2.T.unstick.pad, W2.T.unstick.padSince = "CroissantButter", CLOCK
  expect(W2.T.rollWanted(true) == "CroissantButter", "the main has room: 8 s for handing over")
  CLOCK = CLOCK + 9
  expect(W2.T.rollWanted(true) == nil, "not longer")
  -- a Limited is never rolled away
  local W3 = dwAlt({ busy = 24, held = "CroissantButter", pad = "PecanPieButter" })
  expect(W3.T.rollWanted(true) == "PecanPieButter" and W3.T.rollWanted() == "PecanPieButter", "a Limited stops them always")
end)
S.v110_no_station = dw(function()
  local W = dwAlt({ busy = 24, pad = "PizzaButter" })
  W.CFG.Targets.pizza = true
  expect(W.T.rollWanted() == nil, "a lesser one and no station: rolled past at once")
  W.CFG.Targets.croissant = true
  local bought = W.T.padFlow()
  expect(bought == false and not W.me:GetAttribute("SquishyEquipped"), "and not bought to be held")
  local W2 = dwAlt({ busy = 23, pad = "PizzaButter" })
  W2.CFG.Targets.pizza = true
  expect(W2.T.rollWanted() == "PizzaButter", "a station free: waited for")
  -- set-aside stations are open to it
  local W3 = dwAlt({ busy = 20, sw = 6, pad = "PizzaButter" })
  dwTick(W3) dwTick(W3, 6)
  W3.CFG.Targets.pizza = true
  expect((W3.T.freeStations()) == 0 and W3.T.rollWanted() == "PizzaButter", "one set aside counts")
  -- what its index still misses is kept
  local W4 = dwAlt({ busy = 24, pad = "PizzaButter" })
  W4.SAB.IX = W4.SAB.IX or {}
  W4.SAB.IX.need = { pizza = true } W4.SAB.IX.want = function(k) return k == "pizza" end
  expect(W4.T.rollWanted() == "PizzaButter", "one its index misses: waited for as before")
end)
S.v110_quest_quick = dw(function()
  local function quest(o, want, rank)
    local W = dwAlt(o)
    W.T.bestFill()
    W.T.qs.stored, W.T.qs.want, W.T.qs.rank = want, want, rank or 1
    dwTick(W)
    return W
  end
  local slow = { "boba", "peach", "ube" } -- (this mock's pizza waxes in 650 s)
  local function anySlow(W) for _, k in ipairs(slow) do if W.CFG.Targets[k] then return k end end return nil end
  local W = quest({ busy = 20 }, 3)
  expect(W.CFG.Targets.spicy == true and W.CFG.WaxOk.spicy == true and W.CFG.Targets.cake == true, "3 to stack, 4 stations: the quick ones")
  expect(anySlow(W) == nil, "none that waxes for hours (" .. tostring(anySlow(W)) .. ")")
  expect(W.CFG.Targets.croissant == true and W.CFG.WaxOk.croissant == true, "the best one as ever")
  -- enough on the way: no more
  local ws = dwStations(W)
  for i = 1, 3 do dwPut(ws, "SpicyButter", "q" .. i):SetAttribute("PourEnd", TIME + 280) end
  dwTick(W, 6)
  expect(W.T.questShort() == 0 and not W.CFG.Targets.spicy, "3 on the way: no fourth")
  -- the best ones about to finish count, those with hours to go do not
  local W2 = dwAlt({ busy = 0 })
  local w2 = dwStations(W2)
  W2.T.qs.stored, W2.T.qs.want, W2.T.qs.rank = 5, 5, 1
  for i = 1, 2 do dwPut(w2, "CroissantButter", "b" .. i):SetAttribute("PourEnd", TIME + 600) end
  for i = 3, 9 do dwPut(w2, "CroissantButter", "b" .. i):SetAttribute("PourEnd", TIME + 9000) end
  expect(W2.T.questShort() == 3, "5 wanted, 2 best ones done in 10 min: 3 short (" .. W2.T.questShort() .. ")")
  -- a rare quest: nothing extra
  local W3 = quest({ busy = 20 }, 3, 13)
  expect(not W3.CFG.Targets.spicy and anySlow(W3) == nil and W3.CFG.Targets.croissant == true, "rare: the best ones fill it")
  -- no station: nothing extra
  local W4 = quest({ busy = 24 }, 3)
  expect(not W4.CFG.Targets.spicy and anySlow(W4) == nil, "every station busy: none")
  -- one in hand with its station still free is placed, without one let go
  local W5 = quest({ busy = 23, held = "SpicyButter" }, 1)
  expect(W5.CFG.Targets.spicy == true and W5.CFG.WaxOk.spicy == true, "in hand: placed")
  local W6 = quest({ busy = 24, held = "SpicyButter" }, 1)
  expect(not W6.CFG.Targets.spicy, "in hand, no station: not held")
  GENV.SAB_TEAM_QUESTSLOW = true
  local W7 = dwAlt({ busy = 20 })
  GENV.SAB_TEAM_QUESTSLOW = true
  W7.T.bestFill() W7.T.qs.stored, W7.T.qs.want, W7.T.qs.rank = 3, 3, 1
  dwTick(W7)
  expect(anySlow(W7) ~= nil, "the old way by its switch")
  GENV.SAB_TEAM_QUESTSLOW = nil
end)

local function realWant(W) -- CHURN's own IX.want (SAB_Farm_readable.lua:3900, Best = 0)
  W.SAB.IX.need = W.SAB.IX.need or {}
  W.SAB.IX.want = function(k) if W.CFG.Targets[k] then return true end return W.CFG.AutoIndex == true and W.SAB.IX.need[k] == true end
end
S.v110_real_want = dw(function()
  local W = dwAlt({ busy = 24, pad = "PizzaButter" }) realWant(W)
  W.CFG.Targets.pizza = true
  expect(W.T.rollWanted() == nil, "A1 real IX.want: lesser, no station: rolled past")
  local b = W.T.padFlow()
  expect(not b and not W.me:GetAttribute("SquishyEquipped"), "A2 real IX.want: not bought to be held")
  local W2 = dwAlt({ busy = 24, pad = "PizzaButter" }) realWant(W2) W2.SAB.IX.need.pizza = true
  expect(W2.T.rollWanted() == "PizzaButter", "A3 index one kept")
end)
S.v110_grace = dw(function()
  local W = dwAlt({ busy = 24, held = "CroissantButter", pad = "CroissantButter", peers = { { name = "o_oFlame3", role = "main", free = 3, fill = 174 } } }) realWant(W)
  W.T.bestFill() dwTick(W)
  W.T.unstick.pad, W.T.unstick.padSince = "SpicyButter", CLOCK - 2 -- as the 6 s loop left it before this one landed
  expect(W.T.rollWanted(true) == "CroissantButter", "B1 best just landed, main has room: waited for")
  CLOCK = CLOCK + 9
  expect(W.T.rollWanted(true) == nil, "B2 8 s at most")
  local W2 = dwAlt({ busy = 24, held = "CroissantButter", pad = "CroissantButter" }) realWant(W2)
  expect(W2.T.rollWanted(true) == nil, "B3 nobody: rolled over")
end)
S.v110_countdown = dw(function()
  local W = dwAlt({ busy = 0 })
  local w = dwStations(W)
  W.T.qs.stored, W.T.qs.want, W.T.qs.rank = 3, 3, 1
  for i = 1, 6 do dwPut(w, "CroissantButter", "b" .. i):SetAttribute("PourEnd", TIME - 100) end
  W.SAB.TM = W.SAB.TM or {} W.SAB.TM.left = function() return 9000 end
  expect(W.T.questShort() == 3, "C1 PourEnd past, 2.5 h on the countdown: still 3 short (" .. W.T.questShort() .. ")")
end)
S.v110_rare_slots = dw(function()
  local st = stackOf(148, "CroissantButter")
  st.stored = { { name = "CroissantButter", count = 5, index = 1 } }
  for i = 1, 2 do st.entries[#st.entries + 1] = { name = "SpicyButter", glaze = "" } end
  local W = dwAlt({ busy = 20, stack = st }) realWant(W)
  W.rem:FindFirstChild("EditStack")._invoke = function(what, a)
    if what == "Store" then table.remove(st.entries, a.index) return { ok = true } end
    return { state = st }
  end
  W.T.bestFill() W.T.full = true
  W.T.clan.inClan, W.T.clan.left, W.T.clan.rareRar = true, { rare = 2 }, "Bakery"
  for i = 1, 5 do W.T.questSlots() CLOCK = CLOCK + 31 end
  expect(150 - #st.entries >= 2, "D1 rare quest wants 2, its slots hold Legendaries: empty slots " .. (150 - #st.entries) .. ", stored " .. W.T.qs.stored)
end)

-- v111 (the user, Dec 26 04:02): the main gets up for a best butter at the campfire, waxes it and comes back
S.v111_camp_trip = dw(function()
  local function mk(o)
    o.me, o.campfire, o.seated = "o_oFlame3", true, o.seated ~= false
    o.peers = { { name = "FlamedYou2", free = 0, fill = 150 } }
    local W = dwAlt(o)
    W.T.campFirst = true
    W.T.paused = false
    W.SAB.S.running, W.SAB.S.busy = true, false
    W.SAB.CF = W.SAB.CF or {}
    W.SAB.CF.sitAt, W.SAB.CF.lost = 5, 1
    if not workspace:FindFirstChild("NightSeats") then new("Folder", "NightSeats", workspace, {}) end
    W.CFG.Targets.croissant = true
    W.hum = W.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    return W
  end
  local function go(W) CLOCK = CLOCK + 0.5 local a = W.T.campTrip() CLOCK = CLOCK + 0.5 return a or W.T.campTrip() end
  local W = mk({ busy = 22, pad = "CroissantButter" })
  expect(go(W) == true and W.hum.Sit == false and W.T.trip.n == 1, "best one on the pad, 2 stations free: up")
  expect(W.SAB.CF.sitAt == nil and W.SAB.CF.lost == 1, "not counted as a lost seat")
  CLOCK = CLOCK + 2
  expect(W.T.campTrip() == false and W.T.trip.n == 1, "on the way: nothing more")
  W.hum.Sit = true
  CLOCK = CLOCK + 2
  W.T.campTrip()
  expect(W.T.trip.out == nil and W.T.trip.bad == 0, "back on the log")
  CLOCK = CLOCK + 5
  expect(go(W) == true and W.T.trip.n == 2, "and again for the next one")
  -- not back twice: no more this fire
  CLOCK = CLOCK + 31 W.T.campTrip()
  expect(W.T.trip.bad == 1 and W.SAB.CF.nextAt == 0, "not back after 30 s")
  W.hum.Sit = true CLOCK = CLOCK + 7
  expect(go(W) == true, "one more try") CLOCK = CLOCK + 31 W.T.campTrip() W.hum.Sit = true CLOCK = CLOCK + 7
  expect(not go(W), "twice not back: it stays seated")
  W.T.campFirst = false W.T.campTrip() W.T.campFirst = true CLOCK = CLOCK + 7
  expect(go(W) == true, "the next fire starts afresh")
  expect(not go(mk({ busy = 24, pad = "CroissantButter" })), "no station free: seated")
  expect(not go(mk({ busy = 20, pad = "BobaButter" })), "a lesser one: seated")
  expect(not go(mk({ busy = 20, pad = "CroissantButter", seated = false })), "not seated: nothing to do")
  expect(not go(mk({ busy = 20, pad = "CroissantButter", cash = 0 })), "short of money: never")
  local W2 = mk({ busy = 20, pad = "CroissantButter" })
  W2.SAB.TM = W2.SAB.TM or {} W2.SAB.TM.glazeSoon = function() return true end
  expect(not go(W2), "a wax is finishing under the glaze pets: after it")
  W2.SAB.TM.glazeSoon = function() return false end
  expect(go(W2) == true, "then")
  expect(go(mk({ busy = 20, held = "CroissantButter" })) == true, "one in hand: up to wax it")
  expect(not go(mk({ busy = 24, held = "CroissantButter" })), "one in hand, no station: seated")
  local W3 = mk({ busy = 20, pad = "CroissantButter" }) W3.SAB.S.busy = true
  expect(not go(W3), "busy: later")
  local W4 = mk({ busy = 20, pad = "CroissantButter" }) W4.T.off = { on = true }
  expect(not go(W4), "closing the laptop: no")
  local W5 = mk({ busy = 20, pad = "CroissantButter" }) GENV.SAB_TEAM_CAMPTRIP = false
  expect(not go(W5), "switched off")
  GENV.SAB_TEAM_CAMPTRIP = nil
  local W6 = mk({ busy = 20, pad = "CroissantButter" }) W6.T.role = "alt"
  expect(not go(W6), "the alts stay seated (they do not roll there)")
end)

-- v112 (the user, Dec 26 05:05): all in for Derby points until the admin abuse, on all six, then as before
S.v112_derby_max = dw(function()
  local function on(min) FS["SAB/team_derbymax.txt"] = min and ("until=%d main=1 by=x"):format(TIME + min * 60) or "" end
  local dwAlt0, live = dwAlt, 60 -- (world() empties the files)
  local function dwAlt(o) local W = dwAlt0(o) on(live) W.T.dm.at = -1e9 return W end
  local function mainTick(W, s) CLOCK = CLOCK + (s or 0) TIME = TIME + (s or 0) W.T.mainTick() W.T.derbyWax(W.CFG, W.Players.LocalPlayer:GetAttribute("SquishyEquipped")) end
  local W = dwAlt({ busy = 21 })
  dwTick(W) dwTick(W, 6)
  local T = W.T
  expect(T.dm.on and T.dw.on and T.dw.n == 24, "on, every station (" .. T.dw.n .. ", " .. T.dw.why .. ")")
  expect((T.freeStations()) == 0 and dwTargets(W) and not W.CFG.Targets.boba, "3 free: Legendary only")
  expect(W.CFG.Targets.croissant == nil and not W.CFG.WaxOk.croissant, "no new best ones")
  expect(W.CFG.Campfire == false, "no campfire")
  local W1 = dwAlt({ busy = 10 })
  dwTick(W1) dwTick(W1, 6)
  expect(W1.CFG.Targets.spicy and W1.CFG.Targets.boba and W1.CFG.Targets.ube and not W1.CFG.Targets.peach and not W1.CFG.Targets.cake, "14 free: slower ones too, never one nobody can help or that takes hours")
  expect(W1.T.isDerbyWax("BobaButter") and not W1.T.isDerbyWax("CroissantButter") and not W1.T.isDerbyWax("PecanPieButter"), "what counts as one")
  -- a best one in hand is waxed, not kept in the way
  local W2 = dwAlt({ busy = 20, held = "CroissantButter" })
  dwTick(W2) dwTick(W2, 6)
  expect(W2.CFG.Targets.croissant == true and W2.CFG.WaxOk.croissant == true, "a best one in hand: placed")
  -- a Limited goes its own way
  local W3 = dwAlt({ busy = 20, pad = "PecanPieButter" })
  dwTick(W3) dwTick(W3, 6)
  expect(W3.T.rollWanted() == "PecanPieButter" and not (W3.CFG.WaxOk or {}).pecanpie, "a Limited: never rolled away, never waxed on an alt")
  -- the glaze pets and the main's team
  local TM = W.SAB.TM or {} W.SAB.TM = TM
  TM._origWaxes, TM._origAllBusy = nil, nil
  TM.waxes = function() return { { id = "x", name = "CroissantButter" } } end
  TM.allBusy = function() return true end
  TM.running, TM.glazeFor = { x = 1 }, { id = "x" }
  W.SAB.HX = W.SAB.HX or {} W.SAB.HX.list = W.SAB.HX.list or function() return {} end W.SAB.HX._dwT = nil
  T.derbyWaxHooks()
  expect(#TM.waxes() == 0 and TM.glazeFor == nil and next(TM.running) == nil, "no glaze pets")
  T.role = "main" expect(TM.allBusy() == false, "the main keeps its rolling team") T.role = "alt" expect(TM.allBusy() == true, "the alts as ever")
  -- its end
  TIME = TIME + 3601 CLOCK = CLOCK + 10
  dwTick(W, 1)
  expect(not T.dm.on and T.dw.n == 0 and not T.dw.on and dwNone(W), "over at its time (" .. T.dw.why .. ")")
  expect(#TM.waxes() == 1, "glaze pets back")
  dwTick(W, 6)
  expect(W.CFG.Targets.croissant == true or T.dropBest, "best only again")
  -- the main
  on(60)
  local M = dwAlt({ me = "o_oFlame3", busy = 20, peers = { { name = "FlamedYou2", free = 0, fill = 150 } } })
  mainTick(M) mainTick(M, 6)
  expect(M.T.dm.on and M.T.dw.n == 24 and dwTargets(M) and M.CFG.Targets.croissant == nil and M.CFG.Campfire == false, "the main: all in too")
  expect(M.CFG.WaxOk.spicy == true, "and waxes them")
  local M2 = dwAlt({ me = "o_oFlame3", busy = 23, held = "CroissantButter", peers = { { name = "FlamedYou2", free = 0, fill = 150 } } })
  mainTick(M2) mainTick(M2, 6)
  expect(M2.CFG.Targets.croissant == true and M2.CFG.WaxOk.croissant == true, "a best one in its hand is waxed")
  TIME = TIME + 3601 CLOCK = CLOCK + 10
  mainTick(M, 1) mainTick(M, 6)
  expect(not M.T.dm.on and M.T.dw.n == 0 and dwNone(M) and M.CFG.Targets.croissant == true and M.CFG.WaxOk.croissant == true, "the main: best ones again")
  -- a new tier: the stack is not full of the best any more
  on(60)
  local N = dwAlt({ busy = 10, stack = stackOf(3, "CroissantButter") })
  dwTick(N) dwTick(N, 6)
  expect(not N.T.dm.on and N.CFG.Targets.croissant == true and dwNone(N), "a stack not full of the best: farming first")
  -- stopped by hand, and never without the file
  N.T.setDerbyMax(0)
  expect(FS["SAB/team_derbymax.txt"] == "", "stopped by hand")
  live = nil
  local W4 = dwAlt({ busy = 10 }) dwTick(W4) dwTick(W4, 6)
  expect(not W4.T.dm.on and dwNone(W4), "no file: nothing")
  FS["SAB/team_derbymax.txt"] = nil
end)


S.v112_audit = dw(function()
  local function on(min) FS["SAB/team_derbymax.txt"] = "until=" .. (TIME + min*60) .. " main=1" end
  local function mk(o) o.me = "o_oFlame3" o.peers = { { name = "FlamedYou2", free = 0, fill = 150 } } local W = dwAlt(o) on(60) W.T.dm.at = -1e9 return W end
  local function mt(W, s) CLOCK = CLOCK + (s or 0) TIME = TIME + (s or 0) W.T.mainTick() W.T.derbyWax(W.CFG, W.Players.LocalPlayer:GetAttribute("SquishyEquipped")) end
  local M = mk({ busy = 20 }) mt(M) mt(M, 4) mt(M, 4)
  expect(M.CFG.AutoIndex == true, "A main AutoIndex on, so IX.on() syncs the ticks (free " .. M.T.freeStations() .. ")")
  expect(M.CFG.Targets.boba == true, "B0 slower ones with 4+ free")
  local ws = dwStations(M)
  for i = 1, 3 do dwPut(ws, "SpicyButter", "new" .. i) end
  local _, real = M.T.freeStations()
  mt(M, 4) mt(M, 4)
  expect(not M.CFG.Targets.boba and not M.CFG.Targets.ube, "B slower ones unticked with " .. real .. " free")
  local H = mk({ busy = 22, held = "CroissantButter" }) mt(H) mt(H, 4)
  expect(H.CFG.Targets.croissant == true, "C0 in hand: ticked")
  H.Players.LocalPlayer:SetAttribute("SquishyEquipped", nil) H.T.derbyWaxGuard()
  expect(not H.CFG.Targets.croissant and not H.CFG.WaxOk.croissant, "C placed: no second best before the next tick")
  local M3 = mk({ busy = 22 }) mt(M3) mt(M3, 4) M3.T.mainTick()
  expect(not M3.CFG.Targets.croissant, "C2 mainTick itself does not tick the best")
  local O = mk({ busy = 22 }) mt(O) mt(O, 4)
  O.T.off.on = true pcall(O.T.offTick)
  expect(not O.T.dm.on and O.CFG.Targets.croissant == true, "E closing the laptop: over, best ticked")
  -- D: hysteresis
  local seen
  local A = dwAlt({ busy = 21 }) on(60) A.T.dm.at = -1e9
  dwTick(A) dwTick(A, 6)
  A.T.clan.derby = A.T.clan.derby or { endsAt = TIME + 36000 }
  A.T.derbyWaxNeed = function(_, _, _, _, o) seen = o return 0, "x" end
  TIME = TIME + 3601 CLOCK = CLOCK + 10
  A.T.derbyMax() A.T.derbyWaxPlan()
  expect(seen ~= true, "D the older rule starts fresh (" .. tostring(seen) .. ")")
end)

-- v113 (the user, Dec 26 15:18): a fixed share of the stations waxes for Derby points on all six, full stack or not
S.v113_share = dw(function()
  local cfg = "alt=12 main=6 altfull=18 mainfull=12 until="
  local function mk(o, c) local W = dwAlt(o) GENV.SAB_TEAM_ALTHOLD, GENV.SAB_TEAM_FLEX = nil, false FS["SAB/team_derbyshare.txt"] = (c or cfg) .. (TIME + 36000) W.T.ds.at = -1e9 return W end
  local function mt(W, s) CLOCK = CLOCK + (s or 0) TIME = TIME + (s or 0) W.T.mainTick() W.T.derbyWax(W.CFG, W.Players.LocalPlayer:GetAttribute("SquishyEquipped")) end
  local short = stackOf(10, "CroissantButter")
  local noRoom = { { name = "o_oFlame3", role = "main", free = 0, fill = 20 }, { name = "PINKYSAYSG", free = 0, fill = 20 } }
  -- an alt still short of the best, 2 stations free, none for points yet
  local A = mk({ busy = 22, stack = short, peers = noRoom }) dwTick(A) dwTick(A, 6)
  local T = A.T
  expect(T.dw.on and T.dw.share and T.dw.n == 12 and not T.full, "alt short of the best: 12 (" .. tostring(T.dw.n) .. " " .. T.dw.why .. ")")
  expect(dwTargets(A) and A.CFG.WaxOk.spicy and A.CFG.NoWax == true, "Legendaries wax")
  expect(not A.CFG.Targets.croissant and not A.CFG.WaxOk.croissant, "best one rolled past: no station of its share, nobody has room")
  expect(not T.dm.on, "not the all-in mode")
  -- its share is full: best ones only
  local B = mk({ busy = 0, stack = short, peers = noRoom })
  local ws = dwStations(B) for _, st in ipairs(ws:GetChildren()) do dwClear(st) end
  for i = 1, 12 do dwPut(ws, "SpicyButter", "L" .. i) end
  for i = 1, 5 do dwPut(ws, "CroissantButter", "C" .. i) end
  dwTick(B) dwTick(B, 6)
  expect(B.T.dw.live == 12 and (B.T.freeStations()) == 7, "12 on, 7 for the best (" .. tostring(B.T.dw.live) .. "/" .. tostring((B.T.freeStations())) .. ")")
  expect(B.CFG.Targets.croissant and B.CFG.WaxOk.croissant and dwNone(B), "best ones only")
  -- both open
  local st1 for _, st in ipairs(ws:GetChildren()) do if st:GetAttribute("PourId") == "L1" then st1 = st end end
  dwClear(st1) dwTick(B, 6)
  expect(B.CFG.Targets.croissant and B.CFG.WaxOk.croissant and dwTargets(B) and (B.T.freeStations()) == 7, "one of the share free: both kinds")
  -- in hand, nobody has room: 8 s, then a station
  local H = mk({ busy = 22, stack = short, peers = noRoom, held = "CroissantButter" }) dwTick(H) dwTick(H, 1)
  expect(H.CFG.Targets.croissant and not H.CFG.WaxOk.croissant, "in hand: kept, not waxed at once")
  dwTick(H, 6) dwTick(H, 6)
  expect(H.CFG.WaxOk.croissant == true, "then it takes a station")
  -- the main has room: carried there
  local P = mk({ busy = 22, stack = short, peers = { { name = "o_oFlame3", role = "main", free = 3, fill = 20 } } }) dwTick(P) dwTick(P, 6)
  expect(P.CFG.Targets.croissant and not P.CFG.WaxOk.croissant, "room at the main: picked up for it, not waxed here")
  -- a full alt: the other number
  local F = mk({ busy = 22, peers = noRoom }) dwTick(F) dwTick(F, 6)
  expect(F.T.full and F.T.dw.n == 18 and F.T.dw.share, "full: 18 (" .. tostring(F.T.dw.n) .. ")")
  -- a Limited
  local X = mk({ busy = 20, stack = short, pad = "PecanPieButter", peers = noRoom }) dwTick(X) dwTick(X, 6)
  expect(X.T.rollWanted() == "PecanPieButter" and not X.CFG.WaxOk.pecanpie, "a Limited: kept, never waxed on an alt")
  -- the main
  local alts = { { name = "FlamedYou2", free = 0, fill = 20 } }
  local M = mk({ me = "o_oFlame3", busy = 22, stack = short, peers = alts }) mt(M) mt(M, 6)
  expect(M.T.dw.share and M.T.dw.n == 6 and dwTargets(M) and M.CFG.WaxOk.spicy and M.CFG.AutoIndex == true, "main: 6 (" .. tostring(M.T.dw.n) .. ")")
  expect(not M.CFG.Targets.croissant and not M.CFG.WaxOk.croissant, "main: best rolled past while its share is short")
  M.T.mainTick() expect(not M.CFG.WaxOk.croissant and not M.CFG.Targets.croissant, "mainTick alone does not open it")
  local M2 = mk({ me = "o_oFlame3", busy = 10, stack = short, peers = alts }) mt(M2) mt(M2, 6)
  expect(M2.CFG.Targets.croissant and M2.CFG.WaxOk.croissant and dwTargets(M2), "main: 14 free, both kinds")
  local M3 = mk({ me = "o_oFlame3", busy = 22, stack = short, peers = { { name = "FlamedYou2", free = 3, fill = 20 } } }) mt(M3) mt(M3, 6)
  expect(M3.CFG.Targets.croissant and not M3.CFG.WaxOk.croissant, "main: an alt has room, picked up for it")
  -- the main's rolling team
  local TM = M.SAB.TM or {} M.SAB.TM = TM TM._origWaxes, TM._origAllBusy = nil, nil
  TM.waxes = function() return { { id = "x", name = "CroissantButter" } } end TM.allBusy = function() return true end
  M.SAB.HX = M.SAB.HX or {} M.SAB.HX.list = M.SAB.HX.list or function() return {} end M.SAB.HX._dwT = nil
  M.T.derbyWaxHooks()
  expect(TM.allBusy() == false and #TM.waxes() == 1, "main: rolling team on, glaze pets as ever")
  -- switches and the end
  B = mk({ busy = 10, stack = short, peers = noRoom }) dwTick(B) dwTick(B, 6) expect(B.T.dw.n == 12, "on")
  GENV.SAB_TEAM_DERBYSHARE = false B.T.dw.at = -1e9 FS["SAB/team_derbyshare.txt"] = cfg .. (TIME + 36000)
  dwTick(B, 1) dwTick(B, 6) expect(not B.T.dw.on and B.T.dw.n == 0 and B.CFG.NoWax == false and dwNone(B), "switched off here")
  GENV.SAB_TEAM_DERBYSHARE = nil B.T.dw.at = -1e9 dwTick(B, 1) expect(B.T.dw.n == 12, "and on again")
  TIME = TIME + 36001 CLOCK = CLOCK + 31 dwTick(B, 1) dwTick(B, 6)
  expect(not B.T.dw.on and not B.T.dw.share and dwNone(B) and B.CFG.Targets.croissant and B.CFG.NoWax == false, "over at its time")
  M2 = mk({ me = "o_oFlame3", busy = 10, stack = short, peers = alts }) mt(M2) mt(M2, 6) TIME = TIME + 36001 mt(M2, 40)
  expect(not M2.T.dw.on and M2.T.dw.n == 0 and M2.CFG.WaxOk.croissant and dwNone(M2), "main: over too")
  -- all in on top of it, and back to the share
  local Z = mk({ busy = 20, peers = noRoom }) FS["SAB/team_derbymax.txt"] = "until=" .. (TIME + 600) Z.T.dm.at = -1e9
  dwTick(Z) dwTick(Z, 6) expect(Z.T.dm.on and Z.T.dw.n == 24 and not Z.T.dw.share, "all in goes first")
  TIME = TIME + 601 CLOCK = CLOCK + 10 dwTick(Z, 1) dwTick(Z, 6)
  expect(not Z.T.dm.on and Z.T.dw.share and Z.T.dw.n == 18, "then the share (" .. tostring(Z.T.dw.n) .. ")")
  Z.T.setDerbyShare({ alt = 6, till = TIME + 100 }) expect(FS["SAB/team_derbyshare.txt"]:find("alt=6 until=" .. (TIME + 100), 1, true) ~= nil, "written")
  Z.T.setDerbyShare(nil) expect(FS["SAB/team_derbyshare.txt"] == "", "cleared")
  FS["SAB/team_derbymax.txt"], FS["SAB/team_derbyshare.txt"] = nil, nil
end)

-- the review of v113: nothing sold, no hands locked
S.v113_review = dw(function()
  local function mk(o) local W = dwAlt(o) GENV.SAB_TEAM_ALTHOLD, GENV.SAB_TEAM_FLEX = nil, false FS["SAB/team_derbyshare.txt"] = "alt=12 main=6 altfull=18 mainfull=12 until=" .. (TIME + 36000) W.T.ds.at = -1e9 return W end
  local function mt(W, s) CLOCK = CLOCK + (s or 0) TIME = TIME + (s or 0) W.T.mainTick() W.T.derbyWax(W.CFG, W.me:GetAttribute("SquishyEquipped")) end
  local function st(W, k) local C = W.CFG
    local tgt = C.Targets[k] or (C.AutoIndex and W.SAB.IX.need and W.SAB.IX.need[k])
    return not tgt and "SELL" or (not C.NoWax or (type(C.WaxOk) == "table" and C.WaxOk[k])) and "place" or "HOLD" end
  local short = stackOf(10, "CroissantButter")
  local noRoom = { { name = "o_oFlame3", role = "main", free = 0, fill = 20 }, { name = "PINKYSAYSG", free = 0, fill = 20 } }
  local one = { { name = "FlamedYou2", free = 0, fill = 20 } }
  for _, busy in ipairs({ 24, 22 }) do
    local A = mk({ busy = busy, stack = short, peers = noRoom }) dwTick(A) dwTick(A, 6)
    A.me:SetAttribute("SquishyEquipped", "CroissantButter") A.T.derbyWaxGuard()
    expect(st(A, "croissant") ~= "SELL", "a best one put in an alt's hand is never sold, busy " .. busy)
    local M = mk({ me = "o_oFlame3", busy = busy, stack = short, peers = one }) mt(M) mt(M, 4)
    M.me:SetAttribute("SquishyEquipped", "CroissantButter") M.T.derbyWaxGuard()
    expect(st(M, "croissant") ~= "SELL", "nor the main's, busy " .. busy)
  end
  local B = mk({ busy = 22, stack = short, held = "CroissantButter", peers = { { name = "o_oFlame3", role = "main", free = 0, fill = 20 }, { name = "PINKYSAYSG", free = 3, fill = 20 } } })
  dwTick(B) dwTick(B, 6) dwTick(B, 6) dwTick(B, 6)
  expect(st(B, "croissant") == "place", "only another alt has room: waxed here, hands free again")
  local I = mk({ busy = 20, stack = short, held = "PizzaButter", peers = noRoom }) I.SAB.IX.need = { pizza = true }
  dwTick(I) dwTick(I, 6) dwTick(I, 6)
  expect(st(I, "pizza") == "place", "an index butter still waxes")
  local K = mk({ busy = 20, stack = short, peers = noRoom }) K.T.askBestOpen = function() return true end
  dwTick(K) dwTick(K, 6) expect(K.CFG.Targets.spicy, "an ask for the best one does not stop the Legendaries")
  local O = mk({ me = "o_oFlame3", busy = 10, stack = short, held = "CroissantButter", peers = one }) mt(O) mt(O, 4)
  O.T.off.on = true pcall(O.T.offTick) expect(st(O, "croissant") == "place", "closing the laptop: the main's last one is placed")
end)

-- (the review's 8-hour run: 24 best ones at the start; how many wax for points, how many stations stand empty, none sold)
S.v113_share_sim = dw(function()
  local short = stackOf(10, "CroissantButter")
  local function run(role, peers, pBest, seed, flex)
    math.randomseed(seed)
    local W = dwAlt({ me = role == "main" and "o_oFlame3" or nil, busy = 0, stack = short, peers = peers }) GENV.SAB_TEAM_ALTHOLD = nil if not flex then GENV.SAB_TEAM_FLEX = false end
    FS["SAB/team_derbyshare.txt"] = "alt=12 main=6 until=" .. (TIME + 1e6) W.T.ds.at = -1e9
    local ws, C, T, fin, id = dwStations(W), W.CFG, W.T, {}, 0
    for i = 1, 24 do dwPut(ws, "CroissantButter", "c" .. i) fin[i] = CLOCK + i * 1125 end
    local sold, hold, legT, bestT, empT, n, maxl, waxed, given = 0, 0, 0, 0, 0, 0, 0, 0, 0
    for step = 1, 14400 do
      CLOCK, TIME = CLOCK + 2, TIME + 2
      for i, s in ipairs(ws:GetChildren()) do if fin[i] and CLOCK >= fin[i] then dwClear(s) fin[i] = nil end end
      if step % 3 == 0 then
        for _, q in ipairs(peers) do local f = "SAB/team/" .. q.name .. ".txt" FS[f] = FS[f]:gsub("^t=%d+", "t=" .. TIME) end T.peerCache = nil
        if role == "main" then T.mainTick() T.derbyWax(C, W.me:GetAttribute("SquishyEquipped")) T.heldUnstick()
        else T.altTick() T.heldUnstick() T.bestPass() end
        W.SAB.S.running = true
      end
      local h = W.me:GetAttribute("SquishyEquipped")
      local free for i, s in ipairs(ws:GetChildren()) do if not s:GetAttribute("HasSquishy") then free = i end end
      if h then
        local k = h == "CroissantButter" and "croissant" or "spicy"
        if not C.Targets[k] then sold = sold + (k == "croissant" and 1 or 0) W.me:SetAttribute("SquishyEquipped", nil) T.derbyWaxGuard()
        elseif (not C.NoWax or C.WaxOk and C.WaxOk[k]) and free then id = id + 1 dwPut(ws, h, "n" .. id, { st = ws:GetChildren()[free] })
          fin[free] = CLOCK + (k == "croissant" and 27000 or 290) if k == "croissant" then waxed = waxed + 1 end W.me:SetAttribute("SquishyEquipped", nil) T.derbyWaxGuard()
        else hold = hold + 2 end
      elseif free then
        local x = math.random() local r = x < pBest and "CroissantButter" or x < pBest + 0.2 and "SpicyButter" or nil
        if r and C.Targets[r == "CroissantButter" and "croissant" or "spicy"] then W.me:SetAttribute("SquishyEquipped", r) T.derbyWaxGuard() end
      end
      if step > 7200 then local l = T.derbyWaxLive() maxl = math.max(maxl, l) n = n + 1 legT = legT + l
        for _, s in ipairs(ws:GetChildren()) do if not s:GetAttribute("HasSquishy") then empT = empT + 1 end end end
    end
    local want, what = role == "main" and 6 or 12, ("%s, best %.3f%s"):format(role, pBest, (peers[2] and peers[2].free or 0) > 0 and ", an alt with room" or "")
    expect(sold == 0, what .. ": no best one sold (" .. sold .. ")")
    if flex then return waxed, legT / n, empT / n end
    expect(maxl <= want and legT / n >= want - 1.5, ("%s: %.1f of %d for points, never more (%d)"):format(what, legT / n, want, maxl))
    expect(waxed > 0 and empT / n < (pBest < 0.01 and 20 or 2), ("%s: %d best ones waxed, %.1f stations empty"):format(what, waxed, empT / n))
    return waxed, legT / n, empT / n
  end
  local nr = { { name = "o_oFlame3", role = "main", free = 0, fill = 20 }, { name = "PINKYSAYSG", free = 0, fill = 20 } }
  local ar = { { name = "o_oFlame3", role = "main", free = 0, fill = 20 }, { name = "PINKYSAYSG", free = 3, fill = 20 } }
  for _, p in ipairs({ 0.002, 0.02 }) do run("alt", nr, p, 1) run("alt", ar, p, 1) run("main", { { name = "FlamedYou2", free = 0, fill = 20 } }, p, 1) end
  -- v117: the same with idle stations lent out: more for points, none of the best ones lost, few stations empty
  for _, x in ipairs({ { "alt", nr }, { "main", { { name = "FlamedYou2", free = 0, fill = 20 } } } }) do
    local w0, l0, w1, l1, e1 = 0, 0, 0, 0, 0
    for seed = 1, 4 do local a, b = run(x[1], x[2], 0.0004, seed) w0, l0 = w0 + a, l0 + b local c, d, e = run(x[1], x[2], 0.0004, seed, true) w1, l1, e1 = w1 + c, l1 + d, e1 + e end
    expect(l1 > l0 + 4 and w1 >= w0 * 0.85 and e1 / 4 < 5, ("%s lending: %.1f -> %.1f for points, %d -> %d best ones waxed, %.1f empty"):format(x[1], l0 / 4, l1 / 4, w0, w1, e1 / 4))
    print(("SIM %s lending: %.1f -> %.1f for points, %d -> %d best ones waxed, %.1f empty"):format(x[1], l0 / 4, l1 / 4, w0, w1, e1 / 4))
  end
end)

-- v114 (the user, Dec 26 16:13)
S.v114_pass_bonus = function()
  local function bw(waiting, answer, me)
    local W = world({ me = me, peers = me and { { name = "FlamedYou2" } } or { MAINP() } })
    W.n, W.args, W.left, W.done = 0, "", waiting, 0
    local free = {} for i = 1, 20 do free[tostring(i)] = true end
    new("RemoteFunction", "ChristmasPassAction", W.rem)._invoke = function(a, x)
      if a == "state" then return { rank = 20, claimed = { free = free }, extra = { waiting = W.left, claimed = W.done, progress = 5, prize = { kind = "goldenpull", count = 1 } } } end
      if a == "claimBonusPrize" then W.n = W.n + 1 W.args = W.args .. tostring(x) .. ";" if answer == false then return { ok = false, reason = "no" } end
        if answer ~= "stuck" then W.left, W.done = W.left - 1, W.done + 1 end return { ok = true } end
      if a == "claimAll" then return { ok = false, reason = "x" } end
    end
    W.me:SetAttribute("ChristmasPassReady", waiting)
    return W
  end
  local A = bw(2) A.T.claimXmas() expect(A.n == 2 and A.args == "0;1;", "both claimed, in order (" .. A.args .. ")")
  CLOCK = CLOCK + 5 A.T.claimXmas() expect(A.n == 2, "none left: nothing more")
  local B = bw(2, false) B.T.claimXmas() B.T.xmasAt = 0 B.T.claimXmas() expect(B.n == 1, "refused: 10 min pause")
  local C = bw(2, "stuck") C.T.claimXmas() C.T.xmasAt = 0 C.T.claimXmas() expect(C.n == 1, "the count did not move: not asked again at once")
  local M = bw(1, nil, "o_oFlame3") M.T.claimXmas() expect(M.n == 1, "the main too when claimAll leaves one")
  local D = bw(2) GENV.SAB_TEAM_XMASBONUS = false D.T.claimXmas() expect(D.n == 0, "switched off") GENV.SAB_TEAM_XMASBONUS = nil
  local E = bw(2) TIME = E.T.xmasClaimEnd + 5 E.T.claimXmas() expect(E.n == 0, "after the window")
end
S.v114_share_numbers = dw(function()
  local function mk(o, c) local W = dwAlt(o) GENV.SAB_TEAM_ALTHOLD = nil FS["SAB/team_derbyshare.txt"] = c .. " until=" .. (TIME + 36000) W.T.ds.at = -1e9 return W end
  local cfg = "alt=12 main=6 altfull=24 mainfull=12 FlamedYou2full=20"
  local short, noRoom = stackOf(10, "CroissantButter"), { { name = "o_oFlame3", role = "main", free = 0, fill = 20 } }
  local A = mk({ me = "PINKYSAYSG", busy = 22, stack = short, peers = noRoom }, cfg) dwTick(A) dwTick(A, 6) expect(A.T.dw.n == 12, "filling: 12 (" .. A.T.dw.n .. ")")
  local B = mk({ me = "PINKYSAYSG", busy = 20, peers = noRoom }, cfg) dwTick(B) dwTick(B, 6)
  expect(B.T.dw.n == 24 and dwTargets(B) and not B.CFG.Targets.croissant and not B.CFG.WaxOk.croissant, "full: every station for points (" .. B.T.dw.n .. ")")
  local B2 = mk({ me = "PINKYSAYSG", busy = 24, peers = { { name = "o_oFlame3", role = "main", free = 1, fill = 150 } } }, cfg) dwTick(B2) dwTick(B2, 6)
  expect(not B2.CFG.Targets.croissant and not B2.CFG.WaxOk.croissant, "full: none bought for the main either (it finds enough)")
  local B3 = mk({ me = "PINKYSAYSG", busy = 24, peers = { { name = "o_oFlame3", role = "main", free = 3, fill = 150 } } }, cfg) dwTick(B3) dwTick(B3, 6)
  expect(B3.CFG.Targets.croissant and not B3.CFG.WaxOk.croissant, "v123: with 2+ of its stations empty one is bought and carried to the main")
  expect(B2.T.askPick() == nil and A.T.askPick ~= nil, "nor asked for")
  B2.me:SetAttribute("SquishyEquipped", "CroissantButter") dwTick(B2, 6)
  expect(B2.CFG.Targets.croissant and not B2.CFG.WaxOk.croissant, "one in hand still goes to the main, never sold")
  local G = mk({ me = "PINKYSAYSG", busy = 24, stack = stackOf(140, "CroissantButter"), peers = noRoom }, cfg)
  local gs = dwStations(G) for _, x in ipairs(gs:GetChildren()) do dwClear(x) end for i = 1, 10 do dwPut(gs, "CroissantButter", "g" .. i) end
  dwTick(G) dwTick(G, 6) dwTick(G, 31)
  expect(G.T.full and G.T.dw.n == 24, "the last ones are waxing: already all in (" .. tostring(G.T.full) .. " " .. G.T.dw.n .. ")")
  local F = mk({ me = "FlamedYou2", busy = 20, peers = noRoom }, cfg) dwTick(F) dwTick(F, 6) expect(F.T.dw.n == 20, "FlamedYou2 full: 20, 4 for glazes (" .. F.T.dw.n .. ")")
  local F2 = mk({ me = "FlamedYou2", busy = 20, stack = short, peers = noRoom }, cfg) dwTick(F2) dwTick(F2, 6) expect(F2.T.dw.n == 12, "FlamedYou2 filling: 12")
  local M = mk({ me = "o_oFlame3", busy = 2, peers = { { name = "FlamedYou2", free = 0, fill = 150 } } }, "alt=12 main=24 altfull=24 mainfull=24")
  M.T.mainTick() M.T.derbyWax(M.CFG, nil) CLOCK = CLOCK + 6 M.T.mainTick() M.T.derbyWax(M.CFG, nil)
  expect(M.T.dw.n == 24 - M.T.DS_MAINGLAZE and M.CFG.Targets.croissant and M.CFG.WaxOk.croissant, "the main never stops glaze farming, whatever the file says (" .. M.T.dw.n .. ")")
  M.T.setDerbyShare({ alt = 12, main = 6, till = TIME + 5, names = { FlamedYou2full = 20 } })
  expect(FS["SAB/team_derbyshare.txt"]:find("FlamedYou2full=20", 1, true) ~= nil, "names written")
  FS["SAB/team_derbyshare.txt"] = nil
end)

S.v114_headstart_not_shared = function()
  local W = world({ me = "o_oFlame3" })
  local g = "socialHeadStart|0.35|Axilomary|Triceratops\nsocialWax|0.35|Axilomary|Elephant"
  W.me:SetAttribute("GuildPetGifts", g)
  expect(W.T.shareTick() and W.T.shr.now.socialWax == 0.35 and W.T.shr.now.socialHeadStart == nil, "a Triceratops seen for seconds is not counted, the Elephant is")
  W.me:SetAttribute("GuildPetGifts", "socialWax|0.35|Axilomary|Elephant") CLOCK = CLOCK + 10
  expect(not W.T.shareTick(), "it comes and goes: the teams are not looked at again for it")
  GENV.SAB_TEAM_HSGIFT = true W.me:SetAttribute("GuildPetGifts", g) CLOCK = CLOCK + 10
  expect(W.T.shareTick() and W.T.shr.now.socialHeadStart == 0.35, "off switch: as before")
  GENV.SAB_TEAM_HSGIFT = nil
end
local function snailFU() -- the game's numbers (Huge), the shared ones as FU.stats gives them
  local V = { StarWhale = { "rollSpeed", 0.6125 }, Capybara = { "income", 0.35 }, Kitsune = { "luck", 4 }, Eagle = { "newFind", 1.75 },
    Elephant = { "socialWax", 0.35 }, Swan = { "socialIncome", 0.35 }, Goldfish = { "socialLuck", 4 }, Snail = { "longWax", 0.35 }, PolarBear = { "waxSpeed", 0.2625 } }
  local FU = { shared = {} }
  FU.caps = function() return { rollSpeed = 0.4, income = 0.5, luck = 3, newFind = 2, longWax = 0.3, waxSpeed = 0.25 } end
  FU.hcaps = function() return { rollSpeed = 0.5, income = 0.6, luck = 4, newFind = 2.5, longWax = 0.4, waxSpeed = 0.3 } end
  FU.cosmic = function() return { StarWhale = 0.1 } end
  FU.stats = function(list)
    local st, soc, hk, cos = {}, {}, {}, {}
    for k, v in pairs(FU.shared) do soc[k] = v end
    for _, p in ipairs(list) do
      local k, v = V[p.name][1], V[p.name][2]
      hk[k] = true
      if k:sub(1, 6) == "social" then soc[k] = math.max(soc[k] or 0, v) else st[k] = (st[k] or 0) + v end
      if p.name == "StarWhale" then cos[k] = { StarWhale = v } end
    end
    return st, soc, hk, cos
  end
  FU.names = {} for n in pairs(V) do if n ~= "PolarBear" then FU.names[#FU.names + 1] = n end end table.sort(FU.names)
  return FU
end
local function best3(W, FU) -- the best three, two of a kind at most
  local N, b, bs = FU.names, nil, nil
  for i = 1, #N do for j = i, #N do for k = j, #N do
    if not (i == j and j == k) then
      local v = W.T.derbyScore(FU, { { name = N[i], variant = "Huge" }, { name = N[j], variant = "Huge" }, { name = N[k], variant = "Huge" } })
      if not bs or v > bs then bs, b = v, N[i] .. "+" .. N[j] .. "+" .. N[k] end
    end
  end end end
  return b
end
S.v114_snail_teams = dw(function()
  local all = { socialIncome = 0.35, socialWax = 0.35, socialLuck = 4 }
  local function team(me, own, share, best, off)
    local W = dwAlt({ me = me, busy = 0 })
    if off then GENV.SAB_TEAM_SNAIL = false end
    for i = 1, best do dwPut(dwStations(W), "CroissantButter", "b" .. i) end
    for i = 1, 5 do dwPut(dwStations(W), "SpicyButter", "l" .. i) end
    W.T.dw.share, W.T.dw.on, W.T.lm.at = share, share, -1e9
    local FU = snailFU()
    for k, v in pairs(all) do if k ~= own then FU.shared[k] = v end end
    return best3(W, FU), W, FU
  end
  local t, W, FU = team("FlamedYou2", nil, true, 12)
  expect(t == "Capybara+Snail+StarWhale", "share on, 12 best waxing: the Snail for the Eagle (" .. t .. ")")
  expect(W.T.longWaxes() == 12, "Legendaries do not count as long ones")
  t = team("Lightning_God121", "socialWax", true, 12) expect(t == "Elephant+Snail+StarWhale", "the Elephant's giver keeps it (" .. t .. ")")
  t = team("PINKYSAYSG", "socialLuck", true, 12) expect(t == "Goldfish+Snail+StarWhale", "the Goldfish's giver keeps it (" .. t .. ")")
  t = team("Trashgame6o9o", "socialIncome", true, 12) expect(t == "Snail+StarWhale+Swan", "the Swan's giver keeps it (" .. t .. ")")
  t = team("FlamedYou2", nil, true, 2) expect(t == "Capybara+Eagle+StarWhale", "all on Legendaries: no Snail (" .. t .. ")")
  t = team("FlamedYou2", nil, false, 12) expect(t == "Capybara+Eagle+StarWhale", "no share: as before (" .. t .. ")")
  t = team("FlamedYou2", nil, true, 12, true) GENV.SAB_TEAM_SNAIL = nil
  expect(t == "Capybara+Eagle+StarWhale", "off switch (" .. t .. ")")
end)
S.v114_snail_main = dw(function()
  local W = dwAlt({ me = "o_oFlame3", busy = 0 })
  for i = 1, 6 do dwPut(dwStations(W), "CroissantButter", "b" .. i) end
  local FU = W.SAB.FU
  local F2 = snailFU()
  FU.caps, FU.hcaps, FU.cosmic, FU.stats = F2.caps, F2.hcaps, F2.cosmic, F2.stats
  FU.score = function() return 1 end
  W.SAB.CF.due = function() end
  W.T.derbyHooks()
  local sn = { { name = "Snail", variant = "Huge" } }
  W.T.dw.share, W.T.dw.on = true, true
  expect(math.abs(FU.score("farm", sn) - FU.score("farm", {}) - 0.6 * math.log(1.35)) < 1e-9, "the main's farm team: the Snail counts")
  expect(FU.score("glaze", sn) == 1 and FU.score("wax", sn) == 1, "not its glaze and wax teams")
  FU.dreaming = true expect(FU.score("farm", sn) == 1, "not the plan of pets to own") FU.dreaming = nil
  W.T.dw.share = nil expect(FU.score("farm", sn) == 1, "no share: as before")
end)

S.v114_review = dw(function()
  local function mk(o) local W = dwAlt(o) GENV.SAB_TEAM_ALTHOLD, GENV.SAB_TEAM_FLEX = nil, false FS["SAB/team_derbyshare.txt"] = "alt=12 main=6 altfull=24 mainfull=12 FlamedYou2full=20 until=" .. (TIME + 360000) W.T.ds.at = -1e9 return W end
  local room = { { name = "o_oFlame3", role = "main", free = 2, fill = 150 } }
  local R = mk({ me = "PINKYSAYSG", busy = 24, peers = room }) R.tasks = { { kind = "rare", goal = 5, progress = 0, desc = "Stack 5 Bakery butters or rarer" } } R.T.clan.at = -1e9
  dwTick(R) dwTick(R, 31) R.T.questSlots()
  expect(R.T.shareAll() and R.T.qs.want == 0, "all in: no best ones taken out of the stack for a rare quest (" .. tostring(R.T.qs.want) .. ")")
  local P = mk({ me = "PINKYSAYSG", busy = 24, pad = "CroissantButter", peers = room }) dwTick(P) dwTick(P, 31)
  P.T.bestPass() expect((P.me:GetAttribute("SquishyEquipped") or "") == "", "all in: none bought off the pad to pass on")
  -- all in without the main named: the main goes on glazing; the minutes between two Derbies change nothing
  local V = mk({ me = "o_oFlame3", busy = 0, peers = { { name = "FlamedYou2", free = 0, fill = 150 } } }) FS["SAB/team_derbymax.txt"] = "until=" .. (TIME + 600) V.T.dm.at = -1e9
  local function mt(W, s) CLOCK = CLOCK + (s or 0) TIME = TIME + (s or 0) W.T.mainTick() W.T.derbyWax(W.CFG, W.me:GetAttribute("SquishyEquipped")) end
  mt(V) mt(V, 6) expect(not V.T.dm.on and V.T.dw.n == 12 and V.CFG.WaxOk.croissant, "the main keeps glazing (" .. V.T.dw.n .. ")")
  FS["SAB/team_derbymax.txt"] = nil
  local O = mk({ me = "PINKYSAYSG", busy = 24, peers = room }) dwTick(O) dwTick(O, 31) O.T.clan.derby = { over = true, endsAt = TIME - 60 } O.T.dw.at = -1e9
  expect(O.T.derbyShareN() == 24, "between two Derbies: unchanged") O.T.clan.derby = { over = true, endsAt = TIME + 1e6 } expect(O.T.derbyShareN() == 0, "the last one over: off")
  local N = mk({ me = "FlamedYou2", busy = 0 }) N.T.dw.share, N.T.dw.on = true, true
  local ws = dwStations(N) for _, x in ipairs(ws:GetChildren()) do dwClear(x) end
  local st = {} for i = 1, 3 do st[i] = dwPut(ws, "CroissantButter", "b" .. i) end
  expect(N.T.snailOn(), "3 long waxes: Snail") dwClear(st[1]) CLOCK = CLOCK + 21 expect(N.T.snailOn(), "2: still on") dwClear(st[2]) CLOCK = CLOCK + 21 expect(not N.T.snailOn(), "1: off")
  FS["SAB/team_derbyshare.txt"] = nil
end)

-- v115 (the user, Dec 26 19:30): a Huge Polar Bear for every alt, fused on the main; no campfire while the share runs
S.v115_polar_factory = function()
  expect(world({ me = "PINKYSAYSG" }).T.goalText():find("PolarBear:0/0/1", 1, true), "every alt asks for one Huge")
  expect(world({ me = "o_oFlame3" }).T.goalText():find("PolarBear:0/0/1", 1, true), "the main too (v116)")
  local G = "NebulaSeahorse:0/0/0;PolarBear:0/0/1"
  local cp = {} for i = 1, 4 do cp[i] = { "c" .. i, "PolarBear" } end
  local W = world({ me = "o_oFlame3", myPets = mainPets({}), peers = { goalAlt(bigAlt("FlamedYou2", 10, cp), G), goalAlt(bigAlt("PINKYSAYSG", 10), G) } })
  W.T.econ = W.T.econCompute()
  expect(W.T.econ.wanted.PolarBear, "copies wanted")
  expect(#(W.T.econ.move.FlamedYou2 or {}) == 4 and not next(W.T.econ.sell), "an alt's copies go to the main, none sold")
  local l = { P("m0", "PolarBear", "Huge") } for i = 1, 9 do l[i + 1] = P("m" .. i, "PolarBear") end
  local F = world({ me = "o_oFlame3", myPets = mainPets(l), peers = { goalAlt(bigAlt("FlamedYou2", 10), G) } })
  F.T.econ = F.T.econCompute()
  expect(not F.T.econ.wanted.PolarBear and F.T.mainFuse(), "9 on the main: enough, fused")
  local H = world({ me = "o_oFlame3", myPets = mainPets({ P("h0", "PolarBear", "Huge"), P("h1", "PolarBear", "Huge") }), peers = { goalAlt(bigAlt("FlamedYou2", 10), G), goalAlt(bigAlt("PINKYSAYSG", 10, { { "p1", "PolarBear", "Huge" } }), G) } })
  H.T.econ = H.T.econCompute()
  local d = H.T.designate(H.T.inventory(H.myPets), {}) local to for _, x in ipairs(d) do if x.name == "PolarBear" then to = x.alt end end
  expect(to == "FlamedYou2", "the Huge goes to the alt without one (" .. tostring(to) .. ")")
  expect(not next(H.T.econ.sell), "and none is sold")
end
S.v115_polar_worn = dw(function()
  local function team(me, n, best, own)
    local W = dwAlt({ me = me, busy = 0 })
    for i = 1, best do dwPut(dwStations(W), "CroissantButter", "b" .. i) end
    W.T.dw.share, W.T.dw.on, W.T.dw.n, W.T.lm.at = true, true, n, -1e9
    local FU = snailFU() table.insert(FU.names, "PolarBear") table.sort(FU.names)
    for k, v in pairs({ socialIncome = 0.35, socialWax = 0.35, socialLuck = 4 }) do if k ~= own then FU.shared[k] = v end end
    return best3(W, FU)
  end
  local t = team("FlamedYou2", 12, 12) expect(t:find("PolarBear") and t:find("StarWhale"), "filling: Polar Bear and Star Whale (" .. t .. ")")
  t = team("FlamedYou2", 24, 0) expect(t:find("PolarBear") and t:find("StarWhale"), "all in: the same (" .. t .. ")")
  t = team("PINKYSAYSG", 24, 0, "socialLuck") expect(t == "Goldfish+PolarBear+StarWhale", "a giver keeps its shared pet (" .. t .. ")")
end)
S.v115_no_campfire = dw(function()
  local W = dwAlt({ me = "PINKYSAYSG", busy = 24 })
  expect(W.T.campSkip() == false, "no share: the campfire as ever")
  FS["SAB/team_derbyshare.txt"] = "alt=12 main=10 altfull=24 mainfull=12 until=" .. (TIME + 36000) W.T.ds.at = -1e9
  expect(W.T.campSkip() == true, "share on: nobody goes")
  W.SAB.CF.due = function() return true end W.SAB.CF._origDue = nil
  GENV.SAB_TEAM_CAMPSKIP = false expect(W.T.campSkip() == false, "off switch") GENV.SAB_TEAM_CAMPSKIP = nil
  TIME = TIME + 36001 W.T.ds.at = -1e9 expect(W.T.campSkip() == false, "the share over: back to the campfire")
  -- the potions kept for the fire are used without it
  local M = dwAlt({ me = "o_oFlame3", busy = 24 }) M.me:SetAttribute("SavedBoosts", "potion:30:2=2") M.T.tierSoon = function() return false end
  M.T.fill.best, M.T.fill.cap = 147, 150
  expect(M.T.boostPick(TIME) == nil, "no share, no fire: the potion is kept")
  FS["SAB/team_derbyshare.txt"] = "alt=12 main=10 until=" .. (TIME + 36000) M.T.ds.at = -1e9
  local b = M.T.boostPick(TIME) expect(b and b.kind == "potion", "share on and the stack 80% best: used")
  M.T.fill.best = 50 expect(M.T.boostPick(TIME) == nil, "a poor stack: kept")
  FS["SAB/team_derbyshare.txt"] = nil
end)

S.v116_second_givers = dw(function()
  local function mk(me, full) local W = dwAlt({ me = me, busy = 24 }) W.T.full, W.T.dw.share, W.T.dw.on, W.T.dw.n = full, true, true, 24 return W end
  expect(mk("FlamedYou2", true).T.socialWant() == "Elephant" and mk("trashgame6o9", true).T.socialWant() == "Swan", "full: second givers")
  expect(mk("FlamedYou2", false).T.socialWant() == nil, "still filling: its own Snail")
  expect(mk("Lightning_God121", true).T.socialWant() == "Elephant" and mk("PINKYSAYSG", false).T.socialWant() == "Goldfish", "the first givers as ever")
  local W = mk("FlamedYou2", true) W.T.dw.share = false expect(W.T.socialWant() == nil, "no share: as before")
  W = mk("FlamedYou2", true) GENV.SAB_TEAM_SOCIAL2 = false expect(W.T.socialWant() == nil, "off switch") GENV.SAB_TEAM_SOCIAL2 = nil
  for i = 1, 4 do dwPut(dwStations(W), "CroissantButter", "b" .. i) end W.T.lm.at = -1e9
  local FU = snailFU() table.insert(FU.names, "PolarBear") table.sort(FU.names) FU.shared = { socialIncome = 0.35, socialWax = 0.35, socialLuck = 4 }
  local t = best3(W, FU) expect(t == "Elephant+PolarBear+StarWhale", "FlamedYou2 full wears Whale, Bear and Elephant (" .. t .. ")")
end)
S.pet_giver_keeps = dw(function()
  for _, sn in ipairs({ false, true }) do for _, me in ipairs({ "Lightning_God121", "FlamedYou2" }) do
    local W = dwAlt({ me = me, busy = 24 }) W.T.full, W.T.dw.share, W.T.dw.on, W.T.dw.n = true, true, true, 24
    if sn then for i = 1, 4 do dwPut(dwStations(W), "CroissantButter", "b" .. i) end end W.T.lm.at = -1e9
    local FU = snailFU() table.insert(FU.names, "PolarBear") table.sort(FU.names) FU.shared = { socialIncome = 0.35, socialWax = 0.35, socialLuck = 4 }
    local t = best3(W, FU) expect(t == "Elephant+PolarBear+StarWhale", me .. " keeps the Elephant while another gives one, snail " .. tostring(sn) .. " (" .. t .. ")")
  end end
end)
S.pet_hidden_gift = function()
  local W = world({ me = "o_oFlame3" }) W.SAB.FU.value = function() return "socialWax", 0.35 end
  local g = new("Player", "FlamedYou2", W.Players)
  g:SetAttribute("PetsData", '{"pets":[{"id":"a","name":"Elephant","variant":"Huge"},{"id":"b","name":"Goat","variant":"Huge"}],"equipped":["b"]}')
  W.me:SetAttribute("GuildPetGifts", "") CLOCK = CLOCK + 60 W.T.shareTick()
  expect(W.T.shr.now.socialWax == nil, "the giver does not wear it: not counted")
  g:SetAttribute("PetsData", '{"pets":[{"id":"a","name":"Elephant","variant":"Huge"}],"equipped":["a"]}') CLOCK = CLOCK + 60
  expect(W.T.shareTick() and W.T.shr.now.socialWax == 0.35, "worn by a giver, hidden by one's own: counted")
end
S.pet_reload_tier = dw(function()
  local W = dwAlt({ me = "o_oFlame3", busy = 24 }) local T, TM = W.T, W.SAB.TM or {} W.SAB.TM = TM
  TM._origWaxes, TM._origAllBusy = nil, nil
  TM.waxes = function() return { { id = "m", name = "BobaButter" }, { id = "c", name = "CroissantButter" } } end
  TM.allBusy = function() return true end
  W.SAB.HX = W.SAB.HX or {} W.SAB.HX.list = W.SAB.HX.list or function() return {} end W.SAB.HX._dwT = nil
  T.derbyWaxHooks() T.dw.share, T.dw.on, T.dw.tier, T.dw.seen, T.dw.ids = true, true, 1, 2, { m = false, c = false }
  local L = TM.waxes()
  expect(#L == 1 and L[1].id == "c", "after a reload (tier 1 again) a running Mythic calls for no glaze pets, a best one does (" .. #L .. ")")
end)
S.v116_main_team = dw(function()
  local W = dwAlt({ me = "o_oFlame3", busy = 0 })
  for i = 1, 12 do dwPut(dwStations(W), "CroissantButter", "b" .. i) end
  local FU, F2 = W.SAB.FU, snailFU()
  FU.caps, FU.hcaps, FU.cosmic, FU.stats = F2.caps, F2.hcaps, F2.cosmic, F2.stats
  F2.shared = { socialIncome = 0.35, socialWax = 0.35, socialLuck = 4 }
  -- (CHURN's farm score)
  FU.score = function(role, list) local cap, soc = W.T.capOf(FU, list) return math.log(1 + cap("income")) + 0.7 * math.log((1 + cap("luck") + (soc.socialLuck or 0)) * (1 + cap("newFind")) * (1 + cap("rollSpeed"))) + 0.1 * math.log(1 + cap("waxSpeed") + cap("longWax")) end
  W.SAB.CF.due = function() end FU._origScore = nil
  W.T.derbyHooks()
  W.T.dw.share, W.T.dw.on, W.T.dw.n, W.T.lm.at = true, true, 12, -1e9
  local function sc(...) local l = {} for _, n in ipairs({ "StarWhale", "Eagle", "Capybara", "Snail", ... }) do l[#l + 1] = { name = n, variant = "Huge" } end return FU.score("farm", l) end
  local best = sc("Capybara", "PolarBear")
  expect(best > sc("Capybara", "Kitsune") and best > sc("Kitsune", "PolarBear"), "the Bear for the Kitsune, both income pets stay")
  W.T.dw.share = false expect(sc("Capybara", "Kitsune") > sc("Capybara", "PolarBear"), "no share: the Kitsune as ever")
end)

S.v117_flex = dw(function()
  local short = stackOf(10, "CroissantButter")
  local function mk(o, nBest, nLeg) o.stack = o.stack or short o.busy = 0
    local W = dwAlt(o) GENV.SAB_TEAM_ALTHOLD = nil FS["SAB/team_derbyshare.txt"] = "alt=12 main=10 altfull=24 mainfull=12 FlamedYou2full=20 until=" .. (TIME + 360000) W.T.ds.at = -1e9
    local ws = dwStations(W) for _, x in ipairs(ws:GetChildren()) do dwClear(x) end
    for i = 1, nBest do dwPut(ws, "CroissantButter", "b" .. i) end for i = 1, nLeg do dwPut(ws, "SpicyButter", "l" .. i) end return W, ws end
  local noRoom = { { name = "o_oFlame3", role = "main", free = 0, fill = 20 } }
  local A = mk({ me = "PINKYSAYSG", peers = noRoom }, 7, 12) dwTick(A) dwTick(A, 6)
  expect(A.T.dw.n == 16 and A.T.fx.idle == 5, "5 idle ones: 4 borrowed (" .. A.T.dw.n .. ", idle " .. A.T.fx.idle .. ")")
  expect(dwTargets(A) and A.CFG.Targets.croissant and A.CFG.WaxOk.croissant and (A.T.freeStations()) == 1, "1 stays free for the best ones (" .. (A.T.freeStations()) .. ")")
  dwTick(A, 6) expect(A.T.dw.n == 16 and A.T.dw.base == 12, "the same the next tick, nothing adds up")
  local B, ws = mk({ me = "PINKYSAYSG", peers = noRoom }, 9, 15) dwTick(B) dwTick(B, 6)
  expect(B.T.dw.n == 14 and dwNone(B), "best ones came: no new Legendary on borrowed stations (" .. B.T.dw.n .. ")")
  local n = 0 for _, x in ipairs(ws:GetChildren()) do if n < 3 and tostring(x:GetAttribute("PourId")):sub(1, 1) == "l" then dwClear(x) n = n + 1 end end
  dwTick(B, 6) expect(B.CFG.WaxOk.croissant and (B.T.freeStations()) >= 1, "the ones that finish go back to the best (" .. (B.T.freeStations()) .. ")")
  local C = mk({ me = "PINKYSAYSG", peers = noRoom }, 12, 12) dwTick(C) dwTick(C, 6) expect(C.T.dw.n == 12, "no idle ones: the plain split")
  GENV.SAB_TEAM_FLEX = false local D = mk({ me = "PINKYSAYSG", peers = noRoom }, 7, 12) GENV.SAB_TEAM_FLEX = false dwTick(D) dwTick(D, 6) expect(D.T.dw.n == 12, "off switch") GENV.SAB_TEAM_FLEX = nil
  -- the main: three stay free, never more than 18
  local M = mk({ me = "o_oFlame3", peers = { { name = "FlamedYou2", free = 0, fill = 20 } } }, 7, 10)
  for _ = 1, 2 do CLOCK = CLOCK + 6 M.T.mainTick() M.T.derbyWax(M.CFG, nil) end
  expect(M.T.dw.n == 16 and (M.T.freeStations()) == 1 and M.CFG.WaxOk.croissant, "main 16, 1 free (" .. M.T.dw.n .. "/" .. (M.T.freeStations()) .. ")")
  local M2 = mk({ me = "o_oFlame3", peers = { { name = "FlamedYou2", free = 0, fill = 20 } } }, 0, 10)
  for _ = 1, 2 do CLOCK = CLOCK + 6 M2.T.mainTick() M2.T.derbyWax(M2.CFG, nil) end
  expect(M2.T.dw.n == 18, "main with none waxing: 6 stay for glazes (" .. M2.T.dw.n .. ")")
  -- pets: luck while finds are short, the Snail again when the stations are full
  local P, ps = mk({ me = "FlamedYou2", peers = noRoom }, 7, 12) dwTick(P) dwTick(P, 6)
  expect(P.T.findsShort() and not P.T.snailOn(), "finds short: no Snail")
  for i = 1, 5 do dwPut(ps, "CroissantButter", "x" .. i) end dwTick(P, 6) expect(P.T.findsShort(), "not flipped at once")
  dwTick(P, 901) P.T.lm.at = -1e9 expect(not P.T.findsShort() and P.T.snailOn(), "after 15 min with full stations: the Snail")
  FS["SAB/team_derbyshare.txt"] = nil
end)
S.v117_polar_room = function()
  local l = {} for i = 1, 5 do l[i] = P("p" .. i, "PolarBear") end l[6] = P("e", "Eagle", "Huge")
  local W = world({ me = "o_oFlame3", myPets = mainPets({}) })
  local a = W.T.mainRoomOf({ pets = { l[6] } }) local b = W.T.mainRoomOf({ pets = l })
  expect(a == b, "Polar Bear copies push nothing out of the main (" .. a .. "/" .. b .. ")")
end

-- v118 (the user, Dec 26 20:31): no pet is farmed any more but what an account's own teams miss
S.v118_pet_stop = function()
  local own = { P("s1", "StarWhale", "Huge"), P("n1", "NebulaSeahorse", "Huge"), P("n2", "NebulaSeahorse", "Big"), P("w2", "StarWhale"), P("pb", "PolarBear", "Huge") }
  local G = "NebulaSeahorse:0/0/1;PolarBear:0/0/1;StarWhale:0/0/1"
  local all = { { "a1", "NebulaSeahorse", "Huge" }, { "a2", "PolarBear", "Huge" }, { "a3", "StarWhale", "Huge" } }
  local W = world({ me = "o_oFlame3", petstop = true, mainstock = {}, myPets = mainPets(own), peers = { goalAlt(bigAlt("FlamedYou2", 10, all), G) } })
  W.T.econ = W.T.econCompute()
  expect(next(W.T.econ.wanted) == nil, "everybody has its Huges: nothing adopted or wished")
  local bad = 0 for _, l in pairs(W.T.econ.sell) do bad = bad + #l end
  expect(bad == 0, "no Cosmic sold, copies and Bigs neither")
  local W2 = world({ me = "o_oFlame3", petstop = true, mainstock = {}, myPets = mainPets({ own[2], own[5] }), peers = { goalAlt(bigAlt("FlamedYou2", 10, { all[1], all[2] }), G) } })
  W2.T.econ = W2.T.econCompute()
  expect(W2.T.econ.wanted.StarWhale and not W2.T.econ.wanted.NebulaSeahorse, "an account without its Huge Star Whale: only that one")
  local O = world({ me = "o_oFlame3", mainstock = {}, myPets = mainPets(own), peers = { goalAlt(bigAlt("FlamedYou2", 10, all), G) } })
  O.T.econ = O.T.econCompute() expect(O.T.econ.wanted.StarWhale, "SAB_TEAM_PETSTOCK: the old flow")
end

-- v119 (Dec 27, the review of everything)
S.v119_huge_kept = function()
  OLD_EXOTIC = true GENV.SAB_TEAM_PETKEEP = nil
  local W = world({ me = "o_oFlame3", myPets = mainPets({ P("k1", "Kangaroo", "Huge"), P("k2", "Kangaroo", "Huge"), P("k3", "Kangaroo", "Huge"), P("k5", "Kangaroo", "Big") }, { { name = "full", pets = { "k1" } } }),
    goals = { Kangaroo = { [""] = 0, Big = 0, Huge = 1 } }, mainstock = {} })
  local ms = {} for _, id in ipairs(W.T.econCompute().sell["o_oFlame3"] or {}) do ms[id] = true end
  expect(not ms.k1 and not ms.k2 and not ms.k3 and ms.k5, "no Huge is sold by itself, a spare Big is")
end
S.v119_show_clock = function()
  local W = world({ me = "o_oFlame3" })
  local T = W.T
  local show = 1798678800 -- Wed Dec 30 19:00 Edmonton
  local at = show
  local ff = W.RS.FindFirstChild
  rawset(W.RS, "FindFirstChild", function(self, n, ...) if n == "AdminAbuseClient" then return { GetAttribute = function() return at end } end return ff(self, n, ...) end)
  T.tierAt = 0
  expect(T.tierSoon(show - 37 * 3600) == false, "37 h before the show: not yet")
  expect(T.tierSoon(show - 3600), "an hour before: potions and pulls kept")
  at = show + 3 * 86400
  expect(T.tierSoon(show + 3600), "just after it without a new tier: still kept")
  T.tierAt = show + 600
  expect(T.tierSoon(show + 3600) == false, "the new tier is in: the waiting is over")
end
S.v119_tier_back = dw(function()
  local W = dwAlt({ me = "PINKYSAYSG" })
  local D = W.T.dw
  D.tier, D.tierUp, D.bad = 2, os.clock(), 0
  W.T.derbyWaxCount() expect(D.tier == 2, "just stepped up: stays")
  CLOCK = CLOCK + 1801
  W.T.derbyWaxCount() expect(D.tier == 1, "half an hour later the fast ones are tried again")
end)
S.v119_give_claim = function()
  local W = world({ me = "FlamedYou2" })
  local f = "SAB/team_giveto_o_oFlame3.txt"
  FS[f] = nil
  expect(W.T.giveClaim("o_oFlame3") == true, "nobody else: mine")
  expect(tostring(FS[f]):find("FlamedYou2", 1, true), "my name stands there")
  expect(W.T.giveClaim("o_oFlame3") == true, "my own claim does not stop me")
  FS[f] = "PINKYSAYSG " .. os.time()
  expect(W.T.giveClaim("o_oFlame3") == false, "another account is on its way")
  FS[f] = "PINKYSAYSG " .. (os.time() - 30)
  expect(W.T.giveClaim("o_oFlame3") == true, "an old claim is over")
  FS[f] = nil
end

-- ---- CHURN v45's window: the numbers of the Accounts page (T.altView), the locked settings (T.managedUI)
S.zz_v45_accounts = function()
  local wx = { CycleOrder = { "Comet", "CottonCandy", "GoldenHour" }, RotateFrom = 1795287600, Weathers = { { Id = "Comet", Name = "Comet", Effect = "1.5x Roll Luck" }, { Id = "CottonCandy", Name = "Cotton Candy", Effect = "25% off butters" }, { Id = "GoldenHour", Name = "Golden Hour", Effect = "2x Wax Speed" } } }
  local W = world({ me = os.getenv("VIEWME") or "trashgame6o9", mods = { WeatherConfig = wx }, time = 1795287600 + 1920 })
  local T, now = W.T, TIME
  local st = workspace:GetServerTimeNow()
  local function acc(n, o) if n ~= W.me.Name then if not o.t then new("Player", n, W.Players) end o.ver, o.stations = T.version, 24 peerFile(n, o) end end
  acc("o_oFlame3", { role = "main", fill = 162, fcap = 150, inc = 1.68e29, free = 0, dph = 13300, dpts = 250000, cashx = st + 3300 })
  acc("FlamedYou2", { fill = 73, fcap = 150, inc = 2e27, free = 2, dph = 11100, dpts = 120000, bag = 15, off = "ready" })
  acc("Lightning_God121", { fill = 91, fcap = 150, inc = 5.74e26, free = 1, dph = 11100, dpts = 120000, bag = 23, off = "ready" })
  acc("trashgame6o9", { fill = 82, fcap = 150, inc = 5.52e26, free = 2, dph = 10900, dpts = 120000, bag = 23 })
  acc("PINKYSAYSG", { fill = 76, fcap = 150, inc = 4.72e26, free = 2, dph = 10100, dpts = 103000, bag = 9, prob = "holding Cookie for 6 min although a station is free" })
  acc("Trashgame6o9o", { t = now - 720, fill = 79, dph = 11400, dpts = 100000, bag = 22 })
  W.me:SetAttribute("IncomePerSecond", 5.52e26) W.me:SetAttribute("PetRollSpeed", 0.6)
  T.fill.at, T.fill.best = 0, 82
  T.savedCount = function() return 23 end
  T.clan.inClan, T.clan.name, T.clan.done, T.clan.n, T.clan.points, T.clan.derbyMine = true, "Dawg [DEE] lv12", 6, 6, 2799, 132455
  T.rates = { dph = 10900, text = "24h: income x8.83, +45 best (+25 glazed), guild XP 1756/h" }
  T.dp.pulls, T.ask.made, T.ask.answered, T.gifts, T.up.max = 751, 1, 2, 2, true
  T.pass = { at = 1e9, live = true, rank = 20, points = 5670, open = 0 }
  T.mode = "best only: applepie, no campfire | Derby waxes 17/18"
  T.log = {}
  for _, l in ipairs({ "TEAM ASK: asked the guild for Fire Noodles", "TEAM: gave FireNoodlesButter to FlamedYou2", "TEAM: gave FireNoodlesButter to PINKYSAYSG", "TEAM ASK: answered PINKYSAYSG's ask for Fire Noodles - 25 Guild Points" }) do T.note(l) end
  T.writeMe()
  local got
  local U = uiKit(W)
  U.altPaint = function(v) got = v end
  T.paint()
  expect(got and T.ui.built and U.made == 0 and U.altShown, "the new window draws itself: no cards made here")
  expect(got.connected:find("5 of 6", 1, true) and #got.rows == 6, "connected: " .. got.connected)
  local by = {} for _, r in ipairs(got.rows) do by[r.name] = r end
  expect(by.o_oFlame3.sub == "Main, 2x cash 55 min" and by.o_oFlame3.best == 162 and by.o_oFlame3.inc == "168 Oc", "main row: " .. by.o_oFlame3.sub .. " / " .. by.o_oFlame3.inc)
  expect(by.trashgame6o9.sub == "23 boosts" and by.trashgame6o9.me and not by.FlamedYou2.me and by.trashgame6o9.stations:find("/ ", 1, true), "own row: " .. by.trashgame6o9.sub)
  expect(by.PINKYSAYSG.state == "warn" and by.PINKYSAYSG.sub == "Stuck with Cookie, 6 min" and by.PINKYSAYSG.why:find("although", 1, true), "a problem in short, the rest for the tap: " .. by.PINKYSAYSG.sub)
  expect(by.Trashgame6o9o.state == "gone" and by.Trashgame6o9o.sub == "Offline for 12 min" and by.Trashgame6o9o.inc == "-", "gone: " .. by.Trashgame6o9o.sub)
  local me = {} for _, r in ipairs(got.me) do me[r[1]] = r[2] end
  expect(me.Doing == "Collecting Apple Pie. 17 of 18 Derby stations waxing", "doing: " .. tostring(me.Doing))
  expect(me["Last 24 h"] == "Income up 8.83 times, 45 more best butters (25 glazed), 1,756 guild XP an hour", "day: " .. tostring(me["Last 24 h"]))
  expect(me.Guild == "Dawg [DEE], level 12. Quests 6 of 6. 2,799 Guild Points", "guild: " .. tostring(me.Guild))
  expect(got.next[1][1] == "In 28 min" and got.next[1][2]:find("Campfire, with", 1, true), "next: " .. got.next[1][1] .. " " .. got.next[1][2])
  expect(got.log[1][2] == "Answered PINKYSAYSG's ask for Fire Noodles, 25 Guild Points", "log, newest first: " .. got.log[1][2])
  expect(got.feed == nil and got.off.title == "Get ready", "no sharing switch on an alt")
  if os.getenv("VIEWOUT") then
    local function ser(x)
      if type(x) == "table" then local o = {} for k, y in pairs(x) do if type(y) ~= "function" then o[#o + 1] = "[" .. ser(k) .. "]=" .. ser(y) end end return "{" .. table.concat(o, ",") .. "}" end
      return type(x) == "string" and ("%q"):format(x) or tostring(x)
    end
    local f = io.open(os.getenv("VIEWOUT"), "w") f:write("return " .. ser(got)) f:close()
  end
  got.off.act()
  expect(got.off.title:find("Getting ready", 1, true) and T.offlineOn(), "get ready: " .. got.off.title .. " / " .. got.off.sub)
  got.off.act()
  expect(got.off.title == "Get ready" and not T.offlineOn(), "tapped again: cancelled")
  W.SAB.S.hidden = true got = nil T.paint()
  expect(got == nil, "nothing is worked out while the window is hidden")
end
S.zz_v45_feed = function()
  local W = world({ me = "o_oFlame3" })
  local U, got = uiKit(W), nil
  U.altPaint = function(v) got = v end
  W.T.writeMe() W.T.paint()
  expect(got.feed and got.feed.on == true and got.who == "o_oFlame3, main", "the main has the sharing switch")
  got.feed.act()
  expect(W.T.feed.on == false and got.feed.on == false, "a tap shows at once")
end
S.zz_v45_managed = function()
  local function locks(me, set) local W = world({ me = me }) if set then set(W) end local L, U = {}, {} U.managed = function(n, why) L[n] = why end return L, W.T.managedUI(U), W end
  local a, ok = locks("trashgame6o9")
  expect(ok and a.rejT and a.pfFps == "The team keeps this at 15." and a.pfMem == "Kept at 1600: helping pauses at 90% of it." and a.ghostT and a.shT and a.campT and a.ixT and a.helpGT, "locked on every account")
  expect(a.bestT and a.pfHud and a.arT, "alts: best butter, game menus, Auto Roll too")
  local m = locks("o_oFlame3")
  expect(m.rejT and not m.bestT and not m.pfHud and not m.arT, "the main keeps those")
  expect(not a.crateT and not a.gxpT and not a.helpT and not a.colT and not a.startT, "what stays yours is not locked")
  local g = locks("trashgame6o9", function() GENV.SAB_TEAM_GHOST = false end)
  expect(not g.ghostT, "a rule that is switched off locks nothing")
  local s = locks("trashgame6o9", function(W) W.SAB.CFG.AutoStart, W.SAB.S.running = false, false end)
  expect(not s.ghostT and not s.pfFps and not s.pfHud, "after the user's Stop the ghost, the frame rate and the game menus are free")
  expect(s.rejT and s.arT, "what holds whatever happens stays locked")
  local j = locks("trashgame6o9", function(W) W.SAB.CFG.AutoStart, W.SAB.S.running = true, false end)
  expect(j.ghostT and j.pfFps and j.pfHud, "a job's own pause is not a Stop")
  local W = world({})
  expect(W.T.managedUI({}) == false, "an older CHURN has no locks: nothing happens")
end
S.zz_v45_problems = function()
  local W = world({})
  for p, want in pairs({ ["not connected"] = "Offline", ["not connected (last seen 3h05 ago)"] = "Offline for 3 h 05 min", ["in the server, but its farm has been silent for 5m: rejoin it"] = "Silent for 5 min",
    ["runs team v118, not v120"] = "Old version, v118", ["memory 1500 of 1600 MB: rejoin it when you can"] = "Memory at 1500 MB", ["income down to 40% of the last day's best"] = "Income at 40% of best",
    ["no roll for 9 min; bridge off: Claude cannot reach it"] = "No roll for 9 min", ["slow: 5 FPS"] = "Slow, 5 FPS" }) do
    expect(W.T.shortProb(p) == want, p .. " -> " .. W.T.shortProb(p))
  end
end
S.zz_v45_stop_save = function() -- a setting tapped after Stop is saved without the Derby ticks
  local W = world({})
  local got
  W.SAB.CFG.Targets = { applepie = true }
  local dk = next(W.T.DW_TIERS[1].keys)
  W.SAB.CFG.Targets[dk] = true W.T.dw.want = true
  W.SAB.saveConfig = function(n) got = { n, W.SAB.CFG.Targets.applepie, W.SAB.CFG.Targets[dk] } return true end
  W.T.uiSave("acct_x")
  expect(got[1] == "acct_x" and got[2] and got[3] == nil and W.SAB.CFG.Targets[dk] == true, "the file without " .. tostring(dk) .. ", the farm keeps it")
end

-- v121 (Dec 28): a cut off or swollen client closes itself, Real opens it again
local function reW(me, on)
  local W = world({ me = me or "o_oFlame3" })
  local T = W.T
  FS["SAB/team_reopen.txt"] = on == false and "" or "on=1 gb=8"
  T.rc.cfgAt = -1e9
  W.txt, W.net, W.closed = nil, true, {}
  T.cutText = function() return W.txt end
  T.netOk = function() return W.net end
  T.realClose = T.closeMe
  T.closeMe = function(why) W.closed[#W.closed + 1] = why return true end
  T.offBlock = function() return W.block end
  T.reopenShow = function() return W.show end
  T.campFirst = false
  return W, T
end
local CUT = "Disconnected | Lost connection to the game server, please reconnect (Error Code: 277)"
S.v121_kinds = function()
  local _, T = reW()
  expect(T.cutKind(CUT, 0) == "cut", "277 is a lost connection")
  expect(T.cutKind("Disconnected | This experience has shut down (Error Code: 288)", 0) == "cut", "288 a server shutdown")
  expect(T.cutKind("Disconnected | Same account launched experience from different device. (Error Code: 273)", 0) == "stay", "opened elsewhere: left alone")
  expect(T.cutKind("Disconnected | You were kicked: banned for exploiting (Error Code: 267)", 0) == "stay", "a ban: left alone")
  expect(T.cutKind("Disconnected | You have been kicked by this experience: server restarting (Error Code: 267)", 0) == "cut", "a restart kick comes back")
  expect(T.cutKind("Teleport Failed (Error Code: 773)", 0) == nil, "a failed teleport is nothing")
  expect(T.cutKind("Teleport Failed | Teleport failed due to an unexpected error. (Error Code: 769)", 2) == nil, "also with one or two misses")
  local k769, w769 = T.cutKind("Teleport Failed | Teleport failed due to an unexpected error. (Error Code: 769)", 3)
  expect(k769 == "cut" and w769:find("stopped answering", 1, true), "v129: a failed teleport out of a dead server is a cut")
  expect(T.cutKind(nil, 2) == nil and T.cutKind(nil, 3) == "cut", "a silent server after three misses")
end
S.v121_off_by_default = function()
  local W, T = reW(nil, false)
  W.txt = CUT
  T.reopenStep() CLOCK = CLOCK + 600 T.reopenStep()
  expect(#W.closed == 0, "not armed: nothing closes")
end
S.v121_cut = function()
  local W, T = reW()
  W.txt = CUT
  T.reopenStep() CLOCK = CLOCK + 50 T.reopenStep()
  expect(#W.closed == 0, "not in the first minute")
  W.net = false CLOCK = CLOCK + 15 T.reopenStep()
  expect(#W.closed == 0, "no internet: it waits")
  W.net = true CLOCK = CLOCK + 31 T.reopenStep()
  expect(#W.closed == 1, "then it closes")
  local W2, T2 = reW("PINKYSAYSG")
  W2.txt = CUT T2.reopenStep() CLOCK = CLOCK + 100 T2.reopenStep()
  expect(#W2.closed == 0, "the fifth account waits 100 s longer")
  CLOCK = CLOCK + 105 T2.reopenStep()
  expect(#W2.closed == 1, "and closes after that")
end
S.v121_limits = function()
  local W, T = reW()
  local now = os.time()
  FS["SAB/team_reopened_o_oFlame3.txt"] = ("closed=%d\nback=%d\nwhy=x\nhist=%d,%d,%d"):format(now - 100, now - 60, now - 3000, now - 2000, now - 100)
  W.txt = CUT T.reopenStep() CLOCK = CLOCK + 70 T.reopenStep()
  expect(#W.closed == 0, "three in an hour is the limit")
  FS["SAB/team_reopened_o_oFlame3.txt"] = nil
  T.offlineOn = function() return true end
  T.reopenStep() CLOCK = CLOCK + 70 T.reopenStep()
  expect(#W.closed == 0, "not while getting ready to be closed by hand")
end
S.v121_memory = function()
  local W, T = reW()
  local now = os.time()
  W.SAB.PF = W.SAB.PF or {} W.SAB.PF.memReal = 9 * 1024
  W.SAB.S.running = true
  T.loadedAt = CLOCK - 4000
  T.closerOn = function() return true end
  T.reopenStep()
  expect(#W.closed == 0, "reopening was never seen to work: no closing for memory")
  FS["SAB/team_reopened_trashgame6o9.txt"] = ("closed=%d\nback=%d\nwhy=x\nhist="):format(now - 5000, now - 4950)
  W.block = "a pet trade is running" T.reopenStep()
  expect(#W.closed == 0, "not in the middle of something")
  W.block = nil W.show = true T.reopenStep()
  expect(#W.closed == 0, "not during a show")
  W.show = false
  FS["SAB/team_reopened_FlamedYou2.txt"] = ("closed=%d\nback=\nwhy=x\nhist="):format(now - 60)
  T.reopenStep()
  expect(#W.closed == 0, "one at a time, and not when somebody did not come back")
  FS["SAB/team_reopened_FlamedYou2.txt"] = nil
  T.reopenStep()
  expect(#W.closed == 1, "9 GB: it closes")
  expect(W.SAB.S.running == true, "and farms on when it could not")
  W.SAB.PF.memReal = 5 * 1024 T.reopenStep()
  expect(#W.closed == 1, "5 GB is fine")
end
S.v122_trial = function()
  local W, T = reW()
  local now = os.time()
  W.SAB.PF = W.SAB.PF or {} W.SAB.PF.memReal = 9 * 1024 W.SAB.S.running = true
  T.loadedAt = CLOCK - 4000 T.closerOn = function() return true end
  FS["SAB/team_reopened_trashgame6o9.txt"] = ("closed=%d\nback=%d\nwhy=x\nhist="):format(now - 90000, now - 89960)
  T.reopenStep()
  expect(#W.closed == 0 and FS["SAB/closer/trial.txt"] ~= nil, "a proof from yesterday does not count: an alt is asked to try first")
  local keep = FS["SAB/closer/trial.txt"]
  local W2, T2 = reW("FlamedYou2")
  FS["SAB/closer/trial.txt"] = keep
  W2.SAB.PF = W2.SAB.PF or {} W2.SAB.PF.memReal = 1500 W2.SAB.S.running = true
  T2.loadedAt = CLOCK - 4000 T2.closerOn = function() return true end
  T2.reopenStep()
  expect(#W2.closed == 1, "the first alt tries it out")
end
S.v121_file = function()
  local W, T = reW()
  T.myPid = function() return 4242 end
  expect(T.realClose("disconnected (277)") == false and FS["SAB/closer/close_4242.txt"] == nil, "the helper is not running: nothing is asked")
  expect(#T.reopenRead("o_oFlame3").hist == 0, "and not counted")
  FS["SAB/closer/helper.txt"] = "t=" .. os.time() .. "\nv=1"
  local asked
  local wf = GENV.writefile or writefile
  local wait0 = task.wait
  task.wait = function(n) if FS["SAB/closer/close_4242.txt"] then asked = FS["SAB/closer/close_4242.txt"] end return wait0(n) end
  T.realClose("disconnected (277)")
  task.wait = wait0
  expect(asked and asked:find("pid=4242", 1, true) and asked:find("acct=o_oFlame3", 1, true), "the helper is asked to end this window")
  T.aliveWrite("ok")
  expect(tostring(FS["SAB/closer/alive_4242.txt"]):find("state=ok", 1, true), "and knows which windows are fine")
  expect(T.reopenRead("o_oFlame3").closed == nil and #T.reopenRead("o_oFlame3").hist == 1, "still here afterwards: written down as not closed, but counted")
  FS["SAB/team_reopened_o_oFlame3.txt"] = ("closed=%d\nback=\nwhy=x\nhist=%d"):format(os.time() - 40, os.time() - 40)
  expect(T.reopenBack() == true and T.reopenRead("o_oFlame3").back ~= nil, "loaded again: back")
  expect(T.reopenBack() == false, "said once")
end
S.v121_wrong_server = function()
  local W, T = reW("PINKYSAYSG")
  T.reopenOn() T.rc.backAt = CLOCK
  local kind = "public" T.serverKind = function() return kind end
  W.SAB.CFG.AutoStart, W.SAB.S.running = true, true
  local PL = W.Players local ff = PL.FindFirstChild
  local with = false
  rawset(PL, "FindFirstChild", function(self, n, ...) if n ~= "PINKYSAYSG" then return with or nil end return ff(self, n, ...) end)
  T.reopenWrong() CLOCK = CLOCK + 100 T.reopenWrong()
  expect(W.SAB.S.running == true, "the others may still be on their way")
  CLOCK = CLOCK + 100 T.reopenWrong()
  expect(W.SAB.S.running == false and W.SAB.CFG.AutoStart == false, "alone among strangers: stopped")
  with = true T.reopenWrong()
  expect(W.SAB.S.running == true and W.SAB.CFG.AutoStart == true, "with the others: farming on")
end

S.v123_main_no_bear = dw(function()
  local W = dwAlt({ me = "o_oFlame3", busy = 24 }) local T = W.T
  T.dw.share, T.dw.on = true, true
  local bear, none = function(k) return k == "waxSpeed" and 0.2625 or 0 end, function() return 0 end
  local d = T.DW_TIERS[1].secs T.DW_TIERS[1].secs = 1875 * 0.5 -- (the main's passes halve it)
  expect(T.tooFast(bear) == 1, "with the Polar Bear its Legendaries are too fast to be helped")
  expect(T.tooFast(none) == 0, "without it they are long enough")
  T.DW_TIERS[1].secs = 1875
  expect(T.tooFast(bear) == 0, "an alt keeps its Polar Bear")
  T.dw.share = false T.DW_TIERS[1].secs = 900
  expect(T.tooFast(bear) == 0, "no Derby share: no limit")
  T.DW_TIERS[1].secs = d
end)
S.v124_main_teams = dw(function()
  local W = dwAlt({ me = "o_oFlame3", busy = 24 }) local T = W.T
  T.dw.share, T.dw.on = true, true
  local FU = snailFU() W.SAB.FU = FU
  T.capOf = function(_, list) local w = 0 for _, p in ipairs(list) do if p.name == "PolarBear" then w = 0.2625 end end return function(k) return k == "waxSpeed" and w or 0 end, {} end
  FU._origScore, FU.score = nil, function() return 10 end
  W.SAB.HX = W.SAB.HX or {} W.SAB.HX.list = W.SAB.HX.list or function() return {} end
  T.derbyHooks()
  local d = T.DW_TIERS[1].secs T.DW_TIERS[1].secs = 1875 * 0.5
  local bear, goat = { { name = "PolarBear", variant = "Huge" } }, { { name = "Goat", variant = "Huge" } }
  expect(FU.score("wax", bear) < FU.score("wax", goat) - 100, "the main places its waxes without the Polar Bear")
  expect(FU.score("farm", bear) < FU.score("farm", goat), "and waits without it")
  expect(FU.score("glaze", bear) == FU.score("glaze", goat), "the glaze team does not care")
  T.DW_TIERS[1].secs = d
end)

S.v125_leave_first = function()
  local W, T = reW("PINKYSAYSG")
  T.myPid = function() return 77 end T.closerOn = function() return true end T.othersHere = function() return true end
  local left = 0
  game._props.Shutdown = function() left = left + 1 end
  local note, close
  local wait0 = task.wait
  task.wait = function(n) note = FS["SAB/closer/leaving_77.txt"] or note close = FS["SAB/closer/close_77.txt"] or close return wait0(n) end
  T.realClose("9.0 GB of memory")
  task.wait = wait0
  expect(left == 1 and note and note:find("pid=77", 1, true), "still in the game: it leaves first and says so")
  expect(close ~= nil, "when leaving did not work the window is ended directly")
  left = 0 W.txt = CUT
  T.realClose("disconnected (277)")
  expect(left == 0, "already cut off: nothing to leave")
  game._props.Shutdown = nil
  FS["SAB/closer/leaving_88.txt"] = ("pid=88\nacct=o_oFlame3\nt=%d\nwhy=9 GB"):format(os.time() - 5)
  rawset(W, "x", 1)
  local lf = GENV.listfiles or listfiles
  T.leaverStep()
  expect(FS["SAB/closer/close_88.txt"] == nil, "5 s after leaving: the server may still count it")
  FS["SAB/closer/leaving_88.txt"] = ("pid=88\nacct=o_oFlame3\nt=%d\nwhy=9 GB"):format(os.time() - 15)
  T.leaverStep()
  expect(tostring(FS["SAB/closer/close_88.txt"]):find("acct=o_oFlame3", 1, true) and FS["SAB/closer/leaving_88.txt"] == nil, "15 s after: another account asks for its window")
end
S.v125_full = function()
  local W, T = reW("PINKYSAYSG")
  local FULL = "Disconnected | You have been kicked by this experience or its moderators. Moderation message: | Server is full - Please rejoin | (Error Code: 267)"
  local k, why = T.cutKind(FULL, 0)
  expect(k == "cut" and why:find("full", 1, true), "sent away from a full server: again")
  local now = os.time()
  FS["SAB/team_reopened_PINKYSAYSG.txt"] = ("closed=%d\nback=%d\nwhy=x\nhist=%d,%d,%d"):format(now - 100, now - 60, now - 300, now - 200, now - 100)
  W.txt = FULL T.reopenStep() CLOCK = CLOCK + 16 T.reopenStep()
  expect(#W.closed == 1, "after 15 s, also a fourth time in the hour")
end

-- (Dec 29, the conflict audit)
do
local function on(W) W.T.dw.share, W.T.dw.on, W.T.dw.n, W.T.dw.base = true, true, 24, nil W.T.full = true end
local function drain(from) for i = from, #SPAWNED do local s = SPAWNED[i] SPAWNED[i] = { f = function() end, a = {} } s.f(table.unpack(s.a)) end end
S.zz_A_claim_loss_pauses = function()
  local W = world({ best = true, me = "FlamedYou2", tasks = { q("giveTo3", "giveTo", 3, 0) }, peers = { { name = "PINKYSAYSG", free = 5, fill = 10 } } })
  W.T.refreshClan()
  FS["SAB/team_giveto_PINKYSAYSG.txt"] = "Lightning_God121 " .. TIME
  local n = #SPAWNED + 1
  W.me:SetAttribute("SquishyEquipped", "CroissantButter")
  drain(n)
  print("  A: running after a lost claim =", W.SAB.S.running, "in hand", W.me:GetAttribute("SquishyEquipped"))
  expect(W.SAB.S.running == true, "A: CHURN runs again after the lost claim")
end
-- B: 12 s claim wait against the 8 s "nobody has room" rule
S.zz_B_claim_vs_stuck = dw(function()
  local W = dwWorld({ busy = 23, held = "CroissantButter", peers = { { name = "o_oFlame3", role = "main", free = 3, fill = 174 }, { name = "PINKYSAYSG", free = 0, fill = 170 } } })
  local T = W.T on(W)
  FS["SAB/team_giveto_o_oFlame3.txt"] = "Lightning_God121 " .. TIME
  T.heldUnstick()
  local when
  local t0 = CLOCK
  for i = 1, 16 do
    CLOCK = CLOCK + 1 TIME = TIME + 1 fresh()
    local _, wax = T.shareBest("CroissantButter")
    if wax and not when then when = CLOCK - t0 end
  end
  print("  B: takes a Derby station of its own after s:", when, "| main had 3 free all the time, wait on it", T.feed.wait.o_oFlame3 - t0)
  expect(not when, "B: it waits for the main instead of waxing here")
end)
-- C: arUnstick compares names, not butters
S.zz_C_unstick_names = dw(function()
  local W = dwWorld({ busy = 24, pad = "MangoButter", peers = need })
  local T = W.T on(W)
  W.me:SetAttribute("AutoRollOn", true)
  T.arUnstick()
  local rolled = W.SAB.S.plot:FindFirstChild("RolledSquishy")
  rolled._kids = {} new("Model", "MangoButter", rolled) -- (a new roll with the same name)
  CLOCK = CLOCK + 6
  local seen
  local w0 = task.wait
  task.wait = function(n) if W.SAB.S.running == false and not seen then seen = true rolled._kids = {} new("Model", "PecanPieButter", rolled) end return w0(n) end
  local did = T.arUnstick()
  task.wait = w0
  print("  C: pulled over a fresh butter of the same name:", did, "| pulls", W.pulls, "| on the pad when pulled:", T.padName())
  expect(not did and W.pulls == 0, "C: a newly rolled butter is not a stuck one")
end)
-- D: the main's pause for a Limited is undone in the same tick
S.zz_D_limpause = function()
  local W = world({ best = true, me = "o_oFlame3", busy = 24, pad = "MangoButter", peers = { { name = "PINKYSAYSG", free = 0, holding = "PecanPieButter", fill = 150 } } })
  local T = W.T
  W.me:SetAttribute("AutoRollOn", true)
  T.arUnstick() CLOCK = CLOCK + 21
  FS["SAB/team/PINKYSAYSG.txt"] = FS["SAB/team/PINKYSAYSG.txt"]:gsub("^t=%d+", "t=" .. TIME)
  T.mainTick()
  local a = W.SAB.S.running
  T.arUnstick()
  print("  D: running after mainTick =", a, "limPause", T.feed.limPause, "| after arUnstick =", W.SAB.S.running)
  expect(a == false and W.SAB.S.running == false, "D: the hands stay free for the Limited")
end
-- E: a close that did not happen counts against the hourly limit
S.zz_E_failed_close_counts = function()
  local W, T = reW("o_oFlame3")
  T.myPid = function() return 77 end T.closerOn = function() return true end
  T.realClose("9.0 GB of memory", function() return true end)
  local r = T.reopenRead("o_oFlame3")
  print("  E: closes counted after one that was called off:", T.reopenCount(r, os.time()), "| retry after s:", 1800 - (CLOCK - T.rc.stuck))
  expect(T.reopenCount(r, os.time()) == 0, "E: a called-off close is not counted")
end
-- F: the lever with full hands does not claim S.busy
S.zz_F_holdpull_busy = dw(function()
  local W = dwWorld({ busy = 24, held = "CroissantButter", peers = need })
  local T = W.T on(W) W.T.clan.inClan = true W.SAB.S.busy = false
  local during
  W.leverPrompt._on = function() W.pulls = W.pulls + 1 during = W.SAB.S.busy end
  local did = T.holdPullStep()
  print("  F: pulled", did, W.pulls, "| S.busy while pulling:", during)
  expect(during == true, "F: CHURN knows the character is in use")
end)
-- G: a trade walks off while CHURN is in the middle of a job
S.zz_G_trade_busy = function()
  local W = world({ me = "o_oFlame3", peers = { { name = "PINKYSAYSG", free = 0 } } })
  W.SAB.S.busy = true
  local hrp = W.me.Character:FindFirstChild("HumanoidRootPart")
  local before, moved = hrp.CFrame, nil
  local inv = new("RemoteFunction", "TradeRequest", W.rem)
  local w0 = task.wait
  local t0 = CLOCK
  task.wait = function(n) if not moved and hrp.CFrame ~= before then moved = CLOCK - t0 end if CLOCK - t0 > 3 then W.SAB.S.busy = false end return w0(n) end
  W.T.peerCache = nil
  local s for _, x in ipairs(W.T.peers()) do if x.name == "PINKYSAYSG" then s = x end end
  pcall(W.T.runTrade, { alt = s, give = {}, get = { "1" } })
  task.wait = w0
  print("  G: character moved after s:", moved, "(CHURN's job ends at 3 s)")
  expect(moved == nil or moved >= 3, "G: the trade waits for CHURN's job")
end
-- H: "One moment!" loses a guild call
S.zz_H_call_lost = function()
  local W = world({ me = "PINKYSAYSG" })
  local n = 0
  W.clan._invoke = function(a) n = n + 1 if n <= 2 then return { ok = false, reason = "One moment!" } end return { ok = true } end
  W.T.answerCall({ p = "help", u = 5, n = "x" })
  print("  H: requests", n, "helped", W.T.calls.helpedAll)
  expect(W.T.calls.helpedAll == 1, "H: asked again after One moment!")
end
-- I: old copy waking in the middle of its tick puts its own hooks back
S.zz_I_old_hooks = function()
  local W = world({ me = "PINKYSAYSG" })
  local T1 = W.T
  W.SAB.CR = { wanted = function() return true end }
  local T2 = assert(loadfile(FILE))()
  T1.crateGate() -- (the rest of the tick the old copy was in)
  T2.crateGate()
  W.me.MoneyValue.Value = 0
  T2.crateOk = function() return false end
  print("  I: crate wanted without the cash, new copy running:", W.SAB.CR.wanted("BakeShopCrate"))
  expect(W.SAB.CR.wanted("BakeShopCrate") == false, "I: the new copy's cash check is on")
end

end

---------------------------------------------------------------- the quest lane (v125q, Dec 29)
-- the user, Dec 29 01:03: rare quests only if "it only places whatever butter is needed and then keeps farming derby"
-- here: best = Croissant (Bakery 27000 s) > Onigiri (Night Market 25000) > Sushi, Ramen (Dotonbori 23400) > Apple Pie
local function ql(f)
  return dw(function()
    SI.PizzaButter = nil
    local D = { SushiButter = 23400, RamenButter = 23400, OnigiriTestButter = 25000, ApplePieButter = 19800, StarfruitButter = 23400, LycheeButter = 23400, SoupDumplingButter = 23400 }
    for n, s in pairs(D) do SI[n].waxDuration = s end
    local ok, err = pcall(f)
    for n in pairs(D) do SI[n].waxDuration = nil end
    if not ok then error(err, 0) end
  end)
end
local RQ = function(n, p, r, id) return q(id or "rareTop", "rare", n, p or 0, ("Stack %d %s butters or rarer"):format(n, r or "Dotonbori")) end
local SHARE = "alt=12 main=10 altfull=24 mainfull=12 FlamedYou2full=20 until="
local function qlAlt(o)
  o = o or {}
  o.me = o.me or "PINKYSAYSG"
  o.peers = o.peers or { { name = "o_oFlame3", role = "main", free = 0, fill = 150 }, { name = "FlamedYou2", free = 0, fill = 150 }, { name = "Lightning_God121", free = 0, fill = 150 } }
  o.busy = 0
  local W = dwAlt(o) GENV.SAB_TEAM_QLSLOTS = true
  for k, v in pairs(o.fs or {}) do FS[k] = v end
  FS["SAB/team_derbyshare.txt"] = SHARE .. (TIME + 900000) W.T.ds.at = -1e9
  GENV.SAB_TEAM_FLEX, GENV.SAB_TEAM_QUESTLANE_MAX = false, o.max
  W.SAB.TM.waxes, W.SAB.HX = function() return {} end, { list = function() return {} end } W.T.derbyWaxHooks() -- (the hand is watched)
  W.tasks = o.tasks or { RQ(2) }
  W.resets = o.resets or (TIME + 16 * 3600)
  local old = W.clan._invoke
  W.clan._invoke = function(a, b) local r = old(a, b) if a == "state" and r.data.tasks then r.data.tasks.resetsAt = W.resets end return r end
  W.T.clan.at = -1e9
  if o.role ~= "main" then
    local ws = dwStations(W)
    for i = 1, 24 - (o.free or 0) do dwPut(ws, i <= (o.best or 0) and "CroissantButter" or "SpicyButter", "s" .. i):SetAttribute("PourEnd", TIME + (i <= (o.best or 0) and (o.bestLeft or 9000) or 500)) end
    dwTick(W) dwTick(W, 6)
  end
  SPAWNED = {}
  return W
end
local function hand(W, n) W.me:SetAttribute("SquishyEquipped", n) end
local function status(name, L) FS["SAB/team/" .. name .. ".txt"] = FS["SAB/team/" .. name .. ".txt"] .. "\n" .. L end
local function freshAll() for f, b in pairs(FS) do if f:find("^SAB/team/[%w_]+%.txt$") and b:find("^t=") then FS[f] = b:gsub("^t=%d+", "t=" .. TIME) end end end
local function pump(W) local L = SPAWNED SPAWNED = {} for _, x in ipairs(L) do x.f(table.unpack(x.a)) end end

S.lane_need = ql(function()
  local W = qlAlt() local C, Q = W.CFG, W.T.ql
  expect(W.T.shareAll() and Q.need == 2, "all in, rare 0/2: two missing (" .. Q.need .. ")")
  expect(C.Targets.sushi and C.WaxOk.sushi and C.Targets.ramen, "the shortest rarity that counts is ticked and may be waxed")
  expect(not C.Targets.onigiritest and not C.Targets.applepie and not C.WaxOk.croissant, "not the slower one, not one below, not the best")
  expect(C.Targets.spicy == nil, "every station busy: no Legendary ticked")
  expect(dwCount(W, "QUEST LANE") == 1, "said once")
  -- stations free: Legendaries go on as ever
  dwClear(dwStations(W):GetChildren()[24]) dwTick(W, 6)
  expect(C.Targets.spicy and C.WaxOk.spicy and C.Targets.sushi, "a free station: whichever comes first")
  -- one placed: one missing; two: none, all ticks gone
  local ws = dwStations(W)
  hand(W, "SushiButter") expect(C.Targets.sushi and C.WaxOk.sushi, "in hand: kept")
  dwPut(ws, "SushiButter", "q1", { st = ws:GetChildren()[24] }):SetAttribute("PourEnd", TIME + 9000) hand(W, nil)
  expect(Q.need == 1 and W.T.qlLive() == 1, "one waxes: one missing (" .. Q.need .. ")")
  dwClear(ws:GetChildren()[23]) hand(W, "RamenButter") hand(W, nil) -- (the station shows it a moment later)
  expect(Q.need == 0 and not C.Targets.sushi, "on its way to the station: no third one")
  dwPut(ws, "RamenButter", "q2", { st = ws:GetChildren()[23] }):SetAttribute("PourEnd", TIME + 9000)
  dwTick(W, 6) dwTick(W, 60)
  expect(Q.need == 0 and not C.Targets.sushi and not C.Targets.ramen and not C.WaxOk.sushi, "both wax: nothing more ticked")
  local cost = 2 * W.T.qlPer("SushiButter")
  expect(Q.spent == cost and cost > 1500, "both paid for once (" .. Q.spent .. ")")
  -- a freed station goes back to the Derby
  dwClear(ws:GetChildren()[5]) dwTick(W, 6) expect(C.Targets.spicy and not C.Targets.sushi, "the others stay on the Derby")
  expect(W.T.freeStations() == 0 and W.T.dw.n == 24, "no station for a best butter comes out of it")
  dwPut(ws, "SpicyButter", "n1", { st = ws:GetChildren()[5] }) dwClear(ws:GetChildren()[24]) W.tasks = { RQ(2, 1) } W.T.clan.at = -1e9 dwTick(W, 6)
  expect(Q.need == 0 and C.Targets.spicy, "after its wax the station waxes Legendaries again")
end)
S.lane_best_counts = ql(function()
  local W = qlAlt({ me = "FlamedYou2", best = 4, tasks = { RQ(5) }, peers = { { name = "o_oFlame3", role = "main", free = 0, fill = 150 }, { name = "PINKYSAYSG", free = 0, fill = 150 } } })
  expect(W.T.dw.n == 20 and W.T.ql.need == 1, "its 4 best ones count: one missing (" .. W.T.ql.need .. ", " .. W.T.dw.n .. ")")
  local ws = dwStations(W)
  dwPut(ws, "SushiButter", "q1", { st = (function() local s = ws:GetChildren()[20] dwClear(s) return s end)() }):SetAttribute("PourEnd", TIME + 9000) dwTick(W, 6)
  dwClear(ws:GetChildren()[1]) dwTick(W, 6)
  expect(W.T.freeStations() == 1, "a lane wax takes a Derby place: the best butter keeps its four stations (" .. W.T.freeStations() .. ")")
  local W2 = qlAlt({ best = 4, bestLeft = 17 * 3600 })
  expect(W2.T.ql.need == 2, "best ones that end after the reset do not count")
  local W3 = qlAlt({ tasks = { RQ(2, 0, "Night Market", "a"), RQ(5, 0, "Dotonbori", "b") } })
  expect(W3.T.ql.need == 5 and W3.CFG.Targets.onigiritest and not W3.CFG.Targets.sushi, "two quests: the rarer one first, it counts for both (" .. W3.T.ql.need .. ")")
  local W4 = qlAlt({ tasks = { RQ(3, 0, "Legendary") } })
  expect(W4.T.ql.need == 0, "Legendary or rarer: the Derby butters do it")
end)
S.lane_hold_and_roll = ql(function()
  local W = qlAlt({ pad = "SushiButter" }) local ws = dwStations(W)
  W.SAB.IX.want = function(k) return W.CFG.Targets[k] == true end
  expect(W.T.rollWanted() == "SushiButter", "every station busy: not rolled past")
  local n0 = W.pulls W.T.arUnstick() CLOCK = CLOCK + 5 W.T.arUnstick() expect(W.pulls == n0, "nor by the unstick pull")
  expect(W.T.padFlow() and W.me:GetAttribute("SquishyEquipped") == "SushiButter" and not W.givenTo, "bought and held, given to nobody")
  W.T.dp.nextAt = 0 W.T.holdPullStep() expect(W.pulls > n0, "the lever is pulled on with it in hand")
  for _ = 1, 30 do freshAll() dwTick(W, 6) W.T.heldUnstick() W.T.bestPass() W.T.guildTick() end
  expect(W.CFG.Targets.sushi and W.me:GetAttribute("SquishyEquipped") == "SushiButter", "3 min in hand: not sold, not passed on")
  dwClear(ws:GetChildren()[3]) dwTick(W, 6)
  expect(W.CFG.WaxOk.sushi and W.CFG.Targets.sushi and W.T.holdPullStep() == false, "the first free station is its own")
  -- without a quest it is rolled past
  local W2 = qlAlt({ pad = "SushiButter", tasks = {} }) W2.SAB.IX.want = function(k) return W2.CFG.Targets[k] == true end
  expect(W2.T.rollWanted() == nil and not W2.CFG.Targets.sushi, "no quest: as before")
end)
S.lane_hand_unticked = ql(function()
  local W = qlAlt() local C = W.CFG
  hand(W, "OnigiriTestButter")
  expect(C.Targets.onigiritest and C.WaxOk.onigiritest, "a rarer one in hand counts too: ticked at once, not at the next tick")
  hand(W, "PecanPieButter") expect(not C.WaxOk.pecanpie and not W.T.ql.all.pecanpie, "a Limited never")
  hand(W, nil) hand(W, "ApplePieButter") expect(not C.Targets.applepie, "one that does not count is sold as ever")
  -- done meanwhile: let go
  hand(W, "SushiButter") W.tasks = {} W.T.clan.at = -1e9 dwTick(W, 6)
  expect(not C.Targets.sushi and W.T.ql.need == 0, "quest done early with one in hand: sold")
  expect(dwCount(W, "rare quest done") == 1, "said once")
end)
S.lane_widen = ql(function()
  local W = qlAlt() dwTick(W, 890) expect(not W.CFG.Targets.onigiritest, "15 min for the shortest")
  dwTick(W, 20) expect(W.CFG.Targets.onigiritest and W.CFG.Targets.sushi and not W.T.ql.all.pecanpie and not W.CFG.WaxOk.pecanpie, "then every one that counts, no Limited")
end)
S.lane_reset = ql(function()
  local W = qlAlt({ resets = TIME and 1795713000 + 5 * 3600 }) -- (23400 s x 0.75 + 10 min = 5.04 h)
  expect(W.T.ql.need == 0 and not W.CFG.Targets.sushi and dwCount(W, "before the reset any more") == 1, "too late: not started, said once")
  dwTick(W, 6) expect(dwCount(W, "before the reset any more") == 1, "once")
  -- the reset passes: the old quest is over at once, before the new list is read
  local V = qlAlt() expect(V.CFG.Targets.sushi, "open")
  local ws = dwStations(V)
  dwPut(ws, "SushiButter", "q1", { st = (function() local s = ws:GetChildren()[9] dwClear(s) return s end)() }):SetAttribute("PourEnd", TIME + 57600 + 200) dwTick(V, 6)
  V.T.ql.bad = 1
  CLOCK, TIME = CLOCK + 57600, TIME + 57600 V.T.clan.at = CLOCK
  V.T.altTick() expect(V.T.ql.need == 0 and not V.CFG.Targets.sushi and V.T.qlSlots() == 0, "past the reset with the old list: nothing")
  V.resets = V.resets + 86400 V.tasks = { RQ(1, 0, "Dotonbori", "new") } V.T.clan.at = -1e9 dwTick(V, 6)
  expect(V.T.ql.spent == 0 and V.T.ql.bad == 0, "new day: nothing spent")
  expect(V.T.ql.need == 0 and V.T.qlSlots() == 1, "one that still waxes counts for the new quest, with a place kept for it")
end)
S.lane_reload = ql(function()
  local W = qlAlt() local ws = dwStations(W)
  dwPut(ws, "SushiButter", "q1", { st = (function() local s = ws:GetChildren()[9] dwClear(s) return s end)() }):SetAttribute("PourEnd", TIME + 9000) dwTick(W, 6)
  local spent = W.T.ql.spent expect(spent > 0 and W.T.ql.need == 1, "one waxes")
  local function again(change)
    if change then change() end
    W.T.stop() W.T = loadfile(FILE)() GENV.SAB_TEAM_FLEX = false dwTick(W, 6) dwTick(W, 6)
  end
  again() expect(W.T.ql.need == 1 and W.T.ql.spent == spent and W.T.qlLive() == 1, "loaded again: one missing, paid once (" .. W.T.ql.need .. ", " .. W.T.ql.spent .. ")")
  expect(dwCount(W, "take a") == 0, "not announced twice")
  again(function() ws:GetChildren()[9]:SetAttribute("PourId", "after-rejoin") end)
  expect(W.T.ql.need == 1 and W.T.ql.spent == spent and W.T.ql.check == nil, "a rejoin gives new station numbers: paid once, no landing seen (" .. W.T.ql.spent .. ")")
  again(function() FS["SAB/team_quest_PINKYSAYSG.txt"] = nil end)
  expect(W.T.ql.need == 1 and W.T.qlLive() == 1 and W.T.ql.spent == spent, "even without the file: read back from the station")
  hand(W, "RamenButter") again() expect(W.CFG.Targets.ramen and W.CFG.WaxOk.ramen, "with one in hand: kept")
end)
S.lane_cost = ql(function()
  local W = qlAlt({ tasks = { RQ(5) } })
  local per = W.T.qlPer("SushiButter")
  expect(per == math.floor(23400 * 0.7 * 0.75 / 60 * 8 - 43), "the station's Derby points for the time (" .. per .. ")")
  expect(5 * per < 8000 and W.T.ql.need == 5 or 5 * per >= 8000 and W.T.ql.need == 0, "the limit decides (" .. 5 * per .. ")")
  local V = qlAlt({ tasks = { RQ(5) }, max = 3 * per }) dwTick(V, 6)
  expect(V.T.ql.need == 0 and not V.CFG.Targets.sushi, "five over the limit: none begun")
  dwTick(V, 610) dwTick(V, 6) expect(dwCount(V, "skipped: about") == 1, "said once, with the numbers")
  V.tasks = { RQ(5, 0), RQ(2, 0, "Dotonbori", "small") } V.T.clan.at = -1e9 dwTick(V, 6)
  expect(V.T.ql.need == 2, "a smaller one within it is done (" .. V.T.ql.need .. ")")
  V.T.ql.spent = 3 * per - 10 dwTick(V, 6) expect(V.T.ql.need == 0, "begun, but the limit is reached: no more")
  GENV.SAB_TEAM_QUESTLANE_MAX = nil
  -- the game's own wax time with this account's pets
  local X = qlAlt({ mods = { GamepassPerks = { getWaxDuration = function(_, n) return SI[n].waxDuration / 1.8 end } }, tasks = { RQ(5) } })
  expect(X.T.qlPer("SushiButter") == math.floor(23400 / 1.8 * 0.525 / 60 * 8 - 43), "from the game's getWaxDuration")
  GENV.SAB_TEAM_QUESTLANE = false dwTick(X, 6) expect(X.T.ql.need == 0 and not X.CFG.Targets.sushi and X.T.qlSlots() == 0, "off switch") GENV.SAB_TEAM_QUESTLANE = nil
end)
-- v131 (Jan 2 2027, update 1525)
S.v131_newyear_pass = function()
  local cfg = { startsAt = TIME - 100, endsAt = TIME + 1e6, claimEndsAt = TIME + 1e6 + 28800, ranks = {} }
  for i = 1, 30 do cfg.ranks[i] = { free = { kind = i == 20 and "butter" or "income" } } end
  local function ny(o)
    o = o or {}
    local W = world({ me = o.me, held = o.held, peers = o.peers or { MAINP(), { name = "PINKYSAYSG", free = 10 } }, mods = { NewYearPassConfig = o.cfg or cfg } })
    W.T.LIMITED.newyearcookie = true
    W.y = { got = "", all = false, left = o.left or 0, done = 0 }
    local free = {} for i = 1, o.have or 0 do free[tostring(i)] = true end
    new("RemoteFunction", "NewYearPassAction", W.rem)._invoke = function(a, k)
      if a == "state" then return { live = true, rank = o.rank or 20, points = 5000, quests = {}, claimed = { free = free }, extra = { claimed = W.y.done, waiting = W.y.left } } end
      if a == "claim" then
        if o.refuse then return { ok = false, reason = "no" } end
        W.y.got = W.y.got .. k .. ";" free[tostring(k)] = true
        if k == 20 then W.me:SetAttribute("SquishyEquipped", "NewYearCookieButter") end
        return { ok = true }
      end
      if a == "claimBonusPrize" then W.y.left, W.y.done = W.y.left - 1, W.y.done + 1 return { ok = true } end
      W.y.all = true return { ok = true }
    end
    W.me:SetAttribute("NewYearPassReady", o.ready or 1)
    W.Y = W.T.PASSES[1]
    return W
  end
  local A = ny({ have = 17 })
  expect(A.Y and A.Y.lim[20] and not A.Y.lim[19], "dates and the Limited rank come from the game's config")
  A.T.claimPass(A.Y)
  for i = 2, #SPAWNED do pcall(SPAWNED[i].f, table.unpack(SPAWNED[i].a)) end
  expect(A.y.got == "18;19;20;" and not A.y.all, "an alt: rank by rank, never claimAll (" .. A.y.got .. ")")
  expect(A.givenTo and A.givenTo[1] == "o_oFlame3:NewYearCookieButter", "the New Year Cookie went to the main (" .. tostring(A.givenTo and A.givenTo[1]) .. ")")
  local B = ny({ have = 17, peers = { { name = "PINKYSAYSG" } } }) B.T.claimPass(B.Y)
  expect(B.y.got == "18;19;", "no main here: rank 20 waits (" .. B.y.got .. ")")
  local M = ny({ me = "o_oFlame3", have = 18, held = "CroissantButter", peers = { { name = "FlamedYou2" } } }) M.T.claimPass(M.Y)
  expect(M.y.got == "19;", "the main with full hands: not the Limited (" .. M.y.got .. ")")
  M.me:SetAttribute("SquishyEquipped", nil) M.T.claimPass(M.Y) expect(M.y.got == "19;", "asked once a minute")
  CLOCK = CLOCK + 61 M.T.claimPass(M.Y) expect(M.y.got == "19;20;", "then with empty hands")
  local C = ny({ have = 20, left = 2 }) C.T.claimPass(C.Y) expect(C.y.done == 2, "the prizes past rank 20")
  local R = ny({ have = 17, refuse = true }) R.T.claimPass(R.Y) CLOCK = CLOCK + 61 local at = R.Y.at R.T.claimPass(R.Y) expect(R.Y.at == at, "refused: 10 min pause")
  local Z = ny({ have = 17, ready = 0 }) Z.T.claimPass(Z.Y) expect(Z.y.got == "", "nothing ready: nothing asked")
  local D = ny({ have = 17 }) GENV.SAB_TEAM_NEWYEAR = false D.T.claimPass(D.Y) expect(D.y.got == "", "off switch") GENV.SAB_TEAM_NEWYEAR = nil
  local E = ny({ have = 17 }) TIME = E.Y.claimEnd + 5 E.T.claimPass(E.Y) expect(E.y.got == "", "after the window")
  expect(#world({}).T.PASSES == 0, "no such pass in the game: nothing")
end
S.v131_skip = dw(function()
  local function mk(o)
    local W = dwAlt({ me = "o_oFlame3", pad = o.pad or "SpicyButter", busy = o.busy or 24, held = o.held, peers = { { name = "FlamedYou2", free = 0, fill = 20 } } })
    W.me:SetAttribute("AutoRollOn", true) W.me:SetAttribute("AutoRollPaused", o.run and nil or "stopped")
    if o.run then W.me:SetAttribute("AutoRollPaused", nil) end
    W.T.dw.share, W.T.dw.on = true, true W.T.clan.inClan = true W.SAB.CFG.Targets = { spicy = true, croissant = true }
    W.P0 = W.T.dp.pulls
    return W
  end
  local function go(W) W.T.skipStep() CLOCK = CLOCK + 0.5 W.T.skipStep() return W.T.dp.pulls - W.P0 end
  expect(go(mk({})) == 1, "no station for it: rolled past after 0.4 s")
  expect(go(mk({ busy = 20 })) == 0, "a station is free: CHURN buys it")
  expect(go(mk({ pad = "CroissantButter" })) == 0, "never the best butter")
  expect(go(mk({ pad = "PecanPieButter" })) == 0, "never a Limited")
  expect(go(mk({ held = "CroissantButter" })) == 0, "full hands: not this one's job")
  expect(go(mk({ run = true })) == 0, "Auto Roll is rolling: left alone")
  local W = mk({}) W.T.feed.limPause = true expect(go(W) == 0, "a Limited is on its way: waits")
  local B = mk({}) B.SAB.S.busy = true expect(go(B) == 0, "CHURN is busy")
  local O = mk({}) GENV.SAB_TEAM_SKIPFAST = false expect(go(O) == 0, "off switch") GENV.SAB_TEAM_SKIPFAST = nil
end)
S.v131_not_bought = function()
  local W = world({ pad = "CroissantButter" }) W.T.clan.inClan = true W.SAB.CFG.Targets = { croissant = true }
  for i = 1, 3 do W.T.arUnstick() CLOCK = CLOCK + 61 W.T.arUnstick() CLOCK = CLOCK + 16
    local said = table.concat(W.T.healthCheck(), ";"):find("Croissant is wanted but was not bought", 1, true) ~= nil
    expect(said == (i == 3), "said from the third on (" .. i .. ")") end
  CLOCK = CLOCK + 700 expect(not table.concat(W.T.healthCheck(), ";"):find("was not bought", 1, true), "and no longer once it is over")
end
S.v131_lane_counted = ql(function()
  local W = qlAlt({ tasks = { RQ(5, 0, "Dotonbori", "r5") } }) local st = dwStations(W):GetChildren()[9]
  GENV.SAB_TEAM_QUESTLANE_MAX = 1e6
  for i = 1, 2 do
    dwClear(st) dwPut(dwStations(W), "SushiButter", "q" .. i, { st = st }):SetAttribute("PourEnd", TIME + 100) dwTick(W, 6)
    dwClear(st) dwPut(dwStations(W), "SpicyButter", "x" .. i, { st = st }) dwTick(W, 6)
    W.tasks = { RQ(5, i, "Dotonbori", "r5") } W.T.clan.at = -1e9 -- (the game counts it at once, before the 25 s are over)
    for _ = 1, 40 do dwTick(W, 6) end
  end
  expect(W.T.ql.bad == 0 and dwCount(W, "landed but did not count") == 0, "counted landings are no false alarm (" .. W.T.ql.bad .. ")")
  GENV.SAB_TEAM_QUESTLANE_MAX = nil
end)
S.lane_did_not_count = ql(function()
  local W = qlAlt({ tasks = { RQ(5, 0, "Dotonbori", "r5") } }) local st = dwStations(W):GetChildren()[9]
  GENV.SAB_TEAM_QUESTLANE_MAX = 1e6
  for i = 1, 2 do
    dwClear(st) dwPut(dwStations(W), "SushiButter", "q" .. i, { st = st }):SetAttribute("PourEnd", TIME + 100) dwTick(W, 6)
    dwClear(st) dwPut(dwStations(W), "SpicyButter", "x" .. i, { st = st }) for _ = 1, 40 do dwTick(W, 6) end
  end
  expect(W.T.ql.bad == 2 and W.T.ql.need == 0 and dwCount(W, "no more of them until the reset") == 1, "two that did not count: stopped for the day (" .. W.T.ql.bad .. ")")
  GENV.SAB_TEAM_QUESTLANE_MAX = nil
end)
S.lane_slots = ql(function()
  local st = stackOf(150, "CroissantButter") st.stored = {}
  st.entries[1].glaze, st.entries[2].glaze = "Golden", "Choco"
  local W = qlAlt({ stack = st }) local ws, calls = dwStations(W), {}
  W.rem:FindFirstChild("EditStack")._invoke = function(what, a)
    if what == "Store" then
      local e = table.remove(st.entries, a.index) calls[#calls + 1] = "store " .. e.name .. e.glaze
      if e.name == "CroissantButter" then st.stored[1] = { name = e.name, glaze = "", count = (st.stored[1] and st.stored[1].count or 0) + 1, index = 1 } end
      return { ok = true }
    elseif what == "Place" then
      for _ = 1, a.amount do st.entries[#st.entries + 1] = { name = a.name, glaze = "" } end
      calls[#calls + 1] = "place " .. a.name .. a.amount st.stored = {} return { ok = true, placedCount = a.amount }
    end
    return { state = st }
  end
  local s9 = ws:GetChildren()[9]
  dwClear(s9) dwPut(ws, "SushiButter", "q1", { st = s9 }):SetAttribute("PourEnd", TIME + 3600)
  local function steps(n) for _ = 1, n do freshAll() dwTick(W, 6) W.T.questSlots() end end
  steps(20) expect(#calls == 0 and #st.entries == 150, "an hour to go: the stack is untouched (" .. table.concat(calls, ";") .. ")")
  steps(math.floor((3600 - 120 - 280) / 6))
  expect(#st.entries == 149 and calls[1] == "store CroissantButter" and #calls == 1, "5 min before it lands: one plain best one makes room (" .. table.concat(calls, ";") .. ")")
  expect(W.T.full and W.T.shareAll() and W.T.dw.n == 24, "still full, still all in")
  dwClear(s9) dwPut(ws, "SpicyButter", "z1", { st = s9 }) steps(3)
  expect(#st.entries == 149, "off its station, not landed yet: the place stays open")
  st.entries[149 + 1] = { name = "SushiButter", glaze = "" } W.tasks = { RQ(2, 1) } W.T.clan.at = -1e9
  steps(20)
  local nb = 0 for _, e in ipairs(st.entries) do if e.name ~= "CroissantButter" then nb = nb + 1 end end
  expect(#st.entries == 150 and nb == 0, "counted: the stack is all best ones again, income as before (" .. #st.entries .. ", " .. nb .. ")")
  expect(st.entries[1].glaze == "Golden" and st.entries[2].glaze == "Choco", "glazed ones never moved")
  -- all glazed: skipped
  local g = stackOf(150, "CroissantButter") for _, e in ipairs(g.entries) do e.glaze = "Golden" end
  local V = qlAlt({ stack = g }) expect(V.T.ql.need == 0 and dwCount(V, "is glazed") == 1, "a stack of glazed ones: skipped")
end)
S.lane_teams = ql(function()
  local W = qlAlt() local s9 = dwStations(W):GetChildren()[9]
  dwClear(s9) dwPut(dwStations(W), "SushiButter", "q1", { st = s9 }):SetAttribute("PourEnd", TIME + 3600) dwTick(W, 6)
  W.SAB.TM._origWaxes = function() return { { id = "q1", name = "SushiButter" }, { id = "b1", name = "CroissantButter" } } end W.SAB.TM.running = { q1 = 1 }
  local L = W.SAB.TM.waxes() expect(#L == 1 and L[1].id == "b1" and W.SAB.TM.running.q1 == nil, "no glaze pets for a quest butter")
  W.T.lm.at = -1e9 expect(W.T.longWaxes() == 0, "nor the Snail")
  W.T.offTick() expect(not W.CFG.Targets.ramen and not W.CFG.Targets.sushi, "closing the laptop: nothing new is started")
end)
local GR = q("giveRare", "give", 1, 0, "Give someone a Dotonbori butter or rarer")
local G1 = q("give1", "give", 1, 0, "Hold a butter and Give it to another player")
S.lane_gift_two_quests = ql(function()
  local W = qlAlt({ tasks = { GR }, pad = "SushiButter" })
  expect(W.CFG.Targets.sushi and W.CFG.Targets.ramen and not W.CFG.Targets.applepie and not W.CFG.Targets.croissant or not W.CFG.WaxOk.croissant, "give a rare one: picked up when it comes by")
  status("Lightning_God121", "qwant=ramen,sushi\nrfree=1\ndwroom=0") status("FlamedYou2", "qwant=\nrfree=3\ndwroom=3")
  dwTick(W, 6) expect(not W.CFG.Targets.onigiritest and W.CFG.Targets.sushi, "only what somebody's quest needs")
  SPAWNED = {} W.T.padFlow() pump(W)
  expect(W.givenTo and W.givenTo[1] == "Lightning_God121:SushiButter", "bought and given to the one that needs it (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  expect(dwCount(W, "counts for its rare quest too") == 1 and W.SAB.S.running == true, "both quests, CHURN runs on")
  freshAll() dwTick(W, 6) expect(not W.CFG.Targets.sushi, "2 min until the next trip: nothing picked up")
  hand(W, "SushiButter") expect(W.T.qlGiftTo("SushiButter") == nil, "nor given")
end)
S.lane_gift_any = ql(function()
  local W = qlAlt({ tasks = { GR, RQ(1) } })
  hand(W, "SushiButter") expect(W.T.qlGiftTo("SushiButter") == nil and W.CFG.WaxOk.sushi, "its own quest first when nobody else needs one")
  local V = qlAlt({ tasks = { GR } })
  local s = V.T.qlGiftTo("SushiButter") expect(s and s.role == "alt", "nobody needs it: to an alt that sells it (the quest counts)")
  expect(V.T.qlGiftTo("ApplePieButter") == nil and V.T.qlGiftTo("PecanPieButter") == nil and V.T.qlGiftTo("CroissantButter") == nil, "never a lesser one, a Limited or a best one")
  hand(V, "SushiButter") V.givenTo = nil V.T.feed.wait = { FlamedYou2 = 1e9, Lightning_God121 = 1e9 } dwTick(V, 6) dwTick(V, 21)
  expect(not V.CFG.Targets.sushi, "nobody can take it for 20 s: sold, no hand is blocked")
end)
S.lane_gift_legendary = ql(function()
  local W = qlAlt({ tasks = { G1 } })
  expect(W.T.qlGiftTo("SpicyButter") == nil, "no station free anywhere: placed here as ever")
  status("FlamedYou2", "rfree=1\ndwroom=1\nqwant=")
  hand(W, "SpicyButter") pump(W)
  expect(W.givenTo and W.givenTo[1] == "FlamedYou2:SpicyButter", "a Legendary to an alt that waxes it for the Derby (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  local T3 = q("giveTo3", "giveTo", 3, 1, "Give butters to 3 different players")
  local V = qlAlt({ tasks = { T3 } }) V.T.g.given.FlamedYou2 = V.T.clan.resetsAt
  status("FlamedYou2", "rfree=2\ndwroom=2") expect(V.T.qlGiftTo("SpicyButter") == nil, "3 different players: not the same one again")
  status("Lightning_God121", "rfree=1\ndwroom=1") V.T.peerCache = nil expect((V.T.qlGiftTo("SpicyButter") or {}).name == "Lightning_God121", "the next one")
  FS["SAB/team_giveto_Lightning_God121.txt"] = "FlamedYou2 " .. TIME hand(V, "SpicyButter") pump(V)
  expect(not V.givenTo and V.T.ql.trip == 0 and V.SAB.S.running == true, "somebody else is on the way there: no trip, no pause")
end)
S.lane_gift_main = ql(function()
  local room = { { name = "PINKYSAYSG", free = 0, fill = 150 }, { name = "FlamedYou2", free = 0, fill = 150 } }
  local function mk(o) o.me, o.role, o.peers = "o_oFlame3", "main", room local W = qlAlt(o)
    W.mt = function(s) CLOCK = CLOCK + (s or 0) TIME = TIME + (s or 0) freshAll() W.T.mainTick() W.T.derbyWax(W.CFG, W.me:GetAttribute("SquishyEquipped")) end W.mt() W.mt(6) return W end
  local W = mk({ tasks = { GR } })
  status("PINKYSAYSG", "qwant=sushi\nrfree=0\ndwroom=0") W.mt(4)
  expect(W.CFG.Targets.sushi and not W.CFG.Targets.ramen and not (W.CFG.WaxOk or {}).sushi and W.CFG.Targets.croissant, "the main picks one up for the alt that needs it, beside its best ones")
  W.mt(4) expect(W.CFG.Targets.sushi and W.SAB.S.running, "and rolls on")
  hand(W, "SushiButter") pump(W)
  expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:SushiButter" and W.SAB.S.running == true, "handed over at once (" .. tostring(W.givenTo and W.givenTo[1]) .. ")")
  W.mt(4) expect(not W.CFG.Targets.sushi, "one trip, then back to its own work")
  -- a glaze about to land comes first; a best butter is never a gift
  local V = mk({ tasks = { G1, GR } }) status("PINKYSAYSG", "qwant=sushi,croissant\nrfree=2\ndwroom=2") V.T.peerCache = nil
  V.SAB.TM.glazeSoon = function() return true end hand(V, "SushiButter") pump(V) expect(not V.givenTo, "while its glaze team is on: no trip")
  V.SAB.TM.glazeSoon = function() return false end V.SAB.TM.waxes = function() return { { id = "b", ends = TIME + 8, name = "CroissantButter" } } end
  expect(V.T.qlGiftTo("SushiButter") == nil, "nor 8 s before one lands") V.SAB.TM.waxes = nil
  expect(V.T.qlGiftTo("CroissantButter") == nil, "a best butter stays") expect((V.T.qlGiftTo("SushiButter") or {}).name == "PINKYSAYSG", "calm: goes")
  hand(V, nil) V.tasks = {} V.T.clan.at = -1e9 V.mt(6) expect(not V.CFG.Targets.sushi and V.T.qlGiftTo("SpicyButter") == nil, "no quest: nothing given")
end)
S.lane_gift_main_pad = ql(function()
  local room = { { name = "PINKYSAYSG", free = 0, fill = 150 } }
  local W = qlAlt({ me = "o_oFlame3", role = "main", peers = room, tasks = { GR }, pad = "SushiButter" })
  local ws = dwStations(W) for i = 1, 24 do dwPut(ws, "CroissantButter", "m" .. i):SetAttribute("PourEnd", TIME + 9000) end
  local function mt() CLOCK, TIME = CLOCK + 4, TIME + 4 freshAll() W.T.mainTick() W.T.derbyWax(W.CFG, W.me:GetAttribute("SquishyEquipped")) end
  status("PINKYSAYSG", "qwant=sushi\nrfree=1\ndwroom=0") mt() mt()
  W.T.padFlow() expect(W.givenTo and W.givenTo[1] == "PINKYSAYSG:SushiButter" and W.SAB.S.running == true, "every station of the main busy: off the pad and handed over")
  -- a best butter of a giver goes to the main's empty station, not to an alt that is short of them
  local A = qlAlt({ tasks = { G1 }, peers = { { name = "o_oFlame3", role = "main", free = 3, fill = 150 }, { name = "FlamedYou2", free = 4, fill = 20 } } })
  hand(A, "CroissantButter") pump(A)
  expect(A.givenTo and A.givenTo[1] == "o_oFlame3:CroissantButter", "a best butter: to the main's empty station (" .. tostring(A.givenTo and A.givenTo[1]) .. ")")
end)
S.lane_status = ql(function()
  local W = qlAlt({ free = 2, tasks = { RQ(1) } }) W.T.writeMe()
  local b = FS["SAB/team/PINKYSAYSG.txt"]
  expect(b:find("\nqwant=[^\n]*sushi") and b:find("\nrfree=2") and b:find("\ndwroom=2"), "the others see what is needed")
  hand(W, "SushiButter") W.T.writeMe() expect(FS["SAB/team/PINKYSAYSG.txt"]:find("\nqwant=\n"), "the last one is in hand: no gift needed")
end)
-- a whole day: 24 stations, a roll every 2 s, CHURN's buy and place, the server's stack and quest count
local function laneDay(on, tasks, secs)
  math.randomseed(7)
  local st = stackOf(150, "CroissantButter") st.stored = {}
  local W = qlAlt({ stack = st, tasks = tasks, resets = 1795713000 + 16 * 3600 }) GENV.SAB_TEAM_QUESTLANE = on
  local INCOME = { CroissantButter = 48, OnigiriTestButter = 0.5, SushiButter = 0.4, RamenButter = 0.3, SpicyButter = 0 }
  local ws, rolled = dwStations(W):GetChildren(), W.SAB.S.plot:FindFirstChild("RolledSquishy")
  local out = { leg = 0, quest = 0, idle = 0, rolls = 0, lost = 0, gifts = 0, low = 0 }
  W.rem:FindFirstChild("EditStack")._invoke = function(what, a)
    if what == "Store" then
      local e = table.remove(st.entries, a.index)
      local x for _, s in ipairs(st.stored) do if s.name == e.name then x = s end end
      if x then x.count = x.count + 1 else st.stored[#st.stored + 1] = { name = e.name, glaze = "", count = 1, index = #st.stored + 1 } end
      return { ok = true }
    elseif what == "Place" then
      for _, s in ipairs(st.stored) do if s.name == a.name then s.count = s.count - a.amount end end
      for i = #st.stored, 1, -1 do if st.stored[i].count <= 0 then table.remove(st.stored, i) end end
      for i, s in ipairs(st.stored) do s.index = i end
      for _ = 1, a.amount do st.entries[#st.entries + 1] = { name = a.name, glaze = "" } end
      return { ok = true, placedCount = a.amount }
    end
    return { state = st }
  end
  local function land(n)
    local ok = #st.entries < 150
    if not ok then
      local lo for i, e in ipairs(st.entries) do if not lo or INCOME[e.name] < INCOME[st.entries[lo].name] then lo = i end end
      if INCOME[n] >= INCOME[st.entries[lo].name] then ok = true table.remove(st.entries, lo) end
    end
    if ok then st.entries[#st.entries + 1] = { name = n, glaze = "" } end
    if n ~= "SpicyButter" then if ok then for _, t in ipairs(W.tasks) do t.progress = math.min(t.goal, t.progress + 1) t.done = t.progress >= t.goal end else out.lost = out.lost + 1 end end
  end
  local id, landing, D = 100, {}, { SpicyButter = 480, SushiButter = 9000, RamenButter = 9000, OnigiriTestButter = 9600, CroissantButter = 10400 }
  for i, s in ipairs(ws) do s:SetAttribute("PourEnd", TIME + i * 20) end
  local nextTick = 0
  for t = 1, secs do
    WAITS = 0 CLOCK, TIME = CLOCK + 1, TIME + 1
    for i = #landing, 1, -1 do if TIME >= landing[i].at then land(landing[i].n) table.remove(landing, i) end end
    local free
    for _, s in ipairs(ws) do
      if s:GetAttribute("HasSquishy") and TIME >= s:GetAttribute("PourEnd") then
        local n = W.T.waxName(s) landing[#landing + 1] = { at = TIME + 3, n = n }
        if n == "SpicyButter" then out.leg = out.leg + 1 else out.quest = out.quest + 1 end
        dwClear(s)
      end
      if not s:GetAttribute("HasSquishy") then free = s out.idle = out.idle + 1 end
    end
    local h = W.me:GetAttribute("SquishyEquipped")
    if h then
      local k = h:lower():gsub("butter$", "")
      if not W.CFG.Targets[k] then hand(W, nil) out.sold = (out.sold or 0) + 1
      elseif free and W.CFG.WaxOk[k] then
        id = id + 1 dwPut(free.Parent or ws[1].Parent, h, "p" .. id, { st = free }):SetAttribute("PourEnd", TIME + D[h]) hand(W, nil)
      end
    else
      local p = rolled:GetChildren()[1] local n = p and p._props.Name
      if n and W.CFG.Targets[(n:lower():gsub("butter$", ""))] and free then hand(W, n) rolled._kids = {}
      elseif t >= nextTick - 100 and t % 2 == 0 and not W.T.rollWanted() then
        local r = math.random() rolled._kids = {} out.rolls = out.rolls + 1
        new("Model", r < 0.25 and "SpicyButter" or r < 0.27 and "SushiButter" or r < 0.28 and "OnigiriTestButter" or r < 0.285 and "CroissantButter" or "CakeButter", rolled)
      end
    end
    if t % 6 == 0 then freshAll() W.T.altTick() W.T.questSlots() W.T.heldUnstick() W.T.padFlow() end
    local nb = 0 if t % 60 == 0 then for _, e in ipairs(st.entries) do if e.name ~= "CroissantButter" then nb = nb + 1 end end nb = nb + 150 - #st.entries out.low = out.low + nb end
  end
  GENV.SAB_TEAM_QUESTLANE = nil
  out.stack = 0 for _, e in ipairs(st.entries) do if e.name == "CroissantButter" then out.stack = out.stack + 1 end end
  out.W = W
  return out
end
S.lane_day = ql(function()
  local secs = 6 * 3600
  local a = laneDay(false, { RQ(2) }, secs)
  local t = { RQ(2) } local b = laneDay(nil, t, secs)
  print(("  day, lane off: %d Legendaries, idle %d station-s, %d rolls | on: %d Legendaries, %d quest butters, idle %d, %d rolls, lost %d, stack %d, places open %d min"):format(a.leg, a.idle, a.rolls, b.leg, b.quest, b.idle, b.rolls, b.lost, b.stack, b.low))
  expect(a.quest == 0 and t[1].done and b.quest == 2 and b.lost == 0, "exactly two quest butters, both counted (" .. b.quest .. ", " .. b.lost .. ")")
  expect(b.stack == 150, "the stack is full of the best again (" .. b.stack .. ")")
  local lane = 2 * 9000 / 480
  expect(a.leg - b.leg <= lane * 1.15 + 4, "it costs those two stations and nothing else (" .. a.leg - b.leg .. " Legendaries, " .. lane .. " expected)")
  expect(b.idle <= a.idle * 1.1 + 60 and b.rolls >= a.rolls * 0.97, "no idle station, no stopped rolls (" .. b.idle .. "/" .. a.idle .. ", " .. b.rolls .. "/" .. a.rolls .. ")")
  expect(b.low <= 25, "places on the stack open for minutes only (" .. b.low .. ")")
end)


S.v127_unattached = function()
  local W, T = reW("o_oFlame3")
  local now = os.time()
  T.closerOn = function() return true end T.isLead = function() return W.lead ~= false end T.offlineOn = function() return W.off == true end
  local function look(age, state) FS["SAB/closer/look.txt"] = ("pid=11 acct=o_oFlame3 age=9000 window=yes udp=7 state=ok ours=yes alive_age=3\npid=22 acct=- age=%d window=yes udp=7 tcp=9 state=%s ours=yes alive_age=-\npid=33 acct=- age=9000 window=yes udp=7 state=none ours=no alive_age=-\n"):format(age, state or "none") end
  FS["SAB/closer/alive_11.txt"] = ("pid=11\nacct=o_oFlame3\nt=%d\nstate=ok"):format(now)
  local function go() local n = 0 for _ = 1, 4 do CLOCK = CLOCK + 11 n = n + T.unattachedStep() end return n end
  look(100) expect(go() == 0, "a young window is left alone")
  look(200) FS["SAB/closer/boot_22.txt"] = ("pid=22\nt=%d"):format(now - 190)
  expect(go() == 0, "attached and still loading: it gets 5 min")
  look(400) W.off = true expect(go() == 0, "not while the laptop is being closed") W.off = false
  W.lead = false expect(go() == 0, "only one account asks") W.lead = true
  expect(go() == 1 and FS["SAB/closer/close_22.txt"]:find("did not start", 1, true), "5 min without the farm: closed")
  FS["SAB/closer/close_22.txt"], FS["SAB/closer/boot_22.txt"], T.rc.uaSeen = nil, nil, {}
  look(200) expect(go() == 1 and FS["SAB/closer/close_22.txt"]:find("did not attach", 1, true), "never attached: closed after 2.5 min")
  expect(FS["SAB/closer/close_33.txt"] == nil, "a Roblox that Real did not start is never touched")
  FS["SAB/closer/close_22.txt"], T.rc.uaSeen = nil, {}
  FS["SAB/closer/unattached.txt"] = ("%d,%d,%d,%d"):format(now, now, now, now)
  expect(go() == 0, "four in half an hour: waits")
  FS["SAB/closer/unattached.txt"], T.rc.uaSeen = nil, {}
  for i, n in ipairs(T.ACCOUNTS) do FS["SAB/closer/alive_" .. (100 + i) .. ".txt"] = ("pid=%d\nacct=%s\nt=%d\nstate=ok"):format(100 + i, n, now) end
  expect(go() == 0, "all six are here: nothing is closed")
end
S.v127_retick = dw(function()
  local W = dwAlt({ me = "PINKYSAYSG", busy = 23 }) local T = W.T
  T.dw.share, T.dw.on, T.dw.want, T.dw.n = true, true, true, 24
  T.derbyWaxLive = function() return 23 end T.qlLive = function() return 0 end T.derbyWaxRoom = function(l) return l < 24 end
  for k in pairs(T.derbyWaxKeys()) do W.CFG.Targets[k] = nil end
  expect(T.dwRetick() == true and dwTargets(W), "a station came free: the Legendaries are wanted again at once")
  for k in pairs(T.derbyWaxKeys()) do W.CFG.Targets[k] = nil end
  T.derbyWaxLive = function() return 24 end
  expect(T.dwRetick() == false and not dwTargets(W), "all busy: they stay off")
end)

S.v128_flicker = ql(function()
  local W = qlAlt({ tasks = { RQ(5, 0, "Dotonbori", "r5") } }) GENV.SAB_TEAM_QLSLOTS = nil
  local st = dwStations(W):GetChildren()[9]
  dwClear(st) dwPut(dwStations(W), "SushiButter", "q1", { st = st }):SetAttribute("PourEnd", TIME + 200) dwTick(W, 6) dwTick(W, 6)
  local spent, need = W.T.ql.spent, W.T.ql.need
  expect(spent > 0, "one waxes and is paid for (" .. spent .. ")")
  expect(W.T.qlSlots() == 0, "no place on the stack is needed for it")
  for _ = 1, 5 do
    dwClear(st) dwTick(W, 6) expect(W.T.ql.need <= need, "gone for a moment: no other one is taken for it")
    dwPut(dwStations(W), "SushiButter", "q1", { st = st }):SetAttribute("PourEnd", TIME + 200) dwTick(W, 6)
  end
  expect(W.T.ql.spent == spent and W.T.ql.bad == 0, "a station that reads empty for a moment costs nothing and is no landing (" .. W.T.ql.spent .. "/" .. W.T.ql.bad .. ")")
end)

-- run
local names = {}
for k in pairs(S) do names[#names + 1] = k end
table.sort(names)
for _, n in ipairs(names) do
  if not only or only == n then
    local p0, f0 = R.pass, R.fail
    OLD_EXOTIC = nil
    local ok, err = pcall(S[n])
    OLD_EXOTIC = nil
    if not ok then R.fail = R.fail + 1 print("  ERROR in " .. n .. ": " .. tostring(err)) end
    print(("== %s: %d passed, %d failed"):format(n, R.pass - p0, R.fail - f0))
  end
end
print(("TEAM TOTAL: %d passed, %d failed"):format(R.pass, R.fail))
