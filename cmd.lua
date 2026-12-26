--id:1798325224616
--to:all
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local a={} for k,v in pairs(LP:GetAttributes()) do local l=k:lower() if l:find("glaz") or l:find("guarant") or l:find("^pet") then a[#a+1]=k.."="..tostring(v) end end table.sort(a)
print(B.me,os.date("%H:%M:%S"),"placed",T.dw.placed,"helps",T.dw.helped,"live",T.dw.live,"dpts",T.clan.derbyMine,"placedAt",T.dw.onAt,table.concat(a," "):sub(1,1100))
local ok,e=pcall(function() local c={} local FU=S.FU local L=FU.owned and FU.owned() or FU.pets or (T.petList and T.petList()) or {} for _,p in pairs(L) do local n=tostring(p.name or p.pet or p.id) if n:find("Snail") or n:find("Swan") or n:find("Tricer") then c[n]=(c[n] or 0)+1 end end local o={} for k,v in pairs(c) do o[#o+1]=k.."="..v end print("PETS",table.concat(o," ")) end) if not ok then print("pets?",e) end
