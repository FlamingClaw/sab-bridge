--id:1798277070963
--to:all
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local TM=SAB.TM
local function a(k) return LP:GetAttribute(k) end local St=game:GetService("Stats")
local n,t0,worst,last=0,os.clock(),0,os.clock() local c=game:GetService("RunService").RenderStepped:Connect(function() n=n+1 local x=os.clock() worst=math.max(worst,x-last) last=x end) task.wait(10) c:Disconnect()
local f,real=T.freeStations()
print(B.me,os.date("%H:%M:%S"),"fps",("%.1f"):format(n/(os.clock()-t0)),"worst frame ms",math.floor(worst*1000),"memTot",math.floor(St:GetTotalMemoryUsageMb()),"lua",math.floor(gcinfo()/1024),"tag",math.floor(St:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.LuaHeap)))
print(" inc",("%.4g"):format(a("IncomePerSecond") or 0),"steady",("%.4g"):format(tonumber(a("SteadyIncomePerSecond")) or 0),"wax",a("WaxingCount"),"free",f,real,"held",tostring(a("SquishyEquipped")),"pulls",T.dp.pulls,"best",T.fill.best,"inStack",tostring(T.fill.inStack),"glazed",tostring(T.fill.glazed),"cur",TM.cur,"want",TM.want,"|",tostring(TM.msg))
print(" T.errs",T.errs and #T.errs or 0,"H",T.health and tostring(T.health.own and #T.health.own) or "-","logN",SAB.S.logN)
local ok,s=pcall(readfile,"SAB/stats/"..B.me..".csv") local L=ok and s:split("\n") or {} local p
for i,l in ipairs(L) do local t=tonumber(l:match("^(%d+)")) if t then if p and t-p>3600 then for j=math.max(1,i-2),i do local tt=tonumber(L[j]:match("^(%d+)")) print("  gap",os.date("%d-%H:%M",tt),L[j]:sub(12)) end end p=t end end
for i=#L-2,#L do if L[i] and #L[i]>5 then print("  last",os.date("%d-%H:%M",tonumber(L[i]:match("^(%d+)"))),L[i]:sub(12)) end end
local by,o={},{} for _,m in ipairs(game:GetService("LogService"):GetLogHistory()) do if m.messageType==Enum.MessageType.MessageError then local k=m.message:sub(1,130):gsub("\n"," ") by[k]=(by[k] or 0)+1 end end for k,v in pairs(by) do o[#o+1]={v,k} end table.sort(o,function(x,y) return x[1]>y[1] end) print(" console errors kinds",#o) for i=1,math.min(4,#o) do print("  E x"..o[i][1],o[i][2]) end
for i=1,#SAB.logAll do local x=tostring(SAB.logAll[i]) if x:lower():find("rror") or x:find("no glaze") or x:find("GLAZ") or x:find("wax done") or x:find("could not") or x:find("not finishing") or x:find("timed out") or x:find("fail") then print("  L",x:sub(1,130)) end end
