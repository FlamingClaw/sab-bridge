--id:1795976995133
--to:o_oFlame3
local T = getgenv().SAB_TEAM
T.pet.auto = false
T.pet.nextAt = os.clock() + 1e9
local d = getgenv().SAB.PX.data()
local L = {}
for i = math.max(1, #T.log - 12), #T.log do if tostring(T.log[i]):find("TRADE", 1, true) or tostring(T.log[i]):find("FUSE", 1, true) then L[#L + 1] = T.log[i] end end
print(B.me, "pet trading OFF | trade active", tostring(T.tr.active), "| main pets", #(d.pets or {}), "| log:", table.concat(L, " / "):sub(1, 1500))
