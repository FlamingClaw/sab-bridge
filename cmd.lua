--id:1798203616776
--to:o_oFlame3
local LP=game.Players.LocalPlayer local o={B.me}
local gf=LP.PlayerGui.MainGui.SquishyIndexGui:FindFirstChild("GlazesFrame")
for _,d in ipairs(gf:GetDescendants()) do if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text~="" then o[#o+1]=d:GetFullName():gsub("^.*GlazesFrame","").." = "..d.Text end end
local g=game.ReplicatedStorage.Assets:FindFirstChild("GlazeAheadGui") o[#o+1]="asset "..tostring(g)
print(table.concat(o,"\n"))
