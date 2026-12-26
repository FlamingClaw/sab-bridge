--id:1798316513979
--to:o_oFlame3
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local function dump(t,d,mx) local o={} local n=0 for k,v in pairs(t) do n=n+1 if n>60 then o[#o+1]="..." break end if type(v)=="table" then o[#o+1]=tostring(k).."={"..(d>0 and dump(v,d-1,mx) or "..").."}" elseif type(v)~="function" then o[#o+1]=tostring(k).."="..tostring(v):sub(1,160) else o[#o+1]=tostring(k).."()" end end return table.concat(o,", ") end
for _,n in ipairs({"VillageConfig","GiantPresentConfig","QolSwitches"}) do local ok,m=pcall(function() return require(RS.Modules[n]) end) print(n,ok and dump(m,4):sub(1,3800) or tostring(m):sub(1,200)) end
local PI=require(RS.Modules.PetInfo) print("SWAN",dump(PI.Pets.Swan,3):sub(1,700))
local a={} for k,v in pairs(LP:GetAttributes()) do local l=k:lower() if l:find("village") or l:find("giant") or l:find("swan") then a[#a+1]=k.."="..tostring(v) end end for k,v in pairs(workspace:GetAttributes()) do local l=k:lower() if l:find("village") or l:find("giant") then a[#a+1]="ws."..k.."="..tostring(v) end end print("ATTR",table.concat(a," "):sub(1,900))
