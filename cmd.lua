--id:1798925983474
--to:o_oFlame3,trashgame6o9
local RS=game:GetService("ReplicatedStorage")
local SI=require(RS.Modules.SquishyInfo) local A=require(RS.Modules.AutoRollRules)
local T=getgenv().SAB_TEAM
print("tiers",table.concat(A.tiers,",")) local r={} for k,v in pairs(A.renamedTiers or {}) do r[#r+1]=k..">"..v end print("renamed",table.concat(r,","))
print("RANKS",table.concat(T.RANKS,","))
local L={} for n,v in pairs(SI) do if type(v)=="table" and (v.rarity=="Diner" or v.rarity=="Snack Run" or v.rarity=="Limited") then L[#L+1]=v.rarity.." "..n.." inc "..tostring(v.income).." it "..tostring(v.incomeType).." price "..tostring(v.price).." wax "..tostring(v.waxDuration).." hid "..tostring(v.hiddenAfter).." tier "..tostring(A.tierOf[n]).." chance "..tostring(v.chance or v.weight) end end
table.sort(L) print(table.concat(L,"\n"))
for _,t in ipairs(T.DW_TIERS) do local k={} for x in pairs(t.keys) do k[#k+1]=x end print("DW",t.rar,t.secs,table.concat(k,",")) end
local W={} for n in pairs(require(RS.Modules.SquishyInfo)[T.BESTNAME]) do W[#W+1]=tostring(n) end print("fields",table.concat(W,","))
for _,m in ipairs(RS.Modules:GetChildren()) do if m.Name:find("Crate") or m.Name:find("Pass") or m.Name:find("New") or m.Name:find("Season") or m.Name:find("Recipe") or m.Name:find("Countdown") then print("mod",m.Name) end end
local S=getgenv().SAB local c={} for k,v in pairs(S.CFG.Crates or {}) do c[#c+1]=tostring(k).."="..tostring(v) end print("crates",table.concat(c,","))
