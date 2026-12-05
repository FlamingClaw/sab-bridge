--id:1796497834773
--to:all
local function f(n) if n == 0 then local x = game:FindFirstChild("Workspace") return true end local ok, e = pcall(f, n - 1) if not ok then error(e, 0) end return e end
local lo, hi = 0, 260
while lo < hi do local mid = math.floor((lo + hi + 1) / 2) if pcall(f, mid) then lo = mid else hi = mid - 1 end end
local function g(n) if n == 0 then return true end local ok, e = pcall(g, n - 1) if not ok then error(e, 0) end return e end
local lo2, hi2 = 0, 260
while lo2 < hi2 do local mid = math.floor((lo2 + hi2 + 1) / 2) if pcall(g, mid) then lo2 = mid else hi2 = mid - 1 end end
local RunS = game:GetService("RunService")
local sm = 0
pcall(function() for _, c in ipairs(getconnections(RunS.RenderStepped)) do local ok, sc = pcall(function() return getfenv(c.Function).script end) if ok and sc and sc.Name == "StateManager" then sm = sm + 1 end end end)
print(B.me, "max depth: method", lo, "plain", lo2, "| StateManager conns", sm, "| t", os.time())
