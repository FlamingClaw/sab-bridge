--id:1798882265196
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T=getgenv().SAB,getgenv().SAB_TEAM local C=T.clan
print("Q",B.me,"v"..tostring(T.version),"guild",tostring(C.done).."/"..tostring(C.n),"resets",tostring(C.resetsAt),"mode",tostring(T.mode):sub(1,90))
for a,b in pairs(C) do if type(b)=="table" then for i,q in pairs(b) do if type(q)=="table" then local o={} for k,x in pairs(q) do if type(x)~="table" and type(x)~="function" then o[#o+1]=tostring(k).."="..tostring(x):sub(1,40) end end table.sort(o) print(" ",tostring(a),tostring(i),table.concat(o," "):sub(1,200)) end end end end
local n,k=0,0 for _,e in ipairs(S.QX and S.QX.events or {}) do for _,q in ipairs(type(e.st)=="table" and e.st.quests or {}) do n=n+1 if q.done then k=k+1 end end end print("  event quests",k.."/"..n)
