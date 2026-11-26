--id:1795713128224
--to:FlamedYou2
local LP = game:GetService("Players").LocalPlayer
local acts = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, c = pcall(decompile, s)
    if ok and c and tostring(c):find("ClanRequest") then
      for a in tostring(c):gmatch('%(%s*"([%a_]+)"') do acts[a] = (acts[a] or "") .. "" end
      for line in tostring(c):gmatch("[^\n]+") do
        if line:find("ClanRequest") or line:find('"claim') then acts["LINE " .. s.Name .. ": " .. line:gsub("^%s+", ""):sub(1, 140)] = "" end
      end
    end
  end
end
local t = {} for k in pairs(acts) do t[#t+1] = k end table.sort(t)
B.post("clanacts", table.concat(t, "\n"))
local R = game:GetService("ReplicatedStorage").Remotes.ClanRequest
local ok, v = pcall(R.InvokeServer, R, "state")
local d = ok and v and v.data or {}
local ks = {} for k in pairs(d) do ks[#ks+1] = k end table.sort(ks)
print(B.me, "in guild:", d.name or d.clanName or d.id or "?", "| keys:", table.concat(ks, ","))
local t2 = d.tasks
if t2 then for _, x in ipairs(t2.list or {}) do print(("  task %s %s %d/%d done=%s"):format(x.id, x.kind, x.progress or 0, x.goal or 0, tostring(x.done))) end print("  bonus", t2.bonus, "done", t2.done) end
