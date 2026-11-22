--id:1795357901191
local B = ...
local SAB = getgenv().SAB
local C = SAB.CRATE
local keys = {} for k, v in pairs(C) do if type(v) ~= "function" and type(v) ~= "table" and typeof(v) ~= "Instance" then keys[#keys + 1] = k .. "=" .. tostring(v) end end table.sort(keys)
print("CRATE:", table.concat(keys, " "))
print("learned:", C.learned and B.ser(C.learned, 3, 20) or "nil", "| lastBad:", C.lastBad and B.ser(C.lastBad, 3, 20) or "nil")
print("S.crateFails", SAB.S.crateFails, "| reason", SAB.S.reason, "| running", SAB.S.running, "busy", SAB.S.busy, SAB.S.busyText)
local stand = SAB.S.plot:FindFirstChild("CrateStand")
print("stand", stand and stand:GetFullName())
if stand then
  for _, d in ipairs(stand:GetDescendants()) do
    if d:IsA("ProximityPrompt") then print(" prompt", d:GetFullName(), "enabled", d.Enabled, "obj", d.ObjectText, "act", d.ActionText, "dist", d.MaxActivationDistance, "hold", d.HoldDuration) end
  end
  local at = {} for k, v in pairs(stand:GetAttributes()) do at[#at + 1] = k .. "=" .. tostring(v) end print(" stand attrs", table.concat(at, " "))
  local pp = stand:FindFirstChildWhichIsA("BasePart", true) print(" stand pos", pp and pp.Position)
end
local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") print("me", hrp and hrp.Position)
local cr = {} for _, l in ipairs(SAB.logAll) do if l:lower():find("crate") or l:find("OPENED") then cr[#cr + 1] = l end end
print("crate log (last 25):") for i = math.max(1, #cr - 25), #cr do print(" ", cr[i]) end
local a = {} for k, v in pairs(game.Players.LocalPlayer:GetAttributes()) do if tostring(k):find("Crate") or tostring(k):find("Pull") then a[#a + 1] = k .. "=" .. tostring(v) end end print("plr crate attrs:", table.concat(a, " "))
