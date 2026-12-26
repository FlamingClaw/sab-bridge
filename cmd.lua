--id:1798321879355
--to:FlamedYou2,o_oFlame3
local LP=game.Players.LocalPlayer local a={} for k,v in pairs(LP:GetAttributes()) do local l=k:lower() if l:find("finish") or l:find("credit") or l:find("skip") or l:find("free") then a[#a+1]=k.."="..tostring(v) end end table.sort(a) print(B.me,"LP",table.concat(a," "))
local S=getgenv().SAB.S local ws=S.plot.WaxStations local n=0
for _,st in ipairs(ws:GetChildren()) do for _,p in ipairs(st:GetDescendants()) do if p:IsA("ProximityPrompt") and n<4 then n=n+1 print("  ",st.Name,p.Name,p:GetFullName():match("WaxStations%.(.*)"),"en",p.Enabled,"obj",p.ObjectText,"act",p.ActionText,"hold",p.HoldDuration,"dist",p.MaxActivationDistance) local at={} for k,v in pairs(p:GetAttributes()) do at[#at+1]=k.."="..tostring(v) end print("     attrs",table.concat(at," ")) for _,c in ipairs(getconnections and {} or {}) do end end end end
local st=ws:GetChildren()[1] local at={} for k,v in pairs(st:GetAttributes()) do at[#at+1]=k.."="..tostring(v) end table.sort(at) print("  station attrs",table.concat(at," "):sub(1,500))
