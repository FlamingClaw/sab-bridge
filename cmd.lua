--id:1798925920253
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local RS=game:GetService("ReplicatedStorage")
-- roll meter: names by server animation event, 50 s
local c0=os.clock() local cnt,n={},0
local con=RS.Remotes.SquishyRollAnimation.OnClientEvent:Connect(function(nm) n=n+1 nm=tostring(nm) cnt[nm]=(cnt[nm] or 0)+1 end)
local lg=T.log or {} local o={}
for _,l in ipairs(lg) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) local h,m=l:match("^(%d%d):(%d%d)") h=tonumber(h) m=tonumber(m) if h and ((h==12 and m>=40) or h==13) and not l:find("was stuck") then o[#o+1]=l end end
print(B.me,os.date("%H:%M:%S"),"teamlog",#lg,"12:40-13:59",#o) for i=1,math.min(#o,22) do print("   ",o[i]:sub(1,200)) end
-- stack content by name / glaze
local P=S.S.plot local st={} for _,d in ipairs(P and P:GetDescendants() or {}) do local nm=d.Name if d.Parent and tostring(d.Parent.Name):lower():find("stack") and nm:find("Butter") then local k=nm..":"..tostring(d:GetAttribute("Glaze") or "") st[k]=(st[k] or 0)+1 end end
local q={} for k,v in pairs(st) do q[#q+1]=k.."="..v end table.sort(q) local s=table.concat(q," ") for i=1,math.min(#s,800),270 do print("  STK",s:sub(i,i+269)) end
local k={} for a,b in pairs(T.fill) do k[#k+1]=tostring(a).."="..tostring(b):sub(1,40) end table.sort(k) print("  FILL",table.concat(k," "):sub(1,480))
task.wait(45-(os.clock()-c0)) con:Disconnect()
local r={} for a,b in pairs(cnt) do r[#r+1]=a.."="..b end table.sort(r) print("  ROLLS",n,("%.1f/min"):format(n/(os.clock()-c0)*60),table.concat(r," "):sub(1,400))
