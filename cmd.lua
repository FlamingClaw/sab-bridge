--id:1797278715484
--to:o_oFlame3
local r = game.ReplicatedStorage.Remotes.EditStack
local ok, v = pcall(function() return r:InvokeServer("State", nil) end)
local st = ok and v and v.state
if not st then print(B.me, "no state") return end
local c = {}
for _, e in ipairs(st.entries) do local k = tostring(e.name) .. "|" .. tostring(e.glaze or "") c[k] = (c[k] or 0) + 1 end
local a = {} for k, n in pairs(c) do a[#a+1] = k .. "=" .. n end table.sort(a)
local s = {}
for _, e in ipairs(st.stored or {}) do if tostring(e.name):find("Mooncake") or (e.glaze or "") ~= "" then s[#s+1] = tostring(e.name) .. "|" .. tostring(e.glaze or "") .. "|x" .. tostring(e.count) .. (e.unwaxed and "|unwaxed" or "") .. "|i" .. tostring(e.index) end end
local ek = {} for k in pairs(st.entries[1] or {}) do ek[#ek+1] = k end
print(B.me, "cap", st.capacity, "n", #st.entries, "| STACK:", table.concat(a, " "), "| STORED(moon/glazed):", table.concat(s, " "):sub(1, 1500), "| entry keys:", table.concat(ek, ","))
