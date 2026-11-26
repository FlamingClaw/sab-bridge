--id:1795715526589
--to:FlamedYou2
local b = readfile("SAB/team/o_oFlame3.txt")
for l in b:gmatch("[^\n]+") do if l:find("^g") then print(l) end end
local T = getgenv().SAB_TEAM
print("FlamedYou2 sees main gid; pops", T.pops.n, "thanks", T.pops.thanks, "clan cards", T.pops.clan)
