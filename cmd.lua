--id:1795712777231
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local d = getgenv().SAB.PX.data()
print(B.me, "pets", #(d.pets or {}), "/", d.maxOwned, "| fused", T.pet.fused, "| trades", T.pet.trades, "| msg", T.pet.msg)
for i = math.max(1, #T.log - 14), #T.log do local l = T.log[i] if l:find("FUSE") or l:find("TRADE") or l:find("PETS") then print("  ", l) end end
