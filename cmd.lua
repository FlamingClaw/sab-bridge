--id:1798114493960
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,Trashgame6o9o
local SPS
local ok, e = pcall(function() SPS = game:GetService("ScriptProfilerService") end)
if not ok then print(B.me, "no SPS", e) return end
local St = game:GetService("Stats")
local got, conn
local ok1, e1 = pcall(function() conn = SPS.OnNewData:Connect(function(p, j) got = got or j end) end)
if not ok1 then print(B.me, "OnNewData blocked", e1) return end
local dc = {}
local ok2, e2 = pcall(function() SPS:ClientStart(game.Players.LocalPlayer, 1000) end)
if not ok2 then conn:Disconnect() print(B.me, "ClientStart blocked", e2) return end
local SEC = 20
for i = 1, SEC * 2 do task.wait(0.5) if i % 5 == 0 then dc[#dc + 1] = tostring(St.SceneDrawcallCount) end end
pcall(function() SPS:ClientStop(game.Players.LocalPlayer) end)
local ok3, e3 = pcall(function() SPS:ClientRequestData(game.Players.LocalPlayer) end)
local t0 = os.clock()
while not got and os.clock() - t0 < 8 do task.wait(0.2) end
conn:Disconnect()
print(B.me, "drawcalls", table.concat(dc, ","), "req", tostring(ok3), tostring(e3))
if not got then print("no data") return end
local D = game:GetService("HttpService"):JSONDecode(got)
local L = {}
local tot = 0
for _, f in ipairs(D.Functions or {}) do L[#L + 1] = f end
table.sort(L, function(a, b) return (a.TotalDuration or 0) > (b.TotalDuration or 0) end)
print("ver", D.Version, "functions", #L, "nodes", #(D.Nodes or {}), "json", #got)
for _, c in ipairs(D.Categories or {}) do local n = D.Nodes[c.NodeId] print("CAT", c.Name, n and n.TotalDuration) end
local out = {}
for i = 1, math.min(70, #L) do local f = L[i]
  out[#out + 1] = ("%.2f ms/s  %s:%s %s"):format((f.TotalDuration or 0) / 1000 / SEC, tostring(f.Source):sub(-60), tostring(f.Line), tostring(f.Name))
end
B.post("prof", table.concat(out, "\n"))
print(table.concat(out, "\n", 1, math.min(#out, 40)))
-- by source, self time
local by = {}
for _, n in ipairs(D.Nodes or {}) do
  local id = n.FunctionIds and n.FunctionIds[1]
end
local kids = {}
for i, n in ipairs(D.Nodes or {}) do
  local s = n.TotalDuration or 0
  for _, k in ipairs(n.NodeIds or {}) do local c = D.Nodes[k] if c then s = s - (c.TotalDuration or 0) end end
  n.self = s
  for j, k in ipairs(n.NodeIds or {}) do
    local fid = n.FunctionIds and n.FunctionIds[j]
    local f = fid and D.Functions[fid]
    if f then kids[k] = f end
  end
end
for i, n in ipairs(D.Nodes or {}) do local f = kids[i] if f then local s = tostring(f.Source) by[s] = (by[s] or 0) + (n.self or 0) end end
local S = {} for s, v in pairs(by) do S[#S + 1] = { s, v } tot = tot + v end
table.sort(S, function(a, b) return a[2] > b[2] end)
print(("SELF total %.2f ms/s"):format(tot / 1000 / SEC))
for i = 1, math.min(25, #S) do print(("  %.2f ms/s %s"):format(S[i][2] / 1000 / SEC, S[i][1]:sub(-70))) end
