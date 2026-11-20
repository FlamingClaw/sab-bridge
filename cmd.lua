--id:1795164152025
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes
local ok, v = pcall(function() return R.EditStack:InvokeServer("State", nil) end)
local st = ok and v and v.state
if st then local k = {} for a, b in pairs(st) do if a ~= "entries" then k[#k+1] = a .. "=" .. (type(b) == "table" and ("{" .. #b .. "}") or tostring(b)) end end print("stack:", #st.entries, table.concat(k, " ")) end
local names = {} for _, r in ipairs(R:GetChildren()) do names[#names+1] = r.Name end table.sort(names) print("remotes:", table.concat(names, " "))
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local s2 = plot.WaxStations["2"]
print(B.tree(s2, 3, true):sub(1, 1500))
for _, m in ipairs(game.ReplicatedStorage.Modules:GetChildren()) do if m.Name:lower():find("mult") or m.Name:lower():find("stack") or m.Name:lower():find("floor") then print("module", m.Name) end end
local ok2, MT = pcall(require, game.ReplicatedStorage.Modules.MoneyMultTiers) print("MoneyMultTiers", ok2 and B.ser(MT, 2):sub(1, 1200))
