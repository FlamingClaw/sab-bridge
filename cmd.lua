--id:1796944487853
--to:FlamedYou2
local LP = game.Players.LocalPlayer
local acts, files = {}, {}
for _, root in ipairs({ LP.PlayerScripts, LP.PlayerGui, game.ReplicatedStorage }) do
  for _, d in ipairs(root:GetDescendants()) do
    if d:IsA("LocalScript") or d:IsA("ModuleScript") then
      local ok, src = pcall(decompile, d)
      if ok and type(src) == "string" and src:find("EditStack") then
        files[#files+1] = d.Name .. "(" .. #src .. ")"
        for a in src:gmatch('EditStack[^\n]-"(%u%a+)"') do acts[a] = true end
        for a in src:gmatch('"(%u%l+%u?%l*)"') do if a:find("^Take") or a:find("^Store") or a:find("^Pantry") or a:find("^Add") or a:find("^Remove") or a:find("^Unstore") or a:find("^Withdraw") or a:find("^Swap") or a:find("^Move") or a:find("^Place") then acts[a] = true end end
        writefile("SAB/stk_" .. d.Name .. ".lua", src)
      end
    end
  end
end
local al = {} for a in pairs(acts) do al[#al+1] = a end table.sort(al)
print(B.me, "files", table.concat(files, ","), "| acts", table.concat(al, ","))
