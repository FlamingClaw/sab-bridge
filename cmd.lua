--id:1798323429202
--to:PINKYSAYSG
-- read-only: samples kept in getgenv().PTO for 45 min; touches nothing in the game
local G=getgenv() local Pl=game.Players local S,T=G.SAB,G.SAB_TEAM local id={}
G.PTO={id=id,t0=os.time(),w={},ord={},ev={},last={}} local O=G.PTO
local folder=S.S.plot.Parent local HS=game:GetService("HttpService")
local function nameOf(u) local p=u and Pl:GetPlayerByUserId(u) return p end
local function at(p) local a={} for k,v in pairs(p and p:GetAttributes() or {}) do if (k:find("^Pet") and (k:find("Wax") or k:find("Head") or k:find("Roll") or k:find("Income"))) and type(v)=="number" and v~=0 then a[k]=v end end
 local g=tostring(p and p:GetAttribute("GuildPetGifts") or "") a.g=g:match("socialHeadStart|[%d%.]+|([^|]+)") return a end
task.spawn(function() local first=true while G.PTO and G.PTO.id==id and os.time()-O.t0<2700 do local now=workspace:GetServerTimeNow()
 pcall(function()
 for _,p in ipairs(Pl:GetPlayers()) do local a=at(p) local k=("hs%s sh%s sw%s lw%s ws%s rs%s in%s g%s"):format(a.PetHeadStart or 0,a.PetSocialHeadStart or 0,a.PetSocialWax or 0,a.PetLongWax or 0,a.PetWaxSpeed or 0,a.PetRollSpeed or 0,a.PetIncomeMult or 0,tostring(a.g))
  if O.last[p.Name]~=k then O.last[p.Name]=k if #O.ev<3000 then O.ev[#O.ev+1]={now,p.Name,k} end end end
 local seen={}
 for _,pl in ipairs(folder:GetChildren()) do local ws=pl:FindFirstChild("WaxStations") for _,st in ipairs(ws and ws:GetChildren() or {}) do local q=st:GetAttribute("HasSquishy") and st:GetAttribute("PourId") if q then seen[q]=true local e=O.w[q]
  if not e then local nm=T.waxName(st) local p=nameOf(st:GetAttribute("PourOwner")) if p then e={o=p.Name,n=nm,t=now,l0=(st:GetAttribute("PourEnd") or 0)-now,old=first,a=at(p),L=st:GetAttribute("PourLong"),h=0} O.w[q]=e O.ord[#O.ord+1]=q end end
  if e then e.n=e.n or T.waxName(st) if st:GetAttribute("PourLong") then e.L=true end local h=0 for _ in tostring(st:GetAttribute("Helpers") or ""):gmatch("%d+") do h=h+1 end local l=(st:GetAttribute("PourEnd") or 0)-now
   if h>e.h then e.h=h e.th=now-e.t e.lh=l end e.lastL=l e.last=now end end end end
 for q,e in pairs(O.w) do if not seen[q] and not e.done then e.done=now-e.t end end
 end) first=false task.wait(0.4) end end)
print(B.me,"observer on",#folder:GetChildren(),"plots")
