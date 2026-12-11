--id:1796979972144
--to:o_oFlame3
local T = getgenv().SAB_TEAM
local tr = T.tr local f = {} for k, v in pairs(tr) do if type(v) ~= "table" and type(v) ~= "function" then f[#f+1] = k .. "=" .. tostring(v) end end
local L = {} for _, l in ipairs(T.log) do local s = tostring(l) if s:find("TRADE") then L[#L+1] = s:sub(1, 130) end end
local o = {} for i = math.max(1, #L - 12), #L do o[#o+1] = L[i] end
local sk = {} for k, v in pairs(tr.skip or {}) do sk[#sk+1] = k .. "=" .. math.floor(v - os.clock()) end
print(B.me, "tr:", table.concat(f, ","), "skip", table.concat(sk, ","), "\n" .. table.concat(o, "\n"))
