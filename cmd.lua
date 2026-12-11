--id:1796952607711
--to:o_oFlame3
local SAB = getgenv().SAB
local PF = SAB and SAB.PF
local roots = {}
if PF and PF.boardsOff then for f in pairs(PF.boardsOff) do roots[#roots+1] = f end end
for _, nm in ipairs({"Leaderboards","ClanBoard"}) do local f = workspace:FindFirstChild(nm) if f then roots[#roots+1] = f end end
print(B.me, "roots", #roots)
for _, r in ipairs(roots) do
  for _, b in ipairs(r:GetChildren()) do
    local t = {}
    for _, d in ipairs(b:GetDescendants()) do
      if d:IsA("TextLabel") and d.Text ~= "" and #t < 70 then t[#t+1] = d.Text end
    end
    print("BOARD", r.Name .. "/" .. b.Name, table.concat(t, " ; "):sub(1, 1800))
  end
end
