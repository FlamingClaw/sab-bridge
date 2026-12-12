--id:1797104704680
--to:all
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local L = {} for _, l in ipairs(T.log) do local s = tostring(l) if s:find("ELF") or s:find("WRAP") or s:find("Christmas pass") then L[#L+1] = s:sub(10, 120) end end
print(B.me, "elf:", T.elf.msg, "| wrap:", T.wrap.msg, "| flakes", LP:GetAttribute("Snowflakes"), "xmasReady", LP:GetAttribute("ChristmasPassReady"), "|", table.concat(L, " / "))
