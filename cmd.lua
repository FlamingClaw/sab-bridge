--id:1797121398003
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local o = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, src = pcall(decompile, s)
    if ok and type(src) == "string" and (src:find("helpAll") or src:find("HelpAll") or src:find("help everyone") or src:find("Help all")) then
      local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
      for i, l in ipairs(lines) do if l:find("[Hh]elp[A ]ll") or l:find("help everyone") or l:find("InvokeServer") or l:find("FireServer") then if #o < 30 then o[#o+1] = s.Name .. ":" .. i .. ": " .. l:gsub("^%s+", ""):sub(1, 140) end end end
    end
  end
end
print(B.me, "\n" .. table.concat(o, "\n"))
