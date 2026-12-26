--id:1798323713795
--to:all
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local F=T.bestFill and T.bestFill() or {} local a={} for k,v in pairs(F) do if type(v)~="table" then a[#a+1]=k.."="..tostring(v) end end table.sort(a)
print(B.me,"fill",table.concat(a," "),"full",T.full,"dw",T.dw.msg) 
local now=workspace:GetServerTimeNow() local L={} for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") then local n=T.waxName(st) L[#L+1]=(T.maybeDerbyWax(n) and "L" or (n=="FireNoodlesButter" and "B" or "o"))..math.floor((st:GetAttribute("PourEnd") or 0)-now) end end print("  ",table.concat(L," "))
local n=S.FU.needFor("") print("   fuse",n,S.FU.needFor("Big"),"pets",#S.PX.data().pets,"cash",LP.leaderstats and LP.leaderstats:FindFirstChildWhichIsA("ValueBase") and LP.leaderstats:FindFirstChildWhichIsA("ValueBase").Value)
local ok,s=pcall(readfile,"SAB/team_derbyshare.txt") print("   share",s)
