--id:1795688709635
--to:all
local R = game:GetService("ReplicatedStorage").Remotes.ClanRequest
local ok, v = pcall(R.InvokeServer, R, "state")
local t = v.data.tasks
print("bonus", t.bonus, "done", t.done, "bonusPoints", t.bonusPoints)
for _, x in ipairs(t.list) do print(("  %s kind=%s %s/%s done=%s claimed=%s pts=%s | %s"):format(x.id, x.kind, tostring(x.progress), tostring(x.goal), tostring(x.done), tostring(x.claimed), tostring(x.points), x.desc)) end
local ks = {} for k in pairs(t) do ks[#ks+1] = k end print("task keys", table.concat(ks, ","))
