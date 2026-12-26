--id:1798324901803
--to:all
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local RS=game.ReplicatedStorage
print(B.me,os.date("%H:%M:%S"),"dm",isfile(T.DMFILE) and readfile(T.DMFILE) or "-","dpts",T.clan.derbyMine,"dwpl",T.dw.placed,"h",T.dw.helped,"live",T.dw.live,"TM",S.TM and S.TM.cur,"camp",tostring(T.campFirst),"loaded",T.t0 or T.startedAt or "")
local ws={} for _,x in ipairs(S.S.plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy") then local s,e=x:GetAttribute("PourStart") or 0,x:GetAttribute("PourEnd") or 0 local h=0 for _ in tostring(x:GetAttribute("Helpers") or ""):gmatch("%d+") do h=h+1 end ws[#ws+1]=(T.waxName(x) or "?"):gsub("Butter$","")..":"..math.floor(e-s).."/"..math.floor(e-workspace:GetServerTimeNow()).."h"..h end end
print("WS",table.concat(ws," "))
local HF=T.hist or T.hf print("rates",T.rates and T.rates.text or "","histn",type(HF)=="table" and #HF or "")
local dd=T.clan.derby local q={} for k,v in pairs(dd or {}) do if type(v)~="table" then q[#q+1]=k.."="..tostring(v) else local z={} for a,b in pairs(v) do z[#z+1]=tostring(a).."="..(type(b)=="table" and (tostring(b.nm or b.n or b.u or "?")..":"..tostring(b.s or b.p or "?")) or tostring(b)) end q[#q+1]=k.."{"..table.concat(z,","):sub(1,300).."}" end end print("DERBY",table.concat(q," "):sub(1,1500))
local n=0 for i=#T.log,1,-1 do local l=T.log[i] l=type(l)=="table" and (l.t or l[1]) or tostring(l) if l:find("DERBY") or l:find("loaded") or l:find("glaz") then n=n+1 print("L",l:sub(1,180)) if n>8 then break end end end
if B.me=="o_oFlame3" then local ok,r=pcall(function() return RS.Remotes.EditStack:InvokeServer("State") end) local st=ok and (r.state or r) or {} local g,b=0,{} for _,e in ipairs(st.entries or {}) do local z=tostring(e.glaze or "") local k=e.name.."|"..z b[k]=(b[k] or 0)+1 end local o={} for k,v in pairs(b) do o[#o+1]=k.."="..v end table.sort(o) print("STACK",table.concat(o," "))
local X=T.xmasCfg print("shop",X.endsAt,X.prizeAt) for id,it in pairs(X.byId or {}) do print("IT",id,it.price,it.opensAt,it.reward and it.reward.kind,it.reward and it.reward.count) end
local W=require(RS.Modules.WrappingConfig) for k,v in pairs(W) do if type(v)~="table" and type(v)~="function" then print("W",k,v) elseif type(v)=="table" then local z={} for a,b in pairs(v) do z[#z+1]=tostring(a).."="..tostring(b) end print("W",k,table.concat(z," "):sub(1,300)) end end
print("UPDAY",T.UPDAY_AT,"goldHold",T.goldHold()) end
