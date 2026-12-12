--id:1797104028282
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local W = workspace:FindFirstChild("ChristmasWorkshop")
local o = {}
if W then
  local pv = W:GetPivot().Position
  o[#o+1] = "pivot " .. tostring(pv) .. " kids " .. #W:GetChildren()
  for _, c in ipairs(W:GetChildren()) do o[#o+1] = c.Name .. "(" .. c.ClassName .. ")" .. (c:IsA("BasePart") and tostring(c.Position) or (c:IsA("Model") and tostring(c:GetPivot().Position) or "")) end
end
local s = LP.PlayerScripts:FindFirstChild("WorkshopHandler", true)
local ok, src = pcall(decompile, s)
local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
for i, l in ipairs(lines) do if l:find("WorkshopTravel") or l:find("reach") or l:find("Wrap") then o[#o+1] = "WH:" .. i .. ": " .. l:gsub("^%s+", ""):sub(1, 130) end end
local a = {} for k, v in pairs(W and W:GetAttributes() or {}) do a[#a+1] = k .. "=" .. tostring(v) end
print(B.me, "attrs", table.concat(a, ","), "\n" .. table.concat(o, "\n"):sub(1, 4000))
