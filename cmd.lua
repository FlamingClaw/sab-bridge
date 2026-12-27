--id:1798407358028
--to:Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,LP,S=G.SAB_TEAM,game.Players.LocalPlayer,G.SAB
print("=== "..B.me,os.date("%m-%d %H:%M:%S"),"v"..tostring(T and T.version),"srvNow",math.floor(workspace:GetServerTimeNow()),"placeV",game.PlaceVersion,"up",math.floor(os.time()-(T.bornAt or os.time())))
local a={} for k,v in pairs(LP:GetAttributes()) do local s=tostring(v) if s~="" and s~="false" and s~="0" and #s<90 then a[#a+1]=k.."="..s end end table.sort(a) print("ATTR",table.concat(a," "))
local function d(x,n) if type(x)~="table" then return tostring(x) end local o={} for k,v in pairs(x) do if type(v)~="table" and type(v)~="function" and type(v)~="userdata" and #o<30 then o[#o+1]=tostring(k).."="..tostring(v):sub(1,n or 80) end end table.sort(o) return table.concat(o," ") end
for _,k in ipairs({"up","pass","xb","clan","g","dw","ds","dm","fx","rg","tops","feed","home","fill","bp","hu","trip","pet","econ","sold","lim","mem","adv","cas","self","ask","dp","shr","ar","unstick","cc","qs","bankT","pops","pn","gift","elf","wrap","gold","snow","pres","x11","wc","bst","calls","gh","strip","pf","camp","goal","fz","isl","beat","off","hk"}) do if T[k]~=nil then print("T."..k,d(T[k])) end end
print("T0",d(T,60))
