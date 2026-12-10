--id:1796928275748
--to:o_oFlame3
local T=getgenv().SAB_TEAM local L={} for i=1,#T.log do local s=tostring(T.log[i]) if s:find("crate") or s:find("CRATE") then L[#L+1]=s:sub(1,110) end end print(B.me, "cc", T.cc.n, tostring(T.cc.last), "|", table.concat(L," / "), "| prize now", tostring(T.cratePrize() ~= nil), "| rolls", getgenv().SAB.S.rolls)
