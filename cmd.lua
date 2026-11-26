--id:1795679116189
--to:Trashgame6o9o
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local want = { "BuyFloor", "BuyStackSlots", "BuyWax", "ClaimDaily", "ClaimOfflineEarnings", "LuckSlider", "Stations" }
local out = {}
for _, s in ipairs(game:GetDescendants()) do
  if (s:IsA("LocalScript") or s:IsA("ModuleScript")) and not s:IsDescendantOf(game:GetService("CoreGui")) then
    local ok, c = pcall(decompile, s)
    if ok and c then
      c = tostring(c)
      local hit = false
      for _, w in ipairs(want) do if c:find(w, 1, true) then hit = true break end end
      if hit then B.post("src_" .. s.Name, c) out[#out+1] = s:GetFullName() end
    end
  end
end
local mods = {}
for _, m in ipairs(RS.Modules:GetChildren()) do
  local n = m.Name:lower()
  if n:find("floor") or n:find("station") or n:find("stack") or n:find("luck") or n:find("price") or n:find("cost") or n:find("upgrade") or n:find("daily") or n:find("wax") then
    local ok, v = pcall(require, m)
    mods[#mods+1] = "== " .. m.Name .. "\n" .. (ok and B.ser(v, 5, 300) or "?")
  end
end
B.post("mods", table.concat(mods, "\n\n"))
local a = LP:GetAttributes()
local at = {} for k, v in pairs(a) do at[#at+1] = k .. "=" .. tostring(v) end table.sort(at)
B.post("attrs", table.concat(at, "\n"))
print("scripts:", table.concat(out, ", "))
