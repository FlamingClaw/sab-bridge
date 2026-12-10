--id:1796900350237
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local ch = LP.PlayerScripts:FindFirstChild("ClanHandler", true)
local names, acts = {}, {}
for _, d in ipairs(ch:GetDescendants()) do
  if d:IsA("ModuleScript") or d:IsA("LocalScript") then
    names[#names + 1] = d.Name
    local ok, src = pcall(decompile, d)
    if ok and type(src) == "string" then
      writefile("SAB/dec_ch_" .. d.Name .. ".txt", src)
      for a in src:gmatch('"([%w_]+)"') do if #a < 20 then acts[a] = (acts[a] or 0) + 1 end end
    end
  end
end
print(B.me, "children:", table.concat(names, ","))
