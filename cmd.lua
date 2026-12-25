--id:1798205207806
--to:Trashgame6o9o
local G=getgenv() local X=G.GLX local LP=game.Players.LocalPlayer local o={}
o[#o+1]=("t %.0f phase %s alive %s luck %s bought %s placed %s hold %s chg %s guild %s perk %s"):format(os.clock()-X.t0,X.phase,tostring(X.alive),tostring(LP:GetAttribute("LuckPercent")),tostring(G.SAB.S.bought),tostring(G.SAB.S.placed),tostring(LP:GetAttribute("SquishyEquipped")),tostring(LP:GetAttribute("GlazeCharges")),tostring(LP:GetAttribute("GuildUpGlaze")),tostring(LP:GetAttribute("GuildPerkGlaze")))
for _,c in ipairs(X.w) do o[#o+1]=("W %s %s %.2f %.2f %.3f %s"):format(c.st,tostring(c.name),c.tp,c.tf,c.bf,tostring(c.ahead)) end
for _,l in ipairs(X.log) do o[#o+1]="L "..l end
o[#o+1]="H "..table.concat(X.hist," ")
B.post("r3",table.concat(o,"\n")) print(B.me,o[1],#X.w,"ahead",#X.ahead)
