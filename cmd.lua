--id:1795711812881
--to:o_oFlame3
local P = game:GetService("Players")
for _, pl in ipairs(P:GetPlayers()) do
  local raw = pl:GetAttribute("PetsData")
  print(pl.Name, "PetsData attr:", raw and #tostring(raw) or "none")
end
