--id:1795284616622
local B = ...
local RS = game.ReplicatedStorage
local LP = game.Players.LocalPlayer
local ev = {}
local function E(s) ev[#ev + 1] = os.date("!%H:%M:%S", math.floor(workspace:GetServerTimeNow()) - 6 * 3600) .. " " .. s if #ev > 300 then table.remove(ev, 1) end end
local function short(v, d) local ok, s = pcall(B.ser, v, d or 2, 30) s = ok and s or tostring(v) return (s:gsub("%s+", " ")):sub(1, 300) end
local R = RS.Remotes
local conns = {}
local function on(n, f) local r = R:FindFirstChild(n) if r and r:IsA("RemoteEvent") then conns[#conns + 1] = r.OnClientEvent:Connect(function(...) pcall(f, ...) end) end end
on("AdminShow", function(kind, name, d)
  if kind == "Effect" and (name == "ShowerTaken" or name == "GoalPoint") then return end
  if kind == "Effect" and name == "Shower" and type(d) == "table" then
    local t = {} for _, p in pairs(d.Pieces or {}) do t[#t + 1] = tostring(p.Butter) .. "[" .. tostring(p.Rarity) .. "]" end
    E("SHOWER drop: " .. table.concat(t, ", ")) return end
  E("ADMIN " .. tostring(kind) .. " " .. tostring(name) .. " " .. short(d))
end)
on("NewSquishyDiscovered", function(n, g) E("DISCOVERED " .. tostring(n) .. " " .. tostring(g)) end)
on("IndexRowComplete", function(r) E("INDEX ROW " .. tostring(r)) end)
getgenv().SABMON = getgenv().SABMON or {}
local me = {} getgenv().SABMON.cur = me
local lastPhase, lastBest, lastAttrs = nil, nil, {}
task.spawn(function()
  local n = 0
  while getgenv().SABMON.cur == me do
    n = n + 1
    local SAB = getgenv().SAB
    local L = {}
    local okS, st = pcall(function() return require(RS.AdminAbuseClient):GetState() end)
    local ph = okS and st and (tostring(st.Phase) .. " starts " .. tostring(st.StartsAt) .. " ends " .. tostring(st.EndsAt)) or "?"
    if ph ~= lastPhase then E("PHASE " .. ph) lastPhase = ph end
    local f = RS:FindFirstChild("AdminShow")
    if f then for k, v in pairs(f:GetAttributes()) do if lastAttrs[k] ~= v then E("ATTR " .. k .. "=" .. tostring(v)) lastAttrs[k] = v end end end
    for k, v in pairs(workspace:GetAttributes()) do if lastAttrs["ws" .. k] ~= v then E("WS " .. k .. "=" .. tostring(v)) lastAttrs["ws" .. k] = v end end
    if SAB then
      local b = SAB.IX.order[1] and SAB.IX.order[1].k
      if b ~= lastBest then E("BEST BUTTER NOW " .. tostring(b)) lastBest = b end
      local free = 0
      pcall(function() for _, s2 in ipairs(SAB.S.plot.WaxStations:GetChildren()) do local pp = s2:FindFirstChild("SquishyPlaceHolder") pp = pp and pp:FindFirstChild("PlacePrompt") if pp and pp.Enabled then free = free + 1 end end end)
      L[#L + 1] = ("tick %d | running %s | free stations %d | team %s | fps %d mem %d"):format(n, tostring(SAB.S.running), free, tostring(LP:GetAttribute("PetTeam") or SAB.TM.cur or "?"), math.floor(SAB.PF.fps or 0), math.floor(SAB.PF.mem or 0))
      L[#L + 1] = "status: " .. tostring(SAB.S.reason)
      L[#L + 1] = "ix: " .. tostring(SAB.IX.msg) .. " | shower got " .. SAB.SH.got .. " miss " .. SAB.SH.miss
      L[#L + 1] = "rules: " .. tostring(LP:GetAttribute("AutoRollRules")) .. " | AR " .. tostring(SAB.AR.isOn())
      L[#L + 1] = "cash: " .. tostring(LP:GetAttribute("BoardValueMoney") or "?") .. " | waxes: " .. #SAB.TM.waxes()
      L[#L + 1] = "--- farm log ---"
      for i = math.max(1, #SAB.logAll - 25), #SAB.logAll do L[#L + 1] = SAB.logAll[i] end
    else L[#L + 1] = "FARM NOT LOADED" end
    L[#L + 1] = "--- events ---"
    for i = math.max(1, #ev - 60), #ev do L[#L + 1] = ev[i] end
    L[#L + 1] = "posted " .. workspace:GetServerTimeNow()
    pcall(B.post, "mon", table.concat(L, "\n"))
    task.wait(25)
  end
  for _, c in ipairs(conns) do c:Disconnect() end
end)
print("monitor started")
