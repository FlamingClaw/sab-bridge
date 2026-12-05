--id:1796502091787
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local hits = {}
for _, root in ipairs({ RS, LP.PlayerScripts, LP.PlayerGui }) do
  for _, d in ipairs(root:GetDescendants()) do
    local n = d.Name:lower()
    if (n:find("advent") or n:find("calendar") or n:find("christmas") or n:find("xmas") or n:find("gift")) and #hits < 50 then hits[#hits + 1] = d:GetFullName():gsub("^ReplicatedStorage%.", "RS."):gsub("^Players%.%w+%.", "") .. "(" .. d.ClassName .. ")" end
  end
end
local a = {} for k, v in pairs(LP:GetAttributes()) do local kl = k:lower() if kl:find("advent") or kl:find("calendar") or kl:find("xmas") or kl:find("christmas") then a[#a + 1] = k .. "=" .. tostring(v) end end
print(B.me, table.concat(hits, ", "), "\nATTRS:", table.concat(a, " "))
