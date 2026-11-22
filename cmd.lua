--id:1795369356177
local st = game:GetService("Stats")
local pg = game.Players.LocalPlayer.PlayerGui
local mg = pg.MainGui
local out = {}
local function mem() return st:GetTotalMemoryUsageMb() end
out[#out + 1] = ("start %.0f MB"):format(mem())
getgenv().VPHELD = getgenv().VPHELD or {}
local n, parts = 0, 0
for _, nm in ipairs({ "SquishyIndexGui", "EditStackGui", "ShopGui", "PetsGui" }) do
    local g = mg:FindFirstChild(nm)
    local vis = g and g.Visible
    out[#out + 1] = nm .. " visible " .. tostring(vis)
    if g and not vis then
        for _, vp in ipairs(g:GetDescendants()) do
            if vp:IsA("ViewportFrame") then
                for _, m in ipairs(vp:GetChildren()) do
                    if m:IsA("Model") or m:IsA("BasePart") then
                        for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") then parts = parts + 1 end end
                        table.insert(getgenv().VPHELD, { m, vp }) m.Parent = nil n = n + 1
                    end
                end
            end
        end
    end
end
out[#out + 1] = ("viewport models parked: %d (%d parts)"):format(n, parts)
for i = 1, 6 do task.wait(5) out[#out + 1] = ("+%ds %.0f MB"):format(i * 5, mem()) end
print(table.concat(out, "\n"))
