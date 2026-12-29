--id:1798562780331
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,S=getgenv().SAB_TEAM,getgenv().SAB print(B.me,"job",game.JobId:sub(1,8),"server h",string.format("%.2f",workspace.DistributedGameTime/3600),"now",os.date("%H:%M")) local n=0
for _,l in ipairs(T.log) do l=tostring(l) if l:find("^09:[2-5]") or l:find("REOPEN") or l:lower():find("error") then n=n+1 if n<16 then print("  ",l:sub(1,170)) end end end
for _,f in ipairs({"SAB/closer/early_"..B.me..".txt","SAB/closer/unattached.txt"}) do if isfile(f) and (T.role=="main" or f:find("early")) then local o={} for t in readfile(f):gmatch("%d+") do o[#o+1]=os.date("%H:%M:%S",tonumber(t)) end print("  ",f,table.concat(o," ")) end end
if T.role=="main" then for l in readfile("SAB/closer/look.txt"):gmatch("[^\r\n]+") do print("  ",l:sub(1,110)) end end
