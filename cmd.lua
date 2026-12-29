--id:1798527935997
--to:trashgame6o9
local T=getgenv().SAB_TEAM print(B.me,"pid",getpid(),"up",math.floor(os.clock()-T.loadedAt),"run",tostring(getgenv().SAB.S.running),"srv",T.serverKind()) local r=T.reopenRead(T.me) if r.closed then print("  closed",os.date("%H:%M:%S",r.closed),"back",r.back and os.date("%H:%M:%S",r.back),"after",r.back and r.back-r.closed) end
