--id:1798151922896
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,SAB,LP=G.SAB_TEAM,G.SAB,game.Players.LocalPlayer
local err=0 for _,l in ipairs(T.log) do if l:lower():find("error") then err=err+1 print("   ERR",l:sub(1,180)) end end
for _,l in ipairs(SAB.logAll or {}) do local t=type(l)=="table" and (l.t or "") or tostring(l) if t:find("ERR") then err=err+1 print("   CERR",t:sub(1,180)) end end
print(B.me,"v"..T.version,G.R96,"| fps",math.floor(SAB.PF.fps or 0),"guard",G.SAB_NOROBUX.on,"blocked",G.SAB_NOROBUX.n,"run",tostring(SAB.S.running),"role",T.role,"errors",err,"| adv",T.adv.msg,"| held",tostring(LP:GetAttribute("SquishyEquipped")),"| pts",T.clan.points,"| bank",T.bankT.msg,"| elf",T.elf.msg,"| pass",tostring(T.pass and T.pass.points))
for _,l in ipairs(T.log) do if l:find("Derby result") or l:find("Weekly Cash") or l:find("refused") or l:find("WRAP REW") then print("   ",l:sub(1,190)) end end
