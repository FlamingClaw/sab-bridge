--id:1798413435926
--to:trashgame6o9
local S,T=getgenv().SAB,getgenv().SAB_TEAM
local c={} for _,w in ipairs(S.TM.list or {}) do local k=tostring(w.name).." derby="..tostring(T.isDerbyWax(w.name)) c[k]=(c[k] or 0)+1 end for k,v in pairs(c) do print(k,v) end
print("tier",T.dw.tier) for _,o in ipairs(S.CAT and S.CAT.rarOrder or {}) do io=(io or "")..o.."," end print(io)
for _,c in ipairs(S.CR and S.CR.list and S.CR.list() or {}) do print(c.title or c.name,c.rar,c.price) end
