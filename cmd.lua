--id:1797103956003
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local o = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, src = pcall(decompile, s)
    if ok and type(src) == "string" and (src:find("GoldenPull") or src:find("WorkshopTravel")) then
      local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
      local c = 0
      for i, l in ipairs(lines) do
        if (l:find("GoldenPull") or l:find("WorkshopTravel") or l:find("Golden")) and (l:find("Invoke") or l:find("Fire") or l:find('"') ) and c < 8 then c = c + 1 o[#o+1] = s.Name .. ":" .. i .. ": " .. l:gsub("^%s+", ""):sub(1, 140) end
      end
    end
  end
end
print(B.me, "\n" .. table.concat(o, "\n"))
