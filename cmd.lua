--id:1797102089063
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService")
local SAB = getgenv().SAB local LP = game.Players.LocalPlayer
local function attrs(o) local a = {} if o then for k, v in pairs(o:GetAttributes()) do a[#a+1] = k .. "=" .. tostring(v) end end table.sort(a) return table.concat(a, ",") end
local A = RS:FindFirstChild("AdminAbuseClient")
print(B.me, "place", game.PlaceId, "now", math.floor(workspace:GetServerTimeNow()), "| AAC:", attrs(A):sub(1, 700))
print("RS attrs:", attrs(RS):sub(1, 900))
print("WS attrs:", attrs(workspace):sub(1, 600))
local kids = {} for _, c in ipairs(workspace:GetChildren()) do kids[#kids+1] = c.Name end
print("WS kids:", table.concat(kids, ","):sub(1, 900))
print("LP attrs (boost/luck/admin/potion/weather):", (function() local a = {} for k, v in pairs(LP:GetAttributes()) do local l = k:lower() if l:find("admin") or l:find("boost") or l:find("luck") or l:find("potion") or l:find("weather") or l:find("event") or l:find("shower") or l:find("golden") then a[#a+1] = k .. "=" .. tostring(v) end end table.sort(a) return table.concat(a, ",") end)():sub(1, 900))
local sh = SAB.SH local f = {} if sh then for k, v in pairs(sh) do if type(v) ~= "function" and type(v) ~= "table" then f[#f+1] = k .. "=" .. tostring(v) end end end
print("SH:", table.concat(f, ","), "CFG.Shower", tostring(SAB.CFG.Shower), "S.reason", tostring(SAB.S.reason):sub(1, 100))
