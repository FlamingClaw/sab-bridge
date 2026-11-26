--id:1795723831890
--to:FlamedYou2
local RS = game:GetService("ReplicatedStorage")
local H = game:GetService("HttpService")
local SAB = getgenv().SAB
local SI = require(RS.Modules.SquishyInfo)
local need = {}
for k in pairs(SAB.IX.need or {}) do need[k] = true end
local byR = {}
for n, v in pairs(SI) do
  local k = n:lower():gsub("butter$", "")
  if need[k] and type(v) == "table" then byR[v.rarity] = (byR[v.rarity] or "") .. n .. "(" .. tostring(v.income) .. ") " end
end
for r, l in pairs(byR) do print("NEED", r, l) end
-- what each station waxes: the model on it
local ws = SAB.S.plot:FindFirstChild("WaxStations")
local wax, ends = {}, {}
for _, s in ipairs(ws:GetChildren()) do
  if s:GetAttribute("HasSquishy") then
    local nm
    for _, d in ipairs(s:GetDescendants()) do if d:IsA("Model") and SI[d.Name] then nm = d.Name break end end
    nm = nm or "?"
    wax[nm] = (wax[nm] or 0) + 1
    local left = (s:GetAttribute("PourEnd") or 0) - workspace:GetServerTimeNow()
    ends[nm] = math.max(ends[nm] or 0, left)
  end
end
local wl = {} for n, c in pairs(wax) do wl[#wl+1] = ("%dx %s [%s] up to %.1fh left"):format(c, n, tostring(SI[n] and SI[n].rarity), ends[n] / 3600) end table.sort(wl)
print("WAXING:", table.concat(wl, " | "))
local M = RS:FindFirstChild("Modules")
for _, n in ipairs({ "MoneyMultTiers", "StackIncome", "GamepassPerks" }) do
  local m = M:FindFirstChild(n)
  if m then local ok, v = pcall(require, m) local o, j = pcall(H.JSONEncode, H, v) print(n, (o and j or tostring(v)):sub(1, 900)) end
end
print("WaxPrices", (function() local ok, v = pcall(require, M.WaxPrices) local o, j = pcall(H.JSONEncode, H, v) return (o and j or "?"):sub(1, 300) end)())
