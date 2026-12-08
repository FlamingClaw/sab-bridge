--id:1796708383469
--to:o_oFlame3
local s = readfile("SAB/derbycfg.txt")
local body = s:match("\n\n(.*)$") or ""
local names = {}
for l in s:gmatch("[^\n]+") do if l:find("^ReplicatedStorage") and not l:find("Cmdr") then names[#names+1] = l end end
print(B.me, "NAMES", table.concat(names, ", "))
print(B.me, "BODY", #body, body:sub(1, 12000))
