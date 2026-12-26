--id:1798246628316
--to:PINKYSAYSG
local T=getgenv().SAB_TEAM local LP=game.Players.LocalPlayer local l={} local now=workspace:GetServerTimeNow() for _,st in ipairs(getgenv().SAB.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") then l[#l+1]={T.waxName(st) or "?",math.floor(((st:GetAttribute("PourEnd") or 0)-now)/60)} end end table.sort(l,function(a,b) return a[2]<b[2] end) local s={} for i=1,math.min(8,#l) do s[i]=l[i][1].." "..l[i][2].."m" end print(B.me,#l,table.concat(s,", "))
