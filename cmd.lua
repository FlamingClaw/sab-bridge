--id:1796491104322
--to:o_oFlame3
local SAB = getgenv().SAB
local LS = game:GetService("LogService")
local function count(sec)
  local n, other = 0, 0
  local c = LS.MessageOut:Connect(function(m) if tostring(m):find("stack overflow") then n = n + 1 end end)
  task.wait(sec)
  c:Disconnect()
  return n
end
local before = count(20)
local was = SAB.CFG.Calm
pcall(SAB.PF.calm, false)
task.wait(3)
local after = count(40)
print(B.me, "Calm was", tostring(was), "| overflow msgs in 20 s before:", before, "| in 40 s after Calm off:", after, "| running", tostring(SAB.S.running), tostring(SAB.S.reason):sub(1, 60))
