--id:1795289982833
local B = ...
local PI = require(game.ReplicatedStorage.Modules.PetInfo)
local ks = {} for k, v in pairs(PI) do ks[#ks + 1] = k .. ":" .. type(v) end table.sort(ks) print("PetInfo keys:", table.concat(ks, " "))
for k, v in pairs(PI) do if type(v) == "table" and (tostring(k):find("ariant") or tostring(k):find("Fuse") or tostring(k):find("Huge") or tostring(k):find("Big")) then print(k, B.ser(v, 3, 30)) end end
for _, n in ipairs({ "Ostrich", "Tiger", "StarWhale" }) do local p = PI.pets and PI.pets[n] or PI[n] print(n, p and B.ser(p, 2, 30)) end
