--id:1797241699024
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local function get()
  local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
  local d = ok and type(s) == "table" and (s.data or s) or {}
  return d
end
local d1 = get()
local a = {}
for _, r in ipairs(d1.gw.derby.standings) do a[r.id] = r.s end
local s1 = d1.gw.derby.score
task.wait(180)
local d2 = get()
local o = {}
for i, r in ipairs(d2.gw.derby.standings) do o[#o+1] = i .. ". " .. tostring(r.nm) .. " " .. r.s .. " +" .. (r.s - (a[r.id] or r.s)) .. " lv" .. tostring(r.lv) .. " co" .. tostring(r.co) end
local c = d2.clan or {}
print(B.me, "my guild", tostring(c.name or c.nm), "score", d2.gw.derby.score, "+" .. (d2.gw.derby.score - s1), "in 180s | up", d2.gw.derby.up, "down", d2.gw.derby.down, "now", os.time(), "\n" .. table.concat(o, "\n"))
