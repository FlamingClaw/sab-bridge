--id:1798409115712
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local St=game:GetService("Stats") local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local RS=game:GetService("RunService")
local s,o=0,{} for _,t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(t) end) if ok and v then s=s+v if v>9 then o[#o+1]=t.Name.."="..math.floor(v) end end end
local hmin,hmax=1e9,0 local t0=os.clock() while os.clock()-t0<20 do task.wait() local h=gcinfo() if h<hmin then hmin=h end if h>hmax then hmax=h end end
local n=0 for _ in pairs(SAB.PF.unseen) do n=n+1 end
local function cc(sig) local k=0 for _,c in ipairs(getconnections(sig)) do if c.Enabled~=false then k=k+1 end end return k end
print(B.me,os.date("!%H:%M:%S",os.time()-21600),"tagSum",math.floor(s),"heap min/max MB",math.floor(hmin/1024),math.floor(hmax/1024),"inst",St.InstanceCount,"PG",#game.Players.LocalPlayer.PlayerGui:GetDescendants(),"RS",#game:GetService("ReplicatedStorage"):GetDescendants(),"ws",#workspace:GetDescendants(),"UI",#SAB.sg:GetDescendants(),"unseen",n,"Render",cc(RS.RenderStepped),"HB",cc(RS.Heartbeat),"errs",#(T.errs or {}),"tops",SAB.S.running,"hangs",tostring(SAB.S.hangs),"reload",tostring(T.fz.reloadAt)) print(" tags",table.concat(o," "))
