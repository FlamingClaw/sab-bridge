--id:1798316180299
--to:o_oFlame3
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local SI=require(game.ReplicatedStorage.Modules.SquishyInfo) local n,by=0,{} for k,v in pairs(SI) do if type(v)=="table" and v.rarity then n=n+1 by[v.rarity]=(by[v.rarity] or 0)+1 end end
local top={} for k,v in pairs(SI) do if type(v)=="table" and v.rarity~="Limited" and tonumber(v.income) then top[#top+1]={k,v.rarity,v.income,v.price,v.waxDuration,v.displayName} end end table.sort(top,function(a,b) return a[3]>b[3] end)
print("place version",game.PlaceVersion,"butters",n,"BEST",tostring(T.BEST),tostring(T.BESTNAME),"up",math.floor(workspace.DistributedGameTime/60).."m") for i=1,6 do local x=top[i] print("  top",x[1],x[2],("%.3g"):format(x[3]),"price",("%.3g"):format(x[4] or 0),"wax",tostring(x[5]),tostring(x[6])) end
local L={} for k,v in pairs(SI) do if type(v)=="table" and v.rarity=="Limited" then L[#L+1]=k end end table.sort(L) print("limited",#L,table.concat(L," ")) local r={} for k,c in pairs(by) do r[#r+1]=k.."="..c end table.sort(r) print("rarities",table.concat(r," "))
