--id:1795862242313
--to:Trashgame6o9o,trashgame6o9,PINKYSAYSG,FlamedYou2,Lightning_God121
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local s = T.self or {}
local parts = {} for k, v in pairs(s) do parts[#parts+1] = k .. "=" .. tostring(v) end
local n = 0 for _, l in ipairs(T.log) do if l:find("ROLL") or l:find("roll") then n = n + 1 end end
print(B.me, "self:", table.concat(parts, " "), "| up.max", tostring(T.up.max), "| rolls", SAB.S.rolls, "| seated", tostring(SAB.CF and SAB.CF.seat and SAB.CF.seat() ~= nil), "| last log:", T.log[#T.log])
