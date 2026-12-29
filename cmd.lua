--id:1798523939899
--to:o_oFlame3,Lightning_God121,FlamedYou2
local S,T=getgenv().SAB,getgenv().SAB_TEAM
local r=game.ReplicatedStorage.Remotes.EditStack local ok,v=pcall(function() return r:InvokeServer("State",nil) end) local st=ok and v.state or {} local c={} for _,e in ipairs(st.entries or {}) do local k=tostring(e.name).."|"..tostring(e.glaze or "") c[k]=c[k] or {n=0,p=e.perSecond} c[k].n=c[k].n+1 end
print("##",B.me) for k,x in pairs(c) do print("  ",k,x.n,x.p) end
print("  sig",T.shr.sig) local d=S.PX.data() local by={} for _,p in ipairs(d.pets) do by[tostring(p.id)]=p.name end for _,t in ipairs(d.teams) do local n={} for _,id in ipairs(t.pets) do n[#n+1]=by[tostring(id)] or "?" end print("  team",t.name,table.concat(n,",")) end
