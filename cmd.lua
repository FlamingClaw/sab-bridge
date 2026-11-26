--id:1795689330313
--to:all
local G = getgenv()
local SAB0 = G.SAB
local mem0 = SAB0 and SAB0.PF and SAB0.PF.mem
G.SAB_ALT_BOOT = nil
task.spawn(function()
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/e6c9d7e99d6412984f8ff38a2e031656d948a492/SAB_Farm.lua"))() end)
  pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/e6c9d7e99d6412984f8ff38a2e031656d948a492/altboot.lua"))() end)
end)
local t0 = os.clock()
while not (G.SAB_ALT_BOOT and G.SAB ~= SAB0) and os.clock() - t0 < 120 do task.wait(1) end
task.wait(20)
local C = G.SAB.CFG
print(B.me, G.SAB_ALT_BOOT and "deployed" or "TIMEOUT", "| autoload", G.SAB.S.autoload, "| file", isfile("SAB/autoload_" .. B.me .. ".txt") and readfile("SAB/autoload_" .. B.me .. ".txt"), "| NoRender", C.NoRender, "FpsCap", C.FpsCap, "| mem", math.floor(mem0 or 0), "->", math.floor(G.SAB.PF.mem or 0), "MB | fps", math.floor(G.SAB.PF.fps or 0))
