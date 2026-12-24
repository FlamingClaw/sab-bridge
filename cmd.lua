--id:1798117402315
--to:all
local G=getgenv() local T,S0=G.SAB_TEAM,G.SAB
B.post("all",table.concat(S0.logAll or {},"\n"))
if T.me=="o_oFlame3" then
 local o={} for _,f in ipairs(listfiles("SAB/team")) do local n=tostring(f):match("([^/\\]+)$") o[#o+1]=n if n:find("stall_") or n:find("advent_hand") or n:find("derbypull_off") or n:find("shop_") then o[#o+1]="   >> "..tostring(readfile(f)):gsub("\n"," | ") end end
 pcall(function() o[#o+1]="hand >> "..readfile("SAB/team/advent_hand.txt") end)
 pcall(function() for _,f in ipairs(listfiles("SAB/team_asks")) do o[#o+1]=tostring(f).." >> "..readfile(f) end end)
 pcall(function() o[#o+1]="ref >> "..readfile("SAB/boot_ref.txt") end)
 B.post("files",table.concat(o,"\n"))
end
local ok,v=pcall(function() return game:GetService("ReplicatedStorage").Remotes.EditStack:InvokeServer("State",nil) end)
local st=ok and v and v.state if st then local c={} for _,e in ipairs(st.entries) do local k=e.name.."/"..(e.glaze or "") c[k]=(c[k] or 0)+1 end local l={} for k,n in pairs(c) do l[#l+1]=k.."="..n end table.sort(l) out("stack",table.concat(l,", ")) local s={} for _,e in ipairs(st.stored or {}) do s[#s+1]=e.name.."/"..(e.glaze or "").."x"..tostring(e.count) end out("stored",#s, table.concat(s,", "):sub(1,500)) end
local LP=game:GetService("Players").LocalPlayer
out("inc",LP:GetAttribute("IncomePerSecond"),"cash",T.money(),"boost",LP:GetAttribute("CampfireBoost"))
local ns=workspace:FindFirstChild("NightSeats") out("NightSeats",ns,"PresentsReady",LP:GetAttribute("PresentsReady"),"extras",LP:GetAttribute("PresentsExtras"))
local W={} for _,w in ipairs(S0.S.plot.WaxStations:GetChildren()) do if w:GetAttribute("HasSquishy") then for _,d in ipairs(w:GetDescendants()) do if d:IsA("Model") and d.Name:find("Butter") then W[d.Name]=(W[d.Name] or 0)+1 break end end end end out("waxing",B.ser(W))
local r=game:GetService("ReplicatedStorage").Remotes.AdventAction:InvokeServer("state") out("advent",r and r.openedCount,r and r.today,"ready",r and r.butterReady,"butter",r and r.butter,"reach",r and r.reachable)
local c=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local d=c and c.data if d then out("bankstate",B.ser({cap=d.bank and d.bank.captain,vice=d.bank and d.bank.vice,viceOff=d.bank and d.bank.viceOff,goal=d.bank and d.bank.goal,up=d.bank and d.bank.up}),"role",d.clan and d.clan.myRole,"xp",d.clan and d.clan.xp,"to",d.clan and d.clan.xpTo) if T.me=="o_oFlame3" and d.clan then local m={} for _,x in pairs(d.clan.members or {}) do m[#m+1]=tostring(x.name or x.un or x.n or x.u).."/"..tostring(x.role) end out("members",table.concat(m,", ")) local ks={} for k in pairs(d.clan) do ks[#ks+1]=tostring(k) end out(table.concat(ks,",")) end end
