--id:1797554200000
--to:trashgame6o9
local G, LP = getgenv(), game:GetService("Players").LocalPlayer
local R = game:GetService("ReplicatedStorage").Remotes
for _, n in ipairs({"GiveSquishy","GiftLookup","GiftTariff","PromptGift","SaveSetting","EditStack","TradeRequest","TradeEvent","AfkRejoin","PetRequest","AddSquishyToStack","UpdateSquishyStack","ThrowSquishy"}) do
  local r = R:FindFirstChild(n)
  print(B.me, "cls", n, r and r.ClassName or "MISSING")
end
local function call(name, ...)
  local r = R:FindFirstChild(name)
  if not r then return false, "missing" end
  if r:IsA("RemoteFunction") then return pcall(r.InvokeServer, r, ...) end
  return pcall(r.FireServer, r, ...)
end
local ok, st = call("EditStack", "State", nil)
print(B.me, "EditStack ret", type(st), ok, "|", ok and B.ser(st, 3, 20) or tostring(st):sub(1, 300))
local p = G.SAB and G.SAB.PF
print(B.me, "PF", type(p))
if type(p) == "table" then
  local t = {}
  for k in pairs(p) do t[#t + 1] = tostring(k) end
  table.sort(t)
  print(B.me, "PF keys", table.concat(t, " "))
end
local ok2, gl = call("GiftLookup", "FlamedYou2")
print(B.me, "GiftLookup", ok2, "|", ok2 and B.ser(gl, 3, 12) or tostring(gl):sub(1, 200))
local ok3, tr = call("GiftTariff")
print(B.me, "GiftTariff", ok3, "|", ok3 and B.ser(tr, 3, 12) or tostring(tr):sub(1, 200))
