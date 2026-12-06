--id:1796522152107
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local o = {} for _, t in ipairs(SAB.FU.dreamTeams or {}) do if (t.team or t.role) == "farm" then o[#o + 1] = table.concat(t.names, ",") end end
local LS = game:GetService("LogService")
local n = 0 local c = LS.MessageOut:Connect(function(m) if tostring(m):find("stack overflow") then n = n + 1 end end) task.wait(5) c:Disconnect()
print(B.me, "CHURN", tostring(SAB.CFG.FarmSpeed ~= nil and "v36" or "old"), "FarmSpeed", tostring(SAB.CFG.FarmSpeed), "team v" .. tostring(T.version), "| farm plan:", table.concat(o, ""), "| overflow", n, "| running", tostring(SAB.S.running))
