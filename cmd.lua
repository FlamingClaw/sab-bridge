--id:1795410581534
local r = game:GetService("ReplicatedStorage").Remotes.EditStack:InvokeServer("State")
local st = r.state
local by, gl = {}, 0
for _, e in ipairs(st.entries) do by[tostring(e.name)] = (by[tostring(e.name)] or 0) + 1 if e.glaze and e.glaze ~= "" then gl = gl + 1 end end
local L = {} for k, v in pairs(by) do L[#L + 1] = k .. "=" .. v end table.sort(L)
print("stack", #st.entries, "/", st.capacity, "glazed", gl, "| income/s", st.incomePerSecond)
print(table.concat(L, " "))
local s1 = st.stored and st.stored[1]
local ks = {} for k, v in pairs(s1 or {}) do ks[#ks + 1] = k .. "=" .. tostring(v) end
print("stored", st.stored and #st.stored, ":", table.concat(ks, " "))
local e1 = st.entries[1] local ke = {} for k, v in pairs(e1) do ke[#ke + 1] = k .. "=" .. tostring(v) end print("entry:", table.concat(ke, " "))
