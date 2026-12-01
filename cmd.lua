--id:1796148202555
--to:o_oFlame3
local out = {}
for _, plot in ipairs(workspace.Plots:GetChildren()) do
  local ws = plot:FindFirstChild("WaxStations")
  for _, w in ipairs(ws and ws:GetChildren() or {}) do
    for _, d in ipairs(w:GetDescendants()) do
      if d:IsA("Model") and d.Name == "PecanPieButter" then
        local o = plot:GetAttribute("Owner") or plot:GetAttribute("OwnerName") or plot.Name
        out[#out + 1] = tostring(o) .. ":" .. w.Name
      end
    end
  end
end
print(B.me, "pecan on stations:", table.concat(out, ", "))
