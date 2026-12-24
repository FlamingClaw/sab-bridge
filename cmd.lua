--id:1798117274109
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
-- read-only: state, leaks after the reload, and a self-ending passive recorder (15 reads a frame, no writes to the farm)
local G = getgenv()
local SAB, T = G.SAB, G.SAB_TEAM
local S, CFG, TM, PF, HX, IX, QX, FU, PX, EV = SAB.S, SAB.CFG, SAB.TM, SAB.PF, SAB.HX, SAB.IX, SAB.QX, SAB.FU, SAB.PX, SAB.EV
local plr = game.Players.LocalPlayer
local RunS = game:GetService("RunService")
local L = {}
local function p(...) local t = { ... } for i = 1, #t do t[i] = tostring(t[i]) end L[#L + 1] = table.concat(t, " ") end
local function cnt(t) local n = 0 for _ in pairs(t or {}) do n = n + 1 end return n end
p("up_min", math.floor((tick() - S.boot) / 60), "T", T.version, "running", S.running, "reason", S.reason, "busy", S.busy, S.busyText)
p("bought", S.bought, "placed", S.placed, "sold", S.sold, "rolls", S.rolls, "collected", S.collected, "placeFails", S.placeFails, "cap", S.capHit, "rg.n", T.rg and T.rg.n, "helps", HX.n, HX.waits, "crates", S.crates)
p("NC", G.SAB_NC ~= nil, "NR.on", G.SAB_NOROBUX and G.SAB_NOROBUX.on, G.SAB_NOROBUX and G.SAB_NOROBUX.n, G.SAB_NOROBUX and G.SAB_NOROBUX.err)
p("fps", math.floor(PF.fps * 10) / 10, "mem", math.floor(PF.mem), "luaKB", math.floor(gcinfo()))
p("tops tc", PF.tc ~= nil, "old", PF.tc and PF.tc.old ~= nil, "topsTryAgo", PF.topsTry and math.floor(tick() - PF.topsTry))
p("sizes bb", cnt(PF.bb), "fx", cnt(PF.fx), "quiet", cnt(PF.quiet), "unseen", cnt(PF.unseen), "lit", cnt(PF.lit), "reel", cnt(PF.reel), "calmed", #PF.calmed, "queue", PF.queue and #PF.queue, "hideQ", #PF.hideQ, "dropped", PF.dropped, "dropQ", #PF.dropQ)
p("later", cnt(TM.later), "done", cnt(TM.done), "hxskip", cnt(HX.skip), "tries", cnt(HX.tries), "rsCache", cnt(FU.rsCache), "logAll", #SAB.logAll)
local tn = {} for _, k in ipairs({ "TeamNormal", "TeamFull", "TeamGlaze", "TeamWax", "GlazeLead", "Every", "Quests", "Help", "Collect", "Lite", "Calm", "HideBases", "HideMine", "NoRender", "FpsCap", "AutoRoll", "NoWax", "AutoFuse", "AutoBuild", "Teams", "PetBuy", "PetWish", "MemLimit", "Best", "AutoIndex", "Campfire", "BestCrate", "Crates", "HideHud", "FarmSpeed" }) do tn[#tn + 1] = k .. "=" .. tostring(CFG[k]) end
p(table.concat(tn, " "))
p("TM cur", TM.cur, "want", TM.want, "switches", TM.switches, "finished", TM.finished, "glazed", TM.glazed, "msg", TM.msg)
do local t0 = os.clock() local l for _ = 1, 20 do l = TM.waxes() end local dt = (os.clock() - t0) / 20 * 1e6
  local now = workspace:GetServerTimeNow() local o = {}
  for i = 1, #l do o[#o + 1] = l[i].st.Name .. ":" .. math.floor(l[i].ends - now) .. (l[i].sure and "" or "?") .. (l[i].long and "L" or "s") .. l[i].helps .. ":" .. l[i].name:sub(1, 9) end
  p("waxes us", math.floor(dt), "n", #l, table.concat(o, " ")) end
pcall(function() local r = TM.speedRatio(CFG.TeamGlaze) p("ratio now->glaze", r[1], r[2]) end)
pcall(function() -- what each saved team is worth by the game's own caps
  local list, d = TM.teams()
  for _, nm in ipairs({ CFG.TeamNormal, CFG.TeamFull, CFG.TeamGlaze, CFG.TeamWax }) do
    for _, t in ipairs(list) do if t.name == nm then
      local pets, names = {}, {}
      for _, id in ipairs(t.pets) do for _, x in ipairs(d.pets) do if tostring(x.id) == tostring(id) then pets[#pets + 1] = x names[#names + 1] = (x.variant or "") .. x.name end end end
      local s, soc = FU.stats(pets) local k = {}
      for a, b in pairs(s) do k[#k + 1] = a .. "=" .. math.floor(b * 1000) / 1000 end for a, b in pairs(soc) do k[#k + 1] = a .. "=" .. b end
      p("TEAM", nm, table.concat(names, ","), "|", table.concat(k, " ")) break end end
  end end)
-- connections: every farm / team / unknown function on the shared signals, by source and line; a line seen twice = two copies alive
pcall(function()
  local kc for _, u in ipairs(debug.getupvalues(G.SAB_KILL)) do if type(u) == "table" and typeof(u[1]) == "RBXScriptConnection" then kc = u end end
  local on = 0 for _, c in ipairs(kc or {}) do if c.Connected then on = on + 1 end end
  p("conns", kc and #kc, "connected", on) end)
local R = game.ReplicatedStorage.Remotes
local sig = { HB = RunS.Heartbeat, RS = RunS.RenderStepped, ST = RunS.Stepped, WSDA = workspace.DescendantAdded, PLDA = workspace.Plots.DescendantAdded, IDL = plr.Idled,
  EQ = plr:GetAttributeChangedSignal("SquishyEquipped"), ROLL = R.SquishyRollAnimation.OnClientEvent, CR = R.CrateUpdate.OnClientEvent, ADM = R.AdminShow.OnClientEvent, CLAN = R.ClanEvent.OnClientEvent,
  UIC = game:GetService("UserInputService").InputChanged, ARO = plr:GetAttributeChangedSignal("AutoRollOn") }
for n, sg in pairs(sig) do
  local ok, cs = pcall(getconnections, sg)
  local by, tot = {}, 0
  for _, c in ipairs(ok and cs or {}) do
    tot = tot + 1
    pcall(function()
      local f = c.Function if not f then return end
      local s, l = debug.info(f, "sl") s = tostring(s)
      if not s:find("LocalScript", 1, true) and not s:find("CoreGui", 1, true) and not s:find("PlayerScripts", 1, true) and not s:find("CorePackages", 1, true) then
        local alive = "" for _, u in ipairs(debug.getupvalues(f)) do if type(u) == "table" and rawget(u, "boot") and rawget(u, "alive") ~= nil then alive = u == S and "NOW" or "OLD" end end
        local k = s:sub(-24):gsub("%s", " ") .. ":" .. l .. alive .. (c.Enabled == false and "off" or "") by[k] = (by[k] or 0) + 1 end end)
  end
  local o = {} for k, v in pairs(by) do o[#o + 1] = k .. "x" .. v end table.sort(o)
  p("SIG", n, tot, table.concat(o, " ; "))
end
-- the recorder: ends by itself after 95 min, read and removed by a later probe
if G.LOGREV and G.LOGREV.stop then pcall(G.LOGREV.stop) end
local W = { t0 = tick(), ev = {}, gaps = {}, cyc = {}, inc = {}, roll = {}, dt = { n = 0, s = 0, hi = 0 }, stp = {}, alive = true }
G.LOGREV = W
local function add(k, v) if #W.ev < 2500 then W.ev[#W.ev + 1] = { math.floor((tick() - W.t0) * 1000) / 1000, k, v } end end
local last, fr, enAt, lastPull = {}, 0, nil, T.dp and T.dp.lastAt
local seq, rollAt = EV.seq, nil
local hist = function(t, v) t.n = (t.n or 0) + 1 t.s = (t.s or 0) + v t.hi = math.max(t.hi or 0, v) local b = math.floor(v * 10) b = b > 60 and 60 or b t[b] = (t[b] or 0) + 1 end
local lv = SAB.QX.lever()
local function ch(k, v) if last[k] ~= v then last[k] = v add(k, v) end end
local c2
if lv then c2 = lv:GetPropertyChangedSignal("Enabled"):Connect(function() if lv.Enabled then enAt = os.clock() end end) end
local c1 = RunS.Heartbeat:Connect(function(dt)
  if not W.alive then return end
  fr = fr + 1
  W.dt.n = W.dt.n + 1 W.dt.s = W.dt.s + dt W.dt.hi = math.max(W.dt.hi, dt)
  if not T.derbyPullOn or T.role == "main" then ch("busy", S.busy and S.busyText or "") ch("held", plr:GetAttribute("SquishyEquipped") or "") end
  if T.role ~= "main" and (S.busyText ~= last.b2) then last.b2 = S.busyText if S.busyText ~= "pulling the lever for a quest..." and S.busyText ~= "" then add("busy", S.busyText) end end
  ch("cur", TM.cur) ch("gf", TM.glazeFor and TM.glazeFor.st.Name or "") ch("run", S.running)
  ch("bought", S.bought) ch("placed", S.placed)
  if T.role == "main" then ch("aro", plr:GetAttribute("AutoRollOn")) end
  if EV.seq ~= seq then seq = EV.seq local t = os.clock() if rollAt then hist(W.roll, t - rollAt) end rollAt = t if T.role == "main" and EV.name and IX.best[(EV.name:lower():gsub("[^%w]", ""):gsub("butter$", ""))] then add("ROLLBEST", EV.name) end end
  local lp = T.dp and T.dp.lastAt
  if lp and lp ~= lastPull then if lastPull then hist(W.cyc, lp - lastPull) end lastPull = lp if enAt then hist(W.gaps, lp - enAt) enAt = nil end end
  if fr % 4 == 0 then
    local ws = S.plot and S.plot:FindFirstChild("WaxStations")
    for _, st in ipairs(ws and ws:GetChildren() or {}) do
      local id = st:GetAttribute("HasSquishy") and st:GetAttribute("PourId") or nil
      local o = W.stp[st.Name]
      if o ~= id then if o ~= nil and o ~= false then add("FIN", st.Name .. " cur=" .. tostring(TM.cur) .. " worn=" .. tostring(TM.current(nil, CFG.TeamGlaze)) .. " gf=" .. (TM.glazeFor and TM.glazeFor.st.Name or "-")) end W.stp[st.Name] = id or false end
    end
  end
  if fr % 75 == 0 then local i = tonumber(plr:GetAttribute("IncomePerSecond")) local e = W.inc[TM.cur or "?"] or { n = 0, s = 0 } W.inc[TM.cur or "?"] = e if i then e.n = e.n + 1 e.s = e.s + i e.last = i end end
end)
W.stop = function() W.alive = false pcall(function() c1:Disconnect() end) if c2 then pcall(function() c2:Disconnect() end) end end
task.delay(95 * 60, function() W.stop() end)
p("recorder on")
B.post("log", table.concat(SAB.logAll, "\n"))
print(B.me .. "\n" .. table.concat(L, "\n"))
