--id:1797102602831
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local H = LP.PlayerScripts:FindFirstChild("AdminShowHandler", true)
local o = {}
for _, s in ipairs(H:GetDescendants()) do
  if s:IsA("ModuleScript") then
    local ok, src = pcall(decompile, s)
    if ok and src:find("Goal") then
      local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
      local hits = 0
      for i, l in ipairs(lines) do if l:find("Goal") and hits < 12 then hits = hits + 1 o[#o+1] = s.Name .. ":" .. i .. ": " .. l:gsub("^%s+", ""):sub(1, 140) end end
    end
  end
end
local ok, src = pcall(decompile, H)
local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
for i, l in ipairs(lines) do if l:find("Goal") then for j = i, math.min(#lines, i + 3) do o[#o+1] = "H:" .. j .. ": " .. lines[j]:gsub("^%s+", ""):sub(1, 140) end end end
print(B.me, "\n" .. table.concat(o, "\n"):sub(1, 5000))
