--id:1795648660326
--to:o_oFlame3,FlamedYou2
local T = getgenv().SAB_TEAM
local SAB = getgenv().SAB
local LP = game:GetService("Players").LocalPlayer
print(B.me, "holding", LP:GetAttribute("SquishyEquipped"), "| reason", SAB.S.reason, "| mode", T.mode)
for i = math.max(1, #T.log - 12), #T.log do print("  tlog", T.log[i]) end
local L = SAB.logAll for i = math.max(1, #L - 6), #L do print("  log", typeof(L[i])=="table" and (L[i].t or B.ser(L[i],2)) or L[i]) end
if B.me == "FlamedYou2" then local th = LP.Character.HumanoidRootPart:FindFirstChild("GivePrompt") print("my GivePrompt", th) end
if B.me == "o_oFlame3" then
  local f = game:GetService("Players"):FindFirstChild("FlamedYou2")
  local gp = f.Character.HumanoidRootPart:FindFirstChild("GivePrompt")
  print("GivePrompt on FlamedYou2:", gp, gp and gp.Enabled, gp and gp.ObjectText)
end
