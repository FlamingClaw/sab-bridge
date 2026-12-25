--id:1798203348458
--to:all
local ok,st=pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State") end)
st=type(st)=="table" and (type(st.state)=="table" and st.state or st) or {}
local k={} for a,b in pairs(st) do k[#k+1]=tostring(a).."="..(type(b)=="table" and ("#"..#b) or tostring(b)) end
local out={table.concat(k," ")}
local h={} for _,e in ipairs(st.entries or {}) do local n=e.name..(e.glaze and e.glaze~="" and ("/"..e.glaze) or "") h[n]=(h[n] or 0)+1 end local z={} for a,b in pairs(h) do z[#z+1]=a.."="..b end out[#out+1]="stack "..table.concat(z," ")
z={} local tot=0 for _,e in ipairs(st.stored or {}) do tot=tot+(e.count or 1) z[#z+1]=e.name.."/"..tostring(e.glaze).."="..tostring(e.count) end out[#out+1]="inv "..tot.." "..table.concat(z," "):sub(1,1500)
if st.stored and st.stored[1] then local q={} for a,b in pairs(st.stored[1]) do q[#q+1]=a.."="..tostring(b) end out[#out+1]="row "..table.concat(q,",") end
print(B.me,table.concat(out,"\n"))
