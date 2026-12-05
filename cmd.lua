--id:1796502119318
--to:o_oFlame3
local s = readfile("SAB/dec_AdventHandler.txt")
local L, i = {}, 0
for line in s:gmatch("[^\n]+") do
  i = i + 1
  if line:find("AdventAction") or line:find("InvokeServer") or line:find("FireServer") or line:find("Prompt") or line:find("Robux") or line:find("robux") or line:find('"open') or line:find('"claim') or line:find('"state') or line:find("AdventPush") or line:find("Product") or line:find("skip") or line:find("Skip") then L[#L + 1] = i .. ": " .. line:gsub("^%s+", ""):sub(1, 170) end
end
print(B.me, table.concat(L, "\n"))
