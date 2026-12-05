--id:1796502478977
--to:FlamedYou2
local LP = game.Players.LocalPlayer
local out = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("ModuleScript") or s:IsA("LocalScript") then
    local ok, src = pcall(decompile, s)
    if ok and type(src) == "string" and src:find("AutoRollAction", 1, true) then
      local L, i = {}, 0
      for line in src:gmatch("[^\n]+") do i = i + 1 if line:find("AutoRollAction") or line:find("AutoRollFree") or line:find("FreeAutoRoll") or line:find('"toggle') or line:find('"start') or line:find('"stop') or line:find('"rules') or line:find('"set') then L[#L + 1] = i .. ": " .. line:gsub("^%s+", ""):sub(1, 150) end end
      out[#out + 1] = s:GetFullName():gsub("Players%.%w+%.PlayerScripts%.", "") .. " (" .. #src .. ")\n  " .. table.concat(L, "\n  ")
      writefile("SAB/dec_" .. s.Name .. ".txt", src)
    end
  end
end
print(B.me, table.concat(out, "\n"))
