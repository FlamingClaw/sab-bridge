--id:1795959865059
--to:all
local SAB = getgenv().SAB
local RunS = game:GetService("RunService")
local p = SAB.S.plot
local ss = p:FindFirstChild("SquishyStack")
local e = ss:GetChildren()[1]
local function cnt(sig, label)
  local ok, list = pcall(getconnections, sig)
  local t = {}
  for _, c in ipairs(ok and list or {}) do
    local src = ""
    pcall(function() src = debug.info(c.Function, "s") end)
    if type(src) == "string" and src:find("Topping", 1, true) then
      local en = true pcall(function() en = c.Enabled end)
      t[#t + 1] = (src:match("[%w_]+$") or src) .. (en and "" or "(off)")
    end
  end
  return label .. "=" .. #t .. (#t > 0 and ("[" .. table.concat(t, ",") .. "]") or "")
end
local LP = game.Players.LocalPlayer
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local cam = workspace.CurrentCamera
print(B.me, cnt(ss.ChildAdded, "ssAdded"), cnt(ss.ChildRemoved, "ssRemoved"), cnt(ss.DescendantAdded, "ssDescAdded"), cnt(ss.DescendantRemoving, "ssDescRem"),
  e and cnt(e.ChildRemoved, "entRemoved") or "", e and cnt(e.ChildAdded, "entAdded") or "", cnt(p:GetAttributeChangedSignal("StackBandScale"), "band"),
  cnt(RunS.Heartbeat, "hb"), cnt(RunS.RenderStepped, "rs"), cnt(RunS.Stepped, "st"),
  "| pos y", hrp and math.floor(hrp.Position.Y), "cam y", cam and math.floor(cam.CFrame.Position.Y), "| plot attrs:", (function() local a = {} for k, v in pairs(p:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end return table.concat(a, ","):sub(1, 300) end)())
