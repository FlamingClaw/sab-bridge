--id:1796952817376
--to:o_oFlame3,PINKYSAYSG,FlamedYou2,Lightning_God121
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local RunS = game:GetService("RunService")
local CFG = SAB.CFG
local caps = {} for k, v in pairs(CFG) do local kl = k:lower() if kl:find("fps") or kl:find("cap") or kl:find("lite") or kl:find("render") then caps[#caps+1] = k .. "=" .. tostring(v) end end table.sort(caps)
local fr = 0 local c = RunS.Heartbeat:Connect(function() fr = fr + 1 end)
local paused, pulls, samples, held = 0, 0, 0, 0
local pad = nil
local t0 = os.clock()
local rs = workspace:FindFirstChild("RolledSquishy", true)
local rolls = 0
local con2
pcall(function()
  for _, p in ipairs(workspace.Plots:GetChildren()) do if p:GetAttribute("Owner") == LP.Name or p:GetAttribute("OwnerId") == LP.UserId then pad = p end end
end)
local status = {}
while os.clock() - t0 < 40 do
  samples = samples + 1
  if LP:GetAttribute("AutoRollPaused") then paused = paused + 1 end
  if LP:GetAttribute("SquishyEquipped") then held = held + 1 end
  local s = tostring(SAB.S and SAB.S.status or "")
  status[s:sub(1, 40)] = (status[s:sub(1, 40)] or 0) + 1
  task.wait(0.5)
end
c:Disconnect()
local st = {} for k, v in pairs(status) do st[#st+1] = v .. "x " .. k end table.sort(st, function(a, b) return tonumber(a:match("^%d+")) > tonumber(b:match("^%d+")) end)
print(B.me, "hb fps", math.floor(fr / (os.clock() - t0)), "PF.fps", tostring(SAB.PF.fps), "| paused", paused .. "/" .. samples, "held", held, "| roll speed", tostring(LP:GetAttribute("PetRollSpeed")), "inc mult", tostring(LP:GetAttribute("PetIncomeMult")), "| cfg", table.concat(caps, ","):sub(1, 300), "| status", table.concat(st, " ; "):sub(1, 500))
