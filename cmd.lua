--id:1795926730657
--to:o_oFlame3
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local lines, n = {}, 0
for _, l in ipairs(SAB.logAll or {}) do
  local t = type(l) == "table" and (l.t or "") or tostring(l)
  if t:lower():find("crate") then n = n + 1 lines[#lines + 1] = t end
end
local last = {}
for i = math.max(1, #lines - 25), #lines do last[#last + 1] = lines[i] end
print(B.me, "crate lines", n, "of", #(SAB.logAll or {}), "| PetCratePulls", LP:GetAttribute("PetCratePulls"), "| ServerLuck", tostring(workspace:GetAttribute("ServerLuck")), "| crate stand:", tostring(SAB.CR and SAB.CR.msg))
print(table.concat(last, "\n"))
local ca = {}
for k, v in pairs(LP:GetAttributes()) do if k:lower():find("crate") or k:lower():find("pull") then ca[#ca + 1] = k .. "=" .. tostring(v) end end
print("attrs:", table.concat(ca, ","))
