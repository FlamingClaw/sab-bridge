--id:1796632621586
--to:all
local RS = game:GetService("ReplicatedStorage")
local function mine()
  local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
  local d = ok and type(st) == "table" and (st.data or st) or {}
  return tonumber(((d.gw or {}).derby or {}).mine) or 0
end
local a, t0 = mine(), os.clock()
task.wait(240)
local b, t1 = mine(), os.clock()
print(B.me, a, b, ("%.3f"):format((b - a) / (t1 - t0)))
