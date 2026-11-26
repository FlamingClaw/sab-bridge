--id:1795716283997
--to:all
local T = getgenv().SAB_TEAM
local SAB = getgenv().SAB
local e = {}
for _, l in ipairs(T.log) do if l:lower():find("error") then e[#e + 1] = l end end
local c = 0
for _, l in ipairs(SAB.logAll or {}) do local t = type(l) == "table" and (l.t or "") or tostring(l) if t:find("ERR") then c = c + 1 end end
print(B.me, "team errors", #e, e[#e] or "", "| CHURN ERR lines", c, "| running", SAB.S.running, "| mem", math.floor(collectgarbage("count") / 1024) .. "MB lua", "| guard", (getgenv().SAB_NOROBUX or {}).last)
