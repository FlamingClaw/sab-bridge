if not os.getenv("NOICON") then Font = { new = function(p, w) return { Family = p, Weight = w } end } end
local OUT, MODE, TEAM = ...
local PETS = {
 { "Snail", "Exotic", "Waxes over an hour dry 20% faster" }, { "Triceratops", "Exotic", "20% of waxes start half done, guild too" }, { "Eagle", "Exotic", "Double chance of the rarest butter" },
 { "Elephant", "Exotic", "Wax dries 20% faster, guild too" }, { "Unicorn", "Mythic", "5% more chance of a glaze" }, { "Swan", "Mythic", "20% more money, guild too" }, { "Kitsune", "Mythic", "2 extra butters per pull" },
 { "PolarBear", "Legendary", "Wax dries 15% faster" }, { "Capybara", "Epic", "20% more money" }, { "Goat", "Epic", "New waxes start 15% done" }, { "Koala", "Rare", "Stirs every wax for 20 seconds, every 2 minutes" }, { "Frog", "Common", "Butters cost 3% less" } }
for _, p in ipairs(PETS) do if not PET_INFO.Pets[p[1]] then PET_INFO.Pets[p[1]] = { displayName = p[1], rarity = p[2], price = 1e14, boost = { kind = "socialIncome", value = 0.2 } } table.insert(PET_INFO.Order, p[1]) end end
for i = 1, 18 do local n = "Extra" .. i PET_INFO.Pets[n] = { displayName = "Sample Pet " .. i, rarity = ({ "Common", "Rare", "Epic", "Legendary", "Mythic", "Exotic" })[i % 6 + 1], price = 1000 * i, boost = { kind = "income", value = 0.01 } } table.insert(PET_INFO.Order, n) end
local D = {} for _, p in ipairs(PETS) do D[p[1]] = p[3] end
PET_INFO.describe = function(n) return D[n] or "5% more money while you are away" end
local vp = ({ pc = { 1280, 811 }, compact = { 1280, 811 }, large = { 1280, 811 }, phone = { 742, 360 } })[MODE]
local pets = {}
local function own(n, v, k) for i = 1, k do pets[#pets + 1] = { id = tostring(#pets + 1), name = n, variant = v, gender = "M", ageSeconds = 0 } end end
own("Snail", "Huge", 3) own("Triceratops", "Huge", 1) own("Eagle", "Huge", 2) own("Unicorn", "Huge", 3) own("Swan", "Huge", 1) own("Kitsune", "Huge", 1) own("Capybara", "Huge", 2) own("Goat", "Huge", 2) own("Elephant", "", 5) own("Koala", "Big", 2)
FS = {}
for _, n in ipairs({ "Snack Run", "Sleepover", "Cat Cafe", "Carnival" }) do end
local W, SAB = setup({ index = {}, vpx = vp[1], vpy = vp[2], cash = 2.334e31, crateTick = false })
W.player.Name = "trashgame6o9"
setupPets(W, { pets = pets, maxOwned = 100, slots = 3, teams = { { name = "farm", pets = { "1", "5" } }, { name = "full", pets = { "3" } }, { name = "glaze", pets = { "7" } } }, equipped = { "1", "5" }, teamAttrs = {} })
sim(1)
local U, S, CFG = SAB.U, SAB.S, SAB.CFG
if MODE == "compact" then S.winSize = "Compact" elseif MODE == "large" then S.winSize = "Large" end
for k, v in pairs({ Teams = true, AutoBuild = true, TeamNormal = "farm", TeamFull = "full", TeamGlaze = "glaze", TeamWax = "wax", PetBuy = true, PetWish = true, Every = 120, Help = true, HelpGuild = true, AutoIndex = true, Lite = true, Calm = true,
  FpsCap = 15, MemLimit = 1600, HideBases = true, HideMine = true, Ghost = true, Campfire = false, Rejoin = false, HideHud = true, AutoStart = true }) do CFG[k] = v end
CFG.CrateTicks = { sugarrushcrate = true }
CFG.Pets = { Elephant = { b = true, g = true, w = true }, Unicorn = { f = -1 }, Koala = { b = true } }
CFG.Targets = { applepie = true, breakfast = true, cookie = true, dubai = true, tiramisu = true }
S.config, S.autoload = "acct_trashgame6o9", "acct_trashgame6o9"
W.player:SetAttribute("IncomePerSecond", 5.52e26)
for i = 1, math.min(#W.stations, 16) do runWax(W, i, 3480 + i * 90, i <= 5 and "ApplePieButter" or (i <= 14 and "CookieButter" or "ChurroButter")) end
if TEAM then
  local T = { alive = true, BEST = "applepie", BESTNAME = "ApplePieButter", fill = { at = 0, best = 82, cap = 150 }, rates = { dph = 10920, text = "24h: income x8.83, +45 best (+25 glazed), guild XP 1756/h" },
    clan = { inClan = true, n = 6, done = 6, derbyMine = 132455, derby = { standings = { { s = 9e5, id = "a" }, { s = 813000, me = true }, { s = 4e5, id = "b" } } } }, pass = { live = true, rank = 20 }, dm = { on = false }, campSkip = function() return true end,
    isDerbyWax = function(n) return n:find("Cookie") ~= nil end, hk = { saveAt = 1e9 }, role = "alt" }
  T.managedUI = function(u)
    for n, r in pairs({ rejT = "Kept off, it would land in a public server.", pfFps = "The team keeps this at 15.", pfMem = "Kept at 1600: helping pauses at 90% of it.", ghostT = "The team keeps you hidden.", helpGT = "The team answers every call.", shT = "The team always catches it.",
      campT = "The team decides who sits there, and when.", ixT = "The team switches this as it is needed.", bestT = "The team picks the butters on this account.", pfHud = "The team keeps them hidden on this account.", arT = "No Auto Roll pass here, the team pulls the lever." }) do u.managed(n, r) end end
  local view = dofile("/tmp/uibuild/view_" .. (os.getenv("VIEWROLE") or "alt") .. ".lua")
  T.paint = function() if U.alt.Visible and U.altPaint then U.altPaint(view) end end
  GENV.SAB_TEAM = T
end
for _, d in ipairs(U.who:GetChildren()) do if rawget(d, "_p").Text == "o_oFlame3" then d.Text = "trashgame6o9" end end
S.bought, S.placed, S.sold, S.collected, S.rolls, S.gifts = 98, 98, 0, 12, 705, 1
sim(2)
SAB.PF.fps, SAB.PF.mem, SAB.PF.memPeak, SAB.PF.memReal = 15, 239, 768, 2458
local logs = { "15:32:08 HELPED PremiumCurry's wax (station 17)", "15:32:07 Snack Run Crate is waiting on your stand", "15:32:05 HELPED PINKYSAYSG's wax (station 9)", "15:32:05 WAXED Blossom Butter #98 at 22 via prompt", "15:32:03 BOUGHT Blossom Butter via pad" }
local function val(v)
  if type(v) == "string" then return '"' .. v:gsub('[\\"]', "\\%0"):gsub("\n", "\\n") .. '"' end
  if type(v) == "number" or type(v) == "boolean" then return tostring(v) end
  if type(v) == "table" then
    if rawget(v, "R") then return ("[%d,%d,%d]"):format(math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5)) end
    if rawget(v, "Family") then return ('{"weight":"%s"}'):format(tostring(v.Weight)) end
    if type(rawget(v, "X")) == "table" then return ("[%g,%g,%g,%g]"):format(v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset) end
    if rawget(v, "Scale") then return ("[%g,%g]"):format(v.Scale, v.Offset) end
    if rawget(v, "X") then return ("[%g,%g]"):format(v.X, v.Y) end
  end
  return nil
end
local function ser(o)
  local t = {}
  for k, v in pairs(rawget(o, "_p")) do local s = val(v) if s and k ~= "Name" then t[#t + 1] = ('"%s":%s'):format(k, s) end end
  local kids = {}
  for i, c in ipairs(o:GetChildren()) do kids[i] = ser(c) end
  return ('{"c":"%s","n":"%s","p":{%s},"k":[%s]}'):format(o.ClassName, SAB.U.nameOf[o] or rawget(o, "_p").Name, table.concat(t, ","), table.concat(kids, ","))
end
local pg = W.player.PlayerGui
local function count() return #pg.SABFarmGui:GetDescendants() + #pg.SABToggle:GetDescendants() end
local function snap(name)
  local f = io.open(OUT .. "/" .. name .. ".json", "w")
  f:write(('{"vw":%d,"vh":%d,"count":%d,"guis":[%s,%s]}'):format(vp[1], vp[2], count(), ser(pg.SABFarmGui), ser(pg.SABToggle)))
  f:close()
  print(name, count())
end
if S.winSize ~= "Normal" then U.restyle() end
local function paint()
  S.busy, S.busyText, S.running, S.capHit = true, "pulling the lever for a quest...", true, false
  SAB.HX.msg, SAB.QX.msg, SAB.CF.msg, SAB.IX.msg = "helped 265 waxes here | none to help right now", "all quests done for today", "no campfire now (weather events)", "index: complete"
  SAB.QX.events = { { st = { quests = { { done = true }, { done = true }, { done = true } } } } }
  S.lastCollect = (_G.tick or os.clock)() - 54
  U.paintNow()
end

local pages = { home = "tabFarm", accounts = "tabAlt", farm = "tabRun", butters = "tabBut", crates = "tabCrt", pets = "tabPet", teams = "tabTeam", server = "tabSrv", events = "tabAdm", settings = "tabSet" }
for _, k in ipairs({ "accounts", "farm", "butters", "crates", "pets", "teams", "server", "events", "settings", "home" }) do
  click(U[pages[k]])
  if k == "pets" then pcall(SAB.FU.dream) SAB.PX.liveAt, SAB.PX.liveFull = 0, 0 end
  paint()
  if k == "home" and U.lit.home then local out = {} for i, l in ipairs(logs) do out[i] = { U.sayLog(l) } end U.lit.home.log(out) end
  snap(k)
end
if MODE == "pc" then
  click(U.tabSet) paint()
  U.set.CanvasPosition = Vector2.new(0, 560) -- (the places Roblox would measure: content rows, see preview.py "cfgName at")
  local at = tonumber(os.getenv("CFGY") or "0")
  rawget(U.body, "_p").AbsolutePosition, rawget(U.body, "_p").AbsoluteSize = Vector3.new(260, 135, 0), Vector3.new(760, 540, 0)
  rawget(U.cfgName, "_p").AbsolutePosition, rawget(U.cfgName, "_p").AbsoluteSize = Vector3.new(tonumber(os.getenv("CFGX") or "0"), at, 0), Vector3.new(190, 36, 0)
  U.menu(U.cfgName, { "acct_trashgame6o9", "main_dotonbori", "night" }, 1, function() end) snap("menu")
  U.menuOff() U.toast("PINKYSAYSG: holding Strawberry Shortcake for 6 min although a station is free; memory 1500 of 1600 MB: rejoin it when you can", "warn") snap("toast")
  click(U.tabFarm) paint() click(U.minB) paint() snap("mini")
  click(U.miniO) click(U.xB) paint() snap("hidden") click(U.tgBtn)
  S.busy, S.running = false, false U.paintNow() snap("home-stopped")
end
for _, l in ipairs(SAB.logAll) do if l:find("ERR") or l:find("UI") then print(l) end end
for _, e in ipairs(THREAD_ERRORS or {}) do print("TE", e) end
print("uiErrs", S.uiErrs)
os.exit(0)
