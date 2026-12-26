--id:1798323477626
--to:all
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer
print(B.me) local n=0 for _,l in ipairs(T.log or {}) do local x=tostring(l) if (x:find("rebuilt") or x:find("pets the others")) then n=n+1 print("  ",x:sub(1,230)) end end
local S=getgenv().SAB for _,k in ipairs({"log","LOG","lines"}) do local L=S[k] or S.S[k] if type(L)=="table" then for _,l in ipairs(L) do local x=type(l)=="table" and tostring(l[1] or l.t or l.msg) or tostring(l) if x:find("rebuilt") or x:find("pets the others") then print("  C",x:sub(1,230)) end end end end
print("  pwd",T.PETS and "" or "",readfile and pcall(readfile,"SAB/log.txt") )
