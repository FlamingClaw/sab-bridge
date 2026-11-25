--id:1795641691759
--to:FlamedYou2
local SAB = getgenv().SAB
local HX = SAB.HX
print("HX msg:", HX.msg, "nextAt in", math.floor((HX.nextAt or 0) - os.clock()))
-- other players' wax stations that are waxing
local n, busy = 0, 0
for _, plot in ipairs(workspace:FindFirstChild("Plots") and workspace.Plots:GetChildren() or {}) do
  local owner = plot:GetAttribute("Owner") or plot:GetAttribute("OwnerName") or plot.Name
  for _, d in ipairs(plot:GetDescendants()) do
    if d.Name:find("WaxStation") or d.Name:find("Station") then
      local a = d:GetAttributes()
      for k, v in pairs(a) do if tostring(k):lower():find("wax") or tostring(k):lower():find("ends") then busy = busy + 1 break end end
      n = n + 1
    end
  end
  print("plot", plot.Name, tostring(owner))
end
print("stations seen", n, "with wax attrs", busy)
local L = SAB.logAll
for i = math.max(1, #L - 8), #L do print("log", typeof(L[i]) == "table" and (L[i].t or B.ser(L[i],2)) or L[i]) end
