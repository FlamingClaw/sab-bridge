--id:1798283799319
--to:o_oFlame3,FlamedYou2,PINKYSAYSG
local S=getgenv().SAB for _,k in ipairs({"TeamNormal","TeamFull","TeamGlaze","TeamWax"}) do local n=S.CFG[k] if n and n~="" then local v=S.TM.speedOf(n) print(B.me,k,n,v and ("short x%.2f long x%.2f"):format(v[1],v[2])) end end
