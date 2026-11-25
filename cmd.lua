--id:1795644866619
--to:PINKYSAYSG
local LP = game:GetService("Players").LocalPlayer
local s = LP.PlayerScripts:FindFirstChild("WaxBoostLine", true)
local ok, c = pcall(decompile, s)
B.post("wbl", ok and tostring(c) or "fail")
local now = workspace:GetServerTimeNow()
for k, v in pairs(LP:GetAttributes()) do local kl = k:lower() if kl:find("boost") or kl:find("wax") or kl:find("code") then print(k, v, type(v) == "number" and v > 1.7e9 and ("(in " .. math.floor(v - now) .. "s)") or "") end end
