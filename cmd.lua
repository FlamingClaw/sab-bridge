--id:1798408014688
--to:all
local G=getgenv() local T,LP,S=G.SAB_TEAM,game.Players.LocalPlayer,G.SAB local RS=game.ReplicatedStorage
print("=== "..B.me,os.date("%H:%M:%S"))
local St=game:GetService("Stats") local sum=0 for _,e in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(e) end) if ok then sum=sum+v end end
print("MEM",("%.1f"):format(St:GetTotalMemoryUsageMb()),"tagsum",math.floor(sum),"PF.mem",math.floor(S.PF.mem),"peak",("%.2f"):format(S.PF.memPeak))
local h=readfile("SAB/stats/"..T.me..".csv") local days={} for l in h:gmatch("[^\n]+") do local t,m=l:match("^(%d+),.*,(%d+)$") if t then local d=os.date("%m-%d",tonumber(t)) days[d]=math.max(days[d] or 0,tonumber(m)) end end local o={} for d,m in pairs(days) do o[#o+1]=d..":"..m end table.sort(o) print("MAXMEM",table.concat(o," "))
local d=S.PX.data() local eq={} for _,x in ipairs(d.equipped or {}) do eq[tostring(x)]=true end o={} for _,p in ipairs(d.pets or {}) do if eq[tostring(p.id)] then o[#o+1]=(p.variant or "").." "..p.name end end print("WORN",S.TM.cur,table.concat(o,", "),"teams",tostring(d.teams and #d.teams))
local ok,r=pcall(function() return RS.Remotes.EditStack:InvokeServer("State",nil) end)
local cnt,lim={},{} local SI=require(RS.Modules.SquishyInfo) local function walk(x,dep,path) if type(x)~="table" or dep>5 then return end local n=x.name or x.n or x.squishy if type(n)=="string" and SI[n] then local w=(tonumber(x.count) or 1) cnt[path]=(cnt[path] or 0)+w if SI[n].rarity=="Limited" then lim[path..":"..n]=(lim[path..":"..n] or 0)+w end end for k,v in pairs(x) do walk(v,dep+1,type(k)=="string" and k or path) end end if ok then walk(r,0,"root") end
o={} for k,v in pairs(cnt) do o[#o+1]=k.."="..v end print("STACK",table.concat(o," ")) o={} for k,v in pairs(lim) do o[#o+1]=k.."="..v end print("LIMITED",table.concat(o," "))
print("DW",T.dw.msg) print("POOR",T.rates and T.rates.dph,"TM",S.TM.finished,S.TM.glazed,"rolls",S.S.rolls,"x11",T.x11.msg)
local P=0 for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") and T.dw.ids[tostring(st:GetAttribute("PourId") or "")] then o[#o+1]=math.floor((st:GetAttribute("PourEnd") or 0)-workspace:GetServerTimeNow()) end end table.sort(o,function(a,b) return tonumber(a)and tonumber(b) and a<b end) print("LEFT",table.concat(o," "))
print("OFFFILE",tostring(select(2,pcall(readfile,"SAB/going_offline.txt"))):sub(1,80),"share",tostring(select(2,pcall(readfile,"SAB/team_derbyshare.txt"))):sub(1,120))
if T.role=="main" then print("WEATHER",tostring(RS:GetAttribute("WeatherCycle")):sub(1,300)) print("FILL",T.fill.best,T.fill.inStack,T.fill.glazed) local c=LP.PlayerGui.MainGui:FindFirstChild("ClansGui") print("ClansGui",c and tostring(c.Visible)) end
