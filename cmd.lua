--id:1796491512355
--to:o_oFlame3
local LS = game:GetService("LogService")
local function count(sec)
  local n = 0
  local c = LS.MessageOut:Connect(function(m) if tostring(m):find("stack overflow") then n = n + 1 end end)
  task.wait(sec) c:Disconnect() return n
end
local G = getgenv()
local SAB, T = G.SAB, G.SAB_TEAM
print(B.me, "overflow msgs in 20 s:", count(20), "| NC", type(G.SAB_NC), G.SAB_NC and type(G.SAB_NC.h) or "", "| running", tostring(SAB and SAB.S.running), tostring(SAB and SAB.S.reason):sub(1, 60), "| team v" .. tostring(T and T.version), "| robux blocked", tostring(G.SAB_NOROBUX and G.SAB_NOROBUX.n))
