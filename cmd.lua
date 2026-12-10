--id:1796944314332
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local ch = LP.PlayerScripts:FindFirstChild("ClanHandler", true)
local b = ch:FindFirstChild("Bank", true)
local ok, s = pcall(decompile, b)
local out = {}
local lines = {}
for l in s:gmatch("[^\n]*") do lines[#lines+1] = l end
for i, l in ipairs(lines) do
  if l:find("bankDonate") or l:find("bankBuy") or l:find("canBuy") or l:find("leader") or l:find("owner") or l:find("isLeader") or l:find("rank") then
    for j = math.max(1, i - 3), math.min(#lines, i + 3) do out[#out+1] = j .. ": " .. lines[j] end
    out[#out+1] = "----"
  end
end
print(B.me, table.concat(out, "\n"):sub(1, 7000))
