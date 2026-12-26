--id:1798276640165
--to:all
local T,SAB=getgenv().SAB_TEAM,getgenv().SAB local S=SAB.S
local ok,s=pcall(readfile,"SAB/stats/"..B.me..".csv") local L=ok and s:split("\n") or {} print(B.me,"csv lines",#L)
local now=os.time() local lh for _,l in ipairs(L) do local t=tonumber(l:match("^(%d+)")) if t then local h=math.floor(t/3600) if now-t<30*3600 and (now-t<5400 or h~=lh and h%2==0) then lh=h print("  ",os.date("%d-%H:%M",t),l:sub(12)) end end end
print(" LOG",#T.log) for _,l in ipairs(T.log) do local x=tostring(l) if not x:find("PETS") and not x:find("gift reveal") then print("  ",x:sub(1,150)) end end
local g for k,v in pairs(S) do if type(v)=="table" and tostring(k):lower():find("log") then g=(g or "")..k.."#"..#v.." " end end print(" S logs:",tostring(g))
