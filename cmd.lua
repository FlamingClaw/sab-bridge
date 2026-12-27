--id:1798407591417
--to:all
local G=getgenv() local T,LP,S=G.SAB_TEAM,game.Players.LocalPlayer,G.SAB local RS=game.ReplicatedStorage local C,s=S.CFG,S.S
print("=== "..B.me,os.date("%H:%M:%S"))
local St=game:GetService("Stats") local sum,top=0,{} for _,e in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(e) end) if ok then sum=sum+v top[#top+1]={e.Name,v} end end table.sort(top,function(a,b) return a[2]>b[2] end)
local o={} for i=1,5 do o[i]=top[i][1].."="..math.floor(top[i][2]) end print("MEM total",("%.1f"):format(St:GetTotalMemoryUsageMb()),"tagsum",("%.0f"):format(sum),table.concat(o," "),"lua",math.floor((gcinfo and gcinfo() or collectgarbage("count"))/1024),"MEMLIMIT",tostring(T.MEMLIMIT))
o={} for k,v in pairs(LP:GetAttributes()) do if k:find("Present") or k:find("Daily") or k:find("Golden") or k:find("Ready") or k:find("Wrap") or k:find("Prize") or k:find("Offline") or k:find("Dice") then o[#o+1]=k.."="..tostring(v):sub(1,60) end end table.sort(o) print("RAW",table.concat(o," "))
if T.role=="main" then
 print("OPENAT",tostring(RS:GetAttribute("PresentsOpenAt")))
 pcall(function() local ix=S.IX ix.aac=ix.aac or require(RS:FindFirstChild("AdminAbuseClient")) local st=ix.aac:GetState() local q={} for k,v in pairs(st) do q[#q+1]=tostring(k).."="..tostring(v) end table.sort(q) print("ADMIN",table.concat(q," ")) end)
 for i,t in ipairs(T.DW_TIERS) do if i<=4 then print("TIER",i,t.rar,t.secs) end end
 print("dw.tier",T.dw.tier,"bad",T.dw.bad)
 local ws=s.plot.WaxStations local n=0 for _,st in ipairs(ws:GetChildren()) do if st:GetAttribute("HasSquishy") and n<6 then n=n+1 local q={} for k,v in pairs(st:GetAttributes()) do q[#q+1]=k.."="..tostring(v):sub(1,40) end table.sort(q) print("WS",st.Name,tostring(T.waxName(st)),table.concat(q," ")) end end
 local ok,v=pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local dd=ok and v.data or {}
 local function ser(x,dep) if type(x)~="table" then return tostring(x) end if dep<=0 then return "{..}" end local r={} for k,y in pairs(x) do if #r<30 then r[#r+1]=tostring(k).."="..ser(y,dep-1) end end table.sort(r) return "{"..table.concat(r,",").."}" end
 local ks={} for k,x in pairs(dd) do ks[#ks+1]=k..":"..type(x) end table.sort(ks) print("CLANKEYS",table.concat(ks," "))
 for k,x in pairs(dd) do if type(x)=="table" and k~="roster" and k~="members" and k~="shop" then print("CL."..k,ser(x,k=="gw" and 2 or 3):sub(1,900)) end end
 local L=S.logAll for i=math.max(1,#L-60),#L do local l=tostring(L[i]) if not l:find("TEAM") then print("CH",l:sub(1,150)) end end
 local a,b=pcall(function() return RS.Remotes.ClanRequest:InvokeServer("gw","top") end) print("TOP",ser(b,5):sub(1,1800))
end
local g=LP.PlayerGui:FindFirstChild("MainGui") if g then local vis={} for _,x in ipairs(g:GetChildren()) do if x:IsA("GuiObject") and x.Visible and x.Name:find("Gui") then vis[#vis+1]=x.Name end end print("VISGUI",table.concat(vis,","):sub(1,300)) end
print("TM",S.TM.finished,S.TM.glazed,S.TM.switches,"T.glazeHere",tostring(T.glazeHere)) print("AUTOEXEC",tostring(G.SAB_ALTBOOT or G.SAB_BOOT),"fpscap",tostring(T.FPS))
