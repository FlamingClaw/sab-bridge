--id:1798926593100
--to:Trashgame6o9o
local R=game.ReplicatedStorage.Remotes local function d(t,p,k) local ks={} for a in pairs(t) do ks[#ks+1]=tostring(a) end table.sort(ks) for _,a in ipairs(ks) do local b=t[a] if b==nil then b=t[tonumber(a)] end if type(b)=="table" and k<3 then if next(b)==nil then print("  ",p..a,"{}") else d(b,p..a..".",k+1) end else print("  ",p..a,tostring(b):sub(1,80)) end end end
for _,n in ipairs({"NewYearPassAction"}) do local r=R:FindFirstChild(n) print(n,r and r.ClassName) local ok,a,b=pcall(function() return r:InvokeServer("state") end) print(ok,type(a),tostring(b)) if type(a)=="table" then d(a,"",0) end end
local r=R:FindFirstChild("ChristmasPassAction") print("XMAS",r and r.ClassName) if r then local ok,a=pcall(function() return r:InvokeServer("state") end) if type(a)=="table" then d(a,"",0) end end
for k,v in pairs(game.Players.LocalPlayer:GetAttributes()) do if tostring(k):find("Pass") or tostring(k):find("Snow") or tostring(k):find("Ready") then print("AT",k,tostring(v)) end end
