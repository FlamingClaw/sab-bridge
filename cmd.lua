--id:1798325612877
--to:o_oFlame3
local T=getgenv().SAB_TEAM local e=T.pet and (T.pet.econ or T.econ) local o={} for k,v in pairs(e and e.sellNames or {}) do o[#o+1]=k.."x"..v end print(B.me,"v"..T.version,"sell list:",table.concat(o,"; ")) for _,f in ipairs(listfiles("SAB/team")) do if f:lower():find("econ") or f:lower():find("sell") then print("  ",f,tostring(readfile(f)):sub(1,300)) end end
