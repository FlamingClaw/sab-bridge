--id:1796902990121
--to:o_oFlame3,FlamedYou2
local RS = game.ReplicatedStorage
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and type(v) == "table" and v.state or {}
local e = (st.entries or {})[1] or {}
local ks = {} for k, x in pairs(e) do ks[#ks+1] = k .. "=" .. tostring(x):sub(1, 30) end
local sk = {} for k, x in pairs(st) do sk[#sk+1] = k .. "=" .. (type(x) == "table" and "{}" or tostring(x):sub(1, 30)) end
local g = {} for _, en in ipairs(st.entries or {}) do for k, x in pairs(en) do if tostring(k):lower():find("glaz") or tostring(k):lower():find("variant") or tostring(k):lower():find("mut") then g[k .. "=" .. tostring(x)] = (g[k .. "=" .. tostring(x)] or 0) + 1 end end end
local gl = {} for k, n in pairs(g) do gl[#gl+1] = k .. " x" .. n end
print(B.me, "entry:", table.concat(ks, " "), "| state:", table.concat(sk, " "), "| glaze fields:", table.concat(gl, ", "))
