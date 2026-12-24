--id:1798117874680
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
-- read-only: swaps my first recorder for a finer one (ends by itself after 80 min)
local G = getgenv()
local SAB, T = G.SAB, G.SAB_TEAM
local S, TM, EV, IX, CFG = SAB.S, SAB.TM, SAB.EV, SAB.IX, SAB.CFG
local plr = game.Players.LocalPlayer
local old = G.LOGREV
local inc0 = {}
if old then for k, e in pairs(old.inc) do inc0[#inc0 + 1] = ("%s n=%d avg=%.4g"):format(k, e.n, e.s / math.max(1, e.n)) end pcall(old.stop) end
local W = { t0 = tick(), ev = {}, H = {}, B = {}, team = {}, inc = {}, dt = { n = 0, s = 0, hi = 0 }, stp = {}, alive = true, lost = {}, tg = 0, hold = 0, padWait = 0, seat = 0, seq0 = EV.seq }
G.LOGREV = W
local function add(k, v) if #W.ev < 2500 then W.ev[#W.ev + 1] = { math.floor((tick() - W.t0) * 100) / 100, k, v } end end
local function hist(name, v) local t = W.H[name] or { n = 0, s = 0, hi = 0 } W.H[name] = t t.n = t.n + 1 t.s = t.s + v if v > t.hi then t.hi = v end local b = math.min(60, math.floor(v * 10)) t[b] = (t[b] or 0) + 1 end
local last, fr, lv = {}, 0, (SAB.QX.lever())
local seq, rollAt, enAt, lastPull = EV.seq, nil, nil, T.dp and T.dp.lastAt
local pressAt, wantName, wantBought, bkey, bAt, padSeen, evSeen, enSeen
local function ch(k, v) if last[k] ~= v then last[k] = v add(k, v) end end
local function isT(n) local k = tostring(n):lower():gsub("[^%w]", ""):gsub("butter$", "") return IX.want(k) end
local c2 if lv then c2 = lv:GetPropertyChangedSignal("Enabled"):Connect(function() if lv.Enabled then enAt = os.clock() if pressAt and not enSeen then enSeen = true hist("press>lever on", enAt - pressAt) end end end) end
local main = T.role == "main"
local c1 = game:GetService("RunService").Heartbeat:Connect(function(dt)
  if not W.alive then return end
  fr = fr + 1
  local t, cur = os.clock(), TM.cur or "?"
  W.dt.n = W.dt.n + 1 W.dt.s = W.dt.s + dt if dt > W.dt.hi then W.dt.hi = dt end
  W.team[cur] = (W.team[cur] or 0) + dt
  local rs = tostring(S.reason)
  if rs:find("campfire", 1, true) and not S.busy then W.seat = W.seat + dt end
  if rs:find("^holding") and rs:find("glaze team is on", 1, true) then W.hold = W.hold + dt end
  ch("cur", cur) ch("gf", TM.glazeFor and TM.glazeFor.st.Name or "") ch("run", S.running)
  if main then ch("busy", S.busy and S.busyText or "") ch("held", plr:GetAttribute("SquishyEquipped") or "") ch("aro", plr:GetAttribute("AutoRollOn")) end
  local b = S.busy and S.busyText or nil
  if b ~= bkey then if bkey then hist("job " .. bkey, t - bAt) end bkey, bAt = b, t end
  if EV.seq ~= seq then
    seq = EV.seq
    if wantName and S.bought == wantBought then W.lost[#W.lost + 1] = wantName .. "@" .. os.date("%H:%M:%S") end
    wantName = nil
    if rollAt then hist("roll gap " .. cur, t - rollAt) end
    rollAt = t
    if pressAt and not evSeen then evSeen = true hist("press>roll event", t - pressAt) end
    if EV.name and isT(EV.name) then W.tg = W.tg + 1 wantName, wantBought = EV.name, S.bought add("ROLLBEST", EV.name) end
  end
  local lp = T.dp and T.dp.lastAt
  if lp and lp ~= lastPull then
    if lastPull then hist("pull cycle", lp - lastPull) end lastPull = lp
    if enAt then hist("lever on>pull", lp - enAt) enAt = nil end
    pressAt, padSeen, evSeen, enSeen = lp, false, false, false
  end
  if pressAt and evSeen and not padSeen and EV.name then local h = S.plot and S.plot:FindFirstChild("RolledSquishy") if h and h:FindFirstChild(EV.name) then padSeen = true hist("press>pad", t - pressAt) end end
  if fr % 4 == 0 then
    local ws = S.plot and S.plot:FindFirstChild("WaxStations")
    for _, st in ipairs(ws and ws:GetChildren() or {}) do
      local id = st:GetAttribute("HasSquishy") and st:GetAttribute("PourId") or nil
      local o = W.stp[st.Name]
      if o ~= id then if o then add("FIN", st.Name .. " worn=" .. tostring(TM.current(nil, CFG.TeamGlaze)) .. " gf=" .. (TM.glazeFor and TM.glazeFor.st.Name or "-")) end W.stp[st.Name] = id or false end
    end
  end
  if fr % 75 == 0 then local i = tonumber(plr:GetAttribute("IncomePerSecond")) local k = cur .. (plr:GetAttribute("CampfireBoost") and " fire" or "") local e = W.inc[k] or { n = 0, s = 0 } W.inc[k] = e if i then e.n = e.n + 1 e.s = e.s + i e.last = i end end
end)
W.stop = function() W.alive = false pcall(function() c1:Disconnect() end) if c2 then pcall(function() c2:Disconnect() end) end end
task.delay(80 * 60, function() W.stop() end)
print(B.me, "old inc:", table.concat(inc0, " ; "), "| bought", S.bought, "placed", S.placed, "asked", T.dp and T.dp.asked, "stations", plr:GetAttribute("WaxStations"), "rollspeed", plr:GetAttribute("PetRollSpeed"), "luck", plr:GetAttribute("PetLuck"), "fire", tostring(plr:GetAttribute("CampfireBoost")))
