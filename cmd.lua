--id:1798926101389
--to:o_oFlame3,trashgame6o9
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local function dump(v,d,pre,out) if type(v)=="table" then if d<=0 then out[#out+1]=pre.."={..}" return end local ks={} for k in pairs(v) do ks[#ks+1]=k end table.sort(ks,function(a,b) return tostring(a)<tostring(b) end) for _,k in ipairs(ks) do dump(v[k],d-1,pre.."."..tostring(k),out) end elseif type(v)~="function" then out[#out+1]=pre.."="..tostring(v) end end
for _,n in ipairs({"NewYearPassConfig","ChristmasPassConfig"}) do local c=require(RS.Modules[n]) local o={} dump(c,3,n,o) local s=table.concat(o," ") print(#s,s:sub(1,n=="NewYearPassConfig" and 6000 or 1200)) end
local r={} for _,x in ipairs(RS.Remotes:GetChildren()) do if x.Name:find("NewYear") or x.Name:find("Pass") or x.Name:find("Christmas") or x.Name:find("Spark") or x.Name:find("Resol") or x.Name:find("Diner") then r[#r+1]=x.Name..":"..x.ClassName end end print("REMOTES",table.concat(r,","))
local a={} for k,v in pairs(LP:GetAttributes()) do local s=tostring(k) if s:find("NewYear") or s:find("Pass") or s:find("Cane") or s:find("Spark") or s:find("Snow") or s:find("NY") or s:find("Firework") then a[#a+1]=s.."="..tostring(v) end end table.sort(a) print("ATTR",table.concat(a," "):sub(1,1500))
local T=getgenv().SAB_TEAM local p={} for k,v in pairs(T.pass) do if type(v)~="table" and type(v)~="function" then p[#p+1]=k.."="..tostring(v) end end print("TPASS",table.concat(p," "))
for _,k in ipairs({"xpass","cp","xmas","np","snow","santa"}) do if type(T[k])=="table" then local q={} for a,b in pairs(T[k]) do if type(b)~="table" and type(b)~="function" then q[#q+1]=a.."="..tostring(b) end end print("T."..k,table.concat(q," "):sub(1,500)) end end
