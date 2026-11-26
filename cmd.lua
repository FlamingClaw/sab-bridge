--id:1795690699300
--to:o_oFlame3
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local st = RS.Remotes.ThanksgivingAction:InvokeServer("state")
local T = getgenv().SAB_TEAM
print(B.me, "rank", st.rank, "| ready", LP:GetAttribute("ThanksgivingReady"), "| claimed free[19]", st.claimed and st.claimed.free and st.claimed.free[19], "free[20]", st.claimed and st.claimed.free and st.claimed.free[20], "| holding", LP:GetAttribute("SquishyEquipped"))
for _, l in ipairs(T.log) do if l:find("claim") or l:find("Pecan") or l:find("rank") then print("  ", l) end end
local L = getgenv().SAB.logAll
for _, l in ipairs(L) do local t = typeof(l) == "table" and (l.t or "") or tostring(l) if t:find("Pecan") or t:find("PecanPie") then print("  CHURN:", t) end end
local R = RS.Remotes.EditStack
local ok, s = pcall(R.InvokeServer, R, "State", nil)
local found = {}
local function walk(t, path, depth) if depth > 6 or type(t) ~= "table" then return end for k, v in pairs(t) do if type(v) == "table" then if v.name == "PecanPieButter" then found[#found+1] = path .. "/" .. tostring(k) end walk(v, path .. "/" .. tostring(k), depth + 1) end end end
if ok then walk(s, "state", 0) end
print("Pecan Pie in EditStack state at:", #found > 0 and table.concat(found, ", ") or "nowhere")
