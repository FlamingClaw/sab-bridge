--id:1798894279615
--to:all
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local OUT={} getgenv().RLM={done=false,out=OUT} local function print(...) local t={...} for i=1,select('#',...) do t[i]=tostring(t[i]) end OUT[#OUT+1]=table.concat(t,' ') end
local ME=B.me
task.spawn(function() local okk,er=pcall(function()
local RS=game:GetService("ReplicatedStorage") local DUR=420
local function key(n) return (tostring(n or ""):lower():gsub("butter$",""):gsub("%W","")) end
local isMain=T.role=="main"
local R={} local lastN local phase={} local long={} local cur={}
local c=RS.Remotes.SquishyRollAnimation.OnClientEvent:Connect(function(n) R[#R+1]={os.clock(),tostring(n)} end)
local t0=os.clock() local d0=os.date("%H:%M:%S")
local u0,p0,h0,b0,pl0=T.unstick.pulls,T.dp.pulls,T.hu.pulls,S.S.bought or 0,S.S.placed or 0
local pts0 if isMain then pcall(function() local v=RS.Remotes.ClanRequest:InvokeServer("state") pts0=v.data.gw.derby.points end) end
local tPts=os.clock()
local held,hSum,hN,hMax=nil,0,0,0 local buyT,buySum,buyN=nil,0,0
local walk,prev=0,nil local lastT=t0 local ticks=0
local en,readySum=nil,0 local st={} -- state seconds
local gapState={} local nR=0 local gaps={}
local stuck,unst={},u0
while os.clock()-t0<DUR do
 local now=os.clock() local dt=now-lastT lastT=now ticks=ticks+1
 local h=LP:GetAttribute("SquishyEquipped") if h=="" then h=nil end
 local b=S.S.busy and tostring(S.S.busyText) or "-"
 if b:find("buying") and not buyT then buyT=now end
 if h and not held then held=now end
 if not h and held then local d=now-held hSum=hSum+d hN=hN+1 hMax=math.max(hMax,d) held=nil if buyT then buySum=buySum+(now-buyT) buyN=buyN+1 buyT=nil end end
 if not h and buyT and now-buyT>6 and not b:find("buying") then buyT=nil end
 local hrp=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
 local hum=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
 if hum and hum.MoveDirection.Magnitude>0.1 then walk=walk+dt end
 local lp=S.QX.lever() local pe=lp and lp.Enabled
 if pe then readySum=readySum+dt end
 local pn=T.padName() local w=pn and (S.IX.want(key(pn)) or S.CFG.Targets[key(pn)]) and true or false
 local seated=hum and hum.Sit
 local k=(h and "hand:"..(b~="-" and b or "idle") or b~="-" and b or (seated and "seated" or (isMain and (LP:GetAttribute("AutoRollPaused") and "PAUSED " or "rolling ") or "idle ")..(pn and (w and "pad=wanted" or "pad=other") or "pad empty")))
 st[k]=(st[k] or 0)+dt
 if #R~=nR then
  if nR>0 then gaps[#gaps+1]={R[#R][1]-R[nR][1],R[nR][2],gapState,os.date("%H:%M:%S"),T.unstick.pulls-unst} end
  unst=T.unstick.pulls gapState={} nR=#R
 end
 gapState[k]=(gapState[k] or 0)+dt
 task.wait(0.05)
end
c:Disconnect() local el=(os.clock()-t0)/60
local pts=""
if isMain then pcall(function() local v=RS.Remotes.ClanRequest:InvokeServer("state") local m=(os.clock()-tPts)/60 local old={} for _,p in ipairs(pts0) do old[tostring(p.u)]=p end local nm={} for _,p in ipairs(game.Players:GetPlayers()) do nm[tostring(p.UserId)]=p.Name end for _,p in ipairs(v.data.gw.derby.points) do local o,n=old[tostring(p.u)],nm[tostring(p.u)] if o and n then local s="" for a,x in pairs(p.k or {}) do local y=(o.k or {})[a] or 0 if x~=y then s=s..a.."="..("%.1f "):format((x-y)/m) end end pts=pts..n:sub(1,6)..": "..s.."| " end end end) end
local g={} for _,x in ipairs(gaps) do g[#g+1]=x[1] end table.sort(g) local function q(p) return g[math.max(1,math.ceil(#g*p))] or 0 end
local ug,un,ung,unn,wg,wn=0,0,0,0,0,0
for _,x in ipairs(gaps) do if x[5]>0 then ug=ug+x[1] un=un+1 else ung=ung+x[1] unn=unn+1 end end
print(ME,d0,("rolls %d = %.1f/min"):format(#R,#R/el),("gap p10 %.2f med %.2f p90 %.2f"):format(q(.1),q(.5),q(.9)),("lost over median %.0fs"):format((function() local s=0 for _,x in ipairs(g) do s=s+math.max(0,x-q(.5)) end return s end)()),"ticks/s",math.floor(ticks/el/60),"rspd",tostring(LP:GetAttribute("PetRollSpeed")))
print("  unstick",T.unstick.pulls-u0,("gaps with unstick n=%d avg %.1f | without avg %.2f"):format(un,un>0 and ug/un or 0,unn>0 and ung/unn or 0),"bought",(S.S.bought or 0)-b0,"placed",(S.S.placed or 0)-pl0,("buy+place n=%d avg %.1fs"):format(buyN,buyN>0 and buySum/buyN or 0),("hand n=%d avg %.1f max %.1f"):format(hN,hN>0 and hSum/hN or 0,hMax),("walk %.0fs"):format(walk),("lever ready %.0fs"):format(readySum))
local o={} for k,v in pairs(st) do o[#o+1]={v,k} end table.sort(o,function(a,b) return a[1]>b[1] end) local s="  time:" for i=1,math.min(9,#o) do s=s.." "..o[i][2].." "..math.floor(o[i][1]).."s;" end print(s:sub(1,295))
table.sort(gaps,function(a,b) return a[1]>b[1] end)
for i=1,math.min(isMain and 9 or 5,#gaps) do local x=gaps[i] local o={} for k,v in pairs(x[3]) do o[#o+1]={v,k} end table.sort(o,function(a,b) return a[1]>b[1] end) local s="" for j=1,math.min(4,#o) do s=s..o[j][2].." "..("%.1f"):format(o[j][1]).."; " end print("  gap",("%.1f"):format(x[1]),x[4],"after",x[2],x[5]>0 and "UNSTICK" or "",s:sub(1,200)) end
if pts~="" then for x in pts:gmatch("[^|]+") do print("  pts/min",x) end end

end) if not okk then OUT[#OUT+1]='ERR '..tostring(er) end getgenv().RLM.done=true end)

