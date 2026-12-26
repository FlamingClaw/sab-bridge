--id:1798321053087
--to:all
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local d=S.PX.data() local by,eq={}, {} for _,p in ipairs(d.pets or {}) do local k=(p.variant and p.variant~="" and p.variant.." " or "")..p.name by[k]=(by[k] or 0)+1 end
local ids={} for _,i in ipairs(d.equipped or {}) do ids[tostring(i)]=true end for _,p in ipairs(d.pets) do if ids[tostring(p.id)] then eq[#eq+1]=(p.variant or "").." "..p.name end end
local o={} for k,n in pairs(by) do if k:find("Polar") or k:find("Huge") or k:find("Star") or k:find("Koala") or k:find("Zebra") or k:find("Cheetah") then o[#o+1]=k.."x"..n end end table.sort(o)
print(B.me,"worn",table.concat(eq,"+"),"| own",table.concat(o,", "))
for i,t in ipairs(d.teams or {}) do local x={} for _,id in ipairs(t.pets) do for _,p in ipairs(d.pets) do if tostring(p.id)==tostring(id) then x[#x+1]=(p.variant or "").." "..p.name end end end print("   ",t.name,table.concat(x,"+")) end
if T.role=="main" then local Cn=T.clan print("  guild pts",tostring(Cn.points),tostring(Cn.bankPts),tostring(Cn.level),"bank",tostring(T.gb and T.gb.msg),tostring(T.bank and T.bank.msg)) end
print("  dice/snack",tostring(LP:GetAttribute("SavedDice")),tostring(LP:GetAttribute("DiceCount")),tostring(LP:GetAttribute("LuckRolls")),tostring(LP:GetAttribute("GoldenPulls")))
