--id:1795894376961
--to:all
local SAB = getgenv().SAB
local v = "?"
for _, l in ipairs(SAB.logAll or {}) do local t = type(l) == "table" and (l.t or "") or tostring(l) local m = t:match("(v%d+) loaded") if m then v = m end end
print(B.me, "CHURN", v, "| running", tostring(SAB.S.running), "| status:", tostring(SAB.S.reason):sub(1, 70))
