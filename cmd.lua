--id:1796148350511
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local out, n = {}, 0
local roots = { LP.PlayerScripts, LP.PlayerGui, game:GetService("ReplicatedStorage"):FindFirstChild("Modules") }
for _, r in ipairs(roots) do
  for _, s in ipairs(r and r:GetDescendants() or {}) do
    if (s:IsA("LocalScript") or s:IsA("ModuleScript")) and not s:GetFullName():find("Cmdr") then
      n = n + 1
      local ok, src = pcall(decompile, s)
      if ok and type(src) == "string" and src:find("antry") then
        local hits = {}
        for line in src:gmatch("[^\n]+") do
          if (line:find("antry") and (line:find("Invoke") or line:find("Fire") or line:find('"'))) and #hits < 25 then hits[#hits + 1] = line:gsub("^%s+", ""):sub(1, 160) end
        end
        out[#out + 1] = s:GetFullName() .. " (" .. #src .. ")\n   " .. table.concat(hits, "\n   ")
        pcall(writefile, "SAB/dec_" .. s.Name .. ".txt", src)
      end
    end
  end
end
print(B.me, n, "scripts\n" .. table.concat(out, "\n"))
