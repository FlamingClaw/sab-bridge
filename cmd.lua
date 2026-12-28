--id:1798494448375
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,trashgame6o9,Trashgame6o9o
local st=game:GetService("Stats") local t={} for _,e in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok,v=pcall(function() return st:GetMemoryUsageMbForTag(e) end) if ok then t[#t+1]={e.Name,v} end end table.sort(t,function(a,b) return a[2]>b[2] end)
local o={} for i=1,5 do o[i]=t[i][1].." "..math.floor(t[i][2]) end print(B.me,"up h",string.format("%.1f",workspace.DistributedGameTime/3600),table.concat(o," | "))
