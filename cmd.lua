--id:1798117620227
--to:o_oFlame3,PINKYSAYSG,FlamedYou2
local RS=game:GetService("ReplicatedStorage") local LP=game:GetService("Players").LocalPlayer local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB
local ok,a,st=pcall(function() return RS.Remotes.ElfJobsAction:InvokeServer("state") end) local d={} for _,j in ipairs(ok and type(st)=="table" and st.daily and st.daily.jobs or {}) do d[#d+1]=j.id or j.title..j.progress.."/"..j.goal end
print(B.me,math.floor(workspace:GetServerTimeNow()),"elf",table.concat(d,","),"paused",LP:GetAttribute("AutoRollPaused"),"camp",T.campFirst,"crate",SAB.CRATE.waiting,"wax",LP:GetAttribute("WaxingCount"),"weather",RS:GetAttribute("WeatherCycle"))
local n=0 local L=SAB.logAll or {} for i=math.max(1,#L-400),#L do local l=L[i] local t=type(l)=="table" and tostring(l.t or l[1]) or tostring(l) if T.role=="main" and (t:lower():find("crate") or t:lower():find("campfire")) then n=n+1 if n<=25 then print("  ",t:sub(1,140)) end end end
