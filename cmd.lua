--id:1795639970178
local B = ...
local G = getgenv and getgenv() or _G
local names = {"getgenv","getgc","getconnections","getnamecallmethod","setnamecallmethod","hookfunction","hookmetamethod","newcclosure","islclosure","restorefunction","firesignal","firetouchinterest","fireproximityprompt","setfpscap","set_fps_cap","setclipboard","readfile","writefile","isfile","isfolder","makefolder","listfiles","delfile","queue_on_teleport","queueonteleport","request","http_request","identifyexecutor","getexecutorname","WebSocket","gethui","getrawmetatable","setreadonly","checkcaller","getcallingscript","getsenv","decompile","cloneref"}
local have, miss = {}, {}
for _, n in ipairs(names) do
  local v = rawget(G, n); if v == nil then local ok, r = pcall(function() return getfenv(0)[n] end); v = ok and r or nil end
  if v ~= nil then have[#have+1] = n else miss[#miss+1] = n end
end
local ex = "?"
pcall(function() ex = table.concat({identifyexecutor()}, " ") end)
print("executor:", ex)
print("HAVE (" .. #have .. "):", table.concat(have, " "))
print("MISSING (" .. #miss .. "):", table.concat(miss, " "))
-- hookmetamethod sanity (used by CHURN's namecall hooks)
local okH = pcall(function()
  local mt = getrawmetatable(game); return mt ~= nil
end)
print("getrawmetatable(game):", okH)
-- file IO round-trip
local okF = pcall(function() writefile("SAB_probe.txt", "x"); assert(readfile("SAB_probe.txt") == "x"); pcall(delfile, "SAB_probe.txt") end)
print("file io:", okF)
local stats = game:GetService("Stats")
print("mem MB:", math.floor(stats:GetTotalMemoryUsageMb()))
print("workspace fps:", math.floor(workspace:GetRealPhysicsFPS()))
print("players in server:", #game:GetService("Players"):GetPlayers())
print("SAB running:", G.SAB ~= nil)
