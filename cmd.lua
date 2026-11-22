--id:1795370309969
local SAB = getgenv().SAB
local tries = 0
while SAB.CFG.FpsCap ~= 30 and tries < 5 do for _, c in ipairs(getconnections(SAB.U.pfFps.MouseButton1Click)) do c:Fire() end tries = tries + 1 task.wait(0.2) end
SAB.U.cfgName.Text = SAB.S.autoload
for _, c in ipairs(getconnections(SAB.U.cfgSave.MouseButton1Click)) do c:Fire() end
task.wait(1)
local ok, t = pcall(readfile, "SAB/configs/" .. SAB.S.autoload .. ".txt")
print("FpsCap", SAB.CFG.FpsCap, "getfpscap", pcall(getfpscap) and getfpscap(), "|", SAB.U.cfgMsg.Text, "|", ok and t:match("N|FpsCap|%d+"), ok and t:match("N|MemLimit|%d+"))
