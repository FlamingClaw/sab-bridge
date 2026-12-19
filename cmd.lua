--id:1797661093830
--to:trashgame6o9
local G = getgenv()
local names = {"rconsoleprint","rconsoleinfo","rconsolewarn","rconsoleerr","rconsoleerror","rconsoleclear","rconsolename","rconsolecreate",
  "consoleprint","consoleinfo","consolewarn","consoleerror","consoleclear","printconsole","output","hookfunction","newcclosure","restorefunction",
  "setclipboard","toclipboard"}
local have, miss = {}, {}
for _, n in ipairs(names) do
  local f = G[n]; if f == nil then pcall(function() f = getfenv(0)[n] end) end
  if type(f) == "function" then have[#have+1] = n else miss[#miss+1] = n end
end
local ex = "?"; pcall(function() ex = table.concat({identifyexecutor()}, " ") end)
print(B.me, "executor", ex, "| HAVE", table.concat(have, ","), "| MISSING", table.concat(miss, ","))
