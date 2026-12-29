--id:1798522422148
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local St = game:GetService("Stats")
local tags = {}
for _, t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do
  local ok, v = pcall(function() return St:GetMemoryUsageMbForTag(t) end)
  if ok and v and v > 20 then tags[#tags + 1] = t.Name .. "=" .. math.floor(v) end
end
local inst = 0
pcall(function() inst = #workspace:GetDescendants() end)
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
print(B.me, "total", math.floor(St:GetTotalMemoryUsageMb()), "| lua KB", math.floor(collectgarbage("count")), "| ws parts", inst,
  "| tags", table.concat(tags, ","), "| PF.mem", tostring(SAB.PF and SAB.PF.mem), "| logs", #(SAB.logAll or {}), #(T.log or {}),
  "| teams loaded", tostring(getgenv().SAB_TEAM_N), "| players", #game.Players:GetPlayers())
