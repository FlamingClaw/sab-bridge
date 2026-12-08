--id:1796709266616
--to:FlamedYou2
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP, RS = game.Players.LocalPlayer, game:GetService("ReplicatedStorage")
local function mine() local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(st) == "table" and (st.data or st) or {} return ((d.gw or {}).derby or {}).mine end
local r = RS.Remotes.AutoRollAction
local out = {}
local function pad() local p = SAB.S.plot local rs = p and p:FindFirstChild("RolledSquishy") local c = rs and rs:GetChildren()[1] return c and c.Name end
local function wanted(n) if not n then return false end return SAB.IX.isLimited(n) or n:find("FunnelCake") or (SAB.IX.want and SAB.IX.want(n)) end
T.ar.at = os.clock() + 150
SAB.S.running = false
local ok, e = pcall(function()
  local lp, w = SAB.QX.lever()
  LP.Character.HumanoidRootPart.CFrame = w.CFrame * CFrame.new(0, 0, -4)
  task.wait(1)
  r:FireServer("Toggle", false)
  task.wait(2)
  out[#out+1] = "AR off=" .. tostring(LP:GetAttribute("AutoRollOn"))
  local m0, t0, last, ch, pulls, stuck = mine(), os.clock(), pad(), 0, 0, 0
  while os.clock() - t0 < 40 do
    local pn = pad()
    if wanted(pn) then out[#out+1] = "wanted on pad " .. pn break end
    if LP:GetAttribute("SquishyEquipped") then out[#out+1] = "hands " .. tostring(LP:GetAttribute("SquishyEquipped")) break end
    if lp.Enabled then pcall(fireproximityprompt, lp) pulls = pulls + 1 end
    task.wait(0.3)
    local n = pad() if n ~= last then ch = ch + 1 last = n end
  end
  out[#out+1] = ("40s: prompts %d padchanges %d derby +%d"):format(pulls, ch, (mine() or 0) - (m0 or 0))
end)
pcall(function() r:FireServer("Toggle", true) end)
task.wait(1.5)
SAB.S.running = true
T.ar.at = 0
out[#out+1] = "ok " .. tostring(ok) .. " " .. tostring(e) .. " AR on=" .. tostring(LP:GetAttribute("AutoRollOn"))
print(B.me, table.concat(out, " | "))
