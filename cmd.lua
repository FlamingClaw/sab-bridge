--id:1796708406405
--to:o_oFlame3
local PG = game.Players.LocalPlayer.PlayerGui
local out = {}
for _, g in ipairs(PG:GetDescendants()) do
  if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text ~= "" then
    local p = g:GetFullName()
    if p:find("DerbyHelp") or p:find("Derby") then out[#out + 1] = p:match("[^%.]+%.[^%.]+$") .. ": " .. g.Text:gsub("\n", " ") end
  end
end
print(B.me, #out, table.concat(out, " || "):sub(1, 6000))
