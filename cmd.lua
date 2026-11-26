--id:1795688001794
--to:all
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local SS = require(RS.Modules.StackSlots)
local SI = require(RS.Modules.SquishyInfo)
local R = RS.Remotes.EditStack
local ok, st = pcall(R.InvokeServer, R, "State", nil)
local items = ok and type(st) == "table" and (st.stack or st.items or st.Stack) or nil
local n, byR, low = 0, {}, nil
local function walk(t) for _, v in pairs(t) do if type(v) == "table" and v.name then n = n + 1 local r = SI[v.name] and SI[v.name].rarity or "?" byR[r] = (byR[r] or 0) + 1 end end end
if items then walk(items) end
local o = {} for r, c in pairs(byR) do o[#o+1] = r .. "=" .. c end table.sort(o)
local pk = SS.getNextPack(tonumber(LP:GetAttribute("StackPacks")) or 0)
local keys = {} if type(st) == "table" then for k in pairs(st) do keys[#keys+1] = tostring(k) end end
print(B.me, "packs", LP:GetAttribute("StackPacks"), "/10 | cap", LP:GetAttribute("StackCapacity"), "| in stack", n, "| next pack", pk and ("$%.3g floor %d"):format(pk.price, pk.floor) or "none", "| state keys:", table.concat(keys, ","))
print("  by rarity:", table.concat(o, " "))
