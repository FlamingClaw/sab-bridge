--id:1798415178708
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T=getgenv().SAB,getgenv().SAB_TEAM local C=T.clan
print(B.me,"guild quests",tostring(C.done).."/"..tostring(C.n),"known",tostring(C.known),"pass rank",tostring(T.pass and T.pass.rank),"next reset",os.date("%H:%M",C.resetsAt or 0),"AutoStart",tostring(S.CFG.AutoStart),"offline-ready",tostring(T.off and T.off.on))
local n,d=0,0 for _,e in ipairs(S.QX.events or {}) do for _,q in ipairs(type(e.st)=="table" and e.st.quests or {}) do n=n+1 if q.done then d=d+1 end end end print("   event quests",d.."/"..n)
