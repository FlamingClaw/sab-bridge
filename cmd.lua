--id:1797102209151
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local out = {}
local roots = {LP.PlayerScripts, game:GetService("ReplicatedStorage"), LP:FindFirstChild("PlayerGui")}
for _, r in ipairs(roots) do
  for _, s in ipairs(r:GetDescendants()) do
    if (s:IsA("LocalScript") or s:IsA("ModuleScript")) then
      local ok, src = pcall(decompile, s)
      if ok and type(src) == "string" and (src:find("Snatcher") or src:find("AdminAbuse") or src:find("AdminShow") or src:find("Present")) then
        local ev = {}
        for a in src:gmatch('FireServer%(([^%)]-)%)') do ev[#ev+1] = a:sub(1, 50) end
        for a in src:gmatch('InvokeServer%(([^%)]-)%)') do ev[#ev+1] = "I:" .. a:sub(1, 50) end
        local names = {}
        for a in src:gmatch('==%s*"([%w_]+)"') do names[a] = true end
        local nl = {} for k in pairs(names) do nl[#nl+1] = k end table.sort(nl)
        out[#out+1] = s:GetFullName():sub(-60) .. " len " .. #src .. " | fires: " .. table.concat(ev, " ; "):sub(1, 300) .. " | cases: " .. table.concat(nl, ","):sub(1, 500)
      end
    end
  end
end
print(B.me, "\n" .. table.concat(out, "\n"))
