--id:1796709112434
--to:all
local SAB = getgenv().SAB
local LP, RS = game.Players.LocalPlayer, game:GetService("ReplicatedStorage")
local function mine() local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(st) == "table" and (st.data or st) or {} return ((d.gw or {}).derby or {}).mine end
local out = {}
local last, changes, pausedN = nil, 0, 0
local m0, r0, t0 = mine(), SAB.S.rolls, os.clock()
local seq = {}
while os.clock() - t0 < 60 do
  local p = SAB.S.plot
  local rs = p and p:FindFirstChild("RolledSquishy")
  local c = rs and rs:GetChildren()[1]
  local nm = c and (c.Name .. tostring(c:GetDebugId and "" or "")) or "-"
  local id = c and tostring(c) .. tostring(c:GetAttribute("RollId") or "") .. tostring(c) or "-"
  if c ~= last then changes = changes + 1 last = c seq[#seq + 1] = ("%.0f:%s"):format(os.clock() - t0, c and c.Name:gsub("Butter", "") or "-") end
  if LP:GetAttribute("AutoRollPaused") then pausedN = pausedN + 1 end
  task.wait(0.25)
end
print(B.me, "pad changes", changes, "rolls", SAB.S.rolls - r0, "derby +", (mine() or 0) - (m0 or 0), "paused samples", pausedN, "/240 | AR", tostring(LP:GetAttribute("AutoRollOn")), "free", tostring(LP:GetAttribute("AutoRollFree")), "| ", table.concat(seq, " "):sub(1, 900))
