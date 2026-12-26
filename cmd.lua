--id:1798325619395
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer local d=getgenv().SAB.PX.data() local n={} for k,v in pairs(d) do if type(v)=="table" then for _,p in pairs(v) do if type(p)=="table" and (p.name=="BobaAxolotl" or p.n=="BobaAxolotl" or p.name=="Swan" or p.n=="Swan") then local s=tostring(p.variant or p.v or "").." "..tostring(p.name or p.n) n[s]=(n[s] or 0)+1 end end end end local o={} for k,v in pairs(n) do o[#o+1]=k.."="..v end print(B.me,table.concat(o,", "))
