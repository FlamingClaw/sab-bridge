--id:1795721389280
--to:o_oFlame3,Trashgame6o9o
local T = getgenv().SAB_TEAM
for i = math.max(1, #T.log - 14), #T.log do print(T.log[i]) end
print("ticks", (function() local t = {} for n, w in pairs(getgenv().SAB.CFG.Pets) do if w.b then t[#t+1] = n .. (w.s and "*" or "") end end table.sort(t) return table.concat(t, ",") end)())
