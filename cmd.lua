--id:1798894185487
--to:all
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
print(B.me,os.date("%m-%d %H:%M:%S"),"v"..tostring(T.version),"role",T.role,"AR",tostring(LP:GetAttribute("AutoRollOn")),"stop",tostring(LP:GetAttribute("AutoRollStop")),"paused",tostring(LP:GetAttribute("AutoRollPaused")),"rspd",tostring(LP:GetAttribute("PetRollSpeed")),"upulls",T.unstick.pulls,"dp",T.dp.pulls,"hu",T.hu.pulls,"share",tostring(T.dw.share),"on",tostring(T.dw.on),"wax",tostring(LP:GetAttribute("WaxingCount")),"free",T.freeStations(),"full",tostring(T.full),"best",tostring(T.BEST))
print("  rules",tostring(LP:GetAttribute("AutoRollRules")):sub(1,280))
local t={} for k,v in pairs(S.CFG.Targets or {}) do if v then t[#t+1]=k end end print("  targets",table.concat(t,","):sub(1,280))
local c={} local L=T.log or {} local n=0 for _,x in ipairs(L) do local p=tostring(x):match("was stuck %((.-)%)") if p then c[p]=(c[p] or 0)+1 n=n+1 end end
local o={} for k,v in pairs(c) do o[#o+1]=v.." "..k end table.sort(o,function(a,b) return tonumber(a:match("^%d+"))>tonumber(b:match("^%d+")) end)
print("  log n",#L,"first",tostring(L[1]):sub(1,60),"last",tostring(L[#L]):sub(1,60)) print("  stuck",n,table.concat(o,"; "):sub(1,280))
