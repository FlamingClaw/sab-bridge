--id:1798114833494
--to:trashgame6o9,o_oFlame3
-- is the bridge's request() really busy on the main thread, or only counted so by the profiler?
local RunS, LP = game:GetService("RunService"), game.Players.LocalPlayer
local lastEv, lastN = os.clock(), "?"
local cs = {}
for _, n in ipairs({ "PreRender", "PreAnimation", "PreSimulation", "PostSimulation", "Heartbeat" }) do cs[#cs + 1] = RunS[n]:Connect(function() lastEv, lastN = os.clock(), n end) end
local SPS = game:GetService("ScriptProfilerService")
local function prof(sec, body)
  local got local c = SPS.OnNewData:Connect(function(_, j) got = got or j end)
  SPS:ClientStart(LP, 1000) local t0 = os.clock() body(sec) local dt = os.clock() - t0
  SPS:ClientStop(LP) SPS:ClientRequestData(LP)
  local t1 = os.clock() while not got and os.clock() - t1 < 8 do task.wait(0.2) end c:Disconnect()
  if not got then return "no data" end
  local D = game:GetService("HttpService"):JSONDecode(got) local L = {}
  for _, f in ipairs(D.Functions) do local s = tostring(f.Source) if s:find("cmd") or (s == "loadstring" and (f.Name == "api" or f.Name == "peers")) then L[#L + 1] = ("%s:%s %s %.1f ms/s"):format(s, tostring(f.Line), tostring(f.Name), f.TotalDuration / 1000 / dt) end end
  return table.concat(L, " | ")
end
local gaps = {}
local function myReq() local r = request({ Url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/loader.lua", Method = "GET" }) local t = os.clock() gaps[#gaps + 1] = ("%s+%.1f"):format(lastN, (t - lastEv) * 1000) return r end
local function myIdle() task.wait(0.13) end
print(B.me, "A 8 requests in 8 s:", prof(8, function(s) for i = 1, 8 do local a = os.clock() pcall(myReq) task.wait(math.max(0, 1 - (os.clock() - a))) end end))
print("  resumed after (event+ms):", table.concat(gaps, " "))
print("  B only waiting 8 s:", prof(8, function() for i = 1, 8 do myIdle() task.wait(0.87) end end))
-- busy part of a frame: PreRender -> Heartbeat end, against the frame length
local tPR, busy, n, tot, lastPR = nil, 0, 0, 0, nil
cs[#cs + 1] = RunS.PreRender:Connect(function() tPR = os.clock() if lastPR then tot = tot + tPR - lastPR end lastPR = tPR end)
cs[#cs + 1] = RunS.Heartbeat:Connect(function() if tPR then task.defer(function() busy = busy + os.clock() - tPR n = n + 1 end) end end)
task.wait(10)
print(("  frame: %.1f ms long, PreRender..Heartbeat %.1f ms (n %d)"):format(tot * 1000 / math.max(n, 1), busy * 1000 / math.max(n, 1), n))
for _, c in ipairs(cs) do c:Disconnect() end
