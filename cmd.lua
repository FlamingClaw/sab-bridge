--id:1798203699329
--to:all
local G=getgenv() local RT=G.SAB_TEAM local LP=game.Players.LocalPlayer local RS=game.ReplicatedStorage local Players=game.Players
local __nowrite=function() end
local T=setmetatable({ui={},ev=nil},{__index=RT})
local note=function() end
local fmtNum=RT.fmtNum
local function isLimited(n) return false end
local function freeStations() local ws=G.SAB.S.plot and G.SAB.S.plot:FindFirstChild("WaxStations") local b=0 for _,s in ipairs(ws and ws:GetChildren() or {}) do if s:GetAttribute("HasSquishy") then b=b+1 end end return math.max(0,(tonumber(LP:GetAttribute("WaxStations")) or 0)-b) end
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
      pcall(__nowrite, path, table.concat(all, "\n", #all - 2015, #all) .. "\n")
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
  if type(__nowrite) == "function" and pcall(__nowrite, path, line) then H.saved = true
  else local ok, body = pcall(readfile, path) pcall(__nowrite, path, (ok and body or "") .. line) end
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
    local id = W.CycleOrder[(hour - math.floor(W.RotateFrom / 3600)) % #W.CycleOrder + 1]
    for _, w in ipairs(W.Weathers or {}) do if w.Id == id then what = (" + %s (%s)"):format(tostring(w.Name), tostring(w.Effect)) end end
  end
  add(hour * 3600, "campfire" .. what)
  add((math.floor(now / 86400) + 1) * 86400, "daily reset")
  table.sort(L, function(a, b) if a.t ~= b.t then return a.t < b.t end return a.text < b.text end)
  return L
end
function T.span(s) -- 754 -> "12m"
  s = math.max(0, math.floor(s))
  if s >= 172800 then return ("%dd%dh"):format(s // 86400, s % 86400 // 3600) end
  if s >= 3600 then return ("%dh%02d"):format(s // 3600, s % 3600 // 60) end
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
  T.ui.mcDay = U.line(m, C.info)
end
function T.missionPaint(U, C)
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
  pcall(__nowrite, "SAB/team_health.txt", text)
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


local t0=os.clock() for i=1,20 do T.healthCheck() end local hc=(os.clock()-t0)/20*1000
local body=readfile("SAB/team/"..B.me..".txt") T.mine={} for l in body:gmatch("[^\n]+") do T.mine[#T.mine+1]=l end
T.mine[#T.mine+1]="prob="..table.concat(T.hl.own,"; ")
t0=os.clock() for i=1,10 do RT.peerCache=RT.peerCache T.teamView() end local tv=(os.clock()-t0)/10*1000
print(B.me,"ms healthCheck",("%.2f"):format(hc),"teamView",("%.2f"):format(tv),"own:",table.concat(T.hl.own,"; "),"rolls",G.SAB.S.rolls,"srv",T.hl.srv)
if B.me=="o_oFlame3" then
 t0=os.clock() local tx=T.healthText() print("healthText ms",("%.2f"):format((os.clock()-t0)*1000)) print(tx)
 local W=T.ev.wx local slot=math.floor(workspace:GetServerTimeNow()/3600)
 print("predicted now:",W.CycleOrder[(slot-math.floor(W.RotateFrom/3600))%#W.CycleOrder+1],"| live:",tostring(RS:GetAttribute("CurrentWeather")),tostring(workspace:GetAttribute("CurrentWeather")),tostring(RS:GetAttribute("WeatherCycle")):sub(1,200),"campfire",tostring(workspace:FindFirstChild("NightSeats")~=nil), "now", os.date("%H:%M:%S"))
 print("G.SAB_TEAM untouched:",G.SAB_TEAM==RT,rawget(RT,"healthCheck")==nil)
end
