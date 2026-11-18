--id:1794960959317
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local function ends()
  local t = {}
  for _, st in ipairs(plot.WaxStations:GetChildren()) do
    if st:GetAttribute("HasSquishy") then t[#t+1] = st.Name .. "=" .. string.format("%.1f", st:GetAttribute("PourEnd")) end
  end
  table.sort(t) return table.concat(t, " ")
end
local function eq(i) local ok, r = pcall(function() return R.PetRequest:InvokeServer("teamEquip", i) end) return ok and type(r)=="table" and r.ok end
print("money:", ends(), "wax", LP:GetAttribute("PetWaxSpeed"), LP:GetAttribute("PetLongWax"), LP:GetAttribute("PetSocialWax"))
print("equip time team", eq(3)) task.wait(3)
print("time :", ends(), "wax", LP:GetAttribute("PetWaxSpeed"), LP:GetAttribute("PetLongWax"), LP:GetAttribute("PetSocialWax"))
task.wait(1)
local ok
for i = 1, 10 do ok = eq(1) if ok then break end task.wait(1) end
print("back to money", ok) task.wait(2)
print("money:", ends())
print("== meadow")
local MS = game.ReplicatedStorage.PetMeadowSpawns
print("pen attrs:", B.ser(B.attrs(MS), 2))
for _, s in ipairs(MS:GetChildren()) do print(s.Name, s.ClassName, B.ser(B.attrs(s), 2)) end
print("money value:", LP:FindFirstChild("MoneyValue") and LP.MoneyValue.Value)
print("weather:", workspace:GetAttribute("CurrentWeather"), game.ReplicatedStorage:GetAttribute("CurrentWeather"), B.ser(B.attrs(workspace), 2))
