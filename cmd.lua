--id:1798203528816
--to:Trashgame6o9o
local G=getgenv() local X=G.GLX local LP=game.Players.LocalPlayer local o={}
o[#o+1]=("t %.0f phase %s alive %s luck %s bought %s placed %s gp %s gl %s hold %s"):format(os.clock()-X.t0,X.phase,tostring(X.alive),tostring(LP:GetAttribute("LuckPercent")),tostring(G.SAB.S.bought),tostring(G.SAB.S.placed),tostring(G.SAB_GLAZEPLACE),tostring(G.SAB_GLAZELEAD),tostring(LP:GetAttribute("SquishyEquipped")))
for _,c in ipairs(X.w) do o[#o+1]=("W %s st%s %s %s p%.1f b%.3f/%.3f dur%.0f f%.1f b%.3f/%.3f ph2 %s ahead %s"):format(c.ph,c.st,tostring(c.name),c.id:sub(1,4),c.tp,c.bpp,c.bp,c.dur,c.tf,c.bf,c.bf2,c.ph2,tostring(c.ahead)) end
for _,l in ipairs(X.log) do o[#o+1]=l end
for _,l in ipairs(X.ahead) do o[#o+1]="AHEAD "..l end
local lg=G.SAB.S.log or G.SAB.LOG B.post("r1",table.concat(o,"\n")) print(B.me,o[1],#X.w)
