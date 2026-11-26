--id:1795721263596
--to:all
local T = getgenv().SAB_TEAM
local d = getgenv().SAB.PX.data()
local lines = {}
for _, l in ipairs(T.log) do if l:find("sold") or l:find("selling") or l:find("FUSE") or l:find("TRADE with") then lines[#lines+1] = l end end
print(B.me, "pets now", #(d.pets or {}), "/", d.maxOwned, "| sold", T.sold.n, "| cash from it", T.sold.cash, "| pets:", T.pet.msg)
for i = math.max(1, #lines - 8), #lines do print("  ", lines[i]) end
