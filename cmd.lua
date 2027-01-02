--id:1798925452188
--to:o_oFlame3
local SI=require(game.ReplicatedStorage.Modules.SquishyInfo) local T,S=getgenv().SAB_TEAM,getgenv().SAB
local L={} for k,v in pairs(SI) do if type(v)=="table" and v.income then L[#L+1]={k,v} end end table.sort(L,function(a,b) return a[2].income>b[2].income end)
for i=1,16 do local k,v=L[i][1],L[i][2] print("B",i,k,v.displayName,v.rarity,("inc %.3g price %.3g wax %s"):format(v.income,tonumber(v.price) or 0,tostring(v.waxDuration))) end
for _,x in ipairs(L) do if x[2].rarity=="Limited" then print("LIM",x[1],("%.3g"):format(x[2].income)) end end
print("RANKS",T.RANKS and table.concat(T.RANKS,",") or "-","BEST",T.BEST,T.BESTNAME,T.BESTRAR)
