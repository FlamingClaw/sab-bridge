--id:1798276579016
--to:all
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local S,TM=SAB.S,SAB.TM
local function a(k) return LP:GetAttribute(k) end
local St=game:GetService("Stats")
local n,t0=0,os.clock() local c=game:GetService("RunService").RenderStepped:Connect(function() n=n+1 end) task.wait(4) c:Disconnect()
local f,real=T.freeStations()
print(B.me,os.date("%H:%M:%S"),"v"..T.version,"fps",("%.1f"):format(n/(os.clock()-t0)),"memTot",math.floor(St:GetTotalMemoryUsageMb()),"lua",math.floor(gcinfo()/1024),"luaHeapTag",math.floor(St:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.LuaHeap)),"up",math.floor(workspace.DistributedGameTime/60).."m","ping",math.floor(LP:GetNetworkPing()*2000))
print(" inc",("%.4g"):format(a("IncomePerSecond") or 0),"steady",tostring(a("SteadyIncomePerSecond")),"wax",a("WaxingCount"),"/",a("WaxStations"),"free",f,real,"held",tostring(a("SquishyEquipped")),"pad",tostring(T.padName()),"pulls",T.dp.pulls,"best",T.fill.best,"inStack",tostring(T.fill.inStack),"glazed",tostring(T.fill.glazed),"entries",T.fill.entries,"cap",T.fill.cap,"off",tostring(T.off.on),tostring(T.off.away),"run",tostring(S.running))
print(" team cur",TM.cur,"want",TM.want,"editing",tostring(TM.editing),"|",tostring(TM.msg),"| N",SAB.CFG.TeamNormal,"W",SAB.CFG.TeamWax,"G",SAB.CFG.TeamGlaze,"F",SAB.CFG.TeamFull)
local list,d=TM.teams() local nm={} for _,p in ipairs(d.pets or {}) do nm[tostring(p.id or p.uid)]=((p.variant and p.variant~="" and p.variant~="Normal") and p.variant:sub(1,1).."." or "")..tostring(p.name) end
local function nms(l) local o={} for _,i in ipairs(l or {}) do o[#o+1]=nm[tostring(i)] or "?" end table.sort(o) return table.concat(o,",") end
print(" worn",#(d.equipped or {}),nms(d.equipped)) for _,t in ipairs(list) do print("  T["..t.name.."]",nms(t.pets)) end
print(" gifts",(tostring(a("GuildPetGifts")):gsub("\n"," ; ")):sub(1,200),"| shr",T.shr.sig)
print(" mode",tostring(T.mode):sub(1,140),"| reason",tostring(S.reason):sub(1,80))
