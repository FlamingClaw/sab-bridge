--id:1798523515494
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local S,T=G.SAB,G.SAB_TEAM local g={} for k,v in pairs(G) do if type(k)=="string" and k:sub(1,3)=="SAB" and type(v)~="table" and type(v)~="function" then g[#g+1]=k.."="..tostring(v):sub(1,30) end end table.sort(g)
print("##",B.me,os.date("%H:%M:%S"),table.concat(g," "))
local c={} for k,v in pairs(S.CFG) do if type(v)~="table" then c[#c+1]=k.."="..tostring(v):sub(1,24) end end table.sort(c) print("CFG",table.concat(c," "))
local n=0 for i=#T.log,1,-1 do local l=tostring(T.log[i]) if l:find("too fast") or l:find("trying Leg") or l:find("share with me") or l:find("rebuilt") then n=n+1 if n<=14 then print("  ",l:sub(1,190)) end end end
local lg=S.S.log or S.log if type(lg)=="table" then n=0 for i=#lg,1,-1 do local l=tostring(lg[i]) if l:find("rebuilt") then n=n+1 if n<=8 then print("  C",l:sub(1,190)) end end end end
print("eval",S.FU and S.FU.buildMsg,"ping",("%.0f"):format(game.Players.LocalPlayer:GetNetworkPing()*1000))
