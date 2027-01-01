--id:1798847129766
--to:o_oFlame3
local function when(x) return type(x)=="number" and x>1.7e9 and x<2e9 and os.date("!%a %d %b %H:%M:%S UTC",x) or "" end
local T=getgenv().SAB_TEAM
local r=game.ReplicatedStorage:FindFirstChild("ClanRequest",true) print("rem",r and r:GetFullName(),"now",os.time())
local ok,d=pcall(function() return r:InvokeServer("state") end) print("ok",ok,type(d))
local n=0 local function w(t,p,k) if k>4 then return end for a,b in pairs(t) do if type(b)=="table" then if not tostring(a):find("standings") and not tostring(a):find("points") and not tostring(a):find("member") then w(b,p..tostring(a)..".",k+1) end elseif p:find("gw") or p:find("derby") then n=n+1 if n<110 then print(p..tostring(a),tostring(b):sub(1,90),when(b)) end end end end
if type(d)=="table" then w(d,"",0) end
