--id:1796491249059
--to:o_oFlame3
local G = getgenv()
local LS = game:GetService("LogService")
local function count(sec)
  local n = 0
  local c = LS.MessageOut:Connect(function(m) if tostring(m):find("stack overflow") then n = n + 1 end end)
  task.wait(sec) c:Disconnect() return n
end
local before = count(10)
if G.SAB_TEAM and G.SAB_TEAM.stop then pcall(G.SAB_TEAM.stop) end
if type(G.SAB_KILL) == "function" then pcall(G.SAB_KILL) end
task.wait(2)
local after = count(20)
print(B.me, "overflow msgs 10 s before:", before, "| 20 s after CHURN + team stopped:", after)
