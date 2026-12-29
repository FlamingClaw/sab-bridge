--id:1798577495575
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T=getgenv().SAB,getgenv().SAB_TEAM local C=T.clan
print(B.me,os.date("%H:%M:%S"),"v"..tostring(T.version),"guild",tostring(C.done).."/"..tostring(C.n),"known",tostring(C.known),"reset",os.date("%m-%d %H:%M",C.resetsAt or 0),"mode",tostring(T.mode):sub(1,100))
for _,t in ipairs(C.texts or {}) do print("  T",tostring(t):sub(1,160)) end
local n,d=0,0 for _,e in ipairs(S.QX.events or {}) do for _,q in ipairs(type(e.st)=="table" and e.st.quests or {}) do n=n+1 if q.done then d=d+1 end end end print("  event quests",d.."/"..n)
