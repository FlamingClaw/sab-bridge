--id:1798246300675
--to:PINKYSAYSG
-- does a best butter that finishes count for the rare quest? (read only, 40 min, in getgenv().QEV)
local G=getgenv() local id={} G.QEV={id=id,log={}} local X=G.QEV
task.spawn(function() local T,S=G.SAB_TEAM,G.SAB local run,lr,ls={},nil,nil local t0=os.time()
while G.QEV and G.QEV.id==id and os.time()-t0<2400 do T=G.SAB_TEAM local cur={} for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do local p=st:GetAttribute("HasSquishy") and st:GetAttribute("PourId") if p then cur[p]=run[p] or (T.waxName(st) or "?") end end
for p,n in pairs(run) do if not cur[p] then X.log[#X.log+1]=os.date("%H:%M:%S").." finished "..n end end run=cur
local r,s=T.clan.left.rare,T.clan.left.stack if r~=lr or s~=ls then X.log[#X.log+1]=os.date("%H:%M:%S").." quests left rare="..tostring(r).." stack="..tostring(s).." slots="..tostring(T.qs.stored) lr,ls=r,s end task.wait(1) end end) print(B.me,"watching")
