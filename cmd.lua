--id:1795927121580
--to:PINKYSAYSG
local RS = game:GetService("ReplicatedStorage")
local H = game:GetService("HttpService")
local SI = require(RS.Modules.SquishyInfo)
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local st = v and v.state or {}
local by = {}
for _, e in ipairs(st.entries or {}) do local k = tostring(e.name) .. "|" .. tostring(e.glaze or "") by[k] = (by[k] or 0) + 1 end
local l = {} for k, c in pairs(by) do l[#l+1] = c .. "x " .. k end table.sort(l)
print("entries", #(st.entries or {}), "cap", st.capacity, "income/s", st.incomePerSecond)
print(table.concat(l, ", "))
local o, j = pcall(H.JSONEncode, H, st.stored) print("stored", (o and j or tostring(st.stored)):sub(1, 600))
local e1 = st.entries and st.entries[1] local o2, j2 = pcall(H.JSONEncode, H, e1) print("entry1", j2)
local o3, j3 = pcall(H.JSONEncode, H, SI.PecanPieButter) print("PecanPie info", j3)
local keys = {} for k in pairs(v or {}) do keys[#keys+1] = k end print("reply keys", table.concat(keys, ","))
