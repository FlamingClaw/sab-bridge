--id:1798244970809
--to:FlamedYou2,trashgame6o9,PINKYSAYSG,Trashgame6o9o
do local G=getgenv() G.SAB_TEAM_DERBYWAX=nil local h=game:GetService("HttpService") local ok,H=pcall(function() return h:JSONDecode(readfile("SAB/derbyhist_seed.txt")) end)
if ok and type(H)=="table" and H.list and B.me~="FlamedYou2" then H.by={} G.SAB_DERBYHIST=H end end
-- baseline / test counters on this account: 1 s samples kept in getgenv().DWO (read only)
local G=getgenv() local LP=game.Players.LocalPlayer local id={} 
local r=G.SAB_TEAM.dp.pulls G.DWO={id=id,t0=os.time(),ids={},p0=r,rolls0=LP:GetAttribute("Rolls") or 0,glz=0,n=0,held={},log={}}
local O=G.DWO task.spawn(function() while G.DWO and G.DWO.id==id and os.time()-O.t0<5400 do local T,S=G.SAB_TEAM,G.SAB
 O.n=O.n+1 if S.TM.cur==S.CFG.TeamGlaze then O.glz=O.glz+1 end local h=LP:GetAttribute("SquishyEquipped") if h and h~="" then O.held[h]=(O.held[h] or 0)+1 end
 for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do local p=st:GetAttribute("HasSquishy") and st:GetAttribute("PourId") if p then local e=O.ids[p] if not e then local nm for _,c in ipairs(st.SquishyPlaceHolder:GetChildren()) do if c:IsA("Model") then nm=c.Name break end end if nm then e={n=nm,t=os.time(),st=st.Name,old=O.n<4,left0=(st:GetAttribute("PourEnd") or 0)-os.time()} O.ids[p]=e end end if e then e.last=os.time() e.long=st:GetAttribute("PourLong") local k=0 for x in tostring(st:GetAttribute("Helpers") or ""):gmatch("%d+") do k=k+1 if x=="471277440" then e.main=true end end if k>=3 and not e.full then e.full=os.time() end e.h=k end end end
 task.wait(1) end end) print(B.me,"observer on, pulls",r)
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/c5d75d92cb3a073ae2c278d2582ef84d8cec0282/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
