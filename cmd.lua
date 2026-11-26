--id:1795678996928
--to:trashgame6o9
local G = getgenv() local T = G.SAB_TEAM
print(B.me, G.SAB_ALT_BOOT and "booted" or "not booted", "| CHURN", G.SAB and G.SAB.S.running, "| team", T and ("v" .. T.version .. " " .. T.role .. ": " .. tostring(T.mode)))
