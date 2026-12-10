--id:1796944326121
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local ch = LP.PlayerScripts:FindFirstChild("ClanHandler", true)
local b = ch:FindFirstChild("Bank", true)
local ok, s = pcall(decompile, b)
local lines = {}
for l in s:gmatch("[^\n]*") do if l:match("%S") then lines[#lines+1] = l end end
local out = {}
for i, l in ipairs(lines) do
  if l:find("bankDonate") or l:find("bankBuy") or l:find("canSpend") or l:find("spend") or l:find("Captain") then
    for j = math.max(1, i - 14), math.min(#lines, i + 4) do out[#out+1] = lines[j] end
    out[#out+1] = "----"
  end
end
print(B.me, table.concat(out, "\n"):sub(1, 9000))
