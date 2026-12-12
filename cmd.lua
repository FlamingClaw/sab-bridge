--id:1797104060002
--to:trashgame6o9
local W = workspace.ChristmasWorkshop.WrappingRoom
local o = {}
for _, d in ipairs(W:GetDescendants()) do
  if (d:IsA("BasePart") or d:IsA("Model") or d:IsA("Attachment")) and (d.Name:lower():find("sleigh") or d.Name:lower():find("conveyor") or d.Name:lower():find("wrap") or d.Name:lower():find("belt") or d.Name:lower():find("chute")) then
    local p = d:IsA("BasePart") and d.Position or (d:IsA("Model") and d:GetPivot().Position) or d.WorldPosition
    if #o < 25 then o[#o+1] = d:GetFullName():sub(-60) .. " " .. tostring(p) end
  end
end
local tags = {} for _, t in ipairs(game:GetService("CollectionService"):GetAllTags()) do if t:lower():find("wrap") or t:lower():find("sleigh") or t:lower():find("conveyor") then tags[#tags+1] = t .. "=" .. #game:GetService("CollectionService"):GetTagged(t) end end
print(B.me, "tags", table.concat(tags, ","), "\n" .. table.concat(o, "\n"))
for _, t in ipairs({"WrapConveyor","SleighConveyor","WrappingConveyor"}) do for _, x in ipairs(game:GetService("CollectionService"):GetTagged(t)) do print(t, x:GetFullName(), tostring(x:IsA("BasePart") and x.Position)) end end
