--id:1798523322620
--to:o_oFlame3
-- read only: how each running wax's countdown jumps when pets change; what is worn when a glaze wax lands
local S,T=getgenv().SAB,getgenv().SAB_TEAM local LP=game.Players.LocalPlayer local TM,PX=S.TM,S.PX
local SI=require(game.ReplicatedStorage.Modules.SquishyInfo) local ws=S.S.plot.WaxStations local t0=os.clock()
local function attr() return string.format("ws%.2f lw%.2f so%.2f gl%.2f",LP:GetAttribute("PetWaxSpeed") or 0,LP:GetAttribute("PetLongWax") or 0,LP:GetAttribute("PetSocialWax") or 0,LP:GetAttribute("PetGlazeBonus") or 0) end
local function snap() local o={} for _,s in ipairs(ws:GetChildren()) do local l=TM.left(s) if l and s:GetAttribute("HasSquishy") then local v=SI[T.waxName(s) or ""] or {} o[s.Name..s:GetAttribute("PourId")]={l=l,d=v.waxDuration or 0,n=T.waxName(s),s=s,id=s:GetAttribute("PourId"),c=os.clock()} end end return o end
print("##",B.me,"start",TM.finished,TM.glazed,TM.gSeen)
local prev,pa=snap(),attr() local lines={} local land={}
while os.clock()-t0<172 do task.wait(0.25)
 local a=attr()
 if a~=pa then local before=prev task.wait(1.3) local now_=snap() local L,M={},{} for k,x in pairs(now_) do local b=before[k] if b and b.l>120 then local r=(b.l-(x.c-b.c))/x.l if x.d>=3600 then L[#L+1]=string.format("%.2f",r) else M[#M+1]=string.format("%.2f",r) end end end
  lines[#lines+1]=string.format("%s %s -> %s (%s) | 1h+: %s | shorter: %s",os.date("%M:%S"),pa,a,tostring(TM.cur),table.concat(L," "),table.concat(M," ")) pa=attr() end
 for k,x in pairs(prev) do if x.d>=3600 and x.s:GetAttribute("PourId")~=x.id and not land[k] then land[k]=true lines[#lines+1]=string.format("%s LONG DONE st %s %s cur %s",os.date("%M:%S"),x.s.Name,x.n,tostring(TM.cur)) local g0=TM.gSeen task.spawn(function() local o={} for i=1,14 do o[#o+1]=string.format("%.1f:%.2f",i*0.5,LP:GetAttribute("PetGlazeBonus") or 0) task.wait(0.5) end task.wait(2) lines[#lines+1]=os.date("%M:%S").." landing glaze "..table.concat(o," ").." gSeen "..tostring(g0).."->"..tostring(TM.gSeen).." fin "..TM.finished.." gl "..TM.glazed end) end end
 local n=snap() for k,x in pairs(prev) do if not n[k] and x.s:GetAttribute("PourId")==x.id then n[k]=x end end prev=n end
for _,l in ipairs(lines) do print(l) end
