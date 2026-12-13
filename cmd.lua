--id:1797120679501
--to:Lightning_God121
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer local RS = game:GetService("ReplicatedStorage")
local function mine() local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and (s.data or s) or {} for _, p in ipairs((d.gw or {}).derby and d.gw.derby.points or {}) do if p.u == LP.UserId then return (p.k or {}).r or 0 end end return 0 end
local r0 = mine()
local held = LP:GetAttribute("SquishyEquipped")
local pads = {}
local p, w = SAB.QX.lever()
local hrp = LP.Character.HumanoidRootPart
local pulls = 0
for i = 1, 6 do
  if p and p.Enabled then
    if (hrp.Position - w.Position).Magnitude > 7 then hrp.CFrame = w.CFrame * CFrame.new(0, 0, -4) task.wait(0.2) end
    pcall(fireproximityprompt, p) pulls = pulls + 1
  end
  task.wait(2.6)
  pads[#pads+1] = tostring(T.padName())
end
task.wait(2)
print(B.me, "held", tostring(held), "still", tostring(LP:GetAttribute("SquishyEquipped")), "pulls fired", pulls, "pads", table.concat(pads, ","), "derby r +", mine() - r0, "asked", tostring(SAB.QX.asked))
