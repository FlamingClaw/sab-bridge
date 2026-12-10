--id:1796944430631
--to:o_oFlame3,FlamedYou2
local ok, v = pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and type(v) == "table" and v.state or {}
local ks = {} for k, x in pairs(st) do ks[#ks+1] = k .. "=" .. (type(x) == "table" and ("{" .. #x .. "}") or tostring(x):sub(1, 30)) end
local vk = {} for k, x in pairs(type(v) == "table" and v or {}) do vk[#vk+1] = k end
local sto = st.storage or st.stored or st.bank
local s1 = {} if type(sto) == "table" then for i, e in ipairs(sto) do if i <= 5 then local t = {} for k, x in pairs(e) do t[#t+1] = k .. "=" .. tostring(x):sub(1, 20) end s1[#s1+1] = "{" .. table.concat(t, ",") .. "}" end end end
print(B.me, "keys", table.concat(vk, ","), "| state", table.concat(ks, " "), "| storage sample", table.concat(s1, " "))
