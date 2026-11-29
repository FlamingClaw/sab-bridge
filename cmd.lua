--id:1795962174093
--to:FlamedYou2
local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
local mine = SAB.S.plot
local p = mine or workspace.Plots:FindFirstChild("4")
local rows = {}
local function walk(o, depth, path)
  for _, c in ipairs(o:GetChildren()) do
    local n = #c:GetDescendants()
    if n > 1500 then
      rows[#rows + 1] = path .. c.Name .. "(" .. c.ClassName .. ",kids " .. #c:GetChildren() .. ")=" .. n
      if depth < 3 then walk(c, depth + 1, path .. c.Name .. "/") end
    end
  end
end
walk(p, 1, "")
-- what do the many children look like (names counted)
local big
for _, c in ipairs(p:GetDescendants()) do if #c:GetChildren() > 300 then big = c break end end
local names = {}
if big then for _, c in ipairs(big:GetChildren()) do names[c.Name] = (names[c.Name] or 0) + 1 end end
local nl = {} for k, v in pairs(names) do nl[#nl + 1] = k .. "x" .. v end table.sort(nl)
print(B.me, "plot", p.Name, "mine", tostring(mine and mine.Name), "total", #p:GetDescendants(), "|", table.concat(rows, " | "):sub(1, 900), "| big:", big and big:GetFullName() or "-", table.concat(nl, ","):sub(1, 400))
