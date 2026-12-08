--id:1796708604134
--to:PINKYSAYSG
local SAB = getgenv().SAB
local LP, RS = game.Players.LocalPlayer, game:GetService("ReplicatedStorage")
local TO = "FlamedYou2"
local function mine() local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(st) == "table" and (st.data or st) or {} return ((d.gw or {}).derby or {}).mine end
local out = {}
local held = LP:GetAttribute("SquishyEquipped")
out[#out+1] = "held=" .. tostring(held)
if held and not SAB.IX.isLimited(held) and not tostring(held):find("FunnelCake") then
  SAB.S.running = false task.wait(0.5)
  local to = game.Players:FindFirstChild(TO)
  local th = to.Character.HumanoidRootPart
  local m0 = mine()
  for i = 1, 3 do
    LP.Character.HumanoidRootPart.CFrame = th.CFrame * CFrame.new(0, 0, -3)
    task.wait(0.6)
    local gp = th:FindFirstChild("GivePrompt")
    out[#out+1] = ("try%d prompt=%s en=%s"):format(i, tostring(gp ~= nil), tostring(gp and gp.Enabled))
    if gp then pcall(fireproximityprompt, gp) end
    local t0 = os.clock() repeat task.wait(0.2) until LP:GetAttribute("SquishyEquipped") == nil or os.clock() - t0 > 4
    if LP:GetAttribute("SquishyEquipped") == nil then out[#out+1] = "given at try " .. i .. " t=" .. os.time() break end
  end
  task.wait(1)
  out[#out+1] = "mine " .. tostring(m0) .. "->" .. tostring(mine())
  SAB.S.running = true
end
print(B.me, table.concat(out, " | "))
