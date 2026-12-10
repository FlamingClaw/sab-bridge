--id:1796944299370
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local ch = LP.PlayerScripts:FindFirstChild("ClanHandler", true)
local out = {}
for _, d in ipairs(ch:GetDescendants()) do
  if d:IsA("ModuleScript") or d:IsA("LocalScript") then
    local ok, s = pcall(decompile, d)
    if ok and type(s) == "string" then
      local hits = {}
      for a in s:gmatch('"([%w_]+)"') do if #a <= 14 and (a:lower():find("don") or a:lower():find("bank") or a:lower():find("buy") or a:lower():find("up") or a:lower():find("boost") or a:lower():find("kick") or a:lower():find("promot") or a:lower():find("invite")) then hits[a] = true end end
      local h = {} for a in pairs(hits) do h[#h+1] = a end
      if #h > 0 then out[#out+1] = d.Name .. ":" .. table.concat(h, ",") end
      if d.Name:lower():find("bank") then writefile("SAB/guildbank_" .. d.Name .. ".txt", s) end
    end
  end
end
print(B.me, table.concat(out, " | "):sub(1, 3000))
