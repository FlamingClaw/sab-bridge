--id:1796665432436
--to:o_oFlame3
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local pad = "?" pcall(function() pad = tostring(T.padName and T.padName()) end)
local L = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:lower():find("crate") then L[#L + 1] = s:sub(1, 130) end end
local o = {} for i = math.max(1, #L - 12), #L do o[#o + 1] = L[i] end
print(B.me, "pad", pad, "| held", tostring(LP:GetAttribute("SquishyEquipped")), "| AR on", tostring(LP:GetAttribute("AutoRollOn")), "paused", tostring(LP:GetAttribute("AutoRollPaused")), "| rules", tostring(LP:GetAttribute("AutoRollRules")), "stop", tostring(LP:GetAttribute("AutoRollStop")), "| status", tostring(SAB.S.reason), "| running", tostring(SAB.S.running), "\n" .. table.concat(o, "\n"))
