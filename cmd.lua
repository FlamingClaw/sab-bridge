--id:1794963058311
local B = ...
local RunS = game:GetService("RunService")
local function fps(secs)
  local f, t0 = 0, os.clock()
  local c = RunS.Heartbeat:Connect(function() f = f + 1 end)
  task.wait(secs or 6)
  c:Disconnect()
  return f / (os.clock() - t0)
end
local SAB = getgenv().SAB
local PF = SAB.PF
print(string.format("v25+perf loaded, running=%s", tostring(SAB.S.running)))
local r = {}
r[#r+1] = string.format("normal: %.1f", fps())
PF.lite(true) task.wait(3)
local nb = 0 for _ in pairs(PF.bb) do nb = nb + 1 end
local nf = 0 for _ in pairs(PF.fx) do nf = nf + 1 end
r[#r+1] = string.format("LITE (%d labels, %d effects off): %.1f", nb, nf, fps())
PF.hideHud(true) task.wait(1)
r[#r+1] = string.format("LITE + HUD hidden: %.1f", fps())
PF.render(true)
r[#r+1] = string.format("LITE + HUD + 3D off: %.1f", fps())
PF.render(false) PF.hideHud(false)
r[#r+1] = string.format("LITE only again: %.1f", fps())
PF.lite(false) task.wait(2)
r[#r+1] = string.format("all off: %.1f", fps())
print(table.concat(r, "\n"))
print("mem", PF.mem, "peak", PF.memPeak, "fps counter", PF.fps)
