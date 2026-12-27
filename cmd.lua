--id:1798409107894
--to:o_oFlame3
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer
for _,t in ipairs(T.DW_TIERS) do local n=0 for _ in pairs(t.keys) do n=n+1 end print(t.rar,t.secs,n) end
for _,l in ipairs(T.log) do l=tostring(l) if l:find("DERBY") or l:find("Derby") then print("  ",l:sub(1,190)) end end
for _,st in ipairs(getgenv().SAB.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") then local n=T.waxName(st) or "?" if not n:find("Fire") then local a={} for k,v in pairs(st:GetAttributes()) do a[#a+1]=k.."="..tostring(v):sub(1,30) end print(n,table.concat(a," ")) end end end
