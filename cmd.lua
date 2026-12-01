--id:1796148185344
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local T = getgenv().SAB_TEAM
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local n = 0
for _, e in ipairs(ok and v.state and v.state.entries or {}) do if tostring(e.name):find("Pecan") then n = n + 1 end end
local L = {} for i = math.max(1, #T.log - 6), #T.log do L[#L + 1] = T.log[i] end
print(B.me, "held", tostring(game.Players.LocalPlayer:GetAttribute("SquishyEquipped")), "| pecan in stack", n, "| status", tostring(getgenv().SAB.S.reason):sub(1, 90), "| mode", tostring(T.mode), "|", table.concat(L, " / "))
