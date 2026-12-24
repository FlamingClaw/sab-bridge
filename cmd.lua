--id:1798117288876
--to:all
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB local LP=game.Players.LocalPlayer local RS=game:GetService("ReplicatedStorage")
local o={}
for i,l in ipairs(SAB.logAll or {}) do o[#o+1]=(type(l)=="table" and (tostring(l.t or l[1])) or tostring(l)):sub(1,220) end
pcall(B.post,"logall",table.concat(o,"\n"))
-- stations: timer texts
local ws=SAB.S.plot and SAB.S.plot:FindFirstChild("WaxStations") local st={}
for _,s in ipairs(ws and ws:GetChildren() or {}) do if s:GetAttribute("HasSquishy") then
 local tx="?" for _,d in ipairs(s:GetDescendants()) do if d:IsA("TextLabel") and d.Text:match("%d+[hms:]") then tx=d.Text break end end
 local m="" for _,d in ipairs(s:GetDescendants()) do if d:IsA("Model") and d.Name:find("Butter$") then m=d.Name:gsub("Butter$","") break end end
 st[#st+1]=s.Name..":"..m:sub(1,14)..":"..tx end end
print(B.me,"log",#o,"| stations",table.concat(st," "))
local ok,at=pcall(function() local a=(ws:GetChildren()[1]):GetAttributes() local t={} for k,v in pairs(a) do t[#t+1]=k.."="..tostring(v):sub(1,30) end return table.concat(t,",") end) print(" attr",at)
-- paused share, 40 s, 10 Hz
local n,off,held,modes,run0,streak,mx=0,0,0,{},nil,0,0
local t0=os.clock()
while os.clock()-t0<40 do n=n+1 if not SAB.S.running then off=off+1 streak=streak+1 mx=math.max(mx,streak) modes[tostring(T.stepName)]=(modes[tostring(T.stepName)] or 0)+1 else streak=0 end if (LP:GetAttribute("SquishyEquipped") or "")~="" then held=held+1 end task.wait(0.1) end
local ms="" for k,v in pairs(modes) do ms=ms..k.."="..v.." " end
print(" samples",n,"paused",off,"maxstreak",mx,"in",ms,"held",held,"dp",T.dp.pulls,"rg",T.rg.n)
if T.role=="main" then local ok,b=pcall(readfile,"SAB/team/econ.txt") print(" econ",tostring(b):sub(1,1500)) print(" owed",tostring(select(2,pcall(readfile,"SAB/team/owed.txt"))):sub(1,300)) local ok,fs=pcall(listfiles,"SAB/team") for _,f in ipairs(fs) do local ok,b=pcall(readfile,f) print("  f",f,#tostring(b),tostring(b):sub(1,14):gsub("\n"," ")) end end
