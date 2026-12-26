--id:1798323935559
--to:all
-- read-only: counts what lands on my own pad for 40 min (getgenv().PTP)
local G=getgenv() local S,T=G.SAB,G.SAB_TEAM local id={} G.PTP={id=id,t0=os.time(),n=0,by={},pulls0=T.dp.pulls,tm={},k=0} local O=G.PTP
local SI=require(game.ReplicatedStorage.Modules.SquishyInfo)
task.spawn(function() local last while G.PTP and G.PTP.id==id and os.time()-O.t0<2400 do pcall(function() local n=T.padName() O.k=O.k+1 local c=S.TM.cur or "" O.tm[c]=(O.tm[c] or 0)+1 if n~=last then last=n if n and n~="" and SI[n] then O.n=O.n+1 local r=(n=="FireNoodlesButter") and "BEST" or SI[n].rarity O.by[r]=(O.by[r] or 0)+1 end end end) task.wait(0.15) end end) print(B.me,"pad on",tostring(T.padName()))
