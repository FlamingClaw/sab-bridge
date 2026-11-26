--id:1795690424212
--to:all
local T = getgenv().SAB_TEAM print(B.me, "team v" .. tostring(T and T.version), "| ref", tostring(getgenv().SAB_ALT_REF):sub(1,10), "| T.money", T and T.money ~= nil)
