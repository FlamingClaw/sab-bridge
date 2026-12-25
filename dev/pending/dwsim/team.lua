--[[ SAB team v1: several accounts on one PC working together (loaded by altboot after CHURN).
  Shared state: every account writes SAB/team/<Name>.txt in the executor workspace (one folder for
  every Roblox window on this PC) and reads the others'.
  MAIN (o_oFlame3): stays at the campfire. When an alt has a free wax station (and >= 3 stations,
    which the game asks for Dotonbori butters), it stands up so its crate opens and Auto Roll rolls,
    keeps any Dotonbori/Picnic butter it gets, and walks it over to that alt (the game's Give prompt).
  ALTS: keep + wax what they pull only while a quest needs waxing/buying, otherwise sell so the
    lever keeps going; never sell a good butter (a gift); leave the campfire while a gift waits for
    a station or a quest is open, sit again afterwards.
]]
local G = getgenv()
if G.SAB_TEAM and G.SAB_TEAM.stop then pcall(G.SAB_TEAM.stop) end
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local MAIN = "o_oFlame3"
local DIR = "SAB/team"
local T = { alive = true, me = LP.Name, role = LP.Name == MAIN and "main" or "alt", gifts = 0, log = {}, version = 109 }
G.SAB_TEAM = T
function T.stop() T.alive = false end
T.conns = {}
G.SAB_ALT_LOOP = (G.SAB_ALT_LOOP or 0) + 1 -- retire the older live alt rule (its loop checks this)
local function note(s)
  local line = os.date("%H:%M:%S ") .. s
  T.log[#T.log + 1] = line
  if #T.log > 80 then table.remove(T.log, 1) end
  if tostring(s):lower():find(" error", 1, true) then -- (for T.healthCheck)
    T.errs = T.errs or {}
    T.errs[#T.errs + 1] = os.clock()
    if #T.errs > 40 then table.remove(T.errs, 1) end
    T.errLast = tostring(s)
  end
  local SAB = G.SAB
  if SAB and type(SAB.logAll) == "table" then
    SAB.logAll[#SAB.logAll + 1] = line
    while #SAB.logAll > 150 do table.remove(SAB.logAll, 1) end -- (CHURN trims only on its own lines)
  end
end
T.note = note

local SI = require(RS.Modules.SquishyInfo)
local function key(n) return (tostring(n):lower():gsub("butter$", "")) end
-- (the Nov 28 update renamed Dotonbori to Night Market - Sushi, Ramen, ... - and added Bakery above it)
local GOOD_RAR = { Bakery = true, ["Night Market"] = true, Dotonbori = true, Picnic = true }
local ALL, GOOD = {}, {}
local FULLNAME = {} -- (v62) key -> SquishyInfo name
for n, v in pairs(SI) do
  if type(v) == "table" and v.rarity ~= "Limited" then
    ALL[key(n)] = true
    FULLNAME[key(n)] = n
    if GOOD_RAR[v.rarity] then GOOD[key(n)] = true end
  end
end
T.GOOD = GOOD
local function isGood(n) return n ~= nil and GOOD[key(n)] == true end
-- Sushi focus (the user, Nov 26: alts should build a base of Sushi like the main's). A wax station is
-- the scarce thing and every Dotonbori butter waxes the same 6 h: a Sushi earns 2x a Ramen, 4x a Soup
-- Dumpling, 8x a Lychee, 16x a Starfruit and 50x an Apple Pie. So an alt waxes a Sushi always, a butter
-- earning at least a quarter of one only with more than RES_HI stations free, at least a sixteenth only
-- with more than RES_LO free, and anything less never (Picnic is sold) - the index (once each) and the
-- quests aside. RES_HI stations stay free for the Sushis the main brings.
local INC, TOPINC = {}, 0
for n, v in pairs(SI) do
  if type(v) == "table" and GOOD_RAR[v.rarity] and tonumber(v.income) then
    INC[key(n)] = tonumber(v.income)
    TOPINC = math.max(TOPINC, tonumber(v.income))
  end
end
-- the top butters: a Sushi and every butter earning at least as much (the Bakery ones, Nov 28 update:
-- a Strawberry Croissant 3x a Sushi up to a Blueberry Pie 50x) - kept, never sold, always waxed;
-- the rest is weighed against a Sushi as before
local SUSHIINC = INC.sushi or TOPINC
-- BEST ONLY (the user, Nov 28): only the best butter there is (Blueberry Pie, 50x a Sushi) is rolled
-- for, kept, waxed and given, on every account and for every quest - the index aside (each butter
-- waxed once) and the Limiteds (to the main). getgenv().SAB_TEAM_BESTONLY = false: the old rules.
T.bestOnly = G.SAB_TEAM_BESTONLY ~= false
-- (v46, Dec 5: a new rarity comes with the next update - the best is worked out from the game's own
-- tables at every load: the highest-earning butter Auto Roll can stop on, so an event / crate-only /
-- Limited butter never becomes the target and Blueberry Pie is never rolled away for it)
local ARR
pcall(function() local m = require(RS.Modules.AutoRollRules) if type(m) == "table" then ARR = m end end)
T.ARR = ARR
local ROLLABLE = ARR and type(ARR.tierOf) == "table" and next(ARR.tierOf) ~= nil and ARR.tierOf or nil
local BEST, BESTINC, BESTNAME = nil, 0, nil
-- (a tier can be in the tables before it is out: TierGate, a ReplicatedStorage switch - used for the Cat Cafe
-- on Dec 12. Until it opens it is not the best butter, or everything would be sold for one nobody can roll.)
-- Off: getgenv().SAB_TEAM_TIERGATE = false.
function T.tierOpen(rar)
  if G.SAB_TEAM_TIERGATE == false then return true end
  local m = RS.Modules:FindFirstChild("TierGate")
  local ok, open = pcall(function() return require(m).isOpen(rar) end)
  return not (m and ok and open == false)
end
for n, v in pairs(SI) do
  if type(v) == "table" and v.rarity ~= "Limited" and type(v.rarity) == "string" and tonumber(v.income) and not T.tierOpen(v.rarity) then T.gated = v.rarity
  elseif type(v) == "table" and v.rarity ~= "Limited" and not v.incomeType and not v.hiddenAfter and (not ROLLABLE or ROLLABLE[n])
    and tonumber(v.income) and tonumber(v.income) > BESTINC then BEST, BESTINC, BESTNAME = key(n), tonumber(v.income), n end
end
T.BEST, T.BESTNAME = BEST, BESTNAME
if T.bestOnly and BEST then for k in pairs(GOOD) do GOOD[k] = nil end GOOD[BEST] = true end
-- (v70, Dec 12: the Cat Cafe update - Mooncake 1.95e21/s is the best, but Fruit Pop, Guava, Panna Cotta
-- and Kiwi earn 3x-25x a Funnel Cake, the old best that fills every stack; best-only had an alt SELL a
-- grabbed Guava during the admin abuse.) Every rollable butter of the best's own rarity is kept, waxed
-- and passed on like the best (the Mooncake still first); the old tier only for the index.
-- (v91, the user Dec 14 14:20: alts "are holding kiwi butters or some other butters that aren't mooncake
-- butters ... they shouldn't be. If they picked accidentally it should get sold" - and a hand holding a
-- Kiwi cannot take a Mooncake that lands on the pad.) Now OFF by default: the best alone (index needs
-- still wax, Limiteds still go to the main); anything else in hand is sold (CHURN SellJunk).
-- getgenv().SAB_TEAM_BESTTIER = true puts the v70 tier back.
local BESTRAR = BESTNAME and type(SI[BESTNAME]) == "table" and SI[BESTNAME].rarity or nil
T.BESTRAR = BESTRAR
-- UPDATE DAY. Every Saturday at 12:00 (Edmonton) since Nov 7 brought a new tier, 50x the old one.
--  - T.tierNew: this load has a higher tier than the last one (SAB/tier_<name>.txt), for its first 48 h
--  - T.tierLocked(): it cannot be rolled yet but for its lowest butter (LuckRange "rolls|top tier"): the first
--    one has to finish waxing here
--  - T.tierSoon(): from 36 h before the update until the new tier is in, or 6 h after it came without one: what
--    is worth 50x tomorrow is kept - 2x cash potions (the bag's 24 limit still goes first), Golden Pulls, and
--    the Snowflakes for them. With the new tier in, potions wait for a full stack by their own rule.
-- Off: getgenv().SAB_TEAM_UPHOLD = false. Another time: getgenv().SAB_TEAM_UPDAY_AT = <unix time>.
T.UPDAY_AT = tonumber(G.SAB_TEAM_UPDAY_AT) or 1798308000 -- Sat Dec 26 12:00 Edmonton, then every week
T.UPDAY_BEFORE, T.UPDAY_AFTER = 36 * 3600, 6 * 3600
function T.tierSoon(now)
  if G.SAB_TEAM_UPHOLD == false then return false end
  now = now or os.time()
  local k = math.floor((now - (T.UPDAY_AT - T.UPDAY_BEFORE)) / 604800)
  local at = T.UPDAY_AT + k * 604800
  if k < 0 or now >= at + T.UPDAY_AFTER or (T.tierAt or 0) >= at - T.UPDAY_BEFORE then return false end
  return true, at
end
do
  local rank = 0
  pcall(function() rank = tonumber(ARR.rankOf(BESTRAR)) or 0 end)
  T.tierRank = rank
  local f = "SAB/tier_" .. LP.Name .. ".txt"
  local ok, txt = pcall(readfile, f)
  local r0, at0 = tostring(ok and txt or ""):match("^(%d+) (%d+)")
  r0, at0 = tonumber(r0), tonumber(at0) or 0
  if rank > 0 and r0 and rank > r0 then at0 = os.time() end
  if rank > 0 and (not r0 or rank > r0) then pcall(writefile, f, ("%d %d %s"):format(rank, at0, tostring(BESTNAME))) end
  T.tierAt = at0
  T.tierNew = at0 > 0 and os.time() - at0 < 48 * 3600
end
function T.tierLocked()
  if not T.tierNew then return false end
  local top = tonumber(tostring(LP:GetAttribute("LuckRange") or ""):match("|(%d+)"))
  return top ~= nil and top < T.tierRank
end
function T.goldHold() return T.tierSoon() or T.tierLocked() end
T.TIER = {}
if T.bestOnly and BEST and BESTRAR and G.SAB_TEAM_BESTTIER == true then
  for n, v in pairs(SI) do
    if type(v) == "table" and v.rarity == BESTRAR and not v.incomeType and not v.hiddenAfter and (not ROLLABLE or ROLLABLE[n]) then
      T.TIER[key(n)] = true
      GOOD[key(n)] = true
    end
  end
end
local TOP = {}
if T.bestOnly and BEST then TOP[BEST] = true for k in pairs(T.TIER) do TOP[k] = true end else
  TOP.sushi = true
  for k, v in pairs(INC) do if SUSHIINC > 0 and v >= SUSHIINC then TOP[k] = true end end
end
-- who gets the best butters first (the user): o_oFlame3 (its own stations, until its stack is full of
-- them) > FlamedYou2 > the others
T.PRIO = G.SAB_TEAM_PRIO or { o_oFlame3 = 0, FlamedYou2 = 1 }
local function prio(name) return tonumber(T.PRIO[name]) or 9 end
T.prio = prio
T.TOP = TOP
local function isTop(k) return k ~= nil and TOP[key(k)] == true end
T.isTop = isTop
T.RES_HI, T.RES_LO = 3, 8
local function altTakes(k, free)
  if isTop(k) then return true end
  if T.bestOnly then return false end
  local r = SUSHIINC > 0 and (INC[k] or 0) / SUSHIINC or 0
  return (r >= 0.25 and free > T.RES_HI) or (r >= 1 / 16 and free > T.RES_LO)
end
T.altTakes = altTakes
-- Limited butters (the pass's Pecan Pie, the paid Turkey): never sold anywhere, never given to an
-- alt; an alt hands them straight to the main
local LIMITED = { pecanpie = true, turkey = true } -- (known by heart too, should the catalogue not say)
for n, v in pairs(SI) do if type(v) == "table" and v.rarity == "Limited" then LIMITED[key(n)] = true end end
pcall(function() -- an event's free / paid butter (ThanksgivingConfig.freeButter = "PecanPieButter")
  for _, m in ipairs(RS.Modules:GetChildren()) do
    if m:IsA("ModuleScript") and m.Name:match("^%u%a+Config$") then
      local ok, c = pcall(require, m)
      for _, f in ipairs({ "freeButter", "paidButter" }) do
        if ok and type(c) == "table" and type(c[f]) == "string" and c[f] ~= "" then LIMITED[key(c[f])] = true end
      end
    end
  end
end)
local function isLimited(n) return n ~= nil and LIMITED[key(n)] == true end
T.LIMITED = LIMITED

---------------------------------------------------------------- my status
local function myPlot() local SAB = G.SAB return SAB and SAB.S and SAB.S.plot end
local function freeStations()
  local p = myPlot()
  local ws = p and p:FindFirstChild("WaxStations")
  -- the plot has a slot for every station the game sells; only WaxStations of them are owned
  local busy = 0
  for _, st in ipairs(ws and ws:GetChildren() or {}) do if st:GetAttribute("HasSquishy") then busy = busy + 1 end end
  local free = math.max(0, (tonumber(LP:GetAttribute("WaxStations")) or 0) - busy)
  -- (Dec 25: stations set aside for the Derby waxes do not exist for anything but those - T.derbyWax)
  local D = T.dw
  if D and (D.n or 0) > 0 and T.derbyWaxLive then return math.max(0, free - math.max(0, D.n - T.derbyWaxLive())), free end
  return free, free
end
T.freeStations = freeStations
local function humanoid() return LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") end
local function seated() local h = humanoid() return h ~= nil and h.Sit == true end
-- (v59, the user Dec 10: "when the campfire event happens, the accounts should go to it unless something
-- else that is really important is happening ... make campfire be priority ... its only for 5mins")
-- The campfire gives every camper +50% cash per camper (6 logs: all six of ours = +300% each, the
-- main's income x4). While it burns (workspace.NightSeats) T.campFirst is set and nothing of the
-- team's own stands an account up or walks it off (passing, feeding, guild quests, Derby pulls, pet
-- trades not started). The exceptions, really important: a Limited in an alt's hand (taken to the
-- main at once, its own branch) and a pet trade already under way. Off: getgenv().SAB_TEAM_CAMPFIRST = false.
T.campFirst = false
local function standUp(force)
  if T.campFirst and not force then return end
  pcall(function() RS.Remotes.LeaveSeat:FireServer() end)
  local h = humanoid()
  if h and h.Sit then h.Sit = false h.Jump = true end
end
T.pass = { at = -1e9 }
local function passState()
  if os.clock() - T.pass.at < 45 then return T.pass end
  -- (v100: this still asked the Thanksgiving pass, over since Dec 4, every 45 s on every account - the status, the
  -- ALTS tab and rank 20 knew nothing of the Christmas pass.) Off: SAB_TEAM_PASSOLD = true
  local r = RS.Remotes:FindFirstChild("ThanksgivingAction")
  local X = RS.Remotes:FindFirstChild("ChristmasPassAction")
  if X and G.SAB_TEAM_PASSOLD ~= true and os.time() < (T.xmasClaimEnd or 0) then r = X end
  local ok, st = pcall(function() return r:InvokeServer("state") end)
  local P = { at = os.clock(), live = false, open = 0, need = false }
  if ok and type(st) == "table" then
    P.live, P.rank, P.points, P.pro = st.live == true, st.rank, st.points, st.pass
    for _, q in ipairs(st.quests or {}) do
      if not q.done then
        P.open = P.open + 1
        if q.kind == "stack" or q.kind == "rare" or q.kind == "buy" then P.need = true end
      end
    end
  end
  T.pass = P
  return P
end
T.passState = passState
function T.refreshPass() T.pass.at = -1e9 return passState() end

local function writeMe()
  pcall(makefolder, "SAB") pcall(makefolder, DIR)
  if G.SAB_TEAM_HEALTH ~= false then
    local okH, errH = pcall(T.healthCheck)
    if not okH and T.hlErr ~= tostring(errH) then T.hlErr = tostring(errH) note("TEAM HEALTH failed: " .. T.hlErr) end
    pcall(T.histTick)
  end
  local P = T.pass
  local L = {
    "t=" .. os.time(), "role=" .. T.role, "job=" .. game.JobId,
    "free=" .. freeStations(), "stations=" .. tostring(LP:GetAttribute("WaxStations") or 0),
    -- (v42) this account's stack: best butters in it and waxing, against its capacity ("" = not read yet)
    "fill=" .. tostring(T.fill and T.fill.at > -1e9 and T.fill.best or ""), "fcap=" .. tostring(T.fill and T.fill.cap or 150),
    -- (v43) a rank 20 claim waits for empty hands: no butter is queued into them meanwhile
    "claimwait=" .. tostring(T.lim ~= nil and T.lim.waitAt ~= nil and os.clock() - T.lim.waitAt < 90),
    "pause=" .. tostring(T.paused == true), -- (v47) the main's wax pause for the new butters
    "holding=" .. tostring(LP:GetAttribute("SquishyEquipped") or ""),
    "seated=" .. tostring(seated()), "open=" .. tostring(P.open or 0),
    "rank=" .. tostring(P.rank or ""), "points=" .. tostring(P.points or ""),
    "boost=" .. tostring(LP:GetAttribute("FriendBoost") or 0), "gifts=" .. T.gifts,
    "mode=" .. tostring(T.mode or ""), "ready=" .. tostring(LP:GetAttribute("ThanksgivingReady") or 0),
    -- (these two are defined further down: reached through T)
    "cash=" .. tostring(T.money()), "upmax=" .. tostring(T.up.max == true),
    -- (v62: a new account fills its index with its own rolls - the main's hands stay free for the best butter)
    "want=" .. ((T.role == "alt" and not T.starter) and table.concat(T.wantIdx(), ",") or ""),
    "takes=" .. tostring(T.role == "alt" and T.takes or ""),
    "guild=" .. (T.clan.n > 0 and (T.clan.done .. "/" .. T.clan.n) or "none"),
    "gname=" .. tostring(T.clan.inClan and T.clan.name or ""),
    "gpts=" .. tostring(T.clan.points or 0),
    "gcap=" .. tostring(T.clan.inClan and type(T.clan.bank) == "table" and T.clan.bank.captain == true),
    "gid=" .. tostring(T.clan.inClan and T.clan.id or ""),
    "graw=" .. tostring(T.clan.inClan and T.clan.raw or ""),
    "plan=" .. table.concat(T.planList and T.planList() or {}, ","),
    "goal=" .. (T.goalText and T.goalText() or ""),
    "pets=" .. tostring(#((G.SAB and G.SAB.PX.data() or {}).pets or {})),
    "petMax=" .. tostring((G.SAB and G.SAB.PX.data() or {}).maxOwned or 60),
    "petScore=" .. tostring(T.petScore and T.petScore() or 0),
    "slots=" .. tostring(G.SAB and G.SAB.FU and G.SAB.FU.slots() or 3),
    "trading=" .. tostring(T.tr and T.tr.active == true),
    -- (v59, the Link tab's team card)
    "inc=" .. tostring(LP:GetAttribute("IncomePerSecond") or 0),
    "dpts=" .. tostring(T.clan.derbyMine or ""),
    "glaze=" .. tostring(T.glazeHere == true),
    -- (v81) the island of this account's own plot, for the campfire plan
    "home=" .. tostring(T.homeIsland and T.homeIsland() or ""),
    "srv=" .. tostring(T.serverKind and T.serverKind() or ""),
    -- (mission control: what the team table and the health file show of this account)
    "ver=" .. tostring(T.version), "waxing=" .. tostring(LP:GetAttribute("WaxingCount") or ""),
    "gold=" .. tostring(LP:GetAttribute("GoldenPulls") or 0), "bag=" .. tostring(T.savedCount and T.savedCount() or 0),
    "cashx=" .. tostring(LP:GetAttribute("DailyBoostEndsAt") or 0),
    "fps=" .. tostring(G.SAB and G.SAB.PF and math.floor((tonumber(G.SAB.PF.fps) or 0) + 0.5) or ""),
    "mem=" .. tostring(G.SAB and G.SAB.PF and math.floor(tonumber(G.SAB.PF.mem) or 0) or ""),
    "dph=" .. tostring(T.rates and T.rates.dph or ""), "day=" .. tostring(T.rates and T.rates.text or ""),
    "prob=" .. table.concat(T.hl and T.hl.own or {}, "; "),
    "off=" .. tostring(T.off and T.off.on and T.off.msg or ""),
    "dw=" .. tostring(T.dw and T.dw.n or 0), "dwcan=" .. tostring(T.dw and T.dw.can == true), "dwh=" .. tostring(T.dw and T.dw.helped or 0),
  }
  T.mine = L
  pcall(writefile, DIR .. "/" .. T.me .. ".txt", table.concat(L, "\n"))
end
T.writeMe = writeMe
function T.peers()
  -- (v96, Dec 24 performance review: ~54 files read, 6-9 ms, on every call and 19 calls in 24 s on the main.
  -- The writers update every 4-6 s, so one read serves a second.) Off: SAB_TEAM_PEERCACHE = false
  local pc = T.peerCache
  if pc and G.SAB_TEAM_PEERCACHE ~= false and os.clock() - pc.at < 1 then return pc.out end
  local out = {}
  local ok, fs = pcall(listfiles, DIR)
  for _, f in ipairs(ok and fs or {}) do
    local name = tostring(f):match("([^/\\]+)%.txt$")
    -- (the folder also holds trade orders and the owed list: only account names count)
    if name and name ~= T.me and not name:find("^trade_") and not name:find("^given_") and name ~= "owed"
      and not name:find("^stall_") and not name:find("^goislands_") and not name:find("^gxp_on_") and name ~= "econ" and name ~= "si_known" then
      local okr, body = pcall(readfile, DIR .. "/" .. name .. ".txt")
      -- (v59: only account status files - econ.txt, markers and the like were listed as OFFLINE accounts)
      if okr and type(body) == "string" and body:find("^t=%d+") and body:find("\nrole=%a") then
        local s = { name = name }
        for k, v in body:gmatch("(%w+)=([^\n]*)") do s[k] = tonumber(v) or v end
        s.fresh = type(s.t) == "number" and os.time() - s.t < 45 and s.job == game.JobId
        s.player = Players:FindFirstChild(name)
        -- (v100: the four retired accounts' files of Dec 13 filled the ALTS tab's 8 rows - trashgame6o9 and the
        -- totals line fell off the end. Not written for 2 days = not listed.) Off: SAB_TEAM_OLDPEERS = true
        if G.SAB_TEAM_OLDPEERS == true or s.player or type(s.t) ~= "number" or os.time() - s.t < 2 * 86400 then out[#out + 1] = s end
      end
    end
  end
  T.peerCache = { at = os.clock(), out = out }
  return out
end


---------------------------------------------------------------- upgrades (every account; cash only)
-- next wax station (6 per floor; a new floor first when the next station is on it), stack packs once
-- their floor is open, the daily reward, offline earnings. All with in-game cash: nothing here can
-- reach Robux (and CHURN drops any Robux prompt anyway).
local WaxPrices = require(RS.Modules.WaxPrices)
local PlotInfo = require(RS.Modules.PlotInfo)
local okSS, StackSlots = pcall(require, RS.Modules.StackSlots)
T.up = { at = 0, bought = 0, dailyAt = 0, offline = false, msg = "" }
local function money()
  local v = LP:FindFirstChild("MoneyValue")
  return v and tonumber(v.Value) or 0
end
local function inv(remote, ...)
  local r = RS.Remotes:FindFirstChild(remote)
  if not r then return false, "no " .. remote end
  local res = table.pack(pcall(r.InvokeServer, r, ...))
  if not res[1] then return false, tostring(res[2]) end
  if type(res[2]) == "table" then return res[2].ok ~= false, tostring(res[2].text or res[2].reason or "") end -- (v96: { ok = false } was read as a success)
  return res[2] ~= false, tostring(res[3] or res[2] or "")
end
local function upgrades()
  local U = T.up
  if os.clock() < U.at then return end
  U.at = os.clock() + 12
  local plot = myPlot()
  if not plot then return end
  local cash = money()
  local stations = tonumber(LP:GetAttribute("WaxStations")) or 0
  local floors = tonumber(plot:GetAttribute("FloorsUnlocked")) or 1
  local per = PlotInfo.stationsPerFloor or 6
  -- 1. the next station (or the floor it stands on). (v62, Dec 10: a new account had bought station 4 by
  -- hand before 3 - "BuyWax 4: You can't buy this one" for ever. The slots are bought by number; the
  -- lowest one not Unlocked is the next.)
  local n = stations + 1
  do
    local ws = plot:FindFirstChild("WaxStations")
    if ws then
      for i = 1, (PlotInfo.totalWaxStationCount or 24) do
        local st = ws:FindFirstChild(tostring(i))
        if st and st:GetAttribute("Unlocked") ~= true then n = i break end
        if i == (PlotInfo.totalWaxStationCount or 24) then n = i + 1 end
      end
    end
  end
  if n <= (PlotInfo.totalWaxStationCount or 24) then
    local needFloor = math.ceil(n / per)
    if needFloor > floors then
      local f = PlotInfo.floors[floors + 1]
      if f and cash >= f.price then
        local ok, m = inv("BuyFloor")
        note(("TEAM UP: floor %d for $%s - %s"):format(floors + 1, tostring(f.price), ok and "bought" or ("no: " .. m)))
        if ok then U.bought = U.bought + 1 end
        return
      end
      U.msg = ("saving for floor %d ($%.3g)"):format(floors + 1, f and f.price or 0)
    else
      local price = WaxPrices[n]
      if price and cash >= price then
        local ok, m = inv("BuyWax", n)
        note(("TEAM UP: wax station %d for $%.3g - %s"):format(n, price, ok and "bought" or ("no: " .. m)))
        if ok then U.bought = U.bought + 1 end
        U.at = os.clock() + 2 -- quickly on to the next one
        return
      end
      U.msg = ("saving for station %d ($%.3g)"):format(n, price or 0)
    end
  else
    U.msg = "all 24 stations"
  end
  do
    local pk = okSS and StackSlots.getNextPack and StackSlots.getNextPack(tonumber(LP:GetAttribute("StackPacks")) or 0)
    U.max = n > (PlotInfo.totalWaxStationCount or 24) and floors >= 4 and pk == nil
  end
  -- 2. stack packs (bigger stack) once their floor is open
  if okSS and StackSlots.getNextPack then
    local pk = StackSlots.getNextPack(tonumber(LP:GetAttribute("StackPacks")) or 0)
    if pk and floors >= (pk.floor or 99) and cash >= pk.price then
      local ok, m = inv("BuyStackSlots")
      note(("TEAM UP: stack pack for $%.3g - %s"):format(pk.price, ok and "bought" or ("no: " .. m)))
      if ok then U.bought = U.bought + 1 end
      return
    end
  end
end
local function freebies()
  local U = T.up
  if os.clock() >= U.dailyAt then
    U.dailyAt = os.clock() + 900
    local ok, m = false, ""
    if LP:GetAttribute("DailyClaimable") ~= false then ok, m = inv("ClaimDaily") end -- (v96: asked again every 15 min all day)
    if ok and m ~= "" and not m:lower():find("already") and not m:lower():find("wait") then note("TEAM: daily reward - " .. m) end
  end
  if not U.offline then
    U.offline = true
    local r = RS.Remotes:FindFirstChild("ClaimOfflineEarnings")
    if r then pcall(function() r:FireServer() end) end
  end
end
T.upgrades, T.freebies, T.money = upgrades, freebies, money

---------------------------------------------------------------- rank rewards (every account)
T.claimed = 0
-- The pass's rank 20 reward is a butter: Pecan Pie, a Limited (ThanksgivingConfig.ranks[20].free).
-- It lands in the claiming account's HAND (the user, Nov 26; on the main CHURN then waxed it into
-- the stack at once, which first looked like "straight into the stack"). The user's top rule: every
-- Limited goes to o_oFlame3 and is waxed and stacked there only - never waxed, sold, given to anyone
-- else or left to AUTO INDEX on an alt. So an alt claims rank 20 only when the main is here with its
-- hands free and nobody else is bringing one; CHURN is paused first, the butter is walked to the
-- main at once (limitedToMain), and CHURN stays paused for as long as it is in this alt's hands.
-- Every other rank reward is claimed one by one as before.
T.claimAltPecan = true
T.PASS_TOP = 20 -- the pass's last rank (ThanksgivingConfig.ranks)
pcall(function() local c = require(RS.Modules.ThanksgivingConfig) local n = 0 for _ in pairs(c.ranks or {}) do n = n + 1 end if n > 0 then T.PASS_TOP = n end end)
-- ThanksgivingConfig.claimEndsAt, read live (v44: the game moved it from Dec 1 to Dec 4 08:00 UTC;
-- the old fixed date stopped the rank 20 claims on the alts)
T.passClaimEnd = 1796371200
pcall(function() local c = require(RS.Modules.ThanksgivingConfig) if tonumber(c.claimEndsAt) then T.passClaimEnd = tonumber(c.claimEndsAt) end end)
-- (v72, Dec 12: the Christmas pass - ChristmasPassAction, attribute ChristmasPassReady, rank 20 free =
-- ChristmasTreeButter (its freeButter, a Limited by the rule above). Ranks 1-19 are claimed on every
-- account; rank 20 by the main only for now (an alt never holds a Limited it could not hand over).)
-- (v85, Dec 14 audit: the alts reach rank 20 too - ~4300 pass points, ~8 days of quests - and skipped
-- it for good: five Christmas Trees lost. They now claim it the Pecan Pie way, T.claimLimitRank: only with
-- the main here and free, straight to the main. The claim window is ChristmasPassConfig.claimEndsAt
-- (Dec 30 08:00 UTC). Off: getgenv().SAB_TEAM_XMASTREE = false.)
T.xmasClaimEnd = 1798617600
pcall(function() local c = require(RS.Modules.ChristmasPassConfig) if tonumber(c.claimEndsAt) then T.xmasClaimEnd = tonumber(c.claimEndsAt) end end)
T.xmasAt = 0
function T.claimXmas()
  local n = tonumber(LP:GetAttribute("ChristmasPassReady")) or 0
  if n <= 0 then return 0 end
  local r = RS.Remotes:FindFirstChild("ChristmasPassAction")
  if not r then return 0 end
  -- (v85: with only rank 20 left the attribute stays at 1 - the state is read once a minute, not every tick)
  if os.clock() < T.xmasAt then return 0 end
  if T.role == "main" then
    -- (v100: rank 20 is a butter that lands in the hand. Never asked with something held, a refusal is logged and
    -- asked again in a minute - it was two silent calls every 4 s.) Off: SAB_TEAM_TREEHANDS = false
    local h = LP:GetAttribute("SquishyEquipped")
    if h ~= nil and h ~= "" and G.SAB_TEAM_TREEHANDS ~= false then return 0 end
    local ok, res = pcall(function() return r:InvokeServer("claimAll") end)
    if ok and type(res) == "table" and res.ok then
      T.claimed = T.claimed + n
      note("TEAM: claimed " .. n .. " Christmas pass rank reward(s): " .. tostring(res.text or ""))
      return n
    end
    T.xmasAt = os.clock() + 60
    note("TEAM: Christmas pass claimAll refused: " .. tostring(type(res) == "table" and (res.reason or res.text) or res))
  end
  local ok, st = pcall(function() return r:InvokeServer("state") end)
  if not (ok and type(st) == "table") then return 0 end
  local claimed = st.claimed and st.claimed.free or {}
  local got = 0
  for rank = 1, math.min(tonumber(st.rank) or 0, 30) do
    local done = false
    for _, c in pairs(claimed) do if tonumber(c) == rank then done = true end end
    if claimed[rank] or claimed[tostring(rank)] then done = true end
    if rank ~= 20 and not done then
      local okc, res = pcall(function() return r:InvokeServer("claim", rank, "free") end)
      if okc and type(res) == "table" and res.ok then got = got + 1 end
    end
  end
  if got > 0 then T.claimed = T.claimed + got note("TEAM: claimed " .. got .. " Christmas pass rank reward(s)") end
  if T.role == "alt" and (tonumber(st.rank) or 0) >= 20 and not (claimed[20] or claimed["20"]) then
    T.xmasAt = os.clock() + 60
    if G.SAB_TEAM_XMASTREE ~= false then T.claimLimitRank(r, 20, T.xmasClaimEnd) end
  end
  return got
end
local function claimRanks()
  pcall(T.claimXmas)
  local n = tonumber(LP:GetAttribute("ThanksgivingReady")) or 0
  if n <= 0 then return end
  if T.role == "alt" then -- (never claimAll on an alt: rank 20 only through T.claimPecan)
    local r = RS.Remotes:FindFirstChild("ThanksgivingAction")
    local ok, st = pcall(function() return r:InvokeServer("state") end)
    if not (ok and type(st) == "table") then return end
    local claimed = st.claimed and st.claimed.free or {}
    local got = 0
    for rank = 1, math.min(tonumber(st.rank) or 0, 30) do
      if rank ~= 20 and not claimed[rank] and not claimed[tostring(rank)] then
        local okc, res = pcall(function() return r:InvokeServer("claim", rank, "free") end)
        if okc and type(res) == "table" and res.ok then got = got + 1 end
      end
    end
    if got > 0 then T.claimed = T.claimed + got note("TEAM: claimed " .. got .. " pass rank reward(s)") T.refreshPass() end
    if (tonumber(st.rank) or 0) >= 20 and not claimed[20] and not claimed["20"] then T.claimPecan(r) end
    return
  end
  local r = RS.Remotes:FindFirstChild("ThanksgivingAction")
  local ok, res = pcall(function() return r:InvokeServer("claimAll") end)
  if ok and type(res) == "table" and res.ok then
    T.claimed = T.claimed + n
    note("TEAM: claimed " .. n .. " pass rank reward(s): " .. tostring(res.text or ""))
    T.refreshPass()
  else
    note("TEAM: rank reward claim failed: " .. tostring(type(res) == "table" and (res.reason or res.text) or res))
  end
end

---------------------------------------------------------------- guild (clan) quests
-- Read Nov 26 (ClanHandler + ClanConfig): ClanRequest("state") -> { ok, data = { inClan, clan = { name,
-- tag, level, perks }, points (this player's guild points), tasks = { list, done, bonus, resetsAt },
-- shop = { daily, list } } }. Six quests a day; they count by themselves (no claim), the guild perks
-- (income, offline, luck) apply by themselves. The kinds and who does them here:
--   minutes / together  time in the server / with a guildmate (all our accounts share one server)
--   help                CHURN's Help (alts in a guild also answer guildmates' calls: HelpGuild)
--   stack / rare        waxing (the farm; in the last 3 h before the reset an alt waxes anything)
--   pull                CHURN's quest pulls (the account stays off the campfire meanwhile)
--   buy                 an alt buys whatever its pad shows (cash checked) and sells it again
--   give / giveTo       "give a butter" / "to N different players": the team passes butters on (below)
-- The quests' "Refresh" button costs Robux: CHURN's Robux guard drops it. Points buy shop items
-- (points only, never Robux): an alt spends them on Speedy Wax while it waxes, and Guild XP above that.
T.clan = { at = -1e9, need = false, open = 0, done = 0, n = 0, inClan = false, left = {}, name = "", points = 0, resetsAt = 0, texts = {} }
T.g = { given = {}, at = 0, gives = 0, buys = 0, pulls = 0, shopAt = 0, bought = 0, idleSince = nil, msg = "" }
-- who got a butter from this account since the guild quests reset outlives a reload: SAB/team/given_<Name>.txt
local GIVEN = DIR .. "/given_" .. T.me .. ".txt"
pcall(function()
  for n, r in tostring(readfile(GIVEN)):gmatch("([%w_]+)=(%d+)") do T.g.given[n] = tonumber(r) end
end)
function T.saveGiven()
  local t = {}
  for n, r in pairs(T.g.given) do if r and r > 0 then t[#t + 1] = n .. "=" .. ("%d"):format(r) end end
  pcall(writefile, GIVEN, table.concat(t, "\n"))
end
-- rarities from weakest up (the game's order; Dotonbori is the newest and best)
local RANKS = { "Common", "Rare", "Epic", "Legendary", "Mythic", "Celestial", "Divine", "Dream", "Sugar Rush", "Picnic", "Dotonbori", "Night Market", "Bakery" }
-- (v46) the game's own order when it has one (AutoRollRules.tiers, weakest up: a new rarity sorts
-- itself), old names ranked as their new one; any rarity still missing goes by its best butter's income
if ARR and type(ARR.tiers) == "table" and #ARR.tiers > 0 then
  local r = { "Common" }
  for _, t in ipairs(ARR.tiers) do if type(t) == "string" and t ~= "Common" then r[#r + 1] = t end end
  if #r > 3 then RANKS = r end
end
local RANK = {} for i, r in ipairs(RANKS) do RANK[r] = i end
for old, new in pairs(ARR and type(ARR.renamedTiers) == "table" and ARR.renamedTiers or {}) do
  if RANK[new] and not RANK[old] then RANK[old] = RANK[new] end
end
do
  local top = {}
  for _, v in pairs(SI) do
    if type(v) == "table" and type(v.rarity) == "string" and v.rarity ~= "Limited" and not RANK[v.rarity] and tonumber(v.income) then
      top[v.rarity] = math.max(top[v.rarity] or 0, tonumber(v.income))
    end
  end
  local extra = {}
  for r in pairs(top) do extra[#extra + 1] = r end
  table.sort(extra, function(a, b) return top[a] < top[b] end)
  for _, r in ipairs(extra) do RANKS[#RANKS + 1] = r RANK[r] = #RANKS end
end
T.RANKS = RANKS
T.RANK = RANK
local function clanState()
  local Cn = T.clan
  if os.clock() - Cn.at < 60 then return Cn end
  Cn.at = os.clock()
  local r = RS.Remotes:FindFirstChild("ClanRequest")
  local ok, v = pcall(function() return r:InvokeServer("state") end)
  local d = ok and type(v) == "table" and type(v.data) == "table" and v.data or nil
  if not d then return Cn end -- a failed call keeps what was known
  Cn.known = true
  local t = d.tasks
  Cn.need, Cn.open, Cn.done, Cn.n, Cn.left, Cn.texts, Cn.giveRar = false, 0, 0, 0, {}, {}, nil
  local clan = type(d.clan) == "table" and d.clan or nil
  Cn.inClan = d.inClan == true or (clan ~= nil and clan.name ~= nil)
  Cn.name = clan and (tostring(clan.name or "") .. (clan.tag and (" [" .. tostring(clan.tag) .. "]") or "") .. (clan.level and (" lv" .. tostring(clan.level)) or "")) or ""
  Cn.points = tonumber(d.points) or 0
  Cn.shop = d.shop
  Cn.id, Cn.raw = clan and clan.id and tostring(clan.id) or "", clan and tostring(clan.name or "") or ""
  Cn.invites = type(d.invites) == "table" and d.invites or {}
  -- (v57) this week's Guild Derby: when it ends and this account's own points
  local dd = type(d.gw) == "table" and type(d.gw.derby) == "table" and d.gw.derby or nil
  Cn.derbyEnds = dd and tonumber(dd.endsAt) or Cn.derbyEnds
  Cn.derbyMine = dd and tonumber(dd.mine) or Cn.derbyMine
  Cn.derby = dd or Cn.derby
  -- (v59) the guild's butter asks ({ nextAt, points, rows = { id, u, n, b, here, mine, left } })
  Cn.asks = type(d.asks) == "table" and d.asks or Cn.asks
  Cn.card = type(d.gw) == "table" and type(d.gw.card) == "table" and d.gw.card or nil -- (last week's Derby result, not looked at yet)
  Cn.gpoints = tonumber(d.points) or Cn.gpoints
  -- (v62) the guild's level and bank (GuildBank: up = { money = n, ... }, bank = points, captain)
  Cn.level = clan and tonumber(clan.level) or Cn.level
  Cn.xp, Cn.xpTo = clan and tonumber(clan.xp) or Cn.xp, clan and tonumber(clan.xpTo) or Cn.xpTo
  Cn.count = clan and tonumber(clan.count) or Cn.count
  Cn.bank = type(d.bank) == "table" and d.bank or Cn.bank
  if Cn.inClan and type(t) == "table" then
    Cn.resetsAt = tonumber(t.resetsAt) or 0
    for _, x in ipairs(t.list or {}) do
      Cn.n = Cn.n + 1
      if x.done then Cn.done = Cn.done + 1 else
        Cn.open = Cn.open + 1
        local kind = tostring(x.kind)
        if kind == "stack" or kind == "rare" then Cn.need = true end
        -- "Give someone a Sugar Rush butter or rarer": only a butter that rare counts (kept apart as giveRare)
        local rr = kind == "give" and tostring(x.desc or ""):match("a (.-) butter or rarer")
        if rr and RANK[rr] then Cn.giveRar, kind = rr, "giveRare" end
        -- (v62) "Stack 5 Night Market butters or rarer": the rarity a rare quest needs (else the top one)
        if kind == "rare" then
          local q = tostring(x.desc or ""):match("[Ss]tack %d+ (.-) butters? or rarer")
          Cn.rareRar = (q and RANK[q]) and q or RANKS[#RANKS]
        end
        Cn.left[kind] = math.max(Cn.left[kind] or 0, math.max(1, (tonumber(x.goal) or 1) - (tonumber(x.progress) or 0)))
        Cn.texts[#Cn.texts + 1] = ("%s %d/%d"):format(tostring(x.desc or x.text or kind), tonumber(x.progress) or 0, tonumber(x.goal) or 0)
      end
    end
  end
  pcall(T.elfMerge, Cn)
  return Cn
end
T.clanState = clanState
function T.refreshClan() T.clan.at = -1e9 return clanState() end

---------------------------------------------------------------- index (what this account has discovered)
T.idx = { at = -1e9 }
local function indexNow()
  local SAB = G.SAB
  local IX = SAB and SAB.IX
  if not IX then return {}, {} end
  if os.clock() - T.idx.at > 60 or not IX.disc then T.idx.at = os.clock() pcall(IX.fetch) end
  pcall(IX.scanWax)
  return IX.disc or {}, IX.waxing or {}
end
-- the good butters this account still needs for its index and is not already waxing
local function wantIdx()
  local disc, waxing = indexNow()
  local w = {}
  for k in pairs(GOOD) do if not disc[k] and not waxing[k] then w[#w + 1] = k end end
  -- (and whatever else CHURN's AUTO INDEX still misses: the main brings those it rolls, too)
  local IX = G.SAB and G.SAB.IX
  for k in pairs(IX and IX.need or {}) do if not GOOD[k] and not waxing[k] then w[#w + 1] = k end end
  table.sort(w)
  return w
end
T.wantIdx = wantIdx

---------------------------------------------------------------- alt rules
T.ALT_FARM_SPEED = tonumber(G.SAB_TEAM_ALT_FARM_SPEED) or 2 -- (1 kept Kitsune + Goldfish: tried live)
-- (v42) a best butter just left the hands (placed on a station): the stack count is read again now
local function fillWatch(held)
  local b = BEST ~= nil and held ~= nil and held ~= "" and key(held) == BEST
  if T.fillHeld and not b and T.fill then T.fill.at = -1e9 end
  T.fillHeld = b
end
T.fillWatch = fillWatch
---------------------------------------------------------------- Derby waxes (v109, Dec 25)
-- The user: "when alts ... have all best butters in stack already", "make sure this rule doesn't infect the main",
-- "the alt never would have free stations so u will need to put some aside", "pick the worst category that can still
-- earn us the most points ... that way we will have the butters waxing fast as possible".
-- WHY: a wax gives the guild 3 helps x 12 = 36 Derby points whatever the butter, but only a "long" one can be helped
--   (ClanConfig.help.minSeconds 600). The lowest rarity over that is Legendary (1875 s; Epic 375 s gives nothing):
--   measured 281-295 s on the station with the wax team and 3 helps, a best butter ~3 h.
-- WHEN: only in the last hours of a Derby this guild would otherwise finish outside the places that move up (top 2),
--   and only if these waxes can still change that (T.derbyWaxNeed). Off again once the place is safe without them,
--   when the Derby ends, and at once when the stack is no longer full of the best (a new tier).
-- WHO: alts whose stack IS full of the best butter (in it, not just waxing). Never the main: it does not pull, wax, get
--   or help one. Alts help the main's waxes first, then best butters, then these.
-- HOW: D.n stations are set aside. freeStations() does not count them, so everything about the best butter runs as it
--   does with every station busy (spare ones still go to the main); CHURN, which sees them, may only wax these
--   butters there. No glaze pets for them, no guild call for them, never passed on. What finishes goes to the
--   Inventory (or is sold by the game when that is full): the stack stays as it is.
-- getgenv().SAB_TEAM_DERBYWAX = false: off. = a number (1-8): that many stations now, whatever the Derby says (tests).
T.DW_MIN, T.DW_MAX = 3, 8   -- stations: no more than a third of the 24
T.DW_PER = 280              -- Derby points an hour one station adds, the lever pulls it costs taken off
T.DW_LAST = 6 * 3600        -- the last 6 h; sooner only when 6 h would not be enough
T.DW_EARLY = 24 * 3600
T.dw = { n = 0, ids = {}, seen = 0, placed = 0, helped = 0, tier = 1, bad = 0, msg = "off", why = "", at = -1e9, onAt = nil, offSince = nil }
-- the rarities whose waxes can be helped, fastest first
T.DW_TIERS = {}
do
  local minS = 600
  pcall(function() minS = tonumber(require(RS.Modules.ClanConfig).help.minSeconds) or minS end)
  local by = {}
  for n, v in pairs(SI) do
    local d = type(v) == "table" and tonumber(v.waxDuration)
    if d and d >= minS and type(v.rarity) == "string" and v.rarity ~= "Limited" and v.rarity ~= BESTRAR and not LIMITED[key(n)]
      and not v.incomeType and not v.hiddenAfter and (not ROLLABLE or ROLLABLE[n]) and tonumber(v.price) then
      local t = by[v.rarity]
      if not t then t = { rar = v.rarity, secs = d, keys = {} } by[v.rarity] = t T.DW_TIERS[#T.DW_TIERS + 1] = t end
      t.secs = math.max(t.secs, d)
      t.keys[key(n)] = n
    end
  end
  table.sort(T.DW_TIERS, function(a, b) if a.secs ~= b.secs then return a.secs < b.secs end return a.rar < b.rar end)
end
function T.derbyWaxKeys() local t = T.DW_TIERS[T.dw.tier] return t and t.keys or {} end
function T.isDerbyWax(n) -- (any tier of them: one placed before the tier went up is still one)
  if n == nil or n == "" then return false end
  local k = key(n)
  for i = 1, T.dw.tier do if T.DW_TIERS[i] and T.DW_TIERS[i].keys[k] then return true end end
  return false
end
T.DW_SLOWEST = 7200 -- (never a rarity slower than this)
function T.maybeDerbyWax(n) -- (for the others: whatever tier that alt is on)
  if n == nil or n == "" then return false end
  local k = key(n)
  for _, t in ipairs(T.DW_TIERS) do if t.secs <= T.DW_SLOWEST and t.keys[k] then return true end end
  return false
end
local function waxName(st)
  local ph = st:FindFirstChild("SquishyPlaceHolder")
  for _, c in ipairs(ph and ph:GetChildren() or {}) do if SI[c.Name] then return c.Name end end
  return nil
end
T.waxName = waxName
-- mine that are waxing now
function T.derbyWaxLive()
  local D, live = T.dw, 0
  local P = myPlot()
  local ws = P and P:FindFirstChild("WaxStations")
  for _, st in ipairs(ws and ws:GetChildren() or {}) do
    if st:GetAttribute("HasSquishy") then
      local id = tostring(st:GetAttribute("PourId") or "")
      local r = D.ids[id]
      if r == nil then
        local n = waxName(st)
        if n then
          r = T.isDerbyWax(n) and { at = os.clock() } or false
          if id ~= "" then
            D.seen = D.seen + 1
            if D.seen > 400 then -- (only what is on a station now is kept: nothing counted twice)
              local keep, k = {}, 1
              for _, s2 in ipairs(ws:GetChildren()) do
                local i2 = tostring(s2:GetAttribute("PourId") or "")
                if D.ids[i2] ~= nil then keep[i2] = D.ids[i2] k = k + 1 end
              end
              D.ids, D.seen = keep, k
            end
            D.ids[id] = r
          end
        end
      end
      if r then live = live + 1 end
    end
  end
  return live
end
-- how many were placed and got their 3 helps (what they brought), and whether their rarity can be helped at all
function T.derbyWaxCount()
  local D = T.dw
  local P = myPlot()
  local ws = P and P:FindFirstChild("WaxStations")
  for _, st in ipairs(ws and ws:GetChildren() or {}) do
    local r = st:GetAttribute("HasSquishy") and D.ids[tostring(st:GetAttribute("PourId") or "")]
    if r then
      if not r.counted and D.n > 0 then r.counted = true D.placed = D.placed + 1 end
      local h = 0
      for _ in tostring(st:GetAttribute("Helpers") or ""):gmatch("%d+") do h = h + 1 end
      if h > (r.h or 0) and r.counted then D.helped = D.helped + h - (r.h or 0) end
      r.h = math.max(h, r.h or 0)
      if not r.long and os.clock() - r.at > 5 then
        r.long = st:GetAttribute("PourLong") == true and "yes" or "no"
        if r.long == "yes" then D.bad = 0 else
          D.bad = D.bad + 1
          if D.bad >= 3 and T.DW_TIERS[D.tier + 1] and T.DW_TIERS[D.tier + 1].secs <= T.DW_SLOWEST then
            D.bad, D.tier = 0, D.tier + 1
            note(("TEAM DERBY: %s butters wax too fast to be helped now - %s from here on"):format(T.DW_TIERS[D.tier - 1].rar, T.DW_TIERS[D.tier].rar))
          end
        end
      end
    end
  end
end
-- Is it needed? Every guild's points at the end at the pace of the last 90 min, this guild's without what the Derby
-- waxes brought (so having them on does not hide why they are). Returns the stations each alt should set aside.
-- H: the samples, kept over a reload of team.lua (getgenv().SAB_DERBYHIST).
function T.derbyWaxSample(dd, now, waxPts)
  local H = G.SAB_DERBYHIST
  if type(H) ~= "table" or H.ends ~= dd.endsAt then H = { ends = dd.endsAt, list = {} } G.SAB_DERBYHIST = H end
  local own, oth = tonumber(dd.score), {}
  for _, x in ipairs(type(dd.standings) == "table" and dd.standings or {}) do
    if x.me then own = tonumber(x.s) or own elseif x.id or x.nm then oth[tostring(x.id or x.nm)] = tonumber(x.s) end
  end
  if not own then return H end
  local z = H.list[#H.list]
  if not z or now - z.t >= 110 then
    H.list[#H.list + 1] = { t = now, own = own, w = waxPts or 0, oth = oth }
    while H.list[2] and now - H.list[2].t > 5400 do table.remove(H.list, 1) end
  end
  return H
end
function T.derbyWaxNeed(dd, H, now, alts, on)
  if type(dd) ~= "table" or dd.over == true or not tonumber(dd.endsAt) then return 0, "no Derby" end
  local left = dd.endsAt - now
  if left <= (on and 60 or 900) then return 0, "the Derby is over" end
  if left > T.DW_EARLY then return 0, "too early" end
  local a, z = H.list[1], H.list[#H.list]
  if not (a and z) or z.t - a.t < 1200 then return 0, "watching the pace" end
  local dt = (z.t - a.t) / 3600
  local hrs = left / 3600
  -- what the waxes brought between the two: an account that reloaded starts at 0 again (never counted as less)
  local w = 0
  for i = 2, #H.list do w = w + math.max(0, H.list[i].w - H.list[i - 1].w) end
  local base = math.max(0, z.own - a.own - w) / dt
  local mine = z.own + base * hrs
  local P = {}
  for id, s in pairs(z.oth) do
    local s0 = a.oth[id]
    P[#P + 1] = s + (s0 and math.max(0, s - s0) / dt or 0) * hrs
  end
  table.sort(P, function(x, y) return x > y end)
  local up = math.max(1, tonumber(dd.up) or 2)
  local goal = P[up]
  if not goal then return 0, "few guilds: the place is safe" end
  -- a cushion: a rival's last push, a campfire, an account that drops out (5% of what is still to come, 500 at least)
  local cushion = math.max(500, 0.05 * base * hrs)
  local short = goal + cushion - mine
  if on then short = short + cushion end -- (once on: off only when it is safe twice over, no flapping)
  if short <= 0 then return 0, ("top %d without them (about %d ahead at the end)"):format(up, math.floor(mine - goal)) end
  alts = math.max(1, alts or 1)
  local use = math.max(0.25, hrs - 0.3) -- (stations free up one by one: the first ~20 min bring little)
  local most = alts * T.DW_MAX * T.DW_PER * use
  if goal - mine > most * 1.15 then return 0, ("top %d is out of reach (%d short, %d possible)"):format(up, math.floor(goal - mine), math.floor(most)) end
  if not on and left > T.DW_LAST then
    local in6 = alts * T.DW_MAX * T.DW_PER * (T.DW_LAST / 3600 - 0.3)
    if short < in6 * 0.7 then return 0, ("about %d short of the top %d: not yet, the last %d h are enough"):format(math.floor(short), up, T.DW_LAST / 3600) end
  end
  local n = math.ceil(short / (alts * T.DW_PER * use))
  return math.max(T.DW_MIN, math.min(T.DW_MAX, n)), ("about %d short of the top %d at the end"):format(math.floor(short), up)
end
-- may this account do it at all?
function T.derbyWaxCan()
  if T.role ~= "alt" or not (T.bestOnly and BEST) or not T.DW_TIERS[1] or T.starter or T.paused then return false, "not here" end
  if not T.clan.inClan then return false, "no guild" end
  if (T.off and T.off.on) or T.userStop() then return false, "paused" end
  local F = T.fill
  if not F or F.at <= -1e9 or not F.inStack or F.inStack < F.cap then return false, ("stack %s/%s"):format(tostring(F and F.inStack or "?"), tostring(F and F.cap or "?")) end
  if (tonumber(LP:GetAttribute("WaxStations")) or 0) < 12 then return false, "too few stations" end
  return true
end
function T.derbyWaxPlan()
  local D = T.dw
  local sw = G.SAB_TEAM_DERBYWAX
  local can, why = T.derbyWaxCan()
  D.can = can
  if sw == false then return 0, "switched off" end
  local dd = T.clan.derby
  local alts, w = 1, D.helped * 12
  for _, s in ipairs(T.peers()) do
    if s.fresh and s.role == "alt" and tostring(s.dwcan) == "true" then alts = alts + 1 end
    if s.fresh and s.role == "alt" then w = w + (tonumber(s.dwh) or 0) * 12 end
  end
  local H = type(dd) == "table" and T.derbyWaxSample(dd, os.time(), w) or nil
  if not can then return 0, why end
  if tonumber(sw) then return math.max(0, math.min(T.DW_MAX, math.floor(tonumber(sw)))), "set by hand" end
  if not H then return 0, "no Derby" end
  return T.derbyWaxNeed(dd, H, os.time(), alts, D.n > 0)
end
-- called at the end of altTick, after the targets are set (they are made anew every tick)
function T.derbyWax(C, held)
  local D = T.dw
  T.derbyWaxLive()
  T.derbyWaxCount()
  if os.clock() - D.at >= 30 or not T.derbyWaxCan() or tonumber(G.SAB_TEAM_DERBYWAX) or G.SAB_TEAM_DERBYWAX == false then
    D.at = os.clock()
    local ok, n, why = pcall(T.derbyWaxPlan)
    if not ok then if D.err ~= tostring(n) then D.err = tostring(n) note("TEAM DERBY wax error: " .. D.err) end n, why = 0, "error" end
    D.why = tostring(why or "")
    -- more at once, fewer only after 10 min of asking for fewer; off by itself: at once when it may not be here
    if n < D.n and n > 0 then
      D.lessSince = D.lessSince or os.clock()
      if os.clock() - D.lessSince < 600 then n = D.n end
    else D.lessSince = nil end
    if n ~= D.n then
      if (D.n > 0) ~= (n > 0) then
        note(n > 0 and ("TEAM DERBY: %d of my stations wax %s butters for help points now (%s)"):format(n, T.DW_TIERS[D.tier].rar, D.why)
          or ("TEAM DERBY: back to the best butter only (%s) - %d waxed, %d helps"):format(D.why, D.placed, D.helped))
      end
      D.n = n
    end
  end
  local eff, real = freeStations()
  local live = T.derbyWaxLive()
  local hk = held and held ~= "" and key(held) or nil
  local mineHeld = hk ~= nil and T.isDerbyWax(hk)
  local want = D.n > 0 and live < D.n and real > 0 and not T.campFirst and not T.askBest
  -- (one already in hand still goes to a station, never sold on the way there)
  if mineHeld and real > 0 and (D.n > 0 or (D.heldOk or 0) > os.clock()) then want = true end
  D.want = want
  if want then
    D.heldOk = os.clock() + 20
    for k in pairs(T.derbyWaxKeys()) do C.Targets[k] = true end
    if mineHeld then C.Targets[hk] = true end
    C.WaxOk = type(C.WaxOk) == "table" and C.WaxOk or (C.NoWax and {} or nil)
    if C.WaxOk then
      for k in pairs(T.derbyWaxKeys()) do C.WaxOk[k] = true end
      if mineHeld then C.WaxOk[hk] = true end
    end
  end
  D.msg = D.n > 0 and ("%d of %d stations wax %s | %d waxed, %d helps | %s"):format(live, D.n, T.DW_TIERS[D.tier].rar, D.placed, D.helped, D.why) or ("off - " .. D.why)
  if D.n > 0 then T.mode = tostring(T.mode) .. (" | Derby waxes %d/%d"):format(live, D.n) end
  return want
end
-- between two ticks (6 s): a station set aside is never taken by a best butter, and no more than D.n are waxed
function T.derbyWaxGuard()
  local D = T.dw
  local SAB = G.SAB
  local C = SAB and SAB.CFG
  if not C or T.role ~= "alt" or D.n <= 0 or not C.NoWax or type(C.WaxOk) ~= "table" then return end
  if BEST and C.WaxOk[BEST] and freeStations() <= 0 then C.WaxOk[BEST] = nil T.glazeHere = false end
  local held = LP:GetAttribute("SquishyEquipped")
  if (held == nil or held == "") and T.derbyWaxLive() >= D.n then
    for k in pairs(T.derbyWaxKeys()) do C.Targets[k] = nil end
  end
end
-- the hooks into CHURN; originals kept on its tables, so a reloaded team.lua wraps them and not the last wrapper
function T.derbyWaxHooks()
  local SAB = G.SAB
  local TM, HX = SAB and SAB.TM, SAB and SAB.HX
  if not (TM and HX and TM.waxes and HX.can and HX.list) or HX._dwT == T then return false end
  -- 1) no glaze pets for them: CHURN's team switching does not see them
  TM._origWaxes = TM._origWaxes or TM.waxes
  TM.waxes = function(...)
    local L = TM._origWaxes(...)
    if T.role ~= "alt" or G.SAB_TEAM ~= T or T.dw.seen == 0 then return L end
    local out = {}
    for _, w in ipairs(L) do
      if T.isDerbyWax(w.name) and T.dw.ids[tostring(w.id or "")] then
        if TM.running then TM.running[w.id or "?"] = nil end -- (else its end would call for them)
      else out[#out + 1] = w end
    end
    return out
  end
  -- 2) who helps what
  HX._origList, HX._origCan = HX._origList or HX.list, HX._origCan or HX.can
  local function ours(st) -- a Derby wax of one of our alts
    if not T.maybeDerbyWax(waxName(st)) then return false end
    local p = Players:GetPlayerByUserId(tonumber(st:GetAttribute("PourOwner")) or 0)
    if not p then return false end
    for _, s in ipairs(T.peers()) do if s.name == p.Name then return s.role == "alt" end end
    return false
  end
  HX.can = function(st, ...)
    if T.role == "main" and G.SAB_TEAM == T then
      local ok, d = pcall(ours, st)
      if ok and d then return false end
    end
    return HX._origCan(st, ...)
  end
  HX.list = function(...)
    local L = HX._origList(...)
    if T.role ~= "alt" or G.SAB_TEAM ~= T or #L < 2 then return L end
    local main
    for _, s in ipairs(T.peers()) do if s.role == "main" then main = s.name end end
    local A, B2 = {}, {}
    for _, w in ipairs(L) do
      if main and w.p and w.p.Name == main then A[#A + 1] = w
      elseif not T.maybeDerbyWax(waxName(w.st)) then B2[#B2 + 1] = w end
    end
    if #A > 0 then return A elseif #B2 > 0 then return B2 end
    return L
  end
  HX._dwT = T
  if T.dwConn then pcall(function() T.dwConn:Disconnect() end) end
  T.dwConn = LP:GetAttributeChangedSignal("SquishyEquipped"):Connect(function()
    if not T.alive or G.SAB_TEAM ~= T then return end
    pcall(T.derbyWaxGuard)
    task.delay(0.4, function() if T.alive and G.SAB_TEAM == T then pcall(T.derbyWaxGuard) end end)
  end)
  T.conns[#T.conns + 1] = T.dwConn
  return true
end
local function altTick()
  local SAB = G.SAB
  local C = SAB.CFG
  local P = passState()
  local held = LP:GetAttribute("SquishyEquipped")
  -- (v42, the user Nov 29: "do not try to farm glaze on any alts" - an alt whose stack is full of the
  -- best butter, the ones waxing now counted, waxes no more of them: they go to the alts that still
  -- need them, then to the main. Read before CFG is touched: it waits on the server.)
  -- (v53, the user Dec 5: a Huge Snail in the alts' teams - wax speed counts as much as luck in their
  -- farm team, the one they wear between placements; CHURN v36 CFG.FarmSpeed)
  if C.FarmSpeed ~= nil and C.FarmSpeed ~= T.ALT_FARM_SPEED then
    C.FarmSpeed = T.ALT_FARM_SPEED
    if SAB.FU then SAB.FU.dreamSig, SAB.FU.rsCache, SAB.FU.rsN = nil, {}, 0 end
    note(("TEAM: wax speed weight in the farm team set to %s"):format(tostring(T.ALT_FARM_SPEED)))
  end
  fillWatch(held)
  local F = (T.bestOnly and BEST and T.bestFill) and T.bestFill() or nil
  -- (v62: the best ones stored for a stack quest's slots still count - T.questSlots)
  local full = F ~= nil and F.at > -1e9 and F.best + (T.qs and T.qs.stored or 0) >= F.cap
  T.full = full
  -- (v47, the user Dec 5: while the main's wax pause runs nobody can take the best butter, and an alt
  -- holding one (or waiting on one on its pad) stops rolling - its Derby points stall. So a full alt
  -- then neither keeps nor waits for it: one in hand is sold, the rolls go on past it.)
  local mainPaused = false
  if full then
    for _, s in ipairs(T.peers()) do if s.fresh and s.role == "main" and tostring(s.pause) == "true" then mainPaused = true end end
  end
  -- (v57, Dec 8: the same once EVERY account, the main too, is full of the best - nobody will ever take
  -- the one an alt rolls, and holding it stopped the alt's Derby lever pulls for good. A stack raise
  -- (fcap up) makes them wanted again by itself.)
  local nobody = false
  if full and not mainPaused then
    local sawMain = false
    nobody = true
    for _, s in ipairs(T.peers()) do
      if s.fresh and (s.role == "main" or s.role == "alt") then
        if s.role == "main" then sawMain = true end
        local f = tonumber(s.fill)
        if not f or f < (tonumber(s.fcap) or 150) then nobody = false end
        -- (v59: a main with a free station glaze-farms them - it takes the alts' ones)
        if s.role == "main" and (tonumber(s.free) or 0) > 0 then nobody = false end
      end
    end
    if not sawMain then nobody = false end
  end
  -- (v59, the user Dec 10: "if the alts are already maxed, let them place butters still to farm for glaze
  -- if the main has all stations full") A full alt waxes the best butter again - every finish a glaze
  -- roll on its own stack (a glazed one takes a plain one's place) - while every station of the main is
  -- busy (the main glaze-farms first: one with a free station still gets the alts' rolls) and it has a
  -- station free. An alt still short of them is served first (bestPass).
  local mainBusy = false
  if full and not mainPaused then
    for _, s in ipairs(T.peers()) do
      if s.fresh and s.role == "main" and s.free ~= nil and (tonumber(s.free) or 1) == 0 then mainBusy = true end
    end
  end
  -- (v79, the user Dec 12 20:19: "when the alt accounts reach a full stack of best butter ... they
  -- wouldn't glaze farm ... which would mean no waxing hence no help derby points. So let's make it so
  -- that the alts also glaze farm ... and if all stations + hands are full, then they can just simply
  -- pass it to other accounts and if all accounts + hands are full then just roll over it".) A full alt
  -- glaze-farms the best butter on its own stations whenever one is free - no longer only while the
  -- main's are all busy; with none free it passes (bestPass / padFlow), else holds and rolls on (v76).
  -- getgenv().SAB_TEAM_ALTGLAZE_MAINFIRST = true: the old rule (only while the main is busy).
  if G.SAB_TEAM_ALTGLAZE_MAINFIRST ~= true then mainBusy = true end
  T.glazeHere = full and mainBusy and BEST ~= nil and freeStations() > 0 and G.SAB_TEAM_ALTGLAZE ~= false
  -- (v62, Dec 10: with four new accounts short of them but every station of theirs busy, five full alts
  -- held a Funnel Cake in hand for nobody - no Derby pulls. Nobody to take it for 60 s: waxed here.)
  if full and BEST ~= nil and not T.glazeHere and T.bp.noTakerSince and os.clock() - T.bp.noTakerSince >= 60 and freeStations() > 0 then
    T.glazeHere = true
  end
  -- (v60) a guildmate here asked for the best butter: kept for that ask, not waxed or dropped meanwhile
  T.askBest = T.askBestOpen ~= nil and T.askBestOpen() == true
  T.dropBest = full and (mainPaused or nobody) and not T.glazeHere and not T.askBest
  local giftWaiting = isGood(held)
  -- targets: always keep good butters; everything else only while a quest needs waxing/buying
  -- gifts from the main: Sushi is always waxed; another good butter only while this account still
  -- needs it for its index (and has a station for it) - otherwise it is sold for the cash
  local Tg = C.Targets
  local free = freeStations()
  local need = {}
  for _, k in ipairs(wantIdx()) do need[k] = true end
  for k in pairs(Tg) do Tg[k] = nil end
  -- a guild stack / rare quest still open in the last 3 h before the reset: wax whatever comes
  local Cn = clanState()
  local guildLate = Cn.inClan and Cn.need and Cn.resetsAt > 0 and Cn.resetsAt - os.time() < 3 * 3600
  -- an alt in a guild answers guildmates' "help my wax" calls (helps count for its quests and the guild)
  C.HelpGuild = Cn.inClan == true
  -- a pass / guild quest that needs waxing: anything, while the Sushi stations stay free
  -- (best only: no - a quest waits for the best butter like everything else)
  if (P.need or guildLate) and free > T.RES_HI and not T.bestOnly then for k in pairs(ALL) do Tg[k] = true end end
  local takes = {}
  for k in pairs(GOOD) do
    -- Sushi always; the others by what they earn against a Sushi and how many stations are free (above);
    -- one missing from the index once; else it is sold for cash
    if k == BEST and T.askBest then
      Tg[k] = true -- (v60: kept for the ask, askTick gives it)
    elseif full and k == BEST and T.glazeHere then
      Tg[k] = true -- (v59: glaze-farmed here)
    elseif full and k == BEST and T.dropBest then
      Tg[k] = nil -- (v47: the main is paused - not kept, rolled past, one in hand sold)
    elseif full and k == BEST then
      Tg[k] = true -- (kept, never sold: passed on to an account that needs it, or left on the pad)
    elseif altTakes(k, free) or (need[k] and free > 0) then Tg[k] = true takes[#takes + 1] = k elseif not (P.need or guildLate) then Tg[k] = nil end
  end
  table.sort(takes)
  T.takes = table.concat(takes, ",")
  -- (the stack's own "anything better than your weakest butter" would wax every Picnic: off on the alts)
  C.Best = 0
  -- (v62, the user Dec 10: four new accounts "integrate everything properly and completely") A new
  -- account cannot buy the best butter (3.9e23) for days: it would sit idle with 2 stations and $2/s.
  -- While its cash and an hour of income stay below the best butter's price and its stack is not full of
  -- it, it climbs like a fresh farm - CHURN's UPGRADES (Best = 4: anything better than the weakest
  -- butter in its stack) - and the best butter itself still comes from the team (asks, passes) and is
  -- waxed first. Off: getgenv().SAB_TEAM_STARTER = false.
  local bp = BESTNAME and SI[BESTNAME] and tonumber(SI[BESTNAME].price) or nil
  -- (only until its base is bought: a station waxing a cheap butter for hours is a station without the
  -- best one the team sends - Dec 10 19:00 check)
  T.starter = G.SAB_TEAM_STARTER ~= false and BEST ~= nil and bp ~= nil and not full
    and money() < bp and (tonumber(LP:GetAttribute("IncomePerSecond")) or 0) * 3600 < bp
    and (tonumber(LP:GetAttribute("WaxStations")) or 0) < (PlotInfo.totalWaxStationCount or 24)
  if T.starter then C.Best = 4 end
  for k in pairs(LIMITED) do Tg[k] = true end
  C.NoWax = full
  if full then
    -- full: only what this account misses in its index is still waxed here
    local W = {}
    -- (a stack full of the best has it in its index already)
    for k in pairs(need) do if k ~= BEST then W[k] = true end end
    for k in pairs(SAB.IX and SAB.IX.need or {}) do if ALL[k] and k ~= BEST then W[k] = true end end
    if T.glazeHere and not T.askBest then W[BEST] = true end
    -- (v62) a stack / rare guild quest with slots made for it: the butters that count are bought and waxed
    if T.qs and T.qs.stored > 0 and T.qs.want > 0 then
      local need = T.qs.rank or 1
      for k in pairs(ALL) do
        local nm = FULLNAME and FULLNAME[k]
        local r = nm and SI[nm] and SI[nm].rarity
        if r and RANK[r] and RANK[r] >= need and not LIMITED[k] then Tg[k] = true W[k] = true end
      end
    end
    C.WaxOk = W
  elseif T.bestOnly then
    C.WaxOk = nil
    -- (v60) an alt still short of them waxes its own - but not one in hand an ask waits for
    if T.askBest and held and key(held) == BEST then C.WaxOk = {} C.NoWax = true end
  end
  local okDW, errDW = pcall(T.derbyWax, C, held)
  if not okDW and T.dw.err ~= tostring(errDW) then T.dw.err, T.dw.n = tostring(errDW), 0 note("TEAM DERBY wax error: " .. T.dw.err) end
  -- (v60) the best on the pad with an ask open: CHURN's buy held off, askTick buys it to give
  if T.askBest and BEST and T.padName and key(T.padName() or "") == BEST then
    local S = SAB.S
    S.lastBuyAt = ((type(tick) == "function") and tick or os.clock)() + 20
  end
  -- holding something with no station free (a gift to wax, an index butter): after 60 s it is sold
  -- rather than blocking everything else (never a Sushi or a Limited - those wait for a station)
  local hk = held and held ~= "" and key(held) or nil
  if hk and free == 0 and not isTop(hk) and not isLimited(held) then
    T.stuckSince = T.stuckSince or os.clock()
    if os.clock() - T.stuckSince > 60 then
      Tg[hk] = nil
      C.AutoIndex = false -- (auto index would keep it as a missing butter)
      if not T.stuckNoted then T.stuckNoted = true note("TEAM: no free station for " .. tostring(held) .. " - selling it") end
    end
  else
    T.stuckSince, T.stuckNoted = nil, nil
    C.AutoIndex = true
  end
  -- the campfire seat holds every walking job: up while quests are open or a gift waits for a station
  -- anything in hand (a gift to wax or to sell) needs the account on its feet
  local gWalk = Cn.inClan and ((Cn.left.pull or 0) + (Cn.left.give or 0) + (Cn.left.giveTo or 0) + (Cn.left.buy or 0)) > 0
  local wantUp = (P.live and P.open > 0) or (held ~= nil and held ~= "") or gWalk
  if wantUp then
    if C.Campfire then C.Campfire = false end
    if seated() then standUp() end
  elseif not C.Campfire then
    C.Campfire = true
    SAB.CF.nextAt = 0
  end
  T.mode = (T.bestOnly and ("best only: " .. tostring(BEST) .. (full and (" (my stack is full of them: " .. F.best .. "/" .. F.cap .. (T.glazeHere and ", glaze-farming them here: the main's stations are all busy)" or ", none waxed here)")) or (T.starter and " (new account: climbing with the best butter it can afford, the team sends the best one)" or ""))) or ((P.need or guildLate) and "keep+wax (quest)" or "sell (pulls go on)")) .. (giftWaiting and (C.Targets[key(held)] and ", gift to wax" or ", gift to sell") or "")
    .. (wantUp and ", campfire waits" or ", campfire on")
end

T.altTick = altTick

-- (audit Dec 14 - the accounts farm all night with nobody home) team.lua pauses CHURN for its own jobs
-- (S.running = false ... true), and two ways leave it paused for good: a job that errors or hangs between
-- the two lines (the stall reload then starts a new team.lua that never knew CHURN was paused - stall
-- files show T.wrapTick, bestPass and T.role hangs), and CHURN's own stop after two failed placements
-- (S.capHit: its 5-minute retry sits in step(), which only runs while S.running). So CHURN off for 4 min
-- straight with nothing that should hold it (the user's STOP = AutoStart off, a Limited in hand or on its
-- way to the main, a pet trade) is switched on again. Off: getgenv().SAB_TEAM_RUNGUARD = false.
T.rg = { since = nil, n = 0 }
T.RUNGUARD = 240
T.RUNSOON = 25 -- (v100: 240 s only for CHURN's own stop - capHit; a team job that broke off in the middle - the pad's
-- BuyPrompt gone during its 0.3-0.6 s waits: b.Parent = nil - left the account idle for 4 min. No job keeps
-- CHURN off this long outside the loop but a give, a trade and a Limited.) Off: SAB_TEAM_RUNSOON = false
function T.runGuard()
  local SAB = G.SAB
  local S = SAB and SAB.S
  if G.SAB_TEAM_RUNGUARD == false or not (S and S.alive and SAB.CFG) then return false end
  local hold = S.running or SAB.CFG.AutoStart == false or isLimited(LP:GetAttribute("SquishyEquipped"))
    or (T.lim and T.lim.busy) or (T.tr and T.tr.active) or (T.feed and T.feed.limPause)
  if hold then T.rg.since = nil return false end
  T.rg.since = T.rg.since or os.clock()
  local wait = (S.capHit or T.giving or G.SAB_TEAM_RUNSOON == false) and T.RUNGUARD or T.RUNSOON
  if os.clock() - T.rg.since < wait then return false end
  T.rg.since, T.rg.n = nil, T.rg.n + 1
  local why = S.capHit and tostring(S.capMsg) or "left paused by a team job that never finished"
  if S.capHit then S.capAt = -1e9 end -- (its own retry in decide() then runs at once)
  S.running = true
  note(("TEAM: CHURN was stopped for %d s (%s) - running again"):format(wait, why))
  return true
end

-- (v100) the user pressed STOP: CHURN keeps that as AutoStart = false (not its own stop, not a team job's pause)
-- Off: SAB_TEAM_USERSTOP = false.
function T.userStop()
  local SAB = G.SAB
  local S = SAB and SAB.S
  return G.SAB_TEAM_USERSTOP ~= false and S ~= nil and SAB.CFG ~= nil and SAB.CFG.AutoStart == false and S.running == false
    and not S.capHit and not (T.tr and T.tr.active) and not T.giving and not (T.lim and T.lim.busy)
end
-- crates cost cash to open (a Bake Shop Crate $2.4e20, one every 2 min) and the best butter one rolls
-- costs its own price ($7.8e21) on the pad: an account that spends its cash opening crates cannot buy
-- the Blueberry Pie when it comes (seen Nov 28: "cash short" on three alts). Best only: a crate is
-- opened only with the cash for the crate AND the best butter.
local CRATES = {}
pcall(function()
  local ci = require(RS.Modules.CrateInfo)
  for k, c in pairs(ci.crates or {}) do
    local e = { price = tonumber(c.price) or 0 }
    CRATES[(tostring(k):lower():gsub("[^%w]", ""))] = e
    if c.title then CRATES[(tostring(c.title):lower():gsub("[^%w]", ""))] = e end
  end
end)
function T.cratePrice(n)
  local e = n and CRATES[(tostring(n):lower():gsub("[^%w]", ""))]
  return e and e.price or 0
end
function T.crateOk(n)
  if not (T.bestOnly and BESTNAME) then return true end
  local bp = SI[BESTNAME] and tonumber(SI[BESTNAME].price) or 0
  return money() >= T.cratePrice(n) + bp
end
do -- a reload puts the game's own CR.wanted back first (the new module wraps it again)
  local stopG = T.stop
  function T.stop()
    stopG()
    local CR = G.SAB and G.SAB.CR
    if CR and CR._teamOrig then CR.wanted, CR._teamOrig = CR._teamOrig, nil end
  end
end
-- LITE draws every stack plain (CHURN freezes the game's topping culler), yet on FlamedYou2 (Nov 29)
-- every one of its 150 stack butters carried its Toppings model again: 40,500 parts, memory at the
-- cap. The game rebuilds a removed one at once, so its LocalToppingsHandler listeners on this
-- account's own stack go quiet first (kept in CHURN's PF.quiet: put back on KILL), then the toppings go.
T.tops = { at = 0, stripped = 0 }
-- (v36: not only the stack - every butter in the world, stations and other bases too, had its full
-- Toppings while on the other accounts the game shows a small Proxy. A removed one came back within
-- seconds until the Topping handlers' listeners on that butter and its holder were quiet.)
local function fullTops()
  local list = {}
  local plots = workspace:FindFirstChild("Plots")
  for _, d in ipairs(plots and plots:GetDescendants() or {}) do
    if d.Name == "Toppings" and d:IsA("Model") and d.Parent and d.Parent.Name ~= "Proxy" and #d:GetDescendants() > 60 then list[#list + 1] = d end
  end
  return list
end
T.fullTops = fullTops
function T.topsGuard()
  local SAB = G.SAB
  if not (SAB and SAB.CFG and SAB.CFG.Lite and SAB.PF and type(getconnections) == "function") then return end
  if os.clock() - T.tops.at < 120 then return end
  T.tops.at = os.clock()
  local list = fullTops()
  if #list < 10 then return end -- (a few while one is being built are normal)
  SAB.PF.quiet = SAB.PF.quiet or {}
  local function quiet(sig)
    if not sig then return end
    local ok, cs = pcall(getconnections, sig)
    for _, c in ipairs(ok and cs or {}) do
      local src = ""
      pcall(function() src = debug.info(c.Function, "s") end)
      local fn = c.Function
      if fn and type(src) == "string" and src:find("Topping", 1, true) and not SAB.PF.quiet[fn] then
        if pcall(function() c:Disable() end) then SAB.PF.quiet[fn] = c end
      end
    end
  end
  local ss = myPlot() and myPlot():FindFirstChild("SquishyStack")
  if ss then quiet(ss.ChildAdded) end
  for _, d in ipairs(list) do
    local b = d.Parent
    pcall(function()
      quiet(b.ChildRemoved) quiet(b.ChildAdded) quiet(b.DescendantRemoving) quiet(b.AncestryChanged) quiet(d.AncestryChanged)
      if b.Parent then quiet(b.Parent.ChildAdded) quiet(b.Parent.ChildRemoved) end
    end)
  end
  local n = 0
  for _, d in ipairs(list) do if pcall(function() d:Destroy() end) then n = n + 1 end end
  T.tops.stripped = T.tops.stripped + n
  note(("TEAM LITE: %d full toppings taken off (the game had drawn them again)"):format(n))
end
function T.crateGate()
  local SAB = G.SAB
  local CR = SAB and SAB.CR
  if not (CR and type(CR.wanted) == "function") or CR._teamOrig then return end
  local orig = CR.wanted
  CR._teamOrig = orig
  CR.wanted = function(n)
    if not orig(n) then return false end
    if T.alive and not T.crateOk(n) then
      if not T.crateNoted then T.crateNoted = true note("TEAM: crates wait until the cash covers the crate and a " .. tostring(BESTNAME)) end
      return false
    end
    T.crateNoted = nil
    return true
  end
end

---------------------------------------------------------------- main: the Sushi feeder
T.feed = { on = true, target = nil, since = 0, standing = false, wait = {} }
-- (v62, Dec 10: ten accounts fill two Guild Islands, 2400 studs apart, and the game streams the far
-- one's characters out - a gift to an account on the other island found no one to give to.) Go to that
-- player's island first and wait for its character to stream in.
local okIsl, Islands = pcall(require, RS.Modules.Islands)
function T.islandCentre(i) return okIsl and type(Islands) == "table" and type(Islands.CENTRES) == "table" and Islands.CENTRES[i] or nil end
local function streamIn(plr)
  local th = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
  if th or not plr then return th end
  local i = tonumber(plr:GetAttribute("Island"))
  local c = okIsl and type(Islands) == "table" and type(Islands.CENTRES) == "table" and i and Islands.CENTRES[i]
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  if not (c and hrp) then return nil end
  -- (v68, Dec 11: RequestStreamAroundAsync never returned once and held a pet trade at "walking up";
  -- it is only a hint - the teleport below streams the area in anyway - so it never waits.)
  task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(c) end) end)
  pcall(function() hrp.CFrame = CFrame.new(c + Vector3.new(0, 8, 0)) end)
  local t0 = os.clock()
  repeat task.wait(0.25) th = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") until th or os.clock() - t0 > 5
  return th
end
T.streamIn = streamIn
-- (v64, Dec 10: PINKY, LG, FY2 and the two Trashgames gave Funnel Cakes to the new alts on island 2,
-- stayed there, and their own lever streamed out - CHURN found no lever and their Derby pulls stopped
-- at 0 a minute.) Anyone more than 700 studs from its own plot goes back to it (the islands are 2400
-- apart), and waits for its lever to stream in.
T.home = { at = 0, n = 0 }
function T.goHome()
  if os.clock() < T.home.at or T.tr.active or T.campFirst then return false end
  T.home.at = os.clock() + 4
  local SAB = G.SAB
  local P = SAB and SAB.S and SAB.S.plot
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  if not (P and P.Parent and hrp) then return false end
  local okP, piv = pcall(function() return P:GetPivot().Position end)
  if not okP or not piv then return false end
  local far = (hrp.Position - piv).Magnitude
  if far < 700 then return false end
  task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(piv) end) end)
  pcall(function() hrp.CFrame = CFrame.new(piv + Vector3.new(0, 8, 0)) end)
  local t0 = os.clock()
  local w
  repeat
    task.wait(0.25)
    local lv = P:FindFirstChild("Lever")
    w = lv and lv:FindFirstChild("Wheel")
  until (w and w:IsA("BasePart")) or os.clock() - t0 > 5
  if w and w:IsA("BasePart") then pcall(function() hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4) end) end
  T.home.n = T.home.n + 1
  note(("TEAM: back to my own plot (I was %d studs away)"):format(math.floor(far)))
  return true
end
-- (v66, Dec 10 21:00: autofarmcash0's station 23 sits on the top deck (y 105) and was streamed out -
-- an empty model with no prompt - so CHURN picked it as "free", could not wax there twice and stopped
-- itself: "waxing FunnelCakeButter failed twice with free stations".) Every 20 s any of my own stations
-- that is an empty shell is asked to stream in.
T.ss = { at = 0, n = 0 }
function T.streamStations()
  if os.clock() < T.ss.at then return 0 end
  T.ss.at = os.clock() + 20
  local SAB = G.SAB
  local P = SAB and SAB.S and SAB.S.plot
  local ws = P and P:FindFirstChild("WaxStations")
  local n = 0
  for _, w in ipairs(ws and ws:GetChildren() or {}) do
    if #w:GetDescendants() < 5 then
      local ok, piv = pcall(function() return w:GetPivot().Position end)
      if ok and piv then
        n = n + 1
        task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(piv) end) end)
      end
    end
  end
  if n > 0 then
    T.ss.n = T.ss.n + n
    local SAB2 = G.SAB
    -- CHURN stopped itself over one of them: let it try again now
    if SAB2 and SAB2.S and SAB2.S.capHit and tostring(SAB2.S.capMsg):find("failed twice with free stations", 1, true) then
      SAB2.S.capAt = -1e9
      note("TEAM: " .. n .. " station(s) of mine were not loaded - streamed in, CHURN goes on")
    end
  end
  return n
end
local function nearTo(plr)
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  local th = streamIn(plr)
  if not (hrp and th) then return nil end
  hrp.CFrame = th.CFrame * CFrame.new(0, 0, -3)
  return th
end
-- who should get this butter: Sushi -> the alt with most free stations (it waxes it); another good
-- butter -> an alt that still needs it for its index and has a station, else the poorest alt that is
-- still buying upgrades (it sells it); nil = nobody right now. k = nil asks "would anybody take
-- something" (the main then stands up to roll).
-- this alt takes this butter now (the list it publishes), or misses it in its index
local function takesIt(s, k)
  return ("," .. tostring(s.takes) .. ","):find("," .. k .. ",", 1, true) ~= nil
    or ("," .. tostring(s.want) .. ","):find("," .. k .. ",", 1, true) ~= nil
end
T.takesIt = takesIt
-- a butter the main carries to an alt: a good one, or one an alt misses in its index
function T.isFeed(n)
  if n == nil or n == "" or isLimited(n) then return false end
  return isGood(n) or (T.feed.idx and T.feed.idx[key(n)] == true)
end
-- (v42) an account still short of the best butter: its stack plus its waxing ones below its capacity
-- (an older team.lua says nothing: counted as short)
local function needsBest(s) return (tonumber(s.fill) or 0) < (tonumber(s.fcap) or 150) end
T.needsBest = needsBest
local function altReady(s)
  return s.fresh and s.player and s.role == "alt" and (s.stations or 0) >= 3
end
-- some alt (on this server, running) still short of the best butter, free station or not
function T.altsNeedBest()
  for _, s in ipairs(T.peers()) do if altReady(s) and needsBest(s) then return true end end
  return false
end
local function pickAlt(k)
  k = k and key(k) or nil
  local all = {}
  for _, s in ipairs(T.peers()) do
    if s.fresh and s.player and s.role == "alt" and (s.stations or 0) >= 3
      and (s.holding == nil or s.holding == "") and os.clock() >= (T.feed.wait[s.name] or 0) then
      all[#all + 1] = s
    end
  end
  local function choose(ready)
    -- by the user's order first (FlamedYou2 before the others), then the most free stations
    local function most(f)
      local b
      for _, s in ipairs(ready) do
        if f(s) and (not b or prio(s.name) < prio(b.name) or (prio(s.name) == prio(b.name) and (s.free or 0) > (b.free or 0))) then b = s end
      end
      return b
    end
    local function poorest(f) local b for _, s in ipairs(ready) do if f(s) and (not b or (tonumber(s.cash) or 0) < (tonumber(b.cash) or 0)) then b = s end end return b end
    if isTop(k) or k == nil then
      -- (best only: only an alt still short of them - one full of them would only farm glazes)
      local a = most(function(s) return (s.free or 0) > 0 and (not T.bestOnly or needsBest(s)) end)
      -- (v43) every alt short of them busy: one with empty hands holds it for its next free station
      -- (a Bakery wax is 7.5 h on 24 stations: one frees every ~19 min), so none waits for a butter;
      -- only when they all hold one does the main glaze-farm with the rest
      -- (v93, the user Dec 14 14:32-14:39: the main got Mooncakes into a loop - it gave them to alts with no
      -- free station "to hold", and those passed them straight back to the main with its free stations.)
      -- Only an alt that can wax it now; getgenv().SAB_TEAM_ALTHOLD = true puts the v43 holding back.
      if not a and T.bestOnly and isTop(k) and G.SAB_TEAM_ALTHOLD == true then
        a = most(function(s) return needsBest(s) and tostring(s.claimwait) ~= "true" end)
      end
      if a or isTop(k) then return a end
    end
    if k then
      -- one missing it in its index first, then one that takes it now (by what it earns: see altTakes)
      local a = most(function(s) return (s.free or 0) > 0 and ("," .. tostring(s.want) .. ","):find("," .. k .. ",", 1, true) ~= nil end)
      if a then return a end
      a = most(function(s) return (s.free or 0) > 0 and takesIt(s, k) end)
      if a then return a end
    end
    -- else the poorest alt still buying upgrades (it sells it for the cash); nobody else (a station
    -- waxing a weak butter for 6 h is a station without a Sushi). Best only: nobody (it is sold).
    if T.bestOnly then return nil end
    return poorest(function(s) return tostring(s.upmax) ~= "true" end)
  end
  -- a guild quest "give butters to N different players" is open: the alts not given to since the
  -- quests reset come first
  if T.clan.inClan and (T.clan.left.giveTo or 0) > 0 then
    local new = {}
    for _, s in ipairs(all) do if T.g.given[s.name] ~= T.clan.resetsAt then new[#new + 1] = s end end
    local a = #new > 0 and choose(new) or nil
    if a then return a end
  end
  return choose(all)
end
local function give0(s)
  local SAB = G.SAB
  local held = LP:GetAttribute("SquishyEquipped")
  SAB.S.running = false
  task.wait(0.5)
  standUp()
  local th = nearTo(s.player)
  task.wait(0.8)
  local gp = th and th:FindFirstChild("GivePrompt")
  if gp and gp.Enabled then
    pcall(fireproximityprompt, gp)
  else
    pcall(function() RS.Remotes.GiveSquishy:FireServer(s.player) end)
  end
  local t0 = os.clock()
  repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") == nil or os.clock() - t0 > 4
  local ok = LP:GetAttribute("SquishyEquipped") == nil
  -- the game refuses a second gift to the same player for a while: try the others meanwhile
  -- (best only: 20 s, so its stack count is read again before another one goes to it)
  T.feed.wait[s.name] = os.clock() + (ok and (T.bestOnly and 20 or 8) or 30)
  if not ok then T.feed.globalWait = os.clock() + 12 end -- the game's gift cooldown: hold it a moment
  if ok then
    T.gifts = T.gifts + 1
    T.g.given[s.name] = T.clan.resetsAt
    T.saveGiven()
    if T.clan.inClan and ((T.clan.left.give or 0) + (T.clan.left.giveTo or 0) + (T.clan.left.giveRare or 0)) > 0 then T.clan.at = math.min(T.clan.at, os.clock() - 50) end
    note(("TEAM: gave %s to %s (%d given)"):format(tostring(held), s.name, T.gifts))
  else
    note(("TEAM: could not give %s to %s"):format(tostring(held), s.name))
  end
  SAB.S.running = true
  return ok
end
-- (v96, Dec 24: askTick and the hand-change handler both gave the same butter in the same second -
-- one give at a time)
local function give(s)
  if T.giving and os.clock() - T.giving < 15 then return false end
  local h = LP:GetAttribute("SquishyEquipped")
  if h == nil or h == "" then return false end
  T.giving = os.clock()
  local ok, res = pcall(give0, s)
  T.giving = nil
  if not ok then if G.SAB and G.SAB.S then G.SAB.S.running = true end error(res, 0) end
  return res
end
local function padName()
  local p = myPlot()
  local m = p and p:FindFirstChild("RolledSquishy")
  local c = m and m:GetChildren()[1]
  return c and c.Name
end
T.padName = padName
local function buyPrompt()
  local p = myPlot()
  local h = p and p:FindFirstChild("RolledSquishyPlaceHolder")
  local a = h and h:FindFirstChild("BuyPromptAttachment")
  local b = (a and a:FindFirstChild("BuyPrompt")) or (h and h:FindFirstChild("BuyPrompt", true))
  return b and b:IsA("ProximityPrompt") and b or nil
end
-- the main's stack: how many of its entries are the best butter (or a Limited, which earns 0.95x the
-- best) plus the best ones waxing now, against its capacity (150). Read every 60 s.
T.fill = { at = -1e9, best = 0, cap = 150, entries = 0 }
local function bestFill()
  local F = T.fill
  if os.clock() - F.at < 60 then return F end
  F.at = os.clock()
  local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
  local st = ok and type(v) == "table" and v.state or nil
  if type(st) ~= "table" or type(st.entries) ~= "table" then return F end
  local n = 0
  F.glazed = 0
  for _, e in ipairs(st.entries) do if e.glaze and e.glaze ~= "" then F.glazed = F.glazed + 1 end end
  for _, e in ipairs(st.entries) do if (BEST and key(e.name) == BEST) or e.limited or isLimited(e.name) then n = n + 1 end end
  F.inStack = n -- (without the ones still waxing)
  local p = myPlot()
  local ws = p and p:FindFirstChild("WaxStations")
  for _, w in ipairs(ws and ws:GetChildren() or {}) do
    if w:GetAttribute("HasSquishy") then
      for _, d in ipairs(w:GetDescendants()) do if d:IsA("Model") and SI[d.Name] then if key(d.Name) == BEST then n = n + 1 end break end end
    end
  end
  F.best, F.cap, F.entries = n, tonumber(st.capacity) or F.cap, #st.entries
  return F
end
T.bestFill = bestFill
-- the main still fills its own stack with the best butter (the user's order: the main first)
function T.mainWantsBest()
  if not (T.bestOnly and BEST) then return false end
  local F = bestFill()
  return F.best < F.cap
end
-- (v42) an alt full of the best butter keeps rolling (the user, Nov 29): one it rolls goes to an alt that
-- still needs them and has a free station (the user's order), else - no alt short of them - to the main
-- when it has a free station (its glaze farm). With nobody to take it, it is not bought: it waits on
-- the pad (CHURN's buy is held off; the rolls wait on it as on any ticked butter).
-- (v43, the user Nov 29: "when all alts are busy then main glaze-farms in the meantime" - an alt
-- short of them (a free station first, else empty hands to hold it), else the main with a free station)
local function bestTaker()
  local a = pickAlt(BEST)
  if a then return a end
  for _, s in ipairs(T.peers()) do
    if s.fresh and s.player and s.role == "main" and (s.holding == nil or s.holding == "") and (s.free or 0) > 0
      and tostring(s.trading) ~= "true" and os.clock() >= (T.feed.wait[s.name] or 0) then return s end
  end
  return nil
end
T.bestTaker = bestTaker
T.bp = { at = 0, held = false }
local function padHold(on)
  local S = G.SAB and G.SAB.S
  if not S then return end
  if on then
    S.lastBuyAt = ((type(tick) == "function") and tick or os.clock)() + 20 -- (CHURN: "cooldown after last buy")
    T.bp.held = true
  elseif T.bp.held then
    S.lastBuyAt = 0
    T.bp.held = false
  end
end
T.padHold = padHold
local function bestPass()
  -- (v60) an open ask for the best butter takes it first (askTick): nothing passed or held here
  if T.role == "alt" and T.askBestOpen and T.askBestOpen() then return false end
  if T.role ~= "alt" or not (T.bestOnly and BEST) or not T.full or T.dropBest then padHold(false) return false end
  -- (v59) glaze-farmed here: bought and placed by CHURN, unless an alt still short of them can take it
  -- (v79: its own free stations come first - CHURN buys and waxes it here; passing only with none free)
  if T.glazeHere and (G.SAB_TEAM_ALTGLAZE_MAINFIRST ~= true or not pickAlt(BEST)) then padHold(false) return false end
  local held = LP:GetAttribute("SquishyEquipped")
  local hb = held ~= nil and held ~= "" and key(held) == BEST
  if not hb then
    local pn = padName()
    local onPad = pn ~= nil and key(pn) == BEST
    local to = onPad and bestTaker() or nil
    padHold(onPad and to == nil)
    if onPad and to == nil then T.bp.noTakerSince = T.bp.noTakerSince or os.clock() elseif not onPad then T.bp.noTakerSince = nil end
    if T.bp.held then T.mode = ("leaving the %s on the pad: nobody can take it now (my stack is full of them)"):format(tostring(pn)) end
    -- every station of this one busy (CHURN buys only with one free): bought here to be passed on
    -- (never without the money: a short buy makes the server offer the butter for Robux)
    if to and freeStations() == 0 and os.clock() >= T.bp.at then
      local b = buyPrompt()
      local price = SI[pn] and tonumber(SI[pn].price)
      if not (b and b.Enabled and price and money() >= price) then return false end
      T.bp.at = os.clock() + 10
      G.SAB.S.running = false
      standUp()
      task.wait(0.3)
      local part = b.Parent:IsA("Attachment") and b.Parent.Parent or b.Parent
      local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
      if hrp and part:IsA("BasePart") then hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 3)) end
      task.wait(0.6)
      pcall(fireproximityprompt, b)
      local t0 = os.clock()
      repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 5
      G.SAB.S.running = true
      if LP:GetAttribute("SquishyEquipped") then note("TEAM: bought " .. tostring(pn) .. " to pass on (my stack is full of them)") return true end
      note("TEAM: could not buy the " .. tostring(pn) .. " on the pad")
      return true
    end
    return false
  end
  padHold(false)
  -- (an open guild give quest takes it first: passed to one of ours that needs it, for the quest)
  if T.guildPass and T.guildPass(held) then return false end
  if os.clock() < (T.feed.globalWait or 0) or os.clock() < T.bp.at then return false end
  local to = bestTaker()
  if not to then
    T.bp.noTakerSince = T.bp.noTakerSince or os.clock()
    T.mode = ("holding the %s for an account that needs it (my stack is full of them; waxed here after 60 s)"):format(tostring(held))
    return false
  end
  T.bp.noTakerSince = nil
  T.bp.at = os.clock() + 3
  if give(to) then note(("TEAM: my stack is full of the best - passed %s to %s"):format(tostring(held), to.name)) end
  return true
end
T.bestPass = bestPass
-- (v75, same day: 8 of 9 alts stood holding a Mooncake / Guava / Kiwi with all 24 stations busy on
-- 9.5 h waxes - and Derby pulls need empty hands, so they pulled 0 a minute.) Held with no free station
-- for a minute: the best butter goes to the main if it has a station free; another butter is sold
-- after 5 min (never a Limited or one this account's index still misses). Off: getgenv().SAB_TEAM_HELDSELL = false (only passes).
T.hu = { since = nil, name = nil, sold = 0, passed = 0, bought = 0, pulls = 0 }
-- (v76, the user Dec 12 18:10: "it shouldn't roll over the butter if the target butter is on the pad and
-- there's waxing station open on any of the account. Like say account 1 has all stations full then it
-- will quickly check with other accounts and if they need it then it will give it to them and keep
-- rolling but if all stations are full then it will js hold it in his hands and keep rolling but if hands
-- are also full then it will keep rolling".) An alt with every station busy:
--  - a target on its pad, hands empty: bought (with the money for it) and given to an account with a
--    station free for it (the best butter: the main first), or held when there is none;
--  - a butter in hand that nobody has room for: kept in hand, and the lever pulled on (pulling works with
--    full hands - tested: Derby points count); a target that lands then is rolled over.
--  - the best butter in hand goes to the main as soon as it has a station free.
-- Nothing is sold. Off: getgenv().SAB_TEAM_HOLDROLL = false.
local function takerFor(k)
  if k == BEST and T.role ~= "main" then
    for _, s2 in ipairs(T.peers()) do
      if s2.fresh and s2.player and s2.role == "main" and (s2.holding == nil or s2.holding == "") and (s2.free or 0) > 0
        and tostring(s2.trading) ~= "true" and os.clock() >= (T.feed.wait[s2.name] or 0) then return s2 end
    end
  end
  -- an alt with room (two free, so a lagging status never sends it to a full one), empty hands, fresh
  local best, bf
  for _, s2 in ipairs(T.peers()) do
    if s2.fresh and s2.player and s2.role == "alt" and s2.name ~= T.me and (s2.holding == nil or s2.holding == "")
      and (s2.free or 0) >= 2 and tostring(s2.trading) ~= "true" and os.clock() >= (T.feed.wait[s2.name] or 0)
      and (not bf or (s2.free or 0) > bf) then best, bf = s2, s2.free or 0 end
  end
  return best
end
T.takerFor = takerFor
function T.heldUnstick()
  -- (v77: the main too - its Auto Roll sat stopped on a second Mooncake with one in hand and every
  -- station busy, 0 Derby points; it hands the one it holds to an alt with room, or rolls on)
  if T.tr.active or T.campFirst or G.SAB_TEAM_HOLDROLL == false then T.hu.since = nil return false end
  local held = LP:GetAttribute("SquishyEquipped")
  if not held or held == "" or isLimited(held) or T.isDerbyWax(held) or freeStations() > 0 then T.hu.since, T.hu.name = nil, nil return false end
  local k = key(held)
  if T.hu.name ~= k then T.hu.name, T.hu.since = k, os.clock() end
  if os.clock() < (T.feed.globalWait or 0) or os.clock() < (T.hu.at or 0) then return false end
  T.hu.at = os.clock() + 4
  -- the best one goes to the main when it has room (another butter stays with whoever holds it: passing
  -- those between alts went round in circles)
  local to = (k == BEST or T.role == "main") and takerFor(k) or nil
  if to and (to.role == "main" or T.role == "main") then
    if give(to) then
      T.hu.passed = T.hu.passed + 1
      T.hu.since = nil
      note(("TEAM: no free station here - passed %s to %s"):format(tostring(held), to.name))
    end
    return true
  end
  T.mode = ("holding the %s (no station free anywhere) - rolling on"):format(tostring(held))
  return false
end
-- a target on the pad, every station here busy, hands empty: bought and given away / held
function T.padFlow()
  if T.tr.active or T.campFirst or G.SAB_TEAM_HOLDROLL == false then return false end
  if freeStations() > 0 or os.clock() < (T.hu.buyAt or 0) then return false end
  local held = LP:GetAttribute("SquishyEquipped")
  if held and held ~= "" then return false end
  local SAB = G.SAB
  local pn = padName()
  if not pn or isLimited(pn) or not (SAB and SAB.CFG.Targets[key(pn)]) then return false end
  if T.dw.n > 0 and T.isDerbyWax(pn) then return false end -- (CHURN buys and waxes it)
  local b = buyPrompt()
  local price = SI[pn] and tonumber(SI[pn].price)
  if not (b and b.Enabled and price and money() >= price) then return false end -- (no money: rolled on)
  T.hu.buyAt = os.clock() + 8
  SAB.S.running = false
  standUp()
  task.wait(0.2)
  local part = b.Parent:IsA("Attachment") and b.Parent.Parent or b.Parent
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  if hrp and part:IsA("BasePart") then pcall(function() hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 3)) end) end
  task.wait(0.4)
  pcall(fireproximityprompt, b)
  local t0 = os.clock()
  repeat task.wait(0.15) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 4
  SAB.S.running = true
  local got = LP:GetAttribute("SquishyEquipped")
  if not got or got == "" then return true end
  T.hu.bought = T.hu.bought + 1
  local to = takerFor(key(got))
  if to and os.clock() >= (T.feed.globalWait or 0) and give(to) then
    T.hu.passed = T.hu.passed + 1
    note(("TEAM: every station busy - bought %s off the pad and gave it to %s (rolling on)"):format(tostring(got), to.name))
  else
    note(("TEAM: every station busy and none free anywhere - holding %s, rolling on"):format(tostring(got)))
  end
  return true
end
-- the lever pulled with full hands (CHURN pulls only with empty ones): its own thread, as fast as the
-- lever allows, only while the Derby pulls are on, hands hold a kept butter and no station is free
function T.holdPullStep()
  if G.SAB_TEAM_HOLDROLL == false or T.tr.active or T.campFirst or (T.off and T.off.on) or not (T.role == "main" or T.derbyPullOn()) then return false end
  local held = LP:GetAttribute("SquishyEquipped")
  if not held or held == "" or isLimited(held) or (T.dw.n > 0 and T.isDerbyWax(held)) or freeStations() > 0 then return false end
  local SAB = G.SAB
  if not (SAB and SAB.S and SAB.S.running) or SAB.S.busy then return false end
  if os.clock() < T.dp.nextAt then return false end
  T.derbyPull(true)
  T.hu.pulls = T.hu.pulls + 1
  return true
end
function T.holdPullLoop()
  while T.alive and G.SAB_TEAM == T do
    local ok, did = pcall(T.holdPullStep)
    task.wait((ok and did) and 0.15 or 0.5)
  end
end
-- (v46, the user Dec 5: a new rarity comes after today's admin abuse - "for the main account do that for
-- the time is like 12pm", so its stations are free for one of each new butter.) From PAUSE_FROM the main
-- waxes no more of the best butter (held ones wait in hand, never sold); the index and Limiteds still
-- wax. It ends once the update's new butters are all waxing or in the index here (new = not in
-- SAB/team/si_known.txt, written before the update), or at PAUSE_UNTIL at the latest.
T.PAUSE_FROM = tonumber(G.SAB_TEAM_PAUSE_FROM) or 1796493600 -- Dec 5 12:00 Edmonton
T.PAUSE_UNTIL = tonumber(G.SAB_TEAM_PAUSE_UNTIL) or 1796515200 -- Dec 5 18:00 Edmonton
T.KNOWN = "SAB/team/si_known.txt"
T.newButters = {}
do
  local names = {}
  for n, v in pairs(SI) do if type(v) == "table" and v.rarity ~= "Limited" then names[#names + 1] = n end end
  table.sort(names)
  local ok, txt = pcall(readfile, T.KNOWN)
  if ok and type(txt) == "string" and txt ~= "" then
    local known = {}
    for n in txt:gmatch("[^\n]+") do known[n] = true end
    for _, n in ipairs(names) do if not known[n] then T.newButters[key(n)] = n end end
  else
    pcall(writefile, T.KNOWN, table.concat(names, "\n"))
  end
  T.knownNames = names
end
function T.waxPause()
  local t = os.time()
  if T.pauseDone or t < T.PAUSE_FROM or t >= T.PAUSE_UNTIL then return false end
  local IX = G.SAB and G.SAB.IX
  if next(T.newButters) and IX and type(IX.need) == "table" and IX.disc then
    local left = 0
    for k in pairs(T.newButters) do if IX.need[k] then left = left + 1 end end
    if left == 0 then
      T.pauseDone = true
      pcall(writefile, T.KNOWN, table.concat(T.knownNames, "\n"))
      note("TEAM: the new butters are all waxing / in the index - back to waxing the best")
      return false
    end
  end
  return true
end
local function mainTick()
  local SAB = G.SAB
  local C = SAB.CFG
  local held = LP:GetAttribute("SquishyEquipped")
  -- keep (never sell) every good butter: they go to the alts (but one that nobody could take, being
  -- sold); Limited ones stay with the main
  -- (v74, the user Dec 12 16:25: "if the main already has its index full, then it should only be rolling
  -- the best butter in the rarity. The other accounts can have its index filled by itself ... the main
  -- should be farming the best butter only and helping the other accounts with best butter too and then
  -- afterwards main should glaze farm.") The main keeps only the best butter, the Limiteds and what its
  -- own index still misses (CHURN's AUTO INDEX) - no other butter of the best tier, no index butters for
  -- the alts. getgenv().SAB_TEAM_MAINFEEDIDX = true: the old feeding of the alts' index.
  local need = SAB.IX and SAB.IX.need or {}
  local function mainKeeps(k) return k == BEST or LIMITED[k] or need[k] ~= nil end
  T.mainKeeps = mainKeeps
  local feedIdx = G.SAB_TEAM_MAINFEEDIDX == true
  for k in pairs(GOOD) do if (mainKeeps(k) or not T.bestOnly) and not (T.feed.soldNote and held and key(held) == k) then C.Targets[k] = true end end
  for k in pairs(LIMITED) do C.Targets[k] = true end
  -- best only: nothing else is kept (the old Sushi / Night Market ticks go)
  if T.bestOnly then
    for k in pairs(C.Targets) do
      if ALL[k] and not mainKeeps(k) and not (feedIdx and T.feed.idx and T.feed.idx[k]) then C.Targets[k] = nil end
    end
  end
  -- an alt is bringing a Limited (Pecan Pie): the hands are emptied and kept empty for it - a good
  -- butter goes to an alt (sold after a minute if none can take it), anything else CHURN sells; with
  -- empty hands CHURN is paused so it buys nothing before the Limited is in. Once it is, CHURN runs
  -- and waxes it here (the only account that waxes a Limited).
  local bringing
  for _, s in ipairs(T.peers()) do if s.fresh and isLimited(s.holding) then bringing = s end end
  if bringing and not isLimited(held) then
    T.mode = bringing.name .. " is bringing " .. tostring(bringing.holding) .. " - hands kept free"
    if held and held ~= "" then
      SAB.S.running = true
      if T.isFeed(held) then
        local a = os.clock() >= (T.feed.globalWait or 0) and pickAlt(held) or nil
        if a then give(a) return end
        T.feed.limHeld = T.feed.limHeld or os.clock()
        if os.clock() - T.feed.limHeld > 60 and T.bestOnly and isTop(held) then
          -- (the best butter is never sold: waxed here as soon as a station is free)
          C.NoWax = false
        elseif os.clock() - T.feed.limHeld > 60 then -- nobody takes it: CHURN sells it
          C.Targets[key(held)] = nil
          if not T.feed.soldNote then T.feed.soldNote = true note("TEAM: nobody can take " .. tostring(held) .. " and a Limited is waiting - selling it") end
        end
      end
      return
    end
    T.feed.limHeld, T.feed.soldNote = nil, nil
    if not T.feed.limPause then T.feed.limPause = true note("TEAM LIMITED: hands kept free for " .. bringing.name .. "'s " .. tostring(bringing.holding) .. " (farm paused)") end
    SAB.S.running = false
    return
  end
  T.feed.limHeld = nil
  if T.feed.limPause then
    T.feed.limPause = false
    SAB.S.running = true
    note("TEAM LIMITED: " .. (isLimited(held) and (tostring(held) .. " is in - waxing it here") or "nobody is bringing one any more") .. " (farm on)")
  end
  -- the main waxes nothing of its own (it all goes to the alts) - except while a battle pass or guild
  -- quest asks for waxing, and a Limited (Pecan Pie) for its own stack
  local P, Cn = T.pass, clanState()
  -- (a pass quest is worth waxing for only below the pass's top rank: the main is at 20 of 20)
  local questWax = (P.live and P.need and (tonumber(P.rank) or 0) < T.PASS_TOP) or Cn.need
  -- (best only: a quest is done with the best butter, waxed by the rule below)
  if T.bestOnly then questWax = false end
  C.NoWax = not (isLimited(held) or questWax)
  -- its Auto Roll stops on Sushi only while some alt has a free station for one, on another butter
  -- only while an alt takes it now (or misses it in its index, or still buys upgrades and sells it)
  local sushiRoom = T.feed.on and pickAlt((T.bestOnly and BEST) or "sushi") ~= nil
  -- (v42/v43, the user Nov 29: the alts short of the best get it first - only those, never a full one;
  -- while every one of them is busy the main glaze-farms with it in the meantime)
  fillWatch(held)
  if T.bestOnly and T.bestFill then pcall(T.bestFill) end -- (v96: the main's own count was never read - always "0/150")
  -- every alt station busy: the main waxes its Sushis itself (the user, Nov 26) - its stack is full
  -- of Sushi, so each finish is a glaze ticket (a glazed one replaces a plain one; the old one goes to
  -- storage), with CHURN's own team switching (wax team to place, glaze team before a finish)
  -- (the stack count may wait on the server: worked out before WaxOk is touched, so CHURN never sees
  -- it empty in between)
  -- (v93, the user Dec 14 14:39: "The main should always wax for itself first ... This has been
  -- established for a while now.") Its stack is full of Mooncakes, but a finish that comes out glazed
  -- replaces a plain one (120 of 144 plain): every Mooncake it rolls is waxed here while a station is
  -- free; an alt gets one only when every station here is busy and the alt has one free.
  -- getgenv().SAB_TEAM_MAINFEEDFIRST = true: the old order (alts short of them first).
  local mainFirst = T.bestOnly and (G.SAB_TEAM_MAINFEEDFIRST ~= true or T.mainWantsBest())
  if not T.bestOnly then C.WaxOk = (not sushiRoom) and TOP or nil end
  local myFree = freeStations()
  if T.bestOnly then
    -- the best butter: waxed here while the stack still has room for more of them (the main first),
    -- after that only while no alt has a station for it; plus whatever this account misses in its
    -- index (CHURN's AUTO INDEX keeps it: waxed once)
    local W = {}
    T.paused = T.waxPause()
    if BEST and (mainFirst or not sushiRoom) and not T.paused then W[BEST] = true end
    for k in pairs(SAB.IX and SAB.IX.need or {}) do if ALL[k] then W[k] = true end end
    C.WaxOk = W
    -- its own index too (every row is +1% income): one of each waxed once, only while a station is free
    -- (with none free CHURN would buy one with nowhere to put it)
    C.AutoIndex = myFree > 0
  end
  local changed = false
  local takers, poor = {}, false
  for _, s in ipairs(T.peers()) do
    if s.fresh and s.role == "alt" and T.feed.on then
      if tostring(s.upmax) ~= "true" and not T.bestOnly then poor = true end
      if (s.free or 0) > 0 then
        -- (best only: of what it takes only the best butter counts - an older team.lua still says Sushi)
        for x in tostring(s.takes):gmatch("[^,]+") do if not T.bestOnly or x == BEST then takers[x] = true end end
        if feedIdx or not T.bestOnly then for x in tostring(s.want):gmatch("[^,]+") do takers[x] = true end end
      end
    end
  end
  for k in pairs(GOOD) do
    -- (a Sushi is always kept: rolled away it is gone, held it waits a few minutes for a station)
    local want = (isTop(k) or takers[k] or poor) and not (T.feed.soldNote and held and key(held) == k)
    if T.bestOnly and not mainKeeps(k) then want = false end
    if (C.Targets[k] == true) ~= want then C.Targets[k] = want or nil changed = true end
  end
  -- index butters an alt misses (not the good ones): kept and brought too
  T.feed.idx = T.feed.idx or {}
  for k in pairs(T.feed.idx) do if not takers[k] and not (held and key(held) == k) then T.feed.idx[k] = nil C.Targets[k] = nil changed = true end end
  for k in pairs(takers) do
    if ALL[k] and not GOOD[k] and not LIMITED[k] and not T.feed.idx[k] and not (T.feed.soldNote and held and key(held) == k) then
      T.feed.idx[k] = true C.Targets[k] = true changed = true
    end
  end
  if changed and os.clock() - (T.feed.syncAt or 0) > 20 then T.feed.syncAt = os.clock() pcall(SAB.IX.compute) pcall(SAB.IX.sync, true) end
  if mainFirst and held and key(held) == BEST and myFree > 0 and not T.paused then
    -- the main's own stack first: CHURN places it here (WaxOk)
    if C.Campfire then C.Campfire = false end
    if seated() then standUp() end
    T.mode = ("waxing the %s here (my stack: %d/%d best)"):format(tostring(held), T.fill.best, T.fill.cap)
    return
  end
  if T.isFeed(held) and os.clock() >= (T.feed.globalWait or 0) then
    local to = T.feed.on and pickAlt(held) or nil
    if to then give(to) T.feed.heldSince = nil return end
  end
  if T.isFeed(held) and isTop(held) then
    -- a Sushi is never sold: no alt has room, so it is waxed here, or (every station of the main busy
    -- too) it waits in hand for the next free one
    T.feed.heldSince = T.feed.heldSince or os.clock()
    if T.bestOnly and T.paused then
      T.mode = ("holding the %s: stations kept free for the new butters (one of each)"):format(tostring(held))
      return
    elseif myFree > 0 then
      if C.Campfire then C.Campfire = false end
      if seated() then standUp() end
      T.mode = T.bestOnly and ("waxing a " .. tostring(held) .. " here (no alt short of them has a free station)") or "waxing a Sushi here (every alt station is busy)"
      return
    else
      T.mode = ("holding a %s for the next free station (%d s)"):format(tostring(held), math.floor(os.clock() - T.feed.heldSince))
    end
  elseif T.isFeed(held) then
    T.feed.heldSince = T.feed.heldSince or os.clock()
    if os.clock() - T.feed.heldSince > 90 then
      -- nobody can take it: let CHURN sell it rather than block the crate and Auto Roll
      C.Targets[key(held)] = nil
      if not T.feed.soldNote then T.feed.soldNote = true note("TEAM: nobody can take " .. tostring(held) .. " - selling it") end
      T.mode = "selling " .. tostring(held) .. " (no alt can take it)"
      return
    end
  else
    T.feed.heldSince, T.feed.soldNote = nil, nil
  end
  -- (v96, Dec 24: v93's "the main waxes its own first" was missing here - it bought its best butter off the
  -- pad for FlamedYou2 four times with 15-24 of its own stations free)
  local ownFirst = mainFirst and myFree > 0 and not T.paused
  local alt = T.feed.on and not ownFirst and pickAlt() or nil
  -- a good butter on the pad while every station of mine is busy: CHURN will not buy it (nowhere to
  -- wax), so the feeder buys it and carries it to the alt
  local pn = padName()
  if not held and T.isFeed(pn) then alt = T.feed.on and not (ownFirst and key(pn) == BEST) and pickAlt(pn) or nil end
  if alt and not held and T.isFeed(pn) then
    local b = buyPrompt()
    -- never without the money: a short buy makes the server offer the butter for Robux
    local price = SI[pn] and tonumber(SI[pn].price)
    -- (audit Dec 14: an unreadable price counts as short too - never a buy that could open a Robux offer)
    if not price or money() < price then b = nil T.mode = "saving for the " .. tostring(pn) end
    if b and b.Enabled then
      SAB.S.running = false
      standUp()
      task.wait(0.3)
      local part = b.Parent:IsA("Attachment") and b.Parent.Parent or b.Parent
      local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
      if hrp and part:IsA("BasePart") then hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 3)) end
      task.wait(0.6)
      pcall(fireproximityprompt, b)
      local t0 = os.clock()
      repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 5
      SAB.S.running = true
      held = LP:GetAttribute("SquishyEquipped")
      if held then note("TEAM: bought " .. tostring(held) .. " for " .. alt.name) give(alt) return end
      note("TEAM: could not buy the " .. tostring(pn) .. " on the pad")
    end
  end
  if alt then T.feed.selfFarm = nil end
  if alt and not held then
    -- an alt can use one: stand up so the crate opens and Auto Roll rolls; the next good one is bought
    if not T.feed.standing then
      T.feed.standing, T.feed.since = true, os.clock()
      note(("TEAM: rolling for %s (%d free station(s), $%.3g)"):format(alt.name, alt.free or 0, tonumber(alt.cash) or 0))
    end
    if C.Campfire then C.Campfire = false end
    if seated() then standUp() end
    T.mode = "feeding " .. alt.name
  else
    if T.feed.standing then
      T.feed.standing = false
      note("TEAM: no alt has room" .. (myFree > 0 and " - farming here" or " - back to the campfire"))
    end
    if Cn.inClan and (Cn.left.pull or 0) > 0 then
      -- a guild "pull the lever" quest: CHURN pulls it itself, which the campfire seat would hold up
      if C.Campfire then C.Campfire = false end
      if seated() then standUp() end
      T.mode = "guild quest: pulling the lever"
      return
    end
    if myFree > 0 then
      -- every alt is full: the main farms for itself (rolls, buys and waxes Sushi with its teams)
      if C.Campfire then C.Campfire = false end
      if seated() then standUp() end
      if not T.feed.selfFarm then T.feed.selfFarm = true note(("TEAM: farming here (%d station(s) free)"):format(myFree)) end
      T.mode = ("farming here: rolling for %s (%d of my stations free)"):format(T.bestOnly and tostring(BEST) or "Sushi", myFree)
      return
    end
    if not C.Campfire then C.Campfire = true SAB.CF.nextAt = 0 end
    T.mode = (held and isTop(held)) and T.mode or (T.isFeed(held) and ("holding " .. tostring(held) .. ", no alt has room") or "campfire")
  end
end


T.mainTick = mainTick


---------------------------------------------------------------- pets: the factory on the main
-- The user's plan (Nov 26):
--  * every account adopts (and wishes) the target pets = every account's plan pets together;
--  * the alts' spare copies go to the main, which fuses each 3 into a Big (Fuse Pass);
--  * a Big stays on the main only while its own plan wants one; otherwise it goes to the alt with
--    the fewest of that pet (then the one with the weakest pets);
--  * an alt with 3 spare Bigs of a pet sends them; the main fuses the Huge and sends it back to it
--    (owed, remembered in SAB/team/owed.txt);
--  * "spare" = not in any saved team, not worn, not named: a team is never weakened by a trade;
--    a saved team left pointing at a pet that is gone is re-saved by CHURN's AUTO BUILD.
-- The main is the only one that starts trades: it reads every account's pets (each Player's
-- PetsData is visible to every client), writes the order to SAB/team/trade_<alt>.txt, invites,
-- and both sides add exactly what the order says. An alt adds only spare pets, only for the main.
T.pet = { tickAt = -1e9, msg = "", sent = 0, got = 0, trades = 0, fused = 0, nextAt = 0, auto = true }
-- (v48, Dec 5) pet trading off across rejoins while SAB/team/pets_off.txt exists (the user paused trades
-- during the admin abuse / update: the freezes hit the accounts that were trading)
pcall(function() local ok, t = pcall(readfile, "SAB/team/pets_off.txt") if ok and type(t) == "string" and t ~= "" then T.pet.auto = false end end)
T.tr = { active = false, state = nil, closed = nil }
local HS = game:GetService("HttpService")
local function SABx() return G.SAB end
local function petD() local S0 = SABx() return S0 and S0.PX and S0.PX.data() end
local function trRemote(n) return RS:FindFirstChild(n, true) end
local function trReq(...)
  local r = trRemote("TradeRequest")
  if not r then return nil end
  local ok, v = pcall(r.InvokeServer, r, ...)
  return ok and v or nil
end
local function decodePets(pl) -- any player's pets (the attribute replicates to every client)
  local raw = pl and pl:GetAttribute("PetsData")
  if type(raw) ~= "string" then return nil end
  local ok, d = pcall(function() return HS:JSONDecode(raw) end)
  return ok and type(d) == "table" and d or nil
end
local function teamSet(d) -- ids in a saved team or worn: never traded or fused away by the factory
  local s = {}
  for _, tm in ipairs(d and d.teams or {}) do for _, id in ipairs(tm.pets or {}) do s[tostring(id)] = true end end
  for _, id in ipairs(d and d.equipped or {}) do s[tostring(id)] = true end
  return s
end
-- this account's pets by name and size: all ids, and the spare ones
local function inventory(d)
  local keep = teamSet(d)
  local arriving = {}
  for _, id in ipairs(d and d.arriving or {}) do arriving[tostring(id)] = true end
  local inv = {}
  for _, p in ipairs(d and d.pets or {}) do
    local id = tostring(p.id)
    if not arriving[id] then
      local v = p.variant or ""
      local e = inv[p.name] or { all = { [""] = 0, Big = 0, Huge = 0 }, spare = { [""] = {}, Big = {}, Huge = {} } }
      inv[p.name] = e
      e.all[v] = (e.all[v] or 0) + 1
      if not keep[id] and not p.locked and not (p.nickname and p.nickname ~= "") and not p.named and e.spare[v] then table.insert(e.spare[v], id) end
    end
  end
  return inv
end
T.inventory = inventory
local function isOurs(userId)
  local pl = Players:GetPlayerByUserId(tonumber(userId) or -1)
  if not pl then return false end
  if pl.Name == MAIN then return true end
  local ok = pcall(readfile, DIR .. "/" .. pl.Name .. ".txt")
  return ok
end
local function planList()
  local S0 = SABx()
  local plan = S0 and S0.FU and S0.FU.dream()
  local t = {}
  for n in pairs(plan or {}) do t[#t + 1] = n end
  table.sort(t)
  return t
end
T.planList = planList
-- (v58, the user Dec 8: "give the alts huge whale + some luck or whatever makes most sense") every alt
-- keeps this many Huges of these from the main's stock (21 Huge Star Whales on Dec 8): one Huge Star
-- Whale is +50% roll speed by itself (0.35 x 1.75, at the Huge cap 0.5) - Derby lever pulls.
-- getgenv().SAB_TEAM_ALTGIVE overrides ({} = none).
T.ALTGIVE = G.SAB_TEAM_ALTGIVE or { StarWhale = 1 }
-- (v59, the user Dec 10: "make sure the script buys [the Nebula Seahorse] and ... has at least one huge on
-- each account and then on one of the alts ... 7 in total ... there shouldn't be any more huge of those
-- on any account") Exact Huge counts per account (default = every account): bought, wished and fused
-- up to these and no further - not the open-ended Exotic / Cosmic flow. trashgame6o9 holds the 7 (the
-- alt with the most free pet room, 15/70 on Dec 10). getgenv().SAB_TEAM_PETGOALS overrides.
T.PETGOALS = G.SAB_TEAM_PETGOALS or { NebulaSeahorse = { default = 1, trashgame6o9 = 7 } }
local function petGoalFor(n, who)
  local g = T.PETGOALS[n]
  if not g then return nil end
  return tonumber(g[who]) or tonumber(g.default) or 0
end
T.petGoalFor = petGoalFor
local function goalText() -- this account's plan as pet:regular/Big/Huge counts (read by the main)
  local S0 = SABx()
  local out, seen = {}, {}
  for _, n in ipairs(planList()) do
    local g = S0.FU.goal(n)
    if g then
      local h = g.Huge or 0
      if T.role == "alt" and T.ALTGIVE[n] then h = math.max(h, tonumber(T.ALTGIVE[n]) or 0) seen[n] = true end
      if T.PETGOALS[n] then h = petGoalFor(n, T.me) seen[n] = true end
      out[#out + 1] = ("%s:%d/%d/%d"):format(n, g[""] or 0, g.Big or 0, h)
    end
  end
  if T.role == "alt" then
    for n, c in pairs(T.ALTGIVE) do if not seen[n] then out[#out + 1] = ("%s:0/0/%d"):format(n, tonumber(c) or 0) end end
  end
  for n in pairs(T.PETGOALS) do if not seen[n] then out[#out + 1] = ("%s:0/0/%d"):format(n, petGoalFor(n, T.me)) end end
  return table.concat(out, ";")
end
T.goalText = goalText
local function parseGoal(txt)
  local g = {}
  for n, r, b, h in tostring(txt or ""):gmatch("([%w_]+):(%d+)/(%d+)/(%d+)") do g[n] = { [""] = tonumber(r), Big = tonumber(b), Huge = tonumber(h) } end
  return g
end
-- THE MAIN'S PET STORAGE (the user, Nov 29): 15 Huge Unicorns and 10 Huge Rainbow Parrots (Parrot), the
-- rest Huge Star Whales (every one the team gets, any size, comes to the main and stays there). The
-- Exotic Huges the main makes go to FlamedYou2 until its storage is full, then the other alts; the main
-- keeps them only when every alt is full (and those its own best teams wear).
-- getgenv().SAB_TEAM_MAINSTOCK / SAB_TEAM_MAINALL override these.
-- (v45, the user Dec 2: "make it so the account has 30 huge unicorns in total ... raising the cap to 215
-- and filling it with only huge unicorns" - see T.MAIN_EXTRA)
T.MAINSTOCK = G.SAB_TEAM_MAINSTOCK or { Unicorn = 30, Parrot = 10 }
T.MAINALL = G.SAB_TEAM_MAINALL or { StarWhale = true }
-- (the user, Nov 29 14:55: "flip it" - every Exotic and Star Whale comes to the main, any size, is fused on
-- to Huge there and stays; only once the main is full do they stay on the alts. "alts" = the 12:13 rule:
-- the main's Exotic Huges past MAINKEEP go out to FlamedYou2 first. getgenv().SAB_TEAM_EXOTIC_FLOW.)
T.EXOTIC_FLOW = G.SAB_TEAM_EXOTIC_FLOW or "main"
-- (the user, Nov 29 15:06: once the main holds 200 of its 240, only Huge Star Whales stay on it - they may
-- go past 200 - and the Exotic Huges past that go to the alts, FlamedYou2 first. So the main's room for
-- everything else is 200 minus its whales; Exotic copies / Bigs still come to it to be fused on, the
-- Huges they make go out. getgenv().SAB_TEAM_MAIN_CAP.)
T.MAIN_CAP = tonumber(G.SAB_TEAM_MAIN_CAP) or 200
-- (v45, the user Dec 2: the cap goes to 215 and the 15 more are for Huge Unicorns only: Unicorns past the
-- first 15 Huge ones, up to 30, take none of the 200; nor do the Unicorn copies / Bigs on their way to
-- being fused into those Huges. Exotics still overflow to the alts past 200, whales past it all.)
T.MAIN_EXTRA = G.SAB_TEAM_MAIN_EXTRA or { Unicorn = 15 }
local function mainRoomOf(d)
  local total, whales = 0, 0
  local huge, small = {}, {}
  for _, p in ipairs(d and d.pets or {}) do
    total = total + 1
    if T.MAINALL[p.name] then whales = whales + 1
    elseif p.variant == "Huge" then huge[p.name] = (huge[p.name] or 0) + 1
    else small[p.name] = (small[p.name] or 0) + 1 end
  end
  local free = 0
  for n, x in pairs(T.MAIN_EXTRA) do
    x = tonumber(x) or 0
    local base = math.max(0, (tonumber(T.MAINSTOCK[n]) or x) - x)
    local h = huge[n] or 0
    if h < (tonumber(T.MAINSTOCK[n]) or x) then free = free + (small[n] or 0) end
    free = free + math.min(x, math.max(0, h - base))
  end
  local cap = math.max(0, T.MAIN_CAP - whales)
  return cap - (total - whales - free), total, whales -- (room left for non-whales: below 0 = that many too many)
end
T.mainRoomOf = mainRoomOf
T.ALT_PET_FREE = 5 -- (room each alt keeps for its own adopting / copies)
-- (the user, Nov 29 12:29: "keep whatever I have on main as is, but any new one should go to an alt" -
-- the Exotic Huges the main had then stay; only ones made after go out. getgenv().SAB_TEAM_MAINKEEP.)
T.MAINKEEP = G.SAB_TEAM_MAINKEEP or { Eagle = 17, Elephant = 26, Goldfish = 20, Snail = 25, Triceratops = 22 }
local function mainGoal()
  local g = parseGoal(goalText())
  for n, c in pairs(T.EXOTIC_FLOW == "alts" and T.MAINKEEP or {}) do
    g[n] = g[n] or { [""] = 0, Big = 0, Huge = 0 }
    g[n].Huge = math.max(g[n].Huge or 0, tonumber(c) or 0)
  end
  for n, c in pairs(T.MAINSTOCK) do
    g[n] = g[n] or { [""] = 0, Big = 0, Huge = 0 }
    g[n].Huge = math.max(g[n].Huge or 0, tonumber(c) or 0)
  end
  -- (v59) goalText already holds the PETGOALS count for the main (exact, not "at least")
  return g
end
T.mainGoal = mainGoal
local VW = { [""] = 1, Big = 3, Huge = 9 }
local function petScore()
  local d = petD()
  local I = SABx() and SABx().PX.info()
  local sc = 0
  for _, p in ipairs(d and d.pets or {}) do
    local inf = I and I.Pets[p.name]
    sc = sc + (VW[p.variant or ""] or 1) * math.max(1, math.log10(math.max(10, tonumber(inf and inf.price) or 10)))
  end
  return math.floor(sc)
end
T.petScore = petScore
-- Rarity: Common < Rare < Epic < Legendary < Mythic < Exotic < Cosmic (PetInfo.Rarities).
-- The user's rule (Nov 26): of the low ones (below Exotic) the team keeps only what the accounts' best
-- teams need - their plans' Huges, and the copies / Bigs still on the way to those Huges; the rest is
-- sold (it only takes room). Exotic and Cosmic are never sold: every account adopts and wishes them
-- for good and the main fuses them on to Huges (the Huge stock).
local function rarityRank(n)
  local S0 = SABx()
  local I = S0 and S0.PX.info()
  local p = I and I.Pets and I.Pets[n]
  if not p then return nil end
  for i, r in ipairs(I.Rarities or {}) do if r == p.rarity then return i, I.Rarities end end
  return nil
end
local function isHigh(n)
  local i, list = rarityRank(n)
  if not i then return false end
  local ex = 6
  for j, r in ipairs(list) do if r == "Exotic" then ex = j end end
  return i >= ex
end
-- (v62, the user Dec 10: "stop buying more exotics. Like keep what we have as it is, if something is normal
-- or big, delete those, just keep the huge only and stop buying any more exotic ... Once everyone has
-- ideal teams, change it to just cosmic farms and there's no limit ... just keep making huge of seahorse
-- and whales") Exotic: never adopted / wished / gathered for fusing; regular and Big ones are sold
-- (T.exoPurge, every account; worn ones once off); Exotic Huges are kept and still handed out as before.
-- Cosmic: no cap - the open-ended flow (copies to the main, fused, Huges handed on).
T.NOBUY = G.SAB_TEAM_NOBUY or { Exotic = true }
local function noBuy(n)
  local S0 = SABx()
  local I = S0 and S0.PX.info()
  local p = I and I.Pets and I.Pets[n]
  return p ~= nil and T.NOBUY[p.rarity] == true
end
T.noBuy = noBuy
T.isHigh = isHigh
-- what the main worked out (SAB/team/econ.txt): the pets wanted, what each account sells, which spare
-- pets would better another account's teams
local ECON = DIR .. "/econ.txt"
local function econRead()
  local ok, body = pcall(readfile, ECON)
  if not ok or type(body) ~= "string" then return nil end
  local e = { wanted = {}, sell = {}, useful = {}, short = {} }
  for k, v in body:gmatch("([%w_]+)=([^\n]*)") do
    if k == "t" then e.t = tonumber(v)
    elseif k == "wanted" then for n in v:gmatch("[^,]+") do e.wanted[n] = true end
    elseif k == "useful" then for id, who in v:gmatch("([^,:]+):([^,]+)") do e.useful[id] = who end
    elseif k == "short" then for n, a, h, b in v:gmatch("([%w_]+):([%w_]+):(%d+):(%d+)") do e.short[n] = e.short[n] or {} e.short[n][a] = { H = tonumber(h), B = tonumber(b) } end
    elseif k:find("^sell_") then local l = {} for id in v:gmatch("[^,]+") do l[#l + 1] = id end e.sell[k:sub(6)] = l end
  end
  e.fresh = e.t ~= nil and os.time() - e.t < 600
  return e
end
T.econRead = econRead
-- the pets the team adopts / trades / fuses: what the main says (else Exotic+Cosmic and this account's plan)
local function targets()
  local e = T.role == "main" and T.econ or econRead()
  if e and e.t and os.time() - e.t < 600 then return e.wanted end
  -- (v52, the user Dec 5: "make sure ... it doesn't wish or even buy stuff that isn't necessary
  -- anymore or at whatever point") no fresh list from the main: nothing is adopted or wished (it used
  -- to fall back to every Exotic / Cosmic and the whole plan)
  return {}
end
T.targets = targets
local function petTicks()
  if os.clock() - T.pet.tickAt < 60 then return end
  T.pet.tickAt = os.clock()
  local S0 = SABx()
  local P, I = S0.CFG.Pets, S0.PX.info()
  if not (I and I.Pets) then return end
  local want = targets()
  local on, off = 0, 0
  for n in pairs(I.Pets) do
    local w = P[n] or {}
    if tonumber(w.f) ~= -1 then -- (a pet the user marked KEEP is left as it is)
      local yes = want[n] == true
      if yes and not (w.b and w.w) then on = on + 1 elseif not yes and (w.b or w.w) then off = off + 1 end
      w.b, w.w = yes or nil, yes or nil
      w.s = (yes and isHigh(n)) or nil -- Exotic / Cosmic: adopted for good, not only up to the plan
      P[n] = (w.b or w.w or w.g or w.f or w.s) and w or nil
    end
  end
  if on + off > 0 then note(("TEAM PETS: adopt + wish on %d pet(s), off on %d (not needed)"):format(on, off)) end
end
T.petTicks = petTicks

-- what the main owes an alt (Huges for the Bigs it sent): SAB/team/owed.txt  "alt|pet|count"
local OWED = DIR .. "/owed.txt"
local function owedRead()
  local o = {}
  local ok, body = pcall(readfile, OWED)
  for a, n, c in tostring(ok and body or ""):gmatch("([%w_]+)|([%w_]+)|(%d+)") do
    o[a] = o[a] or {}
    o[a][n] = tonumber(c)
  end
  return o
end
local function owedWrite(o)
  local L = {}
  for a, t in pairs(o) do for n, c in pairs(t) do if c > 0 then L[#L + 1] = a .. "|" .. n .. "|" .. c end end end
  pcall(writefile, OWED, table.concat(L, "\n"))
end
T.owedRead = owedRead
local function owedFor(o, name) local c = 0 for _, t in pairs(o) do c = c + (t[name] or 0) end return c end

---------------------------------------------------------------- the team's pets as one store (worked out on the main)
-- Every 90 s the main reads every account's pets (PetsData replicates), saved teams, plan (its goal:
-- regular/Big/Huge per pet) and team slots, and works out, per pet:
--   shortfall  each account's plan Huges / Bigs it does not have yet;
--   spare      not in a saved team or worn, not named, beyond its own plan, and not in a team its own
--              pets would make right now (a pet that just came, not saved in a team yet);
--   wanted     Exotic / Cosmic always; a lower pet only while the shortfalls need more than is spare;
--   reserved   spare lower pets kept as the material for the shortfalls (the main's own first);
--   useful     a spare lower pet past that which would better another account's teams goes there;
--   sold       every other spare lower pet (the user's rule: they only take room).
-- Exotic / Cosmic are never sold: spare ones go to the main, which fuses them on (the Huge stock) and
-- hands Huges to the alts whose plans want them. SAB/team/econ.txt tells the alts the outcome.
local function petList(d)
  local arriving, out = {}, {}
  for _, id in ipairs(d and d.arriving or {}) do arriving[tostring(id)] = true end
  for _, p in ipairs(d and d.pets or {}) do
    if not arriving[tostring(p.id)] then out[#out + 1] = { id = tostring(p.id), name = p.name, variant = p.variant or "" } end
  end
  return out
end
local function bestIds(list, slots)
  local FU = SABx().FU
  local chosen = {}
  for _, r in ipairs({ "farm", "full", "glaze", "wax" }) do
    local ok, ids = pcall(FU.best, r, list, slots)
    for _, id in ipairs(ok and ids or {}) do chosen[tostring(id)] = true end
  end
  return chosen
end
T.bestIds = bestIds
local function accounts()
  local S0 = SABx()
  local out = {}
  local d = petD()
  if d then out[#out + 1] = { name = T.me, role = T.role, d = d, goal = T.role == "main" and mainGoal() or parseGoal(goalText()), slots = S0.FU.slots(), score = petScore() } end
  for _, s in ipairs(T.peers()) do
    if s.fresh and s.player then
      local dd = decodePets(s.player)
      if dd then out[#out + 1] = { name = s.name, role = s.role, d = dd, goal = parseGoal(s.goal), slots = tonumber(s.slots) or 3, score = tonumber(s.petScore) or 0, s = s } end
    end
  end
  for _, a in ipairs(out) do
    a.inv, a.keep, a.list = inventory(a.d), teamSet(a.d), petList(a.d)
    a.n, a.max = #(a.d.pets or {}), tonumber(a.d.maxOwned) or 60
  end
  return out
end
local UNIT = { [""] = 1, Big = 3, Huge = 9 } -- in copies (the main fuses with the Fuse Pass: 3 a step)
local ZERO = { [""] = 0, Big = 0, Huge = 0 }
T.sellOn = not G.SAB_TEAM_SELL_OFF -- (a dry run: set getgenv().SAB_TEAM_SELL_OFF before loading)
local function econCompute()
  local acc = accounts()
  if #acc == 0 then return nil end
  local I = SABx().PX.info()
  local e = { t = os.time(), wanted = {}, sell = {}, useful = {}, short = {}, move = {}, reserved = 0, mainBest = {} }
  for _, a in ipairs(acc) do
    a.best = bestIds(a.list, a.slots)
    if a.role == "main" then e.mainBest = a.best end
  end
  local names = {}
  for _, a in ipairs(acc) do for n in pairs(a.inv) do names[n] = true end for n in pairs(a.goal) do names[n] = true end end
  local surplus = {}
  local function moveTo(a, id) if a.role == "alt" then e.move[a.name] = e.move[a.name] or {} table.insert(e.move[a.name], id) end end
  local exoRoom = math.huge
  for _, a in ipairs(acc) do if a.role == "main" then exoRoom = mainRoomOf(a.d) end end
  e.exoRoom = exoRoom
  for n in pairs(names) do
    if I and I.Pets and I.Pets[n] then
      local high = isHigh(n) -- (v62: the PETGOALS counts are minimums again - no cap on Cosmics)
      local nb = noBuy(n) -- (v62: an Exotic: never bought, its copies / Bigs are sold where they are)
      local needU, short = 0, {}
      for _, a in ipairs(acc) do
        local g = a.goal[n] or ZERO
        local al = (a.inv[n] and a.inv[n].all) or ZERO
        local sH = math.max(0, (g.Huge or 0) - al.Huge)
        local xH = math.max(0, al.Huge - (g.Huge or 0))
        local sB = math.max(0, (g.Big or 0) - al.Big - xH)
        local xB = math.max(0, al.Big + xH - (g.Big or 0))
        local sP = math.max(0, (g[""] or 0) - al[""] - xB)
        if sH + sB > 0 then short[a.name] = { H = sH, B = sB } end
        needU = needU + sH * UNIT.Huge + sB * UNIT.Big + sP
      end
      if next(short) then e.short[n] = short end
      local pool = {}
      for _, a in ipairs(acc) do
        local inv = a.inv[n]
        if inv then
          local g = a.goal[n] or ZERO
          for _, v in ipairs({ "Huge", "Big", "" }) do
            local keepMore = math.max(0, (g[v] or 0) - (inv.all[v] - #inv.spare[v]))
            for i, id in ipairs(inv.spare[v]) do
              if i > keepMore and not a.best[id] then pool[#pool + 1] = { a = a, id = id, v = v, u = UNIT[v] } end
            end
          end
        end
      end
      table.sort(pool, function(x, y) if (x.a.role == "main") ~= (y.a.role == "main") then return x.a.role == "main" end return x.u > y.u end)
      local have = 0
      for _, x in ipairs(pool) do have = have + x.u end
      if (high or needU > have) and not nb then e.wanted[n] = true end
      local res = 0
      for _, x in ipairs(pool) do
        if nb and x.v ~= "Huge" then
          -- (v62) not gathered: T.exoPurge sells it where it is
        elseif high then
          -- Exotic / Cosmic copies and Bigs: to the main (it fuses them on); an Exotic Huge stays on the
          -- alt it is on (the main hands them out); a Star Whale of any size goes to the main (it keeps them)
          if x.v ~= "Huge" or T.MAINALL[n] then moveTo(x.a, x.id)
          elseif T.EXOTIC_FLOW == "main" and x.a.role == "alt" and exoRoom > 0 then exoRoom = exoRoom - 1 moveTo(x.a, x.id) end
        elseif res < needU then res = res + x.u e.reserved = e.reserved + 1 moveTo(x.a, x.id)
        else surplus[x.id] = { a = x.a, name = n, v = x.v } end
      end
    end
  end
  -- (v51, the user Dec 5: "make sure all the pets that are mythic and below get dealt with ... get all
  -- the huges ... and then after all that has settled, continue with the exotics and cosmics") While a
  -- Huge or Big of a pet below Exotic is still missing anywhere, no Exotic / Cosmic is adopted or wished
  -- (the pen's share goes to the missing ones); copies already owned still go to the main to be fused.
  if G.SAB_TEAM_LOWFIRST ~= false then
    local low = false
    for n in pairs(e.short) do if not isHigh(n) then low = true end end
    if low then
      for n in pairs(e.wanted) do if isHigh(n) and not e.short[n] then e.wanted[n] = nil end end
      e.lowFirst = true
    end
  end
  -- a spare lower pet that would better an alt's teams goes there (the weakest accounts first)
  table.sort(acc, function(x, y) return (x.score or 0) < (y.score or 0) end)
  for _, a in ipairs(acc) do
    if a.role == "alt" and a.n < a.max - 2 then
      local list, from = {}, {}
      for _, p in ipairs(a.list) do list[#list + 1] = p end
      for id, x in pairs(surplus) do
        if x.a ~= a then list[#list + 1] = { id = "x" .. id, name = x.name, variant = x.v } from["x" .. id] = id end
      end
      for cid in pairs(bestIds(list, a.slots)) do
        local id = from[cid]
        local x = id and surplus[id]
        if x then
          surplus[id] = nil
          if x.a.role == "main" then e.useful[id] = a.name else moveTo(x.a, id) end
        end
      end
    end
  end
  for id, x in pairs(surplus) do
    e.sell[x.a.name] = e.sell[x.a.name] or {}
    table.insert(e.sell[x.a.name], id)
    e.sellNames = e.sellNames or {}
    local k = x.a.name .. ": " .. SABx().PX.nice(x.name, x.v)
    e.sellNames[k] = (e.sellNames[k] or 0) + 1
  end
  -- Huges owed for Bigs an alt sent: only while that alt still lacks one
  local o = owedRead()
  local changed = false
  for who, t in pairs(o) do
    for n, c in pairs(t) do
      local sh = e.short[n] and e.short[n][who]
      if c > 0 and not (sh and sh.H > 0) then t[n] = 0 changed = true end
    end
  end
  if changed then owedWrite(o) end
  local L = { "t=" .. e.t }
  local w = {} for n in pairs(e.wanted) do w[#w + 1] = n end table.sort(w)
  L[#L + 1] = "wanted=" .. table.concat(w, ",")
  local sh = {} for n, t in pairs(e.short) do for who, v in pairs(t) do sh[#sh + 1] = ("%s:%s:%d:%d"):format(n, who, v.H, v.B) end end
  L[#L + 1] = "short=" .. table.concat(sh, ",")
  if e.lowFirst then L[#L + 1] = "lowfirst=1" end
  for who, l in pairs(e.sell) do L[#L + 1] = "sell_" .. who .. "=" .. table.concat(l, ",") end
  for who, l in pairs(e.move) do L[#L + 1] = "move_" .. who .. "=" .. table.concat(l, ",") end
  pcall(writefile, ECON, table.concat(L, "\n"))
  return e
end
T.econCompute = econCompute
local function econ()
  if T.role ~= "main" then return T.econ end
  if T.econBusy or (T.econ and not T.econ.dirty and os.time() - (T.econ.t or 0) < 90) then return T.econ end
  T.econBusy = true
  local ok, e = pcall(econCompute)
  T.econBusy = false
  if ok and e then T.econ = e elseif not ok then note("TEAM PETS: working out the pets failed: " .. tostring(e)) end
  return T.econ
end
T.econNow = function() if T.econ then T.econ.dirty = true end return econ() end

-- selling (every account, its own pets only): what the main's list says, checked again here first
T.sold = { n = 0, at = 0, cash = 0 }
local function sellTick()
  if not T.sellOn or T.tr.active or os.clock() < T.sold.at then return end
  T.sold.at = os.clock() + 40
  local e = T.role == "main" and T.econ or econRead()
  if not (e and e.t and os.time() - e.t < 300) then return end
  local list = e.sell[T.me]
  if not list or #list == 0 then return end
  -- (v51) the adopt / wish choices first: a pet sold here must not be wished for again (Dec 5: the main
  -- sold its spare Jellyfish, then wished 5 times for one before the next choices came)
  T.pet.tickAt = -1e9
  pcall(T.petTicks)
  local S0 = SABx()
  local d = petD()
  if not d then return end
  local keep = teamSet(d)
  local byId = {}
  for _, p in ipairs(d.pets or {}) do byId[tostring(p.id)] = p end
  local mine = bestIds(petList(d), S0.FU.slots())
  local ids, what = {}, {}
  for _, id in ipairs(list) do
    local p = byId[tostring(id)]
    -- never: in a team / worn, named, Exotic or Cosmic, an unknown pet, or one this account's teams would take
    if p and #ids < 20 and not keep[tostring(id)] and not mine[tostring(id)] and not p.locked and not p.named and not (p.nickname and p.nickname ~= "")
      and rarityRank(p.name) and not isHigh(p.name) then
      ids[#ids + 1] = tostring(id)
      local k = S0.PX.nice(p.name, p.variant or "")
      what[k] = (what[k] or 0) + 1
    end
  end
  if #ids == 0 then return end
  local before = money()
  local r = S0.PX.call("sellMany", { ids = ids })
  if type(r) == "table" and r.ok then
    T.sold.n = T.sold.n + #ids
    local parts = {} for k, c in pairs(what) do parts[#parts + 1] = c .. "x " .. k end table.sort(parts)
    note(("TEAM PETS: sold %d spare pet(s): %s"):format(#ids, table.concat(parts, ", ")))
    T.sold.cash = T.sold.cash + math.max(0, money() - before)
    if T.role == "main" and T.econ then T.econ.dirty = true end
  else
    note("TEAM PETS: selling refused: " .. tostring(type(r) == "table" and (r.reason or r.text) or r))
    T.sold.at = os.clock() + 300
  end
end
T.sellTick = sellTick
-- (v62) the Exotic regular / Big pets go (the user: "if something is normal or big, delete those, just keep
-- the huge only"): sold, 20 at a time, never a worn / team one (that one goes once the teams are rebuilt
-- without it), a named one, or anything Huge.
T.purge = { at = 0, n = 0 }
function T.exoPurge()
  if not T.sellOn or T.tr.active or os.clock() < T.purge.at or G.SAB_TEAM_EXOPURGE == false then return end
  T.purge.at = os.clock() + 60
  local S0 = SABx()
  local d = petD()
  if not d then return end
  local keep = teamSet(d)
  local ids, what = {}, {}
  for _, p in ipairs(d.pets or {}) do
    local id = tostring(p.id)
    if #ids < 20 and noBuy(p.name) and (p.variant or "") ~= "Huge" and not keep[id] and not p.named
      and not p.locked and not (p.nickname and p.nickname ~= "") then
      ids[#ids + 1] = id
      local k = S0.PX.nice(p.name, p.variant or "")
      what[k] = (what[k] or 0) + 1
    end
  end
  if #ids == 0 then return end
  local r = S0.PX.call("sellMany", { ids = ids })
  if type(r) == "table" and r.ok then
    T.purge.n = T.purge.n + #ids
    local parts = {} for k, c in pairs(what) do parts[#parts + 1] = c .. "x " .. k end table.sort(parts)
    note(("TEAM PETS: removed %d Exotic regular/Big pet(s) (Huges kept): %s"):format(#ids, table.concat(parts, ", ")))
    if T.role == "main" and T.econ then T.econ.dirty = true end
  else
    note("TEAM PETS: Exotic removal refused: " .. tostring(type(r) == "table" and (r.reason or r.text) or r))
    T.purge.at = os.clock() + 600
  end
end

-- the main's fusing: one fuse a tick, its own spare pets only (never one in a team or its best teams)
local function mainFuse()
  local S0 = SABx()
  local FU, PX, TM = S0.FU, S0.PX, S0.TM
  if TM.editing then return false end
  local d = PX.data()
  local e = T.econ
  if not (d and e) then return false end
  local inv = inventory(d)
  local needR, needB = FU.needFor(""), FU.needFor("Big")
  local owed = owedRead()
  local myGoal = mainGoal()
  local function fuse(ids, name, v, nv, why)
    TM.editing, TM.editingSince = true, (type(tick) == "function") and tick() or os.clock() -- (Dec 24: CHURN's clock; with os.clock its 120 s limit was over at once)
    local r = PX.call("fuse", { ids = ids })
    TM.editing, TM.nextTry = false, 0
    if type(r) == "table" and r.ok then
      T.pet.fused = T.pet.fused + 1
      note(("TEAM FUSE: %d %s -> %s (%s)"):format(#ids, PX.nice(name, v), PX.nice(name, nv), why))
      T.econ.dirty = true -- (the store changed)
      return true
    end
    note(("TEAM FUSE: %s failed: %s"):format(PX.nice(name, v), type(r) == "table" and tostring(r.reason) or "no answer"))
    T.pet.nextAt = os.clock() + 30
    return false
  end
  for name, en in pairs(inv) do
    local high = isHigh(name) and not noBuy(name) -- (v62: Cosmics fused on without a cap; Exotics not fused)
    local sh = e.short[name] or {}
    local hShort, bShort = 0, 0
    for _, x in pairs(sh) do hShort, bShort = hShort + x.H, bShort + x.B end
    if high or hShort + bShort > 0 then
      local g = myGoal[name] or ZERO
      local function spare(v)
        local l = {}
        local keepMore = math.max(0, (g[v] or 0) - (en.all[v] - #en.spare[v]))
        for i, id in ipairs(en.spare[v]) do if i > keepMore and not e.mainBest[id] then l[#l + 1] = id end end
        return l
      end
      local sP, sB, sH = spare(""), spare("Big"), spare("Huge")
      local uncovered = math.max(0, hShort + math.max(0, owedFor(owed, name) - hShort) - #sH)
      if #sB >= needB and (high or uncovered > 0) then
        local ids = {}
        for i = 1, needB do ids[i] = sB[i] end
        return fuse(ids, name, "Big", "Huge", high and (uncovered > 0 and "for an account's plan" or "Huge stock") or "for an account's plan")
      end
      if #sP >= needR and (high or uncovered * needB + bShort > #sB) then
        local ids = {}
        for i = 1, needR do ids[i] = sP[i] end
        return fuse(ids, name, "", "Big", "copies from the team")
      end
    end
  end
  return false
end
T.mainFuse = mainFuse

-- the trade with one alt. It gives what the main's list says should come to the main (material for
-- the plans, spare Exotic / Cosmic, pets that better another account's teams); it gets the Huges and
-- Bigs its plan lacks, and spare pets that better its teams.
local function planTrade(s, mainInv, owed, designated, mainFull)
  local d = decodePets(s.player)
  if not d then return nil end
  local e = T.econ
  local keep = teamSet(d)
  local owned = {}
  for _, p in ipairs(d.pets or {}) do owned[tostring(p.id)] = true end
  local give, get, gave = {}, {}, {}
  for _, id in ipairs((not mainFull) and e and e.move[s.name] or {}) do
    if #give < 6 and owned[id] and not keep[id] and not gave[id] then give[#give + 1] = id gave[id] = true end
  end
  for _, x in ipairs(designated) do if #get < 6 then get[#get + 1] = x.id end end
  return { alt = s, give = give, get = get, hugeFor = nil, size = #give + #get }
end
-- which spare pets of the main go to which alt: ones that better its teams, then the Huges (and Bigs)
-- its plan lacks - the biggest shortfall first, then the weakest pets
local function designate(mainInv, owed)
  local e = T.econ
  if not e then return {} end
  local needB = SABx().FU.needFor("Big")
  local out, taken, room, score = {}, {}, {}, {}
  for _, s in ipairs(T.peers()) do
    if s.role == "alt" and s.fresh and s.player then
      local dd = decodePets(s.player)
      room[s.name] = dd and ((tonumber(dd.maxOwned) or 60) - #(dd.pets or {}) - 1) or 0
      score[s.name] = tonumber(s.petScore) or 0
    end
  end
  local function hand(id, to, name, v)
    if room[to] and room[to] > 0 and not taken[id] then
      taken[id], room[to] = true, room[to] - 1
      out[#out + 1] = { alt = to, id = id, name = name, v = v }
      return true
    end
    return false
  end
  for id, to in pairs(e.useful) do hand(id, to) end
  local myGoal = mainGoal()
  for name, sh in pairs(e.short) do
    local en = mainInv[name]
    -- (a Star Whale stays on the main - but for the ALTGIVE ones each alt keeps, v58)
    if en and (not T.MAINALL[name] or T.ALTGIVE[name]) then
      local g = myGoal[name] or ZERO
      local hGiven = 0
      local hNeed = 0
      for who, x in pairs(sh) do if who ~= T.me then hNeed = hNeed + x.H end end
      for _, v in ipairs({ "Huge", "Big" }) do
        local keepMore = math.max(0, (g[v] or 0) - (en.all[v] - #en.spare[v]))
        local free = {}
        for i, id in ipairs(en.spare[v]) do if i > keepMore and not e.mainBest[id] and not taken[id] then free[#free + 1] = id end end
        if v == "Big" then
          -- the Bigs the main fuses on into the Huges still missing stay here
          local keepB = needB * math.max(0, hNeed - hGiven)
          for _ = 1, math.min(#free, keepB) do table.remove(free, 1) end
        end
        local list = {}
        for who, x in pairs(sh) do
          local n = v == "Huge" and x.H or x.B
          if T.MAINALL[name] then n = v == "Huge" and math.min(n, tonumber(T.ALTGIVE[name]) or 0) or 0 end
          if who ~= T.me and room[who] and n > 0 then list[#list + 1] = { who = who, n = n } end
        end
        table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return (score[a.who] or 0) < (score[b.who] or 0) end)
        local k = 1
        for _, x in ipairs(list) do
          for _ = 1, x.n do
            while free[k] and taken[free[k]] do k = k + 1 end
            if free[k] and hand(free[k], x.who, name, v) then k = k + 1 if v == "Huge" then hGiven = hGiven + 1 end end
          end
        end
      end
    end
  end
  -- the main's spare Exotic Huges (the user, Nov 29): FlamedYou2 first until its storage is full, then the
  -- other alts; never a Star Whale (MAINALL) or what its stock / own plan / own best teams keep
  -- the main flow: Exotic Huges leave the main only past its cap (200 minus its whales, the user 15:06)
  local overflow = math.huge
  if T.EXOTIC_FLOW == "main" then
    local room = mainRoomOf(petD())
    overflow = -room
    if overflow <= 0 then return out end
  end
  local order = {}
  for who in pairs(room) do order[#order + 1] = who end
  table.sort(order, function(a, b) if prio(a) ~= prio(b) then return prio(a) < prio(b) end return a < b end)
  local names = {}
  for name in pairs(mainInv) do if isHigh(name) and not T.MAINALL[name] then names[#names + 1] = name end end
  table.sort(names)
  for _, name in ipairs(names) do
    local en = mainInv[name]
    local g = myGoal[name] or ZERO
    local keepMore = math.max(0, (g.Huge or 0) - (en.all.Huge - #en.spare.Huge))
    for i, id in ipairs(en.spare.Huge) do
      if overflow > 0 and i > keepMore and not e.mainBest[id] and not taken[id] then
        for _, who in ipairs(order) do
          if (room[who] or 0) > T.ALT_PET_FREE and hand(id, who, name, "Huge") then overflow = overflow - 1 break end
        end
      end
    end
  end
  return out
end
T.designate = designate

-- the game's trade events (both sides)
local function trListen()
  local ev = trRemote("TradeEvent")
  if not ev then return end
  T.conns[#T.conns + 1] = ev.OnClientEvent:Connect(function(a1, a2, a3, a4)
    if not T.alive then return end
    if a1 == "invite" then
      -- an alt answers only the main, and only with an order of its own waiting
      local pl = Players:GetPlayerByUserId(tonumber(a2) or -1)
      if T.role == "alt" and pl and pl.Name == MAIN and not T.tr.active then
        local ok, body = pcall(readfile, DIR .. "/trade_" .. T.me .. ".txt")
        local o = {}
        for k, v in tostring(ok and body or ""):gmatch("(%w+)=([^\n]*)") do o[k] = v end
        if tonumber(o.t) and os.time() - tonumber(o.t) < 90 then
          o.giveL, o.getL = {}, {}
          for id in tostring(o.give or ""):gmatch("[^,]+") do o.giveL[#o.giveL + 1] = id end
          for id in tostring(o.get or ""):gmatch("[^,]+") do o.getL[#o.getL + 1] = id end
          T.tr.active, T.tr.role, T.tr.order, T.tr.state, T.tr.closed, T.tr.since, T.tr.added = true, "alt", o, nil, nil, os.clock(), {}
          task.spawn(function() trReq("answer", a2, true) end)
        end
      end
    elseif a1 == "state" and type(a2) == "table" then
      T.tr.state = a2
      if T.tr.role == "alt" and T.tr.order then
        local o = T.tr.order
        local d = petD()
        local keep = teamSet(d)
        local owned = {}
        for _, p in ipairs(d and d.pets or {}) do owned[tostring(p.id)] = true end
        local inMine = {}
        for _, it in ipairs(a2.mine or {}) do inMine[tostring(type(it) == "table" and it.id or it)] = true end
        -- add what the order asks of us (spare pets only)
        for _, id in ipairs(o.giveL) do
          if owned[id] and not keep[id] and not inMine[id] and not T.tr.added[id] then
            T.tr.added[id] = true
            task.spawn(function() trReq("add", id) end)
          end
        end
        -- ready when what we expect from the main is in, nothing of ours from a team is offered
        local inTheirs = {}
        for _, it in ipairs(a2.theirs or {}) do inTheirs[tostring(type(it) == "table" and it.id or it)] = true end
        local allIn = true
        for _, id in ipairs(o.getL) do if not inTheirs[id] then allIn = false end end
        local teamOffered = false
        for id in pairs(inMine) do if keep[id] then teamOffered = true end end
        if allIn and not teamOffered and not a2.myReady and (a2.lockedUntil or 0) <= workspace:GetServerTimeNow() then
          task.spawn(function() trReq("ready", true, a2.revision) end)
        end
      end
    elseif a1 == "closed" then
      T.tr.closed = { text = a2, ok = a3 == true, items = a4 }
      if T.tr.role == "alt" then
        if a3 == true then T.pet.got = T.pet.got + 1 note("TEAM TRADE with the main: " .. tostring(a2)) end
        T.tr.active, T.tr.role, T.tr.order = false, nil, nil
      end
    end
  end)
end

-- the main runs one trade: order file, invite, its own side, ready, done
local function runTrade(plan)
  local s = plan.alt
  T.tr.active, T.tr.role, T.tr.state, T.tr.closed, T.tr.since = true, "main", nil, nil, os.clock()
  local path = DIR .. "/trade_" .. s.name .. ".txt"
  pcall(writefile, path, ("t=%d\ngive=%s\nget=%s\n"):format(os.time(), table.concat(plan.give, ","), table.concat(plan.get, ",")))
  -- (v64, Dec 10: on the Guild Islands the game only lets you trade a player you stand next to -
  -- "Walk up to Spiked to trade" - and the main invited Trashgame6o9o from its plot every 30 s for
  -- hours: each try held T.tr.active 25 s, so its Auto Roll stayed stopped on a butter and its Derby
  -- points crawled.) Walk up to the alt first (CHURN paused meanwhile), give up at once on a refused
  -- invite, and an alt that keeps failing waits longer each time (1, 2, 4 .. 10 min).
  local SAB = SABx()
  local paused = false
  local function finish(ok, why)
    if paused and SAB and SAB.S then SAB.S.running = true end
    paused, T.tr.paused = false, false
    T.tr.fails = T.tr.fails or {}
    if ok then T.tr.fails[s.name] = nil else
      local f = (T.tr.fails[s.name] or 0) + 1
      T.tr.fails[s.name] = f
      T.tr.skip = T.tr.skip or {}
      T.tr.skip[s.name] = os.clock() + math.min(600, 60 * 2 ^ (f - 1))
    end
    if not ok then trReq("cancel") note("TEAM TRADE with " .. s.name .. " stopped: " .. tostring(why)) end
    if T.econ then T.econ.dirty = true end -- (pets moved, or what was planned is stale: work it out again)
    pcall(writefile, path, "")
    T.tr.active, T.tr.role = false, nil
    return ok
  end
  if SAB and SAB.S then SAB.S.running = false paused = true T.tr.paused = true end
  T.tr.stage = "walking up"
  if seated() then standUp(true) end
  local th = nearTo(s.player)
  if not th then return finish(false, "could not reach " .. s.name .. " (streamed out)") end
  task.wait(0.4)
  T.tr.stage = "invite"
  local inv = trReq("invite", s.player)
  if type(inv) == "table" and inv.ok == false then return finish(false, "the game said: " .. tostring(inv.reason or "no")) end
  local t0 = os.clock()
  while not T.tr.state and os.clock() - t0 < 25 do task.wait(0.3) end
  if not T.tr.state then return finish(false, "no answer to the invite") end
  T.tr.stage = "adding"
  for _, id in ipairs(plan.get) do trReq("add", id) task.wait(0.35) end
  T.tr.stage = "waiting for the alt's side"
  -- wait for the alt's side (up to 25 s), then ready with whatever is in
  t0 = os.clock()
  local st
  repeat
    task.wait(0.5)
    st = T.tr.state
    local n = #(st and st.theirs or {})
  until (n >= #plan.give and #(st.mine or {}) >= #plan.get) or os.clock() - t0 > 25
  st = T.tr.state
  if #(st.theirs or {}) + #(st.mine or {}) == 0 then return finish(false, "nothing went in") end
  local cameBigs = 0
  if plan.hugeFor then
    for _, it in ipairs(st.theirs or {}) do
      local nm = type(it) == "table" and it.name
      local v = type(it) == "table" and it.variant
      if nm == plan.hugeFor and v == "Big" then cameBigs = cameBigs + 1 end
    end
  end
  t0 = os.clock()
  T.tr.stage = "ready"
  while os.clock() - t0 < 45 and not T.tr.closed do
    st = T.tr.state
    if st and not st.myReady and (st.lockedUntil or 0) <= workspace:GetServerTimeNow() then trReq("ready", true, st.revision) end
    task.wait(0.8)
  end
  local c = T.tr.closed
  if not (c and c.ok) then return finish(false, c and c.text or "it did not complete") end
  -- book-keeping: Huges handed over, Huges now owed for the Bigs that came
  local o = owedRead()
  local mainInvNow = {}
  for _, id in ipairs(plan.get) do mainInvNow[id] = true end
  for name, cnt in pairs(o[s.name] or {}) do
    local given = 0
    for _, it in ipairs(st.mine or {}) do
      if type(it) == "table" and it.name == name and it.variant == "Huge" then given = given + 1 end
    end
    o[s.name][name] = math.max(0, cnt - given)
  end
  if plan.hugeFor and cameBigs >= SABx().FU.needFor("Big") then
    o[s.name] = o[s.name] or {}
    o[s.name][plan.hugeFor] = (o[s.name][plan.hugeFor] or 0) + 1
    note(("TEAM PETS: owe %s a Huge %s for its Bigs"):format(s.name, plan.hugeFor))
  end
  owedWrite(o)
  T.pet.trades = T.pet.trades + 1
  T.pet.got = T.pet.got + #(st.theirs or {})
  T.pet.sent = T.pet.sent + #(st.mine or {})
  note(("TEAM TRADE with %s: got %d, gave %d"):format(s.name, #(st.theirs or {}), #(st.mine or {})))
  return finish(true)
end
T.runTrade = runTrade

-- the main's pet tick: a fuse if one is due, else the biggest trade waiting
local function petTick()
  local S0 = SABx()
  if not (S0 and S0.FU and S0.PX) then return end
  pcall(petTicks)
  if T.tr.active then
    if os.clock() - (T.tr.since or 0) > 120 then
      trReq("cancel") T.tr.active, T.tr.role = false, nil
      if T.tr.paused and S0.S then S0.S.running = true end
      T.tr.paused = false
      note("TEAM TRADE: gave up a stuck trade (" .. tostring(T.tr.stage) .. ")")
    end
    return
  end
  if T.role ~= "main" or not T.pet.auto or os.clock() < T.pet.nextAt then return end
  if not T.econBusy and (not T.econ or T.econ.dirty or os.time() - (T.econ.t or 0) >= 90) then task.spawn(econ) end
  if not T.econ then T.pet.msg = "working out the team's pets" return end
  for _, s in ipairs(T.peers()) do if s.fresh and isLimited(s.holding) then T.pet.msg = "waiting: " .. s.name .. " is bringing a Limited" return end end
  if isLimited(LP:GetAttribute("SquishyEquipped")) then return end
  T.pet.nextAt = os.clock() + 12
  if mainFuse() then T.pet.nextAt = os.clock() + 6 return end
  local d = petD()
  if not d then return end
  -- (full: it still hands pets out - the Exotic Huges to the alts - but takes none in)
  local mainFull = #(d.pets or {}) >= (d.maxOwned or 210) - 6
  local mainInv = inventory(d)
  local owed = owedRead()
  local des = designate(mainInv, owed)
  local byAlt = {}
  for _, x in ipairs(des) do byAlt[x.alt] = byAlt[x.alt] or {} table.insert(byAlt[x.alt], x) end
  local best
  for _, s in ipairs(T.peers()) do
    if s.role == "alt" and s.fresh and s.player and tostring(s.trading) ~= "true"
      and os.clock() >= ((T.tr.skip or {})[s.name] or 0) then
      local dmap = {}
      for i, x in ipairs(byAlt[s.name] or {}) do dmap[i] = { alt = s.name, id = x.id } end
      local pl = planTrade(s, mainInv, owed, dmap, mainFull)
      -- an alt at its pet limit first (it cannot adopt until some go), then the biggest trade, then
      -- the alt with the most pets
      if pl and pl.size > 0 then
        local n, mx = tonumber(s.pets) or 0, tonumber(s.petMax) or 60
        pl.rank = (n >= mx - 2 and 1000 or 0) + pl.size * 10 + n / 100
        if not best or pl.rank > best.rank then best = pl end
      end
    end
  end
  if not best then T.pet.msg = mainFull and "the main's pets are full (nothing to hand out)" or "nothing to trade" return end
  T.pet.msg = ("trading with %s (gets %d, gives %d)"):format(best.alt.name, #best.get, #best.give)
  -- (v68, Dec 11 03:00: "gave up a stuck trade" every 2 min for hours with no other trade line - a
  -- trade that died on an error left T.tr.active (and CHURN paused) until the 120 s give-up.)
  task.spawn(T.runTradeSafe, best)
end
function T.runTradeSafe(best)
    local ok, err = pcall(runTrade, best)
    if not ok then
      note("TEAM TRADE error with " .. tostring(best.alt and best.alt.name) .. ": " .. tostring(err):sub(1, 160))
      pcall(trReq, "cancel")
      T.tr.active, T.tr.role = false, nil
      local S1 = SABx()
      if T.tr.paused and S1 and S1.S then S1.S.running = true end
      T.tr.paused = false
      T.tr.skip = T.tr.skip or {}
      T.tr.skip[best.alt.name] = os.clock() + 300
    end
    return ok and err
end
T.petTick = petTick
trListen()

---------------------------------------------------------------- alt: a Limited in hand goes to the main
T.toMain = 0
T.lim = { busy = false, tries = 0, msg = "" }
local function mainHere()
  local main = Players:FindFirstChild(MAIN)
  local st
  for _, s in ipairs(T.peers()) do if s.name == MAIN then st = s end end
  return main, st
end
T.mainHere = mainHere
local function limitedToMain()
  if T.role ~= "alt" or T.lim.busy or not isLimited(LP:GetAttribute("SquishyEquipped")) then return end
  T.lim.busy = true
  local SAB = G.SAB
  local held = LP:GetAttribute("SquishyEquipped")
  local function say(m) if m ~= T.lim.msg then T.lim.msg = m note("TEAM LIMITED: " .. m) end end
  local ok, err = pcall(function()
    while T.alive and isLimited(LP:GetAttribute("SquishyEquipped")) do
      SAB.S.running = false -- (held for the whole time: nothing of the farm's may touch it)
      local main, st = mainHere()
      if not main then
        say("holding " .. tostring(held) .. " for " .. MAIN .. " - the main is not in this server, waiting")
      elseif not (st and st.fresh) then
        say("holding " .. tostring(held) .. " - waiting for the main's farm to report")
      elseif st.holding and st.holding ~= "" and not isLimited(st.holding) then
        say("holding " .. tostring(held) .. " - waiting for the main's hands to be free (" .. tostring(st.holding) .. ")")
      elseif isLimited(st.holding) then
        say("holding " .. tostring(held) .. " - the main is busy with another Limited, waiting")
      else
        standUp(true) -- (a Limited first, even at the campfire)
        local th = nearTo(main)
        task.wait(0.8)
        local gp = th and th:FindFirstChild("GivePrompt")
        if gp and gp.Enabled then pcall(fireproximityprompt, gp) else pcall(function() RS.Remotes.GiveSquishy:FireServer(main) end) end
        local t0 = os.clock()
        repeat task.wait(0.2) until not isLimited(LP:GetAttribute("SquishyEquipped")) or os.clock() - t0 > 5
        if not isLimited(LP:GetAttribute("SquishyEquipped")) then
          T.toMain = T.toMain + 1
          T.lim.tries = 0
          note("TEAM LIMITED: gave " .. tostring(held) .. " to the main (" .. MAIN .. ")")
          T.lim.msg = ""
          break
        end
        T.lim.tries = T.lim.tries + 1
        say(("the main did not take %s yet (try %d) - trying again"):format(tostring(held), T.lim.tries))
      end
      task.wait(T.lim.tries > 0 and 12 or 4)
    end
  end)
  if not ok then note("TEAM LIMITED error: " .. tostring(err)) end
  T.lim.busy = false
  -- the farm runs again only once the Limited is out of this account's hands
  if not isLimited(LP:GetAttribute("SquishyEquipped")) then SAB.S.running = true end
end
T.limitedToMain = limitedToMain
-- rank 20 (Pecan Pie) on an alt: only with the main here, its hands free and no other Limited on the way
function T.claimPecan(r) return T.claimLimitRank(r, 20, T.passClaimEnd) end
-- (v85) a pass's Limited rank reward (Thanksgiving's Pecan Pie, Christmas's Christmas Tree): rank `rank`
-- of the pass behind remote r while its claim window is open. In the window's last 24 h the main's full
-- hands no longer hold the claim back (mainTick empties them for a Limited on its way).
function T.claimLimitRank(r, rank, claimEnd)
  if T.role ~= "alt" or not T.claimAltPecan or os.time() >= claimEnd then return end
  if os.clock() < (T.lim.claimAt or 0) then return end
  T.lim.claimAt = os.clock() + 30
  local held = LP:GetAttribute("SquishyEquipped")
  local main, st = mainHere()
  local why
  if not main or not (st and st.fresh) then why = "the main is not here"
  elseif st.holding and st.holding ~= "" and not (os.time() >= claimEnd - 86400 and not isLimited(st.holding)) then why = "the main's hands are full"
  elseif T.tr.active then why = "a pet trade is on"
  elseif held and held ~= "" then why = "this account's hands are full"
  else
    for _, s in ipairs(T.peers()) do if s.fresh and isLimited(s.holding) then why = s.name .. " is bringing one already" end end
  end
  if why then T.lim.msg = "rank " .. rank .. " waits: " .. why T.lim.waitAt = os.clock() return end
  T.lim.waitAt = nil
  local SAB = G.SAB
  SAB.S.running = false
  local t0 = os.clock()
  while SAB.S.busy and os.clock() - t0 < 15 do task.wait(0.2) end
  held = LP:GetAttribute("SquishyEquipped")
  if SAB.S.busy or (held and held ~= "") then SAB.S.running = true T.lim.msg = "rank " .. rank .. " waits: the farm was busy" return end
  local ok, res = pcall(function() return r:InvokeServer("claim", rank, "free") end)
  if not (ok and type(res) == "table" and res.ok) then
    SAB.S.running = true
    note("TEAM LIMITED: rank " .. rank .. " claim refused: " .. tostring(type(res) == "table" and (res.reason or res.text) or res))
    return
  end
  T.claimed = T.claimed + 1
  t0 = os.clock()
  repeat task.wait(0.2) until isLimited(LP:GetAttribute("SquishyEquipped")) or os.clock() - t0 > 8
  local got = LP:GetAttribute("SquishyEquipped")
  if isLimited(got) then
    note("TEAM LIMITED: claimed rank " .. rank .. " - " .. tostring(got) .. " is in hand, taking it to the main")
    limitedToMain()
  else
    note("TEAM LIMITED: claimed rank " .. rank .. " - the butter did not come to the hand (" .. tostring(got) .. ")")
    SAB.S.running = true
  end
  T.refreshPass()
end
---------------------------------------------------------------- housekeeping (v54, Dec 5)
-- The user: "set the memory limit to 1600 and save it for all configs. Delete outdated ... useless
-- configuration". Every 30 min each account saves its config (SAB/configs/acct_<name>.txt), so what it
-- loads on the next join is today's choices - before, the saved file still had the Blueberry Pie /
-- Sushi ticks and adopt + wish on 13 pets from days ago until this module put them right. The main also
-- clears the bridge's old command folders (SAB/bridge/<ms>/: one per command, never cleaned - 223 by
-- Dec 5) older than 2 h, and the decompiled dumps (SAB/dec_*.txt, derbypage.txt) older probes left.
T.MEMLIMIT = tonumber(G.SAB_TEAM_MEMLIMIT) or 1600
T.hk = { saveAt = os.clock() + 120, cleanAt = os.clock() + 60 }
-- (audit Dec 14, the user's rule: nothing may send an account to a PUBLIC server.) altboot sets
-- S.rejoining = true so CHURN's memory watchdog never rejoins - but CHURN's TeleportInitFailed handler
-- puts it back to false after ANY failed teleport (a probe's, the game's own). Then, over MemLimit for
-- 20 s, PF.rejoinSame tries this private server (refused: "Can't join private instance") and 25 s later
-- CHURN's rejoin() teleports to the game = a public server. In the private-server home the guard is put
-- back every tick and a memory rejoin only says so (the user rejoins by hand).
T.mem = { noteAt = -1e9, asked = 0 }
function T.noRejoin()
  local SAB = G.SAB
  if T.homeIsIslands() or not (SAB and SAB.S and SAB.PF and SAB.CFG) then return false end
  local S, PF = SAB.S, SAB.PF
  local fixed = false
  if S.rejoining ~= true then S.rejoining = true fixed = true end
  if SAB.CFG.Rejoin ~= false then SAB.CFG.Rejoin = false fixed = true end
  if PF._noRejT ~= T and PF.rejoinSame then
    PF._noRejT = T
    PF._origRejoinSame = PF._origRejoinSame or PF.rejoinSame
    PF.rejoinSame = function(why, ...)
      if T.homeIsIslands() then return PF._origRejoinSame(why, ...) end
      T.mem.asked = T.mem.asked + 1
      if os.clock() - T.mem.noteAt >= 1800 then
        T.mem.noteAt = os.clock()
        note("TEAM: " .. tostring(why) .. " - no rejoin (private server: a script rejoin lands in a public one); rejoin by hand if it slows down")
      end
      return false
    end
  end
  if fixed then note("TEAM: CHURN's auto rejoin kept off (private server)") end
  return fixed
end
function T.housekeep()
  local SAB = G.SAB
  if not SAB then return end
  pcall(T.noRejoin)
  if SAB.CFG.MemLimit ~= T.MEMLIMIT then SAB.CFG.MemLimit = T.MEMLIMIT end
  -- (the v59 one-time switch-on of GUILD XP BUYS is gone: with the save-points rule off again (Dec 24) a new
  -- account would have spent its points on XP gifts instead of the guild's upgrades. The switch stays the user's.)
  -- (v56, the user Dec 7: "picnic crate is still being selected to stop on") a crate ticked by hand
  -- once stays in the saved config for good (PicnicCrate from when Picnic was the top rarity): any
  -- crate tick below the best butter's rarity is cleared and the config saved - the best crate is
  -- still chosen by BEST CRATE itself.
  local CT = SAB.CFG.CrateTicks
  local bestRar = BESTNAME and SI[BESTNAME] and SI[BESTNAME].rarity
  if type(CT) == "table" and next(CT) and bestRar and RANK[bestRar] and SAB.CR and SAB.CR.list then
    local okL, list = pcall(SAB.CR.list)
    local rarOf = {}
    for _, a in ipairs(okL and list or {}) do if a.k then rarOf[a.k] = a.rar end end
    local gone = {}
    for k, on in pairs(CT) do
      local r = rarOf[k] or tostring(k):match("^(.-)crate$")
      local rk = r and (RANK[r] or RANK[(r:gsub("^%l", string.upper))])
      if on and rk and rk < RANK[bestRar] then CT[k] = nil gone[#gone + 1] = k end
    end
    if #gone > 0 then
      note("TEAM: cleared old crate ticks: " .. table.concat(gone, ", "))
      if SAB.IX and SAB.IX.sync then pcall(SAB.IX.sync, true) end
      T.hk.saveAt = 0
    end
  end
  -- the main's Auto Roll stop rarity: only the top one (Picnic stopped it on every Picnic+ butter)
  local top = RANKS[#RANKS]
  if T.role == "main" and top and LP:GetAttribute("AutoRollStop") and LP:GetAttribute("AutoRollStop") ~= top and os.clock() >= (T.hk.stopAt or 0) then
    T.hk.stopAt = os.clock() + 60
    local R = RS:FindFirstChild("Remotes")
    local r = R and R:FindFirstChild("AutoRollAction")
    if r then pcall(function() r:FireServer("Stop", top) end) note("TEAM: Auto Roll stop rarity set to " .. top) end
  end
  if os.clock() >= T.hk.saveAt and SAB.saveConfig then
    T.hk.saveAt = os.clock() + 1800
    pcall(SAB.saveConfig, "acct_" .. LP.Name)
  end
  if T.role == "main" and os.clock() >= T.hk.cleanAt and type(listfiles) == "function" then
    T.hk.cleanAt = os.clock() + 3600
    local gone = 0
    local okL, dirs = pcall(listfiles, "SAB/bridge")
    for _, d in ipairs(okL and dirs or {}) do
      local id = tonumber(tostring(d):match("(%d+)[/\\]?$"))
      if id and id > 1e12 and id / 1000 < os.time() - 7200 and isfolder(d) then
        if pcall(delfolder, d) then gone = gone + 1 end
      end
    end
    local okF, fs = pcall(listfiles, "SAB")
    for _, f in ipairs(okF and fs or {}) do
      local n = tostring(f):gsub("\\", "/"):match("[^/]+$") or ""
      if (n:match("^dec_.*%.txt$") or n == "derbypage.txt") and isfile(f) then
        if pcall(delfile, f) then gone = gone + 1 end
      end
    end
    -- (v59) the guild ask claims: an ask lives 24 h at most
    local okA, af = pcall(listfiles, "SAB/team_asks")
    for _, f in ipairs(okA and af or {}) do
      local okr, body = pcall(readfile, f)
      local at = tonumber(tostring(okr and body or ""):match("^%S+ (%d+)"))
      if (not at or at < os.time() - 86400) and pcall(delfile, f) then gone = gone + 1 end
    end
    if gone > 0 then note(("TEAM: cleared %d old bridge folders / dumps"):format(gone)) end
  end
end

---------------------------------------------------------------- the Advent calendar (v49, Dec 5)
-- 25 doors (AdventConfig), one more each day (5 at the launch); AdventAction "state" / "open", door /
-- "butter". Every account opens every door it can (timed perks, potions, glazes, golden pulls, cash,
-- decorations - no Robux anywhere). At 20 doors a free Limited (GingerbreadHouseButter) is claimed
-- ("butter"): the user's top rule - a Limited only ever ends up on o_oFlame3. The main claims its own
-- first; only if that one came into the hand (SAB/team/advent_hand.txt) does an alt claim, and only
-- the way rank 20 Pecan Pies went: main here with empty hands, nothing else on, straight to the main.
T.adv = { at = 0, msg = "", opened = 0, refused = {} }
T.ADVENT_HAND = "SAB/team/advent_hand.txt"
local function advRemote()
  local R = RS:FindFirstChild("Remotes")
  return R and R:FindFirstChild("AdventAction")
end
local function advState(r)
  local ok, st = pcall(function() return r:InvokeServer("state") end)
  return (ok and type(st) == "table") and st or nil
end
local function advOpened(st)
  local o = {}
  for k, v in pairs(type(st.opened) == "table" and st.opened or {}) do
    if v == true and tonumber(k) then o[tonumber(k)] = true elseif tonumber(v) then o[tonumber(v)] = true end
  end
  return o
end
local function advButter(r)
  local held = LP:GetAttribute("SquishyEquipped")
  if held and held ~= "" then T.adv.msg = "advent butter waits: hands full" return end
  if T.role == "alt" then
    local okH, h = pcall(readfile, T.ADVENT_HAND)
    if not (okH and type(h) == "string" and h:find("hand", 1, true)) then T.adv.msg = "advent butter waits: the main claims first" return end
    local main, ms = mainHere()
    local why
    if not main or not (ms and ms.fresh) then why = "the main is not here"
    elseif ms.holding and ms.holding ~= "" then why = "the main's hands are full"
    elseif T.tr.active then why = "a pet trade is on"
    else for _, s in ipairs(T.peers()) do if s.fresh and isLimited(s.holding) then why = s.name .. " is bringing one already" end end end
    if why then T.adv.msg = "advent butter waits: " .. why T.lim.waitAt = os.clock() return end
  end
  local SAB = G.SAB
  SAB.S.running = false
  local t0 = os.clock()
  while SAB.S.busy and os.clock() - t0 < 15 do task.wait(0.2) end
  held = LP:GetAttribute("SquishyEquipped")
  if SAB.S.busy or (held and held ~= "") then SAB.S.running = true return end
  local ok, res = pcall(function() return r:InvokeServer("butter") end)
  if not (ok and type(res) == "table" and res.ok) then
    SAB.S.running = true
    note("TEAM ADVENT: butter claim refused: " .. tostring(type(res) == "table" and (res.reason or res.text) or res))
    return
  end
  t0 = os.clock()
  repeat task.wait(0.2) until isLimited(LP:GetAttribute("SquishyEquipped")) or os.clock() - t0 > 8
  local got = LP:GetAttribute("SquishyEquipped")
  if isLimited(got) then
    note("TEAM ADVENT: claimed the 20-door butter - " .. tostring(got) .. " in hand")
    if T.role == "main" then pcall(writefile, T.ADVENT_HAND, "hand " .. tostring(got)) SAB.S.running = true
    else limitedToMain() end
  else
    note("TEAM ADVENT: claimed the 20-door butter - not in the hand (" .. tostring(got) .. ")")
    if T.role == "main" then pcall(writefile, T.ADVENT_HAND, "not in hand") end
    SAB.S.running = true
  end
end
function T.adventTick()
  if os.clock() < T.adv.at then return end
  T.adv.at = os.clock() + 300
  local r = advRemote()
  if not r then return end
  local st = advState(r)
  if not st then return end
  -- (v96, Dec 24: st.reachable == false only says the 20-door butter is out of reach - every alt had stopped
  -- opening doors on it since the calendar's last week. The doors themselves stay open.)
  if st.revealed == false then T.adv.msg = "advent not open" return end
  local opened = advOpened(st)
  local today = math.min(tonumber(st.today) or 0, 25)
  local did = 0
  for i = 1, today do
    -- (v99: a door closes with its day; only the first five can still be opened later)
    if not opened[i] and not T.adv.refused[i] and (i == today or i <= 5) then
      local ok, res = pcall(function() return r:InvokeServer("open", i) end)
      if ok and type(res) == "table" and res.ok then
        did = did + 1
        T.adv.opened = T.adv.opened + 1
        note(("TEAM ADVENT: door %d opened%s"):format(i, res.text and (" - " .. tostring(res.text)) or ""))
      else
        -- (v96: only a door that says it was missed is given up on; anything else - "slow down", a lost
        -- call - is asked again in 5 min. Door 25 is the main's 20th: one bad answer must not cost the butter.
        -- Never "catchup": without free credits the game asks for Robux.)
        if tostring(type(res) == "table" and (res.reason or res.text) or ""):lower():find("missed", 1, true) then T.adv.refused[i] = true end
        note(("TEAM ADVENT: door %d not opened: %s"):format(i, tostring(type(res) == "table" and (res.reason or res.text) or res)))
      end
      task.wait(1.5)
    end
  end
  if did > 0 then st = advState(r) or st end
  T.adv.msg = ("advent: %d opened, today %d%s"):format(tonumber(st.openedCount) or 0, today, st.butter and ", butter claimed" or "")
  if st.butterReady and not st.butter then
    advButter(r)
    -- (it waited on full hands / the main: looked at again in 20 s, not in 5 min)
    if tostring(T.adv.msg):find("butter waits", 1, true) then T.adv.at = os.clock() + 20 end
  end
end
T.conns = T.conns or {}
T.conns[#T.conns + 1] = LP:GetAttributeChangedSignal("SquishyEquipped"):Connect(function()
  local held = LP:GetAttribute("SquishyEquipped")
  if T.alive and isLimited(held) and T.role == "alt" then
    local SAB = G.SAB
    if SAB then SAB.S.running = false end -- at once, before CHURN carries it to a station
    task.spawn(limitedToMain)
  elseif T.alive and held and held ~= "" and T.role == "alt" and T.guildPass and T.guildPass(held) then
    -- a butter came in while a guild give quest is open and one of ours can take it: passed on at
    -- once (CHURN would have it on a station within seconds)
    local SAB = G.SAB
    if SAB then SAB.S.running = false end
    task.spawn(function()
      task.wait(0.3)
      local ok, did = pcall(T.guildTick, true)
      if not (ok and did) and SAB then SAB.S.running = true end
    end)
  end
end)
local stop0 = T.stop
function T.stop() stop0() for _, c in ipairs(T.conns) do pcall(function() c:Disconnect() end) end end


---------------------------------------------------------------- the ALTS tab in CHURN
local PASS_END = 1796083200 -- Thanksgiving pass: Dec 1 00:00 UTC (Nov 30, 5 PM in Calgary)
pcall(function() -- (v100) the Christmas pass: the same 4300 points, its quests end Dec 30 00:00 UTC
  local c = require(RS.Modules.ChristmasPassConfig)
  if G.SAB_TEAM_PASSOLD ~= true and tonumber(c.endsAt) then PASS_END = tonumber(c.endsAt) end
end)
local RANK20 = 4300
local function paceText(points, open)
  points = tonumber(points)
  if not points then return "?" end
  if points >= RANK20 then return "rank 20 reached" end
  local days = math.max(0, PASS_END - workspace:GetServerTimeNow()) / 86400
  local need = RANK20 - points
  -- one set of quests per (UTC) day left; today's only counts while some of it is still open
  local quests = math.ceil(days) - ((tonumber(open) or 0) == 0 and 1 or 0)
  if quests <= 0 then return need .. " short, no quest days left" end
  return ("%d to go, %d/day for %d day(s)"):format(need, math.ceil(need / quests), quests)
end
T.ui = {}
local function buildUI()
  local SAB = G.SAB
  local U = SAB and SAB.U
  if not (U and U.alt and U.mk and U.card) then return false end
  if T.ui.built and T.ui.root and T.ui.root.Parent then return true end
  if U.altNote then U.altNote.Text = "" U.altNote.Parent.Parent.Visible = false end
  -- a reload of this module leaves the old cards behind: clear them first
  for _, c in ipairs(U.alt:GetChildren()) do if c:GetAttribute("SABTeam") then c:Destroy() end end
  local C = U.C
  if T.missionOn() then T.missionUI(U, C) end
  local me = U.card(U.alt, "This account", T.role == "main" and "MAIN" or "ALT")
  me:SetAttribute("SABTeam", true)
  T.ui.root = me
  T.ui.mode = U.line(me, C.accent)
  T.ui.stats = U.line(me, C.good)
  T.ui.derby = U.line(me, C.info)
  T.ui.guild = U.line(me, C.info)
  T.ui.extra = U.line(me, C.dim)
  T.ui.pass = U.line(me, C.info) -- (only while an event pass runs)
  if T.role == "main" then
    local r = U.row(me, 26)
    T.ui.feedB = U.button(r, "", C.panel2, 10, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0))
    U.click(T.ui.feedB, function() T.feed.on = not T.feed.on note("TEAM: best-butter feeder " .. (T.feed.on and "on" or "off")) end)
  end
  T.ui.rows, T.ui.passRows = {}, {}
  if not T.missionOn() then -- (mission control has all of these two cards in one table)
  local all = U.card(U.alt, "Accounts in this server", "from SAB/team")
  all:SetAttribute("SABTeam", true)
  for i = 1, 8 do
    local l, d = U.line(all, C.dim)
    l.Parent.Visible = false
    T.ui.rows[i] = { l = l, d = d }
  end
  local ps = U.card(U.alt, "Team totals", "income / stack / Derby / guild points")
  ps:SetAttribute("SABTeam", true)
  for i = 1, 8 do
    local l = U.line(ps, C.accent2)
    l.Parent.Visible = false
    T.ui.passRows[i] = l
  end
  end
  local lg = U.card(U.alt, "Team log")
  lg:SetAttribute("SABTeam", true)
  T.ui.log = U.grow(lg, 9, C.dim)
  T.ui.log.Visible = true
  T.ui.built = true
  U.altShown = function() pcall(T.paint) end
  return true
end
local SUFX = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
local function fmtNum(v) -- 1.03e24 -> 1.03Sp (the game's suffixes)
  v = tonumber(v)
  if not v then return "?" end
  local i = 1
  while math.abs(v) >= 1000 and i < #SUFX do v, i = v / 1000, i + 1 end
  return ((i == 1) and ("%d"):format(math.floor(v + 0.5)) or ("%.3g"):format(v)) .. SUFX[i]
end
T.fmtNum = fmtNum
function T.paint()
  if not buildUI() then return end
  local SAB = G.SAB
  local U, C = SAB.U, SAB.U.C
  local P = T.pass
  U.put(T.ui.mode, "doing: " .. tostring(T.mode or "starting"))
  local F = T.fill or {}
  U.put(T.ui.stats, ("income %s/s | stack %s/%s %s | gifts %d | Limited to main %d | upgrades %s"):format(
    fmtNum(LP:GetAttribute("IncomePerSecond") or 0),
    tostring(F.at and F.at > -1e9 and F.best or "?"), tostring(F.cap or 150), tostring(BESTNAME or ""):gsub("Butter$", ""),
    T.gifts, T.toMain or 0, T.up.max and "all bought" or (T.up.bought .. " (" .. tostring(T.up.msg) .. ")")))
  local Cn = T.clan
  U.put(T.ui.derby, ("Derby: %s points this week | lever pulls %d%s | roll speed +%d%%"):format(tostring(Cn.derbyMine or "?"),
    T.dp.pulls, T.derbyPullOn() and " (by hand)" or "", math.floor((tonumber(LP:GetAttribute("PetRollSpeed")) or 0) * 100 + 0.5))
    .. (T.role == "alt" and (" | Derby waxes: " .. T.dw.msg) or ""))
  if Cn.inClan then
    U.put(T.ui.guild, ("guild %s: quests %d/%d, %d Guild Points | asks: %d made, %d answered | XP buys %s%s"):format(Cn.name, Cn.done, Cn.n, Cn.points,
      T.ask.made, T.ask.answered, (G.SAB.CFG.GuildXpBuy == true) and "on" or "off",
      Cn.open > 0 and (" | open: " .. table.concat(Cn.texts, "; ")) or " | all quests done today"))
  else
    U.put(T.ui.guild, "guild: not in one (joining is picked up by itself)")
  end
  U.put(T.ui.extra, ("campfire: %s | glaze farm here: %s | island %s"):format(
    T.campFirst and (seated() and "sitting (event)" or "going (event)") or "no event",
    T.role == "main" and "main" or (T.glazeHere and "yes" or "no"), tostring(LP:GetAttribute("Island") or "-")))
  T.ui.pass.Parent.Visible = P.live == true
  if P.live then U.put(T.ui.pass, ("pass: rank %s, %s points | %s"):format(tostring(P.rank or "?"), tostring(P.points or "?"), paceText(P.points, P.open))) end
  if T.ui.feedB then
    U.put(T.ui.feedB, T.feed.on and ("BEST-BUTTER FEEDER: ON (passes the %s to accounts short of it)"):format(tostring(BESTNAME or "best butter"):gsub("Butter$", "")) or "BEST-BUTTER FEEDER: OFF")
    T.ui.feedB.BackgroundColor3 = T.feed.on and C.good or C.panel2
    T.ui.feedB.TextColor3 = T.feed.on and C.ink or C.dim
  end
  if T.ui.mc then T.missionPaint(U, C) local n = #T.log U.put(T.ui.log, table.concat(T.log, "\n", math.max(1, n - 9), n)) return end
  local list = { { name = T.me, role = T.role, free = nil, stations = LP:GetAttribute("WaxStations"), holding = LP:GetAttribute("SquishyEquipped"),
    seated = tostring(seated()), rank = P.rank, points = P.points, open = P.open, fresh = true, mode = T.mode,
    guild = T.clan.n > 0 and (T.clan.done .. "/" .. T.clan.n) or "none" } }
  for _, s in ipairs(T.peers()) do list[#list + 1] = s end
  table.sort(list, function(a, b) if a.role ~= b.role then return a.role == "main" end return a.name < b.name end)
  for i, r in ipairs(T.ui.rows) do
    local s = list[i]
    r.l.Parent.Visible = s ~= nil
    if s then
      local hold = (s.holding and s.holding ~= "") and (" | holding " .. tostring(s.holding):gsub("Butter$", "")) or ""
      U.put(r.l, ("%s%s  %s%s%s"):format(s.name, s.role == "main" and " (main)" or "",
        s.fresh and "" or "OFFLINE ", s.free and ("free " .. s.free .. "/" .. tostring(s.stations)) or ("stations " .. tostring(s.stations)),
        hold .. (s.seated == "true" and " | at the campfire" or "") .. ((s.guild and s.guild ~= "none") and (" | guild " .. tostring(s.guild)) or "")))
      r.d.BackgroundColor3 = not s.fresh and C.bad or (s.role == "main" and C.accent or C.good)
    end
  end
  local fmt = fmtNum
  local tot, dtot = 0, 0
  for i, l in ipairs(T.ui.passRows) do
    local s = list[i]
    l.Parent.Visible = s ~= nil
    if s then
      local inc = s.name == T.me and LP:GetAttribute("IncomePerSecond") or s.inc
      local dp = s.name == T.me and T.clan.derbyMine or s.dpts
      local fill = s.name == T.me and (T.fill and T.fill.best) or s.fill
      local gp = s.name == T.me and T.clan.points or s.gpts
      tot, dtot = tot + (tonumber(inc) or 0), dtot + (tonumber(dp) or 0)
      U.put(l, ("%s: %s/s | stack %s/%s | Derby %s | %s guild pts%s"):format(s.name, fmt(inc), tostring(fill or "?"), tostring(s.fcap or (T.fill and T.fill.cap) or 150),
        tostring(dp or "?"), tostring(gp or "?"), (s.name ~= T.me and tostring(s.glaze) == "true") and " | glaze farm" or ""))
    end
  end
  if T.ui.passRows[8] and #list < 8 then
    local l = T.ui.passRows[#list + 1]
    l.Parent.Visible = true
    U.put(l, ("all: %s/s | Derby %d"):format(fmt(tot), dtot))
  end
  local n = #T.log
  U.put(T.ui.log, table.concat(T.log, "\n", math.max(1, n - 9), n))
end


---------------------------------------------------------------- an alt that has bought everything gives too
-- (several givers = several gift cooldowns at once). It pulls its own lever (no Auto Roll pass) and
-- hands a butter to a poorer alt that still buys upgrades when that alt needs it for its index, or
-- when it at least doubles that alt's cash (the alt sells it). Never a Limited, never to the main.
T.cas = { at = 0, gifts = 0, pulls = 0 }
local function poorerFor(k, price)
  local mine = money()
  local best
  for _, s in ipairs(T.peers()) do
    if s.role == "alt" and s.fresh and s.player and tostring(s.upmax) ~= "true" and (s.stations or 0) >= 3
      and (s.holding == nil or s.holding == "") and (tonumber(s.cash) or 0) * 10 < mine
      and os.clock() >= (T.feed.wait[s.name] or 0) and tostring(s.trading) ~= "true" then
      local wants = ("," .. tostring(s.want) .. ","):find("," .. k .. ",", 1, true) ~= nil and (s.free or 0) > 0
      local doubles = price and price >= (tonumber(s.cash) or 0)
      if wants or doubles then
        if not best or (tonumber(s.cash) or 0) < (tonumber(best.cash) or 0) then best = s end
      end
    end
  end
  return best
end
T.self = { at = 0, pulls = 0 }
-- (v50, Dec 5 update: Auto Roll is free for every account - AutoRollFree, FreeAutoRoll, 4 s a roll)
-- An alt without the pass switches it on (at its lever: the server takes "Toggle" only there - tried
-- live) with the top rarity as its stop ("Stop", rarity - the free one has no butter choices), so it
-- rolls by itself at the campfire. It pauses on a crate or a top-rarity butter; one lever pull (in
-- selfRoll) starts it again - "Back" does not.
-- (v57, the user Dec 7: "be sure the script has the fastest/bestest possible means of earning [Derby]
-- points on each and every account") Derby points a play (GuildWeekly.derby.points): pull 1, stack 3,
-- rare 4, help 6, giveTo 6. Measured live Dec 7-8: the alts' FREE Auto Roll lands a roll every ~7 s
-- (8 a minute: the butter waits ~5 s on the pad), the main's paid one every ~1.4 s (44 a minute). By
-- hand the lever is ready again ~2.4 s after a pull: ~21 rolls a minute in CHURN's loop, 2.6 times
-- the free Auto Roll. Gifts count only once per giver and receiver (a second gift to the same
-- player gave 0, tried live), stacks are full (no stack/rare points), helps already run first.
-- So on every alt in a guild: the free Auto Roll off, and CHURN pulls the lever whenever it has
-- nothing else to do (helps, the money collector, buying a butter it wants, placing, selling come
-- first: CHURN's own step order + T.derbyDue). The campfire is skipped meanwhile (sitting holds the
-- account away from its lever; its +50% cash is only for the campers, the alts). The main keeps its
-- paid Auto Roll (faster still). Off: getgenv().SAB_TEAM_DERBYPULL = false or SAB/team/derbypull_off.txt.
-- (v59, the user Dec 10: "make sure the accounts are farming guild points whenever possible. if there is
-- like some way to get inf guild points ... continuously") Guild points come from the guild quests (6 a
-- day + 75 bonus), the guild's daily goal tiers, the activity bar, Derby flags/places - and the butter
-- ASKS: a member asks the guild for one butter (once every 4 h, GuildWeekly.asks), whoever in the same
-- server holds that butter and gives it gets +25 Guild Points. The main keeps out (its points are the
-- user's). Off: getgenv().SAB_TEAM_ASKS = false.
-- (v60, the user Dec 10: "I want it to ask for the best butter only and since request can be made every 4
-- hour that gives accounts enough time to roll it and give it ... no overlapping or fighting") Every alt
-- asks for the best butter (BESTNAME) once its 4 h are up. A best butter that lands on another alt's
-- pad goes to an open ask FIRST: the asker passes it on by the usual rules (to an alt short of them, the
-- main's free station, its own glaze farm), so nothing is lost and the giver gets its +25. While such an
-- ask waits, this alt's CHURN neither buys nor waxes the best butter (T.askBest: no pad buy, no WaxOk,
-- never sold or rolled past), bestPass leaves it to askTick, and an asker that cannot take it three
-- times is skipped (then the usual rules again).
T.ask = { at = 0, seen = {}, total = 0, made = 0, answered = 0, conn = nil, plot = nil, msg = "" }
local ASKDIR = "SAB/team_asks"
local function askRows()
  local A = T.clan.asks
  return type(A) == "table" and type(A.rows) == "table" and A.rows or {}
end
-- an open ask of someone else in this server that this butter answers
-- another alt already went for it (its claim < 60 s old): this one rolls on
local function askClaimedByOther(r)
  local okc, body = pcall(readfile, ASKDIR .. "/" .. tostring(r and r.id) .. ".txt")
  local who, at = tostring(okc and body or ""):match("^(%S+) (%d+)")
  return who ~= nil and who ~= T.me and os.time() - (tonumber(at) or 0) < 60
end
T.askClaimedByOther = askClaimedByOther
T.ask.fails, T.ask.skip = {}, {}
local function askFor(name)
  if not name then return nil end
  local k = key(name)
  for _, r in ipairs(askRows()) do
    if type(r) == "table" and not r.mine and r.here and r.b and key(r.b) == k and tonumber(r.u) ~= LP.UserId
      and not T.ask.skip[tostring(r.id)] and not askClaimedByOther(r) then return r end
  end
  return nil
end
T.askFor = askFor
function T.asksOn() return T.role == "alt" and G.SAB_TEAM_ASKS ~= false and T.clan.inClan == true end
-- (v60) an open ask for the best butter this alt can answer (altTick / bestPass read it)
function T.askBestOpen()
  return T.asksOn() and BESTNAME ~= nil and askFor(BESTNAME) ~= nil
end
local function askWatch()
  local p = myPlot()
  local m = p and p:FindFirstChild("RolledSquishy")
  if not m or T.ask.plot == m then return end
  if T.ask.conn then pcall(function() T.ask.conn:Disconnect() end) end
  T.ask.plot = m
  T.ask.conn = m.ChildAdded:Connect(function(c)
    if not T.alive then return end
    local k = key(c.Name)
    T.ask.seen[k] = (T.ask.seen[k] or 0) + 1
    T.ask.total = T.ask.total + 1
    if askFor(c.Name) then
      T.ask.padSeen = os.clock()
      -- (CHURN buys a ticked butter within 0.1 s: held off right here, askTick buys it to give)
      local S = G.SAB and G.SAB.S
      if S then S.lastBuyAt = ((type(tick) == "function") and tick or os.clock)() + 20 end
    end
  end)
  T.conns[#T.conns + 1] = T.ask.conn
end
-- the butter to ask for: the one the alts' levers bring most often (the others answer it fastest), never
-- the best one, a Limited, or one anybody keeps
local function askPick()
  -- (v60: the best butter only - the user)
  if BESTNAME and not isLimited(BESTNAME) then return BESTNAME, T.ask.seen[BEST] or 0 end
  return nil
end
T.askPick = askPick
function T.askTick()
  if not T.asksOn() then return false end
  askWatch()
  local A = T.clan.asks
  if type(A) ~= "table" then return false end
  local now = workspace:GetServerTimeNow()
  -- 1) answer: the asked butter is on my pad - buy it and give it (+25 Guild Points)
  local held = LP:GetAttribute("SquishyEquipped")
  local pn = padName()
  local r = (held and held ~= "") and askFor(held) or askFor(pn)
  if r and not T.tr.active then
    local pl = nil
    for _, x in ipairs(Players:GetPlayers()) do if x.UserId == tonumber(r.u) then pl = x end end
    if not pl then return false end
    pcall(makefolder, ASKDIR)
    local cf = ASKDIR .. "/" .. tostring(r.id) .. ".txt"
    if askClaimedByOther(r) then return false end -- (another alt answers it)
    pcall(writefile, cf, T.me .. " " .. os.time())
    if not (held and held ~= "") then
      local b = buyPrompt()
      local price = SI[pn] and tonumber(SI[pn].price)
      if not (b and b.Enabled and price and money() >= price) then return false end
      G.SAB.S.running = false
      standUp()
      task.wait(0.3)
      local part = b.Parent:IsA("Attachment") and b.Parent.Parent or b.Parent
      local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
      if hrp and part:IsA("BasePart") then hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 3)) end
      task.wait(0.6)
      pcall(fireproximityprompt, b)
      local t0 = os.clock()
      repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 5
      G.SAB.S.running = true
      held = LP:GetAttribute("SquishyEquipped")
      if not held then return true end
    end
    local okg = give({ name = pl.Name, player = pl })
    if not okg then
      local id = tostring(r.id)
      T.ask.fails[id] = (T.ask.fails[id] or 0) + 1
      if T.ask.fails[id] >= 3 then
        T.ask.skip[id] = true
        pcall(delfile, cf)
        note(("TEAM ASK: %s could not take the %s three times - back to the usual rules"):format(tostring(r.n or pl.Name), tostring(held)))
      end
    end
    if okg then
      T.ask.answered = T.ask.answered + 1
      T.ask.msg = ("answered %s's ask for %s (+%s Guild Points)"):format(tostring(r.n or pl.Name), tostring(held), tostring(A.points or 25))
      note("TEAM ASK: " .. T.ask.msg)
      T.clan.at = math.min(T.clan.at, os.clock() - 50)
    end
    return true
  end
  -- 2) ask: once every 4 h (the game's cooldown), for the butter the levers bring most
  if os.clock() >= T.ask.at and now >= (tonumber(A.nextAt) or 0) then
    local mine = false
    for _, x in ipairs(askRows()) do if type(x) == "table" and x.mine then mine = true end end
    if not mine and not A.mine then
      local k, n = askPick()
      if k then
        T.ask.at = os.clock() + 120
        local ok, res = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("askMake", k) end)
        local okr = ok and (res == true or (type(res) == "table" and res.ok ~= false))
        T.ask.msg = okr and ("asked the guild for %s"):format(k) or ("ask for %s refused: %s"):format(k, tostring(type(res) == "table" and res.reason or res))
        note("TEAM ASK: " .. T.ask.msg)
        if okr then T.ask.made = T.ask.made + 1 end
        T.clan.at = math.min(T.clan.at, os.clock() - 50)
      end
    end
  end
  return false
end
T.dp = { at = 0, nextAt = 0, pulls = 0, off = false, offAt = 0, asked = 0 }
function T.derbyPullOn()
  if not T.alive or G.SAB_TEAM ~= T or T.role ~= "alt" or G.SAB_TEAM_DERBYPULL == false or (T.off and T.off.on) then return false end
  if os.clock() >= T.dp.offAt then
    T.dp.offAt = os.clock() + 60
    local ok, f = pcall(isfile, DIR .. "/derbypull_off.txt")
    T.dp.off = ok and f == true
  end
  if T.dp.off or not T.clan.inClan then return false end
  -- (outside a running Derby the faster rolls still bring more finds: kept on while in a guild)
  return true
end
-- CHURN asks this (through QX.pullDue) when it has nothing of its own to do
function T.derbyDue()
  if not T.derbyPullOn() or os.clock() < T.dp.nextAt or T.tr.active then return false end
  local SAB = G.SAB
  local S, C = SAB.S, SAB.CFG
  if not S.running then return false end
  local held = LP:GetAttribute("SquishyEquipped")
  if held and held ~= "" then return false end
  local tk = (type(tick) == "function") and tick or os.clock
  -- a wax to help (6 points) or money to collect: CHURN's own branches further down get the turn
  if C.Help and SAB.HX and tk() >= (SAB.HX.nextAt or 0) then return false end
  if C.Collect and tk() - (S.lastCollect or 0) >= (tonumber(C.Every) or 60) then return false end
  if LP:GetAttribute("AutoRollOn") == true then return false end -- (switched off first: freeAutoRoll)
  -- (v59) a butter a guildmate here asked for: left on the pad, the team loop buys and gives it
  if T.asksOn() and os.clock() - (T.ask.padSeen or 0) < 15 then
    local r = askFor(padName())
    if r and not askClaimedByOther(r) then return false end
  end
  return true
end
-- (Dec 24, measured on the alts: a pull every 1.30 s, of which 0.29 s the lever stood ready and nobody
-- pulled - looked at only every 0.13-0.2 s. The lever takes ~1.0 s with the roll speed pets, not 2.4.) The
-- pull now waits for the lever frame by frame (0.8 s at most). Off: getgenv().SAB_TEAM_FASTPULL = false.
-- What the last roll gave is known ~1 s before it is on the pad (SquishyRollAnimation, CHURN's EV): a
-- butter the farm wants is never rolled away in that gap.
function T.rollWanted()
  local SAB = G.SAB
  local pn = padName()
  local tk = (type(tick) == "function") and tick or os.clock
  local EV = SAB.EV
  local rn = EV and EV.name and tk() - (EV.at or 0) < 4 and EV.name or nil
  for _, n in ipairs({ pn or false, rn or false }) do
    if n and (isLimited(n) or (SAB.IX and SAB.IX.want and SAB.IX.want(key(n))) or (SAB.CFG.Targets or {})[key(n)]) then return n end
  end
  return nil
end
function T.derbyPull(holding) -- holding: the hold-and-roll loop pulls with a kept butter in hand on purpose
  local SAB = G.SAB
  local QX = SAB.QX
  local fast = G.SAB_TEAM_FASTPULL ~= false
  local p, w = QX.lever()
  if not (p and w and w:IsA("BasePart")) then T.dp.nextAt = os.clock() + 60 return end
  if fast and not p.Enabled then
    local t0 = os.clock()
    while not p.Enabled and os.clock() - t0 < 0.8 do task.wait() end
  end
  if not p.Enabled then T.dp.nextAt = os.clock() + 0.1 return end -- the last roll is still landing
  if fast then -- (looked at again: this may be up to 0.8 s after CHURN asked)
    local held = LP:GetAttribute("SquishyEquipped")
    -- (Dec 25: v101's look at the hands also stopped T.holdPullStep: alts with every station busy stood still)
    if (held and held ~= "" and not holding) or not SAB.S.running or T.tr.active or T.rollWanted() then return end
  end
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  if not hrp then return end
  if seated() then standUp() task.wait(0.3) end
  local okD, near = pcall(function() return (hrp.Position - w.Position).Magnitude <= math.max(4, (p.MaxActivationDistance or 10) - 3) end)
  if not (okD and near) then
    hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4)
    task.wait(0.2)
  end
  QX.asked = nil
  pcall(fireproximityprompt, p)
  T.dp.pulls = T.dp.pulls + 1
  T.dp.lastAt = os.clock() -- (audit Dec 14: the ghost does not park between pulls - T.ghostBusy)
  task.wait(0.3)
  if QX.asked then -- the game asks before rolling a butter away (RollConfirmAsk): leave it to CHURN
    T.dp.asked = T.dp.asked + 1
    T.dp.nextAt = os.clock() + 120
    note(("TEAM DERBY: the game asks before rolling away %s - no lever pulls for 2 min"):format(tostring(QX.asked)))
    return
  end
  T.dp.nextAt = os.clock() + (fast and 0 or 0.1)
end
-- the hooks into CHURN (its step() looks QX.pullDue / QX.pull / CF.due up on every call). The
-- originals are kept on the tables, so a reloaded team.lua wraps them and not the last wrapper.
function T.derbyHooks()
  local SAB = G.SAB
  if not (SAB and SAB.QX and SAB.CF) or SAB.QX._dpT == T then return end
  local QX, CF, C = SAB.QX, SAB.CF, SAB.CFG
  QX._origPullDue = QX._origPullDue or QX.pullDue
  QX._origPull = QX._origPull or QX.pull
  CF._origDue = CF._origDue or CF.due
  local oPD, oP, oCF = QX._origPullDue, QX._origPull, CF._origDue
  QX.pullDue = function(...)
    if oPD(...) then return true end
    local ok, v = pcall(T.derbyDue)
    return ok and v == true
  end
  QX.pull = function(...)
    if C.Quests and (QX.pullLeft or 0) > 0 then -- a lever quest: CHURN's own
      -- (Golden Pulls: a butter the farm wants is bought first, never pulled over)
      if T.gold.run and T.pullWanted(padName()) then QX.nextAt = ((type(tick) == "function") and tick or os.clock)() + 1 return end
      return oP(...)
    end
    if not T.derbyPullOn() then return end
    local ok, e = pcall(T.derbyPull)
    if not ok then note("TEAM DERBY pull error: " .. tostring(e)) T.dp.nextAt = os.clock() + 10 end
  end
  -- (v59: the campfire comes first again - the user, Dec 10; CF.due is CHURN's own)
  CF.due = function(...) return oCF(...) end
  -- (v58) the pets a full alt wears between placements: roll speed first (Derby pulls), then income,
  -- a little luck (the user: "huge whale + some luck or whatever makes most sense"). A full alt has
  -- nothing left to wax, so its luck / wax-speed team bought it nothing. Only for choosing what it
  -- wears (FU.plan) - CHURN's plan of pets to own (FU.dream) keeps its own scoring.
  local FU = SAB.FU
  if FU and FU.score then
    FU._origScore = FU._origScore or FU.score
    local oS = FU._origScore
    FU.score = function(role, list, ...)
      if (role == "farm" or role == "full") and not FU.dreaming and T.derbyTeamOn() then
        local ok, v = pcall(T.derbyScore, FU, list)
        if ok and v then return v end
      end
      if role == "away" then return T.awayScore(FU, list) end
      -- (Dec 25: an account that shares a pet keeps it on in its glaze team too - worn ~27 s at every finish)
      if role == "glaze" and not FU.dreaming then return oS(role, list, ...) + T.socialBonus(list) end
      return oS(role, list, ...)
    end
    T.shareHooks(SAB)
    FU.rsCache, FU.rsN, FU.lastBuild = {}, 0, 0 -- (the teams are looked at again now)
  end
  QX._dpT = T
end
-- (v75, the user Dec 12 16:34 "it feels slower than it used to be": since the Cat Cafe update no alt is
-- "full" - the best butter is the Mooncake now, their stacks are full of Funnel Cakes - so the Derby team
-- (Huge Star Whale, roll speed 0.6) was off on every alt and they wore the income team (roll speed 0).)
-- Every alt wears it while the Derby pulls are on.
-- (v96, Dec 24: after joining, the teams were built before the guild was known, so all five alts wore the
-- income team - roll speed 0, x1.0 - for 15-20 min until CHURN's next look. Until it is known: yes; and
-- the teams are looked at again when the answer changes to yes, see the loop.)
function T.derbyTeamOn()
  if T.derbyPullOn() then return true end
  return T.clan.known ~= true and T.alive and G.SAB_TEAM == T and T.role == "alt" and G.SAB_TEAM_DERBYPULL ~= false and not T.dp.off
end
-- (v96, Dec 24: pets that share with the whole server. The main makes ~98% of the team's income and its
-- farm / wax / glaze teams have no Boba Axolotl of their own: one alt wears it for everybody (income), one
-- wears the Elephant (+35% wax speed for all). They keep the Star Whale and one Capybara - the user Dec 12:
-- "huge whale + some luck or whatever makes most sense".) Off: SAB_TEAM_SOCIAL = false.
-- (Dec 25, measured: income = stack x money tier x VIP x pets x shared Boba x guild x index x friends, exact on all
-- six. A giver loses its Capybara's 26%: that costs FlamedYou2 (money x7) 1.8e25/s, Trashgame6o9o (x1) 2.4e24 - so
-- the poorest accounts do the sharing. The Goldfish came off the main: its slot there is worth a Huge Kangaroo.)
-- SAB_TEAM_SOCIAL_OLD = true: as before.
T.SOCIAL = G.SAB_TEAM_SOCIAL_OLD == true and { FlamedYou2 = "BobaAxolotl", Lightning_God121 = "Elephant" }
  or { Trashgame6o9o = "BobaAxolotl", Lightning_God121 = "Elephant", PINKYSAYSG = "Goldfish" }
-- What the others share with this account (attribute GuildPetGifts, lines "socialIncome|0.175|name|pet"; only the
-- best one of a kind counts, one's own included). CHURN's team choice did not know: the main wore a Boba Axolotl and
-- an Elephant of its own in its FULL team next to the alts' ones - two slots for nothing. Now a shared boost counts as
-- there already when the teams to WEAR are chosen (FU.plan) and in the wax speed of a saved team (TM.speedOf). Not in
-- FU.dream, the pets to own, sell or hand out. A giver swaps pets for seconds: a gift counts for 15 min after it was
-- last seen. Off: SAB_TEAM_GIFTS = false.
T.shr = { seen = {}, now = {}, sig = "", at = 0, co = {} }
T.SHAREKEEP = 900
function T.shareTick()
  local Q = T.shr
  if os.clock() < Q.at then return false end
  Q.at = os.clock() + 5
  for line in tostring(LP:GetAttribute("GuildPetGifts") or ""):gmatch("[^\n]+") do
    local kind, v = line:match("^(social%a+)|([%d%.]+)|")
    v = tonumber(v)
    if kind and v and v > 0 then Q.seen[kind] = { v = v, at = os.clock() } end
  end
  local cur, sig = {}, {}
  if G.SAB_TEAM_GIFTS ~= false then
    for k, x in pairs(Q.seen) do if os.clock() - x.at < T.SHAREKEEP then cur[k] = x.v sig[#sig + 1] = k .. "=" .. x.v end end
  end
  table.sort(sig)
  sig = table.concat(sig, " ")
  Q.now = cur
  if sig == Q.sig then return false end
  Q.sig = sig
  local FU = G.SAB and G.SAB.FU
  if FU then FU.lastBuild = 0 end -- (the teams are looked at again)
  note("TEAM: pets the others share with me: " .. (sig ~= "" and sig or "none"))
  return true
end
function T.shareHooks(SAB)
  local FU, TM = SAB.FU, SAB.TM
  if not (FU and FU.stats and FU.plan) then return end
  local Q = T.shr
  FU._origStats, FU._origPlan = FU._origStats or FU.stats, FU._origPlan or FU.plan
  local oSt, oP = FU._origStats, FU._origPlan
  FU.stats = function(list)
    local s, soc, hk, cos = oSt(list)
    if Q.co[coroutine.running() or 0] and not FU.dreaming then
      for k, v in pairs(Q.now) do soc[k] = math.max(soc[k] or 0, v) end
    end
    return s, soc, hk, cos
  end
  local function within(f) -- (the search yields: only this thread sees the gifts)
    return function(...)
      local co = coroutine.running() or 0
      local was = Q.co[co]
      Q.co[co] = true
      local r = table.pack(pcall(f, ...))
      Q.co[co] = was
      if not r[1] then error(r[2], 0) end
      return table.unpack(r, 2, r.n)
    end
  end
  FU.plan = within(oP)
  if TM and TM.speedOf then
    TM._origSpeedOf = TM._origSpeedOf or TM.speedOf
    TM.speedOf = within(TM._origSpeedOf)
  end
end
function T.capOf(FU, list) -- the game's applyCap for this list, and its shared boosts
  local c, hc, cosmic = FU.caps(), FU.hcaps(), FU.cosmic()
  local s, soc, hk, cos = FU.stats(list)
  return function(k)
    local tot, l = s[k] or 0, (hk[k] and hc[k]) or c[k] or math.huge
    local v = math.min(tot, l)
    if cos[k] and tot > l then
      local room = 0
      for n, x in pairs(cos[k]) do room = room + math.min(x, cosmic[n] or 0) end
      v = v + math.min(tot - l, room)
    end
    return v
  end, soc
end
-- The pets to leave on when the laptop is closed (T.offTick). Away money = stack x money tier x VIP x (1 + guild%) x
-- (1 + offline pets), 10% of it for 12 h: one Huge Nebula Seahorse makes it x2.31, two x2.5 (the game's own figure,
-- measured Dec 25). And a wax that finishes while away seems to roll its glaze with the pets left on ("your pets' glaze
-- boosts work while you're away"): Dec 24 the main closed on its glaze team, 5 of 21 glazed (3 Choco, 1 Brulee), three
-- alts on farm teams 2 of 52. Both in seconds of income; the glazes count for most of a day.
function T.awayScore(FU, list)
  local cap = T.capOf(FU, list)
  local waxes = math.max(tonumber(LP:GetAttribute("WaxingCount")) or 0, 1)
  return 1650 * cap("offline") + 60000 * waxes / 180 * FU.glazeGain(cap("glaze"), cap("glazeUp"))
end
function T.socialBonus(list)
  local want = G.SAB_TEAM_SOCIAL ~= false and T.SOCIAL[T.me]
  if not want then return 0 end
  local b = 0
  for _, p in ipairs(list or {}) do
    if type(p) == "table" and p.name == want then b = math.max(b, p.variant == "Huge" and 0.2 or p.variant == "Big" and 0.12 or 0.06) end
  end
  return b
end
function T.derbyScore(FU, list)
  local c, hc, cosmic = FU.caps(), FU.hcaps(), FU.cosmic()
  local s, soc, hk, cos = FU.stats(list)
  local function lim(k) return (hk[k] and hc[k]) or c[k] or math.huge end
  local function cap(k) -- (CHURN's FU.score cap: up to the limit, a Huge's if one is worn, + the Cosmic share)
    local tot, l = s[k] or 0, lim(k)
    local v = math.min(tot, l)
    if cos[k] and tot > l then
      local room = 0
      for n, x in pairs(cos[k]) do room = room + math.min(x, cosmic[n] or 0) end
      v = v + math.min(tot - l, room)
    end
    return v
  end
  local money = (1 + cap("income")) * (1 + (soc.socialIncome or 0)) * (1 + math.min(s.cashGift or 0, lim("cashGiftPerMinute")) / 60)
  -- (Dec 24, measured: a pull gave the best butter 1.4% of the time on the main - Eagle and luck pets - and
  -- 0.3% on the alts, which wear neither. The Eagle multiplies the chance of the rarest butter of the top
  -- rarity; every alt owns Huge ones. It now takes the place of one income pet: same roll speed, so the same
  -- Derby points. A pull has 7 rolls before pets - LuckRange - so a luck pet adds less than it looks.)
  -- Off: getgenv().SAB_TEAM_EAGLE = false.
  local base, w = 7, 0.2
  if G.SAB_TEAM_EAGLE == false then base, w = 1, 0.05 end
  local rolls = (base + cap("luck") + (s.luckyPull or 0) + (soc.socialLuck or 0)) * (1 + cap("newFind"))
  return math.log(1 + cap("rollSpeed")) + 0.5 * math.log(money) + w * math.log(rolls) + T.socialBonus(list)
end
T.ar = { at = 0, stopAt = 0, pausedSince = nil }
local function freeAutoRoll()
  if T.role ~= "alt" or LP:GetAttribute("AutoRoll") == true or LP:GetAttribute("AutoRollFree") ~= true then return false end
  local R = RS:FindFirstChild("Remotes")
  local r = R and R:FindFirstChild("AutoRollAction")
  if not r then return false end
  local top = RANKS[#RANKS]
  if top and LP:GetAttribute("AutoRollStop") ~= top and os.clock() >= T.ar.stopAt then
    T.ar.stopAt = os.clock() + 30
    pcall(function() r:FireServer("Stop", top) end)
  end
  -- (v57) Derby lever pulls instead: the free Auto Roll off (at the lever, like switching it on)
  local wantOn = not T.derbyPullOn()
  if not wantOn then
    if LP:GetAttribute("AutoRollOn") == true and os.clock() >= T.ar.at and not T.tr.active then
      T.ar.at = os.clock() + 30
      local held = LP:GetAttribute("SquishyEquipped")
      local lp, w = G.SAB.QX.lever()
      if (held and held ~= "") or not (lp and w) then return true end
      G.SAB.S.running = false
      standUp()
      local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
      if hrp then hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4) end
      task.wait(1)
      pcall(function() r:FireServer("Toggle", false) end)
      task.wait(1.5)
      G.SAB.S.running = true
      note("TEAM DERBY: the free Auto Roll " .. (LP:GetAttribute("AutoRollOn") ~= true and "switched off - pulling the lever by hand (2.6x the rolls)" or "did not switch off"))
    end
    return true
  end
  if LP:GetAttribute("AutoRollOn") ~= true and os.clock() >= T.ar.at then
    T.ar.at = os.clock() + 60
    local held = LP:GetAttribute("SquishyEquipped")
    local SAB = G.SAB
    local lp, w = SAB.QX.lever()
    if (held and held ~= "") or not (lp and w) or T.tr.active then return true end
    SAB.S.running = false
    standUp()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4) end
    task.wait(1)
    pcall(function() r:FireServer("Toggle", true) end)
    task.wait(1.5)
    SAB.S.running = true
    note("TEAM: the free Auto Roll " .. (LP:GetAttribute("AutoRollOn") == true and "switched on" or "did not switch on"))
  end
  return true
end
T.freeAutoRoll = freeAutoRoll
local function selfRoll()
  -- a maxed alt with stations to spare rolls its own lever; CHURN (UPGRADES) buys and waxes what
  -- beats the weakest butter in its stack. 6 stations stay free for the main's Sushis.
  if T.role ~= "alt" or not T.up.max or os.clock() < T.self.at then return false end
  if T.derbyPullOn() then return false end -- (v57) CHURN pulls the lever itself (T.derbyPull)
  -- (v50) with the free Auto Roll on, the lever only for a butter it stopped on that nobody wants
  if LP:GetAttribute("AutoRollOn") == true then
    if not LP:GetAttribute("AutoRollPaused") then T.ar.pausedSince = nil return false end
    T.ar.pausedSince = T.ar.pausedSince or os.clock()
    if os.clock() - T.ar.pausedSince < 6 then return false end
    T.ar.pausedSince = nil -- paused: the lever pull below starts it again
  end
  local held = LP:GetAttribute("SquishyEquipped")
  -- (v42: an alt full of the best butter rolls with every station busy too - what it rolls is passed on)
  if (held and held ~= "") or (freeStations() <= (T.bestOnly and 0 or T.RES_HI) and not (T.bestOnly and T.full)) then return false end
  local SAB = G.SAB
  -- a butter this account wants is on its pad: CHURN buys it first (another pull would roll it away)
  local pn = padName()
  if pn and (isLimited(pn) or (SAB.IX.want and SAB.IX.want(key(pn))) or SAB.CFG.Targets[key(pn)]) then T.self.at = os.clock() + 2 return false end
  if SAB.S.reason and tostring(SAB.S.reason):find("cash short") then T.self.at = os.clock() + 30 return false end
  T.self.at = os.clock() + 5
  local lp, w = SAB.QX.lever()
  if not (lp and w) then return false end
  SAB.S.running = false
  standUp()
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  if hrp then hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4) end
  task.wait(0.4)
  pcall(fireproximityprompt, lp)
  T.self.pulls = T.self.pulls + 1
  task.wait(1)
  SAB.S.running = true
  return true
end
T.selfRoll = selfRoll
-- (v56, the user Dec 7: "nothing was happening" on the main - a Carnival Crate it opened left a butter
-- nobody wants on its pad, the game's Auto Roll stays stopped after a crate / a stop, and nothing pulled
-- the lever again.) Every account with Auto Roll on: stopped (AutoRollPaused) for 8 s, or the same
-- butter nobody here wants sitting on the pad for 20 s -> one lever pull (it rolls the pad on and
-- starts Auto Roll again). Never over a butter this account wants (CHURN buys it), with full hands,
-- during a pet trade, or more often than every 15 s.
T.unstick = { at = 0, pad = nil, padSince = nil, pausedSince = nil, pulls = 0 }
-- (v57) also with the Derby lever pulls (Auto Roll off), and a butter it wants but has not bought in
-- 60 s (cash short, every station busy, nobody to pass the best butter to - CHURN leaves those on the
-- pad and the pulls wait behind it) is rolled on too: nothing may hold the lever for good. A Limited
-- never: it waits for its own handling.
function T.arUnstick()
  local arOn = LP:GetAttribute("AutoRollOn") == true
  if (not arOn and not T.derbyPullOn()) or T.tr.active then T.unstick.padSince, T.unstick.pausedSince = nil, nil return false end
  if T.cratePrize and T.cratePrize() then return false end -- (v61: a crate's prize waits - T.crateCollect, the lever does nothing)
  local SAB = G.SAB
  local U = T.unstick
  local pn = padName()
  if pn ~= U.pad then U.pad, U.padSince = pn, os.clock() end
  if arOn and LP:GetAttribute("AutoRollPaused") then U.pausedSince = U.pausedSince or os.clock() else U.pausedSince = nil end
  if pn and isLimited(pn) then return false end
  local wanted = pn and ((SAB.IX.want and SAB.IX.want(key(pn))) or SAB.CFG.Targets[key(pn)])
  local stale = pn and U.padSince and os.clock() - U.padSince >= (wanted and 60 or 20)
  local stopped = not wanted and U.pausedSince and os.clock() - U.pausedSince >= 8
  if not (stale or stopped) or os.clock() < U.at then return false end
  local held = LP:GetAttribute("SquishyEquipped")
  if held and held ~= "" then return false end
  local lp, w = SAB.QX.lever()
  if not (lp and w) then return false end
  U.at = os.clock() + 15
  SAB.S.running = false
  standUp()
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  if hrp then hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4) end
  task.wait(0.4)
  pcall(fireproximityprompt, lp)
  task.wait(1)
  SAB.S.running = true
  U.pulls = U.pulls + 1
  U.pad, U.padSince, U.pausedSince = nil, nil, nil
  note(("TEAM: %s was stuck (%s) - pulled the lever"):format(arOn and "Auto Roll" or "the pad", stopped and "stopped" or ("pad: " .. tostring(pn) .. (wanted and ", not bought in 60 s" or ""))))
  return true
end
-- (v61, the user Dec 10: the main sat idle with "Auto Roll paused: take the butter from your opened crate
-- first!") A crate opened while the hands were full (the game's Auto Roll opens ticked crates by itself)
-- keeps its prize in the crate: CrateStand.Spot's CratePrompt then reads "Collect <butter>", CHURN only
-- looks for crates to OPEN, and the Auto Roll waits for good - pulling the lever does nothing. Every
-- account: with empty hands, walk to the stand and collect it; CHURN then deals with the butter as with
-- any other (waxes it if wanted, a Limited goes its own way, sells the rest). Full hands: CHURN empties
-- them first (places / sells / passes), then this collects.
T.cc = { at = 0, since = nil, n = 0, last = nil }
local function cratePrize()
  local p = myPlot()
  local cs = p and p:FindFirstChild("CrateStand")
  local spot = cs and cs:FindFirstChild("Spot")
  if not spot then return nil end
  for _, d in ipairs(spot:GetDescendants()) do
    if d:IsA("ProximityPrompt") and d.Enabled and tostring(d.ActionText):lower():find("collect") then return d, spot end
  end
  return nil
end
T.cratePrize = cratePrize
function T.crateCollect()
  local pr, spot = cratePrize()
  if not pr or T.tr.active then T.cc.since = nil return false end
  T.cc.since = T.cc.since or os.clock()
  local held = LP:GetAttribute("SquishyEquipped")
  if (held and held ~= "") or os.clock() < T.cc.at then return false end
  T.cc.at = os.clock() + 10
  local SAB = G.SAB
  local what = tostring(pr.ObjectText)
  SAB.S.running = false
  standUp(true)
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  if hrp and spot:IsA("BasePart") then pcall(function() hrp.CFrame = CFrame.new(spot.Position + Vector3.new(0, 3, 3), spot.Position) end) end
  task.wait(0.5)
  pcall(fireproximityprompt, pr)
  local t0 = os.clock()
  repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 4
  SAB.S.running = true
  local got = LP:GetAttribute("SquishyEquipped")
  T.cc.n, T.cc.last, T.cc.since = T.cc.n + (got and 1 or 0), what, nil
  note(("TEAM: %s the %s waiting in the opened crate%s"):format(got and "collected" or "tried to collect", what,
    got and " (it was holding up the Auto Roll)" or ""))
  return got ~= nil
end
-- (v62, Dec 10 guild quest check: every full alt's "Add 20 butters to your stack" / "Stack 5 Night Market
-- butters or rarer" stayed at 0 - a stack full of the best takes no new butter, and moving one out of the
-- stack and back does not count (tried live). Those are 2 of the 6 daily quests: their Guild Points and
-- guild XP.) A full alt with such a quest open moves as many plain best butters to its storage as the
-- quests still need (20 at most), waxes butters that count into the free slots (the cheapest rarity that
-- counts: a Common waxes in 15 s), and once the quests are done stores those again and puts its best
-- ones back from storage - its income is back where it was. Off: getgenv().SAB_TEAM_QUESTSLOTS = false.
T.qs = { stored = 0, want = 0, rank = 1, at = 0 }
local function esCall(what, arg)
  local r = RS.Remotes:FindFirstChild("EditStack")
  if not r then return nil end
  local ok, v = pcall(function() return r:InvokeServer(what, arg) end)
  return ok and type(v) == "table" and v or nil
end
function T.questSlots()
  local Q = T.qs
  if T.role ~= "alt" or not T.bestOnly or not BEST or T.campFirst or T.tr.active or G.SAB_TEAM_QUESTSLOTS == false then return false end
  local Cn = T.clan
  local stack, rare = Cn.inClan and (Cn.left.stack or 0) or 0, Cn.inClan and (Cn.left.rare or 0) or 0
  Q.want = math.min(20, stack + rare)
  Q.rank = (stack == 0 and rare > 0) and (RANK[Cn.rareRar or ""] or #RANKS) or 1
  if os.clock() < Q.at then return false end
  local held = LP:GetAttribute("SquishyEquipped")
  -- (the slots in use are read from the stack itself - empty ones plus the quest butters in it - so a
  -- reload of team.lua does not lose them: Dec 10 19:00, two alts were left 14 and 19 short)
  -- (v100: the whole stack was read here every 30 s on every alt; with no slot in use, none wanted and the stack not
  -- full there is nothing to do: once after loading and every 10 min.) Off: SAB_TEAM_QSREADS = true
  if not T.starter and (Q.stored > 0 or T.full or os.clock() >= (Q.lookAt or 0) or G.SAB_TEAM_QSREADS == true) then
    Q.lookAt = os.clock() + 600
    Q.at = os.clock() + 30
    local v0 = esCall("State")
    local st0 = v0 and v0.state
    if st0 and type(st0.entries) == "table" then
      local nb = 0
      for _, e in ipairs(st0.entries) do if key(e.name) ~= BEST and not e.limited and not LIMITED[key(e.name)] then nb = nb + 1 end end
      local plain = 0
      for _, e in ipairs(st0.stored or {}) do if key(e.name) == BEST and (e.glaze or "") == "" and not e.unwaxed then plain = plain + (tonumber(e.count) or 1) end end
      -- only while best ones wait in storage to come back (else the stack simply is not full yet)
      Q.stored = math.min(plain, ((tonumber(st0.capacity) or 150) - #st0.entries) + nb)
      Q.cap = tonumber(st0.capacity)
    end
  end
  if Q.want > 0 and T.full and Q.stored < Q.want then
    Q.at = os.clock() + 20
    local v = esCall("State")
    local st = v and v.state
    if not st then return false end
    local idx = {}
    for i = #st.entries, 1, -1 do
      local e = st.entries[i]
      if key(e.name) == BEST and (e.glaze or "") == "" and #idx < Q.want - Q.stored then idx[#idx + 1] = i end
    end
    local n = 0
    for _, i in ipairs(idx) do -- (highest first: the lower indices do not move)
      local r = esCall("Store", { index = i, name = st.entries[i].name, glaze = "" })
      if r and r.ok then n = n + 1 end
    end
    Q.stored = Q.stored + n
    if n > 0 then note(("TEAM QUEST: %d %s moved to storage - %d slot(s) for the guild's stack quests"):format(n, tostring(BESTNAME), Q.stored)) end
    T.fill.at = -1e9
    return n > 0
  end
  if Q.stored > Q.want and not (held and held ~= "") then
    Q.at = os.clock() + 30
    -- quests done (or fewer left): as many quest butters out as slots are not needed any more, the best
    -- ones back (the stack quest's Commons finish in 15 s: their slots come back long before a rare one's)
    local give = Q.stored - Q.want
    local v = esCall("State")
    local st = v and v.state
    if not st then return false end
    local out = 0
    for i = #st.entries, 1, -1 do
      local e = st.entries[i]
      if out < give and key(e.name) ~= BEST and not LIMITED[key(e.name)] and not e.limited then
        local r = esCall("Store", { index = i, name = e.name, glaze = e.glaze or "" })
        if r and r.ok then out = out + 1 end
      end
    end
    v = esCall("State")
    st = v and v.state
    if not st then return false end
    local room = math.min((tonumber(st.capacity) or 150) - #st.entries, give)
    local back = 0
    for _, e in ipairs(st.stored or {}) do
      if back < room and key(e.name) == BEST and (e.glaze or "") == "" and not e.unwaxed then
        local amt = math.min(tonumber(e.count) or 1, room - back)
        local r = esCall("Place", { index = e.index, name = e.name, glaze = "", unwaxed = false, amount = amt })
        if r and r.ok then back = back + (tonumber(r.placedCount) or amt) end
      end
    end
    Q.stored = math.max(0, Q.stored - back)
    if back > 0 then note(("TEAM QUEST: %d %s back in the stack (%d slot(s) still kept for open quests)"):format(back, tostring(BESTNAME), Q.stored)) end
    T.fill.at = -1e9
    return back > 0
  end
  return false
end
local function cascadeTick()
  -- (best only: no junk is handed around for cash)
  if T.role ~= "alt" or not T.up.max or T.bestOnly then return false end
  local SAB = G.SAB
  local held = LP:GetAttribute("SquishyEquipped")
  if held and held ~= "" then
    if isLimited(held) then return false end
    local s = poorerFor(key(held), SI[held] and tonumber(SI[held].price))
    if s and os.clock() >= (T.feed.globalWait or 0) then give(s) T.cas.gifts = T.cas.gifts + 1 return true end
    return false
  end
  -- anyone to give to at all?
  local any = false
  for _, s in ipairs(T.peers()) do
    if s.role == "alt" and s.fresh and tostring(s.upmax) ~= "true" and (tonumber(s.cash) or 0) * 10 < money() then any = true end
  end
  if not any or os.clock() < T.cas.at then return false end
  T.cas.at = os.clock() + 4
  local pn = padName()
  if pn and not isLimited(pn) then
    local price = SI[pn] and tonumber(SI[pn].price)
    local s = poorerFor(key(pn), price)
    local b = buyPrompt()
    if s and b and b.Enabled and price and money() >= price then
      SAB.S.running = false
      standUp()
      local part = b.Parent:IsA("Attachment") and b.Parent.Parent or b.Parent
      local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
      if hrp and part:IsA("BasePart") then hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 3)) end
      task.wait(0.6)
      pcall(fireproximityprompt, b)
      local t0 = os.clock()
      repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 5
      SAB.S.running = true
      if LP:GetAttribute("SquishyEquipped") then
        note("TEAM GIVE: bought " .. tostring(pn) .. " for " .. s.name)
        give(s)
        T.cas.gifts = T.cas.gifts + 1
      end
      return true
    end
  end
  -- roll: the lever (the same direct trigger CHURN's quest pulls use)
  local lp, w = SAB.QX.lever()
  if lp and w then
    SAB.S.running = false
    standUp()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4) end
    task.wait(0.4)
    pcall(fireproximityprompt, lp)
    T.cas.pulls = T.cas.pulls + 1
    task.wait(1.5)
    SAB.S.running = true
  end
  T.mode = "giving to poorer alts (" .. T.cas.gifts .. " given)"
  return true
end
T.cascadeTick = cascadeTick


---------------------------------------------------------------- guild quests an alt does on purpose
-- give / giveTo: a butter in hand is passed on to one of ours that has not had one from this account
-- since the reset - a Sushi or another good butter only to an alt with a free station (it waxes it, so
-- nothing is lost), anything else to the poorest (it sells it). With nothing to pass for 5 min, and for
-- a buy quest, the alt buys what its pad shows (never without the money) and rolls its lever for more.
local function rarityOf(n) local v = n and SI[n] return type(v) == "table" and v.rarity or nil end
local function guildTo(held)
  local Cn = T.clan
  local good = isGood(held)
  local best
  for _, s in ipairs(T.peers()) do
    if s.fresh and s.player and (s.holding == nil or s.holding == "") and tostring(s.trading) ~= "true"
      and os.clock() >= (T.feed.wait[s.name] or 0) and T.g.given[s.name] ~= Cn.resetsAt then
      if good then
        -- an alt that waxes it
        if s.role == "alt" and (s.free or 0) > 0 and (s.stations or 0) >= 3 and (not T.bestOnly or needsBest(s)) and (not best or prio(s.name) < prio(best.name)
          or (prio(s.name) == prio(best.name) and (s.free or 0) > (best.free or 0))) then best = s end
      elseif s.role == "alt" or not best then
        -- anything else: the poorest alt sells it (the main only when no alt is there)
        if not best or best.role == "main" or (tonumber(s.cash) or 0) < (tonumber(best.cash) or 0) then best = s end
      end
    end
  end
  return best
end
local function guildTick(now)
  if T.role ~= "alt" or T.tr.active then return false end
  local Cn = clanState()
  if not Cn.inClan or Cn.open == 0 then T.g.msg = Cn.inClan and "all guild quests done" or "" return false end
  local SAB = G.SAB
  local plainLeft = (Cn.left.give or 0) + (Cn.left.giveTo or 0)
  local giveLeft = plainLeft + (Cn.left.giveRare or 0)
  local buyLeft = Cn.left.buy or 0
  if giveLeft <= 0 and buyLeft <= 0 then T.g.idleSince = nil return false end
  if (not now and os.clock() < T.g.at) or os.clock() < (T.feed.globalWait or 0) then return false end
  local held = LP:GetAttribute("SquishyEquipped")
  if held and held ~= "" then
    T.g.idleSince = nil
    if isLimited(held) or giveLeft <= 0 then return false end
    -- best only: only the best butter is passed on (to the next account in the user's order)
    if T.bestOnly and not isGood(held) then return false end
    -- a butter this account keeps for its battle pass quests (waxing) stays, unless bought for this
    if T.pass.live and T.pass.need and not isGood(held) and held ~= T.g.mine then return false end
    -- only the "give a <rarity> butter or rarer" quest left: only a butter that rare counts
    if plainLeft <= 0 then
      local r = RANK[rarityOf(held) or ""]
      if not (Cn.giveRar and r and r >= RANK[Cn.giveRar]) then return false end
    end
    local s = guildTo(held)
    if not s then T.g.msg = "guild give: nobody to pass the " .. tostring(held) .. " to yet" return false end
    T.g.at = os.clock() + 3
    if give(s) then
      T.g.gives = T.g.gives + 1
      note(("TEAM GUILD: passed %s to %s for the guild quest"):format(tostring(held), s.name))
    end
    return true
  end
  -- nothing in hand: wait a while for a butter to pass on (the main's Sushis), then make one
  T.g.idleSince = T.g.idleSince or os.clock()
  -- (a bought butter is almost never rare enough for the rare one: that one waits for a Sushi)
  if buyLeft <= 0 and (plainLeft <= 0 or os.clock() - T.g.idleSince < 300) then
    T.g.msg = "guild give: waiting for a butter to pass on"
    return false
  end
  T.g.at = os.clock() + 4
  local pn = padName()
  -- (best only: the quest's buy is the best butter too)
  if pn and not isLimited(pn) and not (T.bestOnly and not isGood(pn)) then
    local price = SI[pn] and tonumber(SI[pn].price)
    local b = buyPrompt()
    -- never without the money (a short buy opens a Robux offer): twice the price at least
    if b and b.Enabled and price and money() >= price * 2 then
      SAB.S.running = false
      standUp()
      local part = b.Parent:IsA("Attachment") and b.Parent.Parent or b.Parent
      local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
      if hrp and part:IsA("BasePart") then hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 3)) end
      task.wait(0.6)
      pcall(fireproximityprompt, b)
      local t0 = os.clock()
      repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") or os.clock() - t0 > 5
      SAB.S.running = true
      if LP:GetAttribute("SquishyEquipped") then
        T.g.buys = T.g.buys + 1
        T.g.mine = LP:GetAttribute("SquishyEquipped")
        T.g.msg = ("guild quest: bought %s (%d bought)"):format(tostring(pn), T.g.buys)
        if buyLeft > 0 then T.clan.at = math.min(T.clan.at, os.clock() - 50) end
      end
      return true
    end
  end
  -- (audit Dec 14: with the Derby pulls on CHURN pulls the lever ~every 1.5 s already. This slower pull
  -- (CHURN stopped 1.6 s, every team tick while a give / buy quest is open) often hit the lever in its
  -- cooldown and cost Derby pulls. Rolling is CHURN's then.)
  if T.derbyPullOn() then T.g.msg = "guild quest: the Derby pulls roll for a butter to " .. (buyLeft > 0 and "buy" or "give") return false end
  local lp, w = SAB.QX.lever()
  if lp and w then
    SAB.S.running = false
    standUp()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4) end
    task.wait(0.4)
    pcall(fireproximityprompt, lp)
    T.g.pulls = T.g.pulls + 1
    task.wait(1.2)
    SAB.S.running = true
    T.g.msg = "guild quest: rolling for a butter to " .. (buyLeft > 0 and "buy" or "give")
    return true
  end
  return false
end
T.guildTick = guildTick
-- would a butter that just came in be passed on for an open guild give quest? (no server calls)
function T.guildPass(held)
  local Cn = T.clan
  if T.role ~= "alt" or T.tr.active or not Cn.inClan or isLimited(held) then return false end
  if T.bestOnly and not isGood(held) then return false end
  if T.pass.live and T.pass.need and not isGood(held) and held ~= T.g.mine then return false end
  local plain = (Cn.left.give or 0) + (Cn.left.giveTo or 0)
  if plain + (Cn.left.giveRare or 0) <= 0 then return false end
  if plain <= 0 then
    local r = RANK[rarityOf(held) or ""]
    if not (Cn.giveRar and r and r >= RANK[Cn.giveRar]) then return false end
  end
  if os.clock() < (T.feed.globalWait or 0) then return false end
  return guildTo(held) ~= nil
end
-- points: shop items cost guild points only. An alt (never the main: its points are the user's) buys
-- Speedy Wax while 3+ of its waxes run, and Guild XP with what is over 300 points.
-- GUILD SHOP: what each account spends its guild points on, chosen per account (the user, Nov 29: the
-- alts only on guild XP - every kind of it (+300, +600, +1000, whatever comes); the main is the user's to
-- spend by hand, so nothing for it unless set).
-- A choice is a list of words matched against a shop item's id, kind or perk: "xp" (every Guild XP Gift),
-- "wax" / "luck" / "glaze" (those perks), "income", "potion", "finish", "party" (party perks), or an exact
-- item id ("xp1000"). Set it with getgenv().SAB_TEAM_SHOP = { o_oFlame3 = {...}, alt = {...}, Name = {...} }
-- before team.lua, or a file SAB/team/shop_<Name>.txt with the words comma-separated ("none" = nothing).
-- (v63, the user Dec 10 19:09: "U can use the mains guild points as u see fit" - the main too)
T.SHOP_DEFAULT = { alt = { "xp" }, main = { "xp" } }
local function shopChoice()
  local ok, body = pcall(readfile, DIR .. "/shop_" .. T.me .. ".txt")
  if ok and type(body) == "string" and body:match("%S") then
    local l = {}
    for w in body:lower():gmatch("[%w_]+") do if w ~= "none" then l[#l + 1] = w end end
    return l, "file"
  end
  local o = G.SAB_TEAM_SHOP
  if type(o) == "table" then
    local l = o[T.me] or o[T.role]
    if type(l) == "table" then return l, "getgenv" end
  end
  return T.SHOP_DEFAULT[T.role] or {}, "default"
end
T.shopChoice = shopChoice
local function shopWants(it, choice)
  for _, w in ipairs(choice) do
    w = tostring(w):lower()
    if w == tostring(it.id):lower() or w == tostring(it.kind):lower() or (it.perk and w == tostring(it.perk):lower())
      or (w == "party" and it.party) then
      -- (a party perk only when asked for by "party" or its id: "luck" alone means the plain Lucky Pulls)
      if not it.party or w == "party" or w == tostring(it.id):lower() then return true end
    end
  end
  return false
end
T.shopWants = shopWants
-- (v62, the user Dec 10: "i have started a new guild so i need u to help upgrade our guild and make it
-- stronger and better and level it up as quickly and efficiently as possible as well as unlock the
-- upgrades") The guild bank (GuildBank): members donate Guild Points, only the Captain spends them.
-- Upgrades (each a guild level gate): Guild Money / Wax / Glaze / Luck 3000, 6000, 12000, 24000, 48000
-- points at guild level 4, 8, 12, 16, 20 (+2% income, +2% wax speed, +1% Golden, +1 roll every 10..2
-- pulls a level); Islands 2000 / 3500 / 5000 at level 3 / 5 / 7 (6 more players each); Member Slots from
-- level 5. Guild XP (levels 2000 / 6000 / 12000 / 20000 / 32000 / 48000 / 70000 / 100000 / 140000 /
-- 192000 / 260000 ...) comes from the daily quests (~3400 a member a day with the bonus) and XP gifts.
-- With 10 accounts the quests alone pass level 4 tomorrow and 8 in ~3 days, while the four tracks need
-- 12000 + 24000 points by then: the points are the short side. So every alt donates its Guild Points
-- while the bank holds less than what the guild can buy by its next level (T.bankNeed), and buys XP
-- gifts with them only when the bank is ahead. The Captain buys in the order Money, Wax, Glaze, Luck as
-- soon as a level and the bank allow; Islands only when the members would not fit. (v63: the main's own
-- Guild Points too - the user Dec 10 19:09.) Off: getgenv().SAB_TEAM_GUILDBANK = false.
T.BANK_ORDER = { "money", "wax", "glaze", "luck" }
T.bankT = { at = 0, donated = 0, bought = 0, msg = "" }
local TRACK_COSTS, TRACK_GATES = { 3000, 6000, 12000, 24000, 48000 }, { 4, 8, 12, 16, 20 }
local ISLE_COSTS, ISLE_GATES = { 0, 2000, 3500, 5000 }, { 0, 3, 5, 7 }
pcall(function()
  local GB = require(RS.Modules.GuildBank)
  local t = GB.tuning
  if type(t) == "table" and type(t.trackCosts) == "table" then TRACK_COSTS, TRACK_GATES = t.trackCosts, t.trackGates end
end)
-- what the bank should hold: every upgrade the guild can buy now or at its next level
function T.bankNeed(Cn)
  local L = tonumber(Cn.level) or 1
  local up = type(Cn.bank) == "table" and type(Cn.bank.up) == "table" and Cn.bank.up or {}
  local need = 0
  for _, id in ipairs(T.BANK_ORDER) do
    for lv = (tonumber(up[id]) or 0) + 1, #TRACK_COSTS do
      if (TRACK_GATES[lv] or 99) <= L + 1 then need = need + TRACK_COSTS[lv] end
    end
  end
  return need
end
-- (v95, the user Dec 15 11:12: "none of the alts buy any guild stuff from the shop or any guild points
-- donated, i want all guild point saving") alts keep every Guild Point: no bank donations, no guild shop
-- buys (XP gifts, perks), GUILD XP BUYS switched off. 11:13: "including the main it should also save".
-- (v96, the user Dec 24 06:16, o_oFlame3 being Captain of the guild again: "yes u can turn off the save
-- guild point rule") Off now; back on: SAB_TEAM_GUILDSAVE = true. Points go to the guild's upgrades only
-- (T.guildBank below); the shop's XP gifts stay off (1150 points for ~1.3 h of play-time XP).
function T.guildSave()
  return G.SAB_TEAM_GUILDSAVE == true
end
-- (v96) rewritten: Money / Wax / Glaze / Luck upgrades only. Points are donated only when the guild's level
-- already allows the next one AND bank + our accounts' points cover it: the richest account first, only the
-- gap. The state is read again before every point; buying needs this account to be the Captain (head). Never
-- Islands, slots, boosts, roles, invites or anything Robux.
T.BANK_GO = true -- (the user Dec 24 06:47: "you can do the guild upgrades")
-- (v98, the user Dec 24 06:47: "set up a whole plan, like first this is being bought, then that ... a whole
-- future layout ... in terms of how much it costs and how effective and useful") The buying order, best value
-- per point first (worked out Dec 24 from the game's code):
--   Money +2 points of guild income, for everyone: ~+1.75% of all cash a level
--   Wax   +2% wax speed: a new tier's stack fills that much sooner, and more glaze rolls after it
--   Glaze +1% Golden a finish: ~3.5% more glazes with the glaze team (27.6% -> 28.6%)
--   Luck  the accounts have ~15 luck rolls a pull: level 2 adds 0.025, ~0.2% more finds - last
-- Not in it: member / Vice slots (11 of 20 members), Islands (the user's rule), 30-minute boosts (1500 each),
-- XP gifts (1.7 XP a point; an hour of the six being online is ~1440 XP).
-- A step whose level is not reached yet is saved for; a later one only goes first when both are covered.
T.BANK_PLAN = { "glaze:2", "money:3", "wax:3", "glaze:3", "money:4", "wax:4", "glaze:4", "money:5", "wax:5", "luck:2", "luck:3", "glaze:5", "luck:4", "luck:5" }
function T.bankNext(Cn, pool)
  local ok, GB = pcall(require, RS.Modules.GuildBank)
  local up = type(Cn.bank) == "table" and type(Cn.bank.up) == "table" and Cn.bank.up or {}
  if not ok or type(GB) ~= "table" or type(GB.nextBuy) ~= "function" then return nil end
  local reserve, waits = 0, nil
  for _, step in ipairs(T.BANK_PLAN) do
    local id, lv = step:match("^(%a+):(%d+)$")
    lv = tonumber(lv)
    local have = tonumber(up[id]) or 0
    if have < lv then
      local okN, n = pcall(GB.nextBuy, "up:" .. id, { up = up })
      if okN and type(n) == "table" and not n.maxed and (tonumber(n.cost) or 0) > 0 and have + 1 == lv then
        local cost, gate = tonumber(n.cost), tonumber(n.gate) or 99
        if gate > (tonumber(Cn.level) or 1) then
          reserve = reserve + cost
          waits = waits or ("%s %d (%d) at guild level %d"):format(id, lv, cost, gate)
        elseif reserve == 0 or (tonumber(pool) or 0) >= reserve + cost then
          return "up:" .. id, cost, lv, id
        end
      end
    end
  end
  return nil, waits
end
function T.guildBank()
  if T.guildSave() or not (T.BANK_GO or G.SAB_TEAM_GUILDBANK == true) or G.SAB_TEAM_GUILDBANK == false or not T.clan.inClan or type(T.clan.bank) ~= "table" or os.clock() < T.bankT.at then return end
  T.bankT.at = os.clock() + 15
  T.bankDonating = false
  local R = RS.Remotes:FindFirstChild("ClanRequest")
  local mine, sum, richest = tonumber(T.clan.points) or 0, tonumber(T.clan.points) or 0, true
  -- (points go into the bank only while one of our accounts here is the Captain: only the Captain spends it)
  local ourCap = T.clan.bank.captain == true
  for _, s in ipairs(T.peers()) do
    if s.fresh and s.name ~= T.me then
      local p = tonumber(s.gpts) or 0
      if T.clan.id ~= "" and tostring(s.gid or "") == T.clan.id then
        sum = sum + p
        if tostring(s.gcap) == "true" then ourCap = true end
        if p > mine or (p == mine and s.name < T.me) then richest = false end
      end
    end
  end
  local bank = tonumber(T.clan.bank.bank) or 0
  local card, cost = T.bankNext(T.clan, bank + sum)
  if not (R and card) then T.bankT.msg = ("bank %d + ours %d, saving for %s"):format(bank, sum, tostring(cost or "nothing more")) return end
  T.bankT.msg = ("bank %d + ours %d / %d for %s"):format(bank, sum, cost, card)
  local isCap = T.clan.bank.captain == true
  if not ourCap then T.bankT.msg = T.bankT.msg .. " - waiting: none of ours here is the Captain" return end
  if not (isCap and bank >= cost) and not (bank < cost and bank + sum >= cost and richest and mine >= 50) then return end
  -- everything again from a fresh answer before a point is spent
  local ok, v = pcall(function() return R:InvokeServer("state") end)
  local d = ok and type(v) == "table" and type(v.data) == "table" and v.data or nil
  local B, c = d and d.bank, d and d.clan
  if type(B) ~= "table" or type(c) ~= "table" or tostring(c.id or "") ~= T.clan.id then return end
  T.clan.bank, T.clan.level, T.clan.points = B, tonumber(c.level) or 1, tonumber(d.points) or 0
  local lv, id
  card, cost, lv, id = T.bankNext(T.clan, (tonumber(B.bank) or 0) + sum)
  if not card then return end
  bank = tonumber(B.bank) or 0
  if bank >= cost then
    if B.captain ~= true or c.myRole ~= "head" then return end
    local k = card .. ":" .. lv
    if T.bankT.tried == k and os.clock() < (T.bankT.triedAt or 0) + 600 then return end
    T.bankT.tried, T.bankT.triedAt = k, os.clock()
    local okB, r = pcall(function() return R:InvokeServer("bankBuy", card) end)
    local good = okB and type(r) == "table" and r.ok
    note(("TEAM GUILD BANK: Guild %s %d for %d points - %s"):format(id, lv, cost, good and "bought" or ("no: " .. tostring(type(r) == "table" and (r.reason or r.text) or r))))
    if good then T.bankT.bought = T.bankT.bought + 1 end
    T.clan.at = -1e9
    return
  end
  local amt = math.floor(math.min(T.clan.points, cost - bank))
  if amt < 1 or not richest or bank + sum < cost then return end
  T.bankDonating = true
  local okD, r = pcall(function() return R:InvokeServer("bankDonate", "custom", amt) end)
  if okD and type(r) == "table" and r.ok then
    T.bankT.donated = T.bankT.donated + amt
    note(("TEAM GUILD BANK: donated %d Guild Points (bank %d / %d for %s)"):format(amt, bank + amt, cost, card))
  else
    note("TEAM GUILD BANK: donation refused: " .. tostring(type(r) == "table" and (r.reason or r.text) or r))
    T.bankT.at = os.clock() + 600
  end
  T.clan.at = -1e9
end
local function guildShop()
  if T.guildSave() then
    local C = G.SAB and G.SAB.CFG
    if C and C.GuildXpBuy == true then C.GuildXpBuy = false T.hk.saveAt = 0 note("TEAM: guild points saved - no donations or guild shop buys") end
    return
  end
  local Cn = T.clan
  if not Cn.inClan or T.shopOff or os.clock() < T.g.shopAt then return end
  if T.bankDonating then return end -- (v62: the points go to the guild bank first)
  -- (v96: the points are for the guild's upgrades - no perks from the shop with them unless asked)
  if G.SAB_TEAM_GUILDSHOP == false or (G.SAB_TEAM_GUILDSHOP == nil and not (G.SAB and G.SAB.CFG and G.SAB.CFG.GuildXpBuy == true)) then return end
  T.g.shopAt = os.clock() + 90
  local choice = shopChoice()
  -- (v55, the user Dec 7: the alts stop buying Guild XP gifts - CHURN's GUILD XP BUYS switch (Server >
  -- Helping, CFG.GuildXpBuy, off by default and saved per account) has to be on for any XP gift)
  local xpOn = G.SAB and G.SAB.CFG and G.SAB.CFG.GuildXpBuy == true
  if not xpOn then
    local l = {}
    for _, w in ipairs(choice) do if tostring(w):lower() ~= "xp" and not tostring(w):lower():match("^xp%d") then l[#l + 1] = w end end
    choice = l
  end
  if #choice == 0 then return end
  local shop = Cn.shop
  if type(shop) ~= "table" then return end
  local items = {}
  for _, it in ipairs(type(shop.daily) == "table" and shop.daily or {}) do if type(it) == "table" and it.id then items[#items + 1] = it end end
  for _, it in ipairs(type(shop.list) == "table" and shop.list or {}) do if type(it) == "table" and it.id then items[#items + 1] = it end end
  if not xpOn then
    local keep = {}
    for _, it in ipairs(items) do if it.kind ~= "xp" then keep[#keep + 1] = it end end
    items = keep
  end
  -- guild XP first by XP per point (Big Guild XP Gift 1000/600 beats 300/200), then the rest cheapest first
  local function val(it) return it.kind == "xp" and (tonumber(it.amount) or 0) / math.max(1, tonumber(it.price) or 1) or -1 end
  table.sort(items, function(a, b)
    if val(a) ~= val(b) then return val(a) > val(b) end
    return (tonumber(a.price) or 0) < (tonumber(b.price) or 0)
  end)
  local waxing = tonumber(LP:GetAttribute("WaxingCount")) or 0
  for _, it in ipairs(items) do
    local price = tonumber(it.price)
    if price and not it.bought and not it.locked and price <= (tonumber(Cn.points) or 0) and shopWants(it, choice) then
      -- a timed perk only when it does something (a wax perk with 3+ waxes running, not on top of one)
      local useful = true
      if it.kind == "perk" and it.perk == "wax" then useful = waxing >= 3 and os.time() >= (T.g.waxUntil or 0) end
      if useful then
        local ok, v = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("buy", it.id) end)
        if ok and type(v) == "table" and v.ok then
          T.g.bought = T.g.bought + 1
          if it.kind == "perk" and it.perk == "wax" then T.g.waxUntil = os.time() + (tonumber(it.minutes) or 10) * 60 end
          note(("TEAM GUILD: bought %s (%s) for %d points"):format(tostring(it.text or it.id), tostring(it.id), price))
          T.g.shopAt = os.clock() + 5 -- (the next one soon: the points may cover more)
        else
          note(("TEAM GUILD: shop said no to %s: %s"):format(tostring(it.text or it.id), tostring(type(v) == "table" and (v.reason or v.text) or v)))
          T.g.shopAt = os.clock() + 600
        end
        T.refreshClan()
        return
      end
    end
  end
end
T.guildShop = guildShop
-- an invite from the main's own guild is taken (the user invites the alts there; nothing else is joined)
local function guildJoin()
  local Cn = T.clan
  if T.role ~= "alt" or Cn.inClan or #Cn.invites == 0 or os.clock() < (T.g.joinAt or 0) then return end
  T.g.joinAt = os.clock() + 60
  local main
  for _, s in ipairs(T.peers()) do if s.role == "main" and s.fresh then main = s end end
  local gid, graw = main and tostring(main.gid or "") or "", main and tostring(main.graw or "") or ""
  if gid == "" then return end
  for _, iv in ipairs(Cn.invites) do
    local id = iv.id or iv.c
    if type(iv) == "table" and id and (tostring(id) == gid or (graw ~= "" and tostring(iv.name or iv.nm or "") == graw)) then
      local ok, v = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("respond", id, true) end)
      note(("TEAM GUILD: invited to the main's guild %s by %s - %s"):format(tostring(iv.name or graw), tostring(iv.from or iv.f or "?"),
        (ok and type(v) == "table" and v.ok) and "joined" or ("not joined: " .. tostring(type(v) == "table" and (v.reason or v.text) or v))))
      T.refreshClan()
      return
    end
  end
end
T.guildJoin = guildJoin


---------------------------------------------------------------- the game's pop-ups between our own accounts
-- (all these accounts are ours: nothing to read) - "Trade Complete!" -> OK, a gift's reveal -> Close
-- (not "Say Thanks": that would put a thank-you pop-up on the giver's screen), a thank-you -> hidden
T.pops = { n = 0 }
local function press(btn)
  if not btn then return false end
  local done = false
  for _, sig in ipairs({ "Activated", "MouseButton1Click" }) do
    pcall(function()
      if type(firesignal) == "function" then firesignal(btn[sig]) done = true
      elseif type(getconnections) == "function" then
        for _, c in ipairs(getconnections(btn[sig])) do pcall(function() c:Fire() end) done = true end
      end
    end)
    if done then break end
  end
  return done
end
local POPS = {
  { name = "TradeResultGui", button = { "Well", "OkButton" } },
  { name = "GiftRevealGui", button = { "Stage", "CloseButton" } },
  { name = "GiftThanksGui" },
}
local function popupTick()
  local pg = LP:FindFirstChild("PlayerGui")
  -- "<name> helped your wax!" (a guild member, or anyone): the card's own "Thank" button
  local hn = pg and pg:FindFirstChild("HelpNoteGui")
  local card = hn and hn:FindFirstChild("Card")
  if card and card.Visible and card:FindFirstChild("ThanksButton") then
    press(card.ThanksButton)
    T.pops.thanks = (T.pops.thanks or 0) + 1
  end
  local mg = pg and pg:FindFirstChild("MainGui")
  if not mg then return end
  -- the guild's own cards: one with a single button ("Yay!", "Got it!", "Yes" on a welcome) is only news
  -- and is closed with it; one with a choice (an invite, "join a guild", a friend's guild) is left alone
  local cp = mg:FindFirstChild("ClanPopupGui")
  if cp and cp.Visible then
    local pb, sb = cp:FindFirstChild("PrimaryButton", true), cp:FindFirstChild("SecondaryButton", true)
    if pb and not (sb and sb.Visible) and os.clock() >= (T.pops.clanAt or 0) then
      T.pops.clanAt = os.clock() + 2
      press(pb)
      T.pops.clan = (T.pops.clan or 0) + 1
    end
  end
  for _, pp in ipairs(POPS) do
    local g = mg:FindFirstChild(pp.name)
    if g and g:IsA("GuiObject") and g.Visible then
      local btn = g
      for _, part in ipairs(pp.button or {}) do btn = btn and btn:FindFirstChild(part) end
      if pp.button and btn ~= g then press(btn) end
      task.delay(0.8, function() if g.Visible then g.Visible = false end end) -- in case the press did nothing
      T.pops.n = T.pops.n + 1
    end
  end
end
T.popupTick = popupTick
-- Game panels left open: on Dec 25 the main's screen was covered by the presents screen (PresentOpenGui, opened by
-- the game itself, drawing two 3D views every frame) and three alts stood behind "While you were away" for hours -
-- the game shows its next join pop-up only when the last one is closed. Each is closed with its OWN close button,
-- after it has been open long enough for the user to be done with it; never a button that opens, buys or gifts.
-- Off: SAB_TEAM_PANELS = false.
T.PANELS = {
  { name = "AwayButterGui", secs = 20, buttons = { { "Well", "OkButton" } } },
  { name = "PresentOpenGui", secs = 90, buttons = { { "Grid", "Buttons", "Done" }, { "ExitButton" } } },
  { name = "UpdateLogGui", secs = 90, buttons = { { "ExitButton" } } },
  { name = "VipOfferGui", secs = 20, buttons = { { "ExitButton" } } },
}
T.pn = { at = 0, since = {}, n = 0 }
function T.panelTick()
  if G.SAB_TEAM_PANELS == false or os.clock() < T.pn.at then return false end
  T.pn.at = os.clock() + 10
  local pg = LP:FindFirstChild("PlayerGui")
  local mg = pg and pg:FindFirstChild("MainGui")
  if not mg then return false end
  local did = false
  for _, p in ipairs(T.PANELS) do
    local g = mg:FindFirstChild(p.name)
    if not (g and g:IsA("GuiObject") and g.Visible) then T.pn.since[p.name] = nil
    else
      T.pn.since[p.name] = T.pn.since[p.name] or os.clock()
      if os.clock() - T.pn.since[p.name] >= p.secs then
        T.pn.since[p.name] = nil -- (did not close: the wait starts again)
        for _, path in ipairs(p.buttons) do
          local b, shown = g, true
          for _, part in ipairs(path) do
            b = b and b:FindFirstChild(part)
            if b and b.Visible == false then shown = false end
          end
          if b and shown then
            press(b)
            did, T.pn.n = true, T.pn.n + 1
            note("TEAM: closed the game's leftover panel " .. p.name)
            break
          end
        end
      end
    end
  end
  return did
end
-- (v94, the user Dec 14 15:25: a butter gift turns the receiver's screen white - the game's full-screen
-- gift reveal (MainGui.GiftRevealGui, opened by its GiftRevealHandler on Remotes.GiftReceived) covers
-- everything, the script's window too, until popupTick closes it a few seconds later. "Yes block
-- animation".) The game's own GiftReceived listener is switched off (the gift itself is the server's;
-- CHURN's own listener still logs it and sends the thanks), and should the reveal open anyway it is hidden
-- the same frame. Off: getgenv().SAB_TEAM_GIFTANIM = true.
T.gift = { blocked = 0, hooked = false, hidden = 0 }
local function isRevealFn(f)
  local ok, src = pcall(function() return debug.info(f, "s") end)
  if ok and type(src) == "string" and src:find("GiftReveal", 1, true) then return true end
  local okE, env = pcall(getfenv, f)
  local sc = okE and type(env) == "table" and rawget(env, "script")
  return typeof(sc) == "Instance" and sc.Name:find("GiftReveal", 1, true) ~= nil
end
function T.giftHooks()
  if G.SAB_TEAM_GIFTANIM == true then return false end
  local did = false
  local R = RS:FindFirstChild("Remotes")
  local ev = R and R:FindFirstChild("GiftReceived")
  if ev and type(getconnections) == "function" then
    local okC, list = pcall(getconnections, ev.OnClientEvent)
    for _, c in ipairs(okC and list or {}) do
      local f = c.Function
      if f and isRevealFn(f) and c.Enabled ~= false then
        pcall(function() c:Disable() end)
        T.gift.blocked = T.gift.blocked + 1
        did = true
      end
    end
  end
  if not T.gift.hooked then
    local pg = LP:FindFirstChild("PlayerGui")
    local mg = pg and pg:FindFirstChild("MainGui")
    local g = mg and mg:FindFirstChild("GiftRevealGui")
    if g and g:IsA("GuiObject") then
      T.gift.hooked = true
      if g.Visible then g.Visible = false end
      g:GetPropertyChangedSignal("Visible"):Connect(function()
        if g.Visible and G.SAB_TEAM == T and G.SAB_TEAM_GIFTANIM ~= true then
          g.Visible = false
          T.gift.hidden = T.gift.hidden + 1
        end
      end)
      did = true
    end
  end
  if did then note(("TEAM: gift reveal blocked (%d game listener(s) off)"):format(T.gift.blocked)) end
  return did
end

---------------------------------------------------------------- Christmas: Elf Jobs and gift wrapping
-- (v72, the user Dec 12: "a whole new battlepass, Santa's elf jobs ... a whole lot of new things".)
-- ElfJobsConfig / ElfJobsAction ("state" -> true, { on, started, finished, step, jobs = { id, goal,
-- progress, done, current, snowflakes } , decor }; "start"; "pick", decorId): five jobs in a row for
-- Snowflakes (crank: pull 25, shelves: buy 10, sleigh: stack 8, special: stack 2 Rare+, fire: play 20 min)
-- and a decor at the end. The team starts them, picks the first decor at the end, and hands the
-- current job to the guild-quest machinery (pull -> CHURN's quest pulls, buy/stack/rare -> T.clan.left).
local WrapCfg, ElfCfg
pcall(function() WrapCfg = require(RS.Modules.WrappingConfig) end)
pcall(function() ElfCfg = require(RS.Modules.ElfJobsConfig) end)
T.elf = { at = -1e9, cur = nil, msg = "" }
function T.elfTick()
  if os.clock() - T.elf.at < 120 then return T.elf end
  T.elf.at = os.clock()
  local r = RS.Remotes:FindFirstChild("ElfJobsAction")
  if not r or G.SAB_TEAM_ELF == false then return T.elf end
  local ok, a, st = pcall(function() return r:InvokeServer("state") end)
  if not (ok and type(st) == "table") or st.on == false then T.elf.cur = nil return T.elf end
  if not st.started and not st.finished then
    task.wait(2.5) -- ("Slow down!" right after the state call)
    local okS, a2, b2 = pcall(function() return r:InvokeServer("start") end)
    if okS and a2 then
      note("TEAM ELF JOBS: started")
      T.elf.at = os.clock() - 110
    else
      T.elf.fails = (T.elf.fails or 0) + 1
      if T.elf.fails <= 2 then note("TEAM ELF JOBS: could not start: " .. tostring(okS and b2 or a2)) end
      T.elf.at = os.clock() + 480
    end
    return T.elf
  end
  T.elf.cur = nil
  local done = 0
  for _, j in ipairs(st.jobs or {}) do
    if j.done then done = done + 1
    elseif j.current or not T.elf.cur then
      local cfg
      for _, c in pairs((ElfCfg or {}).jobs or {}) do if c.id == j.id then cfg = c end end
      T.elf.cur = { id = j.id, kind = cfg and cfg.kind or j.id, left = math.max(0, (tonumber(j.goal) or 0) - (tonumber(j.progress) or 0)), title = j.title }
    end
  end
  T.elf.msg = ("elf jobs %d/%d%s"):format(done, #(st.jobs or {}), T.elf.cur and (" - " .. tostring(T.elf.cur.title) .. " " .. T.elf.cur.left .. " left") or "")
  -- (the three daily jobs, 20 Snowflakes each, new at 00:00 UTC: pulls, buys and waxes count by themselves)
  if type(st.daily) == "table" and type(st.daily.jobs) == "table" then
    local dn, open = 0, {}
    for _, j in ipairs(st.daily.jobs) do
      if j.done then dn = dn + 1 else open[#open + 1] = ("%s %s/%s"):format(tostring(j.title), tostring(j.progress), tostring(j.goal)) end
    end
    T.elf.msg = ("%s, today %d/%d%s"):format(T.elf.msg, dn, #st.daily.jobs, #open > 0 and (" (" .. table.concat(open, ", ") .. ")") or "")
  end
  if (st.finished or done >= #(st.jobs or {})) and not st.picked and type(st.decor) == "table" and st.decor[1] and LP:GetAttribute("ElfJobsReady") == true then
    local okP = pcall(function() return r:InvokeServer("pick", st.decor[1]) end)
    if okP then note("TEAM ELF JOBS: all done - picked " .. tostring(st.decor[1])) end
  end
  return T.elf
end
-- the current elf job, read into the guild quest needs (clanState) and CHURN's quest pulls
function T.elfMerge(Cn)
  local e = T.elf.cur
  if not e or e.left <= 0 then return end
  if e.kind == "buy" or e.kind == "stack" or e.kind == "rare" then
    Cn.left[e.kind] = math.max(Cn.left[e.kind] or 0, e.left)
    Cn.open = math.max(Cn.open, 1)
    if e.kind ~= "buy" then Cn.need = true end
    if e.kind == "rare" and not Cn.rareRar then Cn.rareRar = "Rare" end
  end
end
function T.elfHooks()
  local SAB = G.SAB
  local QX = SAB and SAB.QX
  if not QX or QX._elfT == T then return end
  QX._elfOrig = QX._elfOrig or QX.refresh
  local orig = QX._elfOrig
  QX._elfT = T
  QX.refresh = function(...)
    local r = orig(...)
    local e = T.elf.cur
    if e and e.kind == "pull" and e.left > 0 then QX.pullLeft = math.max(QX.pullLeft or 0, e.left) end
    local g = T.goldLeft()
    if g > 0 then QX.pullLeft = math.max(QX.pullLeft or 0, g) end
    return r
  end
end

-- Gift wrapping (WrappingConfig / WrappingAction): butters from the pantry (stored, never the stack)
-- wrapped at the sleigh conveyor in Santa's Workshop for Snowflakes by rarity, 300 a day; they also
-- count toward everyone's milestones (5k Snow Day, 15k 2x wax hour, 30k a free Huge Reindeer for every
-- player). The way in is the hub door (ChristmasWorkshopDoor EnterPrompt: InWorkshop = true), then
-- workshop.Spots.Conveyor within 42 studs; T.goHome brings the account back. Wrapped: only stored
-- butters below the best tier and below Carnival, never a Limited or one the index still misses,
-- most Snowflakes first. Once a day per account, not during the campfire, a trade or with something in hand.
T.wrap = { at = 0, day = -1, done = 0, msg = "" }
local WRAP_NEVER = { Carnival = true, Limited = true }
-- (Dec 14 audit: a stack that fills with Mooncakes pushes its Funnel Cakes into storage, where they earn
-- nothing - and Carnival was never wrapped. The lower stored butters run out within days (trashgame6o9 had
-- ~1800 Snowflakes' worth on Dec 12), the main had nothing to wrap at all, and the 5000 prize needs the
-- supply.) Carnival butters are wrapped LAST: only what is left of the day's 300 after everything below
-- them. Off: getgenv().SAB_TEAM_WRAPCARNIVAL = false.
function T.wrapPick(rows)
  local list = {}
  for _, row in ipairs(rows or {}) do
    local n = tostring(row.name)
    local k = key(n)
    local e = SI[n]
    local rar = type(e) == "table" and e.rarity or row.rarity
    local wantIx = G.SAB and G.SAB.IX and G.SAB.IX.want and G.SAB.IX.want(n)
    local glz = row.glaze ~= nil and row.glaze ~= "" and row.glaze ~= false
    -- (v96: glazed butters can be wrapped since Dec 16 and pay no more than plain ones: never them, never a
    -- favourite, never the last / best one the game itself marks)
    if (tonumber(row.count) or 0) > 0 and not glz and (tonumber(row.favorites) or 0) <= 0 and not row.last and not row.best
      and not isLimited(n) and not GOOD[k] and not T.TIER[k] and k ~= BEST
      and (not WRAP_NEVER[tostring(rar)] or (rar == "Carnival" and G.SAB_TEAM_WRAPCARNIVAL ~= false))
      and rar ~= BESTRAR and not wantIx and type(e) == "table" then
      list[#list + 1] = { name = n, count = tonumber(row.count), flakes = tonumber(row.snowflakes) or 1, last = rar == "Carnival" }
    end
  end
  table.sort(list, function(a, b)
    if a.last ~= b.last then return not a.last end
    if a.flakes ~= b.flakes then return a.flakes > b.flakes end return a.count > b.count end)
  return list
end
function T.wrapTick()
  if G.SAB_TEAM_WRAP == false or T.campFirst or T.tr.active or os.clock() < T.wrap.at then return false end
  local h = LP:GetAttribute("SquishyEquipped")
  if h ~= nil and h ~= "" then return false end
  T.wrap.at = os.clock() + 600
  local r = RS.Remotes:FindFirstChild("WrappingAction")
  if not (r and WrapCfg) or RS:GetAttribute(WrapCfg.giftsFlag or "ChristmasGiftsGiven") == false then return false end
  local ok, st = pcall(function() return r:InvokeServer("state") end)
  if not (ok and type(st) == "table" and st.open) then return false end
  local cap = tonumber(st.cap) or 300
  if (tonumber(st.today) or 0) >= cap then T.wrap.msg = "wrapped the day's " .. cap return false end
  local picks = T.wrapPick(st.rows)
  if #picks == 0 then T.wrap.msg = "nothing to wrap" return false end
  local SAB = G.SAB
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  -- (v73: on the Islands the door sits in workspace.Islands.<n>, and may be streamed out: the nearest one,
  -- after asking for the hub to stream in)
  local function findDoor()
    local best, bd
    for _, d in ipairs(workspace:GetDescendants()) do
      if d:IsA("ProximityPrompt") and d.Name == "EnterPrompt" and d.Parent and d:FindFirstAncestor("ChristmasWorkshopDoor") then
        local pp = d.Parent
        local ok2, pos = pcall(function() return pp:IsA("Attachment") and pp.WorldPosition or pp.Position end)
        local dist = (ok2 and hrp) and (pos - hrp.Position).Magnitude or 1e9
        if not bd or dist < bd then best, bd = d, dist end
      end
    end
    return best
  end
  local door = findDoor()
  if not door and hrp then
    local isl = tonumber(LP:GetAttribute("Island"))
    local c = (isl and T.islandCentre and T.islandCentre(isl)) or Vector3.new(0, 5, 0)
    -- (audit Dec 14: never waited on - v68; stall_SeatOnMyPickle Dec 13 shows this tick hung 291 s)
    task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(c) end) end)
    task.wait(2)
    door = findDoor()
  end
  if not (door and hrp) then T.wrap.msg = "no workshop door" return false end
  local wasRunning = SAB and SAB.S and SAB.S.running
  if SAB and SAB.S then SAB.S.running = false end
  local function done(msg)
    T.wrap.msg = msg
    if SAB and SAB.S and wasRunning then SAB.S.running = true end
    T.home.at = 0
    return true
  end
  if SAB and SAB.PF and SAB.PF.hold then pcall(SAB.PF.unpin, true) end
  if seated() then standUp(true) task.wait(0.3) end
  local pp = door.Parent
  local dpos = pp:IsA("Attachment") and pp.WorldPosition or pp.Position
  pcall(function() hrp.CFrame = CFrame.new(dpos + Vector3.new(0, 1, 3)) end)
  task.wait(0.6)
  pcall(fireproximityprompt, door)
  local t0 = os.clock()
  repeat task.wait(0.3) until LP:GetAttribute("InWorkshop") == true or os.clock() - t0 > 8
  if LP:GetAttribute("InWorkshop") ~= true then return done("could not get into the workshop") end
  task.wait(1)
  local W = workspace:FindFirstChild("ChristmasWorkshop")
  local C = W and W:FindFirstChild("Spots") and W.Spots:FindFirstChild("Conveyor")
  hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  if not (C and hrp) then return done("no sleigh conveyor") end
  pcall(function() hrp.CFrame = CFrame.new(C.Position + Vector3.new(4, 3, 0)) end)
  task.wait(1.2)
  local today, gotFlakes, wrapped = tonumber(st.today) or 0, 0, 0
  for _, p in ipairs(picks) do
    local left = p.count
    while left > 0 and today < cap do
      local amt = math.min(left, tonumber(WrapCfg.maxPerWrap) or 25, math.ceil((cap - today) / math.max(1, p.flakes)))
      local okW, res = pcall(function() return r:InvokeServer("wrap", { name = p.name, amount = amt }) end)
      if not (okW and type(res) == "table" and res.ok) then
        note("TEAM WRAP: " .. tostring(type(res) == "table" and res.text or res))
        left = 0
        if type(res) == "table" and res.view and tonumber(res.view.today) then today = tonumber(res.view.today) end
        if type(res) == "table" and tostring(res.text):find("conveyor") then return done("not at the conveyor") end
      else
        left = left - amt
        wrapped = wrapped + amt
        local nt = res.view and tonumber(res.view.today) or (today + amt * p.flakes)
        gotFlakes = gotFlakes + (nt - today)
        today = nt
      end
      task.wait(1.1)
    end
    if today >= cap then break end
  end
  T.wrap.done = T.wrap.done + wrapped
  if wrapped > 0 then note(("TEAM WRAP: wrapped %d stored butters for Santa's sleigh: +%d Snowflakes (today %d/%d)"):format(wrapped, gotFlakes, today, cap)) end
  return done(("wrapped today %d/%d"):format(today, cap))
end

---------------------------------------------------------------- Golden Pulls on the main
-- (Dec 24, measured: a Golden Pull - "x99 READY" - is used by a lever pull BY HAND only. The main's paid Auto
-- Roll rolled 145 times past one that was ready; the alts' Derby pulls use theirs at once.) They are worth it:
-- this morning's first pulls by hand on three accounts gave the best butter about every second time.
-- With one ready, empty hands and a station free, CHURN's own quest pull (Auto Roll off, pull, Auto Roll on)
-- is asked for that many pulls. Off: getgenv().SAB_TEAM_GOLD = false.
T.gold = { at = 0, asked = 0 }
-- (Dec 25, measured: 5 were asked for, 0-1 used a minute. QX.refresh counts the open quests again right before
-- the first pull, finds none and sets pullLeft to 0: "Auto Roll ON (lever quests done)" 2-4 s later. And the
-- golden butter left on the pad pauses the Auto Roll ("your x99 Luck Roll butter is waiting!") until the 18 s
-- unstick pull: 32 instead of ~43 rolls a minute on the main all the while.) The run is now kept through the
-- refresh, and one ordinary pull at its end rolls the last golden butter on (a wanted one is bought first).
-- Old way: getgenv().SAB_TEAM_GOLDRUN = false.
function T.goldLeft()
  local R = T.gold.run
  if not R then return 0 end
  local QX = G.SAB and G.SAB.QX
  local left = R.n - ((QX and QX.pulls or 0) - R.p0)
  if left <= 0 or os.clock() > R.till or T.campFirst or not QX then T.gold.run = nil return 0 end
  return left
end
if not T.pullWanted then -- (also in the fast Derby pulls)
function T.pullWanted(pn)
  if not pn then return false end
  if isLimited(pn) or tostring(pn):lower():find("crate", 1, true) then return true end
  local SAB, k = G.SAB, key(pn)
  if SAB.CFG.Targets and SAB.CFG.Targets[k] then return true end
  return (SAB.IX and SAB.IX.want and SAB.IX.want(k)) and true or false
end
end
function T.goldTick()
  if G.SAB_TEAM_GOLD == false or T.role ~= "main" or os.clock() < T.gold.at then return false end
  if T.goldHold() then return false end -- (kept for the new tier: ~40% its best butter, the rest its other ones)
  T.gold.at = os.clock() + 15
  local SAB = G.SAB
  local QX = SAB and SAB.QX
  if not (QX and SAB.CFG.Quests and SAB.S.running) or T.campFirst or T.tr.active then return false end
  local n = tonumber(LP:GetAttribute("GoldenPulls")) or 0
  local p = myPlot()
  local lv = p and p:FindFirstChild("Lever")
  if n < 1 or (lv and lv:GetAttribute("GoldenLocked")) or (QX.pullLeft or 0) > 0 then return false end
  local held = LP:GetAttribute("SquishyEquipped")
  local free = freeStations()
  if (held and held ~= "") or free < 1 or T.pullWanted(padName()) then return false end
  local use = math.min(n, free, 5)
  QX.pullLeft = use
  if G.SAB_TEAM_GOLDRUN ~= false then
    QX.pullLeft = use + 1
    T.gold.run = { n = use + 1, p0 = QX.pulls or 0, till = os.clock() + 60 }
  end
  QX.nextAt = 0
  T.gold.at = os.clock() + 60
  T.gold.asked = T.gold.asked + use
  note(("TEAM GOLD: %d Golden Pull(s) ready - pulling the lever by hand"):format(n))
  return true
end

---------------------------------------------------------------- Snowflakes (Gingerbread) shop
-- (v73, the user Dec 12 15:32: "u can spend the stuff but make sure to spend wisely. Spend in the best
-- possible way only".) ChristmasAction "buy", id, qty / "prize". The free prize (5 Golden Pulls, 2x cash
-- 1 h, 10 glaze charges, decor) counts Snowflakes COLLECTED (SnowflakesTotal), so spending never delays
-- it: claimed as soon as it is reached. Then:
--  - the main (its income is ~98% of the team's; it earns few Snowflakes): Cash Potions - 2x cash for
--    30/60 min of the main's income, by far the most cash per Snowflake (Big Potion when open).
--  - an alt: Golden Pulls (one x99-luck pull each, a chance at a Cat Cafe butter that goes up to the
--    main's stack), the cheapest per pull that is open and affordable (5 for 1700 > 3 for 1100 > 1 for 400).
--  Never decor, glaze charges (the main's stack is full; alts wax little) or cash sacks (a potion pays
--  more per Snowflake). Off: getgenv().SAB_TEAM_SNOW = false.
T.snow = { at = 0, msg = "", bought = 0 }
local XmasCfg
pcall(function() XmasCfg = require(RS.Modules.ChristmasConfig) end)
T.xmasCfg = XmasCfg
-- (v85, Dec 14 audit: "spend wisely" - the old plan took the first affordable item in its list, so an alt
-- bought a single Golden Pull (400) every time 400 came in and never got to 1100 / 1700: the 3- and 5-packs
-- (367 / 340 a pull) were never bought, ~15% fewer pulls. Now: of the open items in the role's list the
-- one with the lowest price per pull (per potion minute) is saved for; in the shop's last day whatever is
-- affordable, best value first. A cash potion is only bought when none is running (DailyBoostEndsAt), so
-- a second one never overlaps the first.) getgenv().SAB_TEAM_SNOWPLAN = { main = "pulls" | "potions" |
-- "none" | { ids }, alt = ..., <Name> = ... } overrides the lists.
T.SNOW_LISTS = { potions = { "Potion60", "Potion30" }, pulls = { "GoldenPull5", "GoldenPull3", "GoldenPull1" }, none = {} }
T.SNOW_DEFAULT = { main = "potions", alt = "pulls" }
T.SNOW_LASTCALL = 86400
local SNOW_UNITS = { Potion60 = 60, Potion30 = 30, GoldenPull5 = 5, GoldenPull3 = 3, GoldenPull1 = 1 }
function T.snowList(role, who)
  local o = G.SAB_TEAM_SNOWPLAN
  local c = type(o) == "table" and (o[who or ""] or o[role]) or nil
  c = c or T.SNOW_DEFAULT[role] or "none"
  if type(c) == "table" then return c end
  return T.SNOW_LISTS[tostring(c)] or {}
end
function T.snowPlan(role, flakes, now, who)
  local cfg = T.xmasCfg
  if not cfg then return nil end
  local by = cfg.byId or {}
  local open = {}
  for _, id in ipairs(T.snowList(role, who)) do
    local it = by[id]
    if type(it) == "table" and (tonumber(it.opensAt) or 0) <= now and tonumber(it.price) then
      local rw = type(it.reward) == "table" and it.reward or {}
      local units = tonumber(rw.count) or tonumber(rw.minutes) or SNOW_UNITS[id] or 1
      open[#open + 1] = { id = id, it = it, price = tonumber(it.price), per = tonumber(it.price) / math.max(1, units) }
    end
  end
  if #open == 0 then return nil, "nothing open to buy" end
  table.sort(open, function(a, b) if a.per ~= b.per then return a.per < b.per end return a.price < b.price end)
  if flakes >= open[1].price then return open[1].id, open[1].it end
  if now >= (tonumber(cfg.endsAt) or math.huge) - T.SNOW_LASTCALL then
    for _, o in ipairs(open) do if flakes >= o.price then return o.id, o.it end end
  end
  return nil, ("saving for %s (%d/%d)"):format(open[1].id, flakes, open[1].price)
end
-- (v88, the user Dec 14 02:43: "Unlock all the decorations too ... but only for the main account, the
-- alts can use it for golden pulls".) The main buys every decoration of the Snowflake shop it does not
-- own yet (cheapest first), then cash potions. A decoration = a shop item whose reward kind (or id/name)
-- says decor. Ownership: ChristmasAction "state" (owned / bought, as a map or a list); a refused buy is
-- not asked again this session. Off: getgenv().SAB_TEAM_SNOWDECOR = false. (Needs a live look: the item
-- and state shapes were read from the config, not seen bought.)
T.snow.decorNo = {}
local function isDecor(id, it)
  local rw = type(it) == "table" and type(it.reward) == "table" and it.reward or {}
  local k = tostring(rw.kind or it.kind or ""):lower()
  return k:find("decor", 1, true) ~= nil or tostring(id):lower():find("decor", 1, true) ~= nil
end
local function ownedSet(st)
  local o = {}
  for _, key in ipairs({ "owned", "bought" }) do
    local t = type(st) == "table" and st[key]
    if type(t) == "table" then
      for k, v in pairs(t) do
        if type(k) == "number" and type(v) ~= "boolean" then o[tostring(v)] = true
        elseif v then o[tostring(k)] = true end
      end
    end
  end
  return o
end
function T.decorPick(flakes, now, st)
  local cfg = T.xmasCfg
  if T.role ~= "main" or G.SAB_TEAM_SNOWDECOR == false or not cfg then return nil end
  local own = ownedSet(st)
  local best
  for id, it in pairs(cfg.byId or {}) do
    if type(it) == "table" and isDecor(id, it) and not own[tostring(id)] and not T.snow.decorNo[tostring(id)]
      and (tonumber(it.opensAt) or 0) <= now and tonumber(it.price) then
      if not best or tonumber(it.price) < tonumber(best.it.price) then best = { id = id, it = it } end
    end
  end
  if not best then return nil end
  if flakes >= tonumber(best.it.price) then return best.id, best.it end
  return nil, ("saving for the decoration %s (%d/%d)"):format(tostring(best.it.name or best.id), flakes, tonumber(best.it.price))
end
function T.snowTick()
  if G.SAB_TEAM_SNOW == false or os.clock() < T.snow.at then return false end
  T.snow.at = os.clock() + 90
  local r = RS.Remotes:FindFirstChild("ChristmasAction")
  local cfg = T.xmasCfg
  if not (r and cfg) then return false end
  local now = workspace:GetServerTimeNow()
  if now >= (tonumber(cfg.endsAt) or 0) then return false end
  if (LP:GetAttribute("SnowflakesTotal") or 0) >= (tonumber(cfg.prizeAt) or 1e18) and LP:GetAttribute("SnowflakesPrizeClaimed") ~= true then
    local ok, res = pcall(function() return r:InvokeServer("prize") end)
    local okr = ok and type(res) == "table" and res.ok == true
    -- (v85: a refusal was logged as claimed and asked again every 90 s)
    if not okr then T.snow.at = os.clock() + 600 end
    note("TEAM SNOWFLAKES: free prize " .. (okr and "claimed" or "refused") .. " (" .. tostring(type(res) == "table" and (res.text or res.reason) or res) .. ")")
    return okr
  end
  local flakes = tonumber(LP:GetAttribute("Snowflakes")) or 0
  local id, it
  if T.role == "main" and G.SAB_TEAM_SNOWDECOR ~= false then
    local okS, ok2, st = pcall(function() return r:InvokeServer("state") end)
    local state = okS and (type(ok2) == "table" and ok2 or st) or nil
    if type(state) == "table" and type(state.state) == "table" then state = state.state end -- (v96: the reply is { ok, state = { owned, bought } }; it was saving for decorations it owns)
    local did, dit = T.decorPick(flakes, now, state)
    if did then
      local okB, res = pcall(function() return r:InvokeServer("buy", did, 1) end)
      if okB and type(res) == "table" and res.ok then
        T.snow.bought = T.snow.bought + 1
        note(("TEAM SNOWFLAKES: unlocked the decoration %s for %d"):format(tostring(dit.name or did), tonumber(dit.price) or 0))
      else
        T.snow.decorNo[tostring(did)] = true
        note("TEAM SNOWFLAKES: decoration " .. tostring(did) .. " not bought: " .. tostring(type(res) == "table" and (res.text or res.reason) or res))
      end
      return true
    elseif dit then
      T.snow.msg = flakes .. " Snowflakes, " .. tostring(dit)
      return false
    end
  end
  id, it = T.snowPlan(T.role, flakes, now, T.me)
  if not id then T.snow.msg = flakes .. " Snowflakes, " .. tostring(it or "saving") return false end
  if tostring(id):find("^GoldenPull") and T.goldHold() and now < (tonumber(cfg.endsAt) or 0) - T.SNOW_LASTCALL then
    T.snow.msg = flakes .. " Snowflakes - Golden Pulls are bought when the new tier can be rolled"
    return false
  end
  local rw = type(it.reward) == "table" and it.reward or {}
  -- (v96: a bought potion may land in the saved boosts and not run at once: none while one is saved)
  if (rw.kind == "potion" or tostring(id):find("^Potion")) and ((tonumber(LP:GetAttribute("DailyBoostEndsAt")) or 0) > now + 30
    or tostring(LP:GetAttribute("SavedBoosts") or ""):find("potion:", 1, true)) then
    T.snow.msg = flakes .. " Snowflakes - a cash potion is running, the next one after it"
    return false
  end
  local ok, res = pcall(function() return r:InvokeServer("buy", id, 1) end)
  if ok and type(res) == "table" and res.ok then
    T.snow.bought = T.snow.bought + 1
    note(("TEAM SNOWFLAKES: bought %s for %d"):format(tostring(it.name or id), tonumber(it.price) or 0))
  else
    note("TEAM SNOWFLAKES: could not buy " .. id .. ": " .. tostring(type(res) == "table" and res.text or res))
    T.snow.at = os.clock() + 600
  end
  return true
end

---------------------------------------------------------------- Christmas Patch / Update 11 rewards (v96)
-- (the user Dec 24: "update it so that all of the updated stuff is included".) Free things only:
--  - extra presents -> dice rolls + Gingerbread: PresentAction "convert" while PresentsExtras > 0
--  - presents: T.openPresents
--  - wrapping milestones (50 2x wax, 150 Snow Day, 300 free Huge Reindeer): WrappingAction "start", id for
--    the ids in the WrapReady attribute; the 2x wax waits until the stations are busy
--  - Santa's Dice Board: DiceAction "roll" while tickets are left. NEVER DiceAction "buy" (Robux).
-- (v98, the user Dec 24 06:47: "why hasn't the main used up all its dice") the main plays its own at once too.
-- Off: SAB_TEAM_XMAS11 = false; the main keeps its rolls and presents until T.XMAS_MAIN_AT (Jan 2 06:00 UTC,
-- its income grows as the stack fills): SAB_TEAM_XMAS_MAINNOW = false.
-- Presents, patched overnight to Dec 25: opening is allowed from ReplicatedStorage.PresentsOpenAt (it came
-- early), "openAll" is gone: PresentAction "open", "free", n -> { ok, result = { rewards, prizes, left } }. A free
-- one holds a butter in 18% (12% the best kind, 4% Gingerbread House, 1.5% Christmas Tree, ... each Limited once an
-- account); a won butter (prizes) comes into the HAND - so with empty hands only, one at a time, and after a
-- butter a pause: the farm waxes it, a Limited goes to the main as always. Bought ones ("bought") are Robux.
T.pres = { n = 0, butters = 0 }
function T.openPresents(now, may)
  local cfg = T.PresCfg
  if not cfg or now >= (tonumber(cfg.endsAt) or 0) or not may("open") then return false end
  local at = tonumber(cfg.openAt) or math.huge
  if type(cfg.openTime) == "function" then local okT, t = pcall(cfg.openTime) if okT and tonumber(t) then at = t end end
  if now < at then return false end
  local function left() return tonumber(LP:GetAttribute("PresentsFree")) or tonumber(LP:GetAttribute("PresentsReady")) or 0 end
  local n, got = 0, {}
  while T.alive and n < 10 and left() > 0 and (LP:GetAttribute("SquishyEquipped") or "") == "" do
    local r = RS.Remotes:FindFirstChild("PresentAction")
    local ok, res = pcall(function() return r:InvokeServer("open", "free", 1) end)
    if not ok or type(res) ~= "table" or res.ok ~= true then T.x11.wait.open = os.clock() + 900 break end
    n = n + 1
    local x = type(res.result) == "table" and res.result or {}
    local pz = type(x.prizes) == "table" and x.prizes[1]
    local rw = type(x.rewards) == "table" and x.rewards[1]
    got[#got + 1] = tostring((pz or rw or {}).text or "?")
    if pz then T.pres.butters = T.pres.butters + 1 T.x11.wait.open = os.clock() + 50 break end
    task.wait(0.8)
  end
  if n > 0 then T.pres.n = T.pres.n + n note(("TEAM PRESENTS: opened %d - %s"):format(n, table.concat(got, ", "))) end
  -- the panel the game puts over the whole screen: nothing left in it, closed by its own button
  local pg = LP:FindFirstChild("PlayerGui")
  local g = pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("PresentOpenGui")
  if g and g.Visible and left() <= 0 and type(firesignal) == "function" and g:FindFirstChild("ExitButton") then pcall(firesignal, g.ExitButton.Activated) end
  return n > 0
end
T.x11 = { at = 0, msg = "", rolls = 0, dieFails = 0, wait = {} }
-- "Derby Complete!" / "Week Complete!" cards: the game shows them only while its MainGui is on, and T.hudTick
-- keeps that off on the alts, so nobody ever pressed "Collect!" there (Dec 24: two alts still had week 2971's).
-- The same requests the button sends: "gw","seen" and "weekCard" + "cardSeen", week. Off: SAB_TEAM_WEEKCARD = false.
T.wc = { at = 0, tries = 0, n = 0 }
function T.cardTick()
  local mg = LP:FindFirstChild("PlayerGui") and LP.PlayerGui:FindFirstChild("MainGui")
  if G.SAB_TEAM_WEEKCARD == false or os.clock() < T.wc.at or not T.clan.inClan or not mg or mg.Enabled ~= false then return false end
  T.wc.at = os.clock() + 60
  local R = RS.Remotes:FindFirstChild("ClanRequest")
  if not R then return false end
  local function ask(...)
    local a = table.pack(...)
    local ok, v = pcall(function() return R:InvokeServer(table.unpack(a, 1, a.n)) end)
    return ok and type(v) == "table" and v.ok == true, type(v) == "table" and v.data or nil
  end
  local c = T.clan.card
  if c and T.wc.tries < 5 then
    T.wc.tries = T.wc.tries + 1
    local before = tonumber(T.clan.points) or 0
    local ok = ask("gw", "seen")
    if ok then T.wc.n = T.wc.n + 1 T.clan.card = nil end
    task.wait(1)
    T.refreshClan()
    note(("TEAM GUILD: Derby result of week %s collected: %s (Guild Points %d -> %d)"):format(tostring(c.week), ok and "ok" or "refused", before, tonumber(T.clan.points) or 0))
    return true
  end
  if not T.wc.week then
    T.wc.week = true
    local ok, d = ask("weekCard")
    if ok and type(d) == "table" and d.week then
      task.wait(0.5)
      note("TEAM GUILD: Weekly Cash card of week " .. tostring(d.week) .. " collected: " .. (ask("cardSeen", d.week) and "ok" or "refused"))
    end
  end
  return false
end
T.XMAS_MAIN_AT = 1798869600
local DiceCfg
pcall(function() DiceCfg = require(RS.Modules.DiceConfig) end)
pcall(function() T.PresCfg = require(RS.Modules.PresentConfig) end)
local function x11Call(name, ...)
  local r = RS.Remotes:FindFirstChild(name)
  if not r then return false, nil end
  local a = table.pack(...)
  local ok, res = pcall(function() return r:InvokeServer(table.unpack(a, 1, a.n)) end)
  return ok and type(res) == "table" and res.ok == true, res
end
local function x11Text(res)
  if type(res) ~= "table" then return tostring(res) end
  local r = type(res.result) == "table" and res.result or {}
  return tostring(res.text or res.reason or (r.tickets and ("%s rolls + %s Gingerbread"):format(tostring(r.tickets), tostring(r.gingerbread))) or "ok")
end
function T.x11Tick()
  local X = T.x11
  if G.SAB_TEAM_XMAS11 == false or os.clock() < X.at then return false end
  X.at = os.clock() + 60
  local now = workspace:GetServerTimeNow()
  local mine = T.role ~= "main" or G.SAB_TEAM_XMAS_MAINNOW ~= false or now >= T.XMAS_MAIN_AT
  local function may(k) return os.clock() >= (X.wait[k] or 0) end
  if (tonumber(LP:GetAttribute("PresentsExtras")) or 0) > 0 and may("convert") then
    local ok, res = x11Call("PresentAction", "convert")
    X.wait.convert = os.clock() + (ok and 60 or 900)
    note("TEAM PRESENTS: extra presents " .. (ok and "turned into dice rolls: " or "not converted: ") .. x11Text(res))
    task.wait(1.2)
  end
  if mine then T.openPresents(now, may) end
  for id in tostring(LP:GetAttribute("WrapReady") or ""):gmatch("[%w_]+") do
    local go = may("wrap" .. id)
    -- (2x wax for 30 min: worth it with many waxes on. Never "all 24 busy": best-only alts run 7-16 waxes, all five had
    -- it waiting (Dec 24). From SAB_TEAM_FASTWAXMIN (14) waxes on, or in the event's last two days with any.)
    if id == "FasterWax" then
      local wx, least = tonumber(LP:GetAttribute("WaxingCount")) or 0, tonumber(G.SAB_TEAM_FASTWAXMIN) or 14
      if now >= (tonumber(WrapCfg and WrapCfg.endsAt) or 1799020800) - 172800 then least = math.min(least, 4) end
      if wx < least and freeStations() > 0 then go = false end
    end
    if (id == "FasterWax" and (tonumber(LP:GetAttribute("WrapFastWaxEnds")) or 0) > now)
      or (id == "SnowDay" and (tonumber(LP:GetAttribute("WrapSnowDayEnds")) or 0) > now) then go = false end
    if go then
      local ok, res = x11Call("WrappingAction", "start", id)
      X.wait["wrap" .. id] = os.clock() + 900
      note("TEAM WRAP REWARD: " .. id .. (ok and " started" or " asked") .. ": " .. x11Text(res))
      task.wait(1.2)
    end
  end
  if mine and DiceCfg and now < (tonumber(DiceCfg.endsAt) or 0) and may("dice") and (tonumber(LP:GetAttribute(DiceCfg.ticketAttribute or "DiceTickets")) or 0) > 0 then
   X.wait.dice = os.clock() + 45
   task.spawn(function() -- (beside the loop: up to 20 s of rolls)
    local n = 0
    while T.alive and n < 5 and (tonumber(LP:GetAttribute(DiceCfg.ticketAttribute or "DiceTickets")) or 0) > 0 do
      local ok, res = x11Call("DiceAction", "roll")
      if not ok then
        X.dieFails = X.dieFails + 1
        X.wait.dice = os.clock() + math.min(3600, 300 * X.dieFails)
        note("TEAM DICE: roll refused: " .. x11Text(res))
        break
      end
      n = n + 1
      X.rolls = X.rolls + 1
      X.dieFails = 0
      task.wait(4)
    end
    if n > 0 then note(("TEAM DICE: %d free roll(s) on Santa's board, %s left"):format(n, tostring(LP:GetAttribute(DiceCfg.ticketAttribute or "DiceTickets")))) end
   end)
  end
  X.msg = ("dice %s, presents %s"):format(tostring(LP:GetAttribute("DiceTickets") or 0), mine and "opened when out" or "kept")
  return true
end

-- Saved boosts (Update 11: "Save your boosts and use them later!"; BoostBag, attribute SavedBoosts =
-- "potion:15:2=1,luck:60=1"; UseBoost id, count you have). Potions, Lucky Pulls and Speedy Wax from the daily
-- reward and the pass land there and nothing used them. One at a time, free ones only:
-- (v99, the user Dec 24 06:55: "figure out what to do in the farm when it prompts us that we got a boost and
-- whether to store or use it") The card "you won a boost" (BoostCardGui, remote BoostWon): the boost is in the
-- bag before the card opens; "Store" only closes the card and opens the Inventory, "Use" calls UseBoost. While
-- it is up the game's alerts are hidden and the next pop-up waits. So the card is closed at once (its own exit
-- button = stored) and each boost is used when it is worth the most:
--  - cash potion (2x): kept until the stack is 80% the best butter - every new butter is worth 50 old ones, so
--    the same minutes pay several times more then - and only while sitting at the campfire event, the shortest
--    first (2x on top of the fire's +250-300%: 10 min there are worth ~34 min anywhere else)
--  - Lucky Pulls: while rolling and the stack still misses best butters
--  - Speedy Wax (+20%): with 12+ waxes on; Golden Glaze (+5%): with 5+ waxes finishing while it runs
--  - the bag holds 30: from 24 on, the kind there is most of goes at the next chance, wherever that is
-- Off: SAB_TEAM_BOOSTS = false.
T.bst = { at = 0, wait = {}, used = 0 }
function T.savedBoosts()
  local o = {}
  for id, n in tostring(LP:GetAttribute("SavedBoosts") or ""):gmatch("([%w:%.]+)=(%d+)") do o[#o + 1] = { id = id, n = tonumber(n), kind = id:match("^%a+") } end
  return o
end
function T.savedCount() local n = 0 for _, b in ipairs(T.savedBoosts()) do n = n + b.n end return n end
T.BOOST_FULL = 24
function T.boostPick(now)
  local SAB = G.SAB
  local seat = T.campFirst and SAB and SAB.CF and SAB.CF.seat and SAB.CF.seat() and true or false
  local waxing = tonumber(LP:GetAttribute("WaxingCount")) or 0
  local F = T.fill or {}
  local share = (tonumber(F.best) or 0) / math.max(1, tonumber(F.cap) or 150)
  local full = T.savedCount() >= T.BOOST_FULL
  local ends = { potion = "DailyBoostEndsAt", luck = "GuildPerkLuck", wax = "GuildPerkWax", glaze = "GuildPerkGlaze" }
  -- (Dec 25: a glaze is rolled when the finished butter lands on the stack, so Golden Glaze counts for the waxes that
  -- FINISH while it runs, not for those that are on. Off: SAB_TEAM_GLAZESOON = false.)
  local wl = SAB and SAB.TM and SAB.TM.list
  local soon = type(wl) == "table" and function(secs)
    local n = 0 for _, w in ipairs(wl) do if (tonumber(w.ends) or math.huge) - now <= secs then n = n + 1 end end return n
  end or nil
  local list = T.savedBoosts()
  table.sort(list, function(a, b) -- (the shortest first)
    local x, y = tonumber(a.id:match(":(%d+)")) or 0, tonumber(b.id:match(":(%d+)")) or 0
    if x ~= y then return x < y end return a.id < b.id
  end)
  for _, b in ipairs(list) do
    local go = false
    if b.kind == "potion" then go = (seat and share >= 0.8 and not T.tierSoon(now)) or full
    elseif b.kind == "luck" then go = full or (not T.campFirst and share < 0.95 and SAB ~= nil and SAB.S.running == true)
    elseif b.kind == "glaze" and soon and G.SAB_TEAM_GLAZESOON ~= false then
      go = full or soon((tonumber(b.id:match(":(%d+)")) or 15) * 60) >= 5
    elseif b.kind == "wax" or b.kind == "glaze" then go = full or waxing >= 12 end
    if go and ends[b.kind] and (tonumber(LP:GetAttribute(ends[b.kind])) or 0) <= now and os.clock() >= (T.bst.wait[b.kind] or 0) then return b end
  end
end
-- the card closed by its own exit button (the game's close(): next pop-up, alerts back on)
function T.boostCard()
  local pg = LP:FindFirstChild("PlayerGui")
  local mg = pg and pg:FindFirstChild("MainGui")
  local g = mg and mg:FindFirstChild("BoostCardGui")
  if not g then return false end
  if not T.bst.hooked then
    T.bst.hooked = true
    pcall(function()
      T.conns[#T.conns + 1] = g:GetPropertyChangedSignal("Visible"):Connect(function()
        if g.Visible and T.alive and G.SAB_TEAM == T then task.delay(1, T.boostCard) end
      end)
    end)
  end
  if not g.Visible or not T.alive or G.SAB_TEAM_BOOSTS == false then return false end
  local ex = g:FindFirstChild("Dialog") and g.Dialog:FindFirstChild("ExitButton")
  if ex and type(firesignal) == "function" then pcall(firesignal, ex.Activated) end
  T.bst.cards = (T.bst.cards or 0) + 1
  if T.bst.cards <= 3 or T.bst.cards % 25 == 0 then note(("TEAM BOOST: a won boost is in the bag, card closed (%d) - %s"):format(T.bst.cards, tostring(LP:GetAttribute("SavedBoosts")))) end
  return true
end
function T.boostTick()
  if G.SAB_TEAM_BOOSTS == false or os.clock() < T.bst.at then return false end
  T.bst.at = os.clock() + 10
  pcall(T.boostCard)
  local b = T.boostPick(workspace:GetServerTimeNow())
  if not b then return false end
  T.bst.wait[b.kind] = os.clock() + 60
  local ok, res = x11Call("UseBoost", b.id, b.n)
  if ok then T.bst.used = T.bst.used + 1 else T.bst.wait[b.kind] = os.clock() + 600 end
  note("TEAM BOOST: " .. b.id .. (ok and " used: " or " refused: ") .. x11Text(res))
  return ok
end

---------------------------------------------------------------- lighter alts, guild calls with "Help all"
-- (v77, the user Dec 12 19:21 "apply all the things you stated":)
--  - the alts run at 10 FPS (the lever's own ~2.4 s cooldown sets the pull pace, not the frame rate);
--    the main stays at 15. Off: getgenv().SAB_TEAM_ALTFPS = false.
--  - a guildmate's "Need help with a wax" call is answered with the game's "Help all" (ClanRequest
--    "callHelpAll", userId: every wax of theirs at once - 6 Derby points a help, and their waxes go
--    faster), CHURN's one-wax callHelp only if that is refused; and every account with long waxes still
--    open to helpers sends the call itself (ClanRequest "callSend", "help"; GuildCalls cooldown 10 s,
--    rows live 600 s) every 4 min, so the others pour into its Cat Cafe waxes.
--    Off: getgenv().SAB_TEAM_CALLS = false.
T.calls = { at = 0, sent = 0, helpedAll = 0, single = 0, msg = "" }
-- (v84, the user Dec 14 02:19: "raise all accounts fps cap to 15fps" - 6 accounts now) every account,
-- the main too. getgenv().SAB_TEAM_FPS = n for another cap; SAB_TEAM_ALTFPS = false leaves it alone.
T.FPS = tonumber(G.SAB_TEAM_FPS) or 15
function T.fpsTick()
  local SAB = G.SAB
  if G.SAB_TEAM_ALTFPS == false or not (SAB and SAB.PF and SAB.PF.cap) then return false end
  if SAB.CFG.FpsCap ~= T.FPS then pcall(SAB.PF.cap, T.FPS) note(("TEAM: %d FPS cap"):format(T.FPS)) return true end
  -- (v96, Dec 24: right after loading all six ran at 53-60 FPS for minutes with the cap set to 15 - the
  -- executor had dropped it and only the setting was looked at. Now the real rate is: two readings well
  -- above the cap and it is set again.)
  local fps = tonumber(SAB.PF.fps) or 0
  if fps > T.FPS * 1.4 then
    T.fpsHi = (T.fpsHi or 0) + 1
    if T.fpsHi >= 2 then
      T.fpsHi = 0
      T.fpsAgain = (T.fpsAgain or 0) + 1
      pcall(SAB.PF.cap, T.FPS)
      if T.fpsAgain <= 3 or T.fpsAgain % 50 == 0 then note(("TEAM: running at %d FPS - the %d cap set again (%d)"):format(math.floor(fps), T.FPS, T.fpsAgain)) end
      return true
    end
  else
    T.fpsHi = 0
  end
  return false
end
-- (v84, the user Dec 14 02:19: "set ghost mode for like everything, not just helps only ... for all
-- accounts") CHURN's GHOST: FULL on every account - it waits inside the ground under its base between
-- jobs and helps from inside the butter. CHURN's own jobs come up first (runAction unpins), but team.lua
-- moves the character itself (giving butters, the lever, the campfire, wrapping...) and the pin would
-- pull it straight back under each frame. So the pin lets go when something else moved the character
-- (same pin, character far from where the pin put it last frame), and parking waits 8 s after the last
-- such move or while a team job (a trade, a Limited, a wrap) is on. Off: getgenv().SAB_TEAM_GHOST = false.
T.gh = { pauseUntil = 0, lastHold = nil, lastPos = nil, released = 0 }
-- (audit Dec 14: CHURN pulls the lever through runAction, which unpins BEFORE the move - not seen as a
-- release - so a FULL ghost parked again between every Derby pull: underground -> surface (nap 0.1) ->
-- lever (+0.2 s wait) each pull, ~0.3 s of a ~1.5 s cycle, and a teleport every 0.1 s step during the
-- lever's cooldown. No parking within 8 s of a lever pull.)
-- (v88, the user Dec 14 02:43: "the accounts can stay on the ground when they are spinning. But if they
-- are doing something else like placing butter, helping wax, etc, then they should go under or js be
-- hidden".) While an account rolls (the alts' Derby pulls, the main's Auto Roll) it never parks under
-- the ground between jobs; helps stay hidden (CHURN's ghost helps from inside the butter) and come back
-- up after. Off: getgenv().SAB_TEAM_GHOSTROLL = false (parks between all jobs, v84).
function T.rollingNow()
  if G.SAB_TEAM_GHOSTROLL == false then return false end
  if T.derbyPullOn() then return true end
  if LP:GetAttribute("AutoRollOn") == true then return true end
  local SAB = G.SAB
  return T.role == "main" and SAB and SAB.CFG and SAB.CFG.AutoRoll == true or false
end
function T.ghostBusy()
  if T.rollingNow() then return true end
  return os.clock() < T.gh.pauseUntil or (T.dp and os.clock() - (T.dp.lastAt or -1e9) < 8) or (T.tr and T.tr.active) or (T.lim and T.lim.busy) or (T.wrap and T.wrap.busy) or false
end
function T.ghostHooks()
  local SAB = G.SAB
  local PF = SAB and SAB.PF
  if not PF or PF._ghT == T then return end
  PF._ghT = T
  local origPin, origPark = PF.pinTick, PF.parkTick
  PF.pinTick = function()
    local cf = PF.hold
    local c = LP.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if cf and hrp and T.gh.lastHold == cf and T.gh.lastPos and (hrp.Position - T.gh.lastPos).Magnitude > 10 then
      -- someone teleported it: let go where it is (no trip back up), park again later
      T.gh.lastHold, T.gh.lastPos = nil, nil
      T.gh.pauseUntil = os.clock() + 8
      T.gh.released = T.gh.released + 1
      pcall(PF.unpin, true)
      return
    end
    origPin()
    T.gh.lastHold = PF.hold
    T.gh.lastPos = PF.hold and PF.hold.Position or nil
  end
  PF.parkTick = function()
    if T.ghostBusy() then return end
    return origPark()
  end
  -- (v88) after a ghost help CHURN parks straight back under (HX goHome -> PF.parkHome); while rolling
  -- it comes up on the ground instead (parkHome false = CHURN's plain teleport back)
  local origHome = PF.parkHome
  if origHome then
    PF.parkHome = function(...)
      if T.rollingNow() then return false end
      return origHome(...)
    end
  end
end
function T.ghostTick()
  local SAB = G.SAB
  if G.SAB_TEAM_GHOST == false or not (SAB and SAB.PF and SAB.PF.setGhost and SAB.CFG) then return false end
  pcall(T.ghostHooks)
  if SAB.CFG.Ghost ~= true then pcall(SAB.PF.setGhost, 2) note("TEAM: ghost FULL on") return true end
  return false
end
function T.onCall(c)
  local SAB = G.SAB
  if G.SAB_TEAM_CALLS == false then if SAB and SAB.HX and SAB.HX._origOnCall then return SAB.HX._origOnCall(c) end return end
  if type(c) ~= "table" or c.p ~= "help" or c.mine or not c.u or c.u == LP.UserId then return end
  task.delay(1 + math.random() * 3, T.answerCall, c)
end
function T.answerCall(c)
    if not (T.alive and G.SAB_TEAM == T) then return end
    local r = RS.Remotes:FindFirstChild("ClanRequest")
    if not r then return end
    local ok, v = pcall(function() return r:InvokeServer("callHelpAll", c.u) end)
    local who = tostring(c.n or c.un or c.u)
    if ok and type(v) == "table" and v.ok then
      T.calls.helpedAll = T.calls.helpedAll + 1
      note(("TEAM CALLS: helped all of %s's waxes (their call)%s"):format(who, v.text and (" - " .. tostring(v.text)) or ""))
      return
    end
    local ok2, v2 = pcall(function() return r:InvokeServer("callHelp", c.u) end)
    if ok2 and type(v2) == "table" and v2.ok then T.calls.single = T.calls.single + 1 end
end
function T.callHooks()
  local SAB = G.SAB
  if not (SAB and SAB.HX) or SAB.HX._callT == T then return end
  SAB.HX._origOnCall = SAB.HX._origOnCall or SAB.HX.onCall
  SAB.HX._callT = T
  SAB.HX.onCall = function(c) return T.onCall(c) end
end
-- my own long waxes that helpers can still pour into
function T.helpableWaxes()
  local SAB = G.SAB
  local P = SAB and SAB.S and SAB.S.plot
  local ws = P and P:FindFirstChild("WaxStations")
  local n = 0
  for _, st in ipairs(ws and ws:GetChildren() or {}) do
    -- (a Derby wax is helped within seconds by ours: the guild's real members are not called for it)
    if st:GetAttribute("HasSquishy") and st:GetAttribute("PourLong") == true and st:GetAttribute("PourFull") ~= true
      and not T.dw.ids[tostring(st:GetAttribute("PourId") or "")] then
      local hs, k = st:GetAttribute("Helpers"), 0
      if type(hs) == "string" then for _ in hs:gmatch("[^,%s]+") do k = k + 1 end end
      if k < 6 then n = n + 1 end
    end
  end
  return n
end
function T.callTick()
  if G.SAB_TEAM_CALLS == false or os.clock() < T.calls.at or (T.dw.n or 0) > 0 then return false end
  T.calls.at = os.clock() + 240
  local Cn = T.clan
  if not (Cn and Cn.inClan) then return false end
  local n = T.helpableWaxes()
  if n < 3 then T.calls.msg = n .. " waxes open to help" return false end
  local r = RS.Remotes:FindFirstChild("ClanRequest")
  local ok, v = pcall(function() return r:InvokeServer("callSend", "help") end)
  if ok and type(v) == "table" and v.ok then
    T.calls.sent = T.calls.sent + 1
    T.calls.msg = ("called for help on %d waxes"):format(n)
  else
    T.calls.msg = "call: " .. tostring(type(v) == "table" and (v.reason or v.text) or v)
    T.calls.at = os.clock() + 60
  end
  return true
end

---------------------------------------------------------------- lighter on the laptop: sounds, effects, textures, game menus
-- (v78, the user Dec 12 19:42: "reduce and remove like mostly all sort of textures and stuff to reduce
-- the load on the laptop" + "the hide game menu is still not enabled" for the alts.) Measured on each
-- account: ~140 sounds playing (x10 accounts), ~360 particle emitters, ~170 beams, ~70 lights,
-- ~460 textures, ~340 textured meshes, ~550 SurfaceAppearances, ~230 world billboards/surface GUIs -
-- 3D drawing is already off (CHURN NoRender), but sounds are still mixed, effects still simulated and
-- the textures still held in memory. So, on every account:
--  - every Sound stopped and silenced (new ones too, and any the game restarts, every 20 s);
--  - particles, beams, trails, fire/smoke/sparkles and lights off; Lighting effects and shadows off;
--    terrain grass off;
--  - Decal/Texture images, MeshPart textures and SurfaceAppearances dropped (frees their memory);
--  - world BillboardGui/SurfaceGui off - not the wax timers CHURN reads (TimerGui), not ours.
-- Alts: CHURN's "hide game menu" (HideHud) on; it steps aside while a crate waits to be opened
-- (CHURN finds the crate's Open button only on a showing menu) and comes back after.
-- Off: getgenv().SAB_TEAM_STRIP = false (nothing is put back until a rejoin), SAB_TEAM_HIDEHUD = false.
T.strip = { n = 0, sounds = 0, at = 0, on = false, conns = {}, snd = setmetatable({}, { __mode = "k" }) }
T.STRIP_CLS = { Sound = true, ParticleEmitter = true, Beam = true, Trail = true, Fire = true, Smoke = true, Sparkles = true,
  PointLight = true, SpotLight = true, SurfaceLight = true, Decal = true, Texture = true, SurfaceAppearance = true,
  MeshPart = true, BillboardGui = true, SurfaceGui = true }
local STRIP_OFF = { ParticleEmitter = true, Beam = true, Trail = true, Fire = true, Smoke = true, Sparkles = true,
  PointLight = true, SpotLight = true, SurfaceLight = true }
-- (Dec 25: muted sounds still kept their audio loaded, ~20 MB a client. The id is taken off; the game's own
-- lazily loaded songs and the admin show, which wait for a song to end, keep theirs. Off: SAB_TEAM_SNDFREE = false.)
function T.sndFree(d)
  pcall(function()
    if d.SoundId ~= "" and d:GetAttribute("LazySoundId") == nil and not d:FindFirstAncestor("AdminShow") then d.SoundId = "" T.strip.freed = (T.strip.freed or 0) + 1 end
  end)
end
function T.stripOne(d)
  local ok = pcall(function()
    local cn = d.ClassName
    if cn == "Sound" then
      T.strip.snd[d] = true -- (the 20 s sweep looks at these only)
      if d.Volume ~= 0 then d.Volume = 0 end
      if d.IsPlaying then d:Stop() T.strip.sounds = T.strip.sounds + 1 end
      if G.SAB_TEAM_SNDFREE ~= false then T.sndFree(d) end
    elseif STRIP_OFF[cn] then
      if d.Enabled then d.Enabled = false T.strip.n = T.strip.n + 1 end
    elseif cn == "Decal" or cn == "Texture" then
      if d.Texture ~= "" then d.Texture = "" T.strip.n = T.strip.n + 1 end
    elseif cn == "SurfaceAppearance" then
      d:Destroy() T.strip.n = T.strip.n + 1
    elseif cn == "MeshPart" then
      if d.TextureID ~= "" then d.TextureID = "" T.strip.n = T.strip.n + 1 end
    elseif cn == "BillboardGui" or cn == "SurfaceGui" then
      if d.Enabled and d.Name ~= "TimerGui" and not d:FindFirstAncestor("WaxStations") then d.Enabled = false T.strip.n = T.strip.n + 1 end
    end
  end)
  return ok
end
function T.stripAll()
  if G.SAB_TEAM_STRIP == false then return false end
  T.strip.on = true
  for _, root in ipairs({ workspace, game:GetService("Lighting"), game:GetService("SoundService"), RS }) do
    -- (v96: in slices of 3 ms - ~150k instances in one go was a long frame on six clients at the same moment)
    local t0 = os.clock()
    for i, d in ipairs(root:GetDescendants()) do
      T.stripOne(d)
      if i % 200 == 0 and os.clock() - t0 > 0.003 then task.wait() t0 = os.clock() end
    end
  end
  local L = game:GetService("Lighting")
  pcall(function() L.GlobalShadows = false end)
  for _, e in ipairs(L:GetChildren()) do
    if e:IsA("PostEffect") then pcall(function() e.Enabled = false end) end
    if e:IsA("Atmosphere") or e:IsA("Clouds") or e:IsA("Sky") then pcall(function() e:Destroy() end) end
  end
  pcall(function() workspace.Terrain.Decoration = false end)
  pcall(function() for _, g in ipairs(game:GetService("SoundService"):GetDescendants()) do if g:IsA("SoundGroup") then g.Volume = 0 end end end)
  if #T.strip.conns == 0 then
    -- new things as they come (deferred: the game finishes building them first)
    T.strip.conns[1] = workspace.DescendantAdded:Connect(function(d)
      if G.SAB_TEAM_STRIP == false or G.SAB_TEAM ~= T then return end
      -- (audit Dec 14) a thread only for what stripOne changes: a base streaming in adds thousands of
      -- plain parts in one frame, and CHURN's own handlers already avoid a thread per part
      if T.STRIP_CLS[d.ClassName] then task.defer(T.stripOne, d) end
    end)
    T.strip.conns[2] = game:GetService("SoundService").DescendantAdded:Connect(function(d)
      if G.SAB_TEAM ~= T then return end
      if d:IsA("Sound") then task.defer(T.stripOne, d) end
    end)
    for _, c in ipairs(T.strip.conns) do T.conns[#T.conns + 1] = c end
  end
  return true
end
-- every 20 s: sounds the game started again (its music player, effects on other plots)
function T.stripTick()
  if G.SAB_TEAM_STRIP == false or os.clock() < T.strip.at then return false end
  T.strip.at = os.clock() + 20
  if not T.strip.on then return T.stripAll() end
  -- (audit Dec 14) the sounds seen so far (stripAll and new ones), not workspace:GetDescendants() -
  -- ~145k instances every 20 s on each of 6 clients, one long frame each time
  for d in pairs(T.strip.snd) do
    if d.Parent == nil then T.strip.snd[d] = nil
    elseif d.IsPlaying or d.Volume ~= 0 then T.stripOne(d) end
  end
  return true
end
-- (Dec 25) THE MEMORY LEAK, found: the game's prompt pop-up (ReplicatedStorage.Packages.ExpressivePrompts, on
-- the Seam UI library) keeps something of every prompt it ever showed: a destroyed scope stays in the list
-- of its root scope, and ~14 emptied Troves stay in the lists of the shared Config values - ~8 KB a prompt.
-- An alt pulling its lever by hand sees 80-140 prompts a minute (~40 MB an hour), the main ~10. So:
--  - every account, once a minute: the dead entries are taken out of those lists (live ones are not touched);
--  - alts with 3D off: the pop-up is not built at all (its listener is paused, ~20 ms/s of script time less);
--    prompts themselves work as before. It comes back when 3D is on.
-- Off: getgenv().SAB_TEAM_PROMPTFIX = false (all of it), SAB_TEAM_PROMPTUI = true (pop-ups stay on alts).
T.pf = { at = 0, scopes = 0, troves = 0, ms = 0, off = false }
local function isTrove(o) return type(o) == "table" and rawget(o, "_cleaning") ~= nil and type(rawget(o, "_objects")) == "table" end
function T.pfDeadScope(o) return type(o) == "table" and rawget(o, "InnerScope") ~= nil and rawget(o, "Trove") == nil end
function T.pfDeadTrove(o) return isTrove(o) and rawget(o, "_cleaning") == false and next(rawget(o, "_objects")) == nil end
function T.pfSweep(trove, dead) -- takes the dead entries out of one Trove's list, in place; returns how many
  if not isTrove(trove) or rawget(trove, "_cleaning") then return 0 end
  local objs = rawget(trove, "_objects")
  local n, w = #objs, 0
  for i = 1, n do
    local e = objs[i]
    if not (type(e) == "table" and dead(e[1])) then
      w = w + 1
      if w ~= i then objs[w] = e end
    end
  end
  for i = n, w + 1, -1 do objs[i] = nil end
  return n - w
end
function T.pfFind() -- the root scope's list and the Config values' lists
  if T.pf.root then return true end
  if T.pf.tries and T.pf.tries >= 5 then return false end
  T.pf.tries = (T.pf.tries or 0) + 1
  local getups = debug and (debug.getupvalues or getupvalues)
  if type(getups) ~= "function" then return false end
  local ok, EP = pcall(function() return require(RS.Packages.ExpressivePrompts) end)
  if not (ok and type(EP) == "table" and type(EP.Init) == "function" and type(EP.Config) == "table") then return false end
  local okU, ups = pcall(getups, EP.Init)
  local root
  for _, u in pairs(okU and ups or {}) do
    if type(u) == "table" and rawget(u, "InnerScope") ~= nil and isTrove(rawget(u, "Trove")) then root = rawget(u, "Trove") end
  end
  if not root then return false end
  local vals = {}
  for _, v in pairs(EP.Config) do
    local f = type(v) == "table" and rawget(v, "Destroy")
    if type(f) == "function" then
      local okV, uv = pcall(getups, f)
      for _, u in pairs(okV and uv or {}) do if isTrove(u) then vals[#vals + 1] = u end end
    end
  end
  T.pf.root, T.pf.vals = root, vals
  return true
end
function T.pfListener(off) -- the pop-up's own PromptShown listener, paused or running
  if type(getconnections) ~= "function" then return 0 end
  local n = 0
  local ok, cs = pcall(function() return getconnections(game:GetService("ProximityPromptService").PromptShown) end)
  for _, c in ipairs(ok and cs or {}) do
    local okS, src = pcall(function() return debug.info(c.Function, "s") end)
    if okS and type(src) == "string" and src:find("ExpressivePrompts", 1, true) and (c.Enabled == false) ~= off then
      if pcall(function() if off then c:Disable() else c:Enable() end end) then n = n + 1 end
    end
  end
  return n
end
function T.promptTick()
  if os.clock() < T.pf.at then return false end
  T.pf.at = os.clock() + 60
  local SAB = G.SAB
  local on = G.SAB_TEAM_PROMPTFIX ~= false
  local hide = on and T.role == "alt" and G.SAB_TEAM_PROMPTUI ~= true and SAB and SAB.CFG and SAB.CFG.NoRender == true or false
  if T.pfListener(hide) > 0 then note(hide and "TEAM: prompt pop-ups off on this alt (3D is off)" or "TEAM: prompt pop-ups back on") end
  T.pf.off = hide
  if not on or not T.pfFind() then return false end
  local t0 = os.clock()
  local a, b = T.pfSweep(T.pf.root, T.pfDeadScope), 0
  for _, tr in ipairs(T.pf.vals) do b = b + T.pfSweep(tr, T.pfDeadTrove) end
  T.pf.scopes, T.pf.troves, T.pf.ms = T.pf.scopes + a, T.pf.troves + b, (os.clock() - t0) * 1000
  return true
end
function T.hudTick()
  local SAB = G.SAB
  if T.role ~= "alt" or G.SAB_TEAM_HIDEHUD == false or not (SAB and SAB.PF and SAB.PF.hideHud) then return false end
  local CR = SAB.CRATE
  local crateWaits = CR and (CR.on or CR.waiting) and true or false
  local want = not crateWaits
  if SAB.CFG.HideHud ~= want then
    pcall(SAB.PF.hideHud, want)
    pcall(function() if SAB.PF.paint then SAB.PF.paint() end end)
    if want and not T.strip.hudNoted then T.strip.hudNoted = true note("TEAM: game menus hidden on this alt (shown again only while a crate waits to be opened)") end
    return true
  end
  return false
end

---------------------------------------------------------------- the campfire on the Islands
-- (v81, the user Dec 12 22:02-22:04: alts on island 2 "are not sitting at the campfire ... they're just
-- standing on the side", "move the o_oflame3 to the island that is full so it always get maximum campfire
-- boost", "There should be 6 people on campfire 1 and 4 on the other".) Each island has its own
-- campfire: workspace.Islands.<n>.NightSeats on island 2, workspace.NightSeats on island 1 - CHURN only
-- knew the latter, so island-2 accounts stood next to the fire. And the boost grows +50% a camper up to
-- 6 (CampfireCall.Seats = 6, +300%). So:
--  - CHURN's CF.seat / CF.logs / CF.sit look at the campfire of the island the account is on;
--  - the plan: the main camps where most of our accounts live (it travels there with IslandTravel
--    "fire", n - the game's own "go to the fire" - and comes home after); that fire takes 6 of ours with
--    the main, the rest go to the other island's fire (the lowest names first), so 6 + 4 with 10.
--    Off: getgenv().SAB_TEAM_CAMPPLAN = false (everyone at its own island's fire).
local okIsl2, Islands2 = pcall(require, RS.Modules.Islands)
-- the island the account stands on, by position (the Island attribute is the last IslandTravel and
-- stays stale after a plain teleport home - the main showed 1 while back at its plot on island 2)
local function nearestIsland(pos)
  local C = okIsl2 and type(Islands2) == "table" and Islands2.CENTRES
  if not (pos and type(C) == "table") then return nil end
  local best, bd
  for i, c in pairs(C) do
    local d = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(c.X, 0, c.Z)).Magnitude
    if not bd or d < bd then best, bd = i, d end
  end
  return best
end
function T.curIsland()
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  return (hrp and nearestIsland(hrp.Position)) or tonumber(LP:GetAttribute("Island")) or 1
end
function T.homeIsland()
  local SAB = G.SAB
  local P = SAB and SAB.S and SAB.S.plot
  if not P then return nil end
  local ok, pos = pcall(function() return P:GetPivot().Position end)
  return ok and nearestIsland(pos) or nil
end
function T.nightSeats(isl)
  isl = isl or T.curIsland()
  local I = workspace:FindFirstChild("Islands")
  local f = I and I:FindFirstChild(tostring(isl))
  local ns = f and f:FindFirstChild("NightSeats")
  if ns and #ns:GetChildren() > 0 then return ns end
  local root = workspace:FindFirstChild("NightSeats")
  if root and #root:GetChildren() > 0 then return root end
  return ns or root
end
-- which island's fire this account sits at
function T.campIsland()
  if game.PlaceId ~= T.PLACE_ISLANDS then return nil end
  local mine = T.homeIsland()
  if G.SAB_TEAM_CAMPPLAN == false or not mine then return mine end
  local all = { { name = T.me, role = T.role, home = mine } }
  for _, s2 in ipairs(T.peers()) do
    if s2.fresh and tonumber(s2.home) then all[#all + 1] = { name = s2.name, role = s2.role, home = tonumber(s2.home) } end
  end
  local count, mainName = {}, nil
  for _, a in ipairs(all) do
    count[a.home] = (count[a.home] or 0) + 1
    if a.role == "main" then mainName = a.name end
  end
  local big, bn = mine, -1
  for i, n in pairs(count) do if n > bn or (n == bn and i < big) then big, bn = i, n end end
  if not mainName then return mine end
  if T.role == "main" then return big end
  -- the main's fire takes 6 of ours: the main and 5 more; the others go to the other fire
  local other = nil
  for i in pairs(count) do if i ~= big then other = other or i end end
  if not other then return mine end
  local at = {}
  for _, a in ipairs(all) do if a.role ~= "main" and a.home == big then at[#at + 1] = a.name end end
  table.sort(at)
  local keep = 5
  for i, n in ipairs(at) do if n == T.me then return i <= keep and big or other end end
  -- not from the big island: its own fire
  return mine
end
T.camp = { travelAt = 0, msg = "", went = nil }
function T.campTravel(force)
  if not T.campFirst and not force then
    -- the night is over: back home (goHome takes it to its own plot)
    if T.camp.went then T.camp.went = nil T.home.at = 0 end
    return false
  end
  if game.PlaceId ~= T.PLACE_ISLANDS then return false end
  local want = T.campIsland()
  local now = T.curIsland()
  if not want or want == now or os.clock() < T.camp.travelAt then return false end
  T.camp.travelAt = os.clock() + 30
  -- (v82, Dec 13 02:02: the game refuses IslandTravel while you sit on a log - the main sat at the wrong
  -- fire and got "false" every 30 s for 6 min. Stand up first; still refused: teleport over and stream in.)
  local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
  local SAB = G.SAB
  if h and (h.Sit or (SAB and SAB.CF and SAB.CF.seat and SAB.CF.seat())) then
    pcall(function() h.Sit = false h.Jump = true end)
    task.wait(0.6)
  end
  local r = RS.Remotes:FindFirstChild("IslandTravel")
  local ok, res = false, nil
  if r then ok, res = pcall(function() return r:InvokeServer("fire", want) end) end
  task.wait(1)
  if not (ok and res) or T.curIsland() ~= want then
    local cen = T.islandCentre and T.islandCentre(want)
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if cen and hrp then
      if SAB and SAB.PF and SAB.PF.unpin then pcall(SAB.PF.unpin, true) end
      task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(cen) end) end)
      pcall(function() hrp.CFrame = CFrame.new(cen + Vector3.new(0, 8, 0)) end)
      res = "teleported"
    end
  end
  T.camp.went = want
  if SAB and SAB.CF then SAB.CF.nextAt = 0 end
  note(("TEAM CAMPFIRE: to island %d's fire (%s)"):format(want, tostring(res)))
  return true
end
function T.campHooks()
  local SAB = G.SAB
  local CF = SAB and SAB.CF
  if not CF or CF._islT == T then return end
  CF._islT = T
  local uid = LP.UserId
  CF.seat = function()
    local ns = T.nightSeats()
    for _, st in ipairs(ns and ns:GetChildren() or {}) do
      if st.Name == "LogSeat" and st:GetAttribute("Occupant") == uid then return st end
    end
    local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    local sp = h and h.SeatPart
    return (sp and sp.Name == "LogSeat") and sp or nil
  end
  CF.logs = function()
    local ns = T.nightSeats()
    local all, free = {}, {}
    for _, st in ipairs(ns and ns:GetChildren() or {}) do
      local p = st.Name == "LogSeat" and st:FindFirstChildOfClass("ProximityPrompt")
      if p then
        all[#all + 1] = st
        local occ = st:GetAttribute("Occupant")
        local taken = (occ ~= nil and occ ~= 0 and occ ~= "") or (st:IsA("Seat") and st.Occupant ~= nil)
        if not taken and p.Enabled then free[#free + 1] = { st = st, p = p } end
      end
    end
    return all, free
  end
  CF.sit = function()
    -- (v82) never sit at the wrong fire: travel first (it sat at island 2's one second after asking for 1)
    if T.campFirst then
      local okW, want = pcall(T.campIsland)
      if okW and want and want ~= T.curIsland() then
        T.camp.travelAt = 0
        pcall(T.campTravel)
        task.wait(1.5)
        if T.curIsland() ~= want then CF.nextAt, CF.msg = tick() + 5, "on the way to the other island's fire" return end
      end
    end
    local c = LP.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local all, free = CF.logs()
    if #all == 0 and game.PlaceId ~= T.PLACE_ISLANDS then
      -- (audit Dec 14) the private server is the game's main place: one campfire near spawn
      -- (workspace.NightCampfire) whose logs stream in only near it. This hook replaced CHURN's own
      -- CF.sit, which went over there; with only the island centres here an account whose base is far
      -- from spawn never sat (the user's rule: everyone at the campfire). Go there as CHURN did - the
      -- stream request in its own thread (v68: it can hang).
      local fire = workspace:FindFirstChild("NightCampfire")
      local okP, fp = pcall(function() return fire:GetPivot().Position end)
      if not (okP and fp) then CF.nextAt, CF.msg = tick() + 10, "the campfire is not loaded yet" return end
      if SAB.PF and SAB.PF.unpin then pcall(SAB.PF.unpin, true) end
      task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(fp, 3) end) end)
      pcall(function() hrp.CFrame = CFrame.new(fp + Vector3.new(0, 3, 9)) end)
      local t0 = os.clock()
      repeat task.wait(0.25) all, free = CF.logs() until #all > 0 or os.clock() - t0 > 6
      if #all == 0 then CF.nextAt, CF.msg = tick() + 15, "the campfire's logs did not load - trying again soon" return end
    end
    if #all == 0 then
      local cen = T.islandCentre and T.islandCentre(T.curIsland())
      if cen then task.spawn(function() pcall(function() LP:RequestStreamAroundAsync(cen) end) end) end
      task.wait(2)
      all, free = CF.logs()
      if #all == 0 then CF.nextAt, CF.msg = tick() + 15, "this island's campfire logs are not loaded" return end
    end
    if #free == 0 then CF.nextAt, CF.msg = tick() + 10, "the campfire is full - waiting for a log" return end
    local pos = hrp.Position
    table.sort(free, function(a, b) return (a.st:GetPivot().Position - pos).Magnitude < (b.st:GetPivot().Position - pos).Magnitude end)
    local st, p = free[1].st, free[1].p
    if SAB.PF and SAB.PF.unpin then pcall(SAB.PF.unpin, true) end
    local cf = st:IsA("BasePart") and st.CFrame or CFrame.new(st:GetPivot().Position)
    pcall(function() hrp.CFrame = CFrame.new(cf.Position + cf.LookVector * 2 + Vector3.new(0, 2.5, 0), cf.Position) end)
    task.wait(0.3)
    pcall(fireproximityprompt, p)
    local t0 = os.clock()
    repeat task.wait(0.2) until CF.seat() or os.clock() - t0 > 2
    if not CF.seat() then
      pcall(function() hrp.CFrame = CFrame.new(cf.Position + Vector3.new(0, 2, 0)) end)
      pcall(fireproximityprompt, p)
      t0 = os.clock()
      repeat task.wait(0.2) until CF.seat() or os.clock() - t0 > 2
    end
    if CF.seat() then
      CF.n, CF.fails, CF.sitAt = (CF.n or 0) + 1, 0, tick()
      note(("TEAM CAMPFIRE: sat at island %s's fire (+%s%% cash)"):format(tostring(T.curIsland()), tostring(LP:GetAttribute("CampfireBoost") or "?")))
    else
      CF.fails = (CF.fails or 0) + 1
      CF.nextAt = tick() + (CF.fails >= 3 and 60 or 5)
      CF.msg = "could not sit at the campfire"
    end
  end
end

---------------------------------------------------------------- admin shower: always on, grabbed at once
-- (v69, the user Dec 12 13:01, admin abuse: "abuse every single thing about the admin abuse". CHURN's
-- "grab shower" was off in every saved config, so the 13:04 shower would have been missed; and CHURN
-- grabs only when nothing more urgent is on, while the pieces last seconds.) The team keeps it on
-- (getgenv().SAB_TEAM_SHOWER = false leaves it to the user) and a thread of its own grabs a piece the
-- moment one is open and the hands are empty. The grabbed butter goes the usual way (Limiteds to the main).
function T.showerStep()
  local SAB = G.SAB
  if not (SAB and SAB.SH and SAB.CFG) or G.SAB_TEAM_SHOWER == false then return false end
  if SAB.CFG.Shower ~= true then SAB.CFG.Shower = true note("TEAM: admin shower grabbing on") end
  if next(SAB.SH.drops) == nil or T.tr.active then return false end
  local h = LP:GetAttribute("SquishyEquipped")
  if h ~= nil and h ~= "" then return false end
  local ok, p = pcall(SAB.SH.pick)
  if not (ok and p) then return false end
  pcall(SAB.SH.grab)
  return true
end
function T.showerLoop()
  while T.alive and G.SAB_TEAM == T do
    local ok, did = pcall(T.showerStep)
    task.wait((ok and did) and 0.1 or 0.3)
  end
end

---------------------------------------------------------------- admin abuse server goals
-- (v71, the user Dec 12 13:11 "Yeah do it for server goals": the admin show opens a server goal -
-- "buy, grab or wax butters: N together" in ~2.5 min for x1.5 roll luck / x2.5 money / x2 wax speed for
-- everyone (RS.AdminShow GoalOpen/GoalCount/GoalTarget/GoalUntil). The first was missed 7/30; with
-- every account buying what lands on its pad and selling it at once the next two filled in 40 s and
-- 12 s.) Only while a goal is open and short: buy the pad butter, sell it at once unless it is a Limited,
-- of the best tier (T.TIER), a Carnival one or still missing from the index. Off: SAB_TEAM_GOALS = false.
T.goal = { n = 0 }
local KEEP_RAR = { ["Limited"] = true, Carnival = true }
function T.goalKeep(n)
  if not n or n == "" then return true end
  if isLimited(n) then return true end
  local k = key(n)
  if k == BEST or T.TIER[k] or GOOD[k] then return true end
  local SAB = G.SAB
  if SAB and SAB.IX and SAB.IX.want and SAB.IX.want(n) then return true end
  local e = SI[FULLNAME[k] or n]
  if type(e) ~= "table" then return true end
  if KEEP_RAR[e.rarity] or e.rarity == BESTRAR then return true end
  return false
end
function T.goalStep()
  local AS = RS:FindFirstChild("AdminShow")
  if not AS or G.SAB_TEAM_GOALS == false or T.tr.active then return false end
  if AS:GetAttribute("GoalOpen") ~= true then return false end
  if (AS:GetAttribute("GoalCount") or 0) >= (AS:GetAttribute("GoalTarget") or 1) then return false end
  if (AS:GetAttribute("GoalUntil") or 0) <= workspace:GetServerTimeNow() then return false end
  local h = LP:GetAttribute("SquishyEquipped")
  if h ~= nil and h ~= "" then
    if T.goalKeep(h) then return false end
    pcall(function() RS.Remotes.SellSquishy:FireServer() end)
    return true
  end
  local SAB = G.SAB
  local P = SAB and SAB.S and SAB.S.plot
  local ph = P and P:FindFirstChild("RolledSquishyPlaceHolder")
  local a = ph and ph:FindFirstChild("BuyPromptAttachment")
  local bp = (a and a:FindFirstChild("BuyPrompt")) or (ph and ph:FindFirstChild("BuyPrompt", true))
  local pn = T.padName and T.padName()
  if not (bp and bp.Enabled and pn) or isLimited(pn) or tostring(pn):find("Crate") then return false end
  -- (audit Dec 14: the user's rule - never a Robux prompt. A buy the cash does not cover makes the server
  -- offer the butter for Robux; every other buy here checks the price first, this one did not. A pad
  -- Mooncake ($1.95e25) on a poorer alt during a goal would have done it. Unknown price = not bought.)
  local price = SI[pn] and tonumber(SI[pn].price)
  if not price or money() < price then return false end
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  local wp = a and a.WorldPosition
  if hrp and wp and (hrp.Position - wp).Magnitude > 8 then pcall(function() hrp.CFrame = CFrame.new(wp + Vector3.new(0, 3, 3)) end) task.wait(0.15) end
  pcall(fireproximityprompt, bp)
  T.goal.n = T.goal.n + 1
  return true
end
function T.goalLoop()
  while T.alive and G.SAB_TEAM == T do
    local ok, did = pcall(T.goalStep)
    task.wait((ok and did) and 0.35 or 1)
  end
end

---------------------------------------------------------------- a frozen client rejoins by itself
-- (v65, the user Dec 10 20:26: "add the frozen feature". Trashgame6o9o and trashgame6o9 each sat in a
-- dead server: every RemoteFunction hung for good, the team loop blocked on its first call, the lever
-- never streamed in. Brought back from the bridge by Teleport to the game, then the Guild menu's "Go to
-- your Islands" - ClanRequest "guildServerGo"; the Islands job itself can't be joined directly.)
-- A thread of its own (the loop is what hangs): every 60 s one ClanRequest "state" with 30 s to answer;
-- 3 misses in a row (~3-4 min) = frozen -> a marker file, then Teleport to the game. After that rejoin
-- (marker < 20 min old) a public server sends it on to the guild's Islands; an account the user puts in a
-- public server himself has no marker and stays. Never with a Limited in hand (that waits for the user).
-- Off: getgenv().SAB_TEAM_UNFREEZE = false.
T.PLACE_MAIN, T.PLACE_ISLANDS = 80959592833753, 97201694246494
-- (v83, the user Dec 14 02:13: 6 accounts, all in his private server "Dee's server" - no guild Islands
-- any more.) Home = the private server: no Islands trips, and nothing ever teleports an account out
-- (a script can only reach a PUBLIC server - "Can't join private instance through specific joins" - so
-- a teleport would strand it). getgenv().SAB_TEAM_HOME = "islands" puts the v80 Islands logic back.
function T.homeIsIslands() return G.SAB_TEAM_HOME == "islands" end
function T.serverKind()
  if game.PlaceId == T.PLACE_ISLANDS then return "islands" end
  local ok, id = pcall(function() return game.PrivateServerId end)
  if ok and type(id) == "string" and id ~= "" then return "private" end
  -- (v89, live Dec 14 02:47: PrivateServerId reads "" on the client - all 6 showed "public" inside the
  -- private server.) So: a server with nobody but our own accounts is the private one (a public server
  -- fills with strangers). Ours = the status files in SAB/team (retired accounts included) and me.
  local ours = { [T.me] = true }
  local okL, fs = pcall(listfiles, DIR)
  for _, f in ipairs(okL and fs or {}) do
    local name = tostring(f):match("([^/\\]+)%.txt$")
    if name then ours[name] = true end
  end
  local okP, pl = pcall(function() return Players:GetPlayers() end)
  for _, p in ipairs(okP and pl or {}) do
    if not ours[p.Name] then return "public" end
  end
  return "private"
end
T.fz = { miss = 0, tries = 0, lastTry = -1e9, msg = "" }
local function fzMark() return DIR .. "/goislands_" .. T.me .. ".txt" end
function T.freezeStep(answered)
  local F = T.fz
  if answered then
    if F.miss > 0 then note("TEAM: the server answers again") end
    F.miss, F.msg = 0, ""
    return false
  end
  F.miss = F.miss + 1
  F.msg = ("the server did not answer (%d of 3)"):format(F.miss)
  note("TEAM FROZEN? " .. F.msg)
  if F.miss < 3 or G.SAB_TEAM_UNFREEZE == false then return false end
  if not T.homeIsIslands() then
    -- (v83) a rejoin from a script lands in a public server: stay, the user rejoins it by hand
    if F.miss == 3 then note("TEAM FROZEN: the server stopped answering - this account needs a manual rejoin to the private server") end
    F.msg = "frozen - needs a manual rejoin (private server)"
    return false
  end
  if isLimited(LP:GetAttribute("SquishyEquipped")) then
    F.msg = "frozen with a Limited in hand - not rejoining (the user)"
    note("TEAM FROZEN: holding a Limited - not rejoining")
    return false
  end
  if os.clock() - F.lastTry < 120 then return false end
  F.lastTry, F.tries = os.clock(), F.tries + 1
  pcall(writefile, fzMark(), "t=" .. os.time())
  F.msg = "frozen - rejoining the game, then back to the guild's Islands"
  note("TEAM FROZEN: rejoining the game (then back to the guild's Islands)")
  pcall(function() game:GetService("TeleportService"):Teleport(T.PLACE_MAIN, LP) end)
  return true
end
-- (v67, Dec 10 22:10: the main's and Trashgame6o9o's team loops stopped at ~21:14 / 21:39 and never
-- ticked again - something inside one tick never returned - while the server answered fine.) The loop
-- stamps T.tickAt every tick and T.stepName before each job; a loop silent for 4 min (the server
-- answering) loads team.lua again from the branch: the new copy runs its own loop, the stuck one ends
-- itself if it ever wakes (G.SAB_TEAM is no longer it).
T.tickAt, T.stepName = os.clock(), "start"
T.TEAM_URL = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/team.lua"
-- a tier that was closed when this loaded has opened: loaded again with it as the best (asked every tick)
function T.gateTick()
  if not T.gated or not T.tierOpen(T.gated) or os.clock() < (T.gateAt or 0) then return false end
  T.gateAt = os.clock() + 60
  note("TEAM: the " .. T.gated .. " tier is open now - loading again for it")
  task.spawn(function()
    local ok, src = pcall(function() return game:HttpGet(T.TEAM_URL .. "?t=" .. math.floor(os.time())) end)
    local f = ok and type(src) == "string" and #src > 1000 and loadstring(src)
    if f then f() end
  end)
  return true
end
function T.stallStep()
  local quiet = os.clock() - (T.tickAt or os.clock())
  if quiet < 240 or G.SAB_TEAM_UNFREEZE == false then return false end
  if os.clock() - (T.fz.reloadAt or -1e9) < 600 then return false end
  T.fz.reloadAt = os.clock()
  note(("TEAM: my loop has been stuck in %s for %d s - loading team.lua again"):format(tostring(T.stepName), math.floor(quiet)))
  pcall(writefile, DIR .. "/stall_" .. T.me .. ".txt", ("t=%d\nstep=%s\nquiet=%d\n"):format(os.time(), tostring(T.stepName), math.floor(quiet)))
  -- (audit Dec 14) the fetch in its own thread, at most 60 s: this runs in the watchdog thread, and an
  -- HttpGet that never returns would end the watchdog for good (nothing restarts it)
  local ok, src, got = false, nil, false
  task.spawn(function()
    ok, src = pcall(function() return game:HttpGet(T.TEAM_URL .. "?t=" .. math.floor(os.time())) end)
    got = true
  end)
  local t0 = os.clock()
  while not got and os.clock() - t0 < 60 do task.wait(0.5) end
  if not (ok and type(src) == "string" and #src > 1000) then note("TEAM: could not fetch team.lua") return false end
  local f = loadstring(src)
  if not f then note("TEAM: team.lua did not compile") return false end
  task.spawn(f)
  return true
end
-- (v80, the user Dec 12 21:32: "add a feature that will automatically join the island if player isn't
-- already in island because ... the game sometimes rejoins reconnects and stuff and accounts are not all
-- in islands".) Any account in the guild that finds itself outside the Islands (a public server after a
-- game update, a reconnect or a manual rejoin) goes to the guild's Islands by itself: ClanRequest
-- "guildServerGo" - the Guild menu's "Go to your Islands" - 45 s after loading, again every 2 min until
-- it is there. Not while a pet trade is on or a Limited is in hand. Off: getgenv().SAB_TEAM_ISLANDS = false.
T.isl = { at = 0, tries = 0, msg = "" }
T.loadedAt = os.clock()
function T.islandsTick()
  if not T.homeIsIslands() then return T.privateTick() end
  if G.SAB_TEAM_ISLANDS == false or game.PlaceId == T.PLACE_ISLANDS then T.isl.msg = "" return false end
  if os.clock() - T.loadedAt < 45 or os.clock() < T.isl.at or T.tr.active then return false end
  if isLimited(LP:GetAttribute("SquishyEquipped")) then return false end
  local Cn = T.clan
  if not (Cn and Cn.inClan) then T.isl.msg = "not in a guild" return false end
  T.isl.at = os.clock() + 120
  T.isl.tries = T.isl.tries + 1
  local r = RS.Remotes:FindFirstChild("ClanRequest")
  local ok, res = pcall(function() return r:InvokeServer("guildServerGo") end)
  local txt = tostring(type(res) == "table" and (res.text or res.reason) or res)
  T.isl.msg = "to the Islands: " .. txt
  note("TEAM: not in the guild's Islands - going there (" .. txt .. ")")
  return ok and type(res) == "table" and res.ok == true
end
-- (v83) home = the private server: outside it (a public server or the guild's Islands) the account keeps
-- farming where it is and says so loudly - in its status (srv=) and the log every 10 min - because
-- only the user can put it back (the private server link). Nothing teleports.
T.srvAt = -1e9
function T.privateTick()
  local k = T.serverKind()
  T.srv = k
  if k == "private" then T.isl.msg = "" return false end
  if os.clock() - T.loadedAt < 45 then return false end
  T.isl.msg = "NOT in the private server (" .. k .. ") - rejoin it with the private server link"
  if os.clock() - T.srvAt >= 600 then
    T.srvAt = os.clock()
    note("TEAM: " .. T.isl.msg)
  end
  return false
end
-- after a frozen rejoin: on to the guild's Islands (true = the game said it is sending us)
function T.islandsBack()
  if not T.homeIsIslands() then return false end
  local ok, body = pcall(readfile, fzMark())
  local t = ok and tonumber(tostring(body):match("t=(%d+)"))
  if not t then return false end
  if os.time() - t > 1200 then pcall(writefile, fzMark(), "") return false end
  if game.PlaceId == T.PLACE_ISLANDS then
    pcall(writefile, fzMark(), "")
    note("TEAM: back in the guild's Islands after a rejoin")
    return false
  end
  local okR, res = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("guildServerGo") end)
  local went = okR and type(res) == "table" and res.ok == true
  note("TEAM: after a rejoin, to the guild's Islands: " .. tostring(type(res) == "table" and (res.text or res.reason) or res))
  return went
end
function T.watchdog()
  if G.SAB_TEAM_UNFREEZE == false then return end
  task.wait(20)
  for _ = 1, 4 do
    if not (T.alive and G.SAB_TEAM == T) then return end
    local ok, went = pcall(T.islandsBack)
    if ok and went then break end
    local ok2, body = pcall(readfile, fzMark())
    if not (ok2 and tostring(body):find("t=", 1, true)) then break end
    task.wait(30)
  end
  while T.alive and G.SAB_TEAM == T and G.SAB_TEAM_UNFREEZE ~= false do
    task.wait(60)
    local done = false
    task.spawn(function()
      pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
      done = true
    end)
    local t0 = os.clock()
    while not done and os.clock() - t0 < 30 do task.wait(0.5) end
    if T.alive and G.SAB_TEAM == T then pcall(T.freezeStep, done) end
    if T.alive and G.SAB_TEAM == T and done then pcall(T.stallStep) end
  end
end

---------------------------------------------------------------- mission control
-- One table of all six accounts, their problems in plain words and the next events, on the ALTS tab; the same as
-- text in SAB/team_health.txt and, through the bridge, in out/health.txt on GitHub - one small file that is read
-- from a phone without running anything in the game. Every account judges itself (T.healthCheck, "prob=" in its
-- status file); what an account cannot see of itself - gone, frozen, in another server - the others see in
-- T.teamView. A few string operations every 4-6 s; the table is one text label a row, painted only while open.
-- Off: SAB_TEAM_HEALTH = false (checks), SAB_TEAM_MISSION = false (the old two cards), SAB_TEAM_BEAT = false (file).
T.ACCOUNTS = type(G.SAB_TEAM_ACCOUNTS) == "table" and G.SAB_TEAM_ACCOUNTS
  or { "o_oFlame3", "FlamedYou2", "Lightning_God121", "trashgame6o9", "PINKYSAYSG", "Trashgame6o9o" }
T.hl = { since = {}, own = {} }
function T.missionOn() return G.SAB_TEAM_MISSION ~= false and G.SAB_TEAM_HEALTH ~= false end
function T.healthCheck()
  local now, H, out = os.clock(), T.hl, {}
  local SAB = G.SAB
  local S, PF, C = SAB and SAB.S or {}, SAB and SAB.PF or {}, SAB and SAB.CFG or {}
  local function flag(id, bad, secs, text) -- a problem once it has lasted secs
    if not bad then H.since[id] = nil return end
    H.since[id] = H.since[id] or now
    if now - H.since[id] >= secs then out[#out + 1] = type(text) == "function" and text(math.floor((now - H.since[id]) / 60)) or text end
  end
  local held = LP:GetAttribute("SquishyEquipped")
  if held == "" then held = nil end
  if held ~= H.held then H.held, H.since.held = held, nil end
  local nice = tostring(held or ""):gsub("Butter$", "")
  local stop = T.userStop and T.userStop() or false
  flag("stop", stop, 0, "stopped with STOP in the window")
  flag("run", S.running == false and not stop and not (T.tr and T.tr.active), 120, "the farm is not running")
  flag("frozen", T.fz and (T.fz.miss or 0) > 0, 0, "the game server does not answer")
  if now >= (H.srvAt or 0) then H.srvAt, H.srv = now + 60, T.serverKind() end
  flag("public", H.srv == "public", 120, "in a PUBLIC server: rejoin the private one by hand")
  flag("limited", held ~= nil and T.role == "alt" and isLimited(held), 180, function(m) return ("holding the Limited %s for the main for %d min"):format(nice, m) end)
  flag("held", held ~= nil and not isLimited(held) and freeStations() > 0 and not T.paused, 240, function(m) return ("holding %s for %d min although a station is free"):format(nice, m) end)
  -- (rolls: CHURN counts every one it sees. Not at the campfire, where the alts sit.)
  if S.rolls ~= H.rolls or T.campFirst or S.running == false then H.rolls, H.rollAt = S.rolls, now end
  if S.rolls and now - (H.rollAt or now) >= 420 then out[#out + 1] = ("no roll for %d min"):format(math.floor((now - H.rollAt) / 60)) end
  local fps, mem, lim = tonumber(PF.fps) or 0, tonumber(PF.mem) or 0, tonumber(C.MemLimit) or 0
  flag("fps", fps > 0 and fps < (T.FPS or 15) * 0.5, 180, function() return ("slow: %d FPS"):format(math.floor(fps + 0.5)) end)
  flag("mem", lim > 0 and mem > lim * 0.85, 120, function() return ("memory %d of %d MB: rejoin it when you can"):format(math.floor(mem), lim) end)
  local e = 0
  for _, at in ipairs(T.errs or {}) do if now - at < 600 then e = e + 1 end end
  if e >= 3 then out[#out + 1] = ("%d script errors in 10 min (%s)"):format(e, tostring(T.errLast):gsub("[\n;|]", " "):sub(1, 60)) end
  local B = G.SAB_BRIDGE
  flag("bridge", not (B and B.alive), 120, "bridge off: Claude cannot reach it")
  flag("token", B ~= nil and tostring(B.last):find("token", 1, true) ~= nil, 60, "GitHub refuses the bridge token")
  if T.savedCount then flag("bag", T.savedCount() >= 28, 300, "the boost bag is full (30)") end
  local okD, d = pcall(function() return SAB.PX.data() end)
  if okD and type(d) == "table" then flag("pets", #(d.pets or {}) >= (tonumber(d.maxOwned) or 60), 600, "pet storage full") end
  -- free things left lying about
  local pr = 0
  pcall(function()
    local cfg = require(RS.Modules.PresentConfig)
    local at = type(cfg.openTime) == "function" and cfg.openTime() or cfg.openAt
    if workspace:GetServerTimeNow() >= at then pr = tonumber(LP:GetAttribute(cfg.freeAttribute or "PresentsReady")) or 0 end
  end)
  flag("presents", pr > 0, 900, function() return pr .. " presents not opened" end)
  flag("advent", (tonumber(LP:GetAttribute("AdventReady")) or 0) > 0, 1800, "an Advent door is not opened")
  local R = T.rates
  flag("income", R and R.share and R.share < 0.5, 900, function() return ("income down to %d%% of the last day's best"):format(math.floor(R.share * 100)) end)
  H.own = out
  return out
end

-- History: one line per account every 10 min in SAB/stats/<Name>.csv (~60 bytes, 9 KB a day; two weeks kept):
-- time, steady income, best butters, Derby points, guild XP, glazed in the stack, memory. It survives rejoins.
-- T.histRate("best", 86400) -> change, hours covered.
T.hist = { list = nil, at = 0 }
T.HISTDIR = "SAB/stats"
local HF = { "t", "inc", "best", "dpts", "gxp", "glazed", "mem" }
function T.histTick()
  local H, now = T.hist, os.time()
  local path = T.HISTDIR .. "/" .. T.me .. ".csv"
  if not H.list then
    H.list, H.at = {}, os.clock() + 120 -- (the first sample once the stack and the guild have been read)
    pcall(makefolder, T.HISTDIR)
    local ok, body = pcall(readfile, path)
    local all = {}
    for line in tostring(ok and body or ""):gmatch("[^\n]+") do all[#all + 1] = line end
    if #all > 2300 then
      pcall(writefile, path, table.concat(all, "\n", #all - 2015, #all) .. "\n")
    end
    for i = math.max(1, #all - 160), #all do
      local s, k = {}, 0
      for v in (all[i] .. ","):gmatch("([^,]*),") do k = k + 1 if HF[k] then s[HF[k]] = tonumber(v) end end
      if s.t and now - s.t < 93600 then H.list[#H.list + 1] = s end
    end
  end
  if os.clock() < H.at then return false end
  H.at = os.clock() + 600
  local F, Cn = T.fill or {}, T.clan or {}
  local s = { t = now, inc = tonumber(LP:GetAttribute("SteadyIncomePerSecond") or LP:GetAttribute("IncomePerSecond")), best = tonumber(F.best), dpts = tonumber(Cn.derbyMine),
    gxp = tonumber(Cn.xp), glazed = tonumber(F.glazed), mem = math.floor(tonumber(G.SAB and G.SAB.PF and G.SAB.PF.mem) or 0) }
  H.list[#H.list + 1] = s
  while H.list[1] and now - H.list[1].t > 93600 do table.remove(H.list, 1) end
  local L = {}
  for i, k in ipairs(HF) do L[i] = s[k] == nil and "" or (k == "inc" and ("%.4g"):format(s[k]) or ("%d"):format(s[k])) end
  local line = table.concat(L, ",") .. "\n"
  if type(appendfile) == "function" and pcall(appendfile, path, line) then H.saved = true
  else local ok, body = pcall(readfile, path) pcall(writefile, path, (ok and body or "") .. line) end
  local dD, dH = T.histRate("dpts", 3600)
  local bD, bH = T.histRate("best", 86400)
  local gD, gH = T.histRate("gxp", 86400)
  local top = 0
  for _, x in ipairs(H.list) do top = math.max(top, x.inc or 0) end
  local first = H.list[1]
  T.rates = { dph = dD and math.floor(dD / dH + 0.5) or "", share = (top > 0 and s.inc) and s.inc / top or nil }
  local P = {}
  if bD and bH >= 0.5 and first.inc and s.inc and first.inc > 0 then P[#P + 1] = ("income x%.3g"):format(s.inc / first.inc) end
  if bD and bH >= 0.5 then P[#P + 1] = ("%+d best (%+d glazed)"):format(bD, (s.glazed or 0) - (first.glazed or 0)) end
  if gD and gH >= 0.5 then P[#P + 1] = ("guild XP %d/h"):format(math.floor(gD / gH)) end
  T.rates.text = #P > 0 and (("%.0fh: "):format(math.max(1, bH or gH)) .. table.concat(P, ", ")) or ""
  return true
end
function T.histRate(field, secs)
  local L = T.hist.list or {}
  local z = L[#L]
  if not (z and z[field]) then return nil end
  for _, a in ipairs(L) do
    if z.t - a.t <= secs + 300 and a[field] then
      if a == z or a[field] > z[field] and (field == "dpts" or field == "gxp") then return nil end -- (a new Derby week / level)
      return z[field] - a[field], (z.t - a.t) / 3600
    end
  end
end

-- What is coming, by the game's own clocks.
T.ev = { at = -1e9 }
function T.events(now)
  local E = T.ev
  if os.clock() - E.at >= 60 then -- (the parts that need the game's modules)
    E.at, E.fix = os.clock(), {}
    local function add(t, text) t = tonumber(t) if t and t > 1e9 then E.fix[#E.fix + 1] = { t = t, text = text } end end
    pcall(function()
      local ix = G.SAB.IX
      ix.aac = ix.aac or require(RS:FindFirstChild("AdminAbuseClient"))
      local st = ix.aac:GetState()
      add(st.NextStartsAt, "admin show + game update: the servers restart, rejoin by hand")
    end)
    pcall(function() E.wx = require(RS.Modules.WeatherConfig) end)
    add(T.clan and T.clan.derbyEnds, "Derby week ends")
    pcall(function() for _, it in pairs(T.xmasCfg.byId) do add(it.opensAt, "new things in the Snowflake shop") end end)
    pcall(function() local c = require(RS.Modules.ChristmasPassConfig) add(c.endsAt, "Christmas pass quests end") add(c.claimEndsAt, "last claims of the Christmas pass") end)
    pcall(function() local c = require(RS.Modules.PresentConfig) add(c.autoOpenAt, "the game opens leftover presents") end)
    pcall(function() add(T.xmasCfg.endsAt, "Christmas event ends") end)
  end
  local L, seen = {}, {}
  local function add(t, text) if t > now and not seen[t .. text] then seen[t .. text] = true L[#L + 1] = { t = t, text = text } end end
  for _, e in ipairs(E.fix) do add(e.t, e.text) end
  local hour = math.floor(now / 3600) + 1
  local W, what = E.wx, ""
  if W and type(W.CycleOrder) == "table" and #W.CycleOrder > 0 and tonumber(W.RotateFrom) then
    -- (seen live Nov 23, Dec 24, Dec 25: always one further than RotateFrom says; the running weather corrects it)
    local n0 = math.floor(W.RotateFrom / 3600)
    local okA, js = pcall(function() return RS:GetAttribute(W.StateAttribute or "WeatherCycle") end)
    local at, cur = tostring(okA and js or ""):match('"startsAt":(%d+)'), tostring(okA and js or ""):match('"id":"(%w+)"')
    if at and cur then for i, x in ipairs(W.CycleOrder) do if x == cur then E.shift = (i - 1 - (math.floor(tonumber(at) / 3600) - n0)) % #W.CycleOrder end end end
    local id = W.CycleOrder[(hour - n0 + (E.shift or 1)) % #W.CycleOrder + 1]
    for _, w in ipairs(W.Weathers or {}) do if w.Id == id then what = (" + %s (%s)"):format(tostring(w.Name), tostring(w.Effect)) end end
  end
  add(hour * 3600, "campfire" .. what)
  add((math.floor(now / 86400) + 1) * 86400, "daily reset")
  table.sort(L, function(a, b) if a.t ~= b.t then return a.t < b.t end return a.text < b.text end)
  return L
end
function T.span(s) -- 754 -> "12m"
  s = math.max(0, math.floor(s))
  if s >= 172800 then return ("%dd%dh"):format(math.floor(s / 86400), math.floor((s % 86400) / 3600)) end
  if s >= 3600 then return ("%dh%02d"):format(math.floor(s / 3600), math.floor((s % 3600) / 60)) end
  return ("%dm"):format(math.ceil(s / 60))
end

-- All accounts as rows + the problems, each { who, text }.
T.GONE = 90 -- (a status file older than this: a tick is 4-6 s, a long job in it ~30 s)
function T.teamView()
  local by, rows, probs, seen = {}, {}, {}, {}
  for _, s in ipairs(T.peers()) do by[s.name] = s end
  if T.mine then
    local s = { name = T.me, player = LP }
    for k, v in table.concat(T.mine, "\n"):gmatch("(%w+)=([^\n]*)") do s[k] = tonumber(v) or v end
    by[T.me] = s
  end
  local names = {}
  for _, n in ipairs(T.ACCOUNTS) do names[#names + 1] = n seen[n] = true end
  for n, s in pairs(by) do if not seen[n] and s.player then names[#names + 1] = n end end
  local now, okN = os.time(), 0
  for _, n in ipairs(names) do
    local s = by[n]
    local age = s and type(s.t) == "number" and now - s.t or nil
    local st = "ok"
    if not age or (age > T.GONE and not s.player) then
      st = "gone"
      probs[#probs + 1] = { n, "not connected" .. (age and (" (last seen %s ago)"):format(T.span(age)) or "") }
    elseif age > T.GONE then
      st = "silent"
      probs[#probs + 1] = { n, ("in the server, but its farm has been silent for %s: rejoin it"):format(T.span(age)) }
    elseif tostring(s.job) ~= tostring(game.JobId) then
      st = "away"
      probs[#probs + 1] = { n, "in another server than " .. T.me }
    end
    if st ~= "gone" then
      okN = okN + (st == "ok" and 1 or 0)
      if st ~= "silent" and s.prob and s.prob ~= "" then probs[#probs + 1] = { n, tostring(s.prob) } end
      if st ~= "silent" and tonumber(s.ver) and s.ver ~= T.version then probs[#probs + 1] = { n, ("runs team v%s, not v%d"):format(tostring(s.ver), T.version) } end
    end
    rows[#rows + 1] = { name = n, st = st, s = s or {} }
  end
  return { rows = rows, probs = probs, ok = okN, n = #names }
end
local ROW = "%-13s %6s %7s %5s %2s %4s %5s"
function T.missionHead() return ROW:format("account", "$/s", "best", "wax", "GP", "2x", "Dby/h") end
function T.missionRow(r, now)
  local s = r.s
  if r.st == "gone" then return ("%-13s not connected"):format(r.name:sub(1, 13)) end
  local x = (tonumber(s.cashx) or 0) - now
  local st = tonumber(s.stations) or 24
  return ROW:format(r.name:sub(1, 13), fmtNum(s.inc), tostring(s.fill or "?") .. "/" .. tostring(s.fcap or 150),
    ("%d/%d"):format(math.max(0, st - (tonumber(s.free) or 0)), st), tostring(s.gold or 0), x > 0 and T.span(x) or ("b" .. tostring(s.bag or 0)),
    r.st == "silent" and "?" or (tonumber(s.dph) and fmtNum(s.dph) or "-"))
end
function T.missionUI(U, C)
  local m = U.card(U.alt, "Mission control", "all accounts, now")
  m:SetAttribute("SABTeam", true)
  T.ui.mc = U.line(m, C.good)
  T.ui.mcRows = {}
  for i = 0, 8 do
    local l = U.lbl(U.row(m, 12), i == 0 and T.missionHead() or "", 9, i == 0 and C.faint or C.text, false)
    pcall(function() l.Font = U.FT.mono l.TextWrapped = false end)
    l.Parent.Visible = i == 0
    T.ui.mcRows[i] = l
  end
  T.ui.mcProb = U.grow(m, 10, C.warn)
  T.ui.mcNext = U.line(m, C.accent2)
  if T.offUI then T.offUI(U, C, m) end
  T.ui.mcDay = U.line(m, C.info)
end
function T.missionPaint(U, C)
  if T.offPaint then pcall(T.offPaint, U, C) end
  local V, now = T.teamView(), workspace:GetServerTimeNow()
  local tot, d = 0, 0
  for i = 1, 8 do
    local l, r = T.ui.mcRows[i], V.rows[i]
    l.Parent.Visible = r ~= nil
    if r then
      U.put(l, T.missionRow(r, now))
      local bad = r.st ~= "ok" and C.bad or ((r.s.prob and r.s.prob ~= "") and C.warn or C.text)
      if T.ui["mcC" .. i] ~= bad then T.ui["mcC" .. i] = bad l.TextColor3 = bad end
      if r.st ~= "gone" then tot, d = tot + (tonumber(r.s.inc) or 0), d + (tonumber(r.s.dpts) or 0) end
    end
  end
  U.put(T.ui.mc, ("%d of %d connected | %s | %s/s | Derby %s"):format(V.ok, V.n, #V.probs == 0 and "all good" or (#V.probs .. " to look at"), fmtNum(tot), fmtNum(d)))
  local P = {}
  for i, p in ipairs(V.probs) do if i <= 6 then P[#P + 1] = p[1] .. ": " .. p[2] end end
  U.put(T.ui.mcProb, table.concat(P, "\n"))
  local E = T.events(now)
  local N = {}
  for i = 1, math.min(2, #E) do N[i] = T.span(E[i].t - now) .. " " .. E[i].text end
  U.put(T.ui.mcNext, "next: " .. table.concat(N, " | "))
  U.put(T.ui.mcDay, "here, last " .. ((T.rates and T.rates.text or "") ~= "" and T.rates.text or "day: being recorded"))
end

-- The health file. One account writes it (the main; without it the next by name), so six clients cost one upload.
-- Sent when the set of problems has changed and stayed so for 90 s (at most every 2 min), else every 15 min
-- (SAB_TEAM_BEATMIN): 4 uploads an hour, ~3 requests each; the token allows 5000. A file older than 20 min therefore
-- means that all of them, the laptop or the net are down - the one case the farm cannot report itself.
T.beat = { at = 0, sentAt = -1e9, n = 0 }
function T.isLead()
  if T.role == "main" then return true end
  for _, s in ipairs(T.peers()) do
    if s.player and type(s.t) == "number" and os.time() - s.t < T.GONE and (s.role == "main" or s.name < T.me) then return false end
  end
  return true
end
function T.healthText(V)
  local now = workspace:GetServerTimeNow()
  V = V or T.teamView()
  local L = { ("SAB HEALTH t=%d %s by %s team v%d"):format(math.floor(now), os.date("%a %H:%M"), T.me, T.version),
    ("%d of %d connected, %d problem(s)"):format(V.ok, V.n, #V.probs), "" }
  for _, p in ipairs(V.probs) do L[#L + 1] = "! " .. p[1] .. ": " .. p[2] end
  L[#L + 1] = T.missionHead() .. "  FPS   MB"
  for _, r in ipairs(V.rows) do L[#L + 1] = T.missionRow(r, now) .. (r.st ~= "gone" and ("  %3s %4s"):format(tostring(r.s.fps), tostring(r.s.mem)) or "") end
  L[#L + 1] = ""
  for _, r in ipairs(V.rows) do if r.st ~= "gone" then L[#L + 1] = ("%s: %s%s"):format(r.name, tostring(r.s.mode or ""):sub(1, 90), (r.s.day and r.s.day ~= "") and (" | last " .. r.s.day) or "") end end
  L[#L + 1] = ""
  for i, e in ipairs(T.events(now)) do if i <= 6 then L[#L + 1] = ("in %s: %s"):format(T.span(e.t - now), e.text) end end
  return table.concat(L, "\n")
end
function T.beatTick()
  local Q = T.beat
  if G.SAB_TEAM_BEAT == false or G.SAB_TEAM_HEALTH == false or os.clock() < Q.at then return false end
  Q.at = os.clock() + 30
  if not T.isLead() then Q.key, Q.sentKey = nil, nil return false end
  local V, K = T.teamView(), {}
  for i, p in ipairs(V.probs) do K[i] = p[1] .. ":" .. p[2]:gsub("%([^)]*%)", ""):gsub("%d+[hdm]?%d*h?", "#") end
  local key = table.concat(K, "|")
  local now = os.clock()
  if key ~= Q.key then Q.key, Q.keyAt = key, now end
  local changed = key ~= Q.sentKey and now - Q.keyAt >= 90 and now - Q.sentAt >= 120
  local due = now - Q.sentAt >= (tonumber(G.SAB_TEAM_BEATMIN) or 15) * 60 and now - Q.keyAt >= 60
  if not (changed or due or Q.force) then return false end
  if changed and (Q.sentKey or "") ~= key and (Q.sentKey or key ~= "") then
    note("TEAM HEALTH: " .. (#V.probs == 0 and "all good again" or (V.probs[1][1] .. ": " .. V.probs[1][2] .. (#V.probs > 1 and (" (+%d more)"):format(#V.probs - 1) or ""))))
  end
  Q.sentKey, Q.sentAt, Q.force, Q.n = key, now, nil, Q.n + 1
  local text = T.healthText(V)
  pcall(writefile, "SAB/team_health.txt", text)
  local B = G.SAB_BRIDGE
  if B and B.alive and type(B.upload) == "function" then pcall(B.upload, "out/health.txt", text) end
  return true
end
function T.beatLoop() -- (its own thread: it must report when the team loop hangs)
  while T.alive and G.SAB_TEAM == T do
    task.wait(10)
    local ok, err = pcall(T.beatTick)
    if not ok and T.beat.err ~= tostring(err) then T.beat.err = tostring(err) note("TEAM HEALTH failed: " .. T.beat.err) end
  end
end

---------------------------------------------------------------- "I'm closing the laptop"
-- (Dec 24 18:07 the laptop was closed with a Limited in the main's hand, the Gingerbread House not claimed and a test
-- half done.) One tap on any window - or SAB_TEAM.goOffline(true) through the bridge - tells all accounts, through
-- one small file, to finish: no new lever pulls on the alts, no new trades, wraps, asks or claims; what is in the hands
-- is waxed (or handed on), the cash collected, the daily reward claimed, settings and history saved. CHURN itself keeps
-- running, so nothing is lost if the lid stays open. Each account says "ready" or what it still waits for; the
-- button turns to READY when all are. Tapped again, or not closed within 20 min: farming as before.
-- Off: SAB_TEAM_OFFLINE = false.
T.off = { on = false, msg = "" }
T.OFFFILE = "SAB/going_offline.txt"
T.OFFSECS = 1200
T.bornAt = os.time()
function T.goOffline(on)
  pcall(writefile, T.OFFFILE, on and ("t=%d by=%s"):format(os.time(), T.me) or "")
  note("TEAM OFFLINE: " .. (on and "all accounts get ready to be closed" or "cancelled, farming as before"))
end
function T.offlineOn()
  local O, on = T.off, false
  if G.SAB_TEAM_OFFLINE ~= false then
    local ok, body = pcall(readfile, T.OFFFILE)
    local t = tonumber(tostring(ok and body or ""):match("^t=(%d+)"))
    -- (older than this script: from before a rejoin, over)
    on = t ~= nil and t >= T.bornAt and os.time() - t < T.OFFSECS
    if O.on and not on and t and os.time() - t >= T.OFFSECS then note("TEAM OFFLINE: not closed within 20 min - farming as before") end
  end
  if on ~= O.on then
    O.on, O.prep, O.told, O.msg = on, nil, nil, ""
    if not on and O.away then
      local TM = G.SAB and G.SAB.TM
      if TM and O.away == "worn" then TM.editing, TM.nextTry = false, 0 end -- (cancelled: CHURN puts its team back on)
    end
    O.away, O.awayIds = nil, nil
  end
  return on
end
function T.offBlock() -- what must not be cut off, or nil
  local held = LP:GetAttribute("SquishyEquipped")
  if T.tr.active then return "a pet trade is running" end
  if T.lim and T.lim.busy or T.giving then return "a butter is being handed over" end
  if T.wrap and T.wrap.busy then return "gifts are being wrapped" end
  if held and held ~= "" then return "still holding " .. tostring(held):gsub("Butter$", "") .. (freeStations() == 0 and " (all stations busy)" or "") end
  return nil
end
-- the away pets put on, once, when nothing is left to do; CHURN's own switching rests meanwhile (TM.editing, which
-- it drops by itself after 2 min). Off: SAB_TEAM_AWAYTEAM = false.
function T.awayWear() -- nil: worn (or nothing to do), else what it waits for
  local O, SAB = T.off, G.SAB
  local FU, TM, PX = SAB.FU, SAB.TM, SAB.PX
  if G.SAB_TEAM_AWAYTEAM == false or not (FU and FU.wear and FU.best and TM and PX and SAB.CFG.Teams) then return nil end
  local tk = (type(tick) == "function") and tick or os.clock
  if O.away == "worn" then TM.editing, TM.editingSince = true, tk() return nil end
  if O.away == "failed" then return nil end
  if O.away ~= "busy" then
    if TM.editing then return "the pet teams are being rebuilt" end
    O.away = "busy"
    TM.editing, TM.editingSince = true, tk()
    task.spawn(function()
      local ok, r = pcall(function()
        local d = PX.data()
        if not d then return false end
        local ids = FU.best("away", FU.owned(d), FU.slots())
        O.awayIds = ids
        return FU.wear(ids)
      end)
      if not O.on then TM.editing, TM.nextTry = false, 0 return end -- (cancelled meanwhile)
      O.away = (ok and r) and "worn" or "failed"
      if O.away == "failed" then TM.editing, TM.nextTry = false, 0 end
      note("TEAM OFFLINE: " .. (O.away == "worn" and "the pets for the night are on (away money, glazes)" or "the pets for the night could not be put on"))
    end)
  end
  return "putting on the pets for the night"
end
function T.offTick()
  local O, SAB = T.off, G.SAB
  T.campFirst = false
  if not O.prep then
    O.prep = os.clock()
    T.up.dailyAt = 0
    SAB.S.lastCollect = -1e9 -- (CHURN collects at its next step)
    if T.hist then T.hist.at = 0 end
    if SAB.saveConfig then pcall(SAB.saveConfig, "acct_" .. T.me) end
  end
  pcall(freebies)
  pcall(popupTick)
  pcall(T.heldUnstick)
  pcall(T.runGuard)
  local tk = (type(tick) == "function") and tick or os.clock
  local why = T.offBlock()
  if not why and SAB.CFG.Collect and tk() - (tonumber(SAB.S.lastCollect) or 0) > 1e6 then why = "collecting the cash" end
  if not why then why = T.awayWear() end
  O.msg = why or "ready"
  T.mode = "getting ready to be closed: " .. O.msg
  if T.beat and not why and not O.told then O.told = true T.beat.force = true end
  if why then O.told = nil end
  return why == nil
end
function T.offCount()
  local n, wait = 0, {}
  for _, r in ipairs(T.teamView().rows) do
    if r.st ~= "gone" then
      if r.s.off == "ready" then n = n + 1 else wait[#wait + 1] = r.name .. ": " .. ((r.s.off or "") ~= "" and tostring(r.s.off) or "starting") end
    end
  end
  return n, wait
end
function T.offUI(U, C, m)
  local r = U.row(m, 26)
  T.ui.offB = U.button(r, "", C.panel2, 10, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0))
  U.click(T.ui.offB, function() T.goOffline(not T.offlineOn()) pcall(T.paint) end)
  T.ui.offL = U.grow(m, 9, C.dim)
end
function T.offPaint(U, C)
  if not T.ui.offB then return end
  local n, wait = 0, {}
  if T.offlineOn() then n, wait = T.offCount() end
  local on = T.off.on
  U.put(T.ui.offB, not on and "I'M CLOSING THE LAPTOP" or (#wait == 0 and "READY - CLOSE IT NOW (tap to cancel)" or ("GETTING READY %d/%d (tap to cancel)"):format(n, n + #wait)))
  T.ui.offB.BackgroundColor3 = not on and C.panel2 or (#wait == 0 and C.good or C.warn)
  T.ui.offB.TextColor3 = on and C.ink or C.dim
  U.put(T.ui.offL, table.concat(wait, "\n"))
end

---------------------------------------------------------------- loop
task.spawn(function()
  note("TEAM v" .. T.version .. ": " .. T.me .. " as " .. T.role)
  task.spawn(T.watchdog)
  task.spawn(T.showerLoop)
  task.spawn(T.goalLoop)
  task.spawn(T.holdPullLoop)
  task.spawn(T.beatLoop)
  while T.alive and G.SAB_TEAM == T do
    local SAB = G.SAB
    if SAB and SAB.S and SAB.S.alive and T.role == "alt" and isLimited(LP:GetAttribute("SquishyEquipped")) then
      -- a Limited in hand: the farm stays paused and the one job is taking it to the main
      T.campFirst = false -- (more important than the campfire)
      SAB.S.running = false
      T.mode = "holding " .. tostring(LP:GetAttribute("SquishyEquipped")) .. " for the main: " .. (T.lim.msg ~= "" and T.lim.msg or "on the way")
      if not T.lim.busy then task.spawn(limitedToMain) end
      T.stepName = "writeMe"
      pcall(writeMe)
      T.stepName = "popupTick"
      pcall(popupTick)
      local U = SAB.U
      if U and U.alt and U.alt.Visible then pcall(T.paint) end
    elseif SAB and SAB.S and SAB.S.alive and T.userStop() then
      -- (v100: every team job ends with S.running = true - a give, a stuck pad, the lever - so the window's STOP
      -- was undone by the next one. AutoStart off + not running = the user's STOP: nothing is done until START.)
      T.mode = "stopped (STOP in the window) - press START to go on"
      T.stepName = "writeMe"
      pcall(writeMe)
      local U = SAB.U
      if U and U.alt and U.alt.Visible then pcall(T.paint) end
    elseif SAB and SAB.S and SAB.S.alive and T.offlineOn() then
      T.stepName = "T.offTick"
      local okO, errO = pcall(T.offTick)
      if not okO then note("TEAM OFFLINE error: " .. tostring(errO)) end
      T.stepName = "writeMe"
      pcall(writeMe)
      local U = SAB.U
      if U and U.alt and U.alt.Visible then pcall(T.paint) end
    elseif SAB and SAB.S and SAB.S.alive then
      T.campFirst = G.SAB_TEAM_CAMPFIRST ~= false and workspace:FindFirstChild("NightSeats") ~= nil and not T.tr.active
      if T.campFirst and not T.campNoted then T.campNoted = true note("TEAM: campfire event - everyone to the campfire (+cash for every camper)") end
      if not T.campFirst then T.campNoted = nil end
      T.stepName = "passState"
      pcall(passState)
      T.stepName = "clanState"
      pcall(clanState)
      if T.role == "alt" and T.clan.known then
        local on = T.derbyTeamOn()
        if on and T.dtWas == false and SAB.FU then SAB.FU.lastBuild = 0 end
        T.dtWas = on
      end
      T.stepName = "claimRanks"
      pcall(claimRanks)
      T.stepName = "upgrades"
      local okU, errU = pcall(upgrades)
      if not okU then note("TEAM UP error: " .. tostring(errU)) end
      T.stepName = "freebies"
      pcall(freebies)
      T.stepName = "popupTick"
      pcall(popupTick)
      pcall(T.panelTick)
      local okP, errP = true, nil
      if not T.campFirst then okP, errP = pcall(T.petTick) end -- (no new pet trade while the campfire burns)
      if not okP then note("TEAM PETS error: " .. tostring(errP)) end
      T.stepName = "T.crateGate"
      pcall(T.crateGate)
      T.stepName = "T.topsGuard"
      pcall(T.topsGuard)
      T.stepName = "T.role"
      local ok, err = pcall(T.role == "main" and mainTick or altTick)
      if T.campFirst then
        -- (v59) the ticks above may have switched the campfire off for a job: it waits
        if not SAB.CFG.Campfire then SAB.CFG.Campfire = true SAB.CF.nextAt = 0 end
        T.mode = (SAB.CF.seat and SAB.CF.seat() and "at the campfire" or "going to the campfire") .. " (event: +cash for every camper) - " .. tostring(T.mode)
      end
      T.stepName = "T.guildBank"
      local okBk, errBk = pcall(T.guildBank)
      if not okBk then note("TEAM GUILD BANK error: " .. tostring(errBk)) end
      T.stepName = "T.cardTick"
      pcall(T.cardTick)
      T.stepName = "guildShop"
      pcall(guildShop)
      T.stepName = "guildJoin"
      pcall(guildJoin)
      T.stepName = "T.derbyHooks"
      pcall(T.derbyHooks)
      pcall(T.derbyWaxHooks)
      T.stepName = "T.shareTick"
      pcall(T.shareTick)
      if not T.campFirst then
        T.stepName = "T.crateCollect"
        local okCC, errCC = pcall(T.crateCollect)
        if not okCC then note("TEAM CRATE error: " .. tostring(errCC)) end
        T.stepName = "T.streamStations"
        pcall(T.streamStations)
        T.stepName = "T.goHome"
        local okH, errH = pcall(T.goHome)
        if not okH then note("TEAM HOME error: " .. tostring(errH)) end
        T.stepName = "freeAutoRoll"
        pcall(freeAutoRoll)
        T.stepName = "T.arUnstick"
        pcall(T.arUnstick)
      end
      T.stepName = "T.housekeep"
      pcall(T.housekeep)
      T.stepName = "T.elfTick"
      local okE, errE = pcall(T.elfTick)
      if not okE then note("TEAM ELF error: " .. tostring(errE)) end
      pcall(T.elfHooks)
      pcall(T.campHooks)
      T.stepName = "T.campTravel"
      local okCT, errCT = pcall(T.campTravel)
      if not okCT then note("TEAM CAMPFIRE error: " .. tostring(errCT)) end
      T.stepName = "T.islandsTick"
      local okIs, errIs = pcall(T.islandsTick)
      if not okIs then note("TEAM ISLANDS error: " .. tostring(errIs)) end
      pcall(T.gateTick)
      T.stepName = "T.fpsTick"
      pcall(T.fpsTick)
      T.stepName = "T.ghostTick"
      pcall(T.ghostTick)
      T.stepName = "T.giftHooks"
      pcall(T.giftHooks)
      T.stepName = "T.stripTick"
      local okSt, errSt = pcall(T.stripTick)
      if not okSt then note("TEAM STRIP error: " .. tostring(errSt)) end
      T.stepName = "T.promptTick"
      local okPf, errPf = pcall(T.promptTick)
      if not okPf then note("TEAM PROMPT LEAK error: " .. tostring(errPf)) end
      T.stepName = "T.hudTick"
      pcall(T.hudTick)
      pcall(T.callHooks)
      T.stepName = "T.callTick"
      local okCa, errCa = pcall(T.callTick)
      if not okCa then note("TEAM CALLS error: " .. tostring(errCa)) end
      T.stepName = "T.snowTick"
      pcall(T.goldTick)
      local okSn, errSn = pcall(T.snowTick)
      if not okSn then note("TEAM SNOWFLAKES error: " .. tostring(errSn)) end
      if not T.campFirst then
        T.stepName = "T.wrapTick"
        local okW, errW = pcall(T.wrapTick)
        if not okW then note("TEAM WRAP error: " .. tostring(errW)) end
      end
      T.stepName = "T.boostTick"
      local okBo, errBo = pcall(T.boostTick)
      if not okBo then note("TEAM BOOST error: " .. tostring(errBo)) end
      T.stepName = "T.x11Tick"
      local okX, errX = pcall(T.x11Tick)
      if not okX then note("TEAM XMAS error: " .. tostring(errX)) end
      T.stepName = "T.adventTick"
      local okA, errA = pcall(T.adventTick)
      if not okA then note("TEAM ADVENT error: " .. tostring(errA)) end
      T.stepName = "T.sellTick"
      local okSell, errSell = pcall(T.sellTick)
      if not okSell then note("TEAM PETS sell error: " .. tostring(errSell)) end
      T.stepName = "T.exoPurge"
      local okPu, errPu = pcall(T.exoPurge)
      if not okPu then note("TEAM PETS exotic removal error: " .. tostring(errPu)) end
      local okG, didG = true, false
      if T.campFirst then didG = true end -- (v59: passing, guild quests and own rolls wait for the campfire)
      if ok and T.role == "main" and not T.tr.active and not T.campFirst then
        T.stepName = "T.heldUnstick(main)"
        local okHM, errHM = pcall(T.heldUnstick)
        if not okHM then note("TEAM HELD error: " .. tostring(errHM)) end
        T.stepName = "T.padFlow(main)"
        local okPM, errPM = pcall(T.padFlow)
        if not okPM then note("TEAM PAD error: " .. tostring(errPM)) end
      end
      if ok and T.role == "alt" and not T.tr.active and not didG then
        T.stepName = "T.askTick"
        local okK, didK = pcall(T.askTick) -- (v60: an ask for the best butter before passing it on)
        if not okK then note("TEAM ASK error: " .. tostring(didK)) elseif didK then didG = true end
      end
      if ok and T.role == "alt" and not T.tr.active and not didG then
        T.stepName = "T.questSlots"
        local okQ, didQ = pcall(T.questSlots)
        if not okQ then note("TEAM QUEST error: " .. tostring(didQ)) elseif didQ then didG = true end
      end
      if ok and T.role == "alt" and not T.tr.active and not didG then
        T.stepName = "T.heldUnstick"
        local okHU, didHU = pcall(T.heldUnstick)
        if not okHU then note("TEAM HELD error: " .. tostring(didHU)) end
        T.stepName = "T.padFlow"
        local okPF, didPF = pcall(T.padFlow)
        if not okPF then note("TEAM PAD error: " .. tostring(didPF)) end
        T.stepName = "bestPass"
        local okB, didB = pcall(bestPass)
        if not okB then note("TEAM PASS error: " .. tostring(didB)) elseif didB then didG = true end
      end
      if ok and T.role == "alt" and not T.tr.active and not didG then
        T.stepName = "guildTick"
        okG, didG = pcall(guildTick)
        if not okG then note("TEAM GUILD error: " .. tostring(didG)) didG = false end
      end
      if ok and T.role == "alt" and not T.tr.active and not didG then
        T.stepName = "cascadeTick"
        local okC, errC = pcall(cascadeTick)
        if not okC then note("TEAM GIVE error: " .. tostring(errC)) end
        if okC and not errC then
          T.stepName = "selfRoll"
          local okS, errS = pcall(selfRoll)
          if not okS then note("TEAM ROLL error: " .. tostring(errS)) end
        end
      end
      if not ok then note("TEAM error: " .. tostring(err)) end
      T.stepName = "T.runGuard"
      pcall(T.runGuard)
      T.stepName = "writeMe"
      local okW, errW = pcall(writeMe)
      if not okW and T.lastWriteErr ~= tostring(errW) then T.lastWriteErr = tostring(errW) note("TEAM status write error: " .. T.lastWriteErr) end
      local U = SAB.U
      if U and U.alt and (U.alt.Visible or not T.ui.built) then pcall(T.paint) end
    end
    T.tickAt, T.stepName = os.clock(), "wait"
    task.wait(T.role == "main" and 4 or 6)
  end
end)
return T
