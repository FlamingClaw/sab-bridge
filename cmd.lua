--id:1795073561651
local B = ...
local LP = game.Players.LocalPlayer
-- 1) a waxing butter on a raised floor: how big is it, and what is under it?
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances = { LP.Character }
local done = 0
for _, plot in ipairs(workspace.Plots:GetChildren()) do
  local ws = plot:FindFirstChild("WaxStations")
  for _, s in ipairs(ws and ws:GetChildren() or {}) do
    local ph = s:FindFirstChild("SquishyPlaceHolder")
    local m = ph and ph:FindFirstChildWhichIsA("Model")
    if m and ph.Position.Y > 20 and done < 2 then
      done = done + 1
      local cf, size = m:GetBoundingBox()
      local parts = {} for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then parts[#parts+1] = ("%s %s T%.1f"):format(d.ClassName, tostring(d.Size), d.Transparency) end end
      print(("plot %s st %s butter %s box %s at %s | placeholder %s at %s T%.1f"):format(plot.Name, s.Name, m.Name, tostring(size), tostring(cf.Position), tostring(ph.Size), tostring(ph.Position), ph.Transparency))
      print("   parts:", table.concat(parts, "; "))
      local r = workspace:Raycast(ph.Position + Vector3.new(0, -3.1, 0), Vector3.new(0, -100, 0), rp)
      print("   below the placeholder:", r and r.Instance:GetFullName(), r and r.Position.Y)
    end
  end
end
-- 2) the very bottom under my home: lowest solid
local h = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))].RolledSquishyPlaceHolder
local y, list, last = h.Position.Y + 200, { LP.Character }, nil
for i = 1, 10 do
  local p = RaycastParams.new() p.FilterType = Enum.RaycastFilterType.Exclude p.FilterDescendantsInstances = list
  local r = workspace:Raycast(Vector3.new(h.Position.X, y, h.Position.Z), Vector3.new(0, -1000, 0), p)
  if not r then break end
  last = r
  list[#list+1] = r.Instance
  y = r.Position.Y
end
print("lowest solid under my pad:", last and last.Instance:GetFullName(), last and last.Position.Y, last and last.Instance.Size)
-- 3) new-update traces: butters/rarities the game knows about
local SI = require(game.ReplicatedStorage.Modules.SquishyInfo)
local rar, n, flagged = {}, 0, {}
for name, info in pairs(SI) do
  if type(info) == "table" then
    n = n + 1
    rar[tostring(info.rarity)] = (rar[tostring(info.rarity)] or 0) + 1
    for k, v in pairs(info) do
      local kl = tostring(k):lower()
      if kl:find("hidden") or kl:find("release") or kl:find("soon") or kl:find("unreleased") or kl:find("disabled") or kl:find("event") or kl:find("date") or kl:find("from") then
        flagged[#flagged+1] = name .. "." .. k .. "=" .. tostring(v)
      end
    end
  end
end
local rs = {} for k, c in pairs(rar) do rs[#rs+1] = k .. "=" .. c end
print("SquishyInfo:", n, "butters; rarities:", table.concat(rs, " "))
print("flags:", table.concat(flagged, " | "):sub(1, 1500))
local mods = {} for _, m in ipairs(game.ReplicatedStorage.Modules:GetChildren()) do mods[#mods+1] = m.Name end
table.sort(mods) print("modules:", table.concat(mods, ", "))
