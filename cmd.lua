--id:1798316479659
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,S=getgenv().SAB_TEAM,getgenv().SAB print(B.me,"dm",tostring(T.dm.on),"dw",T.dw.why,"err",tostring(T.dw.err),"quests",tostring(T.clan.left.stack),tostring(T.clan.left.rare),"slots",T.qs.stored,"tripErr",tostring(T.trip.err),"robux blocked",tostring(S.NR and (S.NR.blocked or S.NR.n)))
local c={} for _,l in ipairs(T.log) do local x=tostring(l) local k=x:sub(10):gsub("%d+","#"):sub(1,70) c[k]=(c[k] or 0)+1 if x:lower():find("error") or x:find("could not") or x:find("not back") or x:find("NEW") or x:find("tier") or x:find("all in") then print("   ",x:sub(1,170)) end end
