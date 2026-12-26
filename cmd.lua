--id:1798320917461
--to:all
local S,LP=getgenv().SAB,game.Players.LocalPlayer
local a={} for k,v in pairs(LP:GetAttributes()) do if tostring(v):find("Star") or k:lower():find("equip") or k:lower():find("team") then a[#a+1]=k.."="..tostring(v):sub(1,260):gsub("\n",";") end end table.sort(a) print(B.me,table.concat(a," | "):sub(1,900))
local ok,t=pcall(S.TM.teams) if ok then for i,x in ipairs(t) do local o={} for _,p in ipairs(x.pets or x.list or {}) do o[#o+1]=type(p)=="table" and (tostring(p.variant or "").." "..tostring(p.name)) or tostring(p) end print("   team",x.name,table.concat(o,"+"),#o==0 and game:GetService("HttpService"):JSONEncode(x):sub(1,300) or "") end end
for _,n in ipairs({"farm","full","wax","glaze"}) do local ok2,v,w=pcall(S.TM.speedOf,n) print("   speedOf",n,ok2,type(v)=="table" and game:GetService("HttpService"):JSONEncode(v) or tostring(v)) end
print("   cap",S.TM.cur,"IncomePerSecond",LP:GetAttribute("IncomePerSecond"))
