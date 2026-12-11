--id:1796952959242
--to:Trashgame6o9o,PINKYSAYSG,o_oFlame3
local T = getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local tr = T.tr or {}
local f = {} for k, v in pairs(tr) do if type(v) ~= "table" and type(v) ~= "function" then f[#f+1] = k .. "=" .. tostring(v) end end
local n, L, c = #T.log, {}, 0
for i = 1, n do local s = tostring(T.log[i]) if s:find("TRADE") or s:find("trade") then c = c + 1 if #L < 6 then end end end
for i = math.max(1, n - 8), n do L[#L+1] = tostring(T.log[i]):sub(1, 140) end
print(B.me, "island", tostring(LP:GetAttribute("Island")), "tr:", table.concat(f, ","), "trade lines", c, "/", n, "clock", math.floor(os.clock()), "\n" .. table.concat(L, "\n"))
