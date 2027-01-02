--id:1798882203801
--to:o_oFlame3
local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local v=R:InvokeServer("state") local D=v.data local d=D.gw.derby
print("NOW",os.time())
local function flat(t,p,k) for a,b in pairs(t) do if type(b)~="table" then print("F",p..tostring(a),tostring(b):sub(1,80)) elseif k<2 and a~="standings" and a~="points" and a~="members" then flat(b,p..tostring(a)..".",k+1) end end end
flat(d,"derby.",0)
for a,b in pairs(D.gw) do if type(b)~="table" then print("F","gw."..tostring(a),tostring(b):sub(1,80)) elseif a~="derby" then print("T","gw."..tostring(a)) end end
for a,b in pairs(D) do if type(b)~="table" then print("F","data."..tostring(a),tostring(b):sub(1,80)) else local n=0 for _ in pairs(b) do n=n+1 end print("T","data."..tostring(a),n) end end
if type(D.clan)=="table" then for a,b in pairs(D.clan) do if type(b)~="table" then print("F","clan."..tostring(a),tostring(b):sub(1,80)) else local n=0 for _ in pairs(b) do n=n+1 end print("T","clan."..tostring(a),n) end end end
