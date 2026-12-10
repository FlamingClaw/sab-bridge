--id:1796944451408
--to:all
local ok, v = pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and type(v) == "table" and v.state or {}
local c = {} local tot = 0
for _, e in ipairs(st.stored or {}) do if tostring(e.name):find("FunnelCake") or tostring(e.name):find("BlueberryPie") then local k = e.name:gsub("Butter", "") .. (e.glaze ~= "" and ("/" .. e.glaze) or "") .. (e.unwaxed and "/unwaxed" or "") c[k] = (c[k] or 0) + (e.count or 1) end tot = tot + (e.count or 1) end
local L = {} for k, n in pairs(c) do L[#L+1] = n .. " " .. k end
print(B.me, "stored total", tot, "|", table.concat(L, ", "))
