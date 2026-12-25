--id:1798203125351
--to:all
local T=getgenv().SAB_TEAM local LP=game.Players.LocalPlayer
local s={}
for k,v in pairs(T.ask or {}) do if type(v)=="table" then local t={} for a,b in pairs(v) do t[#t+1]=tostring(a).."="..tostring(b) end s[#s+1]=k.."{"..table.concat(t,",").."}" else s[#s+1]=k.."="..tostring(v) end end
local at={} for _,k in ipairs({"PetRollSpeed","PetLuck","PetWaxSpeed","LuckRolls","WaxSpeed","FastWax","IncomePerSecond","PetIncomeMult","InventoryCount","StackCapacity"}) do at[#at+1]=k.."="..tostring(LP:GetAttribute(k)) end
print(B.me, table.concat(s," "):sub(1,2500), "|", table.concat(at," "), "| fill", T.fill and T.fill.best, T.fill and T.fill.cap, "helped", getgenv().SAB.HX.n, "pulls", T.dp.pulls)
