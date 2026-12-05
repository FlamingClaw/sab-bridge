--id:1796499545329
--to:all
local RunS = game:GetService("RunService")
local sm = 0
local ok, cs = pcall(getconnections, RunS.RenderStepped)
for _, c in ipairs(ok and cs or {}) do local ok2, sc = pcall(function() return getfenv(c.Function).script end) if ok2 and sc and sc.Name == "StateManager" then sm = sm + 1 end end
print(B.me, "StateManager RenderStepped conns", sm, "of", #(ok and cs or {}))
