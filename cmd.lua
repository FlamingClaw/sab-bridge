--id:1796497758076
--to:trashgame6o9
local LS = game:GetService("LogService")
local function count(sec)
  local n = 0
  local c = LS.MessageOut:Connect(function(m) if tostring(m):find("stack overflow") then n = n + 1 end end)
  task.wait(sec) c:Disconnect() return n
end
local PF = getgenv().SAB.PF
local CFG = getgenv().SAB.CFG
local a = count(6)
pcall(PF.calm, false)
task.wait(1)
local b = count(6)
local r = {}
-- every RenderStepped/Heartbeat connection's source with the most connections
local RunS = game:GetService("RunService")
for _, nm in ipairs({ "RenderStepped", "Heartbeat", "Stepped" }) do
  local ok, cs = pcall(getconnections, RunS[nm])
  local by = {}
  for _, c in ipairs(ok and cs or {}) do
    local src = "?"
    pcall(function() local sc = getfenv(c.Function).script src = sc and sc:GetFullName() or "nil" end)
    if src == "?" or src == "nil" then pcall(function() src = "fn:" .. tostring(debug.info(c.Function, "s")) end) end
    by[src] = (by[src] or 0) + 1
  end
  local L = {} for k, v in pairs(by) do if v > 2 then L[#L + 1] = v .. "x " .. k:gsub("Players%.trashgame6o9%.PlayerScripts%.", "") end end
  r[#r + 1] = nm .. "(" .. #(ok and cs or {}) .. "): " .. table.concat(L, ", ")
end
print(B.me, "before", a, "| calm off", b, "\n" .. table.concat(r, "\n"))
pcall(PF.calm, true)
