--id:1798324977742
--to:all
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local a=T.clan.derbyMine local k0=T.clan.derby and T.clan.derby.mineK or {} local c0,t0,p0,q0=os.time(),os.clock(),LP:GetAttribute("PetPullCount") or 0,T.dw.placed
local fin,pl={},{} local cn={}
for _,x in ipairs(S.S.plot.WaxStations:GetChildren()) do cn[#cn+1]=x:GetAttributeChangedSignal("PourId"):Connect(function() task.wait(1.5) if x:GetAttribute("HasSquishy") then local n=T.waxName(x) or "?" if n~="FireNoodlesButter" then pl[#pl+1]=n:gsub("Butter$","")..":"..math.floor((x:GetAttribute("PourEnd") or 0)-workspace:GetServerTimeNow()) task.wait(12) pl[#pl]=pl[#pl]..">"..math.floor((x:GetAttribute("PourEnd") or 0)-workspace:GetServerTimeNow()) end end end) end
task.wait(140) for _,c in ipairs(cn) do c:Disconnect() end
local m=(os.clock()-t0)/60
print(B.me,os.date("%H:%M:%S"),("pulls/min %.1f"):format(((LP:GetAttribute("PetPullCount") or 0)-p0)/m),"placed",T.dw.placed-q0,"live",T.dw.live,"new",table.concat(pl," "))
