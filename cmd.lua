--id:1795644906588
--to:o_oFlame3
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local want = { "EditStack", "PlotStash", "Stash", "Inventory", "IndexRowComplete", "IndexRefresh", "GiveSquishy", "SquishyEquipped", "UpdateSquishyStack" }
local out = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, c = pcall(decompile, s)
    if ok and c then
      c = tostring(c)
      local lines, i = {}, 0
      for line in c:gmatch("[^\n]+") do
        i = i + 1
        for _, w in ipairs(want) do
          if line:find(w, 1, true) and (line:find("Fire") or line:find("Invoke")) then lines[#lines+1] = i .. ": " .. line:gsub("^%s+", "") break end
        end
      end
      if #lines > 0 then out[#out+1] = "== " .. s:GetFullName() .. "\n" .. table.concat(lines, "\n", 1, math.min(#lines, 30)) end
    end
  end
end
for _, n in ipairs({ "PlotStash", "IndexRowInfo", "StackSlots" }) do
  local m = RS.Modules:FindFirstChild(n)
  local ok, v = pcall(require, m)
  local okd, src = pcall(decompile, m)
  out[#out+1] = "== MODULE " .. n .. "\n" .. (ok and B.ser(v, 5, 200) or "?") .. "\n" .. (okd and tostring(src):sub(1, 3500) or "")
end
B.post("scan6", table.concat(out, "\n\n"))
print("ok", #out)
