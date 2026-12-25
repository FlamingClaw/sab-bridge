--id:1798202893756
--to:all
local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local LP=game.Players.LocalPlayer
print("=",B.me,"v",T and T.version,"bridge",G.SAB_BRIDGE.version,"os",os.time(),"srv",math.floor(workspace:GetServerTimeNow()),"date",os.date("%a %H:%M %z"))
local S=SAB.S
print("running",S.running,"busy",S.busy,"reason",tostring(S.reason):sub(1,80),"hidden",S.hidden,"root",SAB.U.root.AbsoluteSize,"alt.vis",SAB.U.alt.Visible)
print("mode",T.mode,"tickAge",math.floor(os.clock()-T.tickAt),"fps",math.floor(SAB.PF.fps),"mem",math.floor(SAB.PF.mem),"gc",math.floor(gcinfo and gcinfo() or 0),"join age",math.floor(workspace.DistributedGameTime))
local mg=LP.PlayerGui:FindFirstChild("MainGui")
local v={} for _,c in ipairs(mg:GetChildren()) do if c:IsA("GuiObject") and c.Visible then v[#v+1]=c.Name..":"..math.floor(c.AbsoluteSize.X).."x"..math.floor(c.AbsoluteSize.Y) end end
print("MainGui",mg.Enabled,table.concat(v," "))
local v2={} for _,c in ipairs(LP.PlayerGui:GetChildren()) do if c:IsA("ScreenGui") and c.Enabled then local n=0 for _,k in ipairs(c:GetChildren()) do if k:IsA("GuiObject") and k.Visible and k.AbsoluteSize.X>200 and k.AbsoluteSize.Y>150 then n=n+1 end end if n>0 then v2[#v2+1]=c.Name.."("..n..")" end end end
print("ScreenGuis",table.concat(v2," "))
for _,n in ipairs{"PresentsGui","AwayButterGui","OfflineEarningsGui","BoostCardGui","UpdateLogGui"} do local g=mg:FindFirstChild(n) if g then local k={} for _,d in ipairs(g:GetDescendants()) do if d:IsA("GuiButton") then k[#k+1]=d:GetFullName():match("MainGui%.(.+)")..(d.Visible and "+" or "-") end end print(n,g.Visible,table.concat(k," "):sub(1,500)) end end
if B.me=="o_oFlame3" then
 local a={} for k,x in pairs(LP:GetAttributes()) do local s=tostring(x) a[#a+1]=k.."="..s:sub(1,60) end table.sort(a) B.post("attrs",table.concat(a,"\n"))
 local f={} for _,p in ipairs(listfiles("SAB/team")) do local ok,b=pcall(readfile,p) f[#f+1]=p.." "..(ok and #b or -1) end print(table.concat(f,"; "))
 local st=RS and nil
 local ok,aac=pcall(function() return require(game.ReplicatedStorage.AdminAbuseClient):GetState() end) print("AAC",ok,type(aac)=="table" and ser(aac,2,30) or aac)
 local w={} for k,x in pairs(workspace:GetAttributes()) do w[#w+1]=k.."="..tostring(x):sub(1,80) end table.sort(w) print("WS",table.concat(w,"; "))
 local r={} for k,x in pairs(game.ReplicatedStorage:GetAttributes()) do r[#r+1]=k.."="..tostring(x):sub(1,80) end table.sort(r) print("RS",table.concat(r,"; "):sub(1,1500))
 local ok,b=pcall(readfile,"SAB/team/"..B.me..".txt") print(b)
 print("derbyEnds",T.clan.derbyEnds,"xp",T.clan.xp,T.clan.xpTo,"lvl",T.clan.level,"bank",type(T.clan.bank)=="table" and T.clan.bank.bank)
 print("append",type(appendfile),"isfile",type(isfile),"delfile",type(delfile),"notif",type(rconsoleprint))
end
