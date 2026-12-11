--id:1796953351579
--to:all
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
local function st() local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(s) == "table" and (s.data or s) or {} return d end
local m0 = (st().gw or {}).derby.mine or 0
local modes, tr, paused, held = {}, 0, 0, 0
local t0 = os.clock()
while os.clock() - t0 < 75 do
  local m = tostring(T.mode or ""):sub(1, 45)
  modes[m] = (modes[m] or 0) + 1
  if T.tr.active then tr = tr + 1 end
  if LP:GetAttribute("AutoRollPaused") and LP:GetAttribute("AutoRollOn") then paused = paused + 1 end
  local h = LP:GetAttribute("SquishyEquipped") if h and h ~= "" then held = held + 1 end
  task.wait(1)
end
local m1 = (st().gw or {}).derby.mine or 0
local md = {} for k, v in pairs(modes) do md[#md+1] = v .. "x " .. k end table.sort(md, function(a, b) return tonumber(a:match("^%d+")) > tonumber(b:match("^%d+")) end)
print(B.me, ("derby/min %.0f"):format((m1 - m0) * 60 / 75), "tr", tr, "arPaused", paused, "held", held, "rs", tostring(LP:GetAttribute("PetRollSpeed")), "| ", table.concat(md, " ; "):sub(1, 260))
