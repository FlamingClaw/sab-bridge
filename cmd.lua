--id:1798554702574
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM print(B.me,"farm up min",math.floor((os.clock()-T.loadedAt)/60),"client since",os.date("%H:%M",os.time()-math.floor(os.clock())),"quests",T.clan.done.."/"..T.clan.n) for _,t in ipairs(T.clan.texts) do if T.clan.done<T.clan.n then print("   ",t) end end
if T.role=="main" then for l in tostring(readfile("SAB/closer/log.txt")):gmatch("[^\r\n]+") do if not l:find("ours=") then local t=tonumber(l:match("t=(%d+)")) if t and t>1798536000 then print(os.date("%H:%M:%S",t),(l:gsub("^t=%d+ %b() ",""))) end end end end
local ok,f=pcall(function() return listfiles("SAB") end) for _,x in ipairs(ok and f or {}) do if x:lower():find("stats") and T.role=="main" then print("stats",x,#readfile(x)) end end
