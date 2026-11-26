--id:1795687979730
--to:o_oFlame3
local T = getgenv().SAB_TEAM
print(B.me, "gifts", T.gifts, "| mode", T.mode)
for i = math.max(1, #T.log - 25), #T.log do print("  ", T.log[i]) end
