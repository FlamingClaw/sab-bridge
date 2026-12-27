--id:1798335073172
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local T,S=getgenv().SAB_TEAM,getgenv().SAB local d=S.PX.data() local I=S.PX.info() local n,tot={},0
for id,p in pairs(d.pets or d.list or {}) do if type(p)=="table" then tot=tot+1 if (p.name or p.n)=="PolarBear" then local v=tostring(p.variant or p.v or "") n[v]=(n[v] or 0)+1 end end end
local o={} for k,v in pairs(n) do o[#o+1]="'"..k.."'="..v end
print(B.me,"pets",tot,"polar",table.concat(o," "),"money",tostring(S.S and S.S.money or LP:GetAttribute("Money") or LP:GetAttribute("Cash")),"inc",tostring(LP:GetAttribute("IncomePerSecond")),"goal",tostring(T.PETGOALS and "yes"))
if B.me=="o_oFlame3" then local P=I.Pets.PolarBear local q={} for k,v in pairs(P or {}) do if type(v)=="table" then for a,b in pairs(v) do q[#q+1]=k.."."..a.."="..tostring(b) end else q[#q+1]=k.."="..tostring(v) end end print("  ",table.concat(q," ")) end
