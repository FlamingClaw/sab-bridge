--id:1798323510254
--to:all
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local ok,r=pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State") end)
local st=type(r)=="table" and (r.state or r) or {}
local c={} for _,e in ipairs(st.entries or {}) do local g=tostring(e.glaze or "") local k=e.name:gsub("Butter$","").."|"..(g=="" and "-" or g) c[k]=(c[k] or 0)+1 end
local o={} for k,v in pairs(c) do o[#o+1]=k.."="..v end table.sort(o)
print(B.me,os.date("%H:%M:%S"),"STACK",table.concat(o," "))
local s={} for _,e in ipairs(st.stored or {}) do if tostring(e.glaze or "")~="" or T.BEST and e.name:lower():gsub("butter$","")==T.BEST then s[#s+1]=e.name.."|"..tostring(e.glaze).."x"..tostring(e.count or 1) end end
print("STORED",table.concat(s," "):sub(1,300))
local a={} for k,v in pairs(LP:GetAttributes()) do local l=k:lower() if l:find("glaze") or l:find("petwax") or l:find("petlong") or l:find("headstart") or l:find("rolls") or l:find("pull") or l:find("luck") then a[#a+1]=k.."="..tostring(v) end end table.sort(a) print("ATTR",table.concat(a," "):sub(1,900))
local tt={} for k,v in pairs(S.CFG) do if tostring(k):find("^Team") then tt[#tt+1]=k.."="..tostring(v) end end table.sort(tt) print("TEAMS",table.concat(tt," "):sub(1,500))
print("INC",LP:GetAttribute("IncomePerSecond"),LP:GetAttribute("SteadyIncomePerSecond"),"TMcur",S.TM.cur,"rates",T.rates and T.rates.text or "")
local D=T.clan and T.clan.derby print("ME dpts",T.clan and T.clan.derbyMine,"dwh",T.dw.helped,"placed",T.dw.placed,"live",T.dw.live)
local w={} for _,x in ipairs(S.S.plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy") and (T.waxName(x) or ""):find("FireNoodles") then w[#w+1]=math.floor((x:GetAttribute("PourEnd") or 0)-(x:GetAttribute("PourStart") or 0)) end end table.sort(w) print("FN total s",table.concat(w,","))
local at={} for _,x in ipairs(S.S.plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy") then for k,v in pairs(x:GetAttributes()) do at[#at+1]=k.."="..tostring(v) end break end end print("ST",table.concat(at," "):sub(1,500))
