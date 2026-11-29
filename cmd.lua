--id:1795932094813
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local CR = SAB.CR
local w = CR and CR.wanted and CR.wanted("BakeShopCrate")
print(B.me, "gate", tostring(CR and CR._teamOrig ~= nil), "| BakeShop wanted now", tostring(w), "| crateOk", tostring(T.crateOk("BakeShopCrate")),
  "| price", T.cratePrice("BakeShopCrate"), "| cash", T.money(), "| status", tostring(SAB.S.reason):sub(1, 60))
