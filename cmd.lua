--id:1795688683493
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local CC = require(RS.Modules.ClanConfig)
local t = {}
for _, j in pairs(CC.tasks) do t[#t+1] = ("%s kind=%s goal=%s pts=%s %s"):format(tostring(j.id), tostring(j.kind), tostring(j.goal or j.count), tostring(j.points), tostring(j.text or j.label or "")) end
table.sort(t) print("clan tasks:\n  " .. table.concat(t, "\n  "))
local ks = {} for k in pairs(CC) do ks[#ks+1] = k end table.sort(ks) print("ClanConfig keys:", table.concat(ks, ", "))
local R = RS.Remotes.ClanRequest
for _, a in ipairs({ "state", "mine", "me", "quests", "tasks" }) do
  local ok, v = pcall(R.InvokeServer, R, a)
  if ok and v ~= nil then print("ClanRequest", a, B.ser(v, 4, 50):sub(1, 1800)) end
end
