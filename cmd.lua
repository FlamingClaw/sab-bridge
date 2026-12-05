--id:1796491308141
--to:o_oFlame3
local LS = game:GetService("LogService")
local function count(sec)
  local n = 0
  local c = LS.MessageOut:Connect(function(m) if tostring(m):find("stack overflow") then n = n + 1 end end)
  task.wait(sec) c:Disconnect() return n
end
local function test(label, wrapIt)
  local wrap = wrapIt and newcclosure or function(f) return f end
  local old
  old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
    local m = getnamecallmethod()
    return old(self, ...)
  end))
  local n = count(10)
  hookmetamethod(game, "__namecall", old)
  task.wait(1)
  return label .. "=" .. n
end
local r1 = test("plain", false)
local r2 = test("newcclosure", true)
-- two stacked, like CHURN
local wrap = newcclosure
local o1, o2
o1 = hookmetamethod(game, "__namecall", wrap(function(self, ...) return o1(self, ...) end))
o2 = hookmetamethod(game, "__namecall", wrap(function(self, ...) return o2(self, ...) end))
local n3 = count(10)
hookmetamethod(game, "__namecall", o1)
print(B.me, r1, r2, "two-stacked=" .. n3, "| executor", tostring(identifyexecutor and identifyexecutor()))
