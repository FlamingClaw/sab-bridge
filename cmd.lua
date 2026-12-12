--id:1797119986226
--to:all
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local L = {} for _, l in ipairs(T.log) do local s = tostring(l) if s:find("ELF") or s:find("WRAP") or s:find("SNOW") then L[#L+1] = s:sub(10, 110) end end
print(B.me, "elf:", T.elf.msg, "| wrap:", T.wrap.msg, "| snow:", T.snow.msg, "flakes", LP:GetAttribute("Snowflakes"), "/", LP:GetAttribute("SnowflakesTotal"), "golden", tostring(LP:GetAttribute("GoldenPulls")), "|", table.concat(L, " / "))
