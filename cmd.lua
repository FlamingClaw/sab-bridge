--id:1798926132951
--to:all
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local function S(t,d) d=d or 0 if type(t)~="table" then return tostring(t) end if d>4 then return ".." end local o={} for k,v in pairs(t) do o[#o+1]=tostring(k).."="..S(v,d+1) end table.sort(o) return "{"..table.concat(o,",").."}" end
local ok,r=pcall(function() return RS.Remotes.NewYearPassAction:InvokeServer("state") end)
print(B.me,"NY",S(r):sub(1,900))
local c=require(RS.Modules.ClanConfig) local n=workspace:GetServerTimeNow() local w=c.weekId(n)
print("week",w,"start",c.weekStart(w),"raceEnd",c.raceEndAt(w),"next",c.weekStart(w+1))
local m=LP:FindFirstChild("leaderstats") local mv="" for _,x in ipairs(LP:GetDescendants()) do if x.Name=="Money" and x:IsA("ValueBase") then mv=tostring(x.Value) end end print("money",mv)
local ok2,g=pcall(function() local q={} for _,x in ipairs(game:GetService("CoreGui"):GetDescendants()) do if x:IsA("TextLabel") and x.Text:lower():find("join") and x.Visible then q[#q+1]=x:GetFullName()..":"..x.Text end end return table.concat(q," | ") end) print("coreprompt",tostring(g):sub(1,400))
local T=getgenv().SAB_TEAM print("snowHold",pcall(T.snowHold,n),"goldHold",pcall(T.goldHold),"tierAt",tostring(T.tierAt),"UPDAY",tostring(T.UPDAY_AT))
