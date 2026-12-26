--id:1798316494170
--to:o_oFlame3
local RS=game:GetService("ReplicatedStorage") local T,S=getgenv().SAB_TEAM,getgenv().SAB local LP=game.Players.LocalPlayer
local SI=require(RS.Modules.SquishyInfo) local rk={} for k,v in pairs(T.RANK or {}) do rk[k]=v end print("rank of Snack Run",tostring(rk["Snack Run"]),"BESTRAR",tostring(T.BESTRAR),"GOOD",tostring(T.GOOD_RAR and T.GOOD_RAR["Snack Run"]))
local PI=require(RS.Modules.PetInfo) local n={} for k,v in pairs(PI.Pets or {}) do n[#n+1]=k end table.sort(n) print("PETS",#n,table.concat(n," "))
local m={} for _,x in ipairs(RS.Modules:GetChildren()) do m[#m+1]=x.Name end table.sort(m) print("MODS",table.concat(m," "))
local r={} for _,x in ipairs(RS.Remotes:GetChildren()) do r[#r+1]=x.Name end table.sort(r) print("REMS",table.concat(r," "))
local ok,CI=pcall(function() return require(RS.Modules.CrateInfo) end) if ok then local c={} for k,v in pairs(CI.Crates or CI) do if type(v)=="table" then c[#c+1]=tostring(k) end end table.sort(c) print("CRATES",table.concat(c," ")) end
print("AR",tostring(LP:GetAttribute("AutoRollRules")):sub(1,200),tostring(LP:GetAttribute("AutoRollStop"))) print("SQUISHES",(function() local a={} for k in pairs(SI) do a[#a+1]=k end table.sort(a) return table.concat(a," ") end)())
