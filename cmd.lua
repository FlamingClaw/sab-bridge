--id:1798152052250
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G = getgenv()
local SAB, T, W = G.SAB, G.SAB_TEAM, G.LOGREV
local out = {}
local function p(...) local t = { ... } for i = 1, #t do t[i] = tostring(t[i]) end out[#out + 1] = table.concat(t, " ") end
p(os.date("%H:%M:%S"), "up", SAB and math.floor((tick() - SAB.S.boot) / 60), "team", T ~= nil, T and T.version, "alive", SAB and SAB.S.alive, SAB and SAB.S.running, "srv", workspace.DistributedGameTime // 60, "min in server")
if W then pcall(W.stop) G.LOGREV = nil p("recorder removed; ran", math.floor(W.dt.s), "s")
  local o = {} for k, v in pairs(W.team or {}) do o[#o + 1] = k .. "=" .. math.floor(v) end p("TEAMTIME", table.concat(o, " "), "seat", W.seat, "hold", W.hold, "targets", W.tg, "lost", table.concat(W.lost or {}, ","))
  for k, e in pairs(W.inc) do p("INC", k, e.n, ("%.4g"):format(e.s / math.max(1, e.n))) end
  for n, t in pairs(W.H or {}) do p("H", n, "n=" .. t.n, ("avg=%.3f"):format(t.s / t.n)) end
  local e2 = {} for _, e in ipairs(W.ev) do e2[#e2 + 1] = ("%.2f\t%s\t%s"):format(e[1], e[2], tostring(e[3])) end
  B.post("ev", table.concat(e2, "\n"))
end
if SAB then local TM = SAB.TM p("fin", TM.finished, "glazed", TM.glazed, "sw", TM.switches, TM.msg, "| lead", SAB.CFG.GlazeLead, "rolls", SAB.S.rolls, "bought", SAB.S.bought, "placed", SAB.S.placed, "fails", SAB.S.placeFails) B.post("log", table.concat(SAB.logAll, "\n")) end
-- bounded walk of what the farm's own globals reach (2.5 ms a frame, 450k objects at most)
local seen, total, tf = {}, 0, os.clock()
local keys = {} for k in pairs(G) do if type(k) == "string" and (type(G[k]) == "table" or type(G[k]) == "function") and (k:find("SAB") or k == "Bridge" or k:find("^B$") or k:find("BRIDGE")) then keys[#keys + 1] = k end end table.sort(keys)
local gmin, gmax, gfirst, gs = 1e12, 0, gcinfo(), {}
local nextG = os.clock()
local function pause() if os.clock() - tf > 0.0025 then task.wait() tf = os.clock() end if os.clock() >= nextG then nextG = os.clock() + 3 local g = gcinfo() gs[#gs + 1] = math.floor(g / 1024) end end
local big = {}
for _, k in ipairs(keys) do
  local n, bytes, sbytes, st = 0, 0, 0, { { G[k], k } }
  while #st > 0 and total < 450000 do
    local it = table.remove(st) local v, path = it[1], it[2]
    local ty = type(v)
    if ty == "table" and not seen[v] then
      seen[v] = true n = n + 1 total = total + 1 local c = 0
      local x, y = next(v)
      while x ~= nil do
        c = c + 1
        if type(x) == "table" or type(x) == "function" then st[#st + 1] = { x, path } end
        if type(y) == "table" or type(y) == "function" then st[#st + 1] = { y, #path < 60 and (path .. "." .. tostring(x):sub(1, 18)) or path } elseif type(y) == "string" then sbytes = sbytes + #y end
        x, y = next(v, x) if c % 200 == 0 then pause() end
      end
      bytes = bytes + 40 + c * 32 if c > 1500 then big[#big + 1] = path .. ":" .. c end
    elseif ty == "function" and not seen[v] then
      seen[v] = true n = n + 1 total = total + 1
      if not iscclosure or not iscclosure(v) then local ok, u = pcall(debug.getupvalues, v) if ok and type(u) == "table" then for i, y in pairs(u) do if type(y) == "table" or type(y) == "function" then st[#st + 1] = { y, path .. "^" .. tostring(i) } elseif type(y) == "string" then sbytes = sbytes + #y end end end end
    end
    if total % 50 == 0 then pause() end
  end
  p("KEY", k, "objects", n, "tableKB", bytes // 1024, "stringKB", sbytes // 1024)
end
seen = nil
p("BIG", table.concat(big, " ; "):sub(1, 900))
while os.clock() - nextG < 0 do task.wait(0.5) end
for _ = 1, 8 do gs[#gs + 1] = math.floor(gcinfo() / 1024) task.wait(2) end
p("GC MB first", gfirst // 1024, "series", table.concat(gs, " "))
print(B.me .. "\n" .. table.concat(out, "\n"))
