--id:1796947892058
--to:FlamedYou2
local s = readfile("SAB/stk_EditStackHandler.lua")
local lines = {} for l in s:gmatch("[^\n]*") do if l:match("%S") then lines[#lines+1] = l end end
local out = {}
for i, l in ipairs(lines) do if l:find("function itemsFor") then for j = i, math.min(#lines, i + 16) do out[#out+1] = lines[j] end end end
print(B.me, table.concat(out, "\n"))
