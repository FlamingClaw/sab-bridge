--id:1798277310875
--to:all
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local St=game:GetService("Stats")
local ok,s=pcall(readfile,"SAB/going_offline.txt") s=ok and s or "none" local t=tonumber(s:match("t=(%d+)"))
local by={} for _,k in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local v=St:GetMemoryUsageMbForTag(k) if v>15 then by[#by+1]=k.Name.."="..math.floor(v) end end
print(B.me,os.date("%H:%M:%S"),"memTot",math.floor(St:GetTotalMemoryUsageMb()),"lua",math.floor(gcinfo()/1024),table.concat(by," "),"wax",LP:GetAttribute("WaxingCount"),"glazed",T.fill.glazed,"| offline file:",s:gsub("\n"," "):sub(1,120),t and os.date("%d %H:%M:%S",t) or "","| glazeHere",tostring(T.glazeHere))
