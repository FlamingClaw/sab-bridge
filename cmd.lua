--id:1796490578590
--to:all
local function f(n) if n == 0 then local x = game:FindFirstChild("Workspace") return true end local ok, e = pcall(f, n - 1) if not ok then error(e, 0) end return e end
local lo = 0
for _, n in ipairs({ 5, 10, 20, 40, 60, 80, 100, 120, 150, 180 }) do
  local ok = pcall(f, n)
  if ok then lo = n else break end
end
local h = 0
pcall(function() if getgenv().SAB_NOROBUX then h = getgenv().SAB_NOROBUX.n end end)
print(B.me, "max pcall depth with a method call:", lo, "| SAB loaded", tostring(getgenv().SAB_LOADS or "?"), "| SAB_KILL", type(getgenv().SAB_KILL))
