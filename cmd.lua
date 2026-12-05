--id:1796488836624
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local hits = {}
for _, d in ipairs(RS:GetDescendants()) do
  local n = d.Name:lower()
  if (n:find("admin") or n:find("abuse") or n:find("derby") or n:find("event") or n:find("boost") or n:find("luck")) and #hits < 60 then hits[#hits + 1] = d:GetFullName():gsub("ReplicatedStorage%.", "") .. "(" .. d.ClassName .. ")" end
end
local function attrs(o) local a = {} for k, v in pairs(o:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v):sub(1, 40) end table.sort(a) return table.concat(a, " ") end
print(B.me, "HITS:", table.concat(hits, ", "), "\nRS attrs:", attrs(RS), "\nWS attrs:", attrs(workspace), "\nLP attrs:", attrs(game.Players.LocalPlayer):sub(1, 2500))
