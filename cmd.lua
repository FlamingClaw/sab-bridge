--id:1795717594275
--to:all
local G = getgenv()
local SAB, T = G.SAB, G.SAB_TEAM
print(B.me, "team v" .. tostring(T and T.version), "limNames", tostring(SAB.IX.limNames ~= nil), "boot sha", tostring(G.SAB_ALT_SHA or G.SAB_BOOT_SHA or "?"))
