--id:1795647930204
--to:o_oFlame3
local LP = game:GetService("Players").LocalPlayer
local SAB = getgenv().SAB
local a = LP:GetAttributes()
local o = {}
for k, v in pairs(a) do local kl = k:lower() if kl:find("roll") or kl:find("auto") or kl:find("pause") or kl:find("waxing") then o[#o+1] = k .. "=" .. tostring(v) end end
table.sort(o)
print(B.me, table.concat(o, " | "))
print("AR.isOn", SAB.AR.isOn(), "AR.msg", SAB.AR.msg, "reason", SAB.S.reason)
local ws = SAB.S.plot:FindFirstChild("WaxStations")
local now = workspace:GetServerTimeNow()
local ends = {}
for _, st in ipairs(ws:GetChildren()) do local e = tonumber(st:GetAttribute("PourEnd")) if e then ends[#ends+1] = math.floor(e - now) end end
table.sort(ends)
print("station ends in (s):", table.concat(ends, ","))
