--id:1796499673024
--to:FlamedYou2
local LS = game:GetService("LogService")
local function count(sec)
  local n = 0
  local c = LS.MessageOut:Connect(function(m) if tostring(m):find("stack overflow") then n = n + 1 end end)
  task.wait(sec) c:Disconnect() return n
end
local NC = getgenv().SAB_NC
local a = count(6)
local ok = pcall(function() hookmetamethod(game, "__namecall", NC.old) end)
local b = count(10)
print(B.me, "with our hook", a, "| hook removed (" .. tostring(ok) .. ")", b)
