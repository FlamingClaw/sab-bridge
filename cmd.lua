--id:1798323884966
--to:PINKYSAYSG
local G=getgenv() local Pl=game.Players local S,T=G.SAB,G.SAB_TEAM local id={}
G.PTO2={id=id,t0=os.time(),ev={}} local O=G.PTO2 local folder=S.S.plot.Parent
local function num(p,k) return tonumber(p:GetAttribute(k)) or 0 end
task.spawn(function() local prev={} while G.PTO2 and G.PTO2.id==id and os.time()-O.t0<900 do pcall(function() local now=workspace:GetServerTimeNow()
 local cur={} for _,pl in ipairs(folder:GetChildren()) do local ws=pl:FindFirstChild("WaxStations") for _,st in ipairs(ws and ws:GetChildren() or {}) do local q=st:GetAttribute("HasSquishy") and st:GetAttribute("PourId") if q then local p=Pl:GetPlayerByUserId(st:GetAttribute("PourOwner") or 0) if p then local c=cur[p.Name] or {l={}} cur[p.Name]=c c.l[q]={(st:GetAttribute("PourEnd") or 0),T.maybeDerbyWax(T.waxName(st)),st.Name} c.lw,c.sw,c.ws=num(p,"PetLongWax"),num(p,"PetSocialWax"),num(p,"PetWaxSpeed") end end end end
 for n,c in pairs(cur) do local b=prev[n] if b then local s={} local k=0 for q,e in pairs(c.l) do local f=b.l[q] if f and math.abs(e[1]-f[1])>1 and k<4 then k=k+1 s[#s+1]=(e[2] and "L" or "B")..("%.0f>%.0f"):format(f[1]-now,e[1]-now) end end if (#s>0 or b.lw~=c.lw or b.sw~=c.sw) and #O.ev<600 then O.ev[#O.ev+1]=("%.1f %s lw%.2f>%.2f sw%.2f>%.2f %s"):format(now-O.t0,n,b.lw,c.lw,b.sw,c.sw,table.concat(s," ")) end end end prev=cur end) task.wait(0.25) end end) print(B.me,"obs2 on")
