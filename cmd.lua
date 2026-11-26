--id:1795690714383
--to:o_oFlame3
local R = game:GetService("ReplicatedStorage").Remotes.EditStack
local ok, s = pcall(R.InvokeServer, R, "State", nil)
local st = s.state
local ks = {} for k in pairs(st) do ks[#ks+1] = k end
print("state keys:", table.concat(ks, ","))
print("entry 1:", B.ser(st.entries[1], 3))
print("entries", #st.entries, "| stored", st.stored and #st.stored)
