--id:1795358666528
local SAB = getgenv().SAB
local L = SAB.logAll
for i, l in ipairs(L) do
  if l:find("Sushi") or l:find("BUY") or l:lower():find("buy") then
    print(l)
  end
end
print("---- last evlog")
local ev = SAB.evlog and SAB.evlog() or SAB.S.evlog
if type(ev) == "table" then for i = math.max(1, #ev - 40), #ev do print(ev[i]) end end
