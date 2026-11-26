--id:1795688654474
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
for _, r in ipairs(RS:GetDescendants()) do local n = r.Name:lower() if n:find("guild") then print(r.ClassName, r:GetFullName()) end end
local G = require(RS.Modules.GuildExtras)
local ks = {} for k in pairs(G) do ks[#ks+1] = k end table.sort(ks) print("GuildExtras keys:", table.concat(ks, ", "))
for _, k in ipairs({ "quests", "quest", "weekly", "tasks", "goals" }) do if G[k] then print(k, B.ser(G[k], 4, 80)) end end
-- try the guild state
local gr = RS.Remotes:FindFirstChild("GuildAction") or RS.Remotes:FindFirstChild("Guild")
if gr and gr:IsA("RemoteFunction") then
  for _, a in ipairs({ "state", "quests", "mine" }) do local ok, v = pcall(gr.InvokeServer, gr, a) print("GuildAction", a, ok, ok and B.ser(v, 4, 60):sub(1, 1500) or v) end
end
