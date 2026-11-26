--id:1795713100735
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local P = game:GetService("Players")
local fd = P.FlamedYou2:GetAttribute("PetsData")
local d = game:GetService("HttpService"):JSONDecode(fd)
local inv = T.inventory(d)
for n, e in pairs(inv) do if e.all.Big > 0 or #e.spare[""] > 0 then print(("FlamedYou2 %s: all r%d B%d H%d | spare r%d B%d"):format(n, e.all[""], e.all.Big, e.all.Huge, #e.spare[""], #e.spare.Big)) end end
for i = 1, #T.log do local l = T.log[i] if l:find("owe") or l:find("Huge %a+ for") then print("  ", l) end end
print("owed file:", isfile("SAB/team/owed.txt") and readfile("SAB/team/owed.txt") or "none")
