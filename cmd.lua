--id:1798117528731
--to:o_oFlame3
local RS=game:GetService("ReplicatedStorage") local LP=game:GetService("Players").LocalPlayer local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB
local o={} for _,n in ipairs({"AdminAbuseClient","AdminAbuse","AdminShow","GlobalVote"}) do local x=RS:FindFirstChild(n) if x then for k,v in pairs(x:GetAttributes()) do o[#o+1]=n.."."..k.."="..tostring(v):sub(1,60) end end end
pcall(function() local s=require(RS.AdminAbuseClient):GetState() for k,v in pairs(s) do o[#o+1]="st."..tostring(k).."="..tostring(v):sub(1,60) end end)
print(B.me,math.floor(workspace:GetServerTimeNow()),table.concat(o," | "))
print("weather",RS:GetAttribute("WeatherCycle"),"paused",LP:GetAttribute("AutoRollPaused"),"on",LP:GetAttribute("AutoRollOn"),"camp",T.campFirst,"crate",SAB.CRATE.waiting,"mode",tostring(T.mode):sub(1,90))
