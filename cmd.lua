--id:1796947870476
--to:FlamedYou2
local s = readfile("SAB/stk_EditStackHandler.lua")
local lines = {} for l in s:gmatch("[^\n]*") do if l:match("%S") then lines[#lines+1] = l end end
local out = {}
for i, l in ipairs(lines) do if l:find("InvokeServer") or l:find('"Store"') or l:find('"Place"') or l:find('"StoreMany"') or l:find('"PlaceMany"') or l:find('"Move"') then for j = math.max(1, i - 2), math.min(#lines, i + 2) do out[#out+1] = lines[j] end out[#out+1] = "--" end end
print(B.me, table.concat(out, "\n"):sub(1, 6000))
