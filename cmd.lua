--id:1798113681578
--to:FlamedYou2
local RS=game:GetService("ReplicatedStorage")
local SI=require(RS.Modules.SquishyInfo)
local by,n={},0
for name,v in pairs(SI) do if type(v)=="table" then n=n+1 local r=tostring(v.rarity) by[r]=by[r] or {} table.insert(by[r],{name,tonumber(v.income or v.incomePerSecond or v.price) or 0}) end end
print("count",n)
for r,l in pairs(by) do table.sort(l,function(a,b) return a[2]>b[2] end) local t={} for i,x in ipairs(l) do if i<=60 then t[#t+1]=x[1]..":"..string.format("%.3g",x[2]) end end print(r,#l,table.concat(t," ")) end
local s={} for k,v in pairs(SI) do if type(v)=="table" and v.rarity=="Limited" then for a,b in pairs(v) do s[#s+1]=tostring(a).."="..tostring(b):sub(1,40) end break end end print("shape",table.concat(s," "))
local m={} for _,x in ipairs(RS.Modules:GetChildren()) do m[#m+1]=x.Name end table.sort(m) print("modules",#m,table.concat(m,","))
local ok,U=pcall(function() return require(RS.Modules.UpdateLog) end) if ok then print("updatelog",game:GetService("HttpService"):JSONEncode(U):sub(1,6000)) end
print("placeversion",game.PlaceVersion)
