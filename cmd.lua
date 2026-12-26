--id:1798283836921
--to:FlamedYou2,PINKYSAYSG,o_oFlame3
local S,T=getgenv().SAB,getgenv().SAB_TEAM local FU,TM,PX=S.FU,S.TM,S.PX local list,d=TM.teams()
local function nm(p) return (p.huge and "Huge " or p.big and "Big " or "")..tostring(p.name or p.n) end
local byId={} for _,p in ipairs(d.pets or {}) do byId[tostring(p.id)]=p end
if not B.f then B.f=true local p=d.pets[1] local a={} for k,v in pairs(p) do a[#a+1]=k.."="..tostring(v) end print("petfields",table.concat(a," ")) end
for _,tm in ipairs(list) do local c={} for _,id in ipairs(tm.pets or {}) do local p=byId[tostring(id)] local n=p and (tostring(p.size or p.tier or "").." "..tostring(p.name or p.pet or p.kind)) or "MISSING" c[n]=(c[n] or 0)+1 end local o={} for k,v in pairs(c) do o[#o+1]=k.."x"..v end print(B.me,"team",tm.name,"["..tostring(#(tm.pets or {})).."]",table.concat(o,", ")) end
local own=FU.owned(d) local slots=FU.slots() local ok,ids=pcall(FU.best,"wax",own,slots) if ok then local c={} for _,id in ipairs(ids or {}) do local p=byId[tostring(id)] local n=p and (tostring(p.size or p.tier or "").." "..tostring(p.name or p.pet or p.kind)) or "?" c[n]=(c[n] or 0)+1 end local o={} for k,v in pairs(c) do o[#o+1]=k.."x"..v end print("   best for wax now:",table.concat(o,", ")) else print("best err",tostring(ids):sub(1,100)) end
local PI=require(game.ReplicatedStorage.Modules.PetInfo) local inv={} for _,p in ipairs(d.pets or {}) do local n=tostring(p.name or p.pet or p.kind) local i=(PI.Pets or PI)[n] local k=i and (i.boost or i.kind or i.boostKind) or "?" if type(k)=="table" then k=k.kind or "tbl" end local q=n.."/"..tostring(k) inv[q]=(inv[q] or 0)+1 end local o={} for k,v in pairs(inv) do o[#o+1]=k.."="..v end table.sort(o) print("   owns:",table.concat(o," "):sub(1,900))
