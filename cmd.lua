--id:1797102327303
--to:all
local SAB = getgenv().SAB local LP = game.Players.LocalPlayer local RS = game:GetService("ReplicatedStorage")
getgenv().SAB_SHOWER_ID = (getgenv().SAB_SHOWER_ID or 0) + 1
local my = getgenv().SAB_SHOWER_ID
local A = RS:FindFirstChild("AdminAbuseClient")
local ends = (A and A:GetAttribute("EndsAt") or 0) + 120
getgenv().SAB_SHOWER_N = 0
task.spawn(function()
  while getgenv().SAB_SHOWER_ID == my and workspace:GetServerTimeNow() < ends do
    local h = LP:GetAttribute("SquishyEquipped")
    if SAB.CFG.Shower and (h == nil or h == "") and next(SAB.SH.drops) ~= nil then
      local ok, p = pcall(SAB.SH.pick)
      if ok and p then
        local before = SAB.SH.got
        pcall(SAB.SH.grab)
        if SAB.SH.got > before then getgenv().SAB_SHOWER_N = getgenv().SAB_SHOWER_N + 1 end
      end
    end
    task.wait(0.2)
  end
end)
print(B.me, "shower thread on until", ends)
