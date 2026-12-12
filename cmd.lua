--id:1797103876629
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local pats = {"ElfJobsAction", "WrappingAction", "ChristmasAction", "ChristmasPassAction", "GoldenPull", "goldenpull"}
local out = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, src = pcall(decompile, s)
    if ok and type(src) == "string" then
      local hit = false for _, p in ipairs(pats) do if src:find(p) then hit = true end end
      if hit then
        local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
        local c = 0
        for i, l in ipairs(lines) do
          if (l:find("InvokeServer") or l:find("FireServer")) and c < 14 then
            c = c + 1
            local ctx = l:gsub("^%s+", ""):sub(1, 110)
            local nxt = lines[i+1] and lines[i+1]:gsub("^%s+", ""):sub(1, 60) or ""
            out[#out+1] = s.Name .. ":" .. i .. ": " .. ctx .. " || " .. nxt
          end
        end
      end
    end
  end
end
print(B.me, "\n" .. table.concat(out, "\n"))
