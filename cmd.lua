--id:1796490489349
--to:o_oFlame3
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local LP = game.Players.LocalPlayer
local L = {} for i = math.max(1, #T.log - 14), #T.log do L[#L + 1] = T.log[i] end
local C = {} for i = math.max(1, #(SAB.logAll or {}) - 10), #(SAB.logAll or {}) do C[#C + 1] = tostring(SAB.logAll[i]) end
local fps = 0 pcall(function() fps = math.floor(workspace:GetRealPhysicsFPS()) end)
print(B.me, "t", os.time(), "| fps", fps, "PF.fps", tostring(SAB.PF and SAB.PF.fps), "| mem", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),
  "| running", tostring(SAB.S.running), "| status", tostring(SAB.S.reason), "| mode", tostring(T.mode), "| tr", tostring(T.tr and T.tr.active), tostring(T.tr and T.tr.msg),
  "| held", tostring(LP:GetAttribute("SquishyEquipped")), "| pet auto", tostring(T.pet and T.pet.auto), "\nTEAM:\n" .. table.concat(L, "\n") .. "\nCHURN:\n" .. table.concat(C, "\n"))
