--id:1795289820950
local B = ...
local RS = game.ReplicatedStorage
local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
print("now", workspace:GetServerTimeNow(), "| farm", SAB and SAB.VERSION, SAB and SAB.S.running, SAB and SAB.S.config, "| reason", SAB and SAB.S.reason)
local ok, st = pcall(function() return require(RS.AdminAbuseClient):GetState() end)
print("admin state", ok and B.ser(st, 2) or st)
local f = RS:FindFirstChild("AdminShow")
if f then local a = {} for k, v in pairs(f:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end print("AdminShow attrs:", table.concat(a, " ")) end
local SI = require(RS.Modules.SquishyInfo)
local RNG = require(RS.Modules.SquishyRNG)
print("RNG keys:", table.concat(RNG.Keys, ","))
local n = 0 for _ in pairs(SI) do n = n + 1 end print("butters in info:", n)
local ARM = require(RS.Modules.AutoRollRules)
local CI = require(RS.Modules.CrateInfo)
for _, c in ipairs(ARM.crates) do local e = CI.crates[c] print(" crate", c, e.title, e.rarity, e.price) end
local new = {}
for nme, e in pairs(SI) do if e.rarity == RNG.Keys[#RNG.Keys] or e.rarity == RNG.Keys[#RNG.Keys - 1] then new[#new + 1] = { nme, e.rarity, e.income, e.price, e.waxDuration } end end
table.sort(new, function(a, b) return (a[3] or 0) < (b[3] or 0) end)
for _, e in ipairs(new) do print(" ", e[1], e[2], "inc", e[3], "price", e[4], "wax", e[5]) end
local UL = require(RS.Modules.UpdateLog) print("update log:", UL[1].title, UL[1].date)
for i = 1, math.min(#(UL[1].changes or UL[1].notes or {}), 20) do print("  -", (UL[1].changes or UL[1].notes)[i]) end
local d = RS.Remotes.GetSquishiesDiscovered:InvokeServer()
local miss = {} for nme in pairs(ARM.tierOf) do if not d[nme] then miss[#miss + 1] = nme end end print("not discovered (rollable):", table.concat(miss, ","))
local rem = {} for _, r in ipairs(RS.Remotes:GetChildren()) do rem[#rem + 1] = r.Name end table.sort(rem) B.post("remotes", table.concat(rem, "\n")) print("remotes:", #rem)
local mods = {} for _, m in ipairs(RS.Modules:GetChildren()) do mods[#mods + 1] = m.Name end table.sort(mods) B.post("modules", table.concat(mods, "\n")) print("modules:", #mods)
if SAB then print("ix:", SAB.IX.msg, "| rules", LP:GetAttribute("AutoRollRules")) print(table.concat(SAB.logAll, "\n", math.max(1, #SAB.logAll - 15))) end
