--id:1795072266638
local B = ...
local LP = game.Players.LocalPlayer
local function column(pos, label)
  local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances = { LP.Character }
  local y, hits = pos.Y + 20, {}
  for i = 1, 8 do
    local r = workspace:Raycast(Vector3.new(pos.X, y, pos.Z), Vector3.new(0, -400, 0), rp)
    if not r then break end
    local p = r.Instance
    hits[#hits+1] = ("%s(%s %.1f..%.1f)"):format(p.Name, p.ClassName, p.Position.Y - p.Size.Y/2, p.Position.Y + p.Size.Y/2)
    local list = rp.FilterDescendantsInstances table.insert(list, p) rp.FilterDescendantsInstances = list
    y = r.Position.Y + 0.01
  end
  print(label, pos, "->", table.concat(hits, " | "))
end
local me = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
column(me.WaxStations["1"].SquishyPlaceHolder.Position, "my station 1")
column(workspace.Plots["1"].WaxStations["9"].SquishyPlaceHolder.Position, "plot1 st9")
column(workspace.Plots["4"].WaxStations["18"].SquishyPlaceHolder.Position, "plot4 st18")
column(LP.Character.HumanoidRootPart.Position, "where I stand")
print("FallenPartsDestroyHeight", workspace.FallenPartsDestroyHeight)
