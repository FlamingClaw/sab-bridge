--id:1795644747308
--to:o_oFlame3
local LP = game:GetService("Players").LocalPlayer
local hits = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, c = pcall(decompile, s)
    if ok and c then
      c = tostring(c)
      local lines = {}
      local i = 0
      for line in c:gmatch("[^\n]+") do
        i = i + 1
        if line:find("RedeemCode") or line:find("FinishSquishy") or line:find("FinishCredits") or line:find("FinishWaxOffer")
          or line:find("Inventory") and (line:find("Fire") or line:find("Invoke")) or line:find("PlotStash") and line:find("Invoke") then
          lines[#lines+1] = i .. ": " .. line:gsub("^%s+", "")
        end
      end
      if #lines > 0 then hits[#hits+1] = "== " .. s:GetFullName() .. "\n" .. table.concat(lines, "\n", 1, math.min(#lines, 40)) end
    end
  end
end
local a = LP:GetAttributes()
local at = {}
for k, v in pairs(a) do local kl = k:lower() if kl:find("finish") or kl:find("code") or kl:find("inventory") or kl:find("stash") or kl:find("equip") then at[#at+1] = k .. "=" .. tostring(v) end end
table.sort(at)
B.post("scan5", table.concat(hits, "\n\n") .. "\n\n== attrs\n" .. table.concat(at, "\n"))
print("ok", #hits)
