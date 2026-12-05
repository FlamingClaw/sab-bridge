--id:1796497725557
--to:trashgame6o9
local LS = game:GetService("LogService")
local function count(sec)
  local n = 0
  local c = LS.MessageOut:Connect(function(m) if tostring(m):find("stack overflow") then n = n + 1 end end)
  task.wait(sec) c:Disconnect() return n
end
local NC = getgenv().SAB_NC
local a = count(8)
local h = NC.h
NC.h = nil
local b = count(8)
NC.h = h
local tops = getgenv().SAB.PF
local c3 = "skip"
print(B.me, "with handler", a, "| handler off (hook passes only)", b)
