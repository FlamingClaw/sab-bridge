--id:1795688696806
--to:o_oFlame3
local R = game:GetService("ReplicatedStorage").Remotes.ClanRequest
local ok, v = pcall(R.InvokeServer, R, "state")
local d = v.data
local ks = {} for k in pairs(d) do ks[#ks+1] = k end table.sort(ks) print("state.data keys:", table.concat(ks, ", "))
for _, k in ipairs(ks) do
  local kl = k:lower()
  if kl:find("task") or kl:find("quest") or kl:find("me") or kl:find("day") or kl:find("my") then print(k, B.ser(d[k], 4, 40):sub(1, 1500)) end
end
