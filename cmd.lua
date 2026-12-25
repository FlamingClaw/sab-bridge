--id:1798202755836
--to:Lightning_God121
local RS=game:GetService("ReplicatedStorage")
local function find(n) return RS:FindFirstChild(n,true) end
local r=find("ClanRequest")
local ok,a,b=pcall(function() return r:InvokeServer("state") end)
local function ser(v,d,s) d=d or 0 if type(v)~="table" then return tostring(v) end if d>6 then return "{..}" end local t={} for k,x in pairs(v) do t[#t+1]=tostring(k).."="..ser(x,d+1) end return "{"..table.concat(t,",").."}" end
local data=type(a)=="table" and a or b
local gw=data and data.data and data.data.gw or (data and data.gw)
print(B.me, os.time(), ser(gw))
