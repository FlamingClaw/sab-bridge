--id:1795723926771
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local c = {}
for _, l in ipairs(SAB.logAll or {}) do
  local t = type(l) == "table" and (l.t or "") or tostring(l)
  local n = t:match("ROLL (%a+Butter)") if n then c["roll " .. n] = (c["roll " .. n] or 0) + 1 end
  local g = t:match("gave (%a+Butter) to") if g then c["gave " .. g] = (c["gave " .. g] or 0) + 1 end
  local s = t:match("SOLD (.-)$") if s then c["sold " .. s] = (c["sold " .. s] or 0) + 1 end
end
local first = SAB.logAll[1]; first = type(first) == "table" and first.t or tostring(first)
local l = {} for k, v in pairs(c) do l[#l+1] = k .. "=" .. v end table.sort(l)
print(B.me, "log since", first:sub(1, 8), "n", #SAB.logAll, "| rolls", SAB.S.rolls, "|", table.concat(l, " "))
print("  cash", game.Players.LocalPlayer:FindFirstChild("MoneyValue") and game.Players.LocalPlayer.MoneyValue.Value, "income", game.Players.LocalPlayer:GetAttribute("IncomePerSecond"), "stack", game.Players.LocalPlayer:GetAttribute("StackCapacity"))
