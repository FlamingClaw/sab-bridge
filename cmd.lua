--id:1798114927613
--to:PINKYSAYSG
local RS = game:GetService("ReplicatedStorage")
local function st() local ok, v = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) return ok and type(v)=="table" and v.data or {} end
local p
for i = 1, 6 do
  local d = st()
  local c = d.clan or {}
  local m = {}
  for _, x in ipairs(d.members or {}) do if x.here then m[#m+1] = ("%s:hg%s,gq%s,s%s"):format(tostring(x.un):sub(1,5), tostring(x.hg), tostring(x.gq), tostring(x.secs)) end end
  print(os.time(), "xp", c.xp, p and ("+" .. (c.xp - p)) or "", "goal", d.goal and d.goal.total, "derby", d.gw and d.gw.derby and d.gw.derby.score, "bar", d.bar, table.concat(m, " "))
  p = c.xp
  if i < 6 then task.wait(20) end
end
