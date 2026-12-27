--id:1798336139288
--to:o_oFlame3
local T=getgenv().SAB_TEAM local e=T.econ local o={} for id,w in pairs(e.useful or {}) do o[#o+1]=id.."->"..w end local m={} for w,l in pairs(e.move or {}) do m[#m+1]=w..":"..#l end print("useful",table.concat(o," "),"move",table.concat(m," "),"trades",T.pet.trades,"fused",T.pet.fused,T.pet.msg) local d=getgenv().SAB.PX.data() for _,p in ipairs(d.pets) do if (e.useful or {})[tostring(p.id)] then print("  ",p.id,p.variant,p.name) end end for n,x in pairs(e.short) do for w,h in pairs(x) do print("  short",n,w,h.H,h.B) end end
