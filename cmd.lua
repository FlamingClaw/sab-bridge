--id:1795688051633
--to:all
local G = getgenv()
local MPS = game:GetService("MarketplaceService")
G.SAB_RLOG = G.SAB_RLOG or {}
local L = G.SAB_RLOG
if G.SAB_RLOG_CONNS then for _, c in ipairs(G.SAB_RLOG_CONNS) do pcall(function() c:Disconnect() end) end end
G.SAB_RLOG_CONNS = {}
local function add(s) L[#L+1] = os.date("%H:%M:%S ") .. s if #L > 60 then table.remove(L, 1) end end
for _, ev in ipairs({ "PromptProductPurchaseRequested", "PromptGamePassPurchaseRequested", "PromptPurchaseRequested", "PromptBundlePurchaseRequested", "PromptPremiumPurchaseRequested", "PromptRobloxPurchaseRequested", "PromptProductPurchaseFinished", "PromptGamePassPurchaseFinished", "PromptPurchaseFinished" }) do
  pcall(function()
    G.SAB_RLOG_CONNS[#G.SAB_RLOG_CONNS + 1] = MPS[ev]:Connect(function(...)
      local args = { ... }
      local t = {} for i = 1, select("#", ...) do t[#t+1] = tostring(args[i]) end
      local name = ""
      local id = tonumber(args[2])
      if id then pcall(function() name = MPS:GetProductInfo(id, ev:find("GamePass") and Enum.InfoType.GamePass or Enum.InfoType.Product).Name end) end
      add(ev .. "(" .. table.concat(t, ",") .. ") " .. name)
    end)
  end)
end
-- the guard's own catches, with who called
local NR = G.SAB_NOROBUX
print(B.me, "recorder on | guard catches so far", NR and NR.n, NR and NR.last, "| log so far", #L)
for i = 1, #L do print("  ", L[i]) end
