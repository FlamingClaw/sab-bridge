--id:1796955760250
--to:Trashgame6o9o
local LP = game.Players.LocalPlayer
local out = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s.Name == "ServerSquare" or s.Name == "Guild" then
    local ok, src = pcall(decompile, s)
    if ok then
      local lines = {} for line in src:gmatch("[^\n]+") do lines[#lines+1] = line end
      for i, line in ipairs(lines) do
        if line:find("Go to your Islands") or line:find("IslandsButton")or line:find("InvokeServer") or line:find("FireServer") then
          for j = math.max(1, i - 2), math.min(#lines, i + 6) do out[#out+1] = s.Name .. ":" .. j .. ": " .. lines[j]:gsub("^%s+", ""):sub(1, 150) end
          out[#out+1] = "--"
        end
      end
    end
  end
end
print(B.me, "\n" .. table.concat(out, "\n"):sub(1, 5000))
