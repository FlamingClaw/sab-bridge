--id:1798206445466
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,SAB,LP=G.SAB_TEAM,G.SAB,game.Players.LocalPlayer local e=0
for _,l in ipairs(T.log) do if l:lower():find("error") then e=e+1 print("   ERR",l:sub(1,180)) end end
for _,l in ipairs(SAB.logAll or {}) do local t=type(l)=="table" and (l.t or "") or tostring(l) if t:find("ERR") then e=e+1 print("   CERR",t:sub(1,180)) end end
local tg={} for k,v in pairs(SAB.CFG.Targets or {}) do if v==true then tg[#tg+1]=k end end
print(B.me,"v"..T.version,G.R96,"fps",math.floor(SAB.PF.fps or 0),"guard",G.SAB_NOROBUX.on,"blocked",G.SAB_NOROBUX.n,"run",tostring(SAB.S.running),"wax",LP:GetAttribute("WaxingCount"),"errors",e,"targets",#tg,table.concat(tg,","):sub(1,160),"leftover",tostring(G.DWDONE),"tail",tostring(SAB.TM._gt0~=nil),"mode",tostring(T.mode):sub(1,60))
